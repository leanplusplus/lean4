/-!
# Uniqueness annotations: one example, start to finish

Lean updates an array in place when it holds the only reference to it, and copies it otherwise.
Nothing in a program says which of the two happens. `@* T` in a signature does: the value has
exactly one reference when it crosses that boundary, and the compiler checks it.

This file follows one small program, an encoder that appends records to a buffer, from a version
that copies without anyone noticing to one where that cannot happen. Every definition is
compiled and every `#eval` is run; the expected messages and output are part of the file.
-/

/-!
## 1. The problem

`putRecord` appends a length byte and a payload. It is meant to update `out` in place. To see
what it does when the program runs, it reports a buffer that is not the only reference to its
contents: `dbgTraceIfShared` prints `shared RC` followed by its message in that case.
-/
def putRecord (out : ByteArray) (payload : @& ByteArray) : ByteArray :=
  (dbgTraceIfShared "putRecord copies" out).push payload.size.toUInt8 ++ payload

/-- Encodes every record, and remembers the state of the buffer before each one. -/
def encodeKeeping (records : Array ByteArray) : ByteArray × Nat := Id.run do
  let mut out := ByteArray.emptyWithCapacity 64
  let mut before := #[]
  for r in records do
    before := before.push out
    out := putRecord out r
  return (out, before.size)

def records : Array ByteArray := #["ab".toUTF8, "cde".toUTF8, "f".toUTF8]

/-!
The result is right. But `before` holds a second reference to the buffer at every step, so every
`push` copies everything written so far. The work is quadratic, and nothing said so until the
program ran with a probe in it.
-/
/--
info: shared RC putRecord copies
shared RC putRecord copies
shared RC putRecord copies
---
info: 9
-/
#guard_msgs in
#eval (encodeKeeping records).1.size

/-!
## 2. Saying it in the signature

`put` is the same function with a contract: the caller gives up a buffer nobody else holds, and
gets one back. `@&` on the payload is the existing borrow annotation.
-/
def put (out : @* ByteArray) (payload : @& ByteArray) : @* ByteArray :=
  out.push payload.size.toUInt8 ++ payload

/-!
The body is checked against the contract: `out` is handed to `push`, whose own signature in the
library is `(a : @*? ByteArray) → UInt8 → @*? ByteArray`, "unique if what it was given is".

The loop that keeps the old buffers is now rejected when it is compiled.
-/
/--
error: `put` needs `out` unique (`@*`), but in `encodeKeeping'` the value passed may have another reference
-/
#guard_msgs in
def encodeKeeping' (records : Array ByteArray) : ByteArray × Nat := Id.run do
  let mut out := ByteArray.emptyWithCapacity 64
  let mut before := #[]
  for r in records do
    before := before.push out
    out := put out r
  return (out, before.size)

/-!
## 3. The fix

What the loop wanted was the length before each record, not the buffer.
-/
def encode (records : Array ByteArray) : ByteArray × Array Nat := Id.run do
  let mut out := ByteArray.emptyWithCapacity 64
  let mut before := #[]
  for r in records do
    before := before.push out.size
    out := put out r
  return (out, before)

/-- info: (9, #[0, 3, 7]) -/
#guard_msgs in
#eval let (out, before) := encode records; (out.size, before)

/-!
`out.size` only reads the buffer, so the buffer is still the only reference when `put` gets it.
A function does not have to be annotated to be called here: what matters about `ByteArray.size`
is that it keeps nothing, and that is known of every compiled function.

A caller of `encode` can rely on nothing about its result, because `encode` promises nothing.
A function that builds a buffer for others to extend says so:
-/
def header (version : UInt8) : @* ByteArray :=
  (ByteArray.emptyWithCapacity 16).push 0x4c |>.push version

def message (version : UInt8) (records : Array ByteArray) : @* ByteArray :=
  records.foldl put (header version)

/-- info: 11 -/
#guard_msgs in
#eval (message 1 records).size

/-!
A constant cannot make that promise. It is made once, and every use of it is another reference
to the same value.
-/
/--
error: `emptyHeader` is a constant, which is created once and shared, so its result cannot be `@*`
-/
#guard_msgs in
def emptyHeader : @* ByteArray := ByteArray.emptyWithCapacity 16

/-!
## 4. Buffers inside other values

A mark on a type argument speaks of what a container holds: `Array (@* ByteArray)` is an array
whose rows are each held by the array alone, when the array itself is unique. `Array.map` then
updates each row in place.
-/
def padAll (rows : @* Array (@* ByteArray)) (pad : @& ByteArray) : @* Array (@* ByteArray) :=
  rows.map (put · pad)

def twoRows (n : Nat) : @* Array (@* ByteArray) :=
  (Array.emptyWithCapacity 2).push (header n.toUInt8) |>.push (header (n + 1).toUInt8)

/-- info: #[4, 4] -/
#guard_msgs in
#eval (padAll (twoRows 1) "x".toUTF8).map (·.size)

/-! A row that is read out and kept is a second reference to it. -/
/--
error: `padAll` needs `rows` unique (`@*`), but in `padButKeep` the value passed may have another reference
-/
#guard_msgs in
def padButKeep (n : Nat) : Nat :=
  let rows := twoRows n
  let first := rows[0]!
  (padAll rows "x".toUTF8).size + first.size

/-!
A mark on a structure field says the same of the field. With one mark on the state of a monad,
every action in it has a checked contract.
-/
structure Encoder where
  buf : @* ByteArray
  count : Nat

abbrev EncoderM := StateM (@* Encoder)

def emit (payload : ByteArray) : EncoderM Unit :=
  modify fun e => { e with buf := put e.buf payload, count := e.count + 1 }

def emitAll (records : Array ByteArray) : EncoderM Unit :=
  for r in records do emit r

def newEncoder (version : UInt8) : @* Encoder :=
  { buf := header version, count := 0 }

/-- info: (11, 3) -/
#guard_msgs in
#eval let e := ((emitAll records).run (newEncoder 1)).2; (e.buf.size, e.count)

/-!
## 5. Where the check cannot follow

A value that comes out of a reference, a table or a callback is not known to be unique, and
often it is. `claim%` says so by name. It is the one thing the compiler takes on trust, so it is
tested every time the program runs.

Here the buffer is swapped out of a reference, which then no longer holds it.
-/
def extendIn (r : IO.Ref ByteArray) (payload : ByteArray) : IO Unit := do
  let buf ← r.swap ByteArray.empty
  r.set (put (claim% "the buffer taken out of the reference" buf) payload)

def viaReference (version : UInt8) : IO Nat := do
  let r ← IO.mkRef (header version)
  extendIn r "ab".toUTF8
  return (← r.get).size

/-- info: 5 -/
#guard_msgs in
#eval viaReference 1

/-!
A claim that is false is reported where it is made, and the buffer is copied there, so that what
follows does not write to a value somebody else holds (a false claim on a structure stops the
program). Read with `get`, the buffer is still held by the reference.
-/
def extendInWrong (r : IO.Ref ByteArray) (payload : ByteArray) : IO Unit := do
  let buf ← r.get
  r.set (put (claim% "the buffer read from the reference" buf) payload)

def viaReferenceWrong (version : UInt8) : IO Nat := do
  let r ← IO.mkRef (header version)
  extendInWrong r "ab".toUTF8
  return (← r.get).size

/--
info: shared RC claim:the buffer read from the reference
---
info: 5
-/
#guard_msgs in
#eval viaReferenceWrong 1

/-!
The test earns its keep. Written with `header 1` in place of `header version`, the first of
these two programs also reports its claim: a call with no variable in it is a constant, the
compiler makes it once, and the buffer in the reference is then everybody's.
-/

/-!
## 6. What it costs

Nothing is added to the compiled program: the contracts are checked when it is compiled, and the
code of `encode` is the code it would have without them. A debug option,
`set_option compiler.unique.debug true`, keeps a run-time test for every contract, which is how
the check itself is tested. A program that writes no annotation is compiled exactly as before.
-/
