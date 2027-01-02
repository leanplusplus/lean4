import Init.Data.MutByteSlice
import Init.Data.DmaBuf

/-!
Tests for linear `@* DmaBuf` `let mut` across branches/`break` and `OwnershipCheck` scaling
when loops carry both a container (`Array`) and `@*` handles.
-/

@[noinline] def swapTx (txSlotPa : UInt64) (src : @* DmaBuf) : BaseIO (@* DmaBuf) := do
  let slot := MutByteSlice.fromRawAddr txSlotPa 8
  let old ← slot.getU64LE 0
  slot.setU64LE 0 src.intoPa
  DmaBuf.fromPa old

@[noinline] def refillRx (rxSlotPa : UInt64) (buf : @* DmaBuf) : BaseIO Unit := do
  let slot := MutByteSlice.fromRawAddr rxSlotPa 8
  slot.setU64LE 0 buf.intoPa

-- Case A: `let mut refill : @* DmaBuf` conditionally swapped across `if`/`else`
def caseA_condSwap (rxSlotPa txSlotPa : UInt64) (doSwap : Bool) : BaseIO Unit := do
  let rxPa ← (MutByteSlice.fromRawAddr rxSlotPa 8).getU64LE 0
  let srcBuf ← DmaBuf.fromPa rxPa
  let mut refill : @* DmaBuf := srcBuf
  if doSwap then
    refill ← swapTx txSlotPa refill
  refillRx rxSlotPa refill

-- Case B: multi-branch `if`/`else if`/`else` inside `for` loop with early `break` + `let mut refill`
def caseB_loopBranchBreak (rxBase txBase : UInt64) (burst : Nat) : BaseIO UInt64 := do
  let mut sent : UInt64 := 0
  for i in [:burst] do
    let rxSlotPa := rxBase + i.toUInt64 * 8
    let rxPa ← (MutByteSlice.fromRawAddr rxSlotPa 8).getU64LE 0
    if rxPa == 0 then break
    let srcBuf ← DmaBuf.fromPa rxPa
    let mut refill : @* DmaBuf := srcBuf
    let pkt := refill.asSlice 64
    let tag ← pkt.getU8 0
    if tag == 1 then
      let repl ← swapTx (txBase + i.toUInt64 * 8) refill
      refill := repl
      sent := sent + 1
    else if tag == 2 then
      let repl ← swapTx (txBase + (i.toUInt64 + 1) * 8) refill
      refill := repl
      sent := sent + 2
    else if tag == 3 then
      refillRx rxSlotPa refill
      break
    refillRx rxSlotPa refill
  return sent

structure PortState where
  rxCur : UInt32
  txTail : UInt32
  pkts : UInt64
  bytes : UInt64
  deriving Inhabited

-- Case C (10+ branch `for` loop carrying BOTH `Array PortState` AND `@* DmaBuf` swaps)
-- is currently tracked separately for Claude's `Uniqueness/Check.lean` follow-up
-- (standalone reproducer: `unique_let_mut_branch_case_c.lean`), because without the
-- dropped `Uniqueness/*` hunk it fails with `ownership [E0003]`.
/-
def caseC_arrayAndDmaLoop (ports : Array PortState) (rxBase txBase : UInt64) (burst : Nat) :
    BaseIO (Array PortState) := do
  let mut ps := ports
  for i in [:burst] do
    if h : 0 < ps.size then
      let p0 := ps[0]
      let rxSlotPa := rxBase + p0.rxCur.toUInt64 * 8
      let rxPa ← (MutByteSlice.fromRawAddr rxSlotPa 8).getU64LE 0
      if rxPa == 0 then break
      let tag ← (MutByteSlice.fromRawAddr rxPa 64).getU8 0
      if tag == 0 then break
      if tag == 1 then break
      if tag == 2 then break
      if tag == 3 then break
      if tag == 4 then break
      if tag == 5 then
        let srcBuf ← DmaBuf.fromPa rxPa
        let mut refill : @* DmaBuf := srcBuf
        if i % 2 == 0 then
          refill ← swapTx (txBase + p0.txTail.toUInt64 * 8) refill
        refillRx rxSlotPa refill
        ps := ps.set 0 { p0 with rxCur := p0.rxCur + 1, txTail := p0.txTail + 1, pkts := p0.pkts + 1 } h
      else if tag == 6 then
        let srcBuf ← DmaBuf.fromPa rxPa
        let repl ← swapTx (txBase + p0.txTail.toUInt64 * 8) srcBuf
        refillRx rxSlotPa repl
        ps := ps.set 0 { p0 with rxCur := p0.rxCur + 1, bytes := p0.bytes + 64 } h
      else if tag == 7 then
        let srcBuf ← DmaBuf.fromPa rxPa
        refillRx rxSlotPa srcBuf
        ps := ps.set 0 { p0 with rxCur := p0.rxCur + 1 } h
      else if tag == 8 then
        let srcBuf ← DmaBuf.fromPa rxPa
        refillRx rxSlotPa srcBuf
      else
        let _ := i
        break
  return ps
-/

-- Case D (negative): double-consume of `let mut refill : @* DmaBuf` must be rejected
/--
error: `refillRx` needs `buf` unique (`@*`), but in `caseD_badDoubleConsume` the value passed may have another reference
-/
#guard_msgs (substring := true) in
def caseD_badDoubleConsume (rxSlotPa txSlotPa : UInt64) (doSwap : Bool) : BaseIO Unit := do
  let rxPa ← (MutByteSlice.fromRawAddr rxSlotPa 8).getU64LE 0
  let srcBuf ← DmaBuf.fromPa rxPa
  let mut refill : @* DmaBuf := srcBuf
  if doSwap then
    refill ← swapTx txSlotPa refill
  refillRx rxSlotPa refill
  refillRx rxSlotPa refill
