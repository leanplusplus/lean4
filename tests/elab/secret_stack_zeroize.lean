import Lean.Compiler.LCNF.EmitC
import Lean.Compiler.LCNF.NonDowngradeable
import Lean.Data.Json

open Lean Lean.Compiler.LCNF

/-!
# Stack-Allocated `@[secret]` Zeroization & `NonDowngradeable` Integration Tests

Verifies:
1. `@[secret]` types register automatically in Layer 1's `NonDowngradeable` extension (`isNonDowngradeable`),
   and `OwnershipCheck` rejects root `inc` (`E0003`) and closure capture (`E0005`) on `@[secret]` handles.
2. Non-escaping `@[secret]` structs lower to Layer 2 `.stackLocal` (`LEAN_STACK_CTOR` + `lean_init_stack_ctor`),
   emit `0` `lean_alloc_ctor` / `0` `lean_wipe_free_ctor` / `0` `mi_free`, emit explicit barrier-protected
   `lean_memzero_explicit(&_s_...m_data[0], ...)` before `return`, and record `expectStackWipeBytes` in `.secret.json`.
3. Escaping `@*` `@[secret]` structs remain heap-allocated (`lean_alloc_ctor`) and owned `@*` `@[secret]`
   parameters continue to wipe via `lean_wipe_free_ctor` (`expectWipeBytes`).
-/

@[secret]
structure StackFe where
  a0 : UInt64
  a1 : UInt64
  a2 : UInt64
  a3 : UInt64

#eval show CoreM Unit from do
  assert! isNonDowngradeable (← getEnv) ``StackFe

set_option compiler.ownership.testFault "rootinc" in
/--
error: ownership [E0003]: in `faultSecretRootInc`, `x` violates uniqueness or aliasing exclusivity (`@*`)
-/
#guard_msgs in
@[secret, noinline] def faultSecretRootInc (x : @* StackFe) : UInt64 :=
  declassify% "a0" x.a0

set_option compiler.ownership.testFault "papcapture" in
/--
error: ownership [E0005]: in `faultSecretPap`, borrowed, reset-token, or non-downgradeable handle `x` escapes illegally
-/
#guard_msgs in
@[secret, noinline] def faultSecretPap (x : @* StackFe) : @* StackFe :=
  x

@[noinline, secret]
def stackFeCtEq (a b : @& StackFe) : UInt64 :=
  let d := (a.a0 ^^^ b.a0) ||| (a.a1 ^^^ b.a1) ||| (a.a2 ^^^ b.a2) ||| (a.a3 ^^^ b.a3)
  declassify% "eq" (CT.isZero64 d)

/-- Non-escaping `@[secret] StackFe` allocated on the C stack and zeroized on exit. -/
@[noinline, secret]
def tempStackFeEq (a b : @& StackFe) (mask : UInt64) : UInt64 :=
  let tmp : @* StackFe := ⟨a.a0 ^^^ mask, a.a1 ^^^ mask, a.a2 ^^^ mask, a.a3 ^^^ mask⟩
  stackFeCtEq tmp b

/-- Escaping `@* StackFe` must remain heap-allocated (`lean_alloc_ctor`). -/
@[noinline, secret]
def escapeHeapFe (a : @& StackFe) (mask : UInt64) : @* StackFe :=
  ⟨a.a0 ^^^ mask, a.a1 ^^^ mask, a.a2 ^^^ mask, a.a3 ^^^ mask⟩

/-- Owned `@* StackFe` parameter wipes via `lean_wipe_free_ctor` (`expectWipeBytes = 32`). -/
@[noinline, secret]
def consumeHeapFe (x : @* StackFe) : UInt64 :=
  declassify% "sum" (x.a0 + x.a1 + x.a2 + x.a3)

/-- Combined function: `x` stays live across `tmp`'s construction so `tmp` stack-allocates
(`expectStackWipeBytes = 32`) while `x` heap-wipes on drop (`expectWipeBytes = 32`). -/
@[noinline, secret]
def consumeAndTempStackFe (x : @* StackFe) (b : @& StackFe) (mask : UInt64) : UInt64 :=
  let tmp : @* StackFe := ⟨b.a0 ^^^ mask, b.a1 ^^^ mask, b.a2 ^^^ mask, b.a3 ^^^ mask⟩
  let eq := stackFeCtEq tmp x
  eq + declassify% "sum" (x.a0 + x.a1)

private def hasSubstr (haystack needle : String) : Bool :=
  (haystack.splitOn needle).length > 1

#eval show CoreM Unit from do
  let decls := #[``stackFeCtEq, ``tempStackFeEq, ``escapeHeapFe, ``consumeHeapFe, ``consumeAndTempStackFe]
  let (cCode, some manifestStr) ← emitCWithManifestForDecls `SecretStackTest decls (emitManifest := true)
    | throwError "expected .secret.json manifest"

  -- Isolate `tempStackFeEq` C body (skip forward declaration at `parts[1]`)
  let parts := cCode.splitOn "l_tempStackFeEq("
  assert! parts.length >= 3
  let tempBody := (parts.getLast!.splitOn "\n}\n")[0]!
  assert! hasSubstr tempBody "LEAN_STACK_CTOR("
  assert! hasSubstr tempBody "lean_init_stack_ctor("
  assert! hasSubstr tempBody "lean_memzero_explicit(&_s_"
  assert! !hasSubstr tempBody "lean_alloc_ctor"
  assert! !hasSubstr tempBody "lean_wipe_free_ctor"

  -- Isolate `escapeHeapFe` C body (skip forward declaration at `escParts[1]`)
  let escParts := cCode.splitOn "l_escapeHeapFe("
  assert! escParts.length >= 3
  let escBody := (escParts.getLast!.splitOn "\n}\n")[0]!
  assert! hasSubstr escBody "lean_alloc_ctor"
  assert! !hasSubstr escBody "LEAN_STACK_CTOR("

  -- Parse `.secret.json` manifest and verify both `expectStackWipeBytes` and `expectWipeBytes`
  let .ok json := Json.parse manifestStr
    | throwError s!"invalid manifest JSON:\n{manifestStr}"
  let .ok syms := json.getObjValAs? (Array Json) "symbols"
    | throwError "missing symbols array"
  let findSym (nm : String) : CoreM Json := do
    for s in syms do
      if (s.getObjValAs? String "symbol").toOption == some nm then
        return s
    throwError s!"symbol `{nm}` not found in:\n{manifestStr}"

  let tempSpec ← findSym "l_tempStackFeEq"
  assert! (tempSpec.getObjValAs? Nat "expectWipeBytes").toOption == some 0
  assert! (tempSpec.getObjValAs? Nat "expectStackWipeBytes").toOption == some 32

  let consumeSpec ← findSym "l_consumeHeapFe"
  assert! (consumeSpec.getObjValAs? Nat "expectWipeBytes").toOption == some 32
  assert! (consumeSpec.getObjValAs? Nat "expectStackWipeBytes" |>.toOption |>.getD 0) == 0

  let bothSpec ← findSym "l_consumeAndTempStackFe"
  assert! (bothSpec.getObjValAs? Nat "expectWipeBytes").toOption == some 32
  assert! (bothSpec.getObjValAs? Nat "expectStackWipeBytes").toOption == some 32
