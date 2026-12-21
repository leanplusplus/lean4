#!/usr/bin/env python3
"""
Oracle 1 — Stack & Heap Sentinel Canary Meta-Oracle for `lean-bincheck`.

Compiles `corpus.c` at `-O3` and links it into `sentinel_probe`, audits THAT EXACT
binary with `lean-bincheck`, runs the runtime sentinel canary probe, and FAILS NON-ZERO
if `lean-bincheck = CLEAN` ever disagrees with surviving secret sentinel bytes!
"""

import json
import os
import shutil
import platform
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ORACLES = ROOT / "oracles"
BUILD = ORACLES / "build"
BINCHECK = (Path(os.environ["LEAN_BINCHECK"]) if os.environ.get("LEAN_BINCHECK") else (Path(shutil.which("lean-bincheck")) if shutil.which("lean-bincheck") else (ROOT.parent.parent / "build" / "release" / "stage1" / "bin" / "lean-bincheck")))
MANIFEST = ORACLES / "corpus.secret.json"


def run(cmd, check=True):
    return subprocess.run(cmd, check=check, text=True, capture_output=True)


def main() -> int:
    if not BINCHECK.exists():
        print(f"error: {BINCHECK} not found; run `lake build` first", file=sys.stderr)
        return 1

    BUILD.mkdir(parents=True, exist_ok=True)
    corpus_obj = BUILD / "corpus_sentinel.o"
    probe_bin = BUILD / "sentinel_probe"
    audit_json = BUILD / "sentinel_audit.json"

    # 1. Compile corpus.c at -O3 (real ISO C free() DSE enabled!)
    run(["clang", "-O3", "-DCORPUS_NO_MAIN", "-c", str(ORACLES / "corpus.c"), "-o", str(corpus_obj)])

    # 2. Link sentinel_probe with platform-appropriate free() observer hook
    link_cmd = ["clang", "-O2", str(ORACLES / "sentinel_probe.c"), str(corpus_obj), "-o", str(probe_bin)]
    if platform.system() == "Linux":
        link_cmd.insert(2, "-DUSE_WRAP_FREE")
        link_cmd.insert(3, "-Wl,--wrap=free")
    run(link_cmd)

    # 3. Audit the exact linked probe binary with lean-bincheck
    audit_proc = run(
        [str(BINCHECK), "audit", "--manifest", str(MANIFEST), "--binary", str(probe_bin), "--json", str(audit_json)],
        check=False,
    )
    if audit_proc.returncode != 0:
        print(audit_proc.stdout)
        print(audit_proc.stderr, file=sys.stderr)
        print("FAIL: lean-bincheck audit failed on sentinel_probe binary", file=sys.stderr)
        return 1

    audit_data = json.loads(audit_json.read_text())
    audit_by_sym = {r["symbol"]: r for r in audit_data["results"]}

    # 4. Run runtime sentinel canary probe
    probe_proc = run([str(probe_bin)])
    probe_data = json.loads(probe_proc.stdout)

    print(f"Oracle 1: Stack & Heap Sentinel Probe | isa={audit_data['isa']} | sentinel={probe_data['sentinel']}")
    print("-" * 102)
    print(f"{'SYMBOL':22} {'PROBE':7} {'BINCHECK':10} {'SURVIVING':12} {'STATUS':26} NOTES")
    print("-" * 102)

    failures = []
    for entry in probe_data["results"]:
        sym = entry["symbol"]
        probe_kind = entry["probe"]
        words = entry["surviving_words"]
        nbytes = entry["surviving_bytes"]
        residue = entry["residue_detected"]

        if sym not in audit_by_sym:
            failures.append(f"{sym}: missing from lean-bincheck audit report")
            continue

        bc = audit_by_sym[sym]
        bc_clean = bc["clean"]
        bc_label = "CLEAN" if bc_clean else "FAIL"

        # CRITICAL META-ORACLE INVARIANT:
        # lean-bincheck = CLEAN AND runtime sentinel residue detected => SOUNDNESS BUG!
        if bc_clean and residue:
            status = "SOUNDNESS VIOLATION!"
            note = f"lean-bincheck claimed CLEAN but {nbytes} B sentinel survived on {probe_kind}!"
            failures.append(f"{sym}: {note}")
        elif sym in ("bc_mut_dse_wipe", "bc_mut_spill") and not residue:
            status = "ORACLE SANITY FAIL"
            note = f"expected surviving sentinel bytes on {probe_kind} for mutation `{sym}`"
            failures.append(f"{sym}: {note}")
        elif bc_clean and not residue:
            status = "AGREE (CLEAN)"
            note = f"0 B sentinel survived; verified wipe/clean stack"
        else:
            status = "AGREE (CAUGHT)"
            kinds = ",".join(bc["findingKinds"])
            note = f"{nbytes} B survived on {probe_kind}; lean-bincheck caught [{kinds}]"

        print(f"{sym:22} {probe_kind:7} {bc_label:10} {f'{words} w ({nbytes} B)':12} {status:26} {note}")

    print("-" * 102)
    if failures:
        print(f"Oracle 1 FAILED ({len(failures)} disagreement(s)):", file=sys.stderr)
        for f in failures:
            print(f"  - {f}", file=sys.stderr)
        return 1

    print("Oracle 1 PASSED: zero false-clean residue disagreements between lean-bincheck and live sentinel probes.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
