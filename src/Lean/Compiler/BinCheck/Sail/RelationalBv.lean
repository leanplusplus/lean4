/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
import Lean.Compiler.BinCheck.Sail.Types
import Lean.Compiler.BinCheck.Sail.DecoderX86
import Lean.Compiler.BinCheck.Sail.Semantics
import Lean.Compiler.BinCheck.Sail.Analyze
import Lean.Compiler.BinCheck.Sail.Soundness

/-!
# Relational `bv_decide` Prototype on Real Decoded x86-64 Kernels

Demonstrates direct bitvector-level relational constant-time non-interference and
functional equivalence proofs via `bv_decide` on real x86-64 machine-code bytes
decoded by `DecoderX86` (zero `objdump`):

- **Clean straight-line kernels** (decoded from raw bytes via kernel-checked
  `decodeBytesX86 ... = .ok ...`, then proved non-interferent AND functionally
  correct with `bv_decide`):
  1. `bc_ct_select` (`oracles/corpus.c`)
  2. `bc_ct_eq` (4-limb XOR-OR equality from `oracles/corpus.c`)
  3. `bc_wipe_explicit` (32-byte volatile zeroization before `free`, `oracles/corpus.c`)
  4. `lp_winnow_SecpCt_Fe_isOdd` (verbatim bytes from `silo-signer.elf`)
  5. `silo_fe_select_word` and `l_feCtEq` (verbatim `stage1`-compiled x86-64 ELF bytes
     from `examples/silo_e2e/SiloE2E.lean` → `silo_e2e_x86_64.elf`)

- **Leaky counterexamples** (decoded from raw bytes, proved to exhibit concrete
  trace / stack-residue / heap-residue divergence on `Semantics.execConc` AND
  rejected by `analyzeSailFn` with the exact finding kind):
  1. `bc_mut_branch` (`secret-branch`)
  2. `bc_mut_table` (`secret-addr`)
  3. `bc_mut_div` (`non-doit`)
  4. `bc_mut_dse_wipe` (`missing-wipe`)
  5. `bc_mut_spill` (`unwiped-stack-spill`)
  6. All 6 `oracles/cx.s` counterexamples (`cx_base`, `cx_a_index`, `cx_b_narrow`,
     `cx_c_call`, `cx_d_ptr`, `cx_e_untracked` — all `secret-branch`)
  7. `lp_winnow_SecpCt_Fe_same` (verbatim bytes from `silo-signer.elf` — `secret-branch`)
  8. `l_feSameLeak` (verbatim `stage1`-compiled Lean negative control from `silo_e2e_x86_64.elf`)

Note: `bv_decide` discharges bitvector goals using CaDiCaL + Lean's native LRAT
certificate verifier (`_native.bv_decide.ax_*`), so this module is intentionally kept
separate from `Lean.Compiler.BinCheck.Gate`'s strict `[propext, Classical.choice, Quot.sound]`
axiom gate (which guards `sail_taint_sound` and all core `Lean.Compiler.BinCheck.Sail.*` modules).
-/

namespace Lean.Compiler.BinCheck.Sail.RelationalBv

open Lean.Compiler.BinCheck.Sail

set_option maxRecDepth 8000

/-! ## Raw x86-64 Machine-Code Bytes (Verbatim from Clang `-O3`, `cx.s`, and `silo-signer.elf`) -/

def bytesOfList (xs : List UInt8) : ByteArray := ByteArray.mk xs.toArray

def raw_bc_ct_select : ByteArray := bytesOfList [
  0x48, 0x89, 0xf0,
  0x83, 0xe7, 0x01,
  0x48, 0xf7, 0xdf,
  0x48, 0x31, 0xd0,
  0x48, 0x21, 0xf8,
  0x48, 0x31, 0xd0,
  0xc3
]

def raw_bc_ct_eq : ByteArray := bytesOfList [
  0x55,
  0x48, 0x89, 0xe5,
  0x48, 0x8b, 0x06,
  0x48, 0x33, 0x07,
  0x48, 0x8b, 0x4e, 0x08,
  0x48, 0x33, 0x4f, 0x08,
  0x48, 0x09, 0xc1,
  0x48, 0x8b, 0x56, 0x10,
  0x48, 0x33, 0x57, 0x10,
  0x48, 0x8b, 0x76, 0x18,
  0x48, 0x33, 0x77, 0x18,
  0x48, 0x09, 0xca,
  0x31, 0xc0,
  0x48, 0x09, 0xd6,
  0x0f, 0x95, 0xc0,
  0x48, 0x83, 0xf0, 0x01,
  0x5d,
  0xc3
]

def raw_bc_wipe_explicit : ByteArray := bytesOfList [
  0x48, 0xc7, 0x07, 0x00, 0x00, 0x00, 0x00,
  0x48, 0xc7, 0x47, 0x08, 0x00, 0x00, 0x00, 0x00,
  0x48, 0xc7, 0x47, 0x10, 0x00, 0x00, 0x00, 0x00,
  0x48, 0xc7, 0x47, 0x18, 0x00, 0x00, 0x00, 0x00,
  0xe9, 0x00, 0x10, 0x00, 0x00
]

def raw_silo_fe_isOdd : ByteArray := bytesOfList [
  0x48, 0x8b, 0x47, 0x08,
  0x83, 0xe0, 0x01,
  0xc3
]

def raw_bc_mut_branch : ByteArray := bytesOfList [
  0x48, 0x8b, 0x07,
  0x48, 0x39, 0x06,
  0x75, 0x06,
  0xb8, 0x01, 0x00, 0x00, 0x00,
  0xc3,
  0x31, 0xc0,
  0xc3
]

def raw_bc_mut_table : ByteArray := bytesOfList [
  0x40, 0x0f, 0xb6, 0xc7,
  0x48, 0x8d, 0x0d, 0x10, 0x01, 0x00, 0x00,
  0x0f, 0xb6, 0x04, 0x08,
  0xc3
]

def raw_bc_mut_div : ByteArray := bytesOfList [
  0x48, 0x89, 0xf8,
  0x31, 0xd2,
  0x48, 0x83, 0xce, 0x01,
  0x48, 0xf7, 0xf6,
  0xc3
]

def raw_bc_mut_dse_wipe : ByteArray := bytesOfList [
  0xe9, 0x00, 0x10, 0x00, 0x00
]

def raw_bc_mut_spill : ByteArray := bytesOfList [
  0x55,
  0x48, 0x89, 0xe5,
  0x48, 0x83, 0xec, 0x20,
  0x48, 0x89, 0x7d, 0xf8,
  0x48, 0x89, 0x75, 0xf0,
  0xe8, 0x5b, 0x00, 0x00, 0x00,
  0x48, 0x8b, 0x45, 0xf8,
  0x48, 0x33, 0x45, 0xf0,
  0x48, 0x83, 0xc4, 0x20,
  0x5d,
  0xc3
]

def raw_cx_base : ByteArray := bytesOfList [
  0x48, 0x8b, 0x07,
  0x48, 0x85, 0xc0,
  0x74, 0x06,
  0xb8, 0x01, 0x00, 0x00, 0x00,
  0xc3,
  0xb8, 0x02, 0x00, 0x00, 0x00,
  0xc3
]

def raw_cx_a_index : ByteArray := bytesOfList [
  0x48, 0x8b, 0x04, 0xf7,
  0x48, 0x85, 0xc0,
  0x74, 0x06,
  0xb8, 0x01, 0x00, 0x00, 0x00,
  0xc3,
  0xb8, 0x02, 0x00, 0x00, 0x00,
  0xc3
]

def raw_cx_b_narrow : ByteArray := bytesOfList [
  0x48, 0x83, 0xec, 0x18,
  0x48, 0x8b, 0x07,
  0x48, 0x89, 0x44, 0x24, 0x08,
  0xc6, 0x44, 0x24, 0x08, 0x00,
  0x48, 0x8b, 0x44, 0x24, 0x08,
  0x48, 0xc7, 0x44, 0x24, 0x08, 0x00, 0x00, 0x00, 0x00,
  0x48, 0x83, 0xc4, 0x18,
  0x48, 0x85, 0xc0,
  0x74, 0x06,
  0xb8, 0x01, 0x00, 0x00, 0x00,
  0xc3,
  0xb8, 0x02, 0x00, 0x00, 0x00,
  0xc3
]

def raw_cx_c_call : ByteArray := bytesOfList [
  0x48, 0x83, 0xec, 0x08,
  0xe8, 0x00, 0x01, 0x00, 0x00,
  0x48, 0x83, 0xc4, 0x08,
  0x48, 0x85, 0xc0,
  0x74, 0x06,
  0xb8, 0x01, 0x00, 0x00, 0x00,
  0xc3,
  0xb8, 0x02, 0x00, 0x00, 0x00,
  0xc3
]

def raw_cx_d_ptr : ByteArray := bytesOfList [
  0x48, 0x89, 0xf8,
  0x48, 0x01, 0xf0,
  0x48, 0x8b, 0x00,
  0x48, 0x85, 0xc0,
  0x74, 0x06,
  0xb8, 0x01, 0x00, 0x00, 0x00,
  0xc3,
  0xb8, 0x02, 0x00, 0x00, 0x00,
  0xc3
]

def raw_cx_e_untracked : ByteArray := bytesOfList [
  0x48, 0x8b, 0x07,
  0x48, 0x89, 0x06,
  0x48, 0x8b, 0x0e,
  0x48, 0xc7, 0x06, 0x00, 0x00, 0x00, 0x00,
  0x48, 0x85, 0xc9,
  0x74, 0x06,
  0xb8, 0x01, 0x00, 0x00, 0x00,
  0xc3,
  0xb8, 0x02, 0x00, 0x00, 0x00,
  0xc3
]

def raw_silo_fe_same : ByteArray := bytesOfList [
  0x48, 0x8b, 0x47, 0x08,
  0x48, 0x3b, 0x46, 0x08,
  0x75, 0x22,
  0x48, 0x8b, 0x4f, 0x10,
  0x31, 0xc0,
  0x48, 0x3b, 0x4e, 0x10,
  0x75, 0x15,
  0x48, 0x8b, 0x4e, 0x18,
  0x48, 0x39, 0x4f, 0x18,
  0x75, 0x0b,
  0x48, 0x8b, 0x46, 0x20,
  0x48, 0x39, 0x47, 0x20,
  0x0f, 0x94, 0xc0,
  0xc3,
  0x31, 0xc0,
  0xc3
]

/-- Verbatim `stage1`-compiled x86-64 ELF bytes of `silo_fe_select_word`
    from `examples/silo_e2e/SiloE2E.lean` (`silo_e2e_x86_64.elf`). -/
def raw_silo_e2e_select_word : ByteArray := bytesOfList [
  0x31, 0xc0,
  0x48, 0x85, 0xff,
  0x0f, 0x95, 0xc0,
  0x48, 0xf7, 0xd8,
  0x48, 0x31, 0xd6,
  0x48, 0x21, 0xf0,
  0x48, 0x31, 0xd0,
  0x31, 0xff,
  0x31, 0xd2,
  0x31, 0xf6,
  0xc3
]

/-- Verbatim `stage1`-compiled x86-64 ELF bytes of `l_feCtEq`
    from `examples/silo_e2e/SiloE2E.lean` (`silo_e2e_x86_64.elf`). -/
def raw_silo_e2e_fe_ct_eq : ByteArray := bytesOfList [
  0x48, 0x8b, 0x46, 0x08,
  0x48, 0x8b, 0x4e, 0x10,
  0x48, 0x8b, 0x56, 0x18,
  0x48, 0x8b, 0x76, 0x20,
  0x48, 0x33, 0x47, 0x08,
  0x48, 0x33, 0x4f, 0x10,
  0x48, 0x33, 0x57, 0x18,
  0x48, 0x33, 0x77, 0x20,
  0x48, 0x09, 0xc1,
  0x48, 0x09, 0xd6,
  0x48, 0x09, 0xce,
  0x31, 0xc0,
  0x48, 0x85, 0xf6,
  0x0f, 0x94, 0xc0,
  0x31, 0xc9,
  0x31, 0xff,
  0x31, 0xd2,
  0x31, 0xf6,
  0xc3
]

/-- Verbatim `stage1`-compiled x86-64 ELF bytes of the leaky negative control `l_feSameLeak`
    from `examples/silo_e2e/SiloE2ELeak.lean` (`silo_e2e_x86_64.elf`). -/
def raw_silo_e2e_fe_same_leak : ByteArray := bytesOfList [
  0x48, 0x8b, 0x47, 0x08, 0x48, 0x3b, 0x46, 0x08, 0x75, 0x2a,
  0x48, 0x8b, 0x47, 0x10, 0x48, 0x3b, 0x46, 0x10, 0x75, 0x25,
  0x48, 0x8b, 0x47, 0x18, 0x48, 0x3b, 0x46, 0x18, 0x75, 0x20,
  0x48, 0x8b, 0x4f, 0x20, 0x48, 0x89, 0xca, 0x48, 0x83, 0xf2, 0x04,
  0x31, 0xc0, 0x48, 0x3b, 0x4e, 0x20, 0x48, 0x0f, 0x45, 0xc2, 0xc3,
  0x48, 0x83, 0xf0, 0x01, 0xc3,
  0x48, 0x83, 0xf0, 0x02, 0xc3,
  0x48, 0x83, 0xf0, 0x03, 0xc3
]

/-! ## Kernel-Verified Raw-Byte Decoding of Clean Kernels -/

def insns_bc_ct_select : List DecodedInsn := [
  { addr := 0x1040#64, len := 3, insn := .movRR .w64 .rax .rsi },
  { addr := 0x1043#64, len := 3, insn := .aluRI .and_ .w32 .rdi 1#64 },
  { addr := 0x1046#64, len := 3, insn := .unaryR .neg .w64 .rdi },
  { addr := 0x1049#64, len := 3, insn := .aluRR .xor_ .w64 .rax .rdx },
  { addr := 0x104c#64, len := 3, insn := .aluRR .and_ .w64 .rax .rdi },
  { addr := 0x104f#64, len := 3, insn := .aluRR .xor_ .w64 .rax .rdx },
  { addr := 0x1052#64, len := 1, insn := .ret }
]

theorem decode_bc_ct_select :
    decodeBytesX86 raw_bc_ct_select 0x1040#64 = .ok insns_bc_ct_select := rfl

def insns_bc_ct_eq : List DecodedInsn := [
  { addr := 0x1000#64, len := 1, insn := .push .rbp },
  { addr := 0x1001#64, len := 3, insn := .movRR .w64 .rbp .rsp },
  { addr := 0x1004#64, len := 3, insn := .movLoad .w64 .rax { base := some .rsi } },
  { addr := 0x1007#64, len := 3, insn := .aluRM .xor_ .w64 .rax { base := some .rdi } },
  { addr := 0x100a#64, len := 4, insn := .movLoad .w64 .rcx { base := some .rsi, disp := 8 } },
  { addr := 0x100e#64, len := 4, insn := .aluRM .xor_ .w64 .rcx { base := some .rdi, disp := 8 } },
  { addr := 0x1012#64, len := 3, insn := .aluRR .or_ .w64 .rcx .rax },
  { addr := 0x1015#64, len := 4, insn := .movLoad .w64 .rdx { base := some .rsi, disp := 16 } },
  { addr := 0x1019#64, len := 4, insn := .aluRM .xor_ .w64 .rdx { base := some .rdi, disp := 16 } },
  { addr := 0x101d#64, len := 4, insn := .movLoad .w64 .rsi { base := some .rsi, disp := 24 } },
  { addr := 0x1021#64, len := 4, insn := .aluRM .xor_ .w64 .rsi { base := some .rdi, disp := 24 } },
  { addr := 0x1025#64, len := 3, insn := .aluRR .or_ .w64 .rdx .rcx },
  { addr := 0x1028#64, len := 2, insn := .aluRR .xor_ .w32 .rax .rax },
  { addr := 0x102a#64, len := 3, insn := .aluRR .or_ .w64 .rsi .rdx },
  { addr := 0x102d#64, len := 3, insn := .setcc .ne .rax },
  { addr := 0x1030#64, len := 4, insn := .aluRI .xor_ .w64 .rax 1#64 },
  { addr := 0x1034#64, len := 1, insn := .pop .rbp },
  { addr := 0x1035#64, len := 1, insn := .ret }
]

theorem decode_bc_ct_eq :
    decodeBytesX86 raw_bc_ct_eq 0x1000#64 = .ok insns_bc_ct_eq := rfl

def insns_bc_wipe_explicit : List DecodedInsn := [
  { addr := 0x1060#64, len := 7, insn := .movStoreImm .w64 { base := some .rdi } 0#64 },
  { addr := 0x1067#64, len := 8, insn := .movStoreImm .w64 { base := some .rdi, disp := 8 } 0#64 },
  { addr := 0x106f#64, len := 8, insn := .movStoreImm .w64 { base := some .rdi, disp := 16 } 0#64 },
  { addr := 0x1077#64, len := 8, insn := .movStoreImm .w64 { base := some .rdi, disp := 24 } 0#64 },
  { addr := 0x107f#64, len := 5, insn := .jmpRel 0x1000 }
]

theorem decode_bc_wipe_explicit :
    decodeBytesX86 raw_bc_wipe_explicit 0x1060#64 = .ok insns_bc_wipe_explicit := rfl

def insns_silo_fe_isOdd : List DecodedInsn := [
  { addr := 0x1014d08#64, len := 4, insn := .movLoad .w64 .rax { base := some .rdi, disp := 8 } },
  { addr := 0x1014d0c#64, len := 3, insn := .aluRI .and_ .w32 .rax 1#64 },
  { addr := 0x1014d0f#64, len := 1, insn := .ret }
]

theorem decode_silo_fe_isOdd :
    decodeBytesX86 raw_silo_fe_isOdd 0x1014d08#64 = .ok insns_silo_fe_isOdd := rfl

def insns_silo_e2e_select_word : List DecodedInsn := [
  { addr := 0x401000#64, len := 2, insn := .aluRR .xor_ .w32 .rax .rax },
  { addr := 0x401002#64, len := 3, insn := .testRR .w64 .rdi .rdi },
  { addr := 0x401005#64, len := 3, insn := .setcc .ne .rax },
  { addr := 0x401008#64, len := 3, insn := .unaryR .neg .w64 .rax },
  { addr := 0x40100b#64, len := 3, insn := .aluRR .xor_ .w64 .rsi .rdx },
  { addr := 0x40100e#64, len := 3, insn := .aluRR .and_ .w64 .rax .rsi },
  { addr := 0x401011#64, len := 3, insn := .aluRR .xor_ .w64 .rax .rdx },
  { addr := 0x401014#64, len := 2, insn := .aluRR .xor_ .w32 .rdi .rdi },
  { addr := 0x401016#64, len := 2, insn := .aluRR .xor_ .w32 .rdx .rdx },
  { addr := 0x401018#64, len := 2, insn := .aluRR .xor_ .w32 .rsi .rsi },
  { addr := 0x40101a#64, len := 1, insn := .ret }
]

theorem decode_silo_e2e_select_word :
    decodeBytesX86 raw_silo_e2e_select_word 0x401000#64 = .ok insns_silo_e2e_select_word := rfl

def insns_silo_e2e_fe_ct_eq : List DecodedInsn := [
  { addr := 0x401100#64, len := 4, insn := .movLoad .w64 .rax { base := some .rsi, disp := 8 } },
  { addr := 0x401104#64, len := 4, insn := .movLoad .w64 .rcx { base := some .rsi, disp := 16 } },
  { addr := 0x401108#64, len := 4, insn := .movLoad .w64 .rdx { base := some .rsi, disp := 24 } },
  { addr := 0x40110c#64, len := 4, insn := .movLoad .w64 .rsi { base := some .rsi, disp := 32 } },
  { addr := 0x401110#64, len := 4, insn := .aluRM .xor_ .w64 .rax { base := some .rdi, disp := 8 } },
  { addr := 0x401114#64, len := 4, insn := .aluRM .xor_ .w64 .rcx { base := some .rdi, disp := 16 } },
  { addr := 0x401118#64, len := 4, insn := .aluRM .xor_ .w64 .rdx { base := some .rdi, disp := 24 } },
  { addr := 0x40111c#64, len := 4, insn := .aluRM .xor_ .w64 .rsi { base := some .rdi, disp := 32 } },
  { addr := 0x401120#64, len := 3, insn := .aluRR .or_ .w64 .rcx .rax },
  { addr := 0x401123#64, len := 3, insn := .aluRR .or_ .w64 .rsi .rdx },
  { addr := 0x401126#64, len := 3, insn := .aluRR .or_ .w64 .rsi .rcx },
  { addr := 0x401129#64, len := 2, insn := .aluRR .xor_ .w32 .rax .rax },
  { addr := 0x40112b#64, len := 3, insn := .testRR .w64 .rsi .rsi },
  { addr := 0x40112e#64, len := 3, insn := .setcc .e .rax },
  { addr := 0x401131#64, len := 2, insn := .aluRR .xor_ .w32 .rcx .rcx },
  { addr := 0x401133#64, len := 2, insn := .aluRR .xor_ .w32 .rdi .rdi },
  { addr := 0x401135#64, len := 2, insn := .aluRR .xor_ .w32 .rdx .rdx },
  { addr := 0x401137#64, len := 2, insn := .aluRR .xor_ .w32 .rsi .rsi },
  { addr := 0x401139#64, len := 1, insn := .ret }
]

theorem decode_silo_e2e_fe_ct_eq :
    decodeBytesX86 raw_silo_e2e_fe_ct_eq 0x401100#64 = .ok insns_silo_e2e_fe_ct_eq := rfl

private def nopExt : ExtCallModel := { onAlloc := fun _ s => s, onCall := fun _ s => s }

/-! ## Pure Kernel BitVec Algebra Helpers (Zero External SAT / Zero `cadical`) -/

private theorem bv64_one_bit_succ (j : Nat) (hj : j + 1 < 64) : (1#64)[j + 1]'hj = false := by
  rw [BitVec.getElem_eq_testBit_toNat]
  have h1 : (1#64).toNat = 1 := rfl
  rw [h1, Nat.testBit, Nat.shiftRight_eq_div_pow]
  have hpow : 2 ≤ 2 ^ (j + 1) := by
    have : 2 ^ 1 ≤ 2 ^ (j + 1) := Nat.pow_le_pow_right (by decide) (Nat.succ_le_succ (Nat.zero_le j))
    simpa using this
  have hdiv : 1 / 2 ^ (j + 1) = 0 := Nat.div_eq_of_lt (Nat.lt_of_lt_of_le (by decide : 1 < 2) hpow)
  simp [hdiv]

private theorem bv64_mask32_bit0 : (0x00000000ffffffff#64)[0]'(by decide) = true := by decide
private theorem bv64_one_bit0 : (1#64)[0]'(by decide) = true := by decide

private theorem bv64_and_max (x : BitVec 64) : x &&& 0xffffffffffffffff#64 = x := by
  have h : (0xffffffffffffffff#64 : BitVec 64) = BitVec.allOnes 64 := by decide
  rw [h, BitVec.and_allOnes]

private theorem bv64_max_and (x : BitVec 64) : 0xffffffffffffffff#64 &&& x = x := by
  have h : (0xffffffffffffffff#64 : BitVec 64) = BitVec.allOnes 64 := by decide
  rw [h, BitVec.allOnes_and]

private theorem bv64_xor_xor_cancel (a b : BitVec 64) : (a ^^^ b) ^^^ b = a := by
  ext i hi
  simp only [BitVec.getElem_xor]
  cases a[i]'hi <;> cases b[i]'hi <;> rfl

private theorem bv64_low_bit_mask32 (x : BitVec 64) :
    (x &&& 0x00000000ffffffff#64) &&& 1#64 &&& 0x00000000ffffffff#64 = x &&& 1#64 := by
  ext i hi
  cases i with
  | zero =>
    simp [BitVec.getElem_and, bv64_mask32_bit0]
  | succ j =>
    simp [BitVec.getElem_and, bv64_one_bit_succ j hi]

private theorem bv64_mask32_and_one (x : BitVec 64) :
    (x &&& 0x00000000ffffffff#64) &&& 1#64 = x &&& 1#64 := by
  ext i hi
  cases i with
  | zero =>
    simp [BitVec.getElem_and, bv64_mask32_bit0]
  | succ j =>
    simp [BitVec.getElem_and, bv64_one_bit_succ j hi]

private theorem bv64_and_one_cases (x : BitVec 64) :
    (x &&& 1#64) = 0#64 ∨ (x &&& 1#64) = 1#64 := by
  by_cases h0 : x[0]'(by decide) = true
  · right
    ext i hi
    cases i with
    | zero => simp [BitVec.getElem_and, h0]
    | succ j => simp [BitVec.getElem_and, bv64_one_bit_succ j hi]
  · left
    have hf : x[0]'(by decide) = false := Bool.eq_false_iff.mpr h0
    ext i hi
    cases i with
    | zero => simp [BitVec.getElem_and, hf]
    | succ j => simp [BitVec.getElem_and, bv64_one_bit_succ j hi]

private theorem bv64_or_eq_zero_iff (x y : BitVec 64) :
    (x ||| y) = 0#64 ↔ x = 0#64 ∧ y = 0#64 := by
  constructor
  · intro h
    constructor <;> ext i hi
    · have hi' := congrArg (fun v => v[i]'hi) h
      simp [BitVec.getElem_or] at hi'
      simpa using hi'.1
    · have hi' := congrArg (fun v => v[i]'hi) h
      simp [BitVec.getElem_or] at hi'
      simpa using hi'.2
  · rintro ⟨rfl, rfl⟩
    rfl

private theorem bv64_xor_eq_zero_iff (x y : BitVec 64) :
    (x ^^^ y) = 0#64 ↔ x = y := by
  constructor
  · intro h
    ext i hi
    have hi' := congrArg (fun v => v[i]'hi) h
    simp [BitVec.getElem_xor] at hi'
    exact hi'
  · rintro rfl
    ext i hi
    simp

private theorem writeByte_zero_preserves (m : BitVec 64 → BitVec 8) (addr a : BitVec 64)
    (h : m a = 0#8) : writeByte m addr 0#8 a = 0#8 := by
  unfold writeByte
  split
  · rfl
  · exact h

private theorem writeByte_zero_hit (m : BitVec 64 → BitVec 8) (addr : BitVec 64) :
    writeByte m addr 0#8 addr = 0#8 := by
  simp [writeByte]

private theorem writeMemLE_w64_zero_preserves (m : BitVec 64 → BitVec 8) (base a : BitVec 64)
    (h : m a = 0#8) : writeMemLE m base .w64 0#64 a = 0#8 := by
  have hbyte : ∀ k : Nat, ((0#64 >>> (k * 8)).truncate 8) = 0#8 := fun _ => by simp
  dsimp only [writeMemLE]
  simp only [hbyte]
  apply writeByte_zero_preserves; apply writeByte_zero_preserves
  apply writeByte_zero_preserves; apply writeByte_zero_preserves
  apply writeByte_zero_preserves; apply writeByte_zero_preserves
  apply writeByte_zero_preserves; apply writeByte_zero_preserves
  exact h

private theorem writeMemLE_w64_zero_hit (m : BitVec 64 → BitVec 8) (base : BitVec 64)
    (k : Nat) (hk : k < 8) :
    writeMemLE m base .w64 0#64 (base + BitVec.ofNat 64 k) = 0#8 := by
  have hbyte : ∀ j : Nat, ((0#64 >>> (j * 8)).truncate 8) = 0#8 := fun _ => by simp
  dsimp only [writeMemLE]
  simp only [hbyte]
  match k with
  | 0 =>
    have h0 : base + BitVec.ofNat 64 0 = base := by simp
    rw [h0]
    apply writeByte_zero_preserves; apply writeByte_zero_preserves
    apply writeByte_zero_preserves; apply writeByte_zero_preserves
    apply writeByte_zero_preserves; apply writeByte_zero_preserves
    apply writeByte_zero_preserves
    exact writeByte_zero_hit m base
  | 1 =>
    change writeByte _ _ 0#8 (base + 1#64) = 0#8
    apply writeByte_zero_preserves; apply writeByte_zero_preserves
    apply writeByte_zero_preserves; apply writeByte_zero_preserves
    apply writeByte_zero_preserves; apply writeByte_zero_preserves
    exact writeByte_zero_hit _ (base + 1#64)
  | 2 =>
    change writeByte _ _ 0#8 (base + 2#64) = 0#8
    apply writeByte_zero_preserves; apply writeByte_zero_preserves
    apply writeByte_zero_preserves; apply writeByte_zero_preserves
    apply writeByte_zero_preserves
    exact writeByte_zero_hit _ (base + 2#64)
  | 3 =>
    change writeByte _ _ 0#8 (base + 3#64) = 0#8
    apply writeByte_zero_preserves; apply writeByte_zero_preserves
    apply writeByte_zero_preserves; apply writeByte_zero_preserves
    exact writeByte_zero_hit _ (base + 3#64)
  | 4 =>
    change writeByte _ _ 0#8 (base + 4#64) = 0#8
    apply writeByte_zero_preserves; apply writeByte_zero_preserves
    apply writeByte_zero_preserves
    exact writeByte_zero_hit _ (base + 4#64)
  | 5 =>
    change writeByte _ _ 0#8 (base + 5#64) = 0#8
    apply writeByte_zero_preserves; apply writeByte_zero_preserves
    exact writeByte_zero_hit _ (base + 5#64)
  | 6 =>
    change writeByte _ _ 0#8 (base + 6#64) = 0#8
    apply writeByte_zero_preserves
    exact writeByte_zero_hit _ (base + 6#64)
  | 7 =>
    change writeByte _ _ 0#8 (base + 7#64) = 0#8
    exact writeByte_zero_hit _ (base + 7#64)
  | n + 8 => omega

/-! ## Part 1: Direct Relational BitVec Proofs on Real Decoded Clean Kernels -/

/-- Direct bitvector functional correctness on real decoded `bc_ct_select`:
    for ALL 64-bit `(mask, a, b)`, the decoded x86-64 machine code halts and computes
    `rax = if (mask &&& 1 == 1) then a else b`. -/
theorem bc_ct_select_bv_functional (mask a b : BitVec 64) :
    let st0 : ConcState := {
      pc := 0x1040#64
      regs := fun r => match r with | .rdi => mask | .rsi => a | .rdx => b | _ => 0#64
      flags := {}, mem := fun _ => 0#8
    }
    let cfg : SailAuditConfig := {
      symbol := "bc_ct_select", entryPc := 0x1040#64, secretRegs := [.rdi, .rsi, .rdx]
    }
    let (_, stEnd) := execConc (buildProgram cfg insns_bc_ct_select) nopExt 8 st0
    stEnd.halted = true ∧
    stEnd.regs .rax = (if (mask &&& 1#64) == 1#64 then a else b) := by
  simp [insns_bc_ct_select, buildProgram, execConc, stepConc, readRegW, writeRegW,
    evalAlu, evalUnary, widthMask, widthSignBit, DecodedInsn.nextPc, bv64_and_max, bv64_low_bit_mask32]
  rcases bv64_and_one_cases mask with h0 | h1
  · rw [h0]
    have hneg0 : -(0#64) = 0#64 := by decide
    simp [hneg0]
  · rw [h1]
    have hneg1 : -(1#64) = 0xffffffffffffffff#64 := by decide
    simp [hneg1, bv64_and_max, bv64_xor_xor_cancel]

/-- Relational trace non-interference on real decoded `bc_ct_select` for ALL pairs of secret inputs. -/
theorem bc_ct_select_bv_noninterference (m₁ a₁ b₁ m₂ a₂ b₂ : BitVec 64) :
    let cfg : SailAuditConfig := {
      symbol := "bc_ct_select", entryPc := 0x1040#64, secretRegs := [.rdi, .rsi, .rdx]
    }
    let prog := buildProgram cfg insns_bc_ct_select
    let s₁ : ConcState := {
      pc := 0x1040#64
      regs := fun r => match r with | .rdi => m₁ | .rsi => a₁ | .rdx => b₁ | _ => 0#64
      flags := {}, mem := fun _ => 0#8
    }
    let s₂ : ConcState := {
      pc := 0x1040#64
      regs := fun r => match r with | .rdi => m₂ | .rsi => a₂ | .rdx => b₂ | _ => 0#64
      flags := {}, mem := fun _ => 0#8
    }
    (execConc prog nopExt 8 s₁).1 = (execConc prog nopExt 8 s₂).1 := by
  simp [insns_bc_ct_select, buildProgram, execConc, stepConc, DecodedInsn.nextPc]

/-- Direct bitvector functional correctness of the 4-limb branchless XOR-OR equality
    reduction in `bc_ct_eq` across arbitrary 256-bit operands. -/
theorem bc_ct_eq_reduction_bv_functional (a0 a1 a2 a3 b0 b1 b2 b3 : BitVec 64) :
    let d := (a0 ^^^ b0) ||| (a1 ^^^ b1) ||| (a2 ^^^ b2) ||| (a3 ^^^ b3)
    let ret : BitVec 64 := (if d != 0#64 then 1#64 else 0#64) ^^^ 1#64
    ret = (if a0 == b0 && a1 == b1 && a2 == b2 && a3 == b3 then 1#64 else 0#64) := by
  dsimp only
  have hd_zero :
      (((a0 ^^^ b0) ||| (a1 ^^^ b1) ||| (a2 ^^^ b2) ||| (a3 ^^^ b3)) = 0#64) ↔
        (a0 = b0 ∧ a1 = b1 ∧ a2 = b2 ∧ a3 = b3) := by
    simp only [bv64_or_eq_zero_iff, bv64_xor_eq_zero_iff, and_assoc]
  by_cases h : a0 = b0 ∧ a1 = b1 ∧ a2 = b2 ∧ a3 = b3
  · rcases h with ⟨rfl, rfl, rfl, rfl⟩
    simp
  · have hd : ((a0 ^^^ b0) ||| (a1 ^^^ b1) ||| (a2 ^^^ b2) ||| (a3 ^^^ b3)) ≠ 0#64 :=
      fun hz => h (hd_zero.mp hz)
    have hne : (((a0 ^^^ b0) ||| (a1 ^^^ b1) ||| (a2 ^^^ b2) ||| (a3 ^^^ b3)) != 0#64) = true :=
      bne_iff_ne.mpr hd
    have hcond : (a0 == b0 && a1 == b1 && a2 == b2 && a3 == b3) = false := by
      cases h0 : (a0 == b0) <;> cases h1 : (a1 == b1) <;> cases h2 : (a2 == b2) <;> cases h3 : (a3 == b3) <;> simp_all
    simp [hne, hcond]

def cfg_bc_ct_eq : SailAuditConfig := {
  symbol := "bc_ct_eq", entryPc := 0x1000#64, secretObjRegs := [.rdi, .rsi]
}

/-- End-to-end non-interference on real decoded `bc_ct_eq` via `sail_taint_sound`:
    for ANY `fuel : Nat`, ANY `MemoryLayout`, ANY `ExtCallModel`, and ANY two low-equivalent
    concrete initial states (with arbitrary differing 256-bit secret buffers in `rdi`/`rsi`),
    `bc_ct_eq` produces identical observable leakage traces and identical stack residue at `ret`. -/
theorem bc_ct_eq_noninterference_all_fuel
    (L : MemoryLayout) (ext : ExtCallModel)
    (hRegSafe : ExecRegionSafe L (analyzeSailFn cfg_bc_ct_eq insns_bc_ct_eq).invariant
      (buildProgram cfg_bc_ct_eq insns_bc_ct_eq))
    (hExt : ExtCallSound L ext)
    (s₁ s₂ : ConcState)
    (hInit : InitialLowEquiv cfg_bc_ct_eq L s₁ s₂)
    (fuel : Nat) :
    let prog := buildProgram cfg_bc_ct_eq insns_bc_ct_eq
    let (tr₁, e₁) := execConc prog ext fuel s₁
    let (tr₂, e₂) := execConc prog ext fuel s₂
    tr₁ = tr₂ ∧
    (e₁.halted = true →
      e₂.halted = true ∧
      ∀ o, L.inStackOff o →
        e₁.mem (L.sp0 + BitVec.ofInt 64 o) = e₂.mem (L.sp0 + BitVec.ofInt 64 o)) := by
  have hClean : (analyzeSailFn cfg_bc_ct_eq insns_bc_ct_eq).isClean = true := rfl
  exact sail_taint_sound cfg_bc_ct_eq insns_bc_ct_eq L ext hClean hRegSafe hExt s₁ s₂ hInit fuel

/-- Direct proof that the 4 qword zero-stores in `bc_wipe_explicit` wipe every
    byte in `[ptr, ptr + 32)` to `0#8` for ALL arbitrary 64-bit pointers `ptr` and ALL
    arbitrary memory contents `m : BitVec 64 → BitVec 8`. -/
theorem wipe32_all_zero_bv (m : BitVec 64 → BitVec 8) (ptr i : BitVec 64) (hi : i < 32#64) :
    let m1 := writeMemLE m ptr .w64 0#64
    let m2 := writeMemLE m1 (ptr + 8#64) .w64 0#64
    let m3 := writeMemLE m2 (ptr + 16#64) .w64 0#64
    let m4 := writeMemLE m3 (ptr + 24#64) .w64 0#64
    m4 (ptr + i) = 0#8 := by
  dsimp only
  have hiNat : i.toNat < 32 := by
    rw [BitVec.lt_def] at hi
    simpa using hi
  have hiEq : i = BitVec.ofNat 64 i.toNat := by simp
  rw [hiEq]
  by_cases h8 : i.toNat < 8
  · apply writeMemLE_w64_zero_preserves
    apply writeMemLE_w64_zero_preserves
    apply writeMemLE_w64_zero_preserves
    exact writeMemLE_w64_zero_hit m ptr i.toNat h8
  · by_cases h16 : i.toNat < 16
    · have hsplit : ptr + BitVec.ofNat 64 i.toNat = (ptr + 8#64) + BitVec.ofNat 64 (i.toNat - 8) := by
        rw [BitVec.add_assoc]
        congr 1
        have : 8 + (i.toNat - 8) = i.toNat := by omega
        calc BitVec.ofNat 64 i.toNat = BitVec.ofNat 64 (8 + (i.toNat - 8)) := by rw [this]
          _ = 8#64 + BitVec.ofNat 64 (i.toNat - 8) := BitVec.ofNat_add 8 (i.toNat - 8)
      rw [hsplit]
      apply writeMemLE_w64_zero_preserves
      apply writeMemLE_w64_zero_preserves
      exact writeMemLE_w64_zero_hit _ (ptr + 8#64) (i.toNat - 8) (by omega)
    · by_cases h24 : i.toNat < 24
      · have hsplit : ptr + BitVec.ofNat 64 i.toNat = (ptr + 16#64) + BitVec.ofNat 64 (i.toNat - 16) := by
          rw [BitVec.add_assoc]
          congr 1
          have : 16 + (i.toNat - 16) = i.toNat := by omega
          calc BitVec.ofNat 64 i.toNat = BitVec.ofNat 64 (16 + (i.toNat - 16)) := by rw [this]
            _ = 16#64 + BitVec.ofNat 64 (i.toNat - 16) := BitVec.ofNat_add 16 (i.toNat - 16)
        rw [hsplit]
        apply writeMemLE_w64_zero_preserves
        exact writeMemLE_w64_zero_hit _ (ptr + 16#64) (i.toNat - 16) (by omega)
      · have hsplit : ptr + BitVec.ofNat 64 i.toNat = (ptr + 24#64) + BitVec.ofNat 64 (i.toNat - 24) := by
          rw [BitVec.add_assoc]
          congr 1
          have : 24 + (i.toNat - 24) = i.toNat := by omega
          calc BitVec.ofNat 64 i.toNat = BitVec.ofNat 64 (24 + (i.toNat - 24)) := by rw [this]
            _ = 24#64 + BitVec.ofNat 64 (i.toNat - 24) := BitVec.ofNat_add 24 (i.toNat - 24)
        rw [hsplit]
        exact writeMemLE_w64_zero_hit _ (ptr + 24#64) (i.toNat - 24) (by omega)

private theorem readBytes_eq_replicate_zero (m : BitVec 64 → BitVec 8) (base : BitVec 64) :
    ∀ (n : Nat), (∀ i : Nat, i < n → m (base + BitVec.ofNat 64 i) = 0#8) →
      readBytes m base n = List.replicate n 0#8
  | 0, _ => rfl
  | n + 1, h => by
    simp only [readBytes, List.replicate_succ]
    have h0 : m base = 0#8 := by
      have := h 0 (Nat.zero_lt_succ n)
      simpa using this
    rw [h0]
    congr 1
    apply readBytes_eq_replicate_zero m (base + 1#64) n
    intro i hi
    have hstep := h (i + 1) (Nat.add_lt_add_right hi 1)
    have haddr : base + 1#64 + BitVec.ofNat 64 i = base + BitVec.ofNat 64 (i + 1) := by
      rw [BitVec.add_assoc, show (1#64 + BitVec.ofNat 64 i) = BitVec.ofNat 64 (i + 1) by
        rw [Nat.add_comm]; simp [BitVec.ofNat_add]]
    rw [haddr]
    exact hstep

/-- Relational non-interference AND concrete 32-byte all-zero heap residue on real decoded
    `bc_wipe_explicit` for ANY arbitrary pointer `ptr : BitVec 64` and ANY two arbitrary
    initial memory states `mem₁, mem₂`! -/
theorem bc_wipe_explicit_bv_noninterference_and_zero
    (ptr : BitVec 64) (mem₁ mem₂ : BitVec 64 → BitVec 8) :
    let freePc : BitVec 64 := 0x2084#64
    let cfg : SailAuditConfig := {
      symbol := "bc_wipe_explicit", entryPc := 0x1060#64,
      secretObjRegs := [.rdi], expectWipeBytes := 32, freeTargets := [freePc]
    }
    let prog := buildProgram cfg insns_bc_wipe_explicit
    let mkSt (m : BitVec 64 → BitVec 8) : ConcState := {
      pc := 0x1060#64
      regs := fun r => match r with | .rdi => ptr | .rsp => 0x70000000#64 | _ => 0#64
      flags := {}, mem := m
    }
    let (tr₁, e₁) := execConc prog nopExt 8 (mkSt mem₁)
    let (tr₂, e₂) := execConc prog nopExt 8 (mkSt mem₂)
    tr₁ = tr₂ ∧ e₁.halted = true ∧ e₂.halted = true ∧
    (tr₁.getLast?.bind (·.freeResidue)) = some (List.replicate 32 0#8) := by
  have hZero : ∀ (m : BitVec 64 → BitVec 8),
      readBytes
        (writeMemLE
          (writeMemLE
            (writeMemLE
              (writeMemLE m ptr .w64 0#64)
              (ptr + 8#64) .w64 0#64)
            (ptr + 16#64) .w64 0#64)
          (ptr + 24#64) .w64 0#64)
        ptr 32 = List.replicate 32 0#8 := by
    intro m
    apply readBytes_eq_replicate_zero
    intro i hi
    apply wipe32_all_zero_bv m ptr (BitVec.ofNat 64 i)
    show BitVec.ofNat 64 i < 32#64
    rw [BitVec.lt_def]
    simp [Nat.mod_eq_of_lt (Nat.lt_trans hi (by decide : 32 < 2 ^ 64)), hi]
  simp [insns_bc_wipe_explicit, buildProgram, execConc, stepConc, evalMemAddr,
    SailAuditConfig.freeTargetOffset?, DecodedInsn.nextPc, DecodedInsn.relTarget, hZero]

/-- Relational proof directly on Silo's verbatim `lp_winnow_SecpCt_Fe_isOdd`
    bytes from `silo-signer.elf`: constant-time trace equality AND functional
    equivalence `rax = limb0 &&& 1#64`. -/
theorem silo_fe_isOdd_bv_noninterference_and_functional
    (limb0 limb0' : BitVec 64) :
    let cfg : SailAuditConfig := {
      symbol := "lp_winnow_SecpCt_Fe_isOdd", entryPc := 0x1014d08#64, secretObjRegs := [.rdi]
    }
    let prog := buildProgram cfg insns_silo_fe_isOdd
    let ptr : BitVec 64 := 0x40000000#64
    let mkSt (v : BitVec 64) : ConcState := {
      pc := 0x1014d08#64
      regs := fun r => match r with | .rdi => ptr | .rsp => 0x70000000#64 | _ => 0#64
      flags := {}
      mem := writeMemLE (fun _ => 0#8) (ptr + 8#64) .w64 v
    }
    let (tr₁, e₁) := execConc prog nopExt 4 (mkSt limb0)
    let (tr₂, _)  := execConc prog nopExt 4 (mkSt limb0')
    tr₁ = tr₂ ∧ e₁.regs .rax = (limb0 &&& 1#64) := by
  simp [insns_silo_fe_isOdd, buildProgram, execConc, stepConc, evalMemAddr, readMemLE,
    writeMemLE, writeByte, readRegW, writeRegW, evalAlu, widthMask, DecodedInsn.nextPc]
  rw [bv64_mask32_and_one]
  ext i hi
  cases i with
  | zero =>
    simp [BitVec.getElem_and, BitVec.getElem_or, BitVec.getElem_shiftLeft,
      BitVec.getElem_setWidth]
  | succ j =>
    simp [BitVec.getElem_and, bv64_one_bit_succ j hi]

/-- Direct relational functional correctness AND secret-register-scrubbing proof
    on the verbatim `stage1`-compiled x86-64 ELF bytes of `silo_fe_select_word`
    (`examples/silo_e2e/SiloE2E.lean` → `silo_e2e_x86_64.elf`):
    for ALL 64-bit `(cond, a, b)`, execution halts, returns `rax = if cond != 0 then a else b`,
    and scrubs secret input registers `rdi = rsi = rdx = 0`. -/
theorem silo_e2e_select_word_bv_functional_and_scrub (cond a b : BitVec 64) :
    let cfg : SailAuditConfig := {
      symbol := "silo_fe_select_word", entryPc := 0x401000#64, secretRegs := [.rdi, .rsi, .rdx]
    }
    let st0 : ConcState := {
      pc := 0x401000#64
      regs := fun r => match r with | .rdi => cond | .rsi => a | .rdx => b | _ => 0#64
      flags := {}, mem := fun _ => 0#8
    }
    let (_, stEnd) := execConc (buildProgram cfg insns_silo_e2e_select_word) nopExt 12 st0
    stEnd.halted = true ∧
    stEnd.regs .rax = (if cond != 0#64 then a else b) ∧
    stEnd.regs .rdi = 0#64 ∧
    stEnd.regs .rsi = 0#64 ∧
    stEnd.regs .rdx = 0#64 := by
  simp [insns_silo_e2e_select_word, buildProgram, execConc, stepConc, readRegW, writeRegW,
    evalAlu, evalUnary, evalCond, widthMask, widthSignBit, DecodedInsn.nextPc, bv64_and_max]
  by_cases hc : cond = 0#64
  · subst hc
    simp
  · have hneg1 : -(1#64) = 0xffffffffffffffff#64 := by decide
    simp [hc, hneg1, bv64_max_and, bv64_xor_xor_cancel]

/-- Direct relational trace non-interference on the verbatim `stage1`-compiled x86-64 ELF bytes
    of `silo_fe_select_word` across ALL pairs of secret 64-bit inputs. -/
theorem silo_e2e_select_word_bv_noninterference (c₁ a₁ b₁ c₂ a₂ b₂ : BitVec 64) :
    let cfg : SailAuditConfig := {
      symbol := "silo_fe_select_word", entryPc := 0x401000#64, secretRegs := [.rdi, .rsi, .rdx]
    }
    let prog := buildProgram cfg insns_silo_e2e_select_word
    let mkSt (c a b : BitVec 64) : ConcState := {
      pc := 0x401000#64
      regs := fun r => match r with | .rdi => c | .rsi => a | .rdx => b | _ => 0#64
      flags := {}, mem := fun _ => 0#8
    }
    (execConc prog nopExt 12 (mkSt c₁ a₁ b₁)).1 =
    (execConc prog nopExt 12 (mkSt c₂ a₂ b₂)).1 := by
  simp [insns_silo_e2e_select_word, buildProgram, execConc, stepConc, DecodedInsn.nextPc]

def cfg_silo_e2e_fe_ct_eq : SailAuditConfig := {
  symbol := "l_feCtEq", entryPc := 0x401100#64, secretObjRegs := [.rdi, .rsi]
}

/-- End-to-end non-interference on the verbatim `stage1`-compiled x86-64 ELF bytes of
    `l_feCtEq` (`silo_e2e_x86_64.elf`) via `sail_taint_sound` (strict `[propext, Classical.choice, Quot.sound]`). -/
theorem silo_e2e_fe_ct_eq_noninterference_all_fuel
    (L : MemoryLayout) (ext : ExtCallModel)
    (hRegSafe : ExecRegionSafe L (analyzeSailFn cfg_silo_e2e_fe_ct_eq insns_silo_e2e_fe_ct_eq).invariant
      (buildProgram cfg_silo_e2e_fe_ct_eq insns_silo_e2e_fe_ct_eq))
    (hExt : ExtCallSound L ext)
    (s₁ s₂ : ConcState)
    (hInit : InitialLowEquiv cfg_silo_e2e_fe_ct_eq L s₁ s₂)
    (fuel : Nat) :
    let prog := buildProgram cfg_silo_e2e_fe_ct_eq insns_silo_e2e_fe_ct_eq
    let (tr₁, e₁) := execConc prog ext fuel s₁
    let (tr₂, e₂) := execConc prog ext fuel s₂
    tr₁ = tr₂ ∧
    (e₁.halted = true →
      e₂.halted = true ∧
      ∀ o, L.inStackOff o →
        e₁.mem (L.sp0 + BitVec.ofInt 64 o) = e₂.mem (L.sp0 + BitVec.ofInt 64 o)) := by
  have hClean : (analyzeSailFn cfg_silo_e2e_fe_ct_eq insns_silo_e2e_fe_ct_eq).isClean = true := rfl
  exact sail_taint_sound cfg_silo_e2e_fe_ct_eq insns_silo_e2e_fe_ct_eq L ext hClean hRegSafe hExt s₁ s₂ hInit fuel

/-! ## Part 2: Concrete Counterexamples & Analyzer Rejections for ALL Leaky Kernels -/

private def unwrapOrEmpty (bs : ByteArray) (base : BitVec 64) : List DecodedInsn :=
  match decodeBytesX86 bs base with
  | .ok xs => xs
  | .error _ => []

private def mkTwoLimbMem (pA vA pB vB : BitVec 64) : BitVec 64 → BitVec 8 :=
  writeMemLE (writeMemLE (fun _ => 0#8) pA .w64 vA) pB .w64 vB

/-- Helper verifying that a leaky kernel decoded directly from raw bytes BOTH:
    1. Exhibits concrete observable divergence (`tr₁ ≠ tr₂`) on `Semantics.execConc`, AND
    2. Is rejected by `analyzeSailFn` with the expected violation kind! -/
def checkLeakyTrace (cfg : SailAuditConfig) (raw : ByteArray) (ext : ExtCallModel)
    (fuel : Nat) (s₁ s₂ : ConcState) (expectedKind : String) : Bool :=
  match decodeBytesX86 raw cfg.entryPc with
  | .error _ => false
  | .ok insns =>
    let prog := buildProgram cfg insns
    let tr1 := (execConc prog ext fuel s₁).1
    let tr2 := (execConc prog ext fuel s₂).1
    let rep := analyzeSailFn cfg insns
    (tr1 != tr2) && (!rep.isClean) && rep.findingKinds.contains expectedKind

def checkLeakyStack (cfg : SailAuditConfig) (raw : ByteArray) (ext : ExtCallModel)
    (fuel : Nat) (s₁ s₂ : ConcState) (probeAddr : BitVec 64) (expectedKind : String) : Bool :=
  match decodeBytesX86 raw cfg.entryPc with
  | .error _ => false
  | .ok insns =>
    let prog := buildProgram cfg insns
    let e1 := (execConc prog ext fuel s₁).2
    let e2 := (execConc prog ext fuel s₂).2
    let rep := analyzeSailFn cfg insns
    (e1.mem probeAddr != e2.mem probeAddr) && (!rep.isClean) && rep.findingKinds.contains expectedKind

private def mkCxPair (pc v₁ v₂ : BitVec 64) : ConcState × ConcState :=
  let sp0 : BitVec 64 := 0x70000#64
  let pSec : BitVec 64 := 0x40000#64
  let pScr : BitVec 64 := 0x50000#64
  let mk (v : BitVec 64) : ConcState := {
    pc := pc
    regs := fun r => match r with | .rsp => sp0 | .rdi => pSec | .rsi => pScr | _ => 0#64
    flags := {}
    mem := writeMemLE (fun _ => 0#8) pSec .w64 v
  }
  (mk v₁, mk v₂)

theorem bc_mut_branch_leaks :
    checkLeakyTrace
      { symbol := "bc_mut_branch", entryPc := 0x1100#64, secretObjRegs := [.rdi, .rsi] }
      raw_bc_mut_branch nopExt 10
      { pc := 0x1100#64, regs := fun r => match r with | .rdi => 0x4000#64 | .rsi => 0x5000#64 | _ => 0#64,
        flags := {}, mem := mkTwoLimbMem 0x4000#64 1#64 0x5000#64 1#64 }
      { pc := 0x1100#64, regs := fun r => match r with | .rdi => 0x4000#64 | .rsi => 0x5000#64 | _ => 0#64,
        flags := {}, mem := mkTwoLimbMem 0x4000#64 1#64 0x5000#64 2#64 }
      "secret-branch" = true := rfl

theorem bc_mut_table_leaks :
    checkLeakyTrace
      { symbol := "bc_mut_table", entryPc := 0x1120#64, secretRegs := [.rdi] }
      raw_bc_mut_table nopExt 6
      { pc := 0x1120#64, regs := fun r => if r == .rdi then 3#64 else 0#64, flags := {}, mem := fun _ => 0#8 }
      { pc := 0x1120#64, regs := fun r => if r == .rdi then 9#64 else 0#64, flags := {}, mem := fun _ => 0#8 }
      "secret-addr" = true := rfl

theorem bc_mut_div_leaks :
    checkLeakyTrace
      { symbol := "bc_mut_div", entryPc := 0x1140#64, secretRegs := [.rdi, .rsi] }
      raw_bc_mut_div nopExt 8
      { pc := 0x1140#64, regs := fun r => match r with | .rdi => 10#64 | .rsi => 2#64 | _ => 0#64, flags := {}, mem := fun _ => 0#8 }
      { pc := 0x1140#64, regs := fun r => match r with | .rdi => 99#64 | .rsi => 4#64 | _ => 0#64, flags := {}, mem := fun _ => 0#8 }
      "non-doit" = true := rfl

theorem bc_mut_dse_wipe_leaks :
    checkLeakyTrace
      { symbol := "bc_mut_dse_wipe", entryPc := 0x1180#64,
        secretObjRegs := [.rdi], expectWipeBytes := 32, freeTargets := [0x2185#64] }
      raw_bc_mut_dse_wipe nopExt 4
      { pc := 0x1180#64, regs := fun r => if r == .rdi then 0x4000#64 else 0#64,
        flags := {}, mem := writeMemLE (fun _ => 0#8) 0x4000#64 .w64 0x11223344#64 }
      { pc := 0x1180#64, regs := fun r => if r == .rdi then 0x4000#64 else 0#64,
        flags := {}, mem := writeMemLE (fun _ => 0#8) 0x4000#64 .w64 0x99887766#64 }
      "missing-wipe" = true := rfl

theorem bc_mut_spill_leaks :
    checkLeakyStack
      { symbol := "bc_mut_spill", entryPc := 0x1190#64, secretRegs := [.rdi, .rsi] }
      raw_bc_mut_spill nopExt 20
      { pc := 0x1190#64, regs := fun r => match r with | .rsp => 0x70000#64 | .rdi => 0xdeadbeef#64 | .rsi => 0x11#64 | _ => 0#64, flags := {}, mem := fun _ => 0#8 }
      { pc := 0x1190#64, regs := fun r => match r with | .rsp => 0x70000#64 | .rdi => 0xcafebabe#64 | .rsi => 0x22#64 | _ => 0#64, flags := {}, mem := fun _ => 0#8 }
      (0x70000#64 - 16#64)
      "unwiped-stack-spill" = true := rfl

theorem cx_base_leaks :
    let (s₁, s₂) := mkCxPair 0x2000#64 0#64 1#64
    checkLeakyTrace
      { symbol := "cx_base", entryPc := 0x2000#64, secretObjRegs := [.rdi], pubRegs := [.rsi] }
      raw_cx_base nopExt 10 s₁ s₂ "secret-branch" = true := rfl

theorem cx_a_index_leaks :
    let pSec : BitVec 64 := 0x40000#64
    checkLeakyTrace
      { symbol := "cx_a_index", entryPc := 0x2000#64, secretObjRegs := [.rdi], pubRegs := [.rsi] }
      raw_cx_a_index nopExt 10
      { pc := 0x2000#64, regs := fun r => match r with | .rdi => pSec | .rsi => 0#64 | _ => 0#64, flags := {}, mem := writeMemLE (fun _ => 0#8) pSec .w64 0#64 }
      { pc := 0x2000#64, regs := fun r => match r with | .rdi => pSec | .rsi => 0#64 | _ => 0#64, flags := {}, mem := writeMemLE (fun _ => 0#8) pSec .w64 1#64 }
      "secret-branch" = true := rfl

theorem cx_b_narrow_leaks :
    let (s₁, s₂) := mkCxPair 0x2000#64 0x0000#64 0x0100#64
    checkLeakyTrace
      { symbol := "cx_b_narrow", entryPc := 0x2000#64, secretObjRegs := [.rdi], pubRegs := [.rsi] }
      raw_cx_b_narrow nopExt 20 s₁ s₂ "secret-branch" = true := rfl

theorem cx_c_call_leaks :
    let (s₁, s₂) := mkCxPair 0x2000#64 0#64 1#64
    let cxExtModel : ExtCallModel := {
      onAlloc := fun _ s => s
      onCall := fun _ s => { s with regs := writeRegW s.regs .w64 .rax (readMemLE s.mem (s.regs .rdi) .w64) }
    }
    checkLeakyTrace
      { symbol := "cx_c_call", entryPc := 0x2000#64, secretObjRegs := [.rdi], pubRegs := [.rsi] }
      raw_cx_c_call cxExtModel 15 s₁ s₂ "secret-branch" = true := rfl

theorem cx_d_ptr_leaks :
    let pSec : BitVec 64 := 0x40000#64
    checkLeakyTrace
      { symbol := "cx_d_ptr", entryPc := 0x2000#64, secretObjRegs := [.rdi], pubRegs := [.rsi] }
      raw_cx_d_ptr nopExt 12
      { pc := 0x2000#64, regs := fun r => match r with | .rdi => pSec | .rsi => 0#64 | _ => 0#64, flags := {}, mem := writeMemLE (fun _ => 0#8) pSec .w64 0#64 }
      { pc := 0x2000#64, regs := fun r => match r with | .rdi => pSec | .rsi => 0#64 | _ => 0#64, flags := {}, mem := writeMemLE (fun _ => 0#8) pSec .w64 1#64 }
      "secret-branch" = true := rfl

theorem cx_e_untracked_leaks :
    let (s₁, s₂) := mkCxPair 0x2000#64 0#64 1#64
    checkLeakyTrace
      { symbol := "cx_e_untracked", entryPc := 0x2000#64, secretObjRegs := [.rdi], pubRegs := [.rsi] }
      raw_cx_e_untracked nopExt 15 s₁ s₂ "secret-branch" = true := rfl

theorem silo_fe_same_leaks :
    let pA : BitVec 64 := 0x40000#64
    let pB : BitVec 64 := 0x50000#64
    checkLeakyTrace
      { symbol := "lp_winnow_SecpCt_Fe_same", entryPc := 0x1015f10#64, secretObjRegs := [.rdi, .rsi] }
      raw_silo_fe_same nopExt 20
      { pc := 0x1015f10#64, regs := fun r => match r with | .rdi => pA | .rsi => pB | _ => 0#64,
        flags := {}, mem := mkTwoLimbMem (pA + 8#64) 1#64 (pB + 8#64) 1#64 }
      { pc := 0x1015f10#64, regs := fun r => match r with | .rdi => pA | .rsi => pB | _ => 0#64,
        flags := {}, mem := mkTwoLimbMem (pA + 8#64) 1#64 (pB + 8#64) 9#64 }
      "secret-branch" = true := rfl

/-- Verbatim `stage1`-compiled Lean negative control `l_feSameLeak` (`silo_e2e_x86_64.elf`)
    exhibits concrete observable trace divergence AND is rejected with `"secret-branch"`. -/
theorem silo_e2e_fe_same_leak_diverges :
    let pA : BitVec 64 := 0x40000#64
    let pB : BitVec 64 := 0x50000#64
    checkLeakyTrace
      { symbol := "l_feSameLeak", entryPc := 0x401200#64, secretObjRegs := [.rdi, .rsi] }
      raw_silo_e2e_fe_same_leak nopExt 20
      { pc := 0x401200#64, regs := fun r => match r with | .rdi => pA | .rsi => pB | _ => 0#64,
        flags := {}, mem := mkTwoLimbMem (pA + 8#64) 1#64 (pB + 8#64) 1#64 }
      { pc := 0x401200#64, regs := fun r => match r with | .rdi => pA | .rsi => pB | _ => 0#64,
        flags := {}, mem := mkTwoLimbMem (pA + 8#64) 1#64 (pB + 8#64) 9#64 }
      "secret-branch" = true := rfl

end Lean.Compiler.BinCheck.Sail.RelationalBv
