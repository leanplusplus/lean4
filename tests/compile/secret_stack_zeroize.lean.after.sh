#!/usr/bin/env bash
set -euo pipefail

C_FILE="secret_stack_zeroize.lean.c"
if [[ ! -f "$C_FILE" ]]; then
  exit 0
fi

python3 - "$C_FILE" "${BUILD_DIR}" <<'PY'
import re
import subprocess
import sys
from pathlib import Path

c_path = Path(sys.argv[1])
build_dir = Path(sys.argv[2])
c_src = c_path.read_text()

def extract_c_fn(src: str, fn_name: str) -> str:
    pat = re.compile(rf"LEAN_EXPORT\s+[^\n;{{}}]*\b{re.escape(fn_name)}\s*\([^)]*\)\s*\{{")
    m = pat.search(src)
    if not m:
        raise AssertionError(f"missing C function {fn_name}")
    i = m.end() - 1
    depth = 0
    for j in range(i, len(src)):
        if src[j] == "{":
            depth += 1
        elif src[j] == "}":
            depth -= 1
            if depth == 0:
                return src[m.start():j + 1]
    raise AssertionError(f"unterminated C function {fn_name}")

stack_body = extract_c_fn(c_src, "lean_test_secret_stack_temp_eq")
assert stack_body.count("LEAN_STACK_CTOR(") == 2, f"expected 2 LEAN_STACK_CTORs in:\n{stack_body}"
assert stack_body.count("lean_init_stack_ctor(") == 2, f"expected 2 lean_init_stack_ctors in:\n{stack_body}"
assert stack_body.count("lean_memzero_explicit(&_s_") == 2, f"expected 2 stack zeroizations in:\n{stack_body}"
for forbidden in ("lean_alloc_ctor", "lean_alloc_small_object", "lean_wipe_free_ctor", "mi_free"):
    assert forbidden not in stack_body, f"unexpected `{forbidden}` in stack-allocated secret fn:\n{stack_body}"

esc_body = extract_c_fn(c_src, "lean_test_secret_escape_heap")
assert "lean_alloc_ctor(" in esc_body, f"expected heap lean_alloc_ctor in escaping secret fn:\n{esc_body}"
assert "LEAN_STACK_CTOR(" not in esc_body, f"unexpected LEAN_STACK_CTOR in escaping secret fn:\n{esc_body}"

consume_body = extract_c_fn(c_src, "lean_test_secret_consume_heap")
assert "lean_wipe_free_ctor(" in consume_body, f"expected lean_wipe_free_ctor in:\n{consume_body}"

cmd = [
    "clang", "-x", "c", "-O3", "-DNDEBUG",
    "-mno-implicit-float", "-fno-vectorize", "-fno-slp-vectorize",
]
if sys.platform == "darwin":
    # Xcode's clang, not the one a release build bundles on `PATH`, which cannot find its own headers
    cmd[0:1] = ["xcrun", "clang"]
    sdk = subprocess.check_output(["xcrun", "--show-sdk-path"], text=True).strip()
    cmd += ["--target=x86_64-apple-macos11", "-isysroot", sdk]
else:
    # a toolchain that bundles clang (the release build) finds its headers and the C library only with
    # the flags leanc gives it; leanc itself would add the build's own flags (sanitizers) to this check
    bundled = build_dir / "bin" / "clang"
    if bundled.exists():
        cmd[0] = str(bundled)
        cmd += ["--sysroot", str(build_dir), "-nostdinc", "-isystem", str(build_dir / "include" / "clang")]
    cmd += ["--target=x86_64-unknown-linux-gnu"]
cmd += [f"-I{build_dir / 'include'}", "-S", "-o", "-", str(c_path)]
res = subprocess.run(cmd, text=True, capture_output=True)
if res.returncode != 0:
    raise AssertionError(f"clang x86-64 -O3 -S failed:\n{res.stderr}")
asm = res.stdout

pat = re.compile(r"(?m)^_?lean_test_secret_stack_temp_eq:[^\n]*\n(.*?)(?:^\s*\.cfi_endproc|\Z)", re.DOTALL)
m = pat.search(asm)
if not m:
    raise AssertionError("missing x86-64 asm label for lean_test_secret_stack_temp_eq")
fn_asm = m.group(1)

for sym in ("lean_alloc_ctor", "lean_alloc_small_object", "mi_free", "mi_malloc", "lean_free_small_object"):
    assert sym not in fn_asm, f"unexpected heap call `{sym}` in -O3 x86-64 asm:\n{fn_asm}"

# Two 32-byte stack `SecFe` objects = 8 surviving 64-bit zero stores (`movq $0, ...(%rsp)` / `(%rbp)`)!
zero_qwords = re.findall(r"movq\s+\$0,\s*-?\d*\(%r(?:sp|bp)\)", fn_asm)
assert len(zero_qwords) >= 8, (
    f"expected >= 8 surviving 64-bit stack zero stores at -O3 (64 B across 2 SecFe), got {len(zero_qwords)}:\n{fn_asm}"
)
assert ("InlineAsm Start" in fn_asm) or ("#APP" in fn_asm), (
    f"expected explicit inline-asm DSE barrier in -O3 x86-64 asm:\n{fn_asm}"
)

# Per-function frame wipe must NOT be inlined into callers (`_lean_main`, `___boxed`, or mid-body of `lean_test_secret_stack_temp_eq`).
temp_wipes = re.findall(r"leaq\s+-40\(%rbp\),\s*%rcx", fn_asm)
assert len(temp_wipes) == 1, (
    f"expected exactly 1 epilogue frame wipe in lean_test_secret_stack_temp_eq (no inlined callee wipe), got {len(temp_wipes)}:\n{fn_asm}"
)
for caller_pat in (r"_?_lean_main", r"_?initialize_[^\s:]+", r"[^\s:]+___boxed"):
    for cm in re.finditer(rf"(?m)^({caller_pat}):[^\n]*\n(.*?)(?:^\s*\.cfi_endproc|\Z)", asm, re.DOTALL):
        cname, casm = cm.group(1), cm.group(2)
        leaked = re.findall(r"leaq\s+-40\(%rbp\),\s*%rcx", casm)
        assert len(leaked) == 0, (
            f"unexpected inlined frame wipe in non-secret caller `{cname}` ({len(leaked)} found):\n{casm}"
        )
PY
