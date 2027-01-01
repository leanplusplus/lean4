structure Ac where
  x : UInt64
  y : UInt64

set_option compiler.unique.debug true in
@[noinline] def loopC (n : Nat) (acc : Ac) : UInt64 × UInt64 :=
  match n with
  | 0 => (acc.x + 1, acc.y + 2)
  | k + 1 => loopC k { x := acc.x + acc.y, y := acc.y + 3 }

@[noinline] def fwd (n : Nat) (a : Ac) : UInt64 × UInt64 :=
  if n > 100 then (0, 0) else loopC n a

def main : IO Unit := do
  IO.println (fwd 10 ⟨1, 2⟩)
  IO.println (fwd 0 ⟨1, 2⟩)
