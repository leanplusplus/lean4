TMPD="$(mktemp -d)"
trap 'rm -rf "$TMPD"' EXIT
mkdir -p "$TMPD/Lean/Compiler/LCNF/Verification"
LIB="$(lean --print-libdir)"

LEAN_PATH="$TMPD:$LIB" run lean --root="$SRC_DIR" -DwarningAsError=true \
  "$SRC_DIR/Lean/Compiler/LCNF/Verification/ImpureSemantics.lean" \
  -o "$TMPD/Lean/Compiler/LCNF/Verification/ImpureSemantics.olean"

LEAN_PATH="$TMPD:$LIB" run lean --root="$SRC_DIR" -DwarningAsError=true \
  "$SRC_DIR/Lean/Compiler/LCNF/Verification/OwnershipCore.lean" \
  -o "$TMPD/Lean/Compiler/LCNF/Verification/OwnershipCore.olean"

LEAN_PATH="$TMPD:$LIB" run lean --root="$SRC_DIR" -DwarningAsError=true \
  "$SRC_DIR/Lean/Compiler/LCNF/Verification/OwnershipSoundness.lean" \
  -o "$TMPD/Lean/Compiler/LCNF/Verification/OwnershipSoundness.olean"

LEAN_PATH="$TMPD:$LIB" run lean --root="$SRC_DIR" -DwarningAsError=true \
  "$SRC_DIR/Lean/Compiler/LCNF/Verification/StackAllocSoundness.lean" \
  -o "$TMPD/Lean/Compiler/LCNF/Verification/StackAllocSoundness.olean"

LEAN_PATH="$TMPD:$LIB" run lean --root="$SRC_DIR" -DwarningAsError=true \
  "$SRC_DIR/Lean/Compiler/LCNF/Verification/SecretZeroizeSoundness.lean" \
  -o "$TMPD/Lean/Compiler/LCNF/Verification/SecretZeroizeSoundness.olean"
