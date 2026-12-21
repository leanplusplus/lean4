/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
import Lean.Compiler.BinCheck.Sail.Types

/-!
# Pure Raw-Byte x86-64 Instruction Decoder (Sail Scalar DOIT Subset)

Decodes raw x86-64 machine-code bytes (`ByteArray`) directly into `DecodedInsn`
without invoking or trusting `objdump` / `llvm-objdump`.

Covers the ~45 scalar integer x86-64 opcodes emitted by Clang/LLVM for
`oracles/corpus.c`, `oracles/cx.s`, and Silo's enclave `SecpCt` kernels, plus
explicit decoding of non-DOIT hazards (`div`/`idiv`, `cdqe`, `lock`, SSE SIMD, `int3`).
Any unrecognized prefix, opcode, or truncated encoding fails closed with `.error`.
-/

namespace Lean.Compiler.BinCheck.Sail

private def byteAt? (bs : ByteArray) (off : Nat) : Option Nat :=
  if h : off < bs.size then some bs[off].toNat else none

private def readU8 (bs : ByteArray) (off : Nat) : Except String (Nat × Nat) :=
  match byteAt? bs off with
  | some b => .ok (b, off + 1)
  | none   => .error s!"truncated x86-64 instruction at offset {off}"

private def readU16LE (bs : ByteArray) (off : Nat) : Except String (Nat × Nat) := do
  let (b0, o1) ← readU8 bs off
  let (b1, o2) ← readU8 bs o1
  .ok (b0 ||| (b1 <<< 8), o2)

private def readU32LE (bs : ByteArray) (off : Nat) : Except String (Nat × Nat) := do
  let (lo, o1) ← readU16LE bs off
  let (hi, o2) ← readU16LE bs o1
  .ok (lo ||| (hi <<< 16), o2)

private def readU64LE (bs : ByteArray) (off : Nat) : Except String (Nat × Nat) := do
  let (lo, o1) ← readU32LE bs off
  let (hi, o2) ← readU32LE bs o1
  .ok (lo ||| (hi <<< 32), o2)

private def signExt8 (b : Nat) : Int :=
  if b >= 128 then Int.ofNat b - 256 else Int.ofNat b

private def signExt16 (v : Nat) : Int :=
  if v >= 32768 then Int.ofNat v - 65536 else Int.ofNat v

private def signExt32 (v : Nat) : Int :=
  if v >= 2147483648 then Int.ofNat v - 4294967296 else Int.ofNat v

private def readI8 (bs : ByteArray) (off : Nat) : Except String (Int × Nat) := do
  let (b, o1) ← readU8 bs off
  .ok (signExt8 b, o1)

private def readI32LE (bs : ByteArray) (off : Nat) : Except String (Int × Nat) := do
  let (v, o1) ← readU32LE bs off
  .ok (signExt32 v, o1)

private def readImmForWidth (bs : ByteArray) (off : Nat) (w : OpWidth) :
    Except String (BitVec 64 × Nat) :=
  match w with
  | .w8  => do let (b, o1) ← readU8 bs off; .ok (BitVec.ofNat 64 b, o1)
  | .w16 => do let (v, o1) ← readU16LE bs off; .ok (BitVec.ofNat 64 v, o1)
  | .w32 => do let (v, o1) ← readU32LE bs off; .ok (BitVec.ofNat 64 v, o1)
  | .w64 => do let (v, o1) ← readI32LE bs off; .ok (BitVec.ofInt 64 v, o1)

private structure Prefixes where
  has66   : Bool := false
  hasF2   : Bool := false
  hasF3   : Bool := false
  hasLock : Bool := false
  hasSeg  : Bool := false
  hasRex  : Bool := false
  rexW    : Bool := false
  rexR    : Bool := false
  rexX    : Bool := false
  rexB    : Bool := false

private def Prefixes.opWidth (p : Prefixes) : OpWidth :=
  if p.rexW then .w64 else if p.has66 then .w16 else .w32

private def decodeReg8 (hasRex : Bool) (raw4 : Nat) : Except String X86Reg :=
  if hasRex then .ok (X86Reg.ofNat4 raw4)
  else
    match raw4 % 8 with
    | 0 => .ok .rax
    | 1 => .ok .rcx
    | 2 => .ok .rdx
    | 3 => .ok .rbx
    | 4 => .error "unsupported legacy non-REX 8-bit high-byte register %ah (failing closed)"
    | 5 => .error "unsupported legacy non-REX 8-bit high-byte register %ch (failing closed)"
    | 6 => .error "unsupported legacy non-REX 8-bit high-byte register %dh (failing closed)"
    | _ => .error "unsupported legacy non-REX 8-bit high-byte register %bh (failing closed)"

private def decodeRegW (p : Prefixes) (w : OpWidth) (raw4 : Nat) : Except String X86Reg :=
  match w with
  | .w8 => decodeReg8 p.hasRex raw4
  | _   => .ok (X86Reg.ofNat4 raw4)

private def parseLegacyPrefixes : Nat → ByteArray → Nat → Prefixes → Except String (Prefixes × Nat)
  | 0, _, off, p => .ok (p, off)
  | fuel + 1, bs, off, p =>
    match byteAt? bs off with
    | none => .error s!"truncated x86-64 prefix at offset {off}"
    | some b =>
      if b == 0x66 then parseLegacyPrefixes fuel bs (off + 1) { p with has66 := true }
      else if b == 0xF0 then parseLegacyPrefixes fuel bs (off + 1) { p with hasLock := true }
      else if b == 0xF2 then parseLegacyPrefixes fuel bs (off + 1) { p with hasF2 := true }
      else if b == 0xF3 then parseLegacyPrefixes fuel bs (off + 1) { p with hasF3 := true }
      else if b == 0x2E || b == 0x3E || b == 0x26 || b == 0x36 || b == 0x64 || b == 0x65 then
        parseLegacyPrefixes fuel bs (off + 1) { p with hasSeg := true }
      else .ok (p, off)

private def parsePrefixes (bs : ByteArray) (off : Nat) : Except String (Prefixes × Nat) := do
  let (p0, o1) ← parseLegacyPrefixes 15 bs off {}
  match byteAt? bs o1 with
  | none => .error s!"truncated x86-64 opcode at offset {o1}"
  | some b =>
    if 0x40 ≤ b && b ≤ 0x4F then
      let p1 := { p0 with
        hasRex := true
        rexW := (b &&& 0x08) != 0
        rexR := (b &&& 0x04) != 0
        rexX := (b &&& 0x02) != 0
        rexB := (b &&& 0x01) != 0
      }
      .ok (p1, o1 + 1)
    else
      .ok (p0, o1)

private inductive RmOperand where
  | reg (r : X86Reg)
  | mem (addr : MemAddr)

private structure ModRmDecoded where
  regField : Nat                    -- 3-bit reg/opcode field (0..7)
  regVal   : Except String X86Reg   -- decoded register (fails closed on legacy %ah/%ch/%dh/%bh when used as reg)
  rm       : RmOperand
  nextOff  : Nat

private def decodeModRM (bs : ByteArray) (off : Nat) (p : Prefixes) (w : OpWidth) :
    Except String ModRmDecoded := do
  let (modrm, o1) ← readU8 bs off
  let mod_ := (modrm >>> 6) &&& 3
  let regField := (modrm >>> 3) &&& 7
  let rmLow := modrm &&& 7
  let reg4 := regField + (if p.rexR then 8 else 0)
  let regVal := decodeRegW p w reg4
  if mod_ == 3 then
    let rm4 := rmLow + (if p.rexB then 8 else 0)
    let rmReg ← decodeRegW p w rm4
    .ok { regField, regVal, rm := .reg rmReg, nextOff := o1 }
  else if rmLow == 4 then
    -- SIB byte
    let (sib, o2) ← readU8 bs o1
    let scale := 1 <<< ((sib >>> 6) &&& 3)
    let idx4 := ((sib >>> 3) &&& 7) + (if p.rexX then 8 else 0)
    let index := if idx4 == 4 then none else some (X86Reg.ofNat4 idx4)
    let baseLow := sib &&& 7
    if mod_ == 0 && baseLow == 5 then
      let (disp, o3) ← readI32LE bs o2
      .ok { regField, regVal, rm := .mem { base := none, index, scale, disp }, nextOff := o3 }
    else
      let base := some (X86Reg.ofNat4 (baseLow + (if p.rexB then 8 else 0)))
      match mod_ with
      | 0 => .ok { regField, regVal, rm := .mem { base, index, scale, disp := 0 }, nextOff := o2 }
      | 1 =>
        let (disp, o3) ← readI8 bs o2
        .ok { regField, regVal, rm := .mem { base, index, scale, disp }, nextOff := o3 }
      | _ =>
        let (disp, o3) ← readI32LE bs o2
        .ok { regField, regVal, rm := .mem { base, index, scale, disp }, nextOff := o3 }
  else if mod_ == 0 && rmLow == 5 then
    -- RIP-relative
    let (disp, o2) ← readI32LE bs o1
    .ok { regField, regVal, rm := .mem { disp, ripRel := true }, nextOff := o2 }
  else
    let base := some (X86Reg.ofNat4 (rmLow + (if p.rexB then 8 else 0)))
    match mod_ with
    | 0 => .ok { regField, regVal, rm := .mem { base, disp := 0 }, nextOff := o1 }
    | 1 =>
      let (disp, o2) ← readI8 bs o1
      .ok { regField, regVal, rm := .mem { base, disp }, nextOff := o2 }
    | _ =>
      let (disp, o2) ← readI32LE bs o1
      .ok { regField, regVal, rm := .mem { base, disp }, nextOff := o2 }

private def aluOpOfGroup : Nat → Option AluOp
  | 0 => some .add
  | 1 => some .or_
  | 2 => some .adc
  | 3 => some .sbb
  | 4 => some .and_
  | 5 => some .sub
  | 6 => some .xor_
  | _ => none

private def shiftOpOfGroup : Nat → Option ShiftOp
  | 0 => some .rol
  | 1 => some .ror
  | 4 => some .shl
  | 5 => some .shr
  | 7 => some .sar
  | _ => none

private def hexByte (b : Nat) : String :=
  let digits := "0123456789abcdef".toList.toArray
  let hi := digits[(b / 16) % 16]?.getD '0'
  let lo := digits[b % 16]?.getD '0'
  String.ofList ['0', 'x', hi, lo]

/-- Decode two-byte `0F xx` opcodes. -/
private def decode0F (bs : ByteArray) (off : Nat) (p : Prefixes) :
    Except String (X86Instr × Nat) := do
  let (op2, o1) ← readU8 bs off
  let w := p.opWidth
  -- Reject unexpected LOCK on 0F instructions
  if p.hasLock then
    .error s!"unsupported LOCK prefix on 0F {hexByte op2} at offset {off}"
  -- Multi-byte NOP: 0F 1F /0 (segment override & 66 permitted on NOP)
  if op2 == 0x1F then
    let m ← decodeModRM bs o1 p w
    if m.regField == 0 then
      return (.nop, m.nextOff)
    else
      .error s!"unknown 0F 1F /{m.regField} at offset {off}"
  if p.hasSeg then
    .error s!"unsupported segment override prefix on 0F {hexByte op2} at offset {off}"
  -- ENDBR64: F3 0F 1E FA
  if op2 == 0x1E && p.hasF3 then
    let (b3, o2) ← readU8 bs o1
    if b3 == 0xFA then return (.nop, o2)
    else .error s!"unknown F3 0F 1E {hexByte b3} at offset {off}"
  -- LFENCE: 0F AE E8
  if op2 == 0xAE then
    let (b3, o2) ← readU8 bs o1
    if b3 == 0xE8 then return (.nop, o2)
    else .error s!"unknown 0F AE {hexByte b3} at offset {off}"
  -- CMOVcc: 0F 40..4F (parity CCs 0x4A/0x4B fail closed)
  if 0x40 ≤ op2 && op2 ≤ 0x4F then
    let some cc := CondCode.ofNat4? (op2 - 0x40)
      | .error s!"unsupported parity-flag condition code in cmovcc (0F {hexByte op2}) at offset {off} (failing closed)"
    let m ← decodeModRM bs o1 p w
    let reg ← m.regVal
    match m.rm with
    | .reg src => return (.cmovcc cc w reg src, m.nextOff)
    | .mem _   => .error s!"unmodelled memory-source cmovcc (0F {hexByte op2}) at offset {off}"
  -- Jcc rel32: 0F 80..8F (parity CCs 0x8A/0x8B fail closed)
  if 0x80 ≤ op2 && op2 ≤ 0x8F then
    let some cc := CondCode.ofNat4? (op2 - 0x80)
      | .error s!"unsupported parity-flag condition code in jcc rel32 (0F {hexByte op2}) at offset {off} (failing closed)"
    let (rel, o2) ← readI32LE bs o1
    return (.jccRel cc rel, o2)
  -- SETcc r/m8: 0F 90..9F (parity CCs 0x9A/0x9B fail closed)
  if 0x90 ≤ op2 && op2 ≤ 0x9F then
    let some cc := CondCode.ofNat4? (op2 - 0x90)
      | .error s!"unsupported parity-flag condition code in setcc (0F {hexByte op2}) at offset {off} (failing closed)"
    let m ← decodeModRM bs o1 p .w8
    match m.rm with
    | .reg dst => return (.setcc cc dst, m.nextOff)
    | .mem _   => .error s!"unmodelled memory-dest setcc (0F {hexByte op2}) at offset {off}"
  -- BT r/m, r: 0F A3
  if op2 == 0xA3 then
    let m ← decodeModRM bs o1 p w
    let reg ← m.regVal
    match m.rm with
    | .reg src => return (.btRR w src reg, m.nextOff)
    | .mem _   => .error s!"unmodelled memory bt (0F A3) at offset {off}"
  -- SHLD r/m, r, imm8 (0F A4) / CL (0F A5) and SHRD r/m, r, imm8 (0F AC) / CL (0F AD)
  if op2 == 0xA4 || op2 == 0xA5 || op2 == 0xAC || op2 == 0xAD then
    let isLeft := op2 == 0xA4 || op2 == 0xA5
    let isImm := op2 == 0xA4 || op2 == 0xAC
    let m ← decodeModRM bs o1 p w
    let src ← m.regVal
    let (cnt, o2) ←
      if isImm then
        let (b, oNext) ← readU8 bs m.nextOff
        pure (ShiftCount.imm (BitVec.ofNat 6 (b % 64)), oNext)
      else
        pure (ShiftCount.cl, m.nextOff)
    match m.rm with
    | .reg dst => return (.shiftDoubleR isLeft w dst src cnt, o2)
    | .mem _   => .error s!"unmodelled memory {if isLeft then "shld" else "shrd"} (0F {hexByte op2}) at offset {off}"
  -- IMUL r, r/m: 0F AF
  if op2 == 0xAF then
    let m ← decodeModRM bs o1 p w
    let reg ← m.regVal
    match m.rm with
    | .reg src  => return (.imulRR w reg src, m.nextOff)
    | .mem addr => return (.imulRM w reg addr, m.nextOff)
  -- MOVZX r, r/m8 (0F B6) and r/m16 (0F B7)
  -- For non-REX 0F B6 with mod=3 and rm∈{4..7} (%ah/%ch/%dh/%bh), decode bit-accurately as `movzxHi8`.
  if op2 == 0xB6 || op2 == 0xB7 then
    if op2 == 0xB6 && !p.hasRex then
      let (modrm, o2) ← readU8 bs o1
      let mod_ := (modrm >>> 6) &&& 3
      let regField := (modrm >>> 3) &&& 7
      let rmLow := modrm &&& 7
      if mod_ == 3 && rmLow >= 4 then
        let dst := X86Reg.ofNat4 regField
        let src := match rmLow with
          | 4 => X86Reg.rax | 5 => X86Reg.rcx | 6 => X86Reg.rdx | _ => X86Reg.rbx
        return (.movzxHi8 w dst src, o2)
    let srcW := if op2 == 0xB6 then OpWidth.w8 else OpWidth.w16
    let m ← decodeModRM bs o1 p srcW
    let dst := X86Reg.ofNat4 (m.regField + (if p.rexR then 8 else 0))
    match m.rm with
    | .reg src => return (.movzxR srcW w dst src, m.nextOff)
    | .mem addr => return (.movzxM srcW w dst addr, m.nextOff)
  -- BT r/m, imm8: 0F BA /4
  if op2 == 0xBA then
    let m ← decodeModRM bs o1 p w
    let (imm, o2) ← readU8 bs m.nextOff
    if m.regField == 4 then
      match m.rm with
      | .reg src => return (.btRI w src (BitVec.ofNat 6 (imm % 64)), o2)
      | .mem _   => .error s!"unmodelled memory bt imm8 (0F BA /4) at offset {off}"
    else
      .error s!"unknown 0F BA /{m.regField} at offset {off}"
  -- MOVSX r, r/m8 (0F BE) and r/m16 (0F BF)
  if op2 == 0xBE || op2 == 0xBF then
    let srcW := if op2 == 0xBE then OpWidth.w8 else OpWidth.w16
    let m ← decodeModRM bs o1 p srcW
    let dst := X86Reg.ofNat4 (m.regField + (if p.rexR then 8 else 0))
    match m.rm with
    | .reg src => return (.movsxR srcW w dst src, m.nextOff)
    | .mem addr => return (.movsxM srcW w dst addr, m.nextOff)
  -- BSWAP r32/r64: 0F C8..CF (DOIT scalar)
  if 0xC8 ≤ op2 && op2 ≤ 0xCF then
    let dst := X86Reg.ofNat4 ((op2 - 0xC8) + (if p.rexB then 8 else 0))
    let bw := if p.rexW then OpWidth.w64 else OpWidth.w32
    return (.bswap bw dst, o1)
  -- Explicitly decoded non-DOIT SSE/SIMD instructions (fail as `non-doit`, matching Silo & corpus):
  if op2 == 0x10 || op2 == 0x11 then
    let m ← decodeModRM bs o1 p .w64
    return (.simdOp "movups", m.nextOff)
  if op2 == 0x50 then
    let m ← decodeModRM bs o1 p .w64
    return (.simdOp "movmskps", m.nextOff)
  if op2 == 0x57 then
    let m ← decodeModRM bs o1 p .w64
    return (.simdOp "xorps", m.nextOff)
  if op2 == 0x6E || op2 == 0x7E then
    let m ← decodeModRM bs o1 p .w64
    return (.simdOp "movq_xmm", m.nextOff)
  if op2 == 0x6F || op2 == 0x7F then
    let m ← decodeModRM bs o1 p .w64
    let mn := if p.hasF3 then "movdqu" else "movdqa"
    return (.simdOp mn, m.nextOff)
  if op2 == 0x70 then
    let m ← decodeModRM bs o1 p .w64
    let (_, o2) ← readU8 bs m.nextOff
    return (.simdOp "pshufd", o2)
  if op2 == 0x76 then
    let m ← decodeModRM bs o1 p .w64
    return (.simdOp "pcmpeqd", m.nextOff)
  if op2 == 0xDB then
    let m ← decodeModRM bs o1 p .w64
    return (.simdOp "pand", m.nextOff)
  if op2 == 0xEB then
    let m ← decodeModRM bs o1 p .w64
    return (.simdOp "por", m.nextOff)
  if op2 == 0xEF then
    let m ← decodeModRM bs o1 p .w64
    return (.simdOp "pxor", m.nextOff)
  .error s!"unknown x86-64 0F opcode {hexByte op2} at offset {off}"

/-- Decode one x86-64 instruction starting at byte offset `off` with virtual address `vaddr`.
    Fails closed (`.error`) on any unrecognized opcode or truncated byte sequence. -/
def decodeOneX86 (bs : ByteArray) (off : Nat) (vaddr : BitVec 64) : Except String DecodedInsn := do
  let (p, o1) ← parsePrefixes bs off
  let (op, o2) ← readU8 bs o1
  let w := p.opWidth
  let finish (insn : X86Instr) (endOff : Nat) : Except String DecodedInsn :=
    if endOff <= off then .error s!"zero-length decode at offset {off}"
    else .ok { addr := vaddr, len := endOff - off, insn }
  -- 2-byte 0F escape
  if op == 0x0F then
    let (insn, endOff) ← decode0F bs o2 p
    return ← finish insn endOff
  -- Reject segment overrides on non-NOP 1-byte opcodes
  if p.hasSeg then
    .error s!"unsupported segment override on opcode {hexByte op} at offset {off}"
  -- Reject F2/F3 prefixes on 1-byte opcodes (fail closed on REP string ops)
  if p.hasF2 || p.hasF3 then
    .error s!"unsupported F2/F3 prefix on opcode {hexByte op} at offset {off}"
  -- Standard 2-operand ALU & CMP: opcodes 0x00..0x3D (8 groups of 8)
  if op < 0x40 && (op % 8) < 6 then
    let grp := op / 8
    let form := op % 8
    let ew := if form == 0 || form == 2 || form == 4 then OpWidth.w8 else w
    if form == 4 || form == 5 then
      if p.hasLock then .error s!"invalid LOCK on immediate AL/RAX ALU opcode {hexByte op}"
      let (imm, endOff) ← readImmForWidth bs o2 ew
      match aluOpOfGroup grp with
      | some aop => return ← finish (.aluRI aop ew .rax imm) endOff
      | none     => return ← finish (.cmpRI ew .rax imm) endOff
    else
      let m ← decodeModRM bs o2 p ew
      let reg ← m.regVal
      let isRmDst := form == 0 || form == 1
      match aluOpOfGroup grp with
      | some aop =>
        if isRmDst then
          match m.rm with
          | .reg dst =>
            if p.hasLock then .error s!"invalid LOCK on register ALU opcode {hexByte op}"
            return ← finish (.aluRR aop ew dst reg) m.nextOff
          | .mem addr =>
            if p.hasLock then return ← finish (.lockAluMR aop ew addr reg) m.nextOff
            else return ← finish (.aluMR aop ew addr reg) m.nextOff
        else
          if p.hasLock then .error s!"invalid LOCK on reg-dest ALU opcode {hexByte op}"
          match m.rm with
          | .reg src  => return ← finish (.aluRR aop ew reg src) m.nextOff
          | .mem addr => return ← finish (.aluRM aop ew reg addr) m.nextOff
      | none =>
        -- grp == 7: CMP
        if p.hasLock then .error s!"invalid LOCK on CMP opcode {hexByte op}"
        if isRmDst then
          match m.rm with
          | .reg lhs  => return ← finish (.cmpRR ew lhs reg) m.nextOff
          | .mem addr => return ← finish (.cmpMR ew addr reg) m.nextOff
        else
          match m.rm with
          | .reg rhs  => return ← finish (.cmpRR ew reg rhs) m.nextOff
          | .mem addr => return ← finish (.cmpRM ew reg addr) m.nextOff
  -- Reject LOCK on non-ALU opcodes (except Group 1 0x80/0x81/0x83 and Group 4/5 0xFE/0xFF handled below)
  if p.hasLock && op != 0x80 && op != 0x81 && op != 0x83 && op != 0xFE && op != 0xFF then
    .error s!"unsupported LOCK prefix on opcode {hexByte op} at offset {off}"
  -- PUSH r64: 0x50..0x57
  if 0x50 ≤ op && op ≤ 0x57 then
    let r := X86Reg.ofNat4 ((op - 0x50) + (if p.rexB then 8 else 0))
    return ← finish (.push r) o2
  -- POP r64: 0x58..0x5F
  if 0x58 ≤ op && op ≤ 0x5F then
    let r := X86Reg.ofNat4 ((op - 0x58) + (if p.rexB then 8 else 0))
    return ← finish (.pop r) o2
  -- MOVSXD r64, r/m32: 0x63
  if op == 0x63 then
    let m ← decodeModRM bs o2 p .w32
    let dst := X86Reg.ofNat4 (m.regField + (if p.rexR then 8 else 0))
    match m.rm with
    | .reg src  => return ← finish (.movsxR .w32 w dst src) m.nextOff
    | .mem addr => return ← finish (.movsxM .w32 w dst addr) m.nextOff
  -- IMUL r, r/m, imm32 (0x69) / imm8 (0x6B)
  if op == 0x69 || op == 0x6B then
    let m ← decodeModRM bs o2 p w
    let reg ← m.regVal
    let (imm, endOff) ←
      if op == 0x6B then
        let (v, o3) ← readI8 bs m.nextOff
        pure (BitVec.ofInt 64 v, o3)
      else
        readImmForWidth bs m.nextOff w
    match m.rm with
    | .reg src  => return ← finish (.imulRRI w reg src imm) endOff
    | .mem addr => return ← finish (.imulRMI w reg addr imm) endOff
  -- Jcc rel8: 0x70..0x7F (parity CCs 0x7A/0x7B fail closed)
  if 0x70 ≤ op && op ≤ 0x7F then
    let some cc := CondCode.ofNat4? (op - 0x70)
      | .error s!"unsupported parity-flag condition code in jcc rel8 ({hexByte op}) at offset {off} (failing closed)"
    let (rel, endOff) ← readI8 bs o2
    return ← finish (.jccRel cc rel) endOff
  -- Group 1 ALU imm: 0x80 (r/m8, imm8), 0x81 (r/m, imm32), 0x83 (r/m, sign-ext imm8)
  if op == 0x80 || op == 0x81 || op == 0x83 then
    let ew := if op == 0x80 then OpWidth.w8 else w
    let m ← decodeModRM bs o2 p ew
    let (imm, endOff) ←
      if op == 0x80 then
        let (b, o3) ← readU8 bs m.nextOff
        pure (BitVec.ofNat 64 b, o3)
      else if op == 0x83 then
        let (v, o3) ← readI8 bs m.nextOff
        pure (BitVec.ofInt 64 v, o3)
      else
        readImmForWidth bs m.nextOff ew
    match aluOpOfGroup m.regField with
    | some aop =>
      match m.rm with
      | .reg dst =>
        if p.hasLock then .error s!"invalid LOCK on register Group 1 at offset {off}"
        return ← finish (.aluRI aop ew dst imm) endOff
      | .mem addr =>
        if p.hasLock then return ← finish (.lockAluMI aop ew addr imm) endOff
        else return ← finish (.aluMI aop ew addr imm) endOff
    | none =>
      -- m.regField == 7: CMP
      if p.hasLock then .error s!"invalid LOCK on CMP imm at offset {off}"
      match m.rm with
      | .reg lhs  => return ← finish (.cmpRI ew lhs imm) endOff
      | .mem addr => return ← finish (.cmpMI ew addr imm) endOff
  -- TEST r/m, r: 0x84 (8-bit), 0x85 (w)
  if op == 0x84 || op == 0x85 then
    let ew := if op == 0x84 then OpWidth.w8 else w
    let m ← decodeModRM bs o2 p ew
    let reg ← m.regVal
    match m.rm with
    | .reg lhs  => return ← finish (.testRR ew lhs reg) m.nextOff
    | .mem addr => return ← finish (.testMR ew addr reg) m.nextOff
  -- MOV r/m, r: 0x88 (8-bit), 0x89 (w)
  if op == 0x88 || op == 0x89 then
    let ew := if op == 0x88 then OpWidth.w8 else w
    let m ← decodeModRM bs o2 p ew
    let reg ← m.regVal
    match m.rm with
    | .reg dst  => return ← finish (.movRR ew dst reg) m.nextOff
    | .mem addr => return ← finish (.movStore ew addr reg) m.nextOff
  -- MOV r, r/m: 0x8A (8-bit), 0x8B (w)
  if op == 0x8A || op == 0x8B then
    let ew := if op == 0x8A then OpWidth.w8 else w
    let m ← decodeModRM bs o2 p ew
    let reg ← m.regVal
    match m.rm with
    | .reg src  => return ← finish (.movRR ew reg src) m.nextOff
    | .mem addr => return ← finish (.movLoad ew reg addr) m.nextOff
  -- LEA r, m: 0x8D
  if op == 0x8D then
    let m ← decodeModRM bs o2 p w
    let reg ← m.regVal
    match m.rm with
    | .mem addr => return ← finish (.lea w reg addr) m.nextOff
    | .reg _    => .error s!"invalid register operand in LEA at offset {off}"
  -- NOP: 0x90 (without REX.B)
  if op == 0x90 && !p.rexB then
    return ← finish .nop o2
  -- CDQE / CLTQ: 48 98 (NON-DOIT)
  if op == 0x98 && p.rexW then
    return ← finish .cdqe o2
  -- CQO / CQTO: 48 99 (DOIT)
  if op == 0x99 && p.rexW then
    return ← finish .cqo o2
  -- TEST al/eax/rax, imm: 0xA8 / 0xA9
  if op == 0xA8 || op == 0xA9 then
    let ew := if op == 0xA8 then OpWidth.w8 else w
    let (imm, endOff) ← readImmForWidth bs o2 ew
    return ← finish (.testRI ew .rax imm) endOff
  -- MOV r8, imm8: 0xB0..0xB7
  if 0xB0 ≤ op && op ≤ 0xB7 then
    let dst ← decodeReg8 p.hasRex ((op - 0xB0) + (if p.rexB then 8 else 0))
    let (b, endOff) ← readU8 bs o2
    return ← finish (.movRI .w8 dst (BitVec.ofNat 64 b)) endOff
  -- MOV r, imm16/imm32/imm64 (`movabsq` when REX.W!): 0xB8..0xBF
  if 0xB8 ≤ op && op ≤ 0xBF then
    let dst := X86Reg.ofNat4 ((op - 0xB8) + (if p.rexB then 8 else 0))
    if p.rexW then
      let (v, endOff) ← readU64LE bs o2
      return ← finish (.movRI .w64 dst (BitVec.ofNat 64 v)) endOff
    else if p.has66 then
      let (v, endOff) ← readU16LE bs o2
      return ← finish (.movRI .w16 dst (BitVec.ofNat 64 v)) endOff
    else
      let (v, endOff) ← readU32LE bs o2
      return ← finish (.movRI .w32 dst (BitVec.ofNat 64 v)) endOff
  -- Group 2 shifts by imm8 (0xC0/0xC1), by 1 (0xD0/0xD1), by %cl (0xD2/0xD3)
  if op == 0xC0 || op == 0xC1 || op == 0xD0 || op == 0xD1 || op == 0xD2 || op == 0xD3 then
    let ew := if op == 0xC0 || op == 0xD0 || op == 0xD2 then OpWidth.w8 else w
    let m ← decodeModRM bs o2 p ew
    match shiftOpOfGroup m.regField with
    | none => .error s!"unknown Group 2 shift /{m.regField} at offset {off}"
    | some sop =>
      let (cnt, endOff) ←
        if op == 0xC0 || op == 0xC1 then
          let (b, o3) ← readU8 bs m.nextOff
          pure (ShiftCount.imm (BitVec.ofNat 6 (b % 64)), o3)
        else if op == 0xD0 || op == 0xD1 then
          pure (ShiftCount.imm 1#6, m.nextOff)
        else
          pure (ShiftCount.cl, m.nextOff)
      match m.rm with
      | .reg dst => return ← finish (.shiftR sop ew dst cnt) endOff
      | .mem _   => .error s!"unmodelled memory shift ({hexByte op}) at offset {off}"
  -- RET: 0xC3
  if op == 0xC3 then
    return ← finish .ret o2
  -- MOV r/m, imm: 0xC6 /0 (8-bit), 0xC7 /0 (w)
  if op == 0xC6 || op == 0xC7 then
    let ew := if op == 0xC6 then OpWidth.w8 else w
    let m ← decodeModRM bs o2 p ew
    if m.regField != 0 then
      .error s!"unknown {hexByte op} /{m.regField} at offset {off}"
    let (imm, endOff) ← readImmForWidth bs m.nextOff ew
    match m.rm with
    | .reg dst  => return ← finish (.movRI ew dst imm) endOff
    | .mem addr => return ← finish (.movStoreImm ew addr imm) endOff
  -- INT3: 0xCC (padding / trap)
  if op == 0xCC then
    return ← finish .int3 o2
  -- CALL rel32: 0xE8
  if op == 0xE8 then
    let (rel, endOff) ← readI32LE bs o2
    return ← finish (.callRel rel) endOff
  -- JMP rel32: 0xE9
  if op == 0xE9 then
    let (rel, endOff) ← readI32LE bs o2
    return ← finish (.jmpRel rel) endOff
  -- JMP rel8: 0xEB
  if op == 0xEB then
    let (rel, endOff) ← readI8 bs o2
    return ← finish (.jmpRel rel) endOff
  -- Group 3: 0xF6 (8-bit), 0xF7 (w): TEST/NOT/NEG/DIV/IDIV
  if op == 0xF6 || op == 0xF7 then
    let ew := if op == 0xF6 then OpWidth.w8 else w
    let m ← decodeModRM bs o2 p ew
    match m.regField with
    | 0 | 1 =>
      let (imm, endOff) ← readImmForWidth bs m.nextOff ew
      match m.rm with
      | .reg lhs  => return ← finish (.testRI ew lhs imm) endOff
      | .mem addr => return ← finish (.testMI ew addr imm) endOff
    | 2 =>
      match m.rm with
      | .reg dst  => return ← finish (.unaryR .not_ ew dst) m.nextOff
      | .mem addr => return ← finish (.unaryM .not_ ew addr) m.nextOff
    | 3 =>
      match m.rm with
      | .reg dst  => return ← finish (.unaryR .neg ew dst) m.nextOff
      | .mem addr => return ← finish (.unaryM .neg ew addr) m.nextOff
    | 4 =>
      match m.rm with
      | .reg src => return ← finish (.mulR ew src) m.nextOff
      | .mem _   => .error s!"unmodelled memory MUL ({hexByte op} /4) at offset {off}"
    | 6 =>
      match m.rm with
      | .reg divisor => return ← finish (.divR false ew divisor) m.nextOff
      | .mem _       => .error s!"unmodelled memory DIV ({hexByte op} /6) at offset {off}"
    | 7 =>
      match m.rm with
      | .reg divisor => return ← finish (.divR true ew divisor) m.nextOff
      | .mem _       => .error s!"unmodelled memory IDIV ({hexByte op} /7) at offset {off}"
    | rf => .error s!"unknown Group 3 {hexByte op} /{rf} at offset {off}"
  -- CLC: 0xF8
  if op == 0xF8 then
    return ← finish .clc o2
  -- Group 4/5: 0xFE (8-bit inc/dec), 0xFF (w inc/dec/callInd/jmpInd; LOCK inc/dec -> non-DOIT lockAluMI)
  if op == 0xFE || op == 0xFF then
    let ew := if op == 0xFE then OpWidth.w8 else w
    let m ← decodeModRM bs o2 p ew
    match m.regField with
    | 0 =>
      match m.rm with
      | .reg dst =>
        if p.hasLock then .error s!"invalid LOCK on register INC at offset {off}"
        return ← finish (.unaryR .inc ew dst) m.nextOff
      | .mem addr =>
        if p.hasLock then return ← finish (.lockAluMI .add ew addr 1#64) m.nextOff
        else return ← finish (.unaryM .inc ew addr) m.nextOff
    | 1 =>
      match m.rm with
      | .reg dst =>
        if p.hasLock then .error s!"invalid LOCK on register DEC at offset {off}"
        return ← finish (.unaryR .dec ew dst) m.nextOff
      | .mem addr =>
        if p.hasLock then return ← finish (.lockAluMI .sub ew addr 1#64) m.nextOff
        else return ← finish (.unaryM .dec ew addr) m.nextOff
    | 2 =>
      if p.hasLock then .error s!"invalid LOCK on indirect CALL at offset {off}"
      if op == 0xFE then .error s!"invalid FE /2 at offset {off}"
      match m.rm with
      | .reg tgt => return ← finish (.callInd tgt) m.nextOff
      | .mem _   => .error s!"unmodelled indirect memory call (FF /2) at offset {off}"
    | 4 =>
      if p.hasLock then .error s!"invalid LOCK on indirect JMP at offset {off}"
      if op == 0xFE then .error s!"invalid FE /4 at offset {off}"
      match m.rm with
      | .reg tgt => return ← finish (.jmpInd tgt) m.nextOff
      | .mem _   => .error s!"unmodelled indirect memory jmp (FF /4) at offset {off}"
    | 6 =>
      if p.hasLock then .error s!"invalid LOCK on PUSH at offset {off}"
      if op == 0xFE then .error s!"invalid FE /6 at offset {off}"
      let m64 ← decodeModRM bs o2 p .w64
      match m64.rm with
      | .reg src  => return ← finish (.push src) m64.nextOff
      | .mem addr => return ← finish (.pushM addr) m64.nextOff
    | rf => .error s!"unknown Group 4/5 {hexByte op} /{rf} at offset {off}"
  .error s!"unknown x86-64 opcode {hexByte op} at offset {off}"

/-- Decode an entire contiguous raw byte slice starting at virtual address `baseAddr`.
    Fails closed on the first unrecognized or truncated instruction byte. -/
def decodeBytesX86 (bs : ByteArray) (baseAddr : BitVec 64) : Except String (List DecodedInsn) :=
  let rec go : Nat → Nat → List DecodedInsn → Except String (List DecodedInsn)
    | 0, off, acc =>
      if off >= bs.size then .ok acc.reverse
      else .error s!"x86-64 decoder fuel exhausted at offset {off}"
    | fuel + 1, off, acc =>
      if off >= bs.size then .ok acc.reverse
      else do
        let vaddr := baseAddr + BitVec.ofNat 64 off
        let di ← decodeOneX86 bs off vaddr
        go fuel (off + di.len) (di :: acc)
  go (bs.size + 1) 0 []

end Lean.Compiler.BinCheck.Sail
