/-!
Where a uniqueness error is reported. The compiled code the check reads has no source positions,
so the position is that of the place where the declaration names the function the error is about.
Where it names it nowhere, the error is at the declaration.
-/

@[noinline] def put (b : @* ByteArray) (x : UInt8) : @* ByteArray :=
  b.push x

@[noinline] def ByteArray.put1 (b : @* ByteArray) : @* ByteArray :=
  b.push 1

/-! A call written once: the error is at the function's name in that call. -/
/--
@ +3:3...6
error: `put` needs `b` unique (`@*`), but in `held` the value passed may have another reference
-/
#guard_msgs (positions := true) in
def held (b : ByteArray) : Nat :=
  let n := b.size
  (put b 1).size + n + b.size

/-! Dot notation. -/
/--
@ +2:4...8
error: `ByteArray.put1` needs `b` unique (`@*`), but in `heldDot` the value passed may have another reference
-/
#guard_msgs (positions := true) in
def heldDot (b : ByteArray) : Nat :=
  b.put1.size + b.size

/-! A pipeline. -/
/--
@ +2:9...12
error: `put` needs `b` unique (`@*`), but in `heldPipe` the value passed may have another reference
-/
#guard_msgs (positions := true) in
def heldPipe (b : ByteArray) : Nat :=
  (b |> (put · 1)).size + b.size

/-! Named twice: the first place is shown, and the message says so. -/
/--
@ +2:3...6
error: `put` needs `b` unique (`@*`), but in `heldTwice` the value passed may have another reference

Note: `put` is named 2 times in this declaration, and the compiled code does not say which of them this is. The first is shown. The value passed is `b`.
-/
#guard_msgs (positions := true) in
def heldTwice (b : ByteArray) (c : @* ByteArray) : Nat :=
  (put c 1).size + (put b 2).size + b.size

/-! In a `where` function, within that function. The function is given no code, and neither is its caller. -/
/--
@ +5:5...8
error: `put` needs `b` unique (`@*`), but in `outer.go` the value passed may have another reference
---
@ +1:4...9
error: failed to compile definition, consider marking it as 'noncomputable' because it depends on 'outer.go', which is 'noncomputable'
-/
#guard_msgs (positions := true) in
def outer (b : ByteArray) : Nat :=
  go b + b.size
where
  go (c : ByteArray) : Nat :=
    (put c 1).size + c.size

/-! Used as a function value. -/
/--
@ +2:10...13
error: `put` needs `b` unique (`@*`), but in `asValue` the value passed may have another reference
-/
#guard_msgs (positions := true) in
def asValue (xs : Array ByteArray) : Array ByteArray :=
  xs.map (put · 1)

/-! The value passed is named only if the author named it. -/
@[extern "lean_test_lend"]
opaque lend (key : UInt64) (buffer : @* ByteArray) : BaseIO UInt64

@[extern "lean_test_fresh"]
opaque fresh (capacity : USize) : BaseIO (@* ByteArray)

/--
@ +3:10...14
error: `lend` needs `buffer` unique (`@*`), but in `lendTwice` the value passed may have another reference

Note: `lend` is named 2 times in this declaration, and the compiled code does not say which of them this is. The first is shown.
-/
#guard_msgs (positions := true) in
def lendTwice (key : UInt64) : BaseIO UInt64 := do
  let b ← fresh 64
  let a ← lend key b
  let c ← lend (key + 1) b
  return a + c

/-! A parameter the compiler drops: the message and the place are those of the function as written. -/
/--
@ +2:3...6
error: `put` needs `b` unique (`@*`), but in `heldUnused` the value passed may have another reference
-/
#guard_msgs (positions := true) in
def heldUnused (b : ByteArray) (_ : Nat) : Nat :=
  (put b 1).size + b.size

/-! Reached through an inlined function: the declaration does not name `put`. -/
@[inline] def putVia (b : ByteArray) : ByteArray :=
  put b 1

/--
@ +1:4...11
error: `put` needs `b` unique (`@*`), but in `heldVia` the value passed may have another reference
-/
#guard_msgs (positions := true) in
def heldVia (b : ByteArray) : Nat :=
  (putVia b).size + b.size

/-! An error about the declaration's own result is at the declaration. -/
/--
@ +1:4...13
error: the result of `notUnique` is declared unique (`@*`), but in `notUnique` it may have another reference
-/
#guard_msgs (positions := true) in
def notUnique (b : ByteArray) : @* ByteArray :=
  b
