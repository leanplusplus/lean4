import Lean.Compiler.LCNF.EmitC
import Lean.Compiler.ZeroAllocAttr
import Lean.Compiler.ValueTypeAttr
import Init.Data.MutByteSlice

/-!
Tests for `@[value_type]` by-value C scalar structs across parameters, returns, locals, and loops.
-/

@[value_type]
structure Mac48 where
  lo : UInt32
  hi : UInt16
  deriving BEq, Repr

@[value_type]
structure EthHdr where
  dst : Mac48
  src : Mac48
  ethType : UInt16
  deriving BEq, Repr

/--
error: invalid `@[value_type]` on `BadValueType`: nested field structure `String` is not marked `@[value_type]`
-/
#guard_msgs in
@[value_type]
structure BadValueType where
  label : String
  val : UInt32

@[zero_alloc, noinline]
def macChecksum (m : Mac48) : UInt64 :=
  m.lo.toUInt64 + m.hi.toUInt64 * 7

@[zero_alloc, noinline]
def ethChecksum (e : EthHdr) : UInt64 :=
  macChecksum e.dst + macChecksum e.src + e.ethType.toUInt64

@[zero_alloc, noinline]
def mkMac48 (lo : UInt32) (hi : UInt16) : BaseIO Mac48 :=
  return { lo, hi }

@[zero_alloc, noinline]
def wrMac48 (pkt : @& MutByteSlice) (off : UInt32) (m : Mac48) : BaseIO Unit := do
  pkt.setU32LE off m.lo
  pkt.setU16LE (off + 4) m.hi

@[zero_alloc, noinline]
def callWithLocalMac (addr : UInt64) (len : UInt32) (lo : UInt32) (hi : UInt16) : BaseIO UInt64 := do
  let m : Mac48 := { lo, hi }
  let s := MutByteSlice.fromRawAddr addr len
  wrMac48 s 0 m
  return macChecksum m

@[zero_alloc, noinline]
def loopMac (n : UInt32) : UInt64 := Id.run do
  let mut acc : UInt64 := 0
  let mut i : UInt32 := 0
  while i < n do
    let m : Mac48 := { lo := i * 3, hi := (i &&& 0xFF).toUInt16 }
    acc := acc + macChecksum m
    i := i + 1
  return acc

#eval open Lean Lean.Compiler.LCNF in show CoreM Unit from do
  let env ← getEnv
  assert! isValueType env ``Mac48
  assert! isValueType env ``EthHdr
  let some macSig := UnboxScalars.getUnboxSig? env ``macChecksum
    | throwError "expected UnboxSig for macChecksum"
  assert! macSig.hasUnboxParams
  let some ethSig := UnboxScalars.getUnboxSig? env ``ethChecksum
    | throwError "expected UnboxSig for ethChecksum"
  assert! ethSig.hasUnboxParams
  let some wrSig := UnboxScalars.getUnboxSig? env ``wrMac48
    | throwError "expected UnboxSig for wrMac48"
  assert! wrSig.hasUnboxParams
  let allDecls ← getLocalImpureDecls
  let cCode ← emitCForDecls `ValueTypeTest allDecls
  assert! cCode.contains "l_macChecksum___unbox("
  assert! cCode.contains "l_ethChecksum___unbox("
  assert! cCode.contains "l_wrMac48___unbox("

#eval show IO Unit from do
  assert! macChecksum { lo := 100, hi := 5 } == 135
  assert! ethChecksum { dst := { lo := 10, hi := 1 }, src := { lo := 20, hi := 2 }, ethType := 0x0800 } == (17 + 34 + 0x0800)
  let m ← mkMac48 42 3
  assert! m == { lo := 42, hi := 3 }
  assert! loopMac 5 == (0 + 10 + 20 + 30 + 40)
