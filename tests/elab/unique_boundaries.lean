/-!
Uniqueness annotations at the edges of what the check follows: tasks, references, `unsafeCast`,
`implemented_by` and `export`. Nothing unique crosses a task or a reference, because the
functions that move a value across promise nothing about it.
-/

@[noinline] def put (b : @* ByteArray) (x : UInt8) : @* ByteArray :=
  b.push x

@[noinline] def mkB (n : Nat) : @* ByteArray :=
  (ByteArray.emptyWithCapacity n).push 0

/-!
A value that comes back from a task. At run time it is never exclusive either: the runtime does
not update an object in place once another thread may see it.
-/
/--
error: `put` needs `b` unique (`@*`), but in `fromTask` the value passed may have another reference
-/
#guard_msgs in
def fromTask (n : Nat) : Nat :=
  let t := Task.spawn fun _ => mkB n
  (put t.get 1).size

/-! A value captured by a task has escaped into the closure. -/
/--
error: `put` needs `b` unique (`@*`), but in `intoTask` the value passed may have another reference
-/
#guard_msgs in
def intoTask (n : Nat) : Nat :=
  let b := mkB n
  let t := Task.spawn fun _ => (put b 1).size
  t.get

/-! A value read out of a reference is also held by the reference. -/
/--
error: `put` needs `b` unique (`@*`), but in `fromRef` the value passed may have another reference
-/
#guard_msgs in
def fromRef (n : Nat) : IO Nat := do
  let r ← IO.mkRef (mkB n)
  let b ← r.get
  return (put b 1).size

/-!
Swapped out of a reference, the value has one holder when the program runs, but `swap` has no
contract that says so. This is rejected, and it is a limit: a reference cannot hold a unique
value and give it back. `compiler.unique.keepRejected` lets the rejected definition run.
-/
/--
error: `put` needs `b` unique (`@*`), but in `swapRef` the value passed may have another reference
-/
#guard_msgs in
set_option compiler.unique.keepRejected true in
def swapRef (n : Nat) : IO Nat := do
  let r ← IO.mkRef (mkB n)
  let b ← r.swap ByteArray.empty
  return (put b 1).size

/-- info: 2 -/
#guard_msgs in
#eval swapRef 2

/--
error: `put` needs `b` unique (`@*`), but in `modifyRef` the value passed may have another reference
-/
#guard_msgs in
def modifyRef (n : Nat) : IO Nat := do
  let r ← IO.mkRef (mkB n)
  r.modify (put · 1)
  return (← r.get).size

/-! `unsafeCast` is a function like any other: what it is given has escaped. -/
/--
error: `put` needs `b` unique (`@*`), but in `castIt` the value passed may have another reference
-/
#guard_msgs in
unsafe def castIt (n : Nat) : Nat :=
  let b := mkB n
  let c : ByteArray := unsafeCast b
  (put b 1).size + c.size

/-!
`implemented_by` asks for the same type, marks included, so the function that runs is judged
against the contract its callers rely on.
-/
def slowId (b : ByteArray) : ByteArray := b

/--
error: Invalid `implemented_by` argument `slowId`: `slowId` and `fastId` do not have the same uniqueness marks (`@*`, `@*?`) in their signatures
-/
#guard_msgs in
@[implemented_by slowId] def fastId (b : @* ByteArray) : @* ByteArray := b

def sameId (b : @* ByteArray) : @* ByteArray := b

@[implemented_by sameId] def fastId' (b : @* ByteArray) : @* ByteArray := b

def viaImpl (n : Nat) : Nat :=
  (put (fastId' (mkB n)) 2).size

/-- info: 2 -/
#guard_msgs in
#eval viaImpl 2

/-!
An always-inlined function is checked where it is used, not on its own. One that is exported can
be called by code Lean did not compile, so its own copy is judged as well.
-/
/--
error: `put` needs `b` unique (`@*`), but in `exportedPlain` the value passed may have another reference
-/
#guard_msgs in
@[inline, export unique_test_exported_plain] def exportedPlain (b : ByteArray) : ByteArray :=
  put b 1

#guard_msgs in
@[inline, export unique_test_exported_marked] def exportedMarked (b : @* ByteArray) : @* ByteArray :=
  put b 1

#guard_msgs in
@[inline] def notExported (b : ByteArray) : ByteArray :=
  put b 1
