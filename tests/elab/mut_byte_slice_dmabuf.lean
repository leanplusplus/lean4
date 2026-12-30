import Init.Data.MutByteSlice
import Init.Data.DmaBuf

/-!
Positive and negative compile-time uniqueness tests for `MutByteSlice` and `@* DmaBuf`.
-/

/-- Positive: valid RX↔TX DMA buffer swap with in-place header mutation via `asSlice`. -/
@[noinline] def rewritePacket (pkt : @& MutByteSlice) (newSrcIp : UInt32) (newPort : UInt16) : BaseIO Bool := do
  let ethType ← pkt.getU16BE 12
  if ethType != 0x0800 then
    return false
  let _oldIp ← pkt.getU32BE 26
  pkt.setU32BE 26 newSrcIp
  pkt.setU16BE 34 newPort
  if pkt.size < 60 then
    pkt.zeroRange pkt.size (60 - pkt.size)
  return true

@[noinline] def swapTxSlot (txRingPa : UInt64) (slot : UInt32) (srcBuf : @* DmaBuf) : BaseIO (@* DmaBuf) := do
  let ring := MutByteSlice.fromRawAddr txRingPa 1024
  let oldPa ← ring.getU64LE (slot * 8)
  ring.setU64LE (slot * 8) srcBuf.intoPa
  DmaBuf.fromPa oldPa

@[noinline] def refillRxSlot (rxRingPa : UInt64) (slot : UInt32) (buf : @* DmaBuf) : BaseIO Unit := do
  let ring := MutByteSlice.fromRawAddr rxRingPa 1024
  ring.setU64LE (slot * 8) buf.intoPa

/-- Positive: full RX dequeue -> borrow `asSlice` -> rewrite -> RX↔TX swap -> RX refill. -/
def rxTxStep (rxRingPa txRingPa : UInt64) (slot : UInt32) (pktLen : UInt32) : BaseIO Bool := do
  let rxRing := MutByteSlice.fromRawAddr rxRingPa 1024
  let rxPa ← rxRing.getU64LE (slot * 8)
  let srcBuf ← DmaBuf.fromPa rxPa
  let pkt := srcBuf.asSlice pktLen
  let matched ← rewritePacket pkt 0x0A000001 12345
  if matched then
    let replBuf ← swapTxSlot txRingPa slot srcBuf
    refillRxSlot rxRingPa slot replBuf
    return true
  else
    refillRxSlot rxRingPa slot srcBuf
    return false

/-- Positive: borrowing `pa` and `asSlice` before consuming with `intoPa` is allowed. -/
def borrowThenConsume (pa : UInt64) : BaseIO UInt64 := do
  let buf ← DmaBuf.fromPa pa
  let p1 := buf.pa
  let s := buf.asSlice 64
  let _ ← s.getU8 0
  let p2 := buf.intoPa
  return p1 + p2

/-! Negative 1: double-consume (`intoPa` called twice on the same `@* DmaBuf`). -/
/--
error: `DmaBuf.intoPa` needs `b` unique (`@*`), but in `badDoubleConsume` the value passed may have another reference

Note: `DmaBuf.intoPa` is named 2 times in this declaration, and the compiled code does not say which of them this is. The first is shown.
-/
#guard_msgs in
def badDoubleConsume (pa : UInt64) : BaseIO UInt64 := do
  let buf ← DmaBuf.fromPa pa
  let a := buf.intoPa
  let b := buf.intoPa
  return a + b

/-! Negative 2: use-after-consume (`pa` called after `intoPa`). -/
/--
error: `DmaBuf.intoPa` needs `b` unique (`@*`), but in `badUseAfterConsume` the value passed may have another reference
-/
#guard_msgs in
def badUseAfterConsume (pa : UInt64) : BaseIO UInt64 := do
  let buf ← DmaBuf.fromPa pa
  let a := buf.intoPa
  let b := buf.pa
  return a + b

/-! Negative 3: `asSlice` called after `intoPa`. -/
/--
error: `DmaBuf.intoPa` needs `b` unique (`@*`), but in `badSliceAfterConsume` the value passed may have another reference
-/
#guard_msgs in
def badSliceAfterConsume (pa : UInt64) : BaseIO UInt64 := do
  let buf ← DmaBuf.fromPa pa
  let a := buf.intoPa
  let s := buf.asSlice 64
  let b ← s.getU8 0
  return a + b.toUInt64

/-! Negative 4: aliasing the same `@* DmaBuf` into two `@*` parameters. -/
@[noinline] def consumeTwo (a : @* DmaBuf) (b : @* DmaBuf) : UInt64 :=
  a.intoPa + b.intoPa

/--
error: `consumeTwo` needs `a` unique (`@*`), but in `badAlias` the value passed may have another reference
---
error: `consumeTwo` needs `b` unique (`@*`), but in `badAlias` the value passed may have another reference
-/
#guard_msgs in
def badAlias (pa : UInt64) : BaseIO UInt64 := do
  let buf ← DmaBuf.fromPa pa
  return consumeTwo buf buf

/-! Negative 5: consuming a non-unique (unannotated) `DmaBuf` parameter. -/
/--
error: `DmaBuf.intoPa` needs `b` unique (`@*`), but in `badNonUniqueParam` the value passed may have another reference
-/
#guard_msgs in
def badNonUniqueParam (buf : DmaBuf) : UInt64 :=
  buf.intoPa

/-! Negative 6: double-use across RX↔TX swap (reusing `srcBuf` for RX refill instead of `replBuf`). -/
/--
error: `swapTxSlot` needs `srcBuf` unique (`@*`), but in `badRxTxReuse` the value passed may have another reference
-/
#guard_msgs in
def badRxTxReuse (rxRingPa txRingPa : UInt64) (slot : UInt32) : BaseIO Unit := do
  let rxRing := MutByteSlice.fromRawAddr rxRingPa 1024
  let rxPa ← rxRing.getU64LE (slot * 8)
  let srcBuf ← DmaBuf.fromPa rxPa
  let _replBuf ← swapTxSlot txRingPa slot srcBuf
  refillRxSlot rxRingPa slot srcBuf
