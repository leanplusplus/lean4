#!/usr/bin/env bash
set -euo pipefail

C_FILE="byte_span.lean.c"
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

# 1. All unboxed ByteSpan decoders & scalar callers must have 0 heap ctors and 0 boxed scalars.
unboxed_decoders = [
    "l_decodePacketHeader___unbox",
    "l_splitFrame___unbox",
    "l_readAllCursors___unbox",
    "l_readAllAtCursors___unbox",
    "l_sumLe32Loop",
    "l_decodeTlvLoop___unbox",
    "l_spanEqCheck",
]

for fn in unboxed_decoders:
    body = extract_c_fn(c_src, fn)
    for bad in ("lean_alloc_ctor", "lean_box_usize", "lean_box_uint32", "lean_box_uint64", "lean_apply_"):
        assert bad not in body, f"{fn}: unexpected `{bad}` in emitted C IR:\n{body}"

# 2. Zero lambda-lifted closures in any of the loop decoders.
for stem in ("sumLe32Loop", "decodeTlvLoop", "spanEqCheck"):
    lams = re.findall(rf"\b\w*{stem}\w*___lam__\w*\b", c_src)
    assert not lams, f"{stem}: unexpected lambda-lifted closures: {lams}"

# 3. Every scalarized loop helper (`sumLe32Loop`, `decodeTlvLoop`, `spanEqCheck` / `ByteSpan.eqBytes`)
#    must compile to a flat `goto _start;` loop with 0 `lean_alloc_ctor` and 0 `lean_box_usize`/`lean_box_uint*`.
for stem in ("sumLe32Loop", "decodeTlvLoop", "spanEqCheck"):
    helpers = re.findall(
        rf"(static|LEAN_EXPORT)\s+[^\n;{{}}]*\b(l_\w*{stem}\w*___scalar___redArg___(?:sroa|unbox))\s*\([^)]*\)\s*\{{",
        c_src,
    )
    assert len(helpers) >= 1, f"{stem}: expected >= 1 ___scalar___redArg___(sroa|unbox) helper, found {helpers}"
    for kind, hfn in helpers:
        hbody = extract_c_fn(c_src, hfn, is_static=(kind == "static"))
        assert "goto _start;" in hbody, f"{hfn}: missing `goto _start;`:\n{hbody}"
        for bad in ("lean_alloc_ctor", "lean_box_usize", "lean_box_uint32", "lean_box_uint64", "lean_apply_"):
            assert bad not in hbody, f"{hfn}: unexpected `{bad}` in loop body:\n{hbody}"

print("byte_span.lean C-IR zero-alloc audit passed!")
PY
