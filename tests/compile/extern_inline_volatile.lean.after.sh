#!/usr/bin/env bash
set -euo pipefail

C_FILE="extern_inline_volatile.lean.c"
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

body = extract_c_fn(c_src, "l_testVolatileOps")

# 1. Direct volatile loads and stores for 8/16/32/64 bits
for bits in (8, 16, 32, 64):
    load_pat = f"*(volatile uint{bits}_t *)(uintptr_t)"
    assert load_pat in body, f"missing inline volatile load{bits} in l_testVolatileOps:\n{body}"
    store_pat = re.compile(rf"\*\(volatile uint{bits}_t \*\)\(uintptr_t\)[^=;]+ = [^;]+;")
    assert store_pat.search(body), f"missing inline volatile store{bits} in l_testVolatileOps:\n{body}"

# 2. Inline arch-conditional fence and cpuPause asm barriers
for snippet in (
    "#if defined(__x86_64__) || defined(_M_X64)",
    '__asm__ __volatile__("mfence" ::: "memory");',
    "#elif defined(__aarch64__) || defined(_M_ARM64)",
    '__asm__ __volatile__("dmb sy" ::: "memory");',
    '__asm__ __volatile__("pause" ::: "memory");',
    '__asm__ __volatile__("yield" ::: "memory");',
    '__asm__ __volatile__("" ::: "memory");',
):
    assert snippet in body, f"missing inline asm snippet {snippet!r} in l_testVolatileOps:\n{body}"

# 3. Custom @[extern_inline] expression & statement templates expanded inline
assert "uint64_t _t =" in body, f"missing inlineMulAdd statement template:\n{body}"

# 4. ZERO cross-TU / external calls to Volatile_* or lean_volatile_* or inline* helpers
for forbidden in (
    "l_Volatile_load",
    "l_Volatile_store",
    "l_Volatile_fence",
    "l_Volatile_cpuPause",
    "lean_volatile_fence",
    "lean_volatile_cpu_pause",
    "l_inlineAdd",
    "l_inlineMulAdd",
    "l_inlineCompilerBarrier",
):
    assert forbidden not in body, f"unexpected external call {forbidden!r} in l_testVolatileOps:\n{body}"

# 5. ZERO spurious forward declarations for inline-only Volatile / @[extern_inline] symbols
for forbidden_decl in (
    "l_Volatile_load8(",
    "l_Volatile_store8(",
    "l_Volatile_fence(",
    "l_Volatile_cpuPause(",
    "l_inlineAdd(",
    "l_inlineMulAdd(",
    "l_inlineCompilerBarrier(",
):
    assert forbidden_decl not in c_src, f"unexpected forward decl {forbidden_decl!r} in generated C"
PY
