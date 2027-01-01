import Lean.Compiler.ValueTypeAttr
import Lean.Compiler.ZeroAllocAttr
import Init.Data.MutByteSlice

/-!
Native compile+run test for verified `@[zero_alloc]` functions.
-/

@[value_type] structure PairV where
  a : UInt32
  b : UInt16

@[zero_alloc, noinline]
def goodScalarLoop (n : UInt32) : UInt64 := Id.run do
  let mut acc : UInt64 := 0
  let mut i : UInt32 := 0
  while i < n do
    acc := acc + i.toUInt64 * 3 + 1
    i := i + 1
  return acc

@[zero_alloc, noinline]
def goodUnboxedPair (k : UInt32) (flag : Bool) : BaseIO (UInt16 × Bool) := do
  if k == 0 then return (0, false)
  return ((k &&& 0xFFFF).toUInt16, flag)

@[zero_alloc, noinline]
def goodNatCmp (a b : @& Nat) : Bool :=
  a < b || a == b

@[zero_alloc, noinline]
def goodVT (v : PairV) : UInt64 :=
  v.a.toUInt64 + v.b.toUInt64 * 5

def main (args : List String) : IO Unit := do
  let n := (args.length + 10).toUInt32
  let (p, b) ← goodUnboxedPair 42 true
  let cmp := goodNatCmp (args.length + 3) 4
  let vt := goodVT { a := n, b := 7 }
  IO.println s!"{goodScalarLoop n} {p} {b} {cmp} {vt}"
