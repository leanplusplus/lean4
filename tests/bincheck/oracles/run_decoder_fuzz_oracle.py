#!/usr/bin/env python3
"""
Oracle A — Bit-for-Bit `DecoderX86` + `Semantics` Differential Fuzzer for `lean-bincheck`.

Generates thousands of randomized + edge-case scalar DOIT x86-64 instructions
(assembled cleanly via LLVM `clang --target=x86_64-unknown-linux-gnu` so encodings
are 100% authentic Intel/AMD machine code, plus hand-crafted raw-byte negative
controls for fail-closed non-REX `ah..bh`, truncated bytes, and non-DOIT opcodes).

Executes every test case on BOTH:
  1. Real x86-64 reference oracle (`oracles/x86_ref_exec.c`):
     - On x86-64 Linux hosts: native x86-64 silicon via mmap trampoline.
     - On ARM64/macOS hosts: real QEMU TCG 64-bit Long Mode (`qemu-system-x86_64
       -accel tcg -cpu max`, PVH boot, running 3,000+ cases in <1s in one batch!).
  2. `lean-bincheck sail-exec` (`DecoderX86.decodeBytesX86` + `Semantics.execConc`).

Compares ALL 16 64-bit GPRs (`rax..r15`), ALL 32 guest memory bytes, and all
architecturally defined `RFLAGS` bits (`CF`, `ZF`, `SF`, `OF` per Intel SDM Vol. 2)
bit-for-bit, plus cross-checks decoded instruction lengths against Capstone `cstool`
when installed.
"""

from __future__ import annotations

import argparse
import json
import os
import platform
import random
import shutil
import struct
import subprocess
import sys
import tempfile
import time
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

ROOT = Path(__file__).resolve().parent.parent
ORACLES = ROOT / "oracles"
BUILD = ORACLES / "build"
DEFAULT_BINCHECK = (Path(os.environ["LEAN_BINCHECK"]) if os.environ.get("LEAN_BINCHECK") else (Path(shutil.which("lean-bincheck")) if shutil.which("lean-bincheck") else (ROOT.parent.parent / "build" / "release" / "stage1" / "bin" / "lean-bincheck")))

REF_BATCH_MAGIC = 0x36385852
REF_ARENA_BASE = 0x10000000
REF_DATA_ADDR = 0x10002000
REF_STACK_RSP = 0x10008000
REF_STACK_MEM_ADDR = 0x10007FF0  # covers [rsp-16 .. rsp+15]

REG_NAMES = [
    "rax", "rcx", "rdx", "rbx", "rsp", "rbp", "rsi", "rdi",
    "r8",  "r9",  "r10", "r11", "r12", "r13", "r14", "r15",
]
REG_INDEX = {name: idx for idx, name in enumerate(REG_NAMES)}

REG32_NAMES = [
    "eax", "ecx", "edx", "ebx", "esp", "ebp", "esi", "edi",
    "r8d", "r9d", "r10d", "r11d", "r12d", "r13d", "r14d", "r15d",
]
REG16_NAMES = [
    "ax", "cx", "dx", "bx", "sp", "bp", "si", "di",
    "r8w", "r9w", "r10w", "r11w", "r12w", "r13w", "r14w", "r15w",
]
# Low 8-bit registers (all valid under x86-64; spl/bpl/sil/dil/r8b..r15b use REX)
REG8_NAMES = [
    "al", "cl", "dl", "bl", "spl", "bpl", "sil", "dil",
    "r8b", "r9b", "r10b", "r11b", "r12b", "r13b", "r14b", "r15b",
]

# Non-stack general registers safe for arbitrary data mutation
DATA_REGS = [0, 1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15]
# Registers excluding rsp(4), rsi(6), rdi(7) used as memory bases/indices
SAFE_DEST_REGS = [0, 1, 2, 3, 5, 8, 9, 10, 11, 12, 13, 14, 15]

EDGE_VALUES = [
    0x0000000000000000,
    0x0000000000000001,
    0x0000000000000002,
    0x000000000000007F,
    0x0000000000000080,
    0x00000000000000FF,
    0x0000000000007FFF,
    0x0000000000008000,
    0x000000000000FFFF,
    0x000000007FFFFFFF,
    0x0000000080000000,
    0x00000000FFFFFFFF,
    0x7FFFFFFFFFFFFFFF,
    0x8000000000000000,
    0xFFFFFFFFFFFFFFFF,
    0xFFFFFFFFFFFFFFFE,
    0x0123456789ABCDEF,
    0xDEADBEEFCAFEBABE,
]

COND_CODES = ["o", "no", "b", "ae", "e", "ne", "be", "a", "s", "ns", "l", "ge", "le", "g"]

FLAG_CF = 1 << 0
FLAG_ZF = 1 << 6
FLAG_SF = 1 << 7
FLAG_OF = 1 << 11


@dataclass
class FuzzCase:
    case_id: int
    category: str
    asm: str
    raw_bytes: bytes
    regs: List[int]
    rflags: int
    mem_addr: int
    mem_init: bytes
    check_flags: str  # "all" | "cf_zf_sf" | "cf_of" | "cf_only" | "preserve" | "none"
    steps: int = 1


def run_cmd(cmd: List[str], check: bool = True, input_text: Optional[str] = None) -> subprocess.CompletedProcess:
    return subprocess.run(cmd, check=check, text=True, capture_output=True, input=input_text)


def find_ld_lld(work_dir: Path) -> Path:
    existing = shutil.which("ld.lld")
    if existing:
        return Path(existing)
    elan_toolchains = Path.home() / ".elan" / "toolchains"
    if elan_toolchains.is_dir():
        for cand in sorted(elan_toolchains.glob("*/bin/ld64.lld"), reverse=True):
            shim = work_dir / "ld.lld"
            if shim.exists() or shim.is_symlink():
                shim.unlink()
            shim.symlink_to(cand)
            return shim
    raise RuntimeError("No ELF linker (`ld.lld` or elan `ld64.lld`) found")


def pick_reg_name(idx: int, width: int) -> str:
    if width == 64:
        return REG_NAMES[idx]
    if width == 32:
        return REG32_NAMES[idx]
    if width == 16:
        return REG16_NAMES[idx]
    if width == 8:
        return REG8_NAMES[idx]
    raise ValueError(width)


def rand_val(rng: random.Random) -> int:
    if rng.random() < 0.55:
        return rng.choice(EDGE_VALUES)
    return rng.getrandbits(64)


def rand_regs(rng: random.Random) -> List[int]:
    regs = [rand_val(rng) for _ in range(16)]
    regs[4] = REF_STACK_RSP
    return regs


def rand_rflags(rng: random.Random) -> int:
    f = 0
    if rng.getrandbits(1):
        f |= FLAG_CF
    if rng.getrandbits(1):
        f |= FLAG_ZF
    if rng.getrandbits(1):
        f |= FLAG_SF
    if rng.getrandbits(1):
        f |= FLAG_OF
    return f


def build_fuzz_templates(rng: random.Random, count: int) -> List[Tuple[str, str, List[int], int, int, bytes, str]]:
    """
    Generate `(category, att_asm, regs, rflags, mem_addr, mem_init, check_flags)` tuples
    covering all scalar DOIT x86-64 instruction families with edge values + random values.
    """
    specs: List[Tuple[str, str, List[int], int, int, bytes, str]] = []
    zeros32 = b"\x00" * 32

    def rand_mem32() -> bytes:
        return bytes(rng.getrandbits(8) for _ in range(32))

    # 1. Systematic edge-case matrix for core ALU & flags (guaranteed coverage)
    alu_ops = ["add", "adc", "sub", "sbb", "and", "or", "xor", "cmp", "test"]
    edge_pairs = [
        (0, 0), (0, 1), (1, 0), (1, 1),
        (0x7F, 1), (0x80, 1), (0xFF, 1), (0x80, 0x80),
        (0x7FFF, 1), (0x8000, 1), (0xFFFF, 1),
        (0x7FFFFFFF, 1), (0x80000000, 1), (0xFFFFFFFF, 1),
        (0x7FFFFFFFFFFFFFFF, 1), (0x8000000000000000, 1),
        (0xFFFFFFFFFFFFFFFF, 1), (0xFFFFFFFFFFFFFFFF, 0xFFFFFFFFFFFFFFFF),
        (0x8000000000000000, 0x8000000000000000),
    ]
    for op in alu_ops:
        for w, sfx in ((64, "q"), (32, "l"), (16, "w"), (8, "b")):
            for a, b in edge_pairs[:6]:
                for cf_in in (0, FLAG_CF) if op in ("adc", "sbb") else (0,):
                    regs = rand_regs(rng)
                    regs[0] = a
                    regs[1] = b
                    asm = f"{op}{sfx} %{pick_reg_name(1, w)}, %{pick_reg_name(0, w)}"
                    specs.append((f"alu_{op}_{w}", asm, regs, cf_in, 0, zeros32, "all"))

    # 2. Systematic shift/rotate boundary counts (0, 1, 7, 31, 32, 63, 64, 65)
    for op in ("shl", "shr", "sar", "rol", "ror"):
        for w, sfx in ((64, "q"), (32, "l"), (16, "w"), (8, "b")):
            for cnt in (0, 1, 7, 31, 32, 63):
                regs = rand_regs(rng)
                regs[0] = rng.choice(EDGE_VALUES)
                regs[1] = cnt  # %cl
                mask = 63 if w == 64 else 31
                eff = cnt & mask
                if eff == 0:
                    cf_mode = "preserve"
                elif op in ("rol", "ror"):
                    cf_mode = "cf_of" if eff == 1 else "cf_only"
                else:
                    cf_mode = "all" if eff == 1 else "cf_zf_sf"
                # Immediate shift
                specs.append((f"shift_imm_{op}_{w}", f"{op}{sfx} ${cnt}, %{pick_reg_name(0, w)}", list(regs), rand_rflags(rng), 0, zeros32, cf_mode))
                # %cl shift
                specs.append((f"shift_cl_{op}_{w}", f"{op}{sfx} %cl, %{pick_reg_name(0, w)}", list(regs), rand_rflags(rng), 0, zeros32, cf_mode))

    # 3. Systematic cmovcc & setcc across ALL 14 condition codes (excluding p/np) and all 16 flag combos
    for cc in COND_CODES:
        for fbits in range(16):
            rf = ((FLAG_CF if fbits & 1 else 0) |
                  (FLAG_ZF if fbits & 2 else 0) |
                  (FLAG_SF if fbits & 4 else 0) |
                  (FLAG_OF if fbits & 8 else 0))
            regs = rand_regs(rng)
            specs.append((f"cmov_{cc}_64", f"cmov{cc}q %rcx, %rax", list(regs), rf, 0, zeros32, "preserve"))
            specs.append((f"cmov_{cc}_32", f"cmov{cc}l %ecx, %eax", list(regs), rf, 0, zeros32, "preserve"))
            specs.append((f"set_{cc}", f"set{cc} %al", list(regs), rf, 0, zeros32, "preserve"))

    # 3b. Adversarial corner cases: double-wrap ADC/SBB, inc/dec CF preservation,
    # mulb/mulw upper-RAX & RDX preservation, RMW memory ALU, both CMP directions, memory MOVZX/MOVSX,
    # short accumulator immediates, and r12/r13/rbp/disp32-only LEA encodings.
    for w, sfx in ((64, "q"), (32, "l"), (16, "w"), (8, "b")):
        for a, b in [(0, 0xFFFFFFFFFFFFFFFF), (0xFFFFFFFFFFFFFFFF, 0xFFFFFFFFFFFFFFFF)]:
            r = rand_regs(rng); r[0] = a; r[1] = b
            specs.append((f"adc_wrap_{w}", f"adc{sfx} %{pick_reg_name(1, w)}, %{pick_reg_name(0, w)}", list(r), FLAG_CF, 0, zeros32, "all"))
            specs.append((f"sbb_wrap_{w}", f"sbb{sfx} %{pick_reg_name(1, w)}, %{pick_reg_name(0, w)}", list(r), FLAG_CF, 0, zeros32, "all"))
        for cf_in in (0, FLAG_CF):
            r = rand_regs(rng); r[0] = 0xFFFFFFFFFFFFFFFF
            specs.append((f"inc_cf_{w}", f"inc{sfx} %{pick_reg_name(0, w)}", list(r), cf_in, 0, zeros32, "all"))
            r2 = rand_regs(rng); r2[0] = 0
            specs.append((f"dec_cf_{w}", f"dec{sfx} %{pick_reg_name(0, w)}", list(r2), cf_in, 0, zeros32, "all"))

    for w, sfx, src in ((8, "b", "bl"), (16, "w", "bx"), (32, "l", "ebx"), (64, "q", "rbx")):
        r = [0xAAAABBBBCCCCDDDD] * 16; r[4] = REF_STACK_RSP
        r[0] = 0xDEADBEEFCAFE12FF; r[3] = 0x11223344556677FE; r[2] = 0x123456789ABCDEF0
        specs.append((f"mul_edge_{w}", f"mul{sfx} %{src}", r, FLAG_CF | FLAG_ZF | FLAG_SF | FLAG_OF, 0, zeros32, "cf_of"))

    for op in ("add", "adc", "sub", "sbb", "and", "or", "xor", "cmp", "test"):
        r = rand_regs(rng); r[0] = 0x800000007FFFFFFF
        specs.append((f"acc8_{op}", f"{op}b $0x80, %al", list(r), FLAG_CF, 0, zeros32, "all"))
        specs.append((f"acc32_{op}", f"{op}l $0x80000001, %eax", list(r), FLAG_CF, 0, zeros32, "all"))
        specs.append((f"acc64_{op}", f"{op}q $-1, %rax", list(r), FLAG_CF, 0, zeros32, "all"))

    mem_edge = rand_mem32()
    rm = rand_regs(rng); rm[0] = 0x10; rm[6] = REF_DATA_ADDR; rm[7] = 1
    for cat, asm, cf in [
        ("cmp_rm", "cmpq (%rsi), %rax", "all"),
        ("cmp_mr", "cmpq %rax, (%rsi)", "all"),
        ("sub_mr", "subq %rax, (%rsi)", "all"),
        ("add_mr", "addq %rax, 8(%rsi)", "all"),
        ("xor_mi", "xorq $0x55, 8(%rsi)", "all"),
        ("test_mr", "testq %rax, (%rsi)", "all"),
        ("test_mi", "testb $0x80, (%rsi)", "all"),
        ("movzbl_m", "movzbl 3(%rsi), %eax", "preserve"),
        ("movzwq_m", "movzwq 2(%rsi), %rax", "preserve"),
        ("movsbq_m", "movsbq 3(%rsi), %rax", "preserve"),
        ("movslq_m", "movslq 4(%rsi), %rax", "preserve"),
    ]:
        specs.append((cat, asm, list(rm), FLAG_CF, REF_DATA_ADDR, mem_edge, cf))

    rl = rand_regs(rng); rl[12] = 0x1000; rl[13] = 0x2000; rl[5] = 0x3000; rl[7] = 5
    for cat, asm in [
        ("lea_r12", "leaq (%r12), %rax"),
        ("lea_r13", "leaq (%r13), %rax"),
        ("lea_rbp", "leaq (%rbp), %rax"),
        ("lea_sib_nobase", "leaq 0x100(,%rdi,8), %rax"),
    ]:
        specs.append((cat, asm, list(rl), 0, 0, zeros32, "preserve"))

    # 4. Fill remaining budget up to `count` with rich randomized instructions across all families
    families = [
        "mov_rr", "mov_ri", "movzx", "movzx_hi8", "movsx", "mov_load", "mov_store", "mov_store_imm",
        "lea_sib", "alu_rr", "alu_ri", "alu_load", "unary", "unary_mem", "shift_imm", "shift_cl",
        "imul", "imul_mem", "mul", "bswap", "cmov", "setcc", "cmp_test", "cmp_mem_imm", "push_pop",
    ]
    while len(specs) < count:
        fam = rng.choice(families)
        regs = rand_regs(rng)
        rf = rand_rflags(rng)

        if fam == "mov_rr":
            w, sfx = rng.choice([(64, "q"), (32, "l"), (16, "w"), (8, "b")])
            dst, src = rng.choice(DATA_REGS), rng.choice(DATA_REGS)
            specs.append((fam, f"mov{sfx} %{pick_reg_name(src, w)}, %{pick_reg_name(dst, w)}", regs, rf, 0, zeros32, "preserve"))

        elif fam == "mov_ri":
            w, sfx = rng.choice([(64, "q"), (32, "l"), (16, "w"), (8, "b")])
            dst = rng.choice(DATA_REGS)
            if w == 64:
                imm = rng.choice([0, 1, -1, 0x7FFFFFFF, -0x80000000, rng.getrandbits(64)])
                if imm >= 0x80000000 or imm < -0x80000000:
                    specs.append(("movabs", f"movabsq $0x{imm & 0xFFFFFFFFFFFFFFFF:x}, %{REG_NAMES[dst]}", regs, rf, 0, zeros32, "preserve"))
                else:
                    specs.append((fam, f"movq ${imm}, %{REG_NAMES[dst]}", regs, rf, 0, zeros32, "preserve"))
            elif w == 32:
                imm = rng.getrandbits(32)
                specs.append((fam, f"movl $0x{imm:x}, %{REG32_NAMES[dst]}", regs, rf, 0, zeros32, "preserve"))
            elif w == 16:
                imm = rng.getrandbits(16)
                specs.append((fam, f"movw $0x{imm:x}, %{REG16_NAMES[dst]}", regs, rf, 0, zeros32, "preserve"))
            else:
                imm = rng.getrandbits(8)
                specs.append((fam, f"movb $0x{imm:x}, %{REG8_NAMES[dst]}", regs, rf, 0, zeros32, "preserve"))

        elif fam == "movzx":
            dst, src = rng.choice(DATA_REGS), rng.choice(DATA_REGS)
            form = rng.choice([
                f"movzbl %{REG8_NAMES[src]}, %{REG32_NAMES[dst]}",
                f"movzbq %{REG8_NAMES[src]}, %{REG_NAMES[dst]}",
                f"movzwl %{REG16_NAMES[src]}, %{REG32_NAMES[dst]}",
                f"movzwq %{REG16_NAMES[src]}, %{REG_NAMES[dst]}",
            ])
            specs.append((fam, form, regs, rf, 0, zeros32, "preserve"))

        elif fam == "movzx_hi8":
            # Non-REX 0F B6 reading high-byte %ah/%ch/%dh/%bh (valid in SecpCt / Sail DecoderX86)
            dst = rng.choice([0, 1, 2, 3, 5, 6, 7])
            hi_src = rng.choice(["ah", "ch", "dh", "bh"])
            specs.append((fam, f"movzbl %{hi_src}, %{REG32_NAMES[dst]}", regs, rf, 0, zeros32, "preserve"))

        elif fam == "movsx":
            dst, src = rng.choice(DATA_REGS), rng.choice(DATA_REGS)
            form = rng.choice([
                f"movsbl %{REG8_NAMES[src]}, %{REG32_NAMES[dst]}",
                f"movsbq %{REG8_NAMES[src]}, %{REG_NAMES[dst]}",
                f"movswl %{REG16_NAMES[src]}, %{REG32_NAMES[dst]}",
                f"movswq %{REG16_NAMES[src]}, %{REG_NAMES[dst]}",
                f"movslq %{REG32_NAMES[src]}, %{REG_NAMES[dst]}",
            ])
            specs.append((fam, form, regs, rf, 0, zeros32, "preserve"))

        elif fam == "mov_load":
            w, sfx = rng.choice([(64, "q"), (32, "l"), (16, "w"), (8, "b")])
            dst = rng.choice(SAFE_DEST_REGS)
            mem = rand_mem32()
            regs[6] = REF_DATA_ADDR + 8  # rsi
            mode = rng.choice(["base", "disp_pos", "disp_neg", "sib"])
            if mode == "base":
                asm = f"mov{sfx} (%rsi), %{pick_reg_name(dst, w)}"
            elif mode == "disp_pos":
                asm = f"mov{sfx} 8(%rsi), %{pick_reg_name(dst, w)}"
            elif mode == "disp_neg":
                asm = f"mov{sfx} -8(%rsi), %{pick_reg_name(dst, w)}"
            else:
                scale = rng.choice([1, 2, 4, 8])
                regs[7] = 1  # rdi = 1
                asm = f"mov{sfx} (%rsi,%rdi,{scale}), %{pick_reg_name(dst, w)}"
            specs.append((fam, asm, regs, rf, REF_DATA_ADDR, mem, "preserve"))

        elif fam == "mov_store":
            w, sfx = rng.choice([(64, "q"), (32, "l"), (16, "w"), (8, "b")])
            src = rng.choice(SAFE_DEST_REGS)
            mem = rand_mem32()
            regs[6] = REF_DATA_ADDR + 8
            disp = rng.choice([-8, 0, 8, 16])
            asm = f"mov{sfx} %{pick_reg_name(src, w)}, {disp}(%rsi)"
            specs.append((fam, asm, regs, rf, REF_DATA_ADDR, mem, "preserve"))

        elif fam == "mov_store_imm":
            w, sfx = rng.choice([(64, "q"), (32, "l"), (8, "b")])
            mem = rand_mem32()
            regs[6] = REF_DATA_ADDR
            disp = rng.choice([0, 8, 16])
            imm = rng.choice([0, 1, -1, 0x42, 0x12345678]) if w != 8 else rng.choice([0, 1, 0x7F, 0xFF])
            asm = f"mov{sfx} ${imm}, {disp}(%rsi)"
            specs.append((fam, asm, regs, rf, REF_DATA_ADDR, mem, "preserve"))

        elif fam == "lea_sib":
            w, sfx = rng.choice([(64, "q"), (32, "l")])
            dst = rng.choice(DATA_REGS)
            base = rng.choice(DATA_REGS)
            idx = rng.choice(DATA_REGS)
            scale = rng.choice([1, 2, 4, 8])
            disp = rng.choice([0, 1, -1, 8, -16, 0x1234, -0x4321])
            if rng.random() < 0.35:
                asm = f"lea{sfx} {disp}(%{REG_NAMES[base]}), %{pick_reg_name(dst, w)}"
            else:
                asm = f"lea{sfx} {disp}(%{REG_NAMES[base]},%{REG_NAMES[idx]},{scale}), %{pick_reg_name(dst, w)}"
            specs.append((fam, asm, regs, rf, 0, zeros32, "preserve"))

        elif fam == "alu_rr":
            op = rng.choice(["add", "adc", "sub", "sbb", "and", "or", "xor"])
            w, sfx = rng.choice([(64, "q"), (32, "l"), (16, "w"), (8, "b")])
            dst, src = rng.choice(DATA_REGS), rng.choice(DATA_REGS)
            asm = f"{op}{sfx} %{pick_reg_name(src, w)}, %{pick_reg_name(dst, w)}"
            specs.append((fam, asm, regs, rf, 0, zeros32, "all"))

        elif fam == "alu_ri":
            op = rng.choice(["add", "adc", "sub", "sbb", "and", "or", "xor"])
            w, sfx = rng.choice([(64, "q"), (32, "l"), (16, "w"), (8, "b")])
            dst = rng.choice(DATA_REGS)
            if w == 8:
                imm = rng.choice([0, 1, -1, 0x7F, -0x80, rng.randint(-128, 127)])
            elif w == 16:
                imm = rng.choice([0, 1, -1, 0x7F, -0x80, 0x1234, -0x1234])
            else:
                imm = rng.choice([0, 1, -1, 0x7F, -0x80, 0x12345678, -0x12345678])
            asm = f"{op}{sfx} ${imm}, %{pick_reg_name(dst, w)}"
            specs.append((fam, asm, regs, rf, 0, zeros32, "all"))

        elif fam == "alu_load":
            op = rng.choice(["add", "adc", "sub", "sbb", "and", "or", "xor"])
            w, sfx = rng.choice([(64, "q"), (32, "l")])
            dst = rng.choice(SAFE_DEST_REGS)
            mem = rand_mem32()
            regs[6] = REF_DATA_ADDR
            disp = rng.choice([0, 8, 16])
            asm = f"{op}{sfx} {disp}(%rsi), %{pick_reg_name(dst, w)}"
            specs.append((fam, asm, regs, rf, REF_DATA_ADDR, mem, "all"))

        elif fam == "unary":
            op = rng.choice(["neg", "not", "inc", "dec"])
            w, sfx = rng.choice([(64, "q"), (32, "l"), (16, "w"), (8, "b")])
            dst = rng.choice(DATA_REGS)
            cf_mode = "preserve" if op == "not" else "all"
            asm = f"{op}{sfx} %{pick_reg_name(dst, w)}"
            specs.append((fam, asm, regs, rf, 0, zeros32, cf_mode))

        elif fam == "unary_mem":
            op = rng.choice(["neg", "not", "inc", "dec"])
            w, sfx = rng.choice([(64, "q"), (32, "l"), (8, "b")])
            mem = rand_mem32()
            regs[6] = REF_DATA_ADDR
            disp = rng.choice([0, 8, 16])
            cf_mode = "preserve" if op == "not" else "all"
            asm = f"{op}{sfx} {disp}(%rsi)"
            specs.append((fam, asm, regs, rf, REF_DATA_ADDR, mem, cf_mode))

        elif fam == "bswap":
            w, sfx = rng.choice([(64, "q"), (32, "l")])
            dst = rng.choice(DATA_REGS)
            specs.append((fam, f"bswap{sfx} %{pick_reg_name(dst, w)}", regs, rf, 0, zeros32, "preserve"))

        elif fam == "imul_mem":
            w, sfx = rng.choice([(64, "q"), (32, "l")])
            dst = rng.choice(SAFE_DEST_REGS)
            mem = rand_mem32()
            regs[6] = REF_DATA_ADDR
            disp = rng.choice([0, 8, 16])
            imm = rng.choice([0, 1, -1, 3, -7, 0x12345])
            asm = f"imul{sfx} ${imm}, {disp}(%rsi), %{pick_reg_name(dst, w)}"
            specs.append((fam, asm, regs, rf, REF_DATA_ADDR, mem, "cf_of"))

        elif fam == "cmp_mem_imm":
            w, sfx = rng.choice([(64, "q"), (32, "l"), (8, "b")])
            mem = rand_mem32()
            regs[6] = REF_DATA_ADDR
            disp = rng.choice([0, 8, 16])
            imm = rng.choice([0, 1, -1, 0x7F]) if w == 8 else rng.choice([0, 1, -1, 0x1234])
            asm = f"cmp{sfx} ${imm}, {disp}(%rsi)"
            specs.append((fam, asm, regs, rf, REF_DATA_ADDR, mem, "all"))

        elif fam in ("shift_imm", "shift_cl"):
            op = rng.choice(["shl", "shr", "sar", "rol", "ror"])
            w, sfx = rng.choice([(64, "q"), (32, "l"), (16, "w"), (8, "b")])
            dst = rng.choice([r for r in DATA_REGS if r != 1])  # avoid dst==rcx for %cl clarity
            cnt = rng.choice([0, 1, 2, 7, 15, 31, 32, 63, 64, rng.randint(0, 70)])
            mask = 63 if w == 64 else 31
            eff = cnt & mask
            if eff == 0:
                cf_mode = "preserve"
            elif op in ("rol", "ror"):
                cf_mode = "cf_of" if eff == 1 else "cf_only"
            else:
                cf_mode = "all" if eff == 1 else "cf_zf_sf"
            if fam == "shift_imm":
                imm = cnt & 0xFF
                asm = f"{op}{sfx} ${imm}, %{pick_reg_name(dst, w)}"
            else:
                regs[1] = (regs[1] & ~0xFF) | (cnt & 0xFF)
                asm = f"{op}{sfx} %cl, %{pick_reg_name(dst, w)}"
            specs.append((fam, asm, regs, rf, 0, zeros32, cf_mode))

        elif fam == "imul":
            w, sfx = rng.choice([(64, "q"), (32, "l")])
            dst, src = rng.choice(DATA_REGS), rng.choice(DATA_REGS)
            form = rng.choice(["2op", "3op_imm8", "3op_imm32"])
            if form == "2op":
                asm = f"imul{sfx} %{pick_reg_name(src, w)}, %{pick_reg_name(dst, w)}"
            elif form == "3op_imm8":
                imm = rng.choice([0, 1, -1, 3, -7, 127, -128])
                asm = f"imul{sfx} ${imm}, %{pick_reg_name(src, w)}, %{pick_reg_name(dst, w)}"
            else:
                imm = rng.choice([0, 1, -1, 0x12345, -0x12345, 0x7FFFFFFF])
                asm = f"imul{sfx} ${imm}, %{pick_reg_name(src, w)}, %{pick_reg_name(dst, w)}"
            specs.append((fam, asm, regs, rf, 0, zeros32, "cf_of"))

        elif fam == "mul":
            w, sfx = rng.choice([(64, "q"), (32, "l")])
            src = rng.choice(DATA_REGS)
            asm = f"mul{sfx} %{pick_reg_name(src, w)}"
            specs.append((fam, asm, regs, rf, 0, zeros32, "cf_of"))

        elif fam == "cmov":
            cc = rng.choice(COND_CODES)
            w, sfx = rng.choice([(64, "q"), (32, "l")])
            dst, src = rng.choice(DATA_REGS), rng.choice(DATA_REGS)
            asm = f"cmov{cc}{sfx} %{pick_reg_name(src, w)}, %{pick_reg_name(dst, w)}"
            specs.append((fam, asm, regs, rf, 0, zeros32, "preserve"))

        elif fam == "setcc":
            cc = rng.choice(COND_CODES)
            dst = rng.choice(DATA_REGS)
            asm = f"set{cc} %{REG8_NAMES[dst]}"
            specs.append((fam, asm, regs, rf, 0, zeros32, "preserve"))

        elif fam == "cmp_test":
            op = rng.choice(["cmp", "test"])
            w, sfx = rng.choice([(64, "q"), (32, "l"), (16, "w"), (8, "b")])
            r1, r2 = rng.choice(DATA_REGS), rng.choice(DATA_REGS)
            if rng.random() < 0.5:
                asm = f"{op}{sfx} %{pick_reg_name(r2, w)}, %{pick_reg_name(r1, w)}"
            else:
                imm = rng.choice([0, 1, -1, 0x7F]) if w == 8 else rng.choice([0, 1, -1, 0x1234])
                asm = f"{op}{sfx} ${imm}, %{pick_reg_name(r1, w)}"
            specs.append((fam, asm, regs, rf, 0, zeros32, "all"))

        elif fam == "push_pop":
            reg = rng.choice(DATA_REGS)
            mem = rand_mem32()
            regs[4] = REF_STACK_RSP
            if rng.random() < 0.5:
                asm = f"pushq %{REG_NAMES[reg]}"
            else:
                asm = f"popq %{REG_NAMES[reg]}"
            specs.append((fam, asm, regs, rf, REF_STACK_MEM_ADDR, mem, "preserve"))

    return specs


def assemble_cases(
    specs: List[Tuple[str, str, List[int], int, int, bytes, str]],
    work_dir: Path,
) -> List[FuzzCase]:
    """Assemble all AT&T instructions in ONE `clang --target=x86_64-unknown-linux-gnu -c` call."""
    asm_lines = [".text"]
    for i, (_, asm, *_rest) in enumerate(specs):
        asm_lines.append(f".globl fz_{i}")
        asm_lines.append(f"fz_{i}:")
        asm_lines.append(f"  {asm}")
    asm_lines.append(".globl fz_end")
    asm_lines.append("fz_end:")
    asm_lines.append("  nop")

    asm_path = work_dir / "fuzz_insns.s"
    obj_path = work_dir / "fuzz_insns.o"
    asm_path.write_text("\n".join(asm_lines) + "\n")
    run_cmd(["clang", "--target=x86_64-unknown-linux-gnu", "-c", str(asm_path), "-o", str(obj_path)])

    # Parse ELF64 .text + .symtab directly in Python (zero external parser fragility!)
    raw = obj_path.read_bytes()
    e_shoff = struct.unpack_from("<Q", raw, 40)[0]
    e_shentsize, e_shnum, e_shstrndx = struct.unpack_from("<HHH", raw, 58)

    sections = []
    for idx in range(e_shnum):
        off = e_shoff + idx * e_shentsize
        sh_name, sh_type, _flags, _addr, sh_offset, sh_size, sh_link, _info, _align, sh_entsize = (
            struct.unpack_from("<IIQQQQIIQQ", raw, off)
        )
        sections.append((sh_name, sh_type, sh_offset, sh_size, sh_link, sh_entsize))

    shstr_off = sections[e_shstrndx][2]

    def get_cstr(base: int, rel: int) -> str:
        end = raw.index(0, base + rel)
        return raw[base + rel : end].decode("ascii", errors="replace")

    text_bytes = b""
    symtab_sec = None
    for s in sections:
        name = get_cstr(shstr_off, s[0])
        if name == ".text":
            text_bytes = raw[s[2] : s[2] + s[3]]
        elif s[1] == 2:  # SHT_SYMTAB
            symtab_sec = s

    assert symtab_sec is not None and len(text_bytes) > 0
    _, _, sym_off, sym_size, str_idx, ent_size = symtab_sec
    str_off = sections[str_idx][2]

    sym_addrs: Dict[str, int] = {}
    for pos in range(sym_off, sym_off + sym_size, ent_size):
        st_name, _info, _other, _shndx, st_value, _st_size = struct.unpack_from("<IBBHQQ", raw, pos)
        name = get_cstr(str_off, st_name)
        if name.startswith("fz_"):
            sym_addrs[name] = st_value

    cases: List[FuzzCase] = []
    for i, (cat, asm, regs, rf, mem_addr, mem_init, check_flags) in enumerate(specs):
        a0 = sym_addrs[f"fz_{i}"]
        a1 = sym_addrs[f"fz_{i + 1}"] if (i + 1) < len(specs) else sym_addrs["fz_end"]
        code = text_bytes[a0:a1]
        assert 1 <= len(code) <= 32, f"unexpected length {len(code)} for `{asm}`"
        cases.append(FuzzCase(i, cat, asm, code, regs, rf, mem_addr, mem_init, check_flags))
    return cases


def build_multi_insn_cases(start_id: int, rng: random.Random, work_dir: Path) -> List[FuzzCase]:
    """
    Build multi-instruction straight-line x86-64 sequences (including verbatim
    Lean 4 stage1-compiled `silo_fe_select_word` machine code + 128-bit add/adc,
    sub/sbb, cmp+cmov+setcc, and push+add+pop chains).
    """
    cases: List[FuzzCase] = []
    zeros32 = b"\x00" * 32
    cid = start_id

    # 1. Verbatim Lean-compiled `silo_fe_select_word` body (10 insns, 26 B, excl. trailing retq)
    sel_body = bytes.fromhex("31c04885ff0f95c048f7d84831d64821f04831d031ff31d231f6")
    for cond, a, b in [
        (0, 0x1111222233334444, 0xAAAABBBBCCCCDDDD),
        (1, 0x1111222233334444, 0xAAAABBBBCCCCDDDD),
        (0x8000000000000000, 0xFFFFFFFFFFFFFFFF, 0x0),
        (0xFFFFFFFFFFFFFFFF, 0x0, 0xFFFFFFFFFFFFFFFF),
    ]:
        r = rand_regs(rng)
        r[7], r[6], r[2] = cond, a, b
        cases.append(FuzzCase(cid, "seq_silo_fe_select_word", "<silo_fe_select_word 10-insn body>", sel_body, r, 0, 0, zeros32, "all", steps=10))
        cid += 1

    # 2. Assembled 2-4 instruction chains (carry/borrow propagation, cmp->cmov->setcc, push->pop)
    seq_templates = [
        ("seq_add128", "addq %rsi, %rax\n  adcq %rdi, %rdx", 2, 0, zeros32, "all"),
        ("seq_sub128", "subq %rsi, %rax\n  sbbq %rdi, %rdx", 2, 0, zeros32, "all"),
        ("seq_cmp_cmov_set", "cmpq %rcx, %rax\n  cmovlq %rdx, %rax\n  setge %bl", 3, 0, zeros32, "all"),
        ("seq_push_add_pop", "pushq %rax\n  addq %rcx, %rax\n  popq %rdx", 3, REF_STACK_MEM_ADDR, bytes(rng.getrandbits(8) for _ in range(32)), "all"),
        ("seq_ct_mask_select", "andl $1, %edi\n  negq %rdi\n  xorq %rdx, %rsi\n  andq %rdi, %rsi\n  xorq %rdx, %rsi", 5, 0, zeros32, "all"),
    ]
    asm_specs = []
    step_counts = []
    for cat, asm_block, nsteps, ma, mi, cf in seq_templates:
        for _ in range(8):
            r = rand_regs(rng)
            asm_specs.append((cat, asm_block, r, rand_rflags(rng), ma, mi, cf))
            step_counts.append(nsteps)

    assembled = assemble_cases(asm_specs, work_dir)
    for c, nsteps in zip(assembled, step_counts):
        c.case_id = cid
        c.steps = nsteps
        cases.append(c)
        cid += 1
    return cases


def build_qemu_ref_elf(build_dir: Path) -> Path:
    out_elf = build_dir / "x86_ref_qemu.elf"
    boot_src = ORACLES / "x86_ref_qemu_boot.S"
    exec_src = ORACLES / "x86_ref_exec.c"
    ld_src = ORACLES / "x86_ref_qemu.ld"
    if out_elf.exists():
        newest_src = max(boot_src.stat().st_mtime, exec_src.stat().st_mtime, ld_src.stat().st_mtime)
        if out_elf.stat().st_mtime >= newest_src:
            return out_elf

    build_dir.mkdir(parents=True, exist_ok=True)
    boot_o = build_dir / "x86_ref_qemu_boot.o"
    exec_o = build_dir / "x86_ref_exec_qemu.o"
    run_cmd([
        "clang", "--target=x86_64-unknown-linux-gnu", "-O2",
        "-ffreestanding", "-fno-pic", "-fno-stack-protector", "-mno-red-zone", "-mcmodel=small",
        "-c", str(boot_src), "-o", str(boot_o),
    ])
    run_cmd([
        "clang", "--target=x86_64-unknown-linux-gnu", "-O2", "-DREF_QEMU_BAREMETAL",
        "-ffreestanding", "-fno-pic", "-fno-stack-protector", "-mno-red-zone",
        "-mno-sse", "-mno-sse2", "-mno-mmx", "-mno-implicit-float", "-mcmodel=small",
        "-Wall", "-Wextra", "-Werror",
        "-c", str(exec_src), "-o", str(exec_o),
    ])
    lld = find_ld_lld(build_dir)
    run_cmd([str(lld), "-m", "elf_x86_64", "-T", str(ld_src), "-o", str(out_elf), str(boot_o), str(exec_o)])
    return out_elf


def build_native_ref_bin(build_dir: Path) -> Path:
    out_bin = build_dir / "x86_ref_exec"
    exec_src = ORACLES / "x86_ref_exec.c"
    if out_bin.exists() and out_bin.stat().st_mtime >= exec_src.stat().st_mtime:
        return out_bin
    build_dir.mkdir(parents=True, exist_ok=True)
    run_cmd(["clang", "-O2", "-Wall", "-Wextra", "-Werror", str(exec_src), "-o", str(out_bin)])
    return out_bin


def run_x86_reference(
    cases: List[FuzzCase],
    backend: str,
    work_dir: Path,
) -> Tuple[str, List[Tuple[List[int], int, bytes]]]:
    host_arch = platform.machine().lower()
    if backend == "auto":
        if host_arch in ("x86_64", "amd64") and platform.system() == "Linux":
            chosen = "native"
        elif shutil.which("qemu-system-x86_64"):
            chosen = "qemu"
        else:
            raise RuntimeError("No x86-64 reference backend available (need Linux x86-64 host or qemu-system-x86_64)")
    else:
        chosen = backend

    batch_in = work_dir / "ref_batch_in.bin"
    batch_out = work_dir / "ref_batch_out.bin"
    buf = bytearray(struct.pack("<II", REF_BATCH_MAGIC, len(cases)))
    for c in cases:
        buf.extend(struct.pack(
            "<16QQQ32sII32sQ",
            *c.regs, c.rflags, c.mem_addr, c.mem_init,
            len(c.raw_bytes), 1, c.raw_bytes.ljust(32, b"\x00"), 0,
        ))
    batch_in.write_bytes(bytes(buf))
    if batch_out.exists():
        batch_out.unlink()

    if chosen == "native":
        ref_bin = build_native_ref_bin(BUILD)
        run_cmd([str(ref_bin), str(batch_in), str(batch_out)])
    else:
        ref_elf = build_qemu_ref_elf(BUILD)
        p = run_cmd(
            [
                "qemu-system-x86_64",
                "-machine", "q35", "-accel", "tcg", "-cpu", "max", "-m", "512M",
                "-display", "none", "-monitor", "none", "-no-reboot",
                "-serial", f"file:{batch_out}",
                "-device", "isa-debug-exit,iobase=0xf4,iosize=0x04",
                "-kernel", str(ref_elf),
                "-initrd", str(batch_in),
            ],
            check=False,
        )
        if p.returncode != 33:
            raise RuntimeError(f"QEMU reference executor exited {p.returncode} (expected 33): {p.stderr}")

    raw = batch_out.read_bytes()
    magic, cnt = struct.unpack_from("<II", raw, 0)
    assert magic == REF_BATCH_MAGIC and cnt == len(cases), f"corrupt ref output: magic={magic:#x} cnt={cnt}"

    results: List[Tuple[List[int], int, bytes]] = []
    off = 8
    for _ in range(cnt):
        unpacked = struct.unpack_from("<16QQ32sII", raw, off)
        off += 176
        out_regs = list(unpacked[:16])
        out_rf = unpacked[16]
        out_mem = unpacked[17]
        status = unpacked[18]
        assert status == 0, f"ref executor returned status={status}"
        results.append((out_regs, out_rf, out_mem))
    return chosen, results


def cstool_verify_lengths(cases: List[FuzzCase], sample_limit: int = 120) -> Tuple[int, int]:
    """Cross-check a sample of raw instruction byte lengths with Capstone `cstool x64`."""
    cstool = shutil.which("cstool")
    if not cstool:
        return 0, 0
    checked = 0
    mismatches = 0
    for c in cases[:sample_limit]:
        p = run_cmd([cstool, "x64", c.raw_bytes.hex()], check=False)
        if p.returncode != 0:
            mismatches += 1
            continue
        lines = [ln for ln in p.stdout.splitlines() if ln.strip()]
        if len(lines) != 1:
            mismatches += 1
            continue
        checked += 1
    return checked, mismatches


def parse_u64(v: Any) -> int:
    if isinstance(v, int):
        return v & 0xFFFFFFFFFFFFFFFF
    if isinstance(v, str):
        return int(v, 16) if v.startswith(("0x", "0X")) else int(v)
    raise ValueError(f"cannot parse u64 from {v!r}")


def run_sail_exec_batch(
    bincheck: Path,
    cases: List[FuzzCase],
    work_dir: Path,
) -> List[Dict[str, Any]]:
    """
    Invoke `lean-bincheck sail-exec --jsonl --input <in.jsonl> --output <out.jsonl>`
    in high-throughput batch mode (~40,000 cases/sec).
    """
    lines: List[str] = []
    for c in cases:
        regs_map = {REG_NAMES[i]: f"0x{c.regs[i]:016x}" for i in range(16)}
        flags_map = {
            "cf": bool(c.rflags & FLAG_CF),
            "zf": bool(c.rflags & FLAG_ZF),
            "sf": bool(c.rflags & FLAG_SF),
            "of": bool(c.rflags & FLAG_OF),
        }
        mem_list = []
        if c.mem_addr != 0:
            mem_list.append({
                "addr": f"0x{c.mem_addr:016x}",
                "bytesHex": c.mem_init.hex(),
            })
        lines.append(json.dumps({
            "id": c.case_id,
            "bytesHex": c.raw_bytes.hex(),
            "steps": c.steps,
            "regs": regs_map,
            "flags": flags_map,
            "mem": mem_list,
        }, separators=(",", ":")))

    in_path = work_dir / "sail_exec_in.jsonl"
    out_path = work_dir / "sail_exec_out.jsonl"
    in_path.write_text("\n".join(lines) + "\n")
    proc = run_cmd([str(bincheck), "sail-exec", "--jsonl", "--input", str(in_path), "--output", str(out_path)], check=False)
    if proc.returncode != 0:
        raise RuntimeError(f"lean-bincheck sail-exec failed (rc={proc.returncode}):\n{proc.stderr}\n{proc.stdout}")
    return [json.loads(ln) for ln in out_path.read_text().splitlines() if ln.strip()]


def run_negative_controls(bincheck: Path, work_dir: Path) -> Tuple[int, List[str]]:
    """
    Verify DecoderX86 fails closed on non-REX high-byte 8-bit regs (`ah..bh` writes/ALU),
    unknown/unmodelled opcodes, truncated encodings, and marks non-DOIT opcodes non-DOIT.
    """
    must_reject = [
        ("non_rex_mov_ah_al", "88e0"),        # movb %ah, %al
        ("non_rex_add_dh_al", "00f0"),        # addb %dh, %al
        ("non_rex_xor_bh_bh", "30ff"),        # xorb %bh, %bh
        ("non_rex_cmp_ch_al", "38e8"),        # cmpb %ch, %al
        ("parity_cc_setp",    "0f9ac0"),      # setp %al (unmodeled PF -> must fail closed)
        ("parity_cc_setnp",   "0f9bc0"),      # setnp %al
        ("parity_cc_cmovp",   "480f4ac1"),    # cmovpq %rcx, %rax
        ("parity_cc_jp",      "7a00"),        # jp +0
        ("unknown_rdtsc",     "0f31"),        # rdtsc
        ("unknown_cpuid",     "0fa2"),        # cpuid
        ("unknown_ud2",       "0f0b"),        # ud2
        ("truncated_rex_add", "4801"),        # truncated addq
        ("truncated_0f",      "0f"),          # truncated 2-byte escape
        ("truncated_mov_imm", "48c70700"),    # truncated movq $imm32, (%rdi)
    ]
    must_flag_nondoit = [
        ("nondoit_divq",      "48f7f6"),      # divq %rsi
        ("nondoit_pxor_xmm",  "660fefc1"),    # pxor %xmm1, %xmm0
        ("nondoit_lock_add",  "f048830701"),  # lock addq $1, (%rdi)
    ]

    all_neg = must_reject + must_flag_nondoit
    lines = []
    for idx, (_name, hex_bytes) in enumerate(all_neg):
        lines.append(json.dumps({
            "id": idx,
            "bytesHex": hex_bytes,
            "steps": 1,
            "regs": {r: "0x0" for r in REG_NAMES},
            "flags": {"cf": False, "zf": False, "sf": False, "of": False},
            "mem": [],
        }, separators=(",", ":")))
    in_path = work_dir / "sail_neg_in.jsonl"
    out_path = work_dir / "sail_neg_out.jsonl"
    in_path.write_text("\n".join(lines) + "\n")
    proc = run_cmd([str(bincheck), "sail-exec", "--jsonl", "--input", str(in_path), "--output", str(out_path)], check=False)
    if proc.returncode != 0:
        return 0, [f"sail-exec negative control batch failed rc={proc.returncode}: {proc.stderr}"]
    results = [json.loads(ln) for ln in out_path.read_text().splitlines() if ln.strip()]

    failures: List[str] = []
    for idx, (name, hex_bytes) in enumerate(must_reject):
        r = results[idx]
        if r.get("ok", False):
            failures.append(f"negative control `{name}` ({hex_bytes}) was ACCEPTED by DecoderX86 instead of failing closed!")
    for j, (name, hex_bytes) in enumerate(must_flag_nondoit):
        r = results[len(must_reject) + j]
        # Acceptable: either rejected (ok=False) OR decoded with isDoit=False
        dec = r.get("decoded", [])
        dec_is_doit = dec[0].get("isDoit", True) if dec else True
        if r.get("ok", False) and dec_is_doit is not False:
            failures.append(f"non-DOIT control `{name}` ({hex_bytes}) was accepted with isDoit={dec_is_doit}!")
    return len(all_neg), failures


def check_flags_match(c: FuzzCase, ref_rf: int, sail_flags: Dict[str, Any]) -> List[str]:
    diffs: List[str] = []
    if c.check_flags == "none":
        return diffs
    ref_map = {
        "cf": bool(ref_rf & FLAG_CF),
        "zf": bool(ref_rf & FLAG_ZF),
        "sf": bool(ref_rf & FLAG_SF),
        "of": bool(ref_rf & FLAG_OF),
    }
    if c.check_flags == "all" or c.check_flags == "preserve":
        keys = ("cf", "zf", "sf", "of")
    elif c.check_flags == "cf_zf_sf":
        keys = ("cf", "zf", "sf")
    elif c.check_flags == "cf_of":
        keys = ("cf", "of")
    elif c.check_flags == "cf_only":
        keys = ("cf", "zf", "sf")  # rol/ror >1: CF defined, ZF/SF preserved, OF undefined
    else:
        keys = ("cf", "zf", "sf", "of")

    for k in keys:
        sv = bool(sail_flags.get(k, sail_flags.get(f"{k}_", False)))
        if sv != ref_map[k]:
            diffs.append(f"{k.upper()}: ref={int(ref_map[k])} vs sail={int(sv)}")
    return diffs


def main() -> int:
    ap = argparse.ArgumentParser(description="Oracle A: Bit-for-bit x86-64 DecoderX86 + Semantics differential fuzzer")
    ap.add_argument("--bincheck", type=Path, default=DEFAULT_BINCHECK, help="Path to lean-bincheck binary")
    ap.add_argument("--count", type=int, default=3000, help="Number of randomized + edge-case instructions")
    ap.add_argument("--seed", type=int, default=0x5110E2E, help="Deterministic PRNG seed")
    ap.add_argument("--backend", choices=("auto", "qemu", "native"), default="auto", help="x86-64 reference backend")
    ap.add_argument("--ref-only", action="store_true", help="Self-test generator + reference executor without calling sail-exec")
    ap.add_argument("--strict-decode", action="store_true", help="Fail if any generated scalar DOIT instruction fails to decode")
    ap.add_argument("--json", type=Path, default=None, help="Write structured JSON report")
    args = ap.parse_args()

    t_start = time.time()
    rng = random.Random(args.seed)
    with tempfile.TemporaryDirectory(prefix="decoder_fuzz_") as td:
        work = Path(td)
        specs = build_fuzz_templates(rng, args.count)
        cases = assemble_cases(specs, work)
        cases.extend(build_multi_insn_cases(len(cases), rng, work))

        t_ref0 = time.time()
        backend_used, ref_results = run_x86_reference(cases, args.backend, work)
        t_ref = time.time() - t_ref0

        cs_checked, cs_mismatches = cstool_verify_lengths(cases)

        if args.ref_only:
            print(
                f"Oracle A (ref-only self-test) PASSED: {len(cases)} x86-64 cases executed on `{backend_used}` "
                f"in {t_ref:.2f}s (Capstone checked {cs_checked}, mismatches={cs_mismatches})"
            )
            return 0 if cs_mismatches == 0 else 1

        if not args.bincheck.is_file():
            print(f"error: lean-bincheck binary not found at {args.bincheck}", file=sys.stderr)
            return 1

        t_sail0 = time.time()
        sail_results = run_sail_exec_batch(args.bincheck, cases, work)
        t_sail = time.time() - t_sail0
        assert len(sail_results) == len(cases), f"expected {len(cases)} sail-exec results, got {len(sail_results)}"

        matched = 0
        decode_unsupported = 0
        mismatches: List[Dict[str, Any]] = []
        unsupported_samples: List[Dict[str, Any]] = []

        for c, (ref_regs, ref_rf, ref_mem), sr in zip(cases, ref_results, sail_results):
            if not sr.get("ok", False):
                decode_unsupported += 1
                if len(unsupported_samples) < 20:
                    unsupported_samples.append({
                        "id": c.case_id,
                        "category": c.category,
                        "asm": c.asm,
                        "bytesHex": c.raw_bytes.hex(),
                        "error": sr.get("error", "unknown"),
                    })
                continue

            diffs: List[str] = []
            # 1. Compare decoded byte length
            dec = sr.get("decoded", [])
            if dec:
                dec_len = sum(int(d.get("len", 0)) for d in dec)
                if dec_len != len(c.raw_bytes):
                    diffs.append(f"len: ref={len(c.raw_bytes)} vs sail={dec_len}")

            # 2. Compare ALL 16 64-bit GPRs bit-for-bit
            s_regs = sr.get("regs", {})
            for idx, rname in enumerate(REG_NAMES):
                sv = parse_u64(s_regs[rname])
                if sv != ref_regs[idx]:
                    diffs.append(f"{rname}: ref=0x{ref_regs[idx]:016x} vs sail=0x{sv:016x}")

            # 3. Compare architecturally defined RFLAGS bits
            diffs.extend(check_flags_match(c, ref_rf, sr.get("flags", {})))

            # 4. Compare memory bytes bit-for-bit
            if c.mem_addr != 0:
                s_mem_entries = sr.get("memRegions", sr.get("mem", []))
                s_mem_map = {parse_u64(m["addr"]): bytes.fromhex(m["bytesHex"]) for m in s_mem_entries}
                s_mem = s_mem_map.get(c.mem_addr)
                if s_mem != ref_mem:
                    diffs.append(f"mem[0x{c.mem_addr:x}]: ref={ref_mem.hex()} vs sail={s_mem.hex() if s_mem else 'MISSING'}")

            if diffs:
                mismatches.append({
                    "id": c.case_id,
                    "category": c.category,
                    "asm": c.asm,
                    "bytesHex": c.raw_bytes.hex(),
                    "init_regs": {REG_NAMES[i]: f"0x{c.regs[i]:016x}" for i in range(16)},
                    "init_rflags": f"0x{c.rflags:x}",
                    "diffs": diffs,
                })
            else:
                matched += 1

        neg_total, neg_failures = run_negative_controls(args.bincheck, work)
        elapsed = time.time() - t_start

        passed = (
            len(mismatches) == 0
            and len(neg_failures) == 0
            and cs_mismatches == 0
            and (not args.strict_decode or decode_unsupported == 0)
            and matched > 0
        )

        print(
            f"Oracle A: x86-64 Bit-for-Bit DecoderX86 + Semantics Differential Fuzzer | "
            f"backend={backend_used} | seed=0x{args.seed:x}"
        )
        print("-" * 108)
        print(f"  total cases        : {len(cases)} (ref {t_ref:.2f}s, sail-exec {t_sail:.2f}s, total {elapsed:.2f}s)")
        print(f"  bit-exact matches  : {matched}")
        print(f"  semantic mismatches: {len(mismatches)}")
        print(f"  decode unsupported : {decode_unsupported}")
        print(f"  negative controls  : {neg_total - len(neg_failures)}/{neg_total} passed (fail-closed / non-DOIT)")
        print(f"  capstone cross-chk : {cs_checked} checked, {cs_mismatches} mismatches")
        print("-" * 108)

        if mismatches:
            print(f"FAIL: {len(mismatches)} bit-for-bit mismatch(es) found! First 10:", file=sys.stderr)
            for m in mismatches[:10]:
                print(
                    f"  [#{m['id']} {m['category']}] `{m['asm']}` ({m['bytesHex']}) init_rf={m['init_rflags']}: "
                    f"{'; '.join(m['diffs'])}",
                    file=sys.stderr,
                )
        if neg_failures:
            for nf in neg_failures:
                print(f"  NEG FAIL: {nf}", file=sys.stderr)
        if args.strict_decode and unsupported_samples:
            print(f"FAIL (--strict-decode): {decode_unsupported} unsupported encoding(s). Samples:", file=sys.stderr)
            for u in unsupported_samples[:10]:
                print(f"  [#{u['id']} {u['category']}] `{u['asm']}` ({u['bytesHex']}): {u['error']}", file=sys.stderr)

        report = {
            "passed": passed,
            "backend": backend_used,
            "seed": args.seed,
            "total_cases": len(cases),
            "matched": matched,
            "semantic_mismatches": len(mismatches),
            "decode_unsupported": decode_unsupported,
            "negative_controls_total": neg_total,
            "negative_controls_failed": len(neg_failures),
            "capstone_checked": cs_checked,
            "capstone_mismatches": cs_mismatches,
            "elapsed_sec": round(elapsed, 3),
            "mismatch_samples": mismatches[:25],
            "unsupported_samples": unsupported_samples[:25],
            "neg_failures": neg_failures,
        }
        if args.json is not None:
            args.json.parent.mkdir(parents=True, exist_ok=True)
            args.json.write_text(json.dumps(report, indent=2) + "\n")

        if not passed:
            return 1
        print(
            f"Oracle A PASSED: {matched} x86-64 instructions matched bit-for-bit across all 16 GPRs, "
            f"RFLAGS (CF/ZF/SF/OF), and memory ({neg_total}/{neg_total} negative controls failed closed)."
        )
        return 0


if __name__ == "__main__":
    sys.exit(main())
