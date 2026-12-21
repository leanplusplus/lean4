/-!
End-to-end compilation and `.secret.json` manifest emission test for Silo-style constant-time
`@[secret]` kernels (`Fe` in-place arithmetic, `CT.select64` masking, constant-time equality,
`@pub` parameter gating, and `@*` deterministic heap zeroization).
-/

@[secret]
structure Fe where
  a0 : UInt64
  a1 : UInt64
  a2 : UInt64
  a3 : UInt64

def feC : UInt64 := 0x1000003D1

@[noinline]
def mkFe (a0 a1 a2 a3 : UInt64) : @* Fe :=
  ⟨a0, a1, a2, a3⟩

@[inline, secret]
def carryOf (a b s : UInt64) : UInt64 :=
  ((a &&& b) ||| ((a ||| b) &&& ~~~s)) >>> 63

@[noinline, secret]
def feAddInPlace (a : @& Fe) (b : @* Fe) : @* Fe :=
  let s0 := a.a0 + b.a0
  let k0 := carryOf a.a0 b.a0 s0
  let s1 := a.a1 + b.a1 + k0
  let k1 := carryOf a.a1 b.a1 s1
  let s2 := a.a2 + b.a2 + k1
  let k2 := carryOf a.a2 b.a2 s2
  let s3 := a.a3 + b.a3 + k2
  let k3 := carryOf a.a3 b.a3 s3
  let m1 := CT.mask64 k3
  let r0 := s0 + (feC &&& m1)
  let c0 := carryOf s0 (feC &&& m1) r0
  let r1 := s1 + c0
  let c1 := carryOf s1 0 r1
  let r2 := s2 + c1
  let c2 := carryOf s2 0 r2
  let r3 := s3 + c2
  ⟨r0, r1, r2, r3⟩

@[noinline, secret]
def feSelectInPlace (bit : UInt64) (a : @& Fe) (b : @* Fe) : @* Fe :=
  let m := CT.mask64 bit
  ⟨CT.select64 m a.a0 b.a0,
   CT.select64 m a.a1 b.a1,
   CT.select64 m a.a2 b.a2,
   CT.select64 m a.a3 b.a3⟩

@[noinline, secret]
def feCtEq (a b : @& Fe) : Bool :=
  let d := (a.a0 ^^^ b.a0) ||| (a.a1 ^^^ b.a1) ||| (a.a2 ^^^ b.a2) ||| (a.a3 ^^^ b.a3)
  let z := declassify% "eq" (CT.isZero64 d)
  z == 1

@[export silo_fe_consume_wipe, noinline, secret]
def feConsumeWipe (x : @* Fe) : UInt64 :=
  declassify% "sum" (x.a0 + x.a1 + x.a2 + x.a3)

@[export silo_pub_mix_wipe, noinline, secret]
def pubMixWipe (pubFlag : @pub Bool) (pubMask : @pub UInt64) (x : @* Fe) : UInt64 :=
  let v := if pubFlag then x.a0 ^^^ pubMask else x.a1 ^^^ pubMask
  declassify% "res" v

@[export silo_consume_two, noinline, secret]
def consumeTwo (a b : @* Fe) : UInt64 :=
  declassify% "xor" ((a.a0 ^^^ b.a0) + (a.a1 ^^^ b.a1) + (a.a2 ^^^ b.a2) + (a.a3 ^^^ b.a3))

@[export silo_add_consume_first, noinline, secret]
def addConsumeFirst (a : @* Fe) (b : @* Fe) : @* Fe :=
  ⟨a.a0 ^^^ b.a0, a.a1 ^^^ b.a1, a.a2 ^^^ b.a2, a.a3 ^^^ b.a3⟩

@[export silo_ct_select_word, noinline, secret]
def ctSelectWord (bit a b : UInt64) : UInt64 :=
  CT.select64 (CT.mask64 bit) a b

def main : IO Unit := do
  let a := mkFe 10 20 30 40
  let b := mkFe 1 2 3 4
  let added := feAddInPlace a b
  let eq1 := feCtEq added added
  let sel := feSelectInPlace 1 a added
  let eq2 := feCtEq sel a
  let sum := feConsumeWipe sel
  let mixed := pubMixWipe true 0xFF (mkFe 0x10 0x20 0x30 0x40)
  let xor2 := consumeTwo (mkFe 7 8 9 10) (mkFe 1 2 3 4)
  let xored := addConsumeFirst (mkFe 5 6 7 8) (mkFe 1 2 3 4)
  let sumXored := feConsumeWipe xored
  let _ := feConsumeWipe a
  let w := declassify% "sel" (ctSelectWord 1 0xAA 0x55)
  IO.println s!"eq1={eq1} eq2={eq2} sum={sum} mixed={mixed} xor2={xor2} sumXored={sumXored} w={w}"
