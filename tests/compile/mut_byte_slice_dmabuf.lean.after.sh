#!/usr/bin/env bash
set -euo pipefail

C_FILE="mut_byte_slice_dmabuf.lean.c"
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

zero_alloc_fns = [
    "l_rewritePacket",
    "lean_test_mbs_swap_tx",
    "lean_test_mbs_refill_rx",
    "lean_test_mbs_rx_tx_step",
    "lean_test_mbs_rx_tx_loop",
    "l_testAllOps",
]

for fn in zero_alloc_fns:
    body = extract_c_fn(c_src, fn)
    unbox_name = f"{fn}___unbox"
    bodies = [body]
    if f"{unbox_name}(" in c_src:
        bodies.append(extract_c_fn(c_src, unbox_name))
    for b in bodies:
        assert "lean_alloc_ctor" not in b, f"{fn}: unexpected lean_alloc_ctor:\n{b}"
        assert "lean_alloc_small" not in b, f"{fn}: unexpected lean_alloc_small:\n{b}"
        assert "l_MutByteSlice_raw" not in b, f"{fn}: non-inlined rawLoad/rawStore:\n{b}"
        assert "l_DmaBuf_fromPa(" not in b, f"{fn}: non-inlined DmaBuf.fromPa:\n{b}"
        assert "l_DmaBuf_pa(" not in b, f"{fn}: non-inlined DmaBuf.pa:\n{b}"
        assert "l_DmaBuf_intoPa(" not in b, f"{fn}: non-inlined DmaBuf.intoPa:\n{b}"
        assert "memset(" not in b and "memcpy(" not in b, f"{fn}: unexpected libc call:\n{b}"

all_ops = extract_c_fn(c_src, "l_testAllOps___unbox") if "l_testAllOps___unbox(" in c_src else extract_c_fn(c_src, "l_testAllOps")
for builtin in ["__builtin_bswap16", "__builtin_bswap32", "__builtin_bswap64"]:
    assert builtin in all_ops, f"l_testAllOps: missing {builtin}:\n{all_ops}"

print("mut_byte_slice_dmabuf.lean C-IR audit passed!")
PY
