#!/usr/bin/env bash
set -euo pipefail

C_FILE="unique_elide_exclusive.lean.c"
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

# Positive `@*` functions: 0 `lean_is_exclusive`, must invoke `_unique` unchecked helpers!
positive_expectations = {
    "lean_test_u18_ba_uset": ["lean_byte_array_uset_unique("],
    "lean_test_u18_ba_set_bang": ["lean_byte_array_set_unique("],
    "lean_test_u18_ba_set": ["lean_byte_array_fset_unique("],
    "lean_test_u18_ba_push_loop": ["lean_byte_array_push_unique("],
    "lean_test_u18_arr_uset": ["lean_array_uset_unique("],
    "lean_test_u18_arr_set_bang": ["lean_array_set_unique("],
    "lean_test_u18_arr_push_swap_pop": [
        "lean_array_push_unique(",
        "lean_array_swap_unique(",
        "lean_array_pop_unique(",
    ],
    "lean_test_u18_tbl_write": ["lean_byte_array_uset_unique("],
}

for fn, required_calls in positive_expectations.items():
    body = extract_c_fn(c_src, fn)
    assert "lean_is_exclusive" not in body, f"{fn}: unexpected lean_is_exclusive on @* path:\n{body}"
    assert "lean_sarray_ensure_exclusive" not in body, f"{fn}: unexpected lean_sarray_ensure_exclusive:\n{body}"
    assert "lean_ensure_exclusive_array" not in body, f"{fn}: unexpected lean_ensure_exclusive_array:\n{body}"
    for req in required_calls:
        assert req in body, f"{fn}: expected `{req}` on @* path:\n{body}"

# `lean_test_u18_tbl_write` must also elide struct reset/reuse fallback allocation!
tbl_body = extract_c_fn(c_src, "lean_test_u18_tbl_write")
assert "lean_alloc_ctor" not in tbl_body, f"lean_test_u18_tbl_write: unexpected fallback lean_alloc_ctor:\n{tbl_body}"

# Negative / non-`@*` & downgraded functions: MUST keep standard helpers (with runtime exclusivity checks)!
negative_checks = [
    ("lean_test_u18_shared_ba_uset", "lean_byte_array_uset(", "lean_byte_array_uset_unique("),
    ("lean_test_u18_shared_ba_set_bang", "lean_byte_array_set(", "lean_byte_array_set_unique("),
    ("lean_test_u18_shared_arr_uset", "lean_array_uset(", "lean_array_uset_unique("),
    ("lean_test_u18_shared_arr_push", "lean_array_push(", "lean_array_push_unique("),
    ("lean_test_u18_downgraded_ba", "lean_byte_array_set(", "lean_byte_array_set_unique("),
    ("lean_test_u18_sneak_share_ba", "lean_byte_array_set(", "lean_byte_array_set_unique("),
    ("lean_test_u18_cond_ba_uset", "lean_byte_array_uset(", "lean_byte_array_uset_unique("),
    ("lean_test_u18_cond_arr_swap_oob", "lean_array_set(", "lean_array_set_unique("),
    ("lean_test_u18_cond_arr_swap_oob", "lean_array_swap(", "lean_array_swap_unique("),
    ("lean_test_u18_fresh_aliased_uset", "lean_byte_array_uset(", "lean_byte_array_uset_unique("),
]

for fn, must_have, must_not_have in negative_checks:
    # Note: non-`@*` wrappers may delegate to `___redArg`; inspect either the wrapper or its `___redArg` callee.
    body = extract_c_fn(c_src, fn)
    m_red = re.search(r"(l_\w+___redArg)\(", body)
    if m_red:
        body = extract_c_fn(c_src, m_red.group(1))
    assert must_have in body, f"{fn}: expected runtime-checked `{must_have}`:\n{body}"
    assert must_not_have not in body, f"{fn}: MUST NOT use unchecked `{must_not_have}` on non-@* path:\n{body}"

struct_body = extract_c_fn(c_src, "lean_test_u18_shared_struct_update")
assert "lean_is_exclusive(" in struct_body, f"shared struct update must keep lean_is_exclusive:\n{struct_body}"
assert "lean_alloc_ctor(" in struct_body, f"shared struct update must keep copy/alloc fallback:\n{struct_body}"

# Verify at `-O3 -DNDEBUG` that `@*` hot paths contain ZERO `lean_copy_sarray_nonlinear` / `lean_copy_expand_array_nonlinear` calls!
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

for fn in positive_expectations:
    fn_asm = extract_asm_fn(asm, fn)
    for forbidden in ("lean_copy_sarray_nonlinear", "lean_copy_expand_array_nonlinear"):
        assert forbidden not in fn_asm, f"{fn}: unexpected `{forbidden}` in -O3 asm:\n{fn_asm}"

# Positive `lean_test_u18_tbl_write` and `lean_test_u18_ba_uset` have zero branches on RC and zero allocator calls!
for fn in ("lean_test_u18_ba_uset", "lean_test_u18_tbl_write"):
    fn_asm = extract_asm_fn(asm, fn)
    for forbidden in ("lean_alloc_ctor", "lean_alloc_small_object", "lean_copy_sarray", "mi_malloc", "mi_free"):
        assert forbidden not in fn_asm, f"{fn}: unexpected `{forbidden}` in -O3 asm:\n{fn_asm}"
PY
