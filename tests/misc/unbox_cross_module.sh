#!/usr/bin/env bash
set -euo pipefail

# Native multi-module regression test for Bug 4.1 (`unbox_cross_module`):
# 1. ModA defines `mkPair` with `set_option compiler.unboxScalars true in`, compiled with
#    `-Dcompiler.unboxScalars=false`; ModB imports ModA (both with default and with
#    `-Dcompiler.unboxScalars=false`) and links + runs cleanly.
# 2. ModC defines `mkPairC` under default `compiler.unboxScalars=true` followed by
#    `set_option compiler.unboxScalars false`; ModD imports ModC and links + runs cleanly.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
if [[ -n "${BUILD_DIR:-}" ]]; then
  LEAN="${LEAN:-$BUILD_DIR/bin/lean}"
  LEANC="${LEANC:-$BUILD_DIR/bin/leanc}"
else
  LEAN="${LEAN:-$ROOT/build/release/stage1/bin/lean}"
  LEANC="${LEANC:-$ROOT/build/release/stage1/bin/leanc}"
fi
LIBDIR="$("$LEAN" --print-libdir)"

TMPD="$(mktemp -d)"
trap 'rm -rf "$TMPD"' EXIT

compile_mod() {
  local dir="$1" m="$2"
  shift 2
  (cd "$dir" && LEAN_PATH="$LIBDIR:." "$LEAN" --root=. -o "$m.olean" -i "$m.ilean" --c="$m.c" -Dcompiler.postponeCompile=false "$@" "$m.lean")
}

# Case 1: ModA compiled with -Dcompiler.unboxScalars=false, per-def override true;
#         ModB compiled with default compiler.unboxScalars=true (calls l_mkPair___unbox)
mkdir -p "$TMPD/ab_default"
cat > "$TMPD/ab_default/ModA.lean" << 'EOF'
set_option compiler.unboxScalars true in
@[noinline] def mkPair (n : UInt64) : UInt64 × UInt32 :=
  if n == 0 then (0, 0) else (n * 3, n.toUInt32 + 1)
EOF
cat > "$TMPD/ab_default/ModB.lean" << 'EOF'
import ModA
@[noinline] def useB (n : UInt64) : UInt64 :=
  let (a, b) := mkPair n
  a + b.toUInt64
def main : IO Unit := do
  IO.println (useB 5)
  IO.println (useB 0)
EOF
compile_mod "$TMPD/ab_default" ModA -Dcompiler.unboxScalars=false
compile_mod "$TMPD/ab_default" ModB
"$LEANC" -O2 "$TMPD/ab_default/ModA.c" "$TMPD/ab_default/ModB.c" -o "$TMPD/ab_default/app"
OUT="$("$TMPD/ab_default/app")"
EXPECTED=$'21\n0'
[[ "$OUT" == "$EXPECTED" ]] || { echo "ab_default mismatch: got '$OUT'"; exit 1; }

# Case 2: Both ModA and ModB compiled with -Dcompiler.unboxScalars=false
mkdir -p "$TMPD/ab_off"
cp "$TMPD/ab_default/ModA.lean" "$TMPD/ab_default/ModB.lean" "$TMPD/ab_off/"
compile_mod "$TMPD/ab_off" ModA -Dcompiler.unboxScalars=false
compile_mod "$TMPD/ab_off" ModB -Dcompiler.unboxScalars=false
"$LEANC" -O2 "$TMPD/ab_off/ModA.c" "$TMPD/ab_off/ModB.c" -o "$TMPD/ab_off/app"
OUT="$("$TMPD/ab_off/app")"
[[ "$OUT" == "$EXPECTED" ]] || { echo "ab_off mismatch: got '$OUT'"; exit 1; }

# Case 3: ModC sets `set_option compiler.unboxScalars false` AFTER defining mkPairC
mkdir -p "$TMPD/cd"
cat > "$TMPD/cd/ModC.lean" << 'EOF'
@[noinline] def mkPairC (n : UInt64) : UInt64 × UInt32 :=
  if n == 0 then (0, 0) else (n * 3, n.toUInt32 + 1)

set_option compiler.unboxScalars false
EOF
cat > "$TMPD/cd/ModD.lean" << 'EOF'
import ModC
@[noinline] def useD (n : UInt64) : UInt64 :=
  let (a, b) := mkPairC n
  a + b.toUInt64
def main : IO Unit := do
  IO.println (useD 5)
  IO.println (useD 0)
EOF
compile_mod "$TMPD/cd" ModC
compile_mod "$TMPD/cd" ModD
"$LEANC" -O2 "$TMPD/cd/ModC.c" "$TMPD/cd/ModD.c" -o "$TMPD/cd/app"
OUT="$("$TMPD/cd/app")"
[[ "$OUT" == "$EXPECTED" ]] || { echo "cd mismatch: got '$OUT'"; exit 1; }

echo "unbox_cross_module.sh: PASS"
