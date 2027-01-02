#!/usr/bin/env bash
set -euo pipefail

C_FILE="secret_container_and_fixedarray.lean.c"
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

for fn in ["l_dropPair", "l_dropOpt", "l_dropArr"]:
    body = extract_c_fn(c_src, fn)
    assert "lean_wipe_release_ctor(" in body, f"{fn}: missing lean_wipe_release_ctor:\n{body}"

for fn in ["l_faMultiSecret", "l_faSingleSecret"]:
    body = extract_c_fn(c_src, fn)
    assert "_fa_" not in body, f"{fn}: secret FixedArray must not be stack-lowered:\n{body}"

print("secret_container_and_fixedarray.lean C-IR audit passed!")
PY
