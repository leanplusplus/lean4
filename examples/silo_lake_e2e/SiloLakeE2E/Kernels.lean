/-!
# Silo Constant-Time `@[secret]` Kernels (`SiloLakeE2E.Kernels`)

Demonstrates all three stacked layers working together under turnkey `lake build`:
1. `@*` unique ownership & `@&` lending (`Layer 1: uniqueness`)
2. Non-escaping `.stackLocal` constructor lowering (`Layer 2: stack-alloc`)
3. `@[secret]` confidentiality, stack wipe-on-exit (`silo_fe_temp_stack_eq`), heap wipe-before-free
   (`silo_fe_consume_wipe`), automatic `.secret.json` manifest emission, and post-link x86-64 ELF
   `lean-bincheck sail-audit --strict` verification (`Layer 3: secret`)
-/

namespace SiloLakeE2E

@[secret]
structure Fe where
  a0 : UInt64
  a1 : UInt64
  a2 : UInt64
  a3 : UInt64

/-- secp256k1 reduction constant `2^32 + 977 = 0x1000003D1`. -/
def feC : UInt64 := 0x1000003D1

/-- secp256k1 field prime `P = 2^256 - 2^32 - 977`. -/
noncomputable def P : Nat := 2 ^ 256 - 2 ^ 32 - 977

/-- Specification-only integer value of a 4-limb little-endian field element. -/
noncomputable def Fe.toNat (a : Fe) : Nat :=
  a.a0.toNat + a.a1.toNat * 2 ^ 64 + a.a2.toNat * 2 ^ 128 + a.a3.toNat * 2 ^ 192

/-- Branchless carry out of `a + b + k` (`k ≤ 1`). -/
@[inline, secret]
def carryOf (a b s : UInt64) : UInt64 :=
  ((a &&& b) ||| ((a ||| b) &&& ~~~s)) >>> 63

/-- Branchless constant-time 64-bit word selection: returns `a` when `bit = 1`, `b` when `bit = 0`. -/
@[export silo_fe_select_word, noinline, secret]
def silo_fe_select_word (bit a b : UInt64) : UInt64 :=
  CT.select64 (CT.mask64 bit) a b

/-- Branchless constant-time equality on two borrowed `@& Fe` field elements (`1` iff equal, `0` otherwise). -/
@[noinline, secret]
def feCtEq (a b : @& Fe) : UInt64 :=
  let d := (a.a0 ^^^ b.a0) ||| (a.a1 ^^^ b.a1) ||| (a.a2 ^^^ b.a2) ||| (a.a3 ^^^ b.a3)
  declassify% "eq" (CT.isZero64 d)

/-- Non-escaping temporary `@[secret] Fe` allocated on the C stack (`0` `lean_alloc_ctor`, `0` `mi_free`),
borrowed via `@&` into `feCtEq`, and explicitly zeroized (`lean_memzero_explicit`, 32/32 B) before frame exit. -/
@[noinline, secret]
def silo_fe_temp_stack_eq (a b : @& Fe) (mask : UInt64) : UInt64 :=
  let tmp : @* Fe := ⟨a.a0 ^^^ mask, a.a1 ^^^ mask, a.a2 ^^^ mask, a.a3 ^^^ mask⟩
  feCtEq tmp b

/-- Branchless 256-bit modular addition modulo `P = 2^256 - 2^32 - 977`, mutating `@* Fe` in place. -/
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
  let c0 := feC &&& m1
  let r0 := s0 + c0
  let ck0 := carryOf s0 c0 r0
  let r1 := s1 + ck0
  let ck1 := carryOf s1 0 r1
  let r2 := s2 + ck1
  let ck2 := carryOf s2 0 r2
  let r3 := s3 + ck2
  ⟨r0, r1, r2, r3⟩

/-- Consume a uniquely-owned `@* Fe`, declassifying its limb sum and deterministically zeroizing
all 32 payload bytes before `mi_free`. -/
@[export silo_fe_consume_wipe, noinline, secret]
def silo_fe_consume_wipe (x : @* Fe) : UInt64 :=
  declassify% "sum" (x.a0 + x.a1 + x.a2 + x.a3)

end SiloLakeE2E
