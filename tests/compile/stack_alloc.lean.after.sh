#!/usr/bin/env bash
set -euo pipefail

C_FILE="stack_alloc.lean.c"
# `run_after` runs after both compile and interpret phases; check C and `-O3` x86-64 asm when `.c` exists.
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

stack_scalar_fns = [
    "lean_test_stack_ok_borrowed_scalar",
    "lean_test_stack_ok_inplace_update",
    "lean_test_stack_ok_odd_scalar_padding",
    "lean_test_stack_ok_branch_and_jp",
    "lean_test_rec_optin_stack_temp",
]

forbidden_heap_ops = [
    "lean_alloc_ctor",
    "lean_alloc_small_object",
    "lean_free_small_object",
    "lean_free_object",
    "lean_del_object",
    "lean_dec_ref_known",
    "mi_free",
]

for fn in stack_scalar_fns:
    body = extract_c_fn(c_src, fn)
    assert "LEAN_STACK_CTOR(" in body, f"{fn}: expected LEAN_STACK_CTOR in C output:\n{body}"
    assert "lean_init_stack_ctor(" in body, f"{fn}: expected lean_init_stack_ctor in C output:\n{body}"
    for op in forbidden_heap_ops:
        assert op not in body, f"{fn}: unexpected heap op `{op}` in C output:\n{body}"

# `lean_test_rec_optin_stack_temp` is a tail-recursive `_start:` loop with fixed stack slot reuse.
rec_optin_body = extract_c_fn(c_src, "lean_test_rec_optin_stack_temp")
assert "goto _start;" in rec_optin_body, f"expected tail-recursive goto _start in lean_test_rec_optin_stack_temp:\n{rec_optin_body}"

# `lean_test_frame_budget_cap`: 10 blocks of 64 words (640 > maxStackFrameWords=512) -> 8 stack, 2 heap!
budget_body = extract_c_fn(c_src, "lean_test_frame_budget_cap")
assert budget_body.count("LEAN_STACK_CTOR(") == 8, f"expected 8 LEAN_STACK_CTOR in lean_test_frame_budget_cap:\n{budget_body}"
assert budget_body.count("lean_init_stack_ctor(") == 8, f"expected 8 lean_init_stack_ctor in lean_test_frame_budget_cap:\n{budget_body}"
assert budget_body.count("lean_alloc_ctor(") == 2, f"expected 2 fallback lean_alloc_ctor in lean_test_frame_budget_cap:\n{budget_body}"

# `recOptInMixedLoop`: opted into recursive stack-alloc, so per-iteration `tmp` is stack-allocated (`1` LEAN_STACK_CTOR)
# while loop-carried `cur` passed across recursion stays on the heap (`1` lean_alloc_ctor)!
mixed_matches = [m.group(1) for m in re.finditer(r"LEAN_EXPORT\s+uint64_t\s+(\w*recOptInMixedLoop\w*)\s*\([^)]*\)", c_src)]
assert mixed_matches, "missing recOptInMixedLoop symbol in C output"
for fn_name in mixed_matches:
    mbody = extract_c_fn(c_src, fn_name)
    assert mbody.count("LEAN_STACK_CTOR(") == 1, f"{fn_name}: expected 1 stack-allocated temporary:\n{mbody}"
    assert mbody.count("lean_alloc_ctor(") == 1, f"{fn_name}: expected 1 heap-allocated loop-carried struct:\n{mbody}"

# `stack_ok_with_heap_child` holds an object pointer field (`objs = 1`) dropped via recursive `dec`,
# so 1-to-1 `StackAllocSoundness` alignment (`!codeHasDecOn` when `objs > 0`) conservatively keeps it on the heap.
child_body = extract_c_fn(c_src, "lean_test_stack_ok_with_heap_child")
assert "LEAN_STACK_CTOR(" not in child_body, f"expected heap fallback for objs>0 + Code.dec in lean_test_stack_ok_with_heap_child:\n{child_body}"
assert "lean_alloc_ctor(" in child_body, f"expected lean_alloc_ctor in lean_test_stack_ok_with_heap_child:\n{child_body}"

escape_fns = [
    "lean_test_rec_default_heap",
    "lean_test_escape_returned",
    "lean_test_escape_stored_pair",
    "lean_test_escape_stored_array",
    "lean_test_escape_captured_closure",
    "lean_test_escape_passed_owned_unique",
    "lean_test_escape_borrow_retains",
    "lean_test_escape_loop_accumulator",
]

for fn in escape_fns:
    body = extract_c_fn(c_src, fn)
    assert "LEAN_STACK_CTOR(" not in body, f"{fn}: escaping/recursive-default object must NOT be stack-allocated:\n{body}"
    assert "lean_alloc_ctor(" in body, f"{fn}: expected heap lean_alloc_ctor in C output:\n{body}"

# Also verify the self-recursive `@&` loop body itself (`swapBorrowLoop`) keeps `cur` on the heap
# (`0` `LEAN_STACK_CTOR`, `>= 1` `lean_alloc_ctor`), while its non-recursive outer caller
# `lean_test_escape_self_tail_borrow_loop` safely stack-allocates `initVec`!
swap_loop_matches = [m.group(0) for m in re.finditer(r"LEAN_EXPORT\s+uint64_t\s+\w*swapBorrowLoop\w*\s*\([^)]*\)", c_src)]
assert swap_loop_matches, "missing swapBorrowLoop symbol in C output"
for hdr in swap_loop_matches:
    fn_name = re.search(r"(\w*swapBorrowLoop\w*)\s*\(", hdr).group(1)
    body = extract_c_fn(c_src, fn_name)
    assert "LEAN_STACK_CTOR(" not in body, f"{fn_name}: recursive loop allocation must NOT be stack-allocated:\n{body}"
    assert "lean_alloc_ctor(" in body, f"{fn_name}: expected heap lean_alloc_ctor in recursive loop:\n{body}"

# Verify `-O3` x86-64 disassembly directly via clang: `0` `lean_alloc_ctor` and `0` `mi_free` /
# `lean_free_small_object` / `lean_free_object` / `lean_del_object` / `lean_dec_ref_cold` in all
# scalar `.stackLocal` functions (including opted-in tail-recursive `lean_test_rec_optin_stack_temp`!).
cmd = ["clang", "-x", "c", "-O3", "-DNDEBUG"]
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

def extract_asm_fn(asm_text: str, fn_name: str) -> str:
    # Match both Mach-O (`_fn_name:`) and ELF (`fn_name:`) labels (with optional trailing asm comments).
    pat = re.compile(rf"(?m)^_?{re.escape(fn_name)}:[^\n]*\n(.*?)(?:^\s*\.cfi_endproc|\Z)", re.DOTALL)
    m = pat.search(asm_text)
    if not m:
        raise AssertionError(f"missing x86-64 asm label for {fn_name}")
    return m.group(1)

forbidden_asm_syms = [
    "lean_alloc_ctor",
    "lean_alloc_small_object",
    "mi_free",
    "mi_malloc",
    "lean_free_small_object",
    "lean_free_object",
    "lean_del_object",
    "lean_dec_ref_cold",
]

for fn in stack_scalar_fns:
    fn_asm = extract_asm_fn(asm, fn)
    for sym in forbidden_asm_syms:
        assert sym not in fn_asm, f"{fn}: unexpected `{sym}` in -O3 x86-64 assembly:\n{fn_asm}"
PY
