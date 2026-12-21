/-
Copyright (c) 2026 Lean FRO, LLC. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
module

prelude
public import Lean.Compiler.LCNF.Verification.StackAllocSoundness

@[expose] public section

/-!
# Mechanized `@[secret]` Zeroization & Non-Downgradeable Ownership Soundness (`SecretZeroizeSoundness`)

Formalizes Layer 3 (`Lean.Compiler.LCNF.Secret` + `EmitC` heap `lean_wipe_free_ctor` and stack
`lean_memzero_explicit` lowering) on top of Layer 1 (`OwnershipSoundness.lean` parameterized by
`isNonDowngradeable := isSecretType`) and Layer 2 (`StackAllocSoundness.lean` `.stackLocal`
lowering) over the independent operational semantics in `ImpureSemantics.lean`:

- Registers `@[secret]` types as non-downgradeable (`isNonDowngradeable := isSecretType`) in Layer 1,
  statically ruling out `m_rc > 1` reference-counted sharing (`inc` -> `E0003`), closure capture
  (`pap` -> `E0005`), and constant hoisting (`globalConst`).
- Promotes non-escaping fixed-layout constructors (both public and `@[secret]`) to `.stackLocal`
  lexical stack-frame slots (`sallocCtor` with `m_rc = 0`, `HeaderKind.nonHeapZeroRC`) while
  keeping escaping `@*` `@[secret]` constructors on the heap (`allocCtor ... true`).
- Lowers drops of owned `@*` heap `@[secret]` handles to `Code.wipeFree` (`lean_wipe_free_ctor`)
  and drops of `.stackLocal` `@[secret]` handles to `Code.wipeStack` (`lean_memzero_explicit`
  prior to lexical frame pop).
- Proves **`secret_zeroize_sound`** (`0` `sorry`):
  1. **Total Safety Across All 5 `ErrorKind`s**: accepted Layer-3 programs executing from secret-armed
     entry heaps NEVER reach `.stuck .unwipedSecret` — nor `.danglingStackEscape`, `.useAfterFree`,
     `.doubleFree`, or `.aliasedMutation`.
  2. **100% Heap Secret Byte Zeroization**: in every reachable state and every `.halted` terminal
     state, 100% of deallocated `secret = true` heap cells have `∀ b ∈ c.bytes, b = 0`
     (`cellNeedsZeroize c = false`).
  3. **100% Stack Secret Byte Zeroization Before Lexical Frame Pop**: at every `ret` frame-pop
     boundary, the popped lexical frame `top` satisfies `checkFrameWiped top = true` and every
     `secret = true` stack slot in `top.slots` has `∀ b ∈ c.bytes, b = 0`.
  4. **Exact End-to-End 3-Layer Return-Value Preservation** (`ValHeapRel` and `NoStackPtr`).
- Includes executable positive tests (`StackFe` stack zeroization with `0` heap allocations +
  combined heap `wipeFree` and stack `wipeStack`) and concrete negative-control theorems for
  missing heap wipe, missing stack wipe, write-after-wipe, and `@[secret]` `inc`/`pap` downgrade.
-/

namespace Lean.Compiler.LCNF.Verification

/-! ## Section 1: Layer 3 `@[secret]` Static Discipline & Unified Stack + Zeroize Lowering -/

abbrev TypeEnv := List (VarId × TypeTag)

/-- Verify `@[secret]` layout discipline: scalars are not heap-tagged `@[secret]` objects, and
    fixed-layout `@[secret]` structures carry flat scalar/limb payloads (`lay.fields.isEmpty`). -/
def checkSecretLayouts (isSecretType : TypeTag → Bool) (layouts : LayoutEnv) : Bool :=
  !isSecretType .scalar &&
  layouts.all (fun (nm, lay) => !isSecretType (.obj nm) || lay.fields.isEmpty)

theorem checkSecretLayouts_not_scalar {isSecretType : TypeTag → Bool} {layouts : LayoutEnv}
    (h : checkSecretLayouts isSecretType layouts = true) :
    isSecretType .scalar = false := by
  unfold checkSecretLayouts at h
  simp only [Bool.and_eq_true, Bool.not_eq_true'] at h
  exact h.1

def bindParamTypes : TypeEnv → List Param → TypeEnv
  | Γ, [] => Γ
  | Γ, p :: ps => bindParamTypes (assocSet Γ p.id p.ty) ps

mutual
/-- Collect all binder `(VarId, TypeTag)` pairs in `Code` into a function-wide static `TypeEnv`. -/
def collectCodeTypeEnv : TypeEnv → Code → TypeEnv
  | Γ, .letBind x _ ty _ k =>
    collectCodeTypeEnv (assocSet Γ x ty) k
  | Γ, .jp _ ps body k =>
    let Γ1 := bindParamTypes Γ ps
    let Γ2 := collectCodeTypeEnv Γ1 body
    collectCodeTypeEnv Γ2 k
  | Γ, .cases _ alts def? =>
    let Γ1 := collectAltsTypeEnv Γ alts
    collectOptTypeEnv Γ1 def?
  | Γ, .oset _ _ _ k | Γ, .sset _ _ _ k | Γ, .setTag _ _ k
  | Γ, .inc _ _ _ k | Γ, .dec _ _ _ k | Γ, .del _ k
  | Γ, .wipeFree _ k | Γ, .wipeStack _ k | Γ, .pushFrame k | Γ, .popFrame k =>
    collectCodeTypeEnv Γ k
  | Γ, .jmp _ _ | Γ, .ret _ | Γ, .unreach => Γ

def collectAltsTypeEnv : TypeEnv → CaseAlts → TypeEnv
  | Γ, .nil => Γ
  | Γ, .cons _ b rest => collectAltsTypeEnv (collectCodeTypeEnv Γ b) rest

def collectOptTypeEnv : TypeEnv → OptCode → TypeEnv
  | Γ, .none => Γ
  | Γ, .some b => collectCodeTypeEnv Γ b
end

/-- Function-wide static `TypeEnv` covering `fn.params` and all binders in `fn.body`. -/
def initFnTypeEnv (fn : FnDecl) : TypeEnv :=
  bindParamTypes (collectCodeTypeEnv [] fn.body) fn.params

def fnBorrowedParams (fn : FnDecl) : VarSet :=
  (fn.params.filter (fun p => p.own == .borrowed)).map (·.id)

def isSecretVar (isSecretType : TypeTag → Bool) (Γ : TypeEnv) (x : VarId) : Bool :=
  match assocGet Γ x with
  | some ty => isSecretType ty
  | none => false

def isNonSecretArg (isSecretType : TypeTag → Bool) (Γ : TypeEnv) : Arg → Bool
  | .var v => !isSecretVar isSecretType Γ v
  | .lit _ | .erased => true

def argsAllNonSecret (isSecretType : TypeTag → Bool) (Γ : TypeEnv) (args : List Arg) : Bool :=
  args.all (isNonSecretArg isSecretType Γ)

/-- Check that `Γ` assigns `x` a type matching `isSecretType ty`. -/
def binderMatchesEnv (isSecretType : TypeTag → Bool) (Γ : TypeEnv) (x : VarId) (ty : TypeTag) : Bool :=
  (assocGet Γ x).isSome && (isSecretVar isSecretType Γ x == isSecretType ty)

/-- Match call arguments against callee `Param` secrecy and `@&` borrow forwarding rules:
    - `@[secret]` parameters require `@[secret]` variable arguments (`isSecretVar`),
    - Non-`@[secret]` parameters require non-`@[secret]` arguments (`isNonSecretArg`),
    - Non-borrowed parameters (`p.own != .borrowed`) cannot receive `@&` borrowed parameters
      from the caller (`argNotInSet borrowedParams a`). -/
def matchCallParamArgs (isSecretType : TypeTag → Bool) (Γ : TypeEnv) (borrowedParams : VarSet) :
    List Param → List Arg → Bool
  | [], [] => true
  | p :: ps, a :: as =>
    let borrowOk := (p.own == .borrowed) || argNotInSet borrowedParams a
    let secOk :=
      if isSecretType p.ty then
        match a with
        | .var v => isSecretVar isSecretType Γ v
        | .lit _ | .erased => false
      else
        isNonSecretArg isSecretType Γ a
    borrowOk && secOk && matchCallParamArgs isSecretType Γ borrowedParams ps as
  | _, _ => false

/-- Match `jmp` arguments against join-point `Param`s (forbidding `@&` `borrowedParams` capture in `jmp`). -/
def matchJmpParamArgs (isSecretType : TypeTag → Bool) (Γ : TypeEnv) (borrowedParams : VarSet) :
    List Param → List Arg → Bool
  | [], [] => true
  | p :: ps, a :: as =>
    argNotInSet borrowedParams a &&
    (if isSecretType p.ty then
      match a with
      | .var v => isSecretVar isSecretType Γ v
      | .lit _ | .erased => false
    else
      isNonSecretArg isSecretType Γ a) &&
    matchJmpParamArgs isSecretType Γ borrowedParams ps as
  | _, _ => false

mutual
/-- Static Layer-3 `@[secret]` typing, `@&` borrow-forwarding, and drop-lowering verifier on source `Code`. -/
def checkSecretCode (isSecretType : TypeTag → Bool) (layouts : LayoutEnv) (prog : Prog)
    (resultTy : TypeTag) (borrowedParams : VarSet) (Γ : TypeEnv)
    (jpTypes : List (JpId × List Param)) : Code → Bool
  | .letBind x _ ty rhs k =>
    !varSetMem x borrowedParams &&
    binderMatchesEnv isSecretType Γ x ty &&
    checkSecretRhs isSecretType layouts prog borrowedParams Γ ty rhs &&
    checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k
  | .jp j ps body k =>
    (assocGet jpTypes j).isNone &&
    noDupParamIds ps &&
    ps.all (fun p =>
      (p.own != .borrowed) &&
      !varSetMem p.id borrowedParams &&
      binderMatchesEnv isSecretType Γ p.id p.ty) &&
    let isLoop := codeJumpsToJp j body
    let jpTypesBody := if isLoop then assocSet jpTypes j ps else jpTypes
    checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypesBody body &&
    checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ (assocSet jpTypes j ps) k
  | .jmp j args =>
    match assocGet jpTypes j with
    | some ps => matchJmpParamArgs isSecretType Γ borrowedParams ps args
    | none => false
  | .cases _ alts def? =>
    checkSecretAlts isSecretType layouts prog resultTy borrowedParams Γ jpTypes alts &&
    checkSecretOpt isSecretType layouts prog resultTy borrowedParams Γ jpTypes def?
  | .ret x =>
    !varSetMem x borrowedParams &&
    (isSecretVar isSecretType Γ x == isSecretType resultTy)
  | .unreach => true
  | .oset x _ y k =>
    !varSetMem x borrowedParams &&
    !isSecretVar isSecretType Γ x &&
    argNotInSet borrowedParams y &&
    isNonSecretArg isSecretType Γ y &&
    checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k
  | .sset x _ y k =>
    !varSetMem x borrowedParams &&
    !varSetMem y borrowedParams &&
    !isSecretVar isSecretType Γ y &&
    checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k
  | .setTag x _ k =>
    !varSetMem x borrowedParams &&
    checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k
  | .inc x _ _ k =>
    !varSetMem x borrowedParams &&
    !isSecretVar isSecretType Γ x &&
    checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k
  | .dec x n _ k =>
    !varSetMem x borrowedParams &&
    (!isSecretVar isSecretType Γ x || (n == 1)) &&
    checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k
  | .del x k =>
    !varSetMem x borrowedParams &&
    checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k
  | .wipeFree _ _ | .wipeStack _ _ | .pushFrame _ | .popFrame _ => false

def checkSecretAlts (isSecretType : TypeTag → Bool) (layouts : LayoutEnv) (prog : Prog)
    (resultTy : TypeTag) (borrowedParams : VarSet) (Γ : TypeEnv)
    (jpTypes : List (JpId × List Param)) : CaseAlts → Bool
  | .nil => true
  | .cons _ b rest =>
    checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes b &&
    checkSecretAlts isSecretType layouts prog resultTy borrowedParams Γ jpTypes rest

def checkSecretOpt (isSecretType : TypeTag → Bool) (layouts : LayoutEnv) (prog : Prog)
    (resultTy : TypeTag) (borrowedParams : VarSet) (Γ : TypeEnv)
    (jpTypes : List (JpId × List Param)) : OptCode → Bool
  | .none => true
  | .some b =>
    checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes b

def checkSecretRhs (isSecretType : TypeTag → Bool) (layouts : LayoutEnv) (prog : Prog)
    (borrowedParams : VarSet) (Γ : TypeEnv) (ty : TypeTag) : LetRhs → Bool
  | .lit _ | .globalConst _ _ =>
    !isSecretType ty
  | .copy src =>
    !varSetMem src borrowedParams &&
    (isSecretType ty == isSecretVar isSecretType Γ src)
  | .binOp _ l r =>
    !isSecretType ty &&
    argNotInSet borrowedParams l && argNotInSet borrowedParams r &&
    isNonSecretArg isSecretType Γ l && isNonSecretArg isSecretType Γ r
  | .oproj _ src =>
    !isSecretType ty && !isSecretVar isSecretType Γ src
  | .sproj _ _ =>
    !isSecretType ty
  | .isShared src | .reset _ src =>
    !isSecretType ty && !varSetMem src borrowedParams && !isSecretVar isSecretType Γ src
  | .reuse tok _ args _ =>
    !isSecretType ty &&
    !varSetMem tok borrowedParams && !isSecretVar isSecretType Γ tok &&
    argsNotInSet borrowedParams args && argsAllNonSecret isSecretType Γ args
  | .allocCtor _ args scalarBytes false =>
    argsNotInSet borrowedParams args &&
    argsAllNonSecret isSecretType Γ args &&
    if isSecretType ty then
      match ty with
      | .scalar => false
      | .obj tname =>
        match lookupLayout layouts tname with
        | some lay => args.isEmpty && lay.fields.isEmpty && (scalarBytes.length == lay.numBytes)
        | none => false
    else
      true
  | .allocCtor _ _ _ true | .sallocCtor _ _ _ _ => false
  | .pap _ args =>
    !isSecretType ty &&
    argsNotInSet borrowedParams args &&
    argsAllNonSecret isSecretType Γ args
  | .call fnName args =>
    match findFn prog fnName with
    | none => false
    | some callee =>
      (isSecretType ty == isSecretType callee.resultTy) &&
      matchCallParamArgs isSecretType Γ borrowedParams callee.params args
end

def checkSecretFn (isSecretType : TypeTag → Bool) (layouts : LayoutEnv) (prog : Prog)
    (fn : FnDecl) : Bool :=
  let Γ := initFnTypeEnv fn
  noDupParamIds fn.params &&
  (fn.resultOwn != .borrowed) &&
  fn.params.all (fun p =>
    binderMatchesEnv isSecretType Γ p.id p.ty &&
    (!isSecretType p.ty || (p.own == .unique || (p.own == .borrowed && p.lends)))) &&
  (!isSecretType fn.resultTy || fn.resultOwn == .unique) &&
  checkSecretCode isSecretType layouts prog fn.resultTy (fnBorrowedParams fn) Γ [] fn.body

def checkSecretProg (isSecretType : TypeTag → Bool) (layouts : LayoutEnv) (prog : Prog) : Bool :=
  checkSecretLayouts isSecretType layouts &&
  prog.all (checkSecretFn isSecretType layouts prog)

/-! ### Unified Layer 2 + Layer 3 Stack Promotion & Secret-Zeroize Lowering Pass -/

mutual
/-- Lower source `Code` simultaneously applying Layer-2 `.stackLocal` promotion (`promoted`) and
    Layer-3 `@[secret]` zeroization:
    - Promoted `allocCtor` -> `sallocCtor ... (isSecretType ty)`
    - Non-promoted `allocCtor` -> `allocCtor ... (isSecretType ty)`
    - Promoted `@[secret]` `dec`/`del` -> `Code.wipeStack x` (`lean_memzero_explicit`)
    - Non-promoted `@[secret]` `dec`/`del` -> `Code.wipeFree x` (`lean_wipe_free_ctor`)
    - Non-`@[secret]` `dec`/`del` -> identical to `lowerCodeToStack promoted`. -/
def lowerCodeToSecretZeroize (isSecretType : TypeTag → Bool) (Γ : TypeEnv)
    (promoted : VarSet) : Code → Code
  | .letBind x own ty rhs k =>
    let secFlag := isSecretType ty
    let rhs' :=
      if varSetMem x promoted then
        match rhs with
        | .allocCtor tag args bytes _ => .sallocCtor tag args bytes secFlag
        | other => other
      else
        match rhs with
        | .allocCtor tag args bytes _ => .allocCtor tag args bytes secFlag
        | other => other
    .letBind x own ty rhs' (lowerCodeToSecretZeroize isSecretType Γ promoted k)
  | .jp j ps body k =>
    .jp j ps
      (lowerCodeToSecretZeroize isSecretType Γ promoted body)
      (lowerCodeToSecretZeroize isSecretType Γ promoted k)
  | .jmp j args => .jmp j args
  | .cases discr alts def? =>
    .cases discr
      (lowerAltsToSecretZeroize isSecretType Γ promoted alts)
      (lowerOptToSecretZeroize isSecretType Γ promoted def?)
  | .ret x => .ret x
  | .unreach => .unreach
  | .oset x slot y k =>
    .oset x slot y (lowerCodeToSecretZeroize isSecretType Γ promoted k)
  | .sset x byteIdx y k =>
    .sset x byteIdx y (lowerCodeToSecretZeroize isSecretType Γ promoted k)
  | .setTag x cidx k =>
    .setTag x cidx (lowerCodeToSecretZeroize isSecretType Γ promoted k)
  | .inc x n p k =>
    .inc x n p (lowerCodeToSecretZeroize isSecretType Γ promoted k)
  | .dec x n p k =>
    let k' := lowerCodeToSecretZeroize isSecretType Γ promoted k
    if isSecretVar isSecretType Γ x then
      if varSetMem x promoted then .wipeStack x k'
      else .wipeFree x k'
    else
      .dec x n p k'
  | .del x k =>
    let k' := lowerCodeToSecretZeroize isSecretType Γ promoted k
    if isSecretVar isSecretType Γ x then
      if varSetMem x promoted then .wipeStack x k'
      else .wipeFree x k'
    else
      if varSetMem x promoted then k'
      else .del x k'
  | .wipeFree x k =>
    .wipeFree x (lowerCodeToSecretZeroize isSecretType Γ promoted k)
  | .wipeStack x k =>
    .wipeStack x (lowerCodeToSecretZeroize isSecretType Γ promoted k)
  | .pushFrame k =>
    .pushFrame (lowerCodeToSecretZeroize isSecretType Γ promoted k)
  | .popFrame k =>
    .popFrame (lowerCodeToSecretZeroize isSecretType Γ promoted k)

def lowerAltsToSecretZeroize (isSecretType : TypeTag → Bool) (Γ : TypeEnv)
    (promoted : VarSet) : CaseAlts → CaseAlts
  | .nil => .nil
  | .cons cidx b rest =>
    .cons cidx
      (lowerCodeToSecretZeroize isSecretType Γ promoted b)
      (lowerAltsToSecretZeroize isSecretType Γ promoted rest)

def lowerOptToSecretZeroize (isSecretType : TypeTag → Bool) (Γ : TypeEnv)
    (promoted : VarSet) : OptCode → OptCode
  | .none => .none
  | .some b => .some (lowerCodeToSecretZeroize isSecretType Γ promoted b)
end

/-- Lower one `FnDecl` through Layer-2 `discoverStackLocals` and Layer-3 `lowerCodeToSecretZeroize`. -/
def lowerFnToSecretZeroize (isSecretType : TypeTag → Bool) (layouts : LayoutEnv)
    (prog : Prog) (fn : FnDecl) (allowRecursive : String → Bool := fun _ => false) : FnDecl :=
  let promoted := discoverStackLocals layouts prog fn allowRecursive
  { fn with body := lowerCodeToSecretZeroize isSecretType (initFnTypeEnv fn) promoted fn.body }

/-- Lower every declaration in `prog` through Layer-2 stack promotion + Layer-3 secret zeroization. -/
def lowerProgToSecretZeroize (isSecretType : TypeTag → Bool) (layouts : LayoutEnv)
    (prog : Prog) (allowRecursive : String → Bool := fun _ => false) : Prog :=
  prog.map (fun fn => lowerFnToSecretZeroize isSecretType layouts prog fn allowRecursive)

/-- Strip `ObjCell.secret` flags on an entry heap `heapZ₀` to project down to the baseline Layer-1/2 heap. -/
def disarmSecretHeap (hZ : Heap) : Heap :=
  hZ.map (fun c => { c with secret := false })

theorem disarmSecretHeap_noSecret (hZ : Heap) : HeapNoSecret (disarmSecretHeap hZ) := by
  intro a c g
  unfold disarmSecretHeap at g
  rw [List.getElem?_map] at g
  cases hz : hZ[a]? with
  | none => rw [hz] at g; simp at g
  | some c0 => rw [hz] at g; simp at g; subst g; rfl

theorem findFn_lowerProgToSecretZeroize (isSecretType : TypeTag → Bool) (layouts : LayoutEnv)
    (fullProg : Prog) (allowRecursive : String → Bool := fun _ => false) :
    ∀ (ps : Prog) (name : String),
      findFn (ps.map (fun fn => lowerFnToSecretZeroize isSecretType layouts fullProg fn allowRecursive)) name =
        (findFn ps name).map (fun fn => lowerFnToSecretZeroize isSecretType layouts fullProg fn allowRecursive)
  | [], _ => rfl
  | f :: rest, name => by
    have hname : (lowerFnToSecretZeroize isSecretType layouts fullProg f allowRecursive).name = f.name := rfl
    simp only [List.map, findFn, hname]
    by_cases h : (f.name == name) = true
    · simp [h]
    · simp [Bool.eq_false_iff.mpr h,
        findFn_lowerProgToSecretZeroize isSecretType layouts fullProg allowRecursive rest name]

/-! ### Structural Lemmas for `checkSecretCode`, `TypeEnv`, and `cellNeedsZeroize` -/

theorem checkSecretRhs_noRawAndNoSecret {isSecretType : TypeTag → Bool} {layouts : LayoutEnv}
    {prog : Prog} {borrowedParams : VarSet} {Γ : TypeEnv} {ty : TypeTag} {rhs : LetRhs}
    (h : checkSecretRhs isSecretType layouts prog borrowedParams Γ ty rhs = true) :
    noRawStackOpsRhs rhs = true ∧ rhs.noSecret = true := by
  cases rhs with
  | allocCtor _ _ _ sec =>
    cases sec with
    | false => exact ⟨rfl, rfl⟩
    | true => simp [checkSecretRhs] at h
  | sallocCtor _ _ _ _ => simp [checkSecretRhs] at h
  | _ => exact ⟨rfl, rfl⟩

mutual
theorem checkSecretCode_noRawAndNoSecret {isSecretType : TypeTag → Bool} {layouts : LayoutEnv}
    {prog : Prog} {resultTy : TypeTag} {borrowedParams : VarSet} :
    ∀ {Γ : TypeEnv} {jpTypes : List (JpId × List Param)} {c : Code},
      checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes c = true →
      noRawStackOpsCode c = true ∧ c.noSecret = true
  | Γ, jpTypes, .letBind _ _ _ rhs k, h => by
    unfold checkSecretCode at h
    simp only [Bool.and_eq_true] at h
    obtain ⟨hr1, hr2⟩ := checkSecretRhs_noRawAndNoSecret h.1.2
    obtain ⟨hk1, hk2⟩ := checkSecretCode_noRawAndNoSecret h.2
    exact ⟨by simp [noRawStackOpsCode, hr1, hk1], by simp [Code.noSecret, hr2, hk2]⟩
  | Γ, jpTypes, .jp _ _ body k, h => by
    unfold checkSecretCode at h
    dsimp only [] at h
    simp only [Bool.and_eq_true] at h
    obtain ⟨hb1, hb2⟩ := checkSecretCode_noRawAndNoSecret h.2.1
    obtain ⟨hk1, hk2⟩ := checkSecretCode_noRawAndNoSecret h.2.2
    exact ⟨by simp [noRawStackOpsCode, hb1, hk1], by simp [Code.noSecret, hb2, hk2]⟩
  | _, _, .jmp _ _, _ | _, _, .ret _, _ | _, _, .unreach, _ => ⟨rfl, rfl⟩
  | Γ, jpTypes, .cases _ alts def?, h => by
    unfold checkSecretCode at h
    simp only [Bool.and_eq_true] at h
    obtain ⟨ha1, ha2⟩ := checkSecretAlts_noRawAndNoSecret h.1
    obtain ⟨hd1, hd2⟩ := checkSecretOpt_noRawAndNoSecret h.2
    exact ⟨by simp [noRawStackOpsCode, ha1, hd1], by simp [Code.noSecret, ha2, hd2]⟩
  | _, _, .oset _ _ _ k, h | _, _, .sset _ _ _ k, h | _, _, .setTag _ _ k, h
  | _, _, .inc _ _ _ k, h | _, _, .dec _ _ _ k, h | _, _, .del _ k, h => by
    unfold checkSecretCode at h
    simp only [Bool.and_eq_true] at h
    obtain ⟨hk1, hk2⟩ := checkSecretCode_noRawAndNoSecret h.2
    exact ⟨hk1, hk2⟩
  | _, _, .wipeFree _ _, h | _, _, .wipeStack _ _, h
  | _, _, .pushFrame _, h | _, _, .popFrame _, h => by
    simp [checkSecretCode] at h

theorem checkSecretAlts_noRawAndNoSecret {isSecretType : TypeTag → Bool} {layouts : LayoutEnv}
    {prog : Prog} {resultTy : TypeTag} {borrowedParams : VarSet} :
    ∀ {Γ : TypeEnv} {jpTypes : List (JpId × List Param)} {alts : CaseAlts},
      checkSecretAlts isSecretType layouts prog resultTy borrowedParams Γ jpTypes alts = true →
      noRawStackOpsAlts alts = true ∧ CaseAlts.noSecret alts = true
  | _, _, .nil, _ => ⟨rfl, rfl⟩
  | _, _, .cons _ b rest, h => by
    unfold checkSecretAlts at h
    simp only [Bool.and_eq_true] at h
    obtain ⟨hb1, hb2⟩ := checkSecretCode_noRawAndNoSecret h.1
    obtain ⟨hr1, hr2⟩ := checkSecretAlts_noRawAndNoSecret h.2
    exact ⟨by simp [noRawStackOpsAlts, hb1, hr1], by simp [CaseAlts.noSecret, hb2, hr2]⟩

theorem checkSecretOpt_noRawAndNoSecret {isSecretType : TypeTag → Bool} {layouts : LayoutEnv}
    {prog : Prog} {resultTy : TypeTag} {borrowedParams : VarSet} :
    ∀ {Γ : TypeEnv} {jpTypes : List (JpId × List Param)} {opt : OptCode},
      checkSecretOpt isSecretType layouts prog resultTy borrowedParams Γ jpTypes opt = true →
      noRawStackOpsOpt opt = true ∧ OptCode.noSecret opt = true
  | _, _, .none, _ => ⟨rfl, rfl⟩
  | _, _, .some _, h => checkSecretCode_noRawAndNoSecret h
end

theorem checkSecretFn_noRawAndNoSecret {isSecretType : TypeTag → Bool} {layouts : LayoutEnv}
    {prog : Prog} {fn : FnDecl}
    (h : checkSecretFn isSecretType layouts prog fn = true) :
    noRawStackOpsCode fn.body = true ∧ fn.body.noSecret = true := by
  unfold checkSecretFn at h
  dsimp only [] at h
  simp only [Bool.and_eq_true] at h
  exact checkSecretCode_noRawAndNoSecret h.2

theorem checkSecretProg_noRawAndNoSecret {isSecretType : TypeTag → Bool} {layouts : LayoutEnv}
    {prog : Prog} (h : checkSecretProg isSecretType layouts prog = true) :
    noRawStackOpsProg prog = true ∧ Prog.noSecret prog = true := by
  unfold checkSecretProg at h
  simp only [Bool.and_eq_true, List.all_eq_true] at h
  refine ⟨List.all_eq_true.mpr (fun fn hfn => (checkSecretFn_noRawAndNoSecret (h.2 fn hfn)).1),
          List.all_eq_true.mpr (fun fn hfn => (checkSecretFn_noRawAndNoSecret (h.2 fn hfn)).2)⟩

theorem binderMatchesEnv_spec {isSecretType : TypeTag → Bool} {Γ : TypeEnv}
    {x : VarId} {ty : TypeTag}
    (h : binderMatchesEnv isSecretType Γ x ty = true) :
    (assocGet Γ x).isSome = true ∧ isSecretVar isSecretType Γ x = isSecretType ty := by
  unfold binderMatchesEnv at h
  simp only [Bool.and_eq_true, beq_iff_eq] at h
  exact h

theorem bindParamTypes_noDup_lookup {isSecretType : TypeTag → Bool} :
    ∀ (Γ : TypeEnv) (ps : List Param),
      noDupParamIds ps = true →
      ∀ p ∈ ps,
        assocGet (bindParamTypes Γ ps) p.id = some p.ty ∧
        isSecretVar isSecretType (bindParamTypes Γ ps) p.id = isSecretType p.ty
  | _, [], _, _, hp => by cases hp
  | Γ, q :: rest, hnd, p, hp => by
    unfold noDupParamIds at hnd
    simp only [Bool.and_eq_true, Bool.not_eq_true', List.any_eq_false] at hnd
    cases hp with
    | head =>
      have hnot_in : ∀ r ∈ rest, r.id ≠ q.id := by
        intro r hr heq
        have h1 := hnd.1 r hr
        simp [heq] at h1
      have hstay : ∀ (Γ₀ : TypeEnv) (rs : List Param),
          (∀ r ∈ rs, r.id ≠ q.id) →
          assocGet (bindParamTypes Γ₀ rs) q.id = assocGet Γ₀ q.id := by
        intro Γ₀ rs
        induction rs generalizing Γ₀ with
        | nil => intros; rfl
        | cons r rs' ihr =>
          intro hne
          simp only [bindParamTypes]
          rw [ihr _ (fun r2 hr2 => hne r2 (List.Mem.tail _ hr2))]
          exact assocGet_assocSet_ne Γ₀ r.id q.id r.ty (fun h => hne r (List.Mem.head _) h.symm)
      simp only [bindParamTypes]
      have hg : assocGet (bindParamTypes (assocSet Γ q.id q.ty) rest) q.id = some q.ty := by
        rw [hstay _ rest hnot_in, assocGet_assocSet_eq]
      exact ⟨hg, by unfold isSecretVar; rw [hg]⟩
    | tail _ hmem =>
      exact bindParamTypes_noDup_lookup (assocSet Γ q.id q.ty) rest hnd.2 p hmem

/-- Byte-level characterization of `cellNeedsZeroize c = false`:
    100% of payload bytes of any `c.secret = true` cell are `0`. -/
theorem cellNeedsZeroize_eq_false_iff (c : ObjCell) :
    cellNeedsZeroize c = false ↔ (c.secret = true → ∀ b ∈ c.bytes, b = 0) := by
  unfold cellNeedsZeroize
  cases hsec : c.secret
  · simp
  · simp only [Bool.true_and, List.any_eq_false]
    constructor
    · intro hall _ b hb
      have hnb := hall b hb
      simpa using hnb
    · intro hall b hb
      have hb0 := hall trivial b hb
      simp [hb0]

theorem cellNeedsZeroize_replicate_zero (c : ObjCell) (len : Nat) :
    cellNeedsZeroize { c with bytes := List.replicate len 0 } = false := by
  rw [cellNeedsZeroize_eq_false_iff]
  intro _ b hb
  exact List.eq_of_mem_replicate hb

/-- Frame-level characterization of `checkFrameWiped f = true`:
    every `c ∈ f.slots` has `cellNeedsZeroize c = false` (so every `secret = true` slot has all-zero bytes). -/
theorem checkFrameWiped_eq_true_iff (f : StackFrame) :
    checkFrameWiped f = true ↔ ∀ c ∈ f.slots, cellNeedsZeroize c = false := by
  unfold checkFrameWiped
  simp [List.any_eq_false]

/-! ## Section 2: Heap & Stack Zeroization Invariants (`SecretHeapInv`, `HeapSecretRel`, `FrameSlotSim`) -/

/-- Value `v` contains no `.stack` pointer and any heap address / reset token it references
    exists in `hZ` with `cZ.secret = false` (monotone under `HeapSecretMono`!). -/
def ValNonSecret (hZ : Heap) (v : Val) : Prop :=
  NoStackPtr v ∧
  ∀ a, (v = .ptr (.heap a) ∨ v = .resetTok a) →
    ∃ cZ, hZ[a]? = some cZ ∧ cZ.secret = false

/-- Global heap secret-zeroization & non-downgradeability invariant on `hZ`:
    1. Every live `cZ.secret = true` cell is an exclusive (`header = .heapRC 1`), non-reset-shell
       constructor with `fields = []`.
    2. Every deallocated (`cZ.alive = false`) `cZ.secret = true` cell has `cellNeedsZeroize cZ = false`
       (i.e. `∀ b ∈ cZ.bytes, b = 0` — 100% of allocated secret bytes zeroed!).
    3. Every value stored inside any live non-reset-shell cell's `.fields` satisfies `ValNonSecret hZ`. -/
structure SecretHeapInv (hZ : Heap) : Prop where
  hlive_uniq : ∀ (a : Nat) (cZ : ObjCell),
    hZ[a]? = some cZ → cZ.secret = true → cZ.alive = true →
      cZ.header = .heapRC 1 ∧ cZ.isResetShell = false ∧ cZ.fields = []
  hdead_wiped : ∀ (a : Nat) (cZ : ObjCell),
    hZ[a]? = some cZ → cZ.secret = true → cZ.alive = false →
      cellNeedsZeroize cZ = false
  hfields_pub : ∀ (a : Nat) (cZ : ObjCell),
    hZ[a]? = some cZ → cZ.alive = true → cZ.isResetShell = false →
      ∀ v ∈ cZ.fields, ValNonSecret hZ v

/-- Monotonicity of cell `.secret` flags across heap transitions (every heap operation in
    `ImpureSemantics` preserves the `.secret` bit of all existing addresses and only appends at the end). -/
def HeapSecretMono (h₁ h₂ : Heap) : Prop :=
  ∀ (a : Nat) (c₁ : ObjCell),
    h₁[a]? = some c₁ → ∃ c₂, h₂[a]? = some c₂ ∧ c₂.secret = c₁.secret

theorem heapSecretMono_refl (h : Heap) : HeapSecretMono h h :=
  fun _ c g => ⟨c, g, rfl⟩

theorem heapSecretMono_trans {h₁ h₂ h₃ : Heap}
    (m12 : HeapSecretMono h₁ h₂) (m23 : HeapSecretMono h₂ h₃) :
    HeapSecretMono h₁ h₃ := by
  intro a c₁ g1
  obtain ⟨c₂, g2, hs12⟩ := m12 a c₁ g1
  obtain ⟨c₃, g3, hs23⟩ := m23 a c₂ g2
  exact ⟨c₃, g3, hs23.trans hs12⟩

private theorem list_getElem?_set_same {α : Type} :
    ∀ (xs : List α) (i : Nat) (v old : α),
      xs[i]? = some old → (xs.set i v)[i]? = some v
  | [], _, _, _, g => by cases g
  | _ :: _, 0, v, _, _ => rfl
  | _ :: rest, i + 1, v, old, g => list_getElem?_set_same rest i v old g

private theorem list_getElem?_set_diff {α : Type} :
    ∀ (xs : List α) (i j : Nat) (v : α),
      j ≠ i → (xs.set i v)[j]? = xs[j]?
  | [], _, _, _, _ => rfl
  | _ :: _, 0, 0, _, hne => absurd rfl hne
  | _ :: _, 0, _ + 1, _, _ => rfl
  | _ :: _, _ + 1, 0, _, _ => rfl
  | _ :: rest, i + 1, j + 1, v, hne =>
    list_getElem?_set_diff rest i j v (fun h => hne (congrArg Nat.succ h))

private theorem sec_getElem?_isSome_iff_lt {α : Type} :
    ∀ (xs : List α) (i : Nat), (∃ x, xs[i]? = some x) ↔ i < xs.length
  | [], _ => ⟨(fun ⟨_, h⟩ => by cases h), (fun h => by cases h)⟩
  | a :: _, 0 => ⟨(fun _ => Nat.zero_lt_succ _), (fun _ => ⟨a, rfl⟩)⟩
  | _ :: rest, i + 1 => by
    have ih := sec_getElem?_isSome_iff_lt rest i
    exact ⟨fun ⟨x, h⟩ => Nat.succ_lt_succ (ih.mp ⟨x, h⟩),
           fun h => ih.mpr (Nat.lt_of_succ_lt_succ h)⟩

private theorem sec_getElem?_append_left {α : Type} :
    ∀ (xs ys : List α) (i : Nat) (v : α),
      xs[i]? = some v → (xs ++ ys)[i]? = some v
  | [], _, _, _, g => by cases g
  | _ :: _, _, 0, _, g => g
  | _ :: rest, ys, i + 1, v, g => sec_getElem?_append_left rest ys i v g

private theorem list_getElem?_append_singleton_last {α : Type} :
    ∀ (xs : List α) (v : α), (xs ++ [v])[xs.length]? = some v
  | [], _ => rfl
  | _ :: rest, v => list_getElem?_append_singleton_last rest v

private theorem list_getElem?_append_singleton_cases {α : Type} :
    ∀ (xs : List α) (v : α) (i : Nat) (w : α),
      (xs ++ [v])[i]? = some w →
      (xs[i]? = some w) ∨ (i = xs.length ∧ w = v)
  | [], v, 0, w, g => by simp at g; exact Or.inr ⟨rfl, g.symm⟩
  | [], _, _ + 1, _, g => by simp at g
  | a :: _, _, 0, w, g => Or.inl g
  | _ :: rest, v, i + 1, w, g => by
    rcases list_getElem?_append_singleton_cases rest v i w g with h1 | ⟨h2, h3⟩
    · exact Or.inl h1
    · exact Or.inr ⟨congrArg Nat.succ h2, h3⟩

private theorem list_getElem?_set_cases {α : Type} (xs : List α) (i j : Nat) (v old w : α)
    (gold : xs[i]? = some old) (gset : (xs.set i v)[j]? = some w) :
    (j = i ∧ w = v) ∨ (j ≠ i ∧ xs[j]? = some w) := by
  by_cases hji : j = i
  · subst hji
    rw [list_getElem?_set_same xs j v old gold] at gset
    injection gset with hw
    exact Or.inl ⟨rfl, hw.symm⟩
  · rw [list_getElem?_set_diff xs i j v hji] at gset
    exact Or.inr ⟨hji, gset⟩

theorem heapSecretMono_set {h : Heap} {a : Nat} {old c' : ObjCell}
    (gold : h[a]? = some old) (hsec : c'.secret = old.secret) :
    HeapSecretMono h (h.set a c') := by
  intro j cj gj
  by_cases hja : j = a
  · subst hja
    rw [gold] at gj; injection gj with heq; subst heq
    exact ⟨c', list_getElem?_set_same h j c' old gold, hsec⟩
  · exact ⟨cj, by rw [list_getElem?_set_diff h a j c' hja]; exact gj, rfl⟩

theorem heapSecretMono_append (h : Heap) (c : ObjCell) :
    HeapSecretMono h (h ++ [c]) :=
  fun a ca ga => ⟨ca, sec_getElem?_append_left h [c] a ca ga, rfl⟩

theorem valNonSecret_mono {h₁ h₂ : Heap} (hm : HeapSecretMono h₁ h₂) {v : Val}
    (hv : ValNonSecret h₁ v) : ValNonSecret h₂ v := by
  refine ⟨hv.1, fun a ha => ?_⟩
  obtain ⟨c₁, g1, hs1⟩ := hv.2 a ha
  obtain ⟨c₂, g2, hs2⟩ := hm a c₁ g1
  exact ⟨c₂, g2, hs2.trans hs1⟩

theorem valNonSecret_scalar (hZ : Heap) (n : Nat) : ValNonSecret hZ (.scalar n) :=
  ⟨trivial, fun _ h => by rcases h with h | h <;> cases h⟩

theorem valNonSecret_erased (hZ : Heap) : ValNonSecret hZ .erased :=
  ⟨trivial, fun _ h => by rcases h with h | h <;> cases h⟩

theorem valNonSecret_uninit (hZ : Heap) : ValNonSecret hZ .uninit :=
  ⟨trivial, fun _ h => by rcases h with h | h <;> cases h⟩

/-- Pointwise cell bisimulation between stack-lowered baseline `cS` (`cS.secret = false`)
    and secret-zeroized `cZ`. -/
structure HeapCellSecretRel (cS cZ : ObjCell) : Prop where
  hcS_noSec : cS.secret = false
  halive    : cZ.alive = cS.alive
  hheader   : cZ.header = cS.header
  hkind     : cZ.kind = cS.kind
  htag      : cZ.tag = cS.tag
  hshell    : cZ.isResetShell = cS.isResetShell
  hfields   : cS.alive = true → cS.isResetShell = false → cZ.fields = cS.fields
  hbytes    : cS.alive = true → cS.isResetShell = false → cZ.bytes = cS.bytes

/-- Full heap bisimulation between `hS` (from `lowerProgToStack`) and `hZ` (from `lowerProgToSecretZeroize`). -/
structure HeapSecretRel (hS hZ : Heap) : Prop where
  hlen   : hZ.length = hS.length
  hcells : ∀ (a : Nat),
    (hS[a]? = none ∧ hZ[a]? = none) ∨
    (∃ cS cZ, hS[a]? = some cS ∧ hZ[a]? = some cZ ∧ HeapCellSecretRel cS cZ)

theorem heapSecretRel_get_some {hS hZ : Heap} (hrel : HeapSecretRel hS hZ)
    {a : Nat} {cS : ObjCell} (gS : hS[a]? = some cS) :
    ∃ cZ, hZ[a]? = some cZ ∧ HeapCellSecretRel cS cZ := by
  rcases hrel.hcells a with ⟨gn, _⟩ | ⟨cS', cZ, gS', gZ, hr⟩
  · rw [gS] at gn; cases gn
  · rw [gS] at gS'; injection gS' with e; subst e
    exact ⟨cZ, gZ, hr⟩

theorem heapSecretRel_get_none {hS hZ : Heap} (hrel : HeapSecretRel hS hZ)
    {a : Nat} (gS : hS[a]? = none) : hZ[a]? = none := by
  rcases hrel.hcells a with ⟨_, gnZ⟩ | ⟨_, _, gS', _, _⟩
  · exact gnZ
  · rw [gS] at gS'; cases gS'

theorem heapSecretRel_set {hS hZ : Heap} (hrel : HeapSecretRel hS hZ)
    {a : Nat} {oldS oldZ newS newZ : ObjCell}
    (gS : hS[a]? = some oldS) (gZ : hZ[a]? = some oldZ)
    (hcell : HeapCellSecretRel newS newZ) :
    HeapSecretRel (hS.set a newS) (hZ.set a newZ) where
  hlen := by simp [hrel.hlen]
  hcells := fun j => by
    by_cases hja : j = a
    · subst hja
      exact Or.inr ⟨newS, newZ,
        list_getElem?_set_same hS j newS oldS gS,
        list_getElem?_set_same hZ j newZ oldZ gZ, hcell⟩
    · rw [list_getElem?_set_diff hS a j newS hja,
          list_getElem?_set_diff hZ a j newZ hja]
      exact hrel.hcells j

theorem heapSecretRel_append {hS hZ : Heap} (hrel : HeapSecretRel hS hZ)
    {newS newZ : ObjCell} (hcell : HeapCellSecretRel newS newZ) :
    HeapSecretRel (hS ++ [newS]) (hZ ++ [newZ]) where
  hlen := by simp [hrel.hlen]
  hcells := fun j => by
    cases Nat.lt_trichotomy j hS.length with
    | inl hlt =>
      rcases hrel.hcells j with ⟨gnS, _⟩ | ⟨cS, cZ, gS, gZ, hr⟩
      · exfalso
        obtain ⟨c, gc⟩ := (sec_getElem?_isSome_iff_lt hS j).mpr hlt
        rw [gnS] at gc; cases gc
      · exact Or.inr ⟨cS, cZ,
          sec_getElem?_append_left hS [newS] j cS gS,
          sec_getElem?_append_left hZ [newZ] j cZ gZ, hr⟩
    | inr hor =>
      rcases hor with rfl | hgt
      · have gS := list_getElem?_append_singleton_last hS newS
        have gZ := list_getElem?_append_singleton_last hZ newZ
        rw [hrel.hlen] at gZ
        exact Or.inr ⟨newS, newZ, gS, gZ, hcell⟩
      · have hgeS : hS.length + 1 ≤ j := hgt
        have hgeZ : hZ.length + 1 ≤ j := by rw [hrel.hlen]; exact hgt
        have gnS : (hS ++ [newS])[j]? = none := List.getElem?_eq_none (by simpa using hgeS)
        have gnZ : (hZ ++ [newZ])[j]? = none := List.getElem?_eq_none (by simpa using hgeZ)
        exact Or.inl ⟨gnS, gnZ⟩

/-- Active, read-only borrowed `.stackLocal` slot residing in a frozen outer caller frame (`remS` / `remZ`). -/
def FrozenCallerSlot (hZ : Heap) (remS remZ : StackFrames) (fid sidx : Nat) (expectedSec : Bool) : Prop :=
  ∃ cS cZ,
    getStackCell remS fid sidx = some cS ∧
    getStackCell remZ fid sidx = some cZ ∧
    cS.alive = true ∧
    cZ.alive = true ∧
    cS.secret = false ∧
    cZ.secret = expectedSec ∧
    cZ.header = .nonHeapZeroRC ∧
    cS.header = .nonHeapZeroRC ∧
    cS.isResetShell = false ∧
    cZ.isResetShell = false ∧
    cZ.kind = cS.kind ∧
    cZ.tag = cS.tag ∧
    cZ.fields = cS.fields ∧
    cZ.bytes = cS.bytes ∧
    (∀ v ∈ cZ.fields, ValNonSecret hZ v)

theorem frozenCallerSlot_mono {h₁ h₂ : Heap} (hm : HeapSecretMono h₁ h₂)
    {remS remZ : StackFrames} {fid sidx : Nat} {sec : Bool}
    (hf : FrozenCallerSlot h₁ remS remZ fid sidx sec) :
    FrozenCallerSlot h₂ remS remZ fid sidx sec := by
  obtain ⟨cS, cZ, gS, gZ, p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, pfields⟩ := hf
  exact ⟨cS, cZ, gS, gZ, p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12,
    fun v hv => valNonSecret_mono hm (pfields v hv)⟩

/-- Frame-id alignment across outer stack frames (`remS` and `remZ` have identical frame IDs and alive flags). -/
inductive OuterFramesAligned : StackFrames → StackFrames → Prop where
  | nil : OuterFramesAligned [] []
  | cons {fS fZ : StackFrame} {rS rZ : StackFrames} :
      fZ.frameId = fS.frameId →
      fZ.slots.length = fS.slots.length →
      (∀ (i : Nat) (cS : ObjCell), fS.slots[i]? = some cS →
        ∃ (cZ : ObjCell), fZ.slots[i]? = some cZ ∧ cZ.alive = cS.alive ∧ cZ.tag = cS.tag) →
      OuterFramesAligned rS rZ →
      OuterFramesAligned (fS :: rS) (fZ :: rZ)

theorem outerFramesAligned_length {rS rZ : StackFrames}
    (h : OuterFramesAligned rS rZ) : rZ.length = rS.length := by
  induction h with
  | nil => rfl
  | cons _ _ _ _ ih => simp [ih]

theorem outerFramesAligned_isFrameActive {rS rZ : StackFrames}
    (h : OuterFramesAligned rS rZ) (fid : Nat) :
    isFrameActive rZ fid = isFrameActive rS fid := by
  induction h with
  | nil => rfl
  | cons hfid _ _ _ ih =>
    unfold isFrameActive at ih ⊢
    simp [hfid, ih]

theorem outerFramesAligned_getStackCell_alive_tag {rS rZ : StackFrames}
    (h : OuterFramesAligned rS rZ) (fid sidx : Nat) :
    (getStackCell rS fid sidx = none ∧ getStackCell rZ fid sidx = none) ∨
    (∃ cS cZ, getStackCell rS fid sidx = some cS ∧ getStackCell rZ fid sidx = some cZ ∧
      cZ.alive = cS.alive ∧ cZ.tag = cS.tag) := by
  induction h with
  | nil => exact Or.inl ⟨rfl, rfl⟩
  | @cons fS fZ remS remZ hfid hlen hslots _ ih =>
    unfold getStackCell
    rw [hfid]
    by_cases heq : (fS.frameId == fid) = true
    · simp only [heq, ↓reduceIte]
      cases gS : fS.slots[sidx]? with
      | none =>
        have hge : fS.slots.length ≤ sidx := List.getElem?_eq_none_iff.mp gS
        have gZ : fZ.slots[sidx]? = none := List.getElem?_eq_none (by omega)
        exact Or.inl ⟨rfl, gZ⟩
      | some cS =>
        obtain ⟨cZ, gZ, hal, htag⟩ := hslots sidx cS gS
        exact Or.inr ⟨cS, cZ, rfl, gZ, hal, htag⟩
    · simp only [Bool.eq_false_iff.mpr heq, Bool.false_eq_true, ↓reduceIte]
      exact ih

/-- Per-frame stack-slot simulation & zeroization invariant between `topS` and `topZ` under `live : VarSet`:
    - `topS` and `topZ` have identical `frameId`, `slots.length`, and `alive = true, header = .nonHeapZeroRC`
      on every slot, with `cS.secret = false` and `NoStackPtr` on all slot fields.
    - **Property A (Active `live` Slot Exact Payload Sync)**: every `x` with `varSetMem x live = true`
      maps in `envS` to a distinct slot `sidx < topS.slots.length` where `cZ.fields = cS.fields` and
      `cZ.bytes = cS.bytes`.
    - **Property B (Zeroization of Dropped Slots)**: every slot `sidx` in `topZ.slots` EITHER already
      satisfies `cellNeedsZeroize cZ = false` (`∀ b ∈ cZ.bytes, b = 0` if `cZ.secret = true`) OR is
      currently owned by a live variable `x` (`varSetMem x live = true`). -/
structure FrameSlotSim (hZ : Heap) (topS topZ : StackFrame) (envS : Env) (live : VarSet) : Prop where
  hfid     : topZ.frameId = topS.frameId
  hlen     : topZ.slots.length = topS.slots.length
  hslots   : ∀ (i : Nat),
    (topS.slots[i]? = none ∧ topZ.slots[i]? = none) ∨
    (∃ cS cZ, topS.slots[i]? = some cS ∧ topZ.slots[i]? = some cZ ∧
      cS.alive = true ∧ cZ.alive = true ∧
      cS.secret = false ∧
      cS.header = .nonHeapZeroRC ∧ cZ.header = .nonHeapZeroRC ∧
      cS.isResetShell = false ∧ cZ.isResetShell = false ∧
      cZ.kind = cS.kind ∧ cZ.tag = cS.tag ∧
      (∀ v ∈ cZ.fields, ValNonSecret hZ v))
  hlive    : ∀ (x : VarId), varSetMem x live = true →
    ∃ (sidx : Nat) (cS cZ : ObjCell),
      envLookup envS x = some (.ptr (.stack topS.frameId sidx)) ∧
      topS.slots[sidx]? = some cS ∧
      topZ.slots[sidx]? = some cZ ∧
      cZ.fields = cS.fields ∧
      cZ.bytes = cS.bytes ∧
      (∀ y, varSetMem y live = true → y ≠ x →
        envLookup envS y ≠ some (.ptr (.stack topS.frameId sidx)))
  hwiped   : ∀ (sidx : Nat) (cZ : ObjCell),
    topZ.slots[sidx]? = some cZ →
    cellNeedsZeroize cZ = false ∨
    ∃ x, varSetMem x live = true ∧
         envLookup envS x = some (.ptr (.stack topS.frameId sidx))

theorem frameSlotSim_empty (hZ : Heap) (fid : Nat) (envS : Env) :
    FrameSlotSim hZ { frameId := fid, slots := [] } { frameId := fid, slots := [] } envS [] where
  hfid := rfl
  hlen := rfl
  hslots := fun _ => Or.inl ⟨rfl, rfl⟩
  hlive := fun _ h => by simp [varSetMem] at h
  hwiped := fun _ _ g => by cases g

theorem frameSlotSim_heapMono {h₁ h₂ : Heap} (hm : HeapSecretMono h₁ h₂)
    {topS topZ : StackFrame} {envS : Env} {live : VarSet}
    (hf : FrameSlotSim h₁ topS topZ envS live) :
    FrameSlotSim h₂ topS topZ envS live where
  hfid := hf.hfid
  hlen := hf.hlen
  hslots := fun i => by
    rcases hf.hslots i with hnone | ⟨cS, cZ, gS, gZ, p1, p2, p3, p4, p5, p6, p7, p8, p9, pf⟩
    · exact Or.inl hnone
    · exact Or.inr ⟨cS, cZ, gS, gZ, p1, p2, p3, p4, p5, p6, p7, p8, p9,
        fun v hv => valNonSecret_mono hm (pf v hv)⟩
  hlive := hf.hlive
  hwiped := hf.hwiped

/-- When `live = []` (enforced by `checkPromotedCode` at every `ret`), 100% of slots in `topZ`
    have `cellNeedsZeroize cZ = false` (`checkFrameWiped topZ = true`)! -/
theorem frameSlotSim_checkFrameWiped_of_live_empty {hZ : Heap} {topS topZ : StackFrame} {envS : Env}
    {live : VarSet} (hf : FrameSlotSim hZ topS topZ envS live) (hempty : live.isEmpty = true) :
    checkFrameWiped topZ = true ∧
    (∀ cZ ∈ topZ.slots, cZ.secret = true → (∀ b ∈ cZ.bytes, b = 0) ∧ cellNeedsZeroize cZ = false) := by
  have hnil : live = [] := by
    cases live with
    | nil => rfl
    | cons _ _ => simp [List.isEmpty] at hempty
  subst hnil
  have hall : ∀ cZ ∈ topZ.slots, cellNeedsZeroize cZ = false := by
    intro cZ hmem
    obtain ⟨sidx, hlt, rfl⟩ := List.getElem_of_mem hmem
    have gZ : topZ.slots[sidx]? = some topZ.slots[sidx] := List.getElem?_eq_getElem hlt
    rcases hf.hwiped sidx topZ.slots[sidx] gZ with hcz | ⟨x, hmx, _⟩
    · exact hcz
    · simp [varSetMem] at hmx
  refine ⟨(checkFrameWiped_eq_true_iff topZ).mpr hall, fun cZ hmem hsec => ?_⟩
  have hcz := hall cZ hmem
  exact ⟨(cellNeedsZeroize_eq_false_iff cZ).mp hcz hsec, hcz⟩

theorem frameSlotSim_to_outer {hZ : Heap} {topS topZ : StackFrame} {envS : Env} {live : VarSet}
    {remS remZ : StackFrames}
    (hf : FrameSlotSim hZ topS topZ envS live)
    (hrem : OuterFramesAligned remS remZ) :
    OuterFramesAligned (topS :: remS) (topZ :: remZ) := by
  refine .cons hf.hfid hf.hlen (fun i cS gS => ?_) hrem
  rcases hf.hslots i with ⟨gnS, _⟩ | ⟨cS', cZ, gS', gZ, halS, halZ, _, _, _, _, _, _, htag, _⟩
  · rw [gS] at gnS; cases gnS
  · rw [gS] at gS'; injection gS' with e; subst e
    exact ⟨cZ, gZ, by rw [halS, halZ], htag⟩

/-- Environment typing, secrecy, and stack-location invariant on `envS` (`= envZ`). -/
def EnvSecretInv (isSecretType : TypeTag → Bool) (Γ : TypeEnv)
    (promoted borrowedParams : VarSet)
    (hZ : Heap) (topS topZ : StackFrame) (remS remZ : StackFrames) (envS : Env) : Prop :=
  ∀ (z : VarId) (v : Val),
    envLookup envS z = some v →
    (assocGet Γ z).isSome = true ∧
    (if varSetMem z promoted then
      ∃ sidx cZ,
        v = .ptr (.stack topS.frameId sidx) ∧
        topZ.slots[sidx]? = some cZ ∧
        cZ.secret = isSecretVar isSecretType Γ z
    else if varSetMem z borrowedParams then
      if isSecretVar isSecretType Γ z then
        (∃ a cZ, v = .ptr (.heap a) ∧ hZ[a]? = some cZ ∧ cZ.secret = true) ∨
        (∃ fid sidx, v = .ptr (.stack fid sidx) ∧ fid < topS.frameId ∧
          FrozenCallerSlot hZ remS remZ fid sidx true)
      else
        (∀ a, (v = .ptr (.heap a) ∨ v = .resetTok a) →
          ∃ cZ, hZ[a]? = some cZ ∧ cZ.secret = false) ∧
        (∀ fid sidx, v = .ptr (.stack fid sidx) →
          fid < topS.frameId ∧ FrozenCallerSlot hZ remS remZ fid sidx false)
    else
      if isSecretVar isSecretType Γ z then
        ∃ a cZ, v = .ptr (.heap a) ∧ hZ[a]? = some cZ ∧ cZ.secret = true
      else
        ValNonSecret hZ v)

theorem envSecretInv_heapMono {isSecretType : TypeTag → Bool} {Γ : TypeEnv}
    {promoted borrowedParams : VarSet} {h₁ h₂ : Heap}
    {topS topZ : StackFrame} {remS remZ : StackFrames} {envS : Env}
    (henv : EnvSecretInv isSecretType Γ promoted borrowedParams h₁ topS topZ remS remZ envS)
    (hm : HeapSecretMono h₁ h₂) :
    EnvSecretInv isSecretType Γ promoted borrowedParams h₂ topS topZ remS remZ envS := by
  intro z v hv
  obtain ⟨hsome, hbody⟩ := henv z v hv
  refine ⟨hsome, ?_⟩
  by_cases hzp : varSetMem z promoted = true
  · simp only [hzp, ↓reduceIte] at hbody ⊢
    exact hbody
  · simp only [Bool.eq_false_iff.mpr hzp, Bool.false_eq_true, ↓reduceIte] at hbody ⊢
    by_cases hzb : varSetMem z borrowedParams = true
    · simp only [hzb, ↓reduceIte] at hbody ⊢
      by_cases hzs : isSecretVar isSecretType Γ z = true
      · simp only [hzs, ↓reduceIte] at hbody ⊢
        rcases hbody with ⟨a, c₁, hva, g1, hs1⟩ | ⟨fid, sidx, hvs, hlt, hfr⟩
        · obtain ⟨c₂, g2, hs2⟩ := hm a c₁ g1
          exact Or.inl ⟨a, c₂, hva, g2, hs2.trans hs1⟩
        · exact Or.inr ⟨fid, sidx, hvs, hlt, frozenCallerSlot_mono hm hfr⟩
      · simp only [Bool.eq_false_iff.mpr hzs, Bool.false_eq_true, ↓reduceIte] at hbody ⊢
        refine ⟨fun a ha => ?_, fun fid sidx hvs => ?_⟩
        · obtain ⟨c₁, g1, hs1⟩ := hbody.1 a ha
          obtain ⟨c₂, g2, hs2⟩ := hm a c₁ g1
          exact ⟨c₂, g2, hs2.trans hs1⟩
        · obtain ⟨hlt, hfr⟩ := hbody.2 fid sidx hvs
          exact ⟨hlt, frozenCallerSlot_mono hm hfr⟩
    · simp only [Bool.eq_false_iff.mpr hzb, Bool.false_eq_true, ↓reduceIte] at hbody ⊢
      by_cases hzs : isSecretVar isSecretType Γ z = true
      · simp only [hzs, ↓reduceIte] at hbody ⊢
        obtain ⟨a, c₁, hva, g1, hs1⟩ := hbody
        obtain ⟨c₂, g2, hs2⟩ := hm a c₁ g1
        exact ⟨a, c₂, hva, g2, hs2.trans hs1⟩
      · simp only [Bool.eq_false_iff.mpr hzs, Bool.false_eq_true, ↓reduceIte] at hbody ⊢
        exact valNonSecret_mono hm hbody

/-! ## Section 2b: Operational Memory & Stack Zeroization Step Lemmas -/

theorem validateLiveVal_secret_eq {hS hZ : Heap} {framesS framesZ : StackFrames}
    (hrel : HeapSecretRel hS hZ) (hfr : OuterFramesAligned framesS framesZ) (v : Val) :
    validateLiveVal hZ framesZ v = validateLiveVal hS framesS v := by
  unfold validateLiveVal
  cases v with
  | scalar _ | erased | resetTok _ | uninit => rfl
  | ptr l =>
    cases l with
    | heap a =>
      dsimp only []
      cases gS : hS[a]? with
      | none => rw [heapSecretRel_get_none hrel gS]
      | some cS =>
        obtain ⟨cZ, gZ, hr⟩ := heapSecretRel_get_some hrel gS
        rw [gZ]; simp [hr.halive, hr.hshell]
    | stack fid slot =>
      dsimp only []
      rcases outerFramesAligned_getStackCell_alive_tag hfr fid slot with
        ⟨gnS, gnZ⟩ | ⟨cS, cZ, gS, gZ, hal, _⟩
      · rw [gnS, gnZ]
      · rw [gS, gZ]; simp [hal]

theorem validateLiveVals_secret_eq {hS hZ : Heap} {framesS framesZ : StackFrames}
    (hrel : HeapSecretRel hS hZ) (hfr : OuterFramesAligned framesS framesZ) :
    ∀ (vs : List Val), validateLiveVals hZ framesZ vs = validateLiveVals hS framesS vs
  | [] => rfl
  | v :: rest => by
    unfold validateLiveVals
    rw [validateLiveVal_secret_eq hrel hfr v, validateLiveVals_secret_eq hrel hfr rest]

theorem validateLocalVal_secret_eq {hS hZ : Heap} {framesS framesZ : StackFrames}
    (hrel : HeapSecretRel hS hZ) (hfr : OuterFramesAligned framesS framesZ) (v : Val) :
    validateLocalVal hZ framesZ v = validateLocalVal hS framesS v := by
  unfold validateLocalVal
  cases v with
  | resetTok a =>
    dsimp only []
    cases gS : hS[a]? with
    | none => rw [heapSecretRel_get_none hrel gS]
    | some cS =>
      obtain ⟨cZ, gZ, hr⟩ := heapSecretRel_get_some hrel gS
      rw [gZ]; simp [hr.halive, hr.hshell, hr.hheader]
  | _ => exact validateLiveVal_secret_eq hrel hfr _

theorem validateLocalVals_secret_eq {hS hZ : Heap} {framesS framesZ : StackFrames}
    (hrel : HeapSecretRel hS hZ) (hfr : OuterFramesAligned framesS framesZ) :
    ∀ (vs : List Val), validateLocalVals hZ framesZ vs = validateLocalVals hS framesS vs
  | [] => rfl
  | v :: rest => by
    unfold validateLocalVals
    rw [validateLocalVal_secret_eq hrel hfr v, validateLocalVals_secret_eq hrel hfr rest]

theorem validateHeapStoredVal_secret_eq {hS hZ : Heap}
    (hrel : HeapSecretRel hS hZ) (v : Val) :
    validateHeapStoredVal hZ v = validateHeapStoredVal hS v := by
  unfold validateHeapStoredVal
  cases v with
  | scalar _ | erased | resetTok _ | uninit => rfl
  | ptr l =>
    cases l with
    | stack _ _ => rfl
    | heap a =>
      dsimp only []
      cases gS : hS[a]? with
      | none => rw [heapSecretRel_get_none hrel gS]
      | some cS =>
        obtain ⟨cZ, gZ, hr⟩ := heapSecretRel_get_some hrel gS
        rw [gZ]; simp [hr.halive, hr.hshell]

theorem validateHeapStoredVals_secret_eq {hS hZ : Heap}
    (hrel : HeapSecretRel hS hZ) :
    ∀ (vs : List Val), validateHeapStoredVals hZ vs = validateHeapStoredVals hS vs
  | [] => rfl
  | v :: rest => by
    unfold validateHeapStoredVals
    rw [validateHeapStoredVal_secret_eq hrel v, validateHeapStoredVals_secret_eq hrel rest]

theorem checkCalleeEntryParams_secret_eq {hS hZ : Heap} {framesS framesZ : StackFrames}
    (hrel : HeapSecretRel hS hZ) (hfr : OuterFramesAligned framesS framesZ) :
    ∀ (ps : List Param) (vs : List Val),
      checkCalleeEntryParams hZ framesZ ps vs = checkCalleeEntryParams hS framesS ps vs
  | [], [] => rfl
  | [], _ :: _ => rfl
  | _ :: _, [] => rfl
  | p :: ps, v :: vs => by
    unfold checkCalleeEntryParams
    rw [validateLiveVal_secret_eq hrel hfr v, checkCalleeEntryParams_secret_eq hrel hfr ps vs]
    cases p.own with
    | shared | borrowed => rfl
    | unique =>
      dsimp only []
      cases v with
      | scalar _ | erased | resetTok _ | uninit => rfl
      | ptr l =>
        cases l with
        | stack _ _ => rfl
        | heap a =>
          dsimp only []
          cases gS : hS[a]? with
          | none => rw [heapSecretRel_get_none hrel gS]
          | some cS =>
            obtain ⟨cZ, gZ, hr⟩ := heapSecretRel_get_some hrel gS
            rw [gZ]; simp [hr.halive, hr.hshell, hr.hheader]

theorem extractTag_secret_eq {hS hZ : Heap} {framesS framesZ : StackFrames}
    (hrel : HeapSecretRel hS hZ) (hfr : OuterFramesAligned framesS framesZ) (v : Val) :
    extractTag hZ framesZ v = extractTag hS framesS v := by
  unfold extractTag
  cases v with
  | scalar _ | resetTok _ | uninit | erased => rfl
  | ptr l =>
    dsimp only []
    unfold readLiveCell
    cases l with
    | heap a =>
      dsimp only []
      cases gS : hS[a]? with
      | none => rw [heapSecretRel_get_none hrel gS]
      | some cS =>
        obtain ⟨cZ, gZ, hr⟩ := heapSecretRel_get_some hrel gS
        rw [gZ]
        cases hal : cS.alive <;> cases hsh : cS.isResetShell <;>
          simp [Bind.bind, Except.bind, hr.halive, hr.hshell, hr.htag, hal, hsh]
    | stack fid slot =>
      dsimp only []
      rcases outerFramesAligned_getStackCell_alive_tag hfr fid slot with
        ⟨gnS, gnZ⟩ | ⟨cS, cZ, gS, gZ, hal, htag⟩
      · rw [gnS, gnZ]
      · rw [gS, gZ]
        cases halS : cS.alive <;>
          simp [Bind.bind, Except.bind, hal, htag, halS]

theorem validateReturnVal_secret_eq {hS hZ : Heap} {remS remZ : StackFrames}
    (hrel : HeapSecretRel hS hZ) (hrem : OuterFramesAligned remS remZ) (v : Val) :
    validateReturnVal hZ remZ v = validateReturnVal hS remS v := by
  unfold validateReturnVal
  cases v with
  | scalar _ | erased | resetTok _ | uninit => rfl
  | ptr l =>
    cases l with
    | heap a =>
      dsimp only []
      cases gS : hS[a]? with
      | none => rw [heapSecretRel_get_none hrel gS]
      | some cS =>
        obtain ⟨cZ, gZ, hr⟩ := heapSecretRel_get_some hrel gS
        rw [gZ]; simp [hr.halive, hr.hshell]
    | stack fid slot =>
      dsimp only []
      rw [outerFramesAligned_isFrameActive hrem fid]
      by_cases hact : isFrameActive remS fid = true
      · simp only [hact, ↓reduceIte]
        rcases outerFramesAligned_getStackCell_alive_tag hrem fid slot with
          ⟨gnS, gnZ⟩ | ⟨cS, cZ, gS, gZ, hal, _⟩
        · rw [gnS, gnZ]
        · rw [gS, gZ]; simp [hal]
      · simp [Bool.eq_false_iff.mpr hact]

/-- Reading any live variable `src` (satisfying `!varSetMem src promoted || varSetMem src live`)
    yields cells in `sS` and `sZ` with identical `header`, `tag`, `fields`, and `bytes`. -/
theorem readLiveCell_payload_sim {isSecretType : TypeTag → Bool} {Γ : TypeEnv}
    {promoted borrowedParams live : VarSet} {hS hZ : Heap}
    {topS topZ : StackFrame} {remS remZ : StackFrames} {envS : Env}
    (hrel : HeapSecretRel hS hZ) (hsecH : SecretHeapInv hZ)
    (hf : FrameSlotSim hZ topS topZ envS live)
    (henv : EnvSecretInv isSecretType Γ promoted borrowedParams hZ topS topZ remS remZ envS)
    {src : VarId} {v : Val} {cS : ObjCell}
    (hprom_ok : (!varSetMem src promoted || varSetMem src live) = true)
    (hlook : envLookup envS src = some v)
    (hreadS : readLiveCell hS (topS :: remS) v = .ok cS) :
    ∃ cZ,
      readLiveCell hZ (topZ :: remZ) v = .ok cZ ∧
      cZ.header = cS.header ∧
      cZ.tag = cS.tag ∧
      cZ.fields = cS.fields ∧
      cZ.bytes = cS.bytes ∧
      (∀ fv ∈ cZ.fields, ValNonSecret hZ fv) := by
  have ⟨_, hcls⟩ := henv src v hlook
  by_cases hsp : varSetMem src promoted = true
  · have hsl : varSetMem src live = true := by simp [hsp] at hprom_ok; exact hprom_ok
    obtain ⟨sidx, cS0, cZ0, hlook0, gS0, gZ0, hflds, hbts, _⟩ := hf.hlive src hsl
    rw [hlook] at hlook0; injection hlook0 with hv; subst hv
    rcases hf.hslots sidx with ⟨gnS, _⟩ | ⟨cS1, cZ1, gS1, gZ1, halS, halZ, _, hhdrS, hhdrZ, _, _, _, htag, hpub⟩
    · rw [gS0] at gnS; cases gnS
    · rw [gS0] at gS1; injection gS1 with e1; subst e1
      rw [gZ0] at gZ1; injection gZ1 with e2; subst e2
      have hrS : readLiveCell hS (topS :: remS) (.ptr (.stack topS.frameId sidx)) = .ok cS0 := by
        unfold readLiveCell getStackCell; simp [gS0, halS]
      rw [hrS] at hreadS; injection hreadS with ec; subst ec
      refine ⟨cZ0, ?_, by rw [hhdrZ, hhdrS], htag, hflds, hbts, hpub⟩
      unfold readLiveCell getStackCell
      simp [hf.hfid, gZ0, halZ]
  · simp only [Bool.eq_false_iff.mpr hsp, Bool.false_eq_true, ↓reduceIte] at hcls
    have hheapCase : ∀ a, v = .ptr (.heap a) →
        ∃ cZ, readLiveCell hZ (topZ :: remZ) v = .ok cZ ∧
          cZ.header = cS.header ∧ cZ.tag = cS.tag ∧ cZ.fields = cS.fields ∧ cZ.bytes = cS.bytes ∧
          (∀ fv ∈ cZ.fields, ValNonSecret hZ fv) := by
      intro a hva; subst hva
      unfold readLiveCell at hreadS; dsimp only [] at hreadS
      cases gS : hS[a]? with
      | none => rw [gS] at hreadS; cases hreadS
      | some cS0 =>
        rw [gS] at hreadS; dsimp only [] at hreadS
        by_cases hbad : (!cS0.alive || cS0.isResetShell) = true
        · simp [hbad] at hreadS
        · simp only [Bool.eq_false_iff.mpr hbad, Bool.false_eq_true, ↓reduceIte, Except.ok.injEq] at hreadS
          subst hreadS
          have halS : cS0.alive = true := by cases h1 : cS0.alive <;> simp_all
          have hshS : cS0.isResetShell = false := by cases h2 : cS0.isResetShell <;> simp_all
          obtain ⟨cZ, gZ, hr⟩ := heapSecretRel_get_some hrel gS
          have halZ : cZ.alive = true := hr.halive.trans halS
          have hshZ : cZ.isResetShell = false := hr.hshell.trans hshS
          refine ⟨cZ, ?_, hr.hheader, hr.htag, hr.hfields halS hshS, hr.hbytes halS hshS,
            hsecH.hfields_pub a cZ gZ halZ hshZ⟩
          unfold readLiveCell; dsimp only []; rw [gZ]; simp [halZ, hshZ]
    have hcallerStackCase : ∀ fid sidx sec, v = .ptr (.stack fid sidx) →
        fid < topS.frameId → FrozenCallerSlot hZ remS remZ fid sidx sec →
        ∃ cZ, readLiveCell hZ (topZ :: remZ) v = .ok cZ ∧
          cZ.header = cS.header ∧ cZ.tag = cS.tag ∧ cZ.fields = cS.fields ∧ cZ.bytes = cS.bytes ∧
          (∀ fv ∈ cZ.fields, ValNonSecret hZ fv) := by
      intro fid sidx sec hvs hlt hfr; subst hvs
      obtain ⟨cS0, cZ0, gS0, gZ0, halS, halZ, _, _, hhdrZ, hhdrS, _, _, _, htag, hflds, hbts, hpub⟩ := hfr
      have hneS : (topS.frameId == fid) = false := beq_eq_false_iff_ne.mpr (by omega)
      have hneZ : (topZ.frameId == fid) = false := by rw [hf.hfid]; exact hneS
      have hrS : readLiveCell hS (topS :: remS) (.ptr (.stack fid sidx)) = .ok cS0 := by
        unfold readLiveCell getStackCell; simp [hneS, gS0, halS]
      rw [hrS] at hreadS; injection hreadS with ec; subst ec
      refine ⟨cZ0, ?_, by rw [hhdrZ, hhdrS], htag, hflds, hbts, hpub⟩
      unfold readLiveCell getStackCell; simp [hneZ, gZ0, halZ]
    by_cases hsb : varSetMem src borrowedParams = true
    · simp only [hsb, ↓reduceIte] at hcls
      by_cases hss : isSecretVar isSecretType Γ src = true
      · simp only [hss, ↓reduceIte] at hcls
        rcases hcls with ⟨a, _, hva, _, _⟩ | ⟨fid, sidx, hvs, hlt, hfr⟩
        · exact hheapCase a hva
        · exact hcallerStackCase fid sidx true hvs hlt hfr
      · simp only [Bool.eq_false_iff.mpr hss, Bool.false_eq_true, ↓reduceIte] at hcls
        cases v with
        | scalar _ | erased | resetTok _ | uninit =>
          simp [readLiveCell] at hreadS
        | ptr l =>
          cases l with
          | heap a => exact hheapCase a rfl
          | stack fid sidx =>
            obtain ⟨hlt, hfr⟩ := hcls.2 fid sidx rfl
            exact hcallerStackCase fid sidx false rfl hlt hfr
    · simp only [Bool.eq_false_iff.mpr hsb, Bool.false_eq_true, ↓reduceIte] at hcls
      by_cases hss : isSecretVar isSecretType Γ src = true
      · simp only [hss, ↓reduceIte] at hcls
        obtain ⟨a, _, hva, _, _⟩ := hcls
        exact hheapCase a hva
      · simp only [Bool.eq_false_iff.mpr hss, Bool.false_eq_true, ↓reduceIte] at hcls
        cases v with
        | scalar _ | erased | resetTok _ | uninit =>
          simp [readLiveCell] at hreadS
        | ptr l =>
          cases l with
          | heap a => exact hheapCase a rfl
          | stack _ _ => exact False.elim hcls.1

/-- Deep Perceus `decHeapAddr` on a non-secret root cell (`secret = false`) executes identically on
    `hS` and `hZ`, preserving `HeapSecretRel`, `SecretHeapInv`, and `HeapSecretMono`. -/
theorem decHeapAddr_nonSecret_sim :
    ∀ (fuel addr n : Nat) {hS hS' hZ : Heap},
      HeapSecretRel hS hZ →
      SecretHeapInv hZ →
      (∀ cZ, hZ[addr]? = some cZ → cZ.alive = true → cZ.secret = false) →
      decHeapAddr fuel addr n hS = .ok hS' →
      ∃ hZ',
        decHeapAddr fuel addr n hZ = .ok hZ' ∧
        HeapSecretRel hS' hZ' ∧
        SecretHeapInv hZ' ∧
        HeapSecretMono hZ hZ'
  | 0, _, _, _, _, _, _, _, _, hok => by simp [decHeapAddr] at hok
  | fuel' + 1, addr, n, hS, hS', hZ, hrel, hsecH, hrootPub, hok => by
    unfold decHeapAddr at hok ⊢
    cases gS : hS[addr]? with
    | none => rw [gS] at hok; simp at hok
    | some cS =>
      rw [gS] at hok; dsimp only [] at hok
      obtain ⟨cZ, gZ, hr⟩ := heapSecretRel_get_some hrel gS
      rw [gZ]; dsimp only []
      by_cases hdead : (!cS.alive) = true
      · simp [hdead] at hok
      have halS : cS.alive = true := by cases h1 : cS.alive <;> simp_all
      have halZ : cZ.alive = true := hr.halive.trans halS
      have hnotS : (!cS.alive) = false := by simp [halS]
      have hnotZ : (!cZ.alive) = false := by simp [halZ]
      rw [hnotS] at hok; rw [hnotZ]
      simp only [Bool.false_eq_true, ↓reduceIte] at hok ⊢
      have hcZ_pub : cZ.secret = false := hrootPub cZ gZ halZ
      rw [hr.hheader]
      cases hhdr : cS.header with
      | nonHeapZeroRC =>
        rw [hhdr] at hok; simp only [Except.ok.injEq] at hok; subst hok
        exact ⟨hZ, rfl, hrel, hsecH, heapSecretMono_refl hZ⟩
      | heapRC rc =>
        rw [hhdr] at hok; dsimp only [] at hok ⊢
        by_cases hlt1 : rc < n
        · simp [hlt1] at hok
        simp only [hlt1, ↓reduceIte] at hok ⊢
        by_cases hlt2 : n < rc
        · simp only [hlt2, ↓reduceIte, Except.ok.injEq] at hok; subst hok
          let newS := { cS with header := .heapRC (rc - n) }
          let newZ := { cZ with header := .heapRC (rc - n) }
          have hrel' : HeapSecretRel (hS.set addr newS) (hZ.set addr newZ) :=
            heapSecretRel_set hrel gS gZ
              ⟨hr.hcS_noSec, hr.halive, rfl, hr.hkind, hr.htag, hr.hshell, hr.hfields, hr.hbytes⟩
          have hmono : HeapSecretMono hZ (hZ.set addr newZ) :=
            heapSecretMono_set gZ rfl
          have hsecH' : SecretHeapInv (hZ.set addr newZ) := {
            hlive_uniq := fun j cj gj hsec hal => by
              rcases list_getElem?_set_cases hZ addr j newZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
              · dsimp only [newZ] at hsec; rw [hcZ_pub] at hsec; cases hsec
              · exact hsecH.hlive_uniq j cj gj0 hsec hal
            hdead_wiped := fun j cj gj hsec hdead' => by
              rcases list_getElem?_set_cases hZ addr j newZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
              · dsimp only [newZ] at hsec; rw [hcZ_pub] at hsec; cases hsec
              · exact hsecH.hdead_wiped j cj gj0 hsec hdead'
            hfields_pub := fun j cj gj hal hsh v hv => by
              rcases list_getElem?_set_cases hZ addr j newZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
              · exact valNonSecret_mono hmono (hsecH.hfields_pub addr cZ gZ halZ hsh v hv)
              · exact valNonSecret_mono hmono (hsecH.hfields_pub j cj gj0 hal hsh v hv)
          }
          simp only [hlt2, ↓reduceIte]
          exact ⟨hZ.set addr newZ, rfl, hrel', hsecH', hmono⟩
        simp only [hlt2, ↓reduceIte] at hok ⊢
        have hczS : cellNeedsZeroize cS = false := by
          unfold cellNeedsZeroize; simp [hr.hcS_noSec]
        have hczZ : cellNeedsZeroize cZ = false := by
          unfold cellNeedsZeroize; simp [hcZ_pub]
        simp only [hczS, hczZ, Bool.false_eq_true, ↓reduceIte] at hok ⊢
        let deadS : ObjCell := { cS with alive := false, header := .heapRC 0, isResetShell := false }
        let deadZ : ObjCell := { cZ with alive := false, header := .heapRC 0, isResetShell := false }
        have hrel1 : HeapSecretRel (hS.set addr deadS) (hZ.set addr deadZ) :=
          heapSecretRel_set hrel gS gZ
            ⟨hr.hcS_noSec, rfl, rfl, hr.hkind, hr.htag, rfl,
             (fun h => by cases h), (fun h => by cases h)⟩
        have hmono1 : HeapSecretMono hZ (hZ.set addr deadZ) :=
          heapSecretMono_set gZ rfl
        have hsecH1 : SecretHeapInv (hZ.set addr deadZ) := {
          hlive_uniq := fun j cj gj hsec hal => by
            rcases list_getElem?_set_cases hZ addr j deadZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
            · cases hal
            · exact hsecH.hlive_uniq j cj gj0 hsec hal
          hdead_wiped := fun j cj gj hsec hdead' => by
            rcases list_getElem?_set_cases hZ addr j deadZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
            · dsimp only [deadZ] at hsec; rw [hcZ_pub] at hsec; cases hsec
            · exact hsecH.hdead_wiped j cj gj0 hsec hdead'
          hfields_pub := fun j cj gj hal hsh v hv => by
            rcases list_getElem?_set_cases hZ addr j deadZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
            · cases hal
            · exact valNonSecret_mono hmono1 (hsecH.hfields_pub j cj gj0 hal hsh v hv)
        }
        rw [hr.hshell]
        by_cases hshS : cS.isResetShell = true
        · simp only [hshS, ↓reduceIte, Except.ok.injEq] at hok; subst hok
          simp only [hshS, ↓reduceIte]
          exact ⟨hZ.set addr deadZ, rfl, hrel1, hsecH1, hmono1⟩
        · have hshSf : cS.isResetShell = false := Bool.eq_false_iff.mpr hshS
          have hshZf : cZ.isResetShell = false := hr.hshell.trans hshSf
          simp only [hshSf, Bool.false_eq_true, ↓reduceIte] at hok ⊢
          have hkids_pub : ∀ v ∈ cS.fields, ValNonSecret (hZ.set addr deadZ) v := by
            intro v hv
            rw [← hr.hfields halS hshSf] at hv
            exact valNonSecret_mono hmono1 (hsecH.hfields_pub addr cZ gZ halZ hshZf v hv)
          have hfold : ∀ (vs : List Val) {curS curZ : Heap},
              HeapSecretRel curS curZ →
              SecretHeapInv curZ →
              HeapSecretMono (hZ.set addr deadZ) curZ →
              (∀ v ∈ vs, ValNonSecret curZ v) →
              vs.foldlM (fun hAcc v =>
                match v with
                | .ptr (.heap childAddr) => decHeapAddr fuel' childAddr 1 hAcc
                | .ptr (.stack _ _) => .error .danglingStackEscape
                | .resetTok _ => .error .useAfterFree
                | .uninit | .scalar _ | .erased => .ok hAcc) curS = .ok hS' →
              ∃ outZ,
                vs.foldlM (fun hAcc v =>
                  match v with
                  | .ptr (.heap childAddr) => decHeapAddr fuel' childAddr 1 hAcc
                  | .ptr (.stack _ _) => .error .danglingStackEscape
                  | .resetTok _ => .error .useAfterFree
                  | .uninit | .scalar _ | .erased => .ok hAcc) curZ = .ok outZ ∧
                HeapSecretRel hS' outZ ∧
                SecretHeapInv outZ ∧
                HeapSecretMono (hZ.set addr deadZ) outZ := by
            intro vs
            induction vs with
            | nil =>
              intro curS curZ hrC hsC hmC _ hf0
              simp only [List.foldlM_nil, Pure.pure, Except.pure, Except.ok.injEq] at hf0
              subst hf0
              exact ⟨curZ, rfl, hrC, hsC, hmC⟩
            | cons v rest ih =>
              intro curS curZ hrC hsC hmC hvpub hf0
              simp only [List.foldlM_cons] at hf0 ⊢
              cases v with
              | uninit | scalar _ | erased =>
                exact ih hrC hsC hmC (fun u hu => hvpub u (List.Mem.tail _ hu)) hf0
              | resetTok _ => simp [Bind.bind, Except.bind] at hf0
              | ptr l =>
                cases l with
                | stack _ _ => simp [Bind.bind, Except.bind] at hf0
                | heap ca =>
                  dsimp only [Bind.bind, Except.bind] at hf0 ⊢
                  cases hdS : decHeapAddr fuel' ca 1 curS with
                  | error _ => rw [hdS] at hf0; cases hf0
                  | ok midS =>
                    rw [hdS] at hf0; dsimp only [] at hf0
                    have hca_pub : ∀ cc, curZ[ca]? = some cc → cc.alive = true → cc.secret = false := by
                      intro cc gcc _
                      obtain ⟨cc0, gcc0, hcc0⟩ := (hvpub (.ptr (.heap ca)) (List.Mem.head _)).2 ca (Or.inl rfl)
                      rw [gcc] at gcc0; injection gcc0 with e; subst e; exact hcc0
                    obtain ⟨midZ, hdZ, hrMid, hsMid, hmMid⟩ :=
                      decHeapAddr_nonSecret_sim fuel' ca 1 hrC hsC hca_pub hdS
                    rw [hdZ]; dsimp only []
                    exact ih hrMid hsMid (heapSecretMono_trans hmC hmMid)
                      (fun u hu => valNonSecret_mono hmMid (hvpub u (List.Mem.tail _ hu))) hf0
          obtain ⟨outZ, hout, hrelOut, hsecOut, hmOut⟩ :=
            hfold cS.fields hrel1 hsecH1 (heapSecretMono_refl _) hkids_pub hok
          have houtZ : cZ.fields.foldlM (fun hAcc v =>
              match v with
              | .ptr (.heap childAddr) => decHeapAddr fuel' childAddr 1 hAcc
              | .ptr (.stack _ _) => .error .danglingStackEscape
              | .resetTok _ => .error .useAfterFree
              | .uninit | .scalar _ | .erased => .ok hAcc) (hZ.set addr deadZ) = .ok outZ := by
            rw [hr.hfields halS hshSf]; exact hout
          exact ⟨outZ, houtZ, hrelOut, hsecOut, heapSecretMono_trans hmono1 hmOut⟩

theorem decFieldVals_nonSecret_sim {fuel : Nat} {vals : List Val} {hS hS' hZ : Heap}
    (hrel : HeapSecretRel hS hZ) (hsecH : SecretHeapInv hZ)
    (hpub : ∀ v ∈ vals, ValNonSecret hZ v)
    (hok : decFieldVals fuel vals hS = .ok hS') :
    ∃ hZ',
      decFieldVals fuel vals hZ = .ok hZ' ∧
      HeapSecretRel hS' hZ' ∧
      SecretHeapInv hZ' ∧
      HeapSecretMono hZ hZ' := by
  unfold decFieldVals at hok ⊢
  induction vals generalizing hS hZ with
  | nil =>
    simp only [List.foldlM_nil, Pure.pure, Except.pure, Except.ok.injEq] at hok
    subst hok
    exact ⟨hZ, rfl, hrel, hsecH, heapSecretMono_refl hZ⟩
  | cons v rest ih =>
    simp only [List.foldlM_cons] at hok ⊢
    cases v with
    | uninit | scalar _ | erased =>
      exact ih hrel hsecH (fun u hu => hpub u (List.Mem.tail _ hu)) hok
    | resetTok _ => simp [Bind.bind, Except.bind] at hok
    | ptr l =>
      cases l with
      | stack _ _ => simp [Bind.bind, Except.bind] at hok
      | heap ca =>
        dsimp only [Bind.bind, Except.bind] at hok ⊢
        cases hdS : decHeapAddr fuel ca 1 hS with
        | error _ => rw [hdS] at hok; cases hok
        | ok midS =>
          rw [hdS] at hok; dsimp only [] at hok
          have hca_pub : ∀ cc, hZ[ca]? = some cc → cc.alive = true → cc.secret = false := by
            intro cc gcc _
            obtain ⟨cc0, gcc0, hcc0⟩ := (hpub (.ptr (.heap ca)) (List.Mem.head _)).2 ca (Or.inl rfl)
            rw [gcc] at gcc0; injection gcc0 with e; subst e; exact hcc0
          obtain ⟨midZ, hdZ, hrMid, hsMid, hmMid⟩ :=
            decHeapAddr_nonSecret_sim fuel ca 1 hrel hsecH hca_pub hdS
          rw [hdZ]; dsimp only []
          obtain ⟨outZ, hout, hrOut, hsOut, hmOut⟩ :=
            ih hrMid hsMid (fun u hu => valNonSecret_mono hmMid (hpub u (List.Mem.tail _ hu))) hok
          exact ⟨outZ, hout, hrOut, hsOut, heapSecretMono_trans hmMid hmOut⟩

/-- Lowering an owned heap `@[secret]` drop (`dec x 1` or `del x`) to `execWipeFree` succeeds in
    1-to-1 lockstep, zeroing 100% of payload bytes (`bytes := List.replicate len 0`,
    `cellNeedsZeroize wipedCell = false`) and preserving `HeapSecretRel` and `SecretHeapInv`. -/
theorem execWipeFree_of_secret_drop {hS hS' hZ : Heap} {framesS : StackFrames}
    {a : Nat} {cZ : ObjCell} {p : Bool}
    (hrel : HeapSecretRel hS hZ) (hsecH : SecretHeapInv hZ)
    (gZ : hZ[a]? = some cZ) (hcZ_sec : cZ.secret = true)
    (hdropS : execDec hS framesS (.ptr (.heap a)) 1 p = .ok hS' ∨
              execDel hS (.ptr (.heap a)) = .ok hS') :
    ∃ hZ',
      execWipeFree hZ (.ptr (.heap a)) = .ok hZ' ∧
      HeapSecretRel hS' hZ' ∧
      SecretHeapInv hZ' ∧
      HeapSecretMono hZ hZ' := by
  have ⟨cS, gS, hr, halS, hEqS'⟩ :
      ∃ cS, hS[a]? = some cS ∧ HeapCellSecretRel cS cZ ∧ cS.alive = true ∧
        hS' = hS.set a { cS with alive := false, header := .heapRC 0, isResetShell := false } := by
    rcases hrel.hcells a with ⟨_, gnZ⟩ | ⟨cS, cZ', gS, gZ', hr⟩
    · rw [gZ] at gnZ; cases gnZ
    · rw [gZ] at gZ'; injection gZ' with e; subst e
      rcases hdropS with hdec | hdel
      · unfold execDec at hdec
        have h10 : (1 == 0) = false := rfl
        simp only [h10, Bool.false_eq_true, ↓reduceIte] at hdec
        cases hlenS : hS.length with
        | zero =>
          have hlt := (sec_getElem?_isSome_iff_lt hS a).mp ⟨cS, gS⟩
          omega
        | succ fl =>
          rw [hlenS] at hdec
          unfold decHeapAddr at hdec
          rw [gS] at hdec; dsimp only [] at hdec
          by_cases hdead : (!cS.alive) = true
          · simp [hdead] at hdec
          have halS : cS.alive = true := by cases h1 : cS.alive <;> simp_all
          have halZ : cZ.alive = true := hr.halive.trans halS
          obtain ⟨hhdrZ, hshZ, hfldsZ⟩ := hsecH.hlive_uniq a cZ gZ hcZ_sec halZ
          have hhdrS : cS.header = .heapRC 1 := hr.hheader.symm.trans hhdrZ
          have hshS : cS.isResetShell = false := hr.hshell.symm.trans hshZ
          have hfldsS : cS.fields = [] := (hr.hfields halS hshS).symm.trans hfldsZ
          have hczS : cellNeedsZeroize cS = false := by
            unfold cellNeedsZeroize; simp [hr.hcS_noSec]
          have hnotS : (!cS.alive) = false := by simp [halS]
          rw [hnotS, hhdrS] at hdec
          dsimp only [] at hdec
          simp only [Nat.lt_irrefl, ↓reduceIte, hczS, Bool.false_eq_true, hshS] at hdec
          let deadS0 := hS.set a { cS with alive := false, header := .heapRC 0, isResetShell := false }
          change List.foldlM _ deadS0 cS.fields = Except.ok hS' at hdec
          rw [hfldsS] at hdec
          simp only [List.foldlM_nil, Pure.pure, Except.pure, Except.ok.injEq] at hdec
          exact ⟨cS, gS, hr, halS, hdec.symm⟩
      · unfold execDel at hdel; dsimp only [] at hdel
        rw [gS] at hdel; dsimp only [] at hdel
        by_cases hdead : (!cS.alive) = true
        · simp [hdead] at hdel
        have halS : cS.alive = true := by cases h1 : cS.alive <;> simp_all
        have halZ : cZ.alive = true := hr.halive.trans halS
        obtain ⟨hhdrZ, _, _⟩ := hsecH.hlive_uniq a cZ gZ hcZ_sec halZ
        have hhdrS : cS.header = .heapRC 1 := hr.hheader.symm.trans hhdrZ
        have hczS : cellNeedsZeroize cS = false := by
          unfold cellNeedsZeroize; simp [hr.hcS_noSec]
        have hnotS : (!cS.alive) = false := by simp [halS]
        rw [hnotS, hhdrS] at hdel
        simp only [Bool.false_eq_true, ↓reduceIte, bne_self_eq_false, hczS, Except.ok.injEq] at hdel
        exact ⟨cS, gS, hr, halS, hdel.symm⟩
  subst hEqS'
  have halZ : cZ.alive = true := hr.halive.trans halS
  obtain ⟨hhdrZ, hshZ, hfldsZ⟩ := hsecH.hlive_uniq a cZ gZ hcZ_sec halZ
  let wipedZ : ObjCell := {
    cZ with
    alive := false
    header := .heapRC 0
    fields := List.replicate cZ.fields.length .erased
    bytes := List.replicate cZ.bytes.length 0
    isResetShell := false
  }
  have hwipe_ok : execWipeFree hZ (.ptr (.heap a)) = .ok (hZ.set a wipedZ) := by
    unfold execWipeFree; dsimp only []
    rw [gZ]; dsimp only []
    simp [halZ, hhdrZ, hshZ, hfldsZ, wipedZ, decFieldVals, Pure.pure, Except.pure]
  have hrel' : HeapSecretRel
      (hS.set a { cS with alive := false, header := .heapRC 0, isResetShell := false })
      (hZ.set a wipedZ) :=
    heapSecretRel_set hrel gS gZ
      ⟨hr.hcS_noSec, rfl, rfl, hr.hkind, hr.htag, rfl,
       (fun h => by cases h), (fun h => by cases h)⟩
  have hmono : HeapSecretMono hZ (hZ.set a wipedZ) :=
    heapSecretMono_set gZ rfl
  have hwiped_cz : cellNeedsZeroize wipedZ = false :=
    (cellNeedsZeroize_eq_false_iff wipedZ).mpr (fun _ _ hb => List.eq_of_mem_replicate hb)
  have hsecH' : SecretHeapInv (hZ.set a wipedZ) := {
    hlive_uniq := fun j cj gj hsec hal => by
      rcases list_getElem?_set_cases hZ a j wipedZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
      · cases hal
      · exact hsecH.hlive_uniq j cj gj0 hsec hal
    hdead_wiped := fun j cj gj hsec hdead' => by
      rcases list_getElem?_set_cases hZ a j wipedZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
      · exact hwiped_cz
      · exact hsecH.hdead_wiped j cj gj0 hsec hdead'
    hfields_pub := fun j cj gj hal hsh v hv => by
      rcases list_getElem?_set_cases hZ a j wipedZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
      · cases hal
      · exact valNonSecret_mono hmono (hsecH.hfields_pub j cj gj0 hal hsh v hv)
  }
  exact ⟨hZ.set a wipedZ, hwipe_ok, hrel', hsecH', hmono⟩

/-- Stack-slot zeroization `execWipeStack` on a live promoted `@[secret]` variable `x` zeroes
    100% of `bytes` in `topZ`, erases `x` from `live`, and preserves `FrameSlotSim` and `EnvSecretInv`. -/
theorem execWipeStack_of_secret_drop {isSecretType : TypeTag → Bool} {Γ : TypeEnv}
    {promoted borrowedParams live : VarSet} {hZ : Heap}
    {topS topZ : StackFrame} {remS remZ : StackFrames} {envS : Env} {x : VarId}
    (hf : FrameSlotSim hZ topS topZ envS live)
    (henv : EnvSecretInv isSecretType Γ promoted borrowedParams hZ topS topZ remS remZ envS)
    (hxp : varSetMem x promoted = true)
    (hxl : varSetMem x live = true) :
    ∃ v topZ',
      envLookup envS x = some v ∧
      execWipeStack (topZ :: remZ) v = .ok (topZ' :: remZ) ∧
      FrameSlotSim hZ topS topZ' envS (varSetErase x live) ∧
      EnvSecretInv isSecretType Γ promoted borrowedParams
        hZ topS topZ' remS remZ envS := by
  obtain ⟨sidx, cS, cZ, hlook, gS, gZ, hflds, hbts, huniq⟩ := hf.hlive x hxl
  have hltS : sidx < topS.slots.length := (sec_getElem?_isSome_iff_lt topS.slots sidx).mp ⟨cS, gS⟩
  have hltZ : sidx < topZ.slots.length := by rw [hf.hlen]; exact hltS
  rcases hf.hslots sidx with ⟨gnS, _⟩ |
    ⟨cS1, cZ1, gS1, gZ1, halS, halZ, hcS_ns, hhdrS, hhdrZ, hshS, hshZ, hkind, htag, _⟩
  · rw [gS] at gnS; cases gnS
  rw [gS] at gS1; injection gS1 with e1; subst e1
  rw [gZ] at gZ1; injection gZ1 with e2; subst e2
  let wiped : ObjCell := {
    cZ with
    fields := List.replicate cZ.fields.length .erased
    bytes := List.replicate cZ.bytes.length 0
  }
  let topZ' : StackFrame := { topZ with slots := topZ.slots.set sidx wiped }
  have hwipe : execWipeStack (topZ :: remZ) (.ptr (.stack topS.frameId sidx)) = .ok (topZ' :: remZ) := by
    unfold execWipeStack getStackCell setStackCell
    rw [hf.hfid]
    simp only [beq_self_eq_true, ↓reduceIte]
    rw [gZ]
    simp [halZ, hltZ, wiped, topZ', hf.hfid]
  have hwiped_cz : cellNeedsZeroize wiped = false := by
    dsimp only [wiped]
    exact cellNeedsZeroize_replicate_zero
      { cZ with fields := List.replicate cZ.fields.length .erased } cZ.bytes.length
  have hf' : FrameSlotSim hZ topS topZ' envS (varSetErase x live) := {
    hfid := hf.hfid
    hlen := by dsimp only [topZ']; simp [hf.hlen]
    hslots := fun i => by
      by_cases his : i = sidx
      · subst his
        refine Or.inr ⟨cS, wiped, gS, list_getElem?_set_same topZ.slots i wiped cZ gZ,
          halS, halZ, hcS_ns, hhdrS, hhdrZ, hshS, hshZ, hkind, htag, ?_⟩
        intro fv hfv
        dsimp only [wiped] at hfv
        have hfe := List.eq_of_mem_replicate hfv
        subst hfe; exact valNonSecret_erased hZ
      · dsimp only [topZ']
        rw [list_getElem?_set_diff topZ.slots sidx i wiped his]
        exact hf.hslots i
    hlive := fun y hy => by
      obtain ⟨hy_ne, hyl⟩ := (varSetMem_erase_iff y x live).mp hy
      obtain ⟨sy, cSy, cZy, hly, gSy, gZy, hfy, hby, huy⟩ := hf.hlive y hyl
      have hsy_ne : sy ≠ sidx := by
        intro heq; subst heq
        exact huniq y hyl hy_ne hly
      refine ⟨sy, cSy, cZy, hly, gSy, ?_, hfy, hby, fun u hu hu_ne => ?_⟩
      · dsimp only [topZ']
        rw [list_getElem?_set_diff topZ.slots sidx sy wiped hsy_ne]; exact gZy
      · exact huy u ((varSetMem_erase_iff u x live).mp hu).2 hu_ne
    hwiped := fun i ci gi => by
      dsimp only [topZ'] at gi
      rcases list_getElem?_set_cases topZ.slots sidx i wiped cZ ci gZ gi with
        ⟨_, rfl⟩ | ⟨his, gi0⟩
      · exact Or.inl hwiped_cz
      · rcases hf.hwiped i ci gi0 with hcz | ⟨y, hyl, hly⟩
        · exact Or.inl hcz
        · have hy_ne : y ≠ x := by
            intro heq; subst heq
            rw [hlook] at hly; cases hly
            exact his rfl
          exact Or.inr ⟨y, (varSetMem_erase_iff y x live).mpr ⟨hy_ne, hyl⟩, hly⟩
  }
  have henv' : EnvSecretInv isSecretType Γ promoted borrowedParams
      hZ topS topZ' remS remZ envS := by
    intro z vz hvz
    obtain ⟨hsome, hbody⟩ := henv z vz hvz
    refine ⟨hsome, ?_⟩
    by_cases hzp : varSetMem z promoted = true
    · simp only [hzp, ↓reduceIte] at hbody ⊢
      obtain ⟨sz, cZz, hv_eq, gZz, hsec_z⟩ := hbody
      by_cases hsz : sz = sidx
      · subst hsz
        rw [gZ] at gZz; injection gZz with ec; subst ec
        exact ⟨sz, wiped, hv_eq, list_getElem?_set_same topZ.slots sz wiped cZ gZ, hsec_z⟩
      · refine ⟨sz, cZz, hv_eq, ?_, hsec_z⟩
        dsimp only [topZ']
        rw [list_getElem?_set_diff topZ.slots sidx sz wiped hsz]; exact gZz
    · simp only [Bool.eq_false_iff.mpr hzp, Bool.false_eq_true, ↓reduceIte] at hbody ⊢
      have _ := hxp
      exact hbody
  exact ⟨.ptr (.stack topS.frameId sidx), topZ', hlook, hwipe, hf', henv'⟩

/-- Dropping a live promoted NON-secret variable `x` (`isSecretVar isSecretType Γ x = false`)
    erases `x` from `live` with zero changes to `topZ`, because `cZ.secret = false` already
    satisfies `cellNeedsZeroize cZ = false`. -/
theorem frameSlotSim_erase_nonSecret {isSecretType : TypeTag → Bool} {Γ : TypeEnv}
    {promoted borrowedParams live : VarSet} {hZ : Heap}
    {topS topZ : StackFrame} {remS remZ : StackFrames} {envS : Env} {x : VarId}
    (hf : FrameSlotSim hZ topS topZ envS live)
    (henv : EnvSecretInv isSecretType Γ promoted borrowedParams hZ topS topZ remS remZ envS)
    (hxp : varSetMem x promoted = true)
    (hxl : varSetMem x live = true)
    (hxpub : isSecretVar isSecretType Γ x = false) :
    FrameSlotSim hZ topS topZ envS (varSetErase x live) := by
  obtain ⟨sidx, _, cZ, hlook, _, gZ, _, _, _⟩ := hf.hlive x hxl
  have ⟨_, hcls⟩ := henv x _ hlook
  simp only [hxp, ↓reduceIte] at hcls
  obtain ⟨sidx2, cZ2, hv2, gZ2, hsec2⟩ := hcls
  cases hv2
  rw [gZ] at gZ2; injection gZ2 with ec; subst ec
  rw [hxpub] at hsec2
  have hcz0 : cellNeedsZeroize cZ = false := by
    unfold cellNeedsZeroize; simp [hsec2]
  exact {
    hfid := hf.hfid
    hlen := hf.hlen
    hslots := hf.hslots
    hlive := fun y hy => by
      obtain ⟨_, hyl⟩ := (varSetMem_erase_iff y x live).mp hy
      obtain ⟨sy, cSy, cZy, hly, gSy, gZy, hfy, hby, huy⟩ := hf.hlive y hyl
      exact ⟨sy, cSy, cZy, hly, gSy, gZy, hfy, hby,
        fun u hu hu_ne => huy u ((varSetMem_erase_iff u x live).mp hu).2 hu_ne⟩
    hwiped := fun i ci gi => by
      by_cases his : i = sidx
      · subst his; rw [gZ] at gi; injection gi with e; subst e; exact Or.inl hcz0
      · rcases hf.hwiped i ci gi with hcz | ⟨y, hyl, hly⟩
        · exact Or.inl hcz
        · have hy_ne : y ≠ x := by
            intro heq; subst heq
            rw [hlook] at hly; cases hly
            exact his rfl
          exact Or.inr ⟨y, (varSetMem_erase_iff y x live).mpr ⟨hy_ne, hyl⟩, hly⟩
  }

theorem popFramesTo_self_len (rest : StackFrames) :
    popFramesTo rest rest.length = .ok rest := by
  cases rest <;> simp [popFramesTo]

theorem popFramesTo_top_wiped (top : StackFrame) (rest : StackFrames)
    (hw : checkFrameWiped top = true) :
    popFramesTo (top :: rest) rest.length = .ok rest := by
  unfold popFramesTo
  simp [hw, popFramesTo_self_len]

theorem frameSlotSim_live_ext {hZ : Heap} {topS topZ : StackFrame} {envS : Env}
    {l₁ l₂ : VarSet} (heq : ∀ v, varSetMem v l₁ = varSetMem v l₂)
    (hf : FrameSlotSim hZ topS topZ envS l₁) :
    FrameSlotSim hZ topS topZ envS l₂ where
  hfid := hf.hfid
  hlen := hf.hlen
  hslots := hf.hslots
  hlive := fun x hx => by
    rw [← heq x] at hx
    obtain ⟨sidx, cS, cZ, hl, gS, gZ, hf1, hb1, hu1⟩ := hf.hlive x hx
    exact ⟨sidx, cS, cZ, hl, gS, gZ, hf1, hb1, fun y hy => by rw [← heq y] at hy; exact hu1 y hy⟩
  hwiped := fun sidx cZ gZ => by
    rcases hf.hwiped sidx cZ gZ with hcz | ⟨x, hx, hl⟩
    · exact Or.inl hcz
    · rw [heq x] at hx; exact Or.inr ⟨x, hx, hl⟩

/-- Evaluate a non-secret, non-borrowed, non-promoted `Arg` to a `ValNonSecret hZ` value. -/
theorem evalArgRaw_valNonSecret {isSecretType : TypeTag → Bool} {Γ : TypeEnv}
    {promoted borrowedParams : VarSet} {hZ : Heap}
    {topS topZ : StackFrame} {remS remZ : StackFrames} {envS : Env}
    (henv : EnvSecretInv isSecretType Γ promoted borrowedParams hZ topS topZ remS remZ envS)
    {a : Arg} {v : Val}
    (hnp : argNotInSet promoted a = true)
    (hnb : argNotInSet borrowedParams a = true)
    (hns : isNonSecretArg isSecretType Γ a = true)
    (hev : evalArgRaw envS a = some v) :
    ValNonSecret hZ v := by
  cases a with
  | lit n =>
    simp only [evalArgRaw, Option.some.injEq] at hev; subst hev
    exact valNonSecret_scalar hZ n
  | erased =>
    simp only [evalArgRaw, Option.some.injEq] at hev; subst hev
    exact valNonSecret_erased hZ
  | var z =>
    unfold argNotInSet at hnp hnb
    unfold isNonSecretArg at hns
    simp only [Bool.not_eq_true'] at hnp hnb hns
    simp only [evalArgRaw] at hev
    have ⟨_, hbody⟩ := henv z v hev
    simp [hnp, hnb, hns] at hbody
    exact hbody

theorem evalArgsRaw_valNonSecret {isSecretType : TypeTag → Bool} {Γ : TypeEnv}
    {promoted borrowedParams : VarSet} {hZ : Heap}
    {topS topZ : StackFrame} {remS remZ : StackFrames} {envS : Env}
    (henv : EnvSecretInv isSecretType Γ promoted borrowedParams hZ topS topZ remS remZ envS) :
    ∀ {args : List Arg} {vs : List Val},
      argsNotInSet promoted args = true →
      argsNotInSet borrowedParams args = true →
      argsAllNonSecret isSecretType Γ args = true →
      evalArgsRaw envS args = some vs →
      ∀ v ∈ vs, ValNonSecret hZ v
  | [], vs, _, _, _, hev, v, hv => by
    simp [evalArgsRaw] at hev; subst hev; cases hv
  | a :: rest, vs, hnp, hnb, hns, hev, v, hv => by
    unfold argsNotInSet at hnp hnb
    unfold argsAllNonSecret at hns
    simp only [Bool.and_eq_true, List.all_cons] at hnp hnb hns
    unfold evalArgsRaw at hev
    cases ha : evalArgRaw envS a with
    | none => rw [ha] at hev; cases hev
    | some va =>
      rw [ha] at hev
      cases hr : evalArgsRaw envS rest with
      | none => rw [hr] at hev; cases hev
      | some vrest =>
        rw [hr] at hev; simp only [Option.some.injEq] at hev; subst hev
        cases hv with
        | head => exact evalArgRaw_valNonSecret henv hnp.1 hnb.1 hns.1 ha
        | tail _ hmem =>
          exact evalArgsRaw_valNonSecret henv hnp.2 hnb.2
            (by unfold argsAllNonSecret; exact hns.2) hr v hmem

/-- Binding a non-promoted, non-borrowed variable `x : ty` to `v` preserves `FrameSlotSim` and `EnvSecretInv`. -/
theorem bind_nonPromoted_preserves {isSecretType : TypeTag → Bool} {Γ : TypeEnv}
    {promoted borrowedParams live : VarSet} {hZ : Heap}
    {topS topZ : StackFrame} {remS remZ : StackFrames} {envS : Env}
    {x : VarId} {ty : TypeTag} {v : Val}
    (hlive_sub : ∀ u, varSetMem u live = true → varSetMem u promoted = true)
    (hf : FrameSlotSim hZ topS topZ envS live)
    (henv : EnvSecretInv isSecretType Γ promoted borrowedParams hZ topS topZ remS remZ envS)
    (hxp : varSetMem x promoted = false)
    (hxb : varSetMem x borrowedParams = false)
    (hbm : binderMatchesEnv isSecretType Γ x ty = true)
    (hval : if isSecretType ty then
              ∃ a cZ, v = .ptr (.heap a) ∧ hZ[a]? = some cZ ∧ cZ.secret = true
            else
              ValNonSecret hZ v) :
    FrameSlotSim hZ topS topZ (envBind envS x v) live ∧
    EnvSecretInv isSecretType Γ promoted borrowedParams
      hZ topS topZ remS remZ (envBind envS x v) := by
  obtain ⟨hsome_x, his_x⟩ := binderMatchesEnv_spec hbm
  have hne_live : ∀ u, varSetMem u live = true → u ≠ x := by
    intro u hu heq; subst heq
    have hp := hlive_sub u hu; rw [hxp] at hp; cases hp
  have hf' : FrameSlotSim hZ topS topZ (envBind envS x v) live := {
    hfid := hf.hfid
    hlen := hf.hlen
    hslots := hf.hslots
    hlive := fun y hy => by
      obtain ⟨sy, cSy, cZy, hly, gSy, gZy, hfy, hby, huy⟩ := hf.hlive y hy
      rw [← envLookup_bind_ne envS x y v (hne_live y hy)] at hly
      refine ⟨sy, cSy, cZy, hly, gSy, gZy, hfy, hby, fun u hu hu_ne => ?_⟩
      rw [envLookup_bind_ne envS x u v (hne_live u hu)]
      exact huy u hu hu_ne
    hwiped := fun sidx cZ gZ => by
      rcases hf.hwiped sidx cZ gZ with hcz | ⟨y, hy, hly⟩
      · exact Or.inl hcz
      · rw [← envLookup_bind_ne envS x y v (hne_live y hy)] at hly
        exact Or.inr ⟨y, hy, hly⟩
  }
  refine ⟨hf', fun z vz hvz => ?_⟩
  by_cases hzx : z = x
  · subst hzx
    rw [envLookup_bind_eq] at hvz; injection hvz with ev; subst ev
    refine ⟨hsome_x, ?_⟩
    simp only [hxp, hxb, Bool.false_eq_true, ↓reduceIte, his_x]
    exact hval
  · rw [envLookup_bind_ne envS x z v hzx] at hvz
    exact henv z vz hvz

/-- Lookup of any non-secret variable `x` (`isSecretVar = false`) that evaluates to `.ptr (.heap a)`
    or `.resetTok a` guarantees `cZ.secret = false`. -/
theorem envSecretInv_nonSecret_heapAddr {isSecretType : TypeTag → Bool} {Γ : TypeEnv}
    {promoted borrowedParams : VarSet} {hZ : Heap}
    {topS topZ : StackFrame} {remS remZ : StackFrames} {envS : Env}
    (henv : EnvSecretInv isSecretType Γ promoted borrowedParams hZ topS topZ remS remZ envS)
    {x : VarId} {v : Val} {a : Nat}
    (hxpub : isSecretVar isSecretType Γ x = false)
    (hlook : envLookup envS x = some v)
    (hva : v = .ptr (.heap a) ∨ v = .resetTok a) :
    ∀ cZ, hZ[a]? = some cZ → cZ.secret = false := by
  intro cZ gZ
  have ⟨_, hcls⟩ := henv x v hlook
  by_cases hxp : varSetMem x promoted = true
  · simp only [hxp, ↓reduceIte] at hcls
    obtain ⟨_, _, hv_st, _, _⟩ := hcls
    rcases hva with rfl | rfl <;> cases hv_st
  · simp only [Bool.eq_false_iff.mpr hxp, Bool.false_eq_true, ↓reduceIte] at hcls
    by_cases hxb : varSetMem x borrowedParams = true
    · simp only [hxb, hxpub, Bool.false_eq_true, ↓reduceIte] at hcls
      obtain ⟨cZ0, gZ0, hs0⟩ := hcls.1 a hva
      rw [gZ] at gZ0; injection gZ0 with e; subst e; exact hs0
    · simp only [Bool.eq_false_iff.mpr hxb, hxpub, Bool.false_eq_true, ↓reduceIte] at hcls
      obtain ⟨cZ0, gZ0, hs0⟩ := hcls.2 a hva
      rw [gZ] at gZ0; injection gZ0 with e; subst e; exact hs0

theorem execInc_nonSecret_sim {isSecretType : TypeTag → Bool} {Γ : TypeEnv}
    {promoted borrowedParams live : VarSet} {hS hS' hZ : Heap}
    {topS topZ : StackFrame} {remS remZ : StackFrames} {envS : Env}
    {x : VarId} {v : Val} {n : Nat}
    (hrel : HeapSecretRel hS hZ) (hsecH : SecretHeapInv hZ)
    (hf : FrameSlotSim hZ topS topZ envS live)
    (hrem : OuterFramesAligned remS remZ)
    (henv : EnvSecretInv isSecretType Γ promoted borrowedParams hZ topS topZ remS remZ envS)
    (hxpub : isSecretVar isSecretType Γ x = false)
    (hlook : envLookup envS x = some v)
    (hok : execInc hS (topS :: remS) v n = .ok hS') :
    ∃ hZ',
      execInc hZ (topZ :: remZ) v n = .ok hZ' ∧
      HeapSecretRel hS' hZ' ∧
      SecretHeapInv hZ' ∧
      HeapSecretMono hZ hZ' := by
  have hfr := frameSlotSim_to_outer hf hrem
  unfold execInc at hok ⊢
  cases v with
  | scalar _ | erased =>
    simp only [Except.ok.injEq] at hok; subst hok
    exact ⟨hZ, rfl, hrel, hsecH, heapSecretMono_refl hZ⟩
  | resetTok _ | uninit => simp at hok
  | ptr l =>
    cases l with
    | stack fid slot =>
      dsimp only [] at hok ⊢
      rcases outerFramesAligned_getStackCell_alive_tag hfr fid slot with
        ⟨gnS, _⟩ | ⟨cS, cZ, gS, gZ, hal, _⟩
      · rw [gnS] at hok; simp at hok
      · rw [gS] at hok; rw [gZ]; dsimp only [] at hok ⊢
        by_cases halS : cS.alive = true
        · simp only [halS, ↓reduceIte, Except.ok.injEq] at hok; subst hok
          have halZ : cZ.alive = true := hal.trans halS
          simp [halZ]
          exact ⟨hrel, hsecH, heapSecretMono_refl hZ⟩
        · simp [Bool.eq_false_iff.mpr halS] at hok
    | heap a =>
      dsimp only [] at hok ⊢
      cases gS : hS[a]? with
      | none => rw [gS] at hok; simp at hok
      | some cS =>
        rw [gS] at hok; dsimp only [] at hok
        obtain ⟨cZ, gZ, hr⟩ := heapSecretRel_get_some hrel gS
        rw [gZ]; dsimp only []
        by_cases hbad : (!cS.alive || cS.isResetShell) = true
        · simp [hbad] at hok
        have halS : cS.alive = true := by cases h1 : cS.alive <;> simp_all
        have hshS : cS.isResetShell = false := by cases h2 : cS.isResetShell <;> simp_all
        have halZ : cZ.alive = true := hr.halive.trans halS
        have hshZ : cZ.isResetShell = false := hr.hshell.trans hshS
        have hnotS : (!cS.alive || cS.isResetShell) = false := by simp [halS, hshS]
        have hnotZ : (!cZ.alive || cZ.isResetShell) = false := by simp [halZ, hshZ]
        rw [hnotS] at hok; rw [hnotZ]
        simp only [Bool.false_eq_true, ↓reduceIte] at hok ⊢
        have hcZ_pub : cZ.secret = false :=
          envSecretInv_nonSecret_heapAddr henv hxpub hlook (Or.inl rfl) cZ gZ
        rw [hr.hheader]
        cases hhdr : cS.header with
        | nonHeapZeroRC =>
          rw [hhdr] at hok; simp only [Except.ok.injEq] at hok; subst hok
          exact ⟨hZ, rfl, hrel, hsecH, heapSecretMono_refl hZ⟩
        | heapRC rc =>
          rw [hhdr] at hok; simp only [Except.ok.injEq] at hok; subst hok
          let newS : ObjCell := { cS with header := .heapRC (rc + n) }
          let newZ : ObjCell := { cZ with header := .heapRC (rc + n) }
          have hrel' : HeapSecretRel (hS.set a newS) (hZ.set a newZ) :=
            heapSecretRel_set hrel gS gZ
              ⟨hr.hcS_noSec, hr.halive, rfl, hr.hkind, hr.htag, hr.hshell, hr.hfields, hr.hbytes⟩
          have hmono := heapSecretMono_set gZ (c' := newZ) rfl
          have hsecH' : SecretHeapInv (hZ.set a newZ) := {
            hlive_uniq := fun j cj gj hsec hal => by
              rcases list_getElem?_set_cases hZ a j newZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
              · dsimp only [newZ] at hsec; rw [hcZ_pub] at hsec; cases hsec
              · exact hsecH.hlive_uniq j cj gj0 hsec hal
            hdead_wiped := fun j cj gj hsec hdead' => by
              rcases list_getElem?_set_cases hZ a j newZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
              · dsimp only [newZ] at hsec; rw [hcZ_pub] at hsec; cases hsec
              · exact hsecH.hdead_wiped j cj gj0 hsec hdead'
            hfields_pub := fun j cj gj hal hsh fv hfv => by
              rcases list_getElem?_set_cases hZ a j newZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
              · exact valNonSecret_mono hmono (hsecH.hfields_pub a cZ gZ halZ hsh fv hfv)
              · exact valNonSecret_mono hmono (hsecH.hfields_pub j cj gj0 hal hsh fv hfv)
          }
          exact ⟨hZ.set a newZ, rfl, hrel', hsecH', hmono⟩

theorem execDel_nonSecret_sim {isSecretType : TypeTag → Bool} {Γ : TypeEnv}
    {promoted borrowedParams : VarSet} {hS hS' hZ : Heap}
    {topS topZ : StackFrame} {remS remZ : StackFrames} {envS : Env}
    {x : VarId} {v : Val}
    (hrel : HeapSecretRel hS hZ) (hsecH : SecretHeapInv hZ)
    (henv : EnvSecretInv isSecretType Γ promoted borrowedParams hZ topS topZ remS remZ envS)
    (hxpub : isSecretVar isSecretType Γ x = false)
    (hlook : envLookup envS x = some v)
    (hok : execDel hS v = .ok hS') :
    ∃ hZ',
      execDel hZ v = .ok hZ' ∧
      HeapSecretRel hS' hZ' ∧
      SecretHeapInv hZ' ∧
      HeapSecretMono hZ hZ' := by
  have hheapCase : ∀ a, (v = .ptr (.heap a) ∨ v = .resetTok a) →
      (match hS[a]? with
       | none => Except.error ErrorKind.doubleFree
       | some cell =>
         if !cell.alive then .error .doubleFree
         else if cell.header != HeaderKind.heapRC 1 then .error .aliasedMutation
         else if cellNeedsZeroize cell then .error .unwipedSecret
         else .ok (hS.set a { cell with alive := false, header := .heapRC 0, isResetShell := false })) = .ok hS' →
      ∃ hZ',
        (match hZ[a]? with
         | none => Except.error ErrorKind.doubleFree
         | some cell =>
           if !cell.alive then .error .doubleFree
           else if cell.header != HeaderKind.heapRC 1 then .error .aliasedMutation
           else if cellNeedsZeroize cell then .error .unwipedSecret
           else .ok (hZ.set a { cell with alive := false, header := .heapRC 0, isResetShell := false })) = .ok hZ' ∧
        HeapSecretRel hS' hZ' ∧
        SecretHeapInv hZ' ∧
        HeapSecretMono hZ hZ' := by
    intro a hva hokA
    cases gS : hS[a]? with
    | none => rw [gS] at hokA; simp at hokA
    | some cS =>
      rw [gS] at hokA; dsimp only [] at hokA
      obtain ⟨cZ, gZ, hr⟩ := heapSecretRel_get_some hrel gS
      rw [gZ]; dsimp only []
      by_cases hdead : (!cS.alive) = true
      · simp [hdead] at hokA
      have halS : cS.alive = true := by cases h1 : cS.alive <;> simp_all
      have halZ : cZ.alive = true := hr.halive.trans halS
      have hnotS : (!cS.alive) = false := by simp [halS]
      have hnotZ : (!cZ.alive) = false := by simp [halZ]
      rw [hnotS] at hokA; rw [hnotZ]
      rw [hr.hheader]
      by_cases hhdr : (cS.header != HeaderKind.heapRC 1) = true
      · rw [hhdr] at hokA; simp at hokA
      have hhdrF : (cS.header != HeaderKind.heapRC 1) = false := Bool.eq_false_iff.mpr hhdr
      have hcZ_pub : cZ.secret = false :=
        envSecretInv_nonSecret_heapAddr henv hxpub hlook hva cZ gZ
      have hczS : cellNeedsZeroize cS = false := by unfold cellNeedsZeroize; simp [hr.hcS_noSec]
      have hczZ : cellNeedsZeroize cZ = false := by unfold cellNeedsZeroize; simp [hcZ_pub]
      rw [hhdrF, hczS] at hokA; rw [hhdrF, hczZ]
      simp only [Bool.false_eq_true, ↓reduceIte, Except.ok.injEq] at hokA ⊢
      subst hokA
      let deadS : ObjCell := { cS with alive := false, header := .heapRC 0, isResetShell := false }
      let deadZ : ObjCell := { cZ with alive := false, header := .heapRC 0, isResetShell := false }
      have hrel' : HeapSecretRel (hS.set a deadS) (hZ.set a deadZ) :=
        heapSecretRel_set hrel gS gZ
          ⟨hr.hcS_noSec, rfl, rfl, hr.hkind, hr.htag, rfl, (fun h => by cases h), (fun h => by cases h)⟩
      have hmono := heapSecretMono_set gZ (c' := deadZ) rfl
      have hsecH' : SecretHeapInv (hZ.set a deadZ) := {
        hlive_uniq := fun j cj gj hsec hal => by
          rcases list_getElem?_set_cases hZ a j deadZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
          · cases hal
          · exact hsecH.hlive_uniq j cj gj0 hsec hal
        hdead_wiped := fun j cj gj hsec hdead' => by
          rcases list_getElem?_set_cases hZ a j deadZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
          · dsimp only [deadZ] at hsec; rw [hcZ_pub] at hsec; cases hsec
          · exact hsecH.hdead_wiped j cj gj0 hsec hdead'
        hfields_pub := fun j cj gj hal hsh fv hfv => by
          rcases list_getElem?_set_cases hZ a j deadZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
          · cases hal
          · exact valNonSecret_mono hmono (hsecH.hfields_pub j cj gj0 hal hsh fv hfv)
      }
      exact ⟨hZ.set a deadZ, rfl, hrel', hsecH', hmono⟩
  unfold execDel at hok ⊢
  cases v with
  | scalar _ | erased | uninit => simp at hok
  | resetTok a => exact hheapCase a (Or.inr rfl) hok
  | ptr l =>
    cases l with
    | stack _ _ => simp at hok
    | heap a => exact hheapCase a (Or.inl rfl) hok

private theorem mem_list_set_cases {α : Type} :
    ∀ (xs : List α) (i : Nat) (y v : α),
      v ∈ xs.set i y → v = y ∨ v ∈ xs
  | [], _, _, _, h => by cases h
  | _ :: rest, 0, y, v, h => by
    rcases List.mem_cons.mp h with rfl | hm
    · exact Or.inl rfl
    · exact Or.inr (List.Mem.tail _ hm)
  | a :: rest, i + 1, y, v, h => by
    rcases List.mem_cons.mp h with rfl | hm
    · exact Or.inr (List.Mem.head _)
    · rcases mem_list_set_cases rest i y v hm with rfl | hmr
      · exact Or.inl rfl
      · exact Or.inr (List.Mem.tail _ hmr)

theorem execOset_secret_sim {isSecretType : TypeTag → Bool} {Γ : TypeEnv}
    {promoted borrowedParams live : VarSet} {hS hS' hZ : Heap}
    {topS topZ : StackFrame} {remS remZ framesS' : StackFrames} {envS : Env}
    {x : VarId} {slot : Nat} {target yVal : Val}
    (hrel : HeapSecretRel hS hZ) (hsecH : SecretHeapInv hZ)
    (hf : FrameSlotSim hZ topS topZ envS live)
    (hrem : OuterFramesAligned remS remZ)
    (henv : EnvSecretInv isSecretType Γ promoted borrowedParams hZ topS topZ remS remZ envS)
    (hprom_ok : (!varSetMem x promoted || varSetMem x live) = true)
    (hxb : varSetMem x borrowedParams = false)
    (hxpub : isSecretVar isSecretType Γ x = false)
    (hy_pub : ValNonSecret hZ yVal)
    (hlook : envLookup envS x = some target)
    (hok : execOset hS (topS :: remS) target slot yVal = .ok (hS', framesS')) :
    ∃ hZ' topS' topZ',
      framesS' = topS' :: remS ∧
      topS'.frameId = topS.frameId ∧
      execOset hZ (topZ :: remZ) target slot yVal = .ok (hZ', topZ' :: remZ) ∧
      HeapSecretRel hS' hZ' ∧
      SecretHeapInv hZ' ∧
      HeapSecretMono hZ hZ' ∧
      FrameSlotSim hZ' topS' topZ' envS live ∧
      EnvSecretInv isSecretType Γ promoted borrowedParams hZ' topS' topZ' remS remZ envS := by
  have hfr := frameSlotSim_to_outer hf hrem
  have ⟨_, hcls⟩ := henv x target hlook
  by_cases hxp : varSetMem x promoted = true
  · have hxl : varSetMem x live = true := by simp [hxp] at hprom_ok; exact hprom_ok
    obtain ⟨sidx, cS, cZ, hlook0, gS, gZ, hflds, hbts, huniq⟩ := hf.hlive x hxl
    rw [hlook] at hlook0; injection hlook0 with ht; subst ht
    have hltS : sidx < topS.slots.length := (sec_getElem?_isSome_iff_lt topS.slots sidx).mp ⟨cS, gS⟩
    have hltZ : sidx < topZ.slots.length := by rw [hf.hlen]; exact hltS
    rcases hf.hslots sidx with ⟨gnS, _⟩ |
      ⟨cS1, cZ1, gS1, gZ1, halS, halZ, hcS_ns, hhdrS, hhdrZ, hshS, hshZ, hkind, htag, hpub0⟩
    · rw [gS] at gnS; cases gnS
    rw [gS] at gS1; injection gS1 with e1; subst e1
    rw [gZ] at gZ1; injection gZ1 with e2; subst e2
    unfold execOset at hok ⊢
    dsimp only [] at hok ⊢
    unfold getStackCell setStackCell at hok ⊢
    rw [hf.hfid]
    simp only [beq_self_eq_true, ↓reduceIte] at hok ⊢
    rw [gS] at hok; rw [gZ]
    dsimp only [] at hok ⊢
    have hnotS : (!cS.alive) = false := by simp [halS]
    have hnotZ : (!cZ.alive) = false := by simp [halZ]
    rw [hnotS] at hok; rw [hnotZ]
    simp only [Bool.false_eq_true, ↓reduceIte] at hok ⊢
    rw [validateLiveVal_secret_eq hrel hfr yVal]
    cases hv : validateLiveVal hS (topS :: remS) yVal with
    | error _ => rw [hv] at hok; simp [Bind.bind, Except.bind] at hok
    | ok u =>
      cases u
      rw [hv] at hok; dsimp only [Bind.bind, Except.bind] at hok ⊢
      have hlen_f : cZ.fields.length = cS.fields.length := by rw [hflds]
      rw [hlen_f, hflds]
      by_cases hsl : slot < cS.fields.length
      · simp only [hsl, hltS, hltZ, ↓reduceIte, Except.ok.injEq, Prod.mk.injEq] at hok ⊢
        rcases hok with ⟨rfl, rfl⟩
        let newS := { cS with fields := cS.fields.set slot yVal }
        let newZ := { cZ with fields := cS.fields.set slot yVal }
        let topS' : StackFrame := { topS with slots := topS.slots.set sidx newS }
        let topZ' : StackFrame := { topZ with slots := topZ.slots.set sidx newZ }
        have hpub_set : ∀ fv ∈ cS.fields.set slot yVal, ValNonSecret hZ fv := by
          intro fv hfv
          rcases mem_list_set_cases cS.fields slot yVal fv hfv with rfl | hmemS
          · exact hy_pub
          · rw [← hflds] at hmemS; exact hpub0 fv hmemS
        have hf' : FrameSlotSim hZ topS' topZ' envS live := {
          hfid := by dsimp only [topS', topZ']; exact hf.hfid
          hlen := by dsimp only [topS', topZ']; simp [hf.hlen]
          hslots := fun i => by
            by_cases his : i = sidx
            · subst his
              exact Or.inr ⟨newS, newZ,
                list_getElem?_set_same topS.slots i newS cS gS,
                list_getElem?_set_same topZ.slots i newZ cZ gZ,
                halS, halZ, hcS_ns, hhdrS, hhdrZ, hshS, hshZ, hkind, htag, hpub_set⟩
            · dsimp only [topS', topZ']
              rw [list_getElem?_set_diff topS.slots sidx i newS his,
                  list_getElem?_set_diff topZ.slots sidx i newZ his]
              exact hf.hslots i
          hlive := fun w hw => by
            by_cases hwx : w = x
            · subst hwx
              exact ⟨sidx, newS, newZ, hlook,
                list_getElem?_set_same topS.slots sidx newS cS gS,
                list_getElem?_set_same topZ.slots sidx newZ cZ gZ,
                rfl, hbts, huniq⟩
            · obtain ⟨sw, cSw, cZw, hlw, gSw, gZw, hfw, hbw, huw⟩ := hf.hlive w hw
              have hsw_ne : sw ≠ sidx := fun heq => by subst heq; exact huniq w hw hwx hlw
              refine ⟨sw, cSw, cZw, hlw, ?_, ?_, hfw, hbw, huw⟩
              · dsimp only [topS']; rw [list_getElem?_set_diff topS.slots sidx sw newS hsw_ne]; exact gSw
              · dsimp only [topZ']; rw [list_getElem?_set_diff topZ.slots sidx sw newZ hsw_ne]; exact gZw
          hwiped := fun i ci gi => by
            dsimp only [topZ'] at gi
            rcases list_getElem?_set_cases topZ.slots sidx i newZ cZ ci gZ gi with
              ⟨rfl, _⟩ | ⟨_, gi0⟩
            · exact Or.inr ⟨x, hxl, hlook⟩
            · exact hf.hwiped i ci gi0
        }
        have henv' : EnvSecretInv isSecretType Γ promoted borrowedParams hZ topS' topZ' remS remZ envS := by
          intro z vz hvz
          obtain ⟨hsome, hbody⟩ := henv z vz hvz
          refine ⟨hsome, ?_⟩
          by_cases hzp : varSetMem z promoted = true
          · simp only [hzp, ↓reduceIte] at hbody ⊢
            obtain ⟨sz, cZz, hv_eq, gZz, hsec_z⟩ := hbody
            by_cases hsz : sz = sidx
            · subst hsz; rw [gZ] at gZz; injection gZz with ec; subst ec
              exact ⟨sz, newZ, hv_eq, list_getElem?_set_same topZ.slots sz newZ cZ gZ, hsec_z⟩
            · refine ⟨sz, cZz, hv_eq, ?_, hsec_z⟩
              dsimp only [topZ']; rw [list_getElem?_set_diff topZ.slots sidx sz newZ hsz]; exact gZz
          · simp only [Bool.eq_false_iff.mpr hzp, Bool.false_eq_true, ↓reduceIte] at hbody ⊢
            exact hbody
        exact ⟨hZ, topS', topZ', rfl, rfl, by simp [topZ', newZ, hf.hfid],
          hrel, hsecH, heapSecretMono_refl hZ, hf', henv'⟩
      · simp [hsl] at hok
  · -- Heap target (`x ∉ promoted`, `x ∉ borrowedParams`, `isSecretVar = false`)
    simp only [Bool.eq_false_iff.mpr hxp, hxb, hxpub, Bool.false_eq_true, ↓reduceIte] at hcls
    cases target with
    | scalar _ | erased | resetTok _ | uninit => simp [execOset] at hok
    | ptr l =>
      cases l with
      | stack _ _ => exact False.elim hcls.1
      | heap a =>
        unfold execOset at hok ⊢; dsimp only [] at hok ⊢
        cases gS : hS[a]? with
        | none => rw [gS] at hok; simp at hok
        | some cS =>
          rw [gS] at hok; dsimp only [] at hok
          obtain ⟨cZ, gZ, hr⟩ := heapSecretRel_get_some hrel gS
          rw [gZ]; dsimp only []
          by_cases hbad : (!cS.alive || cS.isResetShell) = true
          · simp [hbad] at hok
          have halS : cS.alive = true := by cases h1 : cS.alive <;> simp_all
          have hshS : cS.isResetShell = false := by cases h2 : cS.isResetShell <;> simp_all
          have halZ : cZ.alive = true := hr.halive.trans halS
          have hshZ : cZ.isResetShell = false := hr.hshell.trans hshS
          have hnotS : (!cS.alive || cS.isResetShell) = false := by simp [halS, hshS]
          have hnotZ : (!cZ.alive || cZ.isResetShell) = false := by simp [halZ, hshZ]
          rw [hnotS] at hok; rw [hnotZ]
          have hhdr_bne : (cZ.header != HeaderKind.heapRC 1) = (cS.header != HeaderKind.heapRC 1) := by
            rw [hr.hheader]
          rw [hhdr_bne]
          by_cases hhdr : (cS.header != HeaderKind.heapRC 1) = true
          · rw [hhdr] at hok; simp at hok
          have hhdrF : (cS.header != HeaderKind.heapRC 1) = false := Bool.eq_false_iff.mpr hhdr
          rw [hhdrF] at hok; rw [hhdrF]
          simp only [Bool.false_eq_true, ↓reduceIte] at hok ⊢
          rw [validateHeapStoredVal_secret_eq hrel yVal]
          cases hv : validateHeapStoredVal hS yVal with
          | error _ => rw [hv] at hok; simp [Bind.bind, Except.bind] at hok
          | ok u =>
            cases u
            rw [hv] at hok; dsimp only [Bind.bind, Except.bind] at hok ⊢
            have hflds := hr.hfields halS hshS
            have hlen_f : cZ.fields.length = cS.fields.length := by rw [hflds]
            rw [hlen_f]
            by_cases hsl : slot < cS.fields.length
            · simp only [hsl, ↓reduceIte, Except.ok.injEq, Prod.mk.injEq] at hok ⊢
              rcases hok with ⟨rfl, rfl⟩
              let newS : ObjCell := { cS with fields := cS.fields.set slot yVal }
              let newZ : ObjCell := { cZ with fields := cZ.fields.set slot yVal }
              have hrel' : HeapSecretRel (hS.set a newS) (hZ.set a newZ) :=
                heapSecretRel_set hrel gS gZ
                  ⟨hr.hcS_noSec, hr.halive, hr.hheader, hr.hkind, hr.htag, hr.hshell,
                   (fun _ _ => by dsimp only [newS, newZ]; rw [hflds]), hr.hbytes⟩
              have hmono := heapSecretMono_set gZ (c' := newZ) rfl
              have hcZ_pub : cZ.secret = false := by
                obtain ⟨cZ0, gZ0, hs0⟩ := hcls.2 a (Or.inl rfl)
                rw [gZ] at gZ0; injection gZ0 with e; subst e; exact hs0
              have hsecH' : SecretHeapInv (hZ.set a newZ) := {
                hlive_uniq := fun j cj gj hsec hal => by
                  rcases list_getElem?_set_cases hZ a j newZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
                  · dsimp only [newZ] at hsec; rw [hcZ_pub] at hsec; cases hsec
                  · exact hsecH.hlive_uniq j cj gj0 hsec hal
                hdead_wiped := fun j cj gj hsec hdead' => by
                  rcases list_getElem?_set_cases hZ a j newZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
                  · dsimp only [newZ] at hsec; rw [hcZ_pub] at hsec; cases hsec
                  · exact hsecH.hdead_wiped j cj gj0 hsec hdead'
                hfields_pub := fun j cj gj hal hsh fv hfv => by
                  rcases list_getElem?_set_cases hZ a j newZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
                  · dsimp only [newZ] at hfv
                    rcases mem_list_set_cases cZ.fields slot yVal fv hfv with rfl | hmem0
                    · exact valNonSecret_mono hmono hy_pub
                    · exact valNonSecret_mono hmono (hsecH.hfields_pub a cZ gZ halZ hshZ fv hmem0)
                  · exact valNonSecret_mono hmono (hsecH.hfields_pub j cj gj0 hal hsh fv hfv)
              }
              exact ⟨hZ.set a newZ, topS, topZ, rfl, rfl, ⟨rfl, rfl⟩, hrel', hsecH', hmono,
                frameSlotSim_heapMono hmono hf, envSecretInv_heapMono henv hmono⟩
            · simp [hsl] at hok

theorem execSset_secret_sim {isSecretType : TypeTag → Bool} {Γ : TypeEnv}
    {promoted borrowedParams live : VarSet} {hS hS' hZ : Heap}
    {topS topZ : StackFrame} {remS remZ framesS' : StackFrames} {envS : Env}
    {x : VarId} {byteIdx : Nat} {target yVal : Val}
    (hrel : HeapSecretRel hS hZ) (hsecH : SecretHeapInv hZ)
    (hf : FrameSlotSim hZ topS topZ envS live)
    (henv : EnvSecretInv isSecretType Γ promoted borrowedParams hZ topS topZ remS remZ envS)
    (hprom_ok : (!varSetMem x promoted || varSetMem x live) = true)
    (hxb : varSetMem x borrowedParams = false)
    (hlook : envLookup envS x = some target)
    (hok : execSset hS (topS :: remS) target byteIdx yVal = .ok (hS', framesS')) :
    ∃ hZ' topS' topZ',
      framesS' = topS' :: remS ∧
      topS'.frameId = topS.frameId ∧
      execSset hZ (topZ :: remZ) target byteIdx yVal = .ok (hZ', topZ' :: remZ) ∧
      HeapSecretRel hS' hZ' ∧
      SecretHeapInv hZ' ∧
      HeapSecretMono hZ hZ' ∧
      FrameSlotSim hZ' topS' topZ' envS live ∧
      EnvSecretInv isSecretType Γ promoted borrowedParams hZ' topS' topZ' remS remZ envS := by
  cases yVal with
  | ptr _ | erased | resetTok _ | uninit => simp [execSset] at hok
  | scalar n =>
    let b : UInt8 := UInt8.ofNat (n % 256)
    have ⟨_, hcls⟩ := henv x target hlook
    by_cases hxp : varSetMem x promoted = true
    · have hxl : varSetMem x live = true := by simp [hxp] at hprom_ok; exact hprom_ok
      obtain ⟨sidx, cS, cZ, hlook0, gS, gZ, hflds, hbts, huniq⟩ := hf.hlive x hxl
      rw [hlook] at hlook0; injection hlook0 with ht; subst ht
      have hltS : sidx < topS.slots.length := (sec_getElem?_isSome_iff_lt topS.slots sidx).mp ⟨cS, gS⟩
      have hltZ : sidx < topZ.slots.length := by rw [hf.hlen]; exact hltS
      rcases hf.hslots sidx with ⟨gnS, _⟩ |
        ⟨cS1, cZ1, gS1, gZ1, halS, halZ, hcS_ns, hhdrS, hhdrZ, hshS, hshZ, hkind, htag, hpub0⟩
      · rw [gS] at gnS; cases gnS
      rw [gS] at gS1; injection gS1 with e1; subst e1
      rw [gZ] at gZ1; injection gZ1 with e2; subst e2
      unfold execSset at hok ⊢; dsimp only [] at hok ⊢
      unfold getStackCell setStackCell at hok ⊢
      rw [hf.hfid]
      simp only [beq_self_eq_true, ↓reduceIte] at hok ⊢
      rw [gS] at hok; rw [gZ]
      dsimp only [] at hok ⊢
      have hnotS : (!cS.alive) = false := by simp [halS]
      have hnotZ : (!cZ.alive) = false := by simp [halZ]
      rw [hnotS] at hok; rw [hnotZ]
      simp only [Bool.false_eq_true, ↓reduceIte] at hok ⊢
      have hlen_b : cZ.bytes.length = cS.bytes.length := by rw [hbts]
      rw [hlen_b, hbts]
      by_cases hbi : byteIdx < cS.bytes.length
      · simp only [hbi, hltS, hltZ, ↓reduceIte, Except.ok.injEq, Prod.mk.injEq] at hok ⊢
        rcases hok with ⟨rfl, rfl⟩
        let newS : ObjCell := { cS with bytes := cS.bytes.set byteIdx b }
        let newZ : ObjCell := { cZ with bytes := cS.bytes.set byteIdx b }
        let topS' : StackFrame := { topS with slots := topS.slots.set sidx newS }
        let topZ' : StackFrame := { topZ with slots := topZ.slots.set sidx newZ }
        have hf' : FrameSlotSim hZ topS' topZ' envS live := {
          hfid := by dsimp only [topS', topZ']; exact hf.hfid
          hlen := by dsimp only [topS', topZ']; simp [hf.hlen]
          hslots := fun i => by
            by_cases his : i = sidx
            · subst his
              exact Or.inr ⟨newS, newZ,
                list_getElem?_set_same topS.slots i newS cS gS,
                list_getElem?_set_same topZ.slots i newZ cZ gZ,
                halS, halZ, hcS_ns, hhdrS, hhdrZ, hshS, hshZ, hkind, htag, hpub0⟩
            · dsimp only [topS', topZ']
              rw [list_getElem?_set_diff topS.slots sidx i newS his,
                  list_getElem?_set_diff topZ.slots sidx i newZ his]
              exact hf.hslots i
          hlive := fun w hw => by
            by_cases hwx : w = x
            · subst hwx
              exact ⟨sidx, newS, newZ, hlook,
                list_getElem?_set_same topS.slots sidx newS cS gS,
                list_getElem?_set_same topZ.slots sidx newZ cZ gZ,
                hflds, rfl, huniq⟩
            · obtain ⟨sw, cSw, cZw, hlw, gSw, gZw, hfw, hbw, huw⟩ := hf.hlive w hw
              have hsw_ne : sw ≠ sidx := fun heq => by subst heq; exact huniq w hw hwx hlw
              refine ⟨sw, cSw, cZw, hlw, ?_, ?_, hfw, hbw, huw⟩
              · dsimp only [topS']; rw [list_getElem?_set_diff topS.slots sidx sw newS hsw_ne]; exact gSw
              · dsimp only [topZ']; rw [list_getElem?_set_diff topZ.slots sidx sw newZ hsw_ne]; exact gZw
          hwiped := fun i ci gi => by
            dsimp only [topZ'] at gi
            rcases list_getElem?_set_cases topZ.slots sidx i newZ cZ ci gZ gi with
              ⟨rfl, _⟩ | ⟨_, gi0⟩
            · exact Or.inr ⟨x, hxl, hlook⟩
            · exact hf.hwiped i ci gi0
        }
        have henv' : EnvSecretInv isSecretType Γ promoted borrowedParams hZ topS' topZ' remS remZ envS := by
          intro z vz hvz
          obtain ⟨hsome, hbody⟩ := henv z vz hvz
          refine ⟨hsome, ?_⟩
          by_cases hzp : varSetMem z promoted = true
          · simp only [hzp, ↓reduceIte] at hbody ⊢
            obtain ⟨sz, cZz, hv_eq, gZz, hsec_z⟩ := hbody
            by_cases hsz : sz = sidx
            · subst hsz; rw [gZ] at gZz; injection gZz with ec; subst ec
              exact ⟨sz, newZ, hv_eq, list_getElem?_set_same topZ.slots sz newZ cZ gZ, hsec_z⟩
            · refine ⟨sz, cZz, hv_eq, ?_, hsec_z⟩
              dsimp only [topZ']; rw [list_getElem?_set_diff topZ.slots sidx sz newZ hsz]; exact gZz
          · simp only [Bool.eq_false_iff.mpr hzp, Bool.false_eq_true, ↓reduceIte] at hbody ⊢
            exact hbody
        exact ⟨hZ, topS', topZ', rfl, rfl, by simp [topZ', newZ, hf.hfid, b],
          hrel, hsecH, heapSecretMono_refl hZ, hf', henv'⟩
      · simp [hbi] at hok
    · -- Heap target (`x ∉ promoted`, `x ∉ borrowedParams`, may be public OR `@[secret]`)
      simp only [Bool.eq_false_iff.mpr hxp, hxb, Bool.false_eq_true, ↓reduceIte] at hcls
      have hnoStack : NoStackPtr target := by
        by_cases hxs : isSecretVar isSecretType Γ x = true
        · simp only [hxs, ↓reduceIte] at hcls
          obtain ⟨_, _, hva, _, _⟩ := hcls; rw [hva]; trivial
        · simp only [Bool.eq_false_iff.mpr hxs, Bool.false_eq_true, ↓reduceIte] at hcls
          exact hcls.1
      cases target with
      | scalar _ | erased | resetTok _ | uninit => simp [execSset] at hok
      | ptr l =>
        cases l with
        | stack _ _ => exact False.elim hnoStack
        | heap a =>
          unfold execSset at hok ⊢; dsimp only [] at hok ⊢
          cases gS : hS[a]? with
          | none => rw [gS] at hok; simp at hok
          | some cS =>
            rw [gS] at hok; dsimp only [] at hok
            obtain ⟨cZ, gZ, hr⟩ := heapSecretRel_get_some hrel gS
            rw [gZ]; dsimp only []
            by_cases hbad : (!cS.alive || cS.isResetShell) = true
            · simp [hbad] at hok
            have halS : cS.alive = true := by cases h1 : cS.alive <;> simp_all
            have hshS : cS.isResetShell = false := by cases h2 : cS.isResetShell <;> simp_all
            have halZ : cZ.alive = true := hr.halive.trans halS
            have hshZ : cZ.isResetShell = false := hr.hshell.trans hshS
            have hnotS : (!cS.alive || cS.isResetShell) = false := by simp [halS, hshS]
            have hnotZ : (!cZ.alive || cZ.isResetShell) = false := by simp [halZ, hshZ]
            rw [hnotS] at hok; rw [hnotZ]
            have hhdr_bne : (cZ.header != HeaderKind.heapRC 1) = (cS.header != HeaderKind.heapRC 1) := by
              rw [hr.hheader]
            rw [hhdr_bne]
            by_cases hhdr : (cS.header != HeaderKind.heapRC 1) = true
            · rw [hhdr] at hok; simp at hok
            have hhdrF : (cS.header != HeaderKind.heapRC 1) = false := Bool.eq_false_iff.mpr hhdr
            rw [hhdrF] at hok; rw [hhdrF]
            simp only [Bool.false_eq_true, ↓reduceIte] at hok ⊢
            have hbts := hr.hbytes halS hshS
            have hlen_b : cZ.bytes.length = cS.bytes.length := by rw [hbts]
            rw [hlen_b]
            by_cases hbi : byteIdx < cS.bytes.length
            · simp only [hbi, ↓reduceIte, Except.ok.injEq, Prod.mk.injEq] at hok ⊢
              rcases hok with ⟨rfl, rfl⟩
              let newS : ObjCell := { cS with bytes := cS.bytes.set byteIdx b }
              let newZ : ObjCell := { cZ with bytes := cZ.bytes.set byteIdx b }
              have hrel' : HeapSecretRel (hS.set a newS) (hZ.set a newZ) :=
                heapSecretRel_set hrel gS gZ
                  ⟨hr.hcS_noSec, hr.halive, hr.hheader, hr.hkind, hr.htag, hr.hshell,
                   hr.hfields, (fun _ _ => by dsimp only [newS, newZ]; rw [hbts])⟩
              have hmono := heapSecretMono_set gZ (c' := newZ) rfl
              have hsecH' : SecretHeapInv (hZ.set a newZ) := {
                hlive_uniq := fun j cj gj hsec hal => by
                  rcases list_getElem?_set_cases hZ a j newZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
                  · exact hsecH.hlive_uniq a cZ gZ hsec halZ
                  · exact hsecH.hlive_uniq j cj gj0 hsec hal
                hdead_wiped := fun j cj gj hsec hdead' => by
                  rcases list_getElem?_set_cases hZ a j newZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
                  · dsimp only [newZ] at hdead'; rw [halZ] at hdead'; cases hdead'
                  · exact hsecH.hdead_wiped j cj gj0 hsec hdead'
                hfields_pub := fun j cj gj hal hsh fv hfv => by
                  rcases list_getElem?_set_cases hZ a j newZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
                  · exact valNonSecret_mono hmono (hsecH.hfields_pub a cZ gZ halZ hshZ fv hfv)
                  · exact valNonSecret_mono hmono (hsecH.hfields_pub j cj gj0 hal hsh fv hfv)
              }
              exact ⟨hZ.set a newZ, topS, topZ, rfl, rfl, by simp [newZ, b], hrel', hsecH', hmono,
                frameSlotSim_heapMono hmono hf, envSecretInv_heapMono henv hmono⟩
            · simp [hbi] at hok

theorem execSetTag_secret_sim {isSecretType : TypeTag → Bool} {Γ : TypeEnv}
    {promoted borrowedParams live : VarSet} {hS hS' hZ : Heap}
    {topS topZ : StackFrame} {remS remZ framesS' : StackFrames} {envS : Env}
    {x : VarId} {cidx : Nat} {target : Val}
    (hrel : HeapSecretRel hS hZ) (hsecH : SecretHeapInv hZ)
    (hf : FrameSlotSim hZ topS topZ envS live)
    (henv : EnvSecretInv isSecretType Γ promoted borrowedParams hZ topS topZ remS remZ envS)
    (hprom_ok : (!varSetMem x promoted || varSetMem x live) = true)
    (hxb : varSetMem x borrowedParams = false)
    (hlook : envLookup envS x = some target)
    (hok : execSetTag hS (topS :: remS) target cidx = .ok (hS', framesS')) :
    ∃ hZ' topS' topZ',
      framesS' = topS' :: remS ∧
      topS'.frameId = topS.frameId ∧
      execSetTag hZ (topZ :: remZ) target cidx = .ok (hZ', topZ' :: remZ) ∧
      HeapSecretRel hS' hZ' ∧
      SecretHeapInv hZ' ∧
      HeapSecretMono hZ hZ' ∧
      FrameSlotSim hZ' topS' topZ' envS live ∧
      EnvSecretInv isSecretType Γ promoted borrowedParams hZ' topS' topZ' remS remZ envS := by
  have ⟨_, hcls⟩ := henv x target hlook
  by_cases hxp : varSetMem x promoted = true
  · have hxl : varSetMem x live = true := by simp [hxp] at hprom_ok; exact hprom_ok
    obtain ⟨sidx, cS, cZ, hlook0, gS, gZ, hflds, hbts, huniq⟩ := hf.hlive x hxl
    rw [hlook] at hlook0; injection hlook0 with ht; subst ht
    have hltS : sidx < topS.slots.length := (sec_getElem?_isSome_iff_lt topS.slots sidx).mp ⟨cS, gS⟩
    have hltZ : sidx < topZ.slots.length := by rw [hf.hlen]; exact hltS
    rcases hf.hslots sidx with ⟨gnS, _⟩ |
      ⟨cS1, cZ1, gS1, gZ1, halS, halZ, hcS_ns, hhdrS, hhdrZ, hshS, hshZ, hkind, _, hpub0⟩
    · rw [gS] at gnS; cases gnS
    rw [gS] at gS1; injection gS1 with e1; subst e1
    rw [gZ] at gZ1; injection gZ1 with e2; subst e2
    unfold execSetTag at hok ⊢; dsimp only [] at hok ⊢
    unfold getStackCell setStackCell at hok ⊢
    rw [hf.hfid]
    simp only [beq_self_eq_true, ↓reduceIte] at hok ⊢
    rw [gS] at hok; rw [gZ]
    dsimp only [] at hok ⊢
    have hnotS : (!cS.alive) = false := by simp [halS]
    have hnotZ : (!cZ.alive) = false := by simp [halZ]
    rw [hnotS] at hok; rw [hnotZ]
    simp only [Bool.false_eq_true, hltS, hltZ, ↓reduceIte, Except.ok.injEq, Prod.mk.injEq] at hok ⊢
    rcases hok with ⟨rfl, rfl⟩
    let newS : ObjCell := { cS with tag := cidx }
    let newZ : ObjCell := { cZ with tag := cidx }
    let topS' : StackFrame := { topS with slots := topS.slots.set sidx newS }
    let topZ' : StackFrame := { topZ with slots := topZ.slots.set sidx newZ }
    have hf' : FrameSlotSim hZ topS' topZ' envS live := {
      hfid := by dsimp only [topS', topZ']; exact hf.hfid
      hlen := by dsimp only [topS', topZ']; simp [hf.hlen]
      hslots := fun i => by
        by_cases his : i = sidx
        · subst his
          exact Or.inr ⟨newS, newZ,
            list_getElem?_set_same topS.slots i newS cS gS,
            list_getElem?_set_same topZ.slots i newZ cZ gZ,
            halS, halZ, hcS_ns, hhdrS, hhdrZ, hshS, hshZ, hkind, rfl, hpub0⟩
        · dsimp only [topS', topZ']
          rw [list_getElem?_set_diff topS.slots sidx i newS his,
              list_getElem?_set_diff topZ.slots sidx i newZ his]
          exact hf.hslots i
      hlive := fun w hw => by
        by_cases hwx : w = x
        · subst hwx
          exact ⟨sidx, newS, newZ, hlook,
            list_getElem?_set_same topS.slots sidx newS cS gS,
            list_getElem?_set_same topZ.slots sidx newZ cZ gZ,
            hflds, hbts, huniq⟩
        · obtain ⟨sw, cSw, cZw, hlw, gSw, gZw, hfw, hbw, huw⟩ := hf.hlive w hw
          have hsw_ne : sw ≠ sidx := fun heq => by subst heq; exact huniq w hw hwx hlw
          refine ⟨sw, cSw, cZw, hlw, ?_, ?_, hfw, hbw, huw⟩
          · dsimp only [topS']; rw [list_getElem?_set_diff topS.slots sidx sw newS hsw_ne]; exact gSw
          · dsimp only [topZ']; rw [list_getElem?_set_diff topZ.slots sidx sw newZ hsw_ne]; exact gZw
      hwiped := fun i ci gi => by
        dsimp only [topZ'] at gi
        rcases list_getElem?_set_cases topZ.slots sidx i newZ cZ ci gZ gi with
          ⟨rfl, _⟩ | ⟨_, gi0⟩
        · exact Or.inr ⟨x, hxl, hlook⟩
        · exact hf.hwiped i ci gi0
    }
    have henv' : EnvSecretInv isSecretType Γ promoted borrowedParams hZ topS' topZ' remS remZ envS := by
      intro z vz hvz
      obtain ⟨hsome, hbody⟩ := henv z vz hvz
      refine ⟨hsome, ?_⟩
      by_cases hzp : varSetMem z promoted = true
      · simp only [hzp, ↓reduceIte] at hbody ⊢
        obtain ⟨sz, cZz, hv_eq, gZz, hsec_z⟩ := hbody
        by_cases hsz : sz = sidx
        · subst hsz; rw [gZ] at gZz; injection gZz with ec; subst ec
          exact ⟨sz, newZ, hv_eq, list_getElem?_set_same topZ.slots sz newZ cZ gZ, hsec_z⟩
        · refine ⟨sz, cZz, hv_eq, ?_, hsec_z⟩
          dsimp only [topZ']; rw [list_getElem?_set_diff topZ.slots sidx sz newZ hsz]; exact gZz
      · simp only [Bool.eq_false_iff.mpr hzp, Bool.false_eq_true, ↓reduceIte] at hbody ⊢
        exact hbody
    exact ⟨hZ, topS', topZ', rfl, rfl, by simp [topZ', newZ, hf.hfid],
      hrel, hsecH, heapSecretMono_refl hZ, hf', henv'⟩
  · simp only [Bool.eq_false_iff.mpr hxp, hxb, Bool.false_eq_true, ↓reduceIte] at hcls
    have hnoStack : NoStackPtr target := by
      by_cases hxs : isSecretVar isSecretType Γ x = true
      · simp only [hxs, ↓reduceIte] at hcls
        obtain ⟨_, _, hva, _, _⟩ := hcls; rw [hva]; trivial
      · simp only [Bool.eq_false_iff.mpr hxs, Bool.false_eq_true, ↓reduceIte] at hcls
        exact hcls.1
    cases target with
    | scalar _ | erased | resetTok _ | uninit => simp [execSetTag] at hok
    | ptr l =>
      cases l with
      | stack _ _ => exact False.elim hnoStack
      | heap a =>
        unfold execSetTag at hok ⊢; dsimp only [] at hok ⊢
        cases gS : hS[a]? with
        | none => rw [gS] at hok; simp at hok
        | some cS =>
          rw [gS] at hok; dsimp only [] at hok
          obtain ⟨cZ, gZ, hr⟩ := heapSecretRel_get_some hrel gS
          rw [gZ]; dsimp only []
          by_cases hbad : (!cS.alive || cS.isResetShell) = true
          · simp [hbad] at hok
          have halS : cS.alive = true := by cases h1 : cS.alive <;> simp_all
          have hshS : cS.isResetShell = false := by cases h2 : cS.isResetShell <;> simp_all
          have halZ : cZ.alive = true := hr.halive.trans halS
          have hshZ : cZ.isResetShell = false := hr.hshell.trans hshS
          have hnotS : (!cS.alive || cS.isResetShell) = false := by simp [halS, hshS]
          have hnotZ : (!cZ.alive || cZ.isResetShell) = false := by simp [halZ, hshZ]
          rw [hnotS] at hok; rw [hnotZ]
          have hhdr_bne : (cZ.header != HeaderKind.heapRC 1) = (cS.header != HeaderKind.heapRC 1) := by
            rw [hr.hheader]
          rw [hhdr_bne]
          by_cases hhdr : (cS.header != HeaderKind.heapRC 1) = true
          · rw [hhdr] at hok; simp at hok
          have hhdrF : (cS.header != HeaderKind.heapRC 1) = false := Bool.eq_false_iff.mpr hhdr
          rw [hhdrF] at hok; rw [hhdrF]
          simp only [Bool.false_eq_true, ↓reduceIte, Except.ok.injEq, Prod.mk.injEq] at hok ⊢
          rcases hok with ⟨rfl, rfl⟩
          let newS : ObjCell := { cS with tag := cidx }
          let newZ : ObjCell := { cZ with tag := cidx }
          have hrel' : HeapSecretRel (hS.set a newS) (hZ.set a newZ) :=
            heapSecretRel_set hrel gS gZ
              ⟨hr.hcS_noSec, hr.halive, hr.hheader, hr.hkind, rfl, hr.hshell, hr.hfields, hr.hbytes⟩
          have hmono := heapSecretMono_set gZ (c' := newZ) rfl
          have hsecH' : SecretHeapInv (hZ.set a newZ) := {
            hlive_uniq := fun j cj gj hsec hal => by
              rcases list_getElem?_set_cases hZ a j newZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
              · exact hsecH.hlive_uniq a cZ gZ hsec halZ
              · exact hsecH.hlive_uniq j cj gj0 hsec hal
            hdead_wiped := fun j cj gj hsec hdead' => by
              rcases list_getElem?_set_cases hZ a j newZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
              · dsimp only [newZ] at hdead'; rw [halZ] at hdead'; cases hdead'
              · exact hsecH.hdead_wiped j cj gj0 hsec hdead'
            hfields_pub := fun j cj gj hal hsh fv hfv => by
              rcases list_getElem?_set_cases hZ a j newZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
              · exact valNonSecret_mono hmono (hsecH.hfields_pub a cZ gZ halZ hshZ fv hfv)
              · exact valNonSecret_mono hmono (hsecH.hfields_pub j cj gj0 hal hsh fv hfv)
          }
          exact ⟨hZ.set a newZ, topS, topZ, rfl, rfl, ⟨rfl, rfl⟩, hrel', hsecH', hmono,
            frameSlotSim_heapMono hmono hf, envSecretInv_heapMono henv hmono⟩

/-- Promoted `.stackLocal` constructor allocation (`sallocCtor`) preserves `FrameSlotSim` and
    `EnvSecretInv` under `varSetInsert x live`. -/
theorem sallocCtor_secret_sim {isSecretType : TypeTag → Bool} {Γ : TypeEnv}
    {promoted borrowedParams live : VarSet} {hZ : Heap}
    {topS topZ : StackFrame} {remS remZ : StackFrames} {envS : Env}
    {x : VarId} {ty : TypeTag} {tag : Nat} {argVals : List Val} {scalarBytes : List UInt8}
    (hf : FrameSlotSim hZ topS topZ envS live)
    (henv : EnvSecretInv isSecretType Γ promoted borrowedParams hZ topS topZ remS remZ envS)
    (hxp : varSetMem x promoted = true)
    (hxl_not : varSetMem x live = false)
    (hbm : binderMatchesEnv isSecretType Γ x ty = true)
    (hargs_pub : ∀ fv ∈ argVals, ValNonSecret hZ fv) :
    let cS : ObjCell := {
      alive := true, header := .nonHeapZeroRC, kind := .ctor, tag := tag,
      fields := argVals, bytes := scalarBytes, secret := false, isResetShell := false }
    let cZ : ObjCell := {
      alive := true, header := .nonHeapZeroRC, kind := .ctor, tag := tag,
      fields := argVals, bytes := scalarBytes, secret := isSecretType ty, isResetShell := false }
    let topS' : StackFrame := { topS with slots := topS.slots ++ [cS] }
    let topZ' : StackFrame := { topZ with slots := topZ.slots ++ [cZ] }
    let envS' := envBind envS x (.ptr (.stack topS.frameId topS.slots.length))
    FrameSlotSim hZ topS' topZ' envS' (varSetInsert x live) ∧
    EnvSecretInv isSecretType Γ promoted borrowedParams
      hZ topS' topZ' remS remZ envS' := by
  intro cS cZ topS' topZ' envS'
  obtain ⟨hsome_x, his_x⟩ := binderMatchesEnv_spec hbm
  have hne_live : ∀ u, varSetMem u live = true → u ≠ x := by
    intro u hu heq; subst heq; rw [hxl_not] at hu; cases hu
  have gS_last : topS'.slots[topS.slots.length]? = some cS :=
    list_getElem?_append_singleton_last topS.slots cS
  have gZ_last : topZ'.slots[topS.slots.length]? = some cZ := by
    dsimp only [topZ']
    rw [← hf.hlen]
    exact list_getElem?_append_singleton_last topZ.slots cZ
  have hf' : FrameSlotSim hZ topS' topZ' envS' (varSetInsert x live) := {
    hfid := by dsimp only [topS', topZ']; exact hf.hfid
    hlen := by dsimp only [topS', topZ']; simp [hf.hlen]
    hslots := fun i => by
      cases Nat.lt_trichotomy i topS.slots.length with
      | inl hlt =>
        rcases hf.hslots i with ⟨gnS, _⟩ |
          ⟨cSi, cZi, gSi, gZi, p1, p2, p3, p4, p5, p6, p7, p8, p9, p10⟩
        · exfalso
          obtain ⟨_, gc⟩ := (sec_getElem?_isSome_iff_lt topS.slots i).mpr hlt
          rw [gnS] at gc; cases gc
        · exact Or.inr ⟨cSi, cZi,
            sec_getElem?_append_left topS.slots [cS] i cSi gSi,
            sec_getElem?_append_left topZ.slots [cZ] i cZi gZi,
            p1, p2, p3, p4, p5, p6, p7, p8, p9, p10⟩
      | inr hor =>
        rcases hor with rfl | hgt
        · exact Or.inr ⟨cS, cZ, gS_last, gZ_last,
            rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, hargs_pub⟩
        · have hgeS : topS'.slots.length ≤ i := by dsimp only [topS']; simp; omega
          have hgeZ : topZ'.slots.length ≤ i := by dsimp only [topZ']; simp [hf.hlen]; omega
          exact Or.inl ⟨List.getElem?_eq_none hgeS, List.getElem?_eq_none hgeZ⟩
    hlive := fun w hw => by
      rcases (varSetMem_insert_iff w x live).mp hw with rfl | hwl
      · refine ⟨topS.slots.length, cS, cZ, envLookup_bind_eq _ _ _, gS_last, gZ_last,
          rfl, rfl, fun y hy hy_ne => ?_⟩
        rcases (varSetMem_insert_iff y w live).mp hy with rfl | hyl
        · exact absurd rfl hy_ne
        · obtain ⟨sy, cSy, _, hly, gSy, _, _, _, _⟩ := hf.hlive y hyl
          have hsy_lt : sy < topS.slots.length :=
            (sec_getElem?_isSome_iff_lt topS.slots sy).mp ⟨cSy, gSy⟩
          dsimp only [envS']
          rw [envLookup_bind_ne envS w y _ hy_ne, hly]
          intro heq; cases heq; omega
      · have hwx : w ≠ x := hne_live w hwl
        obtain ⟨sw, cSw, cZw, hlw, gSw, gZw, hfw, hbw, huw⟩ := hf.hlive w hwl
        have hsw_lt : sw < topS.slots.length :=
          (sec_getElem?_isSome_iff_lt topS.slots sw).mp ⟨cSw, gSw⟩
        have hlw' : envLookup envS' w = some (.ptr (.stack topS.frameId sw)) := by
          dsimp only [envS']; rw [envLookup_bind_ne envS x w _ hwx]; exact hlw
        refine ⟨sw, cSw, cZw, hlw',
          sec_getElem?_append_left topS.slots [cS] sw cSw gSw,
          sec_getElem?_append_left topZ.slots [cZ] sw cZw gZw,
          hfw, hbw, fun y hy hy_ne => ?_⟩
        rcases (varSetMem_insert_iff y x live).mp hy with rfl | hyl
        · dsimp only [envS']; rw [envLookup_bind_eq]
          intro heq; cases heq; omega
        · dsimp only [envS']
          rw [envLookup_bind_ne envS x y _ (hne_live y hyl)]
          exact huw y hyl hy_ne
    hwiped := fun i ci gi => by
      dsimp only [topZ'] at gi
      rcases list_getElem?_append_singleton_cases topZ.slots cZ i ci gi with
        gi0 | ⟨hi_eq, _⟩
      · rcases hf.hwiped i ci gi0 with hcz | ⟨y, hyl, hly⟩
        · exact Or.inl hcz
        · refine Or.inr ⟨y, (varSetMem_insert_iff y x live).mpr (Or.inr hyl), ?_⟩
          dsimp only [envS']
          rw [envLookup_bind_ne envS x y _ (hne_live y hyl)]; exact hly
      · rw [hf.hlen] at hi_eq; subst hi_eq
        exact Or.inr ⟨x, (varSetMem_insert_iff x x live).mpr (Or.inl rfl), envLookup_bind_eq _ _ _⟩
  }
  refine ⟨hf', fun z vz hvz => ?_⟩
  by_cases hzx : z = x
  · subst hzx
    dsimp only [envS'] at hvz
    rw [envLookup_bind_eq] at hvz; injection hvz with ev; subst ev
    refine ⟨hsome_x, ?_⟩
    simp only [hxp, ↓reduceIte]
    exact ⟨topS.slots.length, cZ, rfl, gZ_last, his_x.symm⟩
  · dsimp only [envS'] at hvz
    rw [envLookup_bind_ne envS x z _ hzx] at hvz
    obtain ⟨hsome, hbody⟩ := henv z vz hvz
    refine ⟨hsome, ?_⟩
    by_cases hzp : varSetMem z promoted = true
    · simp only [hzp, ↓reduceIte] at hbody ⊢
      obtain ⟨sz, cZz, hv_eq, gZz, hsec_z⟩ := hbody
      exact ⟨sz, cZz, hv_eq, sec_getElem?_append_left topZ.slots [cZ] sz cZz gZz, hsec_z⟩
    · simp only [Bool.eq_false_iff.mpr hzp, Bool.false_eq_true, ↓reduceIte] at hbody ⊢
      exact hbody

/-! ## Section 3: Join-Point Pools, Call-Stack Bisimulation, and Lockstep/Stuttering `step_secret_sim` -/

/-- Join-point pool invariant when `promoted = []`. -/
inductive JpZeroPoolInv (isSecretType : TypeTag → Bool) (layouts : LayoutEnv) (prog : Prog)
    (resultTy : TypeTag) (borrowedParams : VarSet) (Γ : TypeEnv)
    (jpEnvS jpEnvZ : JpEnv) : List (JpId × List Param) → Prop where
  | nil : JpZeroPoolInv isSecretType layouts prog resultTy borrowedParams Γ jpEnvS jpEnvZ []
  | extend {jpt0 : List (JpId × List Param)} {j : JpId} {ps : List Param} {body0 : Code} :
      JpZeroPoolInv isSecretType layouts prog resultTy borrowedParams Γ jpEnvS jpEnvZ jpt0 →
      (assocGet jpt0 j).isNone = true →
      noDupParamIds ps = true →
      ps.all (fun p =>
        (p.own != .borrowed) &&
        !varSetMem p.id borrowedParams &&
        binderMatchesEnv isSecretType Γ p.id p.ty) = true →
      (checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpt0 body0 = true ∨
       checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ (assocSet jpt0 j ps) body0 = true) →
      jpLookup jpEnvS j = some { params := ps, body := lowerCodeToStack [] body0 } →
      jpLookup jpEnvZ j = some { params := ps, body := lowerCodeToSecretZeroize isSecretType Γ [] body0 } →
      JpZeroPoolInv isSecretType layouts prog resultTy borrowedParams Γ jpEnvS jpEnvZ (assocSet jpt0 j ps)

theorem jpZeroPoolInv_weakenBind {isSecretType : TypeTag → Bool} {layouts : LayoutEnv} {prog : Prog}
    {resultTy : TypeTag} {borrowedParams : VarSet} {Γ : TypeEnv}
    {jpEnvS jpEnvZ : JpEnv} {jpt : List (JpId × List Param)}
    (hinv : JpZeroPoolInv isSecretType layouts prog resultTy borrowedParams Γ jpEnvS jpEnvZ jpt)
    {jNew : JpId} (hnone : assocGet jpt jNew = none) (cS cZ : JpClosure) :
    JpZeroPoolInv isSecretType layouts prog resultTy borrowedParams Γ
      (jpBind jpEnvS jNew cS) (jpBind jpEnvZ jNew cZ) jpt := by
  induction hinv with
  | nil => exact .nil
  | @extend jpt0 j0 ps0 body0 hinv0 hnone0 hnd0 hps0 hbody0 hlS0 hlZ0 ih =>
    have hjne : j0 ≠ jNew := fun heq => by
      subst heq; rw [assocGet_assocSet_eq] at hnone; cases hnone
    have hnone_sub : assocGet jpt0 jNew = none := by
      rw [assocGet_assocSet_ne jpt0 j0 jNew ps0 hjne.symm] at hnone; exact hnone
    exact .extend (ih hnone_sub) hnone0 hnd0 hps0 hbody0
      (by rw [jpLookup_bind_ne _ _ _ _ hjne]; exact hlS0)
      (by rw [jpLookup_bind_ne _ _ _ _ hjne]; exact hlZ0)

theorem jpZeroPoolInv_lookup {isSecretType : TypeTag → Bool} {layouts : LayoutEnv} {prog : Prog}
    {resultTy : TypeTag} {borrowedParams : VarSet} {Γ : TypeEnv}
    {jpEnvS jpEnvZ : JpEnv} {jpt : List (JpId × List Param)}
    (hinv : JpZeroPoolInv isSecretType layouts prog resultTy borrowedParams Γ jpEnvS jpEnvZ jpt)
    {j : JpId} {ps : List Param} (hget : assocGet jpt j = some ps) :
    ∃ jptDecl body0,
      jpLookup jpEnvS j = some { params := ps, body := lowerCodeToStack [] body0 } ∧
      jpLookup jpEnvZ j = some { params := ps, body := lowerCodeToSecretZeroize isSecretType Γ [] body0 } ∧
      noDupParamIds ps = true ∧
      ps.all (fun p =>
        (p.own != .borrowed) &&
        !varSetMem p.id borrowedParams &&
        binderMatchesEnv isSecretType Γ p.id p.ty) = true ∧
      checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jptDecl body0 = true ∧
      JpZeroPoolInv isSecretType layouts prog resultTy borrowedParams Γ jpEnvS jpEnvZ jptDecl := by
  induction hinv with
  | nil => simp [assocGet] at hget
  | @extend jpt0 j0 ps0 body0 hinv0 hnone0 hnd0 hps0 hbody0 hlS0 hlZ0 ih =>
    by_cases heq : j = j0
    · subst heq
      rw [assocGet_assocSet_eq] at hget; injection hget with hps; subst hps
      rcases hbody0 with hbDag | hbLoop
      · exact ⟨jpt0, body0, hlS0, hlZ0, hnd0, hps0, hbDag, hinv0⟩
      · exact ⟨assocSet jpt0 j ps0, body0, hlS0, hlZ0, hnd0, hps0, hbLoop,
          .extend hinv0 hnone0 hnd0 hps0 (Or.inr hbLoop) hlS0 hlZ0⟩
    · rw [assocGet_assocSet_ne jpt0 j0 j ps0 heq] at hget
      exact ih hget

/-- Coupled join-point pool invariant when `promoted` is verified by `checkPromotedCode`. -/
inductive JpPromPoolInv (isSecretType : TypeTag → Bool) (layouts : LayoutEnv) (prog : Prog)
    (selfName : String) (resultTy : TypeTag) (promoted borrowedParams : VarSet) (Γ : TypeEnv)
    (jpEnvS jpEnvZ : JpEnv) : List (JpId × List Param) → List (JpId × VarSet) → Prop where
  | nil : JpPromPoolInv isSecretType layouts prog selfName resultTy promoted borrowedParams Γ jpEnvS jpEnvZ [] []
  | extend {jpt0 : List (JpId × List Param)} {jpl0 : List (JpId × VarSet)}
      {j : JpId} {ps : List Param} {expLive : VarSet} {body0 : Code} :
      JpPromPoolInv isSecretType layouts prog selfName resultTy promoted borrowedParams Γ jpEnvS jpEnvZ jpt0 jpl0 →
      (assocGet jpt0 j).isNone = true →
      (assocGet jpl0 j).isNone = true →
      noDupParamIds ps = true →
      ps.all (fun p => !varSetMem p.id promoted) = true →
      ps.all (fun p =>
        (p.own != .borrowed) &&
        !varSetMem p.id borrowedParams &&
        binderMatchesEnv isSecretType Γ p.id p.ty) = true →
      (∀ u, varSetMem u expLive = true → varSetMem u promoted = true) →
      ((checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpt0 body0 = true ∧
        checkPromotedCode prog selfName layouts promoted jpl0 expLive body0 = true) ∨
       (checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ (assocSet jpt0 j ps) body0 = true ∧
        checkPromotedCode prog selfName layouts promoted (assocSet jpl0 j expLive) expLive body0 = true)) →
      jpLookup jpEnvS j = some { params := ps, body := lowerCodeToStack promoted body0 } →
      jpLookup jpEnvZ j = some { params := ps, body := lowerCodeToSecretZeroize isSecretType Γ promoted body0 } →
      JpPromPoolInv isSecretType layouts prog selfName resultTy promoted borrowedParams Γ
        jpEnvS jpEnvZ (assocSet jpt0 j ps) (assocSet jpl0 j expLive)

theorem jpPromPoolInv_weakenBind {isSecretType : TypeTag → Bool} {layouts : LayoutEnv} {prog : Prog}
    {selfName : String} {resultTy : TypeTag} {promoted borrowedParams : VarSet} {Γ : TypeEnv}
    {jpEnvS jpEnvZ : JpEnv} {jpt : List (JpId × List Param)} {jpl : List (JpId × VarSet)}
    (hinv : JpPromPoolInv isSecretType layouts prog selfName resultTy promoted borrowedParams Γ jpEnvS jpEnvZ jpt jpl)
    {jNew : JpId} (hnone : assocGet jpt jNew = none) (cS cZ : JpClosure) :
    JpPromPoolInv isSecretType layouts prog selfName resultTy promoted borrowedParams Γ
      (jpBind jpEnvS jNew cS) (jpBind jpEnvZ jNew cZ) jpt jpl := by
  induction hinv with
  | nil => exact .nil
  | @extend jpt0 jpl0 j0 ps0 exp0 body0 hinv0 hnt0 hnl0 hnd0 hnp0 hps0 hexp0 hbody0 hlS0 hlZ0 ih =>
    have hjne : j0 ≠ jNew := fun heq => by
      subst heq; rw [assocGet_assocSet_eq] at hnone; cases hnone
    have hnone_sub : assocGet jpt0 jNew = none := by
      rw [assocGet_assocSet_ne jpt0 j0 jNew ps0 hjne.symm] at hnone; exact hnone
    exact .extend (ih hnone_sub) hnt0 hnl0 hnd0 hnp0 hps0 hexp0 hbody0
      (by rw [jpLookup_bind_ne _ _ _ _ hjne]; exact hlS0)
      (by rw [jpLookup_bind_ne _ _ _ _ hjne]; exact hlZ0)

theorem jpPromPoolInv_lookup {isSecretType : TypeTag → Bool} {layouts : LayoutEnv} {prog : Prog}
    {selfName : String} {resultTy : TypeTag} {promoted borrowedParams : VarSet} {Γ : TypeEnv}
    {jpEnvS jpEnvZ : JpEnv} {jpt : List (JpId × List Param)} {jpl : List (JpId × VarSet)}
    (hinv : JpPromPoolInv isSecretType layouts prog selfName resultTy promoted borrowedParams Γ jpEnvS jpEnvZ jpt jpl)
    {j : JpId} {ps : List Param} (hgetT : assocGet jpt j = some ps) :
    ∃ jptDecl jplDecl expLive body0,
      assocGet jpl j = some expLive ∧
      jpLookup jpEnvS j = some { params := ps, body := lowerCodeToStack promoted body0 } ∧
      jpLookup jpEnvZ j = some { params := ps, body := lowerCodeToSecretZeroize isSecretType Γ promoted body0 } ∧
      noDupParamIds ps = true ∧
      ps.all (fun p => !varSetMem p.id promoted) = true ∧
      ps.all (fun p =>
        (p.own != .borrowed) &&
        !varSetMem p.id borrowedParams &&
        binderMatchesEnv isSecretType Γ p.id p.ty) = true ∧
      (∀ u, varSetMem u expLive = true → varSetMem u promoted = true) ∧
      checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jptDecl body0 = true ∧
      checkPromotedCode prog selfName layouts promoted jplDecl expLive body0 = true ∧
      JpPromPoolInv isSecretType layouts prog selfName resultTy promoted borrowedParams Γ
        jpEnvS jpEnvZ jptDecl jplDecl := by
  induction hinv with
  | nil => simp [assocGet] at hgetT
  | @extend jpt0 jpl0 j0 ps0 exp0 body0 hinv0 hnt0 hnl0 hnd0 hnp0 hps0 hexp0 hbody0 hlS0 hlZ0 ih =>
    by_cases heq : j = j0
    · subst heq
      rw [assocGet_assocSet_eq] at hgetT; injection hgetT with hps; subst hps
      rcases hbody0 with ⟨hsDag, hpDag⟩ | ⟨hsLoop, hpLoop⟩
      · exact ⟨jpt0, jpl0, exp0, body0, assocGet_assocSet_eq _ _ _,
          hlS0, hlZ0, hnd0, hnp0, hps0, hexp0, hsDag, hpDag, hinv0⟩
      · exact ⟨assocSet jpt0 j ps0, assocSet jpl0 j exp0, exp0, body0, assocGet_assocSet_eq _ _ _,
          hlS0, hlZ0, hnd0, hnp0, hps0, hexp0, hsLoop, hpLoop,
          .extend hinv0 hnt0 hnl0 hnd0 hnp0 hps0 hexp0 (Or.inr ⟨hsLoop, hpLoop⟩) hlS0 hlZ0⟩
    · rw [assocGet_assocSet_ne jpt0 j0 j ps0 heq] at hgetT
      obtain ⟨jptD, jplD, expD, bodyD, hglD, p1, p2, p3, p4, p5, p6, p7, p8, p9⟩ := ih hgetT
      rw [assocGet_assocSet_ne jpl0 j0 j exp0 heq]
      exact ⟨jptD, jplD, expD, bodyD, hglD, p1, p2, p3, p4, p5, p6, p7, p8, p9⟩

/-- Per-frame code lowering & static check invariant coupling `codeS` and `codeZ` via `code0`. -/
def SecretFrameCodeInv (isSecretType : TypeTag → Bool) (layouts : LayoutEnv) (prog : Prog)
    (promoted borrowedParams live : VarSet) (Γ : TypeEnv)
    (resultTy : TypeTag) (jpEnvS jpEnvZ : JpEnv) (code0 codeS codeZ : Code) : Prop :=
  codeS = lowerCodeToStack promoted code0 ∧
  codeZ = lowerCodeToSecretZeroize isSecretType Γ promoted code0 ∧
  (∀ u, varSetMem u live = true → varSetMem u promoted = true) ∧
  ((promoted = [] ∧ live = [] ∧
    ∃ jpTypes,
      checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes code0 = true ∧
      JpZeroPoolInv isSecretType layouts prog resultTy borrowedParams Γ jpEnvS jpEnvZ jpTypes) ∨
   (∃ selfName jpTypes jpLive,
      checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes code0 = true ∧
      checkPromotedCode prog selfName layouts promoted jpLive live code0 = true ∧
      JpPromPoolInv isSecretType layouts prog selfName resultTy promoted borrowedParams Γ
        jpEnvS jpEnvZ jpTypes jpLive))

/-- Call-stack continuation invariant across frozen caller frames `remS` and `remZ`,
    indexed by `minFid` and the active frame's `curResultTy : TypeTag`. -/
inductive CallStackSecretSim (isSecretType : TypeTag → Bool) (layouts : LayoutEnv) (prog : Prog) :
    Heap → StackFrames → StackFrames → List CallCont → List CallCont → Nat → TypeTag → Prop where
  | nil (hZ : Heap) (minFid : Nat) (rootResTy : TypeTag) :
      CallStackSecretSim isSecretType layouts prog hZ [] [] [] [] minFid rootResTy
  | cons {hZ : Heap} {topCallerS topCallerZ : StackFrame}
      {remCallerS remCallerZ : StackFrames}
      {contS contZ : CallCont} {csRestS csRestZ : List CallCont}
      {promC bpC liveC : VarSet} {ΓC : TypeEnv}
      {callerResultTy calleeResultTy : TypeTag} {code0C : Code} {minFid : Nat} :
      topCallerS.frameId < minFid →
      contS.callerFrameDepth = (topCallerS :: remCallerS).length →
      contZ.callerFrameDepth = (topCallerZ :: remCallerZ).length →
      contZ.retVar = contS.retVar →
      contZ.callerEnv = contS.callerEnv →
      varSetMem contS.retVar promC = false →
      varSetMem contS.retVar bpC = false →
      binderMatchesEnv isSecretType ΓC contS.retVar calleeResultTy = true →
      FrameSlotSim hZ topCallerS topCallerZ contS.callerEnv liveC →
      EnvSecretInv isSecretType ΓC promC bpC hZ topCallerS topCallerZ remCallerS remCallerZ contS.callerEnv →
      SecretFrameCodeInv isSecretType layouts prog
        promC bpC liveC ΓC callerResultTy contS.callerJpEnv contZ.callerJpEnv
        code0C contS.contCode contZ.contCode →
      CallStackSecretSim isSecretType layouts prog hZ remCallerS remCallerZ
        csRestS csRestZ topCallerS.frameId callerResultTy →
      CallStackSecretSim isSecretType layouts prog hZ
        (topCallerS :: remCallerS) (topCallerZ :: remCallerZ)
        (contS :: csRestS) (contZ :: csRestZ) minFid calleeResultTy

theorem callStackSecretSim_heapMono {isSecretType : TypeTag → Bool} {layouts : LayoutEnv}
    {prog : Prog} {h₁ h₂ : Heap} (hm : HeapSecretMono h₁ h₂)
    {remS remZ : StackFrames} {csS csZ : List CallCont} {minFid : Nat} {resTy : TypeTag}
    (hcs : CallStackSecretSim isSecretType layouts prog h₁ remS remZ csS csZ minFid resTy) :
    CallStackSecretSim isSecretType layouts prog h₂ remS remZ csS csZ minFid resTy := by
  induction hcs with
  | nil => exact .nil h₂ _ _
  | cons hlt hdS hdZ hrv henvEq hrp hrb hbm hf henv hcode _ ih =>
    exact .cons hlt hdS hdZ hrv henvEq hrp hrb hbm
      (frameSlotSim_heapMono hm hf) (envSecretInv_heapMono henv hm) hcode ih

theorem callStackSecretSim_outerAligned {isSecretType : TypeTag → Bool} {layouts : LayoutEnv}
    {prog : Prog} {hZ : Heap} {remS remZ : StackFrames} {csS csZ : List CallCont}
    {minFid : Nat} {resTy : TypeTag}
    (hcs : CallStackSecretSim isSecretType layouts prog hZ remS remZ csS csZ minFid resTy) :
    OuterFramesAligned remS remZ := by
  induction hcs with
  | nil => exact .nil
  | cons _ _ _ _ _ _ _ _ hf _ _ _ ih =>
    exact frameSlotSim_to_outer hf ih

/-- Full small-step machine bisimulation coupling `(progS, sS)` and `(progZ, sZ)`. -/
def SecretMachineSim (isSecretType : TypeTag → Bool) (layouts : LayoutEnv) (prog : Prog)
    (sS sZ : MachineState) : Prop :=
  checkSecretProg isSecretType layouts prog = true ∧
  sZ.env = sS.env ∧
  sZ.nextFrameId = sS.nextFrameId ∧
  HeapSecretRel sS.heap sZ.heap ∧
  SecretHeapInv sZ.heap ∧
  ∃ (topS topZ : StackFrame) (remS remZ : StackFrames)
    (promoted borrowedParams live : VarSet) (Γ : TypeEnv)
    (resultTy : TypeTag) (code0 : Code),
    sS.stackFrames = topS :: remS ∧
    sZ.stackFrames = topZ :: remZ ∧
    topS.frameId < sS.nextFrameId ∧
    FrameSlotSim sZ.heap topS topZ sS.env live ∧
    EnvSecretInv isSecretType Γ promoted borrowedParams sZ.heap topS topZ remS remZ sS.env ∧
    SecretFrameCodeInv isSecretType layouts prog promoted borrowedParams live Γ
      resultTy sS.jpEnv sZ.jpEnv code0 sS.code sZ.code ∧
    CallStackSecretSim isSecretType layouts prog sZ.heap remS remZ
      sS.callStack sZ.callStack topS.frameId resultTy

/-! ### Helper Lemmas for `cases`, `jmp`, and `call` Parameter Binding -/

theorem selectCaseAlt_secret_sync {isSecretType : TypeTag → Bool} {layouts : LayoutEnv}
    {prog : Prog} {resultTy : TypeTag} {promoted borrowedParams : VarSet} {Γ : TypeEnv}
    {jpTypes : List (JpId × List Param)} {tag : Nat} :
    ∀ (alts : CaseAlts) (def? : OptCode) {brS : Code},
      checkSecretAlts isSecretType layouts prog resultTy borrowedParams Γ jpTypes alts = true →
      checkSecretOpt isSecretType layouts prog resultTy borrowedParams Γ jpTypes def? = true →
      selectCaseAlt tag (lowerAltsToStack promoted alts) (lowerOptToStack promoted def?) = some brS →
      ∃ br0,
        selectCaseAlt tag alts def? = some br0 ∧
        brS = lowerCodeToStack promoted br0 ∧
        selectCaseAlt tag (lowerAltsToSecretZeroize isSecretType Γ promoted alts)
          (lowerOptToSecretZeroize isSecretType Γ promoted def?) =
          some (lowerCodeToSecretZeroize isSecretType Γ promoted br0) ∧
        checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes br0 = true
  | .nil, .none, _, _, _, hsel => by simp [lowerAltsToStack, lowerOptToStack, selectCaseAlt] at hsel
  | .nil, .some d, _, _, hd, hsel => by
    simp only [lowerAltsToStack, lowerOptToStack, selectCaseAlt, Option.some.injEq] at hsel
    exact ⟨d, rfl, hsel.symm, rfl, hd⟩
  | .cons cidx b rest, def?, brS, ha, hd, hsel => by
    unfold checkSecretAlts at ha; simp only [Bool.and_eq_true] at ha
    simp only [lowerAltsToStack, selectCaseAlt] at hsel
    by_cases htag : (tag == cidx) = true
    · simp only [htag, ↓reduceIte, Option.some.injEq] at hsel
      refine ⟨b, ?_, hsel.symm, ?_, ha.1⟩
      · simp [selectCaseAlt, htag]
      · simp [lowerAltsToSecretZeroize, selectCaseAlt, htag]
    · have htf : (tag == cidx) = false := Bool.eq_false_iff.mpr htag
      simp only [htf, Bool.false_eq_true, ↓reduceIte] at hsel
      obtain ⟨br0, hs0, heqS, hsZ, hchk0⟩ := selectCaseAlt_secret_sync rest def? ha.2 hd hsel
      refine ⟨br0, ?_, heqS, ?_, hchk0⟩
      · simp [selectCaseAlt, htf, hs0]
      · simp [lowerAltsToSecretZeroize, selectCaseAlt, htf, hsZ]

theorem selectCaseAlt_checkPromoted {prog : Prog} {selfName : String} {layouts : LayoutEnv}
    {promoted : VarSet} {jpLive : List (JpId × VarSet)} {live : VarSet} {tag : Nat} :
    ∀ (alts : CaseAlts) (def? : OptCode) {br0 : Code},
      checkPromotedAlts prog selfName layouts promoted jpLive live alts = true →
      checkPromotedOpt prog selfName layouts promoted jpLive live def? = true →
      selectCaseAlt tag alts def? = some br0 →
      checkPromotedCode prog selfName layouts promoted jpLive live br0 = true
  | .nil, .none, _, _, _, hsel => by simp [selectCaseAlt] at hsel
  | .nil, .some _, _, _, hd, hsel => by
    simp only [selectCaseAlt, Option.some.injEq] at hsel; subst hsel; exact hd
  | .cons cidx b rest, def?, br0, ha, hd, hsel => by
    unfold checkPromotedAlts at ha; simp only [Bool.and_eq_true] at ha
    unfold selectCaseAlt at hsel
    by_cases htag : (tag == cidx) = true
    · simp only [htag, ↓reduceIte, Option.some.injEq] at hsel; subst hsel; exact ha.1
    · simp only [Bool.eq_false_iff.mpr htag, Bool.false_eq_true, ↓reduceIte] at hsel
      exact selectCaseAlt_checkPromoted rest def? ha.2 hd hsel

theorem bindJmpParams_secret_sim {isSecretType : TypeTag → Bool} {Γ : TypeEnv}
    {promoted borrowedParams expLive : VarSet} {hZ : Heap}
    {topS topZ : StackFrame} {remS remZ : StackFrames} {envInit : Env}
    (hlive_sub : ∀ u, varSetMem u expLive = true → varSetMem u promoted = true)
    (henv_init : EnvSecretInv isSecretType Γ promoted borrowedParams hZ topS topZ remS remZ envInit) :
    ∀ {ps : List Param} {args : List Arg} {vals : List Val} {envCur envOut : Env},
      FrameSlotSim hZ topS topZ envCur expLive →
      EnvSecretInv isSecretType Γ promoted borrowedParams hZ topS topZ remS remZ envCur →
      argsNotInSet promoted args = true →
      matchJmpParamArgs isSecretType Γ borrowedParams ps args = true →
      ps.all (fun p => !varSetMem p.id promoted) = true →
      ps.all (fun p =>
        (p.own != .borrowed) &&
        !varSetMem p.id borrowedParams &&
        binderMatchesEnv isSecretType Γ p.id p.ty) = true →
      evalArgsRaw envInit args = some vals →
      bindParams ps vals (some envCur) = some envOut →
      FrameSlotSim hZ topS topZ envOut expLive ∧
      EnvSecretInv isSecretType Γ promoted borrowedParams hZ topS topZ remS remZ envOut
  | [], [], vals, envCur, envOut, hf, henv_cur, _, _, _, _, hev, hbp => by
    simp only [evalArgsRaw, Option.some.injEq] at hev; subst hev
    simp only [bindParams, Option.some.injEq] at hbp; subst hbp
    exact ⟨hf, henv_cur⟩
  | [], _ :: _, _, _, _, _, _, _, hmatch, _, _, _, _ => by
    simp [matchJmpParamArgs] at hmatch
  | _ :: _, [], _, _, _, _, _, _, hmatch, _, _, _, _ => by
    simp [matchJmpParamArgs] at hmatch
  | p :: ps, a :: as, vals, envCur, envOut, hf, henv_cur, hnp_a, hmatch, hps_np, hps_ok, hev, hbp => by
    unfold argsNotInSet at hnp_a; simp only [Bool.and_eq_true] at hnp_a
    unfold matchJmpParamArgs at hmatch; simp only [Bool.and_eq_true] at hmatch
    simp only [List.all_cons, Bool.and_eq_true] at hps_np hps_ok
    unfold evalArgsRaw at hev
    cases ha : evalArgRaw envInit a with
    | none => rw [ha] at hev; cases hev
    | some va =>
      rw [ha] at hev
      cases has : evalArgsRaw envInit as with
      | none => rw [has] at hev; cases hev
      | some vas =>
        rw [has] at hev; simp only [Option.some.injEq] at hev; subst hev
        simp only [bindParams] at hbp
        have hval_a : if isSecretType p.ty then
            ∃ addr cZ, va = .ptr (.heap addr) ∧ hZ[addr]? = some cZ ∧ cZ.secret = true
          else ValNonSecret hZ va := by
          by_cases hsecP : isSecretType p.ty = true
          · simp only [hsecP, ↓reduceIte] at hmatch ⊢
            cases a with
            | lit _ | erased => cases hmatch.1.2
            | var v =>
              have hv_np : varSetMem v promoted = false := by
                have h0 := hnp_a.1; unfold argNotInSet at h0; simp only [Bool.not_eq_true'] at h0; exact h0
              have hv_nb : varSetMem v borrowedParams = false := by
                have h1 := hmatch.1.1; unfold argNotInSet at h1; simp only [Bool.not_eq_true'] at h1; exact h1
              simp only [evalArgRaw] at ha
              have ⟨_, hcls⟩ := henv_init v va ha
              dsimp only [] at hmatch
              simp only [hv_np, hv_nb, hmatch.1.2, Bool.false_eq_true, ↓reduceIte] at hcls
              exact hcls
          · have hsecPf : isSecretType p.ty = false := Bool.eq_false_iff.mpr hsecP
            simp only [hsecPf, Bool.false_eq_true, ↓reduceIte] at hmatch ⊢
            exact evalArgRaw_valNonSecret henv_init hnp_a.1 hmatch.1.1 hmatch.1.2 ha
        have hp_np : varSetMem p.id promoted = false := by
          have h0 := hps_np.1; simp only [Bool.not_eq_true'] at h0; exact h0
        have hp_nb : varSetMem p.id borrowedParams = false := by
          have h0 := hps_ok.1.1.2; simp only [Bool.not_eq_true'] at h0; exact h0
        have hp_bm : binderMatchesEnv isSecretType Γ p.id p.ty = true := hps_ok.1.2
        obtain ⟨hf1, henv1⟩ := bind_nonPromoted_preserves hlive_sub hf henv_cur hp_np hp_nb hp_bm hval_a
        exact bindJmpParams_secret_sim hlive_sub henv_init hf1 henv1 hnp_a.2 hmatch.2 hps_np.2 hps_ok.2 has hbp

theorem mem_borrowedFilter_eq :
    ∀ {ps : List Param}, noDupParamIds ps = true →
      ∀ p ∈ ps, varSetMem p.id ((ps.filter (fun q => q.own == .borrowed)).map (·.id)) = (p.own == .borrowed)
  | [], _, _, hp => by cases hp
  | q :: rest, hnd, p, hp => by
    unfold noDupParamIds at hnd
    simp only [Bool.and_eq_true, Bool.not_eq_true', List.any_eq_false] at hnd
    cases hp with
    | head =>
      have hnot : varSetMem q.id ((rest.filter (fun r => r.own == .borrowed)).map (·.id)) = false := by
        cases hm : varSetMem q.id ((rest.filter (fun r => r.own == .borrowed)).map (·.id))
        · rfl
        · exfalso
          obtain ⟨r, hr, heq⟩ := List.mem_map.mp (List.contains_iff_mem.mp hm)
          have h1 := hnd.1 r (List.mem_filter.mp hr).1
          simp [heq] at h1
      by_cases hqb : (q.own == .borrowed) = true
      · simp [List.filter, hqb, varSetMem]
      · have hqbf : (q.own == .borrowed) = false := Bool.eq_false_iff.mpr hqb
        simp only [List.filter, hqbf]
        exact hnot
    | tail _ hmem =>
      have ih := mem_borrowedFilter_eq hnd.2 p hmem
      have hne : p.id ≠ q.id := fun heq => by
        have h1 := hnd.1 p hmem; simp [heq] at h1
      have hbne : (p.id == q.id) = false := beq_eq_false_iff_ne.mpr hne
      by_cases hqb : (q.own == .borrowed) = true
      · simp only [List.filter, hqb, List.map, varSetMem, List.contains_cons, hbne, Bool.false_or]
        exact ih
      · simp only [List.filter, Bool.eq_false_iff.mpr hqb]
        exact ih

theorem collectForwardedBorrowParams_arg_borrow :
    ∀ (ps : List Param) (args : List Arg) (live out : VarSet),
      collectForwardedBorrowParams ps args live = some out →
      ∀ (i : Nat) (p : Param) (a : Arg),
        ps[i]? = some p → args[i]? = some a →
        (p.own == .borrowed) = false → argNotInSet live a = true
  | [], [], _, _, _, i, _, _, gp, _, _ => by cases gp
  | [], _ :: _, _, _, hcol, _, _, _, _, _, _ => by simp [collectForwardedBorrowParams] at hcol
  | _ :: _, [], _, _, hcol, _, _, _, _, _, _ => by simp [collectForwardedBorrowParams] at hcol
  | p0 :: ps, a0 :: as, live, out, hcol, i, p, a, gp, ga, hnotB => by
    unfold collectForwardedBorrowParams at hcol
    cases i with
    | zero =>
      simp only [List.getElem?_cons_zero, Option.some.injEq] at gp ga
      subst gp; subst ga
      cases a0 with
      | lit _ | erased => rfl
      | var v =>
        dsimp only [] at hcol
        by_cases hvl : varSetMem v live = true
        · simp [hvl, hnotB] at hcol
        · unfold argNotInSet; simp [Bool.eq_false_iff.mpr hvl]
    | succ i' =>
      simp only [List.getElem?_cons_succ] at gp ga
      have hsub : ∃ subOut, collectForwardedBorrowParams ps as live = some subOut := by
        cases a0 with
        | lit _ | erased => exact ⟨out, hcol⟩
        | var v =>
          dsimp only [] at hcol
          by_cases hvl : varSetMem v live = true
          · simp only [hvl, ↓reduceIte] at hcol
            by_cases hpb : (p0.own == .borrowed && p0.lends) = true
            · simp only [hpb, ↓reduceIte] at hcol
              cases hc2 : collectForwardedBorrowParams ps as live with
              | none => rw [hc2] at hcol; cases hcol
              | some r => exact ⟨r, rfl⟩
            · simp [Bool.eq_false_iff.mpr hpb] at hcol
          · simp only [Bool.eq_false_iff.mpr hvl, Bool.false_eq_true, ↓reduceIte] at hcol
            exact ⟨out, hcol⟩
      obtain ⟨subOut, hsubOk⟩ := hsub
      exact collectForwardedBorrowParams_arg_borrow ps as live subOut hsubOk i' p a gp ga hnotB

theorem bindCallParams_secret_sim {isSecretType : TypeTag → Bool}
    {ΓCaller ΓCal : TypeEnv} {promCaller bpCaller liveCaller promCal bpCal : VarSet}
    {hZ : Heap} {topS topZ cTopS cTopZ : StackFrame} {remS remZ : StackFrames}
    {callerEnv : Env}
    (hf : FrameSlotSim hZ topS topZ callerEnv liveCaller)
    (henvCaller : EnvSecretInv isSecretType ΓCaller promCaller bpCaller hZ topS topZ remS remZ callerEnv)
    (hnext_lt : topS.frameId < cTopS.frameId) :
    ∀ {ps : List Param} {args : List Arg} {vals : List Val} {envCur envOut : Env},
      EnvSecretInv isSecretType ΓCal promCal bpCal hZ cTopS cTopZ (topS :: remS) (topZ :: remZ) envCur →
      matchCallParamArgs isSecretType ΓCaller bpCaller ps args = true →
      (∀ (i : Nat) (p : Param) (a : Arg),
        ps[i]? = some p → args[i]? = some a →
        ((p.own == .borrowed) = false → argNotInSet promCaller a = true) ∧
        (∀ v, a = .var v → varSetMem v promCaller = true → varSetMem v liveCaller = true)) →
      (∀ p ∈ ps,
        varSetMem p.id promCal = false ∧
        varSetMem p.id bpCal = (p.own == .borrowed) ∧
        binderMatchesEnv isSecretType ΓCal p.id p.ty = true) →
      evalArgsRaw callerEnv args = some vals →
      bindParams ps vals (some envCur) = some envOut →
      EnvSecretInv isSecretType ΓCal promCal bpCal hZ cTopS cTopZ (topS :: remS) (topZ :: remZ) envOut
  | [], [], vals, envCur, envOut, henvCur, _, _, _, hev, hbp => by
    simp only [evalArgsRaw, Option.some.injEq] at hev; subst hev
    simp only [bindParams, Option.some.injEq] at hbp; subst hbp
    exact henvCur
  | [], _ :: _, _, _, _, _, hmatch, _, _, _, _ => by
    simp [matchCallParamArgs] at hmatch
  | _ :: _, [], _, _, _, _, hmatch, _, _, _, _ => by
    simp [matchCallParamArgs] at hmatch
  | p :: ps, a :: as, vals, envCur, envOut, henvCur, hmatch, hargProm, hpsProps, hev, hbp => by
    unfold matchCallParamArgs at hmatch; dsimp only [] at hmatch
    simp only [Bool.and_eq_true] at hmatch
    rcases hmatch with ⟨⟨hborOk, hsecOk⟩, hmatchRest⟩
    unfold evalArgsRaw at hev
    cases ha : evalArgRaw callerEnv a with
    | none => rw [ha] at hev; cases hev
    | some va =>
      rw [ha] at hev
      cases has : evalArgsRaw callerEnv as with
      | none => rw [has] at hev; cases hev
      | some vas =>
        rw [has] at hev; simp only [Option.some.injEq] at hev; subst hev
        simp only [bindParams] at hbp
        obtain ⟨hp_np, hp_bp, hp_bm⟩ := hpsProps p (List.Mem.head _)
        obtain ⟨hsome_p, his_p⟩ := binderMatchesEnv_spec hp_bm
        have ⟨h0_notB, h0_live⟩ := hargProm 0 p a rfl rfl
        have hlift_frozen : ∀ fid sidx sec, fid < topS.frameId →
            FrozenCallerSlot hZ remS remZ fid sidx sec →
            FrozenCallerSlot hZ (topS :: remS) (topZ :: remZ) fid sidx sec := by
          intro fid sidx sec hlt hfr
          obtain ⟨cS0, cZ0, gS0, gZ0, restProps⟩ := hfr
          have hneS : (topS.frameId == fid) = false := beq_eq_false_iff_ne.mpr (by omega)
          have hneZ : (topZ.frameId == fid) = false := by rw [hf.hfid]; exact hneS
          exact ⟨cS0, cZ0,
            by unfold getStackCell; simp [hneS, gS0],
            by unfold getStackCell; simp [hneZ, gZ0],
            restProps⟩
        have htop_frozen : ∀ v, a = .var v → varSetMem v promCaller = true →
            ∃ sidx,
              va = .ptr (.stack topS.frameId sidx) ∧
              FrozenCallerSlot hZ (topS :: remS) (topZ :: remZ) topS.frameId sidx
                (isSecretVar isSecretType ΓCaller v) := by
          intro v hav hvp
          have hvl : varSetMem v liveCaller = true := h0_live v hav hvp
          subst hav; simp only [evalArgRaw] at ha
          obtain ⟨sidx, cS0, cZ0, hlv, gS0, gZ0, hflds, hbts, _⟩ := hf.hlive v hvl
          rw [ha] at hlv; injection hlv with hva
          have ⟨_, hclsV⟩ := henvCaller v va ha
          simp only [hvp, ↓reduceIte] at hclsV
          obtain ⟨sidx2, cZ2, hv2, gZ2, hsec2⟩ := hclsV
          rw [hva] at hv2; cases hv2
          rw [gZ0] at gZ2; injection gZ2 with ec; subst ec
          rcases hf.hslots sidx with ⟨gnS, _⟩ |
            ⟨cS1, cZ1, gS1, gZ1, halS, halZ, hcS_ns, hhdrS, hhdrZ, hshS, hshZ, hkind, htag, hpub⟩
          · rw [gS0] at gnS; cases gnS
          · rw [gS0] at gS1; injection gS1 with e1; subst e1
            rw [gZ0] at gZ1; injection gZ1 with e2; subst e2
            refine ⟨sidx, hva, cS0, cZ0, ?_, ?_, halS, halZ, hcS_ns, hsec2,
              hhdrZ, hhdrS, hshS, hshZ, hkind, htag, hflds, hbts, hpub⟩
            · unfold getStackCell; simp [gS0]
            · unfold getStackCell; simp [hf.hfid, gZ0]
        have henv1 : EnvSecretInv isSecretType ΓCal promCal bpCal hZ cTopS cTopZ
            (topS :: remS) (topZ :: remZ) (envBind envCur p.id va) := by
          intro z vz hvz
          by_cases hzp : z = p.id
          · subst hzp
            rw [envLookup_bind_eq] at hvz; injection hvz with ev; subst ev
            refine ⟨hsome_p, ?_⟩
            simp only [hp_np, Bool.false_eq_true, ↓reduceIte, hp_bp, his_p]
            by_cases hpb : (p.own == .borrowed) = true
            · simp only [hpb, ↓reduceIte]
              by_cases hsecP : isSecretType p.ty = true
              · simp only [hsecP, ↓reduceIte] at hsecOk ⊢
                cases hav : a with
                | lit _ | erased => rw [hav] at hsecOk; cases hsecOk
                | var v =>
                  rw [hav] at hsecOk; dsimp only [] at hsecOk
                  by_cases hvp : varSetMem v promCaller = true
                  · obtain ⟨sidx, hva, hfr⟩ := htop_frozen v hav hvp
                    rw [hsecOk] at hfr
                    exact Or.inr ⟨topS.frameId, sidx, hva, hnext_lt, hfr⟩
                  · rw [hav] at ha; simp only [evalArgRaw] at ha
                    have ⟨_, hclsV⟩ := henvCaller v va ha
                    simp only [Bool.eq_false_iff.mpr hvp, Bool.false_eq_true, ↓reduceIte] at hclsV
                    by_cases hvb : varSetMem v bpCaller = true
                    · simp only [hvb, hsecOk, ↓reduceIte] at hclsV
                      rcases hclsV with hheap | ⟨fid, sidx, hvs, hlt, hfr⟩
                      · exact Or.inl hheap
                      · exact Or.inr ⟨fid, sidx, hvs, Nat.lt_trans hlt hnext_lt,
                          hlift_frozen fid sidx true hlt hfr⟩
                    · simp only [Bool.eq_false_iff.mpr hvb, Bool.false_eq_true, hsecOk, ↓reduceIte] at hclsV
                      exact Or.inl hclsV
              · have hsecPf : isSecretType p.ty = false := Bool.eq_false_iff.mpr hsecP
                simp only [hsecPf, Bool.false_eq_true, ↓reduceIte] at hsecOk ⊢
                cases hav : a with
                | lit n =>
                  rw [hav] at ha; simp only [evalArgRaw, Option.some.injEq] at ha; subst ha
                  exact ⟨(valNonSecret_scalar hZ n).2, fun _ _ h => by cases h⟩
                | erased =>
                  rw [hav] at ha; simp only [evalArgRaw, Option.some.injEq] at ha; subst ha
                  exact ⟨(valNonSecret_erased hZ).2, fun _ _ h => by cases h⟩
                | var v =>
                  rw [hav] at hsecOk
                  unfold isNonSecretArg at hsecOk; simp only [Bool.not_eq_true'] at hsecOk
                  by_cases hvp : varSetMem v promCaller = true
                  · obtain ⟨sidx, hva, hfr⟩ := htop_frozen v hav hvp
                    rw [hsecOk] at hfr
                    refine ⟨fun _ h => ?_, fun fid sidx' hvs => ?_⟩
                    · rw [hva] at h; rcases h with h | h <;> cases h
                    · rw [hva] at hvs; cases hvs; exact ⟨hnext_lt, hfr⟩
                  · rw [hav] at ha; simp only [evalArgRaw] at ha
                    have ⟨_, hclsV⟩ := henvCaller v va ha
                    simp only [Bool.eq_false_iff.mpr hvp, Bool.false_eq_true, ↓reduceIte] at hclsV
                    by_cases hvb : varSetMem v bpCaller = true
                    · simp only [hvb, hsecOk, Bool.false_eq_true, ↓reduceIte] at hclsV
                      refine ⟨hclsV.1, fun fid sidx hvs => ?_⟩
                      obtain ⟨hlt, hfr⟩ := hclsV.2 fid sidx hvs
                      exact ⟨Nat.lt_trans hlt hnext_lt, hlift_frozen fid sidx false hlt hfr⟩
                    · simp only [Bool.eq_false_iff.mpr hvb, hsecOk, Bool.false_eq_true, ↓reduceIte] at hclsV
                      exact ⟨hclsV.2, fun _ _ hvs => by rw [hvs] at hclsV; exact False.elim hclsV.1⟩
            · have hpbf : (p.own == .borrowed) = false := Bool.eq_false_iff.mpr hpb
              simp only [hpbf, Bool.false_eq_true, ↓reduceIte, Bool.false_or] at hborOk ⊢
              have ha_np : argNotInSet promCaller a = true := h0_notB hpbf
              by_cases hsecP : isSecretType p.ty = true
              · simp only [hsecP, ↓reduceIte] at hsecOk ⊢
                cases a with
                | lit _ | erased => cases hsecOk
                | var v =>
                  unfold argNotInSet at ha_np hborOk
                  have hv_np : varSetMem v promCaller = false := by
                    simp only [Bool.not_eq_true'] at ha_np; exact ha_np
                  have hv_nb : varSetMem v bpCaller = false := by
                    simp only [Bool.not_eq_true'] at hborOk; exact hborOk
                  simp only [evalArgRaw] at ha
                  have ⟨_, hclsV⟩ := henvCaller v va ha
                  dsimp only [] at hsecOk
                  simp only [hv_np, hv_nb, hsecOk, Bool.false_eq_true, ↓reduceIte] at hclsV
                  exact hclsV
              · have hsecPf : isSecretType p.ty = false := Bool.eq_false_iff.mpr hsecP
                simp only [hsecPf, Bool.false_eq_true, ↓reduceIte] at hsecOk ⊢
                exact evalArgRaw_valNonSecret henvCaller ha_np hborOk hsecOk ha
          · rw [envLookup_bind_ne envCur p.id z va hzp] at hvz
            exact henvCur z vz hvz
        exact bindCallParams_secret_sim hf henvCaller hnext_lt henv1 hmatchRest
          (fun i p' a' gp ga => hargProm (i + 1) p' a' gp ga)
          (fun p' hp' => hpsProps p' (List.Mem.tail _ hp'))
          has hbp

/-! ### Helper Lemmas for `dec`, `letBind`, and Stuttering `wipeStack` Measure -/

private theorem sec_mem_of_getElem? {α : Type} :
    ∀ {xs : List α} {i : Nat} {x : α}, xs[i]? = some x → x ∈ xs
  | [], _, _, g => by cases g
  | _ :: _, 0, _, g => by simp at g; subst g; exact List.Mem.head _
  | _ :: rest, _ + 1, _, g => List.Mem.tail _ (sec_mem_of_getElem? g)

private theorem argNotInSet_nil (a : Arg) : argNotInSet [] a = true := by
  cases a <;> rfl

private theorem argsNotInSet_nil : ∀ (as : List Arg), argsNotInSet [] as = true
  | [] => rfl
  | a :: rest => by simp [argsNotInSet, argNotInSet_nil a, argsNotInSet_nil rest]

private theorem argsNotInSet_mem :
    ∀ {s : VarSet} {as : List Arg} {a : Arg},
      argsNotInSet s as = true → a ∈ as → argNotInSet s a = true
  | _, [], _, _, hm => by cases hm
  | _, _ :: rest, _, h, hm => by
    unfold argsNotInSet at h; simp only [Bool.and_eq_true] at h
    cases hm with
    | head => exact h.1
    | tail _ hmr => exact argsNotInSet_mem h.2 hmr

private theorem findFn_mem_prog :
    ∀ {ps : Prog} {nm : String} {f : FnDecl}, findFn ps nm = some f → f ∈ ps
  | [], _, _, h => by simp [findFn] at h
  | g :: rest, nm, f, h => by
    unfold findFn at h
    by_cases heq : (g.name == nm) = true
    · simp only [heq, ↓reduceIte, Option.some.injEq] at h; subst h; exact List.Mem.head _
    · simp only [Bool.eq_false_iff.mpr heq, Bool.false_eq_true, ↓reduceIte] at h
      exact List.Mem.tail _ (findFn_mem_prog h)

private theorem sec_lowerFnToStack_params_body (layouts : LayoutEnv) (prog : Prog) (fn : FnDecl)
    (allowRecursive : String → Bool) :
    (lowerFnToStack layouts prog fn allowRecursive).params = fn.params ∧
    (lowerFnToStack layouts prog fn allowRecursive).body =
      lowerCodeToStack (discoverStackLocals layouts prog fn allowRecursive) fn.body := by
  unfold lowerFnToStack; dsimp only []
  by_cases hemp : (discoverStackLocals layouts prog fn allowRecursive).isEmpty = true
  · have hnil : discoverStackLocals layouts prog fn allowRecursive = [] := by
      cases h : discoverStackLocals layouts prog fn allowRecursive with
      | nil => rfl
      | cons _ _ => rw [h] at hemp; cases hemp
    simp [hnil, lowerCodeToStack_empty]
  · simp [Bool.eq_false_iff.mpr hemp]

theorem execDec_nonSecret_sim {isSecretType : TypeTag → Bool} {Γ : TypeEnv}
    {promoted borrowedParams live : VarSet} {hS hS' hZ : Heap}
    {topS topZ : StackFrame} {remS remZ : StackFrames} {envS : Env}
    {x : VarId} {v : Val} {n : Nat} {p : Bool}
    (hrel : HeapSecretRel hS hZ) (hsecH : SecretHeapInv hZ)
    (hf : FrameSlotSim hZ topS topZ envS live)
    (hrem : OuterFramesAligned remS remZ)
    (henv : EnvSecretInv isSecretType Γ promoted borrowedParams hZ topS topZ remS remZ envS)
    (hxpub : isSecretVar isSecretType Γ x = false)
    (hlook : envLookup envS x = some v)
    (hok : execDec hS (topS :: remS) v n p = .ok hS') :
    ∃ hZ',
      execDec hZ (topZ :: remZ) v n p = .ok hZ' ∧
      HeapSecretRel hS' hZ' ∧
      SecretHeapInv hZ' ∧
      HeapSecretMono hZ hZ' := by
  have hfr := frameSlotSim_to_outer hf hrem
  unfold execDec at hok ⊢
  by_cases hn0 : (n == 0) = true
  · simp only [hn0, ↓reduceIte, Except.ok.injEq] at hok ⊢
    subst hok; exact ⟨hZ, rfl, hrel, hsecH, heapSecretMono_refl hZ⟩
  simp only [Bool.eq_false_iff.mpr hn0, Bool.false_eq_true, ↓reduceIte] at hok ⊢
  cases v with
  | scalar _ | erased =>
    simp only [Except.ok.injEq] at hok; subst hok
    exact ⟨hZ, rfl, hrel, hsecH, heapSecretMono_refl hZ⟩
  | resetTok _ | uninit => simp at hok
  | ptr l =>
    cases l with
    | stack fid slot =>
      dsimp only [] at hok ⊢
      rcases outerFramesAligned_getStackCell_alive_tag hfr fid slot with
        ⟨gnS, _⟩ | ⟨cS, cZ, gS, gZ, hal, _⟩
      · rw [gnS] at hok; simp at hok
      · rw [gS] at hok; rw [gZ]; dsimp only [] at hok ⊢
        by_cases halS : cS.alive = true
        · simp only [halS, ↓reduceIte, Except.ok.injEq] at hok; subst hok
          have halZ : cZ.alive = true := hal.trans halS
          simp [halZ]
          exact ⟨hrel, hsecH, heapSecretMono_refl hZ⟩
        · simp [Bool.eq_false_iff.mpr halS] at hok
    | heap a =>
      dsimp only [] at hok ⊢
      rw [hrel.hlen]
      exact decHeapAddr_nonSecret_sim hS.length a n hrel hsecH
        (fun cZ gZ _ => envSecretInv_nonSecret_heapAddr henv hxpub hlook (Or.inl rfl) cZ gZ) hok

/-- Count of leading `Code.wipeStack` instructions in `sZ.code` (strictly decreases on every
    stuttering `wipeStack` step emitted for an elided promoted `del`). -/
def wipeStackPrefix : Code → Nat
  | .wipeStack _ k => 1 + wipeStackPrefix k
  | _ => 0

private def delPrefixDepth : Code → Nat
  | .del _ k => 1 + delPrefixDepth k
  | _ => 0

/-! ### Main Single-Step Lockstep / Stuttering Simulation `step_secret_sim` -/

/-- From any `SecretMachineSim` state `(sS, sZ)` where `(progS, sS)` does not step to `.stuck`:
    1. If `sZ.code = .ret x`, the top lexical stack frame `topZ` satisfies `checkFrameWiped topZ = true`
       (so 100% of `secret = true` stack slots in `topZ` have `∀ b ∈ c.bytes, b = 0`).
    2. Either `sZ` takes 1 stuttering `Code.wipeStack` step (strictly decreasing `wipeStackPrefix sZ.code`
       while `sS` stays at `sS`, preserving `SecretMachineSim`), OR `(progS, sS)` and `(progZ, sZ)`
       step in 1-to-1 lockstep (`.halted v hS` ↔ `.halted v hZ` with `SecretHeapInv hZ`, or
       `.next sS'` ↔ `.next sZ'` preserving `SecretMachineSim`). -/
theorem step_secret_sim {isSecretType : TypeTag → Bool} {layouts : LayoutEnv} {prog : Prog}
    {allowRecursive : String → Bool} {sS sZ : MachineState}
    (hms : SecretMachineSim isSecretType layouts prog sS sZ)
    (hnotStuckS : ∀ err, step (lowerProgToStack layouts prog allowRecursive) sS ≠ .stuck err) :
    let progS := lowerProgToStack layouts prog allowRecursive
    let progZ := lowerProgToSecretZeroize isSecretType layouts prog allowRecursive
    (∀ x topZ remZ, sZ.code = .ret x → sZ.stackFrames = topZ :: remZ →
      checkFrameWiped topZ = true ∧
      (∀ c ∈ topZ.slots, c.secret = true → (∀ b ∈ c.bytes, b = 0) ∧ cellNeedsZeroize c = false)) ∧
    ((∃ sZ',
        step progZ sZ = .next sZ' ∧
        wipeStackPrefix sZ'.code < wipeStackPrefix sZ.code ∧
        SecretMachineSim isSecretType layouts prog sS sZ') ∨
     (∃ retVal hS hZ,
        step progS sS = .halted retVal hS ∧
        step progZ sZ = .halted retVal hZ ∧
        SecretHeapInv hZ) ∨
     (∃ sS' sZ',
        step progS sS = .next sS' ∧
        step progZ sZ = .next sZ' ∧
        SecretMachineSim isSecretType layouts prog sS' sZ')) := by
  intro progS progZ
  obtain ⟨hprogSec, henvEq, hnextEq, hrel, hsecH,
    topS, topZ, remS, remZ, promoted, borrowedParams, live, Γ, resultTy, code0,
    hfrS, hfrZ, hfidLt, hf, henv, hcodeInv, hcs⟩ := hms
  have hremAligned : OuterFramesAligned remS remZ := callStackSecretSim_outerAligned hcs
  -- Induction on `d > delPrefixDepth code0` handles 0-step peeling of non-secret elided `.del x k0`!
  suffices haux : ∀ (d : Nat) (code0 : Code) (live : VarSet),
      delPrefixDepth code0 < d →
      FrameSlotSim sZ.heap topS topZ sS.env live →
      SecretFrameCodeInv isSecretType layouts prog promoted borrowedParams live Γ
        resultTy sS.jpEnv sZ.jpEnv code0 sS.code sZ.code →
      (∀ x topZ remZ, sZ.code = .ret x → sZ.stackFrames = topZ :: remZ →
        checkFrameWiped topZ = true ∧
        (∀ c ∈ topZ.slots, c.secret = true → (∀ b ∈ c.bytes, b = 0) ∧ cellNeedsZeroize c = false)) ∧
      ((∃ sZ',
          step progZ sZ = .next sZ' ∧
          wipeStackPrefix sZ'.code < wipeStackPrefix sZ.code ∧
          SecretMachineSim isSecretType layouts prog sS sZ') ∨
       (∃ retVal hS hZ,
          step progS sS = .halted retVal hS ∧
          step progZ sZ = .halted retVal hZ ∧
          SecretHeapInv hZ) ∨
       (∃ sS' sZ',
          step progS sS = .next sS' ∧
          step progZ sZ = .next sZ' ∧
          SecretMachineSim isSecretType layouts prog sS' sZ')) by
    exact haux (delPrefixDepth code0 + 1) code0 live (Nat.lt_succ_self _) hf hcodeInv
  intro d
  induction d with
  | zero => intro _ _ hlt; omega
  | succ d' ih =>
  intro code0 live hdelLt hf hcodeInv
  have hfrAligned : OuterFramesAligned (topS :: remS) (topZ :: remZ) :=
    frameSlotSim_to_outer hf hremAligned
  cases code0 with
  | wipeFree _ _ | wipeStack _ _ | pushFrame _ | popFrame _ =>
    rcases hcodeInv with ⟨_, _, _, ⟨_, _, _, hchk, _⟩ | ⟨_, _, _, hchk, _, _⟩⟩ <;>
      simp [checkSecretCode] at hchk
  | del x k0 =>
    rcases hcodeInv with ⟨hcodeS, hcodeZ, hlive_sub, hmode⟩
    have ⟨hxb, hchkSecK⟩ :
        varSetMem x borrowedParams = false ∧
        ((promoted = [] ∧ live = [] ∧
          ∃ jpTypes,
            checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k0 = true ∧
            JpZeroPoolInv isSecretType layouts prog resultTy borrowedParams Γ sS.jpEnv sZ.jpEnv jpTypes) ∨
         (∃ selfName jpTypes jpLive,
            checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k0 = true ∧
            (if varSetMem x promoted then
               varSetMem x live = true ∧
               checkPromotedCode prog selfName layouts promoted jpLive (varSetErase x live) k0 = true
             else
               checkPromotedCode prog selfName layouts promoted jpLive live k0 = true) ∧
            JpPromPoolInv isSecretType layouts prog selfName resultTy promoted borrowedParams Γ
              sS.jpEnv sZ.jpEnv jpTypes jpLive)) := by
      rcases hmode with ⟨hpe, hle, jpTypes, hchk, hjpinv⟩ |
        ⟨selfName, jpTypes, jpLive, hchk, hchkP, hjpinv⟩
      · unfold checkSecretCode at hchk; simp only [Bool.and_eq_true, Bool.not_eq_true'] at hchk
        exact ⟨hchk.1, Or.inl ⟨hpe, hle, jpTypes, hchk.2, hjpinv⟩⟩
      · unfold checkSecretCode at hchk; simp only [Bool.and_eq_true, Bool.not_eq_true'] at hchk
        unfold checkPromotedCode at hchkP
        by_cases hxp : varSetMem x promoted = true
        · simp only [hxp, ↓reduceIte, Bool.and_eq_true] at hchkP
          refine ⟨hchk.1, Or.inr ⟨selfName, jpTypes, jpLive, hchk.2, ?_, hjpinv⟩⟩
          simp [hxp, hchkP.1, hchkP.2]
        · simp only [Bool.eq_false_iff.mpr hxp, Bool.false_eq_true, ↓reduceIte] at hchkP
          refine ⟨hchk.1, Or.inr ⟨selfName, jpTypes, jpLive, hchk.2, ?_, hjpinv⟩⟩
          simp [Bool.eq_false_iff.mpr hxp, hchkP]
    by_cases hxp : varSetMem x promoted = true
    · rcases hchkSecK with ⟨hpe, _, _⟩ | ⟨selfName, jpTypes, jpLive, hchkK, hpromK, hjpinv⟩
      · subst hpe; simp [varSetMem] at hxp
      simp only [hxp, ↓reduceIte] at hpromK
      rcases hpromK with ⟨hxl, hchkPK⟩
      have hcodeS' : sS.code = lowerCodeToStack promoted k0 := by
        rw [hcodeS]; simp only [lowerCodeToStack, hxp, ↓reduceIte]
      have hlive_sub' : ∀ u, varSetMem u (varSetErase x live) = true → varSetMem u promoted = true :=
        fun u hu => hlive_sub u ((varSetMem_erase_iff u x live).mp hu).2
      by_cases hxs : isSecretVar isSecretType Γ x = true
      · have hcodeZ' : sZ.code = .wipeStack x (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := by
          rw [hcodeZ]; simp only [lowerCodeToSecretZeroize, hxs, hxp, ↓reduceIte]
        refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ'] at hr; cases hr), ?_⟩
        obtain ⟨v, topZ', hlook, hwipe, hf', henv'⟩ :=
          execWipeStack_of_secret_drop hf henv hxp hxl
        have hstepZ : step progZ sZ =
            .next { sZ with stackFrames := topZ' :: remZ,
                            code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
          unfold step; rw [hcodeZ']; dsimp only []; rw [henvEq, hlook, hfrZ]; dsimp only []; rw [hwipe]
        exact Or.inl ⟨_, hstepZ, by rw [hcodeZ']; dsimp only [wipeStackPrefix]; omega,
          hprogSec, henvEq, hnextEq, hrel, hsecH,
          topS, topZ', remS, remZ, promoted, borrowedParams, varSetErase x live, Γ, resultTy, k0,
          hfrS, rfl, hfidLt, hf', henv',
          ⟨hcodeS', rfl, hlive_sub', Or.inr ⟨selfName, jpTypes, jpLive, hchkK, hchkPK, hjpinv⟩⟩,
          hcs⟩
      · have hxsf : isSecretVar isSecretType Γ x = false := Bool.eq_false_iff.mpr hxs
        have hcodeZ' : sZ.code = lowerCodeToSecretZeroize isSecretType Γ promoted k0 := by
          rw [hcodeZ]; simp only [lowerCodeToSecretZeroize, hxsf, hxp, Bool.false_eq_true, ↓reduceIte]
        have hf' := frameSlotSim_erase_nonSecret hf henv hxp hxl hxsf
        exact ih k0 (varSetErase x live) (by simp [delPrefixDepth] at hdelLt; omega) hf'
          ⟨hcodeS', hcodeZ', hlive_sub', Or.inr ⟨selfName, jpTypes, jpLive, hchkK, hchkPK, hjpinv⟩⟩
    · have hxpf : varSetMem x promoted = false := Bool.eq_false_iff.mpr hxp
      have hcodeS' : sS.code = .del x (lowerCodeToStack promoted k0) := by
        rw [hcodeS]; simp only [lowerCodeToStack, hxpf, Bool.false_eq_true, ↓reduceIte]
      have hcodeK_inv : SecretFrameCodeInv isSecretType layouts prog promoted borrowedParams live Γ
          resultTy sS.jpEnv sZ.jpEnv k0 (lowerCodeToStack promoted k0)
          (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := by
        refine ⟨rfl, rfl, hlive_sub, ?_⟩
        rcases hchkSecK with hleft | ⟨selfName, jpTypes, jpLive, hchkK, hpromK, hjpinv⟩
        · exact Or.inl hleft
        · simp only [hxpf, Bool.false_eq_true, ↓reduceIte] at hpromK
          exact Or.inr ⟨selfName, jpTypes, jpLive, hchkK, hpromK, hjpinv⟩
      by_cases hxs : isSecretVar isSecretType Γ x = true
      · have hcodeZ' : sZ.code = .wipeFree x (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := by
          rw [hcodeZ]; simp only [lowerCodeToSecretZeroize, hxs, hxpf, Bool.false_eq_true, ↓reduceIte]
        refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ'] at hr; cases hr), Or.inr (Or.inr ?_)⟩
        have hsS_step : step progS sS =
            match envLookup sS.env x with
            | some v =>
              match execDel sS.heap v with
              | .ok heap' => .next { sS with heap := heap', code := lowerCodeToStack promoted k0 }
              | .error e => .stuck e
            | none => .stuck .useAfterFree := by
          unfold step; rw [hcodeS']; rfl
        cases hlook : envLookup sS.env x with
        | none =>
          rw [hlook] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
        | some v =>
          rw [hlook] at hsS_step; dsimp only [] at hsS_step
          cases hdelS : execDel sS.heap v with
          | error e =>
            rw [hdelS] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
          | ok hS' =>
            rw [hdelS] at hsS_step
            have ⟨_, hcls⟩ := henv x v hlook
            simp only [hxpf, hxb, Bool.false_eq_true, hxs, ↓reduceIte] at hcls
            obtain ⟨a, cZ, hva, gZ, hcZ_sec⟩ := hcls
            subst hva
            obtain ⟨hZ', hwipeZ, hrel', hsecH', hmono⟩ :=
              execWipeFree_of_secret_drop (framesS := []) (p := false) hrel hsecH gZ hcZ_sec (Or.inr hdelS)
            have hsZ_step : step progZ sZ =
                .next { sZ with heap := hZ', code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
              unfold step; rw [hcodeZ']; dsimp only []; rw [henvEq, hlook]; dsimp only []; rw [hwipeZ]
            exact ⟨_, _, hsS_step, hsZ_step, hprogSec, henvEq, hnextEq, hrel', hsecH',
              topS, topZ, remS, remZ, promoted, borrowedParams, live, Γ, resultTy, k0,
              hfrS, hfrZ, hfidLt, frameSlotSim_heapMono hmono hf, envSecretInv_heapMono henv hmono,
              hcodeK_inv, callStackSecretSim_heapMono hmono hcs⟩
      · have hxsf : isSecretVar isSecretType Γ x = false := Bool.eq_false_iff.mpr hxs
        have hcodeZ' : sZ.code = .del x (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := by
          rw [hcodeZ]; simp only [lowerCodeToSecretZeroize, hxsf, hxpf, Bool.false_eq_true, ↓reduceIte]
        refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ'] at hr; cases hr), Or.inr (Or.inr ?_)⟩
        have hsS_step : step progS sS =
            match envLookup sS.env x with
            | some v =>
              match execDel sS.heap v with
              | .ok heap' => .next { sS with heap := heap', code := lowerCodeToStack promoted k0 }
              | .error e => .stuck e
            | none => .stuck .useAfterFree := by
          unfold step; rw [hcodeS']; rfl
        cases hlook : envLookup sS.env x with
        | none =>
          rw [hlook] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
        | some v =>
          rw [hlook] at hsS_step; dsimp only [] at hsS_step
          cases hdelS : execDel sS.heap v with
          | error e =>
            rw [hdelS] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
          | ok hS' =>
            rw [hdelS] at hsS_step
            obtain ⟨hZ', hdelZ, hrel', hsecH', hmono⟩ :=
              execDel_nonSecret_sim hrel hsecH henv hxsf hlook hdelS
            have hsZ_step : step progZ sZ =
                .next { sZ with heap := hZ', code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
              unfold step; rw [hcodeZ']; dsimp only []; rw [henvEq, hlook]; dsimp only []; rw [hdelZ]
            exact ⟨_, _, hsS_step, hsZ_step, hprogSec, henvEq, hnextEq, hrel', hsecH',
              topS, topZ, remS, remZ, promoted, borrowedParams, live, Γ, resultTy, k0,
              hfrS, hfrZ, hfidLt, frameSlotSim_heapMono hmono hf, envSecretInv_heapMono henv hmono,
              hcodeK_inv, callStackSecretSim_heapMono hmono hcs⟩
  | unreach =>
    rcases hcodeInv with ⟨hcodeS, hcodeZ, _, _⟩
    have h1 : lowerCodeToStack promoted .unreach = .unreach := rfl
    have h2 : lowerCodeToSecretZeroize isSecretType Γ promoted .unreach = .unreach := rfl
    rw [h1] at hcodeS; rw [h2] at hcodeZ
    refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ] at hr; cases hr), Or.inr (Or.inl ?_)⟩
    exact ⟨.erased, sS.heap, sZ.heap,
      by unfold step; rw [hcodeS],
      by unfold step; rw [hcodeZ],
      hsecH⟩
  | ret x =>
    rcases hcodeInv with ⟨hcodeS, hcodeZ, _, hmode⟩
    have h1 : lowerCodeToStack promoted (.ret x) = .ret x := rfl
    have h2 : lowerCodeToSecretZeroize isSecretType Γ promoted (.ret x) = .ret x := rfl
    rw [h1] at hcodeS; rw [h2] at hcodeZ
    have ⟨hemptyLive, hxb, hretSec⟩ :
        live.isEmpty = true ∧
        varSetMem x borrowedParams = false ∧
        isSecretVar isSecretType Γ x = isSecretType resultTy := by
      rcases hmode with ⟨_, hle, _, hchk, _⟩ | ⟨_, _, _, hchk, hchkP, _⟩
      · subst hle
        unfold checkSecretCode at hchk; simp only [Bool.and_eq_true, Bool.not_eq_true', beq_iff_eq] at hchk
        exact ⟨rfl, hchk.1, hchk.2⟩
      · unfold checkSecretCode at hchk; simp only [Bool.and_eq_true, Bool.not_eq_true', beq_iff_eq] at hchk
        unfold checkPromotedCode at hchkP; simp only [Bool.and_eq_true] at hchkP
        exact ⟨hchkP.1, hchk.1, hchk.2⟩
    have hxp : varSetMem x promoted = false := by
      rcases hmode with ⟨hpe, _, _⟩ | ⟨_, _, _, _, hchkP, _⟩
      · subst hpe; rfl
      · unfold checkPromotedCode at hchkP; simp only [Bool.and_eq_true, Bool.not_eq_true'] at hchkP
        exact hchkP.2
    have hwipedTop := frameSlotSim_checkFrameWiped_of_live_empty hf hemptyLive
    refine ⟨(fun _ tZ rZ _ hfrEq => by
      rw [hfrZ] at hfrEq; injection hfrEq with et _; subst et; exact hwipedTop), ?_⟩
    generalize hcsS_eq : sS.callStack = csS at hcs ⊢
    generalize hcsZ_eq : sZ.callStack = csZ at hcs ⊢
    cases hcs with
    | nil =>
      refine Or.inr (Or.inl ?_)
      have hsS_step : step progS sS =
          match envLookup sS.env x with
          | none => .stuck .useAfterFree
          | some retVal =>
            match popFramesTo [topS] 0 with
            | .error e => .stuck e
            | .ok rem =>
              match validateReturnVal sS.heap rem retVal with
              | .error e => .stuck e
              | .ok () => .halted retVal sS.heap := by
        unfold step; rw [hcodeS]; simp only [hcsS_eq, hfrS]; rfl
      cases hlook : envLookup sS.env x with
      | none =>
        rw [hlook] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
      | some retVal =>
        rw [hlook] at hsS_step; dsimp only [] at hsS_step
        have hpopS : popFramesTo [topS] 0 = .ok [] := popFramesTo_top_wiped topS []
          (checkFrameWiped_of_noSecret topS (fun c hmc => by
            obtain ⟨idx, hlt, rfl⟩ := List.getElem_of_mem hmc
            rcases hf.hslots idx with ⟨gn, _⟩ | ⟨cS0, _, gS0, _, _, _, hns, _⟩
            · rw [List.getElem?_eq_getElem hlt] at gn; cases gn
            · rw [List.getElem?_eq_getElem hlt] at gS0; injection gS0 with e; rw [e]; exact hns))
        have hpopZ : popFramesTo [topZ] 0 = .ok [] := popFramesTo_top_wiped topZ [] hwipedTop.1
        rw [hpopS] at hsS_step; dsimp only [] at hsS_step
        cases hvr : validateReturnVal sS.heap [] retVal with
        | error e =>
          rw [hvr] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
        | ok u =>
          cases u; rw [hvr] at hsS_step
          have hvrZ : validateReturnVal sZ.heap [] retVal = .ok () := by
            rw [validateReturnVal_secret_eq hrel .nil retVal]; exact hvr
          have hsZ_step : step progZ sZ = .halted retVal sZ.heap := by
            unfold step; rw [hcodeZ]; dsimp only []; rw [henvEq, hlook, hcsZ_eq, hfrZ]; dsimp only []
            rw [hpopZ]; dsimp only []; rw [hvrZ]
          exact ⟨retVal, sS.heap, sZ.heap, hsS_step, hsZ_step, hsecH⟩
    | cons hltC hdS hdZ hrvEq hcEnvEq hrpC hrbC hbmC hfC henvC hcodeC hcsRest =>
      rename_i topCallerS topCallerZ remCallerS remCallerZ contS contZ csRestS csRestZ
        promC bpC liveC ΓC callerResTy code0C
      refine Or.inr (Or.inr ?_)
      cases hlook : envLookup sS.env x with
      | none =>
        have hsS_err : step progS sS = .stuck .useAfterFree := by
          unfold step; rw [hcodeS]; dsimp only []; rw [hlook]
        exact False.elim (hnotStuckS .useAfterFree hsS_err)
      | some retVal =>
        have hpopS : popFramesTo (topS :: topCallerS :: remCallerS) contS.callerFrameDepth =
            .ok (topCallerS :: remCallerS) := by
          rw [hdS]
          exact popFramesTo_top_wiped topS (topCallerS :: remCallerS)
            (checkFrameWiped_of_noSecret topS (fun c hmc => by
              obtain ⟨idx, hlt, rfl⟩ := List.getElem_of_mem hmc
              rcases hf.hslots idx with ⟨gn, _⟩ | ⟨cS0, _, gS0, _, _, _, hns, _⟩
              · rw [List.getElem?_eq_getElem hlt] at gn; cases gn
              · rw [List.getElem?_eq_getElem hlt] at gS0; injection gS0 with e; rw [e]; exact hns))
        have hpopZ : popFramesTo (topZ :: topCallerZ :: remCallerZ) contZ.callerFrameDepth =
            .ok (topCallerZ :: remCallerZ) := by
          rw [hdZ]
          exact popFramesTo_top_wiped topZ (topCallerZ :: remCallerZ) hwipedTop.1
        cases hvr : validateReturnVal sS.heap (topCallerS :: remCallerS) retVal with
        | error e =>
          have hsS_err : step progS sS = .stuck e := by
            unfold step; rw [hcodeS]; dsimp only []
            rw [hlook, hcsS_eq, hfrS]; dsimp only []
            rw [hpopS]; dsimp only []; rw [hvr]
          exact False.elim (hnotStuckS e hsS_err)
        | ok u =>
          cases u
          have hsS_step : step progS sS =
              .next {
                sS with
                stackFrames := topCallerS :: remCallerS
                env := envBind contS.callerEnv contS.retVar retVal
                jpEnv := contS.callerJpEnv
                code := contS.contCode
                callStack := csRestS
              } := by
            unfold step; rw [hcodeS]; dsimp only []
            rw [hlook, hcsS_eq, hfrS]; dsimp only []
            rw [hpopS]; dsimp only []; rw [hvr]
          have hvrZ : validateReturnVal sZ.heap (topCallerZ :: remCallerZ) retVal = .ok () := by
            rw [validateReturnVal_secret_eq hrel hremAligned retVal]; exact hvr
          have hsZ_step : step progZ sZ =
              .next {
                sZ with
                stackFrames := topCallerZ :: remCallerZ
                env := envBind contS.callerEnv contS.retVar retVal
                jpEnv := contZ.callerJpEnv
                code := contZ.contCode
                callStack := csRestZ
              } := by
            unfold step; rw [hcodeZ]; dsimp only []
            rw [henvEq, hlook, hcsZ_eq, hfrZ]; dsimp only []
            rw [hpopZ]; dsimp only []; rw [hvrZ]; dsimp only []
            rw [hcEnvEq, hrvEq]
          have hval_ret : if isSecretType resultTy then
              ∃ a cZ, retVal = .ptr (.heap a) ∧ sZ.heap[a]? = some cZ ∧ cZ.secret = true
            else ValNonSecret sZ.heap retVal := by
            have ⟨_, hcls⟩ := henv x retVal hlook
            simp only [hxp, hxb, Bool.false_eq_true, ↓reduceIte, hretSec] at hcls
            exact hcls
          obtain ⟨hfC', henvC'⟩ :=
            bind_nonPromoted_preserves hcodeC.2.2.1 hfC henvC hrpC hrbC hbmC hval_ret
          exact ⟨_, _, hsS_step, hsZ_step, hprogSec, rfl, hnextEq, hrel, hsecH,
            topCallerS, topCallerZ, remCallerS, remCallerZ, promC, bpC, liveC, ΓC, callerResTy, code0C,
            rfl, rfl, Nat.lt_trans hltC hfidLt, hfC', henvC', hcodeC, hcsRest⟩
  | jp j ps body0 k0 =>
    rcases hcodeInv with ⟨hcodeS, hcodeZ, hlive_sub, hmode⟩
    have h1 : lowerCodeToStack promoted (.jp j ps body0 k0) =
        .jp j ps (lowerCodeToStack promoted body0) (lowerCodeToStack promoted k0) := rfl
    have h2 : lowerCodeToSecretZeroize isSecretType Γ promoted (.jp j ps body0 k0) =
        .jp j ps (lowerCodeToSecretZeroize isSecretType Γ promoted body0)
          (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := rfl
    rw [h1] at hcodeS; rw [h2] at hcodeZ
    refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ] at hr; cases hr), Or.inr (Or.inr ?_)⟩
    let closS : JpClosure := { params := ps, body := lowerCodeToStack promoted body0 }
    let closZ : JpClosure := { params := ps, body := lowerCodeToSecretZeroize isSecretType Γ promoted body0 }
    have hsS_step : step progS sS =
        .next { sS with jpEnv := jpBind sS.jpEnv j closS, code := lowerCodeToStack promoted k0 } := by
      unfold step; rw [hcodeS]
    have hsZ_step : step progZ sZ =
        .next { sZ with jpEnv := jpBind sZ.jpEnv j closZ,
                        code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
      unfold step; rw [hcodeZ]
    have hmode' :
        (promoted = [] ∧ live = [] ∧
          ∃ jpTypes,
            checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k0 = true ∧
            JpZeroPoolInv isSecretType layouts prog resultTy borrowedParams Γ
              (jpBind sS.jpEnv j closS) (jpBind sZ.jpEnv j closZ) jpTypes) ∨
        (∃ selfName jpTypes jpLive,
            checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k0 = true ∧
            checkPromotedCode prog selfName layouts promoted jpLive live k0 = true ∧
            JpPromPoolInv isSecretType layouts prog selfName resultTy promoted borrowedParams Γ
              (jpBind sS.jpEnv j closS) (jpBind sZ.jpEnv j closZ) jpTypes jpLive) := by
      rcases hmode with ⟨hpe, hle, jpTypes, hchk, hjpinv⟩ |
        ⟨selfName, jpTypes, jpLive, hchk, hchkP, hjpinv⟩
      · subst hpe
        unfold checkSecretCode at hchk
        simp only [Bool.and_eq_true] at hchk
        rcases hchk with ⟨⟨⟨hnoneT, hnd⟩, hps_ok⟩, hbody, hk⟩
        have hwk := jpZeroPoolInv_weakenBind hjpinv (Option.isNone_iff_eq_none.mp hnoneT) closS closZ
        have hbody_or :
            checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes body0 = true ∨
            checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ (assocSet jpTypes j ps) body0 = true := by
          cases hloop : codeJumpsToJp j body0 <;> rw [hloop] at hbody
          · exact Or.inl hbody
          · exact Or.inr hbody
        exact Or.inl ⟨rfl, hle, assocSet jpTypes j ps, hk,
          .extend hwk hnoneT hnd hps_ok hbody_or (jpLookup_bind_eq _ _ _) (jpLookup_bind_eq _ _ _)⟩
      · unfold checkSecretCode at hchk
        simp only [Bool.and_eq_true] at hchk
        rcases hchk with ⟨⟨⟨hnoneT, hnd⟩, hps_ok⟩, hbodyS, hkS⟩
        unfold checkPromotedCode at hchkP
        simp only [Bool.and_eq_true] at hchkP
        rcases hchkP with ⟨⟨hnoneL, hps_np⟩, ⟨_, hbodyP⟩, hkP⟩
        let entryLive := promoted.filter (fun v => codeUsesVarFree v body0)
        have hexp_sub : ∀ u, varSetMem u entryLive = true → varSetMem u promoted = true := by
          intro u hu
          exact List.contains_iff_mem.mpr (List.mem_filter.mp (List.contains_iff_mem.mp hu)).1
        have hwk := jpPromPoolInv_weakenBind hjpinv (Option.isNone_iff_eq_none.mp hnoneT) closS closZ
        have hbody_or :
            (checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes body0 = true ∧
             checkPromotedCode prog selfName layouts promoted jpLive entryLive body0 = true) ∨
            (checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ (assocSet jpTypes j ps) body0 = true ∧
             checkPromotedCode prog selfName layouts promoted (assocSet jpLive j entryLive) entryLive body0 = true) := by
          cases hloop : codeJumpsToJp j body0 <;> rw [hloop] at hbodyS hbodyP
          · exact Or.inl ⟨hbodyS, hbodyP⟩
          · exact Or.inr ⟨hbodyS, hbodyP⟩
        exact Or.inr ⟨selfName, assocSet jpTypes j ps, assocSet jpLive j entryLive, hkS, hkP,
          .extend hwk hnoneT hnoneL hnd hps_np hps_ok hexp_sub hbody_or
            (jpLookup_bind_eq _ _ _) (jpLookup_bind_eq _ _ _)⟩
    exact ⟨_, _, hsS_step, hsZ_step, hprogSec, henvEq, hnextEq, hrel, hsecH,
      topS, topZ, remS, remZ, promoted, borrowedParams, live, Γ, resultTy, k0,
      hfrS, hfrZ, hfidLt, hf, henv, ⟨rfl, rfl, hlive_sub, hmode'⟩, hcs⟩
  | jmp j args =>
    rcases hcodeInv with ⟨hcodeS, hcodeZ, _, hmode⟩
    have h1 : lowerCodeToStack promoted (.jmp j args) = .jmp j args := rfl
    have h2 : lowerCodeToSecretZeroize isSecretType Γ promoted (.jmp j args) = .jmp j args := rfl
    rw [h1] at hcodeS; rw [h2] at hcodeZ
    refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ] at hr; cases hr), Or.inr (Or.inr ?_)⟩
    have hsS_step : step progS sS =
        match jpLookup sS.jpEnv j, evalArgsRaw sS.env args with
        | some clos, some argVals =>
          match validateLocalVals sS.heap (topS :: remS) argVals with
          | .error e => .stuck e
          | .ok () =>
            match bindParams clos.params argVals (some sS.env) with
            | some env' => .next { sS with env := env', code := clos.body }
            | none => .stuck .useAfterFree
        | _, _ => .stuck .useAfterFree := by
      unfold step; rw [hcodeS]; simp only [hfrS]; rfl
    rcases hmode with ⟨hpe, hle, jpTypes, hchk, hjpinv⟩ |
      ⟨selfName, jpTypes, jpLive, hchk, hchkP, hjpinv⟩
    · subst hpe; subst hle
      unfold checkSecretCode at hchk
      cases hgetT : assocGet jpTypes j with
      | none => rw [hgetT] at hchk; cases hchk
      | some ps =>
        rw [hgetT] at hchk
        obtain ⟨jptD, body0, hlS, hlZ, _, hps_ok, hchkBody, hjpinvD⟩ :=
          jpZeroPoolInv_lookup hjpinv hgetT
        rw [hlS] at hsS_step
        cases hev : evalArgsRaw sS.env args with
        | none =>
          rw [hev] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
        | some argVals =>
          rw [hev] at hsS_step; dsimp only [] at hsS_step
          cases hvl : validateLocalVals sS.heap (topS :: remS) argVals with
          | error e =>
            rw [hvl] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
          | ok u =>
            cases u; rw [hvl] at hsS_step; dsimp only [] at hsS_step
            cases hbp : bindParams ps argVals (some sS.env) with
            | none =>
              rw [hbp] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
            | some env' =>
              rw [hbp] at hsS_step
              have hvlZ : validateLocalVals sZ.heap (topZ :: remZ) argVals = .ok () := by
                rw [validateLocalVals_secret_eq hrel hfrAligned argVals]; exact hvl
              have hsZ_step : step progZ sZ =
                  .next { sZ with env := env', code := lowerCodeToSecretZeroize isSecretType Γ [] body0 } := by
                unfold step; rw [hcodeZ]; dsimp only []; rw [hlZ, henvEq, hev, hfrZ]; dsimp only []
                rw [hvlZ]; dsimp only []; rw [hbp]
              have hps_np : ps.all (fun p => !varSetMem p.id ([] : VarSet)) = true :=
                List.all_eq_true.mpr (fun _ _ => rfl)
              obtain ⟨hf', henv'⟩ :=
                bindJmpParams_secret_sim (fun _ h => h) henv hf henv
                  (argsNotInSet_nil args) hchk hps_np hps_ok hev hbp
              exact ⟨_, _, hsS_step, hsZ_step, hprogSec, rfl, hnextEq, hrel, hsecH,
                topS, topZ, remS, remZ, [], borrowedParams, [], Γ, resultTy, body0,
                hfrS, hfrZ, hfidLt, hf', henv',
                ⟨rfl, rfl, (fun _ h => h), Or.inl ⟨rfl, rfl, jptD, hchkBody, hjpinvD⟩⟩, hcs⟩
    · unfold checkSecretCode at hchk
      cases hgetT : assocGet jpTypes j with
      | none => rw [hgetT] at hchk; cases hchk
      | some ps =>
        rw [hgetT] at hchk
        obtain ⟨jptD, jplD, expLive, body0, hgetL, hlS, hlZ, _, hps_np, hps_ok, hexp_sub,
          hchkBody, hchkPBody, hjpinvD⟩ := jpPromPoolInv_lookup hjpinv hgetT
        unfold checkPromotedCode at hchkP
        rw [hgetL] at hchkP; simp only [Bool.and_eq_true] at hchkP
        rw [hlS] at hsS_step
        cases hev : evalArgsRaw sS.env args with
        | none =>
          rw [hev] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
        | some argVals =>
          rw [hev] at hsS_step; dsimp only [] at hsS_step
          cases hvl : validateLocalVals sS.heap (topS :: remS) argVals with
          | error e =>
            rw [hvl] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
          | ok u =>
            cases u; rw [hvl] at hsS_step; dsimp only [] at hsS_step
            cases hbp : bindParams ps argVals (some sS.env) with
            | none =>
              rw [hbp] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
            | some env' =>
              rw [hbp] at hsS_step
              have hvlZ : validateLocalVals sZ.heap (topZ :: remZ) argVals = .ok () := by
                rw [validateLocalVals_secret_eq hrel hfrAligned argVals]; exact hvl
              have hsZ_step : step progZ sZ =
                  .next { sZ with env := env', code := lowerCodeToSecretZeroize isSecretType Γ promoted body0 } := by
                unfold step; rw [hcodeZ]; dsimp only []; rw [hlZ, henvEq, hev, hfrZ]; dsimp only []
                rw [hvlZ]; dsimp only []; rw [hbp]
              have hf_exp : FrameSlotSim sZ.heap topS topZ sS.env expLive :=
                frameSlotSim_live_ext ((varSetEq_iff live expLive).mp hchkP.2) hf
              obtain ⟨hf', henv'⟩ :=
                bindJmpParams_secret_sim hexp_sub henv hf_exp henv
                  hchkP.1 hchk hps_np hps_ok hev hbp
              exact ⟨_, _, hsS_step, hsZ_step, hprogSec, rfl, hnextEq, hrel, hsecH,
                topS, topZ, remS, remZ, promoted, borrowedParams, expLive, Γ, resultTy, body0,
                hfrS, hfrZ, hfidLt, hf', henv',
                ⟨rfl, rfl, hexp_sub, Or.inr ⟨selfName, jptD, jplD, hchkBody, hchkPBody, hjpinvD⟩⟩, hcs⟩
  | cases discr alts def? =>
    rcases hcodeInv with ⟨hcodeS, hcodeZ, hlive_sub, hmode⟩
    have h1 : lowerCodeToStack promoted (.cases discr alts def?) =
        .cases discr (lowerAltsToStack promoted alts) (lowerOptToStack promoted def?) := rfl
    have h2 : lowerCodeToSecretZeroize isSecretType Γ promoted (.cases discr alts def?) =
        .cases discr (lowerAltsToSecretZeroize isSecretType Γ promoted alts)
          (lowerOptToSecretZeroize isSecretType Γ promoted def?) := rfl
    rw [h1] at hcodeS; rw [h2] at hcodeZ
    refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ] at hr; cases hr), Or.inr (Or.inr ?_)⟩
    have hsS_step : step progS sS =
        match envLookup sS.env discr with
        | none => .stuck .useAfterFree
        | some dv =>
          match extractTag sS.heap (topS :: remS) dv with
          | .error e => .stuck e
          | .ok tag =>
            match selectCaseAlt tag (lowerAltsToStack promoted alts) (lowerOptToStack promoted def?) with
            | some branch => .next { sS with code := branch }
            | none => .stuck .useAfterFree := by
      unfold step; rw [hcodeS]; simp only [hfrS]; rfl
    cases hlook : envLookup sS.env discr with
    | none =>
      rw [hlook] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
    | some dv =>
      rw [hlook] at hsS_step; dsimp only [] at hsS_step
      cases htag : extractTag sS.heap (topS :: remS) dv with
      | error e =>
        rw [htag] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
      | ok tag =>
        rw [htag] at hsS_step; dsimp only [] at hsS_step
        cases hselS : selectCaseAlt tag (lowerAltsToStack promoted alts) (lowerOptToStack promoted def?) with
        | none =>
          rw [hselS] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
        | some brS =>
          rw [hselS] at hsS_step
          have htagZ : extractTag sZ.heap (topZ :: remZ) dv = .ok tag := by
            rw [extractTag_secret_eq hrel hfrAligned dv]; exact htag
          rcases hmode with ⟨hpe, hle, jpTypes, hchk, hjpinv⟩ |
            ⟨selfName, jpTypes, jpLive, hchk, hchkP, hjpinv⟩
          · unfold checkSecretCode at hchk; simp only [Bool.and_eq_true] at hchk
            obtain ⟨br0, _, hbrS_eq, hselZ, hchkBr⟩ :=
              selectCaseAlt_secret_sync alts def? hchk.1 hchk.2 hselS
            have hsZ_step : step progZ sZ =
                .next { sZ with code := lowerCodeToSecretZeroize isSecretType Γ promoted br0 } := by
              unfold step; rw [hcodeZ]; dsimp only []; rw [henvEq, hlook, hfrZ]; dsimp only []
              rw [htagZ]; dsimp only []; rw [hselZ]
            exact ⟨_, _, hsS_step, hsZ_step, hprogSec, henvEq, hnextEq, hrel, hsecH,
              topS, topZ, remS, remZ, promoted, borrowedParams, live, Γ, resultTy, br0,
              hfrS, hfrZ, hfidLt, hf, henv,
              ⟨hbrS_eq, rfl, hlive_sub, Or.inl ⟨hpe, hle, jpTypes, hchkBr, hjpinv⟩⟩, hcs⟩
          · unfold checkSecretCode at hchk; simp only [Bool.and_eq_true] at hchk
            unfold checkPromotedCode at hchkP; simp only [Bool.and_eq_true] at hchkP
            obtain ⟨br0, hsel0, hbrS_eq, hselZ, hchkBr⟩ :=
              selectCaseAlt_secret_sync alts def? hchk.1 hchk.2 hselS
            have hchkPBr := selectCaseAlt_checkPromoted alts def? hchkP.1.2 hchkP.2 hsel0
            have hsZ_step : step progZ sZ =
                .next { sZ with code := lowerCodeToSecretZeroize isSecretType Γ promoted br0 } := by
              unfold step; rw [hcodeZ]; dsimp only []; rw [henvEq, hlook, hfrZ]; dsimp only []
              rw [htagZ]; dsimp only []; rw [hselZ]
            exact ⟨_, _, hsS_step, hsZ_step, hprogSec, henvEq, hnextEq, hrel, hsecH,
              topS, topZ, remS, remZ, promoted, borrowedParams, live, Γ, resultTy, br0,
              hfrS, hfrZ, hfidLt, hf, henv,
              ⟨hbrS_eq, rfl, hlive_sub, Or.inr ⟨selfName, jpTypes, jpLive, hchkBr, hchkPBr, hjpinv⟩⟩, hcs⟩
  | oset x slot y k0 =>
    rcases hcodeInv with ⟨hcodeS, hcodeZ, hlive_sub, hmode⟩
    have h1 : lowerCodeToStack promoted (.oset x slot y k0) =
        .oset x slot y (lowerCodeToStack promoted k0) := rfl
    have h2 : lowerCodeToSecretZeroize isSecretType Γ promoted (.oset x slot y k0) =
        .oset x slot y (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := rfl
    rw [h1] at hcodeS; rw [h2] at hcodeZ
    refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ] at hr; cases hr), Or.inr (Or.inr ?_)⟩
    have ⟨hxb, hxpub, hyb, hyns, hprom_ok, hyp, hmodeK⟩ :
        varSetMem x borrowedParams = false ∧
        isSecretVar isSecretType Γ x = false ∧
        argNotInSet borrowedParams y = true ∧
        isNonSecretArg isSecretType Γ y = true ∧
        (!varSetMem x promoted || varSetMem x live) = true ∧
        argNotInSet promoted y = true ∧
        ((promoted = [] ∧ live = [] ∧
          ∃ jpTypes,
            checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k0 = true ∧
            JpZeroPoolInv isSecretType layouts prog resultTy borrowedParams Γ sS.jpEnv sZ.jpEnv jpTypes) ∨
         (∃ selfName jpTypes jpLive,
            checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k0 = true ∧
            checkPromotedCode prog selfName layouts promoted jpLive live k0 = true ∧
            JpPromPoolInv isSecretType layouts prog selfName resultTy promoted borrowedParams Γ
              sS.jpEnv sZ.jpEnv jpTypes jpLive)) := by
      rcases hmode with ⟨hpe, hle, jpTypes, hchk, hjpinv⟩ |
        ⟨selfName, jpTypes, jpLive, hchk, hchkP, hjpinv⟩
      · subst hpe
        unfold checkSecretCode at hchk; simp only [Bool.and_eq_true, Bool.not_eq_true'] at hchk
        exact ⟨hchk.1.1.1.1, hchk.1.1.1.2, hchk.1.1.2, hchk.1.2, rfl, argNotInSet_nil y,
          Or.inl ⟨rfl, hle, jpTypes, hchk.2, hjpinv⟩⟩
      · unfold checkSecretCode at hchk; simp only [Bool.and_eq_true, Bool.not_eq_true'] at hchk
        unfold checkPromotedCode at hchkP; simp only [Bool.and_eq_true] at hchkP
        exact ⟨hchk.1.1.1.1, hchk.1.1.1.2, hchk.1.1.2, hchk.1.2, hchkP.1.1, hchkP.1.2,
          Or.inr ⟨selfName, jpTypes, jpLive, hchk.2, hchkP.2, hjpinv⟩⟩
    have hsS_step : step progS sS =
        match envLookup sS.env x, evalArgRaw sS.env y with
        | some target, some yVal =>
          match execOset sS.heap (topS :: remS) target slot yVal with
          | .ok (heap', frames') =>
            .next { sS with heap := heap', stackFrames := frames', code := lowerCodeToStack promoted k0 }
          | .error e => .stuck e
        | _, _ => .stuck .useAfterFree := by
      unfold step; rw [hcodeS]; simp only [hfrS]; rfl
    cases hlookX : envLookup sS.env x with
    | none =>
      rw [hlookX] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
    | some target =>
      rw [hlookX] at hsS_step
      cases hevY : evalArgRaw sS.env y with
      | none =>
        rw [hevY] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
      | some yVal =>
        rw [hevY] at hsS_step; dsimp only [] at hsS_step
        cases hokS : execOset sS.heap (topS :: remS) target slot yVal with
        | error e =>
          rw [hokS] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
        | ok pairS =>
          rcases pairS with ⟨hS', framesS'⟩
          rw [hokS] at hsS_step
          have hy_pub := evalArgRaw_valNonSecret henv hyp hyb hyns hevY
          obtain ⟨hZ', topS', topZ', hfrS', hfidEq, hokZ, hrel', hsecH', hmono, hf', henv'⟩ :=
            execOset_secret_sim hrel hsecH hf hremAligned henv hprom_ok hxb hxpub hy_pub hlookX hokS
          subst hfrS'
          have hsZ_step : step progZ sZ =
              .next { sZ with heap := hZ', stackFrames := topZ' :: remZ,
                              code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
            unfold step; rw [hcodeZ]; dsimp only []; rw [henvEq, hlookX, hevY, hfrZ]; dsimp only []; rw [hokZ]
          exact ⟨_, _, hsS_step, hsZ_step, hprogSec, henvEq, hnextEq, hrel', hsecH',
            topS', topZ', remS, remZ, promoted, borrowedParams, live, Γ, resultTy, k0,
            rfl, rfl, by rw [hfidEq]; exact hfidLt, hf', henv',
            ⟨rfl, rfl, hlive_sub, hmodeK⟩,
            by rw [hfidEq]; exact callStackSecretSim_heapMono hmono hcs⟩
  | sset x byteIdx y k0 =>
    rcases hcodeInv with ⟨hcodeS, hcodeZ, hlive_sub, hmode⟩
    have h1 : lowerCodeToStack promoted (.sset x byteIdx y k0) =
        .sset x byteIdx y (lowerCodeToStack promoted k0) := rfl
    have h2 : lowerCodeToSecretZeroize isSecretType Γ promoted (.sset x byteIdx y k0) =
        .sset x byteIdx y (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := rfl
    rw [h1] at hcodeS; rw [h2] at hcodeZ
    refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ] at hr; cases hr), Or.inr (Or.inr ?_)⟩
    have ⟨hxb, hprom_ok, hmodeK⟩ :
        varSetMem x borrowedParams = false ∧
        (!varSetMem x promoted || varSetMem x live) = true ∧
        ((promoted = [] ∧ live = [] ∧
          ∃ jpTypes,
            checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k0 = true ∧
            JpZeroPoolInv isSecretType layouts prog resultTy borrowedParams Γ sS.jpEnv sZ.jpEnv jpTypes) ∨
         (∃ selfName jpTypes jpLive,
            checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k0 = true ∧
            checkPromotedCode prog selfName layouts promoted jpLive live k0 = true ∧
            JpPromPoolInv isSecretType layouts prog selfName resultTy promoted borrowedParams Γ
              sS.jpEnv sZ.jpEnv jpTypes jpLive)) := by
      rcases hmode with ⟨hpe, hle, jpTypes, hchk, hjpinv⟩ |
        ⟨selfName, jpTypes, jpLive, hchk, hchkP, hjpinv⟩
      · subst hpe
        unfold checkSecretCode at hchk; simp only [Bool.and_eq_true, Bool.not_eq_true'] at hchk
        exact ⟨hchk.1.1.1, rfl, Or.inl ⟨rfl, hle, jpTypes, hchk.2, hjpinv⟩⟩
      · unfold checkSecretCode at hchk; simp only [Bool.and_eq_true, Bool.not_eq_true'] at hchk
        unfold checkPromotedCode at hchkP; simp only [Bool.and_eq_true] at hchkP
        exact ⟨hchk.1.1.1, hchkP.1.1, Or.inr ⟨selfName, jpTypes, jpLive, hchk.2, hchkP.2, hjpinv⟩⟩
    have hsS_step : step progS sS =
        match envLookup sS.env x, envLookup sS.env y with
        | some target, some yVal =>
          match execSset sS.heap (topS :: remS) target byteIdx yVal with
          | .ok (heap', frames') =>
            .next { sS with heap := heap', stackFrames := frames', code := lowerCodeToStack promoted k0 }
          | .error e => .stuck e
        | _, _ => .stuck .useAfterFree := by
      unfold step; rw [hcodeS]; simp only [hfrS]; rfl
    cases hlookX : envLookup sS.env x with
    | none =>
      rw [hlookX] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
    | some target =>
      rw [hlookX] at hsS_step
      cases hlookY : envLookup sS.env y with
      | none =>
        rw [hlookY] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
      | some yVal =>
        rw [hlookY] at hsS_step; dsimp only [] at hsS_step
        cases hokS : execSset sS.heap (topS :: remS) target byteIdx yVal with
        | error e =>
          rw [hokS] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
        | ok pairS =>
          rcases pairS with ⟨hS', framesS'⟩
          rw [hokS] at hsS_step
          obtain ⟨hZ', topS', topZ', hfrS', hfidEq, hokZ, hrel', hsecH', hmono, hf', henv'⟩ :=
            execSset_secret_sim hrel hsecH hf henv hprom_ok hxb hlookX hokS
          subst hfrS'
          have hsZ_step : step progZ sZ =
              .next { sZ with heap := hZ', stackFrames := topZ' :: remZ,
                              code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
            unfold step; rw [hcodeZ]; dsimp only []; rw [henvEq, hlookX, hlookY, hfrZ]; dsimp only []; rw [hokZ]
          exact ⟨_, _, hsS_step, hsZ_step, hprogSec, henvEq, hnextEq, hrel', hsecH',
            topS', topZ', remS, remZ, promoted, borrowedParams, live, Γ, resultTy, k0,
            rfl, rfl, by rw [hfidEq]; exact hfidLt, hf', henv',
            ⟨rfl, rfl, hlive_sub, hmodeK⟩,
            by rw [hfidEq]; exact callStackSecretSim_heapMono hmono hcs⟩
  | setTag x cidx k0 =>
    rcases hcodeInv with ⟨hcodeS, hcodeZ, hlive_sub, hmode⟩
    have h1 : lowerCodeToStack promoted (.setTag x cidx k0) =
        .setTag x cidx (lowerCodeToStack promoted k0) := rfl
    have h2 : lowerCodeToSecretZeroize isSecretType Γ promoted (.setTag x cidx k0) =
        .setTag x cidx (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := rfl
    rw [h1] at hcodeS; rw [h2] at hcodeZ
    refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ] at hr; cases hr), Or.inr (Or.inr ?_)⟩
    have ⟨hxb, hprom_ok, hmodeK⟩ :
        varSetMem x borrowedParams = false ∧
        (!varSetMem x promoted || varSetMem x live) = true ∧
        ((promoted = [] ∧ live = [] ∧
          ∃ jpTypes,
            checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k0 = true ∧
            JpZeroPoolInv isSecretType layouts prog resultTy borrowedParams Γ sS.jpEnv sZ.jpEnv jpTypes) ∨
         (∃ selfName jpTypes jpLive,
            checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k0 = true ∧
            checkPromotedCode prog selfName layouts promoted jpLive live k0 = true ∧
            JpPromPoolInv isSecretType layouts prog selfName resultTy promoted borrowedParams Γ
              sS.jpEnv sZ.jpEnv jpTypes jpLive)) := by
      rcases hmode with ⟨hpe, hle, jpTypes, hchk, hjpinv⟩ |
        ⟨selfName, jpTypes, jpLive, hchk, hchkP, hjpinv⟩
      · subst hpe
        unfold checkSecretCode at hchk; simp only [Bool.and_eq_true, Bool.not_eq_true'] at hchk
        exact ⟨hchk.1, rfl, Or.inl ⟨rfl, hle, jpTypes, hchk.2, hjpinv⟩⟩
      · unfold checkSecretCode at hchk; simp only [Bool.and_eq_true, Bool.not_eq_true'] at hchk
        unfold checkPromotedCode at hchkP; simp only [Bool.and_eq_true] at hchkP
        exact ⟨hchk.1, hchkP.1, Or.inr ⟨selfName, jpTypes, jpLive, hchk.2, hchkP.2, hjpinv⟩⟩
    have hsS_step : step progS sS =
        match envLookup sS.env x with
        | some target =>
          match execSetTag sS.heap (topS :: remS) target cidx with
          | .ok (heap', frames') =>
            .next { sS with heap := heap', stackFrames := frames', code := lowerCodeToStack promoted k0 }
          | .error e => .stuck e
        | none => .stuck .useAfterFree := by
      unfold step; rw [hcodeS]; simp only [hfrS]; rfl
    cases hlookX : envLookup sS.env x with
    | none =>
      rw [hlookX] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
    | some target =>
      rw [hlookX] at hsS_step; dsimp only [] at hsS_step
      cases hokS : execSetTag sS.heap (topS :: remS) target cidx with
      | error e =>
        rw [hokS] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
      | ok pairS =>
        rcases pairS with ⟨hS', framesS'⟩
        rw [hokS] at hsS_step
        obtain ⟨hZ', topS', topZ', hfrS', hfidEq, hokZ, hrel', hsecH', hmono, hf', henv'⟩ :=
          execSetTag_secret_sim hrel hsecH hf henv hprom_ok hxb hlookX hokS
        subst hfrS'
        have hsZ_step : step progZ sZ =
            .next { sZ with heap := hZ', stackFrames := topZ' :: remZ,
                            code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
          unfold step; rw [hcodeZ]; dsimp only []; rw [henvEq, hlookX, hfrZ]; dsimp only []; rw [hokZ]
        exact ⟨_, _, hsS_step, hsZ_step, hprogSec, henvEq, hnextEq, hrel', hsecH',
          topS', topZ', remS, remZ, promoted, borrowedParams, live, Γ, resultTy, k0,
          rfl, rfl, by rw [hfidEq]; exact hfidLt, hf', henv',
          ⟨rfl, rfl, hlive_sub, hmodeK⟩,
          by rw [hfidEq]; exact callStackSecretSim_heapMono hmono hcs⟩
  | inc x n p k0 =>
    rcases hcodeInv with ⟨hcodeS, hcodeZ, hlive_sub, hmode⟩
    have h1 : lowerCodeToStack promoted (.inc x n p k0) =
        .inc x n p (lowerCodeToStack promoted k0) := rfl
    have h2 : lowerCodeToSecretZeroize isSecretType Γ promoted (.inc x n p k0) =
        .inc x n p (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := rfl
    rw [h1] at hcodeS; rw [h2] at hcodeZ
    refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ] at hr; cases hr), Or.inr (Or.inr ?_)⟩
    have ⟨hxpub, hmodeK⟩ :
        isSecretVar isSecretType Γ x = false ∧
        ((promoted = [] ∧ live = [] ∧
          ∃ jpTypes,
            checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k0 = true ∧
            JpZeroPoolInv isSecretType layouts prog resultTy borrowedParams Γ sS.jpEnv sZ.jpEnv jpTypes) ∨
         (∃ selfName jpTypes jpLive,
            checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k0 = true ∧
            checkPromotedCode prog selfName layouts promoted jpLive live k0 = true ∧
            JpPromPoolInv isSecretType layouts prog selfName resultTy promoted borrowedParams Γ
              sS.jpEnv sZ.jpEnv jpTypes jpLive)) := by
      rcases hmode with ⟨hpe, hle, jpTypes, hchk, hjpinv⟩ |
        ⟨selfName, jpTypes, jpLive, hchk, hchkP, hjpinv⟩
      · unfold checkSecretCode at hchk; simp only [Bool.and_eq_true, Bool.not_eq_true'] at hchk
        exact ⟨hchk.1.2, Or.inl ⟨hpe, hle, jpTypes, hchk.2, hjpinv⟩⟩
      · unfold checkSecretCode at hchk; simp only [Bool.and_eq_true, Bool.not_eq_true'] at hchk
        unfold checkPromotedCode at hchkP; simp only [Bool.and_eq_true] at hchkP
        exact ⟨hchk.1.2, Or.inr ⟨selfName, jpTypes, jpLive, hchk.2, hchkP.2, hjpinv⟩⟩
    have hsS_step : step progS sS =
        match envLookup sS.env x with
        | some v =>
          match execInc sS.heap (topS :: remS) v n with
          | .ok heap' => .next { sS with heap := heap', code := lowerCodeToStack promoted k0 }
          | .error e => .stuck e
        | none => .stuck .useAfterFree := by
      unfold step; rw [hcodeS]; simp only [hfrS]; rfl
    cases hlook : envLookup sS.env x with
    | none =>
      rw [hlook] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
    | some v =>
      rw [hlook] at hsS_step; dsimp only [] at hsS_step
      cases hokS : execInc sS.heap (topS :: remS) v n with
      | error e =>
        rw [hokS] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
      | ok hS' =>
        rw [hokS] at hsS_step
        obtain ⟨hZ', hokZ, hrel', hsecH', hmono⟩ :=
          execInc_nonSecret_sim hrel hsecH hf hremAligned henv hxpub hlook hokS
        have hsZ_step : step progZ sZ =
            .next { sZ with heap := hZ', code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
          unfold step; rw [hcodeZ]; dsimp only []; rw [henvEq, hlook, hfrZ]; dsimp only []; rw [hokZ]
        exact ⟨_, _, hsS_step, hsZ_step, hprogSec, henvEq, hnextEq, hrel', hsecH',
          topS, topZ, remS, remZ, promoted, borrowedParams, live, Γ, resultTy, k0,
          hfrS, hfrZ, hfidLt, frameSlotSim_heapMono hmono hf, envSecretInv_heapMono henv hmono,
          ⟨rfl, rfl, hlive_sub, hmodeK⟩, callStackSecretSim_heapMono hmono hcs⟩
  | dec x n p k0 =>
    rcases hcodeInv with ⟨hcodeS, hcodeZ, hlive_sub, hmode⟩
    have h1 : lowerCodeToStack promoted (.dec x n p k0) =
        .dec x n p (lowerCodeToStack promoted k0) := rfl
    rw [h1] at hcodeS
    have ⟨hxb, hsecN, hmodeDec⟩ :
        varSetMem x borrowedParams = false ∧
        (!isSecretVar isSecretType Γ x || (n == 1)) = true ∧
        ((promoted = [] ∧ live = [] ∧
          ∃ jpTypes,
            checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k0 = true ∧
            JpZeroPoolInv isSecretType layouts prog resultTy borrowedParams Γ sS.jpEnv sZ.jpEnv jpTypes) ∨
         (∃ selfName jpTypes jpLive,
            checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k0 = true ∧
            (if varSetMem x promoted then
               (n == 1) = true ∧
               varSetMem x live = true ∧
               checkPromotedCode prog selfName layouts promoted jpLive (varSetErase x live) k0 = true
             else
               checkPromotedCode prog selfName layouts promoted jpLive live k0 = true) ∧
            JpPromPoolInv isSecretType layouts prog selfName resultTy promoted borrowedParams Γ
              sS.jpEnv sZ.jpEnv jpTypes jpLive)) := by
      rcases hmode with ⟨hpe, hle, jpTypes, hchk, hjpinv⟩ |
        ⟨selfName, jpTypes, jpLive, hchk, hchkP, hjpinv⟩
      · unfold checkSecretCode at hchk; simp only [Bool.and_eq_true, Bool.not_eq_true'] at hchk
        exact ⟨hchk.1.1, hchk.1.2, Or.inl ⟨hpe, hle, jpTypes, hchk.2, hjpinv⟩⟩
      · unfold checkSecretCode at hchk; simp only [Bool.and_eq_true, Bool.not_eq_true'] at hchk
        unfold checkPromotedCode at hchkP
        by_cases hxp : varSetMem x promoted = true
        · simp only [hxp, ↓reduceIte, Bool.and_eq_true] at hchkP
          refine ⟨hchk.1.1, hchk.1.2, Or.inr ⟨selfName, jpTypes, jpLive, hchk.2, ?_, hjpinv⟩⟩
          simp [hxp, hchkP.1.1, hchkP.1.2, hchkP.2]
        · simp only [Bool.eq_false_iff.mpr hxp, Bool.false_eq_true, ↓reduceIte] at hchkP
          refine ⟨hchk.1.1, hchk.1.2, Or.inr ⟨selfName, jpTypes, jpLive, hchk.2, ?_, hjpinv⟩⟩
          simp [Bool.eq_false_iff.mpr hxp, hchkP]
    have hsS_step : step progS sS =
        match envLookup sS.env x with
        | some v =>
          match execDec sS.heap (topS :: remS) v n p with
          | .ok heap' => .next { sS with heap := heap', code := lowerCodeToStack promoted k0 }
          | .error e => .stuck e
        | none => .stuck .useAfterFree := by
      unfold step; rw [hcodeS]; simp only [hfrS]; rfl
    by_cases hxs : isSecretVar isSecretType Γ x = true
    · have hn1 : n = 1 := by simp [hxs] at hsecN; exact hsecN
      subst hn1
      by_cases hxp : varSetMem x promoted = true
      · -- Promoted `@[secret]` drop: `sS` no-op `execDec` on `.stack` ↔ `sZ` `Code.wipeStack` in lockstep!
        have hcodeZ' : sZ.code = .wipeStack x (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := by
          rw [hcodeZ]; simp only [lowerCodeToSecretZeroize, hxs, hxp, ↓reduceIte]
        refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ'] at hr; cases hr), Or.inr (Or.inr ?_)⟩
        rcases hmodeDec with ⟨hpe, _, _⟩ | ⟨selfName, jpTypes, jpLive, hchkK, hpromK, hjpinv⟩
        · subst hpe; simp [varSetMem] at hxp
        simp only [hxp, ↓reduceIte] at hpromK
        rcases hpromK with ⟨_, hxl, hchkPK⟩
        obtain ⟨v, topZ', hlook, hwipe, hf', henv'⟩ :=
          execWipeStack_of_secret_drop hf henv hxp hxl
        rw [hlook] at hsS_step; dsimp only [] at hsS_step
        cases hdecS : execDec sS.heap (topS :: remS) v 1 p with
        | error e =>
          rw [hdecS] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
        | ok hS' =>
          rw [hdecS] at hsS_step
          obtain ⟨sidx, cS0, _, hlook0, gS0, _, _, _, _⟩ := hf.hlive x hxl
          rw [hlook] at hlook0; injection hlook0 with hvEq; subst hvEq
          have hhS_eq : hS' = sS.heap := by
            unfold execDec getStackCell at hdecS
            simp only [beq_self_eq_true, ↓reduceIte, gS0] at hdecS
            cases hal0 : cS0.alive <;> simp [hal0] at hdecS
            exact hdecS.symm
          subst hhS_eq
          have hsZ_step : step progZ sZ =
              .next { sZ with stackFrames := topZ' :: remZ,
                              code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
            unfold step; rw [hcodeZ']; dsimp only []; rw [henvEq, hlook, hfrZ]; dsimp only []; rw [hwipe]
          have hlive_sub' : ∀ u, varSetMem u (varSetErase x live) = true → varSetMem u promoted = true :=
            fun u hu => hlive_sub u ((varSetMem_erase_iff u x live).mp hu).2
          exact ⟨_, _, hsS_step, hsZ_step, hprogSec, henvEq, hnextEq, hrel, hsecH,
            topS, topZ', remS, remZ, promoted, borrowedParams, varSetErase x live, Γ, resultTy, k0,
            hfrS, rfl, hfidLt, hf', henv',
            ⟨rfl, rfl, hlive_sub', Or.inr ⟨selfName, jpTypes, jpLive, hchkK, hchkPK, hjpinv⟩⟩, hcs⟩
      · -- Heap `@[secret]` drop: `sS` `execDec` (`n = 1`) ↔ `sZ` `Code.wipeFree` in lockstep!
        have hxpf : varSetMem x promoted = false := Bool.eq_false_iff.mpr hxp
        have hcodeZ' : sZ.code = .wipeFree x (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := by
          rw [hcodeZ]; simp only [lowerCodeToSecretZeroize, hxs, hxpf, Bool.false_eq_true, ↓reduceIte]
        refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ'] at hr; cases hr), Or.inr (Or.inr ?_)⟩
        cases hlook : envLookup sS.env x with
        | none =>
          rw [hlook] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
        | some v =>
          rw [hlook] at hsS_step; dsimp only [] at hsS_step
          cases hdecS : execDec sS.heap (topS :: remS) v 1 p with
          | error e =>
            rw [hdecS] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
          | ok hS' =>
            rw [hdecS] at hsS_step
            have ⟨_, hcls⟩ := henv x v hlook
            simp only [hxpf, hxb, Bool.false_eq_true, hxs, ↓reduceIte] at hcls
            obtain ⟨a, cZ, hva, gZ, hcZ_sec⟩ := hcls
            subst hva
            obtain ⟨hZ', hwipeZ, hrel', hsecH', hmono⟩ :=
              execWipeFree_of_secret_drop hrel hsecH gZ hcZ_sec (Or.inl hdecS)
            have hsZ_step : step progZ sZ =
                .next { sZ with heap := hZ', code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
              unfold step; rw [hcodeZ']; dsimp only []; rw [henvEq, hlook]; dsimp only []; rw [hwipeZ]
            have hmodeK :
                (promoted = [] ∧ live = [] ∧
                  ∃ jpTypes,
                    checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k0 = true ∧
                    JpZeroPoolInv isSecretType layouts prog resultTy borrowedParams Γ sS.jpEnv sZ.jpEnv jpTypes) ∨
                (∃ selfName jpTypes jpLive,
                    checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k0 = true ∧
                    checkPromotedCode prog selfName layouts promoted jpLive live k0 = true ∧
                    JpPromPoolInv isSecretType layouts prog selfName resultTy promoted borrowedParams Γ
                      sS.jpEnv sZ.jpEnv jpTypes jpLive) := by
              rcases hmodeDec with hleft | ⟨selfName, jpTypes, jpLive, hchkK, hpromK, hjpinv⟩
              · exact Or.inl hleft
              · simp only [hxpf, Bool.false_eq_true, ↓reduceIte] at hpromK
                exact Or.inr ⟨selfName, jpTypes, jpLive, hchkK, hpromK, hjpinv⟩
            exact ⟨_, _, hsS_step, hsZ_step, hprogSec, henvEq, hnextEq, hrel', hsecH',
              topS, topZ, remS, remZ, promoted, borrowedParams, live, Γ, resultTy, k0,
              hfrS, hfrZ, hfidLt, frameSlotSim_heapMono hmono hf, envSecretInv_heapMono henv hmono,
              ⟨rfl, rfl, hlive_sub, hmodeK⟩, callStackSecretSim_heapMono hmono hcs⟩
    · -- Non-secret `dec`: both execute `Code.dec x n p` in lockstep!
      have hxsf : isSecretVar isSecretType Γ x = false := Bool.eq_false_iff.mpr hxs
      have hcodeZ' : sZ.code = .dec x n p (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := by
        rw [hcodeZ]; simp only [lowerCodeToSecretZeroize, hxsf, Bool.false_eq_true, ↓reduceIte]
      refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ'] at hr; cases hr), Or.inr (Or.inr ?_)⟩
      cases hlook : envLookup sS.env x with
      | none =>
        rw [hlook] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
      | some v =>
        rw [hlook] at hsS_step; dsimp only [] at hsS_step
        cases hdecS : execDec sS.heap (topS :: remS) v n p with
        | error e =>
          rw [hdecS] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
        | ok hS' =>
          rw [hdecS] at hsS_step
          obtain ⟨hZ', hdecZ, hrel', hsecH', hmono⟩ :=
            execDec_nonSecret_sim hrel hsecH hf hremAligned henv hxsf hlook hdecS
          have hsZ_step : step progZ sZ =
              .next { sZ with heap := hZ', code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
            unfold step; rw [hcodeZ']; dsimp only []; rw [henvEq, hlook, hfrZ]; dsimp only []; rw [hdecZ]
          by_cases hxp : varSetMem x promoted = true
          · rcases hmodeDec with ⟨hpe, _, _⟩ | ⟨selfName, jpTypes, jpLive, hchkK, hpromK, hjpinv⟩
            · subst hpe; simp [varSetMem] at hxp
            simp only [hxp, ↓reduceIte] at hpromK
            rcases hpromK with ⟨_, hxl, hchkPK⟩
            have hf' := frameSlotSim_heapMono hmono
              (frameSlotSim_erase_nonSecret hf henv hxp hxl hxsf)
            have hlive_sub' : ∀ u, varSetMem u (varSetErase x live) = true → varSetMem u promoted = true :=
              fun u hu => hlive_sub u ((varSetMem_erase_iff u x live).mp hu).2
            exact ⟨_, _, hsS_step, hsZ_step, hprogSec, henvEq, hnextEq, hrel', hsecH',
              topS, topZ, remS, remZ, promoted, borrowedParams, varSetErase x live, Γ, resultTy, k0,
              hfrS, hfrZ, hfidLt, hf', envSecretInv_heapMono henv hmono,
              ⟨rfl, rfl, hlive_sub', Or.inr ⟨selfName, jpTypes, jpLive, hchkK, hchkPK, hjpinv⟩⟩,
              callStackSecretSim_heapMono hmono hcs⟩
          · have hxpf : varSetMem x promoted = false := Bool.eq_false_iff.mpr hxp
            have hmodeK :
                (promoted = [] ∧ live = [] ∧
                  ∃ jpTypes,
                    checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k0 = true ∧
                    JpZeroPoolInv isSecretType layouts prog resultTy borrowedParams Γ sS.jpEnv sZ.jpEnv jpTypes) ∨
                (∃ selfName jpTypes jpLive,
                    checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k0 = true ∧
                    checkPromotedCode prog selfName layouts promoted jpLive live k0 = true ∧
                    JpPromPoolInv isSecretType layouts prog selfName resultTy promoted borrowedParams Γ
                      sS.jpEnv sZ.jpEnv jpTypes jpLive) := by
              rcases hmodeDec with hleft | ⟨selfName, jpTypes, jpLive, hchkK, hpromK, hjpinv⟩
              · exact Or.inl hleft
              · simp only [hxpf, Bool.false_eq_true, ↓reduceIte] at hpromK
                exact Or.inr ⟨selfName, jpTypes, jpLive, hchkK, hpromK, hjpinv⟩
            exact ⟨_, _, hsS_step, hsZ_step, hprogSec, henvEq, hnextEq, hrel', hsecH',
              topS, topZ, remS, remZ, promoted, borrowedParams, live, Γ, resultTy, k0,
              hfrS, hfrZ, hfidLt, frameSlotSim_heapMono hmono hf, envSecretInv_heapMono henv hmono,
              ⟨rfl, rfl, hlive_sub, hmodeK⟩, callStackSecretSim_heapMono hmono hcs⟩
  | letBind x own ty rhs k0 =>
    rcases hcodeInv with ⟨hcodeS, hcodeZ, hlive_sub, hmode⟩
    by_cases hxp : varSetMem x promoted = true
    · -- Promoted `.stackLocal` allocation (`sallocCtor`)!
      rcases hmode with ⟨hpe, _, _⟩ | ⟨selfName, jpTypes, jpLive, hchk, hchkP, hjpinv⟩
      · subst hpe; simp [varSetMem] at hxp
      unfold checkSecretCode at hchk; simp only [Bool.and_eq_true, Bool.not_eq_true'] at hchk
      rcases hchk with ⟨⟨⟨hxb, hbm⟩, hrhsSec⟩, hchkK⟩
      unfold checkPromotedCode at hchkP
      simp only [hxp, ↓reduceIte] at hchkP
      by_cases hxl : varSetMem x live = true
      · simp [hxl] at hchkP
      have hxl_not : varSetMem x live = false := Bool.eq_false_iff.mpr hxl
      simp only [hxl_not, Bool.false_eq_true, ↓reduceIte] at hchkP
      cases ty with
      | scalar => simp at hchkP
      | obj tname =>
        cases rhs with
        | allocCtor tag args scalarBytes sec =>
          cases sec with
          | true => simp at hchkP
          | false =>
            dsimp only [] at hchkP
            cases hlay : lookupLayout layouts tname with
            | none => rw [hlay] at hchkP; simp at hchkP
            | some layout =>
              rw [hlay] at hchkP
              simp only [Bool.and_eq_true] at hchkP
              have hargs_np : argsNotInSet promoted args = true := hchkP.1.2
              have hchkPK : checkPromotedCode prog selfName layouts promoted jpLive
                  (varSetInsert x live) k0 = true := hchkP.2
              unfold checkSecretRhs at hrhsSec
              simp only [Bool.and_eq_true] at hrhsSec
              have hargs_nb : argsNotInSet borrowedParams args = true := hrhsSec.1.1
              have hargs_ns : argsAllNonSecret isSecretType Γ args = true := hrhsSec.1.2
              have hcodeS' : sS.code = .letBind x own (.obj tname)
                  (.sallocCtor tag args scalarBytes false) (lowerCodeToStack promoted k0) := by
                rw [hcodeS]; simp only [lowerCodeToStack, hxp, ↓reduceIte]
              have hcodeZ' : sZ.code = .letBind x own (.obj tname)
                  (.sallocCtor tag args scalarBytes (isSecretType (.obj tname)))
                  (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := by
                rw [hcodeZ]; simp only [lowerCodeToSecretZeroize, hxp, ↓reduceIte]
              refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ'] at hr; cases hr), Or.inr (Or.inr ?_)⟩
              have hsS_step : step progS sS =
                  match evalArgsRaw sS.env args with
                  | none => .stuck .useAfterFree
                  | some argVals =>
                    match validateLiveVals sS.heap (topS :: remS) argVals with
                    | .error e => .stuck e
                    | .ok () =>
                      let cS : ObjCell := {
                        alive := true, header := .nonHeapZeroRC, kind := .ctor, tag := tag,
                        fields := argVals, bytes := scalarBytes, secret := false, isResetShell := false }
                      .next {
                        sS with
                        stackFrames := { topS with slots := topS.slots ++ [cS] } :: remS
                        env := envBind sS.env x (.ptr (.stack topS.frameId topS.slots.length))
                        code := lowerCodeToStack promoted k0
                      } := by
                unfold step; rw [hcodeS']; simp only [hfrS]; rfl
              cases hev : evalArgsRaw sS.env args with
              | none =>
                rw [hev] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
              | some argVals =>
                rw [hev] at hsS_step; dsimp only [] at hsS_step
                cases hvl : validateLiveVals sS.heap (topS :: remS) argVals with
                | error e =>
                  rw [hvl] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
                | ok u =>
                  cases u; rw [hvl] at hsS_step; dsimp only [] at hsS_step
                  have hvlZ : validateLiveVals sZ.heap (topZ :: remZ) argVals = .ok () := by
                    rw [validateLiveVals_secret_eq hrel hfrAligned argVals]; exact hvl
                  let cZ : ObjCell := {
                    alive := true, header := .nonHeapZeroRC, kind := .ctor, tag := tag,
                    fields := argVals, bytes := scalarBytes,
                    secret := isSecretType (.obj tname), isResetShell := false }
                  have hsZ_step : step progZ sZ =
                      .next {
                        sZ with
                        stackFrames := { topZ with slots := topZ.slots ++ [cZ] } :: remZ
                        env := envBind sS.env x (.ptr (.stack topS.frameId topS.slots.length))
                        code := lowerCodeToSecretZeroize isSecretType Γ promoted k0
                      } := by
                    unfold step; rw [hcodeZ']; dsimp only []; rw [henvEq, hev, hfrZ]; dsimp only []
                    rw [hvlZ]; dsimp only [allocInTopFrame]
                    rw [hf.hfid, hf.hlen]
                  have hargs_pub := evalArgsRaw_valNonSecret henv hargs_np hargs_nb hargs_ns hev
                  obtain ⟨hf', henv'⟩ :=
                    sallocCtor_secret_sim hf henv hxp hxl_not hbm hargs_pub
                  have hlive_sub' : ∀ u, varSetMem u (varSetInsert x live) = true → varSetMem u promoted = true := by
                    intro u hu
                    rcases (varSetMem_insert_iff u x live).mp hu with rfl | hul
                    · exact hxp
                    · exact hlive_sub u hul
                  exact ⟨_, _, hsS_step, hsZ_step, hprogSec, rfl, hnextEq, hrel, hsecH,
                    _, _, remS, remZ, promoted, borrowedParams, varSetInsert x live, Γ, resultTy, k0,
                    rfl, rfl, hfidLt, hf', henv',
                    ⟨rfl, rfl, hlive_sub', Or.inr ⟨selfName, jpTypes, jpLive, hchkK, hchkPK, hjpinv⟩⟩,
                    hcs⟩
        | _ => simp at hchkP
    · -- Non-promoted `letBind` (`x ∉ promoted`)!
      have hxpf : varSetMem x promoted = false := Bool.eq_false_iff.mpr hxp
      have ⟨hxb, hbm, hrhsSec, hpromRhs, hmodeK⟩ :
          varSetMem x borrowedParams = false ∧
          binderMatchesEnv isSecretType Γ x ty = true ∧
          checkSecretRhs isSecretType layouts prog borrowedParams Γ ty rhs = true ∧
          (promoted = [] ∨ ∃ selfName, checkPromotedRhs prog selfName promoted live rhs = true) ∧
          ((promoted = [] ∧ live = [] ∧
            ∃ jpTypes,
              checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k0 = true ∧
              JpZeroPoolInv isSecretType layouts prog resultTy borrowedParams Γ sS.jpEnv sZ.jpEnv jpTypes) ∨
           (∃ selfName jpTypes jpLive,
              checkSecretCode isSecretType layouts prog resultTy borrowedParams Γ jpTypes k0 = true ∧
              checkPromotedCode prog selfName layouts promoted jpLive live k0 = true ∧
              JpPromPoolInv isSecretType layouts prog selfName resultTy promoted borrowedParams Γ
                sS.jpEnv sZ.jpEnv jpTypes jpLive)) := by
        rcases hmode with ⟨hpe, hle, jpTypes, hchk, hjpinv⟩ |
          ⟨selfName, jpTypes, jpLive, hchk, hchkP, hjpinv⟩
        · unfold checkSecretCode at hchk; simp only [Bool.and_eq_true, Bool.not_eq_true'] at hchk
          exact ⟨hchk.1.1.1, hchk.1.1.2, hchk.1.2, Or.inl hpe,
            Or.inl ⟨hpe, hle, jpTypes, hchk.2, hjpinv⟩⟩
        · unfold checkSecretCode at hchk; simp only [Bool.and_eq_true, Bool.not_eq_true'] at hchk
          unfold checkPromotedCode at hchkP
          simp only [hxpf, Bool.false_eq_true, ↓reduceIte, Bool.and_eq_true] at hchkP
          exact ⟨hchk.1.1.1, hchk.1.1.2, hchk.1.2, Or.inr ⟨selfName, hchkP.1⟩,
            Or.inr ⟨selfName, jpTypes, jpLive, hchk.2, hchkP.2, hjpinv⟩⟩
      cases rhs with
      | sallocCtor _ _ _ _ => simp [checkSecretRhs] at hrhsSec
      | lit n =>
        unfold checkSecretRhs at hrhsSec; simp only [Bool.not_eq_true'] at hrhsSec
        have hcodeS' : sS.code = .letBind x own ty (.lit n) (lowerCodeToStack promoted k0) := by
          rw [hcodeS]; simp only [lowerCodeToStack, hxpf, Bool.false_eq_true, ↓reduceIte]
        have hcodeZ' : sZ.code = .letBind x own ty (.lit n)
            (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := by
          rw [hcodeZ]; simp only [lowerCodeToSecretZeroize, hxpf, Bool.false_eq_true, ↓reduceIte]
        refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ'] at hr; cases hr), Or.inr (Or.inr ?_)⟩
        have hsS_step : step progS sS =
            .next { sS with env := envBind sS.env x (.scalar n), code := lowerCodeToStack promoted k0 } := by
          unfold step; rw [hcodeS']
        have hsZ_step : step progZ sZ =
            .next { sZ with env := envBind sS.env x (.scalar n),
                            code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
          unfold step; rw [hcodeZ', henvEq]
        obtain ⟨hf', henv'⟩ := bind_nonPromoted_preserves hlive_sub hf henv hxpf hxb hbm
          (by simp [hrhsSec]; exact valNonSecret_scalar sZ.heap n)
        exact ⟨_, _, hsS_step, hsZ_step, hprogSec, rfl, hnextEq, hrel, hsecH,
          topS, topZ, remS, remZ, promoted, borrowedParams, live, Γ, resultTy, k0,
          hfrS, hfrZ, hfidLt, hf', henv', ⟨rfl, rfl, hlive_sub, hmodeK⟩, hcs⟩
      | globalConst tag scalarBytes =>
        unfold checkSecretRhs at hrhsSec; simp only [Bool.not_eq_true'] at hrhsSec
        have hcodeS' : sS.code = .letBind x own ty (.globalConst tag scalarBytes)
            (lowerCodeToStack promoted k0) := by
          rw [hcodeS]; simp only [lowerCodeToStack, hxpf, Bool.false_eq_true, ↓reduceIte]
        have hcodeZ' : sZ.code = .letBind x own ty (.globalConst tag scalarBytes)
            (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := by
          rw [hcodeZ]; simp only [lowerCodeToSecretZeroize, hxpf, Bool.false_eq_true, ↓reduceIte]
        refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ'] at hr; cases hr), Or.inr (Or.inr ?_)⟩
        let cell : ObjCell := {
          alive := true, header := .nonHeapZeroRC, kind := .ctor, tag := tag,
          fields := [], bytes := scalarBytes, secret := false, isResetShell := false }
        have hsS_step : step progS sS =
            .next { sS with heap := sS.heap ++ [cell],
                            env := envBind sS.env x (.ptr (.heap sS.heap.length)),
                            code := lowerCodeToStack promoted k0 } := by
          unfold step; rw [hcodeS']
        have hsZ_step : step progZ sZ =
            .next { sZ with heap := sZ.heap ++ [cell],
                            env := envBind sS.env x (.ptr (.heap sS.heap.length)),
                            code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
          unfold step; rw [hcodeZ']; dsimp only []; rw [henvEq, hrel.hlen]
        have hrel' : HeapSecretRel (sS.heap ++ [cell]) (sZ.heap ++ [cell]) :=
          heapSecretRel_append hrel ⟨rfl, rfl, rfl, rfl, rfl, rfl, (fun _ _ => rfl), (fun _ _ => rfl)⟩
        have hmono := heapSecretMono_append sZ.heap cell
        have hsecH' : SecretHeapInv (sZ.heap ++ [cell]) := {
          hlive_uniq := fun j cj gj hsec hal => by
            rcases list_getElem?_append_singleton_cases sZ.heap cell j cj gj with gj0 | ⟨_, rfl⟩
            · exact hsecH.hlive_uniq j cj gj0 hsec hal
            · cases hsec
          hdead_wiped := fun j cj gj hsec hdead => by
            rcases list_getElem?_append_singleton_cases sZ.heap cell j cj gj with gj0 | ⟨_, rfl⟩
            · exact hsecH.hdead_wiped j cj gj0 hsec hdead
            · cases hsec
          hfields_pub := fun j cj gj hal hsh fv hfv => by
            rcases list_getElem?_append_singleton_cases sZ.heap cell j cj gj with gj0 | ⟨_, rfl⟩
            · exact valNonSecret_mono hmono (hsecH.hfields_pub j cj gj0 hal hsh fv hfv)
            · cases hfv
        }
        have hval_pub : ValNonSecret (sZ.heap ++ [cell]) (.ptr (.heap sS.heap.length)) := by
          refine ⟨trivial, fun a ha => ?_⟩
          rcases ha with ha | ha <;> cases ha
          exact ⟨cell, by rw [← hrel.hlen]; exact list_getElem?_append_singleton_last sZ.heap cell, rfl⟩
        obtain ⟨hf', henv'⟩ := bind_nonPromoted_preserves hlive_sub
          (frameSlotSim_heapMono hmono hf) (envSecretInv_heapMono henv hmono) hxpf hxb hbm
          (by simp [hrhsSec]; exact hval_pub)
        exact ⟨_, _, hsS_step, hsZ_step, hprogSec, rfl, hnextEq, hrel', hsecH',
          topS, topZ, remS, remZ, promoted, borrowedParams, live, Γ, resultTy, k0,
          hfrS, hfrZ, hfidLt, hf', henv', ⟨rfl, rfl, hlive_sub, hmodeK⟩,
          callStackSecretSim_heapMono hmono hcs⟩
      | copy src =>
        unfold checkSecretRhs at hrhsSec; simp only [Bool.and_eq_true, Bool.not_eq_true', beq_iff_eq] at hrhsSec
        have hsrc_np : varSetMem src promoted = false := by
          rcases hpromRhs with hpe | ⟨_, hp⟩
          · subst hpe; rfl
          · unfold checkPromotedRhs at hp; simp only [Bool.not_eq_true'] at hp; exact hp
        have hcodeS' : sS.code = .letBind x own ty (.copy src) (lowerCodeToStack promoted k0) := by
          rw [hcodeS]; simp only [lowerCodeToStack, hxpf, Bool.false_eq_true, ↓reduceIte]
        have hcodeZ' : sZ.code = .letBind x own ty (.copy src)
            (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := by
          rw [hcodeZ]; simp only [lowerCodeToSecretZeroize, hxpf, Bool.false_eq_true, ↓reduceIte]
        refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ'] at hr; cases hr), Or.inr (Or.inr ?_)⟩
        have hsS_step : step progS sS =
            match envLookup sS.env src with
            | some v =>
              match validateLocalVal sS.heap (topS :: remS) v with
              | .ok () => .next { sS with env := envBind sS.env x v, code := lowerCodeToStack promoted k0 }
              | .error e => .stuck e
            | none => .stuck .useAfterFree := by
          unfold step; rw [hcodeS']; simp only [hfrS]; rfl
        cases hlook : envLookup sS.env src with
        | none =>
          rw [hlook] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
        | some v =>
          rw [hlook] at hsS_step; dsimp only [] at hsS_step
          cases hvl : validateLocalVal sS.heap (topS :: remS) v with
          | error e =>
            rw [hvl] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
          | ok u =>
            cases u; rw [hvl] at hsS_step
            have hvlZ : validateLocalVal sZ.heap (topZ :: remZ) v = .ok () := by
              rw [validateLocalVal_secret_eq hrel hfrAligned v]; exact hvl
            have hsZ_step : step progZ sZ =
                .next { sZ with env := envBind sS.env x v,
                                code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
              unfold step; rw [hcodeZ']; dsimp only []; rw [henvEq, hlook, hfrZ]; dsimp only []; rw [hvlZ]
            have ⟨_, hcls⟩ := henv src v hlook
            simp only [hsrc_np, hrhsSec.1, Bool.false_eq_true, ↓reduceIte, ← hrhsSec.2] at hcls
            obtain ⟨hf', henv'⟩ := bind_nonPromoted_preserves hlive_sub hf henv hxpf hxb hbm hcls
            exact ⟨_, _, hsS_step, hsZ_step, hprogSec, rfl, hnextEq, hrel, hsecH,
              topS, topZ, remS, remZ, promoted, borrowedParams, live, Γ, resultTy, k0,
              hfrS, hfrZ, hfidLt, hf', henv', ⟨rfl, rfl, hlive_sub, hmodeK⟩, hcs⟩
      | binOp op l r =>
        unfold checkSecretRhs at hrhsSec; simp only [Bool.and_eq_true, Bool.not_eq_true'] at hrhsSec
        have hnotSec : isSecretType ty = false := hrhsSec.1.1.1.1
        have hcodeS' : sS.code = .letBind x own ty (.binOp op l r) (lowerCodeToStack promoted k0) := by
          rw [hcodeS]; simp only [lowerCodeToStack, hxpf, Bool.false_eq_true, ↓reduceIte]
        have hcodeZ' : sZ.code = .letBind x own ty (.binOp op l r)
            (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := by
          rw [hcodeZ]; simp only [lowerCodeToSecretZeroize, hxpf, Bool.false_eq_true, ↓reduceIte]
        refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ'] at hr; cases hr), Or.inr (Or.inr ?_)⟩
        have hsS_step : step progS sS =
            match evalArgRaw sS.env l, evalArgRaw sS.env r with
            | some (.scalar a), some (.scalar b) =>
              .next { sS with env := envBind sS.env x (.scalar (evalBinOp op a b)),
                              code := lowerCodeToStack promoted k0 }
            | _, _ => .stuck .useAfterFree := by
          unfold step; rw [hcodeS']; rfl
        cases hl : evalArgRaw sS.env l with
        | none => rw [hl] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
        | some vl =>
          rw [hl] at hsS_step
          cases vl with
          | ptr _ | erased | resetTok _ | uninit =>
            exact False.elim (hnotStuckS .useAfterFree hsS_step)
          | scalar a =>
            cases hr : evalArgRaw sS.env r with
            | none => rw [hr] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
            | some vr =>
              rw [hr] at hsS_step
              cases vr with
              | ptr _ | erased | resetTok _ | uninit =>
                exact False.elim (hnotStuckS .useAfterFree hsS_step)
              | scalar b =>
                have hsZ_step : step progZ sZ =
                    .next { sZ with env := envBind sS.env x (.scalar (evalBinOp op a b)),
                                    code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
                  unfold step; rw [hcodeZ']; dsimp only []; rw [henvEq, hl, hr]
                obtain ⟨hf', henv'⟩ := bind_nonPromoted_preserves hlive_sub hf henv hxpf hxb hbm
                  (by simp [hnotSec]; exact valNonSecret_scalar sZ.heap (evalBinOp op a b))
                exact ⟨_, _, hsS_step, hsZ_step, hprogSec, rfl, hnextEq, hrel, hsecH,
                  topS, topZ, remS, remZ, promoted, borrowedParams, live, Γ, resultTy, k0,
                  hfrS, hfrZ, hfidLt, hf', henv', ⟨rfl, rfl, hlive_sub, hmodeK⟩, hcs⟩
      | oproj slot src =>
        unfold checkSecretRhs at hrhsSec; simp only [Bool.and_eq_true, Bool.not_eq_true'] at hrhsSec
        have hnotSec : isSecretType ty = false := hrhsSec.1
        have hprom_ok : (!varSetMem src promoted || varSetMem src live) = true := by
          rcases hpromRhs with hpe | ⟨_, hp⟩
          · subst hpe; rfl
          · exact hp
        have hcodeS' : sS.code = .letBind x own ty (.oproj slot src) (lowerCodeToStack promoted k0) := by
          rw [hcodeS]; simp only [lowerCodeToStack, hxpf, Bool.false_eq_true, ↓reduceIte]
        have hcodeZ' : sZ.code = .letBind x own ty (.oproj slot src)
            (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := by
          rw [hcodeZ]; simp only [lowerCodeToSecretZeroize, hxpf, Bool.false_eq_true, ↓reduceIte]
        refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ'] at hr; cases hr), Or.inr (Or.inr ?_)⟩
        have hsS_step : step progS sS =
            match envLookup sS.env src with
            | none => .stuck .useAfterFree
            | some v =>
              match readLiveCell sS.heap (topS :: remS) v with
              | .error e => .stuck e
              | .ok cell =>
                match cell.fields[slot]? with
                | none => .stuck .useAfterFree
                | some .uninit => .stuck .useAfterFree
                | some fv =>
                  match validateLiveVal sS.heap (topS :: remS) fv with
                  | .error e => .stuck e
                  | .ok () => .next { sS with env := envBind sS.env x fv, code := lowerCodeToStack promoted k0 } := by
          unfold step; rw [hcodeS']; simp only [hfrS]; rfl
        cases hlook : envLookup sS.env src with
        | none => rw [hlook] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
        | some v =>
          rw [hlook] at hsS_step; dsimp only [] at hsS_step
          cases hrS : readLiveCell sS.heap (topS :: remS) v with
          | error e => rw [hrS] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
          | ok cS =>
            rw [hrS] at hsS_step; dsimp only [] at hsS_step
            obtain ⟨cZ, hrZ, _, _, hflds, _, hpub⟩ :=
              readLiveCell_payload_sim hrel hsecH hf henv hprom_ok hlook hrS
            cases hgf : cS.fields[slot]? with
            | none => rw [hgf] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
            | some fv =>
              rw [hgf] at hsS_step
              have hgfZ : cZ.fields[slot]? = some fv := by rw [hflds]; exact hgf
              cases fv with
              | uninit =>
                exact False.elim (hnotStuckS .useAfterFree hsS_step)
              | scalar fvN =>
                dsimp only [] at hsS_step
                cases hvl : validateLiveVal sS.heap (topS :: remS) (.scalar fvN) with
                | error e => rw [hvl] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
                | ok u =>
                  cases u; rw [hvl] at hsS_step
                  have hvlZ : validateLiveVal sZ.heap (topZ :: remZ) (.scalar fvN) = .ok () := by
                    rw [validateLiveVal_secret_eq hrel hfrAligned _]; exact hvl
                  have hsZ_step : step progZ sZ =
                      .next { sZ with env := envBind sS.env x (.scalar fvN),
                                      code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
                    unfold step; rw [hcodeZ']; dsimp only []; rw [henvEq, hlook, hfrZ]; dsimp only []
                    rw [hrZ]; dsimp only []; rw [hgfZ]; dsimp only []; rw [hvlZ]
                  obtain ⟨hf', henv'⟩ := bind_nonPromoted_preserves hlive_sub hf henv hxpf hxb hbm
                    (by simp [hnotSec]; exact hpub _ (sec_mem_of_getElem? hgfZ))
                  exact ⟨_, _, hsS_step, hsZ_step, hprogSec, rfl, hnextEq, hrel, hsecH,
                    topS, topZ, remS, remZ, promoted, borrowedParams, live, Γ, resultTy, k0,
                    hfrS, hfrZ, hfidLt, hf', henv', ⟨rfl, rfl, hlive_sub, hmodeK⟩, hcs⟩
              | ptr fvL =>
                dsimp only [] at hsS_step
                cases hvl : validateLiveVal sS.heap (topS :: remS) (.ptr fvL) with
                | error e => rw [hvl] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
                | ok u =>
                  cases u; rw [hvl] at hsS_step
                  have hvlZ : validateLiveVal sZ.heap (topZ :: remZ) (.ptr fvL) = .ok () := by
                    rw [validateLiveVal_secret_eq hrel hfrAligned _]; exact hvl
                  have hsZ_step : step progZ sZ =
                      .next { sZ with env := envBind sS.env x (.ptr fvL),
                                      code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
                    unfold step; rw [hcodeZ']; dsimp only []; rw [henvEq, hlook, hfrZ]; dsimp only []
                    rw [hrZ]; dsimp only []; rw [hgfZ]; dsimp only []; rw [hvlZ]
                  obtain ⟨hf', henv'⟩ := bind_nonPromoted_preserves hlive_sub hf henv hxpf hxb hbm
                    (by simp [hnotSec]; exact hpub _ (sec_mem_of_getElem? hgfZ))
                  exact ⟨_, _, hsS_step, hsZ_step, hprogSec, rfl, hnextEq, hrel, hsecH,
                    topS, topZ, remS, remZ, promoted, borrowedParams, live, Γ, resultTy, k0,
                    hfrS, hfrZ, hfidLt, hf', henv', ⟨rfl, rfl, hlive_sub, hmodeK⟩, hcs⟩
              | resetTok fvA =>
                dsimp only [] at hsS_step
                cases hvl : validateLiveVal sS.heap (topS :: remS) (.resetTok fvA) with
                | error e => rw [hvl] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
                | ok u =>
                  cases u; rw [hvl] at hsS_step
                  have hvlZ : validateLiveVal sZ.heap (topZ :: remZ) (.resetTok fvA) = .ok () := by
                    rw [validateLiveVal_secret_eq hrel hfrAligned _]; exact hvl
                  have hsZ_step : step progZ sZ =
                      .next { sZ with env := envBind sS.env x (.resetTok fvA),
                                      code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
                    unfold step; rw [hcodeZ']; dsimp only []; rw [henvEq, hlook, hfrZ]; dsimp only []
                    rw [hrZ]; dsimp only []; rw [hgfZ]; dsimp only []; rw [hvlZ]
                  obtain ⟨hf', henv'⟩ := bind_nonPromoted_preserves hlive_sub hf henv hxpf hxb hbm
                    (by simp [hnotSec]; exact hpub _ (sec_mem_of_getElem? hgfZ))
                  exact ⟨_, _, hsS_step, hsZ_step, hprogSec, rfl, hnextEq, hrel, hsecH,
                    topS, topZ, remS, remZ, promoted, borrowedParams, live, Γ, resultTy, k0,
                    hfrS, hfrZ, hfidLt, hf', henv', ⟨rfl, rfl, hlive_sub, hmodeK⟩, hcs⟩
              | erased =>
                dsimp only [] at hsS_step
                cases hvl : validateLiveVal sS.heap (topS :: remS) .erased with
                | error e => rw [hvl] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
                | ok u =>
                  cases u; rw [hvl] at hsS_step
                  have hvlZ : validateLiveVal sZ.heap (topZ :: remZ) .erased = .ok () := by
                    rw [validateLiveVal_secret_eq hrel hfrAligned _]; exact hvl
                  have hsZ_step : step progZ sZ =
                      .next { sZ with env := envBind sS.env x .erased,
                                      code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
                    unfold step; rw [hcodeZ']; dsimp only []; rw [henvEq, hlook, hfrZ]; dsimp only []
                    rw [hrZ]; dsimp only []; rw [hgfZ]; dsimp only []; rw [hvlZ]
                  obtain ⟨hf', henv'⟩ := bind_nonPromoted_preserves hlive_sub hf henv hxpf hxb hbm
                    (by simp [hnotSec]; exact hpub _ (sec_mem_of_getElem? hgfZ))
                  exact ⟨_, _, hsS_step, hsZ_step, hprogSec, rfl, hnextEq, hrel, hsecH,
                    topS, topZ, remS, remZ, promoted, borrowedParams, live, Γ, resultTy, k0,
                    hfrS, hfrZ, hfidLt, hf', henv', ⟨rfl, rfl, hlive_sub, hmodeK⟩, hcs⟩
      | sproj byteIdx src =>
        unfold checkSecretRhs at hrhsSec; simp only [Bool.not_eq_true'] at hrhsSec
        have hprom_ok : (!varSetMem src promoted || varSetMem src live) = true := by
          rcases hpromRhs with hpe | ⟨_, hp⟩
          · subst hpe; rfl
          · exact hp
        have hcodeS' : sS.code = .letBind x own ty (.sproj byteIdx src) (lowerCodeToStack promoted k0) := by
          rw [hcodeS]; simp only [lowerCodeToStack, hxpf, Bool.false_eq_true, ↓reduceIte]
        have hcodeZ' : sZ.code = .letBind x own ty (.sproj byteIdx src)
            (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := by
          rw [hcodeZ]; simp only [lowerCodeToSecretZeroize, hxpf, Bool.false_eq_true, ↓reduceIte]
        refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ'] at hr; cases hr), Or.inr (Or.inr ?_)⟩
        have hsS_step : step progS sS =
            match envLookup sS.env src with
            | none => .stuck .useAfterFree
            | some v =>
              match readLiveCell sS.heap (topS :: remS) v with
              | .error e => .stuck e
              | .ok cell =>
                match cell.bytes[byteIdx]? with
                | none => .stuck .useAfterFree
                | some b => .next { sS with env := envBind sS.env x (.scalar b.toNat),
                                            code := lowerCodeToStack promoted k0 } := by
          unfold step; rw [hcodeS']; simp only [hfrS]; rfl
        cases hlook : envLookup sS.env src with
        | none => rw [hlook] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
        | some v =>
          rw [hlook] at hsS_step; dsimp only [] at hsS_step
          cases hrS : readLiveCell sS.heap (topS :: remS) v with
          | error e => rw [hrS] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
          | ok cS =>
            rw [hrS] at hsS_step; dsimp only [] at hsS_step
            obtain ⟨cZ, hrZ, _, _, _, hbts, _⟩ :=
              readLiveCell_payload_sim hrel hsecH hf henv hprom_ok hlook hrS
            cases hgb : cS.bytes[byteIdx]? with
            | none => rw [hgb] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
            | some b =>
              rw [hgb] at hsS_step
              have hgbZ : cZ.bytes[byteIdx]? = some b := by rw [hbts]; exact hgb
              have hsZ_step : step progZ sZ =
                  .next { sZ with env := envBind sS.env x (.scalar b.toNat),
                                  code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
                unfold step; rw [hcodeZ']; dsimp only []; rw [henvEq, hlook, hfrZ]; dsimp only []
                rw [hrZ]; dsimp only []; rw [hgbZ]
              obtain ⟨hf', henv'⟩ := bind_nonPromoted_preserves hlive_sub hf henv hxpf hxb hbm
                (by simp [hrhsSec]; exact valNonSecret_scalar sZ.heap b.toNat)
              exact ⟨_, _, hsS_step, hsZ_step, hprogSec, rfl, hnextEq, hrel, hsecH,
                topS, topZ, remS, remZ, promoted, borrowedParams, live, Γ, resultTy, k0,
                hfrS, hfrZ, hfidLt, hf', henv', ⟨rfl, rfl, hlive_sub, hmodeK⟩, hcs⟩
      | isShared src =>
        unfold checkSecretRhs at hrhsSec; simp only [Bool.and_eq_true, Bool.not_eq_true'] at hrhsSec
        have hnotSec : isSecretType ty = false := hrhsSec.1.1
        have hprom_ok : (!varSetMem src promoted || varSetMem src live) = true := by
          rcases hpromRhs with hpe | ⟨_, hp⟩
          · subst hpe; rfl
          · unfold checkPromotedRhs at hp; simp [hp]
        have hcodeS' : sS.code = .letBind x own ty (.isShared src) (lowerCodeToStack promoted k0) := by
          rw [hcodeS]; simp only [lowerCodeToStack, hxpf, Bool.false_eq_true, ↓reduceIte]
        have hcodeZ' : sZ.code = .letBind x own ty (.isShared src)
            (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := by
          rw [hcodeZ]; simp only [lowerCodeToSecretZeroize, hxpf, Bool.false_eq_true, ↓reduceIte]
        refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ'] at hr; cases hr), Or.inr (Or.inr ?_)⟩
        have hsS_step : step progS sS =
            match envLookup sS.env src with
            | none => .stuck .useAfterFree
            | some v =>
              match readLiveCell sS.heap (topS :: remS) v with
              | .error e => .stuck e
              | .ok cell =>
                let sharedFlag : Nat := if cell.header == .heapRC 1 then 0 else 1
                .next { sS with env := envBind sS.env x (.scalar sharedFlag),
                                code := lowerCodeToStack promoted k0 } := by
          unfold step; rw [hcodeS']; simp only [hfrS]; rfl
        cases hlook : envLookup sS.env src with
        | none => rw [hlook] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
        | some v =>
          rw [hlook] at hsS_step; dsimp only [] at hsS_step
          cases hrS : readLiveCell sS.heap (topS :: remS) v with
          | error e => rw [hrS] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
          | ok cS =>
            rw [hrS] at hsS_step; dsimp only [] at hsS_step
            obtain ⟨cZ, hrZ, hhdr, _, _, _, _⟩ :=
              readLiveCell_payload_sim hrel hsecH hf henv hprom_ok hlook hrS
            have hsZ_step : step progZ sZ =
                .next { sZ with env := envBind sS.env x (.scalar (if cS.header == .heapRC 1 then 0 else 1)),
                                code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
              unfold step; rw [hcodeZ']; dsimp only []; rw [henvEq, hlook, hfrZ]; dsimp only []
              rw [hrZ]; dsimp only []; rw [hhdr]
            obtain ⟨hf', henv'⟩ := bind_nonPromoted_preserves hlive_sub hf henv hxpf hxb hbm
              (by simp [hnotSec]; exact valNonSecret_scalar sZ.heap (if cS.header == .heapRC 1 then 0 else 1))
            exact ⟨_, _, hsS_step, hsZ_step, hprogSec, rfl, hnextEq, hrel, hsecH,
              topS, topZ, remS, remZ, promoted, borrowedParams, live, Γ, resultTy, k0,
              hfrS, hfrZ, hfidLt, hf', henv', ⟨rfl, rfl, hlive_sub, hmodeK⟩, hcs⟩
      | reset nSlots src =>
        unfold checkSecretRhs at hrhsSec; simp only [Bool.and_eq_true, Bool.not_eq_true'] at hrhsSec
        rcases hrhsSec with ⟨⟨hnotSec, _⟩, hsrc_pub⟩
        have hcodeS' : sS.code = .letBind x own ty (.reset nSlots src) (lowerCodeToStack promoted k0) := by
          rw [hcodeS]; simp only [lowerCodeToStack, hxpf, Bool.false_eq_true, ↓reduceIte]
        have hcodeZ' : sZ.code = .letBind x own ty (.reset nSlots src)
            (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := by
          rw [hcodeZ]; simp only [lowerCodeToSecretZeroize, hxpf, Bool.false_eq_true, ↓reduceIte]
        refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ'] at hr; cases hr), Or.inr (Or.inr ?_)⟩
        have hsS_step : step progS sS =
            match envLookup sS.env src with
            | some (.ptr (.heap a)) =>
              match sS.heap[a]? with
              | none => .stuck .useAfterFree
              | some cell =>
                if !cell.alive || cell.isResetShell then .stuck .useAfterFree
                else if cell.header != .heapRC 1 then .stuck .aliasedMutation
                else
                  let shell : ObjCell := {
                    cell with fields := List.replicate cell.fields.length .uninit, isResetShell := true }
                  let hShell := sS.heap.set a shell
                  match decFieldVals hShell.length cell.fields hShell with
                  | .error e => .stuck e
                  | .ok hAfterKids =>
                    .next { sS with heap := hAfterKids, env := envBind sS.env x (.resetTok a),
                                    code := lowerCodeToStack promoted k0 }
            | some (.ptr (.stack _ _)) => .stuck .danglingStackEscape
            | _ => .stuck .useAfterFree := by
          unfold step; rw [hcodeS']; rfl
        cases hlook : envLookup sS.env src with
        | none => rw [hlook] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
        | some v =>
          rw [hlook] at hsS_step
          cases v with
          | scalar _ | erased | resetTok _ | uninit =>
            exact False.elim (hnotStuckS .useAfterFree hsS_step)
          | ptr l =>
            cases l with
            | stack _ _ => exact False.elim (hnotStuckS .danglingStackEscape hsS_step)
            | heap a =>
              dsimp only [] at hsS_step
              cases gS : sS.heap[a]? with
              | none => rw [gS] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
              | some cS =>
                rw [gS] at hsS_step; dsimp only [] at hsS_step
                by_cases hbad : (!cS.alive || cS.isResetShell) = true
                · rw [hbad] at hsS_step; simp only [↓reduceIte] at hsS_step
                  exact False.elim (hnotStuckS .useAfterFree hsS_step)
                have halS : cS.alive = true := by cases h1 : cS.alive <;> simp_all
                have hshS : cS.isResetShell = false := by cases h2 : cS.isResetShell <;> simp_all
                have hnotS : (!cS.alive || cS.isResetShell) = false := by simp [halS, hshS]
                rw [hnotS] at hsS_step
                simp only [Bool.false_eq_true, ↓reduceIte] at hsS_step
                by_cases hhdr : (cS.header != HeaderKind.heapRC 1) = true
                · rw [hhdr] at hsS_step; simp only [↓reduceIte] at hsS_step
                  exact False.elim (hnotStuckS .aliasedMutation hsS_step)
                have hhdrF : (cS.header != HeaderKind.heapRC 1) = false := Bool.eq_false_iff.mpr hhdr
                rw [hhdrF] at hsS_step; simp only [Bool.false_eq_true, ↓reduceIte] at hsS_step
                let shellS : ObjCell := {
                  cS with fields := List.replicate cS.fields.length .uninit, isResetShell := true }
                cases hdS : decFieldVals (sS.heap.set a shellS).length cS.fields (sS.heap.set a shellS) with
                | error e =>
                  rw [hdS] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
                | ok hAfterS =>
                  rw [hdS] at hsS_step
                  obtain ⟨cZ, gZ, hr⟩ := heapSecretRel_get_some hrel gS
                  have halZ : cZ.alive = true := hr.halive.trans halS
                  have hshZ : cZ.isResetShell = false := hr.hshell.trans hshS
                  have hcZ_pub : cZ.secret = false :=
                    envSecretInv_nonSecret_heapAddr henv hsrc_pub hlook (Or.inl rfl) cZ gZ
                  let shellZ : ObjCell := {
                    cZ with fields := List.replicate cZ.fields.length .uninit, isResetShell := true }
                  have hrel1 : HeapSecretRel (sS.heap.set a shellS) (sZ.heap.set a shellZ) :=
                    heapSecretRel_set hrel gS gZ
                      ⟨hr.hcS_noSec, hr.halive, hr.hheader, hr.hkind, hr.htag, rfl,
                       (fun _ h => by cases h), (fun _ h => by cases h)⟩
                  have hmono1 := heapSecretMono_set gZ (c' := shellZ) rfl
                  have hsecH1 : SecretHeapInv (sZ.heap.set a shellZ) := {
                    hlive_uniq := fun j cj gj hsec hal => by
                      rcases list_getElem?_set_cases sZ.heap a j shellZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
                      · dsimp only [shellZ] at hsec; rw [hcZ_pub] at hsec; cases hsec
                      · exact hsecH.hlive_uniq j cj gj0 hsec hal
                    hdead_wiped := fun j cj gj hsec hdead => by
                      rcases list_getElem?_set_cases sZ.heap a j shellZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
                      · dsimp only [shellZ] at hsec; rw [hcZ_pub] at hsec; cases hsec
                      · exact hsecH.hdead_wiped j cj gj0 hsec hdead
                    hfields_pub := fun j cj gj hal hsh fv hfv => by
                      rcases list_getElem?_set_cases sZ.heap a j shellZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
                      · cases hsh
                      · exact valNonSecret_mono hmono1 (hsecH.hfields_pub j cj gj0 hal hsh fv hfv)
                  }
                  have hflds_eq := hr.hfields halS hshS
                  have hkids_pub : ∀ fv ∈ cS.fields, ValNonSecret (sZ.heap.set a shellZ) fv := by
                    intro fv hfv; rw [← hflds_eq] at hfv
                    exact valNonSecret_mono hmono1 (hsecH.hfields_pub a cZ gZ halZ hshZ fv hfv)
                  obtain ⟨hAfterZ, hdZ, hrelOut, hsecOut, hmono2⟩ :=
                    decFieldVals_nonSecret_sim hrel1 hsecH1 hkids_pub hdS
                  have hmono := heapSecretMono_trans hmono1 hmono2
                  have hsZ_step : step progZ sZ =
                      .next { sZ with heap := hAfterZ, env := envBind sS.env x (.resetTok a),
                                      code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
                    unfold step; rw [hcodeZ']; dsimp only []; rw [henvEq, hlook]; dsimp only []
                    rw [gZ]; dsimp only []
                    have hnotZ : (!cZ.alive || cZ.isResetShell) = false := by simp [halZ, hshZ]
                    have hhdrZ : (cZ.header != HeaderKind.heapRC 1) = false := by
                      rw [hr.hheader]; exact hhdrF
                    rw [hnotZ, hhdrZ]; simp only [Bool.false_eq_true, ↓reduceIte]
                    change (match decFieldVals (sZ.heap.set a shellZ).length cZ.fields (sZ.heap.set a shellZ) with
                      | .error e => StepOutcome.stuck e | .ok h => _) = _
                    rw [hrel1.hlen, hflds_eq, hdZ]
                  have htok_pub : ValNonSecret hAfterZ (.resetTok a) := by
                    refine ⟨trivial, fun a' ha' => ?_⟩
                    rcases ha' with ha' | ha' <;> cases ha'
                    obtain ⟨cOut, gOut, hsOut⟩ := hmono a cZ gZ
                    exact ⟨cOut, gOut, hsOut.trans hcZ_pub⟩
                  obtain ⟨hf', henv'⟩ := bind_nonPromoted_preserves hlive_sub
                    (frameSlotSim_heapMono hmono hf) (envSecretInv_heapMono henv hmono) hxpf hxb hbm
                    (by simp [hnotSec]; exact htok_pub)
                  exact ⟨_, _, hsS_step, hsZ_step, hprogSec, rfl, hnextEq, hrelOut, hsecOut,
                    topS, topZ, remS, remZ, promoted, borrowedParams, live, Γ, resultTy, k0,
                    hfrS, hfrZ, hfidLt, hf', henv', ⟨rfl, rfl, hlive_sub, hmodeK⟩,
                    callStackSecretSim_heapMono hmono hcs⟩
      | reuse tok tag args scalarBytes =>
        unfold checkSecretRhs at hrhsSec; simp only [Bool.and_eq_true, Bool.not_eq_true'] at hrhsSec
        rcases hrhsSec with ⟨⟨⟨⟨hnotSec, _⟩, htok_pub⟩, hargs_nb⟩, hargs_ns⟩
        have hargs_np : argsNotInSet promoted args = true := by
          rcases hpromRhs with hpe | ⟨_, hp⟩
          · subst hpe; exact argsNotInSet_nil args
          · unfold checkPromotedRhs at hp; simp only [Bool.and_eq_true] at hp; exact hp.2
        have hcodeS' : sS.code = .letBind x own ty (.reuse tok tag args scalarBytes)
            (lowerCodeToStack promoted k0) := by
          rw [hcodeS]; simp only [lowerCodeToStack, hxpf, Bool.false_eq_true, ↓reduceIte]
        have hcodeZ' : sZ.code = .letBind x own ty (.reuse tok tag args scalarBytes)
            (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := by
          rw [hcodeZ]; simp only [lowerCodeToSecretZeroize, hxpf, Bool.false_eq_true, ↓reduceIte]
        refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ'] at hr; cases hr), Or.inr (Or.inr ?_)⟩
        have hsS_step : step progS sS =
            match envLookup sS.env tok, evalArgsRaw sS.env args with
            | some (.resetTok a), some argVals =>
              match sS.heap[a]? with
              | none => .stuck .useAfterFree
              | some cell =>
                if !cell.alive || !cell.isResetShell then .stuck .useAfterFree
                else if cell.header != .heapRC 1 then .stuck .aliasedMutation
                else
                  match validateHeapStoredVals sS.heap argVals with
                  | .error e => .stuck e
                  | .ok () =>
                    let reused : ObjCell := {
                      cell with tag := tag, fields := argVals, bytes := scalarBytes, isResetShell := false }
                    .next { sS with heap := sS.heap.set a reused, env := envBind sS.env x (.ptr (.heap a)),
                                    code := lowerCodeToStack promoted k0 }
            | _, _ => .stuck .useAfterFree := by
          unfold step; rw [hcodeS']; rfl
        cases hlook : envLookup sS.env tok with
        | none => rw [hlook] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
        | some vTok =>
          rw [hlook] at hsS_step
          cases vTok with
          | scalar _ | ptr _ | erased | uninit =>
            exact False.elim (hnotStuckS .useAfterFree hsS_step)
          | resetTok a =>
            cases hev : evalArgsRaw sS.env args with
            | none => rw [hev] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
            | some argVals =>
              rw [hev] at hsS_step; dsimp only [] at hsS_step
              cases gS : sS.heap[a]? with
              | none => rw [gS] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
              | some cS =>
                rw [gS] at hsS_step; dsimp only [] at hsS_step
                by_cases hbad : (!cS.alive || !cS.isResetShell) = true
                · rw [hbad] at hsS_step; simp only [↓reduceIte] at hsS_step
                  exact False.elim (hnotStuckS .useAfterFree hsS_step)
                have halS : cS.alive = true := by cases h1 : cS.alive <;> simp_all
                have hshS : cS.isResetShell = true := by cases h2 : cS.isResetShell <;> simp_all
                have hnotS : (!cS.alive || !cS.isResetShell) = false := by simp [halS, hshS]
                rw [hnotS] at hsS_step; simp only [Bool.false_eq_true, ↓reduceIte] at hsS_step
                by_cases hhdr : (cS.header != HeaderKind.heapRC 1) = true
                · rw [hhdr] at hsS_step; simp only [↓reduceIte] at hsS_step
                  exact False.elim (hnotStuckS .aliasedMutation hsS_step)
                have hhdrF : (cS.header != HeaderKind.heapRC 1) = false := Bool.eq_false_iff.mpr hhdr
                rw [hhdrF] at hsS_step; simp only [Bool.false_eq_true, ↓reduceIte] at hsS_step
                cases hvh : validateHeapStoredVals sS.heap argVals with
                | error e => rw [hvh] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
                | ok u =>
                  cases u; rw [hvh] at hsS_step
                  obtain ⟨cZ, gZ, hr⟩ := heapSecretRel_get_some hrel gS
                  have halZ : cZ.alive = true := hr.halive.trans halS
                  have hshZ : cZ.isResetShell = true := hr.hshell.trans hshS
                  have hcZ_pub : cZ.secret = false :=
                    envSecretInv_nonSecret_heapAddr henv htok_pub hlook (Or.inr rfl) cZ gZ
                  have hvhZ : validateHeapStoredVals sZ.heap argVals = .ok () := by
                    rw [validateHeapStoredVals_secret_eq hrel argVals]; exact hvh
                  let reusedS : ObjCell := {
                    cS with tag := tag, fields := argVals, bytes := scalarBytes, isResetShell := false }
                  let reusedZ : ObjCell := {
                    cZ with tag := tag, fields := argVals, bytes := scalarBytes, isResetShell := false }
                  have hsZ_step : step progZ sZ =
                      .next { sZ with heap := sZ.heap.set a reusedZ,
                                      env := envBind sS.env x (.ptr (.heap a)),
                                      code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
                    unfold step; rw [hcodeZ']; dsimp only []; rw [henvEq, hlook, hev]; dsimp only []
                    rw [gZ]; dsimp only []
                    have hnotZ : (!cZ.alive || !cZ.isResetShell) = false := by simp [halZ, hshZ]
                    have hhdrZ : (cZ.header != HeaderKind.heapRC 1) = false := by
                      rw [hr.hheader]; exact hhdrF
                    rw [hnotZ, hhdrZ]; simp only [Bool.false_eq_true, ↓reduceIte]
                    rw [hvhZ]
                  have hrel' : HeapSecretRel (sS.heap.set a reusedS) (sZ.heap.set a reusedZ) :=
                    heapSecretRel_set hrel gS gZ
                      ⟨hr.hcS_noSec, hr.halive, hr.hheader, hr.hkind, rfl, rfl,
                       (fun _ _ => rfl), (fun _ _ => rfl)⟩
                  have hmono := heapSecretMono_set gZ (c' := reusedZ) rfl
                  have hargs_pub := evalArgsRaw_valNonSecret henv hargs_np hargs_nb hargs_ns hev
                  have hsecH' : SecretHeapInv (sZ.heap.set a reusedZ) := {
                    hlive_uniq := fun j cj gj hsec hal => by
                      rcases list_getElem?_set_cases sZ.heap a j reusedZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
                      · dsimp only [reusedZ] at hsec; rw [hcZ_pub] at hsec; cases hsec
                      · exact hsecH.hlive_uniq j cj gj0 hsec hal
                    hdead_wiped := fun j cj gj hsec hdead => by
                      rcases list_getElem?_set_cases sZ.heap a j reusedZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
                      · dsimp only [reusedZ] at hsec; rw [hcZ_pub] at hsec; cases hsec
                      · exact hsecH.hdead_wiped j cj gj0 hsec hdead
                    hfields_pub := fun j cj gj hal hsh fv hfv => by
                      rcases list_getElem?_set_cases sZ.heap a j reusedZ cZ cj gZ gj with ⟨_, rfl⟩ | ⟨_, gj0⟩
                      · exact valNonSecret_mono hmono (hargs_pub fv hfv)
                      · exact valNonSecret_mono hmono (hsecH.hfields_pub j cj gj0 hal hsh fv hfv)
                  }
                  have hptr_pub : ValNonSecret (sZ.heap.set a reusedZ) (.ptr (.heap a)) := by
                    refine ⟨trivial, fun a' ha' => ?_⟩
                    rcases ha' with ha' | ha' <;> cases ha'
                    exact ⟨reusedZ, list_getElem?_set_same sZ.heap a reusedZ cZ gZ, hcZ_pub⟩
                  obtain ⟨hf', henv'⟩ := bind_nonPromoted_preserves hlive_sub
                    (frameSlotSim_heapMono hmono hf) (envSecretInv_heapMono henv hmono) hxpf hxb hbm
                    (by simp [hnotSec]; exact hptr_pub)
                  exact ⟨_, _, hsS_step, hsZ_step, hprogSec, rfl, hnextEq, hrel', hsecH',
                    topS, topZ, remS, remZ, promoted, borrowedParams, live, Γ, resultTy, k0,
                    hfrS, hfrZ, hfidLt, hf', henv', ⟨rfl, rfl, hlive_sub, hmodeK⟩,
                    callStackSecretSim_heapMono hmono hcs⟩
      | pap fnName args =>
        unfold checkSecretRhs at hrhsSec; simp only [Bool.and_eq_true, Bool.not_eq_true'] at hrhsSec
        rcases hrhsSec with ⟨⟨hnotSec, hargs_nb⟩, hargs_ns⟩
        have hargs_np : argsNotInSet promoted args = true := by
          rcases hpromRhs with hpe | ⟨_, hp⟩
          · subst hpe; exact argsNotInSet_nil args
          · exact hp
        have hcodeS' : sS.code = .letBind x own ty (.pap fnName args) (lowerCodeToStack promoted k0) := by
          rw [hcodeS]; simp only [lowerCodeToStack, hxpf, Bool.false_eq_true, ↓reduceIte]
        have hcodeZ' : sZ.code = .letBind x own ty (.pap fnName args)
            (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := by
          rw [hcodeZ]; simp only [lowerCodeToSecretZeroize, hxpf, Bool.false_eq_true, ↓reduceIte]
        refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ'] at hr; cases hr), Or.inr (Or.inr ?_)⟩
        have hsS_step : step progS sS =
            match evalArgsRaw sS.env args with
            | none => .stuck .useAfterFree
            | some argVals =>
              match validateHeapStoredVals sS.heap argVals with
              | .error e => .stuck e
              | .ok () =>
                let cell : ObjCell := {
                  alive := true, header := .heapRC 1, kind := .closure fnName, tag := 0,
                  fields := argVals, bytes := [], secret := false, isResetShell := false }
                .next { sS with heap := sS.heap ++ [cell],
                                env := envBind sS.env x (.ptr (.heap sS.heap.length)),
                                code := lowerCodeToStack promoted k0 } := by
          unfold step; rw [hcodeS']; rfl
        cases hev : evalArgsRaw sS.env args with
        | none => rw [hev] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
        | some argVals =>
          rw [hev] at hsS_step; dsimp only [] at hsS_step
          cases hvh : validateHeapStoredVals sS.heap argVals with
          | error e => rw [hvh] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
          | ok u =>
            cases u; rw [hvh] at hsS_step
            have hvhZ : validateHeapStoredVals sZ.heap argVals = .ok () := by
              rw [validateHeapStoredVals_secret_eq hrel argVals]; exact hvh
            let cell : ObjCell := {
              alive := true, header := .heapRC 1, kind := .closure fnName, tag := 0,
              fields := argVals, bytes := [], secret := false, isResetShell := false }
            have hsZ_step : step progZ sZ =
                .next { sZ with heap := sZ.heap ++ [cell],
                                env := envBind sS.env x (.ptr (.heap sS.heap.length)),
                                code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
              unfold step; rw [hcodeZ']; dsimp only []; rw [henvEq, hev]; dsimp only []
              rw [hvhZ]; dsimp only []; rw [hrel.hlen]
            have hrel' : HeapSecretRel (sS.heap ++ [cell]) (sZ.heap ++ [cell]) :=
              heapSecretRel_append hrel ⟨rfl, rfl, rfl, rfl, rfl, rfl, (fun _ _ => rfl), (fun _ _ => rfl)⟩
            have hmono := heapSecretMono_append sZ.heap cell
            have hargs_pub := evalArgsRaw_valNonSecret henv hargs_np hargs_nb hargs_ns hev
            have hsecH' : SecretHeapInv (sZ.heap ++ [cell]) := {
              hlive_uniq := fun j cj gj hsec hal => by
                rcases list_getElem?_append_singleton_cases sZ.heap cell j cj gj with gj0 | ⟨_, rfl⟩
                · exact hsecH.hlive_uniq j cj gj0 hsec hal
                · cases hsec
              hdead_wiped := fun j cj gj hsec hdead => by
                rcases list_getElem?_append_singleton_cases sZ.heap cell j cj gj with gj0 | ⟨_, rfl⟩
                · exact hsecH.hdead_wiped j cj gj0 hsec hdead
                · cases hsec
              hfields_pub := fun j cj gj hal hsh fv hfv => by
                rcases list_getElem?_append_singleton_cases sZ.heap cell j cj gj with gj0 | ⟨_, rfl⟩
                · exact valNonSecret_mono hmono (hsecH.hfields_pub j cj gj0 hal hsh fv hfv)
                · exact valNonSecret_mono hmono (hargs_pub fv hfv)
            }
            have hptr_pub : ValNonSecret (sZ.heap ++ [cell]) (.ptr (.heap sS.heap.length)) := by
              refine ⟨trivial, fun a ha => ?_⟩
              rcases ha with ha | ha <;> cases ha
              exact ⟨cell, by rw [← hrel.hlen]; exact list_getElem?_append_singleton_last sZ.heap cell, rfl⟩
            obtain ⟨hf', henv'⟩ := bind_nonPromoted_preserves hlive_sub
              (frameSlotSim_heapMono hmono hf) (envSecretInv_heapMono henv hmono) hxpf hxb hbm
              (by simp [hnotSec]; exact hptr_pub)
            exact ⟨_, _, hsS_step, hsZ_step, hprogSec, rfl, hnextEq, hrel', hsecH',
              topS, topZ, remS, remZ, promoted, borrowedParams, live, Γ, resultTy, k0,
              hfrS, hfrZ, hfidLt, hf', henv', ⟨rfl, rfl, hlive_sub, hmodeK⟩,
              callStackSecretSim_heapMono hmono hcs⟩
      | allocCtor tag args scalarBytes sec =>
        cases sec with
        | true => simp [checkSecretRhs] at hrhsSec
        | false =>
          unfold checkSecretRhs at hrhsSec; simp only [Bool.and_eq_true] at hrhsSec
          rcases hrhsSec with ⟨⟨hargs_nb, hargs_ns⟩, hsecLayout⟩
          have hargs_np : argsNotInSet promoted args = true := by
            rcases hpromRhs with hpe | ⟨_, hp⟩
            · subst hpe; exact argsNotInSet_nil args
            · exact hp
          have hcodeS' : sS.code = .letBind x own ty (.allocCtor tag args scalarBytes false)
              (lowerCodeToStack promoted k0) := by
            rw [hcodeS]; simp only [lowerCodeToStack, hxpf, Bool.false_eq_true, ↓reduceIte]
          have hcodeZ' : sZ.code = .letBind x own ty (.allocCtor tag args scalarBytes (isSecretType ty))
              (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := by
            rw [hcodeZ]; simp only [lowerCodeToSecretZeroize, hxpf, Bool.false_eq_true, ↓reduceIte]
          refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ'] at hr; cases hr), Or.inr (Or.inr ?_)⟩
          have hsS_step : step progS sS =
              match evalArgsRaw sS.env args with
              | none => .stuck .useAfterFree
              | some argVals =>
                match validateHeapStoredVals sS.heap argVals with
                | .error e => .stuck e
                | .ok () =>
                  let cS : ObjCell := {
                    alive := true, header := .heapRC 1, kind := .ctor, tag := tag,
                    fields := argVals, bytes := scalarBytes, secret := false, isResetShell := false }
                  .next { sS with heap := sS.heap ++ [cS],
                                  env := envBind sS.env x (.ptr (.heap sS.heap.length)),
                                  code := lowerCodeToStack promoted k0 } := by
            unfold step; rw [hcodeS']; rfl
          cases hev : evalArgsRaw sS.env args with
          | none => rw [hev] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
          | some argVals =>
            rw [hev] at hsS_step; dsimp only [] at hsS_step
            cases hvh : validateHeapStoredVals sS.heap argVals with
            | error e => rw [hvh] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
            | ok u =>
              cases u; rw [hvh] at hsS_step
              have hvhZ : validateHeapStoredVals sZ.heap argVals = .ok () := by
                rw [validateHeapStoredVals_secret_eq hrel argVals]; exact hvh
              let cS : ObjCell := {
                alive := true, header := .heapRC 1, kind := .ctor, tag := tag,
                fields := argVals, bytes := scalarBytes, secret := false, isResetShell := false }
              let cZ : ObjCell := {
                alive := true, header := .heapRC 1, kind := .ctor, tag := tag,
                fields := argVals, bytes := scalarBytes, secret := isSecretType ty, isResetShell := false }
              have hsZ_step : step progZ sZ =
                  .next { sZ with heap := sZ.heap ++ [cZ],
                                  env := envBind sS.env x (.ptr (.heap sS.heap.length)),
                                  code := lowerCodeToSecretZeroize isSecretType Γ promoted k0 } := by
                unfold step; rw [hcodeZ']; dsimp only []; rw [henvEq, hev]; dsimp only []
                rw [hvhZ]; dsimp only []; rw [hrel.hlen]
              have hrel' : HeapSecretRel (sS.heap ++ [cS]) (sZ.heap ++ [cZ]) :=
                heapSecretRel_append hrel ⟨rfl, rfl, rfl, rfl, rfl, rfl, (fun _ _ => rfl), (fun _ _ => rfl)⟩
              have hmono := heapSecretMono_append sZ.heap cZ
              have hargs_pub := evalArgsRaw_valNonSecret henv hargs_np hargs_nb hargs_ns hev
              have hsec_empty_flds : isSecretType ty = true → argVals = [] := by
                intro hst
                simp only [hst, ↓reduceIte] at hsecLayout
                cases ty with
                | scalar => cases hsecLayout
                | obj tname =>
                  dsimp only [] at hsecLayout
                  cases hlay : lookupLayout layouts tname with
                  | none => rw [hlay] at hsecLayout; cases hsecLayout
                  | some lay =>
                    rw [hlay] at hsecLayout; simp only [Bool.and_eq_true] at hsecLayout
                    cases args with
                    | nil => simp only [evalArgsRaw, Option.some.injEq] at hev; exact hev.symm
                    | cons _ _ => simp [List.isEmpty] at hsecLayout
              have hsecH' : SecretHeapInv (sZ.heap ++ [cZ]) := {
                hlive_uniq := fun j cj gj hsec hal => by
                  rcases list_getElem?_append_singleton_cases sZ.heap cZ j cj gj with gj0 | ⟨_, rfl⟩
                  · exact hsecH.hlive_uniq j cj gj0 hsec hal
                  · exact ⟨rfl, rfl, hsec_empty_flds hsec⟩
                hdead_wiped := fun j cj gj hsec hdead => by
                  rcases list_getElem?_append_singleton_cases sZ.heap cZ j cj gj with gj0 | ⟨_, rfl⟩
                  · exact hsecH.hdead_wiped j cj gj0 hsec hdead
                  · cases hdead
                hfields_pub := fun j cj gj hal hsh fv hfv => by
                  rcases list_getElem?_append_singleton_cases sZ.heap cZ j cj gj with gj0 | ⟨_, rfl⟩
                  · exact valNonSecret_mono hmono (hsecH.hfields_pub j cj gj0 hal hsh fv hfv)
                  · exact valNonSecret_mono hmono (hargs_pub fv hfv)
              }
              have gZ_last : (sZ.heap ++ [cZ])[sS.heap.length]? = some cZ := by
                rw [← hrel.hlen]; exact list_getElem?_append_singleton_last sZ.heap cZ
              have hval_alloc : if isSecretType ty then
                  ∃ a cZ0, Val.ptr (.heap sS.heap.length) = .ptr (.heap a) ∧
                    (sZ.heap ++ [cZ])[a]? = some cZ0 ∧ cZ0.secret = true
                else ValNonSecret (sZ.heap ++ [cZ]) (.ptr (.heap sS.heap.length)) := by
                by_cases hst : isSecretType ty = true
                · simp only [hst, ↓reduceIte]
                  exact ⟨sS.heap.length, cZ, rfl, gZ_last, hst⟩
                · have hstf : isSecretType ty = false := Bool.eq_false_iff.mpr hst
                  simp only [hstf, Bool.false_eq_true, ↓reduceIte]
                  refine ⟨trivial, fun a ha => ?_⟩
                  rcases ha with ha | ha <;> cases ha
                  exact ⟨cZ, gZ_last, hstf⟩
              obtain ⟨hf', henv'⟩ := bind_nonPromoted_preserves hlive_sub
                (frameSlotSim_heapMono hmono hf) (envSecretInv_heapMono henv hmono) hxpf hxb hbm
                hval_alloc
              exact ⟨_, _, hsS_step, hsZ_step, hprogSec, rfl, hnextEq, hrel', hsecH',
                topS, topZ, remS, remZ, promoted, borrowedParams, live, Γ, resultTy, k0,
                hfrS, hfrZ, hfidLt, hf', henv', ⟨rfl, rfl, hlive_sub, hmodeK⟩,
                callStackSecretSim_heapMono hmono hcs⟩
      | call fnName args =>
        unfold checkSecretRhs at hrhsSec; dsimp only [] at hrhsSec
        cases hfind : findFn prog fnName with
        | none => rw [hfind] at hrhsSec; cases hrhsSec
        | some callee =>
          rw [hfind] at hrhsSec
          simp only [Bool.and_eq_true, beq_iff_eq] at hrhsSec
          rcases hrhsSec with ⟨hty_cal_eq, hmatchCall⟩
          have hcal_mem : callee ∈ prog := findFn_mem_prog hfind
          have hcal_sec : checkSecretFn isSecretType layouts prog callee = true := by
            unfold checkSecretProg at hprogSec; simp only [Bool.and_eq_true, List.all_eq_true] at hprogSec
            exact hprogSec.2 callee hcal_mem
          unfold checkSecretFn at hcal_sec; dsimp only [] at hcal_sec
          simp only [Bool.and_eq_true, List.all_eq_true] at hcal_sec
          rcases hcal_sec with ⟨⟨⟨⟨hndCal, _⟩, hpsCal⟩, _⟩, hchkCalBody⟩
          have hcodeS' : sS.code = .letBind x own ty (.call fnName args) (lowerCodeToStack promoted k0) := by
            rw [hcodeS]; simp only [lowerCodeToStack, hxpf, Bool.false_eq_true, ↓reduceIte]
          have hcodeZ' : sZ.code = .letBind x own ty (.call fnName args)
              (lowerCodeToSecretZeroize isSecretType Γ promoted k0) := by
            rw [hcodeZ]; simp only [lowerCodeToSecretZeroize, hxpf, Bool.false_eq_true, ↓reduceIte]
          refine ⟨(fun _ _ _ hr _ => by rw [hcodeZ'] at hr; cases hr), Or.inr (Or.inr ?_)⟩
          have hfindS : findFn progS fnName = some (lowerFnToStack layouts prog callee allowRecursive) := by
            have h := findFn_lowerProgToStack layouts prog allowRecursive prog fnName
            rw [hfind] at h; exact h
          have hfindZ : findFn progZ fnName =
              some (lowerFnToSecretZeroize isSecretType layouts prog callee allowRecursive) := by
            have h := findFn_lowerProgToSecretZeroize isSecretType layouts prog allowRecursive prog fnName
            rw [hfind] at h; exact h
          obtain ⟨hcalS_params, hcalS_body⟩ :=
            sec_lowerFnToStack_params_body layouts prog callee allowRecursive
          let promCal := discoverStackLocals layouts prog callee allowRecursive
          let ΓCal := initFnTypeEnv callee
          let bpCal := fnBorrowedParams callee
          have hsS_step : step progS sS =
              match evalArgsRaw sS.env args with
              | some argVals =>
                match checkCalleeEntryParams sS.heap (topS :: remS) callee.params argVals with
                | .error e => .stuck e
                | .ok () =>
                  match bindParams callee.params argVals (some []) with
                  | none => .stuck .useAfterFree
                  | some calleeEnv =>
                    let contS : CallCont := {
                      retVar := x, callerEnv := sS.env, callerJpEnv := sS.jpEnv,
                      callerFrameDepth := (topS :: remS).length,
                      contCode := lowerCodeToStack promoted k0 }
                    let cTop : StackFrame := { frameId := sS.nextFrameId, slots := [] }
                    .next {
                      sS with
                      stackFrames := cTop :: topS :: remS, env := calleeEnv, jpEnv := [],
                      code := lowerCodeToStack promCal callee.body,
                      callStack := contS :: sS.callStack, nextFrameId := sS.nextFrameId + 1 }
              | none => .stuck .useAfterFree := by
            unfold step; rw [hcodeS']; simp only [hfindS, hfrS]
            cases evalArgsRaw sS.env args with
            | none => rfl
            | some _ => simp only [hcalS_params, hcalS_body, promCal]; rfl
          cases hev : evalArgsRaw sS.env args with
          | none => rw [hev] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
          | some argVals =>
            rw [hev] at hsS_step; dsimp only [] at hsS_step
            cases hce : checkCalleeEntryParams sS.heap (topS :: remS) callee.params argVals with
            | error e => rw [hce] at hsS_step; exact False.elim (hnotStuckS e hsS_step)
            | ok u =>
              cases u; rw [hce] at hsS_step; dsimp only [] at hsS_step
              cases hbp : bindParams callee.params argVals (some []) with
              | none => rw [hbp] at hsS_step; exact False.elim (hnotStuckS .useAfterFree hsS_step)
              | some calleeEnv =>
                rw [hbp] at hsS_step
                have hceZ : checkCalleeEntryParams sZ.heap (topZ :: remZ) callee.params argVals = .ok () := by
                  rw [checkCalleeEntryParams_secret_eq hrel hfrAligned callee.params argVals]; exact hce
                let contS : CallCont := {
                  retVar := x, callerEnv := sS.env, callerJpEnv := sS.jpEnv,
                  callerFrameDepth := (topS :: remS).length,
                  contCode := lowerCodeToStack promoted k0 }
                let contZ : CallCont := {
                  retVar := x, callerEnv := sZ.env, callerJpEnv := sZ.jpEnv,
                  callerFrameDepth := (topZ :: remZ).length,
                  contCode := lowerCodeToSecretZeroize isSecretType Γ promoted k0 }
                let cTop : StackFrame := { frameId := sS.nextFrameId, slots := [] }
                have hsZ_step : step progZ sZ =
                    .next {
                      sZ with
                      stackFrames := cTop :: topZ :: remZ, env := calleeEnv, jpEnv := [],
                      code := lowerCodeToSecretZeroize isSecretType ΓCal promCal callee.body,
                      callStack := contZ :: sZ.callStack, nextFrameId := sS.nextFrameId + 1 } := by
                  unfold step; rw [hcodeZ']; dsimp only []
                  rw [hfindZ, henvEq, hev, hfrZ]; dsimp only [lowerFnToSecretZeroize]
                  rw [hceZ]; dsimp only []; rw [hbp]; dsimp only []
                  simp [contZ, cTop, henvEq, hnextEq, ΓCal, promCal]
                have hargProm : ∀ (i : Nat) (p : Param) (a : Arg),
                    callee.params[i]? = some p → args[i]? = some a →
                    ((p.own == .borrowed) = false → argNotInSet promoted a = true) ∧
                    (∀ v, a = .var v → varSetMem v promoted = true → varSetMem v live = true) := by
                  intro i p a gp ga
                  rcases hpromRhs with hpe | ⟨selfName, hpRhs⟩
                  · subst hpe
                    exact ⟨fun _ => argNotInSet_nil a, fun _ _ h => by simp [varSetMem] at h⟩
                  · unfold checkPromotedRhs at hpRhs
                    by_cases hall_np : argsNotInSet promoted args = true
                    · have ha_np := argsNotInSet_mem hall_np (sec_mem_of_getElem? ga)
                      refine ⟨fun _ => ha_np, fun v hav hvp => ?_⟩
                      subst hav; unfold argNotInSet at ha_np; simp [hvp] at ha_np
                    · simp only [Bool.eq_false_iff.mpr hall_np, Bool.false_eq_true, ↓reduceIte,
                        hfind, Bool.and_eq_true, List.all_eq_true] at hpRhs
                      have hall_live := hpRhs.1.1.1 a (sec_mem_of_getElem? ga)
                      have hlive_of_prom : ∀ v, a = .var v → varSetMem v promoted = true → varSetMem v live = true := by
                        intro v hav hvp; subst hav; simp [hvp] at hall_live; exact hall_live
                      refine ⟨fun hnotB => ?_, hlive_of_prom⟩
                      cases hcol : collectForwardedBorrowParams callee.params args live with
                      | none => rw [hcol] at hpRhs; simp at hpRhs
                      | some subBorrowed =>
                        have ha_nl := collectForwardedBorrowParams_arg_borrow
                          callee.params args live subBorrowed hcol i p a gp ga hnotB
                        cases hav : a with
                        | lit _ | erased => rfl
                        | var v =>
                          unfold argNotInSet at ha_nl ⊢
                          by_cases hvp : varSetMem v promoted = true
                          · have hvl := hlive_of_prom v hav hvp
                            rw [hav] at ha_nl; simp [hvl] at ha_nl
                          · simp [Bool.eq_false_iff.mpr hvp]
                have ⟨hps_cal_ok, hcal_codeInv⟩ :
                    (∀ p ∈ callee.params,
                      varSetMem p.id promCal = false ∧
                      varSetMem p.id bpCal = (p.own == .borrowed) ∧
                      binderMatchesEnv isSecretType ΓCal p.id p.ty = true) ∧
                    SecretFrameCodeInv isSecretType layouts prog promCal bpCal [] ΓCal
                      callee.resultTy [] [] callee.body
                      (lowerCodeToStack promCal callee.body)
                      (lowerCodeToSecretZeroize isSecretType ΓCal promCal callee.body) := by
                  rcases discoverStackLocals_spec layouts prog callee allowRecursive with
                    hpromNil | ⟨_, _, _, hdisjP, hchkPCal⟩
                  · refine ⟨fun p hp => ?_, ?_⟩
                    · exact ⟨by simp [promCal, hpromNil, varSetMem],
                             mem_borrowedFilter_eq hndCal p hp,
                             (hpsCal p hp).1⟩
                    · exact ⟨rfl, rfl, (fun _ h => by simp [varSetMem] at h),
                        Or.inl ⟨hpromNil, rfl, [], hchkCalBody, .nil⟩⟩
                  · refine ⟨fun p hp => ?_, ?_⟩
                    · have hmem_map : varSetMem p.id (callee.params.map (·.id)) = true :=
                        List.contains_iff_mem.mpr (List.mem_map.mpr ⟨p, hp, rfl⟩)
                      have hnp : varSetMem p.id promCal = false := by
                        cases hm : varSetMem p.id promCal
                        · rfl
                        · have hd := hdisjP p.id hm
                          simp [hmem_map] at hd
                      exact ⟨hnp, mem_borrowedFilter_eq hndCal p hp, (hpsCal p hp).1⟩
                    · exact ⟨rfl, rfl, (fun _ h => by simp [varSetMem] at h),
                        Or.inr ⟨callee.name, [], [], hchkCalBody, hchkPCal, .nil⟩⟩
                have henvCalEmpty : EnvSecretInv isSecretType ΓCal promCal bpCal sZ.heap
                    cTop cTop (topS :: remS) (topZ :: remZ) [] :=
                  fun _ _ h => by simp [envLookup] at h
                have henvCal := bindCallParams_secret_sim hf henv hfidLt
                  henvCalEmpty hmatchCall hargProm hps_cal_ok hev hbp
                have hbm_cal : binderMatchesEnv isSecretType Γ x callee.resultTy = true := by
                  unfold binderMatchesEnv at hbm ⊢
                  rw [← hty_cal_eq]; exact hbm
                have hcs' : CallStackSecretSim isSecretType layouts prog sZ.heap
                    (topS :: remS) (topZ :: remZ) (contS :: sS.callStack) (contZ :: sZ.callStack)
                    cTop.frameId callee.resultTy :=
                  .cons hfidLt rfl rfl rfl henvEq hxpf hxb hbm_cal hf henv
                    ⟨rfl, rfl, hlive_sub, hmodeK⟩ hcs
                exact ⟨_, _, hsS_step, hsZ_step, hprogSec, rfl, rfl, hrel, hsecH,
                  cTop, cTop, topS :: remS, topZ :: remZ, promCal, bpCal, [], ΓCal,
                  callee.resultTy, callee.body,
                  rfl, rfl, Nat.lt_succ_self _, frameSlotSim_empty sZ.heap sS.nextFrameId calleeEnv,
                  henvCal, hcal_codeInv, hcs'⟩

/-! ### Multi-Step Backward & Forward Zeroization Simulation (`stepsN_secret_backward` / `stepsN_secret_forward`) -/

/-- Backward multi-step zeroization & safety simulation across any number of execution steps `n`:
    from any `SecretMachineSim` pair `(sS, sZ)` where `(progS, sS)` never gets `.stuck`:
    1. `(progZ, sZ)` NEVER reaches `.stuck err` for any `err : ErrorKind` (all 5 `ErrorKind`s excluded!).
    2. Every reachable state `sZ_end` satisfies `SecretHeapInv sZ_end.heap` (100% of dead `secret = true`
       heap cells have all-zero bytes) AND at every `ret` frame-pop boundary, `topZ` satisfies
       `checkFrameWiped topZ = true` (100% of `secret = true` stack slots in `topZ` have all-zero bytes).
    3. Every halting execution of `progZ` halts with `SecretHeapInv hZ_end` and matches a halting
       execution of `progS` with the exact same return value `vZ`. -/
theorem stepsN_secret_backward {isSecretType : TypeTag → Bool} {layouts : LayoutEnv} {prog : Prog}
    {allowRecursive : String → Bool}
    (n : Nat) {sS sZ : MachineState}
    (hms : SecretMachineSim isSecretType layouts prog sS sZ)
    (hnoStuckS : ∀ m err, stepsN (lowerProgToStack layouts prog allowRecursive) m sS ≠ .stuck err) :
    let progS := lowerProgToStack layouts prog allowRecursive
    let progZ := lowerProgToSecretZeroize isSecretType layouts prog allowRecursive
    (∀ err, stepsN progZ n sZ ≠ .stuck err) ∧
    (∀ sZ_end, stepsN progZ n sZ = .running sZ_end →
      SecretHeapInv sZ_end.heap ∧
      (∀ x topZ remZ, sZ_end.code = .ret x → sZ_end.stackFrames = topZ :: remZ →
        checkFrameWiped topZ = true ∧
        (∀ c ∈ topZ.slots, c.secret = true → (∀ b ∈ c.bytes, b = 0) ∧ cellNeedsZeroize c = false))) ∧
    (∀ vZ hZ_end, stepsN progZ n sZ = .halted vZ hZ_end →
      SecretHeapInv hZ_end ∧
      ∃ mS hS_end, stepsN progS mS sS = .halted vZ hS_end) := by
  induction n generalizing sS sZ with
  | zero =>
    dsimp only []
    have hnot1 : ∀ err, step (lowerProgToStack layouts prog allowRecursive) sS ≠ .stuck err := by
      intro err hst
      exact hnoStuckS 1 err (by simp [stepsN, hst])
    have ⟨hretWiped, _⟩ := step_secret_sim (allowRecursive := allowRecursive) hms hnot1
    refine ⟨(fun _ h => by cases h), (fun sZ_end h => ?_), (fun _ _ h => by cases h)⟩
    simp only [stepsN, ExecOutcome.running.injEq] at h; subst h
    exact ⟨hms.2.2.2.2.1, hretWiped⟩
  | succ n' ih =>
    dsimp only []
    have hnot1 : ∀ err, step (lowerProgToStack layouts prog allowRecursive) sS ≠ .stuck err := by
      intro err hst
      exact hnoStuckS 1 err (by simp [stepsN, hst])
    obtain ⟨_, hstep⟩ := step_secret_sim (allowRecursive := allowRecursive) hms hnot1
    rcases hstep with ⟨sZ', hsZ, _, hms'⟩ | ⟨retVal, hS_end, hZ_end, hsS, hsZ, hsecEnd⟩ |
      ⟨sS', sZ', hsS, hsZ, hms'⟩
    · -- Stuttering `wipeStack` step in `sZ` (`sS` stays at `sS`)
      have ⟨ih1, ih2, ih3⟩ := ih hms' hnoStuckS
      refine ⟨?_, ?_, ?_⟩
      · intro err; simp only [stepsN_succ, hsZ]; exact ih1 err
      · intro sZ_end hr; simp only [stepsN_succ, hsZ] at hr; exact ih2 sZ_end hr
      · intro vZ hZ_end hh; simp only [stepsN_succ, hsZ] at hh; exact ih3 vZ hZ_end hh
    · -- Lockstep halt
      refine ⟨?_, ?_, ?_⟩
      · intro err; simp [stepsN_succ, hsZ]
      · intro _ hr; simp [stepsN_succ, hsZ] at hr
      · intro vZ hZ_out hh
        simp only [stepsN_succ, hsZ, ExecOutcome.halted.injEq] at hh
        rcases hh with ⟨rfl, rfl⟩
        exact ⟨hsecEnd, 1, hS_end, by simp [stepsN, hsS]⟩
    · -- Lockstep `.next`
      have hnoStuckS' : ∀ m err, stepsN (lowerProgToStack layouts prog allowRecursive) m sS' ≠ .stuck err := by
        intro m err hst
        exact hnoStuckS (m + 1) err (by simp [stepsN_succ, hsS, hst])
      have ⟨ih1, ih2, ih3⟩ := ih hms' hnoStuckS'
      refine ⟨?_, ?_, ?_⟩
      · intro err; simp only [stepsN_succ, hsZ]; exact ih1 err
      · intro sZ_end hr; simp only [stepsN_succ, hsZ] at hr; exact ih2 sZ_end hr
      · intro vZ hZ_end hh
        simp only [stepsN_succ, hsZ] at hh
        obtain ⟨hsecEnd, mS', hS_end, hmS'⟩ := ih3 vZ hZ_end hh
        exact ⟨hsecEnd, mS' + 1, hS_end, by simp [stepsN_succ, hsS, hmS']⟩

private theorem stepsN_prepend_next {prog : Prog} {s s' : MachineState} {n : Nat} {out : ExecOutcome}
    (hstep : step prog s = .next s') (hrest : stepsN prog n s' = out) :
    stepsN prog (n + 1) s = out := by
  simp [stepsN_succ, hstep, hrest]

/-- Unroll all finite leading stuttering `Code.wipeStack` transitions in `sZ` until `(progS, sS)`
    and `(progZ, sZ_sync)` take a lockstep `.halted` or `.next` step. -/
private theorem unroll_stutter_to_lockstep {isSecretType : TypeTag → Bool} {layouts : LayoutEnv}
    {prog : Prog} {allowRecursive : String → Bool} :
    ∀ (k : Nat) {sS sZ : MachineState},
      wipeStackPrefix sZ.code ≤ k →
      SecretMachineSim isSecretType layouts prog sS sZ →
      (∀ err, step (lowerProgToStack layouts prog allowRecursive) sS ≠ .stuck err) →
      let progS := lowerProgToStack layouts prog allowRecursive
      let progZ := lowerProgToSecretZeroize isSecretType layouts prog allowRecursive
      (∃ nZ retVal hS hZ,
        stepsN progS 1 sS = .halted retVal hS ∧
        stepsN progZ nZ sZ = .halted retVal hZ ∧
        SecretHeapInv hZ) ∨
      (∃ d sS' sZ',
        step progS sS = .next sS' ∧
        (∀ nRest out, stepsN progZ nRest sZ' = out → stepsN progZ (d + nRest) sZ = out) ∧
        SecretMachineSim isSecretType layouts prog sS' sZ')
  | 0, sS, sZ, hle, hms, hnot1 => by
    dsimp only []
    obtain ⟨_, hstep⟩ := step_secret_sim (allowRecursive := allowRecursive) hms hnot1
    rcases hstep with ⟨sZ', _, hlt, _⟩ | ⟨retVal, hS, hZ, hsS, hsZ, hsec⟩ | ⟨sS', sZ', hsS, hsZ, hms'⟩
    · omega
    · exact Or.inl ⟨1, retVal, hS, hZ, by simp [stepsN, hsS], by simp [stepsN, hsZ], hsec⟩
    · exact Or.inr ⟨1, sS', sZ', hsS,
        (fun nRest out hr => by rw [Nat.one_add]; exact stepsN_prepend_next hsZ hr), hms'⟩
  | k' + 1, sS, sZ, hle, hms, hnot1 => by
    dsimp only []
    obtain ⟨_, hstep⟩ := step_secret_sim (allowRecursive := allowRecursive) hms hnot1
    rcases hstep with ⟨sZ', hsZ, hlt, hms'⟩ | ⟨retVal, hS, hZ, hsS, hsZ, hsec⟩ | ⟨sS', sZ', hsS, hsZ, hms'⟩
    · have hle' : wipeStackPrefix sZ'.code ≤ k' := by omega
      rcases unroll_stutter_to_lockstep k' hle' hms' hnot1 with
        ⟨nZ, retVal, hS, hZ, hhS, hhZ, hsec⟩ | ⟨d, sS', sZ'', hsS, hcomp, hms''⟩
      · exact Or.inl ⟨nZ + 1, retVal, hS, hZ, hhS, stepsN_prepend_next hsZ hhZ, hsec⟩
      · refine Or.inr ⟨d + 1, sS', sZ'', hsS, (fun nRest out hr => ?_), hms''⟩
        have h1 := hcomp nRest out hr
        have h2 := stepsN_prepend_next hsZ h1
        simpa [Nat.add_assoc, Nat.add_comm, Nat.add_left_comm] using h2
    · exact Or.inl ⟨1, retVal, hS, hZ, by simp [stepsN, hsS], by simp [stepsN, hsZ], hsec⟩
    · exact Or.inr ⟨1, sS', sZ', hsS,
        (fun nRest out hr => by rw [Nat.one_add]; exact stepsN_prepend_next hsZ hr), hms'⟩

/-- Forward multi-step zeroization simulation: every halting execution of `progS` halts on `progZ`
    with the exact same return value `v` and a 100%-zeroized final heap (`SecretHeapInv hZ`). -/
theorem stepsN_secret_forward {isSecretType : TypeTag → Bool} {layouts : LayoutEnv} {prog : Prog}
    {allowRecursive : String → Bool} :
    ∀ (mS : Nat) {sS sZ : MachineState} {v : Val} {hS : Heap},
      SecretMachineSim isSecretType layouts prog sS sZ →
      stepsN (lowerProgToStack layouts prog allowRecursive) mS sS = .halted v hS →
      ∃ nZ hZ,
        stepsN (lowerProgToSecretZeroize isSecretType layouts prog allowRecursive) nZ sZ = .halted v hZ ∧
        SecretHeapInv hZ
  | 0, _, _, _, _, _, hh => by cases hh
  | mS' + 1, sS, sZ, v, hS, hms, hh => by
    have hnot1 : ∀ err, step (lowerProgToStack layouts prog allowRecursive) sS ≠ .stuck err := by
      intro err hst; rw [stepsN_succ, hst] at hh; cases hh
    rcases unroll_stutter_to_lockstep (allowRecursive := allowRecursive)
        (wipeStackPrefix sZ.code) (Nat.le_refl _) hms hnot1 with
      ⟨nZ, retVal, hS0, hZ0, hhS1, hhZ, hsec⟩ | ⟨d, sS', sZ', hsS, hcomp, hms'⟩
    · simp only [stepsN] at hhS1
      cases hstS : step (lowerProgToStack layouts prog allowRecursive) sS with
      | next s1 => rw [hstS] at hhS1; cases hhS1
      | stuck e => rw [hstS] at hhS1; cases hhS1
      | halted rv hs =>
        rw [hstS] at hhS1
        rw [stepsN_succ, hstS] at hh
        simp only [ExecOutcome.halted.injEq] at hhS1 hh
        rcases hhS1 with ⟨rfl, _⟩
        rcases hh with ⟨rfl, _⟩
        exact ⟨nZ, hZ0, hhZ, hsec⟩
    · rw [stepsN_succ, hsS] at hh
      obtain ⟨nRest, hZ_out, hhZ_rest, hsecOut⟩ := stepsN_secret_forward mS' hms' hh
      exact ⟨d + nRest, hZ_out, hcomp nRest _ hhZ_rest, hsecOut⟩

/-! ## Section 4: Entry Well-Formedness & Layer 3 Master Soundness Theorem (`secret_zeroize_sound`) -/

theorem heapSecretRel_disarm (hZ : Heap) : HeapSecretRel (disarmSecretHeap hZ) hZ where
  hlen := by unfold disarmSecretHeap; simp
  hcells := fun a => by
    unfold disarmSecretHeap
    rw [List.getElem?_map]
    cases gZ : hZ[a]? with
    | none => exact Or.inl ⟨rfl, rfl⟩
    | some cZ =>
      exact Or.inr ⟨{ cZ with secret := false }, cZ, rfl, rfl,
        ⟨rfl, rfl, rfl, rfl, rfl, rfl, (fun _ _ => rfl), (fun _ _ => rfl)⟩⟩

/-- Well-formed Layer-3 entry configuration `(fn, heapZ₀, env₀)` with `@[secret]` cells armed
    (`secret = true`) in `heapZ₀`:
    - `hwf_base`: stripping `.secret` flags (`disarmSecretHeap heapZ₀`) satisfies Layer-1 `EntryArgsWF`
      under `isNonDowngradeable := isSecretType`,
    - `hheap`: `heapZ₀` satisfies `SecretHeapInv` (live `secret = true` cells have `header = .heapRC 1`
      and no pointer fields; dead `secret = true` cells have all-zero payload bytes; live fields are public),
    - `hparams`: every parameter `p ∈ fn.params` maps in `env₀` to a `secret = true` heap pointer when
      `isSecretType p.ty = true` and a `ValNonSecret heapZ₀` value otherwise. -/
structure EntrySecretWF (isSecretType : TypeTag → Bool) (layouts : LayoutEnv)
    (fn : FnDecl) (heapZ₀ : Heap) (env₀ : Env) : Prop where
  hwf_base : EntryArgsWF isSecretType layouts fn (disarmSecretHeap heapZ₀) env₀
  hheap    : SecretHeapInv heapZ₀
  hparams  : ∀ p ∈ fn.params, ∀ v, envLookup env₀ p.id = some v →
    if isSecretType p.ty then
      ∃ a cZ, v = .ptr (.heap a) ∧ heapZ₀[a]? = some cZ ∧ cZ.secret = true
    else
      ValNonSecret heapZ₀ v

theorem entrySecretWF_empty (isSecretType : TypeTag → Bool) (layouts : LayoutEnv)
    (fn : FnDecl) (hnoParams : fn.params = []) :
    EntrySecretWF isSecretType layouts fn [] [] where
  hwf_base := entryArgsWF_empty isSecretType layouts fn hnoParams
  hheap := {
    hlive_uniq := fun _ _ g => by cases g
    hdead_wiped := fun _ _ g => by cases g
    hfields_pub := fun _ _ g => by cases g
  }
  hparams := fun _ hp => by rw [hnoParams] at hp; cases hp

private theorem bindParams_lookup_mem_params :
    ∀ (ps : List Param) (vs : List Val) (envCur envOut : Env) {z : VarId} {v : Val},
      bindParams ps vs (some envCur) = some envOut →
      envLookup envOut z = some v →
      (∃ p ∈ ps, p.id = z) ∨ envLookup envCur z = some v
  | [], [], envCur, envOut, _, _, hbp, hlook => by
    simp only [bindParams, Option.some.injEq] at hbp; subst hbp; exact Or.inr hlook
  | [], _ :: _, _, _, _, _, hbp, _ => by simp [bindParams] at hbp
  | _ :: _, [], _, _, _, _, hbp, _ => by simp [bindParams] at hbp
  | p :: ps, va :: vas, envCur, envOut, z, v, hbp, hlook => by
    simp only [bindParams] at hbp
    rcases bindParams_lookup_mem_params ps vas (envBind envCur p.id va) envOut hbp hlook with
      ⟨q, hq, hqid⟩ | hcur
    · exact Or.inl ⟨q, List.Mem.tail _ hq, hqid⟩
    · by_cases hzp : z = p.id
      · exact Or.inl ⟨p, List.Mem.head _, hzp.symm⟩
      · rw [envLookup_bind_ne envCur p.id z va hzp] at hcur
        exact Or.inr hcur

/-- Entry `SecretMachineSim` coupling `mkEntryState fnS (disarmSecretHeap heapZ₀) env₀` and
    `mkEntryState fnZ heapZ₀ env₀`. -/
theorem mkEntryState_secretSim {isSecretType : TypeTag → Bool} {layouts : LayoutEnv}
    {prog : Prog} {fn : FnDecl} {heapZ₀ : Heap} {env₀ : Env}
    (allowRecursive : String → Bool := fun _ => false)
    (hprog3 : checkSecretProg isSecretType layouts prog = true)
    (hfn3 : checkSecretFn isSecretType layouts prog fn = true)
    (hwf : EntrySecretWF isSecretType layouts fn heapZ₀ env₀) :
    SecretMachineSim isSecretType layouts prog
      (mkEntryState (lowerFnToStack layouts prog fn allowRecursive) (disarmSecretHeap heapZ₀) env₀)
      (mkEntryState (lowerFnToSecretZeroize isSecretType layouts prog fn allowRecursive) heapZ₀ env₀) := by
  have hfn3' := hfn3
  unfold checkSecretFn at hfn3'; dsimp only [] at hfn3'
  simp only [Bool.and_eq_true, List.all_eq_true] at hfn3'
  rcases hfn3' with ⟨⟨⟨⟨hndFn, _⟩, hpsFn⟩, _⟩, hchkFnBody⟩
  let promoted := discoverStackLocals layouts prog fn allowRecursive
  let borrowedParams := fnBorrowedParams fn
  let Γ := initFnTypeEnv fn
  let rootFrame : StackFrame := { frameId := 0, slots := [] }
  obtain ⟨_, hfnS_body⟩ := sec_lowerFnToStack_params_body layouts prog fn allowRecursive
  have ⟨hps_notProm, hcodeInv₀⟩ :
      (∀ p ∈ fn.params, varSetMem p.id promoted = false) ∧
      SecretFrameCodeInv isSecretType layouts prog promoted borrowedParams [] Γ
        fn.resultTy [] [] fn.body
        (lowerFnToStack layouts prog fn allowRecursive).body
        (lowerFnToSecretZeroize isSecretType layouts prog fn allowRecursive).body := by
    rcases discoverStackLocals_spec layouts prog fn allowRecursive with
      hpromNil | ⟨_, _, _, hdisjP, hchkPFn⟩
    · refine ⟨fun p _ => by simp [promoted, hpromNil, varSetMem], ?_⟩
      exact ⟨hfnS_body, rfl, (fun _ h => by simp [varSetMem] at h),
        Or.inl ⟨hpromNil, rfl, [], hchkFnBody, .nil⟩⟩
    · refine ⟨fun p hp => ?_, ?_⟩
      · have hmem_map : varSetMem p.id (fn.params.map (·.id)) = true :=
          List.contains_iff_mem.mpr (List.mem_map.mpr ⟨p, hp, rfl⟩)
        cases hm : varSetMem p.id promoted
        · rfl
        · have hd := hdisjP p.id hm
          simp [hmem_map] at hd
      · exact ⟨hfnS_body, rfl, (fun _ h => by simp [varSetMem] at h),
          Or.inr ⟨fn.name, [], [], hchkFnBody, hchkPFn, .nil⟩⟩
  have henv₀ : EnvSecretInv isSecretType Γ promoted borrowedParams heapZ₀
      rootFrame rootFrame [] [] env₀ := by
    intro z v hlook
    obtain ⟨_, _, _, cs₀, _, _, hbind₀, _, _⟩ := hwf.hwf_base
    rcases bindParams_lookup_mem_params fn.params (cs₀.map (·.val)) [] env₀ hbind₀ hlook with
      ⟨p, hp, hpz⟩ | hempty
    · subst hpz
      have hbm_p : binderMatchesEnv isSecretType Γ p.id p.ty = true := (hpsFn p hp).1
      obtain ⟨hsome_p, his_p⟩ := binderMatchesEnv_spec hbm_p
      have hp_np : varSetMem p.id promoted = false := hps_notProm p hp
      have hp_bp : varSetMem p.id borrowedParams = (p.own == .borrowed) :=
        mem_borrowedFilter_eq hndFn p hp
      have hval_p := hwf.hparams p hp v hlook
      refine ⟨hsome_p, ?_⟩
      simp only [hp_np, Bool.false_eq_true, ↓reduceIte, hp_bp, his_p]
      by_cases hpb : (p.own == .borrowed) = true
      · simp only [hpb, ↓reduceIte]
        by_cases hsecP : isSecretType p.ty = true
        · simp only [hsecP, ↓reduceIte] at hval_p ⊢
          exact Or.inl hval_p
        · have hsecPf : isSecretType p.ty = false := Bool.eq_false_iff.mpr hsecP
          simp only [hsecPf, Bool.false_eq_true, ↓reduceIte] at hval_p ⊢
          exact ⟨hval_p.2, fun _ _ hvs => by rw [hvs] at hval_p; exact False.elim hval_p.1⟩
      · simp only [Bool.eq_false_iff.mpr hpb, Bool.false_eq_true, ↓reduceIte]
        exact hval_p
    · simp [envLookup] at hempty
  exact ⟨hprog3, rfl, rfl, heapSecretRel_disarm heapZ₀, hwf.hheap,
    rootFrame, rootFrame, [], [], promoted, borrowedParams, [], Γ, fn.resultTy, fn.body,
    rfl, rfl, Nat.zero_lt_one, frameSlotSim_empty heapZ₀ 0 env₀, henv₀, hcodeInv₀,
    .nil heapZ₀ 0 fn.resultTy⟩

private theorem secretHeapInv_dead_bytes_zero {hZ : Heap} (hinv : SecretHeapInv hZ) :
    ∀ c ∈ hZ, c.secret = true → c.alive = false →
      (∀ b ∈ c.bytes, b = 0) ∧ cellNeedsZeroize c = false := by
  intro c hmem hsec hdead
  obtain ⟨idx, hlt, rfl⟩ := List.getElem_of_mem hmem
  have hcz := hinv.hdead_wiped idx hZ[idx] (List.getElem?_eq_getElem hlt) hsec hdead
  exact ⟨(cellNeedsZeroize_eq_false_iff hZ[idx]).mp hcz hsec, hcz⟩

private theorem secretHeapInv_live_rc1 {hZ : Heap} (hinv : SecretHeapInv hZ) :
    ∀ c ∈ hZ, c.secret = true → c.alive = true →
      c.header = .heapRC 1 ∧ c.isResetShell = false ∧ c.fields = [] := by
  intro c hmem hsec hal
  obtain ⟨idx, hlt, rfl⟩ := List.getElem_of_mem hmem
  exact hinv.hlive_uniq idx hZ[idx] (List.getElem?_eq_getElem hlt) hsec hal

/-- **Layer 3 Master Soundness Theorem (`secret_zeroize_sound`)**:
    For any impure-LCNF program `prog` and function `fn` accepted by:
    - Layer 1 ownership verification (`checkProgram isSecretType` & `checkFnDecl isSecretType` with
      `isNonDowngradeable := isSecretType`), and
    - Layer 3 `@[secret]` static discipline (`checkSecretProg` & `checkSecretFn`),
    lowering `prog` and `fn` through unified Layer-2 `.stackLocal` promotion + Layer-3 `@[secret]`
    zeroization (`lowerProgToSecretZeroize`, lowering escaping `@*` secret drops to `Code.wipeFree`
    and `.stackLocal` secret drops to `Code.wipeStack` before lexical frame pop) and executing
    from any secret-armed well-formed entry state `EntrySecretWF`:
    1. **Total Safety Across All 5 `ErrorKind`s**: NEVER reaches `.stuck .unwipedSecret` (nor
       `.danglingStackEscape`, `.useAfterFree`, `.doubleFree`, or `.aliasedMutation`) at any step `fuel`.
    2. **100% Heap & Lexical-Stack Secret Byte Zeroization Along Every Execution**:
       - In every reachable state `sZ`, every deallocated `secret = true` heap cell `c ∈ sZ.heap`
         satisfies `∀ b ∈ c.bytes, b = 0` (`cellNeedsZeroize c = false`), and every live `secret = true`
         heap cell remains strictly exclusive (`c.header = .heapRC 1`).
       - At every `ret` frame-pop boundary (`sZ.code = .ret x`, `sZ.stackFrames = topZ :: remZ`),
         the popped lexical stack frame satisfies `checkFrameWiped topZ = true` and 100% of
         `secret = true` stack slots in `topZ.slots` satisfy `∀ b ∈ c.bytes, b = 0`.
    3. **Forward 3-Layer Halting & Zeroization Soundness (`prog` -> `progZ`)**: every terminating
       execution of `prog` terminates on `progZ` with return values related by `ValHeapRel`
       (`NoStackPtr vZ`) and 100% zeroed payload bytes on every deallocated `secret = true` heap cell.
    4. **Backward 3-Layer Halting & Zeroization Soundness (`progZ` -> `prog`)**: every terminating
       execution of `progZ` zeroes 100% of deallocated `secret = true` heap bytes (`∀ b ∈ c.bytes, b = 0`)
       and matches a terminating execution of `prog` with return values related by `ValHeapRel`. -/
theorem secret_zeroize_sound {isSecretType : TypeTag → Bool} {layouts : LayoutEnv}
    {prog : Prog} {fn : FnDecl} {heapZ₀ : Heap} {env₀ : Env}
    (allowRecursive : String → Bool := fun _ => false)
    (hprog1 : checkProgram isSecretType layouts prog false = [])
    (hfn1 : checkFnDecl isSecretType layouts prog fn false = [])
    (hprog3 : checkSecretProg isSecretType layouts prog = true)
    (hfn3 : checkSecretFn isSecretType layouts prog fn = true)
    (hwf : EntrySecretWF isSecretType layouts fn heapZ₀ env₀) :
    let progZ := lowerProgToSecretZeroize isSecretType layouts prog allowRecursive
    let fnZ := lowerFnToSecretZeroize isSecretType layouts prog fn allowRecursive
    let sZ₀ := mkEntryState fnZ heapZ₀ env₀
    let sH₀ := mkEntryState fn (disarmSecretHeap heapZ₀) env₀
    (∀ fuel,
      stepsN progZ fuel sZ₀ ≠ .stuck .unwipedSecret ∧
      stepsN progZ fuel sZ₀ ≠ .stuck .danglingStackEscape ∧
      stepsN progZ fuel sZ₀ ≠ .stuck .useAfterFree ∧
      stepsN progZ fuel sZ₀ ≠ .stuck .doubleFree ∧
      stepsN progZ fuel sZ₀ ≠ .stuck .aliasedMutation ∧
      ∀ err, stepsN progZ fuel sZ₀ ≠ .stuck err) ∧
    (∀ fuel sZ,
      stepsN progZ fuel sZ₀ = .running sZ →
      (∀ c ∈ sZ.heap, c.secret = true → c.alive = false →
        (∀ b ∈ c.bytes, b = 0) ∧ cellNeedsZeroize c = false) ∧
      (∀ c ∈ sZ.heap, c.secret = true → c.alive = true →
        c.header = .heapRC 1 ∧ c.isResetShell = false ∧ c.fields = []) ∧
      (∀ x topZ remZ, sZ.code = .ret x → sZ.stackFrames = topZ :: remZ →
        checkFrameWiped topZ = true ∧
        (∀ c ∈ topZ.slots, c.secret = true → (∀ b ∈ c.bytes, b = 0) ∧ cellNeedsZeroize c = false))) ∧
    (∀ m vH hH,
      stepsN prog m sH₀ = .halted vH hH →
      ∃ n vZ hZ πOut,
        stepsN progZ n sZ₀ = .halted vZ hZ ∧
        ValHeapRel πOut vH vZ ∧
        NoStackPtr vZ ∧
        SecretHeapInv hZ ∧
        (∀ c ∈ hZ, c.secret = true → c.alive = false →
          (∀ b ∈ c.bytes, b = 0) ∧ cellNeedsZeroize c = false)) ∧
    (∀ n vZ hZ,
      stepsN progZ n sZ₀ = .halted vZ hZ →
      SecretHeapInv hZ ∧
      (∀ c ∈ hZ, c.secret = true → c.alive = false →
        (∀ b ∈ c.bytes, b = 0) ∧ cellNeedsZeroize c = false) ∧
      ∃ m vH hH πOut,
        stepsN prog m sH₀ = .halted vH hH ∧
        ValHeapRel πOut vH vZ ∧
        NoStackPtr vZ) := by
  dsimp only []
  obtain ⟨hrawP, hnsP⟩ := checkSecretProg_noRawAndNoSecret hprog3
  obtain ⟨hrawFn, hnsFn⟩ := checkSecretFn_noRawAndNoSecret hfn3
  have hnsH₀ : HeapNoSecret (disarmSecretHeap heapZ₀) := disarmSecretHeap_noSecret heapZ₀
  have hnoStuckS := stack_alloc_total_safety allowRecursive
    hprog1 hfn1 hrawP hrawFn hwf.hwf_base hnsP hnsFn hnsH₀
  have ⟨_, hfwdS, hbwdS⟩ := stack_alloc_sound allowRecursive
    hprog1 hfn1 hrawP hrawFn hwf.hwf_base
  have hms₀ := mkEntryState_secretSim allowRecursive hprog3 hfn3 hwf
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro fuel
    have hnot := (stepsN_secret_backward (allowRecursive := allowRecursive) fuel hms₀ hnoStuckS).1
    exact ⟨hnot .unwipedSecret, hnot .danglingStackEscape, hnot .useAfterFree,
           hnot .doubleFree, hnot .aliasedMutation, hnot⟩
  · intro fuel sZ hrun
    obtain ⟨hsecZ, hretZ⟩ :=
      (stepsN_secret_backward (allowRecursive := allowRecursive) fuel hms₀ hnoStuckS).2.1 sZ hrun
    exact ⟨secretHeapInv_dead_bytes_zero hsecZ, secretHeapInv_live_rc1 hsecZ, hretZ⟩
  · intro m vH hH hhaltH
    obtain ⟨mS, vS, hS, πOut, _, hhaltS, hvrel, hnoSt⟩ := hfwdS m vH hH hhaltH
    obtain ⟨nZ, hZ, hhaltZ, hsecZ⟩ :=
      stepsN_secret_forward (allowRecursive := allowRecursive) mS hms₀ hhaltS
    exact ⟨nZ, vS, hZ, πOut, hhaltZ, hvrel, hnoSt, hsecZ, secretHeapInv_dead_bytes_zero hsecZ⟩
  · intro n vZ hZ hhaltZ
    obtain ⟨hsecZ, mS, hS, hhaltS⟩ :=
      (stepsN_secret_backward (allowRecursive := allowRecursive) n hms₀ hnoStuckS).2.2 vZ hZ hhaltZ
    obtain ⟨m, vH, hH, πOut, hhaltH, hvrel, hnoSt⟩ := hbwdS mS vZ hS hhaltS
    exact ⟨hsecZ, secretHeapInv_dead_bytes_zero hsecZ, m, vH, hH, πOut, hhaltH, hvrel, hnoSt⟩

/-- End-to-end 3-layer scalar return-value equivalence corollary of `secret_zeroize_sound`. -/
theorem secret_zeroize_scalar_equiv {isSecretType : TypeTag → Bool} {layouts : LayoutEnv}
    {prog : Prog} {fn : FnDecl} {heapZ₀ : Heap} {env₀ : Env}
    (allowRecursive : String → Bool := fun _ => false)
    (hprog1 : checkProgram isSecretType layouts prog false = [])
    (hfn1 : checkFnDecl isSecretType layouts prog fn false = [])
    (hprog3 : checkSecretProg isSecretType layouts prog = true)
    (hfn3 : checkSecretFn isSecretType layouts prog fn = true)
    (hwf : EntrySecretWF isSecretType layouts fn heapZ₀ env₀)
    (k : Nat) :
    (∃ m hH, stepsN prog m (mkEntryState fn (disarmSecretHeap heapZ₀) env₀) = .halted (.scalar k) hH) ↔
    (∃ n hZ,
      stepsN (lowerProgToSecretZeroize isSecretType layouts prog allowRecursive) n
        (mkEntryState (lowerFnToSecretZeroize isSecretType layouts prog fn allowRecursive) heapZ₀ env₀) =
        .halted (.scalar k) hZ ∧
      (∀ c ∈ hZ, c.secret = true → c.alive = false → ∀ b ∈ c.bytes, b = 0)) := by
  have ⟨_, _, hfwd, hbwd⟩ :=
    secret_zeroize_sound allowRecursive hprog1 hfn1 hprog3 hfn3 hwf
  constructor
  · rintro ⟨m, hH, hm⟩
    obtain ⟨n, vZ, hZ, _, hn, hvrel, _, _, hwiped⟩ := hfwd m (.scalar k) hH hm
    cases vZ with
    | scalar k' =>
      have heq : k = k' := hvrel; subst heq
      exact ⟨n, hZ, hn, fun c hc hs hd => (hwiped c hc hs hd).1⟩
    | _ => cases hvrel
  · rintro ⟨n, hZ, hn, _⟩
    obtain ⟨_, _, m, vH, hH, _, hm, hvrel, _⟩ := hbwd n (.scalar k) hZ hn
    cases vH with
    | scalar k' =>
      have heq : k' = k := hvrel; subst heq
      exact ⟨m, hH, hm⟩
    | ptr l => cases l <;> cases hvrel
    | _ => cases hvrel

/-! ## Section 5: Executable Positive & Negative-Control Theorems (`StackFe` Stack/Heap Zeroization & Downgrade Rejection) -/

def isSecretTestType : TypeTag → Bool
  | .obj "StackFe" => true
  | _ => false

def secretTestLayouts : LayoutEnv :=
  [ ("StackFe", { fields := [], numBytes := 4 })
  , ("PubBox",  { fields := [], numBytes := 4 }) ]

/-- Read-only `@&` constant-time-style limb reader on two borrowed `@[secret]` `StackFe` values
    (`stackFeAddFirstLimb (a : @& StackFe) (b : @& StackFe) : UInt64`). -/
def fnStackFeBorrowRead : FnDecl := {
  name := "stackFeBorrowRead"
  params := [ { id := 1, ty := .obj "StackFe", own := .borrowed, lends := true }
            , { id := 2, ty := .obj "StackFe", own := .borrowed, lends := true } ]
  resultOwn := .shared
  resultTy := .scalar
  body :=
    .letBind 3 .shared .scalar (.sproj 0 1)
    (.letBind 4 .shared .scalar (.sproj 0 2)
    (.letBind 5 .shared .scalar (.binOp .add (.var 3) (.var 4))
    (.ret 5)))
}

/-- Non-escaping `@[secret]` `StackFe` caller: allocates two `@[secret]` `StackFe` values (`10` and `11`),
    lends both via `@&` to `stackFeBorrowRead`, drops `11` via `dec` and `10` via `del`, and returns `42`. -/
def fnTempStackFe : FnDecl := {
  name := "tempStackFe"
  params := []
  resultOwn := .shared
  resultTy := .scalar
  body :=
    .letBind 10 .unique (.obj "StackFe") (.allocCtor 0 [] [19, 0xaa, 0xbb, 0xcc] false)
    (.letBind 11 .unique (.obj "StackFe") (.allocCtor 0 [] [23, 0xdd, 0xee, 0xff] false)
    (.letBind 12 .shared .scalar (.call "stackFeBorrowRead" [.var 10, .var 11])
    (.dec 11 1 true
    (.del 10
    (.ret 12)))))
}

def progStackFe : Prog := [fnStackFeBorrowRead, fnTempStackFe]

/-- Positive Control 1 (`@[secret]` `.stackLocal` promotion + `wipeStack` zeroization before frame pop):
    1. Accepted by Layer 1 `checkProgram isSecretTestType` (`isNonDowngradeable := isSecretTestType`),
    2. Accepted by Layer 3 `checkSecretProg isSecretTestType`,
    3. Layer 2 `discoverStackLocals` promotes BOTH `@[secret]` `StackFe` binders `[10, 11]` to `.stackLocal`,
    4. Executing `lowerProgToSecretZeroize` wipes 100% of `.stackLocal` secret bytes before frame pop
       (`0` `.stuck .unwipedSecret`) and halts with `.halted (.scalar 42) []` (**`0` heap allocations!**). -/
theorem pos_control_secret_stack_zeroize :
    checkProgram isSecretTestType secretTestLayouts progStackFe false = [] ∧
    checkSecretProg isSecretTestType secretTestLayouts progStackFe = true ∧
    discoverStackLocals secretTestLayouts progStackFe fnTempStackFe = [10, 11] ∧
    stepsN (lowerProgToSecretZeroize isSecretTestType secretTestLayouts progStackFe) 30
      (mkEntryState (lowerFnToSecretZeroize isSecretTestType secretTestLayouts progStackFe fnTempStackFe) [] []) =
      .halted (.scalar 42) [] := by
  decide

/-- Escaping `@*` `@[secret]` `StackFe` producer (`escapeHeapFe : @* StackFe`), kept on heap. -/
def fnEscapeHeapFe : FnDecl := {
  name := "escapeHeapFe"
  params := []
  resultOwn := .unique
  resultTy := .obj "StackFe"
  body :=
    .letBind 10 .unique (.obj "StackFe") (.allocCtor 0 [] [30, 0xca, 0xfe, 0xba] false)
    (.ret 10)
}

/-- Combined escaping `@*` heap `StackFe` (`wipeFree`) + non-escaping `.stackLocal` `StackFe` (`wipeStack`):
    receives `@*` heap `StackFe` (`20`) from `escapeHeapFe`, allocates local `.stackLocal` `StackFe` (`21`),
    lends BOTH (`20` on heap, `21` on stack!) via `@&` to `stackFeBorrowRead`, drops `21` via `wipeStack`
    and `20` via `wipeFree`, and returns `30 + 12 = 42`. -/
def fnConsumeHeapAndStackFe : FnDecl := {
  name := "consumeHeapAndStackFe"
  params := []
  resultOwn := .shared
  resultTy := .scalar
  body :=
    .letBind 20 .unique (.obj "StackFe") (.call "escapeHeapFe" [])
    (.letBind 21 .unique (.obj "StackFe") (.allocCtor 0 [] [12, 0x11, 0x22, 0x33] false)
    (.letBind 22 .shared .scalar (.call "stackFeBorrowRead" [.var 20, .var 21])
    (.del 21
    (.dec 20 1 true
    (.ret 22)))))
}

def progCombinedSecretFe : Prog := [fnStackFeBorrowRead, fnEscapeHeapFe, fnConsumeHeapAndStackFe]

def checkHaltedAllSecretsZeroed (o : ExecOutcome) (expectedScalar expectedSecretCells : Nat) : Bool :=
  match o with
  | .halted (.scalar n) h =>
    (n == expectedScalar) &&
    ((h.filter (fun c => c.secret)).length == expectedSecretCells) &&
    h.all (fun c => !c.secret || (!c.alive && c.bytes.all (· == 0)))
  | _ => false

/-- Positive Control 2 (Combined `@*` heap `wipeFree` + `.stackLocal` `wipeStack` in one execution):
    1. Accepted by Layer 1 `checkProgram` and Layer 3 `checkSecretProg`,
    2. `escapeHeapFe`'s returned `@*` `StackFe` stays on the heap (`discoverStackLocals = []`), while
       `consumeHeapAndStackFe`'s local `StackFe` (`21`) is promoted to `.stackLocal` (`[21]`),
    3. Executing `lowerProgToSecretZeroize` halts cleanly with `.scalar 42`, and the 1 heap-allocated
       `secret = true` `StackFe` cell in `finalHeap` is dead with **`c.bytes = [0, 0, 0, 0]`**
       (100% of allocated heap AND stack secret bytes zeroed!). -/
theorem pos_control_secret_heap_and_stack_combined :
    checkProgram isSecretTestType secretTestLayouts progCombinedSecretFe false = [] ∧
    checkSecretProg isSecretTestType secretTestLayouts progCombinedSecretFe = true ∧
    discoverStackLocals secretTestLayouts progCombinedSecretFe fnEscapeHeapFe = [] ∧
    discoverStackLocals secretTestLayouts progCombinedSecretFe fnConsumeHeapAndStackFe = [21] ∧
    checkHaltedAllSecretsZeroed
      (stepsN (lowerProgToSecretZeroize isSecretTestType secretTestLayouts progCombinedSecretFe) 40
        (mkEntryState
          (lowerFnToSecretZeroize isSecretTestType secretTestLayouts progCombinedSecretFe fnConsumeHeapAndStackFe)
          [] []))
      42 1 = true := by
  decide

/-- Unlowered/buggy program freeing a `secret = true` heap `StackFe` via `del` WITHOUT `wipeFree`. -/
def fnNegMissingHeapWipe : FnDecl := {
  name := "negMissingHeapWipe"
  params := []
  resultOwn := .shared
  resultTy := .scalar
  body :=
    .letBind 10 .unique (.obj "StackFe") (.allocCtor 0 [] [0x42, 0, 0, 0] true)
    (.letBind 11 .shared .scalar (.lit 0)
    (.del 10
    (.ret 11)))
}

/-- Negative Control 1 (Missing heap wipe -> `.stuck .unwipedSecret` on `ImpureSemantics`):
    Freeing a `secret = true` heap allocation with any non-zero byte via `del` (instead of `wipeFree`)
    explicitly transitions to `.stuck .unwipedSecret` and is rejected by `checkSecretFn`. -/
theorem neg_control_secret_missing_heap_wipe :
    checkSecretFn isSecretTestType secretTestLayouts [fnNegMissingHeapWipe] fnNegMissingHeapWipe = false ∧
    stepsN [fnNegMissingHeapWipe] 10 (mkEntryState fnNegMissingHeapWipe [] []) =
      .stuck .unwipedSecret := by
  decide

/-- Buggy lowered program popping a lexical stack frame holding an unwiped `secret = true` `.stackLocal` slot. -/
def fnNegMissingStackWipe : FnDecl := {
  name := "negMissingStackWipe"
  params := []
  resultOwn := .shared
  resultTy := .scalar
  body :=
    .letBind 10 .unique (.obj "StackFe") (.sallocCtor 0 [] [0x42, 0, 0, 0] true)
    (.letBind 11 .shared .scalar (.lit 0)
    (.ret 11))
}

/-- Negative Control 2 (Missing `.stackLocal` wipe before frame pop -> `.stuck .unwipedSecret`):
    Returning from a lexical frame containing an unwiped `secret = true` `.stackLocal` allocation
    explicitly transitions to `.stuck .unwipedSecret` on `ImpureSemantics`. -/
theorem neg_control_secret_missing_stack_wipe :
    checkSecretFn isSecretTestType secretTestLayouts [fnNegMissingStackWipe] fnNegMissingStackWipe = false ∧
    stepsN [fnNegMissingStackWipe] 10 (mkEntryState fnNegMissingStackWipe [] []) =
      .stuck .unwipedSecret := by
  decide

/-- Buggy program writing a non-zero secret byte via `sset` AFTER `wipeStack` and then popping the frame. -/
def fnNegWriteAfterWipe : FnDecl := {
  name := "negWriteAfterWipe"
  params := []
  resultOwn := .shared
  resultTy := .scalar
  body :=
    .letBind 10 .unique (.obj "StackFe") (.sallocCtor 0 [] [0x42, 0, 0, 0] true)
    (.wipeStack 10
    (.letBind 11 .shared .scalar (.lit 0x99)
    (.sset 10 2 11
    (.ret 11))))
}

/-- Negative Control 3 (Write-after-wipe dirtying a zeroized `.stackLocal` secret slot -> `.stuck .unwipedSecret`):
    `ImpureSemantics` checks actual byte-level zeroization (`∀ b ∈ c.bytes, b = 0`) at the instant
    of lexical frame pop, catching any post-wipe write that leaves a non-zero secret byte. -/
theorem neg_control_secret_write_after_wipe :
    stepsN [fnNegWriteAfterWipe] 15 (mkEntryState fnNegWriteAfterWipe [] []) =
      .stuck .unwipedSecret := by
  decide

/-- Program attempting to downgrade an owned `@[secret]` `StackFe` via `inc` (`m_rc > 1` sharing). -/
def fnNegSecretIncDowngrade : FnDecl := {
  name := "negSecretIncDowngrade"
  params := [{ id := 1, ty := .obj "StackFe", own := .unique }]
  resultOwn := .shared
  resultTy := .scalar
  body :=
    .inc 1 1 false
    (.wipeFree 1
    (.letBind 2 .shared .scalar (.lit 0)
    (.ret 2)))
}

/-- Helper target function for closure-capture (`pap`) negative control. -/
def fnConsumeSecretTarget : FnDecl := {
  name := "consumeSecretTarget"
  params := [ { id := 1, ty := .obj "StackFe", own := .unique }
            , { id := 2, ty := .scalar, own := .shared } ]
  resultOwn := .shared
  resultTy := .scalar
  body := .dec 1 1 true (.ret 2)
}

/-- Program attempting to capture a non-downgradeable `@[secret]` `StackFe` inside a heap closure (`pap`). -/
def fnNegSecretPapCapture : FnDecl := {
  name := "negSecretPapCapture"
  params := [{ id := 1, ty := .obj "StackFe", own := .unique }]
  resultOwn := .shared
  resultTy := .obj "ClosTy"
  body :=
    .letBind 2 .shared (.obj "ClosTy") (.pap "consumeSecretTarget" [.var 1])
    (.ret 2)
}

/-- Program attempting to hoist a non-downgradeable `@[secret]` `StackFe` into a persistent `globalConst`. -/
def fnNegSecretGlobalConst : FnDecl := {
  name := "negSecretGlobalConst"
  params := []
  resultOwn := .shared
  resultTy := .scalar
  body :=
    .letBind 1 .shared (.obj "StackFe") (.globalConst 0 [1, 2, 3, 4])
    (.letBind 2 .shared .scalar (.sproj 0 1)
    (.ret 2))
}

/-- Negative Control 4 (`@[secret]` non-downgradeability enforcement across Layer 1 & Layer 3):
    1. `inc` on `@[secret]` `StackFe` is rejected by Layer 1 `checkFnDecl isSecretTestType` with `.E0003`,
       rejected by Layer 3 `checkSecretFn = false`, AND reaches `.stuck .aliasedMutation` (`m_rc = 2 != 1`)
       when `wipeFree` executes on `ImpureSemantics`!
    2. `pap` closure capture of `@[secret]` `StackFe` is rejected by Layer 1 with `.E0005` AND `checkSecretFn = false`.
    3. `globalConst` constant hoisting of `@[secret]` `StackFe` is rejected by Layer 1 with `.E0004` AND `checkSecretFn = false`. -/
theorem neg_control_secret_downgrade_rejected :
    (checkFnDecl isSecretTestType secretTestLayouts [fnNegSecretIncDowngrade] fnNegSecretIncDowngrade false).any
      (fun e => e.code == .E0003) = true ∧
    checkSecretFn isSecretTestType secretTestLayouts [fnNegSecretIncDowngrade] fnNegSecretIncDowngrade = false ∧
    stepsN [fnNegSecretIncDowngrade] 10
      (mkEntryState fnNegSecretIncDowngrade
        [{ alive := true, header := .heapRC 1, bytes := [9, 9, 9, 9], secret := true }]
        [(1, .ptr (.heap 0))]) = .stuck .aliasedMutation ∧
    (checkFnDecl isSecretTestType secretTestLayouts
      [fnConsumeSecretTarget, fnNegSecretPapCapture] fnNegSecretPapCapture false).any
      (fun e => e.code == .E0005) = true ∧
    checkSecretFn isSecretTestType secretTestLayouts
      [fnConsumeSecretTarget, fnNegSecretPapCapture] fnNegSecretPapCapture = false ∧
    (checkFnDecl isSecretTestType secretTestLayouts [fnNegSecretGlobalConst] fnNegSecretGlobalConst false).any
      (fun e => e.code == .E0004) = true ∧
    checkSecretFn isSecretTestType secretTestLayouts [fnNegSecretGlobalConst] fnNegSecretGlobalConst = false := by
  decide

end Lean.Compiler.LCNF.Verification
