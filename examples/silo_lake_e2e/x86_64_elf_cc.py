#!/usr/bin/python3
"""Freestanding x86-64 Linux ELF `LEAN_CC` driver for `examples/silo_lake_e2e`.

Works even under `PATH=/nonexistent` (zero external shell/PATH dependencies):
- In `-c` compile mode: forwards Lake's C compiler flags (including Lake's auto-injected
  `-DNDEBUG -mno-implicit-float -fno-vectorize -fno-slp-vectorize` on `@[secret]` modules,
  never injecting vectorization/FP flags itself) to `/usr/bin/clang --target=x86_64-unknown-linux-gnu`.
- In executable link mode: expands Lake `@*.rsp` response files, compiles `rt_shim.c`, and links
  a real `ELF 64-bit LSB executable, x86-64` (`ET_EXEC`, `EM_X86_64`) via `ld.lld`, which Lake then
  automatically audits post-link with built-in `stage1/bin/lean-bincheck sail-audit --strict`.
"""

from __future__ import annotations

import json
import os
import pathlib
import pwd
import shlex
import shutil
import subprocess
import sys

SCRIPT_DIR = pathlib.Path(__file__).resolve().parent


def home_dir() -> pathlib.Path:
    env_home = os.environ.get("HOME")
    if env_home:
        return pathlib.Path(env_home)
    return pathlib.Path(pwd.getpwuid(os.getuid()).pw_dir)


def find_clang() -> pathlib.Path:
    found = shutil.which("clang")
    if found:
        return pathlib.Path(found)
    fallback = pathlib.Path("/usr/bin/clang")
    if fallback.is_file():
        return fallback
    raise RuntimeError("No `clang` compiler found")


def find_ld_lld(work_dir: pathlib.Path) -> pathlib.Path:
    found = shutil.which("ld.lld")
    if found:
        return pathlib.Path(found)
    toolchains = home_dir() / ".elan" / "toolchains"
    if toolchains.is_dir():
        for cand in sorted(toolchains.glob("*/bin/ld64.lld"), reverse=True):
            work_dir.mkdir(parents=True, exist_ok=True)
            shim = work_dir / "ld.lld"
            if shim.exists() or shim.is_symlink():
                shim.unlink()
            shim.symlink_to(cand)
            return shim
    raise RuntimeError("No ELF linker (`ld.lld` or elan `ld64.lld`) found")


def find_clang_resource_inc() -> list[str]:
    elan_cross = home_dir() / ".elan" / "cross"
    if elan_cross.is_dir():
        for cand in sorted(elan_cross.glob("*/include/clang"), reverse=True):
            if cand.is_dir():
                return ["-isystem", str(cand)]
    return []


def parse_rsp_line(line: str) -> list[str]:
    s = line.strip()
    if not s:
        return []
    if len(s) >= 2 and s[0] == '"' and s[-1] == '"':
        inner = s[1:-1]
        out: list[str] = []
        i = 0
        while i < len(inner):
            if inner[i] == "\\" and i + 1 < len(inner) and inner[i + 1] in ('\\', '"'):
                out.append(inner[i + 1])
                i += 2
            else:
                out.append(inner[i])
                i += 1
        return ["".join(out)]
    return shlex.split(s)


def expand_args(argv: list[str]) -> list[str]:
    out: list[str] = []
    for arg in argv:
        if arg.startswith("@") and len(arg) > 1:
            rsp_path = pathlib.Path(arg[1:])
            if rsp_path.is_file():
                for line in rsp_path.read_text(encoding="utf-8").splitlines():
                    out.extend(parse_rsp_line(line))
                continue
        out.append(arg)
    return out


def log_invocation(mode: str, raw_argv: list[str], expanded: list[str]) -> None:
    log_path = os.environ.get("X86_64_ELF_CC_LOG")
    if not log_path:
        return
    p = pathlib.Path(log_path)
    p.parent.mkdir(parents=True, exist_ok=True)
    with p.open("a", encoding="utf-8") as f:
        f.write(json.dumps({"mode": mode, "raw": raw_argv, "args": expanded}) + "\n")


def run_compile(clang: pathlib.Path, args: list[str]) -> int:
    filtered: list[str] = []
    i = 0
    while i < len(args):
        a = args[i]
        if a in ("-arch", "-isysroot"):
            i += 2
            continue
        if a.startswith("-mmacosx-version-min") or a in ("-fPIC", "-fpic"):
            i += 1
            continue
        filtered.append(a)
        i += 1

    cmd = [
        str(clang),
        "--target=x86_64-unknown-linux-gnu",
        "-O3",
        "-DLEAN_EXPORTING",
        "-fno-stack-protector",
        "-fno-pic",
        "-ffreestanding",
        "-I",
        str(SCRIPT_DIR / "include"),
        *find_clang_resource_inc(),
        *filtered,
        "-Wno-unused-command-line-argument",
    ]
    return subprocess.run(cmd, check=False).returncode


def run_link(clang: pathlib.Path, args: list[str]) -> int:
    out_file: pathlib.Path | None = None
    obj_inputs: list[str] = []
    i = 0
    while i < len(args):
        a = args[i]
        if a == "-o" and i + 1 < len(args):
            out_file = pathlib.Path(args[i + 1])
            i += 2
            continue
        if a in ("-L", "-l", "-arch", "-isysroot", "-framework"):
            i += 2
            continue
        if a.startswith(("-L", "-l", "-Wl,", "-mmacosx-version-min", "-f", "-O", "-W", "-shared", "-rdynamic", "-pthread")):
            i += 1
            continue
        if not a.startswith("-") and (
            a.endswith((".o", ".obj", ".a", ".o.export", ".o.noexport")) or ".c.o." in a
        ):
            obj_inputs.append(a)
        i += 1

    if out_file is None:
        sys.stderr.write("x86_64_elf_cc.py: missing `-o <output>` in link invocation\n")
        return 1

    out_file.parent.mkdir(parents=True, exist_ok=True)
    shim_o = out_file.parent / f".{out_file.name}.rt_shim.o"
    shim_cmd = [
        str(clang),
        "--target=x86_64-unknown-linux-gnu",
        "-O3",
        "-DNDEBUG",
        "-fno-stack-protector",
        "-fno-pic",
        "-ffreestanding",
        *find_clang_resource_inc(),
        "-c",
        str(SCRIPT_DIR / "rt_shim.c"),
        "-o",
        str(shim_o),
    ]
    rc = subprocess.run(shim_cmd, check=False).returncode
    if rc != 0:
        return rc

    ld_lld = find_ld_lld(out_file.parent / ".lld_shim")
    link_cmd = [
        str(ld_lld),
        "-m",
        "elf_x86_64",
        "-e",
        "_start",
        "--export-dynamic",
        "-o",
        str(out_file),
        str(shim_o),
        *obj_inputs,
    ]
    return subprocess.run(link_cmd, check=False).returncode


def main() -> int:
    raw = sys.argv[1:]
    args = expand_args(raw)
    clang = find_clang()
    if "-c" in args:
        log_invocation("compile", raw, args)
        return run_compile(clang, args)
    log_invocation("link", raw, args)
    return run_link(clang, args)


if __name__ == "__main__":
    sys.exit(main())
