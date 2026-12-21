export LEAN_BACKTRACE=0
TEST_LEAN_ARGS+=(-Dcompiler.secret.emitManifest=true)
TEST_LEANC_ARGS+=(-DLEAN_EXPORTING)
if [[ "$(uname -s)" == "Darwin" ]]; then
  TEST_LEANC_ARGS+=(-Wl,-export_dynamic)
else
  TEST_LEANC_ARGS+=(-rdynamic)
fi


