import Lean

/-!
`@[secret]` confidentiality, constant-time taint analysis, `@*`/`@&` ownership requirements,
`@pub` binder erasure, `declassify%`, `CT.*` primitives, `SecretBuffer`, and `@[secret scrub]`.
-/

/-! ## Positive cases: `@[secret]` fixed-layout field element (`4 × UInt64`) -/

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
def mulWide32 (a b : UInt64) : UInt64 × UInt64 :=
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

/-! In-place modular addition reusing `@* Fe` (`b`) while lending `@& Fe` (`a`). -/
@[secret]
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
  let (v0, k) := adc s0 feC 0
  let (v1, k) := adc s1 0 k
  let (v2, k) := adc s2 0 k
  let (v3, k) := adc s3 0 k
  let m2 := CT.mask64 k
  ⟨CT.select64 m2 v0 s0, CT.select64 m2 v1 s1, CT.select64 m2 v2 s2, CT.select64 m2 v3 s3⟩

/-! Fresh modular addition lending both `@& Fe` operands and returning a fresh `@* Fe`. -/
@[secret]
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
  let (v0, k) := adc s0 feC 0
  let (v1, k) := adc s1 0 k
  let (v2, k) := adc s2 0 k
  let (v3, k) := adc s3 0 k
  let m2 := CT.mask64 k
  ⟨CT.select64 m2 v0 s0, CT.select64 m2 v1 s1, CT.select64 m2 v2 s2, CT.select64 m2 v3 s3⟩

/-! Multi-limb multiply-like kernel lending both `@& Fe` arguments. -/
@[secret]
def feMulLike (a b : @& Fe) : @* Fe :=
  let (h0, l0) := mulWide32 a.a0 b.a0
  let (h1, l1) := mulWide32 a.a1 b.a1
  let (h2, l2) := mulWide32 a.a2 b.a2
  let (h3, l3) := mulWide32 a.a3 b.a3
  ⟨l0 + h3, l1 + h0, l2 + h1, l3 + h2⟩

/-! Lending reuse: `a : @& Fe` is lent twice to `feMulLike` with zero reference-count traffic. -/
@[secret]
def feSqr (a : @& Fe) : @* Fe :=
  feMulLike a a

/-! Lending an owned `@* Fe` twice before consuming it in-place. -/
@[secret]
def feSqrPlusSelf (x : @* Fe) : @* Fe :=
  let sq := feSqr x
  let x := feAddInPlace sq x
  let _ := CT.barrier64 sq.a0
  x

/-! Constant-time conditional selection via `CT.mask64` and `CT.select64`. -/
@[secret]
def feChoose (bit : UInt64) (a b : @& Fe) : @* Fe :=
  let m := CT.mask64 bit
  ⟨CT.select64 m a.a0 b.a0,
   CT.select64 m a.a1 b.a1,
   CT.select64 m a.a2 b.a2,
   CT.select64 m a.a3 b.a3⟩

/-! Explicit `declassify%` of a 1-bit equality verdict via `CT.isZero64`. -/
@[secret]
def feCtEq (a b : @& Fe) : Bool :=
  let d := (a.a0 ^^^ b.a0) ||| (a.a1 ^^^ b.a1) ||| (a.a2 ^^^ b.a2) ||| (a.a3 ^^^ b.a3)
  let z := declassify% "eq" (CT.isZero64 d)
  z == 1

/-! Consuming an owned `@* Fe` triggers deterministic heap zeroization via `lean_wipe_free_ctor`. -/
@[secret]
def feConsumeWipe (x : @* Fe) : UInt64 :=
  CT.barrier64 (x.a0 ^^^ x.a1 ^^^ x.a2 ^^^ x.a3)

/-! Epilogue stack scrubbing wrapper (`@[secret scrub]`). -/
@[secret scrub]
def feScrubbed (a b : @& Fe) : @* Fe :=
  feMulLike a b

/-! Public loop bounds: fixed literal range `for i in [:4]` and explicit `(n : @pub Nat)`. -/
@[secret]
def fePublicRangeLoop (x : @* Fe) : @* Fe := Id.run do
  let mut acc := x
  for _ in [:4] do
    let sq := feSqr acc
    acc := feAddInPlace sq acc
  return acc

@[secret]
def feIterSqr (x : @* Fe) (n : @pub Nat) : @* Fe :=
  match n with
  | 0 => x
  | k + 1 =>
    let sq := feSqr x
    let _ := feConsumeWipe x
    feIterSqr sq k

/-! ## Positive cases: fixed-capacity `SecretBuffer` -/

@[secret]
def secretBufRoundtrip (v0 v1 : UInt8) : Bool :=
  let b1 := SecretBuffer.alloc 4
  let n := SecretBuffer.size b1
  let b1 := if n == 4 then
      let b1 := SecretBuffer.uset b1 0 v0
      let b1 := SecretBuffer.uset b1 1 v1
      let b1 := SecretBuffer.uset b1 2 (v0 ^^^ v1)
      SecretBuffer.uset b1 3 0xA5
    else b1
  let b2 := SecretBuffer.alloc 4
  let b2 := SecretBuffer.uset b2 0 v0
  let b2 := SecretBuffer.uset b2 1 v1
  let r0 := SecretBuffer.uget b1 0
  let r1 := SecretBuffer.uget b1 1
  let b2 := SecretBuffer.uset b2 2 (r0 ^^^ r1)
  let b2 := SecretBuffer.uset b2 3 0xA5
  let eqWord := declassify% "eq" (SecretBuffer.ctEq b1 b2)
  let _ := SecretBuffer.wipe b1
  let _ := SecretBuffer.wipe b2
  eqWord == 1

/-- info: true -/
#guard_msgs in
#eval feCtEq (feAddInPlace (mkFe 1 2 3 4) (mkFe 10 20 30 40)) (feAddFresh (mkFe 1 2 3 4) (mkFe 10 20 30 40))

/-- info: true -/
#guard_msgs in
#eval feCtEq (feChoose 1 (mkFe 7 8 9 10) (mkFe 1 2 3 4)) (mkFe 7 8 9 10)

/-- info: true -/
#guard_msgs in
#eval feCtEq (feChoose 0 (mkFe 7 8 9 10) (mkFe 1 2 3 4)) (mkFe 1 2 3 4)

/-- info: 15 -/
#guard_msgs in
#eval feConsumeWipe (mkFe 1 2 4 8)

/-- info: true -/
#guard_msgs in
#eval feCtEq (feScrubbed (mkFe 3 5 7 9) (mkFe 3 5 7 9)) (feSqr (mkFe 3 5 7 9))

/-- info: true -/
#guard_msgs in
#eval feCtEq (feIterSqr (mkFe 2 0 0 0) 2) (feSqr (feSqr (mkFe 2 0 0 0)))

/-- info: true -/
#guard_msgs in
#eval secretBufRoundtrip 0x3C 0x9F

/-! ## Kernel theorem proving and plain kernel types (unaffected by `@*` or `@pub`) -/

theorem ct_barrier64_eq (x : UInt64) : CT.barrier64 x = x := rfl

theorem ct_isZero64_zero : CT.isZero64 0 = 1 := rfl
theorem ct_isZero64_nonzero : CT.isZero64 42 = 0 := rfl
theorem ct_select64_true (a b : UInt64) : CT.select64 (CT.mask64 1) a b = b ^^^ (0xffffffffffffffff &&& (a ^^^ b)) := rfl
theorem ct_select64_false (a b : UInt64) : CT.select64 (CT.mask64 0) a b = b ^^^ (0 &&& (a ^^^ b)) := rfl

theorem feSqr_def (a : Fe) : feSqr a = feMulLike a a := rfl
theorem feIterSqr_zero (x : Fe) : feIterSqr x 0 = x := rfl
theorem feAddInPlace_eq_feAddFresh (a b : Fe) : feAddInPlace a b = feAddFresh a b := rfl

set_option pp.mdata true in
/-- info: feAddInPlace : ([mdata borrowed:true] Fe) → Fe → Fe -/
#guard_msgs in
#check @feAddInPlace

set_option pp.mdata true in
/-- info: feIterSqr : Fe → Nat → Fe -/
#guard_msgs in
#check @feIterSqr

/-! ## Negative case 1: `@[secret]` on `ByteArray` / dynamic container types rejected -/

/--
error: cannot mark `BadByteWrap` as `@[secret]`: field of type `ByteArray` uses variable-capacity container `ByteArray`, which may reallocate without zeroizing old memory; use fixed-capacity `SecretBuffer` instead
-/
#guard_msgs in
@[secret]
structure BadByteWrap where
  buf : ByteArray

/--
error: cannot mark `BadArrayWrap` as `@[secret]`: field of type `Array
  UInt64` uses variable-capacity container `Array`, which may reallocate without zeroizing old memory; use fixed-capacity `SecretBuffer` instead
-/
#guard_msgs in
@[secret]
structure BadArrayWrap where
  xs : Array UInt64

/-! ## Negative case 2: Taking or returning `Fe` without `@*` or `@&` rejected -/

/--
error: parameter `x` of `@[secret]` type `Fe` in `badSharedParam` must be marked `@*` (unique owner) or `@&` (non-escaping borrow); shared reference-counted `@[secret]` values are forbidden
-/
#guard_msgs in
@[secret]
def badSharedParam (x : Fe) : UInt64 :=
  x.a0

/--
error: return type of `badSharedReturn` contains `@[secret]` type `Fe` without `@*`; returned `@[secret]` values must be uniquely owned (`@*`)
-/
#guard_msgs in
@[secret]
def badSharedReturn (a : @& Fe) : Fe :=
  ⟨a.a0 + 1, a.a1, a.a2, a.a3⟩

/-! ## Negative case 3: Sharing / duplicating a `@* Fe` twice rejected by `Uniqueness` -/

/--
error: `feAddInPlace` needs `b` unique (`@*`), but in `badDuplicateSecret` the value passed may have another reference
---
error: in `badDuplicateSecret`, `@[secret]` value cannot be shared across `feAddInPlace`; lend via `@&` or move uniquely via `@*`
-/
#guard_msgs in
def badDuplicateSecret (a : @& Fe) (x : @* Fe) : UInt64 :=
  let y := feAddInPlace a x
  feConsumeWipe y + feConsumeWipe x

/-! ## Negative case 4: Secret `if` / `match` branch inside `@[secret]` rejected -/

/--
error: `@[secret]` function `badSecretIf` branches on a secret value; use `CT.select64` / `CT.mask64` or explicit `declassify%`
-/
#guard_msgs in
@[secret]
def badSecretIf (m : UInt64) (a b : @& Fe) : @* Fe :=
  if m == 0 then
    ⟨a.a0 + 1, a.a1, a.a2, a.a3⟩
  else
    ⟨b.a0 + 1, b.a1, b.a2, b.a3⟩

/--
error: `@[secret]` function `badSecretMatch` branches on a secret value; use `CT.select64` / `CT.mask64` or explicit `declassify%`
-/
#guard_msgs in
@[secret]
def badSecretMatch (a b : @& Fe) : Bool :=
  match a.a0 == b.a0 with
  | true => a.a1 == b.a1
  | false => false

/-! ## Negative case 5: Secret `UInt64.div` / `mod` and `Nat` bignum arithmetic rejected -/

/--
error: `@[secret]` function `badSecretDiv` uses variable-latency division/remainder `UInt64.div` on a secret value
-/
#guard_msgs in
@[secret]
def badSecretDiv (x y : UInt64) : UInt64 :=
  x / y

/--
error: `@[secret]` function `badSecretMod` uses variable-latency division/remainder `UInt64.mod` on a secret value
-/
#guard_msgs in
@[secret]
def badSecretMod (x y : UInt64) : UInt64 :=
  x % y

/--
error: `@[secret]` function `badSecretNat` uses arbitrary-precision `Nat`/`Int` operation `Nat.add` on a secret value; use fixed-width `UInt64`/`USize` arithmetic instead
-/
#guard_msgs in
@[secret]
def badSecretNat (x y : Nat) : Nat :=
  x + y

/-! ## Negative case 6: Secret index into `Array` / `SecretBuffer.uget` rejected -/

/--
error: `@[secret]` function `badSecretArrayIdx` indexes memory (`Array.get!Internal`) with a secret index
-/
#guard_msgs in
@[secret]
def badSecretArrayIdx (xs : @pub (Array UInt64)) (i : Nat) : UInt64 :=
  xs[i]!

/--
error: `@[secret]` function `badSecretBufIdx` indexes memory (`SecretBuffer.uget`) with a secret index
-/
#guard_msgs in
@[secret]
def badSecretBufIdx (b : @& SecretBuffer) (i : USize) : UInt8 :=
  SecretBuffer.uget b i

/-! ## Negative case 7: Calling a non-`@[secret]` function on secret values rejected -/

@[noinline]
def nonSecretHelper (w : UInt64) : UInt64 :=
  w + 1

/--
error: `@[secret]` function `badCallNonSecret` calls non-`@[secret]` function `nonSecretHelper` with a secret argument
-/
#guard_msgs in
@[secret]
def badCallNonSecret (a : @& Fe) : UInt64 :=
  nonSecretHelper a.a0

/-! ## Positive cases: justified `@pub` results -/

/-! A `@pub` result released through `declassify%`. -/
@[secret, noinline]
def feIsZeroPub (a : @& Fe) : @pub Bool :=
  let z := declassify% "is zero" (CT.isZero64 (a.a0 ||| a.a1 ||| a.a2 ||| a.a3))
  z == 1

/-! A `@pub` result computed only from a `@pub` parameter and constants. -/
@[secret, noinline]
def pubRound (x : UInt64) (n : @pub UInt64) : @pub UInt64 :=
  let _ := CT.barrier64 x
  (n + 7) &&& 0xFF

/-! Branching on justified `@pub` results is public control flow. -/
@[secret]
def usePubResults (a : @& Fe) (k : UInt64) (n : @pub UInt64) : UInt64 :=
  if feIsZeroPub a then
    if pubRound k n == 0 then k else k + 1
  else
    k ^^^ 1

/-! ## Positive cases: functions without `@[secret]` that never look inside a secret -/

/-! Passing a borrowed secret on to a `@[secret]` function without projecting. -/
def forwardFe (a : @& Fe) : Bool :=
  feCtEq a a

def forwardFeBranch (a b : @& Fe) (n : UInt64) : UInt64 :=
  if feCtEq a b then n / 3 else n % 5

/-! Building a secret from public words and handing it over. -/
def buildAndSquare (x : UInt64) : @* Fe :=
  feSqr (mkFe x 0 0 0)

/-! Projecting and immediately declassifying. -/
def peekLimbDeclassified (a : @& Fe) : Bool :=
  declassify% "limb zero" (a.a0) == 0

/-- info: true -/
#guard_msgs in
#eval forwardFe (mkFe 1 2 3 4)

/-- info: 3 -/
#guard_msgs in
#eval forwardFeBranch (mkFe 1 2 3 4) (mkFe 1 2 3 4) 9

/-- info: false -/
#guard_msgs in
#eval peekLimbDeclassified (mkFe 1 2 3 4)

/-- info: true -/
#guard_msgs in
#eval feIsZeroPub (mkFe 0 0 0 0)

/-! ## Negative case 8: a `@pub` result must be public or declassified -/

/--
error: `@[secret]` function `launder` returns a secret value as its `@pub` result; use explicit `declassify%` if the release is intended
-/
#guard_msgs in
@[secret, noinline]
def launder (x : UInt64) : @pub UInt64 :=
  x

/--
error: failed to compile definition, consider marking it as 'noncomputable' because it depends on 'launder', which is 'noncomputable'
-/
#guard_msgs in
@[secret]
def leakViaLaunder (k : UInt64) : UInt64 :=
  if launder k == 0 then 1 else 2

/--
error: `@[secret]` function `launderLimb` returns a secret value as its `@pub` result; use explicit `declassify%` if the release is intended
-/
#guard_msgs in
@[secret, noinline]
def launderLimb (a : @& Fe) (n : @pub UInt64) : @pub UInt64 :=
  a.a0 + n

/-! ## Negative case 9: fields of a `@[secret]` type are secret outside `@[secret]` functions too -/

/--
error: function `leakLimbEq` returns a value derived from a field of a `@[secret]` type; mark `leakLimbEq` as `@[secret]` or use explicit `declassify%`
-/
#guard_msgs in
def leakLimbEq (a : @& Fe) : Bool :=
  a.a0 == 0

/--
error: function `leakLimbBranch` branches on a secret value; mark `leakLimbBranch` as `@[secret]` or use explicit `declassify%`
-/
#guard_msgs in
def leakLimbBranch (a : @& Fe) : UInt64 :=
  if a.a1 == 7 then 1 else 2

/--
error: function `leakLimbDiv` uses variable-latency division/remainder `UInt64.div` on a secret value; mark `leakLimbDiv` as `@[secret]` or use explicit `declassify%`
-/
#guard_msgs in
def leakLimbDiv (a : @& Fe) (n : UInt64) : @* Fe :=
  mkFe (a.a0 / n) 0 0 0

/--
error: function `leakLimbIdx` uses arbitrary-precision `Nat`/`Int` operation `USize.toNat` on a secret value; mark `leakLimbIdx` as `@[secret]` or use explicit `declassify%`
---
error: function `leakLimbIdx` indexes memory (`Array.get!Internal`) with a secret index; mark `leakLimbIdx` as `@[secret]` or use explicit `declassify%`
-/
#guard_msgs in
def leakLimbIdx (a : @& Fe) (xs : Array UInt64) : @* Fe :=
  mkFe xs[a.a2.toUSize.toNat]! 0 0 0

/--
error: function `leakLimbCall` calls non-`@[secret]` function `nonSecretHelper` with a secret argument; mark `leakLimbCall` as `@[secret]` or use explicit `declassify%`
-/
#guard_msgs in
def leakLimbCall (a : @& Fe) : @* Fe :=
  mkFe (nonSecretHelper a.a3) 0 0 0

/--
error: function `leakBufByte` branches on a secret value; mark `leakBufByte` as `@[secret]` or use explicit `declassify%`
-/
#guard_msgs in
def leakBufByte (b : @& SecretBuffer) : UInt64 :=
  if SecretBuffer.uget b 0 == 0 then 1 else 2

/-! The read is followed into the loop helper and reported at the user function. -/
/--
error: function `leakLimbLoop` returns a value derived from a field of a `@[secret]` type; mark `leakLimbLoop` as `@[secret]` or use explicit `declassify%`
-/
#guard_msgs in
def leakLimbLoop (a : @& Fe) (n : Nat) : UInt64 := Id.run do
  let mut acc := 0
  for i in [:n] do
    acc := acc + a.a0 + i.toUInt64
  return acc

/-! ## Negative case 10: capturing a `@[secret]` handle in a lifted closure (`pap`) rejected -/

structure SecretThunk64 where
  run : Unit → UInt64

/--
error: parameter `x` of `@[secret]` type `Fe` in `captureSecretBorrowedInClosure` is marked `@&`, but `captureSecretBorrowedInClosure` keeps or returns a reference to it
---
error: in `captureSecretBorrowedInClosure`, `@[secret]` value cannot be captured by a closure (`captureSecretBorrowedInClosure._lam_0`)
-/
#guard_msgs in
@[secret, noinline]
def captureSecretBorrowedInClosure (x : @& Fe) : SecretThunk64 :=
  { run := fun _ => x.a0 }

/--
error: in `captureSecretOwnedInClosure`, `@[secret]` value cannot be captured by a closure (`captureSecretOwnedInClosure._lam_0`)
-/
#guard_msgs in
@[secret, noinline]
def captureSecretOwnedInClosure (x : @* Fe) : SecretThunk64 :=
  { run := fun _ => x.a0 }
