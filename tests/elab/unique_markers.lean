/-!
The contract of an `@[inline]` function reaches the check as a marker that travels with the
function's body. A marker is its name and the value it is about, and the two must stay together:
if the compiler hands the name on by itself (to a join point, as a parameter), nothing can read
the marker where it ends up.

The first program was accepted until the names of two markers were kept from being merged. It
was found by `script/uniqueness/fuzz-actions` with every helper inlined.
-/

set_option compiler.unique.debug true
/- The rejected programs are run, to show the marker that tells. -/
set_option compiler.unique.keepRejected true

@[noinline] def newBuf (n : Nat) : BaseIO (@* ByteArray) :=
  pure ((ByteArray.emptyWithCapacity n).push 0)

@[inline] def setB (b : @* ByteArray) (i : Nat) (v : UInt8) : @* ByteArray :=
  b.set! i v

@[noinline] def letGo (b : @* ByteArray) : BaseIO Unit :=
  discard <| pure b.size

@[noinline] def told (holds : Bool) : IO Unit :=
  unless holds do IO.eprint ""

/-! `b0` is given to `setB` and read afterwards. Three buffer sizes, so that no action is shared. -/
@[inline] def readAfter (args : List String) : IO Unit := do
  match args with
  | ["early"] => return
  | _ => pure ()
  told (args.length == 0 && args.isEmpty)
  letGo (setB (← newBuf 64) 0 1)
  let b0 ← newBuf 65
  if args.isEmpty then
    told (b0.size == 1 && b0.get! 0 == 0)
  let b1 := setB b0 0 1
  letGo (setB (← newBuf 66) 0 1)
  if args.isEmpty then
    told (b1.get! 0 == 0 || b1.size == 2)
  if args.isEmpty then
    told (b0.size == 1)
  told (args.length == 0)

/--
error: `setB` needs `b` unique (`@*`), but in `readAfterHere` the value passed may have another reference
---
error: the result of `setB` is declared unique (`@*`), but in `readAfterHere` it may have another reference
-/
#guard_msgs in
@[noinline] def readAfterHere (args : List String) : IO Unit :=
  readAfter args

/-- info: shared RC uniq:setB/b -/
#guard_msgs in
#eval readAfterHere []

/-! The same lines without the read afterwards: accepted, and no marker prints. -/
@[inline] def noReadAfter (args : List String) : IO Unit := do
  match args with
  | ["early"] => return
  | _ => pure ()
  told (args.length == 0 && args.isEmpty)
  letGo (setB (← newBuf 64) 0 1)
  let b0 ← newBuf 65
  if args.isEmpty then
    told (b0.size == 1 && b0.get! 0 == 0)
  let b1 := setB b0 0 1
  letGo (setB (← newBuf 66) 0 1)
  if args.isEmpty then
    told (b1.get! 0 == 0 || b1.size == 2)
  letGo b1
  told (args.length == 0)

#guard_msgs in
@[noinline] def noReadAfterHere (args : List String) : IO Unit :=
  noReadAfter args

#guard_msgs in
#eval noReadAfterHere []

/-!
A call of `dbgTraceIfShared` that a program makes itself, under a name that is not a marker's, is
an ordinary call. Under a name that cannot be read where the check runs, it is refused: the check
cannot tell it from a marker whose name went astray.
-/
#guard_msgs in
def traced (n : Nat) : BaseIO Nat := do
  let b ← newBuf 8
  let b := dbgTraceIfShared "mine" b
  return (setB b 0 1).size + n

/-- info: 4 -/
#guard_msgs in
#eval traced 3

/--
error: in `tracedUnread`, a `dbgTraceIfShared` call has a name that is not a string literal in this function, so if it is a uniqueness marker its contract cannot be checked; give it a literal name
-/
#guard_msgs in
def tracedUnread (n : Nat) : BaseIO Nat := do
  let b ← newBuf 8
  let b := dbgTraceIfShared (toString n) b
  return (setB b 0 1).size

/-!
A marker's tag is read back by the binder's name. A parameter whose name could be taken for
something else in a tag is tagged by its position instead: one named `result` (the tag of the
function's result), one with a character of the tag's syntax in its name, and one that shares its
name with another parameter. Before, sharing a value passed to a `@*` parameter named `result`
was accepted.
-/
@[noinline] def mkB (n : Nat) : @* ByteArray := (ByteArray.emptyWithCapacity n).push 0

@[inline] def setR (result : @* ByteArray) (v : UInt8) : ByteArray := result.push v

/--
error: `setR` needs `argument 1` unique (`@*`), but in `namedResult` the value passed may have another reference
-/
#guard_msgs in
def namedResult (n : Nat) : Nat :=
  let b := mkB n
  let b1 := setR b 1
  b1.size + b.size

@[inline] def setH («x#1» : @* ByteArray) (v : UInt8) : @* ByteArray := «x#1».push v

/--
error: `setH` needs `argument 1` unique (`@*`), but in `namedWithHash` the value passed may have another reference
---
error: the result of `setH` is declared unique (`@*`), but in `namedWithHash` it may have another reference
-/
#guard_msgs in
def namedWithHash (n : Nat) : Nat :=
  let b := mkB n
  let b1 := setH b 1
  b1.size + b.size

set_option linter.unusedVariables false in
@[inline] def setTwo (b : ByteArray) (b : @* ByteArray) (v : UInt8) : @* ByteArray := b.push v

/--
error: `setTwo` needs `argument 2` unique (`@*`), but in `namedTwice` the value passed may have another reference
---
error: the result of `setTwo` is declared unique (`@*`), but in `namedTwice` it may have another reference
-/
#guard_msgs in
def namedTwice (n : Nat) : Nat :=
  let a := mkB n
  let b := mkB n
  let b1 := setTwo a b 1
  b1.size + b.size

/-!
Inline uniqueness contracts through join points: merging unique and shared branches, nested join
points, aliased join-point arguments, and `@*` results returned through join points must all be
checked rather than skipped.
-/
@[inline] def inlPushJp (b : @* ByteArray) (flag : Bool) : @* ByteArray :=
  let v : UInt8 := if flag then 1 else 2
  b.push v

/--
error: `inlPushJp` needs `b` unique (`@*`), but in `jpNestedInlineBad` the value passed may have another reference
---
error: the result of `inlPushJp` is declared unique (`@*`), but in `jpNestedInlineBad` it may have another reference
-/
#guard_msgs in
def jpNestedInlineBad (f1 f2 : Bool) (n : Nat) : Nat :=
  let b := mkB n
  let r := if f1 then
    let c := if f2 then b else mkB (n + 1)
    inlPushJp c f2
  else
    mkB (n + 2)
  r.size + b.size

/--
info: shared RC uniq:inlPushJp/b
---
info: 3
-/
#guard_msgs in
#eval jpNestedInlineBad true true 4

#guard_msgs in
def jpNestedInlineOk (f1 f2 : Bool) (n : Nat) : Nat :=
  let b := mkB n
  let r := if f1 then
    let c := if f2 then b else mkB (n + 1)
    inlPushJp c f2
  else
    mkB (n + 2)
  r.size

/-- info: 2 -/
#guard_msgs in
#eval jpNestedInlineOk true true 4

/--
error: `inlPushJp` needs `b` unique (`@*`), but in `jpAliasPairBad` the value passed may have another reference
---
error: the result of `inlPushJp` is declared unique (`@*`), but in `jpAliasPairBad` it may have another reference
-/
#guard_msgs in
def jpAliasPairBad (flag : Bool) (n : Nat) : Nat :=
  let b := mkB n
  let (x, y) := if flag then (b, b) else (mkB 1, mkB 2)
  (inlPushJp x flag).size + y.size

/--
info: shared RC uniq:inlPushJp/b
---
info: 3
-/
#guard_msgs in
#eval jpAliasPairBad true 4

/--
error: the result of `inlBadResultJp` is declared unique (`@*`), but in `inlBadResultJp` it may have another reference
-/
#guard_msgs in
@[inline] def inlBadResultJp (flag : Bool) (b : ByteArray) : @* ByteArray :=
  if flag then b else mkB 4

/--
error: the result of `inlBadResultJp` is declared unique (`@*`), but in `jpBadResultCaller` it may have another reference
-/
#guard_msgs in
def jpBadResultCaller (flag : Bool) (n : Nat) : Nat :=
  let b := mkB n
  let r := inlBadResultJp flag b
  (r.push 1).size + b.size

/--
info: shared RC uniq:inlBadResultJp/result
---
info: 3
-/
#guard_msgs in
#eval jpBadResultCaller true 4
