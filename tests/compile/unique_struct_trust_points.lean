/-!
A wrong uniqueness promise about a structure must cost a copy, never a wrong value.

`@*` is trusted without proof at `@[export]`/`@[extern]` boundaries. By default the generated code
tests the reference count before it writes to the cell of a `@*` structure in place
(`lean_ctor_ensure_exclusive`), so each of the programs below, which breaks a promise, prints the
values the source means. With `compiler.unique.elideExclusive` the test is dropped; the last
program keeps its promise and shows that the write is still done in place there.
-/

structure P where
  a : Nat
  b : Nat
deriving Inhabited

@[noinline] def mkP (n : Nat) : @* P := ⟨n + 100, n + 200⟩

/-! A `@*` function exported to C and imported again without the mark. -/

@[export unique_struct_trust_points_set]
def setAExp (p : @* P) (v : Nat) : @* P := { p with a := v }
@[extern "unique_struct_trust_points_set"]
opaque setAExt (p : P) (v : Nat) : P

@[noinline] def launderStruct (n : Nat) : Nat × Nat × Nat :=
  let x := mkP n
  ((setAExt x 1).a, (setAExt x 2).a, x.a)

/-! An `@[extern]` declaration whose result is marked `@*` but is its argument. -/

@[export unique_struct_trust_points_id]
def idPExp (p : P) : P := p
@[extern "unique_struct_trust_points_id"]
opaque trustP (p : P) : @* P

@[noinline] def mkShared (n : Nat) : P := ⟨n, n⟩

@[export unique_struct_trust_points_default]
def setA (p : @* P) (v : Nat) : @* P := { p with a := v }

@[noinline] def externResult (n : Nat) : Nat × Nat :=
  let x : P := mkShared n
  let y := setA (trustP x) 1
  (y.a, x.a)

/-! The same promise broken twice in a row, and a write to a scalar field. -/

structure Q where
  p : P
  k : UInt64
deriving Inhabited

@[export unique_struct_trust_points_bump]
def bumpExp (q : @* Q) : @* Q := { q with k := q.k + 1 }
@[extern "unique_struct_trust_points_bump"]
opaque bumpExt (q : Q) : Q

@[noinline] def mkQ (n : Nat) : Q := ⟨⟨n, n⟩, 5⟩

@[noinline] def launderScalar (n : Nat) : UInt64 × UInt64 × UInt64 × Nat :=
  let q := mkQ n
  let r := bumpExt (bumpExt q)
  ((bumpExt q).k, r.k, q.k, r.p.a + q.p.b)

/-! With the option, and a promise that is kept: no test, same result. -/

set_option compiler.unique.elideExclusive true in
@[export unique_struct_trust_points_elided]
def setAFast (p : @* P) (v : Nat) : @* P := { p with a := v }

@[noinline] def kept (n : Nat) : Nat × Nat × Nat × Nat :=
  let y := setAFast (mkP n) 1
  let z := setA (mkP n) 2
  (y.a, y.b, z.a, z.b)

/-!
The name of a function decides nothing. Only a `@[secret]` function and the helpers the compiler
makes from one are compiled without the test; a function that is merely declared under the name
of one, or under `CT` or `SecretBuffer`, is tested like any other.
-/

@[secret] def sec (a : UInt64) : UInt64 := a + 1
@[noinline] def sec.upd (p : @* P) (v : Nat) : P := { p with a := v }
@[noinline] def sec._redArg (p : @* P) (v : Nat) : P := { p with a := v }
namespace CT.State
@[noinline] def upd (p : @* P) (v : Nat) : P := { p with a := v }
end CT.State
@[noinline] def SecretBuffer.setA (p : @* P) (v : Nat) : P := { p with a := v }

/-! A real `@[secret]` function has no test: constant-time code may not branch on it. -/

@[secret]
structure Fe where
  a0 : UInt64
  a1 : UInt64

@[noinline] def mkFe (a0 a1 : UInt64) : @* Fe := ⟨a0, a1⟩
@[noinline, secret] def feSet (b : @* Fe) (v : UInt64) : @* Fe := { b with a0 := v }
@[noinline, secret] def feSum (x : @* Fe) : UInt64 := declassify% "sum" (x.a0 + x.a1)

@[noinline] def byName (n : Nat) : (Nat × Nat) × (Nat × Nat) × (Nat × Nat) × (Nat × Nat) :=
  let x := mkShared n
  let y1 := sec.upd (trustP x) 1
  let y2 := CT.State.upd (trustP x) 2
  let y3 := SecretBuffer.setA (trustP x) 3
  let y4 := sec._redArg (trustP x) 4
  ((y1.a, x.a), (y2.a, x.a), (y3.a, x.a), (y4.a, x.a))

/-!
The test survives the passes after it: a function that also has a stack-allocated cell, a loop
that calls itself, and a `for` loop whose state the compiler takes apart into scalars (the loop
then works on its own copy and writes to no cell it was given).
-/

structure W where
  x : UInt64
  y : UInt64
deriving Inhabited

@[noinline] def sumW (v : @& W) : UInt64 := v.x + v.y

@[export unique_struct_trust_points_stack]
def stackAndWrite (p : @* P) (a b : UInt64) : @* P :=
  let w : W := ⟨a, b⟩
  { p with a := (sumW w).toNat }
@[extern "unique_struct_trust_points_stack"]
opaque stackAndWriteExt (p : P) (a b : UInt64) : P

@[export unique_struct_trust_points_loop]
partial def loopW (n : UInt64) (s : @* W) : @* W :=
  if n == 0 then s else loopW (n - 1) { s with x := s.x + n }
@[extern "unique_struct_trust_points_loop"]
opaque loopWExt (n : UInt64) (s : W) : W

@[export unique_struct_trust_points_for]
def forW (n : Nat) (s : @* W) : @* W := Id.run do
  let mut s := s
  for i in *...n do
    s := { s with y := s.y + i.toUInt64 }
  return s
@[extern "unique_struct_trust_points_for"]
opaque forWExt (n : Nat) (s : W) : W

@[noinline] def mkSharedW (n : Nat) : W := ⟨n.toUInt64, 2⟩

@[noinline] def laterPasses (n : Nat) : (Nat × Nat) × (UInt64 × UInt64) × (UInt64 × UInt64) :=
  let p := mkShared n
  let w := mkSharedW n
  let p' := stackAndWriteExt p 30 4
  let w1 := loopWExt 5 w
  let w2 := forWExt 4 w
  ((p'.a, p.a), (w1.x, w.x), (w2.y, w.y))

def main (args : List String) : IO Unit := do
  let n := 7 + args.length
  IO.println (repr (launderStruct n))
  IO.println (repr (externResult n))
  IO.println (repr (launderScalar n))
  IO.println (repr (kept n))
  IO.println (repr (byName n))
  IO.println (repr (laterPasses n))
  IO.println (feSum (feSet (mkFe n.toUInt64 2) 5))
