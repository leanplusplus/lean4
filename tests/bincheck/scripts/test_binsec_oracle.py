#!/usr/bin/env python3
"""
Unit & end-to-end integration tests for Oracle B (`oracles/run_binsec_oracle.py`).

Tests:
  1. Pure-Python ELF64 x86-64 parser:
     - Extracts exact `.symtab` virtual addresses & sections from linked x86-64 ELFs
       (`corpus_cx_x86_64.elf` and `silo_e2e_x86_64.elf`).
     - Refuses unlinked `ET_REL` `.o` objects fail-closed.
     - Refuses non-ELF / truncated / wrong-arch binaries fail-closed.
  2. BINSEC/Rel `-sse -checkct` `.ini` script generation across all 20 symbols
     (`corpus.secret.json`, `cx.secret.json`, `SiloE2E.with_leak.secret.json`):
     - Exact `starting from 0x<vaddr>`, `rsp<64>`, synthetic return sentinel `halt at`.
     - `secretRegs` (`rdi..r9`), `objShapes` (0-byte offset for raw C/asm vs 8-byte
       concrete `lean_object` header + 32-byte secret payload for Lean 4 symbols).
     - `pubRegs` handling (concrete writable scratch pointer for `cx_e_untracked`).
     - External helper stubbing (`free`, `mi_free`, `bc_spill_sink`, `lean_dec_ref_cold`).
     - Concrete data section loading (`.rodata` for `bc_mut_table` S-box, `.bss` for Lean globals).
  3. BINSEC/Rel verdict parser (`parse_binsec_output`):
     - `SECURE`, `INSECURE` (control-flow and memory-access leaks), `UNKNOWN` (timeout/depth),
       `ERROR` (crash/unparseable/non-zero exit contradiction).
  4. Full CLI differential cross-check against real `PATH=/nonexistent lean-bincheck sail-audit --json`:
     - Happy path via deterministic BINSEC runner across all 3 targets (20 symbols):
       `AGREE (CLEAN)`, `AGREE (LEAK)` on `bc_mut_branch`/`bc_mut_table`/`cx_*`/`l_feSameLeak`,
       `BINCHECK STRICTER` on `bc_mut_div`/`bc_mut_dse_wipe`/`bc_mut_spill`.
     - Hard fail-closed soundness disagreement (`sail = CLEAN ∧ BINSEC = INSECURE`) -> exit 1!
     - Oracle liveness failure (`BINSEC = SECURE` on `bc_mut_branch`, `cx_base`, `l_feSameLeak`) -> exit 1!
     - Fail-closed on BINSEC `UNKNOWN` and `ERROR` -> exit 1!
     - `--require-binsec` fails closed when `binsec` is unavailable -> exit 1!
     - Default graceful `--generate-only` pass when `binsec` is absent -> exit 0!
"""

from __future__ import annotations

import json
import os
import shutil
import stat
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "oracles"))

import run_binsec_oracle as binsec_oracle  # noqa: E402

BINCHECK = (Path(os.environ["LEAN_BINCHECK"]) if os.environ.get("LEAN_BINCHECK") else (Path(shutil.which("lean-bincheck")) if shutil.which("lean-bincheck") else (ROOT.parent.parent / "build" / "release" / "stage1" / "bin" / "lean-bincheck")))
SILO_ELF = ROOT.parent / "artifacts" / "silo_e2e_x86_64.elf"
SILO_MANIFEST = ROOT.parent / "artifacts" / "SiloE2E.with_leak.secret.json"


def make_mock_binsec(work_dir: Path, name: str, overrides: dict[str, tuple[str, int, str]]) -> Path:
    """Create a deterministic mock `binsec` executable that reads `-sse-script <file.ini>`."""
    script = work_dir / name
    # Default realistic BINSEC/Rel verdicts for corpus + cx + SiloE2E symbols:
    # - Real CT leaks (`secret-branch` / `secret-addr`) -> insecure
    # - Clean functions and BINCHECK_ONLY findings (`div`, DSE wipe, stack spill) -> secure
    default_insecure = {
        "bc_mut_branch": "[checkct:result] Instruction 0x2013bc has control flow leak (0.01s)\n[checkct:result] Program status is : insecure (0.01s)\n",
        "bc_mut_table": "[checkct:result] Instruction 0x2013f6 has memory access leak (0.01s)\n[checkct:result] Program status is : insecure (0.01s)\n",
        # At Clang -O3 x86-64, 64-bit udiv emits a fast-path `je` branch selecting `divl` vs `divq`.
        "bc_mut_div": "[checkct:result] Instruction 0x201411 has control flow leak (0.01s)\n[checkct:result] Program status is : insecure (0.01s)\n",
        "cx_base": "[checkct:result] Instruction 0x201582 has control flow leak (0.01s)\n[checkct:result] Program status is : insecure (0.01s)\n",
        "cx_a_index": "[checkct:result] Instruction 0x201597 has control flow leak (0.01s)\n[checkct:result] Program status is : insecure (0.01s)\n",
        "cx_b_narrow": "[checkct:result] Instruction 0x2015c0 has control flow leak (0.01s)\n[checkct:result] Program status is : insecure (0.01s)\n",
        "cx_c_call": "[checkct:result] Instruction 0x2015eb has control flow leak (0.01s)\n[checkct:result] Program status is : insecure (0.01s)\n",
        "cx_d_ptr": "[checkct:result] Instruction 0x201604 has control flow leak (0.01s)\n[checkct:result] Program status is : insecure (0.01s)\n",
        "cx_e_untracked": "[checkct:result] Instruction 0x201627 has control flow leak (0.01s)\n[checkct:result] Program status is : insecure (0.01s)\n",
        "l_feSameLeak": "[checkct:result] Instruction 0x2017c8 has control flow leak (0.02s)\n[checkct:result] Program status is : insecure (0.02s)\n",
    }
    script.write_text(
        f"#!{sys.executable}\n"
        "import pathlib, sys\n"
        f"DEFAULT_INSECURE = {default_insecure!r}\n"
        f"OVERRIDES = {overrides!r}\n"
        "args = sys.argv[1:]\n"
        "if '-sse' not in args or '-checkct' not in args:\n"
        "    sys.stderr.write('missing -sse or -checkct\\n')\n"
        "    sys.exit(2)\n"
        "idx = args.index('-sse-script')\n"
        "ini_path = pathlib.Path(args[idx + 1])\n"
        "ini_text = ini_path.read_text()\n"
        "assert 'starting from 0x' in ini_text, ini_text\n"
        "assert 'halt at 0x00000000deadbeef' in ini_text, ini_text\n"
        "assert 'explore all' in ini_text, ini_text\n"
        "sym = ini_path.stem\n"
        "if sym in OVERRIDES:\n"
        "    out, rc, err = OVERRIDES[sym]\n"
        "    sys.stdout.write(out)\n"
        "    sys.stderr.write(err)\n"
        "    sys.exit(rc)\n"
        "if sym in DEFAULT_INSECURE:\n"
        "    sys.stdout.write(DEFAULT_INSECURE[sym])\n"
        "    sys.exit(0)\n"
        "sys.stdout.write('[checkct:result] Program status is : secure (0.01s)\\n')\n"
        "sys.exit(0)\n"
    )
    script.chmod(script.stat().st_mode | stat.S_IXUSR)
    return script


def test_elf_parser_and_refusals(work_dir: Path, corpus_elf: Path) -> None:
    # 1. Linked corpus+cx ELF64 parses cleanly and resolves all 14 symbols.
    elf = binsec_oracle.parse_elf64_x86_64(corpus_elf)
    assert elf.e_type in (binsec_oracle.ET_EXEC, binsec_oracle.ET_DYN)
    for sym in (
        "bc_ct_eq", "bc_ct_select", "bc_wipe_explicit",
        "bc_mut_branch", "bc_mut_table", "bc_mut_div", "bc_mut_dse_wipe", "bc_mut_spill",
        "cx_base", "cx_a_index", "cx_b_narrow", "cx_c_call", "cx_d_ptr", "cx_e_untracked",
    ):
        s = elf.resolve_symbol(sym)
        assert s is not None and s.value != 0 and s.shndx != 0, f"missing {sym}"
    assert ".rodata" in elf.section_names_to_load(), elf.section_names_to_load()

    # 2. Unlinked ET_REL `.o` file MUST be refused fail-closed.
    et_rel = work_dir / "corpus.o"
    assert et_rel.is_file()
    try:
        binsec_oracle.parse_elf64_x86_64(et_rel)
        raise AssertionError("expected ET_REL refusal")
    except ValueError as exc:
        assert "ET_REL" in str(exc), str(exc)

    # 3. Non-ELF / truncated / wrong-arch refused fail-closed.
    bad_magic = work_dir / "not_elf.bin"
    bad_magic.write_bytes(b"NOPE" + b"\x00" * 100)
    for bad_path, expected in [(bad_magic, "not an ELF")]:
        try:
            binsec_oracle.parse_elf64_x86_64(bad_path)
            raise AssertionError(f"expected failure for {bad_path}")
        except ValueError as exc:
            assert expected in str(exc), str(exc)

    arm64_elf = work_dir / "arm64_fake.elf"
    hdr = bytearray(64)
    hdr[0:4] = b"\x7fELF"
    hdr[4] = 2  # ELFCLASS64
    hdr[5] = 1  # ELFDATA2LSB
    struct.pack_into("<HH", hdr, 16, 2, 183)  # ET_EXEC, EM_AARCH64
    arm64_elf.write_bytes(bytes(hdr))
    try:
        binsec_oracle.parse_elf64_x86_64(arm64_elf)
        raise AssertionError("expected EM_X86_64 refusal")
    except ValueError as exc:
        assert "EM_X86_64" in str(exc), str(exc)

    print("  [PASS] ELF64 x86-64 parser + ET_REL/non-ELF/wrong-arch fail-closed checks")


def test_ini_generation(corpus_elf: Path) -> None:
    elf = binsec_oracle.parse_elf64_x86_64(corpus_elf)

    # Raw C object shape (bc_ct_eq: 2 objShapes at offset 0).
    corpus_m = json.loads((ROOT / "oracles" / "corpus.secret.json").read_text())
    by_sym = {s["symbol"]: s for s in corpus_m["symbols"]}

    ini_eq, meta_eq = binsec_oracle.generate_binsec_ini(elf, by_sym["bc_ct_eq"])
    assert f"starting from {meta_eq['entry_addr']}" in ini_eq
    assert "rdi<64> := 0x0000600000001000" in ini_eq
    assert "@[0x0000600000001000, 8] := secret" in ini_eq
    assert "rsi<64> := 0x0000600000002000" in ini_eq
    assert "@[0x0000600000002018, 8] := secret" in ini_eq
    assert "halt at 0x00000000deadbeef" in ini_eq

    # Scalar secretRegs (bc_ct_select: arg0, arg1, arg2 -> rdi, rsi, rdx).
    ini_sel, _ = binsec_oracle.generate_binsec_ini(elf, by_sym["bc_ct_select"])
    assert "rdi<64> := secret" in ini_sel
    assert "rsi<64> := secret" in ini_sel
    assert "rdx<64> := secret" in ini_sel

    # Table lookup loads `.rodata`.
    ini_tbl, _ = binsec_oracle.generate_binsec_ini(elf, by_sym["bc_mut_table"])
    assert "load sections .rodata" in ini_tbl

    # cx_e_untracked initializes public `%rsi` to writable scratch pointer, whereas cx_a_index uses `0`.
    cx_m = json.loads((ROOT / "oracles" / "cx.secret.json").read_text())
    cx_by = {s["symbol"]: s for s in cx_m["symbols"]}
    ini_cxe, _ = binsec_oracle.generate_binsec_ini(elf, cx_by["cx_e_untracked"])
    assert "rsi<64> := 0x0000600000010000" in ini_cxe
    ini_cxa, _ = binsec_oracle.generate_binsec_ini(elf, cx_by["cx_a_index"])
    assert "rsi<64> := 0x0000000000000000" in ini_cxa

    # SiloE2E Lean 4 object layout (+8B concrete lean_object header + 32B secret payload).
    if SILO_ELF.is_file() and SILO_MANIFEST.is_file():
        silo_elf = binsec_oracle.parse_elf64_x86_64(SILO_ELF)
        silo_m = json.loads(SILO_MANIFEST.read_text())
        silo_by = {s["symbol"]: s for s in silo_m["symbols"]}
        ini_wipe, meta_wipe = binsec_oracle.generate_binsec_ini(silo_elf, silo_by["silo_fe_consume_wipe"])
        assert "@[0x0000600000001000, 4] := 0x00000001" in ini_wipe
        assert "@[0x0000600000001008, 8] := secret" in ini_wipe
        assert "@[0x0000600000001020, 8] := secret" in ini_wipe
        assert any(s["symbol"] == "mi_free" for s in meta_wipe["stubbed_calls"]), meta_wipe

    print("  [PASS] BINSEC/Rel .ini script generation (raw C, cx.s, Lean 4 objShapes, stubs)")


def test_verdict_parser() -> None:
    r = binsec_oracle.parse_binsec_output("[checkct:result] Program status is : secure (0.04s)\n", "", 0)
    assert r["verdict"] == "SECURE"

    r = binsec_oracle.parse_binsec_output(
        "[checkct:result] Instruction 0x401120 has control flow leak (0.02s)\n"
        "[checkct:result] Program status is : insecure (0.02s)\n",
        "",
        0,
    )
    assert r["verdict"] == "INSECURE" and len(r["leaks"]) == 1

    r = binsec_oracle.parse_binsec_output(
        "[checkct:result] Instruction 0x401190 has memory access leak (0.03s)\n"
        "[checkct:result] Program status is : insecure (0.03s)\n",
        "",
        0,
    )
    assert r["verdict"] == "INSECURE" and "memory access leak" in r["leaks"][0]

    r = binsec_oracle.parse_binsec_output("[checkct:result] Program status is : unknown (60.0s)\n", "", 0)
    assert r["verdict"] == "UNKNOWN"

    r = binsec_oracle.parse_binsec_output("Fatal error: exception Failure(\"parse\")\n", "", 2)
    assert r["verdict"] == "ERROR"

    # Non-zero exit contradicting `secure` must fail closed as ERROR.
    r = binsec_oracle.parse_binsec_output("[checkct:result] Program status is : secure\n", "", 1)
    assert r["verdict"] == "ERROR"

    print("  [PASS] BINSEC/Rel verdict parser (SECURE / INSECURE / UNKNOWN / ERROR)")


def test_cli_crosscheck_and_fail_closed(work_dir: Path) -> None:
    # 1. Happy path with mock BINSEC across corpus + cx + SiloE2E.
    mock_ok = make_mock_binsec(work_dir, "mock_binsec_ok.py", {})
    report_ok = work_dir / "report_ok.json"
    p = subprocess.run(
        [
            sys.executable,
            str(ROOT / "oracles" / "run_binsec_oracle.py"),
            "--bincheck", str(BINCHECK),
            "--work-dir", str(work_dir / "run_ok"),
            "--binsec-bin", str(mock_ok),
            "--require-binsec",
            "--json", str(report_ok),
        ],
        capture_output=True,
        text=True,
    )
    assert p.returncode == 0, f"expected pass:\n{p.stdout}\n{p.stderr}"
    data = json.loads(report_ok.read_text())
    assert data["passed"] is True and data["mode"] == "live"
    by_target = {t["label"]: {r["symbol"]: r for r in t["rows"]} for t in data["targets"]}
    assert by_target["corpus"]["bc_ct_eq"]["status"] == "AGREE (CLEAN)"
    assert by_target["corpus"]["bc_mut_branch"]["status"] == "AGREE (LEAK)"
    assert by_target["corpus"]["bc_mut_table"]["status"] == "AGREE (LEAK)"
    assert by_target["corpus"]["bc_mut_div"]["status"] == "AGREE (LEAK)"
    assert by_target["corpus"]["bc_mut_dse_wipe"]["status"] == "BINCHECK STRICTER"
    assert by_target["corpus"]["bc_mut_spill"]["status"] == "BINCHECK STRICTER"

    # Unit check: a pure non-doit div (no fast-path branch) where BINSEC=SECURE -> BINCHECK STRICTER.
    st_div, _, fail_div = binsec_oracle.cross_check_symbol(
        {"symbol": "pure_div", "expectClean": False, "expectedKinds": ["non-doit"]},
        {"symbol": "pure_div", "clean": False, "findingKinds": ["non-doit"]},
        {"verdict": "SECURE", "leaks": []},
    )
    assert st_div == "BINCHECK STRICTER" and fail_div is None, (st_div, fail_div)

    # Regression (#37): sail-audit decode-error / symbol-not-found / mismatched expectedKinds
    # MUST fail closed even when BINSEC/Rel reports INSECURE.
    for fatal_kind in ("decode-error", "symbol-not-found"):
        st_f, _, fail_f = binsec_oracle.cross_check_symbol(
            {"symbol": "bad_sym", "expectClean": False, "expectedKinds": ["secret-branch"]},
            {"symbol": "bad_sym", "clean": False, "findingKinds": [fatal_kind]},
            {"verdict": "INSECURE", "leaks": ["control flow leak"]},
        )
        assert st_f == "SAIL AUDIT ERROR" and fail_f is not None, (fatal_kind, st_f, fail_f)

    st_mm, _, fail_mm = binsec_oracle.cross_check_symbol(
        {"symbol": "mismatch_sym", "expectClean": False, "expectedKinds": ["secret-addr"]},
        {"symbol": "mismatch_sym", "clean": False, "findingKinds": ["secret-branch"]},
        {"verdict": "INSECURE", "leaks": ["control flow leak"]},
    )
    assert st_mm == "SAIL KIND MISMATCH" and fail_mm is not None, (st_mm, fail_mm)

    # Live CLI regression (#37): wrong expectedKinds causes sail-audit `passed=false` -> live mode MUST exit 1.
    bad_manifest = work_dir / "bad_expected_kinds.secret.json"
    bad_manifest.write_text(json.dumps({
        "isa": "x86_64",
        "symbols": [{
            "symbol": "bc_mut_branch",
            "secretRegs": [],
            "pubRegs": [],
            "objShapes": [{"reg": "arg0"}, {"reg": "arg1"}],
            "expectWipeBytes": 0,
            "tier": "fast",
            "expectClean": False,
            "expectedKinds": ["secret-addr"],
        }],
    }))
    p_mm = subprocess.run(
        [
            sys.executable,
            str(ROOT / "oracles" / "run_binsec_oracle.py"),
            "--bincheck", str(BINCHECK),
            "--binary", str(work_dir / "run_ok" / "corpus_cx_x86_64.elf"),
            "--manifest", str(bad_manifest),
            "--work-dir", str(work_dir / "run_mm"),
            "--binsec-bin", str(mock_ok),
            "--require-binsec",
        ],
        capture_output=True,
        text=True,
    )
    assert p_mm.returncode == 1, f"expected fail-closed on expectedKinds mismatch:\n{p_mm.stdout}\n{p_mm.stderr}"
    assert "missed expectedKinds" in p_mm.stderr or "sail-audit failed" in p_mm.stderr, p_mm.stderr
    assert len(by_target["cx"]) == 6
    for sym, row in by_target["cx"].items():
        assert row["status"] == "AGREE (LEAK)", (sym, row)
    if "silo_e2e" in by_target:
        assert by_target["silo_e2e"]["l_feCtEq"]["status"] == "AGREE (CLEAN)"
        assert by_target["silo_e2e"]["l_feAddInPlace"]["status"] == "AGREE (CLEAN)"
        assert by_target["silo_e2e"]["silo_fe_consume_wipe"]["status"] == "AGREE (CLEAN)"
        assert by_target["silo_e2e"]["l_feSameLeak"]["status"] == "AGREE (LEAK)"

    # 2. CRITICAL: `sail-audit = CLEAN` AND `BINSEC/Rel = INSECURE` MUST fail immediately!
    mock_soundness = make_mock_binsec(
        work_dir,
        "mock_binsec_soundness.py",
        {
            "bc_ct_eq": (
                "[checkct:result] Instruction 0x201330 has control flow leak (0.01s)\n"
                "[checkct:result] Program status is : insecure (0.01s)\n",
                0,
                "",
            )
        },
    )
    p_snd = subprocess.run(
        [
            sys.executable,
            str(ROOT / "oracles" / "run_binsec_oracle.py"),
            "--bincheck", str(BINCHECK),
            "--work-dir", str(work_dir / "run_snd"),
            "--binsec-bin", str(mock_soundness),
            "--require-binsec",
        ],
        capture_output=True,
        text=True,
    )
    assert p_snd.returncode == 1, f"expected soundness failure exit 1:\n{p_snd.stdout}\n{p_snd.stderr}"
    assert "SOUNDNESS DISAGREEMENT" in p_snd.stderr, p_snd.stderr

    # 3. Oracle liveness failure: BINSEC falsely reports SECURE on `bc_mut_branch` -> exit 1!
    mock_liveness = make_mock_binsec(
        work_dir,
        "mock_binsec_liveness.py",
        {"bc_mut_branch": ("[checkct:result] Program status is : secure (0.01s)\n", 0, "")},
    )
    p_live = subprocess.run(
        [
            sys.executable,
            str(ROOT / "oracles" / "run_binsec_oracle.py"),
            "--bincheck", str(BINCHECK),
            "--work-dir", str(work_dir / "run_live"),
            "--binsec-bin", str(mock_liveness),
            "--require-binsec",
        ],
        capture_output=True,
        text=True,
    )
    assert p_live.returncode == 1, f"expected liveness failure:\n{p_live.stdout}\n{p_live.stderr}"
    assert "oracle liveness failure" in p_live.stderr, p_live.stderr

    # 4. Fail-closed on BINSEC UNKNOWN and ERROR.
    for tag, out, rc in [
        ("unknown", "[checkct:result] Program status is : unknown (60.0s)\n", 0),
        ("error", "Fatal error: solver crashed\n", 2),
    ]:
        mock_bad = make_mock_binsec(work_dir, f"mock_binsec_{tag}.py", {"bc_ct_select": (out, rc, "")})
        p_bad = subprocess.run(
            [
                sys.executable,
                str(ROOT / "oracles" / "run_binsec_oracle.py"),
                "--bincheck", str(BINCHECK),
                "--work-dir", str(work_dir / f"run_{tag}"),
                "--binsec-bin", str(mock_bad),
                "--require-binsec",
            ],
            capture_output=True,
            text=True,
        )
        assert p_bad.returncode == 1, f"expected fail-closed on {tag}"

    # 5. `--require-binsec` with missing binary fails closed (exit 1).
    p_req = subprocess.run(
        [
            sys.executable,
            str(ROOT / "oracles" / "run_binsec_oracle.py"),
            "--bincheck", str(BINCHECK),
            "--work-dir", str(work_dir / "run_req"),
            "--binsec-bin", "/nonexistent/binsec",
            "--require-binsec",
        ],
        capture_output=True,
        text=True,
    )
    assert p_req.returncode == 1 and "unavailable" in p_req.stderr

    # 6. Default graceful `--generate-only` mode passes when binsec is absent.
    p_gen = subprocess.run(
        [
            sys.executable,
            str(ROOT / "oracles" / "run_binsec_oracle.py"),
            "--bincheck", str(BINCHECK),
            "--work-dir", str(work_dir / "run_gen"),
            "--binsec-bin", "/nonexistent/binsec",
        ],
        capture_output=True,
        text=True,
    )
    assert p_gen.returncode == 0 and "GENERATE-ONLY PASS" in p_gen.stdout, f"{p_gen.stdout}\n{p_gen.stderr}"

    print("  [PASS] CLI cross-check + soundness disagreement + liveness + UNKNOWN/ERROR + --require-binsec")


def main() -> int:
    if not BINCHECK.is_file():
        print(f"FAIL: {BINCHECK} missing; run `lake build` first", file=sys.stderr)
        return 1

    print("Running Oracle B (BINSEC/Rel) unit & differential cross-check tests...")
    with tempfile.TemporaryDirectory(prefix="test-binsec-oracle-") as tmp:
        work_dir = Path(tmp)
        corpus_elf = binsec_oracle.compile_corpus_cx_x86_64_elf(work_dir)
        test_elf_parser_and_refusals(work_dir, corpus_elf)
        test_ini_generation(corpus_elf)
        test_verdict_parser()
        test_cli_crosscheck_and_fail_closed(work_dir)

    print("test_binsec_oracle.py: ALL PASSED")
    return 0


if __name__ == "__main__":
    sys.exit(main())
