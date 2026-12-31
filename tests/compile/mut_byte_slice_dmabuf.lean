import Init.Data.MutByteSlice
import Init.Data.DmaBuf

/-!
Compile + runtime + C-IR zero-alloc audit test for `Init.Data.MutByteSlice` and `@* DmaBuf`.
-/

/-- Test-only helper to get the backing pointer of a `ByteArray`. -/
@[extern c inline "((uint64_t)(uintptr_t)lean_sarray_cptr(#1))"]
opaque byteArrayPtr (b : @& ByteArray) : BaseIO UInt64

@[noinline]
def rewritePacket (pkt : @& MutByteSlice) (newSrcIp : UInt32) (newPort : UInt16) : BaseIO Bool := do
  let ethType ← pkt.getU16BE 12
  if ethType != 0x0800 then
    return false
  let _oldIp ← pkt.getU32BE 26
  pkt.setU32BE 26 newSrcIp
  pkt.setU16BE 34 newPort
  if pkt.size < 60 then
    pkt.zeroRange pkt.size (60 - pkt.size)
  return true

@[export lean_test_mbs_swap_tx, noinline]
def swapTxSlot (txRingPa : UInt64) (slot : UInt32) (srcBuf : @* DmaBuf) : BaseIO (@* DmaBuf) := do
  let ring := MutByteSlice.fromRawAddr txRingPa 1024
  let oldPa ← ring.getU64LE (slot * 8)
  ring.setU64LE (slot * 8) srcBuf.intoPa
  DmaBuf.fromPa oldPa

@[export lean_test_mbs_refill_rx, noinline]
def refillRxSlot (rxRingPa : UInt64) (slot : UInt32) (buf : @* DmaBuf) : BaseIO Unit := do
  let ring := MutByteSlice.fromRawAddr rxRingPa 1024
  ring.setU64LE (slot * 8) buf.intoPa

@[export lean_test_mbs_rx_tx_step, noinline]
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

@[export lean_test_mbs_rx_tx_loop, noinline]
partial def rxTxLoop (rxRingPa txRingPa : UInt64) (n : UInt32) (pktLen : UInt32) (acc : UInt32) : BaseIO UInt32 := do
  if n == 0 then
    return acc
  else
    let ok ← rxTxStep rxRingPa txRingPa 0 pktLen
    rxTxLoop rxRingPa txRingPa (n - 1) pktLen (if ok then acc + 1 else acc)

@[noinline]
def testAllOps (s : @& MutByteSlice) : BaseIO UInt64 := do
  s.setU8 0 0xAB
  s.setU16LE 2 0x1234
  s.setU16BE 4 0x1234
  s.setU32LE 8 0x11223344
  s.setU32BE 12 0x11223344
  s.setU64LE 16 0x0102030405060708
  s.setU64BE 24 0x0102030405060708
  let a ← s.getU8 0
  let b ← s.getU16LE 2
  let c ← s.getU16BE 4
  let d ← s.getU32LE 8
  let e ← s.getU32BE 12
  let f ← s.getU64LE 16
  let g ← s.getU64BE 24
  return a.toUInt64 + b.toUInt64 + c.toUInt64 + d.toUInt64 + e.toUInt64 + f + g

def main : IO Unit := do
  -- 1. Test all 14 BE/LE loads & stores + endianness cross-check + OOB safety
  let buf := ByteArray.mk (Array.replicate 64 0xFF)
  let ptr ← byteArrayPtr buf
  let s := MutByteSlice.fromRawAddr ptr 64
  let sum ← testAllOps s
  let beHi ← s.getU8 4
  let beLo ← s.getU8 5
  let leLo ← s.getU8 2
  let leHi ← s.getU8 3
  -- Out-of-bounds & UInt32-overflow safety
  let oob1 ← s.getU8 64
  let oob2 ← s.getU16BE 63
  let oob3 ← s.getU32LE 61
  let oob4 ← s.getU64BE 57
  let oobOv ← s.getU32BE 0xFFFFFFFF
  s.setU64BE 60 0xDEADBEEFCAFEBABE
  s.setU32LE 0xFFFFFFFF 0x12345678
  let untouched ← s.getU8 63
  IO.println s!"ops={sum} be=({beHi},{beLo}) le=({leLo},{leHi}) oob=({oob1},{oob2},{oob3},{oob4},{oobOv}) untouched={untouched}"

  -- 2. Test zeroRange (in-bounds 8B+1B path, clamping, and OOB no-op)
  s.zeroRange 40 13
  let before ← s.getU8 39
  let z0 ← s.getU8 40
  let z12 ← s.getU8 52
  let after ← s.getU8 53
  s.zeroRange 60 100
  let z63 ← s.getU8 63
  s.zeroRange 64 10
  IO.println s!"zero=({before},{z0},{z12},{after},{z63})"

  -- 3. Test DmaBuf RX<->TX swap + in-place packet rewrite
  let rxRing := ByteArray.mk (Array.replicate 64 0)
  let txRing := ByteArray.mk (Array.replicate 64 0)
  let pktA := ByteArray.mk (Array.replicate 64 0)
  let pktB := ByteArray.mk (Array.replicate 64 0)
  let rxRingPa ← byteArrayPtr rxRing
  let txRingPa ← byteArrayPtr txRing
  let pktAPa ← byteArrayPtr pktA
  let pktBPa ← byteArrayPtr pktB
  let sA := MutByteSlice.fromRawAddr pktAPa 64
  sA.setU16BE 12 0x0800
  sA.setU32BE 26 0xC0A80102
  sA.setU16BE 34 8080
  let sRxRing := MutByteSlice.fromRawAddr rxRingPa 64
  let sTxRing := MutByteSlice.fromRawAddr txRingPa 64
  sRxRing.setU64LE 0 pktAPa
  sTxRing.setU64LE 0 pktBPa
  let matched ← rxTxStep rxRingPa txRingPa 0 64
  let newRxPa ← sRxRing.getU64LE 0
  let newTxPa ← sTxRing.getU64LE 0
  let newIp ← sA.getU32BE 26
  let newPort ← sA.getU16BE 34
  IO.println s!"swap matched={matched} rxSwapped={newRxPa == pktBPa} txSwapped={newTxPa == pktAPa} ip={newIp} port={newPort}"
