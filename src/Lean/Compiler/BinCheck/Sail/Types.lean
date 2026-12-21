/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
/-!
# Sail-Aligned x86-64 Scalar Subset Types

Independent architectural types for the x86-64 scalar integer DOIT subset.
This module has ZERO dependencies on `Lean.Compiler.BinCheck.Audit`, `Lean.Compiler.BinCheck.Manifest`,
or any abstract taint state.

TODO: Extend with ARM64 / Mach-O A64 DIT instruction types once the x86-64 ELF
server/enclave verification pipeline is complete.
-/

namespace Lean.Compiler.BinCheck.Sail

/-- The 16 architectural 64-bit x86-64 general-purpose registers in ModR/M encoding order. -/
inductive X86Reg where
  | rax | rcx | rdx | rbx | rsp | rbp | rsi | rdi
  | r8  | r9  | r10 | r11 | r12 | r13 | r14 | r15
  deriving Repr, BEq, DecidableEq, Inhabited

instance : LawfulBEq X86Reg where
  eq_of_beq {a b} h := by cases a <;> cases b <;> first | rfl | contradiction
  rfl {a} := by cases a <;> rfl

def X86Reg.all : List X86Reg :=
  [.rax, .rcx, .rdx, .rbx, .rsp, .rbp, .rsi, .rdi,
   .r8, .r9, .r10, .r11, .r12, .r13, .r14, .r15]

def X86Reg.ofNat4 (n : Nat) : X86Reg :=
  match n % 16 with
  | 0  => .rax | 1  => .rcx | 2  => .rdx | 3  => .rbx
  | 4  => .rsp | 5  => .rbp | 6  => .rsi | 7  => .rdi
  | 8  => .r8  | 9  => .r9  | 10 => .r10 | 11 => .r11
  | 12 => .r12 | 13 => .r13 | 14 => .r14 | _  => .r15

def X86Reg.toNat : X86Reg → Nat
  | .rax => 0  | .rcx => 1  | .rdx => 2  | .rbx => 3
  | .rsp => 4  | .rbp => 5  | .rsi => 6  | .rdi => 7
  | .r8  => 8  | .r9  => 9  | .r10 => 10 | .r11 => 11
  | .r12 => 12 | .r13 => 13 | .r14 => 14 | .r15 => 15

def X86Reg.toString : X86Reg → String
  | .rax => "rax" | .rcx => "rcx" | .rdx => "rdx" | .rbx => "rbx"
  | .rsp => "rsp" | .rbp => "rbp" | .rsi => "rsi" | .rdi => "rdi"
  | .r8  => "r8"  | .r9  => "r9"  | .r10 => "r10" | .r11 => "r11"
  | .r12 => "r12" | .r13 => "r13" | .r14 => "r14" | .r15 => "r15"

instance : ToString X86Reg := ⟨X86Reg.toString⟩

def X86Reg.ofString? (s : String) : Option X86Reg :=
  let s0 := s.trimAscii.toString.toLower
  let s1 := if s0.startsWith "%" then (s0.drop 1).toString else s0
  match s1 with
  | "arg0" | "rdi" | "edi" | "di" | "dil" => some .rdi
  | "arg1" | "rsi" | "esi" | "si" | "sil" => some .rsi
  | "arg2" | "rdx" | "edx" | "dx" | "dl" | "dh" => some .rdx
  | "arg3" | "rcx" | "ecx" | "cx" | "cl" | "ch" => some .rcx
  | "arg4" | "r8"  | "r8d" | "r8w" | "r8b" => some .r8
  | "arg5" | "r9"  | "r9d" | "r9w" | "r9b" => some .r9
  | "arg6" | "r10" | "r10d" | "r10w" | "r10b" => some .r10
  | "arg7" | "r11" | "r11d" | "r11w" | "r11b" => some .r11
  | "rax"  | "eax" | "ax"  | "al" | "ah" => some .rax
  | "rbx"  | "ebx" | "bx"  | "bl" | "bh" => some .rbx
  | "rsp"  | "esp" | "sp"  | "spl" => some .rsp
  | "rbp"  | "ebp" | "bp"  | "bpl" => some .rbp
  | "r12"  | "r12d" | "r12w" | "r12b" => some .r12
  | "r13"  | "r13d" | "r13w" | "r13b" => some .r13
  | "r14"  | "r14d" | "r14w" | "r14b" => some .r14
  | "r15"  | "r15d" | "r15w" | "r15b" => some .r15
  | _ => none

/-- Operand width in x86-64 scalar instructions. -/
inductive OpWidth where
  | w8
  | w16
  | w32
  | w64
  deriving Repr, BEq, DecidableEq, Inhabited

instance : LawfulBEq OpWidth where
  eq_of_beq {a b} h := by cases a <;> cases b <;> first | rfl | contradiction
  rfl {a} := by cases a <;> rfl

def OpWidth.byteSize : OpWidth → Nat
  | .w8  => 1
  | .w16 => 2
  | .w32 => 4
  | .w64 => 8

def OpWidth.bitWidth : OpWidth → Nat
  | .w8  => 8
  | .w16 => 16
  | .w32 => 32
  | .w64 => 64

/-- True if writing to a register at width `w` overwrites the full 64-bit architectural
    register (in x86-64, both 64-bit and 32-bit writes overwrite/zero-extend all 64 bits,
    whereas 8-bit and 16-bit writes preserve the upper bits). -/
def OpWidth.overwritesFullReg : OpWidth → Bool
  | .w64 => true
  | .w32 => true
  | .w16 => false
  | .w8  => false

/-- AT&T canonical width suffix (`b`/`w`/`l`/`q`) for ISA fingerprinting. -/
def OpWidth.suffix : OpWidth → String
  | .w8  => "b"
  | .w16 => "w"
  | .w32 => "l"
  | .w64 => "q"

/-- x86-64 condition codes (excluding parity-flag `0xA`/`0xB`, which fail closed in `DecoderX86`
    since `RFlags` models `{cf, zf, sf, of_}`). -/
inductive CondCode where
  | o | no | b | ae | e | ne | be | a
  | s | ns | l | ge | le | g
  deriving Repr, BEq, DecidableEq, Inhabited

def CondCode.ofNat4? (n : Nat) : Option CondCode :=
  match n % 16 with
  | 0  => some .o  | 1  => some .no | 2  => some .b  | 3  => some .ae
  | 4  => some .e  | 5  => some .ne | 6  => some .be | 7  => some .a
  | 8  => some .s  | 9  => some .ns
  | 10 | 11 => none  -- PF-dependent (jp/jnp/setp/setnp/cmovp/cmovnp): fail closed
  | 12 => some .l  | 13 => some .ge | 14 => some .le | _  => some .g

def CondCode.toString : CondCode → String
  | .o  => "o"  | .no => "no" | .b  => "b"  | .ae => "ae"
  | .e  => "e"  | .ne => "ne" | .be => "be" | .a  => "a"
  | .s  => "s"  | .ns => "ns"
  | .l  => "l"  | .ge => "ge" | .le => "le" | .g  => "g"

/-- x86-64 memory addressing mode: `[base + index * scale + disp]` or `[rip + disp]`. -/
structure MemAddr where
  base   : Option X86Reg := none
  index  : Option X86Reg := none
  scale  : Nat := 1
  disp   : Int := 0
  ripRel : Bool := false
  deriving Repr, BEq, DecidableEq, Inhabited

/-- Binary scalar integer ALU operations (all on Intel DOIT Table 1). -/
inductive AluOp where
  | add | sub | adc | sbb | and_ | or_ | xor_
  deriving Repr, DecidableEq, Inhabited

def AluOp.readsCarry : AluOp → Bool
  | .adc | .sbb => true
  | _ => false

def AluOp.mnemonic : AluOp → String
  | .add  => "add"  | .sub  => "sub"  | .adc => "adc" | .sbb => "sbb"
  | .and_ => "and"  | .or_  => "or"   | .xor_ => "xor"

/-- Unary scalar integer ALU operations (all on Intel DOIT Table 1). -/
inductive UnaryOp where
  | neg | not_ | inc | dec
  deriving Repr, BEq, DecidableEq, Inhabited

def UnaryOp.mnemonic : UnaryOp → String
  | .neg => "neg" | .not_ => "not" | .inc => "inc" | .dec => "dec"

/-- Scalar shift and rotate operations (Intel DOIT for public/immediate shift counts). -/
inductive ShiftOp where
  | shl | shr | sar | rol | ror
  deriving Repr, BEq, DecidableEq, Inhabited

def ShiftOp.mnemonic : ShiftOp → String
  | .shl => "shl" | .shr => "shr" | .sar => "sar" | .rol => "rol" | .ror => "ror"

/-- Shift count operand: immediate constant vs. variable `%cl` register. -/
inductive ShiftCount where
  | imm (n : BitVec 6)
  | cl
  deriving Repr, BEq, DecidableEq, Inhabited

/-- Sail-aligned decoded x86-64 instruction AST for the scalar integer DOIT subset
    plus explicitly decoded non-DOIT hazards (`divR`, `cdqe`, `lock*`, `simdOp`, `int3`). -/
inductive X86Instr where
  -- Data movement (DOIT)
  | movRR       (w : OpWidth) (dst src : X86Reg)
  | movRI       (w : OpWidth) (dst : X86Reg) (imm : BitVec 64)
  | movLoad     (w : OpWidth) (dst : X86Reg) (addr : MemAddr)
  | movStore    (w : OpWidth) (addr : MemAddr) (src : X86Reg)
  | movStoreImm (w : OpWidth) (addr : MemAddr) (imm : BitVec 64)
  | movzxR      (srcW dstW : OpWidth) (dst src : X86Reg)
  | movzxHi8    (dstW : OpWidth) (dst src : X86Reg)
  | movzxM      (srcW dstW : OpWidth) (dst : X86Reg) (addr : MemAddr)
  | movsxR      (srcW dstW : OpWidth) (dst src : X86Reg)
  | movsxM      (srcW dstW : OpWidth) (dst : X86Reg) (addr : MemAddr)
  | lea         (w : OpWidth) (dst : X86Reg) (addr : MemAddr)
  | push        (src : X86Reg)
  | pushM       (addr : MemAddr)
  | pop         (dst : X86Reg)
  -- Scalar ALU / Multiply / Bit-test (DOIT)
  | aluRR       (op : AluOp) (w : OpWidth) (dst src : X86Reg)
  | aluRI       (op : AluOp) (w : OpWidth) (dst : X86Reg) (imm : BitVec 64)
  | aluRM       (op : AluOp) (w : OpWidth) (dst : X86Reg) (addr : MemAddr)
  | aluMR       (op : AluOp) (w : OpWidth) (addr : MemAddr) (src : X86Reg)
  | aluMI       (op : AluOp) (w : OpWidth) (addr : MemAddr) (imm : BitVec 64)
  | unaryR      (op : UnaryOp) (w : OpWidth) (dst : X86Reg)
  | unaryM      (op : UnaryOp) (w : OpWidth) (addr : MemAddr)
  | imulRR      (w : OpWidth) (dst src : X86Reg)
  | imulRM      (w : OpWidth) (dst : X86Reg) (addr : MemAddr)
  | imulRRI     (w : OpWidth) (dst src : X86Reg) (imm : BitVec 64)
  | imulRMI     (w : OpWidth) (dst : X86Reg) (addr : MemAddr) (imm : BitVec 64)
  | mulR        (w : OpWidth) (src : X86Reg)
  | bswap       (w : OpWidth) (dst : X86Reg)
  | btRI        (w : OpWidth) (src : X86Reg) (bit : BitVec 6)
  | btRR        (w : OpWidth) (src bitReg : X86Reg)
  -- Shifts & rotates (DOIT with public/immediate count; secret `%cl` rejected)
  | shiftR       (op : ShiftOp) (w : OpWidth) (dst : X86Reg) (cnt : ShiftCount)
  | shiftDoubleR (left : Bool) (w : OpWidth) (dst src : X86Reg) (cnt : ShiftCount)
  -- Compare / test / conditional set / conditional move (DOIT)
  | cmpRR       (w : OpWidth) (lhs rhs : X86Reg)
  | cmpRI       (w : OpWidth) (lhs : X86Reg) (imm : BitVec 64)
  | cmpRM       (w : OpWidth) (lhs : X86Reg) (addr : MemAddr)
  | cmpMR       (w : OpWidth) (addr : MemAddr) (rhs : X86Reg)
  | cmpMI       (w : OpWidth) (addr : MemAddr) (imm : BitVec 64)
  | testRR      (w : OpWidth) (lhs rhs : X86Reg)
  | testRI      (w : OpWidth) (lhs : X86Reg) (imm : BitVec 64)
  | testMR      (w : OpWidth) (addr : MemAddr) (rhs : X86Reg)
  | testMI      (w : OpWidth) (addr : MemAddr) (imm : BitVec 64)
  | setcc       (cc : CondCode) (dst : X86Reg)
  | cmovcc      (cc : CondCode) (w : OpWidth) (dst src : X86Reg)
  -- Control flow
  | jmpRel      (rel : Int)
  | jccRel      (cc : CondCode) (rel : Int)
  | jmpInd      (target : X86Reg)
  | callRel     (rel : Int)
  | callInd     (target : X86Reg)
  | ret
  -- Structural / DOIT misc
  | nop
  | clc
  | cqo
  -- Explicitly decoded NON-DOIT / variable-time / SIMD / trap instructions
  | divR        (signed : Bool) (w : OpWidth) (divisor : X86Reg)
  | cdqe
  | lockAluMI   (op : AluOp) (w : OpWidth) (addr : MemAddr) (imm : BitVec 64)
  | lockAluMR   (op : AluOp) (w : OpWidth) (addr : MemAddr) (src : X86Reg)
  | simdOp      (mnemonic : String)
  | int3
  deriving Repr, BEq, DecidableEq, Inhabited

/-- Intel x86-64 DOIT + structural allowlist classification on decoded instructions.
    Non-DOIT instructions (`div`/`idiv`, `cdqe`, `lock` atomics, SIMD, `int3`) return `false`. -/
def X86Instr.isDoit : X86Instr → Bool
  | .divR ..      => false
  | .cdqe         => false
  | .lockAluMI .. => false
  | .lockAluMR .. => false
  | .simdOp ..    => false
  | .int3         => false
  | _             => true

/-- Human-readable mnemonic for diagnostics and reporting. -/
def X86Instr.mnemonic : X86Instr → String
  | .movRR ..       => "mov"
  | .movRI ..       => "mov"
  | .movLoad ..     => "mov"
  | .movStore ..    => "mov"
  | .movStoreImm .. => "mov"
  | .movzxR ..      => "movzx"
  | .movzxHi8 ..    => "movzx"
  | .movzxM ..      => "movzx"
  | .movsxR ..      => "movsx"
  | .movsxM ..      => "movsx"
  | .lea ..         => "lea"
  | .push ..        => "push"
  | .pushM ..       => "push"
  | .pop ..         => "pop"
  | .aluRR op ..    => op.mnemonic
  | .aluRI op ..    => op.mnemonic
  | .aluRM op ..    => op.mnemonic
  | .aluMR op ..    => op.mnemonic
  | .aluMI op ..    => op.mnemonic
  | .unaryR op ..   => op.mnemonic
  | .unaryM op ..   => op.mnemonic
  | .imulRR ..      => "imul"
  | .imulRM ..      => "imul"
  | .imulRRI ..     => "imul"
  | .imulRMI ..     => "imul"
  | .mulR ..        => "mul"
  | .bswap ..       => "bswap"
  | .btRI ..        => "bt"
  | .btRR ..        => "bt"
  | .shiftR op ..   => op.mnemonic
  | .shiftDoubleR l .. => if l then "shld" else "shrd"
  | .cmpRR ..       => "cmp"
  | .cmpRI ..       => "cmp"
  | .cmpRM ..       => "cmp"
  | .cmpMR ..       => "cmp"
  | .cmpMI ..       => "cmp"
  | .testRR ..      => "test"
  | .testRI ..      => "test"
  | .testMR ..      => "test"
  | .testMI ..      => "test"
  | .setcc cc _     => "set" ++ cc.toString
  | .cmovcc cc ..   => "cmov" ++ cc.toString
  | .jmpRel _       => "jmp"
  | .jccRel cc _    => "j" ++ cc.toString
  | .jmpInd _       => "jmp*"
  | .callRel _      => "call"
  | .callInd _      => "call*"
  | .ret            => "ret"
  | .nop            => "nop"
  | .clc            => "clc"
  | .cqo            => "cqo"
  | .divR false ..  => "div"
  | .divR true ..   => "idiv"
  | .cdqe           => "cdqe"
  | .lockAluMI op .. => "lock " ++ op.mnemonic
  | .lockAluMR op .. => "lock " ++ op.mnemonic
  | .simdOp m       => m
  | .int3           => "int3"

/-- A single decoded x86-64 instruction with its virtual address and byte length. -/
structure DecodedInsn where
  addr : BitVec 64
  len  : Nat
  insn : X86Instr
  deriving Repr, BEq, DecidableEq, Inhabited

/-- Canonical memory-addressing mode tag for zero-`objdump` ISA fingerprinting
    (matches `dudect_filter.py`'s `classify_x86_64_mem_operand`). -/
def MemAddr.patternTag (a : MemAddr) : String :=
  if a.ripRel then "mem-rip"
  else if a.index.isSome then "mem-sib-indexed"
  else
    match a.base with
    | some .rsp | some .rbp => "mem-stack-base"
    | some _                => "mem-base"
    | none                  => "mem-abs"

/-- Canonical width-qualified opcode tag derived directly from `X86Instr` (zero `objdump`). -/
def X86Instr.opcodeTag : X86Instr → String
  | .movRR w ..          => "mov" ++ w.suffix
  | .movRI w ..          => "mov" ++ w.suffix
  | .movLoad w ..        => "mov" ++ w.suffix
  | .movStore w ..       => "mov" ++ w.suffix
  | .movStoreImm w ..    => "mov" ++ w.suffix
  | .movzxR sw dw ..     => "movz" ++ sw.suffix ++ dw.suffix
  | .movzxHi8 dw ..      => "movzb" ++ dw.suffix
  | .movzxM sw dw ..     => "movz" ++ sw.suffix ++ dw.suffix
  | .movsxR sw dw ..     => "movs" ++ sw.suffix ++ dw.suffix
  | .movsxM sw dw ..     => "movs" ++ sw.suffix ++ dw.suffix
  | .lea w ..            => "lea" ++ w.suffix
  | .push _              => "pushq"
  | .pushM _             => "pushq"
  | .pop _               => "popq"
  | .aluRR op w ..       => op.mnemonic ++ w.suffix
  | .aluRI op w ..       => op.mnemonic ++ w.suffix
  | .aluRM op w ..       => op.mnemonic ++ w.suffix
  | .aluMR op w ..       => op.mnemonic ++ w.suffix
  | .aluMI op w ..       => op.mnemonic ++ w.suffix
  | .unaryR op w ..      => op.mnemonic ++ w.suffix
  | .unaryM op w ..      => op.mnemonic ++ w.suffix
  | .imulRR w ..         => "imul" ++ w.suffix
  | .imulRM w ..         => "imul" ++ w.suffix
  | .imulRRI w ..        => "imul" ++ w.suffix
  | .imulRMI w ..        => "imul" ++ w.suffix
  | .mulR w ..           => "mul" ++ w.suffix
  | .bswap w ..          => "bswap" ++ w.suffix
  | .btRI w ..           => "bt" ++ w.suffix
  | .btRR w ..           => "bt" ++ w.suffix
  | .shiftR op w ..      => op.mnemonic ++ w.suffix
  | .shiftDoubleR l w .. => (if l then "shld" else "shrd") ++ w.suffix
  | .cmpRR w ..          => "cmp" ++ w.suffix
  | .cmpRI w ..          => "cmp" ++ w.suffix
  | .cmpRM w ..          => "cmp" ++ w.suffix
  | .cmpMR w ..          => "cmp" ++ w.suffix
  | .cmpMI w ..          => "cmp" ++ w.suffix
  | .testRR w ..         => "test" ++ w.suffix
  | .testRI w ..         => "test" ++ w.suffix
  | .testMR w ..         => "test" ++ w.suffix
  | .testMI w ..         => "test" ++ w.suffix
  | .setcc cc _          => "set" ++ cc.toString
  | .cmovcc cc w ..      => "cmov" ++ cc.toString ++ w.suffix
  | .jmpRel _            => "jmp"
  | .jccRel cc _         => "j" ++ cc.toString
  | .jmpInd _            => "jmp"
  | .callRel _           => "callq"
  | .callInd _           => "callq"
  | .ret                 => "retq"
  | .nop                 => "nop"
  | .clc                 => "clc"
  | .cqo                 => "cqo"
  | .divR false w _      => "div" ++ w.suffix
  | .divR true w _       => "idiv" ++ w.suffix
  | .cdqe                => "cdqe"
  | .lockAluMI op w ..   => "lock " ++ op.mnemonic ++ w.suffix
  | .lockAluMR op w ..   => "lock " ++ op.mnemonic ++ w.suffix
  | .simdOp m            => m
  | .int3                => "int3"

/-- Canonical `<opcode>:<mem-pattern>` tag derived directly from `X86Instr` (zero `objdump`,
    matching `dudect_filter.py`'s `classify_x86_64_instruction`). -/
def X86Instr.memPatternTag (i : X86Instr) : String :=
  let op := i.opcodeTag
  match i with
  | .ret                    => s!"{op}:ret"
  | .callRel _              => s!"{op}:call-direct"
  | .callInd _              => s!"{op}:call-indirect"
  | .jccRel _ _             => s!"{op}:branch-direct"
  | .jmpRel _               => s!"{op}:branch-direct"
  | .jmpInd _               => s!"{op}:branch-indirect"
  | .push _                 => s!"{op}:stack-push"
  | .pushM addr             => s!"{op}:{addr.patternTag}:load"
  | .pop _                  => s!"{op}:stack-pop"
  | .lea _ _ addr           => s!"{op}:lea-{addr.patternTag}"
  | .movLoad _ _ addr       => s!"{op}:{addr.patternTag}:load"
  | .movzxM _ _ _ addr      => s!"{op}:{addr.patternTag}:load"
  | .movsxM _ _ _ addr      => s!"{op}:{addr.patternTag}:load"
  | .aluRM _ _ _ addr       => s!"{op}:{addr.patternTag}:load"
  | .imulRM _ _ addr        => s!"{op}:{addr.patternTag}:load"
  | .imulRMI _ _ addr _     => s!"{op}:{addr.patternTag}:load"
  | .cmpRM _ _ addr         => s!"{op}:{addr.patternTag}:load"
  | .cmpMR _ addr _         => s!"{op}:{addr.patternTag}:load"
  | .cmpMI _ addr _         => s!"{op}:{addr.patternTag}:load"
  | .testMR _ addr _        => s!"{op}:{addr.patternTag}:load"
  | .testMI _ addr _        => s!"{op}:{addr.patternTag}:load"
  | .movStore _ addr _      => s!"{op}:{addr.patternTag}:store"
  | .movStoreImm _ addr _   => s!"{op}:{addr.patternTag}:store"
  | .aluMR _ _ addr _       => s!"{op}:{addr.patternTag}:rmw"
  | .aluMI _ _ addr _       => s!"{op}:{addr.patternTag}:rmw"
  | .unaryM _ _ addr        => s!"{op}:{addr.patternTag}:rmw"
  | .lockAluMI _ _ addr _   => s!"{op}:{addr.patternTag}:rmw"
  | .lockAluMR _ _ addr _   => s!"{op}:{addr.patternTag}:rmw"
  | _                       => s!"{op}:reg-only"

private def insertSortedUnique (x : String) : List String → List String
  | [] => [x]
  | y :: ys =>
    if x == y then y :: ys
    else if x < y then x :: y :: ys
    else y :: insertSortedUnique x ys

/-- Deterministic sorted unique `(opcodes, opcodeMemPatterns)` ISA fingerprint
    computed directly from raw-decoded `List DecodedInsn` (ZERO `objdump`). -/
def extractSailFingerprint (insns : List DecodedInsn) : List String × List String :=
  insns.foldl (fun (ops, pats) di =>
    (insertSortedUnique di.insn.opcodeTag ops,
     insertSortedUnique di.insn.memPatternTag pats)) ([], [])

/-- Next sequential PC (`addr + len`) in 64-bit wraparound arithmetic. -/
def DecodedInsn.nextPc (di : DecodedInsn) : BitVec 64 :=
  di.addr + BitVec.ofNat 64 di.len

/-- Target PC for a PC-relative branch or call (`nextPc + rel`). -/
def DecodedInsn.relTarget (di : DecodedInsn) (rel : Int) : BitVec 64 :=
  di.nextPc + BitVec.ofInt 64 rel

end Lean.Compiler.BinCheck.Sail
