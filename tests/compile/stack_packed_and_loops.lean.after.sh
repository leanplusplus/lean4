#!/usr/bin/env bash
set -euo pipefail

C_FILE="stack_packed_and_loops.lean.c"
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

def extract_c_fn(src: str, fn_name: str, is_static: bool = False) -> str:
    prefix = r"static" if is_static else r"LEAN_EXPORT"
    pat = re.compile(rf"{prefix}\s+[^\n;{{}}]*\b{re.escape(fn_name)}\s*\([^)]*\)\s*\{{")
    m = pat.search(src)
    if not m:
        raise AssertionError(f"missing C function {fn_name} (static={is_static})")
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

# 1. `lean_test_s20_packed_borrow`: non-@* PackedPair promoted to LEAN_STACK_CTOR!
borrow_body = extract_c_fn(c_src, "lean_test_s20_packed_borrow")
assert "LEAN_STACK_CTOR(" in borrow_body, f"expected LEAN_STACK_CTOR in packed_borrow:\n{borrow_body}"
assert "lean_alloc_ctor" not in borrow_body, f"unexpected lean_alloc_ctor in packed_borrow:\n{borrow_body}"
assert "lean_is_exclusive" not in borrow_body, f"unexpected lean_is_exclusive in packed_borrow:\n{borrow_body}"

# 2. All SROA'd / unboxed loop helpers (`___sroa` or `___scalar___redArg___unbox`) must have ZERO
#    `lean_alloc_ctor`, ZERO `lean_is_exclusive`, ZERO `lean_box_uint64`, ZERO `lean_unbox_uint64`!
opt_helpers = re.findall(
    r"(static|LEAN_EXPORT)\s+(?:void|uint64_t|_lean_ur_\w+)\s+(\w+___(?:sroa|scalar___redArg___unbox))\s*\([^)]*\)\s*\{",
    c_src,
)
assert len(opt_helpers) >= 5, f"expected >= 5 ___sroa / ___scalar___redArg___unbox loop helpers, found {opt_helpers}"
for kind, hname in opt_helpers:
    hbody = extract_c_fn(c_src, hname, is_static=(kind == "static"))
    for bad in ("lean_alloc_ctor", "lean_is_exclusive", "lean_box_uint64", "lean_unbox_uint64"):
        assert bad not in hbody, f"{hname}: unexpected `{bad}` in optimized loop helper:\n{hbody}"

# 3. Same-module callers must call `___sroa` or `___unbox` directly with ZERO `lean_alloc_ctor`,
#    ZERO `lean_is_exclusive`, ZERO `lean_box_uint64`, ZERO `lean_unbox_uint64`!
zero_alloc_callers = [
    "lean_test_s20_packed_tail_caller",
    "lean_test_s20_packed_for_loop",
    "lean_test_s20_for_two_mut",
    "lean_test_s20_for_three_mut",
    "lean_test_s20_for_runtime_init",
    "lean_test_s20_for_mixed_mut",
]
for fn in zero_alloc_callers:
    body = extract_c_fn(c_src, fn)
    assert ("___sroa(" in body or "___unbox(" in body), f"{fn}: expected direct ___sroa/___unbox call:\n{body}"
    for bad in ("lean_alloc_ctor", "lean_is_exclusive", "lean_box_uint64", "lean_unbox_uint64"):
        assert bad not in body, f"{fn}: unexpected `{bad}` in caller:\n{body}"

# 4. Escaping `PackedPair` stays on the heap!
esc_body = extract_c_fn(c_src, "lean_test_s20_escape_packed")
assert "lean_alloc_ctor(" in esc_body, f"escaping PackedPair must stay on heap:\n{esc_body}"

# 5. Verify Clang `-O3 -DNDEBUG` SROA assembly has ZERO heap alloc/free calls in scalar `PackedPair` and `for`/`let mut` callers!
cmd = ["clang", "-x", "c", "-O3", "-DNDEBUG"]
if sys.platform == "darwin":
    cmd[0:1] = ["xcrun", "clang"]
    sdk = subprocess.check_output(["xcrun", "--show-sdk-path"], text=True).strip()
    cmd += ["--target=x86_64-apple-macos11", "-isysroot", sdk]
else:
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

def extract_asm_fn(asm_text: str, fn_name: str) -> str:
    pat = re.compile(rf"(?m)^_?{re.escape(fn_name)}:[^\n]*\n(.*?)(?:^\s*\.cfi_endproc|\Z)", re.DOTALL)
    m = pat.search(asm_text)
    if not m:
        raise AssertionError(f"missing x86-64 asm label for {fn_name}")
    return m.group(1)

for fn in ("lean_test_s20_packed_borrow", "lean_test_s20_packed_tail_caller"):
    fn_asm = extract_asm_fn(asm, fn)
    for sym in ("lean_alloc_ctor", "lean_alloc_small_object", "mi_malloc", "mi_free", "lean_free_small_object", "lean_dec_ref_cold"):
        assert sym not in fn_asm, f"{fn}: unexpected `{sym}` in -O3 x86-64 asm:\n{fn_asm}"
PY
