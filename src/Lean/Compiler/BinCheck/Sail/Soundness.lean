/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
import Lean.Compiler.BinCheck.Sail.Types
import Lean.Compiler.BinCheck.Sail.Semantics
import Lean.Compiler.BinCheck.Sail.Analyze

/-!
# Kernel-Checked Non-Circular Soundness Proof (`sail_taint_sound`)

Proves directly against the independent concrete x86-64 operational semantics in
`Lean.Compiler.BinCheck.Sail.Semantics` that if `analyzeSailFn cfg insns` returns `isClean = true`,
then for ANY two low-equivalent initial concrete machine states `s₁, s₂`:
1. Their entire observable leakage traces (`pc`, `memAddrs`, `shiftCount`, `isDoit`,
   `varTimeOperands`, `branchTaken`, `callTarget`, `freeResidue`) are **identical** (`tr₁ = tr₂`).
2. Whenever execution reaches `ret` (or tail `free`), BOTH runs halt together and their
   entire stack frames are byte-for-byte **identical** (zero secret stack residue).
3. Whenever `free` executes with `expectWipeBytes = n`, the observed heap residue is
   provably all-zero (`some (List.replicate n 0#8)`).

All theorems in this file depend ONLY on `[propext, Classical.choice, Quot.sound]`
with ZERO `sorry`, enforced by `Lean.Compiler.BinCheck.Gate`.
-/

namespace Lean.Compiler.BinCheck.Sail

/-! ## Section 1: Concrete Memory Layout, Region Safety & External Call Contract -/

/-- Concrete process memory layout separating the stack frame (covering at least ±1 MiB),
    each secret heap object, and public/global memory. Purely a concrete address-space
    property with zero reference to taint or secrecy. -/
structure MemoryLayout where
  sp0       : BitVec 64
  stackLo   : Int
  stackHi   : Int
  stackCoversWindow : stackLo ≤ -1048576 ∧ 1048576 ≤ stackHi
  heapBase  : Nat → BitVec 64
  heapSize  : Nat → Nat
  isGlobal  : BitVec 64 → Prop
  stackInj  : ∀ o1 o2 : Int,
    stackLo ≤ o1 → o1 < stackHi → stackLo ≤ o2 → o2 < stackHi →
    sp0 + BitVec.ofInt 64 o1 = sp0 + BitVec.ofInt 64 o2 → o1 = o2
  stackHeapDisjoint : ∀ id (o1 o2 : Int),
    stackLo ≤ o1 → o1 < stackHi → 0 ≤ o2 → o2 < Int.ofNat (heapSize id) →
    sp0 + BitVec.ofInt 64 o1 ≠ heapBase id + BitVec.ofInt 64 o2
  heapHeapDisjoint : ∀ id1 id2 (o1 o2 : Int),
    id1 ≠ id2 →
    0 ≤ o1 → o1 < Int.ofNat (heapSize id1) →
    0 ≤ o2 → o2 < Int.ofNat (heapSize id2) →
    heapBase id1 + BitVec.ofInt 64 o1 ≠ heapBase id2 + BitVec.ofInt 64 o2
  globalDisjointStack : ∀ a (o : Int),
    isGlobal a → stackLo ≤ o → o < stackHi → a ≠ sp0 + BitVec.ofInt 64 o
  globalDisjointHeap : ∀ a id (o : Int),
    isGlobal a → 0 ≤ o → o < Int.ofNat (heapSize id) → a ≠ heapBase id + BitVec.ofInt 64 o

def MemoryLayout.inStackOff (L : MemoryLayout) (o : Int) : Prop :=
  L.stackLo ≤ o ∧ o < L.stackHi

def MemoryLayout.isHeapAddr (L : MemoryLayout) (id : Nat) (a : BitVec 64) : Prop :=
  ∃ o : Int, 0 ≤ o ∧ o < Int.ofNat (L.heapSize id) ∧ a = L.heapBase id + BitVec.ofInt 64 o

def MemoryLayout.isAnyHeapAddr (L : MemoryLayout) (a : BitVec 64) : Prop :=
  ∃ id, L.isHeapAddr id a

private theorem stackOffInWindow_to_inStackOff (L : MemoryLayout) {o : Int}
    (hw : stackOffInWindow o = true) : L.inStackOff o := by
  simp only [stackOffInWindow, Bool.and_eq_true, decide_eq_true_eq] at hw
  have ⟨hlo, hhi⟩ := L.stackCoversWindow
  exact ⟨by omega, by omega⟩

/-- Concrete spatial memory safety for a single instruction step: stack accesses stay in
    `[stackLo, stackHi)`, heap-object dereferences stay within their object, and global
    dereferences stay in `L.isGlobal`. Completely independent of secrecy/taint. -/
def StepRegionSafe (L : MemoryLayout) (abs : AbsState) (di : DecodedInsn) (s₁ s₂ : ConcState) : Prop :=
  let npc := di.nextPc
  let checkMa (ma : MemAddr) (w : OpWidth) : Prop :=
    match resolveMemAddr abs ma with
    | .spOff off => ∀ i, i < w.byteSize → L.inStackOff (off + Int.ofNat i)
    | .heapObj id _ =>
      ∀ i, i < w.byteSize →
        L.isHeapAddr id (evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i) ∧
        L.isHeapAddr id (evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 i)
    | .globalPtr =>
      ∀ i, i < w.byteSize →
        L.isGlobal (evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i) ∧
        L.isGlobal (evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 i)
    | .unknown => True
  match di.insn with
  | .movStore w ma _ =>
    checkMa ma w ∧
    (match abs.stackWipe with
     | some sw =>
       if w == .w64 && !sw.stepDone &&
          ma == { base := some sw.ptrReg, index := none, scale := 1, disp := 0, ripRel := false } then
         ∀ curOff, s₁.regs sw.ptrReg = L.sp0 + BitVec.ofInt 64 curOff →
           ∀ i, i < 8 → L.inStackOff (curOff + Int.ofNat i)
       else True
     | none => True)
  | .aluRI op w dst imm =>
    match abs.stackWipe with
    | some sw =>
      if op == .add && w == .w64 && imm == 8#64 && sw.ptrReg == dst && sw.stepDone then
        ∀ curOff, s₁.regs sw.ptrReg = L.sp0 + BitVec.ofInt 64 curOff → L.inStackOff (curOff + 8)
      else True
    | none => True
  | .movLoad w _ ma | .movStoreImm w ma _
  | .aluRM _ w _ ma | .aluMR _ w ma _ | .aluMI _ w ma _
  | .unaryM _ w ma
  | .cmpRM w _ ma | .cmpMR w ma _ | .cmpMI w ma _ | .testMR w ma _ | .testMI w ma _
  | .imulRM w _ ma | .imulRMI w _ ma _ | .lockAluMI _ w ma _ | .lockAluMR _ w ma _ => checkMa ma w
  | .movzxM srcW _ _ ma | .movsxM srcW _ _ ma => checkMa ma srcW
  | .push _ =>
    match abs.regPtr .rsp with
    | .spOff off => ∀ i, i < 8 → L.inStackOff (off - 8 + Int.ofNat i)
    | _ => True
  | .pushM ma =>
    checkMa ma .w64 ∧
    (match abs.regPtr .rsp with
     | .spOff off => ∀ i, i < 8 → L.inStackOff (off - 8 + Int.ofNat i)
     | _ => True)
  | .pop _ =>
    match abs.regPtr .rsp with
    | .spOff off => ∀ i, i < 8 → L.inStackOff (off + Int.ofNat i)
    | _ => True
  | _ => True

/-- System V x86-64 ABI callee-saved registers. -/
def isCalleeSaved : X86Reg → Bool
  | .rbx | .rsp | .rbp | .r12 | .r13 | .r14 | .r15 => true
  | _ => false

/-- Minimal System V x86-64 ABI contract for external callees (`malloc`, verified object-pointer-returning
    `@[secret]` callees, and arbitrary unknown functions):
    - All preserve callee-saved registers (`rbx, rsp, rbp, r12..r15`).
    - All preserve equality of non-heap memory when called from states with equal non-heap memory.
    - Allowlisted allocators (`onAlloc`), given equal size in `rdi`, return equal pointers in `rax`
      and preserve existing public heap object-pointer slots.
    - Verified `@[secret]` callees returning heap-object pointers (`onSecretObjCall`) return equal
      pointers in `rax` and preserve public heap object-pointer slots. -/
structure ExtCallSound (L : MemoryLayout) (ext : ExtCallModel) : Prop where
  allocCalleeSaved : ∀ target s r, isCalleeSaved r = true → (ext.onAlloc target s).regs r = s.regs r
  allocRetEq : ∀ target s₁ s₂,
    s₁.regs .rdi = s₂.regs .rdi →
    (ext.onAlloc target s₁).regs .rax = (ext.onAlloc target s₂).regs .rax
  allocMemEq : ∀ target s₁ s₂,
    s₁.regs .rdi = s₂.regs .rdi →
    ∀ a, ¬ L.isAnyHeapAddr a → s₁.mem a = s₂.mem a →
      (ext.onAlloc target s₁).mem a = (ext.onAlloc target s₂).mem a
  allocObjPtrEq : ∀ target s₁ s₂,
    s₁.regs .rdi = s₂.regs .rdi →
    ∀ a, s₁.mem a = s₂.mem a →
      (ext.onAlloc target s₁).mem a = (ext.onAlloc target s₂).mem a
  secretObjCalleeSaved : ∀ target s r, isCalleeSaved r = true → (ext.onSecretObjCall target s).regs r = s.regs r
  secretObjRetEq : ∀ target s₁ s₂,
    (ext.onSecretObjCall target s₁).regs .rax = (ext.onSecretObjCall target s₂).regs .rax
  secretObjMemEq : ∀ target (secAddrs : BitVec 64 → Prop) s₁ s₂,
    (∀ a, ¬ secAddrs a → ¬ L.isAnyHeapAddr a → s₁.mem a = s₂.mem a) →
    ∀ a, ¬ secAddrs a → ¬ L.isAnyHeapAddr a →
      (ext.onSecretObjCall target s₁).mem a = (ext.onSecretObjCall target s₂).mem a
  secretObjPtrEq : ∀ target s₁ s₂,
    ∀ a, s₁.mem a = s₂.mem a →
      (ext.onSecretObjCall target s₁).mem a = (ext.onSecretObjCall target s₂).mem a
  callCalleeSaved : ∀ target s r, isCalleeSaved r = true → (ext.onCall target s).regs r = s.regs r
  callMemEq : ∀ target s₁ s₂,
    (∀ a, ¬ L.isAnyHeapAddr a → s₁.mem a = s₂.mem a) →
    ∀ a, ¬ L.isAnyHeapAddr a → (ext.onCall target s₁).mem a = (ext.onCall target s₂).mem a
  secretCallMemEq : ∀ target (secAddrs : BitVec 64 → Prop) s₁ s₂,
    (∀ a, ¬ secAddrs a → ¬ L.isAnyHeapAddr a → s₁.mem a = s₂.mem a) →
    ∀ a, ¬ secAddrs a → ¬ L.isAnyHeapAddr a →
      (ext.onCall target s₁).mem a = (ext.onCall target s₂).mem a
  secretCallObjPtrEq : ∀ target s₁ s₂,
    ∀ a, s₁.mem a = s₂.mem a →
      (ext.onCall target s₁).mem a = (ext.onCall target s₂).mem a

/-! ## Section 2: Relational Concretization (`RelCompat`) & Initial Low-Equivalence -/

/-- Set of concrete addresses corresponding to stack offsets currently marked secret. -/
def addrInSecStack (sp0 : BitVec 64) (abs : AbsState) (a : BitVec 64) : Prop :=
  ∃ o ∈ abs.secStackBytes, a = sp0 + BitVec.ofInt 64 o

/-- Concrete pointer provenance agreement for a register pair `(v₁, v₂)`. -/
def ptrCompat (L : MemoryLayout) (p : PtrOrigin) (v₁ v₂ : BitVec 64) : Prop :=
  match p with
  | .spOff off => v₁ = L.sp0 + BitVec.ofInt 64 off ∧ v₂ = L.sp0 + BitVec.ofInt 64 off
  | .heapObj id (some off) =>
    v₁ = L.heapBase id + BitVec.ofInt 64 off ∧ v₂ = L.heapBase id + BitVec.ofInt 64 off
  | .heapObj _ none => v₁ = v₂
  | .globalPtr => v₁ = v₂
  | .unknown => True

/-- Concrete invariant for an active scalar stack-frame zeroing loop `sw`. -/
def stackWipeCompat (L : MemoryLayout) (sw : StackWipeState) (s₁ s₂ : ConcState) : Prop :=
  ∃ k : Nat,
    let curOff : Int := sw.startOff + Int.ofNat (8 * k)
    s₁.regs sw.ptrReg = L.sp0 + BitVec.ofInt 64 curOff ∧
    s₂.regs sw.ptrReg = L.sp0 + BitVec.ofInt 64 curOff ∧
    L.inStackOff curOff ∧
    (∀ o : Int, sw.startOff ≤ o → o < curOff + (if sw.stepDone then 8 else 0) →
      L.inStackOff o ∧
      s₁.mem (L.sp0 + BitVec.ofInt 64 o) = 0#8 ∧
      s₂.mem (L.sp0 + BitVec.ofInt 64 o) = 0#8) ∧
    (∀ endOff, sw.cmpEndOff = some endOff →
      s₁.flags.zf = (s₁.regs sw.ptrReg == L.sp0 + BitVec.ofInt 64 endOff) ∧
      s₂.flags.zf = (s₂.regs sw.ptrReg == L.sp0 + BitVec.ofInt 64 endOff))

/-- Relational concretization `γ(abs)`: two concrete machine states `s₁, s₂` are
    consistent with abstract state `abs` under memory layout `L`. -/
structure RelCompat (L : MemoryLayout) (abs : AbsState) (s₁ s₂ : ConcState) : Prop where
  pcEq          : s₁.pc = s₂.pc
  haltedEq      : s₁.halted = s₂.halted
  regEq         : ∀ r, abs.regTaint r = .pub → s₁.regs r = s₂.regs r
  regPtrOk      : ∀ r, ptrCompat L (abs.regPtr r) (s₁.regs r) (s₂.regs r)
  regZeroOk     : ∀ r, abs.regZero r = true → s₁.regs r = 0#64 ∧ s₂.regs r = 0#64
  flagsEq       : abs.flagsTaint = .pub → s₁.flags = s₂.flags
  cfEq          : abs.cfTaint = .pub → s₁.flags.cf = s₂.flags.cf
  memLowEq      : ∀ a, ¬ addrInSecStack L.sp0 abs a → ¬ L.isAnyHeapAddr a → s₁.mem a = s₂.mem a
  heapWipedOk   : ∀ id off, (id, off) ∈ abs.wipedHeapBytes →
    L.isHeapAddr id (L.heapBase id + BitVec.ofInt 64 off) ∧
    s₁.mem (L.heapBase id + BitVec.ofInt 64 off) = 0#8 ∧
    s₂.mem (L.heapBase id + BitVec.ofInt 64 off) = 0#8
  stackWipedOk  : ∀ off, off ∈ abs.wipedStackBytes →
    L.inStackOff off ∧
    s₁.mem (L.sp0 + BitVec.ofInt 64 off) = 0#8 ∧
    s₂.mem (L.sp0 + BitVec.ofInt 64 off) = 0#8
  stackPtrsOk   : ∀ off p, (off, p) ∈ abs.stackPtrs →
    (∀ i, i < 8 → L.inStackOff (off + Int.ofNat i)) ∧
    ptrCompat L p (readMemLE s₁.mem (L.sp0 + BitVec.ofInt 64 off) .w64)
                  (readMemLE s₂.mem (L.sp0 + BitVec.ofInt 64 off) .w64)
  objPtrSlotsOk : ∀ id off, (id, off) ∈ abs.objPtrSlots →
    ∀ i, i < 8 →
      L.isHeapAddr id (L.heapBase id + BitVec.ofInt 64 (off + Int.ofNat i)) ∧
      s₁.mem (L.heapBase id + BitVec.ofInt 64 (off + Int.ofNat i)) =
      s₂.mem (L.heapBase id + BitVec.ofInt 64 (off + Int.ofNat i))
  stackWipeOk   : ∀ sw, abs.stackWipe = some sw → stackWipeCompat L sw s₁ s₂

/-- Initial low-equivalence of two concrete states at function entry `cfg.entryPc`:
    - Equal entry PC, `halted = false`, `%rsp = L.sp0`, equal flags;
    - Secret heap object pointer registers hold their respective `L.heapBase id` in both runs;
    - Leading `ptrFields` 8-byte object-pointer slots (`m_objs[]`) in container objects agree;
    - Every non-secret register is equal across both runs;
    - All memory outside the secret heap objects (entire stack frame + globals) is equal;
    - Secret register values and secret scalar heap contents may differ ARBITRARILY! -/
structure InitialLowEquiv (cfg : SailAuditConfig) (L : MemoryLayout) (s₁ s₂ : ConcState) : Prop where
  pc1           : s₁.pc = cfg.entryPc
  pc2           : s₂.pc = cfg.entryPc
  halted1       : s₁.halted = false
  halted2       : s₂.halted = false
  sp1           : s₁.regs .rsp = L.sp0
  sp2           : s₂.regs .rsp = L.sp0
  flagsEq       : s₁.flags = s₂.flags
  objRegs       : ∀ (i : Nat) (r : X86Reg),
    cfg.secretObjRegs[i]? = some r →
    s₁.regs r = L.heapBase i ∧ s₂.regs r = L.heapBase i
  objPtrSlotsEq : ∀ (i : Nat) (off : Int),
    (i, off) ∈ initObjPtrSlots cfg.secretObjPtrFields →
    ∀ b, b < 8 →
      L.isHeapAddr i (L.heapBase i + BitVec.ofInt 64 (off + Int.ofNat b)) ∧
      s₁.mem (L.heapBase i + BitVec.ofInt 64 (off + Int.ofNat b)) =
      s₂.mem (L.heapBase i + BitVec.ofInt 64 (off + Int.ofNat b))
  pubRegEq      : ∀ r, ¬ (r ∈ cfg.secretRegs) → s₁.regs r = s₂.regs r
  memEq         : ∀ a, ¬ L.isAnyHeapAddr a → s₁.mem a = s₂.mem a

/-! ## Section 3: Algebraic, List, Register, and Memory Helper Lemmas -/

private theorem reg_mem_all (r : X86Reg) : r ∈ X86Reg.all := by
  cases r <;> simp [X86Reg.all]

private theorem ofInt_zero : BitVec.ofInt 64 0 = 0#64 := rfl

private theorem ofInt_ofNat (n : Nat) : BitVec.ofInt 64 (Int.ofNat n) = BitVec.ofNat 64 n :=
  BitVec.ofInt_natCast 64 n

private theorem ofInt_add (a b : Int) :
    BitVec.ofInt 64 (a + b) = BitVec.ofInt 64 a + BitVec.ofInt 64 b :=
  BitVec.ofInt_add (n := 64) (x := a) (y := b)

private theorem ofInt_sub (a b : Int) :
    BitVec.ofInt 64 (a - b) = BitVec.ofInt 64 a - BitVec.ofInt 64 b := by
  rw [Int.sub_eq_add_neg, ofInt_add, BitVec.ofInt_neg, BitVec.sub_eq_add_neg]

private theorem bv_add_sub_assoc (a b c : BitVec 64) : a + (b - c) = (a + b) - c := by
  simp [BitVec.sub_eq_add_neg, BitVec.add_assoc]

private theorem ofInt_toInt (x : BitVec 64) : BitVec.ofInt 64 x.toInt = x :=
  BitVec.ofInt_toInt

private theorem mem_byteRange {base : Int} {n : Nat} {o : Int} :
    o ∈ byteRange base n ↔ ∃ i, i < n ∧ o = base + Int.ofNat i := by
  induction n generalizing base with
  | zero => simp [byteRange]
  | succ k ih =>
    simp only [byteRange, List.mem_cons, ih]
    constructor
    · intro h
      cases h with
      | inl h =>
        subst h
        exact ⟨0, Nat.zero_lt_succ k, by change o = o + 0; omega⟩
      | inr h =>
        rcases h with ⟨i, hi, rfl⟩
        exact ⟨i + 1, Nat.succ_lt_succ hi, by simp only [Int.ofNat_eq_natCast, Int.natCast_add]; omega⟩
    · rintro ⟨i, hi, rfl⟩
      cases i with
      | zero => left; change base + 0 = base; omega
      | succ j =>
        right
        exact ⟨j, Nat.lt_of_succ_lt_succ hi, by simp only [Int.ofNat_eq_natCast, Int.natCast_add]; omega⟩

private theorem mem_dedupList_aux [BEq α] [LawfulBEq α] (xs acc : List α) (x : α) :
    x ∈ xs.foldl (fun acc y => if acc.contains y then acc else acc ++ [y]) acc ↔
      x ∈ acc ∨ x ∈ xs := by
  induction xs generalizing acc with
  | nil => simp
  | cons y ys ih =>
    simp only [List.foldl_cons, ih, List.mem_cons]
    cases hy : acc.contains y with
    | true =>
      simp only [↓reduceIte]
      have hyMem : y ∈ acc := List.contains_iff_mem.mp hy
      constructor
      · intro h; cases h with
        | inl h => exact Or.inl h
        | inr h => exact Or.inr (Or.inr h)
      · intro h; cases h with
        | inl h => exact Or.inl h
        | inr h => cases h with
          | inl h => subst h; exact Or.inl hyMem
          | inr h => exact Or.inr h
    | false =>
      simp only [Bool.false_eq_true, ↓reduceIte, List.mem_append, List.mem_singleton]
      constructor
      · intro h; cases h with
        | inl h => cases h with
          | inl h => exact Or.inl h
          | inr h => exact Or.inr (Or.inl h)
        | inr h => exact Or.inr (Or.inr h)
      · intro h; cases h with
        | inl h => exact Or.inl (Or.inl h)
        | inr h => cases h with
          | inl h => exact Or.inl (Or.inr h)
          | inr h => exact Or.inr h

private theorem mem_dedupList [BEq α] [LawfulBEq α] (xs : List α) (x : α) :
    x ∈ dedupList xs ↔ x ∈ xs := by
  unfold dedupList
  have h := mem_dedupList_aux xs [] x
  simpa using h

private theorem taint_le_pub {t₁ t₂ : Taint} (hle : Taint.le t₁ t₂ = true) (h2 : t₂ = .pub) :
    t₁ = .pub := by
  cases t₁ <;> cases t₂ <;> simp_all [Taint.le]

private theorem taint_join_eq_pub {t₁ t₂ : Taint} :
    Taint.join t₁ t₂ = .pub ↔ t₁ = .pub ∧ t₂ = .pub := by
  cases t₁ <;> cases t₂ <;> simp [Taint.join]

private theorem readRegW_eq {regs₁ regs₂ : X86Reg → BitVec 64} {w : OpWidth} {r : X86Reg}
    (h : regs₁ r = regs₂ r) : readRegW regs₁ w r = readRegW regs₂ w r := by
  simp [readRegW, h]

private theorem writeRegW_same_full {regs : X86Reg → BitVec 64} {w : OpWidth} {r : X86Reg}
    {v : BitVec 64} (hw : w.overwritesFullReg = true) :
    writeRegW regs w r v r = v &&& widthMask w := by
  cases w with
  | w64 =>
    have hmask : v &&& 0xffffffffffffffff#64 = v := by
      have : (0xffffffffffffffff#64 : BitVec 64) = BitVec.allOnes 64 := rfl
      rw [this, BitVec.and_allOnes]
    simp [writeRegW, widthMask, hmask]
  | w32 => simp [writeRegW, widthMask]
  | w16 => simp [OpWidth.overwritesFullReg] at hw
  | w8  => simp [OpWidth.overwritesFullReg] at hw

private theorem writeRegW_same_64 {regs : X86Reg → BitVec 64} {r : X86Reg} {v : BitVec 64} :
    writeRegW regs .w64 r v r = v := by
  simp [writeRegW]

private theorem writeRegW_other {regs : X86Reg → BitVec 64} {w : OpWidth} {r r' : X86Reg}
    {v : BitVec 64} (hne : r' ≠ r) :
    writeRegW regs w r v r' = regs r' := by
  simp [writeRegW, hne]

private theorem writeRegW_eq_of_eq {regs₁ regs₂ : X86Reg → BitVec 64} {w : OpWidth} {r : X86Reg}
    {v₁ v₂ : BitVec 64} (hreg : regs₁ r = regs₂ r) (hv : v₁ = v₂) :
    writeRegW regs₁ w r v₁ r = writeRegW regs₂ w r v₂ r := by
  cases w <;> simp [writeRegW, hreg, hv]

private theorem writeRegW_full_eq {regs₁ regs₂ : X86Reg → BitVec 64} {w : OpWidth} {r : X86Reg}
    {v₁ v₂ : BitVec 64} (hw : w.overwritesFullReg = true) (hv : v₁ = v₂) :
    writeRegW regs₁ w r v₁ r = writeRegW regs₂ w r v₂ r := by
  rw [writeRegW_same_full hw, writeRegW_same_full hw, hv]

private theorem readMemLE_eq {m₁ m₂ : BitVec 64 → BitVec 8} {ea : BitVec 64} {w : OpWidth}
    (h : ∀ i, i < w.byteSize → m₁ (ea + BitVec.ofNat 64 i) = m₂ (ea + BitVec.ofNat 64 i)) :
    readMemLE m₁ ea w = readMemLE m₂ ea w := by
  cases w with
  | w8 =>
    have h0 := h 0 (by decide)
    simp only [readMemLE, h0]
  | w16 =>
    have h0 := h 0 (by decide); have h1 := h 1 (by decide)
    simp only [readMemLE, h0, h1]
  | w32 =>
    have h0 := h 0 (by decide); have h1 := h 1 (by decide)
    have h2 := h 2 (by decide); have h3 := h 3 (by decide)
    simp only [readMemLE, h0, h1, h2, h3]
  | w64 =>
    have h0 := h 0 (by decide); have h1 := h 1 (by decide)
    have h2 := h 2 (by decide); have h3 := h 3 (by decide)
    have h4 := h 4 (by decide); have h5 := h 5 (by decide)
    have h6 := h 6 (by decide); have h7 := h 7 (by decide)
    simp only [readMemLE, h0, h1, h2, h3, h4, h5, h6, h7]

private theorem readBytes_eq_replicate {m : BitVec 64 → BitVec 8} {base : BitVec 64} {n : Nat}
    (h : ∀ i, i < n → m (base + BitVec.ofNat 64 i) = 0#8) :
    readBytes m base n = List.replicate n 0#8 := by
  induction n generalizing base with
  | zero => rfl
  | succ k ih =>
    simp only [readBytes, List.replicate_succ]
    have h0 : m base = 0#8 := by
      have := h 0 (Nat.zero_lt_succ k)
      simpa using this
    rw [h0]
    congr 1
    apply ih
    intro i hi
    have hstep : (base + 1#64) + BitVec.ofNat 64 i = base + BitVec.ofNat 64 (i + 1) := by
      have : (1#64 : BitVec 64) + BitVec.ofNat 64 i = BitVec.ofNat 64 (i + 1) := by
        simp [BitVec.ofNat_add, BitVec.add_comm]
      rw [BitVec.add_assoc, this]
    rw [hstep]
    exact h (i + 1) (Nat.succ_lt_succ hi)

private theorem writeMemLE_other {m : BitVec 64 → BitVec 8} {ea a : BitVec 64}
    {w : OpWidth} {v : BitVec 64}
    (h : ∀ i, i < w.byteSize → a ≠ ea + BitVec.ofNat 64 i) :
    writeMemLE m ea w v a = m a := by
  cases w with
  | w8 =>
    have h0 : a ≠ ea := by simpa using h 0 (by decide)
    simp [writeMemLE, writeByte, h0]
  | w16 =>
    have h0 : a ≠ ea := by simpa using h 0 (by decide)
    have h1 := h 1 (by decide)
    simp [writeMemLE, writeByte, h0, h1]
  | w32 =>
    have h0 : a ≠ ea := by simpa using h 0 (by decide)
    have h1 := h 1 (by decide); have h2 := h 2 (by decide); have h3 := h 3 (by decide)
    simp [writeMemLE, writeByte, h0, h1, h2, h3]
  | w64 =>
    have h0 : a ≠ ea := by simpa using h 0 (by decide)
    have h1 := h 1 (by decide); have h2 := h 2 (by decide); have h3 := h 3 (by decide)
    have h4 := h 4 (by decide); have h5 := h 5 (by decide); have h6 := h 6 (by decide)
    have h7 := h 7 (by decide)
    simp [writeMemLE, writeByte, h0, h1, h2, h3, h4, h5, h6, h7]

private theorem writeMemLE_eq_of_mem_eq {m₁ m₂ : BitVec 64 → BitVec 8} {ea a : BitVec 64}
    {w : OpWidth} {v : BitVec 64} (hm : m₁ a = m₂ a) :
    writeMemLE m₁ ea w v a = writeMemLE m₂ ea w v a := by
  cases w <;> simp [writeMemLE, writeByte] <;> split <;> simp_all

private theorem writeMemLE_eq_in_range {m₁ m₂ : BitVec 64 → BitVec 8} {ea a : BitVec 64}
    {w : OpWidth} {v : BitVec 64}
    (h : ∃ i, i < w.byteSize ∧ a = ea + BitVec.ofNat 64 i) :
    writeMemLE m₁ ea w v a = writeMemLE m₂ ea w v a := by
  rcases h with ⟨i, hi, rfl⟩
  cases w with
  | w8 =>
    have hi0 : i = 0 := by simp [OpWidth.byteSize] at hi; omega
    subst hi0; simp [writeMemLE, writeByte]
  | w16 =>
    have : i = 0 ∨ i = 1 := by simp [OpWidth.byteSize] at hi; omega
    rcases this with rfl | rfl <;> (simp [writeMemLE, writeByte]; try (split <;> rfl))
  | w32 =>
    have : i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 := by simp [OpWidth.byteSize] at hi; omega
    rcases this with rfl | rfl | rfl | rfl <;>
      (simp [writeMemLE, writeByte]; repeat (split <;> try rfl))
  | w64 =>
    have : i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 ∨ i = 4 ∨ i = 5 ∨ i = 6 ∨ i = 7 := by
      simp [OpWidth.byteSize] at hi; omega
    rcases this with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      (simp [writeMemLE, writeByte]; repeat (split <;> try rfl))

private theorem trunc_byte_zero {v : BitVec 64} {w : OpWidth}
    (hz : v &&& widthMask w = 0#64) {i : Nat} (hi : i < w.byteSize) :
    (v >>> (i * 8)).truncate 8 = 0#8 := by
  apply BitVec.eq_of_getLsbD_eq
  intro j hj
  simp only [BitVec.truncate, BitVec.getLsbD_setWidth, BitVec.getLsbD_ushiftRight,
             BitVec.getLsbD_zero, hj, decide_true, Bool.true_and]
  have hbit := congrArg (fun x => x.getLsbD (i * 8 + j)) hz
  simp only [BitVec.getLsbD_and, BitVec.getLsbD_zero] at hbit
  have hmask : (widthMask w).getLsbD (i * 8 + j) = true := by
    have hlt8 : j < 8 := hj
    cases w with
    | w8 =>
      have hi0 : i = 0 := by simp [OpWidth.byteSize] at hi; omega
      subst hi0
      have : ∀ k : Fin 8, (widthMask .w8).getLsbD k.val = true := by decide
      simpa using this ⟨j, hlt8⟩
    | w16 =>
      have h16 : i * 8 + j < 16 := by simp [OpWidth.byteSize] at hi; omega
      have : ∀ k : Fin 16, (widthMask .w16).getLsbD k.val = true := by decide
      exact this ⟨i * 8 + j, h16⟩
    | w32 =>
      have h32 : i * 8 + j < 32 := by simp [OpWidth.byteSize] at hi; omega
      have : ∀ k : Fin 32, (widthMask .w32).getLsbD k.val = true := by decide
      exact this ⟨i * 8 + j, h32⟩
    | w64 =>
      have h64 : i * 8 + j < 64 := by simp [OpWidth.byteSize] at hi; omega
      have : ∀ k : Fin 64, (widthMask .w64).getLsbD k.val = true := by decide
      exact this ⟨i * 8 + j, h64⟩
  rw [hmask, Bool.and_true] at hbit
  exact hbit

private theorem writeMemLE_zero_preserves {m : BitVec 64 → BitVec 8} {ea a : BitVec 64}
    {w : OpWidth} {v : BitVec 64} (hz : v &&& widthMask w = 0#64) (hm : m a = 0#8) :
    writeMemLE m ea w v a = 0#8 := by
  have hb : ∀ i, i < w.byteSize → (v >>> (i * 8)).truncate 8 = 0#8 := fun i hi =>
    trunc_byte_zero hz hi
  have b0 : v.truncate 8 = 0#8 := by
    have h := hb 0 (by cases w <;> decide)
    simpa using h
  cases w with
  | w8 =>
    simp [writeMemLE, writeByte, b0, hm]
  | w16 =>
    have b1 := hb 1 (by decide)
    simp [writeMemLE, writeByte, b0, b1, hm]
  | w32 =>
    have b1 := hb 1 (by decide); have b2 := hb 2 (by decide); have b3 := hb 3 (by decide)
    simp [writeMemLE, writeByte, b0, b1, b2, b3, hm]
  | w64 =>
    have b1 := hb 1 (by decide); have b2 := hb 2 (by decide); have b3 := hb 3 (by decide)
    have b4 := hb 4 (by decide); have b5 := hb 5 (by decide); have b6 := hb 6 (by decide)
    have b7 := hb 7 (by decide)
    simp [writeMemLE, writeByte, b0, b1, b2, b3, b4, b5, b6, b7, hm]

private theorem writeMemLE_zero_at {m : BitVec 64 → BitVec 8} {ea : BitVec 64}
    {w : OpWidth} {v : BitVec 64} (hz : v &&& widthMask w = 0#64)
    {i : Nat} (hi : i < w.byteSize) :
    writeMemLE m ea w v (ea + BitVec.ofNat 64 i) = 0#8 := by
  have hb : ∀ k, k < w.byteSize → (v >>> (k * 8)).truncate 8 = 0#8 := fun k hk =>
    trunc_byte_zero hz hk
  have b0 : v.truncate 8 = 0#8 := by
    have h := hb 0 (by cases w <;> decide)
    simpa using h
  cases w with
  | w8 =>
    have hi0 : i = 0 := by simp [OpWidth.byteSize] at hi; omega
    subst hi0
    simp [writeMemLE, writeByte, b0]
  | w16 =>
    have b1 := hb 1 (by decide)
    have : i = 0 ∨ i = 1 := by simp [OpWidth.byteSize] at hi; omega
    rcases this with rfl | rfl <;>
      (simp [writeMemLE, writeByte, b0, b1]; try (split <;> rfl))
  | w32 =>
    have b1 := hb 1 (by decide); have b2 := hb 2 (by decide); have b3 := hb 3 (by decide)
    have : i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 := by simp [OpWidth.byteSize] at hi; omega
    rcases this with rfl | rfl | rfl | rfl <;>
      (simp [writeMemLE, writeByte, b0, b1, b2, b3]; repeat (split <;> try rfl))
  | w64 =>
    have b1 := hb 1 (by decide); have b2 := hb 2 (by decide); have b3 := hb 3 (by decide)
    have b4 := hb 4 (by decide); have b5 := hb 5 (by decide); have b6 := hb 6 (by decide)
    have b7 := hb 7 (by decide)
    have : i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 ∨ i = 4 ∨ i = 5 ∨ i = 6 ∨ i = 7 := by
      simp [OpWidth.byteSize] at hi; omega
    rcases this with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      (simp [writeMemLE, writeByte, b0, b1, b2, b3, b4, b5, b6, b7]; repeat (split <;> try rfl))

private theorem evalAlu_self_xor (w : OpWidth) (a : BitVec 64) (fl : RFlags) :
    evalAlu .xor_ w a a fl = (0#64, { cf := false, zf := true, sf := false, of_ := false }) := by
  cases w <;> simp [evalAlu, widthSignBit, widthMask]

private theorem evalAlu_self_sub (w : OpWidth) (a : BitVec 64) (fl : RFlags) :
    evalAlu .sub w a a fl = (0#64, { cf := false, zf := true, sf := false, of_ := false }) := by
  cases w <;> simp [evalAlu, widthSignBit, widthMask]

private theorem evalAlu_and_zero (w : OpWidth) (a : BitVec 64) (imm : BitVec 64)
    (hz : imm &&& widthMask w = 0#64) (fl : RFlags) :
    evalAlu .and_ w a imm fl = (0#64, { cf := false, zf := true, sf := false, of_ := false }) := by
  unfold evalAlu
  simp only [hz, BitVec.and_zero, BitVec.zero_and]
  cases w <;> simp [widthSignBit]

private theorem evalAlu_eq_of_eq {op : AluOp} {w : OpWidth} {a₁ a₂ b₁ b₂ : BitVec 64}
    {fl₁ fl₂ : RFlags} (ha : a₁ = a₂) (hb : b₁ = b₂)
    (hfl : op.readsCarry = true → fl₁ = fl₂) :
    evalAlu op w a₁ b₁ fl₁ = evalAlu op w a₂ b₂ fl₂ := by
  subst ha; subst hb
  cases op with
  | adc | sbb =>
    have hf := hfl rfl
    subst hf; rfl
  | add | sub | and_ | or_ | xor_ =>
    simp [evalAlu]

private theorem readMemLE_writeMemLE_same_w64 (m : BitVec 64 → BitVec 8) (ea v : BitVec 64) :
    readMemLE (writeMemLE m ea .w64 v) ea .w64 = v := by
  have hneq (a b : Nat) (ha : a < 8) (hb : b < 8) (hab : a ≠ b) :
      ea + BitVec.ofNat 64 a ≠ ea + BitVec.ofNat 64 b := by
    intro hEq
    have h0 : BitVec.ofNat 64 a = BitVec.ofNat 64 b := by
      have hsub := congrArg (fun x => x - ea) hEq
      simp only [BitVec.add_comm ea, BitVec.add_sub_cancel] at hsub
      exact hsub
    have h1 := congrArg BitVec.toNat h0
    simp only [BitVec.toNat_ofNat] at h1
    omega
  have hneq0 (b : Nat) (hb : 0 < b) (hblt : b < 8) : ea ≠ ea + BitVec.ofNat 64 b := by
    have h := hneq 0 b (by decide) hblt (by omega)
    simpa only [BitVec.ofNat_eq_ofNat, BitVec.add_zero] using h
  have hne01 : ea ≠ ea + 1#64 := hneq0 1 (by decide) (by decide)
  have hne02 : ea ≠ ea + 2#64 := hneq0 2 (by decide) (by decide)
  have hne03 : ea ≠ ea + 3#64 := hneq0 3 (by decide) (by decide)
  have hne04 : ea ≠ ea + 4#64 := hneq0 4 (by decide) (by decide)
  have hne05 : ea ≠ ea + 5#64 := hneq0 5 (by decide) (by decide)
  have hne06 : ea ≠ ea + 6#64 := hneq0 6 (by decide) (by decide)
  have hne07 : ea ≠ ea + 7#64 := hneq0 7 (by decide) (by decide)
  have hwb_same (m' : BitVec 64 → BitVec 8) (a : BitVec 64) (val : BitVec 8) :
      writeByte m' a val a = val := by simp [writeByte]
  have hwb_ne (m' : BitVec 64 → BitVec 8) {a b : BitVec 64} (val : BitVec 8) (h : a ≠ b) :
      writeByte m' b val a = m' a := by simp [writeByte, h]
  have hb0 : writeMemLE m ea .w64 v ea = v.truncate 8 := by
    unfold writeMemLE; dsimp only
    rw [hwb_ne _ _ hne07, hwb_ne _ _ hne06, hwb_ne _ _ hne05, hwb_ne _ _ hne04,
        hwb_ne _ _ hne03, hwb_ne _ _ hne02, hwb_ne _ _ hne01, hwb_same]; simp
  have hb1 : writeMemLE m ea .w64 v (ea + 1#64) = (v >>> 8).truncate 8 := by
    unfold writeMemLE; dsimp only
    rw [hwb_ne _ _ (hneq 1 7 (by decide) (by decide) (by decide)),
        hwb_ne _ _ (hneq 1 6 (by decide) (by decide) (by decide)),
        hwb_ne _ _ (hneq 1 5 (by decide) (by decide) (by decide)),
        hwb_ne _ _ (hneq 1 4 (by decide) (by decide) (by decide)),
        hwb_ne _ _ (hneq 1 3 (by decide) (by decide) (by decide)),
        hwb_ne _ _ (hneq 1 2 (by decide) (by decide) (by decide)), hwb_same]
  have hb2 : writeMemLE m ea .w64 v (ea + 2#64) = (v >>> 16).truncate 8 := by
    unfold writeMemLE; dsimp only
    rw [hwb_ne _ _ (hneq 2 7 (by decide) (by decide) (by decide)),
        hwb_ne _ _ (hneq 2 6 (by decide) (by decide) (by decide)),
        hwb_ne _ _ (hneq 2 5 (by decide) (by decide) (by decide)),
        hwb_ne _ _ (hneq 2 4 (by decide) (by decide) (by decide)),
        hwb_ne _ _ (hneq 2 3 (by decide) (by decide) (by decide)), hwb_same]
  have hb3 : writeMemLE m ea .w64 v (ea + 3#64) = (v >>> 24).truncate 8 := by
    unfold writeMemLE; dsimp only
    rw [hwb_ne _ _ (hneq 3 7 (by decide) (by decide) (by decide)),
        hwb_ne _ _ (hneq 3 6 (by decide) (by decide) (by decide)),
        hwb_ne _ _ (hneq 3 5 (by decide) (by decide) (by decide)),
        hwb_ne _ _ (hneq 3 4 (by decide) (by decide) (by decide)), hwb_same]
  have hb4 : writeMemLE m ea .w64 v (ea + 4#64) = (v >>> 32).truncate 8 := by
    unfold writeMemLE; dsimp only
    rw [hwb_ne _ _ (hneq 4 7 (by decide) (by decide) (by decide)),
        hwb_ne _ _ (hneq 4 6 (by decide) (by decide) (by decide)),
        hwb_ne _ _ (hneq 4 5 (by decide) (by decide) (by decide)), hwb_same]
  have hb5 : writeMemLE m ea .w64 v (ea + 5#64) = (v >>> 40).truncate 8 := by
    unfold writeMemLE; dsimp only
    rw [hwb_ne _ _ (hneq 5 7 (by decide) (by decide) (by decide)),
        hwb_ne _ _ (hneq 5 6 (by decide) (by decide) (by decide)), hwb_same]
  have hb6 : writeMemLE m ea .w64 v (ea + 6#64) = (v >>> 48).truncate 8 := by
    unfold writeMemLE; dsimp only
    rw [hwb_ne _ _ (hneq 6 7 (by decide) (by decide) (by decide)), hwb_same]
  have hb7 : writeMemLE m ea .w64 v (ea + 7#64) = (v >>> 56).truncate 8 := by
    unfold writeMemLE; dsimp only; exact hwb_same _ _ _
  unfold readMemLE; dsimp only
  rw [show ea + BitVec.ofNat 64 0 = ea from BitVec.add_zero ea]
  change (writeMemLE m ea .w64 v ea).zeroExtend 64 |||
         ((writeMemLE m ea .w64 v (ea + 1#64)).zeroExtend 64 <<< 8) |||
         ((writeMemLE m ea .w64 v (ea + 2#64)).zeroExtend 64 <<< 16) |||
         ((writeMemLE m ea .w64 v (ea + 3#64)).zeroExtend 64 <<< 24) |||
         ((writeMemLE m ea .w64 v (ea + 4#64)).zeroExtend 64 <<< 32) |||
         ((writeMemLE m ea .w64 v (ea + 5#64)).zeroExtend 64 <<< 40) |||
         ((writeMemLE m ea .w64 v (ea + 6#64)).zeroExtend 64 <<< 48) |||
         ((writeMemLE m ea .w64 v (ea + 7#64)).zeroExtend 64 <<< 56) = v
  rw [hb0, hb1, hb2, hb3, hb4, hb5, hb6, hb7]
  apply BitVec.eq_of_getLsbD_eq
  intro k hk
  simp only [BitVec.getLsbD_or, BitVec.getLsbD_shiftLeft, BitVec.zeroExtend,
             BitVec.truncate, BitVec.getLsbD_setWidth, BitVec.getLsbD_ushiftRight, hk,
             show ∀ s, decide (k - s < 64) = true from fun s => decide_eq_true (by omega),
             decide_true, Bool.true_and]
  have hzero (s : Nat) (hs : ¬(k < s) → ¬(k - s < 8)) :
      (!decide (k < s) && (decide (k - s < 8) && v.getLsbD (s + (k - s)))) = false := by
    by_cases h : k < s
    · simp [h]
    · simp [h, hs h]
  by_cases c0 : k < 8
  · simp [c0, hzero 16 (by omega), hzero 24 (by omega),
          hzero 32 (by omega), hzero 40 (by omega), hzero 48 (by omega), hzero 56 (by omega)]
  by_cases c1 : k < 16
  · simp [c0, hzero 16 (by omega), hzero 24 (by omega),
          hzero 32 (by omega), hzero 40 (by omega), hzero 48 (by omega), hzero 56 (by omega),
          show k - 8 < 8 by omega, show 8 + (k - 8) = k by omega]
  by_cases c2 : k < 24
  · simp [c0, c1, hzero 24 (by omega), hzero 32 (by omega), hzero 40 (by omega),
          hzero 48 (by omega), hzero 56 (by omega),
          show ¬(k - 8 < 8) by omega, show k - 16 < 8 by omega, show 16 + (k - 16) = k by omega]
  by_cases c3 : k < 32
  · simp [c0, c1, c2, hzero 32 (by omega), hzero 40 (by omega), hzero 48 (by omega), hzero 56 (by omega),
          show ¬(k - 8 < 8) by omega, show ¬(k - 16 < 8) by omega,
          show k - 24 < 8 by omega, show 24 + (k - 24) = k by omega]
  by_cases c4 : k < 40
  · simp [c0, c1, c2, c3, hzero 40 (by omega), hzero 48 (by omega), hzero 56 (by omega),
          show ¬(k - 8 < 8) by omega, show ¬(k - 16 < 8) by omega, show ¬(k - 24 < 8) by omega,
          show k - 32 < 8 by omega, show 32 + (k - 32) = k by omega]
  by_cases c5 : k < 48
  · simp [c0, c1, c2, c3, c4, hzero 48 (by omega), hzero 56 (by omega),
          show ¬(k - 8 < 8) by omega, show ¬(k - 16 < 8) by omega, show ¬(k - 24 < 8) by omega,
          show ¬(k - 32 < 8) by omega, show k - 40 < 8 by omega, show 40 + (k - 40) = k by omega]
  by_cases c6 : k < 56
  · simp [c0, c1, c2, c3, c4, c5, hzero 56 (by omega),
          show ¬(k - 8 < 8) by omega, show ¬(k - 16 < 8) by omega, show ¬(k - 24 < 8) by omega,
          show ¬(k - 32 < 8) by omega, show ¬(k - 40 < 8) by omega,
          show k - 48 < 8 by omega, show 48 + (k - 48) = k by omega]
  · simp [c0, c1, c2, c3, c4, c5, c6,
          show ¬(k - 8 < 8) by omega, show ¬(k - 16 < 8) by omega, show ¬(k - 24 < 8) by omega,
          show ¬(k - 32 < 8) by omega, show ¬(k - 40 < 8) by omega, show ¬(k - 48 < 8) by omega,
          show k - 56 < 8 by omega, show 56 + (k - 56) = k by omega]

private theorem readMemLE_writeMemLE_other_w64 {m : BitVec 64 → BitVec 8} {base ea v : BitVec 64}
    {w : OpWidth}
    (h : ∀ i, i < 8 → ∀ j, j < w.byteSize → base + BitVec.ofNat 64 i ≠ ea + BitVec.ofNat 64 j) :
    readMemLE (writeMemLE m ea w v) base .w64 = readMemLE m base .w64 := by
  apply readMemLE_eq
  intro i hi
  exact writeMemLE_other (fun j hj => h i hi j hj)

private theorem ptrCompat_le {L : MemoryLayout} {p1 p2 : PtrOrigin} {v1 v2 : BitVec 64}
    (hp : PtrOrigin.le p1 p2 = true) (hc : ptrCompat L p1 v1 v2) :
    ptrCompat L p2 v1 v2 := by
  cases p1 <;> cases p2 <;> simp [PtrOrigin.le, ptrCompat] at hp hc ⊢
  · subst hp; exact hc
  · rcases hp with ⟨rfl, hopt⟩
    rename_i id1 o1 o2
    cases o1 <;> cases o2 <;> simp_all
  · exact hc

private theorem lookupStackPtr_compat {L : MemoryLayout} {abs : AbsState} {s₁ s₂ : ConcState}
    (hc : RelCompat L abs s₁ s₂) (off : Int) :
    ptrCompat L (lookupStackPtr abs.stackPtrs off)
      (readMemLE s₁.mem (L.sp0 + BitVec.ofInt 64 off) .w64)
      (readMemLE s₂.mem (L.sp0 + BitVec.ofInt 64 off) .w64) := by
  unfold lookupStackPtr
  cases hf : abs.stackPtrs.find? (fun p => p.1 == off) with
  | none => trivial
  | some pair =>
    have hmem : pair ∈ abs.stackPtrs := List.mem_of_find?_eq_some hf
    have hkey : pair.1 = off := eq_of_beq (List.find?_some (p := fun p : Int × PtrOrigin => p.1 == off) hf)
    cases pair with
    | mk o p =>
      simp only at hkey
      subst hkey
      exact (hc.stackPtrsOk o p hmem).2

/-! ## Section 4: Initial Compatibility & Lattice Monotonicity -/

private theorem findRegIdx_spec (regs : List X86Reg) (r : X86Reg) :
    ∀ k id, findRegIdx r k regs = some id → ∃ j, id = k + j ∧ regs[j]? = some r := by
  induction regs with
  | nil => intro k id h; simp [findRegIdx] at h
  | cons x xs ih =>
    intro k id h
    simp only [findRegIdx] at h
    split at h
    · rename_i hxr
      injection h with hid
      have hr : x = r := eq_of_beq hxr
      exact ⟨0, by omega, by simp [hr]⟩
    · rcases ih (k + 1) id h with ⟨j, hid, hget⟩
      exact ⟨j + 1, by omega, by simpa using hget⟩

theorem init_relCompat (cfg : SailAuditConfig) (L : MemoryLayout) (s₁ s₂ : ConcState)
    (hInit : InitialLowEquiv cfg L s₁ s₂) :
    RelCompat L (initAbsState cfg) s₁ s₂ where
  pcEq := by rw [hInit.pc1, hInit.pc2]
  haltedEq := by rw [hInit.halted1, hInit.halted2]
  regEq := by
    intro r hpub
    simp only [initAbsState] at hpub
    by_cases hrsp : r == .rsp
    · have : r = .rsp := eq_of_beq hrsp; subst this; rw [hInit.sp1, hInit.sp2]
    · simp only [hrsp, Bool.false_eq_true, ↓reduceIte] at hpub
      cases hidx : findRegIdx r 0 cfg.secretObjRegs with
      | some id =>
        rcases findRegIdx_spec cfg.secretObjRegs r 0 id hidx with ⟨j, hid, hget⟩
        simp only [Nat.zero_add] at hid
        have ⟨h1, h2⟩ := hInit.objRegs j r hget
        rw [h1, h2]
      | none =>
        simp only [hidx, Option.isSome_none, Bool.false_eq_true, ↓reduceIte] at hpub
        have hnotSec : ¬ (r ∈ cfg.secretRegs) := by
          intro hmem
          have hc : cfg.secretRegs.contains r = true := List.contains_iff_mem.mpr hmem
          rw [hc] at hpub; simp at hpub
        exact hInit.pubRegEq r hnotSec
  regPtrOk := by
    intro r
    simp only [initAbsState]
    by_cases hrsp : r == .rsp
    · have : r = .rsp := eq_of_beq hrsp; subst this
      simp [ptrCompat, hInit.sp1, hInit.sp2]
    · simp only [hrsp, Bool.false_eq_true, ↓reduceIte]
      cases hidx : findRegIdx r 0 cfg.secretObjRegs with
      | none => simp [ptrCompat]
      | some id =>
        rcases findRegIdx_spec cfg.secretObjRegs r 0 id hidx with ⟨j, hid, hget⟩
        simp only [Nat.zero_add] at hid
        have ⟨h1, h2⟩ := hInit.objRegs j r hget
        rw [hid]
        simp [ptrCompat, h1, h2]
  regZeroOk := by intro r h; simp [initAbsState] at h
  flagsEq := by intro _; exact hInit.flagsEq
  cfEq := by intro _; exact congrArg RFlags.cf hInit.flagsEq
  memLowEq := by intro a _ hNotHeap; exact hInit.memEq a hNotHeap
  heapWipedOk := by intro id off h; simp [initAbsState] at h
  stackWipedOk := by intro off h; simp [initAbsState] at h
  stackPtrsOk := by intro off p h; simp [initAbsState] at h
  objPtrSlotsOk := fun id off hmem b hb => hInit.objPtrSlotsEq id off hmem b hb
  stackWipeOk := by intro sw h; simp [initAbsState] at h

private theorem stackWipeCompat_le {L : MemoryLayout} {s₁ s₂ : ConcState}
    {sw1 sw2 : Option StackWipeState}
    (hle : StackWipeState.le sw1 sw2 = true)
    (h1 : ∀ sw, sw1 = some sw → stackWipeCompat L sw s₁ s₂) :
    ∀ sw, sw2 = some sw → stackWipeCompat L sw s₁ s₂ := by
  intro sw hsw2
  subst hsw2
  cases sw1 with
  | none => simp [StackWipeState.le] at hle
  | some a =>
    simp only [StackWipeState.le, Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq] at hle
    rcases hle with ⟨⟨⟨hReg, hStart⟩, hStep⟩, hCmp⟩
    have ha := h1 a rfl
    rcases ha with ⟨k, hR1, hR2, hIn, hMem, hZf⟩
    refine ⟨k, ?_, ?_, ?_, ?_, ?_⟩
    · rw [← hReg, ← hStart]; exact hR1
    · rw [← hReg, ← hStart]; exact hR2
    · rw [← hStart]; exact hIn
    · rw [← hStart, ← hStep]; exact hMem
    · intro endOff hEo
      rcases hCmp with hNone | hEq
      · simp [hEo] at hNone
      · rw [← hReg]
        exact hZf endOff (hEq ▸ hEo)

/-- Lattice monotonicity of relational concretization: if `a₁ ⊑ a₂`, then `γ(a₁) ⊆ γ(a₂)`. -/
theorem relCompat_mono {L : MemoryLayout} {a₁ a₂ : AbsState} {s₁ s₂ : ConcState}
    (hle : AbsState.le a₁ a₂ = true) (hc : RelCompat L a₁ s₁ s₂) :
    RelCompat L a₂ s₁ s₂ := by
  simp only [AbsState.le, Bool.and_eq_true, List.all_eq_true, Bool.or_eq_true, Bool.not_eq_true'] at hle
  rcases hle with ⟨⟨⟨⟨⟨⟨⟨⟨⟨hRegs, hFlags⟩, hCf⟩, hStack⟩, hWiped⟩, hStackWiped⟩, hStackPtrs⟩, hObjPtrs⟩, hWipe⟩, _hFreeChk⟩
  refine {
    pcEq := hc.pcEq
    haltedEq := hc.haltedEq
    regEq := fun r hpub => by
      have hr := hRegs r (reg_mem_all r)
      exact hc.regEq r (taint_le_pub hr.1.1 hpub)
    regPtrOk := fun r =>
      ptrCompat_le (hRegs r (reg_mem_all r)).1.2 (hc.regPtrOk r)
    regZeroOk := fun r hz => by
      have hr := (hRegs r (reg_mem_all r)).2
      rcases hr with hfalse | hz1
      · simp [hz] at hfalse
      · exact hc.regZeroOk r hz1
    flagsEq := fun hpub => hc.flagsEq (taint_le_pub hFlags hpub)
    cfEq := fun hpub => hc.cfEq (taint_le_pub hCf hpub)
    memLowEq := fun a hNotSec2 hNotHeap => by
      apply hc.memLowEq a _ hNotHeap
      rintro ⟨o, ho1, ha⟩
      have ho2 : o ∈ a₂.secStackBytes := List.contains_iff_mem.mp (hStack o ho1)
      exact hNotSec2 ⟨o, ho2, ha⟩
    heapWipedOk := fun id off hmem2 => by
      have hmem1 : (id, off) ∈ a₁.wipedHeapBytes := List.contains_iff_mem.mp (hWiped (id, off) hmem2)
      exact hc.heapWipedOk id off hmem1
    stackWipedOk := fun off hmem2 => by
      have hmem1 : off ∈ a₁.wipedStackBytes := List.contains_iff_mem.mp (hStackWiped off hmem2)
      exact hc.stackWipedOk off hmem1
    stackPtrsOk := fun off p2 hmem2 => by
      have hAny := hStackPtrs (off, p2) hmem2
      rcases List.any_eq_true.mp hAny with ⟨⟨o1, p1⟩, hmem1, hcond⟩
      simp only [Bool.and_eq_true, beq_iff_eq] at hcond
      rcases hcond with ⟨hoEq, hpLe⟩
      subst hoEq
      have ⟨hIn, hCompat⟩ := hc.stackPtrsOk o1 p1 hmem1
      exact ⟨hIn, ptrCompat_le hpLe hCompat⟩
    objPtrSlotsOk := fun id off hmem2 => by
      have hmem1 : (id, off) ∈ a₁.objPtrSlots := List.contains_iff_mem.mp (hObjPtrs (id, off) hmem2)
      exact hc.objPtrSlotsOk id off hmem1
    stackWipeOk := stackWipeCompat_le hWipe hc.stackWipeOk
  }

/-! ## Section 5: Memory Address, Load, Store, and Register Transfer Lemmas -/

private theorem evalMemAddr_eq {L : MemoryLayout} {abs : AbsState} {s₁ s₂ : ConcState}
    {npc : BitVec 64} {ma : MemAddr}
    (hc : RelCompat L abs s₁ s₂) (hpub : memAddrRegsPublic abs ma = true) :
    evalMemAddr s₁.regs npc ma = evalMemAddr s₂.regs npc ma := by
  simp only [memAddrRegsPublic, Bool.and_eq_true] at hpub
  rcases hpub with ⟨hb, hi⟩
  unfold evalMemAddr
  have hBase : (if ma.ripRel then npc else match ma.base with | some r => s₁.regs r | none => 0#64) =
               (if ma.ripRel then npc else match ma.base with | some r => s₂.regs r | none => 0#64) := by
    cases hrip : ma.ripRel
    · simp only [Bool.false_eq_true, ↓reduceIte]
      cases hmb : ma.base with
      | none => rfl
      | some r =>
        simp only [hmb, beq_iff_eq] at hb
        exact hc.regEq r hb
    · rfl
  have hIdx : (match ma.index with | some r => s₁.regs r * BitVec.ofNat 64 ma.scale | none => 0#64) =
              (match ma.index with | some r => s₂.regs r * BitVec.ofNat 64 ma.scale | none => 0#64) := by
    cases hmi : ma.index with
    | none => rfl
    | some r =>
      simp only [hmi, beq_iff_eq] at hi
      simp only [hc.regEq r hi]
  dsimp only
  congr 1
  congr 1

private theorem evalMemAddr_resolve {L : MemoryLayout} {abs : AbsState} {s₁ s₂ : ConcState}
    {npc : BitVec 64} {ma : MemAddr}
    (hc : RelCompat L abs s₁ s₂) :
    ptrCompat L (resolveMemAddr abs ma) (evalMemAddr s₁.regs npc ma) (evalMemAddr s₂.regs npc ma) := by
  unfold resolveMemAddr
  cases hpub : memAddrRegsPublic abs ma with
  | false => simp [ptrCompat]
  | true =>
    simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    have hea := evalMemAddr_eq (npc := npc) hc hpub
    cases hrip : ma.ripRel with
    | true => simp [ptrCompat, hea]
    | false =>
      simp only [Bool.false_eq_true, ↓reduceIte]
      cases hidx : ma.index with
      | some idx =>
        cases hbase : ma.base with
        | none => simp [ptrCompat]
        | some b =>
          cases hbp : abs.regPtr b <;> simp [hbp, ptrCompat, hea]
      | none =>
        cases hbase : ma.base with
        | none => simp [ptrCompat]
        | some b =>
          have hbpOk := hc.regPtrOk b
          cases hbp : abs.regPtr b with
          | spOff off =>
            simp only [hbp, ptrCompat] at hbpOk ⊢
            simp only [evalMemAddr, hrip, Bool.false_eq_true, ↓reduceIte, hbase, hidx,
                       BitVec.add_zero, hbpOk.1, hbpOk.2, ofInt_add, BitVec.add_assoc, and_self]
          | heapObj id o =>
            cases o with
            | none => simp [hbp, ptrCompat, hea]
            | some off =>
              simp only [hbp, ptrCompat] at hbpOk ⊢
              simp only [evalMemAddr, hrip, Bool.false_eq_true, ↓reduceIte, hbase, hidx,
                         BitVec.add_zero, hbpOk.1, hbpOk.2, ofInt_add, BitVec.add_assoc, and_self]
          | globalPtr => simp [hbp, ptrCompat, hea]
          | unknown => simp [hbp, ptrCompat]

private theorem loadMemLE_eq_of_pub {L : MemoryLayout} {abs : AbsState} {s₁ s₂ : ConcState}
    {npc : BitVec 64} {ma : MemAddr} {w : OpWidth}
    (hc : RelCompat L abs s₁ s₂)
    (hWin : abs.secStackBytes.all stackOffInWindow = true)
    (hpub : memAddrRegsPublic abs ma = true)
    (hRegSafe :
      match resolveMemAddr abs ma with
      | .spOff off => ∀ i, i < w.byteSize → L.inStackOff (off + Int.ofNat i)
      | .heapObj id _ =>
        ∀ i, i < w.byteSize →
          L.isHeapAddr id (evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i) ∧
          L.isHeapAddr id (evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 i)
      | .globalPtr =>
        ∀ i, i < w.byteSize →
          L.isGlobal (evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i) ∧
          L.isGlobal (evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 i)
      | .unknown => True)
    (hlt : loadMemTaint abs ma w = .pub) :
    readMemLE s₁.mem (evalMemAddr s₂.regs npc ma) w =
    readMemLE s₂.mem (evalMemAddr s₂.regs npc ma) w := by
  have hea := evalMemAddr_eq (npc := npc) hc hpub
  rw [← hea]
  have hres := evalMemAddr_resolve (npc := npc) (ma := ma) hc
  unfold loadMemTaint at hlt
  cases hr : resolveMemAddr abs ma with
  | unknown => simp [hr] at hlt
  | heapObj id ho =>
    cases ho with
    | none => simp [hr] at hlt
    | some off =>
      simp only [hr] at hlt hres
      simp only [ptrCompat] at hres
      cases hcond : (w == .w64 && abs.objPtrSlots.contains (id, off)) with
      | false => rw [hcond] at hlt; simp at hlt
      | true =>
        simp only [Bool.and_eq_true, beq_iff_eq] at hcond
        rcases hcond with ⟨hw64, hcon⟩
        subst hw64
        have hmem := List.contains_iff_mem.mp hcon
        apply readMemLE_eq
        intro i hi
        have hSlot := hc.objPtrSlotsOk id off hmem i hi
        have hAddr : evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i =
                     L.heapBase id + BitVec.ofInt 64 (off + Int.ofNat i) := by
          rw [hres.1, ofInt_add, ofInt_ofNat, BitVec.add_assoc]
        rw [hAddr]
        exact hSlot.2
  | spOff off =>
    simp only [hr] at hlt hRegSafe hres
    simp only [ptrCompat] at hres
    simp only [stackBytesTaint] at hlt
    have hNoneSec : (byteRange off w.byteSize).any (fun o => abs.secStackBytes.contains o) = false := by
      cases h : (byteRange off w.byteSize).any (fun o => abs.secStackBytes.contains o) with
      | false => rfl
      | true => rw [h] at hlt; simp at hlt
    apply readMemLE_eq
    intro i hi
    have hInSt := hRegSafe i hi
    have hAddr : evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i =
                 L.sp0 + BitVec.ofInt 64 (off + Int.ofNat i) := by
      rw [hres.1, ofInt_add, ofInt_ofNat, BitVec.add_assoc]
    apply hc.memLowEq
    · rintro ⟨o, hoMem, hoEq⟩
      rw [hAddr] at hoEq
      have hoWin : stackOffInWindow o = true := List.all_eq_true.mp hWin o hoMem
      have hoInSt := stackOffInWindow_to_inStackOff L hoWin
      have hoEqOff : off + Int.ofNat i = o :=
        L.stackInj (off + Int.ofNat i) o hInSt.1 hInSt.2 hoInSt.1 hoInSt.2 hoEq
      have hMemRng : o ∈ byteRange off w.byteSize :=
        mem_byteRange.mpr ⟨i, hi, hoEqOff.symm⟩
      have hAnyTrue : (byteRange off w.byteSize).any (fun x => abs.secStackBytes.contains x) = true :=
        List.any_eq_true.mpr ⟨o, hMemRng, List.contains_iff_mem.mpr hoMem⟩
      rw [hAnyTrue] at hNoneSec
      contradiction
    · rintro ⟨id, ho, h0, hltH, hEqH⟩
      rw [hAddr] at hEqH
      exact L.stackHeapDisjoint id (off + Int.ofNat i) ho hInSt.1 hInSt.2 h0 hltH hEqH
  | globalPtr =>
    simp only [hr] at hRegSafe
    apply readMemLE_eq
    intro i hi
    have hGl := (hRegSafe i hi).1
    apply hc.memLowEq
    · rintro ⟨o, hoMem, hoEq⟩
      have hoWin : stackOffInWindow o = true := List.all_eq_true.mp hWin o hoMem
      have hoInSt := stackOffInWindow_to_inStackOff L hoWin
      exact L.globalDisjointStack _ o hGl hoInSt.1 hoInSt.2 hoEq
    · rintro ⟨id, ho, h0, hltH, hEqH⟩
      exact L.globalDisjointHeap _ id ho hGl h0 hltH hEqH

private theorem stackWipeCompat_killReg {L : MemoryLayout} {abs : AbsState} {s₁ s₂ : ConcState}
    (hc : RelCompat L abs s₁ s₂) {npc : BitVec 64} {r : X86Reg} {w : OpWidth} {v₁ v₂ : BitVec 64}
    {fl₁ fl₂ : RFlags} (hFlSame : fl₁.zf = s₁.flags.zf ∧ fl₂.zf = s₂.flags.zf) :
    ∀ sw, killWipeOnReg abs.stackWipe r = some sw →
      stackWipeCompat L sw
        { pc := npc, regs := writeRegW s₁.regs w r v₁, flags := fl₁, mem := s₁.mem, halted := false }
        { pc := npc, regs := writeRegW s₂.regs w r v₂, flags := fl₂, mem := s₂.mem, halted := false } := by
  intro sw hsw
  cases hcur : abs.stackWipe with
  | none => simp [killWipeOnReg, hcur] at hsw
  | some s =>
    simp only [killWipeOnReg, hcur] at hsw
    split at hsw
    · contradiction
    · rename_i hne
      injection hsw with hEq; subst hEq
      have hneR : s.ptrReg ≠ r := fun h => hne (beq_iff_eq.mpr h)
      rcases hc.stackWipeOk s hcur with ⟨k, hR1, hR2, hIn, hMem, hZf⟩
      refine ⟨k, ?_, ?_, hIn, hMem, ?_⟩
      · dsimp only; rw [writeRegW_other hneR]; exact hR1
      · dsimp only; rw [writeRegW_other hneR]; exact hR2
      · intro endOff hEo
        dsimp only
        rw [writeRegW_other hneR, writeRegW_other hneR, hFlSame.1, hFlSame.2]
        exact hZf endOff hEo

private theorem stackWipeCompat_killReg_clearCmp {L : MemoryLayout} {abs : AbsState} {s₁ s₂ : ConcState}
    (hc : RelCompat L abs s₁ s₂) {npc : BitVec 64} {r : X86Reg} {w : OpWidth} {v₁ v₂ : BitVec 64}
    {fl₁ fl₂ : RFlags} :
    ∀ sw, clearWipeCmp (killWipeOnReg abs.stackWipe r) = some sw →
      stackWipeCompat L sw
        { pc := npc, regs := writeRegW s₁.regs w r v₁, flags := fl₁, mem := s₁.mem, halted := false }
        { pc := npc, regs := writeRegW s₂.regs w r v₂, flags := fl₂, mem := s₂.mem, halted := false } := by
  intro sw hsw
  cases hcur : abs.stackWipe with
  | none => simp [killWipeOnReg, clearWipeCmp, hcur] at hsw
  | some s =>
    simp only [killWipeOnReg, clearWipeCmp, hcur] at hsw
    split at hsw
    · simp at hsw
    · rename_i hne
      simp only [Option.map_some, Option.some.injEq] at hsw
      subst hsw
      have hneR : s.ptrReg ≠ r := fun h => hne (beq_iff_eq.mpr h)
      rcases hc.stackWipeOk s hcur with ⟨k, hR1, hR2, hIn, hMem, _⟩
      refine ⟨k, ?_, ?_, hIn, hMem, fun _ h => by simp [StackWipeState.clearCmp] at h⟩
      · simp only [StackWipeState.clearCmp]; rw [writeRegW_other hneR]; exact hR1
      · simp only [StackWipeState.clearCmp]; rw [writeRegW_other hneR]; exact hR2

private theorem relCompat_updateRegs_full {L : MemoryLayout} {abs : AbsState} {s₁ s₂ : ConcState}
    (hc : RelCompat L abs s₁ s₂)
    {npc : BitVec 64} {r : X86Reg} {w : OpWidth} {v₁ v₂ : BitVec 64}
    {valT : Taint} {p : PtrOrigin} {z : Bool} {fl₁ fl₂ : RFlags} {flT cfT : Taint}
    {sw' : Option StackWipeState}
    (hVal : valT = .pub → v₁ = v₂)
    (hPtr : w = .w64 → writeRegTaint abs w r valT = .pub → ptrCompat L p v₁ v₂)
    (hZero : w.overwritesFullReg = true → writeRegTaint abs w r valT = .pub → z = true →
      v₁ &&& widthMask w = 0#64 ∧ v₂ &&& widthMask w = 0#64)
    (hFl : flT = .pub → fl₁ = fl₂)
    (hCf : cfT = .pub → fl₁.cf = fl₂.cf)
    (hSw : ∀ sw, sw' = some sw → stackWipeCompat L sw
      { pc := npc, regs := writeRegW s₁.regs w r v₁, flags := fl₁, mem := s₁.mem, halted := false }
      { pc := npc, regs := writeRegW s₂.regs w r v₂, flags := fl₂, mem := s₂.mem, halted := false }) :
    RelCompat L { setRegW abs w r valT p z with flagsTaint := flT, cfTaint := cfT, stackWipe := sw' }
      { pc := npc, regs := writeRegW s₁.regs w r v₁, flags := fl₁, mem := s₁.mem, halted := false }
      { pc := npc, regs := writeRegW s₂.regs w r v₂, flags := fl₂, mem := s₂.mem, halted := false } := by
  refine {
    pcEq := rfl
    haltedEq := rfl
    regEq := fun r' hpub => by
      simp only [setRegW, setReg] at hpub ⊢
      by_cases hrr : r' = r
      · subst hrr
        simp only [beq_self_eq_true, ↓reduceIte] at hpub
        unfold writeRegTaint at hpub
        cases hw : w.overwritesFullReg with
        | true =>
          simp only [hw, ↓reduceIte] at hpub
          exact writeRegW_full_eq hw (hVal hpub)
        | false =>
          simp only [hw, Bool.false_eq_true, ↓reduceIte, taint_join_eq_pub] at hpub
          exact writeRegW_eq_of_eq (hc.regEq r' hpub.1) (hVal hpub.2)
      · have hne : (r' == r) = false := beq_false_of_ne hrr
        simp only [hne, Bool.false_eq_true, ↓reduceIte] at hpub
        rw [writeRegW_other hrr, writeRegW_other hrr]
        exact hc.regEq r' hpub
    regPtrOk := fun r' => by
      simp only [setRegW, setReg]
      by_cases hrr : r' = r
      · subst hrr
        simp only [beq_self_eq_true, ↓reduceIte]
        by_cases h64 : w == .w64
        · have hw : w = .w64 := eq_of_beq h64
          subst hw
          by_cases ht : writeRegTaint abs .w64 r' valT == .pub
          · have htp : writeRegTaint abs .w64 r' valT = .pub := eq_of_beq ht
            simp only [beq_self_eq_true, ht, Bool.and_self, ↓reduceIte, writeRegW_same_64]
            exact hPtr rfl htp
          · simp [ht, ptrCompat]
        · simp [h64, ptrCompat]
      · have hne : (r' == r) = false := beq_false_of_ne hrr
        simp only [hne, Bool.false_eq_true, ↓reduceIte]
        rw [writeRegW_other hrr, writeRegW_other hrr]
        exact hc.regPtrOk r'
    regZeroOk := fun r' hz => by
      simp only [setRegW, setReg] at hz ⊢
      by_cases hrr : r' = r
      · subst hrr
        simp only [beq_self_eq_true, ↓reduceIte] at hz
        split at hz
        · split at hz
          · rename_i hwf
            simp only [Bool.and_eq_true, beq_iff_eq] at hwf
            rw [writeRegW_same_full hwf.1, writeRegW_same_full hwf.1]
            exact hZero hwf.1 hwf.2 hz
          · simp at hz
        · simp at hz
      · have hne : (r' == r) = false := beq_false_of_ne hrr
        simp only [hne, Bool.false_eq_true, ↓reduceIte] at hz
        rw [writeRegW_other hrr, writeRegW_other hrr]
        exact hc.regZeroOk r' hz
    flagsEq := hFl
    cfEq := hCf
    memLowEq := hc.memLowEq
    heapWipedOk := hc.heapWipedOk
    stackWipedOk := hc.stackWipedOk
    stackPtrsOk := hc.stackPtrsOk
    objPtrSlotsOk := hc.objPtrSlotsOk
    stackWipeOk := hSw
  }

private theorem relCompat_updateRegs_keepFlags {L : MemoryLayout} {abs : AbsState} {s₁ s₂ : ConcState}
    (hc : RelCompat L abs s₁ s₂)
    {npc : BitVec 64} {r : X86Reg} {w : OpWidth} {v₁ v₂ : BitVec 64}
    {valT : Taint} {p : PtrOrigin} {z : Bool}
    (hVal : valT = .pub → v₁ = v₂)
    (hPtr : w = .w64 → writeRegTaint abs w r valT = .pub → ptrCompat L p v₁ v₂)
    (hZero : w.overwritesFullReg = true → writeRegTaint abs w r valT = .pub → z = true →
      v₁ &&& widthMask w = 0#64 ∧ v₂ &&& widthMask w = 0#64) :
    RelCompat L (setRegW abs w r valT p z)
      { pc := npc, regs := writeRegW s₁.regs w r v₁, flags := s₁.flags, mem := s₁.mem, halted := false }
      { pc := npc, regs := writeRegW s₂.regs w r v₂, flags := s₂.flags, mem := s₂.mem, halted := false } :=
  relCompat_updateRegs_full hc hVal hPtr hZero hc.flagsEq hc.cfEq
    (stackWipeCompat_killReg hc ⟨rfl, rfl⟩)

private theorem relCompat_updateRegs {L : MemoryLayout} {abs : AbsState} {s₁ s₂ : ConcState}
    (hc : RelCompat L abs s₁ s₂)
    {npc : BitVec 64} {r : X86Reg} {w : OpWidth} {v₁ v₂ : BitVec 64}
    {valT : Taint} {p : PtrOrigin} {z : Bool} {fl₁ fl₂ : RFlags} {flT : Taint}
    (hVal : valT = .pub → v₁ = v₂)
    (hPtr : w = .w64 → writeRegTaint abs w r valT = .pub → ptrCompat L p v₁ v₂)
    (hZero : w.overwritesFullReg = true → writeRegTaint abs w r valT = .pub → z = true →
      v₁ &&& widthMask w = 0#64 ∧ v₂ &&& widthMask w = 0#64)
    (hFl : flT = .pub → fl₁ = fl₂) :
    RelCompat L { setRegW abs w r valT p z with
      flagsTaint := flT, cfTaint := flT, stackWipe := clearWipeCmp (setRegW abs w r valT p z).stackWipe }
      { pc := npc, regs := writeRegW s₁.regs w r v₁, flags := fl₁, mem := s₁.mem, halted := false }
      { pc := npc, regs := writeRegW s₂.regs w r v₂, flags := fl₂, mem := s₂.mem, halted := false } :=
  relCompat_updateRegs_full hc hVal hPtr hZero hFl (fun hp => congrArg RFlags.cf (hFl hp))
    (stackWipeCompat_killReg_clearCmp hc)

private theorem relCompat_storeMem_ptr_full {L : MemoryLayout} {abs : AbsState} {s₁ s₂ : ConcState}
    (hc : RelCompat L abs s₁ s₂)
    {npc : BitVec 64} {ma : MemAddr} {w : OpWidth} {v₁ v₂ : BitVec 64}
    {valT : Taint} {isZero : Bool} {fl₁ fl₂ : RFlags} {flT cfT : Taint}
    (hpubAddr : memAddrRegsPublic abs ma = true)
    (hTrack : valT = .pub ∨ (∃ off, resolveMemAddr abs ma = .spOff off) ∨
              (∃ id o, resolveMemAddr abs ma = .heapObj id o))
    (hRegSafe :
      match resolveMemAddr abs ma with
      | .spOff off => ∀ i, i < w.byteSize → L.inStackOff (off + Int.ofNat i)
      | .heapObj id _ =>
        ∀ i, i < w.byteSize →
          L.isHeapAddr id (evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i) ∧
          L.isHeapAddr id (evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 i)
      | .globalPtr =>
        ∀ i, i < w.byteSize →
          L.isGlobal (evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i) ∧
          L.isGlobal (evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 i)
      | .unknown => True)
    (hVal : valT = .pub → v₁ = v₂)
    (hZero : isZero = true → v₁ &&& widthMask w = 0#64 ∧ v₂ &&& widthMask w = 0#64)
    (hFl : flT = .pub → fl₁ = fl₂)
    (hCf : cfT = .pub → fl₁.cf = fl₂.cf)
    (valPtr : PtrOrigin)
    (hValPtr : valT = .pub → w = .w64 → ptrCompat L valPtr v₁ v₂) :
    RelCompat L { storeMemAbs abs ma w valT isZero valPtr with flagsTaint := flT, cfTaint := cfT }
      { pc := npc, regs := s₁.regs, flags := fl₁, mem := writeMemLE s₁.mem (evalMemAddr s₂.regs npc ma) w v₁, halted := false }
      { pc := npc, regs := s₂.regs, flags := fl₂, mem := writeMemLE s₂.mem (evalMemAddr s₂.regs npc ma) w v₂, halted := false } := by
  have hea := evalMemAddr_eq (npc := npc) hc hpubAddr
  have hres := evalMemAddr_resolve (npc := npc) (ma := ma) hc
  have hMem : ∀ a,
      ¬ addrInSecStack L.sp0 (storeMemAbs abs ma w valT isZero valPtr) a →
      ¬ L.isAnyHeapAddr a →
      writeMemLE s₁.mem (evalMemAddr s₁.regs npc ma) w v₁ a =
      writeMemLE s₂.mem (evalMemAddr s₂.regs npc ma) w v₂ a := by
    intro a hNotSec hNotHeap
    unfold storeMemAbs at hNotSec
    cases hr : resolveMemAddr abs ma with
    | spOff off =>
      simp only [hr] at hNotSec hres hRegSafe
      simp only [ptrCompat] at hres
      cases valT with
      | pub =>
        have hv := hVal rfl; subst hv
        rw [← hea]
        by_cases hIn : ∃ i, i < w.byteSize ∧ a = evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i
        · exact writeMemLE_eq_in_range hIn
        · apply writeMemLE_eq_of_mem_eq
          apply hc.memLowEq a _ hNotHeap
          rintro ⟨o, hoMem, rfl⟩
          apply hNotSec
          refine ⟨o, ?_, rfl⟩
          simp only [updateStackBytes, List.mem_filter, Bool.not_eq_true']
          refine ⟨hoMem, ?_⟩
          cases hcon : (byteRange off w.byteSize).contains o with
          | false => rfl
          | true =>
            have hmemRng : o ∈ byteRange off w.byteSize := List.contains_iff_mem.mp hcon
            rcases mem_byteRange.mp hmemRng with ⟨i, hi, rfl⟩
            exfalso; apply hIn
            refine ⟨i, hi, ?_⟩
            rw [hres.1, ofInt_add, ofInt_ofNat, BitVec.add_assoc]
      | sec =>
        have hNotTouched : ∀ i, i < w.byteSize → a ≠ evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i := by
          intro i hi hEq
          apply hNotSec
          refine ⟨off + Int.ofNat i, ?_, ?_⟩
          · simp only [updateStackBytes, mem_dedupList, List.mem_append]
            right; exact mem_byteRange.mpr ⟨i, hi, rfl⟩
          · rw [hEq, hres.1, ofInt_add, ofInt_ofNat, BitVec.add_assoc]
        have hNotTouched2 : ∀ i, i < w.byteSize → a ≠ evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 i := by
          rw [← hea]; exact hNotTouched
        rw [writeMemLE_other hNotTouched, writeMemLE_other hNotTouched2]
        apply hc.memLowEq a _ hNotHeap
        rintro ⟨o, hoMem, rfl⟩
        apply hNotSec
        refine ⟨o, ?_, rfl⟩
        simp only [updateStackBytes, mem_dedupList, List.mem_append]
        left; exact hoMem
    | heapObj id o =>
      simp only [hr] at hNotSec hRegSafe
      have hNotTouched1 : ∀ i, i < w.byteSize → a ≠ evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i := by
        intro i hi hEq
        apply hNotHeap
        rw [hEq]
        exact ⟨id, (hRegSafe i hi).1⟩
      have hNotTouched2 : ∀ i, i < w.byteSize → a ≠ evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 i := by
        intro i hi hEq
        apply hNotHeap
        rw [hEq]
        exact ⟨id, (hRegSafe i hi).2⟩
      rw [writeMemLE_other hNotTouched1, writeMemLE_other hNotTouched2]
      exact hc.memLowEq a hNotSec hNotHeap
    | globalPtr =>
      simp only [hr] at hTrack hNotSec
      have hvp : valT = .pub := by
        rcases hTrack with h | ⟨_, h⟩ | ⟨_, _, h⟩ <;> simp_all
      have hv := hVal hvp; subst hv
      rw [← hea]
      apply writeMemLE_eq_of_mem_eq
      exact hc.memLowEq a (by cases isZero <;> exact hNotSec) hNotHeap
    | unknown =>
      simp only [hr] at hTrack hNotSec
      have hvp : valT = .pub := by
        rcases hTrack with h | ⟨_, h⟩ | ⟨_, _, h⟩ <;> simp_all
      have hv := hVal hvp; subst hv
      rw [← hea]
      apply writeMemLE_eq_of_mem_eq
      exact hc.memLowEq a (by cases isZero <;> exact hNotSec) hNotHeap
  have hWiped : ∀ id off, (id, off) ∈ (storeMemAbs abs ma w valT isZero valPtr).wipedHeapBytes →
      L.isHeapAddr id (L.heapBase id + BitVec.ofInt 64 off) ∧
      writeMemLE s₁.mem (evalMemAddr s₁.regs npc ma) w v₁ (L.heapBase id + BitVec.ofInt 64 off) = 0#8 ∧
      writeMemLE s₂.mem (evalMemAddr s₂.regs npc ma) w v₂ (L.heapBase id + BitVec.ofInt 64 off) = 0#8 := by
    intro id off hmem
    unfold storeMemAbs at hmem
    cases hr : resolveMemAddr abs ma with
    | spOff soff =>
      simp only [hr] at hmem hres hRegSafe
      simp only [ptrCompat] at hres
      have ⟨hHeap, hm1, hm2⟩ := hc.heapWipedOk id off hmem
      rcases hHeap with ⟨o2, h0, hlt, hEq2⟩
      refine ⟨⟨o2, h0, hlt, hEq2⟩, ?_, ?_⟩
      · rw [writeMemLE_other]
        · exact hm1
        · intro i hi
          have hIn := hRegSafe i hi
          have hStep : evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i =
                       L.sp0 + BitVec.ofInt 64 (soff + Int.ofNat i) := by
            rw [hres.1, ofInt_add, ofInt_ofNat, BitVec.add_assoc]
          rw [hStep, hEq2]
          exact (L.stackHeapDisjoint id (soff + Int.ofNat i) o2 hIn.1 hIn.2 h0 hlt).symm
      · rw [writeMemLE_other]
        · exact hm2
        · intro i hi
          have hIn := hRegSafe i hi
          have hStep : evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 i =
                       L.sp0 + BitVec.ofInt 64 (soff + Int.ofNat i) := by
            rw [hres.2, ofInt_add, ofInt_ofNat, BitVec.add_assoc]
          rw [hStep, hEq2]
          exact (L.stackHeapDisjoint id (soff + Int.ofNat i) o2 hIn.1 hIn.2 h0 hlt).symm
    | heapObj hid ho =>
      simp only [hr] at hmem hres hRegSafe
      cases ho with
      | none =>
        simp only [updateWipedHeap, List.mem_filter, bne_iff_ne] at hmem
        rcases hmem with ⟨hOld, hne⟩
        have ⟨hHeap, hm1, hm2⟩ := hc.heapWipedOk id off hOld
        rcases hHeap with ⟨o2, h0, hlt, hEq2⟩
        refine ⟨⟨o2, h0, hlt, hEq2⟩, ?_, ?_⟩
        · rw [writeMemLE_other]
          · exact hm1
          · intro i hi
            rcases (hRegSafe i hi).1 with ⟨o', ho0, holt, hEq⟩
            rw [hEq, hEq2]
            exact L.heapHeapDisjoint id hid o2 o' hne h0 hlt ho0 holt
        · rw [writeMemLE_other]
          · exact hm2
          · intro i hi
            rcases (hRegSafe i hi).2 with ⟨o', ho0, holt, hEq⟩
            rw [hEq, hEq2]
            exact L.heapHeapDisjoint id hid o2 o' hne h0 hlt ho0 holt
      | some hoff =>
        cases hisZ : isZero with
        | false =>
          simp only [hisZ, updateWipedHeap, List.mem_filter, bne_iff_ne] at hmem
          rcases hmem with ⟨hOld, hne⟩
          have ⟨hHeap, hm1, hm2⟩ := hc.heapWipedOk id off hOld
          rcases hHeap with ⟨o2, h0, hlt, hEq2⟩
          refine ⟨⟨o2, h0, hlt, hEq2⟩, ?_, ?_⟩
          · rw [writeMemLE_other]
            · exact hm1
            · intro i hi
              rcases (hRegSafe i hi).1 with ⟨o', ho0, holt, hEq⟩
              rw [hEq, hEq2]
              exact L.heapHeapDisjoint id hid o2 o' hne h0 hlt ho0 holt
          · rw [writeMemLE_other]
            · exact hm2
            · intro i hi
              rcases (hRegSafe i hi).2 with ⟨o', ho0, holt, hEq⟩
              rw [hEq, hEq2]
              exact L.heapHeapDisjoint id hid o2 o' hne h0 hlt ho0 holt
        | true =>
          simp only [hisZ, updateWipedHeap, mem_dedupList, List.mem_append, List.mem_map] at hmem
          have ⟨hz1, hz2⟩ := hZero hisZ
          rcases hmem with hOld | ⟨o', hoRng, hPair⟩
          · have ⟨hHeap, hm1, hm2⟩ := hc.heapWipedOk id off hOld
            exact ⟨hHeap, writeMemLE_zero_preserves hz1 hm1, writeMemLE_zero_preserves hz2 hm2⟩
          · injection hPair with hidEq hoffEq
            subst hidEq; subst hoffEq
            rcases mem_byteRange.mp hoRng with ⟨i, hi, rfl⟩
            simp only [ptrCompat] at hres
            have hAddr1 : L.heapBase hid + BitVec.ofInt 64 (hoff + Int.ofNat i) =
                          evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i := by
              rw [hres.1, ofInt_add, ofInt_ofNat, BitVec.add_assoc]
            have hAddr2 : L.heapBase hid + BitVec.ofInt 64 (hoff + Int.ofNat i) =
                          evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 i := by
              rw [hres.2, ofInt_add, ofInt_ofNat, BitVec.add_assoc]
            refine ⟨by rw [hAddr1]; exact (hRegSafe i hi).1, ?_, ?_⟩
            · rw [hAddr1]; exact writeMemLE_zero_at hz1 hi
            · rw [hAddr2]; exact writeMemLE_zero_at hz2 hi
    | globalPtr =>
      simp only [hr] at hmem
      cases hisZ : isZero with
      | false => simp [hisZ] at hmem
      | true =>
        simp only [hisZ, ↓reduceIte] at hmem
        have ⟨hz1, hz2⟩ := hZero hisZ
        have ⟨hHeap, hm1, hm2⟩ := hc.heapWipedOk id off hmem
        exact ⟨hHeap, writeMemLE_zero_preserves hz1 hm1, writeMemLE_zero_preserves hz2 hm2⟩
    | unknown =>
      simp only [hr] at hmem
      cases hisZ : isZero with
      | false => simp [hisZ] at hmem
      | true =>
        simp only [hisZ, ↓reduceIte] at hmem
        have ⟨hz1, hz2⟩ := hZero hisZ
        have ⟨hHeap, hm1, hm2⟩ := hc.heapWipedOk id off hmem
        exact ⟨hHeap, writeMemLE_zero_preserves hz1 hm1, writeMemLE_zero_preserves hz2 hm2⟩
  have hStackWiped : ∀ off, off ∈ (storeMemAbs abs ma w valT isZero valPtr).wipedStackBytes →
      L.inStackOff off ∧
      writeMemLE s₁.mem (evalMemAddr s₁.regs npc ma) w v₁ (L.sp0 + BitVec.ofInt 64 off) = 0#8 ∧
      writeMemLE s₂.mem (evalMemAddr s₂.regs npc ma) w v₂ (L.sp0 + BitVec.ofInt 64 off) = 0#8 := by
    intro off hmem
    unfold storeMemAbs at hmem
    cases hr : resolveMemAddr abs ma with
    | spOff soff =>
      simp only [hr] at hmem hres hRegSafe
      simp only [ptrCompat] at hres
      cases hPZ : (valT == .pub && isZero) with
      | false =>
        simp only [updateWipedStack, hPZ, Bool.false_eq_true, ↓reduceIte, List.mem_filter, Bool.not_eq_true'] at hmem
        rcases hmem with ⟨hOld, hNotCon⟩
        have ⟨hInOff, hm1, hm2⟩ := hc.stackWipedOk off hOld
        have hNT1 : ∀ i, i < w.byteSize → L.sp0 + BitVec.ofInt 64 off ≠ evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i := by
          intro i hi hEq
          have hInI := hRegSafe i hi
          have hStep : evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i =
                       L.sp0 + BitVec.ofInt 64 (soff + Int.ofNat i) := by
            rw [hres.1, ofInt_add, ofInt_ofNat, BitVec.add_assoc]
          rw [hStep] at hEq
          have hOffEq := L.stackInj off (soff + Int.ofNat i) hInOff.1 hInOff.2 hInI.1 hInI.2 hEq
          have hInRng : off ∈ byteRange soff w.byteSize := mem_byteRange.mpr ⟨i, hi, hOffEq⟩
          rw [List.contains_iff_mem.mpr hInRng] at hNotCon
          contradiction
        have hNT2 : ∀ i, i < w.byteSize → L.sp0 + BitVec.ofInt 64 off ≠ evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 i := by
          intro i hi
          rw [← hea]
          exact hNT1 i hi
        exact ⟨hInOff, by rw [writeMemLE_other hNT1]; exact hm1, by rw [writeMemLE_other hNT2]; exact hm2⟩
      | true =>
        simp only [Bool.and_eq_true] at hPZ
        have ⟨hz1, hz2⟩ := hZero hPZ.2
        simp only [updateWipedStack, hPZ.1, hPZ.2, Bool.and_self, ↓reduceIte, mem_dedupList, List.mem_append] at hmem
        rcases hmem with hOld | hInRng
        · have ⟨hInOff, hm1, hm2⟩ := hc.stackWipedOk off hOld
          exact ⟨hInOff, writeMemLE_zero_preserves hz1 hm1, writeMemLE_zero_preserves hz2 hm2⟩
        · rcases mem_byteRange.mp hInRng with ⟨i, hi, rfl⟩
          have hAddr1 : L.sp0 + BitVec.ofInt 64 (soff + Int.ofNat i) =
                        evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i := by
            rw [hres.1, ofInt_add, ofInt_ofNat, BitVec.add_assoc]
          have hAddr2 : L.sp0 + BitVec.ofInt 64 (soff + Int.ofNat i) =
                        evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 i := by
            rw [hres.2, ofInt_add, ofInt_ofNat, BitVec.add_assoc]
          refine ⟨hRegSafe i hi, ?_, ?_⟩
          · rw [hAddr1]; exact writeMemLE_zero_at hz1 hi
          · rw [hAddr2]; exact writeMemLE_zero_at hz2 hi
    | heapObj hid ho =>
      simp only [hr] at hmem hRegSafe
      have ⟨hInOff, hm1, hm2⟩ := hc.stackWipedOk off hmem
      have hNT1 : ∀ i, i < w.byteSize → L.sp0 + BitVec.ofInt 64 off ≠ evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i := by
        intro i hi
        rcases (hRegSafe i hi).1 with ⟨o', ho0, holt, hEq⟩
        rw [hEq]
        exact L.stackHeapDisjoint hid off o' hInOff.1 hInOff.2 ho0 holt
      have hNT2 : ∀ i, i < w.byteSize → L.sp0 + BitVec.ofInt 64 off ≠ evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 i := by
        intro i hi
        rcases (hRegSafe i hi).2 with ⟨o', ho0, holt, hEq⟩
        rw [hEq]
        exact L.stackHeapDisjoint hid off o' hInOff.1 hInOff.2 ho0 holt
      exact ⟨hInOff, by rw [writeMemLE_other hNT1]; exact hm1, by rw [writeMemLE_other hNT2]; exact hm2⟩
    | globalPtr =>
      simp only [hr] at hmem
      cases hisZ : isZero with
      | false => simp [hisZ] at hmem
      | true =>
        simp only [hisZ, ↓reduceIte] at hmem
        have ⟨hz1, hz2⟩ := hZero hisZ
        have ⟨hInOff, hm1, hm2⟩ := hc.stackWipedOk off hmem
        exact ⟨hInOff, writeMemLE_zero_preserves hz1 hm1, writeMemLE_zero_preserves hz2 hm2⟩
    | unknown =>
      simp only [hr] at hmem
      cases hisZ : isZero with
      | false => simp [hisZ] at hmem
      | true =>
        simp only [hisZ, ↓reduceIte] at hmem
        have ⟨hz1, hz2⟩ := hZero hisZ
        have ⟨hInOff, hm1, hm2⟩ := hc.stackWipedOk off hmem
        exact ⟨hInOff, writeMemLE_zero_preserves hz1 hm1, writeMemLE_zero_preserves hz2 hm2⟩
  have hStackPtrs : ∀ off p, (off, p) ∈ (storeMemAbs abs ma w valT isZero valPtr).stackPtrs →
      (∀ i, i < 8 → L.inStackOff (off + Int.ofNat i)) ∧
      ptrCompat L p (readMemLE (writeMemLE s₁.mem (evalMemAddr s₁.regs npc ma) w v₁) (L.sp0 + BitVec.ofInt 64 off) .w64)
                    (readMemLE (writeMemLE s₂.mem (evalMemAddr s₂.regs npc ma) w v₂) (L.sp0 + BitVec.ofInt 64 off) .w64) := by
    intro off p hmem
    unfold storeMemAbs at hmem
    cases hr : resolveMemAddr abs ma with
    | spOff soff =>
      simp only [hr] at hmem hres hRegSafe
      simp only [ptrCompat] at hres
      unfold updateStackPtrs at hmem
      have hdisj : ∀ (old : Int × PtrOrigin),
          old ∈ abs.stackPtrs.filter (fun (o, _) => o + 8 ≤ soff || soff + Int.ofNat w.byteSize ≤ o) →
          (∀ i, i < 8 → L.inStackOff (old.1 + Int.ofNat i)) ∧
          ptrCompat L old.2
            (readMemLE (writeMemLE s₁.mem (evalMemAddr s₁.regs npc ma) w v₁) (L.sp0 + BitVec.ofInt 64 old.1) .w64)
            (readMemLE (writeMemLE s₂.mem (evalMemAddr s₂.regs npc ma) w v₂) (L.sp0 + BitVec.ofInt 64 old.1) .w64) := by
        rintro ⟨oo, op⟩ hfm
        simp only [List.mem_filter, Bool.or_eq_true, decide_eq_true_eq] at hfm
        rcases hfm with ⟨hOld, hSep⟩
        have ⟨hIn, hCompat⟩ := hc.stackPtrsOk oo op hOld
        have hNT : ∀ i, i < 8 → ∀ j, j < w.byteSize →
            (L.sp0 + BitVec.ofInt 64 oo) + BitVec.ofNat 64 i ≠
            evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 j := by
          intro i hi j hj hEq
          have hInI := hIn i hi
          have hInJ := hRegSafe j hj
          have hL : (L.sp0 + BitVec.ofInt 64 oo) + BitVec.ofNat 64 i =
                    L.sp0 + BitVec.ofInt 64 (oo + Int.ofNat i) := by
            rw [ofInt_add, ofInt_ofNat, BitVec.add_assoc]
          have hR : evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 j =
                    L.sp0 + BitVec.ofInt 64 (soff + Int.ofNat j) := by
            rw [hres.1, ofInt_add, ofInt_ofNat, BitVec.add_assoc]
          rw [hL, hR] at hEq
          have hEqO := L.stackInj _ _ hInI.1 hInI.2 hInJ.1 hInJ.2 hEq
          simp only [Int.ofNat_eq_natCast] at hEqO hSep hi hj
          omega
        have hNT2 : ∀ i, i < 8 → ∀ j, j < w.byteSize →
            (L.sp0 + BitVec.ofInt 64 oo) + BitVec.ofNat 64 i ≠
            evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 j := by
          rw [← hea]; exact hNT
        refine ⟨hIn, ?_⟩
        rw [readMemLE_writeMemLE_other_w64 hNT, readMemLE_writeMemLE_other_w64 hNT2]
        exact hCompat
      split at hmem
      · rename_i hcond
        simp only [Bool.and_eq_true, beq_iff_eq] at hcond
        rcases hcond with ⟨⟨hw64, hvpub⟩, _⟩
        subst hw64
        rcases List.mem_cons.mp hmem with hhead | htail
        · injection hhead with hOffEq hPEq
          subst hOffEq; subst hPEq
          refine ⟨hRegSafe, ?_⟩
          rw [← hres.1, readMemLE_writeMemLE_same_w64, hea, readMemLE_writeMemLE_same_w64]
          exact hValPtr hvpub rfl
        · exact hdisj (off, p) htail
      · exact hdisj (off, p) hmem
    | heapObj hid ho =>
      simp only [hr] at hmem hRegSafe
      have ⟨hIn, hCompat⟩ := hc.stackPtrsOk off p hmem
      have hNT1 : ∀ i, i < 8 → ∀ j, j < w.byteSize →
          (L.sp0 + BitVec.ofInt 64 off) + BitVec.ofNat 64 i ≠
          evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 j := by
        intro i hi j hj
        have hInI := hIn i hi
        have hStep : (L.sp0 + BitVec.ofInt 64 off) + BitVec.ofNat 64 i =
                     L.sp0 + BitVec.ofInt 64 (off + Int.ofNat i) := by
          rw [ofInt_add, ofInt_ofNat, BitVec.add_assoc]
        rw [hStep]
        rcases (hRegSafe j hj).1 with ⟨o', ho0, holt, hEq⟩
        rw [hEq]
        exact L.stackHeapDisjoint hid (off + Int.ofNat i) o' hInI.1 hInI.2 ho0 holt
      have hNT2 : ∀ i, i < 8 → ∀ j, j < w.byteSize →
          (L.sp0 + BitVec.ofInt 64 off) + BitVec.ofNat 64 i ≠
          evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 j := by
        intro i hi j hj
        have hInI := hIn i hi
        have hStep : (L.sp0 + BitVec.ofInt 64 off) + BitVec.ofNat 64 i =
                     L.sp0 + BitVec.ofInt 64 (off + Int.ofNat i) := by
          rw [ofInt_add, ofInt_ofNat, BitVec.add_assoc]
        rw [hStep]
        rcases (hRegSafe j hj).2 with ⟨o', ho0, holt, hEq⟩
        rw [hEq]
        exact L.stackHeapDisjoint hid (off + Int.ofNat i) o' hInI.1 hInI.2 ho0 holt
      refine ⟨hIn, ?_⟩
      rw [readMemLE_writeMemLE_other_w64 hNT1, readMemLE_writeMemLE_other_w64 hNT2]
      exact hCompat
    | globalPtr =>
      simp only [hr] at hmem; cases isZero <;> simp at hmem
    | unknown =>
      simp only [hr] at hmem; cases isZero <;> simp at hmem
  have hObjPtrs : ∀ id off, (id, off) ∈ (storeMemAbs abs ma w valT isZero valPtr).objPtrSlots →
      ∀ i, i < 8 →
        L.isHeapAddr id (L.heapBase id + BitVec.ofInt 64 (off + Int.ofNat i)) ∧
        writeMemLE s₁.mem (evalMemAddr s₁.regs npc ma) w v₁ (L.heapBase id + BitVec.ofInt 64 (off + Int.ofNat i)) =
        writeMemLE s₂.mem (evalMemAddr s₂.regs npc ma) w v₂ (L.heapBase id + BitVec.ofInt 64 (off + Int.ofNat i)) := by
    intro id off hmem i hi
    unfold storeMemAbs at hmem
    cases hr : resolveMemAddr abs ma with
    | spOff soff =>
      simp only [hr] at hmem hres hRegSafe
      simp only [ptrCompat] at hres
      have ⟨hHeap, hmEq⟩ := hc.objPtrSlotsOk id off hmem i hi
      rcases hHeap with ⟨o2, h0, hlt, hEq2⟩
      refine ⟨⟨o2, h0, hlt, hEq2⟩, ?_⟩
      have hNT1 : ∀ j, j < w.byteSize → L.heapBase id + BitVec.ofInt 64 (off + Int.ofNat i) ≠ evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 j := by
        intro j hj
        have hIn := hRegSafe j hj
        have hStep : evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 j = L.sp0 + BitVec.ofInt 64 (soff + Int.ofNat j) := by
          rw [hres.1, ofInt_add, ofInt_ofNat, BitVec.add_assoc]
        rw [hStep, hEq2]
        exact (L.stackHeapDisjoint id (soff + Int.ofNat j) o2 hIn.1 hIn.2 h0 hlt).symm
      have hNT2 : ∀ j, j < w.byteSize → L.heapBase id + BitVec.ofInt 64 (off + Int.ofNat i) ≠ evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 j := by
        rw [← hea]; exact hNT1
      rw [writeMemLE_other hNT1, writeMemLE_other hNT2]
      exact hmEq
    | heapObj hid ho =>
      simp only [hr] at hmem hRegSafe
      cases hvt : valT with
      | pub =>
        simp only [hvt, beq_self_eq_true, ↓reduceIte] at hmem
        have ⟨hHeap, hmEq⟩ := hc.objPtrSlotsOk id off hmem i hi
        have hv := hVal hvt; subst hv
        refine ⟨hHeap, ?_⟩
        rw [← hea]
        exact writeMemLE_eq_of_mem_eq hmEq
      | sec =>
        simp only [hvt] at hmem
        have hmem' : (id, off) ∈ abs.objPtrSlots ∧ id ≠ hid := by
          simpa using hmem
        rcases hmem' with ⟨hOld, hNeId⟩
        have ⟨hHeap, hmEq⟩ := hc.objPtrSlotsOk id off hOld i hi
        rcases hHeap with ⟨o2, h0, hlt, hEq2⟩
        refine ⟨⟨o2, h0, hlt, hEq2⟩, ?_⟩
        have hNT1 : ∀ j, j < w.byteSize → L.heapBase id + BitVec.ofInt 64 (off + Int.ofNat i) ≠ evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 j := by
          intro j hj
          rcases (hRegSafe j hj).1 with ⟨o', ho0, holt, hEq'⟩
          rw [hEq2, hEq']
          exact L.heapHeapDisjoint id hid o2 o' hNeId h0 hlt ho0 holt
        have hNT2 : ∀ j, j < w.byteSize → L.heapBase id + BitVec.ofInt 64 (off + Int.ofNat i) ≠ evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 j := by
          intro j hj
          rcases (hRegSafe j hj).2 with ⟨o', ho0, holt, hEq'⟩
          rw [hEq2, hEq']
          exact L.heapHeapDisjoint id hid o2 o' hNeId h0 hlt ho0 holt
        rw [writeMemLE_other hNT1, writeMemLE_other hNT2]
        exact hmEq
    | globalPtr =>
      simp only [hr] at hmem; cases isZero <;> simp at hmem
    | unknown =>
      simp only [hr] at hmem; cases isZero <;> simp at hmem
  have hSwNone : (storeMemAbs abs ma w valT isZero valPtr).stackWipe = none := by
    unfold storeMemAbs
    cases resolveMemAddr abs ma <;> simp
    · cases isZero <;> simp
    · cases isZero <;> simp
  rw [hea] at hMem hWiped hStackWiped hStackPtrs hObjPtrs
  refine {
    pcEq := rfl
    haltedEq := rfl
    regEq := by
      intro r hpub
      have hpub' : abs.regTaint r = .pub := by
        unfold storeMemAbs at hpub
        cases hr : resolveMemAddr abs ma <;> simp [hr] at hpub
        · exact hpub
        · exact hpub
        · cases isZero <;> simp_all
        · cases isZero <;> simp_all
      exact hc.regEq r hpub'
    regPtrOk := by
      intro r
      have h : (storeMemAbs abs ma w valT isZero valPtr).regPtr r = abs.regPtr r := by
        unfold storeMemAbs
        cases resolveMemAddr abs ma <;> simp
        · cases isZero <;> simp
        · cases isZero <;> simp
      rw [h]; exact hc.regPtrOk r
    regZeroOk := by
      intro r hz
      have h : (storeMemAbs abs ma w valT isZero valPtr).regZero r = abs.regZero r := by
        unfold storeMemAbs
        cases resolveMemAddr abs ma <;> simp
        · cases isZero <;> simp
        · cases isZero <;> simp
      rw [h] at hz; exact hc.regZeroOk r hz
    flagsEq := hFl
    cfEq := hCf
    memLowEq := hMem
    heapWipedOk := hWiped
    stackWipedOk := hStackWiped
    stackPtrsOk := hStackPtrs
    objPtrSlotsOk := hObjPtrs
    stackWipeOk := fun _ h => by simp [hSwNone] at h
  }

private theorem relCompat_storeMem_ptr {L : MemoryLayout} {abs : AbsState} {s₁ s₂ : ConcState}
    (hc : RelCompat L abs s₁ s₂)
    {npc : BitVec 64} {ma : MemAddr} {w : OpWidth} {v₁ v₂ : BitVec 64}
    {valT : Taint} {isZero : Bool} {fl₁ fl₂ : RFlags} {flT : Taint}
    (hpubAddr : memAddrRegsPublic abs ma = true)
    (hTrack : valT = .pub ∨ (∃ off, resolveMemAddr abs ma = .spOff off) ∨
              (∃ id o, resolveMemAddr abs ma = .heapObj id o))
    (hRegSafe :
      match resolveMemAddr abs ma with
      | .spOff off => ∀ i, i < w.byteSize → L.inStackOff (off + Int.ofNat i)
      | .heapObj id _ =>
        ∀ i, i < w.byteSize →
          L.isHeapAddr id (evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i) ∧
          L.isHeapAddr id (evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 i)
      | .globalPtr =>
        ∀ i, i < w.byteSize →
          L.isGlobal (evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i) ∧
          L.isGlobal (evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 i)
      | .unknown => True)
    (hVal : valT = .pub → v₁ = v₂)
    (hZero : isZero = true → v₁ &&& widthMask w = 0#64 ∧ v₂ &&& widthMask w = 0#64)
    (hFl : flT = .pub → fl₁ = fl₂)
    (valPtr : PtrOrigin)
    (hValPtr : valT = .pub → w = .w64 → ptrCompat L valPtr v₁ v₂) :
    RelCompat L { storeMemAbs abs ma w valT isZero valPtr with flagsTaint := flT, cfTaint := flT }
      { pc := npc, regs := s₁.regs, flags := fl₁, mem := writeMemLE s₁.mem (evalMemAddr s₂.regs npc ma) w v₁, halted := false }
      { pc := npc, regs := s₂.regs, flags := fl₂, mem := writeMemLE s₂.mem (evalMemAddr s₂.regs npc ma) w v₂, halted := false } :=
  relCompat_storeMem_ptr_full hc hpubAddr hTrack hRegSafe hVal hZero hFl (fun hp => congrArg RFlags.cf (hFl hp)) valPtr hValPtr

private theorem relCompat_storeMem {L : MemoryLayout} {abs : AbsState} {s₁ s₂ : ConcState}
    (hc : RelCompat L abs s₁ s₂)
    {npc : BitVec 64} {ma : MemAddr} {w : OpWidth} {v₁ v₂ : BitVec 64}
    {valT : Taint} {isZero : Bool} {fl₁ fl₂ : RFlags} {flT : Taint}
    (hpubAddr : memAddrRegsPublic abs ma = true)
    (hTrack : valT = .pub ∨ (∃ off, resolveMemAddr abs ma = .spOff off) ∨
              (∃ id o, resolveMemAddr abs ma = .heapObj id o))
    (hRegSafe :
      match resolveMemAddr abs ma with
      | .spOff off => ∀ i, i < w.byteSize → L.inStackOff (off + Int.ofNat i)
      | .heapObj id _ =>
        ∀ i, i < w.byteSize →
          L.isHeapAddr id (evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i) ∧
          L.isHeapAddr id (evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 i)
      | .globalPtr =>
        ∀ i, i < w.byteSize →
          L.isGlobal (evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i) ∧
          L.isGlobal (evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 i)
      | .unknown => True)
    (hVal : valT = .pub → v₁ = v₂)
    (hZero : isZero = true → v₁ &&& widthMask w = 0#64 ∧ v₂ &&& widthMask w = 0#64)
    (hFl : flT = .pub → fl₁ = fl₂) :
    RelCompat L { storeMemAbs abs ma w valT isZero with flagsTaint := flT, cfTaint := flT }
      { pc := npc, regs := s₁.regs, flags := fl₁, mem := writeMemLE s₁.mem (evalMemAddr s₂.regs npc ma) w v₁, halted := false }
      { pc := npc, regs := s₂.regs, flags := fl₂, mem := writeMemLE s₂.mem (evalMemAddr s₂.regs npc ma) w v₂, halted := false } :=
  relCompat_storeMem_ptr hc hpubAddr hTrack hRegSafe hVal hZero hFl .unknown (fun _ _ => trivial)

private theorem relCompat_storeMem_keepFlags_ptr {L : MemoryLayout} {abs : AbsState} {s₁ s₂ : ConcState}
    (hc : RelCompat L abs s₁ s₂)
    {npc : BitVec 64} {ma : MemAddr} {w : OpWidth} {v₁ v₂ : BitVec 64}
    {valT : Taint} {isZero : Bool}
    (hpubAddr : memAddrRegsPublic abs ma = true)
    (hTrack : valT = .pub ∨ (∃ off, resolveMemAddr abs ma = .spOff off) ∨
              (∃ id o, resolveMemAddr abs ma = .heapObj id o))
    (hRegSafe :
      match resolveMemAddr abs ma with
      | .spOff off => ∀ i, i < w.byteSize → L.inStackOff (off + Int.ofNat i)
      | .heapObj id _ =>
        ∀ i, i < w.byteSize →
          L.isHeapAddr id (evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i) ∧
          L.isHeapAddr id (evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 i)
      | .globalPtr =>
        ∀ i, i < w.byteSize →
          L.isGlobal (evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i) ∧
          L.isGlobal (evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 i)
      | .unknown => True)
    (hVal : valT = .pub → v₁ = v₂)
    (hZero : isZero = true → v₁ &&& widthMask w = 0#64 ∧ v₂ &&& widthMask w = 0#64)
    (valPtr : PtrOrigin)
    (hValPtr : valT = .pub → w = .w64 → ptrCompat L valPtr v₁ v₂) :
    RelCompat L (storeMemAbs abs ma w valT isZero valPtr)
      { pc := npc, regs := s₁.regs, flags := s₁.flags, mem := writeMemLE s₁.mem (evalMemAddr s₂.regs npc ma) w v₁, halted := false }
      { pc := npc, regs := s₂.regs, flags := s₂.flags, mem := writeMemLE s₂.mem (evalMemAddr s₂.regs npc ma) w v₂, halted := false } := by
  have hflEq : (storeMemAbs abs ma w valT isZero valPtr).flagsTaint = abs.flagsTaint := by
    unfold storeMemAbs
    cases resolveMemAddr abs ma <;> simp
    · cases isZero <;> simp
    · cases isZero <;> simp
  have hcfEq : (storeMemAbs abs ma w valT isZero valPtr).cfTaint = abs.cfTaint := by
    unfold storeMemAbs
    cases resolveMemAddr abs ma <;> simp
    · cases isZero <;> simp
    · cases isZero <;> simp
  have hMain := relCompat_storeMem_ptr_full hc hpubAddr hTrack hRegSafe hVal hZero
    (fl₁ := s₁.flags) (fl₂ := s₂.flags) (flT := abs.flagsTaint) (cfT := abs.cfTaint)
    hc.flagsEq hc.cfEq valPtr hValPtr
  have hAbsEq : { storeMemAbs abs ma w valT isZero valPtr with flagsTaint := abs.flagsTaint, cfTaint := abs.cfTaint } =
                storeMemAbs abs ma w valT isZero valPtr := by
    cases h : storeMemAbs abs ma w valT isZero valPtr
    simp only [h] at hflEq hcfEq
    simp [hflEq, hcfEq]
  rwa [hAbsEq] at hMain

private theorem relCompat_storeMem_keepFlags {L : MemoryLayout} {abs : AbsState} {s₁ s₂ : ConcState}
    (hc : RelCompat L abs s₁ s₂)
    {npc : BitVec 64} {ma : MemAddr} {w : OpWidth} {v₁ v₂ : BitVec 64}
    {valT : Taint} {isZero : Bool}
    (hpubAddr : memAddrRegsPublic abs ma = true)
    (hTrack : valT = .pub ∨ (∃ off, resolveMemAddr abs ma = .spOff off) ∨
              (∃ id o, resolveMemAddr abs ma = .heapObj id o))
    (hRegSafe :
      match resolveMemAddr abs ma with
      | .spOff off => ∀ i, i < w.byteSize → L.inStackOff (off + Int.ofNat i)
      | .heapObj id _ =>
        ∀ i, i < w.byteSize →
          L.isHeapAddr id (evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i) ∧
          L.isHeapAddr id (evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 i)
      | .globalPtr =>
        ∀ i, i < w.byteSize →
          L.isGlobal (evalMemAddr s₁.regs npc ma + BitVec.ofNat 64 i) ∧
          L.isGlobal (evalMemAddr s₂.regs npc ma + BitVec.ofNat 64 i)
      | .unknown => True)
    (hVal : valT = .pub → v₁ = v₂)
    (hZero : isZero = true → v₁ &&& widthMask w = 0#64 ∧ v₂ &&& widthMask w = 0#64) :
    RelCompat L (storeMemAbs abs ma w valT isZero)
      { pc := npc, regs := s₁.regs, flags := s₁.flags, mem := writeMemLE s₁.mem (evalMemAddr s₂.regs npc ma) w v₁, halted := false }
      { pc := npc, regs := s₂.regs, flags := s₂.flags, mem := writeMemLE s₂.mem (evalMemAddr s₂.regs npc ma) w v₂, halted := false } :=
  relCompat_storeMem_keepFlags_ptr hc hpubAddr hTrack hRegSafe hVal hZero .unknown (fun _ _ => trivial)

/-! ## Section 6: Single-Step Soundness (`step_sound`) & Whole-Program Soundness (`sail_taint_sound`) -/

private theorem empty_append_iff {xs ys : List α} :
    (xs ++ ys).isEmpty = true ↔ xs.isEmpty = true ∧ ys.isEmpty = true := by
  cases xs <;> cases ys <;> simp [List.isEmpty]

private theorem memAddrRegsPublic_of_check {abs : AbsState} {ma : MemAddr} {v : SailViolation}
    (h : (if memAddrRegsPublic abs ma then ([] : List SailViolation) else [v]).isEmpty = true) :
    memAddrRegsPublic abs ma = true := by
  cases hp : memAddrRegsPublic abs ma <;> simp_all

private theorem storeTrack_of_check {abs : AbsState} {ma : MemAddr} {valT : Taint} {v : SailViolation}
    (h : (if valT == .pub then ([] : List SailViolation)
          else match resolveMemAddr abs ma with
            | .spOff _ => []
            | .heapObj _ _ => []
            | .globalPtr | .unknown => [v]).isEmpty = true) :
    valT = .pub ∨ (∃ off, resolveMemAddr abs ma = .spOff off) ∨
    (∃ id o, resolveMemAddr abs ma = .heapObj id o) := by
  cases valT with
  | pub => left; rfl
  | sec =>
    cases hr : resolveMemAddr abs ma with
    | spOff off => right; left; exact ⟨off, rfl⟩
    | heapObj id o => right; right; exact ⟨id, o, rfl⟩
    | globalPtr => simp [hr] at h
    | unknown => simp [hr] at h

private theorem stack_clean_memEq {L : MemoryLayout} {abs : AbsState} {s₁ s₂ : ConcState}
    (hc : RelCompat L abs s₁ s₂) (hempty : abs.secStackBytes.isEmpty = true) :
    ∀ o, L.inStackOff o →
      s₁.mem (L.sp0 + BitVec.ofInt 64 o) = s₂.mem (L.sp0 + BitVec.ofInt 64 o) := by
  intro o hIn
  have hnil : abs.secStackBytes = [] := List.isEmpty_iff.mp hempty
  apply hc.memLowEq
  · rintro ⟨o', ho', _⟩
    rw [hnil] at ho'; simp at ho'
  · rintro ⟨id, ho, h0, hlt, hEq⟩
    exact L.stackHeapDisjoint id o ho hIn.1 hIn.2 h0 hlt hEq

private theorem free_residue_zero {cfg : SailAuditConfig} {L : MemoryLayout}
    {abs : AbsState} {s₁ s₂ : ConcState} {payOff : Nat}
    (hc : RelCompat L abs s₁ s₂)
    (hWipe : cfg.expectWipeBytes = 0 ∨
      ∃ id, abs.regPtr .rdi = .heapObj id (some 0) ∧
            allHeapBytesWipedAt abs id (Int.ofNat payOff) cfg.expectWipeBytes = true) :
    let ptr1 := if payOff == 0 then s₁.regs .rdi else s₁.regs .rdi + BitVec.ofNat 64 payOff
    let ptr2 := if payOff == 0 then s₂.regs .rdi else s₂.regs .rdi + BitVec.ofNat 64 payOff
    readBytes s₁.mem ptr1 cfg.expectWipeBytes = List.replicate cfg.expectWipeBytes 0#8 ∧
    readBytes s₂.mem ptr2 cfg.expectWipeBytes = List.replicate cfg.expectWipeBytes 0#8 := by
  dsimp only
  rcases hWipe with hz | ⟨id, hptr, hall⟩
  · rw [hz]; exact ⟨rfl, rfl⟩
  · have hpOk := hc.regPtrOk .rdi
    rw [hptr] at hpOk
    simp only [ptrCompat, ofInt_zero, BitVec.add_zero] at hpOk
    rw [hpOk.1, hpOk.2]
    have hBaseEq : (if payOff == 0 then L.heapBase id else L.heapBase id + BitVec.ofNat 64 payOff) =
                   L.heapBase id + BitVec.ofNat 64 payOff := by
      cases hp : payOff == 0 with
      | false => rfl
      | true =>
        have hp0 : payOff = 0 := beq_iff_eq.mp hp
        subst hp0
        simp
    rw [hBaseEq]
    simp only [allHeapBytesWipedAt, List.all_eq_true] at hall
    constructor
    · apply readBytes_eq_replicate
      intro i hi
      have hmem : Int.ofNat payOff + Int.ofNat i ∈ byteRange (Int.ofNat payOff) cfg.expectWipeBytes :=
        mem_byteRange.mpr ⟨i, hi, rfl⟩
      have hcont := hall (Int.ofNat payOff + Int.ofNat i) hmem
      have hPair : (id, Int.ofNat payOff + Int.ofNat i) ∈ abs.wipedHeapBytes := List.contains_iff_mem.mp hcont
      have ⟨_, hm1, _⟩ := hc.heapWipedOk id (Int.ofNat payOff + Int.ofNat i) hPair
      have hAddr : L.heapBase id + BitVec.ofNat 64 payOff + BitVec.ofNat 64 i =
                   L.heapBase id + BitVec.ofInt 64 (Int.ofNat payOff + Int.ofNat i) := by
        rw [ofInt_add, ofInt_ofNat, ofInt_ofNat, BitVec.add_assoc]
      rwa [hAddr]
    · apply readBytes_eq_replicate
      intro i hi
      have hmem : Int.ofNat payOff + Int.ofNat i ∈ byteRange (Int.ofNat payOff) cfg.expectWipeBytes :=
        mem_byteRange.mpr ⟨i, hi, rfl⟩
      have hcont := hall (Int.ofNat payOff + Int.ofNat i) hmem
      have hPair : (id, Int.ofNat payOff + Int.ofNat i) ∈ abs.wipedHeapBytes := List.contains_iff_mem.mp hcont
      have ⟨_, _, hm2⟩ := hc.heapWipedOk id (Int.ofNat payOff + Int.ofNat i) hPair
      have hAddr : L.heapBase id + BitVec.ofNat 64 payOff + BitVec.ofNat 64 i =
                   L.heapBase id + BitVec.ofInt 64 (Int.ofNat payOff + Int.ofNat i) := by
        rw [ofInt_add, ofInt_ofNat, ofInt_ofNat, BitVec.add_assoc]
      rwa [hAddr]

private theorem not_in_callerSaved_implies_calleeSaved (r : X86Reg)
    (h : ¬ (r ∈ [X86Reg.rax, .rcx, .rdx, .rsi, .rdi, .r8, .r9, .r10, .r11])) :
    isCalleeSaved r = true := by
  cases r <;> simp_all [isCalleeSaved]

private theorem foldl_setReg_all_sec (regs : List X86Reg) (abs : AbsState) (r : X86Reg) :
    let res := regs.foldl (fun s x => setReg s x .sec .unknown false) abs
    (r ∈ regs → res.regTaint r = .sec ∧ res.regPtr r = .unknown ∧ res.regZero r = false) ∧
    (¬ (r ∈ regs) → res.regTaint r = abs.regTaint r ∧ res.regPtr r = abs.regPtr r ∧ res.regZero r = abs.regZero r) := by
  induction regs generalizing abs with
  | nil => simp
  | cons x xs ih =>
    simp only [List.foldl_cons, List.mem_cons]
    have h := ih (setReg abs x .sec .unknown false)
    constructor
    · intro hmem
      rcases hmem with hEq | hxs
      · subst hEq
        by_cases hx : r ∈ xs
        · exact h.1 hx
        · have ⟨ht, hp, hz⟩ := h.2 hx
          refine ⟨?_, ?_, ?_⟩
          · rw [ht]; simp [setReg]
          · rw [hp]; simp [setReg]
          · rw [hz]; simp [setReg]
      · exact h.1 hxs
    · intro hnot
      have hne : r ≠ x := fun heq => hnot (Or.inl heq)
      have hnxs : ¬ (r ∈ xs) := fun hmem => hnot (Or.inr hmem)
      have ⟨ht, hp, hz⟩ := h.2 hnxs
      have hbeq : (r == x) = false := beq_false_of_ne hne
      refine ⟨?_, ?_, ?_⟩
      · rw [ht]; simp [setReg, hne]
      · rw [hp]; simp [setReg, hne]
      · rw [hz]; simp [setReg, hne]

private theorem foldl_setReg_alloc (raxPtr : PtrOrigin) (regs : List X86Reg) (abs : AbsState) (r : X86Reg) :
    let res := regs.foldl (fun s x =>
      if x == .rax then setReg s x .pub raxPtr false
      else setReg s x .sec .unknown false) abs
    (r ∈ regs → r ≠ .rax → res.regTaint r = .sec ∧ res.regPtr r = .unknown ∧ res.regZero r = false) ∧
    (r ∈ regs → r = .rax → res.regTaint r = .pub ∧ res.regPtr r = raxPtr ∧ res.regZero r = false) ∧
    (¬ (r ∈ regs) → res.regTaint r = abs.regTaint r ∧ res.regPtr r = abs.regPtr r ∧ res.regZero r = abs.regZero r) := by
  induction regs generalizing abs with
  | nil => simp
  | cons x xs ih =>
    simp only [List.foldl_cons, List.mem_cons]
    let abs1 := if x == .rax then setReg abs x .pub raxPtr false else setReg abs x .sec .unknown false
    have h := ih abs1
    refine ⟨?_, ?_, ?_⟩
    · intro hmem hneRax
      rcases hmem with hEq | hxs
      · subst hEq
        by_cases hx : r ∈ xs
        · exact h.1 hx hneRax
        · have ⟨ht, hp, hz⟩ := h.2.2 hx
          refine ⟨?_, ?_, ?_⟩
          · rw [ht]; simp [abs1, hneRax, setReg]
          · rw [hp]; simp [abs1, hneRax, setReg]
          · rw [hz]; simp [abs1, hneRax, setReg]
      · exact h.1 hxs hneRax
    · intro hmem hEqRax
      subst hEqRax
      rcases hmem with hEq | hxs
      · subst hEq
        by_cases hx : X86Reg.rax ∈ xs
        · exact h.2.1 hx rfl
        · have ⟨ht, hp, hz⟩ := h.2.2 hx
          refine ⟨?_, ?_, ?_⟩
          · rw [ht]; simp [abs1, setReg]
          · rw [hp]; simp [abs1, setReg]
          · rw [hz]; simp [abs1, setReg]
      · exact h.2.1 hxs rfl
    · intro hnot
      have hne : r ≠ x := fun heq => hnot (Or.inl heq)
      have hnxs : ¬ (r ∈ xs) := fun hmem => hnot (Or.inr hmem)
      have ⟨ht, hp, hz⟩ := h.2.2 hnxs
      refine ⟨?_, ?_, ?_⟩
      · rw [ht]; cases hx : x == .rax <;> simp [abs1, hx, setReg, hne]
      · rw [hp]; cases hx : x == .rax <;> simp [abs1, hx, setReg, hne]
      · rw [hz]; cases hx : x == .rax <;> simp [abs1, hx, setReg, hne]

private theorem foldl_setReg_secStack (regs : List X86Reg) (f : AbsState → X86Reg → AbsState)
    (hf : ∀ s x, (f s x).secStackBytes = s.secStackBytes) (abs : AbsState) :
    (regs.foldl f abs).secStackBytes = abs.secStackBytes := by
  induction regs generalizing abs with
  | nil => rfl
  | cons x xs ih => simp only [List.foldl_cons, ih, hf]

set_option maxHeartbeats 2000000 in
private theorem evalShift_fst_eq (op : ShiftOp) (w : OpWidth) (v₁ v₂ : BitVec 64)
    (c : BitVec 6) (f₁ f₂ : RFlags) (hv : v₁ = v₂) :
    (evalShift op w v₁ c f₁).fst = (evalShift op w v₂ c f₂).fst := by
  subst hv
  unfold evalShift
  by_cases h : ((if w == .w64 then c.toNat % 64 else c.toNat % 32) == 0) = true <;>
    simp only [h, ↓reduceIte, Bool.false_eq_true]

private theorem bv64_sub_beq_zero (a b : BitVec 64) : (a - b == 0#64) = (a == b) := by
  by_cases h : a = b
  · subst h; simp
  · have hne : a - b ≠ 0#64 := by
      intro h0
      apply h
      have h1 : a - b + b = 0#64 + b := congrArg (· + b) h0
      rw [BitVec.sub_add_cancel, BitVec.zero_add] at h1
      exact h1
    rw [beq_false_of_ne hne, beq_false_of_ne h]

private theorem bv64_beq_comm (a b : BitVec 64) : (a == b) = (b == a) := by
  by_cases h : a = b
  · subst h; rfl
  · rw [beq_false_of_ne h, beq_false_of_ne (Ne.symm h)]

private theorem memAddr_beq_eq {a b : MemAddr} (h : (a == b) = true) : a = b := by
  rcases a with ⟨b1, i1, s1, d1, r1⟩
  rcases b with ⟨b2, i2, s2, d2, r2⟩
  change (b1 == b2 && (i1 == i2 && (s1 == s2 && (d1 == d2 && r1 == r2)))) = true at h
  simp only [Bool.and_eq_true, beq_iff_eq] at h
  rcases h with ⟨rfl, rfl, rfl, rfl, rfl⟩
  rfl

private theorem evalShift_cf_eq (op : ShiftOp) (w : OpWidth) (v₁ v₂ : BitVec 64)
    (c : BitVec 6) (f₁ f₂ : RFlags) (hv : v₁ = v₂) (hcf : f₁.cf = f₂.cf) :
    (evalShift op w v₁ c f₁).snd.cf = (evalShift op w v₂ c f₂).snd.cf := by
  subst hv
  unfold evalShift
  by_cases h : ((if w == .w64 then c.toNat % 64 else c.toNat % 32) == 0) = true
  · simp only [h, ↓reduceIte, hcf]
  · simp only [h, Bool.false_eq_true, ↓reduceIte]
    cases op <;> rfl

private theorem evalShiftDouble_cf_eq (left : Bool) (w : OpWidth) (a₁ a₂ b₁ b₂ : BitVec 64)
    (c : BitVec 6) (f₁ f₂ : RFlags) (ha : a₁ = a₂) (hb : b₁ = b₂) (hcf : f₁.cf = f₂.cf) :
    (evalShiftDouble left w a₁ b₁ c f₁).snd.cf = (evalShiftDouble left w a₂ b₂ c f₂).snd.cf := by
  subst ha; subst hb
  unfold evalShiftDouble
  dsimp only
  by_cases h : ((if w == .w64 then c.toNat % 64 else c.toNat % 32) == 0 ||
                decide ((if w == .w64 then c.toNat % 64 else c.toNat % 32) > w.bitWidth)) = true
  · simp only [h, ↓reduceIte, hcf]
  · simp only [h, Bool.false_eq_true, ↓reduceIte]

private theorem stackWipeCompat_clearCmp {L : MemoryLayout} {abs : AbsState} {s₁ s₂ : ConcState}
    (hc : RelCompat L abs s₁ s₂) {npc : BitVec 64} {fl₁ fl₂ : RFlags} :
    ∀ sw, clearWipeCmp abs.stackWipe = some sw →
      stackWipeCompat L sw
        { pc := npc, regs := s₁.regs, flags := fl₁, mem := s₁.mem, halted := false }
        { pc := npc, regs := s₂.regs, flags := fl₂, mem := s₂.mem, halted := false } := by
  intro sw hsw
  cases hcur : abs.stackWipe with
  | none => simp [clearWipeCmp, hcur] at hsw
  | some s =>
    simp only [clearWipeCmp, hcur, Option.map_some, Option.some.injEq] at hsw
    subst hsw
    rcases hc.stackWipeOk s hcur with ⟨k, hR1, hR2, hIn, hMem, _⟩
    exact ⟨k, hR1, hR2, hIn, hMem, fun _ h => by simp [StackWipeState.clearCmp] at h⟩

private theorem evalCond_eq_of_condFlagsTaint {L : MemoryLayout} {abs : AbsState} {s₁ s₂ : ConcState}
    (hc : RelCompat L abs s₁ s₂) (cc : CondCode) (hp : condFlagsTaint abs cc = .pub) :
    evalCond s₁.flags cc = evalCond s₂.flags cc := by
  cases cc with
  | b | ae =>
    simp only [condFlagsTaint] at hp
    simp [evalCond, hc.cfEq hp]
  | o | no | e | ne | be | a | s | ns | l | ge | le | g =>
    simp only [condFlagsTaint] at hp
    rw [hc.flagsEq hp]

private theorem foldl_setReg_objPtrSlots (regs : List X86Reg) (f : AbsState → X86Reg → AbsState)
    (hf : ∀ s r, (f s r).objPtrSlots = s.objPtrSlots) (abs : AbsState) :
    (regs.foldl f abs).objPtrSlots = abs.objPtrSlots := by
  induction regs generalizing abs with
  | nil => rfl
  | cons x xs ih => simp only [List.foldl_cons]; rw [ih, hf]

/-- **Single-Step Non-Circular Soundness Theorem (`step_sound`)**.
    If two concrete states `s₁, s₂` satisfy `RelCompat L abs s₁ s₂` and `checkInstr cfg abs di`
    reports zero violations on the fetched instruction `di`, then:
    1. Both concrete executions produce the **exact same `LeakEvent` `ev`**;
    2. Post-states `s₁', s₂'` satisfy `RelCompat L (stepAbsEdge cfg abs di s₁'.pc) s₁' s₂'`;
    3. If execution does not halt, `s₁'.pc ∈ succPcs cfg di`;
    4. If execution halts (`ret` or tail-`free`), every byte in the stack frame is equal;
    5. Any observed `freeResidue` is provably all-zero (`List.replicate cfg.expectWipeBytes 0#8`). -/
theorem step_sound
    (cfg : SailAuditConfig) (L : MemoryLayout) (prog : Program) (ext : ExtCallModel)
    (abs : AbsState) (di : DecodedInsn) (s₁ s₂ : ConcState)
    (hProgFree : prog.freeAddrs = fun addr => (cfg.freeTargetOffset? addr).map (fun off => (off, cfg.expectWipeBytes)))
    (hProgAlloc : prog.allocAddrs = fun addr => cfg.isAllocTarget addr)
    (hProgSecretCallee : prog.secretCalleeAddrs = fun addr => cfg.isTailSecretCallee addr)
    (hProgSecretObjRet : prog.secretObjRetAddrs = fun addr => cfg.isSecretObjRetTarget addr)
    (hc : RelCompat L abs s₁ s₂)
    (hNotHalted : s₁.halted = false)
    (hFetch : prog.fetch s₁.pc = some di)
    (hWin : abs.secStackBytes.all stackOffInWindow = true)
    (hCheck : (checkInstr cfg abs di).isEmpty = true)
    (hSafe : StepRegionSafe L abs di s₁ s₂)
    (hExt : ExtCallSound L ext) :
    ∃ ev s₁' s₂',
      stepConc prog ext s₁ = some (ev, s₁') ∧
      stepConc prog ext s₂ = some (ev, s₂') ∧
      RelCompat L (stepAbsEdge cfg abs di s₁'.pc) s₁' s₂' ∧
      (s₁'.halted = false → s₁'.pc ∈ succPcs cfg di) ∧
      (s₁'.halted = true → ∀ o, L.inStackOff o →
        s₁'.mem (L.sp0 + BitVec.ofInt 64 o) = s₂'.mem (L.sp0 + BitVec.ofInt 64 o)) ∧
      (∀ res, ev.freeResidue = some res → res = List.replicate cfg.expectWipeBytes 0#8) := by
  have hNotHalted2 : s₂.halted = false := by rw [← hc.haltedEq]; exact hNotHalted
  have hFetch2 : prog.fetch s₂.pc = some di := by rw [← hc.pcEq]; exact hFetch
  have hPcEq := hc.pcEq
  cases hins : di.insn with
  | movRR w dst src =>
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      have hbase := relCompat_updateRegs_keepFlags hc (npc := di.nextPc) (w := w) (r := dst)
        (v₁ := readRegW s₁.regs w src) (v₂ := readRegW s₂.regs w src)
        (valT := abs.regTaint src)
        (p := if w == .w64 then abs.regPtr src else .unknown)
        (z := abs.regZero src)
        (fun hpub => readRegW_eq (hc.regEq src hpub))
        (fun hw64 _ => by
          subst hw64
          have hmask : ∀ x : BitVec 64, x &&& widthMask .w64 = x := fun x => by
            have : widthMask .w64 = BitVec.allOnes 64 := rfl
            rw [this, BitVec.and_allOnes]
          simp only [readRegW, hmask]
          exact hc.regPtrOk src)
        (fun _ _ hz => by
          have ⟨h1, h2⟩ := hc.regZeroOk src hz
          simp [readRegW, h1, h2])
      refine { hbase with stackWipeOk := ?_ }
      intro sw hsw
      by_cases hcond : (w == .w64 && src == .rsp && dst != .rsp && abs.regTaint .rsp == .pub) = true
      · simp only [hcond, ↓reduceIte] at hsw
        simp only [Bool.and_eq_true, beq_iff_eq, bne_iff_ne] at hcond
        rcases hcond with ⟨⟨⟨hw64, hsrc⟩, hdstNe⟩, hspPub⟩
        subst hw64; subst hsrc
        cases hspP : abs.regPtr .rsp with
        | spOff startOff =>
          simp only [hspP] at hsw
          cases hwinS : stackOffInWindow startOff with
          | true =>
            simp only [hwinS, ↓reduceIte, Option.some.injEq] at hsw
            subst hsw
            have hspOk := hc.regPtrOk .rsp
            rw [hspP] at hspOk; simp only [ptrCompat] at hspOk
            have hmask : ∀ x : BitVec 64, x &&& widthMask .w64 = x := fun x => by
              have : widthMask .w64 = BitVec.allOnes 64 := rfl
              rw [this, BitVec.and_allOnes]
            have h0 : startOff + Int.ofNat (8 * 0) = startOff := by
              change startOff + 0 = startOff; omega
            refine ⟨0, ?_, ?_, ?_, ?_, fun _ h => by simp at h⟩
            · simp only [h0, writeRegW_same_64, readRegW, hmask]
              exact hspOk.1
            · simp only [h0, writeRegW_same_64, readRegW, hmask]
              exact hspOk.2
            · rw [h0]
              exact stackOffInWindow_to_inStackOff L hwinS
            · intro o hlo hhi
              simp only [h0, Bool.false_eq_true, ↓reduceIte] at hhi
              change o < startOff + 0 at hhi
              change startOff ≤ o at hlo
              omega
          | false =>
            simp only [hwinS, Bool.false_eq_true, ↓reduceIte] at hsw
            exact hbase.stackWipeOk sw hsw
        | heapObj _ _ | globalPtr | unknown =>
          simp only [hspP] at hsw
          exact hbase.stackWipeOk sw hsw
      · simp only [hcond, Bool.false_eq_true, ↓reduceIte] at hsw
        exact hbase.stackWipeOk sw hsw
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | movRI w dst imm =>
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      exact relCompat_updateRegs_keepFlags hc
        (fun _ => rfl)
        (fun _ _ => trivial)
        (fun _ _ hz => by
          have hze : imm &&& widthMask w = 0#64 := eq_of_beq hz
          exact ⟨hze, hze⟩)
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | movLoad w dst addr =>
    simp only [checkInstr, hins] at hCheck
    have hpub := memAddrRegsPublic_of_check hCheck
    have hea := evalMemAddr_eq (npc := di.nextPc) hc hpub
    simp only [StepRegionSafe, hins] at hSafe
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hea, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      exact relCompat_updateRegs_keepFlags hc
        (fun hlt => loadMemLE_eq_of_pub hc hWin hpub hSafe hlt)
        (fun hw64 htp => by
          subst hw64
          simp only [writeRegTaint, OpWidth.overwritesFullReg, ↓reduceIte] at htp
          simp only [beq_self_eq_true, htp, Bool.and_self, ↓reduceIte]
          cases hr : resolveMemAddr abs addr with
          | spOff off =>
            dsimp only
            have hres := evalMemAddr_resolve (npc := di.nextPc) (ma := addr) hc
            rw [hr] at hres; simp only [ptrCompat] at hres
            have hCompat := lookupStackPtr_compat hc off
            rw [← hres.1, hea] at hCompat
            exact hCompat
          | heapObj id ho =>
            cases ho with
            | none => trivial
            | some off =>
              dsimp only
              split
              · exact loadMemLE_eq_of_pub hc hWin hpub hSafe htp
              · trivial
          | globalPtr | unknown => trivial)
        (fun _ _ hz => by contradiction)
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | movStore w addr src =>
    simp only [checkInstr, hins, empty_append_iff] at hCheck
    have hpub := memAddrRegsPublic_of_check hCheck.1
    have htrk := storeTrack_of_check hCheck.2
    have hea := evalMemAddr_eq (npc := di.nextPc) hc hpub
    simp only [StepRegionSafe, hins] at hSafe
    have hSafeMa := hSafe.1
    have hSafeWipe := hSafe.2
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hea, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      have hbase := relCompat_storeMem_keepFlags_ptr hc (npc := di.nextPc) (ma := addr) (w := w)
        (v₁ := readRegW s₁.regs w src) (v₂ := readRegW s₂.regs w src)
        (valT := abs.regTaint src)
        (isZero := abs.regTaint src == .pub && abs.regZero src)
        hpub htrk hSafeMa
        (fun hsrc => readRegW_eq (hc.regEq src hsrc))
        (fun hz => by
          simp only [Bool.and_eq_true] at hz
          have ⟨h1, h2⟩ := hc.regZeroOk src hz.2
          simp [readRegW, h1, h2])
        (if abs.regTaint src == .pub then abs.regPtr src else .unknown)
        (fun hsrc hw64 => by
          subst hw64
          simp only [hsrc, beq_self_eq_true, ↓reduceIte, readRegW, widthMask,
                     show (0xffffffffffffffff#64 : BitVec 64) = BitVec.allOnes 64 from rfl,
                     BitVec.and_allOnes]
          exact hc.regPtrOk src)
      refine { hbase with stackWipeOk := ?_ }
      intro sw' hsw'
      cases hcur : abs.stackWipe with
      | none => simp [hcur] at hsw'
      | some sw =>
        simp only [hcur] at hsw' hSafeWipe
        by_cases hcond : (w == .w64 && (abs.regTaint src == .pub && abs.regZero src) && !sw.stepDone &&
            addr == { base := some sw.ptrReg, index := none, scale := 1, disp := 0, ripRel := false }) = true
        · simp only [hcond, ↓reduceIte, Option.some.injEq] at hsw'
          subst hsw'
          simp only [Bool.and_eq_true, beq_iff_eq, Bool.not_eq_true'] at hcond
          rcases hcond with ⟨⟨⟨hw64, ⟨hsrcP, hsrcZ⟩⟩, hStepF⟩, hAddrEq⟩
          have hAddrEq' := memAddr_beq_eq hAddrEq
          subst hw64; subst hAddrEq'
          have hSafeCond : (OpWidth.w64 == OpWidth.w64 && !sw.stepDone &&
              ({ base := some sw.ptrReg, index := none, scale := 1, disp := 0, ripRel := false } : MemAddr) ==
              { base := some sw.ptrReg, index := none, scale := 1, disp := 0, ripRel := false }) = true := by
            simp [hStepF, hAddrEq]
          simp only [hSafeCond, ↓reduceIte] at hSafeWipe
          rcases hc.stackWipeOk sw hcur with ⟨k, hR1, hR2, hInCur, hMemPrev, _⟩
          have ⟨hZ1, hZ2⟩ := hc.regZeroOk src hsrcZ
          have hValZ1 : readRegW s₁.regs .w64 src &&& widthMask .w64 = 0#64 := by simp [readRegW, hZ1]
          have hValZ2 : readRegW s₂.regs .w64 src &&& widthMask .w64 = 0#64 := by simp [readRegW, hZ2]
          have hEa2 : evalMemAddr s₂.regs di.nextPc { base := some sw.ptrReg, index := none, scale := 1, disp := 0, ripRel := false } =
                      L.sp0 + BitVec.ofInt 64 (sw.startOff + Int.ofNat (8 * k)) := by
            simp [evalMemAddr, hR2]
          refine ⟨k, hR1, hR2, hInCur, ?_, fun _ h => by simp at h⟩
          intro o hlo hhi
          dsimp only at hlo hhi
          simp only [↓reduceIte] at hhi
          by_cases hlt : o < sw.startOff + Int.ofNat (8 * k)
          · have ⟨hInO, hm1, hm2⟩ := hMemPrev o hlo (by simp [hStepF]; exact hlt)
            exact ⟨hInO, writeMemLE_zero_preserves hValZ1 hm1, writeMemLE_zero_preserves hValZ2 hm2⟩
          · have hge : sw.startOff + Int.ofNat (8 * k) ≤ o := by omega
            let i : Nat := (o - (sw.startOff + Int.ofNat (8 * k))).toNat
            have hiLt : i < 8 := by omega
            have hiEq : Int.ofNat i = o - (sw.startOff + Int.ofNat (8 * k)) :=
              Int.toNat_of_nonneg (by omega)
            have hoEq : o = (sw.startOff + Int.ofNat (8 * k)) + Int.ofNat i := by omega
            have hInO : L.inStackOff o := by
              rw [hoEq]
              exact hSafeWipe (sw.startOff + Int.ofNat (8 * k)) hR1 i hiLt
            have hAddrO : L.sp0 + BitVec.ofInt 64 o =
                          evalMemAddr s₂.regs di.nextPc { base := some sw.ptrReg, index := none, scale := 1, disp := 0, ripRel := false } + BitVec.ofNat 64 i := by
              rw [hoEq, hEa2, ofInt_add, ofInt_ofNat, BitVec.add_assoc]
            rw [hAddrO]
            exact ⟨hInO, writeMemLE_zero_at hValZ1 hiLt, writeMemLE_zero_at hValZ2 hiLt⟩
        · simp only [hcond, Bool.false_eq_true, ↓reduceIte] at hsw'
          contradiction
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | movStoreImm w addr imm =>
    simp only [checkInstr, hins] at hCheck
    have hpub := memAddrRegsPublic_of_check hCheck
    have hea := evalMemAddr_eq (npc := di.nextPc) hc hpub
    simp only [StepRegionSafe, hins] at hSafe
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hea, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      exact relCompat_storeMem_keepFlags hc hpub (Or.inl rfl) hSafe
        (fun _ => rfl)
        (fun hz => by have hze := eq_of_beq hz; exact ⟨hze, hze⟩)
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | movzxR srcW dstW dst src =>
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      exact relCompat_updateRegs_keepFlags hc
        (fun hpub => readRegW_eq (hc.regEq src hpub))
        (fun _ _ => trivial)
        (fun _ _ hz => by
          have ⟨h1, h2⟩ := hc.regZeroOk src hz
          simp [readRegW, h1, h2])
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | movzxHi8 dstW dst src =>
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      exact relCompat_updateRegs_keepFlags hc
        (fun hpub => by rw [hc.regEq src hpub])
        (fun _ _ => trivial)
        (fun _ _ hz => by
          have ⟨h1, h2⟩ := hc.regZeroOk src hz
          simp [h1, h2])
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | movzxM srcW dstW dst addr =>
    simp only [checkInstr, hins] at hCheck
    have hpub := memAddrRegsPublic_of_check hCheck
    have hea := evalMemAddr_eq (npc := di.nextPc) hc hpub
    simp only [StepRegionSafe, hins] at hSafe
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hea, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      exact relCompat_updateRegs_keepFlags hc
        (fun hlt => loadMemLE_eq_of_pub hc hWin hpub hSafe hlt)
        (fun _ _ => trivial)
        (fun _ _ hz => by contradiction)
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | movsxR srcW dstW dst src =>
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      exact relCompat_updateRegs_keepFlags hc
        (fun hpub => by rw [readRegW_eq (hc.regEq src hpub)])
        (fun _ _ => trivial)
        (fun _ _ hz => by
          have ⟨h1, h2⟩ := hc.regZeroOk src hz
          have hsx : signExtend64 srcW 0#64 = 0#64 := by cases srcW <;> decide
          simp [readRegW, h1, h2, hsx])
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | movsxM srcW dstW dst addr =>
    simp only [checkInstr, hins] at hCheck
    have hpub := memAddrRegsPublic_of_check hCheck
    have hea := evalMemAddr_eq (npc := di.nextPc) hc hpub
    simp only [StepRegionSafe, hins] at hSafe
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hea, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      exact relCompat_updateRegs_keepFlags hc
        (fun hlt => by rw [loadMemLE_eq_of_pub hc hWin hpub hSafe hlt])
        (fun _ _ => trivial)
        (fun _ _ hz => by contradiction)
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | lea w dst addr =>
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      cases hpub : memAddrRegsPublic abs addr with
      | false =>
        simp only [Bool.not_false, ↓reduceIte]
        exact relCompat_updateRegs_keepFlags hc
          (fun h => by contradiction)
          (fun _ _ => trivial)
          (fun _ _ hz => by contradiction)
      | true =>
        simp only [Bool.not_true, Bool.false_eq_true, ↓reduceIte]
        exact relCompat_updateRegs_keepFlags hc
          (fun _ => evalMemAddr_eq (npc := di.nextPc) hc hpub)
          (fun _ _ => evalMemAddr_resolve (npc := di.nextPc) hc)
          (fun _ _ hz => by contradiction)
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | push src =>
    simp only [checkInstr, hins, empty_append_iff] at hCheck
    have hSpPub : abs.regTaint .rsp = .pub := by
      cases h : abs.regTaint .rsp <;> simp_all
    have hSpEq : s₁.regs .rsp = s₂.regs .rsp := hc.regEq .rsp hSpPub
    simp only [StepRegionSafe, hins] at hSafe
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hSpEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      cases hspP : abs.regPtr .rsp with
      | spOff off =>
        simp only [hspP] at hSafe
        have hspOk := hc.regPtrOk .rsp
        rw [hspP] at hspOk; simp only [ptrCompat] at hspOk
        have hSp1' : s₁.regs .rsp - 8#64 = L.sp0 + BitVec.ofInt 64 (off - 8) := by
          rw [hspOk.1, ofInt_sub, bv_add_sub_assoc]; rfl
        have hSp2' : s₂.regs .rsp - 8#64 = L.sp0 + BitVec.ofInt 64 (off - 8) := by
          rw [hspOk.2, ofInt_sub, bv_add_sub_assoc]; rfl
        refine {
          pcEq := rfl
          haltedEq := rfl
          regEq := fun r hpub => by
            simp only [setReg] at hpub ⊢
            by_cases hr : r = .rsp
            · subst hr; simp [writeRegW]
            · have hb : (r == .rsp) = false := beq_false_of_ne hr
              simp only [hb, Bool.false_eq_true, ↓reduceIte] at hpub
              rw [writeRegW_other hr, writeRegW_other hr]; exact hc.regEq r hpub
          regPtrOk := fun r => by
            simp only [setReg]
            by_cases hr : r = .rsp
            · subst hr
              simp [hSpPub, writeRegW, ptrCompat, hSp2']
            · have hb : (r == .rsp) = false := beq_false_of_ne hr
              simp only [hb, Bool.false_eq_true, ↓reduceIte]
              rw [writeRegW_other hr, writeRegW_other hr]; exact hc.regPtrOk r
          regZeroOk := fun r hz => by
            simp only [setReg] at hz ⊢
            by_cases hr : r = .rsp
            · subst hr; simp at hz
            · have hb : (r == .rsp) = false := beq_false_of_ne hr
              simp only [hb, Bool.false_eq_true, ↓reduceIte] at hz
              rw [writeRegW_other hr, writeRegW_other hr]; exact hc.regZeroOk r hz
          flagsEq := hc.flagsEq
          cfEq := hc.cfEq
          memLowEq := fun a hNotSec hNotHeap => by
            cases hsrcT : abs.regTaint src with
            | pub =>
              have hv := hc.regEq src hsrcT
              dsimp only; rw [hv]
              by_cases hIn : ∃ i, i < OpWidth.w64.byteSize ∧ a = (s₂.regs .rsp - 8#64) + BitVec.ofNat 64 i
              · exact writeMemLE_eq_in_range (w := .w64) hIn
              · apply writeMemLE_eq_of_mem_eq
                apply hc.memLowEq a _ hNotHeap
                rintro ⟨o, hoMem, rfl⟩
                apply hNotSec
                refine ⟨o, ?_, rfl⟩
                simp only [setReg, updateStackBytes, hsrcT, List.mem_filter, Bool.not_eq_true']
                refine ⟨hoMem, ?_⟩
                cases hcon : (byteRange (off - 8) OpWidth.w64.byteSize).contains o with
                | false => rfl
                | true =>
                  rcases mem_byteRange.mp (List.contains_iff_mem.mp hcon) with ⟨i, hi, rfl⟩
                  exfalso; apply hIn
                  refine ⟨i, hi, ?_⟩
                  rw [hSp2', ofInt_add, ofInt_ofNat, BitVec.add_assoc]
            | sec =>
              have hNT2 : ∀ i, i < OpWidth.w64.byteSize → a ≠ (s₂.regs .rsp - 8#64) + BitVec.ofNat 64 i := by
                intro i hi hEq
                apply hNotSec
                refine ⟨(off - 8) + Int.ofNat i, ?_, ?_⟩
                · simp only [setReg, updateStackBytes, hsrcT, mem_dedupList, List.mem_append]
                  right; exact mem_byteRange.mpr ⟨i, hi, rfl⟩
                · rw [hEq, hSp2', ofInt_add, ofInt_ofNat, BitVec.add_assoc]
              dsimp only
              rw [writeMemLE_other (w := .w64) hNT2, writeMemLE_other (w := .w64) hNT2]
              apply hc.memLowEq a _ hNotHeap
              rintro ⟨o, hoMem, rfl⟩
              apply hNotSec
              refine ⟨o, ?_, rfl⟩
              simp only [setReg, updateStackBytes, hsrcT, mem_dedupList, List.mem_append]
              left; exact hoMem
          heapWipedOk := fun id o hmem => by
            simp only [setReg] at hmem
            have ⟨hHeap, hm1, hm2⟩ := hc.heapWipedOk id o hmem
            rcases hHeap with ⟨o2, h0, hlt, hEq2⟩
            have hNT : ∀ i, i < OpWidth.w64.byteSize → L.heapBase id + BitVec.ofInt 64 o ≠ (s₂.regs .rsp - 8#64) + BitVec.ofNat 64 i := by
              intro i hi
              have hIn := hSafe i hi
              have hStep : (s₂.regs .rsp - 8#64) + BitVec.ofNat 64 i =
                           L.sp0 + BitVec.ofInt 64 (off - 8 + Int.ofNat i) := by
                rw [hSp2', ofInt_add, ofInt_ofNat, BitVec.add_assoc]
              rw [hStep, hEq2]
              exact (L.stackHeapDisjoint id (off - 8 + Int.ofNat i) o2 hIn.1 hIn.2 h0 hlt).symm
            exact ⟨⟨o2, h0, hlt, hEq2⟩,
                    by dsimp only; rw [writeMemLE_other (w := .w64) hNT]; exact hm1,
                   by dsimp only; rw [writeMemLE_other (w := .w64) hNT]; exact hm2⟩
          stackWipedOk := fun o hmem => by
            simp only [setReg, updateWipedStack, Bool.false_eq_true, ↓reduceIte, List.mem_filter, Bool.not_eq_true'] at hmem
            rcases hmem with ⟨hOld, hNotCon⟩
            have ⟨hInOff, hm1, hm2⟩ := hc.stackWipedOk o hOld
            have hNT : ∀ i, i < OpWidth.w64.byteSize → L.sp0 + BitVec.ofInt 64 o ≠ (s₂.regs .rsp - 8#64) + BitVec.ofNat 64 i := by
              intro i hi hEq
              have hInI := hSafe i hi
              have hStep : (s₂.regs .rsp - 8#64) + BitVec.ofNat 64 i =
                           L.sp0 + BitVec.ofInt 64 (off - 8 + Int.ofNat i) := by
                rw [hSp2', ofInt_add, ofInt_ofNat, BitVec.add_assoc]
              rw [hStep] at hEq
              have hOffEq := L.stackInj o (off - 8 + Int.ofNat i) hInOff.1 hInOff.2 hInI.1 hInI.2 hEq
              have hInRng : o ∈ byteRange (off - 8) OpWidth.w64.byteSize := mem_byteRange.mpr ⟨i, hi, hOffEq⟩
              rw [List.contains_iff_mem.mpr hInRng] at hNotCon
              contradiction
            exact ⟨hInOff,
                   by dsimp only; rw [writeMemLE_other (w := .w64) hNT]; exact hm1,
                   by dsimp only; rw [writeMemLE_other (w := .w64) hNT]; exact hm2⟩
          stackPtrsOk := fun o p hmem => by
            simp only [setReg] at hmem
            unfold updateStackPtrs at hmem
            have hdisj : ∀ (old : Int × PtrOrigin),
                old ∈ abs.stackPtrs.filter (fun (oo, _) => oo + 8 ≤ off - 8 || (off - 8) + Int.ofNat OpWidth.w64.byteSize ≤ oo) →
                (∀ i, i < 8 → L.inStackOff (old.1 + Int.ofNat i)) ∧
                ptrCompat L old.2
                  (readMemLE (writeMemLE s₁.mem (s₂.regs .rsp - 8#64) .w64 (s₁.regs src)) (L.sp0 + BitVec.ofInt 64 old.1) .w64)
                  (readMemLE (writeMemLE s₂.mem (s₂.regs .rsp - 8#64) .w64 (s₂.regs src)) (L.sp0 + BitVec.ofInt 64 old.1) .w64) := by
              rintro ⟨oo, op⟩ hfm
              simp only [List.mem_filter, Bool.or_eq_true, decide_eq_true_eq] at hfm
              rcases hfm with ⟨hOld, hSep⟩
              have ⟨hIn, hCompat⟩ := hc.stackPtrsOk oo op hOld
              have hNT : ∀ i, i < 8 → ∀ j, j < OpWidth.w64.byteSize →
                  (L.sp0 + BitVec.ofInt 64 oo) + BitVec.ofNat 64 i ≠
                  (s₂.regs .rsp - 8#64) + BitVec.ofNat 64 j := by
                intro i hi j hj hEq
                have hInI := hIn i hi
                have hInJ := hSafe j hj
                have hL : (L.sp0 + BitVec.ofInt 64 oo) + BitVec.ofNat 64 i =
                          L.sp0 + BitVec.ofInt 64 (oo + Int.ofNat i) := by
                  rw [ofInt_add, ofInt_ofNat, BitVec.add_assoc]
                have hR : (s₂.regs .rsp - 8#64) + BitVec.ofNat 64 j =
                          L.sp0 + BitVec.ofInt 64 (off - 8 + Int.ofNat j) := by
                  rw [hSp2', ofInt_add, ofInt_ofNat, BitVec.add_assoc]
                rw [hL, hR] at hEq
                have hEqO := L.stackInj _ _ hInI.1 hInI.2 hInJ.1 hInJ.2 hEq
                simp only [OpWidth.byteSize, Int.ofNat_eq_natCast] at hSep hEqO hi hj
                omega
              refine ⟨hIn, ?_⟩
              rw [readMemLE_writeMemLE_other_w64 hNT, readMemLE_writeMemLE_other_w64 hNT]
              exact hCompat
            dsimp only at hmem
            by_cases hcond : (OpWidth.w64 == OpWidth.w64 && (abs.regTaint src == Taint.pub) &&
                              ((if abs.regTaint src == Taint.pub then abs.regPtr src else PtrOrigin.unknown) != PtrOrigin.unknown)) = true
            · simp only [hcond, ↓reduceIte] at hmem
              simp only [Bool.and_eq_true, beq_iff_eq] at hcond
              rcases List.mem_cons.mp hmem with hhead | htail
              · injection hhead with hOffEq hPEq
                subst hOffEq; subst hPEq
                refine ⟨hSafe, ?_⟩
                simp only [hcond.1.2]
                rw [← hSp2', readMemLE_writeMemLE_same_w64, readMemLE_writeMemLE_same_w64]
                exact hc.regPtrOk src
              · exact hdisj (o, p) htail
            · simp only [hcond, Bool.false_eq_true, ↓reduceIte] at hmem
              exact hdisj (o, p) hmem
          objPtrSlotsOk := fun id o hmem i hi => by
            simp only [setReg] at hmem
            have ⟨hHeap, hmEq⟩ := hc.objPtrSlotsOk id o hmem i hi
            rcases hHeap with ⟨o2, h0, hlt, hEq2⟩
            have hNT : ∀ j, j < OpWidth.w64.byteSize → L.heapBase id + BitVec.ofInt 64 (o + Int.ofNat i) ≠ (s₂.regs .rsp - 8#64) + BitVec.ofNat 64 j := by
              intro j hj
              have hIn := hSafe j hj
              have hStep : (s₂.regs .rsp - 8#64) + BitVec.ofNat 64 j =
                           L.sp0 + BitVec.ofInt 64 (off - 8 + Int.ofNat j) := by
                rw [hSp2', ofInt_add, ofInt_ofNat, BitVec.add_assoc]
              rw [hStep, hEq2]
              exact (L.stackHeapDisjoint id (off - 8 + Int.ofNat j) o2 hIn.1 hIn.2 h0 hlt).symm
            exact ⟨⟨o2, h0, hlt, hEq2⟩,
                   by dsimp only; rw [writeMemLE_other (w := .w64) hNT, writeMemLE_other (w := .w64) hNT]; exact hmEq⟩
          stackWipeOk := fun _ h => by simp at h
        }
      | heapObj _ _ | globalPtr | unknown =>
        have hSrcPub : abs.regTaint src = .pub := by
          cases ht : abs.regTaint src <;> simp_all
        have hSrcEq := hc.regEq src hSrcPub
        refine {
          pcEq := rfl
          haltedEq := rfl
          regEq := fun r hpub => by
            simp only [setReg] at hpub ⊢
            by_cases hr : r = .rsp
            · subst hr; simp [writeRegW]
            · have hb : (r == .rsp) = false := beq_false_of_ne hr
              simp only [hb, Bool.false_eq_true, ↓reduceIte] at hpub
              rw [writeRegW_other hr, writeRegW_other hr]; exact hc.regEq r hpub
          regPtrOk := fun r => by
            simp only [setReg]
            by_cases hr : r = .rsp
            · subst hr; simp [ptrCompat]
            · have hb : (r == .rsp) = false := beq_false_of_ne hr
              simp only [hb, Bool.false_eq_true, ↓reduceIte]
              rw [writeRegW_other hr, writeRegW_other hr]; exact hc.regPtrOk r
          regZeroOk := fun r hz => by
            simp only [setReg] at hz ⊢
            by_cases hr : r = .rsp
            · subst hr; simp at hz
            · have hb : (r == .rsp) = false := beq_false_of_ne hr
              simp only [hb, Bool.false_eq_true, ↓reduceIte] at hz
              rw [writeRegW_other hr, writeRegW_other hr]; exact hc.regZeroOk r hz
          flagsEq := hc.flagsEq
          cfEq := hc.cfEq
          memLowEq := fun a hNotSec hNotHeap => by
            dsimp only; rw [hSrcEq]
            exact writeMemLE_eq_of_mem_eq (hc.memLowEq a hNotSec hNotHeap)
          heapWipedOk := fun _ _ h => by simp at h
          stackWipedOk := fun _ h => by simp at h
          stackPtrsOk := fun _ _ h => by simp at h
          objPtrSlotsOk := fun _ _ h => by simp at h
          stackWipeOk := fun _ h => by simp at h
        }
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | pushM addr =>
    simp only [checkInstr, hins, empty_append_iff] at hCheck
    have hpub := memAddrRegsPublic_of_check hCheck.1.1
    have hSpPub : abs.regTaint .rsp = .pub := by
      cases h : abs.regTaint .rsp <;> simp_all
    have hea := evalMemAddr_eq (npc := di.nextPc) hc hpub
    have hSpEq : s₁.regs .rsp = s₂.regs .rsp := hc.regEq .rsp hSpPub
    simp only [StepRegionSafe, hins] at hSafe
    have hAddrSafe := hSafe.1
    have hRspSafe := hSafe.2
    let v1 := readMemLE s₁.mem (evalMemAddr s₂.regs di.nextPc addr) .w64
    let v2 := readMemLE s₂.mem (evalMemAddr s₂.regs di.nextPc addr) .w64
    have hValEq : loadMemTaint abs addr .w64 = .pub → v1 = v2 :=
      fun hlt => loadMemLE_eq_of_pub hc hWin hpub hAddrSafe hlt
    have hValPtr : loadMemTaint abs addr .w64 = .pub →
        ptrCompat L (match resolveMemAddr abs addr with | .spOff aoff => lookupStackPtr abs.stackPtrs aoff | _ => .unknown) v1 v2 := by
      intro _
      cases hr : resolveMemAddr abs addr with
      | spOff aoff =>
        have hres := evalMemAddr_resolve (npc := di.nextPc) (ma := addr) hc
        rw [hr] at hres; simp only [ptrCompat] at hres
        have hC := lookupStackPtr_compat hc aoff
        rw [← hres.1, hea] at hC
        exact hC
      | heapObj _ _ | globalPtr | unknown => trivial
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hea, hSpEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      cases hspP : abs.regPtr .rsp with
      | spOff off =>
        simp only [hspP] at hRspSafe
        have hspOk := hc.regPtrOk .rsp
        rw [hspP] at hspOk; simp only [ptrCompat] at hspOk
        have hSp2' : s₂.regs .rsp - 8#64 = L.sp0 + BitVec.ofInt 64 (off - 8) := by
          rw [hspOk.2, ofInt_sub, bv_add_sub_assoc]; rfl
        refine {
          pcEq := rfl
          haltedEq := rfl
          regEq := fun r hpub' => by
            simp only [setReg] at hpub' ⊢
            by_cases hr : r = .rsp
            · subst hr; simp [writeRegW]
            · have hb : (r == .rsp) = false := beq_false_of_ne hr
              simp only [hb, Bool.false_eq_true, ↓reduceIte] at hpub'
              rw [writeRegW_other hr, writeRegW_other hr]; exact hc.regEq r hpub'
          regPtrOk := fun r => by
            simp only [setReg]
            by_cases hr : r = .rsp
            · subst hr; simp [hSpPub, writeRegW, ptrCompat, hSp2']
            · have hb : (r == .rsp) = false := beq_false_of_ne hr
              simp only [hb, Bool.false_eq_true, ↓reduceIte]
              rw [writeRegW_other hr, writeRegW_other hr]; exact hc.regPtrOk r
          regZeroOk := fun r hz => by
            simp only [setReg] at hz ⊢
            by_cases hr : r = .rsp
            · subst hr; simp at hz
            · have hb : (r == .rsp) = false := beq_false_of_ne hr
              simp only [hb, Bool.false_eq_true, ↓reduceIte] at hz
              rw [writeRegW_other hr, writeRegW_other hr]; exact hc.regZeroOk r hz
          flagsEq := hc.flagsEq
          cfEq := hc.cfEq
          memLowEq := fun a hNotSec hNotHeap => by
            cases hvt : loadMemTaint abs addr .w64 with
            | pub =>
              have hv : readMemLE s₁.mem (evalMemAddr s₂.regs di.nextPc addr) .w64 =
                        readMemLE s₂.mem (evalMemAddr s₂.regs di.nextPc addr) .w64 := hValEq hvt
              dsimp only; rw [hv]
              by_cases hIn : ∃ i, i < OpWidth.w64.byteSize ∧ a = (s₂.regs .rsp - 8#64) + BitVec.ofNat 64 i
              · exact writeMemLE_eq_in_range (w := .w64) hIn
              · apply writeMemLE_eq_of_mem_eq
                apply hc.memLowEq a _ hNotHeap
                rintro ⟨o, hoMem, rfl⟩
                apply hNotSec
                refine ⟨o, ?_, rfl⟩
                simp only [setReg, updateStackBytes, hvt, List.mem_filter, Bool.not_eq_true']
                refine ⟨hoMem, ?_⟩
                cases hcon : (byteRange (off - 8) OpWidth.w64.byteSize).contains o with
                | false => rfl
                | true =>
                  rcases mem_byteRange.mp (List.contains_iff_mem.mp hcon) with ⟨i, hi, rfl⟩
                  exfalso; apply hIn
                  refine ⟨i, hi, ?_⟩
                  rw [hSp2', ofInt_add, ofInt_ofNat, BitVec.add_assoc]
            | sec =>
              have hNT2 : ∀ i, i < OpWidth.w64.byteSize → a ≠ (s₂.regs .rsp - 8#64) + BitVec.ofNat 64 i := by
                intro i hi hEq
                apply hNotSec
                refine ⟨(off - 8) + Int.ofNat i, ?_, ?_⟩
                · simp only [setReg, updateStackBytes, hvt, mem_dedupList, List.mem_append]
                  right; exact mem_byteRange.mpr ⟨i, hi, rfl⟩
                · rw [hEq, hSp2', ofInt_add, ofInt_ofNat, BitVec.add_assoc]
              dsimp only
              rw [writeMemLE_other (w := .w64) hNT2, writeMemLE_other (w := .w64) hNT2]
              apply hc.memLowEq a _ hNotHeap
              rintro ⟨o, hoMem, rfl⟩
              apply hNotSec
              refine ⟨o, ?_, rfl⟩
              simp only [setReg, updateStackBytes, hvt, mem_dedupList, List.mem_append]
              left; exact hoMem
          heapWipedOk := fun id o hmem => by
            simp only [setReg] at hmem
            have ⟨hHeap, hm1, hm2⟩ := hc.heapWipedOk id o hmem
            rcases hHeap with ⟨o2, h0, hlt, hEq2⟩
            have hNT : ∀ i, i < OpWidth.w64.byteSize → L.heapBase id + BitVec.ofInt 64 o ≠ (s₂.regs .rsp - 8#64) + BitVec.ofNat 64 i := by
              intro i hi
              have hIn := hRspSafe i hi
              have hStep : (s₂.regs .rsp - 8#64) + BitVec.ofNat 64 i =
                           L.sp0 + BitVec.ofInt 64 (off - 8 + Int.ofNat i) := by
                rw [hSp2', ofInt_add, ofInt_ofNat, BitVec.add_assoc]
              rw [hStep, hEq2]
              exact (L.stackHeapDisjoint id (off - 8 + Int.ofNat i) o2 hIn.1 hIn.2 h0 hlt).symm
            exact ⟨⟨o2, h0, hlt, hEq2⟩,
                    by dsimp only; rw [writeMemLE_other (w := .w64) hNT]; exact hm1,
                    by dsimp only; rw [writeMemLE_other (w := .w64) hNT]; exact hm2⟩
          stackWipedOk := fun o hmem => by
            simp only [setReg, updateWipedStack, Bool.false_eq_true, ↓reduceIte, List.mem_filter, Bool.not_eq_true'] at hmem
            rcases hmem with ⟨hOld, hNotCon⟩
            have ⟨hInOff, hm1, hm2⟩ := hc.stackWipedOk o hOld
            have hNT : ∀ i, i < OpWidth.w64.byteSize → L.sp0 + BitVec.ofInt 64 o ≠ (s₂.regs .rsp - 8#64) + BitVec.ofNat 64 i := by
              intro i hi hEq
              have hInI := hRspSafe i hi
              have hStep : (s₂.regs .rsp - 8#64) + BitVec.ofNat 64 i =
                           L.sp0 + BitVec.ofInt 64 (off - 8 + Int.ofNat i) := by
                rw [hSp2', ofInt_add, ofInt_ofNat, BitVec.add_assoc]
              rw [hStep] at hEq
              have hOffEq := L.stackInj o (off - 8 + Int.ofNat i) hInOff.1 hInOff.2 hInI.1 hInI.2 hEq
              have hInRng : o ∈ byteRange (off - 8) OpWidth.w64.byteSize := mem_byteRange.mpr ⟨i, hi, hOffEq⟩
              rw [List.contains_iff_mem.mpr hInRng] at hNotCon
              contradiction
            exact ⟨hInOff,
                   by dsimp only; rw [writeMemLE_other (w := .w64) hNT]; exact hm1,
                   by dsimp only; rw [writeMemLE_other (w := .w64) hNT]; exact hm2⟩
          stackPtrsOk := fun o p hmem => by
            simp only [setReg] at hmem
            unfold updateStackPtrs at hmem
            have hdisj : ∀ (old : Int × PtrOrigin),
                old ∈ abs.stackPtrs.filter (fun (oo, _) => oo + 8 ≤ off - 8 || (off - 8) + Int.ofNat OpWidth.w64.byteSize ≤ oo) →
                (∀ i, i < 8 → L.inStackOff (old.1 + Int.ofNat i)) ∧
                ptrCompat L old.2
                  (readMemLE (writeMemLE s₁.mem (s₂.regs .rsp - 8#64) .w64 v1) (L.sp0 + BitVec.ofInt 64 old.1) .w64)
                  (readMemLE (writeMemLE s₂.mem (s₂.regs .rsp - 8#64) .w64 v2) (L.sp0 + BitVec.ofInt 64 old.1) .w64) := by
              rintro ⟨oo, op⟩ hfm
              simp only [List.mem_filter, Bool.or_eq_true, decide_eq_true_eq] at hfm
              rcases hfm with ⟨hOld, hSep⟩
              have ⟨hIn, hCompat⟩ := hc.stackPtrsOk oo op hOld
              have hNT : ∀ i, i < 8 → ∀ j, j < OpWidth.w64.byteSize →
                  (L.sp0 + BitVec.ofInt 64 oo) + BitVec.ofNat 64 i ≠
                  (s₂.regs .rsp - 8#64) + BitVec.ofNat 64 j := by
                intro i hi j hj hEq
                have hInI := hIn i hi
                have hInJ := hRspSafe j hj
                have hL : (L.sp0 + BitVec.ofInt 64 oo) + BitVec.ofNat 64 i =
                          L.sp0 + BitVec.ofInt 64 (oo + Int.ofNat i) := by
                  rw [ofInt_add, ofInt_ofNat, BitVec.add_assoc]
                have hR : (s₂.regs .rsp - 8#64) + BitVec.ofNat 64 j =
                          L.sp0 + BitVec.ofInt 64 (off - 8 + Int.ofNat j) := by
                  rw [hSp2', ofInt_add, ofInt_ofNat, BitVec.add_assoc]
                rw [hL, hR] at hEq
                have hEqO := L.stackInj _ _ hInI.1 hInI.2 hInJ.1 hInJ.2 hEq
                simp only [OpWidth.byteSize, Int.ofNat_eq_natCast] at hSep hEqO hi hj
                omega
              refine ⟨hIn, ?_⟩
              rw [readMemLE_writeMemLE_other_w64 hNT, readMemLE_writeMemLE_other_w64 hNT]
              exact hCompat
            cases hvt : loadMemTaint abs addr OpWidth.w64 with
            | sec =>
              simp only [hvt, show (Taint.sec == Taint.pub) = false from rfl, Bool.and_false,
                         Bool.false_and, Bool.false_eq_true, ↓reduceIte] at hmem
              exact hdisj (o, p) hmem
            | pub =>
              simp only [hvt, beq_self_eq_true, Bool.and_true, Bool.true_and, ↓reduceIte] at hmem
              cases hr : resolveMemAddr abs addr with
              | spOff aoff =>
                simp only [hr] at hmem
                by_cases hne : (lookupStackPtr abs.stackPtrs aoff != PtrOrigin.unknown) = true
                · simp only [hne, ↓reduceIte] at hmem
                  rcases List.mem_cons.mp hmem with hhead | htail
                  · injection hhead with hOffEq hPEq
                    subst hOffEq; subst hPEq
                    refine ⟨hRspSafe, ?_⟩
                    rw [← hSp2', readMemLE_writeMemLE_same_w64, readMemLE_writeMemLE_same_w64]
                    have := hValPtr hvt; simpa [hr] using this
                  · exact hdisj (o, p) htail
                · simp only [hne, Bool.false_eq_true, ↓reduceIte] at hmem
                  exact hdisj (o, p) hmem
              | heapObj id ho =>
                cases ho with
                | none =>
                  simp only [hr, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte] at hmem
                  exact hdisj (o, p) hmem
                | some aoff =>
                  simp only [hr] at hmem
                  by_cases hcon : abs.objPtrSlots.contains (id, aoff) = true
                  · simp only [hcon, ↓reduceIte, bne_iff_ne, ne_eq, reduceCtorEq, not_false_eq_true] at hmem
                    rcases List.mem_cons.mp hmem with hhead | htail
                    · injection hhead with hOffEq hPEq
                      subst hOffEq; subst hPEq
                      refine ⟨hRspSafe, ?_⟩
                      rw [← hSp2', readMemLE_writeMemLE_same_w64, readMemLE_writeMemLE_same_w64]
                      exact hValEq hvt
                    · exact hdisj (o, p) htail
                  · simp only [hcon, Bool.false_eq_true, ↓reduceIte, bne_self_eq_false] at hmem
                    exact hdisj (o, p) hmem
              | globalPtr | unknown =>
                simp only [hr, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte] at hmem
                exact hdisj (o, p) hmem
          objPtrSlotsOk := fun id o hmem i hi => by
            simp only [setReg] at hmem
            have ⟨hHeap, hmEq⟩ := hc.objPtrSlotsOk id o hmem i hi
            rcases hHeap with ⟨o2, h0, hlt, hEq2⟩
            have hNT : ∀ j, j < OpWidth.w64.byteSize → L.heapBase id + BitVec.ofInt 64 (o + Int.ofNat i) ≠ (s₂.regs .rsp - 8#64) + BitVec.ofNat 64 j := by
              intro j hj
              have hIn := hRspSafe j hj
              have hStep : (s₂.regs .rsp - 8#64) + BitVec.ofNat 64 j =
                           L.sp0 + BitVec.ofInt 64 (off - 8 + Int.ofNat j) := by
                rw [hSp2', ofInt_add, ofInt_ofNat, BitVec.add_assoc]
              rw [hStep, hEq2]
              exact (L.stackHeapDisjoint id (off - 8 + Int.ofNat j) o2 hIn.1 hIn.2 h0 hlt).symm
            exact ⟨⟨o2, h0, hlt, hEq2⟩,
                   by dsimp only; rw [writeMemLE_other (w := .w64) hNT, writeMemLE_other (w := .w64) hNT]; exact hmEq⟩
          stackWipeOk := fun _ h => by simp at h
        }
      | heapObj _ _ | globalPtr | unknown =>
        have hValPub : loadMemTaint abs addr .w64 = .pub := by
          cases ht : loadMemTaint abs addr .w64 <;> simp_all
        have hVEq := hValEq hValPub
        refine {
          pcEq := rfl
          haltedEq := rfl
          regEq := fun r hpub' => by
            simp only [setReg] at hpub' ⊢
            by_cases hr : r = .rsp
            · subst hr; simp [writeRegW]
            · have hb : (r == .rsp) = false := beq_false_of_ne hr
              simp only [hb, Bool.false_eq_true, ↓reduceIte] at hpub'
              rw [writeRegW_other hr, writeRegW_other hr]; exact hc.regEq r hpub'
          regPtrOk := fun r => by
            simp only [setReg]
            by_cases hr : r = .rsp
            · subst hr; simp [ptrCompat]
            · have hb : (r == .rsp) = false := beq_false_of_ne hr
              simp only [hb, Bool.false_eq_true, ↓reduceIte]
              rw [writeRegW_other hr, writeRegW_other hr]; exact hc.regPtrOk r
          regZeroOk := fun r hz => by
            simp only [setReg] at hz ⊢
            by_cases hr : r = .rsp
            · subst hr; simp at hz
            · have hb : (r == .rsp) = false := beq_false_of_ne hr
              simp only [hb, Bool.false_eq_true, ↓reduceIte] at hz
              rw [writeRegW_other hr, writeRegW_other hr]; exact hc.regZeroOk r hz
          flagsEq := hc.flagsEq
          cfEq := hc.cfEq
          memLowEq := fun a hNotSec hNotHeap => by
            have hVEq' : readMemLE s₁.mem (evalMemAddr s₂.regs di.nextPc addr) .w64 =
                         readMemLE s₂.mem (evalMemAddr s₂.regs di.nextPc addr) .w64 := hValEq hValPub
            dsimp only; rw [hVEq']
            exact writeMemLE_eq_of_mem_eq (hc.memLowEq a hNotSec hNotHeap)
          heapWipedOk := fun _ _ h => by simp at h
          stackWipedOk := fun _ h => by simp at h
          stackPtrsOk := fun _ _ h => by simp at h
          objPtrSlotsOk := fun _ _ h => by simp at h
          stackWipeOk := fun _ h => by simp at h
        }
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | pop dst =>
    simp only [checkInstr, hins] at hCheck
    have hSpPub : abs.regTaint .rsp = .pub := by
      cases h : abs.regTaint .rsp <;> simp_all
    have hSpEq : s₁.regs .rsp = s₂.regs .rsp := hc.regEq .rsp hSpPub
    simp only [StepRegionSafe, hins] at hSafe
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hSpEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      have hPopVal :
          (match abs.regPtr .rsp with | .spOff off => stackBytesTaint abs off .w64 | _ => .sec) = .pub →
          readMemLE s₁.mem (s₂.regs .rsp) .w64 = readMemLE s₂.mem (s₂.regs .rsp) .w64 := by
        intro hpub
        cases hspP : abs.regPtr .rsp with
        | spOff off =>
          simp only [hspP] at hpub hSafe
          have hspOk := hc.regPtrOk .rsp; rw [hspP] at hspOk; simp only [ptrCompat] at hspOk
          have hNoneSec : (byteRange off OpWidth.w64.byteSize).any (fun o => abs.secStackBytes.contains o) = false := by
            unfold stackBytesTaint at hpub
            cases h : (byteRange off OpWidth.w64.byteSize).any (fun o => abs.secStackBytes.contains o) with
            | false => rfl
            | true => rw [h] at hpub; exact Taint.noConfusion hpub
          apply readMemLE_eq
          intro i hi
          have hIn := hSafe i hi
          have hAddr : s₂.regs .rsp + BitVec.ofNat 64 i = L.sp0 + BitVec.ofInt 64 (off + Int.ofNat i) := by
            rw [hspOk.2, ofInt_add, ofInt_ofNat, BitVec.add_assoc]
          apply hc.memLowEq
          · rintro ⟨o, hoMem, hoEq⟩
            rw [hAddr] at hoEq
            have hoIn := stackOffInWindow_to_inStackOff L (List.all_eq_true.mp hWin o hoMem)
            have hoEqOff := L.stackInj (off + Int.ofNat i) o hIn.1 hIn.2 hoIn.1 hoIn.2 hoEq
            have hAny := List.any_eq_true.mpr ⟨o, mem_byteRange.mpr ⟨i, hi, hoEqOff.symm⟩,
                                                List.contains_iff_mem.mpr hoMem⟩
            rw [hAny] at hNoneSec; contradiction
          · rintro ⟨id, ho, h0, hltH, hEqH⟩
            rw [hAddr] at hEqH
            exact L.stackHeapDisjoint id (off + Int.ofNat i) ho hIn.1 hIn.2 h0 hltH hEqH
        | heapObj _ _ => simp [hspP] at hpub
        | globalPtr => simp [hspP] at hpub
        | unknown => simp [hspP] at hpub
      refine {
        pcEq := rfl
        haltedEq := rfl
        regEq := fun r hpub => by
          simp only [setReg] at hpub ⊢
          by_cases hrd : r = dst
          · subst hrd
            simp only [beq_self_eq_true, ↓reduceIte] at hpub
            simp [writeRegW, hPopVal hpub]
          · have hbd : (r == dst) = false := beq_false_of_ne hrd
            simp only [hbd, Bool.false_eq_true, ↓reduceIte] at hpub
            rw [writeRegW_other hrd, writeRegW_other hrd]
            by_cases hrs : r = .rsp
            · subst hrs; simp [writeRegW]
            · have hbs : (r == .rsp) = false := beq_false_of_ne hrs
              simp only [hbs, Bool.false_eq_true, ↓reduceIte] at hpub
              rw [writeRegW_other hrs, writeRegW_other hrs]; exact hc.regEq r hpub
        regPtrOk := fun r => by
          simp only [setReg]
          by_cases hrd : r = dst
          · subst hrd
            simp only [beq_self_eq_true, ↓reduceIte, writeRegW_same_64]
            cases hspP : abs.regPtr .rsp with
            | spOff off =>
              by_cases hs : (stackBytesTaint abs off .w64 == .pub) = true
              · simp only [hs, ↓reduceIte]
                have hspOk := hc.regPtrOk .rsp; rw [hspP] at hspOk; simp only [ptrCompat] at hspOk
                have hC := lookupStackPtr_compat hc off
                rw [← hspOk.1, hSpEq] at hC
                exact hC
              · simp only [hs, Bool.false_eq_true, ↓reduceIte]; trivial
            | heapObj _ _ | globalPtr | unknown => simp [ptrCompat]
          · have hbd : (r == dst) = false := beq_false_of_ne hrd
            simp only [hbd, Bool.false_eq_true, ↓reduceIte]
            rw [writeRegW_other hrd, writeRegW_other hrd]
            by_cases hrs : r = .rsp
            · subst hrs
              simp only [beq_self_eq_true, hSpPub, ↓reduceIte, writeRegW_same_64]
              cases hspP : abs.regPtr .rsp with
              | spOff off =>
                have hspOk := hc.regPtrOk .rsp; rw [hspP] at hspOk; simp only [ptrCompat] at hspOk ⊢
                rw [hspOk.2, ofInt_add, BitVec.add_assoc]; exact ⟨rfl, rfl⟩
              | heapObj _ _ | globalPtr | unknown => simp [ptrCompat]
            · have hbs : (r == .rsp) = false := beq_false_of_ne hrs
              simp only [hbs, Bool.false_eq_true, ↓reduceIte]
              rw [writeRegW_other hrs, writeRegW_other hrs]; exact hc.regPtrOk r
        regZeroOk := fun r hz => by
          simp only [setReg] at hz ⊢
          by_cases hrd : r = dst
          · subst hrd; simp at hz
          · have hbd : (r == dst) = false := beq_false_of_ne hrd
            simp only [hbd, Bool.false_eq_true, ↓reduceIte] at hz
            rw [writeRegW_other hrd, writeRegW_other hrd]
            by_cases hrs : r = .rsp
            · subst hrs; simp at hz
            · have hbs : (r == .rsp) = false := beq_false_of_ne hrs
              simp only [hbs, Bool.false_eq_true, ↓reduceIte] at hz
              rw [writeRegW_other hrs, writeRegW_other hrs]; exact hc.regZeroOk r hz
        flagsEq := hc.flagsEq
        cfEq := hc.cfEq
        memLowEq := hc.memLowEq
        heapWipedOk := hc.heapWipedOk
        stackWipedOk := hc.stackWipedOk
        stackPtrsOk := hc.stackPtrsOk
        objPtrSlotsOk := hc.objPtrSlotsOk
        stackWipeOk := fun sw hsw => by
          simp only [setReg] at hsw
          cases hcur : abs.stackWipe with
          | none => simp [killWipeOnReg, hcur] at hsw
          | some s =>
            simp only [killWipeOnReg, hcur] at hsw
            cases hsp : (s.ptrReg == .rsp) with
            | true => simp [hsp] at hsw
            | false =>
              simp only [hsp, Bool.false_eq_true, ↓reduceIte] at hsw
              cases hdst : (s.ptrReg == dst) with
              | true => simp [hdst] at hsw
              | false =>
                simp only [hdst, Bool.false_eq_true, ↓reduceIte, Option.some.injEq] at hsw
                subst hsw
                have hne1 : s.ptrReg ≠ .rsp := fun h => by rw [beq_iff_eq.mpr h] at hsp; contradiction
                have hne2 : s.ptrReg ≠ dst := fun h => by rw [beq_iff_eq.mpr h] at hdst; contradiction
                rcases hc.stackWipeOk s hcur with ⟨k, hR1, hR2, hIn, hMem, hZf⟩
                refine ⟨k, ?_, ?_, hIn, hMem, ?_⟩
                · dsimp only; rw [writeRegW_other hne2, writeRegW_other hne1]; exact hR1
                · dsimp only; rw [writeRegW_other hne2, writeRegW_other hne1]; exact hR2
                · intro endOff hEo
                  dsimp only
                  rw [writeRegW_other hne2, writeRegW_other hne1, writeRegW_other hne2, writeRegW_other hne1]
                  exact hZf endOff hEo
      }
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | aluRR op w dst src =>
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      by_cases hself : (dst == src && (op == .xor_ || op == .sub) && w.overwritesFullReg) = true
      · simp only [hself, ↓reduceIte]
        simp only [Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq] at hself
        rcases hself with ⟨⟨rfl, hOp⟩, hwFull⟩
        have hEval1 : evalAlu op w (readRegW s₁.regs w dst) (readRegW s₁.regs w dst) s₁.flags =
                      (0#64, { cf := false, zf := true, sf := false, of_ := false }) := by
          rcases hOp with h1 | h2
          · rw [h1]; exact evalAlu_self_xor w _ _
          · rw [h2]; exact evalAlu_self_sub w _ _
        have hEval2 : evalAlu op w (readRegW s₂.regs w dst) (readRegW s₂.regs w dst) s₂.flags =
                      (0#64, { cf := false, zf := true, sf := false, of_ := false }) := by
          rcases hOp with h1 | h2
          · rw [h1]; exact evalAlu_self_xor w _ _
          · rw [h2]; exact evalAlu_self_sub w _ _
        rw [hEval1, hEval2]
        refine {
          pcEq := rfl
          haltedEq := rfl
          regEq := fun r hpub => by
            simp only [setReg] at hpub ⊢
            by_cases hr : r = dst
            · subst hr; exact writeRegW_full_eq hwFull rfl
            · have hb : (r == dst) = false := beq_false_of_ne hr
              simp only [hb, Bool.false_eq_true, ↓reduceIte] at hpub
              rw [writeRegW_other hr, writeRegW_other hr]; exact hc.regEq r hpub
          regPtrOk := fun r => by
            simp only [setReg]
            by_cases hr : r = dst
            · subst hr; simp [ptrCompat]
            · have hb : (r == dst) = false := beq_false_of_ne hr
              simp only [hb, Bool.false_eq_true, ↓reduceIte]
              rw [writeRegW_other hr, writeRegW_other hr]; exact hc.regPtrOk r
          regZeroOk := fun r hz => by
            simp only [setReg] at hz ⊢
            by_cases hr : r = dst
            · subst hr
              rw [writeRegW_same_full hwFull, writeRegW_same_full hwFull]
              simp
            · have hb : (r == dst) = false := beq_false_of_ne hr
              simp only [hb, Bool.false_eq_true, ↓reduceIte] at hz
              rw [writeRegW_other hr, writeRegW_other hr]; exact hc.regZeroOk r hz
          flagsEq := fun _ => rfl
          cfEq := fun _ => rfl
          memLowEq := hc.memLowEq
          heapWipedOk := hc.heapWipedOk
          stackWipedOk := hc.stackWipedOk
          stackPtrsOk := hc.stackPtrsOk
          objPtrSlotsOk := hc.objPtrSlotsOk
          stackWipeOk := stackWipeCompat_killReg_clearCmp hc
        }
      · have hselfF : (dst == src && (op == .xor_ || op == .sub) && w.overwritesFullReg) = false :=
          Bool.eq_false_iff.mpr hself
        simp only [hselfF, Bool.false_eq_true, ↓reduceIte]
        have hEqAlu :
            Taint.join (abs.regTaint dst) (Taint.join (abs.regTaint src) (if op.readsCarry then abs.flagsTaint else .pub)) = .pub →
            evalAlu op w (readRegW s₁.regs w dst) (readRegW s₁.regs w src) s₁.flags =
            evalAlu op w (readRegW s₂.regs w dst) (readRegW s₂.regs w src) s₂.flags := by
          intro hpub
          simp only [taint_join_eq_pub] at hpub
          rcases hpub with ⟨hd, hs, hcf⟩
          exact evalAlu_eq_of_eq (readRegW_eq (hc.regEq dst hd)) (readRegW_eq (hc.regEq src hs))
            (fun hrc => by simp [hrc] at hcf; exact hc.flagsEq hcf)
        exact relCompat_updateRegs hc
          (fun hpub => congrArg Prod.fst (hEqAlu hpub))
          (fun hw64 hpub => by
            subst hw64
            simp only [writeRegTaint, OpWidth.overwritesFullReg, ↓reduceIte] at hpub
            have hres := congrArg Prod.fst (hEqAlu hpub)
            cases op <;> simp [hpub, ptrCompat]
            cases abs.regPtr dst <;> cases abs.regPtr src <;> simp [hres])
          (fun _ _ hz => by contradiction)
          (fun hpub => congrArg Prod.snd (hEqAlu hpub))
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | aluRI op w dst imm =>
    simp only [StepRegionSafe, hins] at hSafe
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      by_cases handZ : (op == .and_ && (imm &&& widthMask w) == 0#64 && w.overwritesFullReg) = true
      · simp only [handZ, ↓reduceIte]
        simp only [Bool.and_eq_true, beq_iff_eq] at handZ
        rcases handZ with ⟨⟨hOp, hiz⟩, hwFull⟩
        rw [hOp, evalAlu_and_zero w _ imm hiz _, evalAlu_and_zero w _ imm hiz _]
        refine {
          pcEq := rfl
          haltedEq := rfl
          regEq := fun r hpub => by
            simp only [setReg] at hpub ⊢
            by_cases hr : r = dst
            · subst hr; exact writeRegW_full_eq hwFull rfl
            · have hb : (r == dst) = false := beq_false_of_ne hr
              simp only [hb, Bool.false_eq_true, ↓reduceIte] at hpub
              rw [writeRegW_other hr, writeRegW_other hr]; exact hc.regEq r hpub
          regPtrOk := fun r => by
            simp only [setReg]
            by_cases hr : r = dst
            · subst hr; simp [ptrCompat]
            · have hb : (r == dst) = false := beq_false_of_ne hr
              simp only [hb, Bool.false_eq_true, ↓reduceIte]
              rw [writeRegW_other hr, writeRegW_other hr]; exact hc.regPtrOk r
          regZeroOk := fun r hz => by
            simp only [setReg] at hz ⊢
            by_cases hr : r = dst
            · subst hr
              rw [writeRegW_same_full hwFull, writeRegW_same_full hwFull]; simp
            · have hb : (r == dst) = false := beq_false_of_ne hr
              simp only [hb, Bool.false_eq_true, ↓reduceIte] at hz
              rw [writeRegW_other hr, writeRegW_other hr]; exact hc.regZeroOk r hz
          flagsEq := fun _ => rfl
          cfEq := fun _ => rfl
          memLowEq := hc.memLowEq
          heapWipedOk := hc.heapWipedOk
          stackWipedOk := hc.stackWipedOk
          stackPtrsOk := hc.stackPtrsOk
          objPtrSlotsOk := hc.objPtrSlotsOk
          stackWipeOk := stackWipeCompat_killReg_clearCmp hc
        }
      · have handZF : (op == .and_ && (imm &&& widthMask w) == 0#64 && w.overwritesFullReg) = false :=
          Bool.eq_false_iff.mpr handZ
        simp only [handZF, Bool.false_eq_true, ↓reduceIte]
        have hEqAlu :
            Taint.join (abs.regTaint dst) (if op.readsCarry then abs.flagsTaint else .pub) = .pub →
            evalAlu op w (readRegW s₁.regs w dst) imm s₁.flags =
            evalAlu op w (readRegW s₂.regs w dst) imm s₂.flags := by
          intro hpub
          simp only [taint_join_eq_pub] at hpub
          exact evalAlu_eq_of_eq (readRegW_eq (hc.regEq dst hpub.1)) rfl
            (fun hrc => by simp [hrc] at hpub; exact hc.flagsEq hpub.2)
        exact relCompat_updateRegs_full hc
          (fun hpub => congrArg Prod.fst (hEqAlu hpub))
          (fun hw64 hpub => by
            subst hw64
            simp only [writeRegTaint, OpWidth.overwritesFullReg, ↓reduceIte] at hpub
            have hmask : ∀ x : BitVec 64, x &&& widthMask .w64 = x := fun x => by
              have : widthMask .w64 = BitVec.allOnes 64 := rfl
              rw [this, BitVec.and_allOnes]
            have hpOk := hc.regPtrOk dst
            simp only [beq_self_eq_true, hpub, Bool.and_self, ↓reduceIte]
            cases op with
            | add =>
              cases hdp : abs.regPtr dst with
              | spOff off =>
                rw [hdp] at hpOk; simp only [ptrCompat, evalAlu, readRegW, hmask] at hpOk ⊢
                rw [hpOk.1, hpOk.2, ofInt_add, ofInt_toInt, BitVec.add_assoc]; exact ⟨rfl, rfl⟩
              | heapObj id o =>
                rw [hdp] at hpOk
                cases o with
                | none =>
                  simp only [ptrCompat, evalAlu, readRegW, hmask] at hpOk ⊢
                  rw [hpOk]
                | some off =>
                  simp only [ptrCompat, evalAlu, readRegW, hmask] at hpOk ⊢
                  rw [hpOk.1, hpOk.2, ofInt_add, ofInt_toInt, BitVec.add_assoc]; exact ⟨rfl, rfl⟩
              | globalPtr | unknown => simp [ptrCompat]
            | sub =>
              cases hdp : abs.regPtr dst with
              | spOff off =>
                rw [hdp] at hpOk; simp only [ptrCompat, evalAlu, readRegW, hmask] at hpOk ⊢
                rw [hpOk.1, hpOk.2, ofInt_sub, ofInt_toInt, bv_add_sub_assoc]; exact ⟨rfl, rfl⟩
              | heapObj id o =>
                rw [hdp] at hpOk
                cases o with
                | none =>
                  simp only [ptrCompat, evalAlu, readRegW, hmask] at hpOk ⊢
                  rw [hpOk]
                | some off =>
                  simp only [ptrCompat, evalAlu, readRegW, hmask] at hpOk ⊢
                  rw [hpOk.1, hpOk.2, ofInt_sub, ofInt_toInt, bv_add_sub_assoc]; exact ⟨rfl, rfl⟩
              | globalPtr | unknown => simp [ptrCompat]
            | adc | sbb | and_ | or_ | xor_ =>
              cases abs.regPtr dst <;> simp [ptrCompat])
          (fun _ _ hz => by contradiction)
          (fun hpub => congrArg Prod.snd (hEqAlu hpub))
          (fun hpub => congrArg RFlags.cf (congrArg Prod.snd (hEqAlu hpub)))
          (fun sw' hsw' => by
            cases hcur : abs.stackWipe with
            | none => simp [hcur] at hsw'
            | some sw =>
              simp only [hcur] at hsw' hSafe
              by_cases hcond : (op == .add && w == .w64 && imm == 8#64 && sw.ptrReg == dst && sw.stepDone) = true
              · simp only [hcond, ↓reduceIte, Option.some.injEq] at hsw'
                subst hsw'
                simp only [hcond, ↓reduceIte] at hSafe
                simp only [Bool.and_eq_true, beq_iff_eq] at hcond
                rcases hcond with ⟨⟨⟨⟨hop, hw64⟩, himm⟩, hreg⟩, hStepT⟩
                subst hop; subst hw64; subst himm; subst hreg
                rcases hc.stackWipeOk sw hcur with ⟨k, hR1, hR2, hInCur, hMemPrev, _⟩
                have hmask : ∀ x : BitVec 64, x &&& widthMask .w64 = x := fun x => by
                  have : widthMask .w64 = BitVec.allOnes 64 := rfl
                  rw [this, BitVec.and_allOnes]
                have hOffNext : sw.startOff + Int.ofNat (8 * (k + 1)) = sw.startOff + Int.ofNat (8 * k) + 8 := by
                  simp only [Nat.mul_add, Nat.mul_one, Int.ofNat_eq_natCast, Int.natCast_add]; omega
                refine ⟨k + 1, ?_, ?_, ?_, ?_, fun _ h => by simp at h⟩
                · simp only [writeRegW_same_64, evalAlu, readRegW, hmask, hR1, hOffNext, ofInt_add, BitVec.add_assoc]; rfl
                · simp only [writeRegW_same_64, evalAlu, readRegW, hmask, hR2, hOffNext, ofInt_add, BitVec.add_assoc]; rfl
                · rw [hOffNext]; exact hSafe (sw.startOff + Int.ofNat (8 * k)) hR1
                · intro o hlo hhi
                  simp only [Bool.false_eq_true, ↓reduceIte, Int.add_zero] at hhi
                  rw [hOffNext] at hhi
                  exact hMemPrev o hlo (by simp [hStepT]; exact hhi)
              · simp only [hcond, Bool.false_eq_true, ↓reduceIte] at hsw'
                exact stackWipeCompat_killReg_clearCmp hc sw' hsw')
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | aluRM op w dst addr =>
    simp only [checkInstr, hins] at hCheck
    have hpub := memAddrRegsPublic_of_check hCheck
    have hea := evalMemAddr_eq (npc := di.nextPc) hc hpub
    simp only [StepRegionSafe, hins] at hSafe
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hea, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      have hEqAlu :
          Taint.join (abs.regTaint dst) (Taint.join (loadMemTaint abs addr w) (if op.readsCarry then abs.flagsTaint else .pub)) = .pub →
          evalAlu op w (readRegW s₁.regs w dst) (readMemLE s₁.mem (evalMemAddr s₂.regs di.nextPc addr) w) s₁.flags =
          evalAlu op w (readRegW s₂.regs w dst) (readMemLE s₂.mem (evalMemAddr s₂.regs di.nextPc addr) w) s₂.flags := by
        intro hp
        simp only [taint_join_eq_pub] at hp
        rcases hp with ⟨hd, hm, hcf⟩
        exact evalAlu_eq_of_eq (readRegW_eq (hc.regEq dst hd))
          (loadMemLE_eq_of_pub hc hWin hpub hSafe hm)
          (fun hrc => by simp [hrc] at hcf; exact hc.flagsEq hcf)
      exact relCompat_updateRegs hc
        (fun hp => congrArg Prod.fst (hEqAlu hp))
        (fun _ _ => trivial)
        (fun _ _ hz => by contradiction)
        (fun hp => congrArg Prod.snd (hEqAlu hp))
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | aluMR op w addr src =>
    simp only [checkInstr, hins, empty_append_iff] at hCheck
    have hpub := memAddrRegsPublic_of_check hCheck.1
    have htrk := storeTrack_of_check hCheck.2
    have hea := evalMemAddr_eq (npc := di.nextPc) hc hpub
    simp only [StepRegionSafe, hins] at hSafe
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hea, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      have hEqAlu :
          Taint.join (loadMemTaint abs addr w) (Taint.join (abs.regTaint src) (if op.readsCarry then abs.flagsTaint else .pub)) = .pub →
          evalAlu op w (readMemLE s₁.mem (evalMemAddr s₂.regs di.nextPc addr) w) (readRegW s₁.regs w src) s₁.flags =
          evalAlu op w (readMemLE s₂.mem (evalMemAddr s₂.regs di.nextPc addr) w) (readRegW s₂.regs w src) s₂.flags := by
        intro hp
        simp only [taint_join_eq_pub] at hp
        rcases hp with ⟨hm, hs, hcf⟩
        exact evalAlu_eq_of_eq (loadMemLE_eq_of_pub hc hWin hpub hSafe hm)
          (readRegW_eq (hc.regEq src hs))
          (fun hrc => by simp [hrc] at hcf; exact hc.flagsEq hcf)
      exact relCompat_storeMem hc hpub htrk hSafe
        (fun hp => congrArg Prod.fst (hEqAlu hp))
        (fun hz => by contradiction)
        (fun hp => congrArg Prod.snd (hEqAlu hp))
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | aluMI op w addr imm =>
    simp only [checkInstr, hins, empty_append_iff] at hCheck
    have hpub := memAddrRegsPublic_of_check hCheck.1
    have htrk := storeTrack_of_check hCheck.2
    have hea := evalMemAddr_eq (npc := di.nextPc) hc hpub
    simp only [StepRegionSafe, hins] at hSafe
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hea, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      have hEqAlu :
          Taint.join (loadMemTaint abs addr w) (if op.readsCarry then abs.flagsTaint else .pub) = .pub →
          evalAlu op w (readMemLE s₁.mem (evalMemAddr s₂.regs di.nextPc addr) w) imm s₁.flags =
          evalAlu op w (readMemLE s₂.mem (evalMemAddr s₂.regs di.nextPc addr) w) imm s₂.flags := by
        intro hp
        simp only [taint_join_eq_pub] at hp
        exact evalAlu_eq_of_eq (loadMemLE_eq_of_pub hc hWin hpub hSafe hp.1) rfl
          (fun hrc => by simp [hrc] at hp; exact hc.flagsEq hp.2)
      exact relCompat_storeMem hc hpub htrk hSafe
        (fun hp => congrArg Prod.fst (hEqAlu hp))
        (fun hz => by contradiction)
        (fun hp => congrArg Prod.snd (hEqAlu hp))
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | unaryR op w dst =>
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      exact relCompat_updateRegs_full hc
        (fun hd => by
          have hr := readRegW_eq (w := w) (hc.regEq dst hd)
          cases op <;> simp [evalUnary, evalAlu, hr])
        (fun _ _ => trivial)
        (fun _ _ hz => by contradiction)
        (fun hfl => by
          cases op with
          | not_ => simp [evalUnary]; exact hc.flagsEq hfl
          | neg =>
            have hr := readRegW_eq (w := w) (hc.regEq dst hfl)
            simp [evalUnary, hr]
          | inc | dec =>
            simp only [taint_join_eq_pub] at hfl
            have hr := readRegW_eq (w := w) (hc.regEq dst hfl.1)
            have hf := hc.flagsEq hfl.2
            simp [evalUnary, evalAlu, hr, hf])
        (fun hcf => by
          cases op with
          | not_ => simp [evalUnary]; exact hc.cfEq hcf
          | neg =>
            have hr := readRegW_eq (w := w) (hc.regEq dst hcf)
            simp [evalUnary, hr]
          | inc | dec =>
            simp [evalUnary]; exact hc.cfEq hcf)
        (fun sw hsw => by
          cases op with
          | not_ =>
            have hsw' : killWipeOnReg abs.stackWipe dst = some sw := by
              simp only [setRegW, setReg] at hsw
              exact hsw
            exact stackWipeCompat_killReg hc (by simp [evalUnary]) sw hsw'
          | neg | inc | dec =>
            have hsw' : clearWipeCmp (killWipeOnReg abs.stackWipe dst) = some sw := by
              simp only [setRegW, setReg] at hsw
              exact hsw
            exact stackWipeCompat_killReg_clearCmp hc sw hsw')
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | unaryM op w addr =>
    simp only [checkInstr, hins, empty_append_iff] at hCheck
    have hpub := memAddrRegsPublic_of_check hCheck.1
    have htrk := storeTrack_of_check hCheck.2
    have hea := evalMemAddr_eq (npc := di.nextPc) hc hpub
    simp only [StepRegionSafe, hins] at hSafe
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hea, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      exact relCompat_storeMem_ptr_full hc hpub htrk hSafe
        (fun hp => by
          have hm := loadMemLE_eq_of_pub hc hWin hpub hSafe hp
          cases op <;> simp [evalUnary, evalAlu, hm])
        (fun hz => by contradiction)
        (fun hfl => by
          cases op with
          | not_ => simp [evalUnary]; exact hc.flagsEq hfl
          | neg =>
            have hm := loadMemLE_eq_of_pub hc hWin hpub hSafe hfl
            simp [evalUnary, hm]
          | inc | dec =>
            simp only [taint_join_eq_pub] at hfl
            have hm := loadMemLE_eq_of_pub hc hWin hpub hSafe hfl.1
            have hf := hc.flagsEq hfl.2
            simp [evalUnary, evalAlu, hm, hf])
        (fun hcf => by
          cases op with
          | not_ => simp [evalUnary]; exact hc.cfEq hcf
          | neg =>
            have hm := loadMemLE_eq_of_pub hc hWin hpub hSafe hcf
            simp [evalUnary, hm]
          | inc | dec =>
            simp [evalUnary]; exact hc.cfEq hcf)
        .unknown (fun _ _ => trivial)
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | imulRR w dst src =>
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      exact relCompat_updateRegs_full hc
        (fun hp => by
          simp only [taint_join_eq_pub] at hp
          simp [evalImul, readRegW_eq (hc.regEq dst hp.1), readRegW_eq (hc.regEq src hp.2)])
        (fun _ _ => trivial)
        (fun _ _ hz => by contradiction)
        (fun hp => by
          simp only [taint_join_eq_pub] at hp
          simp [evalImul, hc.flagsEq hp.1, readRegW_eq (hc.regEq dst hp.2.1),
                readRegW_eq (hc.regEq src hp.2.2)])
        (fun hp => by
          simp only [taint_join_eq_pub] at hp
          simp [evalImul, readRegW_eq (hc.regEq dst hp.1), readRegW_eq (hc.regEq src hp.2)])
        (stackWipeCompat_killReg_clearCmp hc)
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | imulRM w dst addr =>
    simp only [checkInstr, hins] at hCheck
    have hpub := memAddrRegsPublic_of_check hCheck
    have hea := evalMemAddr_eq (npc := di.nextPc) hc hpub
    simp only [StepRegionSafe, hins] at hSafe
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hea, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      exact relCompat_updateRegs_full hc
        (fun hp => by
          simp only [taint_join_eq_pub] at hp
          simp [evalImul, readRegW_eq (hc.regEq dst hp.1),
                loadMemLE_eq_of_pub hc hWin hpub hSafe hp.2])
        (fun _ _ => trivial)
        (fun _ _ hz => by contradiction)
        (fun hp => by
          simp only [taint_join_eq_pub] at hp
          simp [evalImul, hc.flagsEq hp.1, readRegW_eq (hc.regEq dst hp.2.1),
                loadMemLE_eq_of_pub hc hWin hpub hSafe hp.2.2])
        (fun hp => by
          simp only [taint_join_eq_pub] at hp
          simp [evalImul, readRegW_eq (hc.regEq dst hp.1),
                loadMemLE_eq_of_pub hc hWin hpub hSafe hp.2])
        (stackWipeCompat_killReg_clearCmp hc)
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | imulRRI w dst src imm =>
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      exact relCompat_updateRegs_full hc
        (fun hp => by simp [evalImul, readRegW_eq (hc.regEq src hp)])
        (fun _ _ => trivial)
        (fun _ _ hz => by contradiction)
        (fun hp => by
          simp only [taint_join_eq_pub] at hp
          simp [evalImul, hc.flagsEq hp.1, readRegW_eq (hc.regEq src hp.2)])
        (fun hp => by simp [evalImul, readRegW_eq (hc.regEq src hp)])
        (stackWipeCompat_killReg_clearCmp hc)
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | imulRMI w dst addr imm =>
    simp only [checkInstr, hins] at hCheck
    have hpub := memAddrRegsPublic_of_check hCheck
    have hea := evalMemAddr_eq (npc := di.nextPc) hc hpub
    simp only [StepRegionSafe, hins] at hSafe
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hea, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      exact relCompat_updateRegs_full hc
        (fun hp => by simp [evalImul, loadMemLE_eq_of_pub hc hWin hpub hSafe hp])
        (fun _ _ => trivial)
        (fun _ _ hz => by contradiction)
        (fun hp => by
          simp only [taint_join_eq_pub] at hp
          simp [evalImul, hc.flagsEq hp.1, loadMemLE_eq_of_pub hc hWin hpub hSafe hp.2])
        (fun hp => by simp [evalImul, loadMemLE_eq_of_pub hc hWin hpub hSafe hp])
        (stackWipeCompat_killReg_clearCmp hc)
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | mulR w src =>
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    cases w with
    | w8 =>
      refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
      · simp only [stepAbsEdge, stepAbs, hins]
        exact relCompat_updateRegs_full hc
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            rw [readRegW_eq (hc.regEq .rax hp.1), readRegW_eq (hc.regEq src hp.2)])
          (fun _ _ => trivial)
          (fun _ _ hz => by contradiction)
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            rw [hc.flagsEq hp.1, readRegW_eq (hc.regEq .rax hp.2.1),
                readRegW_eq (hc.regEq src hp.2.2)])
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            rw [readRegW_eq (hc.regEq .rax hp.1), readRegW_eq (hc.regEq src hp.2)])
          (stackWipeCompat_killReg_clearCmp hc)
      · intro _; simp [succPcs, hins]
      · intro h; simp at h
      · intro _ h; simp at h
    | w16 =>
      refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
      · simp only [stepAbsEdge, stepAbs, hins]
        have hc1 := relCompat_updateRegs_keepFlags hc (npc := di.nextPc) (w := .w16) (r := .rax)
          (valT := Taint.join (abs.regTaint .rax) (abs.regTaint src))
          (p := .unknown) (z := false)
          (v₁ := readRegW s₁.regs .w16 .rax * readRegW s₁.regs .w16 src &&& 0xffff#64)
          (v₂ := readRegW s₂.regs .w16 .rax * readRegW s₂.regs .w16 src &&& 0xffff#64)
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            rw [readRegW_eq (hc.regEq .rax hp.1), readRegW_eq (hc.regEq src hp.2)])
          (fun _ _ => trivial)
          (fun _ _ hz => by contradiction)
        exact relCompat_updateRegs_full hc1 (w := .w16) (r := .rdx)
          (valT := Taint.join (abs.regTaint .rax) (abs.regTaint src))
          (p := .unknown) (z := false)
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            rw [readRegW_eq (hc.regEq .rax hp.1), readRegW_eq (hc.regEq src hp.2)])
          (fun _ _ => trivial)
          (fun _ _ hz => by contradiction)
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            rw [hc.flagsEq hp.1, readRegW_eq (hc.regEq .rax hp.2.1),
                readRegW_eq (hc.regEq src hp.2.2)])
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            rw [readRegW_eq (hc.regEq .rax hp.1), readRegW_eq (hc.regEq src hp.2)])
          (stackWipeCompat_killReg_clearCmp hc1)
      · intro _; simp [succPcs, hins]
      · intro h; simp at h
      · intro _ h; simp at h
    | w32 =>
      refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
      · simp only [stepAbsEdge, stepAbs, hins]
        have hc1 := relCompat_updateRegs_keepFlags hc (npc := di.nextPc) (w := .w32) (r := .rax)
          (valT := Taint.join (abs.regTaint .rax) (abs.regTaint src))
          (p := .unknown) (z := false)
          (v₁ := readRegW s₁.regs .w32 .rax * readRegW s₁.regs .w32 src &&& 0xffffffff#64)
          (v₂ := readRegW s₂.regs .w32 .rax * readRegW s₂.regs .w32 src &&& 0xffffffff#64)
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            rw [readRegW_eq (hc.regEq .rax hp.1), readRegW_eq (hc.regEq src hp.2)])
          (fun _ _ => trivial)
          (fun _ _ hz => by contradiction)
        exact relCompat_updateRegs_full hc1 (w := .w32) (r := .rdx)
          (valT := Taint.join (abs.regTaint .rax) (abs.regTaint src))
          (p := .unknown) (z := false)
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            rw [readRegW_eq (hc.regEq .rax hp.1), readRegW_eq (hc.regEq src hp.2)])
          (fun _ _ => trivial)
          (fun _ _ hz => by contradiction)
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            rw [hc.flagsEq hp.1, readRegW_eq (hc.regEq .rax hp.2.1),
                readRegW_eq (hc.regEq src hp.2.2)])
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            rw [readRegW_eq (hc.regEq .rax hp.1), readRegW_eq (hc.regEq src hp.2)])
          (stackWipeCompat_killReg_clearCmp hc1)
      · intro _; simp [succPcs, hins]
      · intro h; simp at h
      · intro _ h; simp at h
    | w64 =>
      refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
      · simp only [stepAbsEdge, stepAbs, hins]
        have hc1 := relCompat_updateRegs_keepFlags hc (npc := di.nextPc) (w := .w64) (r := .rax)
          (valT := Taint.join (abs.regTaint .rax) (abs.regTaint src))
          (p := .unknown) (z := false)
          (v₁ := ((readRegW s₁.regs .w64 .rax).zeroExtend 128 * (readRegW s₁.regs .w64 src).zeroExtend 128).truncate 64)
          (v₂ := ((readRegW s₂.regs .w64 .rax).zeroExtend 128 * (readRegW s₂.regs .w64 src).zeroExtend 128).truncate 64)
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            rw [readRegW_eq (hc.regEq .rax hp.1), readRegW_eq (hc.regEq src hp.2)])
          (fun _ _ => trivial)
          (fun _ _ hz => by contradiction)
        exact relCompat_updateRegs_full hc1 (w := .w64) (r := .rdx)
          (valT := Taint.join (abs.regTaint .rax) (abs.regTaint src))
          (p := .unknown) (z := false)
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            rw [readRegW_eq (hc.regEq .rax hp.1), readRegW_eq (hc.regEq src hp.2)])
          (fun _ _ => trivial)
          (fun _ _ hz => by contradiction)
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            rw [hc.flagsEq hp.1, readRegW_eq (hc.regEq .rax hp.2.1),
                readRegW_eq (hc.regEq src hp.2.2)])
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            rw [readRegW_eq (hc.regEq .rax hp.1), readRegW_eq (hc.regEq src hp.2)])
          (stackWipeCompat_killReg_clearCmp hc1)
      · intro _; simp [succPcs, hins]
      · intro h; simp at h
      · intro _ h; simp at h
  | bswap w dst =>
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      exact relCompat_updateRegs_keepFlags hc
        (fun hpub => by rw [readRegW_eq (hc.regEq dst hpub)])
        (fun _ _ => trivial)
        (fun _ _ hz => by
          have ⟨h1, h2⟩ := hc.regZeroOk dst hz
          have hbs : evalBswap w 0#64 = 0#64 := by cases w <;> decide
          simp [readRegW, h1, h2, hbs])
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | btRI w src bit =>
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      exact { hc with
        pcEq := rfl
        haltedEq := rfl
        flagsEq := fun hp => by
          simp only [taint_join_eq_pub] at hp
          rw [hc.flagsEq hp.1, readRegW_eq (hc.regEq src hp.2)]
        cfEq := fun hp => by
          simp only [readRegW_eq (hc.regEq src hp)]
        stackWipeOk := hc.stackWipeOk }
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | btRR w src bitReg =>
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      exact { hc with
        pcEq := rfl
        haltedEq := rfl
        flagsEq := fun hp => by
          simp only [taint_join_eq_pub] at hp
          rw [hc.flagsEq hp.1, readRegW_eq (hc.regEq src hp.2.1),
              readRegW_eq (hc.regEq bitReg hp.2.2)]
        cfEq := fun hp => by
          simp only [taint_join_eq_pub] at hp
          simp only [readRegW_eq (hc.regEq src hp.1), readRegW_eq (hc.regEq bitReg hp.2)]
        stackWipeOk := hc.stackWipeOk }
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | shiftR op w dst cnt =>
    simp only [checkInstr, hins] at hCheck
    cases cnt with
    | imm n =>
      simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
      refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
      · simp only [stepAbsEdge, stepAbs, hins]
        exact relCompat_updateRegs_full hc
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            exact evalShift_fst_eq op w _ _ _ s₁.flags s₂.flags (readRegW_eq (w := w) (hc.regEq dst hp.1)))
          (fun _ _ => trivial)
          (fun _ _ hz => by contradiction)
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            rw [hc.flagsEq hp.1, readRegW_eq (w := w) (hc.regEq dst hp.2.1)])
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            exact evalShift_cf_eq op w _ _ n s₁.flags s₂.flags
              (readRegW_eq (w := w) (hc.regEq dst hp.2.1)) (hc.cfEq hp.1))
          (stackWipeCompat_killReg_clearCmp hc)
      · intro _; simp [succPcs, hins]
      · intro h; simp at h
      · intro _ h; simp at h
    | cl =>
      have hrcx : abs.regTaint .rcx = .pub := by
        cases h : abs.regTaint .rcx <;> simp_all
      have hrcxEq := hc.regEq .rcx hrcx
      simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hrcxEq, Bool.false_eq_true, ↓reduceIte]
      refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
      · simp only [stepAbsEdge, stepAbs, hins]
        exact relCompat_updateRegs_full hc
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            exact evalShift_fst_eq op w _ _ _ s₁.flags s₂.flags (readRegW_eq (w := w) (hc.regEq dst hp.1)))
          (fun _ _ => trivial)
          (fun _ _ hz => by contradiction)
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            rw [hc.flagsEq hp.1, readRegW_eq (w := w) (hc.regEq dst hp.2.1)])
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            exact evalShift_cf_eq op w _ _ _ s₁.flags s₂.flags
              (readRegW_eq (w := w) (hc.regEq dst hp.2.1)) (hc.cfEq hp.1))
          (stackWipeCompat_killReg_clearCmp hc)
      · intro _; simp [succPcs, hins]
      · intro h; simp at h
      · intro _ h; simp at h
  | shiftDoubleR left w dst src cnt =>
    simp only [checkInstr, hins] at hCheck
    have hEqSD : ∀ cVal,
        Taint.join (abs.regTaint dst) (Taint.join (abs.regTaint src) (match cnt with | .imm _ => .pub | .cl => abs.regTaint .rcx)) = .pub →
        (evalShiftDouble left w (readRegW s₁.regs w dst) (readRegW s₁.regs w src) cVal s₁.flags).fst =
        (evalShiftDouble left w (readRegW s₂.regs w dst) (readRegW s₂.regs w src) cVal s₂.flags).fst := by
      intro cVal hp
      simp only [taint_join_eq_pub] at hp
      have hd := readRegW_eq (w := w) (hc.regEq dst hp.1)
      have hs := readRegW_eq (w := w) (hc.regEq src hp.2.1)
      unfold evalShiftDouble
      dsimp only
      rw [hd, hs]
      by_cases hcond : ((if w == .w64 then cVal.toNat % 64 else cVal.toNat % 32) == 0 ||
                        decide ((if w == .w64 then cVal.toNat % 64 else cVal.toNat % 32) > w.bitWidth)) = true
      · simp only [hcond, ↓reduceIte]
      · simp only [hcond, Bool.false_eq_true, ↓reduceIte]
    cases cnt with
    | imm n =>
      simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
      refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
      · simp only [stepAbsEdge, stepAbs, hins]
        exact relCompat_updateRegs_full hc
          (fun hp => hEqSD n hp)
          (fun _ _ => trivial)
          (fun _ _ hz => by contradiction)
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            rw [hc.flagsEq hp.1, readRegW_eq (w := w) (hc.regEq dst hp.2.1),
                readRegW_eq (w := w) (hc.regEq src hp.2.2.1)])
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            exact evalShiftDouble_cf_eq left w _ _ _ _ n s₁.flags s₂.flags
              (readRegW_eq (w := w) (hc.regEq dst hp.2.1))
              (readRegW_eq (w := w) (hc.regEq src hp.2.2.1)) (hc.cfEq hp.1))
          (stackWipeCompat_killReg_clearCmp hc)
      · intro _; simp [succPcs, hins]
      · intro h; simp at h
      · intro _ h; simp at h
    | cl =>
      have hrcx : abs.regTaint .rcx = .pub := by
        cases h : abs.regTaint .rcx <;> simp_all
      have hrcxEq := hc.regEq .rcx hrcx
      simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hrcxEq, Bool.false_eq_true, ↓reduceIte]
      refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
      · simp only [stepAbsEdge, stepAbs, hins]
        exact relCompat_updateRegs_full hc
          (fun hp => hEqSD _ hp)
          (fun _ _ => trivial)
          (fun _ _ hz => by contradiction)
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            rw [hc.flagsEq hp.1, readRegW_eq (w := w) (hc.regEq dst hp.2.1),
                readRegW_eq (w := w) (hc.regEq src hp.2.2.1)])
          (fun hp => by
            simp only [taint_join_eq_pub] at hp
            exact evalShiftDouble_cf_eq left w _ _ _ _ _ s₁.flags s₂.flags
              (readRegW_eq (w := w) (hc.regEq dst hp.2.1))
              (readRegW_eq (w := w) (hc.regEq src hp.2.2.1)) (hc.cfEq hp.1))
          (stackWipeCompat_killReg_clearCmp hc)
      · intro _; simp [succPcs, hins]
      · intro h; simp at h
      · intro _ h; simp at h
  | cmpRR w lhs rhs =>
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      have hFlEq : Taint.join (abs.regTaint lhs) (abs.regTaint rhs) = .pub →
          (evalAlu .sub w (readRegW s₁.regs w lhs) (readRegW s₁.regs w rhs) s₁.flags).snd =
          (evalAlu .sub w (readRegW s₂.regs w lhs) (readRegW s₂.regs w rhs) s₂.flags).snd := fun hp => by
        simp only [taint_join_eq_pub] at hp
        exact congrArg Prod.snd (evalAlu_eq_of_eq (op := .sub) (w := w)
          (readRegW_eq (hc.regEq lhs hp.1)) (readRegW_eq (hc.regEq rhs hp.2)) (by simp [AluOp.readsCarry]))
      refine { hc with
        pcEq := rfl
        haltedEq := rfl
        flagsEq := hFlEq
        cfEq := fun hp => congrArg RFlags.cf (hFlEq hp)
        stackWipeOk := ?_ }
      intro sw' hsw'
      cases hcur : abs.stackWipe with
      | none => simp [hcur] at hsw'
      | some sw =>
        simp only [hcur] at hsw'
        rcases hc.stackWipeOk sw hcur with ⟨k, hR1, hR2, hIn, hMem, _⟩
        by_cases hcond : (w == .w64 && !sw.stepDone) = true
        · simp only [hcond, ↓reduceIte] at hsw'
          simp only [Bool.and_eq_true, beq_iff_eq] at hcond
          have hw64 : w = .w64 := hcond.1
          subst hw64
          have hmask : ∀ x : BitVec 64, x &&& widthMask .w64 = x := fun x => by
            have : widthMask .w64 = BitVec.allOnes 64 := rfl
            rw [this, BitVec.and_allOnes]
          by_cases hl : lhs == sw.ptrReg
          · have hle : lhs = sw.ptrReg := eq_of_beq hl
            subst hle
            simp only [beq_self_eq_true, ↓reduceIte] at hsw'
            cases hrp : abs.regPtr rhs with
            | spOff endOff =>
              simp only [hrp, Option.some.injEq] at hsw'
              subst hsw'
              have hrOk := hc.regPtrOk rhs; rw [hrp] at hrOk; simp only [ptrCompat] at hrOk
              refine ⟨k, hR1, hR2, hIn, hMem, ?_⟩
              intro eo hEo; injection hEo with hEoEq; subst hEoEq
              simp [evalAlu, readRegW, hmask, hrOk.1, hrOk.2, bv64_sub_beq_zero]
            | heapObj _ _ | globalPtr | unknown =>
              simp only [hrp, Option.some.injEq] at hsw'
              subst hsw'
              exact ⟨k, hR1, hR2, hIn, hMem, fun _ h => by simp at h⟩
          · simp only [hl, Bool.false_eq_true, ↓reduceIte] at hsw'
            by_cases hr : rhs == sw.ptrReg
            · have hre : rhs = sw.ptrReg := eq_of_beq hr
              subst hre
              simp only [beq_self_eq_true, ↓reduceIte] at hsw'
              cases hlp : abs.regPtr lhs with
              | spOff endOff =>
                simp only [hlp, Option.some.injEq] at hsw'
                subst hsw'
                have hlOk := hc.regPtrOk lhs; rw [hlp] at hlOk; simp only [ptrCompat] at hlOk
                refine ⟨k, hR1, hR2, hIn, hMem, ?_⟩
                intro eo hEo; injection hEo with hEoEq; subst hEoEq
                simp only [evalAlu, readRegW, hmask, hlOk.1, hlOk.2, bv64_sub_beq_zero]
                exact ⟨bv64_beq_comm _ _, bv64_beq_comm _ _⟩
              | heapObj _ _ | globalPtr | unknown =>
                simp only [hlp, Option.some.injEq] at hsw'
                subst hsw'
                exact ⟨k, hR1, hR2, hIn, hMem, fun _ h => by simp at h⟩
            · simp only [hr, Bool.false_eq_true, ↓reduceIte, Option.some.injEq] at hsw'
              subst hsw'
              exact ⟨k, hR1, hR2, hIn, hMem, fun _ h => by simp at h⟩
        · simp only [hcond, Bool.false_eq_true, ↓reduceIte, Option.some.injEq] at hsw'
          subst hsw'
          exact ⟨k, hR1, hR2, hIn, hMem, fun _ h => by simp at h⟩
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | cmpRI w lhs imm =>
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      have hFlEq : abs.regTaint lhs = .pub →
          (evalAlu .sub w (readRegW s₁.regs w lhs) imm s₁.flags).snd =
          (evalAlu .sub w (readRegW s₂.regs w lhs) imm s₂.flags).snd := fun hp =>
        congrArg Prod.snd (evalAlu_eq_of_eq (op := .sub) (w := w)
          (readRegW_eq (hc.regEq lhs hp)) rfl (by simp [AluOp.readsCarry]))
      exact { hc with
        pcEq := rfl
        haltedEq := rfl
        flagsEq := hFlEq
        cfEq := fun hp => congrArg RFlags.cf (hFlEq hp)
        stackWipeOk := stackWipeCompat_clearCmp hc }
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | cmpRM w lhs addr =>
    simp only [checkInstr, hins] at hCheck
    have hpub := memAddrRegsPublic_of_check hCheck
    have hea := evalMemAddr_eq (npc := di.nextPc) hc hpub
    simp only [StepRegionSafe, hins] at hSafe
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hea, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      have hFlEq : Taint.join (abs.regTaint lhs) (loadMemTaint abs addr w) = .pub →
          (evalAlu .sub w (readRegW s₁.regs w lhs) (readMemLE s₁.mem (evalMemAddr s₂.regs di.nextPc addr) w) s₁.flags).snd =
          (evalAlu .sub w (readRegW s₂.regs w lhs) (readMemLE s₂.mem (evalMemAddr s₂.regs di.nextPc addr) w) s₂.flags).snd := fun hp => by
        simp only [taint_join_eq_pub] at hp
        exact congrArg Prod.snd (evalAlu_eq_of_eq (op := .sub) (w := w)
          (readRegW_eq (hc.regEq lhs hp.1)) (loadMemLE_eq_of_pub hc hWin hpub hSafe hp.2)
          (by simp [AluOp.readsCarry]))
      exact { hc with
        pcEq := rfl
        haltedEq := rfl
        flagsEq := hFlEq
        cfEq := fun hp => congrArg RFlags.cf (hFlEq hp)
        stackWipeOk := stackWipeCompat_clearCmp hc }
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | cmpMR w addr rhs =>
    simp only [checkInstr, hins] at hCheck
    have hpub := memAddrRegsPublic_of_check hCheck
    have hea := evalMemAddr_eq (npc := di.nextPc) hc hpub
    simp only [StepRegionSafe, hins] at hSafe
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hea, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      have hFlEq : Taint.join (loadMemTaint abs addr w) (abs.regTaint rhs) = .pub →
          (evalAlu .sub w (readMemLE s₁.mem (evalMemAddr s₂.regs di.nextPc addr) w) (readRegW s₁.regs w rhs) s₁.flags).snd =
          (evalAlu .sub w (readMemLE s₂.mem (evalMemAddr s₂.regs di.nextPc addr) w) (readRegW s₂.regs w rhs) s₂.flags).snd := fun hp => by
        simp only [taint_join_eq_pub] at hp
        exact congrArg Prod.snd (evalAlu_eq_of_eq (op := .sub) (w := w)
          (loadMemLE_eq_of_pub hc hWin hpub hSafe hp.1) (readRegW_eq (hc.regEq rhs hp.2))
          (by simp [AluOp.readsCarry]))
      exact { hc with
        pcEq := rfl
        haltedEq := rfl
        flagsEq := hFlEq
        cfEq := fun hp => congrArg RFlags.cf (hFlEq hp)
        stackWipeOk := stackWipeCompat_clearCmp hc }
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | cmpMI w addr imm =>
    simp only [checkInstr, hins] at hCheck
    have hpub := memAddrRegsPublic_of_check hCheck
    have hea := evalMemAddr_eq (npc := di.nextPc) hc hpub
    simp only [StepRegionSafe, hins] at hSafe
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hea, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      have hFlEq : loadMemTaint abs addr w = .pub →
          (evalAlu .sub w (readMemLE s₁.mem (evalMemAddr s₂.regs di.nextPc addr) w) imm s₁.flags).snd =
          (evalAlu .sub w (readMemLE s₂.mem (evalMemAddr s₂.regs di.nextPc addr) w) imm s₂.flags).snd := fun hp =>
        congrArg Prod.snd (evalAlu_eq_of_eq (op := .sub) (w := w)
          (loadMemLE_eq_of_pub hc hWin hpub hSafe hp) rfl
          (by simp [AluOp.readsCarry]))
      exact { hc with
        pcEq := rfl
        haltedEq := rfl
        flagsEq := hFlEq
        cfEq := fun hp => congrArg RFlags.cf (hFlEq hp)
        stackWipeOk := stackWipeCompat_clearCmp hc }
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | testRR w lhs rhs =>
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      have hFlEq : Taint.join (abs.regTaint lhs) (abs.regTaint rhs) = .pub →
          (evalAlu .and_ w (readRegW s₁.regs w lhs) (readRegW s₁.regs w rhs) s₁.flags).snd =
          (evalAlu .and_ w (readRegW s₂.regs w lhs) (readRegW s₂.regs w rhs) s₂.flags).snd := fun hp => by
        simp only [taint_join_eq_pub] at hp
        exact congrArg Prod.snd (evalAlu_eq_of_eq (op := .and_) (w := w)
          (readRegW_eq (hc.regEq lhs hp.1)) (readRegW_eq (hc.regEq rhs hp.2)) (by simp [AluOp.readsCarry]))
      exact { hc with
        pcEq := rfl
        haltedEq := rfl
        flagsEq := hFlEq
        cfEq := fun hp => congrArg RFlags.cf (hFlEq hp)
        stackWipeOk := stackWipeCompat_clearCmp hc }
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | testRI w lhs imm =>
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      have hFlEq : abs.regTaint lhs = .pub →
          (evalAlu .and_ w (readRegW s₁.regs w lhs) imm s₁.flags).snd =
          (evalAlu .and_ w (readRegW s₂.regs w lhs) imm s₂.flags).snd := fun hp =>
        congrArg Prod.snd (evalAlu_eq_of_eq (op := .and_) (w := w)
          (readRegW_eq (hc.regEq lhs hp)) rfl (by simp [AluOp.readsCarry]))
      exact { hc with
        pcEq := rfl
        haltedEq := rfl
        flagsEq := hFlEq
        cfEq := fun hp => congrArg RFlags.cf (hFlEq hp)
        stackWipeOk := stackWipeCompat_clearCmp hc }
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | testMR w addr rhs =>
    simp only [checkInstr, hins] at hCheck
    have hpub := memAddrRegsPublic_of_check hCheck
    have hea := evalMemAddr_eq (npc := di.nextPc) hc hpub
    simp only [StepRegionSafe, hins] at hSafe
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hea, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      have hFlEq : Taint.join (loadMemTaint abs addr w) (abs.regTaint rhs) = .pub →
          (evalAlu .and_ w (readMemLE s₁.mem (evalMemAddr s₂.regs di.nextPc addr) w) (readRegW s₁.regs w rhs) s₁.flags).snd =
          (evalAlu .and_ w (readMemLE s₂.mem (evalMemAddr s₂.regs di.nextPc addr) w) (readRegW s₂.regs w rhs) s₂.flags).snd := fun hp => by
        simp only [taint_join_eq_pub] at hp
        exact congrArg Prod.snd (evalAlu_eq_of_eq (op := .and_) (w := w)
          (loadMemLE_eq_of_pub hc hWin hpub hSafe hp.1) (readRegW_eq (hc.regEq rhs hp.2))
          (by simp [AluOp.readsCarry]))
      exact { hc with
        pcEq := rfl
        haltedEq := rfl
        flagsEq := hFlEq
        cfEq := fun hp => congrArg RFlags.cf (hFlEq hp)
        stackWipeOk := stackWipeCompat_clearCmp hc }
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | testMI w addr imm =>
    simp only [checkInstr, hins] at hCheck
    have hpub := memAddrRegsPublic_of_check hCheck
    have hea := evalMemAddr_eq (npc := di.nextPc) hc hpub
    simp only [StepRegionSafe, hins] at hSafe
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hea, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      have hFlEq : loadMemTaint abs addr w = .pub →
          (evalAlu .and_ w (readMemLE s₁.mem (evalMemAddr s₂.regs di.nextPc addr) w) imm s₁.flags).snd =
          (evalAlu .and_ w (readMemLE s₂.mem (evalMemAddr s₂.regs di.nextPc addr) w) imm s₂.flags).snd := fun hp =>
        congrArg Prod.snd (evalAlu_eq_of_eq (op := .and_) (w := w)
          (loadMemLE_eq_of_pub hc hWin hpub hSafe hp) rfl (by simp [AluOp.readsCarry]))
      exact { hc with
        pcEq := rfl
        haltedEq := rfl
        flagsEq := hFlEq
        cfEq := fun hp => congrArg RFlags.cf (hFlEq hp)
        stackWipeOk := stackWipeCompat_clearCmp hc }
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | setcc cc dst =>
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      exact relCompat_updateRegs_keepFlags hc
        (fun hp => by rw [evalCond_eq_of_condFlagsTaint hc cc hp])
        (fun hw _ => by contradiction)
        (fun hw _ _ => by simp [OpWidth.overwritesFullReg] at hw)
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | cmovcc cc w dst src =>
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      exact relCompat_updateRegs_keepFlags hc
        (fun hp => by
          simp only [taint_join_eq_pub] at hp
          rw [evalCond_eq_of_condFlagsTaint hc cc hp.1, readRegW_eq (hc.regEq dst hp.2.1),
              readRegW_eq (hc.regEq src hp.2.2)])
        (fun _ _ => trivial)
        (fun _ _ hz => by contradiction)
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | jmpRel rel =>
    simp only [checkInstr, hins, empty_append_iff] at hCheck
    cases hfo : cfg.freeTargetOffset? (di.relTarget rel) with
    | none =>
      have hfree : cfg.isFreeTarget (di.relTarget rel) = false := by
        simp [SailAuditConfig.isFreeTarget, hfo]
      cases htc : cfg.isTailSecretCallee (di.relTarget rel) with
      | false =>
        simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hProgFree, hProgSecretCallee,
                   hfo, htc, Option.map, hPcEq, Bool.false_eq_true, ↓reduceIte]
        refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
        · simp only [stepAbsEdge, stepAbs, hins]; exact { hc with pcEq := rfl, haltedEq := rfl }
        · intro _; simp [succPcs, hins, hfree, htc]
        · intro h; simp at h
        · intro _ h; simp at h
      | true =>
        have hStackCheck := hCheck.1.1.1.1.2
        simp only [htc, hfree, Bool.not_false, Bool.and_self] at hStackCheck
        have hEmptyStack : abs.secStackBytes.isEmpty = true := by
          cases he : abs.secStackBytes.isEmpty with
          | true => rfl
          | false => simp [he] at hStackCheck
        simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hProgFree, hProgSecretCallee,
                   hfo, htc, Option.map, hPcEq, Bool.false_eq_true, ↓reduceIte]
        refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
        · simp only [stepAbsEdge, stepAbs, hins]; exact { hc with pcEq := rfl, haltedEq := rfl }
        · intro h; contradiction
        · intro _; dsimp only; exact stack_clean_memEq hc hEmptyStack
        · intro _ h; simp at h
    | some payOff =>
      have hfree : cfg.isFreeTarget (di.relTarget rel) = true := by
        simp [SailAuditConfig.isFreeTarget, hfo]
      have hFreeCheck := hCheck.1.1.1.1.1
      have hStackCheck := hCheck.1.1.1.1.2
      simp only [hfo, empty_append_iff] at hFreeCheck
      have hRdiPub : abs.regTaint .rdi = .pub := by
        have hp := hFreeCheck.1
        cases h : abs.regTaint .rdi <;> simp_all
      have hRdiEq : s₁.regs .rdi = s₂.regs .rdi := hc.regEq .rdi hRdiPub
      have hWipeCond : cfg.expectWipeBytes = 0 ∨
          ∃ id, abs.regPtr .rdi = .heapObj id (some 0) ∧
                allHeapBytesWipedAt abs id (Int.ofNat payOff) cfg.expectWipeBytes = true := by
        cases hwb : cfg.expectWipeBytes with
        | zero => left; rfl
        | succ k =>
          right
          have hw := hFreeCheck.2
          simp only [hwb] at hw
          cases hptr : abs.regPtr .rdi with
          | spOff _ | globalPtr | unknown => rw [hptr] at hw; simp at hw
          | heapObj id ho =>
            cases ho with
            | none => rw [hptr] at hw; simp at hw
            | some off =>
              by_cases hz : off = 0
              · subst hz
                rw [hptr] at hw
                cases hall : allHeapBytesWipedAt abs id (Int.ofNat payOff) (k + 1) with
                | false => simp at hw; rw [Int.ofNat_eq_natCast] at hall; rw [hall] at hw; contradiction
                | true => exact ⟨id, rfl, hall⟩
              · rw [hptr] at hw
                simp [hz] at hw
      have ⟨hRes1, hRes2⟩ := free_residue_zero (payOff := payOff) hc hWipeCond
      have hEmptyStack : abs.secStackBytes.isEmpty = true := by
        simp only [hfree, Bool.true_and] at hStackCheck
        cases he : abs.secStackBytes.isEmpty with
        | true => rfl
        | false => simp [he] at hStackCheck
      simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hProgFree, hfo, Option.map, hRes1, hPcEq, hRes2, Bool.false_eq_true, ↓reduceIte]
      refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
      · simp only [stepAbsEdge, stepAbs, hins]; exact { hc with pcEq := rfl, haltedEq := rfl }
      · intro h; contradiction
      · intro _; dsimp only; exact stack_clean_memEq hc hEmptyStack
      · intro res h; simp at h; exact h.symm
  | jccRel cc rel =>
    simp only [checkInstr, hins] at hCheck
    have hCondPub : condFlagsTaint abs cc = .pub := by
      cases h : condFlagsTaint abs cc <;> simp_all
    have hCondEq := evalCond_eq_of_condFlagsTaint hc cc hCondPub
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hCondEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · cases cc with
      | ne =>
        simp only [stepAbsEdge, hins]
        by_cases hfall : ((if evalCond s₂.flags .ne then di.relTarget rel else di.nextPc) == di.nextPc &&
                          (if evalCond s₂.flags .ne then di.relTarget rel else di.nextPc) != di.relTarget rel) = true
        · simp only [hfall, ↓reduceIte]
          have hNotTaken : evalCond s₂.flags .ne = false := by
            cases ht : evalCond s₂.flags .ne with
            | false => rfl
            | true => simp [ht] at hfall
          have hZf2 : s₂.flags.zf = true := by
            simp only [evalCond, Bool.not_eq_false'] at hNotTaken; exact hNotTaken
          have hZf1 : s₁.flags.zf = true := by
            rw [hNotTaken] at hCondEq
            simp only [evalCond, Bool.not_eq_false'] at hCondEq; exact hCondEq
          cases hcur : abs.stackWipe with
          | none =>
            dsimp only
            exact { hc with pcEq := rfl, haltedEq := rfl }
          | some sw =>
            dsimp only
            cases hce : sw.cmpEndOff with
            | none =>
              dsimp only
              refine { hc with
                pcEq := rfl
                haltedEq := rfl
                stackWipeOk := fun s hs => stackWipeCompat_clearCmp hc s (by rw [hcur]; exact hs) }
            | some endOff =>
              dsimp only
              by_cases hok : (!sw.stepDone && decide (sw.startOff ≤ endOff) &&
                              stackOffInWindow sw.startOff && stackOffInWindow endOff) = true
              · simp only [hok, ite_true]
                simp only [Bool.and_eq_true, Bool.not_eq_true', decide_eq_true_eq] at hok
                rcases hok with ⟨⟨⟨hStepF, hLe⟩, hWinS⟩, hWinE⟩
                rcases hc.stackWipeOk sw hcur with ⟨k, hR1, hR2, hInCur, hMemW, hZf⟩
                have hInEnd := stackOffInWindow_to_inStackOff L hWinE
                have hEqBv : L.sp0 + BitVec.ofInt 64 (sw.startOff + Int.ofNat (8 * k)) =
                             L.sp0 + BitVec.ofInt 64 endOff := by
                  have hZ1 := (hZf endOff hce).1
                  rw [hZf1, hR1] at hZ1
                  exact eq_of_beq hZ1.symm
                have hCurEqEnd : sw.startOff + Int.ofNat (8 * k) = endOff :=
                  L.stackInj _ _ hInCur.1 hInCur.2 hInEnd.1 hInEnd.2 hEqBv
                have hWipedAll : ∀ o : Int, sw.startOff ≤ o → o < endOff →
                    L.inStackOff o ∧
                    s₁.mem (L.sp0 + BitVec.ofInt 64 o) = 0#8 ∧
                    s₂.mem (L.sp0 + BitVec.ofInt 64 o) = 0#8 := by
                  intro o hlo hhi
                  apply hMemW o hlo
                  simp only [hStepF, Bool.false_eq_true, ↓reduceIte, Int.add_zero]
                  omega
                refine { hc with
                  pcEq := rfl
                  haltedEq := rfl
                  memLowEq := fun a hNotSec hNotHeap => by
                    by_cases hInOrig : addrInSecStack L.sp0 abs a
                    · rcases hInOrig with ⟨o, hoMem, rfl⟩
                      by_cases hRng : sw.startOff ≤ o ∧ o < endOff
                      · have ⟨_, hm1, hm2⟩ := hWipedAll o hRng.1 hRng.2
                        rw [hm1, hm2]
                      · exfalso; apply hNotSec
                        refine ⟨o, ?_, rfl⟩
                        simp only [List.mem_filter, Bool.not_eq_true', Bool.and_eq_false_iff,
                                   decide_eq_false_iff_not]
                        refine ⟨hoMem, ?_⟩
                        by_cases h1 : sw.startOff ≤ o
                        · right; exact fun h2 => hRng ⟨h1, h2⟩
                        · left; exact h1
                    · exact hc.memLowEq a hInOrig hNotHeap
                  stackWipedOk := fun o ho => by
                    simp only [mem_dedupList, List.mem_append] at ho
                    rcases ho with hOld | hNew
                    · exact hc.stackWipedOk o hOld
                    · rcases mem_byteRange.mp hNew with ⟨i, hi, rfl⟩
                      apply hWipedAll (sw.startOff + Int.ofNat i)
                      · change sw.startOff ≤ sw.startOff + (i : Int); omega
                      · change sw.startOff + (i : Int) < endOff
                        have : ((endOff - sw.startOff).toNat : Int) = endOff - sw.startOff :=
                          Int.toNat_of_nonneg (by omega)
                        omega
                  stackWipeOk := fun _ h => by simp at h }
              · simp only [hok]
                refine { hc with
                  pcEq := rfl
                  haltedEq := rfl
                  stackWipeOk := fun s hs => stackWipeCompat_clearCmp hc s (by rw [hcur]; exact hs) }
        · simp only [hfall, Bool.false_eq_true, ↓reduceIte]
          exact { hc with pcEq := rfl, haltedEq := rfl, stackWipeOk := stackWipeCompat_clearCmp hc }
      | o | no | b | ae | e | be | a | s | ns | l | ge | le | g =>
        simp only [stepAbsEdge, stepAbs, hins]
        exact { hc with pcEq := rfl, haltedEq := rfl }
    · intro _
      simp only [succPcs, hins, List.mem_cons]
      cases evalCond s₂.flags cc <;> simp
    · intro h; simp at h
    · intro _ h; simp at h
  | jmpInd _ =>
    simp [checkInstr, hins] at hCheck
  | callRel rel =>
    simp only [checkInstr, hins, empty_append_iff] at hCheck
    let target := di.relTarget rel
    cases hfo : cfg.freeTargetOffset? target with
    | some payOff =>
      have hfree : cfg.isFreeTarget target = true := by
        simp [SailAuditConfig.isFreeTarget, hfo]
      have hFreeCheck := hCheck.1.1.1.2
      simp only [target, hfo, empty_append_iff] at hFreeCheck
      have hWipeCond : cfg.expectWipeBytes = 0 ∨
          ∃ id, abs.regPtr .rdi = .heapObj id (some 0) ∧
                allHeapBytesWipedAt abs id (Int.ofNat payOff) cfg.expectWipeBytes = true := by
        cases hwb : cfg.expectWipeBytes with
        | zero => left; rfl
        | succ k =>
          right
          have hw := hFreeCheck.2
          simp only [hwb] at hw
          cases hptr : abs.regPtr .rdi with
          | spOff _ | globalPtr | unknown => rw [hptr] at hw; simp at hw
          | heapObj id ho =>
            cases ho with
            | none => rw [hptr] at hw; simp at hw
            | some off =>
              by_cases hz : off = 0
              · subst hz
                rw [hptr] at hw
                cases hall : allHeapBytesWipedAt abs id (Int.ofNat payOff) (k + 1) with
                | false => simp at hw; rw [Int.ofNat_eq_natCast] at hall; rw [hall] at hw; contradiction
                | true => exact ⟨id, rfl, hall⟩
              · rw [hptr] at hw
                simp [hz] at hw
      have ⟨hRes1, hRes2⟩ := free_residue_zero (payOff := payOff) hc hWipeCond
      simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hProgFree, target, hfo, Option.map, hRes1, hPcEq, hRes2, Bool.false_eq_true, ↓reduceIte]
      refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
      · simp only [stepAbsEdge, stepAbs, hins, target, hfree, ↓reduceIte]
        exact {
          pcEq := rfl
          haltedEq := rfl
          regEq := hc.regEq
          regPtrOk := hc.regPtrOk
          regZeroOk := hc.regZeroOk
          flagsEq := hc.flagsEq
          cfEq := hc.cfEq
          memLowEq := hc.memLowEq
          heapWipedOk := hc.heapWipedOk
          stackWipedOk := hc.stackWipedOk
          stackPtrsOk := hc.stackPtrsOk
          objPtrSlotsOk := hc.objPtrSlotsOk
          stackWipeOk := fun _ h => by simp at h
        }
      · intro _; simp [succPcs, hins]
      · intro h; simp at h
      · intro res h; simp at h; exact h.symm
    | none =>
      have hfree : cfg.isFreeTarget target = false := by
        simp [SailAuditConfig.isFreeTarget, hfo]
      cases halloc : cfg.isAllocTarget target with
      | true =>
        have hAllocArg := hCheck.1.2
        simp only [target, halloc, Bool.true_and] at hAllocArg
        have hRdiPub : abs.regTaint .rdi = .pub := by
          cases h : abs.regTaint .rdi <;> simp_all
        have hRdiEq := hc.regEq .rdi hRdiPub
        let freshPtr : PtrOrigin := .heapObj (16 + di.addr.toNat) none
        have hSecEq :
            (callerSavedRegs.foldl (fun s x =>
              if x == .rax then setReg s x .pub freshPtr false
              else setReg s x .sec .unknown false) abs).secStackBytes = abs.secStackBytes :=
          foldl_setReg_secStack callerSavedRegs _ (fun s x => by cases x == .rax <;> rfl) abs
        have hObjEq :
            (callerSavedRegs.foldl (fun s x =>
              if x == .rax then setReg s x .pub freshPtr false
              else setReg s x .sec .unknown false) abs).objPtrSlots = abs.objPtrSlots :=
          foldl_setReg_objPtrSlots callerSavedRegs _ (fun s x => by cases x == .rax <;> rfl) abs
        simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hProgFree, hProgAlloc, target, hfo, Option.map, halloc, hPcEq, Bool.false_eq_true, ↓reduceIte]
        refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
        · simp only [stepAbsEdge, stepAbs, hins, target, hfree, halloc, Bool.false_eq_true, ↓reduceIte]
          refine {
            pcEq := rfl
            haltedEq := rfl
            regEq := fun r hpub => by
              have hf := foldl_setReg_alloc freshPtr callerSavedRegs abs r
              by_cases hcs : r ∈ callerSavedRegs
              · by_cases hrax : r = .rax
                · subst hrax; exact hExt.allocRetEq _ s₁ s₂ hRdiEq
                · have hsec := (hf.1 hcs hrax).1; rw [hsec] at hpub; contradiction
              · have hcsBool := not_in_callerSaved_implies_calleeSaved r hcs
                rw [hExt.allocCalleeSaved _ _ r hcsBool, hExt.allocCalleeSaved _ _ r hcsBool]
                have hreg := (hf.2.2 hcs).1; rw [hreg] at hpub
                exact hc.regEq r hpub
            regPtrOk := fun r => by
              have hf := foldl_setReg_alloc freshPtr callerSavedRegs abs r
              by_cases hcs : r ∈ callerSavedRegs
              · by_cases hrax : r = .rax
                · subst hrax
                  rw [(hf.2.1 hcs rfl).2.1]
                  exact hExt.allocRetEq _ s₁ s₂ hRdiEq
                · rw [(hf.1 hcs hrax).2.1]; trivial
              · have hcsBool := not_in_callerSaved_implies_calleeSaved r hcs
                rw [hExt.allocCalleeSaved _ _ r hcsBool, hExt.allocCalleeSaved _ _ r hcsBool, (hf.2.2 hcs).2.1]
                exact hc.regPtrOk r
            regZeroOk := fun r hz => by
              have hf := foldl_setReg_alloc freshPtr callerSavedRegs abs r
              by_cases hcs : r ∈ callerSavedRegs
              · by_cases hrax : r = .rax
                · rw [(hf.2.1 hcs hrax).2.2] at hz; contradiction
                · rw [(hf.1 hcs hrax).2.2] at hz; contradiction
              · have hcsBool := not_in_callerSaved_implies_calleeSaved r hcs
                rw [hExt.allocCalleeSaved _ _ r hcsBool, hExt.allocCalleeSaved _ _ r hcsBool]
                rw [(hf.2.2 hcs).2.2] at hz
                exact hc.regZeroOk r hz
            flagsEq := fun h => by contradiction
            cfEq := fun h => by contradiction
            memLowEq := fun a hNotSec hnh => by
              apply hExt.allocMemEq _ s₁ s₂ hRdiEq a hnh
              apply hc.memLowEq a _ hnh
              rintro ⟨o, ho, rfl⟩
              exact hNotSec ⟨o, by rw [hSecEq]; exact ho, rfl⟩
            heapWipedOk := fun _ _ h => by simp at h
            stackWipedOk := fun _ h => by simp at h
            stackPtrsOk := fun _ _ h => by simp at h
            objPtrSlotsOk := fun id off hmem i hi => by
              rw [hObjEq] at hmem
              have ⟨hH, hmEq⟩ := hc.objPtrSlotsOk id off hmem i hi
              exact ⟨hH, hExt.allocObjPtrEq _ s₁ s₂ hRdiEq _ hmEq⟩
            stackWipeOk := fun _ h => by simp at h
          }
        · intro _; simp [succPcs, hins]
        · intro h; contradiction
        · intro _ h; simp at h
      | false =>
        cases hobjret : cfg.isSecretObjRetTarget target with
        | true =>
          let freshPtr : PtrOrigin := .heapObj (16 + di.addr.toNat) none
          have hSecEq :
              (callerSavedRegs.foldl (fun s x =>
                if x == .rax then setReg s x .pub freshPtr false
                else setReg s x .sec .unknown false) abs).secStackBytes = abs.secStackBytes :=
            foldl_setReg_secStack callerSavedRegs _ (fun s x => by cases x == .rax <;> rfl) abs
          have hObjEq :
              (callerSavedRegs.foldl (fun s x =>
                if x == .rax then setReg s x .pub freshPtr false
                else setReg s x .sec .unknown false) abs).objPtrSlots = abs.objPtrSlots :=
            foldl_setReg_objPtrSlots callerSavedRegs _ (fun s x => by cases x == .rax <;> rfl) abs
          simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hProgFree, hProgAlloc, hProgSecretObjRet,
                     target, hfo, Option.map, halloc, hobjret, hPcEq, Bool.false_eq_true, ↓reduceIte]
          refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
          · simp only [stepAbsEdge, stepAbs, hins, target, hfree, halloc, hobjret, Bool.false_eq_true, ↓reduceIte]
            refine {
              pcEq := rfl
              haltedEq := rfl
              regEq := fun r hpub => by
                have hf := foldl_setReg_alloc freshPtr callerSavedRegs abs r
                by_cases hcs : r ∈ callerSavedRegs
                · by_cases hrax : r = .rax
                  · subst hrax; exact hExt.secretObjRetEq _ s₁ s₂
                  · have hsec := (hf.1 hcs hrax).1; rw [hsec] at hpub; contradiction
                · have hcsBool := not_in_callerSaved_implies_calleeSaved r hcs
                  rw [hExt.secretObjCalleeSaved _ _ r hcsBool, hExt.secretObjCalleeSaved _ _ r hcsBool]
                  have hreg := (hf.2.2 hcs).1; rw [hreg] at hpub
                  exact hc.regEq r hpub
              regPtrOk := fun r => by
                have hf := foldl_setReg_alloc freshPtr callerSavedRegs abs r
                by_cases hcs : r ∈ callerSavedRegs
                · by_cases hrax : r = .rax
                  · subst hrax
                    rw [(hf.2.1 hcs rfl).2.1]
                    exact hExt.secretObjRetEq _ s₁ s₂
                  · rw [(hf.1 hcs hrax).2.1]; trivial
                · have hcsBool := not_in_callerSaved_implies_calleeSaved r hcs
                  rw [hExt.secretObjCalleeSaved _ _ r hcsBool, hExt.secretObjCalleeSaved _ _ r hcsBool, (hf.2.2 hcs).2.1]
                  exact hc.regPtrOk r
              regZeroOk := fun r hz => by
                have hf := foldl_setReg_alloc freshPtr callerSavedRegs abs r
                by_cases hcs : r ∈ callerSavedRegs
                · by_cases hrax : r = .rax
                  · rw [(hf.2.1 hcs hrax).2.2] at hz; contradiction
                  · rw [(hf.1 hcs hrax).2.2] at hz; contradiction
                · have hcsBool := not_in_callerSaved_implies_calleeSaved r hcs
                  rw [hExt.secretObjCalleeSaved _ _ r hcsBool, hExt.secretObjCalleeSaved _ _ r hcsBool]
                  rw [(hf.2.2 hcs).2.2] at hz
                  exact hc.regZeroOk r hz
              flagsEq := fun h => by contradiction
              cfEq := fun h => by contradiction
              memLowEq := fun a hNotSec hnh => by
                have hNotSecOrig : ¬ addrInSecStack L.sp0 abs a := by
                  rintro ⟨o, ho, rfl⟩
                  exact hNotSec ⟨o, by rw [hSecEq]; exact ho, rfl⟩
                exact hExt.secretObjMemEq _ (addrInSecStack L.sp0 abs) s₁ s₂ hc.memLowEq a hNotSecOrig hnh
              heapWipedOk := fun _ _ h => by simp at h
              stackWipedOk := fun _ h => by simp at h
              stackPtrsOk := fun _ _ h => by simp at h
              objPtrSlotsOk := fun id off hmem i hi => by
                rw [hObjEq] at hmem
                have ⟨hH, hmEq⟩ := hc.objPtrSlotsOk id off hmem i hi
                exact ⟨hH, hExt.secretObjPtrEq _ s₁ s₂ _ hmEq⟩
              stackWipeOk := fun _ h => by simp at h
            }
          · intro _; simp [succPcs, hins]
          · intro h; contradiction
          · intro _ h; simp at h
        | false =>
          have hSpill := hCheck.1.1.2
          have hSecEq :
              (callerSavedRegs.foldl (fun s x => setReg s x .sec .unknown false) abs).secStackBytes =
                abs.secStackBytes :=
            foldl_setReg_secStack callerSavedRegs _ (fun _ _ => rfl) abs
          simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hProgFree, hProgAlloc, hProgSecretObjRet,
                     target, hfo, Option.map, halloc, hobjret, hPcEq, Bool.false_eq_true, ↓reduceIte]
          refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
          · simp only [stepAbsEdge, stepAbs, hins, target, hfree, halloc, hobjret, Bool.false_eq_true, ↓reduceIte]
            refine {
              pcEq := rfl
              haltedEq := rfl
              regEq := fun r hpub => by
                have hf := foldl_setReg_all_sec callerSavedRegs abs r
                by_cases hcs : r ∈ callerSavedRegs
                · have hsec := (hf.1 hcs).1; rw [hsec] at hpub; contradiction
                · have hcsBool := not_in_callerSaved_implies_calleeSaved r hcs
                  rw [hExt.callCalleeSaved _ _ r hcsBool, hExt.callCalleeSaved _ _ r hcsBool]
                  have hreg := (hf.2 hcs).1; rw [hreg] at hpub
                  exact hc.regEq r hpub
              regPtrOk := fun r => by
                have hf := foldl_setReg_all_sec callerSavedRegs abs r
                by_cases hcs : r ∈ callerSavedRegs
                · rw [(hf.1 hcs).2.1]; trivial
                · have hcsBool := not_in_callerSaved_implies_calleeSaved r hcs
                  rw [hExt.callCalleeSaved _ _ r hcsBool, hExt.callCalleeSaved _ _ r hcsBool, (hf.2 hcs).2.1]
                  exact hc.regPtrOk r
              regZeroOk := fun r hz => by
                have hf := foldl_setReg_all_sec callerSavedRegs abs r
                by_cases hcs : r ∈ callerSavedRegs
                · rw [(hf.1 hcs).2.2] at hz; contradiction
                · have hcsBool := not_in_callerSaved_implies_calleeSaved r hcs
                  rw [hExt.callCalleeSaved _ _ r hcsBool, hExt.callCalleeSaved _ _ r hcsBool]
                  rw [(hf.2 hcs).2.2] at hz
                  exact hc.regZeroOk r hz
              flagsEq := fun h => by contradiction
              cfEq := fun h => by contradiction
              memLowEq := fun a hNotSec hnh => by
                cases hsecCallee : cfg.isSecretCalleeTarget target with
                | false =>
                  simp only [target, hfree, halloc, hsecCallee, Bool.not_false, Bool.true_and] at hSpill
                  have hEmptyStack : abs.secStackBytes.isEmpty = true := by
                    cases he : abs.secStackBytes.isEmpty with
                    | true => rfl
                    | false => simp [he] at hSpill
                  have hMemNonHeap : ∀ a', ¬ L.isAnyHeapAddr a' → s₁.mem a' = s₂.mem a' := by
                    intro a' hnh'
                    apply hc.memLowEq a' _ hnh'
                    rintro ⟨o, ho, _⟩
                    have hnil := List.isEmpty_iff.mp hEmptyStack
                    rw [hnil] at ho; simp at ho
                  exact hExt.callMemEq _ s₁ s₂ hMemNonHeap a hnh
                | true =>
                  have hNotSecOrig : ¬ addrInSecStack L.sp0 abs a := by
                    rintro ⟨o, ho, rfl⟩
                    exact hNotSec ⟨o, by rw [hSecEq]; exact ho, rfl⟩
                  exact hExt.secretCallMemEq _ (addrInSecStack L.sp0 abs) s₁ s₂ hc.memLowEq a hNotSecOrig hnh
              heapWipedOk := fun _ _ h => by simp at h
              stackWipedOk := fun _ h => by simp at h
              stackPtrsOk := fun _ _ h => by simp at h
              objPtrSlotsOk := fun id off hmem i hi => by
                cases hsecCallee : cfg.isSecretCalleeTarget target with
                | false => simp [target, hsecCallee] at hmem
                | true =>
                  simp only [target, hsecCallee, ↓reduceIte] at hmem
                  have ⟨hH, hmEq⟩ := hc.objPtrSlotsOk id off hmem i hi
                  exact ⟨hH, hExt.secretCallObjPtrEq _ s₁ s₂ _ hmEq⟩
              stackWipeOk := fun _ h => by simp at h
            }
          · intro _; simp [succPcs, hins]
          · intro h; contradiction
          · intro _ h; simp at h
  | callInd _ =>
    simp [checkInstr, hins] at hCheck
  | ret =>
    simp only [checkInstr, hins, empty_append_iff] at hCheck
    have hEmptyStack : abs.secStackBytes.isEmpty = true := by
      have hs := hCheck.1.1
      cases he : abs.secStackBytes.isEmpty with
      | true => rfl
      | false => simp [he] at hs
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]; exact { hc with pcEq := rfl, haltedEq := rfl }
    · intro h; contradiction
    · intro _; dsimp only; exact stack_clean_memEq hc hEmptyStack
    · intro _ h; simp at h
  | nop =>
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]; exact { hc with pcEq := rfl, haltedEq := rfl }
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | clc =>
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      exact { hc with
        pcEq := rfl
        haltedEq := rfl
        flagsEq := fun hp => by rw [hc.flagsEq hp]
        cfEq := fun _ => rfl
        stackWipeOk := hc.stackWipeOk }
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | cqo =>
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      refine {
        pcEq := rfl
        haltedEq := rfl
        regEq := fun r hpub => by
          simp only [setReg] at hpub ⊢
          by_cases hr : r = .rdx
          · subst hr
            simp only [beq_self_eq_true, ↓reduceIte] at hpub
            simp [writeRegW, hc.regEq .rax hpub]
          · have hb : (r == .rdx) = false := beq_false_of_ne hr
            simp only [hb, Bool.false_eq_true, ↓reduceIte] at hpub
            rw [writeRegW_other hr, writeRegW_other hr]; exact hc.regEq r hpub
        regPtrOk := fun r => by
          simp only [setReg]
          by_cases hr : r = .rdx
          · subst hr; simp [ptrCompat]
          · have hb : (r == .rdx) = false := beq_false_of_ne hr
            simp only [hb, Bool.false_eq_true, ↓reduceIte]
            rw [writeRegW_other hr, writeRegW_other hr]; exact hc.regPtrOk r
        regZeroOk := fun r hz => by
          simp only [setReg] at hz ⊢
          by_cases hr : r = .rdx
          · subst hr; simp at hz
          · have hb : (r == .rdx) = false := beq_false_of_ne hr
            simp only [hb, Bool.false_eq_true, ↓reduceIte] at hz
            rw [writeRegW_other hr, writeRegW_other hr]; exact hc.regZeroOk r hz
        flagsEq := hc.flagsEq
        cfEq := hc.cfEq
        memLowEq := hc.memLowEq
        heapWipedOk := hc.heapWipedOk
        stackWipedOk := hc.stackWipedOk
        stackPtrsOk := hc.stackPtrsOk
        objPtrSlotsOk := hc.objPtrSlotsOk
        stackWipeOk := stackWipeCompat_killReg hc ⟨rfl, rfl⟩
      }
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | divR signed w divisor =>
    simp only [checkInstr, hins] at hCheck
    have hPubAll : abs.regTaint .rax = .pub ∧ abs.regTaint .rdx = .pub ∧ abs.regTaint divisor = .pub := by
      cases h1 : abs.regTaint .rax <;> cases h2 : abs.regTaint .rdx <;>
        cases h3 : abs.regTaint divisor <;> simp_all
    have hLo := readRegW_eq (w := w) (hc.regEq .rax hPubAll.1)
    have hHi := readRegW_eq (w := w) (hc.regEq .rdx hPubAll.2.1)
    have hDiv := readRegW_eq (w := w) (hc.regEq divisor hPubAll.2.2)
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hLo, hHi, hDiv, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      have hc1 := relCompat_updateRegs_keepFlags hc (npc := di.nextPc) (r := .rax) (w := w)
        (v₁ := if readRegW s₂.regs w divisor == 0#64 then 0#64 else readRegW s₂.regs w .rax / readRegW s₂.regs w divisor)
        (v₂ := if readRegW s₂.regs w divisor == 0#64 then 0#64 else readRegW s₂.regs w .rax / readRegW s₂.regs w divisor)
        (valT := Taint.join (abs.regTaint .rax) (Taint.join (abs.regTaint .rdx) (abs.regTaint divisor)))
        (p := .unknown) (z := false)
        (fun _ => rfl) (fun _ _ => trivial) (fun _ _ hz => by contradiction)
      exact relCompat_updateRegs_keepFlags hc1 (npc := di.nextPc) (r := .rdx) (w := w)
        (v₁ := if readRegW s₂.regs w divisor == 0#64 then 0#64 else readRegW s₂.regs w .rax % readRegW s₂.regs w divisor)
        (v₂ := if readRegW s₂.regs w divisor == 0#64 then 0#64 else readRegW s₂.regs w .rax % readRegW s₂.regs w divisor)
        (valT := Taint.join (abs.regTaint .rax) (Taint.join (abs.regTaint .rdx) (abs.regTaint divisor)))
        (p := .unknown) (z := false)
        (fun _ => rfl) (fun _ _ => trivial) (fun _ _ hz => by contradiction)
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | cdqe =>
    simp only [checkInstr, hins] at hCheck
    have hRaxPub : abs.regTaint .rax = .pub := by cases h : abs.regTaint .rax <;> simp_all
    have hEax := readRegW_eq (w := .w32) (hc.regEq .rax hRaxPub)
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hEax, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      refine {
        pcEq := rfl
        haltedEq := rfl
        regEq := fun r hpub => by
          simp only [setReg] at hpub ⊢
          by_cases hr : r = .rax
          · subst hr; simp [writeRegW]
          · have hb : (r == .rax) = false := beq_false_of_ne hr
            simp only [hb, Bool.false_eq_true, ↓reduceIte] at hpub
            rw [writeRegW_other hr, writeRegW_other hr]; exact hc.regEq r hpub
        regPtrOk := fun r => by
          simp only [setReg]
          by_cases hr : r = .rax
          · subst hr; simp [ptrCompat]
          · have hb : (r == .rax) = false := beq_false_of_ne hr
            simp only [hb, Bool.false_eq_true, ↓reduceIte]
            rw [writeRegW_other hr, writeRegW_other hr]; exact hc.regPtrOk r
        regZeroOk := fun r hz => by
          simp only [setReg] at hz ⊢
          by_cases hr : r = .rax
          · subst hr; simp at hz
          · have hb : (r == .rax) = false := beq_false_of_ne hr
            simp only [hb, Bool.false_eq_true, ↓reduceIte] at hz
            rw [writeRegW_other hr, writeRegW_other hr]; exact hc.regZeroOk r hz
        flagsEq := hc.flagsEq
        cfEq := hc.cfEq
        memLowEq := hc.memLowEq
        heapWipedOk := hc.heapWipedOk
        stackWipedOk := hc.stackWipedOk
        stackPtrsOk := hc.stackPtrsOk
        objPtrSlotsOk := hc.objPtrSlotsOk
        stackWipeOk := stackWipeCompat_killReg hc ⟨rfl, rfl⟩
      }
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | lockAluMI op w addr imm =>
    simp only [checkInstr, hins, empty_append_iff] at hCheck
    have hpub := memAddrRegsPublic_of_check hCheck.1.1
    have hOutPub : Taint.join (loadMemTaint abs addr w) (if op.readsCarry then abs.flagsTaint else .pub) = .pub := by
      cases h : Taint.join (loadMemTaint abs addr w) (if op.readsCarry then abs.flagsTaint else .pub) <;> simp_all
    have ⟨hLoadPub, _⟩ := taint_join_eq_pub.mp hOutPub
    have htrk := storeTrack_of_check hCheck.2
    have hea := evalMemAddr_eq (npc := di.nextPc) hc hpub
    simp only [StepRegionSafe, hins] at hSafe
    have hmv := loadMemLE_eq_of_pub hc hWin hpub hSafe hLoadPub
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hea, hmv, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      have hEqAlu :
          Taint.join (loadMemTaint abs addr w) (if op.readsCarry then abs.flagsTaint else .pub) = .pub →
          evalAlu op w (readMemLE s₂.mem (evalMemAddr s₂.regs di.nextPc addr) w) imm s₁.flags =
          evalAlu op w (readMemLE s₂.mem (evalMemAddr s₂.regs di.nextPc addr) w) imm s₂.flags := by
        intro hp
        simp only [taint_join_eq_pub] at hp
        exact evalAlu_eq_of_eq rfl rfl (fun hrc => by simp [hrc] at hp; exact hc.flagsEq hp.2)
      exact relCompat_storeMem hc hpub htrk hSafe
        (fun hp => congrArg Prod.fst (hEqAlu hp))
        (fun hz => by contradiction)
        (fun hp => congrArg Prod.snd (hEqAlu hp))
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | lockAluMR op w addr src =>
    simp only [checkInstr, hins, empty_append_iff] at hCheck
    have hpub := memAddrRegsPublic_of_check hCheck.1.1
    have hOutPub : Taint.join (loadMemTaint abs addr w) (Taint.join (abs.regTaint src) (if op.readsCarry then abs.flagsTaint else .pub)) = .pub := by
      cases h : Taint.join (loadMemTaint abs addr w) (Taint.join (abs.regTaint src) (if op.readsCarry then abs.flagsTaint else .pub)) <;> simp_all
    have ⟨hLoadPub, hSrcPub, _⟩ := taint_join_eq_pub.mp hOutPub |>.imp id taint_join_eq_pub.mp
    have htrk := storeTrack_of_check hCheck.2
    have hea := evalMemAddr_eq (npc := di.nextPc) hc hpub
    simp only [StepRegionSafe, hins] at hSafe
    have hmv := loadMemLE_eq_of_pub hc hWin hpub hSafe hLoadPub
    have hsv := readRegW_eq (w := w) (hc.regEq src hSrcPub)
    simp only [stepConc, hNotHalted, hNotHalted2, hFetch2, hins, hPcEq, hea, hmv, hsv, Bool.false_eq_true, ↓reduceIte]
    refine ⟨_, _, _, rfl, rfl, ?_, ?_, ?_, ?_⟩
    · simp only [stepAbsEdge, stepAbs, hins]
      have hEqAlu :
          Taint.join (loadMemTaint abs addr w) (Taint.join (abs.regTaint src) (if op.readsCarry then abs.flagsTaint else .pub)) = .pub →
          evalAlu op w (readMemLE s₂.mem (evalMemAddr s₂.regs di.nextPc addr) w) (readRegW s₂.regs w src) s₁.flags =
          evalAlu op w (readMemLE s₂.mem (evalMemAddr s₂.regs di.nextPc addr) w) (readRegW s₂.regs w src) s₂.flags := by
        intro hp
        simp only [taint_join_eq_pub] at hp
        exact evalAlu_eq_of_eq rfl rfl (fun hrc => by simp [hrc] at hp; exact hc.flagsEq hp.2.2)
      exact relCompat_storeMem hc hpub htrk hSafe
        (fun hp => congrArg Prod.fst (hEqAlu hp))
        (fun hz => by contradiction)
        (fun hp => congrArg Prod.snd (hEqAlu hp))
    · intro _; simp [succPcs, hins]
    · intro h; simp at h
    · intro _ h; simp at h
  | simdOp _ =>
    simp [checkInstr, hins] at hCheck
  | int3 =>
    simp [checkInstr, hins] at hCheck

/-! ## Section 7: Post-Fixed-Point Induction & Top-Level `sail_taint_sound` Theorem -/

/-- Lookup in an association list gives membership of the `(pc, abs)` pair. -/
private theorem lookupInv_mem {inv : List (BitVec 64 × AbsState)} {pc : BitVec 64} {abs : AbsState}
    (h : lookupInv inv pc = some abs) : (pc, abs) ∈ inv := by
  unfold lookupInv at h
  cases hf : inv.find? (fun p => p.1 == pc) with
  | none => rw [hf] at h; contradiction
  | some p =>
    rw [hf] at h
    injection h with hp
    have hmem : p ∈ inv := List.mem_of_find?_eq_some hf
    have hkey : (p.1 == pc) = true := List.find?_some (p := fun q : BitVec 64 × AbsState => q.1 == pc) hf
    have hpc : p.1 = pc := eq_of_beq hkey
    cases p with
    | mk k v =>
      simp only at hpc hp
      subst hpc; subst hp
      exact hmem

/-- Spatial memory safety along an execution: every instruction executed stays within its
    allocated stack, heap object, or global region (no out-of-bounds spatial buffer overflow). -/
def ExecRegionSafe (L : MemoryLayout) (inv : List (BitVec 64 × AbsState))
    (prog : Program) : Prop :=
  ∀ pc abs di s₁ s₂,
    lookupInv inv pc = some abs →
    prog.fetch pc = some di →
    RelCompat L abs s₁ s₂ →
    s₁.pc = pc →
    s₁.halted = false →
    StepRegionSafe L abs di s₁ s₂

/-- Inductive multi-step soundness over any verified post-fixed-point `inv`. -/
theorem exec_postFixpoint_sound
    (cfg : SailAuditConfig) (L : MemoryLayout) (prog : Program) (ext : ExtCallModel)
    (inv : List (BitVec 64 × AbsState))
    (hProgFree : prog.freeAddrs = fun addr => (cfg.freeTargetOffset? addr).map (fun off => (off, cfg.expectWipeBytes)))
    (hProgAlloc : prog.allocAddrs = fun addr => cfg.isAllocTarget addr)
    (hProgSecretCallee : prog.secretCalleeAddrs = fun addr => cfg.isTailSecretCallee addr)
    (hProgSecretObjRet : prog.secretObjRetAddrs = fun addr => cfg.isSecretObjRetTarget addr)
    (hPfp : verifyPostFixpoint cfg prog inv = true)
    (hRegSafe : ExecRegionSafe L inv prog)
    (hExt : ExtCallSound L ext) :
    ∀ fuel s₁ s₂ abs,
      lookupInv inv s₁.pc = some abs →
      RelCompat L abs s₁ s₂ →
      (s₁.halted = true → ∀ o, L.inStackOff o →
        s₁.mem (L.sp0 + BitVec.ofInt 64 o) = s₂.mem (L.sp0 + BitVec.ofInt 64 o)) →
      let (tr₁, e₁) := execConc prog ext fuel s₁
      let (tr₂, e₂) := execConc prog ext fuel s₂
      tr₁ = tr₂ ∧
      (∀ ev ∈ tr₁, ∀ res, ev.freeResidue = some res → res = List.replicate cfg.expectWipeBytes 0#8) ∧
      (e₁.halted = true →
        e₂.halted = true ∧
        ∀ o, L.inStackOff o →
          e₁.mem (L.sp0 + BitVec.ofInt 64 o) = e₂.mem (L.sp0 + BitVec.ofInt 64 o)) := by
  have hEdges : ∀ pc abs, (pc, abs) ∈ inv →
      match prog.fetch pc with
      | none => False
      | some di =>
        di.addr = pc ∧
        abs.secStackBytes.all stackOffInWindow = true ∧
        (checkInstr cfg abs di).isEmpty = true ∧
        ∀ spc ∈ succPcs cfg di,
          ∃ aNext, lookupInv inv spc = some aNext ∧ AbsState.le (stepAbsEdge cfg abs di spc) aNext = true := by
    intro pc abs hmem
    simp only [verifyPostFixpoint, Bool.and_eq_true, List.all_eq_true] at hPfp
    have hrow := hPfp.2 (pc, abs) hmem
    cases hf : prog.fetch pc with
    | none => rw [hf] at hrow; simp at hrow
    | some di =>
      rw [hf] at hrow
      simp only [Bool.and_eq_true, beq_iff_eq] at hrow
      refine ⟨hrow.1.1.1.1, hrow.1.1.1.2, hrow.1.2, ?_⟩
      intro spc hspc
      have hs := List.all_eq_true.mp hrow.2 spc hspc
      cases hl : lookupInv inv spc with
      | none => rw [hl] at hs; simp at hs
      | some aNext => rw [hl] at hs; exact ⟨aNext, rfl, hs⟩
  intro fuel
  induction fuel with
  | zero =>
    intro s₁ s₂ abs _ hc hHaltStack
    dsimp only [execConc]
    refine ⟨rfl, fun _ h => by simp at h, fun hh => ⟨by rw [← hc.haltedEq]; exact hh, hHaltStack hh⟩⟩
  | succ k ih =>
    intro s₁ s₂ abs hLook hc hHaltStack
    cases hH1 : s₁.halted with
    | true =>
      have hH2 : s₂.halted = true := by rw [← hc.haltedEq]; exact hH1
      have hStep1 : stepConc prog ext s₁ = none := by simp [stepConc, hH1]
      have hStep2 : stepConc prog ext s₂ = none := by simp [stepConc, hH2]
      dsimp only [execConc]
      rw [hStep1, hStep2]
      exact ⟨rfl, fun _ h => by simp at h, fun hh => ⟨hH2, hHaltStack hh⟩⟩
    | false =>
      have hMem := lookupInv_mem hLook
      have hRow := hEdges s₁.pc abs hMem
      cases hFetch : prog.fetch s₁.pc with
      | none => rw [hFetch] at hRow; exact False.elim hRow
      | some di =>
        rw [hFetch] at hRow
        rcases hRow with ⟨_, hWin, hCheck, hSuccs⟩
        have hSafe := hRegSafe s₁.pc abs di s₁ s₂ hLook hFetch hc rfl hH1
        rcases step_sound cfg L prog ext abs di s₁ s₂ hProgFree hProgAlloc hProgSecretCallee hProgSecretObjRet
            hc hH1 hFetch hWin hCheck hSafe hExt
          with ⟨ev, s₁', s₂', hStep1, hStep2, hc', hSuccPc, hHaltMem', hFreeZero⟩
        simp only [execConc, hStep1, hStep2]
        cases hH1' : s₁'.halted with
        | true =>
          have hH2' : s₂'.halted = true := by rw [← hc'.haltedEq]; exact hH1'
          have hRest1 : execConc prog ext k s₁' = ([], s₁') := by
            cases k <;> simp [execConc, stepConc, hH1']
          have hRest2 : execConc prog ext k s₂' = ([], s₂') := by
            cases k <;> simp [execConc, stepConc, hH2']
          rw [hRest1, hRest2]
          refine ⟨rfl, ?_, fun _ => ⟨hH2', hHaltMem' hH1'⟩⟩
          intro ev' hEv res hRes
          simp only [List.mem_singleton] at hEv
          subst hEv
          exact hFreeZero res hRes
        | false =>
          have hInSucc : s₁'.pc ∈ succPcs cfg di := hSuccPc hH1'
          rcases hSuccs s₁'.pc hInSucc with ⟨aNext, hLookNext, hLeNext⟩
          have hcNext : RelCompat L aNext s₁' s₂' := relCompat_mono hLeNext hc'
          have hRec := ih s₁' s₂' aNext hLookNext hcNext (fun hh => by rw [hH1'] at hh; contradiction)
          rcases hRec with ⟨hTrEq, hFreeRest, hHaltRest⟩
          refine ⟨by rw [hTrEq], ?_, hHaltRest⟩
          intro ev' hEv res hRes
          simp only [List.mem_cons] at hEv
          rcases hEv with rfl | hMemRest
          · exact hFreeZero res hRes
          · exact hFreeRest ev' hMemRest res hRes

/-- **Top-Level Kernel-Checked Non-Circular Soundness Theorem (`sail_taint_sound`)**.

    If the Sail abstract taint + stack-residue + heap-wipe analyzer (`analyzeSailFn`)
    returns `isClean = true` on raw decoded x86-64 instructions `insns`, then for ANY
    two concrete initial states `s₁, s₂` satisfying `InitialLowEquiv cfg L s₁ s₂`
    (with completely arbitrary secret register values and secret heap memory contents)
    and ANY execution bound `fuel`:
    1. Both concrete executions emit the **exact same hardware leakage trace** (`tr₁ = tr₂`),
       matching on every PC, every memory address & width, every shift count, every
       variable-time operand, every branch direction, every call target, and every `free`
       heap-residue snapshot.
    2. Whenever execution terminates at `ret` (or tail-`free`), BOTH executions halt together
       and leave **identical (low-equivalent) stack residue** across the entire stack frame. -/
theorem sail_taint_sound
    (cfg : SailAuditConfig)
    (insns : List DecodedInsn)
    (L : MemoryLayout)
    (ext : ExtCallModel)
    (hClean : (analyzeSailFn cfg insns).isClean = true)
    (hRegSafe : ExecRegionSafe L (analyzeSailFn cfg insns).invariant (buildProgram cfg insns))
    (hExt : ExtCallSound L ext)
    (s₁ s₂ : ConcState)
    (hInit : InitialLowEquiv cfg L s₁ s₂)
    (fuel : Nat) :
    let prog := buildProgram cfg insns
    let (tr₁, e₁) := execConc prog ext fuel s₁
    let (tr₂, e₂) := execConc prog ext fuel s₂
    tr₁ = tr₂ ∧
    (e₁.halted = true →
      e₂.halted = true ∧
      ∀ o, L.inStackOff o →
        e₁.mem (L.sp0 + BitVec.ofInt 64 o) = e₂.mem (L.sp0 + BitVec.ofInt 64 o)) := by
  have hPfp : verifyPostFixpoint cfg (buildProgram cfg insns) (analyzeSailFn cfg insns).invariant = true := by
    simp only [analyzeSailFn, Bool.and_eq_true] at hClean
    exact hClean.1
  have hEntry : ∃ a0, lookupInv (analyzeSailFn cfg insns).invariant cfg.entryPc = some a0 ∧
      AbsState.le (initAbsState cfg) a0 = true := by
    simp only [verifyPostFixpoint, Bool.and_eq_true] at hPfp
    have h0 := hPfp.1
    cases hl : lookupInv (analyzeSailFn cfg insns).invariant cfg.entryPc with
    | none => rw [hl] at h0; simp at h0
    | some a0 => rw [hl] at h0; exact ⟨a0, rfl, h0⟩
  rcases hEntry with ⟨a0, hLook0, hLe0⟩
  have hc0 : RelCompat L a0 s₁ s₂ := relCompat_mono hLe0 (init_relCompat cfg L s₁ s₂ hInit)
  have hLookS1 : lookupInv (analyzeSailFn cfg insns).invariant s₁.pc = some a0 := by
    rw [hInit.pc1]; exact hLook0
  have hMain := exec_postFixpoint_sound cfg L (buildProgram cfg insns) ext
    (analyzeSailFn cfg insns).invariant rfl rfl rfl rfl hPfp hRegSafe hExt
    fuel s₁ s₂ a0 hLookS1 hc0 (fun hh => by rw [hInit.halted1] at hh; contradiction)
  exact ⟨hMain.1, hMain.2.2⟩

/-- **Companion Heap-Wipe Soundness Theorem (`sail_free_wipe_zero`)**.
    Whenever `analyzeSailFn cfg insns` returns `isClean = true`, every `free` event in
    the concrete execution trace observes `List.replicate cfg.expectWipeBytes 0#8`
    (all `expectWipeBytes` bytes of the secret heap object are concretely zeroed before `free`). -/
theorem sail_free_wipe_zero
    (cfg : SailAuditConfig)
    (insns : List DecodedInsn)
    (L : MemoryLayout)
    (ext : ExtCallModel)
    (hClean : (analyzeSailFn cfg insns).isClean = true)
    (hRegSafe : ExecRegionSafe L (analyzeSailFn cfg insns).invariant (buildProgram cfg insns))
    (hExt : ExtCallSound L ext)
    (s₁ s₂ : ConcState)
    (hInit : InitialLowEquiv cfg L s₁ s₂)
    (fuel : Nat) :
    let prog := buildProgram cfg insns
    ∀ ev ∈ (execConc prog ext fuel s₁).1,
      ∀ res, ev.freeResidue = some res → res = List.replicate cfg.expectWipeBytes 0#8 := by
  have hPfp : verifyPostFixpoint cfg (buildProgram cfg insns) (analyzeSailFn cfg insns).invariant = true := by
    simp only [analyzeSailFn, Bool.and_eq_true] at hClean
    exact hClean.1
  have hEntry : ∃ a0, lookupInv (analyzeSailFn cfg insns).invariant cfg.entryPc = some a0 ∧
      AbsState.le (initAbsState cfg) a0 = true := by
    simp only [verifyPostFixpoint, Bool.and_eq_true] at hPfp
    have h0 := hPfp.1
    cases hl : lookupInv (analyzeSailFn cfg insns).invariant cfg.entryPc with
    | none => rw [hl] at h0; simp at h0
    | some a0 => rw [hl] at h0; exact ⟨a0, rfl, h0⟩
  rcases hEntry with ⟨a0, hLook0, hLe0⟩
  have hc0 : RelCompat L a0 s₁ s₂ := relCompat_mono hLe0 (init_relCompat cfg L s₁ s₂ hInit)
  have hLookS1 : lookupInv (analyzeSailFn cfg insns).invariant s₁.pc = some a0 := by
    rw [hInit.pc1]; exact hLook0
  have hMain := exec_postFixpoint_sound cfg L (buildProgram cfg insns) ext
    (analyzeSailFn cfg insns).invariant rfl rfl rfl rfl hPfp hRegSafe hExt
    fuel s₁ s₂ a0 hLookS1 hc0 (fun hh => by rw [hInit.halted1] at hh; contradiction)
  exact hMain.2.1

/-- **Companion Stack-Wipe Soundness Theorem (`sail_stack_wipe_zero`)**.
    Whenever `analyzeSailFn cfg insns` returns `isClean = true`, at any reachable `ret`
    program point `(pc, abs) ∈ (analyzeSailFn cfg insns).invariant` from which `s₁, s₂`
    satisfy `RelCompat L abs s₁ s₂`:
    1. `abs.wipedStackBytes.length ≥ cfg.expectStackWipeBytes`,
    2. Every offset `o ∈ abs.wipedStackBytes` is concretely zeroed (`0#8`) in BOTH `s₁.mem`
       and `s₂.mem` at `ret`, and
    3. Every stack frame byte `o` (`L.inStackOff o`) is low-equivalent across `s₁` and `s₂`
       (`0` secret stack residue). -/
theorem sail_stack_wipe_zero
    (cfg : SailAuditConfig)
    (insns : List DecodedInsn)
    (L : MemoryLayout)
    (hClean : (analyzeSailFn cfg insns).isClean = true)
    (pc : BitVec 64) (abs : AbsState) (di : DecodedInsn)
    (hInv : (pc, abs) ∈ (analyzeSailFn cfg insns).invariant)
    (hFetch : (buildProgram cfg insns).fetch pc = some di)
    (hRet : di.insn = .ret)
    (s₁ s₂ : ConcState)
    (hc : RelCompat L abs s₁ s₂) :
    cfg.expectStackWipeBytes ≤ abs.wipedStackBytes.length ∧
    (∀ o ∈ abs.wipedStackBytes,
      L.inStackOff o ∧
      s₁.mem (L.sp0 + BitVec.ofInt 64 o) = 0#8 ∧
      s₂.mem (L.sp0 + BitVec.ofInt 64 o) = 0#8) ∧
    (∀ o, L.inStackOff o →
      s₁.mem (L.sp0 + BitVec.ofInt 64 o) = s₂.mem (L.sp0 + BitVec.ofInt 64 o)) := by
  have hPfp : verifyPostFixpoint cfg (buildProgram cfg insns) (analyzeSailFn cfg insns).invariant = true := by
    simp only [analyzeSailFn, Bool.and_eq_true] at hClean
    exact hClean.1
  simp only [verifyPostFixpoint, Bool.and_eq_true, List.all_eq_true] at hPfp
  have hrow := hPfp.2 (pc, abs) hInv
  rw [hFetch] at hrow
  simp only [Bool.and_eq_true] at hrow
  have hCheck : (checkInstr cfg abs di).isEmpty = true := hrow.1.2
  simp only [checkInstr, hRet, empty_append_iff] at hCheck
  have hEmptyStack : abs.secStackBytes.isEmpty = true := by
    have hs := hCheck.1.1
    cases he : abs.secStackBytes.isEmpty with
    | true => rfl
    | false => simp [he] at hs
  have hStackLen : cfg.expectStackWipeBytes ≤ abs.wipedStackBytes.length := by
    have hsw := hCheck.2
    cases hgt : decide (cfg.expectStackWipeBytes > 0) with
    | false =>
      simp only [gt_iff_lt, decide_eq_false_iff_not, Nat.not_lt, Nat.le_zero] at hgt
      omega
    | true =>
      cases hlt : decide (abs.wipedStackBytes.length < cfg.expectStackWipeBytes) with
      | false =>
        simp only [decide_eq_false_iff_not, Nat.not_lt] at hlt
        exact hlt
      | true =>
        have hlt' : abs.wipedStackBytes.length < cfg.expectStackWipeBytes := of_decide_eq_true hlt
        have hgt' : cfg.expectStackWipeBytes > 0 := of_decide_eq_true hgt
        simp [hgt', hlt'] at hsw
  exact ⟨hStackLen, fun o ho => hc.stackWipedOk o ho, stack_clean_memEq hc hEmptyStack⟩

end Lean.Compiler.BinCheck.Sail
