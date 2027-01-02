/-!
A shared array in a structure that is represented by its one field, passed to a loop through a type
that depends on a value. The array was taken as unique, so with the exclusivity test elided the
caller's own array was overwritten.
-/
set_option compiler.unique.elideExclusive true

structure Wrapped where
  a : Array Nat
  s : ST.Internal.Void Nat

def Ty : Bool → Type
  | true => Wrapped
  | false => Nat

@[noinline] def mk (n : Nat) : Array Nat := Array.range n
@[noinline] def eat (a : @* Array Nat) : Nat := (a.push 1).size
@[noinline] def eatIO (a : @* Array Nat) : BaseIO Nat := return (a.push 1).size

@[specialize] def lp (f : Nat → Nat) (b : Bool) (h : b = true) (n : Nat) (w : Ty b) : Array Nat :=
  match n with
  | 0 => let q : Wrapped := cast (by rw [h]; rfl) w; q.a.set! 0 (f 7)
  | n+1 => if eat (Array.replicate 2 n) == 0 then #[] else lp f b h n w

@[specialize] def lpIO (f : Nat → Nat) (b : Bool) (h : b = true) (n : Nat) (w : Ty b) :
    BaseIO (Array Nat) := do
  match n with
  | 0 => let q : Wrapped := cast (by rw [h]; rfl) w; return q.a.set! 0 (f 7)
  | n+1 => if (← eatIO (Array.replicate 2 n)) == 0 then return #[] else lpIO f b h n w

@[noinline] def pureLoop (xs : Array Nat) (n : Nat) (b : Bool) : Array Nat :=
  if h : b = true then
    lp (· + 0) b h n (cast (by rw [h]; rfl) (Wrapped.mk xs (ST.Internal.Void.mk n)))
  else xs

@[noinline] def ioLoop (xs : Array Nat) (n : Nat) (b : Bool) : BaseIO (Array Nat) :=
  if h : b = true then
    lpIO (· + 0) b h n (cast (by rw [h]; rfl) (Wrapped.mk xs (ST.Internal.Void.mk n)))
  else return xs

def main (args : List String) : IO Unit := do
  let n := args.length + 3
  let xs := mk n
  let ys := pureLoop xs n (n == 3)
  IO.println s!"{(xs, ys)}"
  let us := mk n
  let vs ← ioLoop us n (n == 3)
  IO.println s!"{(us, vs)}"
