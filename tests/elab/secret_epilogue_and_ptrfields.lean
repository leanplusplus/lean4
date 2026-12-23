import Lean.Compiler.LCNF.EmitC
import Lean.Compiler.BinCheck.Manifest
import Lean.Data.Json

/-!
Tests for issues #9 and #10 compiler emission & manifest contracts:
1. Per-function x86-64 epilogue frame-wipe macro (`LEAN_SECRET_WIPE_FRAME` + `LEAN_SECRET_NO_SSP_ATTR`)
   is emitted for every `@[secret]` function.
2. Container `@[secret]` structs holding child `@[secret]` struct pointers emit `ptrFields` in
   `.secret.json` `objShapes` (and pure scalar structs omit `ptrFields`).
3. `@[secret]` functions returning a `@[secret]` struct object emit `retIsObjPtr: true` in
   `.secret.json` (and scalar-returning functions omit `retIsObjPtr`).
4. `lean-bincheck`'s `parseManifest` accepts the emitted manifest and `mergeIcfSpecs` computes
   the sound union of ICF-folded alias specs.
-/

namespace SecretEpilogueAndPtrFieldsTest

@[secret]
structure InnerFe where
  a0 : UInt64
  a1 : UInt64
  a2 : UInt64
  a3 : UInt64

@[secret]
structure OuterPair where
  left  : InnerFe
  right : InnerFe
  tag   : UInt64

/-- Multi-ctor `@[secret]` inductive (may carry tagged-scalar representation): NOT guaranteed heap ptr! -/
@[secret]
inductive TaggedSecret where
  | empty
  | one (x : InnerFe)

/-- Container holding a multi-ctor `@[secret]` field: must emit `ptrFields = 0` (fail closed!). -/
@[secret]
structure PairWithTagged where
  left   : InnerFe
  tagged : TaggedSecret

@[noinline, secret]
def mixPair (p : @& OuterPair) : UInt64 :=
  let v := (p.left.a0 ^^^ p.right.a0) + (p.left.a1 ^^^ p.right.a1) + p.tag
  declassify% "mix" v

@[noinline, secret]
def mkInner (x y : UInt64) : @* InnerFe :=
  ⟨x, y, x ^^^ y, x + y⟩

@[noinline, secret]
def inspectTaggedContainer (p : @& PairWithTagged) : UInt64 :=
  declassify% "t" p.left.a0

@[noinline, secret]
def retOptionSecret (flag : @pub Bool) (x y : UInt64) : Option (@* InnerFe) :=
  if flag then some ⟨x, y, x ^^^ y, x + y⟩ else none

@[noinline, secret]
def retTaggedSecret (flag : @pub Bool) (x y : UInt64) : @* TaggedSecret :=
  if flag then .one ⟨x, y, x ^^^ y, x + y⟩ else .empty

@[noinline, secret]
def retNatSecret (x : UInt64) : Nat :=
  (declassify% "n" x).toNat

private def hasSubstr (haystack needle : String) : Bool :=
  (haystack.splitOn needle).length > 1

open Lean Lean.Compiler.LCNF Lean.Compiler.BinCheck.Manifest in
#eval show CoreM Unit from do
  let decls := #[``mixPair, ``mkInner, ``inspectTaggedContainer, ``retOptionSecret, ``retTaggedSecret, ``retNatSecret]
  let (cCode, some manifestStr) ← emitCWithManifestForDecls `SecretEpilogueTest decls (emitManifest := true)
    | throwError "expected .secret.json manifest"

  -- 1. C preamble defines LEAN_SECRET_NO_SSP_ATTR (with noinline) and LEAN_SECRET_WIPE_FRAME scalar DOIT wipe loop
  assert! hasSubstr cCode "define LEAN_SECRET_NO_SSP_ATTR __attribute__((noinline"
  assert! hasSubstr cCode "#define LEAN_SECRET_WIPE_FRAME("
  assert! hasSubstr cCode "LEAN_SECRET_WIPE_FRAME("
  assert! hasSubstr cCode "LEAN_SECRET_NO_SSP_ATTR LEAN_EXPORT"

  -- 2. Manifest parses cleanly with lean-bincheck's fail-closed parser
  let parsed ← IO.ofExcept (parseManifest manifestStr .x86_64)
  let findS (sub : String) : CoreM SymbolSpec := do
    match parsed.symbols.find? (fun s => (s.symbol.splitOn sub).length > 1) with
    | some s => pure s
    | none   => throwError s!"{sub} missing from manifest:\n{manifestStr}"

  let mixSpec ← findS "mixPair"
  let mkSpec ← findS "mkInner"
  let taggedContSpec ← findS "inspectTaggedContainer"
  let retOptSpec ← findS "retOptionSecret"
  let retTagSpec ← findS "retTaggedSecret"
  let retNatSpec ← findS "retNatSecret"

  -- OuterPair has 2 guaranteed heap-pointer fields (left, right : InnerFe) before scalar tag
  assert! mixSpec.objShapes.length == 1
  assert! mixSpec.objShapes[0]!.ptrFields == 2
  assert! !mixSpec.retIsObjPtr

  -- mkInner returns a guaranteed heap-pointer-only single-ctor InnerFe
  assert! mkSpec.retIsObjPtr
  assert! mkSpec.objShapes.isEmpty

  -- NEGATIVE CONTROLS: PairWithTagged has multi-ctor TaggedSecret in m_objs -> ptrFields MUST be 0!
  assert! taggedContSpec.objShapes.length == 1
  assert! taggedContSpec.objShapes[0]!.ptrFields == 0

  -- NEGATIVE CONTROLS: Option / multi-ctor TaggedSecret / Nat returns may be tagged scalars -> retIsObjPtr MUST be false!
  assert! !retOptSpec.retIsObjPtr
  assert! !retTagSpec.retIsObjPtr
  assert! !retNatSpec.retIsObjPtr

  -- 3. ICF union merges secretRegs, objShapes (conservative min ptrFields), max expectWipeBytes
  let a : SymbolSpec := {
    symbol := "icf_a", secretRegs := ["arg0"], pubRegs := ["arg1"],
    objShapes := [{ reg := "arg2", ptrFields := 3 }], expectWipeBytes := 0
  }
  let b : SymbolSpec := {
    symbol := "icf_b", secretRegs := ["arg1"], pubRegs := ["arg0"],
    objShapes := [{ reg := "arg2", ptrFields := 1 }], expectWipeBytes := 32
  }
  let merged := mergeIcfSpecs .arm64 "icf_a" [a, b]
  assert! merged.secretRegs == ["x0", "x1"]
  assert! merged.pubRegs.isEmpty
  assert! merged.objShapes == [{ reg := "x2", ptrFields := 1 }]
  assert! merged.expectWipeBytes == 32

end SecretEpilogueAndPtrFieldsTest
