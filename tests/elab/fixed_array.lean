import Init.Data.FixedArray
import Lean.Compiler.ValueTypeAttr
import Lean.Compiler.ZeroAllocAttr
import Lean.Compiler.LCNF.EmitC

/-!
Tests for `FixedArray α N` stack-mutable inline array lowering in `EmitC`.
-/

@[value_type]
structure TxCursor where
  tail : UInt32
  pkts : UInt64
  deriving BEq, Repr, Inhabited

-- Note: interleaved `getU32` before `setU32` is tracked separately for Claude's
-- `Uniqueness/Lend.lean` follow-up (`fixed_array_redarg_lend.lean`) because
-- `ReduceArity` renames `FixedArray.getU32` to `FixedArray.getU32._redArg`.
@[zero_alloc, noinline]
def faScalarStraight (n : UInt32) : UInt64 :=
  let a := FixedArray.replicate 8 (0 : UInt32)
  let a := a.setU32 0 (n + 1)
  let a := a.setU32 3 (n * 2)
  let a := a.setU32 7 5
  (a.getU32 0 + a.getU32 3 + a.getU32 7).toUInt64

@[zero_alloc, noinline]
def faStructStraight (n : UInt32) : UInt64 :=
  let a := FixedArray.replicate 8 ({ tail := 0, pkts := 0 } : TxCursor)
  let a := a.setU32 0 { tail := 1, pkts := n.toUInt64 }
  let a := a.setU32 3 { tail := 2, pkts := n.toUInt64 * 3 }
  (a.getU32 0).pkts + (a.getU32 3).pkts

#eval open Lean Lean.Compiler.LCNF in show CoreM Unit from do
  let allDecls ← getLocalImpureDecls
  let cCode ← emitCForDecls `FixedArrayTest allDecls
  assert! cCode.contains "_fa_0[8]"
  assert! cCode.contains "l_faScalarStraight("
  assert! cCode.contains "l_faStructStraight("

#eval show IO Unit from do
  assert! faScalarStraight 10 == 36
  assert! faStructStraight 7 == 28
