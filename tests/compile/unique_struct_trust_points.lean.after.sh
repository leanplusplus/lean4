#!/usr/bin/env bash
set -euo pipefail

C_FILE="unique_struct_trust_points.lean.c"
if [[ ! -f "$C_FILE" ]]; then
  exit 0
fi

python3 - "$C_FILE" <<'PY'
import re
import sys
from pathlib import Path

c_src = Path(sys.argv[1]).read_text()

def extract_c_fn(src, fn_name):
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

# Default: one test before the write, and the write stays in place (no second allocation path).
for fn in ["unique_struct_trust_points_set", "unique_struct_trust_points_default",
           "unique_struct_trust_points_bump"]:
    body = extract_c_fn(c_src, fn)
    assert body.count("lean_ctor_ensure_exclusive(") == 1, f"{fn}: expected one exclusivity guard:\n{body}"
    assert "lean_alloc_ctor" not in body, f"{fn}: unexpected allocation:\n{body}"

# A name under a `@[secret]` function, `CT` or `SecretBuffer` does not take the test away.
for fn in ["l_sec_upd", "l_sec___redArg", "l_CT_State_upd", "l_SecretBuffer_setA"]:
    body = extract_c_fn(c_src, fn)
    assert body.count("lean_ctor_ensure_exclusive(") == 1, f"{fn}: expected one exclusivity guard:\n{body}"

# A real `@[secret]` function is written in place with no test.
body = extract_c_fn(c_src, "l_feSet")
assert "lean_ctor_ensure_exclusive(" not in body, f"feSet: unexpected guard in constant-time code:\n{body}"
assert "lean_ctor_set_uint64(" in body, f"feSet: expected a write in place:\n{body}"

# The test is still there after stack allocation and in a loop.
body = extract_c_fn(c_src, "unique_struct_trust_points_stack")
assert "LEAN_STACK_CTOR(" in body, f"stack: expected a stack-allocated cell:\n{body}"
assert body.count("lean_ctor_ensure_exclusive(") == 1, f"stack: expected one exclusivity guard:\n{body}"
assert body.index("lean_ctor_ensure_exclusive(") < body.index("lean_ctor_set("), f"stack: guard after the write:\n{body}"
body = extract_c_fn(c_src, "unique_struct_trust_points_loop")
assert body.count("lean_ctor_ensure_exclusive(") == 1, f"loop: expected one exclusivity guard:\n{body}"
assert body.index("lean_ctor_ensure_exclusive(") < body.index("lean_ctor_set_uint64("), f"loop: guard after the write:\n{body}"

# A loop state taken apart into scalars: the helper writes to its own copy, and the cell it was
# given is only read.
sroa = re.findall(r"static\s+\w+\s+(\w*forW\w*___sroa)\s*\([^)]*\)\s*\{", c_src)
assert len(sroa) == 1, f"expected one ___sroa helper for forW, found {sroa}"
m = re.search(rf"static\s+\w+\s+{re.escape(sroa[0])}\s*\([^)]*\)\s*\{{", c_src)
start = m.end() - 1
depth = 0
for j in range(start, len(c_src)):
    if c_src[j] == "{":
        depth += 1
    elif c_src[j] == "}":
        depth -= 1
        if depth == 0:
            helper = c_src[m.start():j + 1]
            break
assert not re.search(r"lean_ctor_set\w*\(v_", helper), f"sroa helper writes to a cell it was given:\n{helper}"
wrapper = extract_c_fn(c_src, sroa[0][:-len("___sroa")])
assert "lean_copy_bytes(" in wrapper and "lean_alloc_ctor(" in wrapper, f"sroa wrapper: expected a copy in and a fresh cell out:\n{wrapper}"
assert "lean_ctor_set" not in wrapper, f"sroa wrapper writes to the cell it was given:\n{wrapper}"

# `compiler.unique.elideExclusive`: no test at all.
body = extract_c_fn(c_src, "unique_struct_trust_points_elided")
assert "lean_ctor_ensure_exclusive(" not in body, f"elided: unexpected guard:\n{body}"
assert "lean_is_exclusive(" not in body, f"elided: unexpected test:\n{body}"
assert "lean_ctor_set(" in body, f"elided: expected a write in place:\n{body}"
PY
