/-!
The array primitives whose contracts the uniqueness check trusts (`primTable`), each used on its
in-range and its out-of-range path in an accepted function, in a normal build. The consumers
report a shared value themselves, so a line `shared RC` in the output means the table promises
something the runtime does not do.
-/

@[noinline] def own (xs : @* Array Nat) : Nat := (dbgTraceIfShared "array" xs).size
@[noinline] def ownB (b : @* ByteArray) : Nat := (dbgTraceIfShared "bytes" b).size
@[noinline] def ownS (s : @* String) : Nat := (dbgTraceIfShared "string" s).length
@[noinline] def ownRows (xs : @* Array (@* ByteArray)) : Nat := (dbgTraceIfShared "rows" xs).size

@[noinline] def mk (n : Nat) : @* Array Nat := Array.replicate n 7
@[noinline] def mkB (n : Nat) : @* ByteArray := (ByteArray.emptyWithCapacity n).push 0
@[noinline] def mkRows (n : Nat) : @* Array (@* ByteArray) :=
  (Array.emptyWithCapacity n).push (mkB n) |>.push (mkB n)

def tEmpty (n : Nat) : Nat :=
  own (Array.mkEmpty n) + own (Array.emptyWithCapacity n) + own (Array.emptyWithCapacity 0) +
    own (Array.replicate n 3) + ownB (ByteArray.emptyWithCapacity n) + ownB (ByteArray.emptyWithCapacity 0)

/-- `push` past the capacity moves the array. -/
def tPush (n : Nat) : Nat :=
  own ((mk n).push 1) + own ((Array.emptyWithCapacity 0).push 1) +
    own (((Array.emptyWithCapacity 1).push 1).push 2 |>.push 3)

def tPop (n : Nat) : Nat := own (mk n).pop

def tSet (n i : Nat) : Nat :=
  let xs := mk n
  let a := if h : i < xs.size then own (xs.set i 1 h) else own xs
  a + own ((mk n).set! i 1) + own ((mk n).setIfInBounds i 1)

def tUset (n : Nat) (i : USize) : Nat :=
  let xs := mk n
  if h : i.toNat < xs.size then own (xs.uset i 1 h) else own xs

def tSwap (n i j : Nat) : Nat :=
  let xs := mk n
  let a := if h : i < xs.size ∧ j < xs.size then own (xs.swap i j h.1 h.2) else own xs
  a + own ((mk n).swapIfInBounds i j)

def tRead (n i : Nat) : Nat :=
  let xs := mkRows n
  let a := if h : i < xs.size then ownB xs[i] else ownRows xs
  let ys := mkRows n
  let b := if h : i.toUSize.toNat < ys.size then ownB (ys.uget i.toUSize h) else ownRows ys
  a + b

/-- Reading leaves the array as it was. -/
def tReadKeep (n i : Nat) : Nat :=
  let xs := mk n
  let a := xs[i]! + xs.getD i 0 + xs.size + xs.usize.toNat
  a + own xs

def tBytes (n i : Nat) : Nat :=
  let b := mkB n
  let a := if h : i < b.size then ownB (b.set i 1 h) else ownB b
  let c := mkB n
  let d := if h : i.toUSize.toNat < c.size then ownB (c.uset i.toUSize 1 h) else ownB c
  a + d + ownB ((mkB n).set! i 1) + ownB ((mkB n).push 1)

def tCopy (n srcOff destOff len : Nat) : Nat :=
  let src := mkB n
  ownB (src.copySlice srcOff (ByteArray.emptyWithCapacity n) destOff len) +
    ownB (src.copySlice srcOff (mkB n) destOff len) + ownB src

/-- Not `"".pushn 'a' n`: for `n = 0` that is the literal, which every use of it shares. -/
@[noinline] def mkS (n : Nat) : @* String := claim% "a new string" (String.ofList (List.replicate n 'a'))

def tString (n : Nat) : Nat :=
  ownS ((mkS n).push 'b') + ownS (mkS n ++ "tail") + ownS (mkS n ++ "")

def tMark (n : Nat) : Nat :=
  own (mk n).markLinear + ownB (mkB n).markLinear

/-- Flushed, so that a panic's message on the other stream lands before the line it belongs to. -/
def say (s : String) : IO Unit := do
  IO.println s
  (← IO.getStdout).flush

def main : IO Unit := do
  say s!"empty {tEmpty 0} {tEmpty 4}"
  say s!"push {tPush 0} {tPush 4}"
  say s!"pop {tPop 0} {tPop 4}"
  say s!"set {tSet 4 1}"
  say s!"set, out of range {tSet 0 0}"
  say s!"uset {tUset 4 1} {tUset 4 9}"
  say s!"swap {tSwap 4 0 3} {tSwap 4 0 9} {tSwap 0 0 0}"
  say s!"read {tRead 2 1} {tRead 2 5}"
  say s!"read and keep {tReadKeep 4 1}"
  say s!"bytes {tBytes 4 0}"
  say s!"bytes, out of range {tBytes 4 3}"
  say s!"copy {tCopy 4 0 0 2} {tCopy 4 9 0 2} {tCopy 4 0 9 2} {tCopy 4 0 0 0} {tCopy 4 0 0 99}"
  say s!"string {tString 0} {tString 3}"
  say s!"mark {tMark 0} {tMark 3}"
