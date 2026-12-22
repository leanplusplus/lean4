/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
import Lean.Compiler.BinCheck.Sail.Types

/-!
# Independent Sail-Aligned x86-64 Concrete Operational Semantics

This module defines the concrete x86-64 machine state (`ConcState`), single-step
instruction semantics (`stepConc`), and bounded multi-step execution (`execConc`)
over decoded `X86Instr` values.

## Strict Non-Circularity Invariant
This module imports ONLY `Lean.Compiler.BinCheck.Sail.Types`. It has ZERO references to
`Taint`, `AbsState`, `SymbolSpec`, `Analyze`, or `Audit`. Every register holds a
real 64-bit `BitVec 64`, memory is a flat byte-addressed map `BitVec 64 → BitVec 8`,
flags are architectural `RFlags`, and every step emits an explicit hardware-observable
`LeakEvent` computed purely from the concrete state.
-/

namespace Lean.Compiler.BinCheck.Sail

/-- Architectural x86-64 status flags (subset used by scalar integer instructions). -/
structure RFlags where
  cf  : Bool := false
  zf  : Bool := false
  sf  : Bool := false
  of_ : Bool := false
  deriving Repr, BEq, DecidableEq, Inhabited

/-- Concrete x86-64 machine state. -/
structure ConcState where
  pc     : BitVec 64
  regs   : X86Reg → BitVec 64
  flags  : RFlags
  mem    : BitVec 64 → BitVec 8
  halted : Bool := false

/-- Hardware-observable leakage event emitted on every concrete instruction step:
    - `pc`: instruction pointer (control-flow leakage)
    - `memAddrs`: every accessed effective address and byte width (cache-line / DMP leakage)
    - `shiftCount`: variable shift count when reading `%cl` (variable-time shift channel)
    - `isDoit`: whether the opcode is on the Intel DOIT / structural allowlist
    - `varTimeOperands`: concrete data operands exposed by non-DOIT instructions
    - `branchTaken`: concrete direction of a conditional branch
    - `callTarget`: target address of a call or jump
    - `freeResidue`: concrete heap bytes in `[rdi, rdi + n)` observed at `free(rdi)` -/
structure LeakEvent where
  pc              : BitVec 64
  memAddrs        : List (BitVec 64 × Nat) := []
  shiftCount      : Option (BitVec 6) := none
  isDoit          : Bool := true
  varTimeOperands : List (BitVec 64) := []
  branchTaken     : Option Bool := none
  callTarget      : Option (BitVec 64) := none
  freeResidue     : Option (List (BitVec 8)) := none
  deriving Repr, BEq, DecidableEq, Inhabited

/-- Program image providing decoded instructions and external `free`/`malloc` addresses. -/
structure Program where
  fetch      : BitVec 64 → Option DecodedInsn
  /-- Maps a `free` stub/function address to `(payloadByteOffset, wipeByteCount)` observed on free. -/
  freeAddrs  : BitVec 64 → Option (Nat × Nat) := fun _ => none
  /-- True for allowlisted allocator stubs (`malloc`, `calloc`, etc.). -/
  allocAddrs : BitVec 64 → Bool := fun _ => false
  /-- True for verified external `@[secret]` tail-call targets (excluding self-entry loops). -/
  secretCalleeAddrs : BitVec 64 → Bool := fun _ => false
  /-- True for verified external `@[secret]` callees returning a heap-object pointer (`%rax`). -/
  secretObjRetAddrs : BitVec 64 → Bool := fun _ => false

/-- Concrete semantics of external calls (`malloc`, verified object-pointer-returning callees,
    and arbitrary unknown callees). -/
structure ExtCallModel where
  onAlloc         : BitVec 64 → ConcState → ConcState
  onCall          : BitVec 64 → ConcState → ConcState
  onSecretObjCall : BitVec 64 → ConcState → ConcState := onCall

/-! ## Bitvector Register, Flag, and Little-Endian Memory Primitives -/

/-- Bitmask for operand width `w`. -/
def widthMask : OpWidth → BitVec 64
  | .w8  => 0x00000000000000ff#64
  | .w16 => 0x000000000000ffff#64
  | .w32 => 0x00000000ffffffff#64
  | .w64 => 0xffffffffffffffff#64

/-- Sign bit position (0-indexed) for operand width `w`. -/
def widthSignBit (w : OpWidth) (v : BitVec 64) : Bool :=
  match w with
  | .w8  => v.getLsbD 7
  | .w16 => v.getLsbD 15
  | .w32 => v.getLsbD 31
  | .w64 => v.getLsbD 63

/-- Sign-extend a value from width `srcW` to 64 bits. -/
def signExtend64 (srcW : OpWidth) (v : BitVec 64) : BitVec 64 :=
  let masked := v &&& widthMask srcW
  if widthSignBit srcW masked then
    masked ||| ~~~(widthMask srcW)
  else
    masked

/-- Read a register at operand width `w` (zero-extended to 64 bits). -/
def readRegW (regs : X86Reg → BitVec 64) (w : OpWidth) (r : X86Reg) : BitVec 64 :=
  regs r &&& widthMask w

/-- Update a register at operand width `w` following x86-64 architectural rules:
    - 64-bit write replaces all 64 bits;
    - 32-bit write zero-extends the low 32 bits to 64 bits;
    - 16-bit and 8-bit writes preserve the upper 48 / 56 bits of the register. -/
def writeRegW (regs : X86Reg → BitVec 64) (w : OpWidth) (r : X86Reg) (v : BitVec 64) :
    X86Reg → BitVec 64 :=
  let newVal :=
    match w with
    | .w64 => v
    | .w32 => v &&& 0x00000000ffffffff#64
    | .w16 => (regs r &&& 0xffffffffffff0000#64) ||| (v &&& 0x000000000000ffff#64)
    | .w8  => (regs r &&& 0xffffffffffffff00#64) ||| (v &&& 0x00000000000000ff#64)
  fun r' => if r' == r then newVal else regs r'

/-- Read `n` consecutive bytes starting at `addr`. -/
def readBytes (mem : BitVec 64 → BitVec 8) (addr : BitVec 64) : Nat → List (BitVec 8)
  | 0     => []
  | n + 1 => mem addr :: readBytes mem (addr + 1#64) n

/-- Little-endian memory load of width `w` (zero-extended to 64 bits). -/
def readMemLE (mem : BitVec 64 → BitVec 8) (addr : BitVec 64) (w : OpWidth) : BitVec 64 :=
  let b (i : Nat) : BitVec 64 := (mem (addr + BitVec.ofNat 64 i)).zeroExtend 64
  match w with
  | .w8 => b 0
  | .w16 => b 0 ||| (b 1 <<< 8)
  | .w32 => b 0 ||| (b 1 <<< 8) ||| (b 2 <<< 16) ||| (b 3 <<< 24)
  | .w64 =>
    b 0 ||| (b 1 <<< 8) ||| (b 2 <<< 16) ||| (b 3 <<< 24) |||
    (b 4 <<< 32) ||| (b 5 <<< 40) ||| (b 6 <<< 48) ||| (b 7 <<< 56)

/-- Write a single byte at `addr`. -/
def writeByte (mem : BitVec 64 → BitVec 8) (addr : BitVec 64) (val : BitVec 8) :
    BitVec 64 → BitVec 8 :=
  fun a => if a == addr then val else mem a

/-- Little-endian memory store of width `w`. -/
def writeMemLE (mem : BitVec 64 → BitVec 8) (addr : BitVec 64) (w : OpWidth) (v : BitVec 64) :
    BitVec 64 → BitVec 8 :=
  let byte (i : Nat) : BitVec 8 := (v >>> (i * 8)).truncate 8
  let m0 := writeByte mem addr (byte 0)
  match w with
  | .w8 => m0
  | .w16 => writeByte m0 (addr + 1#64) (byte 1)
  | .w32 =>
    let m1 := writeByte m0 (addr + 1#64) (byte 1)
    let m2 := writeByte m1 (addr + 2#64) (byte 2)
    writeByte m2 (addr + 3#64) (byte 3)
  | .w64 =>
    let m1 := writeByte m0 (addr + 1#64) (byte 1)
    let m2 := writeByte m1 (addr + 2#64) (byte 2)
    let m3 := writeByte m2 (addr + 3#64) (byte 3)
    let m4 := writeByte m3 (addr + 4#64) (byte 4)
    let m5 := writeByte m4 (addr + 5#64) (byte 5)
    let m6 := writeByte m5 (addr + 6#64) (byte 6)
    writeByte m6 (addr + 7#64) (byte 7)

/-- Compute x86-64 effective address `[base + index * scale + disp]` or `[rip + disp]`. -/
def evalMemAddr (regs : X86Reg → BitVec 64) (nextPc : BitVec 64) (ma : MemAddr) : BitVec 64 :=
  let baseVal : BitVec 64 :=
    if ma.ripRel then nextPc
    else match ma.base with
      | some r => regs r
      | none   => 0#64
  let idxVal : BitVec 64 :=
    match ma.index with
    | some r => regs r * BitVec.ofNat 64 ma.scale
    | none   => 0#64
  baseVal + idxVal + BitVec.ofInt 64 ma.disp

/-- Architectural x86-64 condition code evaluation on `RFlags`. -/
def evalCond (f : RFlags) : CondCode → Bool
  | .o  => f.of_
  | .no => !f.of_
  | .b  => f.cf
  | .ae => !f.cf
  | .e  => f.zf
  | .ne => !f.zf
  | .be => f.cf || f.zf
  | .a  => !f.cf && !f.zf
  | .s  => f.sf
  | .ns => !f.sf
  | .l  => f.sf != f.of_
  | .ge => f.sf == f.of_
  | .le => f.zf || (f.sf != f.of_)
  | .g  => !f.zf && (f.sf == f.of_)

/-- Compute result and `RFlags` for binary ALU operations at width `w`. -/
def evalAlu (op : AluOp) (w : OpWidth) (lhs rhs : BitVec 64) (oldFlags : RFlags) :
    BitVec 64 × RFlags :=
  let mask := widthMask w
  let a := lhs &&& mask
  let b := rhs &&& mask
  let cin : BitVec 64 := if oldFlags.cf then 1#64 else 0#64
  match op with
  | .add =>
    let res := (a + b) &&& mask
    let cf := a.toNat + b.toNat >= (1 <<< w.bitWidth)
    let sf := widthSignBit w res
    let sa := widthSignBit w a
    let sb := widthSignBit w b
    let of_ := (sa == sb) && (sa != sf)
    (res, { cf, zf := res == 0#64, sf, of_ })
  | .adc =>
    let res := (a + b + cin) &&& mask
    let cf := a.toNat + b.toNat + cin.toNat >= (1 <<< w.bitWidth)
    let sf := widthSignBit w res
    let sa := widthSignBit w a
    let sb := widthSignBit w b
    let of_ := (sa == sb) && (sa != sf)
    (res, { cf, zf := res == 0#64, sf, of_ })
  | .sub =>
    let res := (a - b) &&& mask
    let cf := a.toNat < b.toNat
    let sf := widthSignBit w res
    let sa := widthSignBit w a
    let sb := widthSignBit w b
    let of_ := (sa != sb) && (sa != sf)
    (res, { cf, zf := res == 0#64, sf, of_ })
  | .sbb =>
    let res := (a - b - cin) &&& mask
    let cf := a.toNat < b.toNat + cin.toNat
    let sf := widthSignBit w res
    let sa := widthSignBit w a
    let sb := widthSignBit w b
    let of_ := (sa != sb) && (sa != sf)
    (res, { cf, zf := res == 0#64, sf, of_ })
  | .and_ =>
    let res := (a &&& b) &&& mask
    (res, { cf := false, zf := res == 0#64, sf := widthSignBit w res, of_ := false })
  | .or_ =>
    let res := (a ||| b) &&& mask
    (res, { cf := false, zf := res == 0#64, sf := widthSignBit w res, of_ := false })
  | .xor_ =>
    let res := (a ^^^ b) &&& mask
    (res, { cf := false, zf := res == 0#64, sf := widthSignBit w res, of_ := false })

/-- Compute result and `RFlags` for unary ALU operations (`neg`, `not`, `inc`, `dec`). -/
def evalUnary (op : UnaryOp) (w : OpWidth) (v : BitVec 64) (oldFlags : RFlags) :
    BitVec 64 × RFlags :=
  let mask := widthMask w
  let a := v &&& mask
  match op with
  | .neg =>
    let res := (0#64 - a) &&& mask
    let cf := a != 0#64
    let sf := widthSignBit w res
    let of_ := widthSignBit w a && sf
    (res, { cf, zf := res == 0#64, sf, of_ })
  | .not_ =>
    let res := (~~~a) &&& mask
    (res, oldFlags)
  | .inc =>
    let (res, fl) := evalAlu .add w a 1#64 oldFlags
    (res, { fl with cf := oldFlags.cf })
  | .dec =>
    let (res, fl) := evalAlu .sub w a 1#64 oldFlags
    (res, { fl with cf := oldFlags.cf })

/-- Compute result and `RFlags` for shift and rotate operations at width `w`. -/
def evalShift (op : ShiftOp) (w : OpWidth) (v : BitVec 64) (cnt : BitVec 6) (oldFlags : RFlags) :
    BitVec 64 × RFlags :=
  let mask := widthMask w
  let a := v &&& mask
  let bw := w.bitWidth
  let rawCnt := cnt.toNat
  let effCnt := if w == .w64 then rawCnt % 64 else rawCnt % 32
  if effCnt == 0 then
    (a, oldFlags)
  else
    let res :=
      match op with
      | .shl => (a <<< effCnt) &&& mask
      | .shr => (a >>> effCnt) &&& mask
      | .sar =>
        let ext := signExtend64 w a
        (ext.sshiftRight effCnt) &&& mask
      | .rol =>
        let k := effCnt % bw
        if k == 0 then a else ((a <<< k) ||| (a >>> (bw - k))) &&& mask
      | .ror =>
        let k := effCnt % bw
        if k == 0 then a else ((a >>> k) ||| (a <<< (bw - k))) &&& mask
    let cf :=
      match op with
      | .shl => if effCnt ≤ bw then a.getLsbD (bw - effCnt) else false
      | .shr => if effCnt ≤ bw then a.getLsbD (effCnt - 1) else false
      | .sar => if effCnt - 1 < bw then a.getLsbD (effCnt - 1) else widthSignBit w a
      | .rol => res.getLsbD 0
      | .ror => widthSignBit w res
    let of1 :=
      match op with
      | .shl => widthSignBit w res != cf
      | .shr => widthSignBit w a
      | .sar => false
      | .rol => widthSignBit w res != cf
      | .ror => res.getLsbD (bw - 1) != res.getLsbD (bw - 2)
    let fl :=
      match op with
      | .rol | .ror =>
        { oldFlags with cf, of_ := if effCnt == 1 then of1 else oldFlags.of_ }
      | _ =>
        { cf, zf := res == 0#64, sf := widthSignBit w res,
          of_ := if effCnt == 1 then of1 else false }
    (res, fl)

/-- Compute result and `RFlags` for double-precision shifts (`SHLD`/`SHRD`) at width `w`. -/
def evalShiftDouble (left : Bool) (w : OpWidth) (dstVal srcVal : BitVec 64) (cnt : BitVec 6)
    (oldFlags : RFlags) : BitVec 64 × RFlags :=
  let mask := widthMask w
  let a := dstVal &&& mask
  let b := srcVal &&& mask
  let bw := w.bitWidth
  let rawCnt := cnt.toNat
  let effCnt := if w == .w64 then rawCnt % 64 else rawCnt % 32
  if effCnt == 0 || effCnt > bw then
    (a, oldFlags)
  else
    let res :=
      if left then
        ((a <<< effCnt) ||| (b >>> (bw - effCnt))) &&& mask
      else
        ((a >>> effCnt) ||| (b <<< (bw - effCnt))) &&& mask
    let cf :=
      if left then a.getLsbD (bw - effCnt)
      else a.getLsbD (effCnt - 1)
    let of_ :=
      if effCnt == 1 then (widthSignBit w res != widthSignBit w a)
      else false
    (res, { cf, zf := res == 0#64, sf := widthSignBit w res, of_ })

/-- Signed multiply (`IMUL`) result and Intel-exact `CF`/`OF` overflow flags at width `w`. -/
def evalImul (w : OpWidth) (a b : BitVec 64) (oldFlags : RFlags) : BitVec 64 × RFlags :=
  let mask := widthMask w
  let res := ((a &&& mask) * (b &&& mask)) &&& mask
  let sa : BitVec 128 := (signExtend64 w a).signExtend 128
  let sb : BitVec 128 := (signExtend64 w b).signExtend 128
  let prod : BitVec 128 := sa * sb
  let resExt : BitVec 128 := (signExtend64 w res).signExtend 128
  let ov := prod != resExt
  (res, { oldFlags with cf := ov, of_ := ov })

/-- Byte-swap (`BSWAP`) at 32-bit or 64-bit width. -/
def evalBswap (w : OpWidth) (v : BitVec 64) : BitVec 64 :=
  let b (i : Nat) : BitVec 64 := (v >>> (i * 8)) &&& 0xff#64
  match w with
  | .w64 =>
    (b 0 <<< 56) ||| (b 1 <<< 48) ||| (b 2 <<< 40) ||| (b 3 <<< 32) |||
    (b 4 <<< 24) ||| (b 5 <<< 16) ||| (b 6 <<< 8)  ||| b 7
  | _ =>
    (b 0 <<< 24) ||| (b 1 <<< 16) ||| (b 2 <<< 8) ||| b 3

/-! ## Concrete Single-Step and Multi-Step Execution -/

/-- Execute one decoded x86-64 instruction from concrete state `st`.
    Returns `none` if `st.halted` is already true or if `prog.fetch st.pc = none`. -/
def stepConc (prog : Program) (ext : ExtCallModel) (st : ConcState) :
    Option (LeakEvent × ConcState) :=
  if st.halted then none
  else
    match prog.fetch st.pc with
    | none => none
    | some di =>
      let npc := di.nextPc
      let mkEv (memAddrs : List (BitVec 64 × Nat) := [])
               (shiftCount : Option (BitVec 6) := none)
               (varTimeOperands : List (BitVec 64) := [])
               (branchTaken : Option Bool := none)
               (callTarget : Option (BitVec 64) := none)
               (freeResidue : Option (List (BitVec 8)) := none) : LeakEvent :=
        { pc := st.pc, memAddrs, shiftCount, isDoit := di.insn.isDoit,
          varTimeOperands, branchTaken, callTarget, freeResidue }
      match di.insn with
      | .movRR w dst src =>
        let v := readRegW st.regs w src
        some (mkEv, { st with pc := npc, regs := writeRegW st.regs w dst v })
      | .movRI w dst imm =>
        some (mkEv, { st with pc := npc, regs := writeRegW st.regs w dst imm })
      | .movLoad w dst addr =>
        let ea := evalMemAddr st.regs npc addr
        let v := readMemLE st.mem ea w
        some (mkEv (memAddrs := [(ea, w.byteSize)]),
              { st with pc := npc, regs := writeRegW st.regs w dst v })
      | .movStore w addr src =>
        let ea := evalMemAddr st.regs npc addr
        let v := readRegW st.regs w src
        some (mkEv (memAddrs := [(ea, w.byteSize)]),
              { st with pc := npc, mem := writeMemLE st.mem ea w v })
      | .movStoreImm w addr imm =>
        let ea := evalMemAddr st.regs npc addr
        some (mkEv (memAddrs := [(ea, w.byteSize)]),
              { st with pc := npc, mem := writeMemLE st.mem ea w imm })
      | .movzxR srcW dstW dst src =>
        let v := readRegW st.regs srcW src
        some (mkEv, { st with pc := npc, regs := writeRegW st.regs dstW dst v })
      | .movzxHi8 dstW dst src =>
        let v := (st.regs src >>> 8) &&& 0xff#64
        some (mkEv, { st with pc := npc, regs := writeRegW st.regs dstW dst v })
      | .movzxM srcW dstW dst addr =>
        let ea := evalMemAddr st.regs npc addr
        let v := readMemLE st.mem ea srcW
        some (mkEv (memAddrs := [(ea, srcW.byteSize)]),
              { st with pc := npc, regs := writeRegW st.regs dstW dst v })
      | .movsxR srcW dstW dst src =>
        let v := signExtend64 srcW (readRegW st.regs srcW src)
        some (mkEv, { st with pc := npc, regs := writeRegW st.regs dstW dst v })
      | .movsxM srcW dstW dst addr =>
        let ea := evalMemAddr st.regs npc addr
        let v := signExtend64 srcW (readMemLE st.mem ea srcW)
        some (mkEv (memAddrs := [(ea, srcW.byteSize)]),
              { st with pc := npc, regs := writeRegW st.regs dstW dst v })
      | .lea w dst addr =>
        let ea := evalMemAddr st.regs npc addr
        some (mkEv, { st with pc := npc, regs := writeRegW st.regs w dst ea })
      | .push src =>
        let sp' := st.regs .rsp - 8#64
        let v := st.regs src
        let regs' := writeRegW st.regs .w64 .rsp sp'
        let mem' := writeMemLE st.mem sp' .w64 v
        some (mkEv (memAddrs := [(sp', 8)]),
              { st with pc := npc, regs := regs', mem := mem' })
      | .pushM addr =>
        let ea := evalMemAddr st.regs npc addr
        let v := readMemLE st.mem ea .w64
        let sp' := st.regs .rsp - 8#64
        let regs' := writeRegW st.regs .w64 .rsp sp'
        let mem' := writeMemLE st.mem sp' .w64 v
        some (mkEv (memAddrs := [(ea, 8), (sp', 8)]),
              { st with pc := npc, regs := regs', mem := mem' })
      | .pop dst =>
        let sp := st.regs .rsp
        let v := readMemLE st.mem sp .w64
        let regs1 := writeRegW st.regs .w64 .rsp (sp + 8#64)
        let regs2 := writeRegW regs1 .w64 dst v
        some (mkEv (memAddrs := [(sp, 8)]),
              { st with pc := npc, regs := regs2 })
      | .aluRR op w dst src =>
        let (res, fl) := evalAlu op w (readRegW st.regs w dst) (readRegW st.regs w src) st.flags
        some (mkEv, { st with pc := npc, regs := writeRegW st.regs w dst res, flags := fl })
      | .aluRI op w dst imm =>
        let (res, fl) := evalAlu op w (readRegW st.regs w dst) imm st.flags
        some (mkEv, { st with pc := npc, regs := writeRegW st.regs w dst res, flags := fl })
      | .aluRM op w dst addr =>
        let ea := evalMemAddr st.regs npc addr
        let mv := readMemLE st.mem ea w
        let (res, fl) := evalAlu op w (readRegW st.regs w dst) mv st.flags
        some (mkEv (memAddrs := [(ea, w.byteSize)]),
              { st with pc := npc, regs := writeRegW st.regs w dst res, flags := fl })
      | .aluMR op w addr src =>
        let ea := evalMemAddr st.regs npc addr
        let mv := readMemLE st.mem ea w
        let (res, fl) := evalAlu op w mv (readRegW st.regs w src) st.flags
        some (mkEv (memAddrs := [(ea, w.byteSize)]),
              { st with pc := npc, mem := writeMemLE st.mem ea w res, flags := fl })
      | .aluMI op w addr imm =>
        let ea := evalMemAddr st.regs npc addr
        let mv := readMemLE st.mem ea w
        let (res, fl) := evalAlu op w mv imm st.flags
        some (mkEv (memAddrs := [(ea, w.byteSize)]),
              { st with pc := npc, mem := writeMemLE st.mem ea w res, flags := fl })
      | .unaryR op w dst =>
        let (res, fl) := evalUnary op w (readRegW st.regs w dst) st.flags
        some (mkEv, { st with pc := npc, regs := writeRegW st.regs w dst res, flags := fl })
      | .unaryM op w addr =>
        let ea := evalMemAddr st.regs npc addr
        let mv := readMemLE st.mem ea w
        let (res, fl) := evalUnary op w mv st.flags
        some (mkEv (memAddrs := [(ea, w.byteSize)]),
              { st with pc := npc, mem := writeMemLE st.mem ea w res, flags := fl })
      | .imulRR w dst src =>
        let (res, fl) := evalImul w (readRegW st.regs w dst) (readRegW st.regs w src) st.flags
        some (mkEv, { st with pc := npc, regs := writeRegW st.regs w dst res, flags := fl })
      | .imulRM w dst addr =>
        let ea := evalMemAddr st.regs npc addr
        let (res, fl) := evalImul w (readRegW st.regs w dst) (readMemLE st.mem ea w) st.flags
        some (mkEv (memAddrs := [(ea, w.byteSize)]),
              { st with pc := npc, regs := writeRegW st.regs w dst res, flags := fl })
      | .imulRRI w dst src imm =>
        let (res, fl) := evalImul w (readRegW st.regs w src) imm st.flags
        some (mkEv, { st with pc := npc, regs := writeRegW st.regs w dst res, flags := fl })
      | .imulRMI w dst addr imm =>
        let ea := evalMemAddr st.regs npc addr
        let (res, fl) := evalImul w (readMemLE st.mem ea w) imm st.flags
        some (mkEv (memAddrs := [(ea, w.byteSize)]),
              { st with pc := npc, regs := writeRegW st.regs w dst res, flags := fl })
      | .mulR w src =>
        let a := readRegW st.regs w .rax
        let b := readRegW st.regs w src
        match w with
        | .w8 =>
          let prod := (a * b) &&& 0xffff#64
          let ov := (prod &&& 0xff00#64) != 0#64
          some (mkEv, { st with pc := npc, regs := writeRegW st.regs .w16 .rax prod,
                                flags := { st.flags with cf := ov, of_ := ov } })
        | .w16 =>
          let prod := a * b
          let lo := prod &&& 0xffff#64
          let hi := (prod >>> 16) &&& 0xffff#64
          let ov := hi != 0#64
          let r1 := writeRegW st.regs .w16 .rax lo
          let r2 := writeRegW r1 .w16 .rdx hi
          some (mkEv, { st with pc := npc, regs := r2,
                                flags := { st.flags with cf := ov, of_ := ov } })
        | .w32 =>
          let prod := a * b
          let lo := prod &&& 0xffffffff#64
          let hi := prod >>> 32
          let ov := hi != 0#64
          let r1 := writeRegW st.regs .w32 .rax lo
          let r2 := writeRegW r1 .w32 .rdx hi
          some (mkEv, { st with pc := npc, regs := r2,
                                flags := { st.flags with cf := ov, of_ := ov } })
        | .w64 =>
          let prod : BitVec 128 := a.zeroExtend 128 * b.zeroExtend 128
          let lo := prod.truncate 64
          let hi := (prod >>> 64).truncate 64
          let ov := hi != 0#64
          let r1 := writeRegW st.regs .w64 .rax lo
          let r2 := writeRegW r1 .w64 .rdx hi
          some (mkEv, { st with pc := npc, regs := r2,
                                flags := { st.flags with cf := ov, of_ := ov } })
      | .bswap w dst =>
        let res := evalBswap w (readRegW st.regs w dst)
        some (mkEv, { st with pc := npc, regs := writeRegW st.regs w dst res })
      | .btRI w src bit =>
        let a := readRegW st.regs w src
        let cf := a.getLsbD (bit.toNat % w.bitWidth)
        some (mkEv, { st with pc := npc, flags := { st.flags with cf } })
      | .btRR w src bitReg =>
        let a := readRegW st.regs w src
        let idx := (readRegW st.regs w bitReg).toNat % w.bitWidth
        let cf := a.getLsbD idx
        some (mkEv, { st with pc := npc, flags := { st.flags with cf } })
      | .shiftR op w dst cnt =>
        let (cVal, leakCnt) : (BitVec 6 × Option (BitVec 6)) :=
          match cnt with
          | .imm n => (n, none)
          | .cl    =>
            let c : BitVec 6 := (st.regs .rcx).truncate 6
            (c, some c)
        let (res, fl) := evalShift op w (readRegW st.regs w dst) cVal st.flags
        some (mkEv (shiftCount := leakCnt),
              { st with pc := npc, regs := writeRegW st.regs w dst res, flags := fl })
      | .shiftDoubleR left w dst src cnt =>
        let (cVal, leakCnt) : (BitVec 6 × Option (BitVec 6)) :=
          match cnt with
          | .imm n => (n, none)
          | .cl    =>
            let c : BitVec 6 := (st.regs .rcx).truncate 6
            (c, some c)
        let (res, fl) := evalShiftDouble left w (readRegW st.regs w dst) (readRegW st.regs w src) cVal st.flags
        some (mkEv (shiftCount := leakCnt),
              { st with pc := npc, regs := writeRegW st.regs w dst res, flags := fl })
      | .cmpRR w lhs rhs =>
        let (_, fl) := evalAlu .sub w (readRegW st.regs w lhs) (readRegW st.regs w rhs) st.flags
        some (mkEv, { st with pc := npc, flags := fl })
      | .cmpRI w lhs imm =>
        let (_, fl) := evalAlu .sub w (readRegW st.regs w lhs) imm st.flags
        some (mkEv, { st with pc := npc, flags := fl })
      | .cmpRM w lhs addr =>
        let ea := evalMemAddr st.regs npc addr
        let mv := readMemLE st.mem ea w
        let (_, fl) := evalAlu .sub w (readRegW st.regs w lhs) mv st.flags
        some (mkEv (memAddrs := [(ea, w.byteSize)]), { st with pc := npc, flags := fl })
      | .cmpMR w addr rhs =>
        let ea := evalMemAddr st.regs npc addr
        let mv := readMemLE st.mem ea w
        let (_, fl) := evalAlu .sub w mv (readRegW st.regs w rhs) st.flags
        some (mkEv (memAddrs := [(ea, w.byteSize)]), { st with pc := npc, flags := fl })
      | .cmpMI w addr imm =>
        let ea := evalMemAddr st.regs npc addr
        let mv := readMemLE st.mem ea w
        let (_, fl) := evalAlu .sub w mv imm st.flags
        some (mkEv (memAddrs := [(ea, w.byteSize)]), { st with pc := npc, flags := fl })
      | .testRR w lhs rhs =>
        let (_, fl) := evalAlu .and_ w (readRegW st.regs w lhs) (readRegW st.regs w rhs) st.flags
        some (mkEv, { st with pc := npc, flags := fl })
      | .testRI w lhs imm =>
        let (_, fl) := evalAlu .and_ w (readRegW st.regs w lhs) imm st.flags
        some (mkEv, { st with pc := npc, flags := fl })
      | .testMR w addr rhs =>
        let ea := evalMemAddr st.regs npc addr
        let mv := readMemLE st.mem ea w
        let (_, fl) := evalAlu .and_ w mv (readRegW st.regs w rhs) st.flags
        some (mkEv (memAddrs := [(ea, w.byteSize)]), { st with pc := npc, flags := fl })
      | .testMI w addr imm =>
        let ea := evalMemAddr st.regs npc addr
        let mv := readMemLE st.mem ea w
        let (_, fl) := evalAlu .and_ w mv imm st.flags
        some (mkEv (memAddrs := [(ea, w.byteSize)]), { st with pc := npc, flags := fl })
      | .setcc cc dst =>
        let b : BitVec 64 := if evalCond st.flags cc then 1#64 else 0#64
        some (mkEv, { st with pc := npc, regs := writeRegW st.regs .w8 dst b })
      | .cmovcc cc w dst src =>
        let v := if evalCond st.flags cc then readRegW st.regs w src else readRegW st.regs w dst
        some (mkEv, { st with pc := npc, regs := writeRegW st.regs w dst v })
      | .jmpRel rel =>
        let target := di.relTarget rel
        match prog.freeAddrs target with
        | some (payOff, wipeN) =>
          let ptr := if payOff == 0 then st.regs .rdi else st.regs .rdi + BitVec.ofNat 64 payOff
          let residue := readBytes st.mem ptr wipeN
          some (mkEv (callTarget := some target) (freeResidue := some residue),
                { st with pc := target, halted := true })
        | none =>
          if prog.secretCalleeAddrs target then
            some (mkEv (callTarget := some target), { st with pc := target, halted := true })
          else
            some (mkEv (callTarget := some target), { st with pc := target })
      | .jccRel cc rel =>
        let taken := evalCond st.flags cc
        let target := if taken then di.relTarget rel else npc
        some (mkEv (branchTaken := some taken), { st with pc := target })
      | .jmpInd targetReg =>
        let target := st.regs targetReg
        some (mkEv (callTarget := some target), { st with pc := target })
      | .callRel rel =>
        let target := di.relTarget rel
        match prog.freeAddrs target with
        | some (payOff, wipeN) =>
          let ptr := if payOff == 0 then st.regs .rdi else st.regs .rdi + BitVec.ofNat 64 payOff
          let residue := readBytes st.mem ptr wipeN
          some (mkEv (callTarget := some target) (freeResidue := some residue),
                { st with pc := npc })
        | none =>
          if prog.allocAddrs target then
            let st' := ext.onAlloc target st
            some (mkEv (callTarget := some target), { st' with pc := npc, halted := false })
          else if prog.secretObjRetAddrs target then
            let st' := ext.onSecretObjCall target st
            some (mkEv (callTarget := some target), { st' with pc := npc, halted := false })
          else
            let st' := ext.onCall target st
            some (mkEv (callTarget := some target), { st' with pc := npc, halted := false })
      | .callInd targetReg =>
        let target := st.regs targetReg
        let st' := ext.onCall target st
        some (mkEv (callTarget := some target), { st' with pc := npc, halted := false })
      | .ret =>
        some (mkEv, { st with halted := true })
      | .nop =>
        some (mkEv, { st with pc := npc })
      | .clc =>
        some (mkEv, { st with pc := npc, flags := { st.flags with cf := false } })
      | .cqo =>
        let sign : BitVec 64 := if (st.regs .rax).getLsbD 63 then 0xffffffffffffffff#64 else 0#64
        some (mkEv, { st with pc := npc, regs := writeRegW st.regs .w64 .rdx sign })
      -- Explicitly modelled NON-DOIT / variable-time instructions:
      -- Their concrete data operands are directly exposed in `varTimeOperands`.
      | .divR _ w divisor =>
        let lo := readRegW st.regs w .rax
        let hi := readRegW st.regs w .rdx
        let d  := readRegW st.regs w divisor
        let q  := if d == 0#64 then 0#64 else lo / d
        let r  := if d == 0#64 then 0#64 else lo % d
        let regs1 := writeRegW st.regs w .rax q
        let regs2 := writeRegW regs1 w .rdx r
        some (mkEv (varTimeOperands := [lo, hi, d]),
              { st with pc := npc, regs := regs2 })
      | .cdqe =>
        let eax := readRegW st.regs .w32 .rax
        let ext := signExtend64 .w32 eax
        some (mkEv (varTimeOperands := [eax]),
              { st with pc := npc, regs := writeRegW st.regs .w64 .rax ext })
      | .lockAluMI op w addr imm =>
        let ea := evalMemAddr st.regs npc addr
        let mv := readMemLE st.mem ea w
        let (res, fl) := evalAlu op w mv imm st.flags
        some (mkEv (memAddrs := [(ea, w.byteSize)]) (varTimeOperands := [mv, imm]),
              { st with pc := npc, mem := writeMemLE st.mem ea w res, flags := fl })
      | .lockAluMR op w addr src =>
        let ea := evalMemAddr st.regs npc addr
        let mv := readMemLE st.mem ea w
        let sv := readRegW st.regs w src
        let (res, fl) := evalAlu op w mv sv st.flags
        some (mkEv (memAddrs := [(ea, w.byteSize)]) (varTimeOperands := [mv, sv]),
              { st with pc := npc, mem := writeMemLE st.mem ea w res, flags := fl })
      | .simdOp _ =>
        -- Non-DOIT SIMD operation: exposes scalar architectural state and does not guarantee DOIT timing
        some (mkEv (varTimeOperands := [st.regs .rax, st.regs .rdi, st.regs .rsi]),
              { st with pc := npc })
      | .int3 =>
        some (mkEv (varTimeOperands := [st.pc]), { st with halted := true })

/-- Bounded concrete execution collecting the full observable `LeakEvent` trace. -/
def execConc (prog : Program) (ext : ExtCallModel) :
    Nat → ConcState → List LeakEvent × ConcState
  | 0, st => ([], st)
  | fuel + 1, st =>
    match stepConc prog ext st with
    | none => ([], st)
    | some (ev, st') =>
      let (rest, stEnd) := execConc prog ext fuel st'
      (ev :: rest, stEnd)

end Lean.Compiler.BinCheck.Sail
