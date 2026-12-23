/-!
Compile-time checks for unique `@*` ownership transfer across `Task.spawnUnique`,
`BaseIO.asTaskUnique`, and `IO.asTaskUnique`.
-/

@[noinline] def put (b : @* ByteArray) (x : UInt8) : @* ByteArray :=
  b.push x

@[noinline] def mkB (n : Nat) : @* ByteArray :=
  (ByteArray.emptyWithCapacity n).push 0

@[noinline] def mkRows (n : Nat) : @* Array (@* ByteArray) :=
  (Array.emptyWithCapacity n).push (mkB n) |>.push (mkB n)

/-! ## Positive patterns: unique `@*` transfer succeeds with zero errors -/

/-! Inline lambda receives `@*` payload and calls `@*`-requiring `put`. -/
#guard_msgs in
def spawnInline (b : @* ByteArray) : Task Nat :=
  Task.spawnUnique b fun b =>
    let b := put b 1
    let b := put b 2
    b.size

/-! Named `@*` worker passed directly to `Task.spawnUnique`. -/
@[noinline] def worker (b : @* ByteArray) : Nat :=
  (put b 7).size

#guard_msgs in
def spawnNamed (b : @* ByteArray) : Task Nat :=
  Task.spawnUnique b worker

/-! Closure captures a shared variable while uniquely transferring `b`. -/
#guard_msgs in
def spawnWithCapture (shared : ByteArray) (b : @* ByteArray) : Task Nat :=
  Task.spawnUnique b fun b =>
    let b := put b 1
    b.size + shared.size

/-! Nested `@*` container (`@* Array (@* ByteArray)`) preserves inner uniqueness across transfer. -/
#guard_msgs in
def spawnNested (xs : @* Array (@* ByteArray)) : Task Nat :=
  Task.spawnUnique xs fun xs =>
    let xs := xs.modify 0 (put · 9)
    xs.size

/-! Fresh allocation transferred without requiring `@*` on the outer signature. -/
#guard_msgs in
def spawnFresh (n : Nat) : Task Nat :=
  let b := (ByteArray.emptyWithCapacity n).push 1
  Task.spawnUnique b fun b => (put b 2).size

/-! Nested `Task.spawnUnique` chaining a unique buffer through two tasks. -/
#guard_msgs in
def spawnChained (b : @* ByteArray) : Task Nat :=
  Task.spawnUnique b fun b =>
    let b := put b 1
    let t2 := Task.spawnUnique b fun b => (put b 2).size
    t2.get

/-! `BaseIO.asTaskUnique` and `IO.asTaskUnique` transfer `@*` buffers cleanly. -/
#guard_msgs in
def baseIOTransfer (b : @* ByteArray) : BaseIO (Task Nat) :=
  BaseIO.asTaskUnique b fun b => do
    let b := put b 3
    return b.size

#guard_msgs in
def ioTransfer (b : @* ByteArray) : BaseIO (Task (Except IO.Error Nat)) :=
  IO.asTaskUnique b fun b => do
    let b := put b 4
    return b.size

/-! Round-trip `UniqueTask.spawn` + `UniqueTask.take` preserves `@*` across worker and back! -/
#guard_msgs in
def uniqueTaskRoundTrip (b : @* ByteArray) : @* ByteArray :=
  let t := UniqueTask.spawn b fun b => put b 1
  let b := t.take
  let t2 := UniqueTask.spawn b fun b => put b 2
  put t2.take 3

/-! Round-trip returning a pair `(@* ByteArray) × Nat` preserves inner `@*`. -/
#guard_msgs in
def uniqueTaskPairRoundTrip (b : @* ByteArray) : @* ByteArray × Nat :=
  let t := UniqueTask.spawn b fun b =>
    let b := put b 1
    (b, b.size)
  let (b, n) := t.take
  (put b 2, n)

/-! Double `UniqueTask.take` on the same task is rejected at compile time. -/
/--
error: `UniqueTask.take` needs `t` unique (`@*`), but in `badDoubleTake` the value passed may have another reference

Note: `UniqueTask.take` is named 2 times in this declaration, and the compiled code does not say which of them this is. The first is shown. The value passed is `t`.
-/
#guard_msgs in
def badDoubleTake (b : @* ByteArray) : Nat :=
  let t := UniqueTask.spawn b fun b => put b 1
  let b1 := t.take
  let b2 := t.take
  b1.size + (put b2 2).size

/-! Returning an aliased pair `(b, b)` from `UniqueTask.spawn` cannot be claimed `@*` after `take`. -/
/--
error: `put` needs `b` unique (`@*`), but in `badAliasedRoundTrip` the value passed may have another reference
-/
#guard_msgs in
def badAliasedRoundTrip (b : @* ByteArray) : ByteArray × ByteArray :=
  let t := UniqueTask.spawn b fun b => (b, b)
  let (b1, b2) := t.take
  (put b1 1, b2)

/-! ## Negative patterns: sender-side aliasing or post-spawn use is rejected -/

/-! Post-spawn use of transferred `@*` value on the sender thread is rejected. -/
/--
error: `Task.spawnUnique` needs `arg` unique (`@*`), but in `badPostSpawnUse` the value passed may have another reference
-/
#guard_msgs in
def badPostSpawnUse (b : @* ByteArray) : Nat :=
  let t := Task.spawnUnique b fun b => (put b 1).size
  t.get + b.size

/-! Post-spawn use after `BaseIO.asTaskUnique` is rejected. -/
/--
error: `BaseIO.asTaskUnique` needs `arg` unique (`@*`), but in `badBaseIOPostUse` the value passed may have another reference
-/
#guard_msgs in
def badBaseIOPostUse (b : @* ByteArray) : BaseIO Nat := do
  let t ← BaseIO.asTaskUnique b fun b => pure (put b 1).size
  return t.get + b.size

/-! Post-spawn use of a fresh local buffer after `Task.spawnUnique` is rejected. -/
/--
error: `Task.spawnUnique` needs `arg` unique (`@*`), but in `badFreshPostUse` the value passed may have another reference
-/
#guard_msgs in
def badFreshPostUse (n : Nat) : Nat :=
  let b := (ByteArray.emptyWithCapacity n).push 1
  let t := Task.spawnUnique b fun b => (b.push 2).size
  t.get + b.size

/-! Shared (non-`@*`) parameter cannot be uniquely transferred. -/
/--
error: `Task.spawnUnique` needs `arg` unique (`@*`), but in `badSharedArg` the value passed may have another reference
-/
#guard_msgs in
def badSharedArg (b : ByteArray) : Task Nat :=
  Task.spawnUnique b fun b => (put b 1).size

/-! Value both transferred as `arg` and captured in `fn` is rejected. -/
/--
error: `Task.spawnUnique` needs `arg` unique (`@*`), but in `badMoveAndCapture` the value passed may have another reference
-/
#guard_msgs in
def badMoveAndCapture (b : @* ByteArray) : Task Nat :=
  Task.spawnUnique b fun x => x.size + b.size

/-! Another `@*` variable captured in `fn` (not transferred as `arg`) cannot be used as `@*` inside `fn`. -/
/--
error: `put` needs `b` unique (`@*`), but in `badCaptureOtherUnique` the value passed may have another reference

Note: `put` is named 2 times in this declaration, and the compiled code does not say which of them this is. The first is shown. The value passed is `other`.
-/
#guard_msgs in
def badCaptureOtherUnique (b : @* ByteArray) (other : @* ByteArray) : Task Nat :=
  Task.spawnUnique b fun b => (put b 1).size + (put other 2).size

/-! Named worker expecting `@* Array (@* ByteArray)` rejects an array with shared elements. -/
@[noinline] def deepWorker (xs : @* Array (@* ByteArray)) : Nat :=
  (xs.modify 0 (put · 1)).size

/--
error: `Task.spawnUnique` needs `arg` unique (`@*`), but in `badDeepWorker` the value passed may have another reference
-/
#guard_msgs in
def badDeepWorker (shared : ByteArray) : Task Nat :=
  let xs : @* Array ByteArray := (Array.emptyWithCapacity 2).push shared
  Task.spawnUnique xs deepWorker
