#!/usr/bin/env python3
"""End-to-end verification harness for `examples/silo_lake_e2e`.

Verifies all turnkey requirements:
1. Native `stage1/bin/lake build -v` succeeds (`0` `sorry`, `#print axioms` gate in `SiloLakeE2E.Gate`),
   emits `Kernels.c.secret.json`, merges `.lake/build/bin/silo_lake_e2e.secret.json`, and executes
   `.lake/build/bin/silo_lake_e2e` natively with exit code `0`.
   - On non-x86-64 hosts (e.g., macOS arm64), also verifies:
     (a) `-mno-implicit-float` is NOT passed to native arm64 C compilation (while `-DNDEBUG`,
         `-fno-vectorize`, `-fno-slp-vectorize` ARE passed),
     (b) default mode emits a visible warning that post-link `sail-audit` was skipped on non-x86-64
         and points to `LAKE_SECRET_AUDIT=strict`,
     (c) `LAKE_SECRET_AUDIT=strict` AND `secretAudit = "strict"` in `lakefile.toml` both fail closed,
         remove the unverified binary, and clear its cached `.hash` file.
2. Portable non-x86-64 trust-boundary check (runs on ALL hosts, including x86-64 Linux CI) using a
   deterministic `aarch64_stub_cc.py` `LEAN_CC` driver: verifies `-mno-implicit-float` omission on
   `aarch64`, default non-x86-64 skip warning, and `LAKE_SECRET_AUDIT=strict` + `secretAudit = "strict"`
   fail-closed artifact deletion + hash clearing.
3. In `Kernels.c` + `silo_lake_e2e.secret.json`:
   - `silo_fe_temp_stack_eq` allocates its temporary `@[secret] Fe` on the C stack (`0` `lean_alloc_ctor`,
     `0` `mi_free` / `lean_wipe_free_ctor`), emits `lean_memzero_explicit` before return, and records
     `expectStackWipeBytes == 32`.
   - `silo_fe_consume_wipe` zeroizes its owned `@* Fe` via `lean_wipe_free_ctor` before `mi_free` and
     records `expectWipeBytes == 32`.
4. Under `PATH=/nonexistent` and `LEAN_CC=x86_64_elf_cc.py`, `stage1/bin/lake build`:
   - automatically injects `-DNDEBUG -mno-implicit-float -fno-vectorize -fno-slp-vectorize` when
     compiling C for modules with non-empty `.c.secret.json` manifests,
   - merges `.lake/build/bin/silo_lake_e2e.secret.json`, and
   - runs built-in `stage1/bin/lean-bincheck sail-audit --strict` post-link (`0` external tools,
     `0` `objdump`), passing `CLEAN` on all 6 symbols (and also succeeds for `silo_lake_strict_cfg`).
5. Under `PATH=/nonexistent` and `LEAN_CC=x86_64_elf_cc.py`, `stage1/bin/lake build silo_lake_leak`
   merges `Spec.c.secret.json` + `Kernels.c.secret.json` into `silo_lake_leak.secret.json`, fails
   closed post-link with `secret-branch` on `silo_fe_same_leak`, and deletes `silo_lake_leak`.
"""

from __future__ import annotations

import argparse
import json
import os
import pathlib
import platform
import re
import struct
import subprocess
import sys
import tempfile
import textwrap

SCRIPT_DIR = pathlib.Path(__file__).resolve().parent
REPO_ROOT = SCRIPT_DIR.parent.parent
DEFAULT_STAGE1 = REPO_ROOT / "build" / "release" / "stage1"


def extract_c_fn_body(c_src: str, fn_name: str) -> str:
    pat = re.compile(rf"\b{re.escape(fn_name)}\s*\([^)]*\)\s*\{{", re.MULTILINE)
    m = pat.search(c_src)
    if not m:
        raise AssertionError(f"Function `{fn_name}` not found in generated C")
    start = m.end() - 1
    depth = 0
    for idx in range(start, len(c_src)):
        ch = c_src[idx]
        if ch == "{":
            depth += 1
        elif ch == "}":
            depth -= 1
            if depth == 0:
                return c_src[m.start() : idx + 1]
    raise AssertionError(f"Unclosed brace in `{fn_name}`")


def run_checked(cmd: list[str], *, cwd: pathlib.Path, env: dict[str, str]) -> subprocess.CompletedProcess[str]:
    print("+", " ".join(cmd), flush=True)
    res = subprocess.run(cmd, cwd=cwd, env=env, text=True, capture_output=True)
    if res.stdout:
        print(res.stdout, end="")
    if res.stderr:
        print(res.stderr, end="", file=sys.stderr)
    if res.returncode != 0:
        raise AssertionError(f"Command failed with exit code {res.returncode}: {' '.join(cmd)}")
    return res


def assert_elf64_x86_64(path: pathlib.Path) -> None:
    hdr = path.read_bytes()[:20]
    if len(hdr) < 20 or hdr[:6] != b"\x7fELF\x02\x01":
        raise AssertionError(f"{path} is not ELF64 LSB (header={hdr[:6]!r})")
    (e_machine,) = struct.unpack_from("<H", hdr, 18)
    if e_machine != 62:
        raise AssertionError(f"{path} e_machine={e_machine}, expected 62 (EM_X86_64)")


def write_aarch64_stub_cc(stub_dir: pathlib.Path) -> pathlib.Path:
    stub_cc = stub_dir / "aarch64_stub_cc.py"
    stub_cc.write_text(
        textwrap.dedent(
            """\
            #!/usr/bin/python3
            import json, os, pathlib, shlex, struct, sys

            def expand_args(argv):
                out = []
                for arg in argv:
                    if arg.startswith("@") and len(arg) > 1 and os.path.isfile(arg[1:]):
                        for line in pathlib.Path(arg[1:]).read_text(encoding="utf-8").splitlines():
                            s = line.strip()
                            if not s:
                                continue
                            if len(s) >= 2 and s[0] == '"' and s[-1] == '"':
                                out.append(s[1:-1].replace('\\\\"', '"').replace('\\\\\\\\', '\\\\'))
                            else:
                                out.extend(shlex.split(s))
                    else:
                        out.append(arg)
                return out

            args = expand_args(sys.argv[1:])
            mode = "compile" if "-c" in args else "link"
            log_path = os.environ.get("AARCH64_STUB_CC_LOG")
            if log_path:
                p = pathlib.Path(log_path)
                p.parent.mkdir(parents=True, exist_ok=True)
                with p.open("a", encoding="utf-8") as f:
                    f.write(json.dumps({"mode": mode, "args": args}) + "\\n")
            out_path = None
            for i, a in enumerate(args):
                if a == "-o" and i + 1 < len(args):
                    out_path = pathlib.Path(args[i + 1])
                    break
            if out_path is not None:
                out_path.parent.mkdir(parents=True, exist_ok=True)
                # Write a 64-byte ELF64 LSB EM_AARCH64 (183) stub binary/object (non-x86-64).
                hdr = bytearray(64)
                hdr[0:6] = b"\\x7fELF\\x02\\x01"
                struct.pack_into("<HH", hdr, 16, 1 if mode == "compile" else 2, 183)
                out_path.write_bytes(bytes(hdr))
                if mode == "link":
                    out_path.chmod(0o755)
            sys.exit(0)
            """
        ),
        encoding="utf-8",
    )
    stub_cc.chmod(0o755)
    return stub_cc


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--stage1", type=pathlib.Path, default=DEFAULT_STAGE1)
    ap.add_argument(
        "--skip-stack-alloc-check",
        action="store_true",
        help="Skip `.stackLocal` C assertions (only for pre-rebase smoke testing before Layer 2 rebase).",
    )
    args = ap.parse_args()

    stage1 = args.stage1.resolve()
    lake_bin = stage1 / "bin" / "lake"
    bincheck_bin = stage1 / "bin" / "lean-bincheck"
    elf_cc = SCRIPT_DIR / "x86_64_elf_cc.py"

    for p in (lake_bin, bincheck_bin, elf_cc):
        if not p.is_file():
            raise RuntimeError(f"Missing required executable: {p}")

    build_dir = SCRIPT_DIR / ".lake" / "build"
    kernels_c = build_dir / "ir" / "SiloLakeE2E" / "Kernels.c"
    kernels_manifest = build_dir / "ir" / "SiloLakeE2E" / "Kernels.c.secret.json"
    exe_bin = build_dir / "bin" / "silo_lake_e2e"
    exe_hash = pathlib.Path(str(exe_bin) + ".hash")
    exe_manifest = build_dir / "bin" / "silo_lake_e2e.secret.json"
    strict_cfg_bin = build_dir / "bin" / "silo_lake_strict_cfg"
    strict_cfg_hash = pathlib.Path(str(strict_cfg_bin) + ".hash")
    leak_bin = build_dir / "bin" / "silo_lake_leak"
    leak_manifest = build_dir / "bin" / "silo_lake_leak.secret.json"
    cc_log = build_dir / "x86_64_elf_cc.jsonl"

    host_env = os.environ.copy()
    host_env.pop("LEAN_CC", None)
    host_env.pop("LAKE_SECRET_AUDIT", None)

    print("=== [1/5] Native `lake build -v` + native binary execution ===", flush=True)
    run_checked([str(lake_bin), "clean"], cwd=SCRIPT_DIR, env=host_env)
    native_build = run_checked([str(lake_bin), "build", "-v"], cwd=SCRIPT_DIR, env=host_env)
    native_out = (native_build.stdout or "") + "\n" + (native_build.stderr or "")

    assert kernels_manifest.is_file(), f"Missing per-module manifest {kernels_manifest}"
    assert exe_manifest.is_file(), f"Missing merged executable manifest {exe_manifest}"
    run_checked([str(exe_bin)], cwd=SCRIPT_DIR, env=host_env)

    host_machine = platform.machine().lower()
    if host_machine not in ("x86_64", "amd64"):
        assert "not x86-64 ELF64" in native_out and "LAKE_SECRET_AUDIT=strict" in native_out, (
            f"Expected non-x86-64 skip warning in native build output, got:\n{native_out}"
        )
        kernel_cmd_lines = [
            ln for ln in native_out.splitlines() if "Kernels.c" in ln and ("-DNDEBUG" in ln or "leanc" in ln)
        ]
        assert kernel_cmd_lines, f"Expected verbose Kernels.c compile line in:\n{native_out}"
        assert "-mno-implicit-float" not in kernel_cmd_lines[0], (
            f"Expected `-mno-implicit-float` to be gated out on {host_machine}, got:\n{kernel_cmd_lines[0]}"
        )
        for req_flag in ("-DNDEBUG", "-fno-vectorize", "-fno-slp-vectorize"):
            assert req_flag in kernel_cmd_lines[0], (
                f"Expected `{req_flag}` in native {host_machine} compile line:\n{kernel_cmd_lines[0]}"
            )

    print("=== [2/5] Generated C & `.secret.json` contract check ===", flush=True)
    c_text = kernels_c.read_text(encoding="utf-8")
    manifest_doc = json.loads(exe_manifest.read_text(encoding="utf-8"))
    by_sym = {entry["symbol"]: entry for entry in manifest_doc["symbols"]}
    temp_sym = next((s for s in by_sym if "silo__fe__temp__stack__eq" in s or s == "silo_fe_temp_stack_eq"), None)
    ct_eq_sym = next((s for s in by_sym if s.endswith("_feCtEq") or s == "silo_fe_ct_eq"), None)
    add_sym = next((s for s in by_sym if s.endswith("_feAddInPlace") or s == "silo_fe_add_in_place"), None)
    assert "silo_fe_select_word" in by_sym, f"Missing silo_fe_select_word in {set(by_sym.keys())}"
    assert "silo_fe_consume_wipe" in by_sym, f"Missing silo_fe_consume_wipe in {set(by_sym.keys())}"
    assert temp_sym is not None, f"Missing silo_fe_temp_stack_eq in {set(by_sym.keys())}"
    assert ct_eq_sym is not None, f"Missing feCtEq in {set(by_sym.keys())}"
    assert add_sym is not None, f"Missing feAddInPlace in {set(by_sym.keys())}"

    consume_body = extract_c_fn_body(c_text, "silo_fe_consume_wipe")
    assert "lean_wipe_free_ctor" in consume_body, f"Expected lean_wipe_free_ctor in:\n{consume_body}"
    assert by_sym["silo_fe_consume_wipe"]["expectWipeBytes"] == 32

    if not args.skip_stack_alloc_check:
        temp_body = extract_c_fn_body(c_text, temp_sym)
        for forbidden in ("lean_alloc_ctor", "lean_alloc_small", "mi_free", "lean_wipe_free"):
            assert forbidden not in temp_body, (
                f"Expected 0 `{forbidden}` in stack-allocated `{temp_sym}`, got:\n{temp_body}"
            )
        assert "lean_memzero_explicit" in temp_body, (
            f"Expected explicit stack zeroization (`lean_memzero_explicit`) in:\n{temp_body}"
        )
        assert by_sym[temp_sym].get("expectStackWipeBytes", 0) == 32, (
            f"Expected expectStackWipeBytes == 32, got {by_sym[temp_sym]}"
        )
        assert by_sym[temp_sym].get("expectWipeBytes", 0) == 0, (
            f"Expected expectWipeBytes == 0 on stack-allocated symbol, got {by_sym[temp_sym]}"
        )

    print("=== [3/5] Non-x86-64 trust boundary (`aarch64`): warning, flag gating, & `LAKE_SECRET_AUDIT=strict` ===", flush=True)
    with tempfile.TemporaryDirectory() as td:
        stub_dir = pathlib.Path(td)
        aarch64_cc = write_aarch64_stub_cc(stub_dir)
        aarch64_log = stub_dir / "aarch64_cc.jsonl"
        run_checked([str(lake_bin), "clean"], cwd=SCRIPT_DIR, env=host_env)

        arm_env = {
            "HOME": os.environ.get("HOME", str(pathlib.Path.home())),
            "PATH": "/nonexistent",
            "LEAN_CC": str(aarch64_cc),
            "AARCH64_STUB_CC_LOG": str(aarch64_log),
        }
        arm_default = run_checked([str(lake_bin), "build"], cwd=SCRIPT_DIR, env=arm_env)
        arm_default_out = (arm_default.stdout or "") + "\n" + (arm_default.stderr or "")
        assert exe_bin.is_file(), "Expected default mode non-x86-64 build to keep executable"
        assert "warning:" in arm_default_out.lower() and "not x86-64 ELF64" in arm_default_out and "LAKE_SECRET_AUDIT=strict" in arm_default_out, (
            f"Expected default non-x86-64 skip warning mentioning LAKE_SECRET_AUDIT=strict, got:\n{arm_default_out}"
        )

        arm_entries = [json.loads(ln) for ln in aarch64_log.read_text(encoding="utf-8").splitlines() if ln.strip()]
        arm_kernel_compiles = [
            e for e in arm_entries if e["mode"] == "compile" and any(a.endswith("Kernels.c") for a in e["args"])
        ]
        assert arm_kernel_compiles, "Expected recorded aarch64 compile invocation for Kernels.c"
        assert "-mno-implicit-float" not in arm_kernel_compiles[0]["args"], (
            f"Expected `-mno-implicit-float` to be omitted for aarch64 target, got: {arm_kernel_compiles[0]['args']}"
        )
        for req_flag in ("-DNDEBUG", "-fno-vectorize", "-fno-slp-vectorize"):
            assert req_flag in arm_kernel_compiles[0]["args"], (
                f"Expected `{req_flag}` on aarch64 secret module compile, got: {arm_kernel_compiles[0]['args']}"
            )

        # Even WITHOUT `lake clean`, switching to `LAKE_SECRET_AUDIT=strict` must fail closed,
        # delete `silo_lake_e2e`, and clear `silo_lake_e2e.hash`!
        arm_strict_env = dict(arm_env, LAKE_SECRET_AUDIT="strict")
        strict_res = subprocess.run(
            [str(lake_bin), "build"],
            cwd=SCRIPT_DIR,
            env=arm_strict_env,
            text=True,
            capture_output=True,
        )
        strict_out = (strict_res.stdout or "") + "\n" + (strict_res.stderr or "")
        print(strict_out)
        assert strict_res.returncode != 0, "Expected `LAKE_SECRET_AUDIT=strict lake build` to fail closed on aarch64!"
        assert "not an x86-64 ELF64 binary" in strict_out, (
            f"Expected strict non-x86-64 error diagnostic, got:\n{strict_out}"
        )
        assert not exe_bin.exists(), f"Expected strict failure to delete unverified binary {exe_bin}"
        assert not exe_hash.exists(), f"Expected strict failure to clear cached hash {exe_hash}"

        # Also verify `secretAudit = "strict"` in `lakefile.toml` (`silo_lake_strict_cfg`) fails closed without env var!
        cfg_strict_res = subprocess.run(
            [str(lake_bin), "build", "silo_lake_strict_cfg"],
            cwd=SCRIPT_DIR,
            env=arm_env,
            text=True,
            capture_output=True,
        )
        cfg_strict_out = (cfg_strict_res.stdout or "") + "\n" + (cfg_strict_res.stderr or "")
        print(cfg_strict_out)
        assert cfg_strict_res.returncode != 0, "Expected `secretAudit = \"strict\"` target to fail closed on aarch64!"
        assert "not an x86-64 ELF64 binary" in cfg_strict_out, (
            f"Expected strict config non-x86-64 error diagnostic, got:\n{cfg_strict_out}"
        )
        assert not strict_cfg_bin.exists(), f"Expected strict failure to delete {strict_cfg_bin}"
        assert not strict_cfg_hash.exists(), f"Expected strict failure to clear {strict_cfg_hash}"

    print("=== [4/5] `PATH=/nonexistent` x86-64 ELF `lake build` + automatic post-link `sail-audit --strict` ===", flush=True)
    run_checked([str(lake_bin), "clean"], cwd=SCRIPT_DIR, env=host_env)
    cross_env = {
        "HOME": os.environ.get("HOME", str(pathlib.Path.home())),
        "PATH": "/nonexistent",
        "LEAN_CC": str(elf_cc),
        "X86_64_ELF_CC_LOG": str(cc_log),
        "LAKE_SECRET_AUDIT": "strict",
    }
    run_checked([str(lake_bin), "build"], cwd=SCRIPT_DIR, env=cross_env)
    run_checked([str(lake_bin), "build", "silo_lake_strict_cfg"], cwd=SCRIPT_DIR, env=cross_env)
    assert_elf64_x86_64(exe_bin)
    assert_elf64_x86_64(strict_cfg_bin)
    assert exe_manifest.is_file(), f"Missing merged manifest {exe_manifest}"

    cc_entries = [json.loads(line) for line in cc_log.read_text(encoding="utf-8").splitlines() if line.strip()]
    kernel_compiles = [
        e for e in cc_entries if e["mode"] == "compile" and any(a.endswith("Kernels.c") for a in e["args"])
    ]
    assert kernel_compiles, "Expected recorded compile invocation for Kernels.c"
    for req_flag in ("-DNDEBUG", "-mno-implicit-float", "-fno-vectorize", "-fno-slp-vectorize"):
        assert req_flag in kernel_compiles[0]["args"], (
            f"Lake failed to auto-inject `{req_flag}` when compiling secret module Kernels.c for x86-64: {kernel_compiles[0]['args']}"
        )

    audit_res = run_checked(
        [
            str(bincheck_bin),
            "sail-audit",
            "--strict",
            "--manifest",
            str(exe_manifest),
            "--binary",
            str(exe_bin),
        ],
        cwd=SCRIPT_DIR,
        env={"PATH": "/nonexistent"},
    )
    assert "overall: PASSED" in audit_res.stdout, f"Expected PASSED summary from sail-audit, got:\n{audit_res.stdout}"

    print("=== [5/5] `PATH=/nonexistent` negative-control `lake build silo_lake_leak` fail-closed check ===", flush=True)
    leak_res = subprocess.run(
        [str(lake_bin), "build", "silo_lake_leak"],
        cwd=SCRIPT_DIR,
        env=cross_env,
        text=True,
        capture_output=True,
    )
    combined_out = (leak_res.stdout or "") + "\n" + (leak_res.stderr or "")
    print(combined_out)
    assert leak_res.returncode != 0, "Expected `lake build silo_lake_leak` to fail closed on leaky symbol!"
    assert leak_manifest.is_file(), f"Expected merged manifest {leak_manifest} before post-link failure"
    assert not leak_bin.exists(), f"Expected failed post-link audit to delete leaky binary {leak_bin}"
    assert "silo_fe_same_leak" in combined_out and "secret-branch" in combined_out, (
        f"Expected `silo_fe_same_leak` + `secret-branch` diagnostic in output:\n{combined_out}"
    )

    print("ALL `examples/silo_lake_e2e` CHECKS PASSED!", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
