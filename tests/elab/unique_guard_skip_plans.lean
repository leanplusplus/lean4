import Lean.Compiler.LCNF.EmitC
import Lean.Compiler.ValueTypeAttr
import Lean.Compiler.ZeroAllocAttr
import Init.Data.FixedArray

/-!
Tests for `EmitC.lean` `exclusiveGuardTarget?` skip across all three plan kinds
(`vtPlan.virtVars`, `faPlan.arrayVars`, `faPlan.structGetVars`), pairing:
1. A non-escaping plan-lowered path asserting zero `lean_ctor_ensure_exclusive(`.
2. A stored-then-passed-to-`@*` path verifying clean backoff/correctness.

Note: `UnboxScalars.usesNonEscaping` (`vtPlan.virtVars`), `EmitC.analyzeFixedArrays`'s `okUses`
(`faPlan.arrayVars`), and `okGetUses` (`faPlan.structGetVars`) also reject `.isShared` / escaping
uses during plan analysis, so the guard skip in `EmitC.emitLetDecl` acts as a defensive check.
-/

@[value_type]
structure Mac48 where
  lo : UInt32
  hi : UInt16
  deriving BEq, Repr, Inhabited

structure MacHolder where
  m : Mac48
  tag : UInt32

@[value_type]
structure TxCursor where
  tail : UInt32
  pkts : UInt64
  deriving BEq, Repr, Inhabited

structure FaHolder where
  arr : FixedArray UInt32 8

-- 1. `vtPlan.virtVars`
@[noinline]
def bumpMac (m : @* Mac48) : @* Mac48 :=
  { m with lo := m.lo + 1 }

@[noinline]
def macStoredThenUnique (lo : UInt32) (hi : UInt16) : Mac48 :=
  let h : MacHolder := { m := { lo, hi }, tag := 7 }
  bumpMac h.m

@[zero_alloc, noinline]
def macVirtChecksum (m : Mac48) : UInt64 :=
  let loc : Mac48 := { lo := m.lo + 2, hi := m.hi }
  loc.lo.toUInt64 + loc.hi.toUInt64

-- 2. `faPlan.arrayVars`
@[noinline]
def faStoredThenUnique (n : UInt32) : UInt32 :=
  let h : FaHolder := { arr := FixedArray.replicate 8 (0 : UInt32) }
  let a := h.arr.setU32 0 (n + 5)
  a.getU32 0

@[zero_alloc, noinline]
def faArrayLowered (n : UInt32) : UInt64 :=
  let a := FixedArray.replicate 8 (0 : UInt32)
  let a := a.setU32 0 (n + 1)
  let a := a.setU32 2 (n * 3)
  (a.getU32 0 + a.getU32 2).toUInt64

-- 3. `faPlan.structGetVars`
@[noinline]
def bumpCursor (c : @* TxCursor) : @* TxCursor :=
  { c with tail := c.tail + 1 }

@[noinline]
def faStructStoredThenUnique (n : UInt32) : UInt64 :=
  let a := FixedArray.replicate 8 ({ tail := 0, pkts := 0 } : TxCursor)
  let a := a.setU32 0 { tail := 3, pkts := n.toUInt64 }
  let raw := a.getU32 0
  let c := bumpCursor { tail := raw.tail + 1, pkts := raw.pkts }
  c.tail.toUInt64 + c.pkts

@[zero_alloc, noinline]
def faStructLowered (n : UInt32) : UInt64 :=
  let a := FixedArray.replicate 8 ({ tail := 0, pkts := 0 } : TxCursor)
  let a := a.setU32 0 { tail := 1, pkts := n.toUInt64 }
  let a := a.setU32 3 { tail := 2, pkts := n.toUInt64 * 4 }
  (a.getU32 0).pkts + (a.getU32 3).pkts

private def extractFnBody (cCode : String) (sigPrefix : String) : Option String :=
  let parts := cCode.splitOn sigPrefix
  Id.run do
    for part in parts.drop 1 do
      let lineEnd := (part.splitOn "\n").headD ""
      if !lineEnd.endsWith ";" then
        return some ((part.splitOn "\nLEAN_EXPORT ")[0]!)
    return none

#eval open Lean Lean.Compiler.LCNF in show CoreM Unit from do
  let cCode ← emitCForDecls `UniqueGuardSkipPlans (← getLocalImpureDecls)
  for (sig, expectPat) in [
    ("l_macVirtChecksum___unbox(", "l_macVirtChecksum___unbox("),
    ("l_faArrayLowered(", "_fa_0[8]"),
    ("l_faStructLowered(", "_fag_0")
  ] do
    let some body := extractFnBody cCode sig
      | throwError s!"missing generated C definition for `{sig}`"
    if body.contains "lean_ctor_ensure_exclusive(" then
      throwError s!"unexpected `lean_ctor_ensure_exclusive(` in `{sig}`:\n{body}"
    if !cCode.contains expectPat then
      throwError s!"expected `{expectPat}` in emitted C"

#eval show IO Unit from do
  assert! macStoredThenUnique 10 3 == { lo := 11, hi := 3 }
  assert! macVirtChecksum { lo := 10, hi := 3 } == 15
  assert! faStoredThenUnique 7 == 12
  assert! faArrayLowered 10 == 41
  assert! faStructStoredThenUnique 7 == 12
  assert! faStructLowered 7 == 35

-- 4. Round 2 point 3: one test per plan kind where the value is stored somewhere (kept alive)
--    AND passed directly to a `@*` parameter. The uniqueness checker rejects all three; even
--    under `compiler.unique.keepRejected true`, each plan backs off cleanly (no `_vt_`/`_fa_`/`_fag_`),
--    so the `lean_ctor_ensure_exclusive` guard is preserved and the stored copy is never mutated.
section StoredAliasToUnique
set_option compiler.unique.keepRejected true

/--
error: `bumpMac` needs `m` unique (`@*`), but in `macStoredAliasThenUnique` the value passed may have another reference
-/
#guard_msgs in
@[noinline]
def macStoredAliasThenUnique (lo : UInt32) (hi : UInt16) : Mac48 × Mac48 :=
  let m : Mac48 := { lo, hi }
  let h : MacHolder := { m, tag := 7 }
  let m2 := bumpMac m
  (m2, h.m)

/--
error: `FixedArray.setU32` needs `a` unique (`@*`), but in `faStoredAliasThenUnique` the value passed may have another reference
-/
#guard_msgs in
@[noinline]
def faStoredAliasThenUnique (n : UInt32) : UInt32 × UInt32 :=
  let a := FixedArray.replicate 8 (0 : UInt32)
  let h : FaHolder := { arr := a }
  let a2 := a.setU32 0 (n + 5)
  (a2.getU32 0, h.arr.getU32 0)

/--
error: `bumpCursor` needs `c` unique (`@*`), but in `faStructGetThenUnique` the value passed may have another reference
-/
#guard_msgs in
@[noinline]
def faStructGetThenUnique (n : UInt32) : UInt64 × UInt64 :=
  let a := FixedArray.replicate 8 ({ tail := 0, pkts := 0 } : TxCursor)
  let a := a.setU32 0 { tail := 3, pkts := n.toUInt64 }
  let raw := a.getU32 0
  let c := bumpCursor raw
  (c.tail.toUInt64 + c.pkts, (a.getU32 0).tail.toUInt64 + (a.getU32 0).pkts)

#eval open Lean Lean.Compiler.LCNF in show CoreM Unit from do
  let cCode ← emitCForDecls `UniqueGuardSkipPlansBackoff (← getLocalImpureDecls)
  for (sig, forbidden) in [
    ("l_macStoredAliasThenUnique(", "_vt_"),
    ("l_faStoredAliasThenUnique(", "_fa_"),
    ("l_faStructGetThenUnique(", "_fag_")
  ] do
    let some body := extractFnBody cCode sig
      | throwError s!"missing generated C definition for `{sig}`"
    if body.contains forbidden then
      throwError s!"unsafe lowering `{forbidden}` in `{sig}` despite stored alias:\n{body}"

#eval show IO Unit from do
  let (m2, m1) := macStoredAliasThenUnique 10 3
  assert! m2 == { lo := 11, hi := 3 } && m1 == { lo := 10, hi := 3 }
  let (v2, v1) := faStoredAliasThenUnique 7
  assert! v2 == 12 && v1 == 0
  let (c2, c1) := faStructGetThenUnique 7
  assert! c2 == 11 && c1 == 10

end StoredAliasToUnique
