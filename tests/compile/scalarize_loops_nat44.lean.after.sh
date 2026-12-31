#!/usr/bin/env bash
set -euo pipefail

C_FILE="scalarize_loops_nat44.lean.c"
if [[ ! -f "$C_FILE" ]]; then
  exit 0
fi

python3 - "$C_FILE" <<'PY'
import re
import sys
from pathlib import Path

c_src = Path(sys.argv[1]).read_text()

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

# 1. Zero lambda-lifted `_lam_` closures and zero `lean_apply_*` in all optimized (`*Opt`) functions.
opt_lam_fns = re.findall(r"\b(\w*Opt\w*___lam__\w*)\b", c_src)
assert not opt_lam_fns, f"unexpected lambda-lifted closures in Opt loops: {opt_lam_fns}"

# 2. Shape 2 (`nestedWhileOpt`): outer `while running`, inner `while batch < 64`, inner `for _ in [:200]`
#    and caller must ALL have 0 `lean_alloc_ctor`, 0 `lean_box_uint*`, 0 `lean_apply_*`, and `goto _start;`.
nested_helpers = re.findall(
    r"(static|LEAN_EXPORT)\s+[^\n;{}]*\b(l_\w*nestedWhileOpt\w*___scalar___redArg___(?:sroa|unbox))\s*\([^)]*\)\s*\{", c_src
)
assert len(nested_helpers) >= 2, f"expected >= 2 nestedWhileOpt ___scalar___redArg___(sroa|unbox) helpers, found {nested_helpers}"
has_goto_start = 0
for kind, fn in nested_helpers:
    body = extract_c_fn(c_src, fn, is_static=(kind == "static"))
    for bad in ("lean_alloc_ctor", "lean_box_uint", "lean_apply_"):
        assert bad not in body, f"{fn}: unexpected `{bad}`:\n{body}"
    if "goto _start;" in body:
        has_goto_start += 1
assert has_goto_start >= 2, f"expected >= 2 nestedWhileOpt helpers with `goto _start;`, found {has_goto_start}"

nested_caller = extract_c_fn(c_src, "lean_test_loops_nested_while_opt")
for bad in ("lean_alloc_ctor", "lean_box_uint", "lean_apply_"):
    assert bad not in nested_caller, f"nestedWhileOpt caller: unexpected `{bad}`:\n{nested_caller}"
assert ("___sroa(" in nested_caller or "___unbox(" in nested_caller), f"nestedWhileOpt caller missing ___sroa/___unbox call:\n{nested_caller}"

# 3. Shape 3 (`spinBreakOpt` and `spinBreakMultiOpt`): 0 `lean_alloc_ctor`, 0 `lean_box_uint*`, `goto _start;`.
for caller_name in ("lean_test_loops_spin_break_opt", "lean_test_loops_spin_multi_opt"):
    cbody = extract_c_fn(c_src, caller_name)
    for bad in ("lean_alloc_ctor", "lean_box_uint", "lean_apply_"):
        assert bad not in cbody, f"{caller_name}: unexpected `{bad}`:\n{cbody}"

spin_multi_helpers = re.findall(
    r"(static|LEAN_EXPORT)\s+[^\n;{}]*\b(l_\w*spinBreakMultiOpt\w*___scalar___redArg___(?:sroa|unbox))\s*\([^)]*\)\s*\{", c_src
)
assert len(spin_multi_helpers) == 1, f"expected 1 spinBreakMultiOpt ___scalar___redArg___(sroa|unbox), found {spin_multi_helpers}"
sm_kind, sm_fn = spin_multi_helpers[0]
sm_body = extract_c_fn(c_src, sm_fn, is_static=(sm_kind == "static"))
assert "goto _start;" in sm_body, f"missing goto _start in {sm_fn}"
for bad in ("lean_alloc_ctor", "lean_box_uint", "lean_apply_"):
    assert bad not in sm_body, f"{sm_fn}: unexpected `{bad}`:\n{sm_body}"

# 4. Shape 1 (`probeForOpt`): scalarized `for i in [:8]` loop has 0 `lean_box_uint*`, 0 `lean_apply_*`, `goto _start;`.
probe_helpers = re.findall(
    r"(static|LEAN_EXPORT)\s+[^\n;{}]*\b(l_\w*probeForOpt\w*___scalar___redArg___(?:sroa|unbox))\s*\([^)]*\)\s*\{", c_src
)
assert len(probe_helpers) == 1, f"expected 1 probeForOpt ___scalar___redArg___(sroa|unbox), found {probe_helpers}"
p_kind, p_fn = probe_helpers[0]
p_body = extract_c_fn(c_src, p_fn, is_static=(p_kind == "static"))
assert "goto _start;" in p_body, f"missing goto _start in {p_fn}"
for bad in ("lean_box_uint", "lean_apply_"):
    assert bad not in p_body, f"{p_fn}: unexpected `{bad}`:\n{p_body}"

# 5. Issue #3 (`sliceJpLoopOpt`): `MiniSlice` across non-looping `jp` inside `while` loop must have
#    `LEAN_STACK_CTOR` and 0 `lean_alloc_ctor` / 0 `lean_box_uint*`.
slice_jp_helpers = re.findall(
    r"(static|LEAN_EXPORT)\s+[^\n;{}]*\b(l_\w*sliceJpLoopOpt\w*___scalar___redArg___(?:sroa|unbox))\s*\([^)]*\)\s*\{", c_src
)
assert len(slice_jp_helpers) >= 1, f"expected >= 1 sliceJpLoopOpt ___scalar___redArg___(sroa|unbox), found {slice_jp_helpers}"
for kind, fn in slice_jp_helpers:
    sbody = extract_c_fn(c_src, fn, is_static=(kind == "static"))
    assert "LEAN_STACK_CTOR(" in sbody, f"{fn}: expected LEAN_STACK_CTOR for MiniSlice across jp:\n{sbody}"
    for bad in ("lean_alloc_ctor", "lean_box_uint", "lean_apply_"):
        assert bad not in sbody, f"{fn}: unexpected `{bad}`:\n{sbody}"

# 6. Confirm A/B toggle: `nestedWhileBase` (`compiler.scalarizeLoops := false`) was NOT scalarized.
base_sroa = re.findall(r"(l_\w*nestedWhileBase\w*___scalar(?:___redArg)?___(?:sroa|unbox))", c_src)
assert not base_sroa, f"nestedWhileBase should not be scalarized when option is false: {base_sroa}"
base_lams = re.findall(r"(l_\w*nestedWhileBase\w*___lam__)", c_src)
assert len(base_lams) >= 1, "expected nestedWhileBase (option=false) to retain baseline ___lam__ closures"

# 7. Confirm multi-callee return-SROA tail-forwarding shares a single `_lean_sroa_t_<idx>` typedef.
fwd_types = re.findall(
    r"static\s+void\s+l_multiFwd(?:CalleeA|CalleeB|Caller)___sroa\([^)]*(_lean_sroa_t_\d+)\*\)",
    c_src,
)
assert len(fwd_types) == 3 and len(set(fwd_types)) == 1, (
    f"expected multiFwdCalleeA/B/Caller___sroa to share 1 C struct typedef, got {fwd_types}"
)
PY
