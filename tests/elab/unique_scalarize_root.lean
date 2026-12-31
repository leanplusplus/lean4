/-!
`ScalarizeLoops` moves the body of a loop with a pair accumulator to `loop._scalar` and leaves an
`@[inline]` wrapper under the name `loop`. The body is still checked where it was written: the
verdict is the same with the pass on and off, and it is reported in `loop`, not in its callers.
-/
@[noinline] def sink (a : @* Array Nat) : UInt32 := (a.push 1).size.toUInt32

/--
error: `sink` needs `a` unique (`@*`), but in `loop` the value passed may have another reference
-/
#guard_msgs in
def loop (xs : Array Nat) (i : Nat) (acc : UInt32 × UInt32) : UInt32 × UInt32 :=
  match i with
  | 0 => acc
  | i + 1 =>
    match acc with
    | (a, b) => loop xs i (a + sink xs, b + 1)

/--
error: `sink` needs `a` unique (`@*`), but in `loopRef` the value passed may have another reference
-/
#guard_msgs in
set_option compiler.scalarizeLoops false in
def loopRef (xs : Array Nat) (i : Nat) (acc : UInt32 × UInt32) : UInt32 × UInt32 :=
  match i with
  | 0 => acc
  | i + 1 =>
    match acc with
    | (a, b) => loopRef xs i (a + sink xs, b + 1)

/-! A loop that asks for nothing is accepted both ways. -/
def sum (xs : Array Nat) (i : Nat) (acc : UInt32 × UInt32) : UInt32 × UInt32 :=
  match i with
  | 0 => acc
  | i + 1 =>
    match acc with
    | (a, b) => sum xs i (a + xs.size.toUInt32, b + 1)

/-- info: (6, 3) -/
#guard_msgs in
#eval sum #[1, 2] 3 (0, 0)

/-! A `_scalar` that its author wrote is an ordinary function, reported under its own name. -/
def g (xs : Array Nat) : Nat := xs.size

/--
error: `sink` needs `a` unique (`@*`), but in `g._scalar` the value passed may have another reference
-/
#guard_msgs in
def g._scalar (xs : Array Nat) (n : UInt32) : UInt32 := n + sink xs
