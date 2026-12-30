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
    assert "lean_alloc_ctor" not in body, f"{fn}: unexpected lean_alloc_ctor:\n{body}"
    assert "lean_alloc_small" not in body, f"{fn}: unexpected lean_alloc_small:\n{body}"
    assert "l_MutByteSlice_raw" not in body, f"{fn}: non-inlined rawLoad/rawStore:\n{body}"
    assert "l_DmaBuf_fromPa(" not in body, f"{fn}: non-inlined DmaBuf.fromPa:\n{body}"
    assert "l_DmaBuf_pa(" not in body, f"{fn}: non-inlined DmaBuf.pa:\n{body}"
    assert "l_DmaBuf_intoPa(" not in body, f"{fn}: non-inlined DmaBuf.intoPa:\n{body}"
    assert "memset(" not in body and "memcpy(" not in body, f"{fn}: unexpected libc call:\n{body}"

all_ops = extract_c_fn(c_src, "l_testAllOps")
for builtin in ["__builtin_bswap16", "__builtin_bswap32", "__builtin_bswap64"]:
    assert builtin in all_ops, f"l_testAllOps: missing {builtin}:\n{all_ops}"

print("mut_byte_slice_dmabuf.lean C-IR audit passed!")
PY
