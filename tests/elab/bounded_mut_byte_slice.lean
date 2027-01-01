import Lean.Compiler.LCNF.EmitC
import Lean.Compiler.ZeroAllocAttr
import Init.Data.MutByteSlice

/-!
Tests for proof-erased `BoundedMutByteSlice`:
- Single dominating `if h : 54 ≤ pkt.size` guard unlocks unchecked inline loads/stores
- Out-of-bounds offset fails at compile time
- Generated C contains zero per-access length comparisons
-/

@[zero_alloc, noinline]
def rewriteEthIpv4Tcp (pkt : @& MutByteSlice) (newSrcIp : UInt32) (newPort : UInt16) : BaseIO Bool := do
  if h : 54 ≤ pkt.size then
    let b := pkt.assumeAtLeast 54 h
    let ethType ← b.getU16BE 12
    if ethType != 0x0800 then return false
    let _oldSrc ← b.getU32BE 26
    let _oldDst ← b.getU32BE 30
    b.setU32BE 26 newSrcIp
    b.setU16BE 34 newPort
    b.setU16BE 50 0x1234
    return true
  return false

/--
error: could not synthesize default value for parameter '_h' using tactics
---
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  c ≥ 0
  a ≥ 0
  a - c ≥ -3
where
 a := ↑(UInt32.toNat 40)
 c := ↑(UInt32.toNat 42)
-/
#guard_msgs in
def badOutOfBounds (pkt : @& MutByteSlice) : BaseIO UInt32 := do
  if h : 42 ≤ pkt.size then
    let b := pkt.assumeAtLeast 42 h
    b.getU32BE 40
  else
    return 0

#eval open Lean Lean.Compiler.LCNF in show CoreM Unit from do
  let allDecls ← getLocalImpureDecls
  let cCode ← emitCForDecls `BoundedMutByteSliceTest allDecls
  -- Extract body of l_rewriteEthIpv4Tcp
  let parts := cCode.splitOn "l_rewriteEthIpv4Tcp("
  let some body := parts.drop 1 |>.find? (fun p => !((p.splitOn "\n").headD "").endsWith ";")
    | throwError "missing l_rewriteEthIpv4Tcp definition"
  let body := (body.splitOn "\nLEAN_EXPORT ")[0]!
  -- Single dominating check against 54U; zero `uint32_t_dec_le` checks for +2/+4 offsets
  let nCmp := (body.splitOn "lean_uint32_dec_le").length - 1
  if nCmp > 1 then
    throwError s!"expected at most 1 length check in rewriteEthIpv4Tcp, got {nCmp}:\n{body}"
  let nU64Cmp := (body.splitOn "lean_uint64_dec_le").length - 1
  if nU64Cmp != 0 then
    throwError s!"expected 0 per-access uint64 bounds checks in rewriteEthIpv4Tcp, got {nU64Cmp}:\n{body}"

/--
error: invalid {...} notation, constructor for `BoundedMutByteSlice` is marked as private
-/
#guard_msgs in
def badForge : BoundedMutByteSlice 64 := { ptr := 0x10 }
