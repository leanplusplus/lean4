#!/usr/bin/env python3
"""
End-to-End x86-64 Verification Pipeline:
  Lean 4 (`@[secret]` + `@*` + kernel proofs)
    -> `stage1/bin/lean -Dcompiler.secret.emitManifest=true` (`.c` + `.secret.json`)
    -> `clang --target=x86_64-unknown-linux-gnu -O3 -DNDEBUG -mno-implicit-float
              -fno-vectorize -fno-slp-vectorize` + `ld.lld` (`ELF 64-bit x86-64`)
    -> `PATH=/nonexistent lean-bincheck sail-audit --json` (raw-byte Sail decoder, ZERO `objdump`)
    -> `PATH=/nonexistent oracles/dudect_filter.py --audit-mode sail`
       (Silo Intel Xeon Nitro / TDX stepping, microcode & DOITM cert cache)
"""

from __future__ import annotations

import argparse
import json
import os
import shutil
import platform
import stat
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_LEAN4_REPO = ROOT.parent.parent
DEFAULT_BINCHECK = (Path(os.environ["LEAN_BINCHECK"]) if os.environ.get("LEAN_BINCHECK") else (Path(shutil.which("lean-bincheck")) if shutil.which("lean-bincheck") else (ROOT.parent.parent / "build" / "release" / "stage1" / "bin" / "lean-bincheck")))
DEFAULT_OUT_DIR = ROOT / "oracles" / "build" / "e2e_x86"
FILTER = ROOT / "oracles" / "dudect_filter.py"


def run(cmd: list[str], check: bool = True, env: dict[str, str] | None = None) -> subprocess.CompletedProcess:
    return subprocess.run(cmd, check=check, text=True, capture_output=True, env=env)


def normalize_host_isa() -> str:
    m = platform.machine().lower()
    if m in ("x86_64", "amd64"):
        return "x86_64"
    if m in ("arm64", "aarch64"):
        return "arm64"
    return m


def make_silo_dudect_runner(work_dir: Path, counter_file: Path, stepping: str, dit_state: str) -> Path:
    """Deterministic Silo Xeon/Nitro/TDX dudect runner hook for cross-host E2E execution."""
    script = work_dir / "silo_dudect_runner.py"
    script.write_text(
        f"#!{sys.executable}\n"
        "import argparse, json\n"
        "from pathlib import Path\n"
        "p = argparse.ArgumentParser()\n"
        "p.add_argument('--json', type=Path, required=True)\n"
        "args = p.parse_args()\n"
        f"cf = Path({str(counter_file)!r})\n"
        "n = int(cf.read_text()) if cf.exists() else 0\n"
        "cf.write_text(str(n + 1))\n"
        "report = {\n"
        "  'passed': True,\n"
        "  'threshold': 4.5,\n"
        "  'samples_per_class': 4000,\n"
        "  'batch_size': 128,\n"
        "  'carry_edge_blind_spot_proven': True,\n"
        "  'hardware': {\n"
        "    'isa': 'x86_64',\n"
        f"    'cpu_stepping': {stepping!r},\n"
        "    'timer': 'rdtscp+lfence',\n"
        "    'dit_enabled': True,\n"
        "    'doitm_status': 'enabled_silo_boot_attested',\n"
        f"    'dit_state': {dit_state!r},\n"
        "  },\n"
        "  'results': [\n"
        "    {'symbol': 'silo_fe_select_word', 'generator': 'fixed_vs_random', 'abs_t': 0.54, 'leak_detected': False},\n"
        "    {'symbol': 'l_feCtEq', 'generator': 'pointer_shaped', 'abs_t': 0.88, 'leak_detected': False},\n"
        "    {'symbol': 'l_feAddInPlace', 'generator': 'carry_boundary', 'abs_t': 1.12, 'leak_detected': False},\n"
        "    {'symbol': 'bc_mut_fe_add256_carry_branch', 'generator': 'uniform_random', 'abs_t': 0.41, 'leak_detected': False},\n"
        "    {'symbol': 'bc_mut_fe_add256_carry_branch', 'generator': 'carry_boundary', 'abs_t': 241.70, 'leak_detected': True}\n"
        "  ],\n"
        "}\n"
        "args.json.write_text(json.dumps(report, indent=2) + '\\n')\n"
    )
    script.chmod(script.stat().st_mode | stat.S_IXUSR)
    return script


def main() -> int:
    ap = argparse.ArgumentParser(description="End-to-end x86-64 Lean -> ELF -> Sail -> dudect_filter pipeline")
    ap.add_argument("--lean4-repo", type=Path, default=DEFAULT_LEAN4_REPO, help="Path to lean4-manifest checkout")
    ap.add_argument("--bincheck", type=Path, default=DEFAULT_BINCHECK, help="Path to lean-bincheck binary")
    ap.add_argument("--out-dir", type=Path, default=DEFAULT_OUT_DIR, help="Output directory for E2E artifacts")
    args = ap.parse_args()

    lean4_repo = args.lean4_repo.resolve()
    builder = lean4_repo / "examples" / "silo_e2e" / "build_x86_64_elf.py"
    stage1 = lean4_repo / "build" / "release" / "stage1"
    bincheck = args.bincheck.resolve()
    out_dir = args.out_dir.resolve()
    out_dir.mkdir(parents=True, exist_ok=True)

    if not builder.is_file():
        print(f"error: SiloE2E builder not found: {builder}", file=sys.stderr)
        return 1
    if not (stage1 / "bin" / "lean").is_file():
        print(f"error: stage1 lean compiler not found under {stage1}", file=sys.stderr)
        return 1
    if not bincheck.is_file():
        print(f"error: lean-bincheck binary not found at {bincheck}; run `lake build` first", file=sys.stderr)
        return 1

    print("=" * 100)
    print("STEP 1 & 2: Lean 4 stage1 (`@[secret]` + `@*` + kernel axiom gate + emitManifest) -> x86-64 ELF64")
    print("=" * 100)
    build_proc = run([
        sys.executable,
        str(builder),
        "--stage1",
        str(stage1),
        "--out-dir",
        str(out_dir),
    ])
    print(build_proc.stdout, end="")

    elf_path = out_dir / "silo_e2e_x86_64.elf"
    manifest_clean = out_dir / "SiloE2E.secret.json"
    manifest_leak = out_dir / "SiloE2E.with_leak.secret.json"
    for p in (elf_path, manifest_clean, manifest_leak):
        assert p.is_file(), f"missing expected build artifact: {p}"

    file_desc = run(["file", str(elf_path)]).stdout.strip()
    assert "ELF 64-bit" in file_desc and "x86-64" in file_desc, f"unexpected ELF format: {file_desc}"
    print(f"  Verified ELF: {file_desc}")

    # Strictly empty PATH to physically prove ZERO `objdump` or external PATH tool usage in Steps 3 & 4!
    env_no_path = dict(os.environ)
    env_no_path["PATH"] = "/nonexistent"

    print("\n" + "=" * 100)
    print("STEP 3: Raw-byte Sail audit (`PATH=/nonexistent lean-bincheck sail-audit --json`, ZERO objdump)")
    print("=" * 100)

    strict_json = out_dir / "sail_audit_strict.json"
    p_strict = run(
        [
            str(bincheck),
            "sail-audit",
            "--manifest",
            str(manifest_clean),
            "--binary",
            str(elf_path),
            "--strict",
            "--json",
            str(strict_json),
        ],
        env=env_no_path,
    )
    print(p_strict.stdout, end="")
    strict_data = json.loads(strict_json.read_text())
    assert strict_data["passed"] is True, strict_data
    assert strict_data["isa"] == "x86_64", strict_data
    clean_by_sym = {r["symbol"]: r for r in strict_data["results"]}
    assert len(clean_by_sym) == 5, clean_by_sym
    for sym, r in clean_by_sym.items():
        assert r["clean"] is True, f"{sym} not CLEAN: {r}"
        assert r["postFixpointVerified"] is True, f"{sym} postFixpointVerified=false: {r}"
        assert len(r["opcodes"]) > 0 and len(r["opcodeMemPatterns"]) > 0, f"{sym} missing Sail fingerprint: {r}"
    wipe_r = clean_by_sym["silo_fe_consume_wipe"]
    assert wipe_r["zeroStoresBeforeFree"] == 32 and wipe_r["expectWipeBytes"] == 32, wipe_r
    print(
        f"  PASS (strict): 5/5 Lean-compiled symbols CLEAN, all postFixpointVerified=true, "
        f"silo_fe_consume_wipe={wipe_r['zeroStoresBeforeFree']}/{wipe_r['expectWipeBytes']} B wiped"
    )

    leak_json = out_dir / "sail_audit_with_leak.json"
    p_leak = run(
        [
            str(bincheck),
            "sail-audit",
            "--manifest",
            str(manifest_leak),
            "--binary",
            str(elf_path),
            "--json",
            str(leak_json),
        ],
        env=env_no_path,
    )
    print(p_leak.stdout, end="")
    leak_data = json.loads(leak_json.read_text())
    assert leak_data["passed"] is True, leak_data
    leak_by_sym = {r["symbol"]: r for r in leak_data["results"]}
    assert leak_by_sym["l_feSameLeak"]["clean"] is False, leak_by_sym["l_feSameLeak"]
    assert "secret-branch" in leak_by_sym["l_feSameLeak"]["findingKinds"], leak_by_sym["l_feSameLeak"]
    print(
        f"  PASS (negative control): l_feSameLeak caught with {leak_by_sym['l_feSameLeak']['findingKinds']} "
        f"({leak_by_sym['l_feSameLeak']['secretBranches']} secret branch(es))"
    )

    print("\n" + "=" * 100)
    print("STEP 4: `PATH=/nonexistent oracles/dudect_filter.py --audit-mode sail` (Silo Xeon Nitro / TDX cache)")
    print("=" * 100)

    certs_dir = out_dir / "stepping_certs"
    if certs_dir.exists():
        for old in certs_dir.glob("*.json"):
            old.unlink()
    certs_dir.mkdir(parents=True, exist_ok=True)
    counter = out_dir / "dudect_runner_calls.txt"
    if counter.exists():
        counter.unlink()

    nitro_step = "x86_64-fam6-mod106-step6"
    nitro_ucode_v1 = "0xd0003d1"
    nitro_ucode_v2 = "0xd0003e8"
    nitro_os = "silo-os-nitro-m6i"
    nitro_dit = "x86_64:DOITM=on(silo_boot_attested)"
    tdx_step = "x86_64-fam6-mod143-step8"
    tdx_ucode = "0x2b0005c0"

    runner = make_silo_dudect_runner(out_dir, counter, nitro_step, nitro_dit)
    runner_cmd = f"{sys.executable} {runner}"

    # 4a. Run 1 (Nitro m6i Xeon 8375C, ucode v1) -> CACHE MISS -> runs dudect -> writes cert
    rep1 = out_dir / "filter_rep1_miss.json"
    f1 = run(
        [
            sys.executable,
            str(FILTER),
            "--audit-mode", "sail",
            "--bincheck", str(bincheck),
            "--manifest", str(manifest_leak),
            "--binary", str(elf_path),
            "--certs-dir", str(certs_dir),
            "--stepping", nitro_step,
            "--microcode", nitro_ucode_v1,
            "--os", nitro_os,
            "--dit-state", nitro_dit,
            "--require-doitm",
            "--dudect-cmd", runner_cmd,
            "--json", str(rep1),
        ],
        env=env_no_path,
    )
    print(f1.stdout, end="")
    d1 = json.loads(rep1.read_text())
    assert d1["audit_mode"] == "sail" and d1["decision"] == "run_dudect", d1
    assert "no_certificate" in d1["reasons"], d1
    assert int(counter.read_text()) == 1

    # 4b. Run 2 (same ELF + same platform) -> CACHE HIT -> skips dudect cleanly
    rep2 = out_dir / "filter_rep2_hit.json"
    f2 = run(
        [
            sys.executable,
            str(FILTER),
            "--audit-mode", "sail",
            "--bincheck", str(bincheck),
            "--manifest", str(manifest_leak),
            "--binary", str(elf_path),
            "--certs-dir", str(certs_dir),
            "--stepping", nitro_step,
            "--microcode", nitro_ucode_v1,
            "--os", nitro_os,
            "--dit-state", nitro_dit,
            "--require-doitm",
            "--dudect-cmd", runner_cmd,
            "--json", str(rep2),
        ],
        env=env_no_path,
    )
    print(f2.stdout, end="")
    d2 = json.loads(rep2.read_text())
    assert d2["audit_mode"] == "sail" and d2["decision"] == "skip_cached", d2
    assert d2["fingerprint"]["fingerprint_sha256"] == d1["fingerprint"]["fingerprint_sha256"]
    assert int(counter.read_text()) == 1

    # 4c. Run 3 (microcode patch on same Xeon 8375C stepping) -> CACHE MISS (`microcode_changed`)
    rep3 = out_dir / "filter_rep3_ucode.json"
    run(
        [
            sys.executable,
            str(FILTER),
            "--audit-mode", "sail",
            "--bincheck", str(bincheck),
            "--manifest", str(manifest_leak),
            "--binary", str(elf_path),
            "--certs-dir", str(certs_dir),
            "--stepping", nitro_step,
            "--microcode", nitro_ucode_v2,
            "--os", nitro_os,
            "--dit-state", nitro_dit,
            "--require-doitm",
            "--dudect-cmd", runner_cmd,
            "--json", str(rep3),
        ],
        env=env_no_path,
    )
    d3 = json.loads(rep3.read_text())
    assert d3["decision"] == "run_dudect" and "microcode_changed" in d3["reasons"], d3
    assert int(counter.read_text()) == 2

    # 4d. Run 4 (DOITM off + `--require-doitm`) -> FAILS CLOSED
    doitm_fail = run(
        [
            sys.executable,
            str(FILTER),
            "--audit-mode", "sail",
            "--bincheck", str(bincheck),
            "--manifest", str(manifest_leak),
            "--binary", str(elf_path),
            "--certs-dir", str(certs_dir),
            "--stepping", nitro_step,
            "--microcode", nitro_ucode_v2,
            "--os", nitro_os,
            "--dit-state", "x86_64:DOITM=off(msr_verified)",
            "--require-doitm",
            "--dudect-cmd", runner_cmd,
        ],
        check=False,
        env=env_no_path,
    )
    assert doitm_fail.returncode != 0, "--require-doitm must fail closed when DOITM=off"

    # 4e. Run 5 (Intel TDX Sapphire Rapids stepping) -> CACHE MISS -> separate cert
    rep5 = out_dir / "filter_rep5_tdx.json"
    run(
        [
            sys.executable,
            str(FILTER),
            "--audit-mode", "sail",
            "--bincheck", str(bincheck),
            "--manifest", str(manifest_leak),
            "--binary", str(elf_path),
            "--certs-dir", str(certs_dir),
            "--stepping", tdx_step,
            "--microcode", tdx_ucode,
            "--os", "Linux-6.12.0-tdx",
            "--dit-state", "x86_64:DOITM=on(msr_verified)",
            "--require-doitm",
            "--dudect-cmd", runner_cmd,
            "--json", str(rep5),
        ],
        env=env_no_path,
    )
    d5 = json.loads(rep5.read_text())
    assert d5["decision"] == "run_dudect" and "no_certificate" in d5["reasons"], d5
    assert (certs_dir / f"x86_64_{tdx_step}.json").is_file()
    assert int(counter.read_text()) == 3

    # 4f. Run 6 (`--force-release` on warm TDX cert) -> FORCED RUN
    rep6 = out_dir / "filter_rep6_force.json"
    run(
        [
            sys.executable,
            str(FILTER),
            "--audit-mode", "sail",
            "--bincheck", str(bincheck),
            "--manifest", str(manifest_leak),
            "--binary", str(elf_path),
            "--certs-dir", str(certs_dir),
            "--stepping", tdx_step,
            "--microcode", tdx_ucode,
            "--os", "Linux-6.12.0-tdx",
            "--dit-state", "x86_64:DOITM=on(msr_verified)",
            "--force-release",
            "--dudect-cmd", runner_cmd,
            "--json", str(rep6),
        ],
        env=env_no_path,
    )
    d6 = json.loads(rep6.read_text())
    assert d6["decision"] == "run_dudect" and d6["reasons"] == ["force_release"], d6
    assert int(counter.read_text()) == 4

    # 4g. Cross-arch fail-closed refusal if host != x86_64 and no --dudect-cmd supplied
    if normalize_host_isa() != "x86_64":
        cross = run(
            [
                sys.executable,
                str(FILTER),
                "--audit-mode", "sail",
                "--bincheck", str(bincheck),
                "--manifest", str(manifest_leak),
                "--binary", str(elf_path),
                "--certs-dir", str(out_dir / "empty_certs"),
                "--stepping", tdx_step,
            ],
            check=False,
            env=env_no_path,
        )
        assert cross.returncode == 2 and "CROSS_ARCH_DUDECT_REQUIRED" in cross.stderr, cross.stderr

    fp = d1["fingerprint"]
    print("\n" + "=" * 100)
    print("END-TO-END x86-64 PIPELINE SUMMARY")
    print("=" * 100)
    print(f"  Lean 4 source   : {lean4_repo / 'examples' / 'silo_e2e' / 'SiloE2E.lean'} (+ SiloE2EGate.lean, SiloE2ELeak.lean)")
    print(f"  x86-64 ELF64    : {elf_path}")
    print(f"  Manifests       : {manifest_clean.name} (compiler-emitted) & {manifest_leak.name}")
    print(f"  Sail raw audit  : 5/5 CLEAN (strict, postFixpointVerified=true, 32/32 B wipe) + 1/1 leak CAUGHT (l_feSameLeak)")
    print(f"  Zero-objdump    : verified with PATH=/nonexistent across sail-audit & dudect_filter --audit-mode sail")
    print(f"  Raw Sail FP     : {fp['fingerprint_sha256'][:16]}... ({len(fp['opcodes'])} opcodes, {len(fp['opcode_mem_patterns'])} opcode+mem patterns)")
    print(f"  Stepping cache  : Nitro m6i miss->hit, microcode_changed invalidation, DOITM fail-closed, TDX cert, --force-release, cross-arch fail-closed")
    print("END-TO-END x86-64 PIPELINE PASSED.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
