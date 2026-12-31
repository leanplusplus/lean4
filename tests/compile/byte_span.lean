import Init.Data.ByteSpan

/-!
Compile + runtime + C-IR zero-allocation audit test for `Init.Data.ByteSpan`.
-/

@[noinline]
def decodePacketHeader (b : @& ByteArray) (off len : USize) :
    Option (UInt8 × UInt16 × UInt16 × UInt32 × UInt64 × ByteSpan) := do
  let s : ByteSpan := { off, len }
  let (tag, s)   ← s.readU8? b
  let (le16, s)  ← s.readU16LE? b
  let (be16, s)  ← s.readU16BE? b
  let (be32, s)  ← s.readU32BE? b
  let (be64, s)  ← s.readU64BE? b
  return (tag, le16, be16, be32, be64, s)

@[noinline]
def splitFrame (b : @& ByteArray) (off len : USize) :
    Option (ByteSpan × ByteSpan) := do
  let s := ByteSpan.ofOffLen b off len
  let (hdrLen, rest) ← s.readU16BE? b
  rest.take? hdrLen.toUSize

@[noinline]
def readAllCursors (b : @& ByteArray) (off len : USize) : Option (UInt64 × ByteSpan) := do
  let s : ByteSpan := { off, len }
  let (v8, s)    ← s.readU8? b
  let (v16le, s) ← s.readU16LE? b
  let (v16be, s) ← s.readU16BE? b
  let (v32le, s) ← s.readU32LE? b
  let (v32be, s) ← s.readU32BE? b
  let (v64le, s) ← s.readU64LE? b
  let (v64be, s) ← s.readU64BE? b
  let sum := v8.toUInt64 + v16le.toUInt64 + v16be.toUInt64 +
             v32le.toUInt64 + v32be.toUInt64 + v64le + v64be
  return (sum, s)

@[noinline]
def readAllAtCursors (b : @& ByteArray) (off len : USize) : Option (UInt64 × USize) := do
  let s : ByteSpan := { off, len }
  let (v8, p)    ← s.readU8At? b 0
  let (v16le, p) ← s.readU16LEAt? b p
  let (v16be, p) ← s.readU16BEAt? b p
  let (v32le, p) ← s.readU32LEAt? b p
  let (v32be, p) ← s.readU32BEAt? b p
  let (v64le, p) ← s.readU64LEAt? b p
  let (v64be, p) ← s.readU64BEAt? b p
  let sum := v8.toUInt64 + v16le.toUInt64 + v16be.toUInt64 +
             v32le.toUInt64 + v32be.toUInt64 + v64le + v64be
  return (sum, p)

@[noinline]
def sumLe32Loop (b : @& ByteArray) (off len : USize) : UInt64 := Id.run do
  let s : ByteSpan := { off, len }
  let mut pos : USize := 0
  let mut acc : UInt64 := 0
  while (4 : USize) ≤ s.len && pos ≤ s.len - 4 do
    match s.readU32LEAt? b pos with
    | some (w, nextPos) =>
      acc := acc + w.toUInt64
      pos := nextPos
    | none =>
      pos := s.len
  return acc

structure TlvSummary where
  count : UInt32
  acc : UInt64
  deriving BEq, Repr

@[noinline]
def decodeTlvLoop (b : @& ByteArray) (off len : USize) : Option TlvSummary := Id.run do
  let s : ByteSpan := { off, len }
  let mut pos : USize := 0
  let mut count : UInt32 := 0
  let mut acc : UInt64 := 0
  while pos < s.len do
    let some (tag, p1) := s.readU8At? b pos | return none
    let some (vlen, p2) := s.readU16BEAt? b p1 | return none
    let step := vlen.toUSize
    if step ≤ s.len && p2 ≤ s.len - step then
      let payload := s.slice p2 step
      acc := acc + tag.toUInt64 * 257 + (payload.getU8 b 0).toUInt64
      count := count + 1
      pos := p2 + step
    else
      return none
  return some { count, acc }

@[noinline]
def spanEqCheck (a b : @& ByteArray) (offA lenA offB lenB : USize) : Bool :=
  let sa : ByteSpan := { off := offA, len := lenA }
  let sb : ByteSpan := { off := offB, len := lenB }
  ByteSpan.eqBytes a sa b sb

private def assertEq [BEq α] [Repr α] (label : String) (actual expected : α) : IO Unit := do
  if actual != expected then
    throw <| IO.userError s!"{label}: expected {reprStr expected}, got {reprStr actual}"

def main : IO Unit := do
  -- 1. Typeclass instances & basic queries
  let defSpan : ByteSpan := default
  assertEq "default==empty" defSpan ByteSpan.empty
  assertEq "empty.isEmpty" ByteSpan.empty.isEmpty true
  assertEq "empty.size" ByteSpan.empty.size 0
  assertEq "empty.endOff" ByteSpan.empty.endOff 0
  if decide (defSpan = { off := 0, len := 0 }) != true then
    throw <| IO.userError "DecidableEq failed"
  if (reprStr ({ off := 3, len := 5 } : ByteSpan)).isEmpty then
    throw <| IO.userError "Repr failed"

  -- 2. Slicing, take/drop/take?, clamping, and USize.max overflow guards
  let raw := ByteArray.mk #[
    0xFF,                                           -- 0: padding
    0x42,                                           -- 1: u8
    0x34, 0x12,                                     -- 2..3: u16le = 0x1234
    0xAB, 0xCD,                                     -- 4..5: u16be = 0xABCD
    0x78, 0x56, 0x34, 0x12,                         -- 6..9: u32le = 0x12345678
    0xDE, 0xAD, 0xBE, 0xEF,                         -- 10..13: u32be = 0xDEADBEEF
    0x08, 0x07, 0x06, 0x05, 0x04, 0x03, 0x02, 0x01, -- 14..21: u64le = 0x0102030405060708
    0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77, 0x88, -- 22..29: u64be = 0x1122334455667788
    0x99, 0xAA                                      -- 30..31: trailer
  ]
  let w := ByteSpan.whole raw
  assertEq "whole.off" w.off 0
  assertEq "whole.len" w.len 32
  assertEq "whole.endOff" w.endOff 32

  let sub := w.slice 1 30
  assertEq "sub" sub { off := 1, len := 30 }
  assertEq "sub.drop" (sub.drop 5) { off := 6, len := 25 }
  assertEq "sub.take" (sub.take 9) { off := 1, len := 9 }
  assertEq "sub.drop_clamp" (sub.drop 100) { off := 31, len := 0 }
  assertEq "sub.take_clamp" (sub.take 100) sub
  assertEq "sub.slice_clamp" (sub.slice 28 10) { off := 29, len := 2 }
  assertEq "sub.slice_past" (sub.slice 50 10) { off := 31, len := 0 }
  assertEq "sub.take?_ok" (sub.take? 4) (some ({ off := 1, len := 4 }, { off := 5, len := 26 }))
  assertEq "sub.take?_oob" (sub.take? 31) none

  let umax : USize := (0 : USize) - 1
  let forged : ByteSpan := { off := umax - 2, len := 10 }
  assertEq "forged.endOff_sat" forged.endOff umax
  assertEq "forged.slice_wrap" (forged.slice 5 5) ByteSpan.empty
  assertEq "forged.drop_wrap" (forged.drop 5) ByteSpan.empty
  assertEq "forged.take?_wrap" (forged.take? 5) none

  -- 3. Random-access getters (aligned, unaligned, boundary, OOB, and overflow-safe)
  assertEq "getU8" (sub.getU8 raw 0) 0x42
  assertEq "getU16LE" (sub.getU16LE raw 1) 0x1234
  assertEq "getU16BE" (sub.getU16BE raw 3) 0xABCD
  assertEq "getU32LE" (sub.getU32LE raw 5) 0x12345678
  assertEq "getU32BE" (sub.getU32BE raw 9) 0xDEADBEEF
  assertEq "getU64LE" (sub.getU64LE raw 13) 0x0102030405060708
  assertEq "getU64BE" (sub.getU64BE raw 21) 0x1122334455667788
  -- OOB against span and against backing ByteArray + USize.max relOff
  assertEq "getU8_oob" (sub.getU8 raw 30) 0
  assertEq "getU16LE_oob" (sub.getU16LE raw 29) 0
  assertEq "getU32BE_oob" (sub.getU32BE raw 27) 0
  assertEq "getU64BE_oob" (sub.getU64BE raw 23) 0
  assertEq "getU32LE_umax" (sub.getU32LE raw umax) 0
  let pastArray : ByteSpan := { off := 28, len := 16 }
  assertEq "getU64LE_past_backing" (pastArray.getU64LE raw 0) 0

  -- 4. Chained unboxed cursor decoders (readU*? and readU*At?)
  let expectedSum : UInt64 :=
    (0x42 : UInt64) + 0x1234 + 0xABCD + 0x12345678 + 0xDEADBEEF +
    0x0102030405060708 + 0x1122334455667788
  assertEq "readAllCursors" (readAllCursors raw 1 30) (some (expectedSum, { off := 30, len := 1 }))
  assertEq "readAllAtCursors" (readAllAtCursors raw 1 30) (some (expectedSum, 29))
  assertEq "readAllCursors_trunc" (readAllCursors raw 1 28) none
  assertEq "readAllAtCursors_trunc" (readAllAtCursors raw 1 28) none
  assertEq "readAllCursors_forged" (readAllCursors raw 10 30) none

  let pkt := ByteArray.mk #[
    0x99,                                           -- 0: prefix
    0x07,                                           -- 1: tag
    0x21, 0x43,                                     -- 2..3: le16 = 0x4321
    0xCA, 0xFE,                                     -- 4..5: be16 = 0xCAFE
    0x01, 0x02, 0x03, 0x04,                         -- 6..9: be32 = 0x01020304
    0xAA, 0xBB, 0xCC, 0xDD, 0xEE, 0xFF, 0x00, 0x11, -- 10..17: be64
    0x55, 0x66                                      -- 18..19: payload
  ]
  assertEq "decodePacketHeader"
    (decodePacketHeader pkt 1 19)
    (some (0x07, 0x4321, 0xCAFE, 0x01020304, 0xAABBCCDDEEFF0011, { off := 18, len := 2 }))
  assertEq "decodePacketHeader_short" (decodePacketHeader pkt 1 16) none

  let framed := ByteArray.mk #[0xEE, 0x00, 0x03, 0x10, 0x20, 0x30, 0x40, 0x50]
  assertEq "splitFrame"
    (splitFrame framed 1 7)
    (some ({ off := 3, len := 3 }, { off := 6, len := 2 }))
  assertEq "splitFrame_trunc" (splitFrame framed 1 4) none

  -- 5. Scalarized 0-alloc loops over ByteSpan
  let words := ByteArray.mk #[
    0xFF,
    0x01, 0x00, 0x00, 0x00,
    0x02, 0x01, 0x00, 0x00,
    0x03, 0x00, 0x01, 0x00,
    0xAA
  ]
  assertEq "sumLe32Loop" (sumLe32Loop words 1 13) (1 + 0x0102 + 0x010003)

  let tlvs := ByteArray.mk #[
    0xCC,
    0x01, 0x00, 0x02, 0x10, 0x11,
    0x02, 0x00, 0x03, 0x20, 0x21, 0x22,
    0x03, 0x00, 0x00,
    0xDD
  ]
  let expectedTlvAcc : UInt64 := (1 * 257 + 0x10) + (2 * 257 + 0x20) + (3 * 257 + 0)
  assertEq "decodeTlvLoop_ok" (decodeTlvLoop tlvs 1 14) (some { count := 3, acc := expectedTlvAcc })
  assertEq "decodeTlvLoop_bad" (decodeTlvLoop tlvs 1 10) none

  -- 6. Zero-alloc eqBytes, toByteArray, and fromUTF8?
  let bufA := ByteArray.mk #[0xFF, 0x4C, 0xE2, 0x88, 0x83, 0x4E, 0x2B, 0x2B, 0xFE]
  let bufB := ByteArray.mk #[0x00, 0x00, 0x4C, 0xE2, 0x88, 0x83, 0x4E, 0x2B, 0x2B, 0x80]
  let bufC := ByteArray.mk #[0x00, 0x00, 0x4C, 0xE2, 0x88, 0x84, 0x4E, 0x2B, 0x2B, 0x80]
  assertEq "eqBytes_true" (spanEqCheck bufA bufB 1 7 2 7) true
  assertEq "eqBytes_false_mid" (spanEqCheck bufA bufC 1 7 2 7) false
  assertEq "eqBytes_false_len" (spanEqCheck bufA bufB 1 7 2 6) false
  assertEq "eqBytes_empty" (spanEqCheck bufA bufB 9 0 10 0) true
  assertEq "eqBytes_oob" (spanEqCheck bufA bufB 5 7 2 7) false

  let spUtf := ByteSpan.ofOffLen bufA 1 7
  assertEq "toByteArray" ((spUtf.toByteArray bufA) == ("L∃N++".toUTF8)) true
  assertEq "fromUTF8?_valid" (spUtf.fromUTF8? bufA) (some "L∃N++")
  assertEq "fromUTF8?_empty" ((ByteSpan.ofOffLen bufA 4 0).fromUTF8? bufA) (some "")
  assertEq "fromUTF8?_invalid_ff" ((ByteSpan.ofOffLen bufA 0 3).fromUTF8? bufA) none
  assertEq "fromUTF8?_trunc_seq" ((ByteSpan.ofOffLen bufA 2 2).fromUTF8? bufA) none

  IO.println "ok byte_span"
