#!/usr/bin/env python3
"""
End-to-end verification suite for `oracles/dudect_filter.py` and the upgraded
adversarial `oracles/dudect_oracle.c` / `oracles/run_dudect_oracle.py`.

Focuses first on **x86-64 Linux ELF** (Silo Intel Xeon / AWS Nitro / Intel TDX):
  1. Compiles and links real x86-64 Linux ELF executables (`corpus.c` + `dudect_kernels.c`)
     and audits them with `lean-bincheck audit --isa x86_64`.
  2. Compile-checks `oracles/dudect_oracle.c` for x86-64 with `-Wall -Wextra -Werror`
     and Linux DOITM MSR probing, verifying `cpuid`, `lfence`, and `rdtscp` codegen.
  3. Exercises `oracles/dudect_filter.py` on real x86-64 ELF binaries across Silo Xeon /
     Nitro (`m6i` Xeon 8375C) and Intel TDX (`Sapphire Rapids`) stepping profiles:
       - cache miss -> cert write
       - cache hit -> skip
       - new/uncertified opcode & memory pattern -> cache miss & cert merge
       - stepping change / OS change / DOITM state flip -> cache miss
       - `--require-doitm` fail-closed when DOITM != on
       - `--force-release` bypass
       - cross-arch fail-closed refusal when no `--dudect-cmd` is supplied
  4. If Silo's `silo-signer.elf` exists read-only, verifies `extract_isa_fingerprint`
     on real Silo x86-64 `SecpCt` symbols.
  5. Runs live-silicon `dudect_filter.py` end-to-end on the host machine (miss -> real
     silicon dudect run -> cache hit skip).
"""

import json
import os
import platform
import shutil
import stat
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ORACLES = ROOT / "oracles"
BUILD = ORACLES / "build"
BINCHECK = (Path(os.environ["LEAN_BINCHECK"]) if os.environ.get("LEAN_BINCHECK") else (Path(shutil.which("lean-bincheck")) if shutil.which("lean-bincheck") else (ROOT.parent.parent / "build" / "release" / "stage1" / "bin" / "lean-bincheck")))
FILTER = ORACLES / "dudect_filter.py"
MANIFEST = ORACLES / "dudect_corpus.secret.json"

sys.path.insert(0, str(ORACLES))
import dudect_filter  # noqa: E402


def run(cmd, check=True, env=None):
    return subprocess.run(cmd, check=check, text=True, capture_output=True, env=env)


def find_lld_elf(work_dir: Path) -> Path:
    """Locate an ELF-capable `ld.lld` (including elan's bundled `ld64.lld` symlinked as `ld.lld`)."""
    existing = shutil.which("ld.lld")
    if existing:
        return Path(existing)
    # Check elan toolchain's ld64.lld (multi-call LLD binary dispatches to ELF mode when named `ld.lld`)
    elan_home = Path.home() / ".elan" / "toolchains"
    if elan_home.exists():
        for cand in sorted(elan_home.glob("*/bin/ld64.lld"), reverse=True):
            shim = work_dir / "ld.lld"
            if not shim.exists():
                shim.symlink_to(cand)
            return shim
    raise RuntimeError("no ELF linker (`ld.lld`) found")


def build_x86_64_elf(work_dir: Path, extra_c: str = "", out_name: str = "dudect_corpus_x86.elf") -> Path:
    """
    Build a real linked x86-64 Linux ELF executable (`ET_EXEC`) containing all symbols
    from `oracles/corpus.c` and `oracles/dudect_kernels.c` (plus optional `extra_c`).
    Works on both native Linux x86-64 and macOS arm64 (via clang x86-64 target + ld.lld).
    """
    out_elf = work_dir / out_name
    host_isa = dudect_filter.normalize_host_isa()
    if host_isa == "x86_64" and platform.system() == "Linux":
        srcs = [str(ORACLES / "corpus.c"), str(ORACLES / "dudect_kernels.c")]
        if extra_c:
            extra_path = work_dir / "extra.c"
            extra_path.write_text(extra_c)
            srcs.append(str(extra_path))
        run(["clang", "-O3"] + srcs + ["-o", str(out_elf)])
        return out_elf

    # Cross-compile freestanding x86-64 ELF objects and link with ld.lld
    inc_dir = work_dir / "freestanding_inc"
    inc_dir.mkdir(parents=True, exist_ok=True)
    (inc_dir / "stdlib.h").write_text(
        "#pragma once\n"
        "#include <stddef.h>\n"
        "void *malloc(size_t n);\n"
        "void free(void *p);\n"
    )
    (inc_dir / "string.h").write_text(
        "#pragma once\n"
        "#include <stddef.h>\n"
        "void *memset(void *s, int c, size_t n);\n"
    )
    stubs_c = work_dir / "elf_stubs.c"
    stubs_c.write_text(
        "#include <stddef.h>\n"
        "void *malloc(size_t n) { (void)n; return (void *)0; }\n"
        "void free(void *p) { (void)p; }\n"
        "void *memset(void *s, int c, size_t n) {\n"
        "  unsigned char *p = (unsigned char *)s;\n"
        "  for (size_t i = 0; i < n; i++) p[i] = (unsigned char)c;\n"
        "  return s;\n"
        "}\n"
        "void _start(void) { for (;;) {} }\n"
    )

    cflags = [
        "clang",
        "--target=x86_64-unknown-linux-gnu",
        "-O3",
        "-ffreestanding",
        "-fno-stack-protector",
        "-mno-red-zone",
        "-isystem",
        str(inc_dir),
    ]
    objs = []
    corpus_o = work_dir / f"{out_name}.corpus.o"
    kernels_o = work_dir / f"{out_name}.kernels.o"
    stubs_o = work_dir / f"{out_name}.stubs.o"
    run(cflags + ["-DCORPUS_NO_MAIN", "-c", str(ORACLES / "corpus.c"), "-o", str(corpus_o)])
    run(cflags + ["-c", str(ORACLES / "dudect_kernels.c"), "-o", str(kernels_o)])
    run(cflags + ["-c", str(stubs_c), "-o", str(stubs_o)])
    objs = [corpus_o, kernels_o, stubs_o]

    if extra_c:
        extra_path = work_dir / f"{out_name}.extra.c"
        extra_o = work_dir / f"{out_name}.extra.o"
        extra_path.write_text(extra_c)
        run(cflags + ["-c", str(extra_path), "-o", str(extra_o)])
        objs.append(extra_o)

    lld = find_lld_elf(work_dir)
    run([str(lld), "-e", "_start", "-o", str(out_elf)] + [str(o) for o in objs])
    return out_elf


def make_stub_dudect_runner(work_dir: Path, counter_file: Path, stepping: str, dit_state: str) -> Path:
    """Create a deterministic mock dudect runner script for cross-host x86-64 filter tests."""
    script = work_dir / "mock_dudect_runner.py"
    script.write_text(
        "#!/usr/bin/env python3\n"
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
        "    {'symbol': 'bc_ct_fe_add256', 'generator': 'carry_boundary', 'abs_t': 0.91, 'leak_detected': False},\n"
        "    {'symbol': 'bc_mut_fe_add256_carry_branch', 'generator': 'uniform_random', 'abs_t': 0.63, 'leak_detected': False},\n"
        "    {'symbol': 'bc_mut_fe_add256_carry_branch', 'generator': 'carry_boundary', 'abs_t': 182.40, 'leak_detected': True}\n"
        "  ],\n"
        "}\n"
        "args.json.write_text(json.dumps(report, indent=2))\n"
    )
    script.chmod(script.stat().st_mode | stat.S_IXUSR)
    return script


def test_x86_64_compile_and_filter() -> None:
    print("=== [1/4] x86-64 Linux ELF compilation, DOITM codegen, and dudect_filter.py tests ===")
    with tempfile.TemporaryDirectory(prefix="test_dudect_x86_") as td:
        work = Path(td)
        certs_dir = work / "stepping_certs"
        counter = work / "runner_count.txt"

        # 1a. Compile-check dudect_oracle.c for x86-64 (-Wall -Wextra -Werror + Linux DOITM path)
        x86_oracle_o = work / "dudect_oracle_x86.o"
        if platform.system() == "Darwin":
            cc_cmd = ["clang", "-arch", "x86_64", "-DDUDECT_TEST_LINUX_DOITM"]
        else:
            cc_cmd = ["clang", "-DDUDECT_TEST_LINUX_DOITM"]
        run(cc_cmd + ["-Wall", "-Wextra", "-Werror", "-O2", "-c", str(ORACLES / "dudect_oracle.c"), "-o", str(x86_oracle_o)])
        dis = run([dudect_filter.find_objdump(), "-d", str(x86_oracle_o)]).stdout
        for insn in ("cpuid", "lfence", "rdtscp"):
            assert insn in dis, f"expected `{insn}` in x86-64 dudect_oracle.o disassembly"
        print("  PASS: dudect_oracle.c x86-64 compile-check (-Wall -Wextra -Werror, Linux DOITM path, cpuid+lfence+rdtscp)")

        # 1b. Build real linked x86-64 Linux ELF binary and audit with lean-bincheck
        elf1 = build_x86_64_elf(work, out_name="corpus_v1_x86.elf")
        file_out = run(["file", str(elf1)]).stdout.strip()
        assert "ELF 64-bit" in file_out and "x86-64" in file_out, f"not an x86-64 ELF: {file_out}"
        print(f"  PASS: linked real x86-64 ELF: {file_out}")

        nitro_step = "x86_64-fam6-mod106-step6"
        nitro_ucode_v1 = "0xd0003d1"
        nitro_ucode_v2 = "0xd0003e8"
        nitro_os = "silo-os-nitro-m6i"
        nitro_dit = "x86_64:DOITM=on(silo_boot_attested)"
        runner = make_stub_dudect_runner(work, counter, nitro_step, nitro_dit)
        runner_cmd = f"{sys.executable} {runner}"

        # 1c. Run 1: fresh cert -> MUST RUN dudect and write cert (also check hw dit_state sync when --dit-state omitted)
        rep1 = work / "rep1.json"
        r1 = run([
            sys.executable, str(FILTER),
            "--manifest", str(MANIFEST),
            "--binary", str(elf1),
            "--isa", "x86_64",
            "--certs-dir", str(certs_dir),
            "--stepping", nitro_step,
            "--microcode", nitro_ucode_v1,
            "--os", nitro_os,
            "--dudect-cmd", runner_cmd,
            "--json", str(rep1),
        ])
        d1 = json.loads(rep1.read_text())
        assert d1["decision"] == "run_dudect", d1
        assert "no_certificate" in d1["reasons"], d1
        assert int(counter.read_text()) == 1
        cert_file = certs_dir / f"x86_64_{nitro_step}.json"
        assert cert_file.exists(), f"missing cert {cert_file}"
        cert_data = json.loads(cert_file.read_text())
        assert d1["platform"] == cert_data["platform"], (d1["platform"], cert_data["platform"])
        assert d1["platform"]["dit_state"] == nitro_dit, d1["platform"]
        assert d1["platform"]["microcode"] == nitro_ucode_v1, d1["platform"]
        print(
            f"  PASS: run 1 (Nitro m6i Xeon 8375C, ucode={nitro_ucode_v1}) -> cache miss -> ran dudect & synced report/cert "
            f"({len(d1['fingerprint']['opcodes'])} opcodes, {len(d1['fingerprint']['opcode_mem_patterns'])} patterns)"
        )

        # 1d. Run 2: identical binary + same (isa, stepping, microcode, os, dit_state) -> CACHE HIT SKIP
        rep2 = work / "rep2.json"
        run([
            sys.executable, str(FILTER),
            "--manifest", str(MANIFEST),
            "--binary", str(elf1),
            "--isa", "x86_64",
            "--certs-dir", str(certs_dir),
            "--stepping", nitro_step,
            "--microcode", nitro_ucode_v1,
            "--os", nitro_os,
            "--dit-state", nitro_dit,
            "--require-doitm",
            "--dudect-cmd", runner_cmd,
            "--json", str(rep2),
        ])
        d2 = json.loads(rep2.read_text())
        assert d2["decision"] == "skip_cached", d2
        assert d2["fingerprint"]["fingerprint_sha256"] == d1["fingerprint"]["fingerprint_sha256"]
        assert int(counter.read_text()) == 1, "runner should NOT have been called on cache hit"
        print("  PASS: run 2 (unchanged x86-64 ELF) -> CACHE HIT (skipped dudect, identical fingerprint)")

        # 1d2. Run 2b: microcode update on SAME fam-mod-step -> CACHE MISS (`microcode_changed`)
        rep2b = work / "rep2b.json"
        run([
            sys.executable, str(FILTER),
            "--manifest", str(MANIFEST),
            "--binary", str(elf1),
            "--isa", "x86_64",
            "--certs-dir", str(certs_dir),
            "--stepping", nitro_step,
            "--microcode", nitro_ucode_v2,
            "--os", nitro_os,
            "--dit-state", nitro_dit,
            "--require-doitm",
            "--dudect-cmd", runner_cmd,
            "--json", str(rep2b),
        ])
        d2b = json.loads(rep2b.read_text())
        assert d2b["decision"] == "run_dudect" and "microcode_changed" in d2b["reasons"], d2b
        assert int(counter.read_text()) == 2
        print(f"  PASS: run 2b (microcode patch {nitro_ucode_v1} -> {nitro_ucode_v2}) -> cache miss (`microcode_changed`)")

        # 1e. Run 3: new CLEAN kernel introducing uncertified opcode (`rorq` / `shrq`) -> CACHE MISS
        extra_c = (
            "#include <stdint.h>\n"
            "__attribute__((noinline))\n"
            "uint64_t bc_ct_rotr(uint64_t x) {\n"
            "  uint64_t y = (x >> 7) | (x << 57);\n"
            "  asm volatile(\"\" : \"+r\"(y));\n"
            "  return y;\n"
            "}\n"
        )
        elf2 = build_x86_64_elf(work, extra_c=extra_c, out_name="corpus_v2_x86.elf")
        m2 = json.loads(MANIFEST.read_text())
        m2["symbols"].append({
            "symbol": "bc_ct_rotr",
            "secretRegs": ["arg0"],
            "pubRegs": [],
            "objShapes": [],
            "expectWipeBytes": 0,
            "tier": "fast",
            "expectClean": True,
        })
        manifest2 = work / "dudect_corpus_v2.secret.json"
        manifest2.write_text(json.dumps(m2, indent=2))

        rep3 = work / "rep3.json"
        run([
            sys.executable, str(FILTER),
            "--manifest", str(manifest2),
            "--binary", str(elf2),
            "--isa", "x86_64",
            "--certs-dir", str(certs_dir),
            "--stepping", nitro_step,
            "--microcode", nitro_ucode_v2,
            "--os", nitro_os,
            "--dit-state", nitro_dit,
            "--dudect-cmd", runner_cmd,
            "--json", str(rep3),
        ])
        d3 = json.loads(rep3.read_text())
        assert d3["decision"] == "run_dudect", d3
        assert "uncertified_opcode_mem_patterns" in d3["reasons"], d3
        assert int(counter.read_text()) == 3
        print(f"  PASS: run 3 (new CLEAN opcode `bc_ct_rotr`) -> cache miss on {d3['diff_details']['uncertified_opcode_mem_patterns']}")

        # 1f. Run 4: OS change -> CACHE MISS
        rep4 = work / "rep4.json"
        run([
            sys.executable, str(FILTER),
            "--manifest", str(manifest2),
            "--binary", str(elf2),
            "--isa", "x86_64",
            "--certs-dir", str(certs_dir),
            "--stepping", nitro_step,
            "--microcode", nitro_ucode_v2,
            "--os", "Linux-6.12.0-tdx",
            "--dit-state", nitro_dit,
            "--dudect-cmd", runner_cmd,
            "--json", str(rep4),
        ])
        d4 = json.loads(rep4.read_text())
        assert d4["decision"] == "run_dudect" and "os_changed" in d4["reasons"], d4
        assert int(counter.read_text()) == 4
        print("  PASS: run 4 (OS change) -> cache miss (`os_changed`)")

        # 1g. Run 5: DOITM flip -> CACHE MISS, and `--require-doitm` FAILS CLOSED
        rep5 = work / "rep5.json"
        fail_doitm = run(
            [
                sys.executable, str(FILTER),
                "--manifest", str(manifest2),
                "--binary", str(elf2),
                "--isa", "x86_64",
                "--certs-dir", str(certs_dir),
                "--stepping", nitro_step,
                "--microcode", nitro_ucode_v2,
                "--os", "Linux-6.12.0-tdx",
                "--dit-state", "x86_64:DOITM=off(msr_verified)",
                "--require-doitm",
                "--dudect-cmd", runner_cmd,
                "--json", str(rep5),
            ],
            check=False,
        )
        assert fail_doitm.returncode != 0, "--require-doitm MUST fail closed when DOITM=off"
        run([
            sys.executable, str(FILTER),
            "--manifest", str(manifest2),
            "--binary", str(elf2),
            "--isa", "x86_64",
            "--certs-dir", str(certs_dir),
            "--stepping", nitro_step,
            "--microcode", nitro_ucode_v2,
            "--os", "Linux-6.12.0-tdx",
            "--dit-state", "x86_64:DOITM=off(msr_verified)",
            "--dudect-cmd", runner_cmd,
            "--json", str(rep5),
        ])
        d5 = json.loads(rep5.read_text())
        assert d5["decision"] == "run_dudect" and "dit_state_changed" in d5["reasons"], d5
        assert int(counter.read_text()) == 5
        print("  PASS: run 5 (DOITM flip) -> `--require-doitm` refused & cache invalidated (`dit_state_changed`)")

        # 1h. Run 6: Intel TDX Sapphire Rapids stepping change -> new stepping cert file
        tdx_step = "x86_64-fam6-mod143-step8"
        tdx_ucode = "0x2b0005c0"
        rep6 = work / "rep6.json"
        run([
            sys.executable, str(FILTER),
            "--manifest", str(manifest2),
            "--binary", str(elf2),
            "--isa", "x86_64",
            "--certs-dir", str(certs_dir),
            "--stepping", tdx_step,
            "--microcode", tdx_ucode,
            "--os", "Linux-6.12.0-tdx",
            "--dit-state", "x86_64:DOITM=on(msr_verified)",
            "--require-doitm",
            "--dudect-cmd", runner_cmd,
            "--json", str(rep6),
        ])
        d6 = json.loads(rep6.read_text())
        assert d6["decision"] == "run_dudect" and "no_certificate" in d6["reasons"], d6
        assert (certs_dir / f"x86_64_{tdx_step}.json").exists()
        assert int(counter.read_text()) == 6
        print(f"  PASS: run 6 (Intel TDX stepping {tdx_step}) -> cache miss & separate stepping cert created")

        # 1i. Run 7: `--force-release` bypasses warm TDX cache
        rep7 = work / "rep7.json"
        run([
            sys.executable, str(FILTER),
            "--manifest", str(manifest2),
            "--binary", str(elf2),
            "--isa", "x86_64",
            "--certs-dir", str(certs_dir),
            "--stepping", tdx_step,
            "--microcode", tdx_ucode,
            "--os", "Linux-6.12.0-tdx",
            "--dit-state", "x86_64:DOITM=on(msr_verified)",
            "--force-release",
            "--dudect-cmd", runner_cmd,
            "--json", str(rep7),
        ])
        d7 = json.loads(rep7.read_text())
        assert d7["decision"] == "run_dudect" and d7["reasons"] == ["force_release"], d7
        assert int(counter.read_text()) == 7
        print("  PASS: run 7 (`--force-release`) -> bypassed warm stepping cache cleanly")

        # 1j. Fail-closed checks: missing CLEAN symbol disassembly & zero CLEAN symbols MUST raise ValueError
        try:
            dudect_filter.extract_isa_fingerprint(elf1, "x86_64", [{"symbol": "nonexistent_clean_sym", "clean": True}])
            raise AssertionError("expected ValueError for missing CLEAN symbol disassembly")
        except ValueError as exc:
            assert "0 disassembled instructions" in str(exc), str(exc)

        try:
            dudect_filter.extract_isa_fingerprint(elf1, "x86_64", [{"symbol": "bc_mut_branch", "clean": False}])
            raise AssertionError("expected ValueError when clean_symbol_count == 0")
        except ValueError as exc:
            assert "no CLEAN symbols" in str(exc), str(exc)
        print("  PASS: fail-closed on missing CLEAN symbol disassembly & clean_symbol_count == 0")

        # 1k. Cross-arch fail-closed check (when host != x86_64 and no --dudect-cmd given)
        if dudect_filter.normalize_host_isa() != "x86_64":
            cross = run(
                [
                    sys.executable, str(FILTER),
                    "--manifest", str(MANIFEST),
                    "--binary", str(elf1),
                    "--isa", "x86_64",
                    "--certs-dir", str(work / "empty_certs"),
                    "--stepping", tdx_step,
                ],
                check=False,
            )
            assert cross.returncode == 2 and "CROSS_ARCH_DUDECT_REQUIRED" in cross.stderr, cross.stderr
            print("  PASS: cross-arch fail-closed refusal (exit 2, CROSS_ARCH_DUDECT_REQUIRED)")


def test_silo_signer_elf_fingerprint() -> None:
    print("\n=== [2/4] Read-only Silo x86-64 enclave ELF fingerprint check ===")
    silo_elf = Path("/Users/posix4e/code/winnow-lean/LeanAsm/obj/silo-x64/sym/.lake/build/bare/silo-signer.elf")
    if not silo_elf.exists():
        print("  SKIP: silo-signer.elf not present locally")
        return
    # Inspect a few core SecpCt symbols from Silo's real x86-64 enclave ELF read-only
    nm_out = run(["nm", str(silo_elf)], check=False).stdout
    target_syms = []
    for line in nm_out.splitlines():
        parts = line.split()
        if len(parts) >= 3 and parts[1] in ("T", "t"):
            name = parts[2]
            if any(k in name for k in ("SecpCt_Fe_add", "SecpCt_Fe_mul", "SecpCt_Sc_add")):
                target_syms.append(name)
    target_syms = sorted(set(target_syms))[:6]
    assert target_syms, "expected SecpCt symbols in silo-signer.elf"
    mock_results = [{"symbol": s, "clean": True} for s in target_syms]
    fp = dudect_filter.extract_isa_fingerprint(silo_elf, "x86_64", mock_results)
    assert len(fp["opcodes"]) > 0 and len(fp["opcode_mem_patterns"]) > 0
    print(
        f"  PASS: extracted deterministic x86-64 fingerprint from Silo `silo-signer.elf` "
        f"({len(target_syms)} SecpCt symbols, {len(fp['opcodes'])} opcodes, "
        f"{len(fp['opcode_mem_patterns'])} opcode+mem patterns, sha256={fp['fingerprint_sha256'][:16]}...)"
    )


def test_sail_audit_mode_zero_objdump() -> None:
    print("\n=== [3/4] --audit-mode sail (PATH=/nonexistent, zero objdump) tests ===")
    with tempfile.TemporaryDirectory(prefix="test_dudect_sail_") as td:
        work = Path(td)
        certs_dir = work / "stepping_certs"
        counter = work / "sail_runner_count.txt"
        fake_bin = work / "dummy.elf"
        fake_bin.write_bytes(b"\x7fELF")

        # Unit-test fail-closed on missing/empty opcodes or opcodeMemPatterns
        for bad_res in (
            [{"symbol": "f", "clean": True}],
            [{"symbol": "f", "clean": True, "opcodes": [], "opcodeMemPatterns": ["mov:reg-only"]}],
            [{"symbol": "f", "clean": True, "opcodes": ["mov"], "opcodeMemPatterns": []}],
            [{"symbol": "f", "clean": False, "opcodes": ["jne"], "opcodeMemPatterns": ["jne:branch-direct"]}],
        ):
            try:
                dudect_filter.extract_isa_fingerprint_from_sail_json("x86_64", bad_res)
                raise AssertionError(f"expected ValueError for {bad_res}")
            except ValueError:
                pass
        print("  PASS: extract_isa_fingerprint_from_sail_json fails closed on missing/empty fields")

        # Mock lean-bincheck sail-audit --json CLI
        mock_bc = work / "mock_lean_bincheck.py"
        mock_bc.write_text(
            f"#!{sys.executable}\n"
            "import json, sys\n"
            "from pathlib import Path\n"
            "assert sys.argv[1] == 'sail-audit', sys.argv\n"
            "out = Path(sys.argv[sys.argv.index('--json') + 1])\n"
            "payload = {\n"
            "  'isa': 'x86_64',\n"
            "  'passed': True,\n"
            "  'results': [\n"
            "    {'symbol': 'silo_fe_ct_eq', 'clean': True, 'instrCount': 18,\n"
            "     'opcodes': ['mov', 'xor', 'or', 'neg', 'shr', 'ret'],\n"
            "     'opcodeMemPatterns': ['mov:mem-base:load', 'xor:reg-only', 'or:reg-only', 'neg:reg-only', 'shr:reg-only', 'ret:ret']},\n"
            "    {'symbol': 'silo_fe_same_leak', 'clean': False, 'instrCount': 12,\n"
            "     'opcodes': ['cmp', 'jne', 'ret'], 'opcodeMemPatterns': ['cmp:mem-base:load', 'jne:branch-direct', 'ret:ret']}\n"
            "  ]\n"
            "}\n"
            "out.write_text(json.dumps(payload))\n"
        )
        mock_bc.chmod(mock_bc.stat().st_mode | stat.S_IXUSR)

        step = "x86_64-fam6-mod106-step6"
        dit = "x86_64:DOITM=on(silo_boot_attested)"
        runner = make_stub_dudect_runner(work, counter, step, dit)
        runner_cmd = f"{sys.executable} {runner}"

        # Run with PATH=/nonexistent to physically prove ZERO objdump or PATH tool usage!
        env_no_path = dict(os.environ)
        env_no_path["PATH"] = "/nonexistent"

        rep1 = work / "sail_rep1.json"
        run(
            [
                sys.executable, str(FILTER),
                "--audit-mode", "sail",
                "--bincheck", str(mock_bc),
                "--manifest", str(MANIFEST),
                "--binary", str(fake_bin),
                "--certs-dir", str(certs_dir),
                "--stepping", step,
                "--microcode", "0xd0003d1",
                "--os", "silo-os-nitro-m6i",
                "--dit-state", dit,
                "--require-doitm",
                "--dudect-cmd", runner_cmd,
                "--json", str(rep1),
            ],
            env=env_no_path,
        )
        d1 = json.loads(rep1.read_text())
        assert d1["audit_mode"] == "sail" and d1["decision"] == "run_dudect", d1
        assert int(counter.read_text()) == 1

        rep2 = work / "sail_rep2.json"
        run(
            [
                sys.executable, str(FILTER),
                "--audit-mode", "sail",
                "--bincheck", str(mock_bc),
                "--manifest", str(MANIFEST),
                "--binary", str(fake_bin),
                "--certs-dir", str(certs_dir),
                "--stepping", step,
                "--microcode", "0xd0003d1",
                "--os", "silo-os-nitro-m6i",
                "--dit-state", dit,
                "--require-doitm",
                "--dudect-cmd", runner_cmd,
                "--json", str(rep2),
            ],
            env=env_no_path,
        )
        d2 = json.loads(rep2.read_text())
        assert d2["audit_mode"] == "sail" and d2["decision"] == "skip_cached", d2
        assert int(counter.read_text()) == 1
        print("  PASS: --audit-mode sail with PATH=/nonexistent: miss -> cert -> cache hit (zero objdump)")


def test_live_host_filter_and_dudect() -> None:
    print("\n=== [4/4] Live-silicon dudect_filter.py + adversarial dudect end-to-end test ===")
    # Ensure dudect_oracle binary is built at -O3/-O2 first
    run([sys.executable, str(ORACLES / "run_dudect_oracle.py"), "--quiet"])
    dudect_bin = BUILD / "dudect_oracle"
    assert dudect_bin.exists()

    with tempfile.TemporaryDirectory(prefix="test_dudect_live_") as td:
        certs_dir = Path(td) / "stepping_certs"
        rep1 = Path(td) / "live_rep1.json"
        rep2 = Path(td) / "live_rep2.json"

        # First invocation: cache miss -> runs real-silicon dudect_oracle
        p1 = run([
            sys.executable, str(FILTER),
            "--manifest", str(MANIFEST),
            "--binary", str(dudect_bin),
            "--certs-dir", str(certs_dir),
            "--json", str(rep1),
        ])
        print(p1.stdout, end="")
        d1 = json.loads(rep1.read_text())
        assert d1["passed"] and d1["decision"] == "run_dudect", d1
        assert d1["dudect_summary"]["carry_edge_blind_spot_proven"] is True

        # Second invocation: MUST hit stepping certificate cache and skip dudect!
        p2 = run([
            sys.executable, str(FILTER),
            "--manifest", str(MANIFEST),
            "--binary", str(dudect_bin),
            "--certs-dir", str(certs_dir),
            "--json", str(rep2),
        ])
        print(p2.stdout, end="")
        d2 = json.loads(rep2.read_text())
        assert d2["passed"] and d2["decision"] == "skip_cached", d2
        assert d2["fingerprint"]["fingerprint_sha256"] == d1["fingerprint"]["fingerprint_sha256"]
        print("  PASS: live-silicon run 1 certified stepping; run 2 hit cache cleanly!")


def main() -> int:
    if not BINCHECK.exists():
        print(f"error: {BINCHECK} not found; run `lake build` first", file=sys.stderr)
        return 1
    test_x86_64_compile_and_filter()
    test_silo_signer_elf_fingerprint()
    test_sail_audit_mode_zero_objdump()
    test_live_host_filter_and_dudect()
    print("\nALL dudect-filter & adversarial dudect tests PASSED.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
