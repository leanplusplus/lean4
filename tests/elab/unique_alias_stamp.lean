/-!
A value read out of a unique array is a second reference to an element for as long as the array
is held. A later demand may find it unique, once the array is gone or the alias is dead, but that
says nothing about the alias where it is bound. The binding used to be stamped unique all the
same, and `expandResetReuse` then reused its cell without testing the reference count: the element
still in the array was overwritten in place.

This file is not compiled with `compiler.unique.debug`: there the exclusivity tests are kept and
nothing shows. It sets `compiler.unique.elideExclusive`, so that an update of a structure has no
guard before its write in place and relies on the stamp alone. The option changes nothing for the
arrays here: the `#eval`s run in the interpreter, which calls the ordinary array primitives, and
those test the reference count. Only generated C uses the untested ones
(`tests/compile/unique_elide_exclusive.lean`).
-/

set_option compiler.unique.elideExclusive true

structure Row where
  buf : @* Array Nat
  tag : Nat

@[noinline] def mkBuf (n : Nat) : @* Array Nat := Array.replicate n 7

@[noinline] def mkRows (n : Nat) : @* Array (@* Row) :=
  ((Array.mkEmpty 2).push { buf := mkBuf n, tag := 1 }).push { buf := mkBuf n, tag := 2 }

@[noinline] def firstTag (cs : @* Array (@* Row)) : Nat :=
  match cs[0]? with
  | some r => r.tag
  | none => 0

@[noinline] def tag0 (cs : Array Row) : Nat :=
  match cs[0]? with
  | some r => r.tag
  | none => 0

/-! `r` is dead at `firstTag cs`, so the rows are unique there. The new row must not be built in
the cell of `r`, which is still row `i` of the array. -/
@[noinline] def aliasThenStore (i j : Nat) : Nat :=
  let cs := mkRows 3
  match cs[i]? with
  | none => 0
  | some r =>
    let cs := cs.set! j { buf := mkBuf 1, tag := r.tag + 100 }
    firstTag cs

/-- info: 1 -/
#guard_msgs in
#eval aliasThenStore 0 1

/-- info: 101 -/
#guard_msgs in
#eval aliasThenStore 0 0

/-! The demand and the reuse are in different branches, and the alias is bound before both. -/
@[noinline] def aliasBranch (b : Bool) (i j : Nat) : Nat :=
  let cs := mkRows 3
  match cs[i]? with
  | none => 0
  | some r =>
    if b then r.tag + firstTag cs
    else
      let cs := cs.set! j { buf := mkBuf 1, tag := r.tag + 100 }
      tag0 cs

/-- info: 1 -/
#guard_msgs in
#eval aliasBranch false 0 1

/-- info: 2 -/
#guard_msgs in
#eval aliasBranch true 0 1

/-! The program the random tests found (`fuzz-rows`, seed 8, program 47, helpers inlined, normal
build with a hand-written marker). Row `i` ended up in two slots, and `bump` was handed a buffer
with two references. -/
@[noinline] def mk (n : Nat) : @* Array Nat := Array.replicate n 7
@[inline] def bump (xs : @* Array Nat) (i : Nat) : @* Array Nat :=
  (dbgTraceIfShared "manual" xs).set! i 0
structure RowF where
  buf : @* Array Nat
  other : Array Nat
instance : Inhabited RowF := ⟨{ buf := #[], other := #[] }⟩
@[inline] def RowF.bumpBuf (c : @* RowF) : @* RowF := { c with buf := bump c.buf 0 }
@[inline] def bumpRowsF (cs : @* Array (@* RowF)) : @* Array (@* RowF) := cs.map (·.bumpBuf)
@[inline] def mkRowF (n : Nat) : @* RowF := { buf := mk (n + 1), other := mk (n + 2) }
@[inline] def rowsF (n : Nat) : @* Array (@* RowF) :=
  ((Array.mkEmpty 3).push (mkRowF n)).push (mkRowF (n + 1)) |>.push (mkRowF (n + 2))
@[inline] def f47 (cs : @* Array (@* RowF)) (s : Array Nat) (i j : Nat) : Nat :=
  let cs := cs.set! j (mkRowF (i + 9))
  match cs[i]? with
  | none => 0
  | some r1 =>
    let a2 := r1.other
    let cs := cs.set! j (mkRowF (i + 9))
    r1.other.size + (bumpRowsF cs).size + a2.size + s.size
@[noinline] def g47 (n i j : Nat) : Nat :=
  let s := mk (n + 3)
  f47 (rowsF n) s i j + s.size

/-- info: 21 -/
#guard_msgs in
#eval g47 2 0 1

/-- info: 35 -/
#guard_msgs in
#eval g47 2 0 0
