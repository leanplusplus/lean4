/-!
A secret inside a secret. Reading the inner one's fields while the outer one is dropped must not
free the inner one twice, and reading one secret of a pair must leave the other wiped, not
leaked. Both ran into a failed assertion (or did not terminate) before the outer wipe learned to
release a child that something else still holds.
-/

@[secret] structure Inner where
  a : UInt64
  b : UInt64

@[secret] structure Outer where
  inner : Inner
  c : UInt64

@[secret] structure Pair where
  fst : Inner
  snd : Inner

@[secret, noinline] def useOuter (pubFlag : @pub Bool) (o : @* Outer) : UInt64 :=
  if pubFlag then 0 else o.inner.a ^^^ o.inner.b ^^^ o.c

@[secret, noinline] def sumFst (p : @* Pair) : UInt64 := p.fst.a + p.fst.b

@[noinline] def mkOuter (n : UInt64) : @* Outer := { inner := { a := n, b := n + 1 }, c := n + 2 }

@[noinline] def mkPair (n : UInt64) : @* Pair := { fst := { a := n, b := n + 1 }, snd := { a := n + 2, b := n + 3 } }

def main : IO Unit := do
  let n := (← IO.monoNanosNow).toUInt64 % 7 + 3
  let x := useOuter false (mkOuter n)
  IO.println (declassify% "test" (x == (n ^^^ (n + 1) ^^^ (n + 2))))
  let y := useOuter true (mkOuter n)
  IO.println (declassify% "test" (y == 0))
  let z := sumFst (mkPair n)
  IO.println (declassify% "test" (z == n + (n + 1)))
