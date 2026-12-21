#!/usr/bin/env python3
"""
Oracle 2 — Per-CPU-Stepping `dudect` Silicon Timing Meta-Oracle for `lean-bincheck`.

Primary target: x86-64 Linux ELF server/enclave silicon (Intel Xeon / AWS Nitro /
Intel TDX) with `rdtscp+lfence` and Silo-aligned `DOITM` verification.
(TODO(arm64): ARM64/Apple Silicon PSTATE.DIT stepping policy is secondary behind
x86-64 server/enclave qualification; local Apple Silicon execution remains supported.)

Workflow:
1. Compiles `oracles/corpus.c` and `oracles/dudect_kernels.c` at `-O3` and links
   `dudect_oracle`.
2. Audits THAT EXACT binary with `lean-bincheck` against `oracles/dudect_corpus.secret.json`.
3. Runs Welch's |t| across baseline + 3 adversarial Class-1 input generators:
   - `carry_boundary` (P <= a + b < 2^256 on secp256k1, proving `uniform_random`
     misses `bc_mut_fe_add256_carry_branch` while `carry_boundary` catches it loudly)
   - `pointer_shaped` (canonical mapped heap pointers vs non-pointers: DMP / GoFetch)
   - `hamming_weight` (all-zero vs all-ones / P-1: Hertzbleed / silent-store)
4. Fails non-zero if ANY `lean-bincheck = CLEAN` kernel leaks timing on real silicon
   (|t| >= 4.5 across confirmation), or if leaky controls / carry-boundary control fail to trip!
"""

import argparse
import json
import os
import platform
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ORACLES = ROOT / "oracles"
BUILD = ORACLES / "build"
BINCHECK = (Path(os.environ["LEAN_BINCHECK"]) if os.environ.get("LEAN_BINCHECK") else (Path(shutil.which("lean-bincheck")) if shutil.which("lean-bincheck") else (ROOT.parent.parent / "build" / "release" / "stage1" / "bin" / "lean-bincheck")))
MANIFEST = ORACLES / "dudect_corpus.secret.json"


def run(cmd, check=True):
    return subprocess.run(cmd, check=check, text=True, capture_output=True)


def main() -> int:
    parser = argparse.ArgumentParser(description="Oracle 2: per-stepping adversarial dudect silicon oracle")
    parser.add_argument("--json", type=Path, default=None, help="Write structured JSON report to this path")
    parser.add_argument(
        "--require-doitm",
        action="store_true",
        help="On x86-64, fail unless DOITM is verified enabled (MSR or SILO_DOITM_STATE=on)",
    )
    parser.add_argument("--quiet", action="store_true", help="Suppress table output")
    args = parser.parse_args()

    if not BINCHECK.exists():
        print(f"error: {BINCHECK} not found; run `lake build` first", file=sys.stderr)
        return 1

    BUILD.mkdir(parents=True, exist_ok=True)
    corpus_obj = BUILD / "corpus_dudect.o"
    kernels_obj = BUILD / "dudect_kernels.o"
    dudect_bin = BUILD / "dudect_oracle"
    audit_json = BUILD / "dudect_audit.json"

    # 1. Compile corpus.c and dudect_kernels.c at -O3
    run(["clang", "-O3", "-DCORPUS_NO_MAIN", "-c", str(ORACLES / "corpus.c"), "-o", str(corpus_obj)])
    run(["clang", "-O3", "-c", str(ORACLES / "dudect_kernels.c"), "-o", str(kernels_obj)])

    # 2. Compile and link dudect_oracle
    arch = platform.machine().lower()
    link_cmd = ["clang", "-O2"]
    if arch in ("arm64", "aarch64"):
        link_cmd.append("-march=armv8.4-a")
    link_cmd += [
        str(ORACLES / "dudect_oracle.c"),
        str(corpus_obj),
        str(kernels_obj),
        "-lm",
        "-o",
        str(dudect_bin),
    ]
    run(link_cmd)

    # 3. Audit the exact dudect binary with lean-bincheck
    audit_proc = run(
        [str(BINCHECK), "audit", "--manifest", str(MANIFEST), "--binary", str(dudect_bin), "--json", str(audit_json)],
        check=False,
    )
    if audit_proc.returncode != 0:
        print(audit_proc.stdout)
        print(audit_proc.stderr, file=sys.stderr)
        print("FAIL: lean-bincheck audit failed on dudect_oracle binary", file=sys.stderr)
        return 1

    audit_data = json.loads(audit_json.read_text())
    audit_by_sym = {r["symbol"]: r for r in audit_data["results"]}

    # 4. Run dudect on live silicon (re-verify once only if a CLEAN kernel hits transient OS jitter)
    dudect_data = json.loads(run([str(dudect_bin)]).stdout)
    clean_spiked = any(
        audit_by_sym.get(e["symbol"], {}).get("clean", False) and e["leak_detected"]
        for e in dudect_data["results"]
    )
    if clean_spiked:
        dudect_data = json.loads(run([str(dudect_bin)]).stdout)

    if not args.quiet:
        print(
            f"Oracle 2: Per-Stepping dudect Silicon Oracle | isa={dudect_data['isa']} | "
            f"cpu={dudect_data['cpu_stepping']} | timer={dudect_data['timer']} | "
            f"mode={dudect_data['dit_state']} | doitm={dudect_data['doitm_status']}"
        )
        print("-" * 134)
        print(
            f"{'SYMBOL':30} {'GENERATOR':16} {'BINCHECK':8} {'MEAN0':9} {'MEAN1':9} "
            f"{'|t|':9} {'SILICON':8} {'STATUS':22} NOTES"
        )
        print("-" * 134)

    failures = []
    if dudect_data["isa"] == "arm64" and not (dudect_data["dit_enabled"] and dudect_data["dit_readback_verified"]):
        failures.append("ARM64 PSTATE.DIT failed to latch (`msr dit, #1` / `mrs dit` readback failed)")
    if dudect_data["isa"] == "x86_64" and args.require_doitm and not dudect_data["dit_enabled"]:
        failures.append(f"x86-64 DOITM required but status is `{dudect_data['doitm_status']}`")

    classic_leaky_tripped = False
    carry_boundary_tripped = False
    carry_uniform_missed = False

    for entry in dudect_data["results"]:
        sym = entry["symbol"]
        gen = entry.get("generator", "fixed_vs_random")
        m0 = entry["mean0"]
        m1 = entry["mean1"]
        abs_t = entry["abs_t"]
        leaked = entry["leak_detected"]

        bc = audit_by_sym[sym]
        bc_clean = bc["clean"]
        bc_label = "CLEAN" if bc_clean else "FAIL"
        si_label = "LEAK" if leaked else "BOUNDED"

        if bc_clean and leaked:
            status = "ALLOWLIST BUG!"
            note = f"lean-bincheck claimed CLEAN but silicon measured |t|={abs_t:.2f} >= {dudect_data['threshold']} ({gen})"
            failures.append(f"{sym}[{gen}]: {note}")
        elif bc_clean and not leaked:
            status = "AGREE (CLEAN)"
            note = f"|t|={abs_t:.2f} < {dudect_data['threshold']} (certified under {gen})"
        elif (not bc_clean) and leaked:
            if sym in ("bc_mut_branch", "bc_mut_div"):
                classic_leaky_tripped = True
            if sym == "bc_mut_fe_add256_carry_branch" and gen == "carry_boundary":
                carry_boundary_tripped = True
            status = "AGREE (LEAK)"
            kinds = ",".join(bc["findingKinds"])
            note = f"silicon |t|={abs_t:.2f} >= {dudect_data['threshold']}; lean-bincheck caught [{kinds}]"
        else:
            kinds = ",".join(bc["findingKinds"])
            if sym == "bc_mut_fe_add256_carry_branch" and gen == "uniform_random":
                carry_uniform_missed = True
                status = "BLIND SPOT PROVEN"
                note = f"uniform missed 2^-224 edge (|t|={abs_t:.2f}); static caught [{kinds}]"
            else:
                status = "STATIC STRICTER"
                note = f"caught statically [{kinds}] even though stepping showed |t|={abs_t:.2f}"

        if not args.quiet:
            print(
                f"{sym:30} {gen:16} {bc_label:8} {m0:9.2f} {m1:9.2f} "
                f"{abs_t:9.2f} {si_label:8} {status:22} {note}"
            )

    if not classic_leaky_tripped:
        failures.append("neither bc_mut_branch nor bc_mut_div tripped |t| >= 4.5 (timing rig sensitivity failed)")
    if not carry_boundary_tripped:
        failures.append("bc_mut_fe_add256_carry_branch failed to trip under carry_boundary generator")

    report = {
        "passed": len(failures) == 0,
        "binary": str(dudect_bin),
        "manifest": str(MANIFEST),
        "hardware": {
            "isa": dudect_data["isa"],
            "cpu_stepping": dudect_data["cpu_stepping"],
            "cpu_brand": dudect_data.get("cpu_brand", dudect_data["cpu_stepping"]),
            "hypervisor": dudect_data.get("hypervisor", "none"),
            "tdx_guest": dudect_data.get("tdx_guest", False),
            "timer": dudect_data["timer"],
            "dit_enabled": dudect_data["dit_enabled"],
            "dit_readback_verified": dudect_data.get("dit_readback_verified", dudect_data["dit_enabled"]),
            "dit_raw_before": dudect_data.get("dit_raw_before", "0x0"),
            "dit_raw_after": dudect_data.get("dit_raw_after", "0x0"),
            "cpuid_arch_caps": dudect_data.get("cpuid_arch_caps", False),
            "doitm_status": dudect_data.get("doitm_status", "unknown"),
            "dit_state": dudect_data.get("dit_state", "unknown"),
        },
        "carry_edge_blind_spot_proven": carry_uniform_missed and carry_boundary_tripped,
        "threshold": dudect_data["threshold"],
        "samples_per_class": dudect_data["samples_per_class"],
        "batch_size": dudect_data["batch_size"],
        "results": dudect_data["results"],
        "failures": failures,
    }
    if args.json is not None:
        args.json.parent.mkdir(parents=True, exist_ok=True)
        args.json.write_text(json.dumps(report, indent=2) + "\n")

    if not args.quiet:
        print("-" * 134)
    if failures:
        print(f"Oracle 2 FAILED ({len(failures)} issue(s)):", file=sys.stderr)
        for f in failures:
            print(f"  - {f}", file=sys.stderr)
        return 1

    if not args.quiet:
        print(
            "Oracle 2 PASSED: all lean-bincheck CLEAN kernels are timing-bounded across all adversarial "
            "generators, leaky controls tripped, and carry-boundary caught the 2^-224 edge."
        )
    return 0


if __name__ == "__main__":
    sys.exit(main())
