#!/usr/bin/env bash
set -euo pipefail

# Native multi-module regression test for init elision (REVIEW-ergonomics-v5 blockers 1 & 2):
# - j5: `module` whose only runtime init is `initialize <action>` (registry.modify)
# - j4: `module` whose only runtime init is `initialize IO.eprintln`
# - j1: `public meta import N` + direct `import N` must still call runtime_initialize_N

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
  (cd "$dir" && LEAN_PATH="$LIBDIR:." "$LEAN" --root=. -o "$m.olean" -i "$m.ilean" --c="$m.c" -Dcompiler.postponeCompile=false "$m.lean")
}

# 1. j5: initialize registry.modify
mkdir -p "$TMPD/j5"
cat > "$TMPD/j5/Reg.lean" << 'EOF'
module
public initialize registry : IO.Ref (Array String) ← IO.mkRef #[]
EOF
cat > "$TMPD/j5/Plugin.lean" << 'EOF'
module
import Reg
initialize registry.modify (·.push "plugin")
EOF
cat > "$TMPD/j5/Main.lean" << 'EOF'
module
import Reg
import Plugin
public def main : IO Unit := do IO.println s!"{← registry.get}"
EOF
compile_mod "$TMPD/j5" Reg
compile_mod "$TMPD/j5" Plugin
compile_mod "$TMPD/j5" Main
"$LEANC" -O2 "$TMPD/j5/Reg.c" "$TMPD/j5/Plugin.c" "$TMPD/j5/Main.c" -o "$TMPD/j5/app"
OUT="$("$TMPD/j5/app")"
[[ "$OUT" == "#[plugin]" ]] || { echo "j5 mismatch: got '$OUT'"; exit 1; }

# 2. j4: initialize IO.eprintln
mkdir -p "$TMPD/j4"
cat > "$TMPD/j4/A.lean" << 'EOF'
module
initialize IO.eprintln "action A"
EOF
cat > "$TMPD/j4/B.lean" << 'EOF'
module
public def bval : Nat := 2097132
EOF
cat > "$TMPD/j4/Main.lean" << 'EOF'
module
import A
import B
public def main : IO Unit := do IO.println s!"{bval}"
EOF
compile_mod "$TMPD/j4" A
compile_mod "$TMPD/j4" B
compile_mod "$TMPD/j4" Main
"$LEANC" -O2 "$TMPD/j4/A.c" "$TMPD/j4/B.c" "$TMPD/j4/Main.c" -o "$TMPD/j4/app"
OUT="$("$TMPD/j4/app" 2>&1)"
EXPECTED=$'action A\n2097132'
[[ "$OUT" == "$EXPECTED" ]] || { echo "j4 mismatch: got '$OUT'"; exit 1; }

# 3. j1: public meta import N + direct import N
mkdir -p "$TMPD/j1"
cat > "$TMPD/j1/N.lean" << 'EOF'
module
public initialize nref : IO.Ref Nat ← IO.mkRef 42
@[noinline] public def ntab : Array String := #["a", "b"].map (· ++ "!")
EOF
cat > "$TMPD/j1/Mid.lean" << 'EOF'
module
public meta import N
public initialize mref : IO.Ref Nat ← IO.mkRef 7
EOF
cat > "$TMPD/j1/Main.lean" << 'EOF'
module
import Mid
import N
public def main : IO Unit := do
  IO.println s!"{← mref.get}"
  IO.println s!"{← nref.get} {ntab}"
EOF
compile_mod "$TMPD/j1" N
compile_mod "$TMPD/j1" Mid
compile_mod "$TMPD/j1" Main
"$LEANC" -O2 "$TMPD/j1/N.c" "$TMPD/j1/Mid.c" "$TMPD/j1/Main.c" -o "$TMPD/j1/app"
OUT="$("$TMPD/j1/app")"
EXPECTED=$'7\n42 #[a!, b!]'
[[ "$OUT" == "$EXPECTED" ]] || { echo "j1 mismatch: got '$OUT'"; exit 1; }

echo "init_elision_modules.sh: PASS"
