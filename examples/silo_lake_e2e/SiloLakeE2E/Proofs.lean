import SiloLakeE2E.Kernels

/-!
# Kernel-Checked Algebraic Proofs (`SiloLakeE2E.Proofs`)

Proves functional correctness (`0` `sorry`) of every `@[secret]` kernel in `SiloLakeE2E.Kernels`.
-/

namespace SiloLakeE2E

private theorem uint64_eq_of_toNat_eq {x y : UInt64} (h : x.toNat = y.toNat) : x = y :=
  UInt64.toNat_inj.mp h

private theorem uint64_bit63_eq (u : UInt64) : u.toBitVec[63] = decide (2 ^ 63 ≤ u.toNat) := by
  have hu := u.toNat_lt
  rw [BitVec.getElem_eq_testBit_toNat, UInt64.toNat_toBitVec, Nat.testBit, Nat.shiftRight_eq_div_pow]
  by_cases h : 2 ^ 63 ≤ u.toNat
  · have hdiv : u.toNat / 2 ^ 63 = 1 := by omega
    simp [hdiv, h]
  · have hdiv : u.toNat / 2 ^ 63 = 0 := by omega
    simp [hdiv, h]

theorem silo_fe_select_word_one (a b : UInt64) : silo_fe_select_word 1 a b = a := by
  apply UInt64.eq_of_toBitVec_eq
  unfold silo_fe_select_word CT.select64 CT.barrier64
  have hmask : (CT.mask64 1).toBitVec = BitVec.allOnes 64 := by decide
  rw [UInt64.toBitVec_xor, UInt64.toBitVec_and, UInt64.toBitVec_xor, hmask]
  ext i hi
  simp only [BitVec.getElem_xor, BitVec.getElem_and, BitVec.getElem_allOnes, Bool.true_and]
  cases b.toBitVec[i] <;> cases a.toBitVec[i] <;> rfl

theorem silo_fe_select_word_zero (a b : UInt64) : silo_fe_select_word 0 a b = b := by
  apply UInt64.eq_of_toBitVec_eq
  simp [silo_fe_select_word, CT.select64, CT.mask64, CT.barrier64]

private theorem uint64_or_eq_zero_iff (x y : UInt64) : (x ||| y) = 0 ↔ x = 0 ∧ y = 0 := by
  constructor
  · intro h
    have hbv : (x ||| y).toBitVec = 0#64 := congrArg UInt64.toBitVec h
    constructor <;> apply UInt64.eq_of_toBitVec_eq <;> ext i hi
    · have hi' := congrArg (fun v => v[i]) hbv
      simp [BitVec.getElem_or] at hi'
      simpa using hi'.1
    · have hi' := congrArg (fun v => v[i]) hbv
      simp [BitVec.getElem_or] at hi'
      simpa using hi'.2
  · rintro ⟨rfl, rfl⟩
    rfl

private theorem uint64_xor_eq_zero_iff (x y : UInt64) : (x ^^^ y) = 0 ↔ x = y := by
  constructor
  · intro h
    have hbv : (x ^^^ y).toBitVec = 0#64 := congrArg UInt64.toBitVec h
    apply UInt64.eq_of_toBitVec_eq
    ext i hi
    have hi' := congrArg (fun v => v[i]) hbv
    simp [BitVec.getElem_xor] at hi'
    exact hi'
  · rintro rfl
    apply UInt64.eq_of_toBitVec_eq
    simp

private theorem ct_isZero64_eq_one_iff (x : UInt64) : CT.isZero64 x = 1 ↔ x = 0 := by
  unfold CT.isZero64 CT.barrier64
  by_cases hx : x = 0
  · subst hx; decide
  · constructor
    · intro h
      have hne : x.toNat ≠ 0 := fun hn => hx (uint64_eq_of_toNat_eq hn)
      have hlt : x.toNat < 2 ^ 64 := x.toNat_lt
      have hneg : (0 - x).toNat = 2 ^ 64 - x.toNat := by
        rw [UInt64.toNat_sub]
        have h0 : (0 : UInt64).toNat = 0 := rfl
        rw [h0]
        change (2 ^ 64 - x.toNat + 0) % 2 ^ 64 = 2 ^ 64 - x.toNat
        omega
      have hbit : (x ||| (0 - x)).toBitVec[63] = true := by
        rw [UInt64.toBitVec_or, BitVec.getElem_or, uint64_bit63_eq, uint64_bit63_eq]
        by_cases h1 : 2 ^ 63 ≤ x.toNat
        · rw [decide_eq_true h1]; rfl
        · have h2 : 2 ^ 63 ≤ (0 - x).toNat := by omega
          rw [decide_eq_true h2]; simp
      have hge : 2 ^ 63 ≤ (x ||| (0 - x)).toNat := by
        rw [uint64_bit63_eq] at hbit
        exact of_decide_eq_true hbit
      have hlt2 : (x ||| (0 - x)).toNat < 2 ^ 64 := (x ||| (0 - x)).toNat_lt
      have hshr : ((x ||| (0 - x)) >>> 63) = 1 := by
        apply uint64_eq_of_toNat_eq
        rw [UInt64.toNat_shiftRight]
        have h63 : (63 : UInt64).toNat % 64 = 63 := by decide
        have h1n : (1 : UInt64).toNat = 1 := rfl
        rw [h63, h1n, Nat.shiftRight_eq_div_pow]
        omega
      change ((x ||| (0 - x)) >>> 63 ^^^ 1) = 1 at h
      rw [hshr] at h
      exact absurd h (by decide)
    · intro h; exact absurd h hx

theorem feCtEq_eq_one_iff (a b : Fe) : feCtEq a b = 1 ↔ a = b := by
  unfold feCtEq
  simp only [lcDeclassify, ct_isZero64_eq_one_iff, uint64_or_eq_zero_iff, uint64_xor_eq_zero_iff]
  cases a; cases b
  simp [and_assoc]

theorem silo_fe_temp_stack_eq_spec (a b : Fe) (mask : UInt64) :
    silo_fe_temp_stack_eq a b mask = 1 ↔
      ({ a0 := a.a0 ^^^ mask, a1 := a.a1 ^^^ mask, a2 := a.a2 ^^^ mask, a3 := a.a3 ^^^ mask } : Fe) = b := by
  unfold silo_fe_temp_stack_eq
  exact feCtEq_eq_one_iff _ b

theorem silo_fe_consume_wipe_eq (x : Fe) :
    silo_fe_consume_wipe x = x.a0 + x.a1 + x.a2 + x.a3 :=
  rfl

private theorem carryOf_spec (a b k : UInt64) (hk : k.toNat ≤ 1) :
    (carryOf a b (a + b + k)).toNat = (a.toNat + b.toNat + k.toNat) / 2 ^ 64 := by
  have ha := a.toNat_lt
  have hb := b.toNat_lt
  let s := a + b + k
  have hs_nat : s.toNat = (a.toNat + b.toNat + k.toNat) % 2 ^ 64 := by
    simp [s, UInt64.toNat_add, Nat.add_mod]
  let w := (a &&& b) ||| ((a ||| b) &&& ~~~s)
  have hw_lt : w.toNat < 2 ^ 64 := w.toNat_lt
  have hw63 : w.toBitVec[63] =
      ((a.toBitVec[63] && b.toBitVec[63]) || ((a.toBitVec[63] || b.toBitVec[63]) && !s.toBitVec[63])) := by
    simp [w, BitVec.getElem_or, BitVec.getElem_and, BitVec.getElem_not]
  have hcarry : (carryOf a b s).toNat = w.toNat / 2 ^ 63 := by
    unfold carryOf
    rw [UInt64.toNat_shiftRight]
    have h63 : (63 : UInt64).toNat % 64 = 63 := by decide
    rw [h63, Nat.shiftRight_eq_div_pow]
  have hdec : decide (2 ^ 63 ≤ w.toNat) =
      ((decide (2 ^ 63 ≤ a.toNat) && decide (2 ^ 63 ≤ b.toNat)) ||
       ((decide (2 ^ 63 ≤ a.toNat) || decide (2 ^ 63 ≤ b.toNat)) && !decide (2 ^ 63 ≤ s.toNat))) := by
    rw [← uint64_bit63_eq w, hw63, uint64_bit63_eq a, uint64_bit63_eq b, uint64_bit63_eq s]
  rw [hcarry]
  by_cases ha63 : 2 ^ 63 ≤ a.toNat <;> by_cases hb63 : 2 ^ 63 ≤ b.toNat <;>
    by_cases hs63 : 2 ^ 63 ≤ s.toNat
  all_goals
    simp only [ha63, hb63, hs63, decide_true, decide_false, Bool.and_true, Bool.and_false,
      Bool.or_true, Bool.or_false, Bool.not_true, Bool.not_false] at hdec
  all_goals
    first
    | (have hwge : 2 ^ 63 ≤ w.toNat := of_decide_eq_true hdec; omega)
    | (have hwlt : ¬ (2 ^ 63 ≤ w.toNat) := of_decide_eq_false hdec; omega)

private theorem carryOf_add0_spec (a b : UInt64) :
    (carryOf a b (a + b)).toNat = (a.toNat + b.toNat) / 2 ^ 64 := by
  have h := carryOf_spec a b 0 (by decide)
  simpa using h

private theorem carryOf_zero_spec (a k : UInt64) (hk : k.toNat ≤ 1) :
    (carryOf a 0 (a + k)).toNat = (a.toNat + k.toNat) / 2 ^ 64 := by
  have h := carryOf_spec a 0 k hk
  simpa using h

private theorem mask64_and_feC (k : UInt64) (hk : k.toNat ≤ 1) :
    (feC &&& CT.mask64 k).toNat = k.toNat * (2 ^ 32 + 977) := by
  have hcases : k = 0 ∨ k = 1 := by
    by_cases h0 : k.toNat = 0
    · left; exact uint64_eq_of_toNat_eq h0
    · right
      apply uint64_eq_of_toNat_eq
      have h1n : (1 : UInt64).toNat = 1 := rfl
      omega
  rcases hcases with rfl | rfl
  · decide
  · decide

private theorem carry4_combine_base (B x0 x1 x2 x3 : Nat) :
    let s0 := x0 % B; let k0 := x0 / B
    let s1 := (x1 + k0) % B; let k1 := (x1 + k0) / B
    let s2 := (x2 + k1) % B; let k2 := (x2 + k1) / B
    let s3 := (x3 + k2) % B; let k3 := (x3 + k2) / B
    s0 + s1 * B + s2 * (B * B) + s3 * (B * (B * B)) + k3 * (B * (B * (B * B))) =
      x0 + x1 * B + x2 * (B * B) + x3 * (B * (B * B)) := by
  dsimp only
  have h0 : x0 % B + (x0 / B) * B = x0 := by rw [Nat.mul_comm, Nat.add_comm]; exact Nat.div_add_mod x0 B
  have h1 : (x1 + x0 / B) % B + ((x1 + x0 / B) / B) * B = x1 + x0 / B := by
    rw [Nat.mul_comm, Nat.add_comm]; exact Nat.div_add_mod _ B
  have h2 : (x2 + (x1 + x0 / B) / B) % B + ((x2 + (x1 + x0 / B) / B) / B) * B = x2 + (x1 + x0 / B) / B := by
    rw [Nat.mul_comm, Nat.add_comm]; exact Nat.div_add_mod _ B
  have h3 : (x3 + (x2 + (x1 + x0 / B) / B) / B) % B + ((x3 + (x2 + (x1 + x0 / B) / B) / B) / B) * B =
      x3 + (x2 + (x1 + x0 / B) / B) / B := by
    rw [Nat.mul_comm, Nat.add_comm]; exact Nat.div_add_mod _ B
  let a0 := x0 % B; let c0 := x0 / B
  let a1 := (x1 + c0) % B; let c1 := (x1 + c0) / B
  let a2 := (x2 + c1) % B; let c2 := (x2 + c1) / B
  let a3 := (x3 + c2) % B; let c3 := (x3 + c2) / B
  change a0 + a1 * B + a2 * (B * B) + a3 * (B * (B * B)) + c3 * (B * (B * (B * B))) = _
  have s3 : a3 * (B * (B * B)) + c3 * (B * (B * (B * B))) = (a3 + c3 * B) * (B * (B * B)) := by
    rw [Nat.add_mul, Nat.mul_assoc]
  have s2 : a2 * (B * B) + (x3 + c2) * (B * (B * B)) = (a2 + c2 * B) * (B * B) + x3 * (B * (B * B)) := by
    rw [Nat.add_mul, Nat.add_mul, Nat.mul_assoc c2 B (B * B)]
    ac_rfl
  have s1 : a1 * B + (x2 + c1) * (B * B) = (a1 + c1 * B) * B + x2 * (B * B) := by
    rw [Nat.add_mul, Nat.add_mul, Nat.mul_assoc c1 B B]
    ac_rfl
  have s0 : a0 + (x1 + c0) * B = (a0 + c0 * B) + x1 * B := by
    rw [Nat.add_mul]
    ac_rfl
  calc a0 + a1 * B + a2 * (B * B) + a3 * (B * (B * B)) + c3 * (B * (B * (B * B)))
      = a0 + a1 * B + a2 * (B * B) + (a3 * (B * (B * B)) + c3 * (B * (B * (B * B)))) := by
        simp only [Nat.add_assoc]
    _ = a0 + a1 * B + a2 * (B * B) + (x3 + c2) * (B * (B * B)) := by rw [s3, h3]
    _ = a0 + a1 * B + (a2 * (B * B) + (x3 + c2) * (B * (B * B))) := by simp only [Nat.add_assoc]
    _ = a0 + a1 * B + ((x2 + c1) * (B * B) + x3 * (B * (B * B))) := by rw [s2, h2]
    _ = a0 + (a1 * B + (x2 + c1) * (B * B)) + x3 * (B * (B * B)) := by simp only [Nat.add_assoc]
    _ = a0 + ((x1 + c0) * B + x2 * (B * B)) + x3 * (B * (B * B)) := by rw [s1, h1]
    _ = (a0 + (x1 + c0) * B) + x2 * (B * B) + x3 * (B * (B * B)) := by simp only [Nat.add_assoc]
    _ = x0 + x1 * B + x2 * (B * B) + x3 * (B * (B * B)) := by rw [s0, h0]

private theorem carry4_combine (x0 x1 x2 x3 : Nat) :
    let s0 := x0 % 2 ^ 64; let k0 := x0 / 2 ^ 64
    let s1 := (x1 + k0) % 2 ^ 64; let k1 := (x1 + k0) / 2 ^ 64
    let s2 := (x2 + k1) % 2 ^ 64; let k2 := (x2 + k1) / 2 ^ 64
    let s3 := (x3 + k2) % 2 ^ 64; let k3 := (x3 + k2) / 2 ^ 64
    s0 + s1 * 2 ^ 64 + s2 * 2 ^ 128 + s3 * 2 ^ 192 + k3 * 2 ^ 256 =
      x0 + x1 * 2 ^ 64 + x2 * 2 ^ 128 + x3 * 2 ^ 192 := by
  have e128 : 2 ^ 128 = 2 ^ 64 * 2 ^ 64 := by rw [← Nat.pow_add]
  have e192 : 2 ^ 192 = 2 ^ 64 * (2 ^ 64 * 2 ^ 64) := by rw [← e128, ← Nat.pow_add]
  have e256 : 2 ^ 256 = 2 ^ 64 * (2 ^ 64 * (2 ^ 64 * 2 ^ 64)) := by rw [← e192, ← Nat.pow_add]
  dsimp only
  rw [e128, e192, e256]
  exact carry4_combine_base (2 ^ 64) x0 x1 x2 x3

private theorem pow2_256_gt : 2 ^ 32 + 977 < 2 ^ 256 := by
  have h1 : 2 ^ 32 + 977 < 2 ^ 64 := by decide
  have h2 : 2 ^ 64 ≤ 2 ^ 256 := Nat.pow_le_pow_right (by decide) (by decide)
  exact Nat.lt_of_lt_of_le h1 h2

private theorem P_add_C : P + (2 ^ 32 + 977) = 2 ^ 256 := by
  unfold P
  have hle : 2 ^ 32 + 977 ≤ 2 ^ 256 := Nat.le_of_lt pow2_256_gt
  rw [Nat.sub_sub, Nat.sub_add_cancel hle]

private theorem P_lt_256 : P < 2 ^ 256 := by
  have hpos : 0 < 2 ^ 32 + 977 := by decide
  rw [← P_add_C]
  exact Nat.lt_add_of_pos_right hpos

private theorem limb_carry_le_one {x y k : Nat} (hx : x < 2 ^ 64) (hy : y < 2 ^ 64) (hk : k ≤ 1) :
    (x + y + k) / 2 ^ 64 ≤ 1 := by omega

private theorem add6_reassoc (u v w x y z : Nat) :
    u + v + w + x + y + z = u + w + x + y + (v + z) := by omega

private theorem add6_swap (u v w x y z : Nat) :
    u + v + w + x + y + z = u + w + x + y + z + v := by omega

theorem feAddInPlace_mod_p (a b : Fe) (ha : a.toNat < P) (hb : b.toNat < P) :
    (feAddInPlace a b).toNat % P = (a.toNat + b.toNat) % P := by
  unfold Fe.toNat at ha hb ⊢
  unfold feAddInPlace
  dsimp only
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
  have ha0 := a.a0.toNat_lt; have ha1 := a.a1.toNat_lt
  have ha2 := a.a2.toNat_lt; have ha3 := a.a3.toNat_lt
  have hb0 := b.a0.toNat_lt; have hb1 := b.a1.toNat_lt
  have hb2 := b.a2.toNat_lt; have hb3 := b.a3.toNat_lt
  have hs0 : s0.toNat = (a.a0.toNat + b.a0.toNat) % 2 ^ 64 := UInt64.toNat_add _ _
  have hk0 : k0.toNat = (a.a0.toNat + b.a0.toNat) / 2 ^ 64 := carryOf_add0_spec a.a0 b.a0
  have hk0_le : k0.toNat ≤ 1 := by rw [hk0]; exact limb_carry_le_one ha0 hb0 (Nat.zero_le 1)
  have hs1 : s1.toNat = (a.a1.toNat + b.a1.toNat + k0.toNat) % 2 ^ 64 := by
    simp [s1, UInt64.toNat_add, Nat.add_mod]
  have hk1 : k1.toNat = (a.a1.toNat + b.a1.toNat + k0.toNat) / 2 ^ 64 := carryOf_spec a.a1 b.a1 k0 hk0_le
  have hk1_le : k1.toNat ≤ 1 := by rw [hk1]; exact limb_carry_le_one ha1 hb1 hk0_le
  have hs2 : s2.toNat = (a.a2.toNat + b.a2.toNat + k1.toNat) % 2 ^ 64 := by
    simp [s2, UInt64.toNat_add, Nat.add_mod]
  have hk2 : k2.toNat = (a.a2.toNat + b.a2.toNat + k1.toNat) / 2 ^ 64 := carryOf_spec a.a2 b.a2 k1 hk1_le
  have hk2_le : k2.toNat ≤ 1 := by rw [hk2]; exact limb_carry_le_one ha2 hb2 hk1_le
  have hs3 : s3.toNat = (a.a3.toNat + b.a3.toNat + k2.toNat) % 2 ^ 64 := by
    simp [s3, UInt64.toNat_add, Nat.add_mod]
  have hk3 : k3.toNat = (a.a3.toNat + b.a3.toNat + k2.toNat) / 2 ^ 64 := carryOf_spec a.a3 b.a3 k2 hk2_le
  have hk3_le : k3.toNat ≤ 1 := by rw [hk3]; exact limb_carry_le_one ha3 hb3 hk2_le
  have hsum1 : s0.toNat + s1.toNat * 2 ^ 64 + s2.toNat * 2 ^ 128 + s3.toNat * 2 ^ 192 + k3.toNat * 2 ^ 256 =
      (a.a0.toNat + a.a1.toNat * 2 ^ 64 + a.a2.toNat * 2 ^ 128 + a.a3.toNat * 2 ^ 192) +
      (b.a0.toNat + b.a1.toNat * 2 ^ 64 + b.a2.toNat * 2 ^ 128 + b.a3.toNat * 2 ^ 192) := by
    have hc := carry4_combine (a.a0.toNat + b.a0.toNat) (a.a1.toNat + b.a1.toNat)
      (a.a2.toNat + b.a2.toNat) (a.a3.toNat + b.a3.toNat)
    dsimp only at hc
    rw [hs0, hs1, hs2, hs3, hk3, hk2, hk1, hk0, hc]
    simp only [Nat.add_mul, Nat.add_assoc, Nat.add_left_comm]
  have hc0 : c0.toNat = k3.toNat * (2 ^ 32 + 977) := mask64_and_feC k3 hk3_le
  have hr0 : r0.toNat = (s0.toNat + c0.toNat) % 2 ^ 64 := UInt64.toNat_add _ _
  have hck0 : ck0.toNat = (s0.toNat + c0.toNat) / 2 ^ 64 := carryOf_add0_spec s0 c0
  have hck0_le : ck0.toNat ≤ 1 := by rw [hck0]; exact limb_carry_le_one s0.toNat_lt c0.toNat_lt (Nat.zero_le 1)
  have hr1 : r1.toNat = (s1.toNat + ck0.toNat) % 2 ^ 64 := UInt64.toNat_add _ _
  have hck1 : ck1.toNat = (s1.toNat + ck0.toNat) / 2 ^ 64 := carryOf_zero_spec s1 ck0 hck0_le
  have hck1_le : ck1.toNat ≤ 1 := by
    rw [hck1]
    have h0lt : 0 < 2 ^ 64 := by decide
    simpa using limb_carry_le_one s1.toNat_lt h0lt hck0_le
  have hr2 : r2.toNat = (s2.toNat + ck1.toNat) % 2 ^ 64 := UInt64.toNat_add _ _
  have hck2 : ck2.toNat = (s2.toNat + ck1.toNat) / 2 ^ 64 := carryOf_zero_spec s2 ck1 hck1_le
  have hcomb2 : r0.toNat + r1.toNat * 2 ^ 64 + r2.toNat * 2 ^ 128 +
      ((s3.toNat + ck2.toNat) % 2 ^ 64) * 2 ^ 192 + ((s3.toNat + ck2.toNat) / 2 ^ 64) * 2 ^ 256 =
      (s0.toNat + c0.toNat) + s1.toNat * 2 ^ 64 + s2.toNat * 2 ^ 128 + s3.toNat * 2 ^ 192 := by
    have hc := carry4_combine (s0.toNat + c0.toNat) s1.toNat s2.toNat s3.toNat
    dsimp only at hc
    rw [hr0, hr1, hr2, hck2, hck1, hck0]
    exact hc
  have hPdef : P + (2 ^ 32 + 977) = 2 ^ 256 := P_add_C
  have hS_plus_c0_lt : (s0.toNat + c0.toNat) + s1.toNat * 2 ^ 64 + s2.toNat * 2 ^ 128 + s3.toNat * 2 ^ 192 < 2 ^ 256 := by
    by_cases hk : k3.toNat = 0
    · rw [hc0, hk]
      have hs0lt := s0.toNat_lt; have hs1lt := s1.toNat_lt
      have hs2lt := s2.toNat_lt; have hs3lt := s3.toNat_lt
      have h0 : s0.toNat + 0 * (2 ^ 32 + 977) = s0.toNat := by simp
      rw [h0]
      have e128 : 2 ^ 64 * 2 ^ 64 = 2 ^ 128 := by rw [← Nat.pow_add]
      have e192 : 2 ^ 64 * 2 ^ 128 = 2 ^ 192 := by rw [← Nat.pow_add]
      have e256 : 2 ^ 64 * 2 ^ 192 = 2 ^ 256 := by rw [← Nat.pow_add]
      have hb1 : s0.toNat + s1.toNat * 2 ^ 64 < 2 ^ 128 := by
        have h1 : s1.toNat + 1 ≤ 2 ^ 64 := Nat.succ_le_of_lt hs1lt
        calc s0.toNat + s1.toNat * 2 ^ 64 < 2 ^ 64 + s1.toNat * 2 ^ 64 := Nat.add_lt_add_right hs0lt _
          _ = (s1.toNat + 1) * 2 ^ 64 := by rw [Nat.add_mul, Nat.one_mul, Nat.add_comm]
          _ ≤ 2 ^ 64 * 2 ^ 64 := Nat.mul_le_mul_right _ h1
          _ = 2 ^ 128 := e128
      have hb2 : s0.toNat + s1.toNat * 2 ^ 64 + s2.toNat * 2 ^ 128 < 2 ^ 192 := by
        have h2 : s2.toNat + 1 ≤ 2 ^ 64 := Nat.succ_le_of_lt hs2lt
        calc s0.toNat + s1.toNat * 2 ^ 64 + s2.toNat * 2 ^ 128
            < 2 ^ 128 + s2.toNat * 2 ^ 128 := Nat.add_lt_add_right hb1 _
          _ = (s2.toNat + 1) * 2 ^ 128 := by rw [Nat.add_mul, Nat.one_mul, Nat.add_comm]
          _ ≤ 2 ^ 64 * 2 ^ 128 := Nat.mul_le_mul_right _ h2
          _ = 2 ^ 192 := e192
      have h3 : s3.toNat + 1 ≤ 2 ^ 64 := Nat.succ_le_of_lt hs3lt
      calc s0.toNat + s1.toNat * 2 ^ 64 + s2.toNat * 2 ^ 128 + s3.toNat * 2 ^ 192
          < 2 ^ 192 + s3.toNat * 2 ^ 192 := Nat.add_lt_add_right hb2 _
        _ = (s3.toNat + 1) * 2 ^ 192 := by rw [Nat.add_mul, Nat.one_mul, Nat.add_comm]
        _ ≤ 2 ^ 64 * 2 ^ 192 := Nat.mul_le_mul_right _ h3
        _ = 2 ^ 256 := e256
    · have hk1' : k3.toNat = 1 := Nat.le_antisymm hk3_le (Nat.pos_of_ne_zero hk)
      rw [hc0, hk1', Nat.one_mul]
      rw [hk1', Nat.one_mul] at hsum1
      have hlt2P : (a.a0.toNat + a.a1.toNat * 2 ^ 64 + a.a2.toNat * 2 ^ 128 + a.a3.toNat * 2 ^ 192) +
          (b.a0.toNat + b.a1.toNat * 2 ^ 64 + b.a2.toNat * 2 ^ 128 + b.a3.toNat * 2 ^ 192) < P + P :=
        Nat.add_lt_add ha hb
      have hstep : s0.toNat + (2 ^ 32 + 977) + s1.toNat * 2 ^ 64 + s2.toNat * 2 ^ 128 + s3.toNat * 2 ^ 192 + 2 ^ 256 =
          (a.a0.toNat + a.a1.toNat * 2 ^ 64 + a.a2.toNat * 2 ^ 128 + a.a3.toNat * 2 ^ 192) +
          (b.a0.toNat + b.a1.toNat * 2 ^ 64 + b.a2.toNat * 2 ^ 128 + b.a3.toNat * 2 ^ 192) + (2 ^ 32 + 977) := by
        rw [← hsum1]
        exact add6_swap s0.toNat (2 ^ 32 + 977) (s1.toNat * 2 ^ 64) (s2.toNat * 2 ^ 128) (s3.toNat * 2 ^ 192) (2 ^ 256)
      have hlt_rhs : P + P + (2 ^ 32 + 977) < 2 ^ 256 + 2 ^ 256 := by
        rw [Nat.add_assoc, hPdef]; exact Nat.add_lt_add_right P_lt_256 _
      have hlt_all : s0.toNat + (2 ^ 32 + 977) + s1.toNat * 2 ^ 64 + s2.toNat * 2 ^ 128 + s3.toNat * 2 ^ 192 + 2 ^ 256 < 2 ^ 256 + 2 ^ 256 := by
        rw [hstep]; exact Nat.lt_trans (Nat.add_lt_add_right hlt2P _) hlt_rhs
      exact Nat.lt_of_add_lt_add_right hlt_all
  have hck3_zero : (s3.toNat + ck2.toNat) / 2 ^ 64 = 0 := by
    cases Nat.eq_zero_or_pos ((s3.toNat + ck2.toNat) / 2 ^ 64) with
    | inl hz => exact hz
    | inr hpos =>
      have hge256 : 2 ^ 256 ≤ ((s3.toNat + ck2.toNat) / 2 ^ 64) * 2 ^ 256 := by
        simpa using Nat.mul_le_mul_right (2 ^ 256) hpos
      have hle : ((s3.toNat + ck2.toNat) / 2 ^ 64) * 2 ^ 256 ≤
          (s0.toNat + c0.toNat) + s1.toNat * 2 ^ 64 + s2.toNat * 2 ^ 128 + s3.toNat * 2 ^ 192 := by
        rw [← hcomb2]; exact Nat.le_add_left _ _
      exact False.elim (Nat.not_lt_of_ge (Nat.le_trans hge256 hle) hS_plus_c0_lt)
  have hr3_no_ovf : s3.toNat + ck2.toNat < 2 ^ 64 := by
    have hdm := Nat.div_add_mod (s3.toNat + ck2.toNat) (2 ^ 64)
    rw [hck3_zero, Nat.mul_zero, Nat.zero_add] at hdm
    rw [← hdm]
    exact Nat.mod_lt _ (by decide)
  have hr3 : r3.toNat = s3.toNat + ck2.toNat := by
    rw [UInt64.toNat_add, Nat.mod_eq_of_lt hr3_no_ovf]
  have hsum2 : r0.toNat + r1.toNat * 2 ^ 64 + r2.toNat * 2 ^ 128 + r3.toNat * 2 ^ 192 + k3.toNat * P =
      (a.a0.toNat + a.a1.toNat * 2 ^ 64 + a.a2.toNat * 2 ^ 128 + a.a3.toNat * 2 ^ 192) +
      (b.a0.toNat + b.a1.toNat * 2 ^ 64 + b.a2.toNat * 2 ^ 128 + b.a3.toNat * 2 ^ 192) := by
    rw [hck3_zero, Nat.zero_mul, Nat.add_zero, Nat.mod_eq_of_lt hr3_no_ovf, ← hr3] at hcomb2
    rw [hcomb2, hc0, ← hsum1]
    have hmul : k3.toNat * (2 ^ 32 + 977) + k3.toNat * P = k3.toNat * 2 ^ 256 := by
      rw [← Nat.mul_add, Nat.add_comm (2 ^ 32 + 977) P, hPdef]
    calc s0.toNat + k3.toNat * (2 ^ 32 + 977) + s1.toNat * 2 ^ 64 + s2.toNat * 2 ^ 128 + s3.toNat * 2 ^ 192 + k3.toNat * P
        = s0.toNat + s1.toNat * 2 ^ 64 + s2.toNat * 2 ^ 128 + s3.toNat * 2 ^ 192 + (k3.toNat * (2 ^ 32 + 977) + k3.toNat * P) :=
          add6_reassoc s0.toNat (k3.toNat * (2 ^ 32 + 977)) (s1.toNat * 2 ^ 64) (s2.toNat * 2 ^ 128) (s3.toNat * 2 ^ 192) (k3.toNat * P)
      _ = s0.toNat + s1.toNat * 2 ^ 64 + s2.toNat * 2 ^ 128 + s3.toNat * 2 ^ 192 + k3.toNat * 2 ^ 256 := by rw [hmul]
  change (r0.toNat + r1.toNat * 2 ^ 64 + r2.toNat * 2 ^ 128 + r3.toNat * 2 ^ 192) % P = _
  rw [← hsum2, Nat.add_mul_mod_self_right]

end SiloLakeE2E
