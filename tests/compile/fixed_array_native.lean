import Init.Data.FixedArray
import Lean.Compiler.ValueTypeAttr

/-!
Native compile+run tests for `FixedArray` fixes from REVIEW-ergonomics-v5:
- Blocker 7: `FixedArray.getD` bound and default check for `@[value_type]` (and scalar) elements (`y1`)
- Blocker 10: `FixedArray` element value reused elsewhere is not elided (`u6`)
-/

@[value_type] structure P where
  x : UInt32
  y : UInt64

@[value_type] structure V where
  a : UInt32
  b : UInt8

@[noinline] def atStruct (n : UInt32) (i : Nat) : UInt64 :=
  let a := FixedArray.replicate 4 ({ x := n, y := 7 } : P)
  let p := a.getD i { x := 111, y := 222 }
  p.x.toUInt64 + p.y

@[noinline] def atScalar (n : UInt32) (i : Nat) : UInt32 :=
  let a := FixedArray.replicate 4 n
  a.getD i 999

@[noinline] def dual2 (n : UInt32) : UInt64 × V :=
  let v : V := { a := n, b := 9 }
  let a := FixedArray.replicate 4 v
  let a := a.setU32 1 { a := n + 1, b := 3 }
  ((a.getU32 0).a.toUInt64 * 100 + (a.getU32 1).a.toUInt64, v)

def main : IO Unit := do
  let r ← IO.mkRef (5 : UInt32)
  let n ← r.get
  IO.println s!"y1={atStruct n 0} {atStruct n 4} {atStruct n 9}"
  IO.println s!"ys={atScalar n 0} {atScalar n 4} {atScalar n 99999999999999999999999}"
  let d := dual2 (n + 5)
  IO.println s!"u6={d.1} {d.2.a} {d.2.b}"
