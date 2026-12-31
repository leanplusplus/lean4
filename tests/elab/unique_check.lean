/-!
Uniqueness annotations: `@* T` on parameters, results, structure fields and type arguments.

Each rejected definition is followed by a run with `compiler.unique.debug`, where the contract's
run-time marker prints `shared RC`: the evidence that the rejection was right. Accepted
definitions run without a marker printing. A rejected definition is given no code unless
`compiler.unique.keepRejected` is set, so the file sets it.
-/

set_option compiler.unique.debug true
set_option compiler.unique.keepRejected true

@[noinline] def put (b : @* ByteArray) (x : UInt8) : @* ByteArray :=
  b.push x

/-! A fresh allocation is unique. -/
@[noinline] def mkB (n : Nat) : @* ByteArray :=
  (ByteArray.emptyWithCapacity n).push 0

/-! Each branch may consume the value once, and reading the size only borrows. -/
def branch (b : @* ByteArray) : @* ByteArray :=
  if b.size > 3 then put b 1 else b

/-- info: 5 -/
#guard_msgs in
#eval (branch ((mkB 3).push 1 |>.push 2 |>.push 3)).size

/-! Used again after it was handed over. -/
/--
error: `put` needs `b` unique (`@*`), but in `twice` the value passed may have another reference

Note: `put` is named 2 times in this declaration, and the compiled code does not say which of them this is. The first is shown. The value passed is `b`.
-/
#guard_msgs in
def twice (b : @* ByteArray) : ByteArray × ByteArray :=
  (put b 1, put b 2)

/--
info: shared RC uniq:put/b
---
info: 2
-/
#guard_msgs in
#eval (twice (mkB 3)).1.size

/-! A parameter without the annotation is not known to be unique. -/
/--
error: `put` needs `b` unique (`@*`), but in `notMine` the value passed may have another reference
-/
#guard_msgs in
def notMine (b : ByteArray) : @* ByteArray :=
  put b 1

/-! A constant is created once and shared. -/
/--
error: `shared` is a constant, which is created once and shared, so its result cannot be `@*`
-/
#guard_msgs in
def shared : @* ByteArray :=
  ByteArray.emptyWithCapacity 8

/-! ## Structure fields -/

structure Dec where
  buf : @* ByteArray
  pos : Nat

@[noinline] def Dec.step (d : @* Dec) (x : UInt8) : @* Dec :=
  { d with buf := put d.buf x, pos := d.pos + 1 }

@[noinline] def mkD (n : Nat) : @* Dec :=
  { buf := mkB n, pos := 0 }

/-- info: 2 -/
#guard_msgs in
#eval (Dec.step (mkD 3) 1).buf.size

/--
error: `put` needs `b` unique (`@*`), but in `Dec.bad` the value passed may have another reference

Note: `put` is named 2 times in this declaration, and the compiled code does not say which of them this is. The first is shown. The value passed is `buf`.
-/
#guard_msgs in
def Dec.bad (d : @* Dec) (x : UInt8) : @* Dec :=
  { d with buf := put d.buf x, pos := (put d.buf x).size }

/--
info: shared RC uniq:put/b
---
info: 2
-/
#guard_msgs in
#eval (Dec.bad (mkD 3) 1).pos

/-! ## Loops -/

def fill (d : @* Dec) (xs : Array UInt8) : @* Dec := Id.run do
  let mut d := d
  for x in xs do
    d := d.step x
  return d

/-- info: 4 -/
#guard_msgs in
#eval (fill (mkD 3) #[1, 2, 3]).buf.size

/-! An early `return` puts the state in two places of one value; only one of them is live. -/
def fillEarly (d : @* Dec) (xs : Array UInt8) : @* Dec := Id.run do
  let mut d := d
  for x in xs do
    if x == 0 then return d
    d := d.step x
  return d

/-- info: 3 -/
#guard_msgs in
#eval (fillEarly (mkD 3) #[1, 2, 0, 3]).buf.size

/--
error: `Dec.step` needs `d` unique (`@*`), but in `fillKeep` the value passed may have another reference
-/
#guard_msgs in
def fillKeep (d : @* Dec) (xs : Array UInt8) : @* Dec := Id.run do
  let mut d := d
  let mut keep := #[]
  for x in xs do
    keep := keep.push d
    d := d.step x
  return d

/--
info: shared RC uniq:Dec.step/d
shared RC uniq:put/b
---
info: 2
-/
#guard_msgs in
#eval (fillKeep (mkD 3) #[1]).buf.size

/-! ## Two allocations stay two values -/

def pair (n : Nat) : (@* ByteArray) × (@* ByteArray) :=
  (ByteArray.emptyWithCapacity n, ByteArray.emptyWithCapacity n)

/-- info: 2 -/
#guard_msgs in
#eval let p := pair 4; (put p.1 1).size + (put p.2 1).size

/--
error: the result of `pairSame` is declared unique (`@*`), but in `pairSame` it may have another reference
-/
#guard_msgs in
def pairSame (n : Nat) : (@* ByteArray) × (@* ByteArray) :=
  let b := ByteArray.emptyWithCapacity n
  (b, b)

/-! Allocations that depend on nothing are not hoisted into constants when the check relied on them. -/
def both : (@* ByteArray) × (@* ByteArray) → Nat
  | (a, b) => (put a 1).size + (put b 1).size

def useBoth (_ : Unit) : Nat :=
  both (ByteArray.emptyWithCapacity 8, ByteArray.emptyWithCapacity 8)

/-- info: 2 -/
#guard_msgs in
#eval useBoth ()

/-- info: 2 -/
#guard_msgs in
#eval useBoth ()

/-! ## Array elements -/

@[noinline] def mkRows (n : Nat) : @* Array (@* ByteArray) :=
  (Array.emptyWithCapacity n).push (mkB n) |>.push (mkB n)

/-! `Array.modify` takes the element out before it calls the function. -/
def modifyAt (xs : @* Array (@* ByteArray)) (i : Nat) : @* Array (@* ByteArray) :=
  xs.modify i (put · 7)

/-- info: 2 -/
#guard_msgs in
#eval (modifyAt (mkRows 2) 1).size

/-! Reading an element and dropping the array leaves one reference. -/
def readAt (xs : @* Array (@* ByteArray)) (i : Nat) (h : i < xs.size) : @* ByteArray :=
  put xs[i] 7

/-- info: 2 -/
#guard_msgs in
#eval (readAt (mkRows 2) 1 (by decide)).size

/-! Reading an element while the array is still in use does not. -/
/--
error: `put` needs `b` unique (`@*`), but in `readKeep` the value passed may have another reference
-/
#guard_msgs in
def readKeep (xs : @* Array (@* ByteArray)) (i : Nat) (h : i < xs.size) : Nat :=
  (put xs[i] 7).size + xs.size

/--
info: shared RC uniq:put/b
---
info: 4
-/
#guard_msgs in
#eval readKeep (mkRows 2) 1 (by decide)

/-! One value pushed twice is two references to it. -/
/--
error: the result of `sameRow` is declared unique (`@*`), but in `sameRow` it may have another reference
-/
#guard_msgs in
def sameRow (n : Nat) : @* Array (@* ByteArray) :=
  let b := mkB n
  (Array.emptyWithCapacity n).push b |>.push b

/--
info: shared RC uniq:put/b
---
info: 2
-/
#guard_msgs in
#eval (modifyAt (sameRow 2) 1).size

/-!
A read that panics when out of range returns the type's default value then, which is a shared
constant. So it never yields a unique element, even when the array is dropped.
-/
/--
error: `put` needs `b` unique (`@*`), but in `readBang` the value passed may have another reference
-/
#guard_msgs in
def readBang (xs : @* Array (@* ByteArray)) (i : Nat) : @* ByteArray :=
  put xs[i]! 7

/-! The same with the fallback written out: one branch returns a value the caller still has. -/
/--
error: `put` needs `b` unique (`@*`), but in `readOr` the value passed may have another reference
-/
#guard_msgs in
def readOr (xs : @* Array (@* ByteArray)) (i : Nat) (d : ByteArray) : Nat :=
  (put (xs.getD i d) 7).size + d.size

/--
info: shared RC uniq:put/b
---
info: 3
-/
#guard_msgs in
#eval readOr (mkRows 2) 5 (mkB 1)

/-! A `@&` parameter is lent: the caller's value is as unique afterwards as before. -/
@[noinline] def total (xs : @& Array (@* ByteArray)) : Nat :=
  xs.foldl (· + ·.size) 0

def lendThenUse (xs : @* Array (@* ByteArray)) (h : 0 < xs.size) : @* ByteArray :=
  let n := total xs
  put xs[0] n.toUInt8

/-- info: 2 -/
#guard_msgs in
#eval (lendThenUse (mkRows 2) (by decide)).size

/-! What was lent cannot be handed on as unique. -/
/--
error: `put` needs `b` unique (`@*`), but in `keepLent` the value passed may have another reference
-/
#guard_msgs in
@[noinline] def keepLent (b : @& ByteArray) : ByteArray :=
  put b 1

/--
info: shared RC uniq:put/b
---
info: 2
-/
#guard_msgs in
#eval (keepLent (mkB 3)).size

/-!
`Array.map` takes each element out of its slot before the function sees it. That has to survive
inlining the function, which would otherwise let the slot's overwrite drift past the use.
-/
@[inline] def putI (b : @* ByteArray) : @* ByteArray :=
  b.push 1

def mapRows (xs : @* Array (@* ByteArray)) : @* Array (@* ByteArray) :=
  xs.map putI

/-- info: 2 -/
#guard_msgs in
#eval (modifyAt (mapRows (mkRows 2)) 1).size

/-!
A wrong contract on an `@[inline]` function is reported where it is defined and where its body ends
up.
-/
/--
error: the result of `wrongI` is declared unique (`@*`), but in `wrongI` it may have another reference
-/
#guard_msgs in
@[inline] def wrongI (b : ByteArray) : @* ByteArray :=
  b

/--
error: the result of `wrongI` is declared unique (`@*`), but in `useWrongI` it may have another reference
---
error: `put` needs `b` unique (`@*`), but in `useWrongI` the value passed may have another reference
-/
#guard_msgs in
def useWrongI (b : ByteArray) : Nat :=
  (put (wrongI b) 1).size + b.size

/--
info: shared RC uniq:wrongI/result
shared RC uniq:put/b
---
info: 3
-/
#guard_msgs in
#eval useWrongI (mkB 0)

/-!
Nothing is inferred across a declaration: the result of a function that does not say `@*` is not
unique, whatever its body does. (No marker fires here; the rejection is by rule.)
-/
@[noinline] def idB (b : ByteArray) : ByteArray :=
  b

/--
error: `put` needs `b` unique (`@*`), but in `viaId` the value passed may have another reference
-/
#guard_msgs in
def viaId (n : Nat) : ByteArray :=
  put (idB (mkB n)) 1

/-!
A closure made for one function and reused by the compiler for another, identical one is checked
in both.
-/
@[noinline] def apply1 (k : UInt8 → ByteArray) (v : UInt8) : ByteArray :=
  k v

/--
error: `put` needs `b` unique (`@*`), but in `capA` the value passed may have another reference
-/
#guard_msgs in
def capA (b : ByteArray) (v : UInt8) : ByteArray × ByteArray :=
  (apply1 (fun v => put b v) v, b)

/--
error: `put` needs `b` unique (`@*`), but in `capB` the value passed may have another reference
-/
#guard_msgs in
def capB (b : ByteArray) (v : UInt8) : ByteArray × ByteArray :=
  (apply1 (fun v => put b v) v, b)

/--
info: shared RC uniq:put/b
---
info: 2
-/
#guard_msgs in
#eval (capB (mkB 0) 0).1.size

/-!
A loop specialised for one function is reused by the compiler for the next. Its saved code has its
variables renumbered, so two such bodies read side by side must not be confused.
-/
@[inline] def putAll (xs : @* Array (@* ByteArray)) : @* Array (@* ByteArray) :=
  xs.map putI

@[noinline] def mapOnce (n : Nat) : Nat :=
  (putAll (mkRows n)).size

@[noinline] def mapAfterModify (n i : Nat) : Nat :=
  let xs := (mkRows n).modify i putI
  let xs := xs.modify (i + 1) putI
  (putAll xs).size

/-- info: 2 -/
#guard_msgs in
#eval mapAfterModify 2 0

/-!
The last read of an array is what lets it be released. With the array gone, the row read out of
it is the only reference left, so `Row.take` gets a unique row. `floatLetIn` must not move that
read below the marker of the inlined `Row.take`.
-/
structure Row where
  buf : @* ByteArray
  tag : Nat

@[inline] def Row.take (r : @* Row) : @* ByteArray :=
  r.buf

@[noinline] def mkRowsR (n : Nat) : @* Array (@* Row) :=
  ((Array.emptyWithCapacity 2).push { buf := mkB n, tag := 0 }).push { buf := mkB n, tag := 1 }

def lastReadThenTake (xs : @* Array (@* Row)) (i : Nat) : Nat :=
  match xs[i]? with
  | none => 0
  | some r =>
    let xs := xs.pop
    xs.size + (put r.take 1).size

/-- info: 3 -/
#guard_msgs in
#eval lastReadThenTake (mkRowsR 2) 0

/-!
A specialised function is a helper the compiler made, and it may call itself and use the result.
An argument that nothing else holds moves into the call, and the call returns what the helper was
found to return.
-/
@[specialize] partial def halves (f : Nat → UInt8) : @* ByteArray → Nat → Nat → @* ByteArray
  | b, lo, hi =>
    if lo < hi then
      let mid := (lo + hi) / 2
      let b := put b (f mid)
      let b := halves f b lo mid
      halves f b (mid + 1) hi
    else b

def useHalves (n : Nat) : Nat :=
  (put (halves (fun _ => 1) (mkB n) 0 n) 0).size

/-- info: 10 -/
#guard_msgs in
#eval useHalves 8

/-! The argument is still needed after the call. -/
@[specialize] partial def heldAcross (f : Nat → UInt8) : @* ByteArray → Nat → @* ByteArray
  | b, n =>
    if n == 0 then b else
      let r := heldAcross f b (n - 1)
      if b.size > r.size then b else put r (f n)

/--
error: `heldAcross` needs `argument 2` unique (`@*`), but in `useHeldAcross` the value passed may have another reference
---
error: `put` needs `b` unique (`@*`), but in `useHeldAcross` the value passed may have another reference
---
error: the result of `heldAcross` is declared unique (`@*`), but in `useHeldAcross` it may have another reference
-/
#guard_msgs in
def useHeldAcross (n : Nat) : Nat :=
  (heldAcross (fun _ => 1) (mkB 4) n).size

/--
info: shared RC uniq:heldAcross/argument 2
shared RC uniq:heldAcross/argument 2
shared RC uniq:heldAcross/argument 2
shared RC uniq:heldAcross/result
shared RC uniq:put/b
---
info: 3
-/
#guard_msgs in
#eval useHeldAcross 2

/-! The result of the inner call is handed over and then returned. -/
@[specialize] partial def usedTwice (f : Nat → UInt8) : @* ByteArray → Nat → @* ByteArray
  | b, n =>
    if n == 0 then b else
      let r := usedTwice f b (n - 1)
      let s := put r (f n)
      if s.size > 100 then r else s

/--
error: `put` needs `b` unique (`@*`), but in `useUsedTwice` the value passed may have another reference
-/
#guard_msgs in
def useUsedTwice (n : Nat) : Nat :=
  (usedTwice (fun _ => 1) (mkB 4) n).size

/--
info: shared RC uniq:put/b
shared RC uniq:put/b
---
info: 3
-/
#guard_msgs in
#eval useUsedTwice 2

/-! With no contract on the function, what it returns is found from its body. -/
@[specialize] partial def build (f : Nat → UInt8) : Nat → ByteArray
  | 0 => ByteArray.emptyWithCapacity 8
  | n + 1 => (build f n).push (f n)

def useBuild (n : Nat) : Nat :=
  (put (build (fun _ => 1) n) 0).size

/-- info: 6 -/
#guard_msgs in
#eval useBuild 5

/-! One path hands back a value the caller still holds. -/
@[specialize] partial def buildOn (f : Nat → UInt8) (g : ByteArray) : Nat → ByteArray
  | 0 => g
  | n + 1 =>
    let r := buildOn f g n
    if f n == 0 then r.push 1 else r

/--
error: `put` needs `b` unique (`@*`), but in `useBuildOn` the value passed may have another reference
-/
#guard_msgs in
def useBuildOn (g : ByteArray) (n : Nat) : Nat :=
  (put (buildOn (fun _ => 1) g n) 0).size

/--
info: shared RC uniq:put/b
---
info: 3
-/
#guard_msgs in
#eval let g := mkB 3; useBuildOn g 2 + g.size

/-!
One value passed for two parameters of a helper is held by both. A value that moves into a helper
is the helper's to release, so the second parameter stops holding it at its last use: here, on
entering the branch that updates the first.
-/
@[specialize] partial def twoOf (f : Nat → UInt8) : ByteArray → ByteArray → Nat → ByteArray
  | a, o, n => if n == 0 then o else (put a 0).push (f n)

def useTwoOf (n : Nat) : Nat :=
  let b := mkB (n + 2)
  (twoOf (fun _ => 1) b b n).size

/-- info: 3 -/
#guard_msgs in
#eval useTwoOf 2

/-! Where the second parameter is still in use, the first is not unique. -/
@[specialize] partial def twoBoth (f : Nat → UInt8) : ByteArray → ByteArray → Nat → Nat
  | a, o, n => if n == 0 then o.size else ((put a 0).push (f n)).size + o.size

/--
error: `put` needs `b` unique (`@*`), but in `useTwoBoth` the value passed may have another reference
-/
#guard_msgs in
def useTwoBoth (n : Nat) : Nat :=
  let b := mkB (n + 2)
  twoBoth (fun _ => 1) b b n

/--
info: shared RC uniq:put/b
---
info: 4
-/
#guard_msgs in
#eval useTwoBoth 2

/-!
A unique state. The mark is the state argument of a state monad, and the function is checked as it
is compiled: with the state as one more parameter and as a part of the result.
-/
@[noinline] def pushS (x : UInt8) : StateM (@* ByteArray) Unit := modify (·.push x)

def useState (n : Nat) : Nat :=
  let (_, s) := (pushS 3).run (mkB n)
  (put s 0).size

/-- info: 3 -/
#guard_msgs in
#eval useState 3

/-- error: the result of `keepOld` is declared unique (`@*`), but in `keepOld` it may have another reference -/
#guard_msgs in
@[noinline] def keepOld (x : UInt8) : StateM (@* ByteArray) ByteArray := do
  let s ← get
  modify (·.push x)
  return s

/-- error: `pushS` needs `argument 2` unique (`@*`), but in `sharedState` the value passed may have another reference -/
#guard_msgs in
def sharedState (n : Nat) : Nat :=
  let a := mkB n
  let (_, s) := (pushS 3).run a
  s.size + a.size

/--
info: shared RC uniq:pushS/argument 2
---
info: 3
-/
#guard_msgs in
#eval sharedState 3

/-! The mark may be written inside a type definition. -/
abbrev Buf := @* ByteArray
abbrev BufM := StateM Buf

@[noinline] def pushB (x : UInt8) : BufM Unit := modify (·.push x)

def useBuf (n : Nat) : Nat :=
  let (_, s) := (pushB 3).run (mkB n)
  (put s 0).size

/-- info: 3 -/
#guard_msgs in
#eval useBuf 3

/-- error: `pushB` needs `argument 2` unique (`@*`), but in `sharedBuf` the value passed may have another reference -/
#guard_msgs in
def sharedBuf (n : Nat) : Nat :=
  let a := mkB n
  let (_, s) := (pushB 3).run a
  s.size + a.size

/--
info: shared RC uniq:pushB/argument 2
---
info: 3
-/
#guard_msgs in
#eval sharedBuf 3

structure Pool where
  buf : Buf
  used : Nat

/-- error: `put` needs `b` unique (`@*`), but in `Pool.bad` the value passed may have another reference -/
#guard_msgs in
def Pool.bad (p : @* Pool) : Nat :=
  let b := p.buf
  (put b 0).size + p.buf.size

/-!
An early `return` hands back the loop's state. When it depends on the result of a call, a variable
that call was given is still in that state, and so still held at the call.
-/
/--
error: `put` needs `b` unique (`@*`), but in `earlyGiven` the value passed may have another reference
-/
#guard_msgs in
def earlyGiven (xs : Array UInt8) : Nat := Id.run do
  let mut b := mkB 4
  for x in xs do
    let b' := put b x
    if b'.size > 9 then return 0
    b := b'
  return b.size

/--
info: shared RC uniq:put/b
shared RC uniq:put/b
---
info: 3
-/
#guard_msgs in
#eval earlyGiven #[1, 2]

/-!
## Without the markers

A marker returns its argument, which makes the parameter it sits on owned. Without markers the
compiler would borrow a parameter that is only read, and the caller would hold the value for the
whole call: an element read out of a borrowed array is never the only reference to it. So a
parameter the check takes to be released at its last use is compiled as owned, and these functions
behave as above. The marker here is written by hand and reports to the same place.
-/

set_option compiler.unique.debug false

@[noinline] def putM (b : @* ByteArray) (x : UInt8) : @* ByteArray :=
  (dbgTraceIfShared "by hand" b).push x

def readAtM (xs : @* Array (@* ByteArray)) (i : Nat) (h : i < xs.size) : @* ByteArray :=
  putM xs[i] 7

/-- info: 2 -/
#guard_msgs in
#eval (readAtM (mkRows 2) 1 (by decide)).size

@[noinline] def Row.takeM (r : @* Row) : @* ByteArray :=
  r.buf

def takeThenPutM (n : Nat) : Nat :=
  let r : Row := { buf := mkB n, tag := 0 }
  (putM r.takeM 1).size

/-- info: 2 -/
#guard_msgs in
#eval takeThenPutM 4

/-! The same for a value that moves into a helper the compiler made. -/
@[specialize] def readVia (f : Nat → UInt8) (xs : Array ByteArray) (i : Nat) : ByteArray :=
  if h : i < xs.size then putM xs[i] (f i) else ByteArray.empty

def useReadVia (n : Nat) : Nat :=
  (readVia (fun _ => 1) (mkRows n) 1).size

/-- info: 2 -/
#guard_msgs in
#eval useReadVia 2

/-! A caller that still uses the array holds it, and the element is not unique. -/
/--
error: `putM` needs `b` unique (`@*`), but in `useReadViaKeep` the value passed may have another reference
-/
#guard_msgs in
def useReadViaKeep (n : Nat) : Nat :=
  let xs := mkRows n
  (readVia (fun _ => 1) xs 1).size + xs.size

/--
info: shared RC by hand
---
info: 4
-/
#guard_msgs in
#eval useReadViaKeep 2

/-!
A claim is the one thing the check takes on trust, so its test stays in every build. This one is
false for `n = 0`: nothing is pushed, and the result is the literal, which every use of it shares.
-/
@[noinline] def claimed (n : Nat) : @* String := claim% "a new string" ("".pushn 'a' n)

/-- info: 2 -/
#guard_msgs in
#eval (claimed 2).length

/--
info: shared RC claim:a new string
---
info: 0
-/
#guard_msgs in
#eval (claimed 0).length

/-!
A specialised helper is not shared between declarations that are checked. `readVia2` is first
specialised for a caller that keeps the array, so that helper borrows its parameter. A later caller
that gives the array away gets a helper of its own, which owns the array, and is accepted. With the
first helper it would be rejected, and the verdict would depend on the order of the two.
-/
@[specialize] def readVia2 (f : Nat → UInt8) (xs : Array ByteArray) (i : Nat) : ByteArray :=
  if h : i < xs.size then putM xs[i] (f i) else ByteArray.empty

/--
error: `putM` needs `b` unique (`@*`), but in `keepFirst` the value passed may have another reference
-/
#guard_msgs in
def keepFirst (n : Nat) : Nat :=
  let xs := mkRows n
  (readVia2 (fun _ => 1) xs 1).size + xs.size

#guard_msgs in
def moveSecond (n : Nat) : Nat :=
  (readVia2 (fun _ => 1) (mkRows n) 1).size

/-- info: 2 -/
#guard_msgs in
#eval moveSecond 2

/-!
## Functions that are checked where they are used

An `@[inline]` function has no verdict of its own. A recursive one is never expanded, so its body
is followed wherever a call of it stays a call, like a loop the compiler made.
-/
@[inline] partial def loopI (b : ByteArray) (n : Nat) : ByteArray :=
  if n == 0 then b else loopI (put b 1) (n - 1)

def moveLoopI (n : Nat) : Nat :=
  (loopI (mkB n) n).size

/-- info: 3 -/
#guard_msgs in
#eval moveLoopI 2

/--
error: `put` needs `b` unique (`@*`), but in `keepLoopI` the value passed may have another reference
-/
#guard_msgs in
def keepLoopI (n : Nat) : Nat :=
  let b := mkB n
  (loopI b n).size + b.size

/--
info: shared RC uniq:put/b
---
info: 4
-/
#guard_msgs in
#eval keepLoopI 2

/-! The same with a parameter the compiler drops, and with two functions that call each other. -/
@[inline] partial def loopU (b : ByteArray) (u : Nat) (n : Nat) : ByteArray :=
  if n == 0 then b else loopU (put b 1) u (n - 1)

def moveLoopU (n : Nat) : Nat :=
  (loopU (mkB n) 0 n).size

/-- info: 3 -/
#guard_msgs in
#eval moveLoopU 2

/--
error: `put` needs `b` unique (`@*`), but in `keepLoopU` the value passed may have another reference
-/
#guard_msgs in
def keepLoopU (n : Nat) : Nat :=
  let b := mkB n
  (loopU b 0 n).size + b.size

mutual
@[inline] partial def evenI (b : ByteArray) (n : Nat) : ByteArray :=
  if n == 0 then b else oddI (put b 1) (n - 1)
@[inline] partial def oddI (b : ByteArray) (n : Nat) : ByteArray :=
  if n == 0 then b else evenI (put b 2) (n - 1)
end

/--
error: `put` needs `b` unique (`@*`), but in `keepEven` the value passed may have another reference
-/
#guard_msgs in
def keepEven (n : Nat) : Nat :=
  let b := mkB n
  (evenI b n).size + b.size

/-!
A function with an instance parameter is specialised where the instance is known, and judged
there: `keepI` has no verdict of its own.
-/
def viaPutI {α : Type} [ToString α] (a : α) (b : ByteArray) : ByteArray :=
  put b (toString a).length.toUInt8

def keepI {α : Type} [ToString α] (a : α) (n : Nat) : Nat :=
  let b := mkB n
  (viaPutI a b).size + b.size

/--
error: `put` needs `b` unique (`@*`), but in `useKeepI` the value passed may have another reference
-/
#guard_msgs in
def useKeepI (n : Nat) : Nat :=
  keepI n n

/--
info: shared RC uniq:put/b
---
info: 3
-/
#guard_msgs in
#eval useKeepI 2

/-!
A contract written on an `@[inline]` function is held against its body where it is defined, like
any other. Its uses are still judged with the body in place.
-/
/--
error: the result of `lieI` is declared unique (`@*`), but in `lieI` it may have another reference
-/
#guard_msgs in
@[inline] def lieI (b : ByteArray) : @* ByteArray :=
  b

/--
error: `put` needs `b` unique (`@*`), but in `heldI` the value passed may have another reference
-/
#guard_msgs in
@[inline] def heldI (b : @* ByteArray) : Nat :=
  (put b 1).size + b.size

#guard_msgs in
@[inline] def okI (b : @* ByteArray) (x : UInt8) : @* ByteArray :=
  put (put b x) x

#guard_msgs in
def useOkI (n : Nat) : Nat :=
  (okI (mkB n) 1).size

/-! With a parameter the compiler drops. -/
/--
error: the result of `lieU` is declared unique (`@*`), but in `lieU` it may have another reference
-/
#guard_msgs in
@[inline] def lieU (b : ByteArray) (_ : Nat) : @* ByteArray :=
  b

/-!
One that takes a function or an instance, or calls something that is itself expanded where it is
used (`putAll` above, with its `map`), cannot be judged before its uses, and one with no mark has
no contract: these are judged only where they are used.
-/
#guard_msgs in
@[inline] def withI (b : @* ByteArray) (f : ByteArray → ByteArray) : @* ByteArray :=
  f b

#guard_msgs in
def useWithI (n : Nat) : Nat :=
  (withI (mkB n) (put · 1)).size

/--
error: the result of `withI` is declared unique (`@*`), but in `badWithI` it may have another reference
---
error: the result of `badWithI` is declared unique (`@*`), but in `badWithI` it may have another reference
-/
#guard_msgs in
def badWithI (b : @* ByteArray) (c : ByteArray) : @* ByteArray :=
  withI b (fun _ => c)

#guard_msgs in
@[inline] def instI {α : Type} [ToString α] (a : α) (b : ByteArray) : @* ByteArray :=
  put b (toString a).length.toUInt8

#guard_msgs in
@[inline] def plainI (b : ByteArray) : ByteArray :=
  put b 1

/-!
## Loops that nest a value deeper at every turn

A loop may not nest tracked values deeper than its types say or than what it was entered with, so
the check comes to an end without a bound of its own. A type inside itself counts once.
-/
inductive Chain where
  | nil
  | cons (head : @* ByteArray) (tail : @* Chain)

@[noinline] def Chain.len : (c : @& Chain) → Nat
  | .nil => 0
  | .cons _ t => t.len + 1

@[noinline] def Chain.first (c : @* Chain) : @* ByteArray :=
  match c with
  | .nil => mkB 0
  | .cons h _ => put h 9

@[specialize] partial def buildChain (f : Nat → UInt8) (c : Chain) (n : Nat) : Chain :=
  if n == 0 then c else buildChain f (.cons ((mkB n).push (f n)) c) (n - 1)

def useChain (n : Nat) : Nat :=
  (buildChain (fun _ => 1) .nil n).first.size

/-- info: 3 -/
#guard_msgs in
#eval useChain 20

/-! The loop keeps the chain it was given, so what comes back is not the only holder of it. -/
/--
error: `Chain.first` needs `c` unique (`@*`), but in `keepChain` the value passed may have another reference
-/
#guard_msgs in
def keepChain (n : Nat) : Nat :=
  let c := Chain.cons (mkB n) .nil
  (buildChain (fun _ => 1) c n).first.size + c.len

/-! A type that changes at every turn: the pair of the pair of the pair. -/
@[specialize] partial def nest {α : Type} (f : Nat → UInt8) (b : ByteArray) (x : α) (n : Nat) : ByteArray :=
  if n == 0 then put b (f 0) else nest f b (x, x) (n - 1)

def useNest (n : Nat) : Nat :=
  (nest (fun _ => 1) (mkB n) (mkB n) n).size

/-- info: 2 -/
#guard_msgs in
#eval useNest 20

/-!
## A structure with one field

`Dec1` is represented by its field. Its type is not thereby marked wherever it is written: a
declaration that mentions it and writes no mark has no contract. (Found in silo-os, whose
service is a constant of type `Service σ (Option Decoder)`.)
-/
structure Dec1 where
  pending : @* ByteArray

@[noinline] def Dec1.fresh (n : Nat) : @* Dec1 :=
  { pending := ByteArray.emptyWithCapacity n }

@[noinline] def Dec1.add (d : @* Dec1) (x : UInt8) : @* Dec1 :=
  { d with pending := d.pending.push x }

structure Svc1 (κ : Type) where
  fresh : κ
  receive : κ → UInt8 → Option κ × Nat

def svc1 : Svc1 (Option Dec1) where
  fresh := none
  receive connection x :=
    let d := match connection with
      | none => Dec1.fresh 4
      | some d => claim% "a connection's decoder" d
    let d := d.add x
    let n := d.pending.size
    (some (some d), n)

/-- info: 1 -/
#guard_msgs in
#eval (svc1.receive none 1).2

/-! ## `@*` return in-place reuse (`expandUnique`) and one-way downgrade -/

structure Box2 where
  a : UInt64
  b : UInt64

@[noinline] def mkBox2 (x : UInt64) : @* Box2 :=
  { a := x, b := x + 1 }

@[noinline] def bumpFreshBox2 (x : UInt64) : @* Box2 :=
  let b := mkBox2 x
  { b with a := b.a + 1 }

/-- info: 11 -/
#guard_msgs in
#eval (bumpFreshBox2 10).a

/-! Downgrading a `@*` handle to shared is legal when not passed to `@*` afterward. -/
#guard_msgs in
@[noinline] def downgradeUniquePair (b : @* ByteArray) : ByteArray × ByteArray :=
  (b, b)

/-- info: 2 -/
#guard_msgs in
#eval let p := downgradeUniquePair (mkB 3); p.1.size + p.2.size
