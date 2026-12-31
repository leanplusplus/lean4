/-!
A value read out of a unique array is a second reference to an element while the array is held.
Once the array is given up, the value is the only reference, and a `@*` parameter may take it.
The first check counts holders and accepts. The stamp such a binding gets says "unique where it
is used", not "unique where it is bound": the second check, after reference counting, reads it as
unique, and nothing writes in place on the strength of it (`unique_alias_stamp.lean`).

Each definition here was refused by the second check (`E0003`, on a compiler-made name) while
the stamp of an aliased binding was dropped altogether.
-/

@[noinline] def mk (n : Nat) : @* Array Nat := Array.replicate n 7
@[noinline] def bump (xs : @* Array Nat) (i : Nat) : @* Array Nat :=
  (dbgTraceIfShared "manual" xs).set! i 0
@[noinline] def rows (n : Nat) : @* Array (@* Array Nat) :=
  ((Array.mkEmpty 3).push (mk n)).push (mk (n+1))

/-! Read the last element, pop the array, then own the element. -/
@[noinline] def popBump (cs : @* Array (@* Array Nat)) : Nat :=
  match cs.back? with
  | none => 0
  | some a =>
    let cs := cs.pop
    cs.size + (bump a 0).size

/-- info: 4 -/
#guard_msgs in
#eval popBump (rows 2)

/-! The same with a structure as the element, and a `@*` field taken out of it. -/
structure RowF where
  buf : @* Array Nat
  other : Array Nat
instance : Inhabited RowF := ⟨{ buf := #[], other := #[] }⟩
@[noinline] def RowF.steal (c : @* RowF) : @* Array Nat := c.buf
@[noinline] def mkRowF (n : Nat) : @* RowF := { buf := mk (n + 1), other := mk (n + 2) }
@[noinline] def rowsF (n : Nat) : @* Array (@* RowF) :=
  ((Array.mkEmpty 3).push (mkRowF n)).push (mkRowF (n + 1)) |>.push (mkRowF (n + 2))

@[noinline] def popSteal (cs : @* Array (@* RowF)) (i : Nat) : Nat :=
  match cs[i]? with
  | none => 0
  | some r1 =>
    let cs := cs.pop
    cs.size + (bump r1.steal 0).size

/-- info: 5 -/
#guard_msgs in
#eval popSteal (rowsF 2) 0

/-- info: 7 -/
#guard_msgs in
#eval popSteal (rowsF 2) 2

/-! The result of a specialised helper that may return an argument its caller still holds
(`fuzz-rec`, seed 10, program 41). `b0` is dead where `c` is passed on. -/
def bumpI (xs : @* Array Nat) (i : Nat) : @* Array Nat := (dbgTraceIfShared "manual" xs).set! i 0
@[specialize] partial def r41 (_f : Nat → Nat) : Array Nat → Array Nat → Nat → Nat → Array Nat
  | a, o, n, k =>
    if n == 0 then if a.size > o.size then a else o else
      let c1 := bumpI a 0
      c1.push (k)
def f41 (_s : Array Nat) (n : Nat) (flag : Bool) : Nat :=
  let a0 := mk (n + 1)
  let b0 := mk (n + 2)
  let c := r41 (· + 1) a0 (if flag then b0 else b0) n 0
  b0.size + (bumpI c 0).size
@[noinline] def g41 (n : Nat) (flag : Bool) : Nat :=
  let s := mk (n + 3)
  f41 s n flag + s.size

/-- info: 13 -/
#guard_msgs in
#eval g41 2 true

/-- info: 7 -/
#guard_msgs in
#eval g41 0 false
