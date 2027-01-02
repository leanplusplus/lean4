structure Ac where
  x : UInt64
  y : UInt64

set_option compiler.stackAlloc false in
@[noinline] def loopC (n : Nat) (acc : Ac) : UInt64 × UInt64 :=
  match n with
  | 0 => (acc.x + 1, acc.y + 2)
  | k + 1 => loopC k { x := acc.x + acc.y, y := acc.y + 3 }

-- not a forwarder: reads the result and builds a new pair
@[noinline] def swapC (n : Nat) (a : Ac) : UInt64 × UInt64 :=
  let r := loopC n a
  (r.2 + 1, r.1)

@[noinline] def useSwap (n : Nat) : UInt64 :=
  let (p, q) := swapC n ⟨1, 2⟩
  p * 100 + q

def main : IO Unit := do
  IO.println (useSwap 10)
  IO.println (swapC 0 ⟨1, 2⟩)
