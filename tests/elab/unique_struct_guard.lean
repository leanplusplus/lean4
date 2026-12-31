/-!
A write in place to a structure that a `@*` contract says is unique is guarded by default: a
cell that another reference still holds is copied first. This is the interpreter's side of
`tests/compile/unique_struct_trust_points.lean`; there the promise is broken across an
`@[extern]` boundary, which the interpreter cannot call. Here the check rejects the caller, and
`compiler.unique.keepRejected` runs it all the same.
-/

structure P where
  a : Nat
  b : Nat
deriving Inhabited

@[noinline] def mkP (n : Nat) : @* P := ⟨n + 100, n + 200⟩

@[noinline] def setA (p : @* P) (v : Nat) : @* P := { p with a := v }

set_option compiler.unique.elideExclusive true in
@[noinline] def setAElided (p : @* P) (v : Nat) : @* P := { p with a := v }

/-- info: (1, 207) -/
#guard_msgs in
#eval let y := setA (mkP 7) 1; (y.a, y.b)

/-- info: (1, 207) -/
#guard_msgs in
#eval let y := setAElided (mkP 7) 1; (y.a, y.b)

set_option compiler.unique.keepRejected true

/--
error: `setA` needs `p` unique (`@*`), but in `usedAfter` the value passed may have another reference
-/
#guard_msgs in
@[noinline] def usedAfter (n : Nat) : Nat × Nat :=
  let x := mkP n
  let y := setA x 1
  (y.a, x.a)

/-- info: (1, 107) -/
#guard_msgs in
#eval usedAfter 7

/-! The guard is in the code the interpreter runs, as a call that gives back the cell or a copy. -/

/--
trace: [Compiler.IR] [result]
    def setB (x_1 : obj) (x_2 : tobj) : obj :=
      let x_3 : tobj := proj[0] x_1;
      let x_4 : obj := Lean.Internal.ensureExclusiveCtor ◾ x_1;
      let x_5 : tobj := proj[1] x_4;
      dec x_5;
      set x_4[1] := x_2;
      ret x_4
-/
#guard_msgs in
set_option trace.compiler.ir.result true in
@[noinline] def setB (p : @* P) (v : Nat) : @* P := { p with b := v }
