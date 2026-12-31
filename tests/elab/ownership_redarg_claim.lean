/-!
Regression tests for `claim%` inside `_redArg` declarations (issue #14).

When `ReduceArity` splits a plain-typed declaration with an unused or polymorphic parameter into
`f._redArg` plus an inline wrapper `f`, `Uniqueness.checkBatch` must not mark `f` as an unchecked
template in `failedDeclsExt`, which previously caused `OwnershipCheck` to skip `f._redArg` and
silently accept false `claim%` annotations.
-/

structure PairVal where
  a : Nat
  b : Nat

@[noinline] def mkPairVal (n : Nat) : PairVal := { a := n, b := n }
@[noinline] def bumpPairVal (p : @* PairVal) : @* PairVal := { p with a := p.a + 1 }
@[noinline] def bothPairVal (p q : PairVal) : Nat := p.a * 100 + q.a

/--
error: ownership [E0003]: in `falseClaimRed._redArg`, `p` violates uniqueness or aliasing exclusivity (`@*`)
-/
#guard_msgs in
@[noinline] def falseClaimRed (_unused : Nat) (n : Nat) : Nat :=
  let p := mkPairVal n
  let q := bumpPairVal (claim% "mine" p)
  bothPairVal p q

/--
error: ownership [E0003]: in `falseClaimPoly._redArg`, `p` violates uniqueness or aliasing exclusivity (`@*`)
-/
#guard_msgs in
@[noinline] def falseClaimPoly {α : Type} (n : Nat) : Nat :=
  let p := mkPairVal n
  let q := bumpPairVal (claim% "mine" p)
  bothPairVal p q

/-! An unused typeclass parameter dropped by `ReduceArity` must not hide `p._redArg` as a template. -/
/--
error: ownership [E0003]: in `falseClaimInst._redArg`, `p` violates uniqueness or aliasing exclusivity (`@*`)
-/
#guard_msgs in
set_option compiler.unique.keepRejected true in
@[noinline] def falseClaimInst {α : Type} [Inhabited α] (n : Nat) : Nat :=
  let p := mkPairVal n
  let q := bumpPairVal (claim% "mine" p)
  bothPairVal p q

#guard_msgs in
def callFalseClaimInst (n : Nat) : Nat :=
  falseClaimInst (α := Nat) n

/-! A valid `claim%` inside a `_redArg` declaration (with unused value or typeclass parameter) still passes cleanly. -/
#guard_msgs in
@[noinline] def validClaimRed (_unused : Nat) (n : Nat) : @* PairVal :=
  let p := mkPairVal n
  bumpPairVal (claim% "mine" p)

#guard_msgs in
@[noinline] def validClaimInst {α : Type} [Inhabited α] (n : Nat) : @* PairVal :=
  let p := mkPairVal n
  bumpPairVal (claim% "mine" p)

#guard_msgs in
def callValidClaimInst (n : Nat) : Nat :=
  (validClaimInst (α := Nat) n).a
