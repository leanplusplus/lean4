#!/usr/bin/env bash
set -euo pipefail

C_FILE="unique_reset_reuse_borrow.lean.c"
if [[ ! -f "$C_FILE" ]]; then
  exit 0
fi

python3 - "$C_FILE" <<'PY'
import re
import sys
from pathlib import Path

c_src = Path(sys.argv[1]).read_text()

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

def extract_c_fn_impl(src: str, fn_name: str) -> str:
    unbox_name = f"{fn_name}___unbox"
    unbox_pat = re.compile(rf"LEAN_EXPORT\s+[^\n;{{}}]*\b{re.escape(unbox_name)}\s*\([^)]*\)\s*\{{")
    if unbox_pat.search(src):
        return extract_c_fn(src, unbox_name)
    return extract_c_fn(src, fn_name)

# Positive `@*` struct update paths: MUST elide `lean_is_exclusive` and `lean_alloc_ctor`!
positive_fns = [
    "lean_test_u25_unique_box_update",
    "lean_test_u25_unique_lending_then_update",
    "lean_test_u25_unique_jp_update",
    "lean_test_u25_unique_nested_handoff",
]

for fn in positive_fns:
    body = extract_c_fn_impl(c_src, fn)
    assert "lean_is_exclusive" not in body, f"{fn}: unexpected lean_is_exclusive on @* path:\n{body}"
    assert "lean_alloc_ctor" not in body, f"{fn}: unexpected fallback lean_alloc_ctor on @* path:\n{body}"

# Negative / downgraded reset-reuse paths: MUST keep runtime `lean_is_exclusive` check and `lean_alloc_ctor(0, 0, 16)` fallback!
negative_checked_reset_fns = [
    "lean_test_u25_sneak_box_reset",
    "lean_test_u25_sneak_nested_reset",
    "lean_test_u25_sneak_mixed_jp_reset",
    "lean_test_u25_sneak_branch_retain_jp",
]

for fn in negative_checked_reset_fns:
    body = extract_c_fn_impl(c_src, fn)
    assert "lean_is_exclusive(" in body, f"{fn}: missing runtime lean_is_exclusive check:\n{body}"
    assert "lean_alloc_ctor(0, 0, 16)" in body, f"{fn}: missing fallback PlainBox lean_alloc_ctor:\n{body}"

# Negative capture / indirect-call paths: must allocate a fresh `PlainBox` (never mutate input `v_p_*` in place)!
negative_fresh_alloc_fns = [
    "lean_test_u25_sneak_pap_reset",
    "lean_test_u25_sneak_closure_call_reset",
]

for fn in negative_fresh_alloc_fns:
    body = extract_c_fn_impl(c_src, fn)
    assert "lean_alloc_ctor(0, 0, 16)" in body, f"{fn}: missing fresh PlainBox lean_alloc_ctor:\n{body}"
    assert not re.search(r"lean_ctor_set_uint64\(\s*v_p_", body), f"{fn}: unexpected in-place mutation of captured v_p:\n{body}"
PY
