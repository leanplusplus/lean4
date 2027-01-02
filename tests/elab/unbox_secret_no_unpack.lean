import Lean.Compiler.LCNF.EmitC
import Lean.Compiler.LCNF.UnboxScalars
import Lean.Compiler.ValueTypeAttr

/-!
Bug 4.2 regression test:
- `@[secret]` scalar structs must NOT be unpacked into plain C structs by `UnboxScalars`
  (directly, inside `Option`, or inside `Prod`).
- `@[value_type]` must reject `@[secret]` structures and structures containing `@[secret]` fields.
-/

@[secret]
structure SecretKey where
  a : UInt64
  b : UInt64

@[secret]
structure PreSecret where
  x : UInt64
  y : UInt64

/--
error: invalid `@[value_type]` on `PreSecret`: `@[secret]` types cannot be lowered to plain C structs
-/
#guard_msgs in
attribute [value_type] PreSecret

/--
error: invalid `@[value_type]` on `BadWrapperValueType`: `@[secret]` type `SecretKey` cannot be lowered to a plain C `@[value_type]` struct
-/
#guard_msgs in
@[value_type]
structure BadWrapperValueType where
  k : SecretKey
  tag : UInt32

/--
error: cannot mark `@[value_type]` `BadVtThenSecret` as `@[secret]`: `@[value_type]` types lower to plain C structs without zeroization
-/
#guard_msgs in
@[value_type, secret]
structure BadVtThenSecret where
  x : UInt64
  y : UInt64

@[secret]
structure SecretKey1 where
  a : UInt64

abbrev SecretKey1Alias := SecretKey1

structure GenWrap (α : Type) where
  x : α
  y : UInt64

@[noinline]
def mkSecretKey1Pair (n : UInt64) : SecretKey1 × UInt64 := (⟨n * 3⟩, 7)

@[noinline]
def mkSecretKey1Opt (n : UInt64) : Option SecretKey1 :=
  if n > 100 then none else some ⟨n * 3⟩

@[noinline]
def mkSecretKey1Gen (n : UInt64) : GenWrap SecretKey1Alias := ⟨⟨n * 3⟩, 1⟩

@[noinline, secret]
def mkSecretKey (a b : UInt64) : @* SecretKey :=
  ⟨a, b⟩

@[noinline, secret]
def mkSecretOpt (flag : @pub Bool) (a b : UInt64) : @* Option (@* SecretKey) :=
  if flag then some ⟨a, b⟩ else none

@[noinline]
def mkSecretKeyPlain (a b : UInt64) : @* SecretKey :=
  ⟨a, b⟩

@[noinline, secret]
def mkSecretPair (a b : UInt64) (tag : @pub UInt64) : @* ((@* SecretKey) × UInt64) :=
  (⟨a, b⟩, tag)

@[noinline, secret]
def secretLoopPair (a b : UInt64) (n : @pub Nat) : UInt64 × UInt64 := Id.run do
  let mut x := a
  let mut y := b
  for _ in [:n] do
    let nx := x ^^^ y
    let ny := y + a
    x := nx
    y := ny
  return (x, y)

#eval open Lean Lean.Compiler.LCNF in show CoreM Unit from do
  let env ← getEnv
  for fn in [``mkSecretKey, ``mkSecretKeyPlain, ``mkSecretOpt, ``mkSecretPair, ``mkSecretKey1Pair, ``mkSecretKey1Opt, ``mkSecretKey1Gen, ``secretLoopPair] do
    if (UnboxScalars.getUnboxReturnShape? env fn).isSome then
      throwError s!"expected no UnboxReturnShape for `{fn}` involving `@[secret]` type"
    if (UnboxScalars.getUnboxSig? env fn).isSome then
      throwError s!"expected no UnboxSig for `{fn}` involving `@[secret]` type"
  let allDecls ← getLocalImpureDecls
  for d in allDecls do
    if d.toString.contains "secretLoopPair" then
      if (UnboxScalars.getUnboxReturnShape? env d).isSome || (UnboxScalars.getUnboxSig? env d).isSome then
        throwError s!"expected no Unbox signature for secret helper `{d}`"
  let cCode ← emitCForDecls `UnboxSecretNoUnpack allDecls
  for fn in [
    "l_mkSecretKey___unbox", "l_mkSecretKeyPlain___unbox", "l_mkSecretOpt___unbox", "l_mkSecretPair___unbox",
    "l_mkSecretKey1Pair___unbox", "l_mkSecretKey1Opt___unbox", "l_mkSecretKey1Gen___unbox",
    "secretLoopPair___unbox"
  ] do
    if cCode.contains fn then
      throwError s!"unexpected plain-struct unboxed symbol `{fn}` in generated C"
