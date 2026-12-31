/-! `compiler.unique.keepRejected` (fuzzers, tests): a rejected definition is still compiled and runs. -/
set_option compiler.unique.keepRejected true

@[noinline] def put (b : @* ByteArray) (x : UInt8) : @* ByteArray :=
  b.push x

@[noinline] def mkB (n : Nat) : @* ByteArray :=
  (ByteArray.emptyWithCapacity 8).push n.toUInt8

/--
error: `put` needs `b` unique (`@*`), but in `keep` the value passed may have another reference
-/
#guard_msgs in
def keep (n : Nat) : Nat :=
  let b := mkB n
  (put b 1).size + b.size

/-- info: 3 -/
#guard_msgs in
#eval keep 2
