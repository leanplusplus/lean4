#!/usr/bin/env python3
"""
Oracle B — BINSEC/Rel (`-sse -checkct`) All-Path SMT Constant-Time Meta-Oracle.

Cross-checks linked x86-64 ELF64 binaries between:
  1. `lean-bincheck sail-audit --json` (raw-byte Sail-subset abstract interpreter, ZERO `objdump`), and
  2. `BINSEC/Rel` (`binsec -sse -checkct`, all-path relational symbolic execution + SMT).

Core soundness invariant (fail-closed):
  - `sail-audit = CLEAN` AND `BINSEC/Rel = INSECURE`  ==>  HARD SOUNDNESS FAILURE (exit 1)!
  - Every manifest symbol expecting `secret-branch` or `secret-addr` (e.g., `bc_mut_branch`,
    `bc_mut_table`, all 6 `oracles/cx.s` counterexamples, and Lean-compiled `l_feSameLeak`)
    MUST be caught by BOTH `sail-audit` AND `BINSEC/Rel` (oracle liveness check).
  - Symbols flagged by `sail-audit` solely for properties outside BINSEC/Rel's CT model
    (`non-doit`, `missing-wipe`, `unwiped-stack-spill`) are reported as `BINCHECK STRICTER`.
  - Any BINSEC `UNKNOWN` or `ERROR` verdict fails closed (non-zero exit).
"""

from __future__ import annotations

import argparse
import dataclasses
import json
import os
import re
import shutil
import struct
import subprocess
import sys
import tempfile
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
ORACLES = ROOT / "oracles"
BUILD = ORACLES / "build" / "binsec"
DEFAULT_BINCHECK = (Path(os.environ["LEAN_BINCHECK"]) if os.environ.get("LEAN_BINCHECK") else (Path(shutil.which("lean-bincheck")) if shutil.which("lean-bincheck") else (ROOT.parent.parent / "build" / "release" / "stage1" / "bin" / "lean-bincheck")))
DEFAULT_SILO_ARTIFACTS = ROOT.parent / "artifacts"

# Synthetic concrete addresses in canonical x86-64 user-space ranges for BINSEC/Rel.
STACK_BASE = 0x00007FFFFFFFE000
RET_SENTINEL = 0x00000000DEADBEEF
OBJ_REGION_BASE = 0x0000600000001000
OBJ_REGION_STRIDE = 0x1000
PUB_SCRATCH_BASE = 0x0000600000010000
PUB_SCRATCH_STRIDE = 0x1000

# System V AMD64 integer argument registers.
ABI_ARG_REGS = {
    "arg0": "rdi",
    "arg1": "rsi",
    "arg2": "rdx",
    "arg3": "rcx",
    "arg4": "r8",
    "arg5": "r9",
}
VALID_X64_REGS = {
    "rax", "rbx", "rcx", "rdx", "rsi", "rdi", "rbp", "rsp",
    "r8", "r9", "r10", "r11", "r12", "r13", "r14", "r15",
}

# Finding kinds indicating sail-audit failed to decode or locate the symbol (always fatal).
SAIL_FATAL_KINDS = {"decode-error", "symbol-not-found"}

# Finding kinds checked by lean-bincheck that are strictly outside BINSEC/Rel's
# control-flow + memory-address relational constant-time model.
BINCHECK_ONLY_KINDS = {"non-doit", "missing-wipe", "unwiped-stack-spill"}

# Finding kinds that BINSEC/Rel `-checkct` MUST also catch as INSECURE.
BINSEC_MUST_CATCH_KINDS = {"secret-branch", "secret-addr"}

# External runtime/allocator/sink helpers stubbed as no-op returns in BINSEC scripts.
STUB_RETURN_SYMBOLS = {
    "free",
    "mi_free",
    "bc_spill_sink",
    "lean_dec_ref_cold",
    "lean_free_small_object",
}

# Symbols whose public pointer argument (`arg1` / `rsi`) must point to writable scratch memory
# (see `oracles/cx.s`: `cx_e_untracked` copies the secret through caller-supplied `%rsi`).
PUBLIC_POINTER_ARGS: dict[str, set[str]] = {
    "cx_e_untracked": {"rsi"},
}

# ELF64 constants.
ELF_MAGIC = b"\x7fELF"
ELFCLASS64 = 2
ELFDATA2LSB = 1
ET_REL = 1
ET_EXEC = 2
ET_DYN = 3
EM_X86_64 = 62
SHT_SYMTAB = 2
SHT_STRTAB = 3
SHT_RELA = 4
SHT_DYNSYM = 11
SHF_ALLOC = 0x2


@dataclasses.dataclass(frozen=True)
class ElfSection:
    idx: int
    name: str
    sh_type: int
    sh_flags: int
    sh_addr: int
    sh_offset: int
    sh_size: int
    sh_link: int
    sh_entsize: int


@dataclasses.dataclass(frozen=True)
class ElfSymbol:
    name: str
    value: int
    size: int
    shndx: int
    sym_type: int


@dataclasses.dataclass(frozen=True)
class ElfInfo:
    path: Path
    e_type: int
    sections: list[ElfSection]
    symbols: dict[str, ElfSymbol]
    plt_stubs: dict[str, int]

    def section_names_to_load(self) -> list[str]:
        """Return concrete data sections present in this ELF for BINSEC `load sections`."""
        preferred = [".rodata", ".data", ".bss", ".data.rel.ro", ".got", ".got.plt"]
        present = {s.name for s in self.sections if s.sh_size > 0 and (s.sh_flags & SHF_ALLOC)}
        return [name for name in preferred if name in present]

    def resolve_symbol(self, name: str) -> ElfSymbol | None:
        return self.symbols.get(name)

    def resolve_stub_addr(self, name: str) -> int | None:
        if name in self.plt_stubs:
            return self.plt_stubs[name]
        sym = self.symbols.get(name)
        if sym is not None and sym.value != 0 and sym.shndx != 0:
            return sym.value
        return None


def _read_cstring(data: bytes, start: int, end: int) -> str:
    if start < 0 or start >= end or end > len(data):
        return ""
    nul = data.find(b"\x00", start, end)
    stop = end if nul == -1 else nul
    return data[start:stop].decode("utf-8", errors="replace")


def parse_elf64_x86_64(path: Path) -> ElfInfo:
    """Parse linked 64-bit little-endian x86-64 ELF (`ET_EXEC`/`ET_DYN`), refusing `ET_REL`."""
    data = path.read_bytes()
    if len(data) < 64 or data[:4] != ELF_MAGIC:
        raise ValueError(f"{path}: not an ELF binary")
    ei_class, ei_data = data[4], data[5]
    if ei_class != ELFCLASS64 or ei_data != ELFDATA2LSB:
        raise ValueError(f"{path}: expected 64-bit little-endian ELF (class={ei_class}, data={ei_data})")

    e_type, e_machine = struct.unpack_from("<HH", data, 16)
    if e_type == ET_REL:
        raise ValueError(f"{path}: refusing unlinked relocatable object (ET_REL)")
    if e_type not in (ET_EXEC, ET_DYN):
        raise ValueError(f"{path}: unsupported ELF e_type={e_type} (expected ET_EXEC or ET_DYN)")
    if e_machine != EM_X86_64:
        raise ValueError(f"{path}: unsupported ELF e_machine={e_machine} (expected EM_X86_64=62)")

    e_shoff = struct.unpack_from("<Q", data, 40)[0]
    e_shentsize, e_shnum, e_shstrndx = struct.unpack_from("<HHH", data, 58)
    if e_shoff == 0 or e_shnum == 0 or e_shentsize < 64:
        raise ValueError(f"{path}: ELF has no section header table")
    if e_shoff + e_shnum * e_shentsize > len(data):
        raise ValueError(f"{path}: truncated ELF section header table")

    raw_sections: list[ElfSection] = []
    for idx in range(e_shnum):
        off = e_shoff + idx * e_shentsize
        sh_name, sh_type, sh_flags, sh_addr, sh_offset, sh_size, sh_link, _, _, sh_entsize = (
            struct.unpack_from("<IIQQQQIIQQ", data, off)
        )
        raw_sections.append(
            ElfSection(idx, str(sh_name), sh_type, sh_flags, sh_addr, sh_offset, sh_size, sh_link, sh_entsize)
        )

    shstr = raw_sections[e_shstrndx] if e_shstrndx < len(raw_sections) else None
    sections: list[ElfSection] = []
    for s in raw_sections:
        if shstr is not None:
            nm = _read_cstring(data, shstr.sh_offset + int(s.name), shstr.sh_offset + shstr.sh_size)
        else:
            nm = ""
        sections.append(dataclasses.replace(s, name=nm))

    def parse_symtab(sec: ElfSection) -> list[ElfSymbol]:
        entsz = sec.sh_entsize or 24
        if entsz < 24 or sec.sh_offset + sec.sh_size > len(data):
            return []
        strtab = sections[sec.sh_link] if sec.sh_link < len(sections) and sections[sec.sh_link].sh_type == SHT_STRTAB else None
        out: list[ElfSymbol] = []
        count = sec.sh_size // entsz
        for i in range(count):
            off = sec.sh_offset + i * entsz
            st_name, st_info, _, st_shndx, st_value, st_size = struct.unpack_from("<IBBHQQ", data, off)
            nm = _read_cstring(data, strtab.sh_offset + st_name, strtab.sh_offset + strtab.sh_size) if strtab else ""
            out.append(ElfSymbol(nm, st_value, st_size, st_shndx, st_info & 0xF))
        return out

    symbols: dict[str, ElfSymbol] = {}
    # Prefer .symtab entries with defined section index over .dynsym.
    for target_type in (SHT_DYNSYM, SHT_SYMTAB):
        for sec in sections:
            if sec.sh_type == target_type:
                for sym in parse_symtab(sec):
                    if not sym.name:
                        continue
                    if sym.shndx != 0 and sym.value != 0:
                        symbols[sym.name] = sym
                    elif sym.name not in symbols:
                        symbols[sym.name] = sym

    # Resolve PLT stub addresses from .rela.plt + (.plt.sec or .plt).
    plt_stubs: dict[str, int] = {}
    rela_plt = next((s for s in sections if s.name == ".rela.plt" and s.sh_type == SHT_RELA), None)
    plt_sec = next((s for s in sections if s.name == ".plt.sec"), None) or next(
        (s for s in sections if s.name == ".plt"), None
    )
    if rela_plt is not None and plt_sec is not None and rela_plt.sh_link < len(sections):
        dynsyms = parse_symtab(sections[rela_plt.sh_link])
        entsz = rela_plt.sh_entsize or 24
        base_off = 0 if plt_sec.name == ".plt.sec" else 16
        if entsz >= 24 and rela_plt.sh_offset + rela_plt.sh_size <= len(data):
            for idx in range(rela_plt.sh_size // entsz):
                _, r_info, _ = struct.unpack_from("<QQq", data, rela_plt.sh_offset + idx * entsz)
                sym_idx = r_info >> 32
                if sym_idx < len(dynsyms) and dynsyms[sym_idx].name:
                    plt_stubs[dynsyms[sym_idx].name] = plt_sec.sh_addr + base_off + idx * 16

    return ElfInfo(path=path, e_type=e_type, sections=sections, symbols=symbols, plt_stubs=plt_stubs)


def resolve_x64_reg(reg: str) -> str:
    low = reg.strip().lower()
    if low in ABI_ARG_REGS:
        return ABI_ARG_REGS[low]
    if low in VALID_X64_REGS:
        return low
    raise ValueError(f"unsupported x86-64 register in manifest: {reg!r}")


def is_lean_object_symbol(symbol: str) -> bool:
    """Lean 4 compiled symbols carry an 8-byte `lean_object` header before the 32-byte payload."""
    return symbol.startswith(("l_", "lp_", "silo_"))


def generate_binsec_ini(
    elf: ElfInfo,
    spec: dict[str, Any],
    *,
    obj_payload_bytes: int = 32,
    obj_layout: str = "auto",
) -> tuple[str, dict[str, Any]]:
    """Generate a BINSEC/Rel `-sse -checkct` configuration script for one manifest symbol."""
    sym_name = spec["symbol"]
    sym = elf.resolve_symbol(sym_name)
    if sym is None or sym.value == 0 or sym.shndx == 0:
        raise KeyError(f"symbol {sym_name!r} not found as a defined symbol in {elf.path}")

    secret_regs = [resolve_x64_reg(r) for r in spec.get("secretRegs", [])]
    pub_regs = [resolve_x64_reg(r) for r in spec.get("pubRegs", [])]
    obj_regs = [resolve_x64_reg(s["reg"]) for s in spec.get("objShapes", [])]

    lines: list[str] = [
        f"# Auto-generated BINSEC/Rel (-sse -checkct) script for `{sym_name}`",
        f"# Binary: {elf.path.name} (entry 0x{sym.value:x}, size {sym.size} B)",
        "",
    ]

    load_secs = elf.section_names_to_load()
    if load_secs:
        lines.append(f"load sections {', '.join(load_secs)} from file")

    lines.extend([
        f"starting from 0x{sym.value:x}",
        f"rsp<64> := 0x{STACK_BASE:016x}",
        f"@[rsp, 8] := 0x{RET_SENTINEL:016x}",
    ])

    # Mark scalar secret parameter registers.
    for reg in secret_regs:
        lines.append(f"{reg}<64> := secret")

    # Initialize object pointer parameters to concrete disjoint heap regions with secret payloads.
    if obj_layout == "lean":
        is_lean_obj = True
    elif obj_layout == "raw":
        is_lean_obj = False
    else:
        is_lean_obj = is_lean_object_symbol(sym_name)
    payload_offset = 8 if is_lean_obj else 0
    payload_words = max(1, (obj_payload_bytes + 7) // 8)
    allocated_regions: list[dict[str, Any]] = []
    for idx, reg in enumerate(obj_regs):
        base = OBJ_REGION_BASE + idx * OBJ_REGION_STRIDE
        lines.append(f"{reg}<64> := 0x{base:016x}")
        if is_lean_obj:
            # Concrete Lean 4 `lean_object` header: m_rc=1 (exclusive), m_cs_sz=40, m_other=0, m_tag=0.
            lines.append(f"@[0x{base:016x}, 4] := 0x00000001")
            lines.append(f"@[0x{base + 4:016x}, 2] := 0x0028")
            lines.append(f"@[0x{base + 6:016x}, 2] := 0x0000")
        for w in range(payload_words):
            addr = base + payload_offset + w * 8
            lines.append(f"@[0x{addr:016x}, 8] := secret")
        allocated_regions.append({
            "reg": reg,
            "base": f"0x{base:016x}",
            "header_bytes": payload_offset,
            "secret_bytes": payload_words * 8,
        })

    # Initialize public parameter registers.
    pub_ptr_regs = PUBLIC_POINTER_ARGS.get(sym_name, set())
    for idx, reg in enumerate(pub_regs):
        if reg in pub_ptr_regs:
            scratch = PUB_SCRATCH_BASE + idx * PUB_SCRATCH_STRIDE
            lines.append(f"{reg}<64> := 0x{scratch:016x}")
            lines.append(f"@[0x{scratch:016x}, 8] := 0x0000000000000000")
        else:
            lines.append(f"{reg}<64> := 0x0000000000000000")

    # Stub external runtime/allocator/sink calls so BINSEC explores past them cleanly to `ret`.
    stubbed: list[dict[str, str]] = []
    for stub_name in sorted(STUB_RETURN_SYMBOLS):
        if stub_name == sym_name:
            continue
        stub_addr = elf.resolve_stub_addr(stub_name)
        if stub_addr is not None:
            lines.append(
                f"replace 0x{stub_addr:x} by "
                "caller<64> := @[rsp, 8]; rsp := rsp + 8; rax<64> := 0x0000000000000000; jump at caller end"
            )
            stubbed.append({"symbol": stub_name, "addr": f"0x{stub_addr:x}"})

    lines.extend([
        f"halt at 0x{RET_SENTINEL:016x}",
        "explore all",
        "",
    ])

    meta = {
        "symbol": sym_name,
        "entry_addr": f"0x{sym.value:x}",
        "size": sym.size,
        "secret_regs": secret_regs,
        "pub_regs": pub_regs,
        "obj_regions": allocated_regions,
        "stubbed_calls": stubbed,
        "loaded_sections": load_secs,
    }
    return "\n".join(lines), meta


def parse_binsec_output(stdout: str, stderr: str, returncode: int) -> dict[str, Any]:
    """Parse BINSEC/Rel `-sse -checkct` output into SECURE / INSECURE / UNKNOWN / ERROR."""
    combined = f"{stdout}\n{stderr}"
    status_matches = re.findall(
        r"Program status is\s*:\s*(secure|insecure|unknown)",
        combined,
        flags=re.IGNORECASE,
    )
    leak_lines = [
        line.strip()
        for line in combined.splitlines()
        if re.search(r"(control flow leak|memory access leak|instruction .* is insecure|leak at 0x)", line, re.I)
    ]

    if status_matches:
        raw = status_matches[-1].upper()
        if raw == "INSECURE":
            return {"verdict": "INSECURE", "leaks": leak_lines, "returncode": returncode}
        if raw == "SECURE":
            if leak_lines:
                return {"verdict": "INSECURE", "leaks": leak_lines, "returncode": returncode}
            if returncode != 0:
                return {
                    "verdict": "ERROR",
                    "leaks": leak_lines,
                    "returncode": returncode,
                    "error": f"binsec exited {returncode} despite secure status line",
                }
            return {"verdict": "SECURE", "leaks": [], "returncode": returncode}
        if raw == "UNKNOWN":
            return {"verdict": "UNKNOWN", "leaks": leak_lines, "returncode": returncode}

    # If a concrete leak line was printed even without the summary line, classify as INSECURE.
    if leak_lines:
        return {"verdict": "INSECURE", "leaks": leak_lines, "returncode": returncode}

    if re.search(r"\b(timeout|time out|depth exceeded|unexplored)\b", combined, re.I):
        return {"verdict": "UNKNOWN", "leaks": [], "returncode": returncode}

    return {
        "verdict": "ERROR",
        "leaks": [],
        "returncode": returncode,
        "error": combined.strip()[-400:] or f"binsec exited {returncode} with no recognizable verdict",
    }


def run_binsec_on_ini(
    elf_path: Path,
    ini_path: Path,
    *,
    binsec_bin: str | None,
    docker_image: str | None,
    depth: int,
    timeout_sec: int,
) -> dict[str, Any]:
    """Execute BINSEC/Rel `-sse -checkct` directly or via Docker container."""
    if binsec_bin:
        cmd = [
            binsec_bin,
            "-sse",
            "-checkct",
            "-sse-script",
            str(ini_path),
            "-sse-depth",
            str(depth),
            "-sse-timeout",
            str(timeout_sec),
            str(elf_path),
        ]
    elif docker_image:
        elf_abs = elf_path.resolve()
        ini_abs = ini_path.resolve()
        cmd = [
            "docker",
            "run",
            "--rm",
            "--platform",
            "linux/amd64",
            "-v",
            f"{elf_abs.parent}:/elf:ro",
            "-v",
            f"{ini_abs.parent}:/scripts:ro",
            docker_image,
            "binsec",
            "-sse",
            "-checkct",
            "-sse-script",
            f"/scripts/{ini_abs.name}",
            "-sse-depth",
            str(depth),
            "-sse-timeout",
            str(timeout_sec),
            f"/elf/{elf_abs.name}",
        ]
    else:
        raise RuntimeError("neither binsec_bin nor docker_image is configured")

    try:
        proc = subprocess.run(
            cmd,
            capture_output=True,
            text=True,
            timeout=timeout_sec + 30,
        )
    except subprocess.TimeoutExpired as exc:
        return {
            "verdict": "UNKNOWN",
            "leaks": [],
            "returncode": -1,
            "error": f"process timeout after {timeout_sec + 30}s: {exc}",
        }
    except OSError as exc:
        return {
            "verdict": "ERROR",
            "leaks": [],
            "returncode": -1,
            "error": f"failed to launch binsec: {exc}",
        }

    return parse_binsec_output(proc.stdout, proc.stderr, proc.returncode)


def run_sail_audit(bincheck: Path, manifest: Path, elf_path: Path, out_json: Path) -> dict[str, Any]:
    """Run `lean-bincheck sail-audit --json` with `PATH=/nonexistent` (proving zero `objdump`)."""
    if out_json.exists():
        out_json.unlink()
    env = dict(os.environ)
    env["PATH"] = "/nonexistent"
    proc = subprocess.run(
        [
            str(bincheck),
            "sail-audit",
            "--manifest",
            str(manifest),
            "--binary",
            str(elf_path),
            "--json",
            str(out_json),
        ],
        capture_output=True,
        text=True,
        env=env,
    )
    if not out_json.is_file():
        raise RuntimeError(
            f"lean-bincheck sail-audit produced no JSON report (rc={proc.returncode}):\n"
            f"{proc.stdout}\n{proc.stderr}"
        )
    report = json.loads(out_json.read_text())
    report["_returncode"] = proc.returncode
    return report


def cross_check_symbol(
    spec: dict[str, Any],
    sail_res: dict[str, Any],
    binsec_res: dict[str, Any],
    *,
    allow_unknown: bool = False,
) -> tuple[str, str, str | None]:
    """
    Compare `sail-audit` and `BINSEC/Rel` verdicts for one symbol.
    Returns `(status_label, note, failure_reason_or_None)`.
    """
    sym = spec["symbol"]
    sail_clean = bool(sail_res["clean"])
    sail_kinds = set(sail_res.get("findingKinds", []))
    expected_kinds = set(spec.get("expectedKinds", []))
    expect_clean = bool(spec.get("expectClean", True))
    bv = binsec_res["verdict"]

    if bv == "ERROR":
        err = binsec_res.get("error", "unknown binsec error")
        return "BINSEC ERROR", err, f"{sym}: BINSEC/Rel error: {err}"

    if bv == "UNKNOWN":
        note = "BINSEC/Rel returned UNKNOWN (incomplete exploration or solver timeout)"
        if allow_unknown:
            return "BINSEC UNKNOWN (ALLOWED)", note, None
        return "BINSEC UNKNOWN (FAIL)", note, f"{sym}: {note}"

    # CRITICAL DIFFERENTIAL SOUNDNESS INVARIANT:
    # `lean-bincheck sail-audit = CLEAN` AND `BINSEC/Rel = INSECURE` => SOUNDNESS BUG!
    if sail_clean and bv == "INSECURE":
        note = "SOUNDNESS DISAGREEMENT (FALSE CLEAN): sail-audit=CLEAN but BINSEC/Rel=INSECURE!"
        return "SOUNDNESS BUG!", note, f"{sym}: {note}"

    if sail_clean and bv == "SECURE":
        if not expect_clean:
            note = f"manifest expected leak ({sorted(expected_kinds)}) but both tools reported clean"
            return "MISSED EXPECTED LEAK", note, f"{sym}: {note}"
        return "AGREE (CLEAN)", "both sail-audit and BINSEC/Rel verify constant-time", None

    if (not sail_clean) and (sail_kinds & SAIL_FATAL_KINDS):
        fatal = ",".join(sorted(sail_kinds & SAIL_FATAL_KINDS))
        note = f"sail-audit failed with fatal error [{fatal}] (cannot treat as valid leak agreement)"
        return "SAIL AUDIT ERROR", note, f"{sym}: {note}"

    if (not sail_clean) and bv == "INSECURE":
        kinds_str = ",".join(sorted(sail_kinds))
        if expect_clean:
            note = f"unexpected leak caught by both tools; sail-audit=[{kinds_str}]"
            return "UNEXPECTED LEAK", note, f"{sym}: {note}"
        if expected_kinds and not expected_kinds.issubset(sail_kinds):
            missing = ",".join(sorted(expected_kinds - sail_kinds))
            note = f"sail-audit missed expectedKinds [{missing}] (got [{kinds_str}])"
            return "SAIL KIND MISMATCH", note, f"{sym}: {note}"
        return "AGREE (LEAK)", f"both caught leak; sail-audit=[{kinds_str}]", None

    # Remaining case: sail_clean == False and bv == "SECURE".
    # Allowed ONLY when every finding/expected kind is outside BINSEC/Rel's CT model
    # (non-doit, missing-wipe, unwiped-stack-spill) and matches expectedKinds.
    kinds_str = ",".join(sorted(sail_kinds))
    if expected_kinds & BINSEC_MUST_CATCH_KINDS or sail_kinds & BINSEC_MUST_CATCH_KINDS:
        note = (
            f"oracle liveness failure: BINSEC/Rel reported SECURE on CT leak "
            f"(sail=[{kinds_str}], expected={sorted(expected_kinds)})"
        )
        return "ORACLE LIVENESS FAIL", note, f"{sym}: {note}"

    if expect_clean:
        note = f"unexpected sail-audit finding [{kinds_str}] on expectClean symbol"
        return "UNEXPECTED SAIL FAIL", note, f"{sym}: {note}"

    if expected_kinds and not expected_kinds.issubset(sail_kinds):
        missing = ",".join(sorted(expected_kinds - sail_kinds))
        note = f"sail-audit missed expectedKinds [{missing}] (got [{kinds_str}])"
        return "SAIL KIND MISMATCH", note, f"{sym}: {note}"

    if sail_kinds and sail_kinds.issubset(BINCHECK_ONLY_KINDS):
        note = f"sail-audit caught [{kinds_str}] (strictly stronger than BINSEC/Rel CT model)"
        return "BINCHECK STRICTER", note, None

    note = f"unexpected disagreement: sail-audit=[{kinds_str}] vs BINSEC/Rel=SECURE"
    return "DISAGREEMENT", note, f"{sym}: {note}"


def detect_binsec_backend(
    binsec_bin_arg: str | None,
    docker_image_arg: str | None,
) -> tuple[str | None, str | None, str]:
    """Resolve live BINSEC execution backend: native binary, Docker image, or unavailable."""
    if binsec_bin_arg:
        p = shutil.which(binsec_bin_arg) or (binsec_bin_arg if Path(binsec_bin_arg).is_file() else None)
        if p:
            return p, None, f"native:{p}"
        return None, None, f"missing:{binsec_bin_arg}"

    if docker_image_arg:
        if shutil.which("docker"):
            chk = subprocess.run(["docker", "info"], capture_output=True, text=True)
            if chk.returncode == 0:
                return None, docker_image_arg, f"docker:{docker_image_arg}"
        return None, None, f"docker-unavailable:{docker_image_arg}"

    native = shutil.which("binsec")
    if native:
        return native, None, f"native:{native}"
    return None, None, "unavailable"


def compile_corpus_cx_x86_64_elf(out_dir: Path) -> Path:
    """Compile and link `oracles/corpus.c` + `oracles/cx.s` into a linked x86-64 ELF64 binary."""
    out_dir.mkdir(parents=True, exist_ok=True)
    elf_path = out_dir / "corpus_cx_x86_64.elf"

    # Prefer native x86-64 Linux clang when running on Linux x86-64 (-fno-pie -no-pie for concrete ET_EXEC addrs).
    if sys.platform.startswith("linux") and os.uname().machine in ("x86_64", "amd64"):
        subprocess.run(
            [
                "clang",
                "-O3",
                "-fno-pie",
                "-no-pie",
                str(ORACLES / "corpus.c"),
                str(ORACLES / "cx.s"),
                "-o",
                str(elf_path),
            ],
            check=True,
            capture_output=True,
            text=True,
        )
        return elf_path

    # Cross-compile + link freestanding x86-64 ELF64 on macOS/non-x86 hosts using clang + lld.
    clang = Path(shutil.which("clang") or "/usr/bin/clang")
    clang_inc_flags: list[str] = []
    existing_lld = shutil.which("ld.lld")
    if existing_lld:
        ld_lld = Path(existing_lld)
    else:
        ld_lld = out_dir / "ld.lld"
        toolchains = Path.home() / ".elan" / "toolchains"
        lld_src: Path | None = None
        if toolchains.is_dir():
            for cand in sorted(toolchains.glob("*/bin/ld64.lld"), reverse=True):
                lld_src = cand
                if (cand.parent.parent / "include" / "clang").is_dir():
                    clang_inc_flags = ["-nostdinc", "-isystem", str(cand.parent.parent / "include" / "clang")]
                break
        if lld_src is None:
            raise RuntimeError("No ELF linker (`ld.lld` or elan `ld64.lld`) found")
        if ld_lld.exists() or ld_lld.is_symlink():
            ld_lld.unlink()
        os.symlink(lld_src, ld_lld)

    inc_dir = out_dir / "freestanding_inc"
    inc_dir.mkdir(parents=True, exist_ok=True)
    (inc_dir / "stdlib.h").write_text(
        "#pragma once\n#include <stddef.h>\nvoid *malloc(size_t n);\nvoid free(void *p);\n"
    )
    (inc_dir / "string.h").write_text(
        "#pragma once\n#include <stddef.h>\nvoid *memset(void *s, int c, size_t n);\n"
    )
    shim_c = out_dir / "corpus_shim.c"
    shim_c.write_text(
        "#include <stddef.h>\n"
        "#include <stdint.h>\n"
        "static uint8_t heap_buf[4096];\n"
        "void *malloc(size_t n) { (void)n; return heap_buf; }\n"
        "void free(void *p) { (void)p; }\n"
        "void *memset(void *s, int c, size_t n) {\n"
        "  uint8_t *p = (uint8_t *)s;\n"
        "  for (size_t i = 0; i < n; i++) p[i] = (uint8_t)c;\n"
        "  return s;\n"
        "}\n"
        "int main(void);\n"
        "void _start(void) { (void)main(); for (;;) {} }\n"
    )

    corpus_o = out_dir / "corpus.o"
    cx_o = out_dir / "cx.o"
    shim_o = out_dir / "corpus_shim.o"

    common = [
        str(clang),
        "--target=x86_64-unknown-linux-gnu",
        "-ffreestanding",
        *clang_inc_flags,
        "-I",
        str(inc_dir),
        "-fno-stack-protector",
        "-fno-pic",
        "-mno-implicit-float",
        "-fno-vectorize",
        "-fno-slp-vectorize",
    ]
    subprocess.run([*common, "-O3", "-c", str(ORACLES / "corpus.c"), "-o", str(corpus_o)], check=True)
    subprocess.run(
        [str(clang), "--target=x86_64-unknown-linux-gnu", "-c", str(ORACLES / "cx.s"), "-o", str(cx_o)],
        check=True,
    )
    subprocess.run([*common, "-O2", "-c", str(shim_c), "-o", str(shim_o)], check=True)
    subprocess.run(
        [str(ld_lld), "-static", "-nostdlib", "-e", "_start", str(shim_o), str(corpus_o), str(cx_o), "-o", str(elf_path)],
        check=True,
    )
    return elf_path


def evaluate_target(
    *,
    label: str,
    elf_path: Path,
    manifest_path: Path,
    bincheck: Path,
    work_dir: Path,
    binsec_bin: str | None,
    docker_image: str | None,
    generate_only: bool,
    depth: int,
    timeout_sec: int,
    allow_unknown: bool,
    obj_layout: str = "auto",
) -> dict[str, Any]:
    """Run ELF parsing, `.ini` generation, `sail-audit`, and (when enabled) live BINSEC cross-check."""
    elf = parse_elf64_x86_64(elf_path)
    manifest = json.loads(manifest_path.read_text())
    symbols = manifest.get("symbols", [])
    if not symbols:
        raise ValueError(f"{manifest_path}: manifest has zero symbols")

    target_dir = work_dir / label
    target_dir.mkdir(parents=True, exist_ok=True)
    sail_json = target_dir / "sail_audit.json"
    sail_report = run_sail_audit(bincheck, manifest_path, elf_path, sail_json)
    sail_by_sym = {r["symbol"]: r for r in sail_report.get("results", [])}

    rows: list[dict[str, Any]] = []
    failures: list[str] = []

    if sail_report.get("isa") != "x86_64":
        failures.append(f"{label}: expected x86_64 sail-audit report, got isa={sail_report.get('isa')!r}")
    if not bool(sail_report.get("passed", False)):
        failures.append(f"{label}: sail-audit failed (rc={sail_report.get('_returncode')})")

    for spec in symbols:
        sym = spec["symbol"]
        if sym not in sail_by_sym:
            failures.append(f"{label}/{sym}: missing from sail-audit JSON report")
            continue

        ini_text, ini_meta = generate_binsec_ini(elf, spec, obj_layout=obj_layout)
        ini_path = target_dir / f"{sym}.ini"
        ini_path.write_text(ini_text)

        sail_res = sail_by_sym[sym]
        if generate_only:
            rows.append({
                "symbol": sym,
                "entry_addr": ini_meta["entry_addr"],
                "ini_path": str(ini_path),
                "sail_clean": bool(sail_res["clean"]),
                "sail_finding_kinds": sail_res.get("findingKinds", []),
                "binsec_verdict": "SKIPPED (generate-only)",
                "status": "INI GENERATED",
                "note": f"entry={ini_meta['entry_addr']}, script={ini_path.name}",
            })
            continue

        binsec_res = run_binsec_on_ini(
            elf_path,
            ini_path,
            binsec_bin=binsec_bin,
            docker_image=docker_image,
            depth=depth,
            timeout_sec=timeout_sec,
        )
        status, note, fail = cross_check_symbol(spec, sail_res, binsec_res, allow_unknown=allow_unknown)
        if fail:
            failures.append(f"{label}/{fail}")
        rows.append({
            "symbol": sym,
            "entry_addr": ini_meta["entry_addr"],
            "ini_path": str(ini_path),
            "sail_clean": bool(sail_res["clean"]),
            "sail_finding_kinds": sail_res.get("findingKinds", []),
            "binsec_verdict": binsec_res["verdict"],
            "binsec_leaks": binsec_res.get("leaks", []),
            "status": status,
            "note": note,
        })

    return {
        "label": label,
        "binary": str(elf_path),
        "manifest": str(manifest_path),
        "sail_passed": bool(sail_report.get("passed", False)),
        "rows": rows,
        "failures": failures,
    }


def print_target_table(res: dict[str, Any]) -> None:
    print(f"\nOracle B (BINSEC/Rel vs sail-audit) | target={res['label']} | binary={Path(res['binary']).name}")
    print("-" * 116)
    print(f"{'SYMBOL':24} {'ENTRY':12} {'SAIL':8} {'BINSEC/REL':24} {'STATUS':22} NOTES")
    print("-" * 116)
    for row in res["rows"]:
        sail_lbl = "CLEAN" if row["sail_clean"] else "FAIL"
        print(
            f"{row['symbol']:24} {row['entry_addr']:12} {sail_lbl:8} "
            f"{row['binsec_verdict']:24} {row['status']:22} {row['note']}"
        )
    print("-" * 116)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Oracle B: BINSEC/Rel (-sse -checkct) all-path SMT constant-time meta-oracle"
    )
    parser.add_argument("--binary", type=Path, help="Single linked x86-64 ELF64 binary to audit")
    parser.add_argument("--manifest", type=Path, help="Manifest `.secret.json` for `--binary`")
    parser.add_argument(
        "--bincheck",
        type=Path,
        default=DEFAULT_BINCHECK,
        help="Path to `lean-bincheck` executable",
    )
    parser.add_argument(
        "--work-dir",
        type=Path,
        default=BUILD,
        help="Directory for generated BINSEC `.ini` scripts and intermediate reports",
    )
    parser.add_argument("--binsec-bin", type=str, default=None, help="Explicit path to `binsec` executable")
    parser.add_argument(
        "--binsec-docker",
        type=str,
        default=None,
        help="Docker image containing `binsec` (e.g. `binsec/binsec:latest`)",
    )
    parser.add_argument(
        "--require-binsec",
        action="store_true",
        help="Fail non-zero if live `binsec` (native or Docker) is unavailable",
    )
    parser.add_argument(
        "--generate-only",
        action="store_true",
        help="Generate BINSEC `.ini` scripts and run `sail-audit`, skipping live `binsec` execution",
    )
    parser.add_argument("--depth", type=int, default=10000, help="BINSEC `-sse-depth` bound (default: 10000)")
    parser.add_argument("--timeout", type=int, default=60, help="BINSEC `-sse-timeout` seconds per symbol (default: 60)")
    parser.add_argument(
        "--allow-unknown",
        action="store_true",
        help="Do not fail when BINSEC/Rel returns UNKNOWN (default: fail closed)",
    )
    parser.add_argument(
        "--silo-elf",
        type=Path,
        default=DEFAULT_SILO_ARTIFACTS / "silo_e2e_x86_64.elf",
        help="Optional SiloE2E x86-64 ELF64 artifact for suite mode",
    )
    parser.add_argument(
        "--silo-manifest",
        type=Path,
        default=DEFAULT_SILO_ARTIFACTS / "SiloE2E.with_leak.secret.json",
        help="Optional SiloE2E manifest for suite mode",
    )
    parser.add_argument(
        "--obj-layout",
        choices=("auto", "lean", "raw"),
        default="auto",
        help="Object pointer layout for objShapes: auto (lean for l_/lp_/silo_, else raw), lean (+8B header), raw (+0B)",
    )
    parser.add_argument("--json", type=Path, default=None, help="Write full JSON report to this path")
    args = parser.parse_args(argv)

    if bool(args.binary) != bool(args.manifest):
        parser.error("--binary and --manifest must be provided together")

    if not args.bincheck.is_file():
        print(f"FAIL: lean-bincheck binary not found at {args.bincheck}; run `lake build` first", file=sys.stderr)
        return 1

    binsec_bin, docker_image, backend_desc = detect_binsec_backend(args.binsec_bin, args.binsec_docker)
    live_available = (binsec_bin is not None) or (docker_image is not None)
    generate_only = args.generate_only

    if not generate_only and not live_available:
        msg = (
            f"Oracle B (BINSEC/Rel) live backend unavailable ({backend_desc}): "
            "install `binsec` (`opam install binsec`) or pass `--binsec-docker binsec/binsec:latest`."
        )
        if args.require_binsec:
            print(f"FAIL: {msg}", file=sys.stderr)
            return 1
        print(f"NOTE: {msg} Running in `--generate-only` mode (ELF resolution + .ini generation + sail-audit).")
        generate_only = True

    work_dir = args.work_dir.resolve()
    work_dir.mkdir(parents=True, exist_ok=True)

    targets: list[tuple[str, Path, Path]] = []
    if args.binary and args.manifest:
        targets.append((args.binary.stem, args.binary.resolve(), args.manifest.resolve()))
    else:
        corpus_elf = compile_corpus_cx_x86_64_elf(work_dir)
        targets.append(("corpus", corpus_elf, ORACLES / "corpus.secret.json"))
        targets.append(("cx", corpus_elf, ORACLES / "cx.secret.json"))
        if args.silo_elf.is_file() and args.silo_manifest.is_file():
            targets.append(("silo_e2e", args.silo_elf.resolve(), args.silo_manifest.resolve()))

    all_results: list[dict[str, Any]] = []
    all_failures: list[str] = []

    for label, elf_path, manifest_path in targets:
        try:
            res = evaluate_target(
                label=label,
                elf_path=elf_path,
                manifest_path=manifest_path,
                bincheck=args.bincheck.resolve(),
                work_dir=work_dir,
                binsec_bin=binsec_bin,
                docker_image=docker_image,
                generate_only=generate_only,
                depth=args.depth,
                timeout_sec=args.timeout,
                allow_unknown=args.allow_unknown,
                obj_layout=args.obj_layout,
            )
            print_target_table(res)
            all_results.append(res)
            all_failures.extend(res["failures"])
        except Exception as exc:
            all_failures.append(f"{label}: {exc}")

    report = {
        "oracle": "binsec-rel",
        "mode": "generate-only" if generate_only else "live",
        "backend": backend_desc,
        "passed": len(all_failures) == 0,
        "targets": all_results,
        "failures": all_failures,
    }
    if args.json:
        args.json.parent.mkdir(parents=True, exist_ok=True)
        args.json.write_text(json.dumps(report, indent=2) + "\n")

    if all_failures:
        print(f"Oracle B (BINSEC/Rel) FAILED ({len(all_failures)} issue(s)):", file=sys.stderr)
        for f in all_failures:
            print(f"  - {f}", file=sys.stderr)
        return 1

    if generate_only:
        total_syms = sum(len(r["rows"]) for r in all_results)
        print(
            f"Oracle B (BINSEC/Rel) GENERATE-ONLY PASS: {total_syms} symbol .ini scripts generated & "
            "cross-linked with zero-objdump `sail-audit` (live SMT check runs in CI `verify-binsec-rel-x86-64`)."
        )
    else:
        total_syms = sum(len(r["rows"]) for r in all_results)
        print(
            f"Oracle B (BINSEC/Rel) PASSED ({backend_desc}): {total_syms} symbols cross-checked with "
            "zero false-clean soundness disagreements (sail-audit = CLEAN => BINSEC/Rel = SECURE)."
        )
    return 0


if __name__ == "__main__":
    sys.exit(main())
