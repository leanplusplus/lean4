/-!
`Lean.effectThen a k` evaluates `a` for its effect and then runs `k ()`, and the compiler puts the
body of `k` in place instead of making a closure for it (`Lean.Compiler.LCNF.lowerEffectThen`).

Each function below marks numbered sites the way a coverage tool does; `main` then checks how often
each site was reached. A probe that was dropped, merged with another, moved out of its function or
moved into a branch shows up as a wrong count. The loop of three million turns overflows the stack
if the continuation's tail call is lost.
-/

initialize hits : IO.Ref (Array Nat) ← IO.mkRef (Array.replicate 16 0)

@[noinline, never_extract] unsafe def markImpl (site : USize) : Bool :=
  unsafeBaseIO do
    hits.modify fun a => a.modify site.toNat (· + 1)
    return true

/-- A hidden effect behind a pure type, like the probe of a coverage runtime. -/
@[implemented_by markImpl, noinline, never_extract] def mark (_site : USize) : Bool := true

/-- One site on entry and one in each branch. -/
def branchy (n : Nat) : Nat :=
  Lean.effectThen (mark 1) fun _ =>
    if n > 3 then Lean.effectThen (mark 2) fun _ => n + 1
    else Lean.effectThen (mark 3) fun _ => n * 2

/-- A site before a match whose arms use different values: it must not follow either into an arm. -/
def beforeMatch (b : Bool) (x y : Nat) : Nat :=
  Lean.effectThen (mark 4) fun _ =>
    let big := x * 1000003
    let other := y * 7
    match b with
    | true => big
    | false => other

/-- One hit a turn, and the recursive call stays a tail call. -/
def loop (n acc : Nat) : Nat :=
  Lean.effectThen (mark 5) fun _ =>
    match n with
    | 0 => acc
    | n + 1 => loop n (acc + 1)

/-- A body that is closed but for its site: the site is not moved out to run once at start. -/
def constant (n : Nat) : Nat := Lean.effectThen (mark 6) fun _ => 42 + n

def inIO (n : Nat) : IO Nat := do
  let r ← Lean.effectThen (mark 7) fun _ => pure (n + 1)
  Lean.effectThen (mark 8) fun _ => pure (r * 2)

/-- The continuation is a function the caller passed, not a `fun` written here. -/
@[noinline] def viaParam (k : Unit → Nat) : Nat := Lean.effectThen (mark 9) k

/-- `effectThen` as a function value, which no rewrite reaches. -/
@[noinline] def asValue (f : Bool → (Unit → Nat) → Nat) : Nat := f (mark 10) fun _ => 5

/-- The same site twice on one path is two hits. -/
def twice (n : Nat) : Nat :=
  let a := Lean.effectThen (mark 11) fun _ => n + 1
  let b := Lean.effectThen (mark 11) fun _ => n + 2
  a + b

@[secret] structure Key where
  a0 : UInt64
  a1 : UInt64

/-- The continuation uses a `@[secret]` value, which a closure may not capture. -/
@[noinline] def withKey (d : @& Key) : UInt64 :=
  Lean.effectThen (mark 12) fun _ => declassify% "test: a public word" d.a0

def main : IO Unit := do
  let mut sum := 0
  sum := sum + branchy 1 + branchy 5 + branchy 6
  sum := sum + beforeMatch true 2 3 + beforeMatch false 2 3
  sum := sum + loop 3000000 0
  sum := sum + constant 1 + constant 2
  sum := sum + (← inIO 1) + (← inIO 2)
  sum := sum + viaParam (fun _ => sum) + viaParam (fun _ => 1)
  sum := sum + asValue Lean.effectThen
  sum := sum + twice 1 + twice 2
  sum := sum + (withKey ⟨7, 8⟩).toNat
  IO.println s!"sum {sum}"
  let h ← hits.get
  for site in [1:13] do
    IO.println s!"site {site}: {h[site]!}"
