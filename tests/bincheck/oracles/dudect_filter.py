#!/usr/bin/env python3
"""
Conditional Per-Stepping `dudect` Silicon Filter wrapping `lean-bincheck audit --json`.

Primary target: x86-64 Linux ELF server/enclave binaries (Silo on Intel Xeon /
AWS Nitro / Intel TDX) with Silo-aligned `DOITM` verification (`MSR_ARCH_CAPABILITIES`
0x10a bit 12 + `MSR_UARCH_MISC_CTL` 0x1b01 bit 0, matching `silo-os/boot/early.c`).
TODO(arm64): Full ARM64 / Apple Silicon `PSTATE.DIT` stepping-certificate fleet policy
is deferred behind x86-64 server qualification; local host runs remain supported.

How it works:
  1. Runs `lean-bincheck audit --manifest <M> --binary <B> --json <audit.json>`.
     Fails closed immediately if static auditing fails.
  2. Extracts a deterministic **ISA opcode & memory-pattern fingerprint** of all
     audited CLEAN symbols from the linked binary's disassembly (`objdump -d`).
  3. Resolves the host/target platform tuple `(isa, stepping, os, dit_state)` and
     loads the stepping-qualification cache `oracles/stepping_certs/<isa>_<stepping>.json`.
  4. Decides:
     - **SKIP** (`skip_cached`) iff a passing certificate exists for the exact
       `(isa, stepping, os, dit_state)` tuple, covers every opcode & memory-access
       pattern in the audited CLEAN symbols, and `--force-release` is NOT set.
     - **RUN** (`run_dudect`) on any cache miss: missing cert, new/uncertified
       opcode or memory pattern, CPU stepping/microcode change, OS change,
       DOITM/DIT state change, or `--force-release`.
  5. On a run, executes the real-silicon `dudect` harness (`oracles/run_dudect_oracle.py`
     or custom `--dudect-cmd` for remote Xeon/Nitro/TDX runners), fails closed on
     cross-architecture mismatch if no runner is given, and writes/updates the
     stepping certificate ONLY if `dudect` passes completely.
"""

import argparse
import hashlib
import json
import os
import platform
import re
import shlex
import shutil
import struct
import subprocess
import sys
import tempfile
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Dict, List, Optional, Set, Tuple

ROOT = Path(__file__).resolve().parent.parent
ORACLES = ROOT / "oracles"
DEFAULT_BINCHECK = (Path(os.environ["LEAN_BINCHECK"]) if os.environ.get("LEAN_BINCHECK") else (Path(shutil.which("lean-bincheck")) if shutil.which("lean-bincheck") else (ROOT.parent.parent / "build" / "release" / "stage1" / "bin" / "lean-bincheck")))
DEFAULT_CERTS_DIR = ORACLES / "stepping_certs"
DEFAULT_DUDECT_RUNNER = ORACLES / "run_dudect_oracle.py"

SCHEMA_VERSION = 1

# Intel DOITM MSR addresses/bits matching ~/code/silo-os/boot/early.c
MSR_ARCH_CAPABILITIES = 0x10A
ARCH_CAPABILITIES_DOITM = 1 << 12
MSR_UARCH_MISC_CTL = 0x1B01
UARCH_MISC_CTL_DOITM = 1 << 0

# Known Silo server/enclave stepping profiles (reference metadata)
SILO_KNOWN_STEPPINGS: Dict[str, Dict[str, Any]] = {
    "x86_64-fam6-mod85-step4": {
        "profile": "aws-nitro-m5-skylake",
        "model_name": "Intel Xeon Platinum 8175M",
        "doitm_offered": False,
    },
    "x86_64-fam6-mod106-step6": {
        "profile": "aws-nitro-m6i-icelake",
        "model_name": "Intel Xeon Platinum 8375C",
        "doitm_offered": True,
    },
    "x86_64-fam6-mod143-step8": {
        "profile": "intel-tdx-sapphire-rapids",
        "model_name": "Intel Xeon Sapphire Rapids (TDX)",
        "doitm_offered": True,
    },
}


def run_cmd(cmd: List[str], check: bool = True) -> subprocess.CompletedProcess:
    return subprocess.run(cmd, check=check, text=True, capture_output=True)


def normalize_host_isa() -> str:
    m = platform.machine().lower()
    if m in ("x86_64", "amd64"):
        return "x86_64"
    if m in ("arm64", "aarch64"):
        return "arm64"
    return m


def sanitize_filename_token(token: str) -> str:
    cleaned = re.sub(r"[^A-Za-z0-9._-]+", "_", token.strip())
    cleaned = re.sub(r"_+", "_", cleaned).strip("_")
    return cleaned or "unknown"


def detect_x86_64_linux_stepping() -> Tuple[str, Dict[str, Any]]:
    meta: Dict[str, Any] = {}
    cpuinfo = Path("/proc/cpuinfo")
    if not cpuinfo.exists():
        return "x86_64-unknown", meta
    family = model = stepping = None
    model_name = microcode = None
    flags: List[str] = []
    for line in cpuinfo.read_text(errors="replace").splitlines():
        if ":" not in line:
            continue
        k, v = [p.strip() for p in line.split(":", 1)]
        if k == "cpu family" and family is None:
            family = v
        elif k == "model" and model is None:
            model = v
        elif k == "stepping" and stepping is None:
            stepping = v
        elif k == "model name" and model_name is None:
            model_name = v
        elif k == "microcode" and microcode is None:
            microcode = v
        elif k == "flags" and not flags:
            flags = v.split()
        if family and model and stepping and model_name and microcode and flags:
            break
    meta["model_name"] = model_name or "unknown"
    meta["microcode"] = microcode or "unknown"
    meta["has_arch_capabilities_flag"] = "arch_capabilities" in flags
    if family and model and stepping:
        step_id = f"x86_64-fam{family}-mod{model}-step{stepping}"
        if microcode:
            meta["stepping_with_ucode"] = f"{step_id}-ucode_{microcode}"
        if step_id in SILO_KNOWN_STEPPINGS:
            meta["silo_profile"] = SILO_KNOWN_STEPPINGS[step_id]["profile"]
        return step_id, meta
    return sanitize_filename_token(model_name or "x86_64-unknown"), meta


def probe_x86_64_doitm_state(cpu_meta: Dict[str, Any]) -> Tuple[str, str]:
    """
    Probe Intel DOITM state matching `silo-os/boot/early.c`:
      1. Direct `/dev/cpu/0/msr` read of MSR 0x10a (bit 12) + MSR 0x1b01 (bit 0)
      2. `SILO_DOITM_STATE` env var (from Silo enclave boot report)
      3. `/proc/cpuinfo` `arch_capabilities` flag fallback
    Returns `(dit_state, doitm_status)`.
    """
    msr_path = Path("/dev/cpu/0/msr")
    if msr_path.exists():
        try:
            fd = os.open(str(msr_path), os.O_RDONLY)
            try:
                raw_arch = os.pread(fd, 8, MSR_ARCH_CAPABILITIES)
                if len(raw_arch) == 8:
                    arch_caps = struct.unpack("<Q", raw_arch)[0]
                    if (arch_caps & ARCH_CAPABILITIES_DOITM) == 0:
                        return "x86_64:DOITM=not_offered", "not_offered_msr"
                    raw_ctl = os.pread(fd, 8, MSR_UARCH_MISC_CTL)
                    if len(raw_ctl) == 8:
                        uarch_ctl = struct.unpack("<Q", raw_ctl)[0]
                        if (uarch_ctl & UARCH_MISC_CTL_DOITM) != 0:
                            return "x86_64:DOITM=on(msr_verified)", "enabled_msr_verified"
                        return "x86_64:DOITM=off(msr_verified)", "offered_disabled_msr"
            finally:
                os.close(fd)
        except OSError:
            pass

    env_state = os.environ.get("SILO_DOITM_STATE", "").strip().lower()
    if env_state == "on":
        return "x86_64:DOITM=on(silo_boot_attested)", "enabled_silo_boot_attested"
    if env_state == "off":
        return "x86_64:DOITM=off(silo_boot_attested)", "offered_disabled_boot_attested"
    if env_state == "not_offered":
        return "x86_64:DOITM=not_offered", "not_offered_boot_attested"

    if cpu_meta.get("has_arch_capabilities_flag") is False:
        return "x86_64:DOITM=not_offered", "not_offered_cpuinfo"
    return "x86_64:DOITM=unknown(msr_unprivileged)", "cpuid_arch_caps_msr_unprivileged"


def detect_host_platform(target_isa: str) -> Dict[str, Any]:
    sys_name = platform.system()
    os_id = f"{sys_name}-{platform.release()}"
    host_isa = normalize_host_isa()
    cpu_meta: Dict[str, Any] = {}

    if target_isa == "x86_64":
        if host_isa == "x86_64" and sys_name == "Linux":
            stepping, cpu_meta = detect_x86_64_linux_stepping()
            dit_state, doitm_status = probe_x86_64_doitm_state(cpu_meta)
            microcode = str(cpu_meta.get("microcode", "unknown"))
        else:
            # Cross-architecture audit (e.g. auditing x86-64 ELF from macOS arm64)
            stepping = f"cross_host_{host_isa}_unqualified"
            microcode = "unknown(cross_host)"
            dit_state = "x86_64:DOITM=unknown(cross_host)"
            doitm_status = "cross_host_unprobed"
        return {
            "isa": "x86_64",
            "host_isa": host_isa,
            "stepping": stepping,
            "microcode": microcode,
            "os": os_id,
            "dit_state": dit_state,
            "doitm_status": doitm_status,
            "cpu_meta": cpu_meta,
        }

    # TODO(arm64): Full ARM64/Apple Silicon PSTATE.DIT fleet qualification policy is deferred
    # behind x86-64 server/enclave target; local Apple Silicon host detection retained here.
    if sys_name == "Darwin" and host_isa == "arm64":
        brand = "Apple_Silicon"
        model = ""
        feat_dit = "0"
        os_build = "unknown"
        try:
            brand = run_cmd(["sysctl", "-n", "machdep.cpu.brand_string"]).stdout.strip()
            model = run_cmd(["sysctl", "-n", "hw.model"]).stdout.strip()
            feat_dit = run_cmd(["sysctl", "-n", "hw.optional.arm.FEAT_DIT"]).stdout.strip()
            os_build = run_cmd(["sysctl", "-n", "kern.osversion"]).stdout.strip() or "unknown"
        except Exception:
            pass
        stepping = f"{brand} ({model})" if model else brand
        dit_state = "arm64:PSTATE.DIT=1(verified)" if feat_dit == "1" else "arm64:PSTATE.DIT=0(unsupported)"
        return {
            "isa": "arm64",
            "host_isa": host_isa,
            "stepping": stepping,
            "microcode": f"darwin-build-{os_build}",
            "os": os_id,
            "dit_state": dit_state,
            "doitm_status": "not_applicable_arm64_todo",
            "cpu_meta": {"brand": brand, "model": model, "feat_dit": feat_dit == "1", "os_build": os_build},
        }

    return {
        "isa": target_isa,
        "host_isa": host_isa,
        "stepping": sanitize_filename_token(platform.processor() or host_isa),
        "microcode": "unknown",
        "os": os_id,
        "dit_state": f"{target_isa}:unknown",
        "doitm_status": "unknown",
        "cpu_meta": {},
    }


# ---------------------------------------------------------------------------
# Deterministic ISA Opcode & Memory-Pattern Fingerprinting
# ---------------------------------------------------------------------------

SYM_HEADER_RE = re.compile(r"^[0-9a-fA-F]+\s+<([^>]+)>:\s*$")
INSN_LINE_RE = re.compile(r"^\s*[0-9a-fA-F]+:\s+(?:[0-9a-fA-F]{2}(?:\s+[0-9a-fA-F]{2})*|[0-9a-fA-F]{8})\s+(.+)$")

X86_BRANCH_PREFIXES = ("j", "loop")
X86_CALL_OPS = {"call", "callq"}
X86_RET_OPS = {"ret", "retq", "repz retq"}
X86_PUSH_OPS = {"push", "pushq", "pushl"}
X86_POP_OPS = {"pop", "popq", "popl"}
X86_LEA_OPS = {"lea", "leaq", "leal"}

ARM64_BRANCH_PREFIXES = ("b.", "cbz", "cbnz", "tbz", "tbnz")
ARM64_LOAD_PREFIXES = ("ldr", "ldp", "ldur", "ldnp", "ldar", "ldaxr")
ARM64_STORE_PREFIXES = ("str", "stp", "stur", "stnp", "stlr", "stlxr")


def strip_symbol_prefix(sym: str) -> str:
    # Mach-O prefixes C symbols with a leading underscore; ELF does not.
    return sym[1:] if sym.startswith("_") else sym


def split_top_level_operands(ops_str: str) -> List[str]:
    parts: List[str] = []
    cur: List[str] = []
    depth = 0
    for ch in ops_str:
        if ch in "([":
            depth += 1
            cur.append(ch)
        elif ch in ")]":
            depth = max(0, depth - 1)
            cur.append(ch)
        elif ch == "," and depth == 0:
            parts.append("".join(cur).strip())
            cur = []
        else:
            cur.append(ch)
    tail = "".join(cur).strip()
    if tail:
        parts.append(tail)
    return parts


def classify_x86_64_mem_operand(op: str) -> Optional[str]:
    if "%fs:" in op or "%gs:" in op:
        return "mem-seg"
    m = re.search(r"\(([^)]*)\)", op)
    if not m:
        return None
    inner = m.group(1).replace(" ", "")
    if "%rip" in inner:
        return "mem-rip"
    parts = inner.split(",")
    if len(parts) >= 2 and parts[1]:
        return "mem-sib-indexed"
    base = parts[0] if parts else ""
    if base in ("%rsp", "%rbp", "%esp", "%ebp"):
        return "mem-stack-base"
    if base.startswith("%"):
        return "mem-base"
    return "mem-abs"


def classify_x86_64_instruction(mnemonic: str, ops_str: str) -> str:
    m = mnemonic.lower()
    ops = split_top_level_operands(ops_str) if ops_str else []

    if m in X86_RET_OPS:
        return f"{m}:ret"
    if m in X86_CALL_OPS:
        return f"{m}:call-indirect" if ops_str.startswith("*") else f"{m}:call-direct"
    if m.startswith(X86_BRANCH_PREFIXES) and m != "jmp":
        return f"{m}:branch-direct"
    if m == "jmp" or m == "jmpq":
        return f"{m}:branch-indirect" if ops_str.startswith("*") else f"{m}:branch-direct"
    if m in X86_PUSH_OPS:
        return f"{m}:stack-push"
    if m in X86_POP_OPS:
        return f"{m}:stack-pop"
    if m in X86_LEA_OPS:
        mem = classify_x86_64_mem_operand(ops[0]) if ops else None
        return f"{m}:lea-{mem or 'addr'}"

    mem_tags: List[Tuple[int, str]] = []
    for idx, op in enumerate(ops):
        tag = classify_x86_64_mem_operand(op)
        if tag is not None:
            mem_tags.append((idx, tag))

    if not mem_tags:
        return f"{m}:reg-only"

    # AT&T syntax: last operand is destination (except cmp/test where both are read)
    idx, tag = mem_tags[0]
    if m.startswith(("cmp", "test")):
        direction = "load"
    elif len(ops) == 1:
        direction = "rmw"
    elif idx == len(ops) - 1:
        direction = "store" if m.startswith(("mov", "set")) else "rmw"
    else:
        direction = "load"
    return f"{m}:{tag}:{direction}"


def classify_arm64_instruction(mnemonic: str, ops_str: str) -> str:
    m = mnemonic.lower()
    if m in ("ret", "retaa", "retab"):
        return f"{m}:ret"
    if m in ("bl", "blr"):
        return f"{m}:call-indirect" if m == "blr" else f"{m}:call-direct"
    if m == "b" or m.startswith(ARM64_BRANCH_PREFIXES):
        return f"{m}:branch-direct"
    if m == "br":
        return f"{m}:branch-indirect"

    bracket = re.search(r"\[([^\]]+)\](!?)", ops_str)
    if not bracket:
        return f"{m}:reg-only"

    inner = bracket.group(1)
    pre_idx = bracket.group(2) == "!"
    post_idx = bool(re.search(r"\],\s*#", ops_str))
    parts = [p.strip().lower() for p in inner.split(",")]
    base = parts[0] if parts else ""
    if pre_idx or post_idx:
        addr_kind = "mem-sp-prepost" if base == "sp" else "mem-prepost"
    elif len(parts) >= 2 and not parts[1].startswith("#"):
        addr_kind = "mem-indexed"
    elif base == "sp":
        addr_kind = "mem-sp"
    else:
        addr_kind = "mem-base"

    if m.startswith(ARM64_LOAD_PREFIXES):
        direction = "load-pair" if m.startswith("ldp") else "load"
    elif m.startswith(ARM64_STORE_PREFIXES):
        direction = "store-pair" if m.startswith("stp") else "store"
    else:
        direction = "mem"
    return f"{m}:{addr_kind}:{direction}"


def find_objdump() -> str:
    for cand in ("objdump", "llvm-objdump"):
        p = shutil.which(cand)
        if p:
            return p
    raise RuntimeError("neither `objdump` nor `llvm-objdump` found on PATH")


def extract_isa_fingerprint(
    binary: Path,
    isa: str,
    audited_results: List[Dict[str, Any]],
) -> Dict[str, Any]:
    """
    Disassembles `binary` and extracts a deterministic ISA opcode & memory-pattern
    fingerprint over all audited symbols (with primary certification sets computed
    over all audited CLEAN symbols).
    """
    objdump_bin = find_objdump()
    disasm = run_cmd([objdump_bin, "-d", str(binary)]).stdout

    # Map normalized symbol name -> list of (mnemonic, ops_str)
    sym_insns: Dict[str, List[Tuple[str, str]]] = {}
    cur_sym: Optional[str] = None
    for line in disasm.splitlines():
        hm = SYM_HEADER_RE.match(line)
        if hm:
            raw_sym = hm.group(1)
            cur_sym = raw_sym
            sym_insns.setdefault(raw_sym, [])
            continue
        if cur_sym is None:
            continue
        im = INSN_LINE_RE.match(line)
        if not im:
            continue
        body = im.group(1)
        # Strip disassembly comments (`# ...` or `; ...`)
        body = re.split(r"\s+[#;]", body, maxsplit=1)[0].strip()
        if not body:
            continue
        tokens = body.split(None, 1)
        mnem = tokens[0].lower()
        ops = tokens[1].strip() if len(tokens) > 1 else ""
        # Handle x86-64 prefix instructions (`lock addq`, `repz retq`, `data16 nop`)
        if isa == "x86_64" and mnem in ("lock", "rep", "repz", "repne", "bnd", "notrack") and ops:
            sub = ops.split(None, 1)
            mnem = f"{mnem} {sub[0].lower()}"
            ops = sub[1].strip() if len(sub) > 1 else ""
        sym_insns[cur_sym].append((mnem, ops))

    clean_opcodes: Set[str] = set()
    clean_patterns: Set[str] = set()
    per_symbol: Dict[str, Any] = {}
    clean_symbol_count = 0

    for r in sorted(audited_results, key=lambda x: x["symbol"]):
        sym = r["symbol"]
        is_clean = bool(r.get("clean", False))
        # Match either exact symbol name (ELF) or underscore-prefixed (Mach-O)
        insns = sym_insns.get(sym)
        if insns is None:
            insns = sym_insns.get("_" + sym)
        if insns is None:
            # Fallback: strip prefix match
            for k, v in sym_insns.items():
                if strip_symbol_prefix(k) == sym:
                    insns = v
                    break

        # Fail closed: never allow an audited CLEAN symbol with missing/empty disassembly
        # to produce an empty opcode set that would falsely hit a stale stepping certificate.
        if is_clean and not insns:
            raise ValueError(
                f"CLEAN symbol `{sym}` yielded 0 disassembled instructions in `{binary}`; "
                f"refusing to fail open"
            )
        insns = insns or []

        op_set: Set[str] = set()
        pat_set: Set[str] = set()
        for mnem, ops in insns:
            op_set.add(mnem)
            if isa == "x86_64":
                pat_set.add(classify_x86_64_instruction(mnem, ops))
            else:
                pat_set.add(classify_arm64_instruction(mnem, ops))

        sorted_ops = sorted(op_set)
        sorted_pats = sorted(pat_set)
        sym_payload = {
            "isa": isa,
            "symbol": sym,
            "clean": is_clean,
            "opcodes": sorted_ops,
            "opcode_mem_patterns": sorted_pats,
        }
        sym_sha = hashlib.sha256(
            json.dumps(sym_payload, sort_keys=True, separators=(",", ":")).encode()
        ).hexdigest()
        per_symbol[sym] = {
            "clean": is_clean,
            "instr_count": len(insns),
            "opcodes": sorted_ops,
            "opcode_mem_patterns": sorted_pats,
            "sha256": sym_sha,
        }
        if is_clean:
            clean_symbol_count += 1
            clean_opcodes.update(op_set)
            clean_patterns.update(pat_set)

    if clean_symbol_count == 0 or not clean_opcodes or not clean_patterns:
        raise ValueError(
            f"no CLEAN symbols with decoded instructions found in `{binary}` "
            f"(clean_symbol_count={clean_symbol_count}); refusing to certify empty fingerprint"
        )

    canonical_clean = {
        "schema_version": SCHEMA_VERSION,
        "isa": isa,
        "opcodes": sorted(clean_opcodes),
        "opcode_mem_patterns": sorted(clean_patterns),
    }
    fp_sha256 = hashlib.sha256(
        json.dumps(canonical_clean, sort_keys=True, separators=(",", ":")).encode()
    ).hexdigest()

    return {
        "schema_version": SCHEMA_VERSION,
        "audit_mode": "objdump",
        "isa": isa,
        "fingerprint_sha256": fp_sha256,
        "clean_symbol_count": clean_symbol_count,
        "total_symbol_count": len(audited_results),
        "opcodes": sorted(clean_opcodes),
        "opcode_mem_patterns": sorted(clean_patterns),
        "per_symbol": per_symbol,
    }


def extract_isa_fingerprint_from_sail_json(
    isa: str,
    audited_results: List[Dict[str, Any]],
) -> Dict[str, Any]:
    """
    Build a deterministic ISA opcode & memory-pattern fingerprint directly from
    `lean-bincheck sail-audit --json` output (raw-byte `DecoderX86`, ZERO `objdump`).
    Fails closed if any audited CLEAN symbol is missing `opcodes` or
    `opcodeMemPatterns` or if `clean_symbol_count == 0`.
    """
    clean_opcodes: Set[str] = set()
    clean_patterns: Set[str] = set()
    per_symbol: Dict[str, Any] = {}
    clean_symbol_count = 0

    for r in sorted(audited_results, key=lambda x: x["symbol"]):
        sym = r["symbol"]
        is_clean = bool(r.get("clean", False))
        raw_ops = r.get("opcodes")
        raw_pats = r.get("opcodeMemPatterns")
        if raw_pats is None:
            raw_pats = r.get("opcode_mem_patterns")

        if is_clean:
            if not isinstance(raw_ops, list) or len(raw_ops) == 0:
                raise ValueError(
                    f"sail-audit JSON missing or empty `opcodes` for CLEAN symbol `{sym}`; "
                    f"refusing to fail open"
                )
            if not isinstance(raw_pats, list) or len(raw_pats) == 0:
                raise ValueError(
                    f"sail-audit JSON missing or empty `opcodeMemPatterns` for CLEAN symbol `{sym}`; "
                    f"refusing to fail open"
                )

        sorted_ops = sorted({str(op).lower() for op in (raw_ops or []) if str(op).strip()})
        sorted_pats = sorted({str(p) for p in (raw_pats or []) if str(p).strip()})

        if is_clean and (not sorted_ops or not sorted_pats):
            raise ValueError(
                f"sail-audit JSON yielded empty normalized fingerprint for CLEAN symbol `{sym}`; "
                f"refusing to fail open"
            )

        sym_payload = {
            "audit_mode": "sail",
            "isa": isa,
            "symbol": sym,
            "clean": is_clean,
            "opcodes": sorted_ops,
            "opcode_mem_patterns": sorted_pats,
        }
        sym_sha = hashlib.sha256(
            json.dumps(sym_payload, sort_keys=True, separators=(",", ":")).encode()
        ).hexdigest()
        per_symbol[sym] = {
            "clean": is_clean,
            "instr_count": int(r.get("instrCount", len(sorted_pats))),
            "opcodes": sorted_ops,
            "opcode_mem_patterns": sorted_pats,
            "sha256": sym_sha,
        }
        if is_clean:
            clean_symbol_count += 1
            clean_opcodes.update(sorted_ops)
            clean_patterns.update(sorted_pats)

    if clean_symbol_count == 0 or not clean_opcodes or not clean_patterns:
        raise ValueError(
            f"no CLEAN symbols with Sail raw-byte opcodes found in sail-audit JSON "
            f"(clean_symbol_count={clean_symbol_count}); refusing to certify empty fingerprint"
        )

    canonical_clean = {
        "schema_version": SCHEMA_VERSION,
        "audit_mode": "sail",
        "isa": isa,
        "opcodes": sorted(clean_opcodes),
        "opcode_mem_patterns": sorted(clean_patterns),
    }
    fp_sha256 = hashlib.sha256(
        json.dumps(canonical_clean, sort_keys=True, separators=(",", ":")).encode()
    ).hexdigest()

    return {
        "schema_version": SCHEMA_VERSION,
        "audit_mode": "sail",
        "isa": isa,
        "fingerprint_sha256": fp_sha256,
        "clean_symbol_count": clean_symbol_count,
        "total_symbol_count": len(audited_results),
        "opcodes": sorted(clean_opcodes),
        "opcode_mem_patterns": sorted(clean_patterns),
        "per_symbol": per_symbol,
    }


# ---------------------------------------------------------------------------
# Stepping-Qualification Cache Logic
# ---------------------------------------------------------------------------

def cert_path_for(certs_dir: Path, isa: str, stepping: str) -> Path:
    return certs_dir / f"{sanitize_filename_token(isa)}_{sanitize_filename_token(stepping)}.json"


def evaluate_cache(
    cert: Optional[Dict[str, Any]],
    platform_key: Dict[str, str],
    fingerprint: Dict[str, Any],
    force_release: bool,
) -> Tuple[bool, List[str], Dict[str, Any]]:
    """
    Returns `(should_skip, reasons, details)`.
    """
    if force_release:
        return False, ["force_release"], {}
    if cert is None:
        return False, ["no_certificate"], {}

    reasons: List[str] = []
    if cert.get("schema_version") != SCHEMA_VERSION:
        reasons.append("schema_version_mismatch")
    if not cert.get("dudect_passed", False):
        reasons.append("previous_cert_failed")
    cur_mode = fingerprint.get("audit_mode", "objdump")
    if cert.get("audit_mode", "objdump") != cur_mode:
        reasons.append("audit_mode_changed")

    cert_key = cert.get("platform", {})
    for field in ("isa", "stepping", "microcode", "os", "dit_state"):
        if cert_key.get(field) != platform_key.get(field):
            reasons.append(f"{field}_changed")

    cert_ops = set(cert.get("certified_opcodes", []))
    cert_pats = set(cert.get("certified_opcode_mem_patterns", []))
    cur_ops = set(fingerprint.get("opcodes", []))
    cur_pats = set(fingerprint.get("opcode_mem_patterns", []))

    uncertified_ops = sorted(cur_ops - cert_ops)
    uncertified_pats = sorted(cur_pats - cert_pats)
    if uncertified_ops:
        reasons.append("uncertified_opcodes")
    if uncertified_pats:
        reasons.append("uncertified_opcode_mem_patterns")

    details = {
        "uncertified_opcodes": uncertified_ops,
        "uncertified_opcode_mem_patterns": uncertified_pats,
    }
    return (len(reasons) == 0), reasons, details


def build_updated_cert(
    existing_cert: Optional[Dict[str, Any]],
    platform_info: Dict[str, Any],
    fingerprint: Dict[str, Any],
    dudect_summary: Dict[str, Any],
    binary: Path,
    manifest: Path,
) -> Dict[str, Any]:
    platform_key = {
        "isa": platform_info["isa"],
        "stepping": platform_info["stepping"],
        "microcode": platform_info["microcode"],
        "os": platform_info["os"],
        "dit_state": platform_info["dit_state"],
    }
    # Merge certified opcode/pattern sets ONLY if the existing cert matches the exact platform key & audit mode
    cur_mode = fingerprint.get("audit_mode", "objdump")
    same_platform = (
        existing_cert is not None
        and existing_cert.get("dudect_passed", False)
        and existing_cert.get("audit_mode", "objdump") == cur_mode
        and existing_cert.get("platform") == platform_key
    )
    merged_ops = set(fingerprint["opcodes"])
    merged_pats = set(fingerprint["opcode_mem_patterns"])
    if same_platform and existing_cert is not None:
        merged_ops.update(existing_cert.get("certified_opcodes", []))
        merged_pats.update(existing_cert.get("certified_opcode_mem_patterns", []))

    return {
        "schema_version": SCHEMA_VERSION,
        "audit_mode": cur_mode,
        "certified_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "platform": platform_key,
        "doitm_status": platform_info.get("doitm_status", "unknown"),
        "cpu_meta": platform_info.get("cpu_meta", {}),
        "dudect_passed": bool(dudect_summary.get("passed", False)),
        "last_fingerprint_sha256": fingerprint["fingerprint_sha256"],
        "certified_opcodes": sorted(merged_ops),
        "certified_opcode_mem_patterns": sorted(merged_pats),
        "last_audit": {
            "binary": str(binary),
            "manifest": str(manifest),
            "clean_symbol_count": fingerprint["clean_symbol_count"],
            "total_symbol_count": fingerprint["total_symbol_count"],
        },
        "dudect_evidence": {
            "threshold": dudect_summary.get("threshold", 4.5),
            "samples_per_class": dudect_summary.get("samples_per_class"),
            "batch_size": dudect_summary.get("batch_size"),
            "carry_edge_blind_spot_proven": dudect_summary.get("carry_edge_blind_spot_proven"),
            "hardware": dudect_summary.get("hardware", {}),
            "result_count": len(dudect_summary.get("results", [])),
            "max_clean_abs_t": max(
                (
                    r["abs_t"]
                    for r in dudect_summary.get("results", [])
                    if not r.get("symbol", "").startswith("bc_mut_")
                ),
                default=0.0,
            ),
        },
    }


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Conditional per-stepping dudect silicon filter wrapping `lean-bincheck audit --json`"
    )
    parser.add_argument("--manifest", type=Path, required=True, help="Path to `.secret.json` manifest")
    parser.add_argument("--binary", type=Path, required=True, help="Path to linked ELF/Mach-O binary")
    parser.add_argument("--isa", choices=("auto", "x86_64", "arm64"), default="auto", help="ISA override")
    parser.add_argument(
        "--audit-mode",
        choices=("objdump", "sail"),
        default="objdump",
        help="Static audit backend: `objdump` (default) or `sail` (raw-byte `sail-audit --json`, zero `objdump`)",
    )
    parser.add_argument("--strict", action="store_true", help="Pass `--strict` to `lean-bincheck audit`")
    parser.add_argument("--bincheck", type=Path, default=DEFAULT_BINCHECK, help="Path to `lean-bincheck` executable")
    parser.add_argument("--certs-dir", type=Path, default=DEFAULT_CERTS_DIR, help="Stepping certificate cache directory")
    parser.add_argument("--stepping", type=str, default=None, help="Override CPU stepping identifier")
    parser.add_argument("--microcode", type=str, default=None, help="Override CPU microcode / firmware revision")
    parser.add_argument("--os", dest="os_override", type=str, default=None, help="Override OS identifier")
    parser.add_argument("--dit-state", type=str, default=None, help="Override DOITM/DIT state string")
    parser.add_argument("--force-release", action="store_true", help="Bypass stepping cache and force dudect execution")
    parser.add_argument(
        "--require-doitm",
        action="store_true",
        help="On x86-64, fail closed unless DOITM is verified enabled",
    )
    parser.add_argument(
        "--dudect-cmd",
        type=str,
        default=None,
        help="Custom dudect runner command (receives `--json <out>` appended; use for remote Xeon/Nitro/TDX or tests)",
    )
    parser.add_argument("--json", type=Path, default=None, help="Write structured filter decision report JSON")
    args = parser.parse_args()

    if not args.bincheck.exists():
        print(f"error: lean-bincheck binary not found at {args.bincheck}; run `lake build` first", file=sys.stderr)
        return 1
    if not args.manifest.exists():
        print(f"error: manifest not found: {args.manifest}", file=sys.stderr)
        return 1
    if not args.binary.exists():
        print(f"error: binary not found: {args.binary}", file=sys.stderr)
        return 1

    with tempfile.TemporaryDirectory(prefix="dudect_filter_") as tmpdir:
        tmp = Path(tmpdir)
        audit_json_path = tmp / "audit.json"
        dudect_json_path = tmp / "dudect.json"

        # 1. Run `lean-bincheck audit --json` or `lean-bincheck sail-audit --json`
        if args.audit_mode == "sail":
            audit_cmd = [
                str(args.bincheck),
                "sail-audit",
                "--manifest",
                str(args.manifest),
                "--binary",
                str(args.binary),
                "--json",
                str(audit_json_path),
            ]
            if args.isa != "auto":
                audit_cmd += ["--isa", args.isa]
        else:
            audit_cmd = [
                str(args.bincheck),
                "audit",
                "--manifest",
                str(args.manifest),
                "--binary",
                str(args.binary),
                "--isa",
                args.isa,
                "--json",
                str(audit_json_path),
            ]
        if args.strict:
            audit_cmd.append("--strict")

        audit_proc = run_cmd(audit_cmd, check=False)
        if audit_proc.returncode != 0 or not audit_json_path.exists():
            if audit_proc.stdout:
                print(audit_proc.stdout, end="")
            if audit_proc.stderr:
                print(audit_proc.stderr, file=sys.stderr, end="")
            print(
                f"FAIL: static `lean-bincheck {'sail-audit' if args.audit_mode == 'sail' else 'audit'}` "
                f"failed; refusing to certify stepping.",
                file=sys.stderr,
            )
            return 1

        audit_data = json.loads(audit_json_path.read_text())
        isa = audit_data.get("isa", "x86_64" if args.audit_mode == "sail" else args.isa)

        # 2. Extract deterministic ISA opcode & memory-pattern fingerprint (fail closed)
        try:
            if args.audit_mode == "sail":
                fingerprint = extract_isa_fingerprint_from_sail_json(isa, audit_data["results"])
            else:
                fingerprint = extract_isa_fingerprint(args.binary, isa, audit_data["results"])
        except ValueError as exc:
            print(f"FAIL: {exc}", file=sys.stderr)
            return 1

        # 3. Resolve `(isa, stepping, microcode, os, dit_state)`
        platform_info = detect_host_platform(isa)
        if args.stepping:
            platform_info["stepping"] = args.stepping
            if args.stepping in SILO_KNOWN_STEPPINGS:
                platform_info["cpu_meta"]["silo_profile"] = SILO_KNOWN_STEPPINGS[args.stepping]["profile"]
        if args.microcode:
            platform_info["microcode"] = args.microcode
            platform_info["cpu_meta"]["microcode"] = args.microcode
        if args.os_override:
            platform_info["os"] = args.os_override
        if args.dit_state:
            platform_info["dit_state"] = args.dit_state

        def doitm_is_verified_on(state: str) -> bool:
            return "DOITM=on(" in state or state.endswith("DOITM=on")

        if isa == "x86_64" and args.require_doitm and not doitm_is_verified_on(platform_info["dit_state"]):
            print(
                f"FAIL: --require-doitm set for x86-64 target, but detected dit_state=`{platform_info['dit_state']}`",
                file=sys.stderr,
            )
            return 1

        platform_key = {
            "isa": platform_info["isa"],
            "stepping": platform_info["stepping"],
            "microcode": platform_info["microcode"],
            "os": platform_info["os"],
            "dit_state": platform_info["dit_state"],
        }

        # 4. Check stepping-qualification cache
        cpath = cert_path_for(args.certs_dir, platform_key["isa"], platform_key["stepping"])
        existing_cert: Optional[Dict[str, Any]] = None
        if cpath.exists():
            try:
                existing_cert = json.loads(cpath.read_text())
            except json.JSONDecodeError:
                existing_cert = None

        should_skip, reasons, diff_details = evaluate_cache(
            existing_cert, platform_key, fingerprint, args.force_release
        )

        print(
            f"dudect-filter | mode={args.audit_mode} | isa={platform_key['isa']} | "
            f"stepping={platform_key['stepping']} | ucode={platform_key['microcode']} | "
            f"os={platform_key['os']} | dit={platform_key['dit_state']}"
        )
        print(
            f"  static audit : PASSED ({fingerprint['clean_symbol_count']} CLEAN / "
            f"{fingerprint['total_symbol_count']} audited)"
        )
        print(
            f"  fingerprint  : {fingerprint['fingerprint_sha256'][:16]}... "
            f"({len(fingerprint['opcodes'])} opcodes, {len(fingerprint['opcode_mem_patterns'])} opcode+mem patterns)"
        )
        print(f"  cert cache   : {cpath}")

        dudect_summary: Optional[Dict[str, Any]] = None
        if should_skip:
            decision = "skip_cached"
            print(
                f"  decision     : SKIP dudect (stepping already certified at "
                f"{existing_cert.get('certified_at_utc', 'unknown')} covering all "
                f"{len(fingerprint['opcode_mem_patterns'])} patterns)"
            )
        else:
            decision = "run_dudect"
            print(f"  decision     : RUN dudect (trigger: {', '.join(reasons)})")
            if diff_details.get("uncertified_opcode_mem_patterns"):
                preview = ", ".join(diff_details["uncertified_opcode_mem_patterns"][:8])
                extra = len(diff_details["uncertified_opcode_mem_patterns"]) - 8
                suffix = f" (+{extra} more)" if extra > 0 else ""
                print(f"  new patterns : {preview}{suffix}")

            # 5. Execute real-silicon dudect harness (fail closed on cross-arch without custom runner)
            if args.dudect_cmd:
                runner_cmd = shlex.split(args.dudect_cmd) + ["--json", str(dudect_json_path)]
            else:
                if platform_info["isa"] != platform_info["host_isa"]:
                    print(
                        f"FAIL (CROSS_ARCH_DUDECT_REQUIRED): binary ISA `{platform_info['isa']}` requires real "
                        f"`{platform_info['isa']}` silicon (host is `{platform_info['host_isa']}`). "
                        f"Run on an `{platform_info['isa']}` server/enclave or supply `--dudect-cmd`.",
                        file=sys.stderr,
                    )
                    return 2
                runner_cmd = [sys.executable, str(DEFAULT_DUDECT_RUNNER), "--json", str(dudect_json_path)]
                if args.require_doitm:
                    runner_cmd.append("--require-doitm")

            dudect_proc = run_cmd(runner_cmd, check=False)
            if dudect_proc.stdout:
                print(dudect_proc.stdout, end="")
            if dudect_proc.stderr:
                print(dudect_proc.stderr, file=sys.stderr, end="")
            if dudect_proc.returncode != 0 or not dudect_json_path.exists():
                print("FAIL: silicon dudect harness failed; stepping certificate NOT updated.", file=sys.stderr)
                return 1

            dudect_summary = json.loads(dudect_json_path.read_text())
            if not dudect_summary.get("passed", False):
                print("FAIL: dudect report indicates failure; stepping certificate NOT updated.", file=sys.stderr)
                return 1

            # If dudect probed hardware directly and caller did not override dit_state,
            # record the hardware-verified dit_state in both platform_info and platform_key,
            # and re-check --require-doitm before writing the certificate.
            hw = dudect_summary.get("hardware", {})
            if not args.dit_state and hw.get("dit_state"):
                platform_info["dit_state"] = hw["dit_state"]
                platform_key["dit_state"] = hw["dit_state"]
            if not args.dit_state and hw.get("doitm_status"):
                platform_info["doitm_status"] = hw["doitm_status"]

            if isa == "x86_64" and args.require_doitm and not doitm_is_verified_on(platform_key["dit_state"]):
                print(
                    f"FAIL: --require-doitm set for x86-64 target, but hardware dudect reported "
                    f"dit_state=`{platform_key['dit_state']}`; stepping certificate NOT updated.",
                    file=sys.stderr,
                )
                return 1

            updated_cert = build_updated_cert(
                existing_cert, platform_info, fingerprint, dudect_summary, args.binary, args.manifest
            )
            platform_key = dict(updated_cert["platform"])
            cpath.parent.mkdir(parents=True, exist_ok=True)
            cpath.write_text(json.dumps(updated_cert, indent=2) + "\n")
            print(f"  cert updated : {cpath} ({len(updated_cert['certified_opcode_mem_patterns'])} certified patterns)")

        filter_report = {
            "passed": True,
            "audit_mode": args.audit_mode,
            "decision": decision,
            "reasons": reasons,
            "platform": platform_key,
            "cert_path": str(cpath),
            "fingerprint": fingerprint,
            "diff_details": diff_details,
            "dudect_summary": dudect_summary,
        }
        if args.json is not None:
            args.json.parent.mkdir(parents=True, exist_ok=True)
            args.json.write_text(json.dumps(filter_report, indent=2) + "\n")
        return 0


if __name__ == "__main__":
    sys.exit(main())
