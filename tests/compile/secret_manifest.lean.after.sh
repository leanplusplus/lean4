#!/usr/bin/env bash
set -euo pipefail

# Only runs after the compile pass (not interpret-only).
if [[ ! -f "secret_manifest.lean.c" ]]; then
  exit 0
fi

manifest="secret_manifest.lean.secret.json"
if [[ ! -f "$manifest" ]]; then
  echo "ERROR: expected compiler-emitted manifest '$manifest'" >&2
  exit 1
fi

python3 - "$manifest" << 'PY'
import json, sys
with open(sys.argv[1]) as f:
    doc = json.load(f)
assert doc["isa"] == "auto", f"unexpected isa: {doc['isa']}"
by_sym = {s["symbol"]: s for s in doc["symbols"]}
assert "l_mkFe" not in by_sym, "non-secret mkFe must not appear in manifest"
assert "main" not in by_sym and "_lean_main" not in by_sym, "main must not appear in manifest"
for sym, spec in by_sym.items():
    assert not sym.endswith("_boxed"), f"boxed wrapper {sym} must not appear in manifest"
    for sh in spec["objShapes"]:
        assert list(sh.keys()) == ["reg"], f"unsupported objShape keys in {sym}: {sh}"
expected = {
    "l_carryOf": (["arg0", "arg1", "arg2"], [], [], 0),
    "l_feAddInPlace": ([], [], ["arg0", "arg1"], 0),
    "l_feSelectInPlace": (["arg0"], [], ["arg1", "arg2"], 0),
    "l_feCtEq": ([], [], ["arg0", "arg1"], 0),
    "silo_fe_consume_wipe": ([], [], ["arg0"], 32),
    "silo_pub_mix_wipe": ([], ["arg0", "arg1"], ["arg2"], 32),
    "silo_consume_two": ([], [], ["arg0", "arg1"], 32),
    "silo_add_consume_first": ([], [], ["arg0", "arg1"], 32),
    "silo_ct_select_word": (["arg0", "arg1", "arg2"], [], [], 0),
}
assert set(by_sym.keys()) == set(expected.keys()), f"symbol mismatch: {sorted(by_sym.keys())} vs {sorted(expected.keys())}"
for sym, (sec, pub, obj, wipe) in expected.items():
    s = by_sym[sym]
    assert s["secretRegs"] == sec, f"{sym} secretRegs: {s['secretRegs']} != {sec}"
    assert s["pubRegs"] == pub, f"{sym} pubRegs: {s['pubRegs']} != {pub}"
    assert [o["reg"] for o in s["objShapes"]] == obj, f"{sym} objShapes: {s['objShapes']} != {obj}"
    assert s["expectWipeBytes"] == wipe, f"{sym} expectWipeBytes: {s['expectWipeBytes']} != {wipe}"
    assert s["tier"] == "fast" and s["expectClean"] is True
PY

bincheck="${LEAN_BINCHECK:-$(command -v lean-bincheck || true)}"
if [[ -n "$bincheck" && -x "$bincheck" && -f "secret_manifest.lean.out" ]]; then
  "$bincheck" audit --manifest "$manifest" --binary "secret_manifest.lean.out" --strict
fi
