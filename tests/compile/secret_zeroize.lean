/-!
End-to-end compiled execution test for `@[secret]` field elements (`Fe`), `@*` in-place reuse,
`@&` lending, `CT.*` constant-time primitives, `declassify%`, `@[secret scrub]`, deterministic
heap zeroization (`lean_wipe_free_ctor`), and fixed-capacity `SecretBuffer`.
-/

@[secret]
structure Fe where
  a0 : UInt64
  a1 : UInt64
  a2 : UInt64
  a3 : UInt64

def feC : UInt64 := 0x1000003D1

@[noinline, secret]
def mkFe (a0 a1 a2 a3 : UInt64) : @* Fe :=
  ⟨a0, a1, a2, a3⟩

@[inline, secret]
def carryOf (a b s : UInt64) : UInt64 :=
  ((a &&& b) ||| ((a ||| b) &&& ~~~s)) >>> 63

@[inline, secret]
def adc (a b k : UInt64) : UInt64 × UInt64 :=
  let s := a + b + k
  (s, carryOf a b s)

@[inline, secret]
def mulWide (a b : UInt64) : UInt64 × UInt64 :=
  let low32 : UInt64 := 0xFFFFFFFF
  let a0 := a &&& low32
  let a1 := a >>> 32
  let b0 := b &&& low32
  let b1 := b >>> 32
  let p00 := a0 * b0
  let p01 := a0 * b1
  let p10 := a1 * b0
  let p11 := a1 * b1
  let mid := (p00 >>> 32) + (p01 &&& low32) + (p10 &&& low32)
  (p11 + (p01 >>> 32) + (p10 >>> 32) + (mid >>> 32), (p00 &&& low32) + (mid <<< 32))

@[inline, secret]
def mulAdd (a b c d : UInt64) : UInt64 × UInt64 :=
  let (h, l) := mulWide a b
  let (l, k1) := adc l c 0
  let (l, k2) := adc l d 0
  (h + k1 + k2, l)

@[inline, secret]
def canonWords (u0 u1 u2 u3 : UInt64) : UInt64 × UInt64 × UInt64 × UInt64 :=
  let (v0, k) := adc u0 feC 0
  let (v1, k) := adc u1 0 k
  let (v2, k) := adc u2 0 k
  let (v3, k) := adc u3 0 k
  let m := CT.mask64 k
  (CT.select64 m v0 u0, CT.select64 m v1 u1, CT.select64 m v2 u2, CT.select64 m v3 u3)

@[noinline, secret]
def feAddInPlace (a : @& Fe) (b : @* Fe) : @* Fe :=
  let (s0, k) := adc a.a0 b.a0 0
  let (s1, k) := adc a.a1 b.a1 k
  let (s2, k) := adc a.a2 b.a2 k
  let (s3, k) := adc a.a3 b.a3 k
  let m1 := CT.mask64 k
  let (s0, k) := adc s0 (feC &&& m1) 0
  let (s1, k) := adc s1 0 k
  let (s2, k) := adc s2 0 k
  let (s3, _) := adc s3 0 k
  let (r0, r1, r2, r3) := canonWords s0 s1 s2 s3
  ⟨r0, r1, r2, r3⟩

@[noinline, secret]
def feAddFresh (a b : @& Fe) : @* Fe :=
  let (s0, k) := adc a.a0 b.a0 0
  let (s1, k) := adc a.a1 b.a1 k
  let (s2, k) := adc a.a2 b.a2 k
  let (s3, k) := adc a.a3 b.a3 k
  let m1 := CT.mask64 k
  let (s0, k) := adc s0 (feC &&& m1) 0
  let (s1, k) := adc s1 0 k
  let (s2, k) := adc s2 0 k
  let (s3, _) := adc s3 0 k
  let (r0, r1, r2, r3) := canonWords s0 s1 s2 s3
  ⟨r0, r1, r2, r3⟩

@[noinline, secret scrub]
def feMulScrub (a b : @& Fe) : @* Fe :=
  let (k, t0) := mulAdd a.a0 b.a0 0 0
  let (k, r1) := mulAdd a.a0 b.a1 k 0
  let (k, r2) := mulAdd a.a0 b.a2 k 0
  let (r4, r3) := mulAdd a.a0 b.a3 k 0
  let (k, t1) := mulAdd a.a1 b.a0 r1 0
  let (k, r2) := mulAdd a.a1 b.a1 r2 k
  let (k, r3) := mulAdd a.a1 b.a2 r3 k
  let (r5, r4) := mulAdd a.a1 b.a3 r4 k
  let (k, t2) := mulAdd a.a2 b.a0 r2 0
  let (k, r3) := mulAdd a.a2 b.a1 r3 k
  let (k, r4) := mulAdd a.a2 b.a2 r4 k
  let (r6, r5) := mulAdd a.a2 b.a3 r5 k
  let (k, t3) := mulAdd a.a3 b.a0 r3 0
  let (k, t4) := mulAdd a.a3 b.a1 r4 k
  let (k, t5) := mulAdd a.a3 b.a2 r5 k
  let (t7, t6) := mulAdd a.a3 b.a3 r6 k
  let (k, u0) := mulAdd t4 feC t0 0
  let (k, u1) := mulAdd t5 feC t1 k
  let (k, u2) := mulAdd t6 feC t2 k
  let (u4, u3) := mulAdd t7 feC t3 k
  let (h, l) := mulWide u4 feC
  let (u0, k) := adc u0 l 0
  let (u1, k) := adc u1 h k
  let (u2, k) := adc u2 0 k
  let (u3, k) := adc u3 0 k
  let (u0, k) := adc u0 (feC &&& CT.mask64 k) 0
  let (u1, k) := adc u1 0 k
  let (u2, k) := adc u2 0 k
  let (u3, _) := adc u3 0 k
  let (w0, w1, w2, w3) := canonWords u0 u1 u2 u3
  ⟨w0, w1, w2, w3⟩

@[noinline, secret]
def feSqr (a : @& Fe) : @* Fe :=
  feMulScrub a a

@[noinline, secret]
def feChoose (bit : UInt64) (a b : @& Fe) : @* Fe :=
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

@[noinline, secret]
def feConsumeWipe (x : @* Fe) : UInt64 :=
  declassify% "sum" (x.a0 + x.a1 + x.a2 + x.a3)

@[noinline, secret]
def testFeOps : Bool × UInt64 × Bool × Bool × Bool × Bool :=
  let a := mkFe 10 20 30 40
  let b := mkFe 1 2 3 4
  let fresh := feAddFresh a b
  let inpl := feAddInPlace a b
  let eqAdd := feCtEq inpl fresh
  let sumAdd := feConsumeWipe inpl
  let _ := feConsumeWipe fresh
  let _ := feConsumeWipe a

  let pMinus1 := mkFe 0xFFFFFFFEFFFFFC2E 0xFFFFFFFFFFFFFFFF 0xFFFFFFFFFFFFFFFF 0xFFFFFFFFFFFFFFFF
  let two := mkFe 2 0 0 0
  let one := mkFe 1 0 0 0
  let wrapCanon := feAddInPlace two pMinus1
  let eqCanon := feCtEq wrapCanon one
  let _ := feConsumeWipe wrapCanon
  let _ := feConsumeWipe two

  let max256 := mkFe 0xFFFFFFFFFFFFFFFF 0xFFFFFFFFFFFFFFFF 0xFFFFFFFFFFFFFFFF 0xFFFFFFFFFFFFFFFF
  let wrap256 := feAddInPlace one max256
  let cElem := mkFe 0x1000003D1 0 0 0
  let eq256 := feCtEq wrap256 cElem
  let _ := feConsumeWipe wrap256
  let _ := feConsumeWipe cElem

  let pm := mkFe 0xFFFFFFFEFFFFFC2E 0xFFFFFFFFFFFFFFFF 0xFFFFFFFFFFFFFFFF 0xFFFFFFFFFFFFFFFF
  let sq := feSqr pm
  let eqSqr := feCtEq sq one
  let neq := !feCtEq pm one
  let ch1 := feChoose 1 pm one
  let ch0 := feChoose 0 pm one
  let eqChoose := feCtEq ch1 pm && feCtEq ch0 one && neq
  let _ := feConsumeWipe ch1
  let _ := feConsumeWipe ch0
  let _ := feConsumeWipe sq
  let _ := feConsumeWipe pm
  let _ := feConsumeWipe one
  (eqAdd, sumAdd, eqCanon, eq256, eqSqr, eqChoose)

@[noinline, secret]
partial def fillSecretBuf (b : @* SecretBuffer) (seed : UInt8) (i : @pub USize) : @* SecretBuffer :=
  if i < SecretBuffer.size b then
    let v := seed + i.toUInt8
    let b := SecretBuffer.uset b i v
    fillSecretBuf b seed (i + 1)
  else
    b

@[noinline, secret]
def testSecretBuffer : USize × UInt8 × UInt64 × UInt64 :=
  let b1 := fillSecretBuf (SecretBuffer.alloc 16) 0x20 0
  let b2 := fillSecretBuf (SecretBuffer.alloc 16) 0x20 0
  let sz := SecretBuffer.size b1
  let byte5 := declassify% "byte5" (SecretBuffer.uget b1 5)
  let eqBefore := declassify% "eqBefore" (SecretBuffer.ctEq b1 b2)
  let b2 := SecretBuffer.uset b2 15 0xFF
  let eqAfter := declassify% "eqAfter" (SecretBuffer.ctEq b1 b2)
  let _ := SecretBuffer.wipe b1
  let _ := SecretBuffer.wipe b2
  (sz, byte5, eqBefore, eqAfter)

def main : IO Unit := do
  let (eqAdd, sumAdd, eqCanon, eq256, eqSqr, eqChoose) := testFeOps
  IO.println s!"fe add_eq={eqAdd} sum={sumAdd} canon={eqCanon} wrap256={eq256} sqr={eqSqr} choose={eqChoose}"
  let (sz, byte5, eqBefore, eqAfter) := testSecretBuffer
  IO.println s!"secret_buf size={sz} byte5={byte5} eq_before={eqBefore} eq_after={eqAfter}"
