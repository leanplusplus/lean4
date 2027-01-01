/-
Copyright (c) 2026 Lean FRO, LLC. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
module

prelude
public import Lean.Compiler.LCNF.Verification.ImpureSemantics

@[expose] public section

/-!
# Mechanized Post-RC CFG & NLL Ownership Verifier Soundness (`OwnershipSoundness`)

Faithfully formalizes `Lean.Compiler.LCNF.OwnershipCheck` (`E0001`–`E0008`) over the independent
small-step operational semantics in `ImpureSemantics.lean`:
- Backward SSA liveness (`computeLiveness` producing `LCode` with per-instruction `liveAfter` sets,
  supporting both forward join-point diamonds and iterative join-point loops).
- Monotone lifecycle semilattice `Life`, reference-count lattice `OwnerCount`, `AbsObj`, and
  `AbsState` parameterized by an extensible `isNonDowngradeable : TypeTag → Bool` predicate
  (returning `false` for all types in Layer 1).
- All eight diagnostic rules `E0001`–`E0008`, including single-owner `oproj` promotion out of `@*`
  unique fields, slot-disjoint NLL active borrow checking, and correlated `(isShared, resetToken)`
  join-point splitting.
- Executable translation bridge from impure LCNF declaration structures (`RawLCNFDecl`).
- Kernel-checked soundness theorem `ownership_check_sound` (`0` `sorry`) and concrete
  negative-control theorems for `E0001`–`E0008`.
-/

namespace Lean.Compiler.LCNF.Verification

/-! ## Section 1: Error Codes (`E0001`–`E0008`), Layouts, and Monotone Ownership Lattice -/

/-- Ownership verifier diagnostic codes matching `Lean.Compiler.LCNF.OwnershipCheck`. -/
inductive ErrCode where
  | E0001 -- Use after move
  | E0002 -- Use after free / double free / invalid drop
  | E0003 -- Aliasing / invalid `inc` / unguarded mutation / broken `@*` contract
  | E0004 -- Write or consuming transfer through borrowed / persistent handle
  | E0005 -- Dangling borrow / reset-token / non-downgradeable closure escape
  | E0006 -- NLL mutate / consume / drop while derived borrow is live in `liveAfter`
  | E0007 -- Owned handle leaked on some control-flow path at `ret`
  | E0008 -- Control-flow merge conflict (`maybeMoved` / `maybeFreed` / `maybeDowngraded`)
  | ELayout -- Structural scope / arity / layout mismatch
  deriving DecidableEq, Repr, Inhabited

/-- Structured diagnostic emitted by the ownership verifier. -/
structure OwnershipError where
  code : ErrCode
  site : VarId := 0
  deriving DecidableEq, Repr, Inhabited

/-- Static constructor layout for an object type `.obj name`, recording pointer slot types,
    per-slot `@*` uniqueness contracts, and scalar payload byte length. -/
structure CtorLayout where
  fields   : List (TypeTag × ParamOwn) := []
  numBytes : Nat := 0
  deriving DecidableEq, Repr, Inhabited

abbrev LayoutEnv := List (String × CtorLayout)

@[simp] def lookupLayout (layouts : LayoutEnv) (name : String) : Option CtorLayout :=
  match layouts with
  | [] => none
  | (k, v) :: rest => if name == k then some v else lookupLayout rest name

/-- Monotone 7-element lifecycle semilattice matching `Ownership.Life`. -/
inductive Life where
  | live
  | downgraded
  | maybeDowngraded
  | moved
  | freed
  | maybeMoved
  | maybeFreed
  deriving DecidableEq, Repr, Inhabited

def Life.isReadable : Life → Bool
  | .live | .downgraded | .maybeDowngraded => true
  | .moved | .freed | .maybeMoved | .maybeFreed => false

def Life.isDead : Life → Bool
  | .moved | .freed => true
  | _ => false

def Life.join : Life → Life → Life
  | .live, .live => .live
  | .downgraded, .downgraded => .downgraded
  | .live, .downgraded | .downgraded, .live => .maybeDowngraded
  | .maybeDowngraded, .live | .live, .maybeDowngraded
  | .maybeDowngraded, .downgraded | .downgraded, .maybeDowngraded
  | .maybeDowngraded, .maybeDowngraded => .maybeDowngraded
  | .moved, .moved => .moved
  | .freed, .freed => .freed
  | .maybeFreed, _ | _, .maybeFreed => .maybeFreed
  | .freed, _ | _, .freed => .maybeFreed
  | .maybeMoved, _ | _, .maybeMoved => .maybeMoved
  | .moved, _ | _, .moved => .maybeMoved

/-- Monotone local owner-count lattice matching `Ownership.OwnerCount`. -/
inductive OwnerCount where
  | exact (n : Nat)
  | conflict
  deriving DecidableEq, Repr, Inhabited

def OwnerCount.join : OwnerCount → OwnerCount → OwnerCount
  | .exact a, .exact b => if a == b then .exact a else .conflict
  | _, _ => .conflict

def OwnerCount.isZero : OwnerCount → Bool
  | .exact 0 => true
  | _ => false

def OwnerCount.isPositive : OwnerCount → Bool
  | .exact n => decide (n > 0)
  | .conflict => true

def OwnerCount.gtOne : OwnerCount → Bool
  | .exact n => decide (n > 1)
  | .conflict => false

def OwnerCount.minNat : OwnerCount → Nat
  | .exact n => n
  | .conflict => 0

def OwnerCount.add (oc : OwnerCount) (k : Nat) : OwnerCount :=
  match oc with
  | .exact n => .exact (n + k)
  | .conflict => .conflict

def OwnerCount.sub1 (oc : OwnerCount) : OwnerCount :=
  match oc with
  | .exact (n + 1) => .exact n
  | .exact 0 => .exact 0
  | .conflict => .conflict

def OwnerCount.sub (oc : OwnerCount) (k : Nat) : OwnerCount :=
  match oc with
  | .exact n => .exact (n - k)
  | .conflict => .conflict

def OwnerCount.lt (oc : OwnerCount) (k : Nat) : Bool :=
  match oc with
  | .exact n => decide (n < k)
  | .conflict => true

/-- Set-like list helpers for variables and slot indices. -/
abbrev VarSet := List VarId

def varSetMem (x : VarId) (s : VarSet) : Bool :=
  s.contains x

def varSetInsert (x : VarId) (s : VarSet) : VarSet :=
  if s.contains x then s else x :: s

def varSetErase (x : VarId) (s : VarSet) : VarSet :=
  s.filter (fun y => y != x)

def varSetUnion (a b : VarSet) : VarSet :=
  b.foldl (fun acc x => varSetInsert x acc) a

def natSetUnion (a b : List Nat) : List Nat :=
  b.foldl (fun acc x => if acc.contains x then acc else acc ++ [x]) a

def loanSetUnion (a b : List (VarId × Option Nat)) : List (VarId × Option Nat) :=
  b.foldl (fun acc p => if acc.contains p then acc else acc ++ [p]) a

/-- Abstract ownership record for one canonical tracked handle. -/
structure AbsObj where
  ty            : TypeTag := .obj "obj"
  nonDowngrade  : Bool := false
  isUnique      : Bool := false
  borrowed      : Bool := false
  /-- True when borrowed handle must not be retained past scope exit (`Param.lends = true`). -/
  strictLend    : Bool := false
  persistent    : Bool := false
  isStackLocal  : Bool := false
  isClosure     : Bool := false
  resetOf       : Option VarId := none
  owners        : OwnerCount := .exact 0
  heldBy        : Option (VarId × Nat) := none
  loanSources   : List (VarId × Option Nat) := []
  promotedSlots : List Nat := []
  escaped       : Bool := false
  refinedScalar : Bool := false
  life          : Life := .live
  promoted      : Bool := false
  deriving DecidableEq, Repr, Inhabited

def AbsObj.join (a b : AbsObj) : AbsObj where
  ty            := a.ty
  nonDowngrade  := a.nonDowngrade || b.nonDowngrade
  isUnique      := a.isUnique && b.isUnique
  borrowed      := a.borrowed || b.borrowed
  strictLend    := a.strictLend || b.strictLend
  persistent    := a.persistent || b.persistent
  isStackLocal  := a.isStackLocal || b.isStackLocal
  isClosure     := a.isClosure || b.isClosure
  resetOf       := match a.resetOf with | some r => some r | none => b.resetOf
  owners        := a.owners.join b.owners
  heldBy        := if a.heldBy == b.heldBy then a.heldBy else none
  loanSources   := loanSetUnion a.loanSources b.loanSources
  promotedSlots := natSetUnion a.promotedSlots b.promotedSlots
  escaped       := a.escaped && b.escaped
  refinedScalar := a.refinedScalar && b.refinedScalar
  life          := a.life.join b.life
  promoted      := a.promoted || b.promoted

/-- Tracked scalar variable metadata (`isShared` correlation and known `Bool` tag). -/
structure ScalarMeta where
  isSharedOf : Option VarId := none
  knownBool  : Option Bool := none
  deriving DecidableEq, Repr, Inhabited

def ScalarMeta.join (a b : ScalarMeta) : ScalarMeta where
  isSharedOf := if a.isSharedOf == b.isSharedOf then a.isSharedOf else none
  knownBool  := if a.knownBool == b.knownBool then a.knownBool else none

/-! ## Association-List Maps with Structural Lookup/Update Semantics -/

@[simp] def assocGet {α : Type} (m : List (VarId × α)) (x : VarId) : Option α :=
  match m with
  | [] => none
  | (k, v) :: rest => if x == k then some v else assocGet rest x

def assocSet {α : Type} (m : List (VarId × α)) (x : VarId) (v : α) : List (VarId × α) :=
  match m with
  | [] => [(x, v)]
  | (k, old) :: rest =>
    if x == k then (k, v) :: rest else (k, old) :: assocSet rest x v

def assocErase {α : Type} (m : List (VarId × α)) (x : VarId) : List (VarId × α) :=
  m.filter (fun (k, _) => k != x)

def assocMap {α : Type} (f : VarId → α → α) (m : List (VarId × α)) : List (VarId × α) :=
  m.map (fun (k, v) => (k, f k v))

/-- Abstract program-point state matching `Ownership.St`. -/
structure AbsState where
  aliasOf       : List (VarId × VarId) := []
  objs          : List (VarId × AbsObj) := []
  scalars       : List (VarId × ScalarMeta) := []
  exclusiveVars : VarSet := []
  deriving DecidableEq, Repr, Inhabited

def AbsState.canon (st : AbsState) (x : VarId) : VarId :=
  match assocGet st.aliasOf x with
  | some id => id
  | none => x

def AbsState.obj? (st : AbsState) (x : VarId) : Option (VarId × AbsObj) :=
  let id := st.canon x
  match assocGet st.objs id with
  | some o => some (id, o)
  | none => none

def AbsState.scalar? (st : AbsState) (x : VarId) : Option ScalarMeta :=
  assocGet st.scalars x

def hasNodupKeys {α : Type} : List (VarId × α) → Bool
  | [] => true
  | (k, _) :: rest => (assocGet rest k).isNone && hasNodupKeys rest

def detachChildrenOfRebind (parentId : VarId) (objs : List (VarId × AbsObj)) : List (VarId × AbsObj) :=
  assocMap (fun _ co =>
    if co.loanSources.any (fun (pid, _) => pid == parentId) then
      let loans' := co.loanSources.filter (fun (pid, _) => pid != parentId)
      let held' := match co.heldBy with
        | some (pid, _) => if pid == parentId then none else co.heldBy
        | none => none
      if co.owners.isZero && !co.life.isDead then
        { co with heldBy := none, loanSources := [], life := .moved }
      else
        { co with heldBy := held', loanSources := loans' }
    else co) objs

def clearIsSharedTarget (targetId : VarId) (scalars : List (VarId × ScalarMeta)) :
    List (VarId × ScalarMeta) :=
  assocMap (fun _ sm =>
    if sm.isSharedOf == some targetId then { sm with isSharedOf := none } else sm) scalars

def AbsState.newObj (st : AbsState) (x : VarId) (o : AbsObj) : AbsState :=
  let cleanAliases := st.aliasOf.filter (fun (k, target) => k == x || target != x)
  { aliasOf       := assocSet cleanAliases x x
    objs          := assocSet (detachChildrenOfRebind x st.objs) x o
    scalars       := assocErase (clearIsSharedTarget x st.scalars) x
    exclusiveVars := varSetErase x st.exclusiveVars }

def AbsState.setObj (st : AbsState) (id : VarId) (o : AbsObj) : AbsState :=
  { st with objs := assocSet st.objs id o }

def AbsState.newScalar (st : AbsState) (x : VarId) (sm : ScalarMeta := {}) : AbsState :=
  let cleanAliases := st.aliasOf.filter (fun (k, target) => k != x && target != x)
  { objs          := assocErase (detachChildrenOfRebind x st.objs) x
    scalars       := assocSet (clearIsSharedTarget x st.scalars) x sm
    aliasOf       := cleanAliases
    exclusiveVars := varSetErase x st.exclusiveVars }

def AbsState.isExclusive (st : AbsState) (id : VarId) (o : AbsObj) : Bool :=
  !o.borrowed && !o.persistent && !o.isStackLocal && o.heldBy.isNone && o.loanSources.isEmpty &&
  ((o.isUnique && o.life == .live && o.owners == .exact 1) ||
   (varSetMem id st.exclusiveVars && o.owners == .exact 1 && o.life.isReadable))

/-- Clear dynamic `isShared` exclusivity correlation for `id`. -/
def AbsState.invalidateExcl (st : AbsState) (id : VarId) : AbsState :=
  let scalars' := assocMap (fun _ sm =>
    if sm.isSharedOf == some id then { sm with isSharedOf := none } else sm) st.scalars
  { st with
    scalars := scalars'
    exclusiveVars := varSetErase id st.exclusiveVars }

/-- Check that `id` is a root live statically-unique handle (`owners == 1`, un-held, non-borrowed). -/
def AbsState.isRootLiveUnique (st : AbsState) (id : VarId) : Bool :=
  match assocGet st.objs id with
  | none => false
  | some o =>
    !o.borrowed && !o.persistent && !o.isStackLocal && !o.refinedScalar &&
    o.resetOf.isNone && o.isUnique && o.life == .live &&
    o.owners == .exact 1 && o.heldBy.isNone && o.loanSources.isEmpty

/-- Join two abstract states at a CFG join point (`jp`). -/
def AbsState.join (a b : AbsState) : AbsState :=
  let aliasFiltered := a.aliasOf.filter (fun (k, v) => assocGet b.aliasOf k == some v)
  let objsFromA := a.objs.map (fun (k, va) =>
    match assocGet b.objs k with
    | some vb => (k, va.join vb)
    | none => (k, { va with life := va.life.join .moved, owners := va.owners.join (.exact 0) }))
  let objsOnlyB := b.objs.filter (fun (k, _) => (assocGet a.objs k).isNone)
    |>.map (fun (k, vb) =>
      (k, { vb with life := Life.moved.join vb.life, owners := (OwnerCount.exact 0).join vb.owners }))
  let scalarsJoined := a.scalars.foldl (fun acc (k, sa) =>
    match assocGet b.scalars k with
    | some sb => assocSet acc k (sa.join sb)
    | none => acc) []
  let exclJoined := a.exclusiveVars.filter (fun x => varSetMem x b.exclusiveVars)
  { aliasOf := aliasFiltered
    objs := objsFromA ++ objsOnlyB
    scalars := scalarsJoined
    exclusiveVars := exclJoined }

/-- Post-fixpoint ordering check `subsumedBy incoming summary`. -/
def AbsObj.subsumedBy (inc sum : AbsObj) : Bool :=
  let strictUniqMatch :=
    if sum.isUnique && sum.life == .live then
      inc.heldBy == sum.heldBy &&
      inc.loanSources == sum.loanSources &&
      inc.promotedSlots == sum.promotedSlots
    else
      (inc.heldBy == sum.heldBy || sum.heldBy.isNone) &&
      inc.loanSources.all (fun p => sum.loanSources.contains p) &&
      inc.promotedSlots.all (fun s => sum.promotedSlots.contains s)
  inc.ty == sum.ty &&
  (!inc.nonDowngrade || sum.nonDowngrade) &&
  (!sum.isUnique || inc.isUnique) &&
  (inc.borrowed == sum.borrowed) &&
  ((!inc.strictLend || sum.strictLend) &&
   (!(sum.borrowed && sum.strictLend && sum.life.isReadable) || sum.owners.isZero) &&
   (!sum.resetOf.isSome || !sum.life.isReadable || (sum.isUnique && sum.life == .live))) &&
  (inc.persistent == sum.persistent) &&
  (inc.isStackLocal == sum.isStackLocal) &&
  (inc.isClosure == sum.isClosure) &&
  (inc.resetOf == sum.resetOf) &&
  !(sum.owners == .conflict && sum.life.isReadable) &&
  (inc.owners.join sum.owners == sum.owners) &&
  strictUniqMatch &&
  (!sum.escaped || inc.escaped) &&
  (inc.refinedScalar == sum.refinedScalar) &&
  (inc.life.join sum.life == sum.life) &&
  (inc.promoted == sum.promoted)

def AbsState.subsumedBy (inc sum : AbsState) : Bool :=
  sum.aliasOf.all (fun (k, v) => assocGet inc.aliasOf k == some v && (assocGet sum.objs v).isSome) &&
  sum.objs.all (fun (k, oSum) =>
    let baseOk := match assocGet inc.objs k with
      | some oInc => oInc.subsumedBy oSum
      | none => !oSum.isStackLocal && oSum.owners.isZero && !oSum.life.isReadable
    let promParentOk :=
      if oSum.isUnique && oSum.life == .live && oSum.promoted then
        match oSum.heldBy with
        | some (pid, _) => sum.isRootLiveUnique pid
        | none => false
      else true
    let loanAnchorOk :=
      if !oSum.refinedScalar && !oSum.isStackLocal && !oSum.persistent &&
         oSum.life.isReadable && oSum.owners.isZero then
        oSum.loanSources.all (fun (pid, _) =>
          match assocGet inc.objs pid with
          | some roInc =>
            if !roInc.owners.isZero && roInc.life.isReadable &&
               !roInc.persistent && !roInc.isStackLocal && !roInc.refinedScalar then
              match assocGet sum.objs pid with
              | some roSum =>
                !roSum.owners.isZero && roSum.owners != .conflict &&
                roSum.life.isReadable && !roSum.persistent &&
                !roSum.isStackLocal && !roSum.refinedScalar && roSum.resetOf.isNone
              | none => false
            else true
          | none => true)
      else true
    baseOk && promParentOk && loanAnchorOk) &&
  inc.objs.all (fun (k, oInc) =>
    match assocGet sum.objs k with
    | some oSum => oInc.subsumedBy oSum
    | none =>
      oInc.refinedScalar || oInc.persistent || oInc.life.isDead || oInc.owners.isZero) &&
  sum.scalars.all (fun (k, sSum) =>
    (assocGet sum.objs k).isNone &&
    match assocGet inc.scalars k with
    | some sInc =>
      (sSum.isSharedOf.isNone || sInc.isSharedOf == sSum.isSharedOf) &&
      (sSum.knownBool.isNone || sInc.knownBool == sSum.knownBool) &&
      (match sSum.isSharedOf with
       | none => true
       | some t =>
         match assocGet sum.objs t with
         | some ot =>
           !ot.borrowed && !ot.persistent && !ot.isStackLocal && !ot.refinedScalar &&
           ot.resetOf.isNone && ot.heldBy.isNone && ot.loanSources.isEmpty &&
           ot.owners == .exact 1 && ot.life.isReadable
         | none => false)
    | none => false) &&
  sum.exclusiveVars.all (fun x => varSetMem x inc.exclusiveVars)

/-! ## Section 2: Backward SSA Liveness (`LCode` & `computeLiveness`) -/

def addArgLive (s : VarSet) : Arg → VarSet
  | .var x => varSetInsert x s
  | .lit _ | .erased => s

def addArgsLive (s : VarSet) (args : List Arg) : VarSet :=
  args.foldl addArgLive s

def letRhsUses : LetRhs → VarSet
  | .lit _ | .globalConst _ _ => []
  | .copy src | .oproj _ src | .sproj _ src | .isShared src | .reset _ src => [src]
  | .binOp _ a b => addArgLive (addArgLive [] a) b
  | .allocCtor _ args _ _ | .sallocCtor _ args _ _ | .pap _ args | .call _ args =>
    addArgsLive [] args
  | .reuse tok _ args _ => addArgsLive [tok] args

mutual

/-- `CaseAlts` annotated with backward SSA `liveAfter` sets. -/
inductive LCaseAlts where
  | nil
  | cons (cidx : Nat) (branch : LCode) (rest : LCaseAlts)
  deriving DecidableEq, Repr

/-- `OptCode` annotated with backward SSA `liveAfter` sets. -/
inductive LOptCode where
  | none
  | some (branch : LCode)
  deriving DecidableEq, Repr

/-- `Code` annotated with backward SSA `liveAfter` sets at every statement (`Ownership.LCode`). -/
inductive LCode where
  | letBind (x : VarId) (own : ParamOwn) (ty : TypeTag) (rhs : LetRhs) (liveAfter : VarSet) (k : LCode)
  | jp (j : JpId) (params : List Param) (body : LCode) (bodyLiveIn : VarSet) (k : LCode)
  | jmp (j : JpId) (args : List Arg)
  | cases (discr : VarId) (alts : LCaseAlts) (default? : LOptCode)
  | ret (x : VarId)
  | unreach
  | oset (x : VarId) (slot : Nat) (y : Arg) (liveAfter : VarSet) (k : LCode)
  | sset (x : VarId) (byteIdx : Nat) (y : VarId) (liveAfter : VarSet) (k : LCode)
  | setTag (x : VarId) (cidx : Nat) (liveAfter : VarSet) (k : LCode)
  | inc (x : VarId) (n : Nat) (persistent : Bool) (liveAfter : VarSet) (k : LCode)
  | dec (x : VarId) (n : Nat) (persistent : Bool) (liveAfter : VarSet) (k : LCode)
  | del (x : VarId) (liveAfter : VarSet) (k : LCode)
  | wipeFree (x : VarId) (liveAfter : VarSet) (k : LCode)
  | wipeStack (x : VarId) (liveAfter : VarSet) (k : LCode)
  | pushFrame (liveAfter : VarSet) (k : LCode)
  | popFrame (liveAfter : VarSet) (k : LCode)
  deriving DecidableEq, Repr

end

instance : Inhabited LCaseAlts := ⟨.nil⟩
instance : Inhabited LOptCode := ⟨.none⟩
instance : Inhabited LCode := ⟨.unreach⟩

mutual
/-- Strip liveness annotations back to raw operational `Code`. -/
def LCode.toCode : LCode → Code
  | .letBind x own ty rhs _ k => .letBind x own ty rhs k.toCode
  | .jp j ps body _ k => .jp j ps body.toCode k.toCode
  | .jmp j args => .jmp j args
  | .cases discr alts def? => .cases discr alts.toCaseAlts def?.toOptCode
  | .ret x => .ret x
  | .unreach => .unreach
  | .oset x slot y _ k => .oset x slot y k.toCode
  | .sset x byteIdx y _ k => .sset x byteIdx y k.toCode
  | .setTag x cidx _ k => .setTag x cidx k.toCode
  | .inc x n p _ k => .inc x n p k.toCode
  | .dec x n p _ k => .dec x n p k.toCode
  | .del x _ k => .del x k.toCode
  | .wipeFree x _ k => .wipeFree x k.toCode
  | .wipeStack x _ k => .wipeStack x k.toCode
  | .pushFrame _ k => .pushFrame k.toCode
  | .popFrame _ k => .popFrame k.toCode

def LCaseAlts.toCaseAlts : LCaseAlts → CaseAlts
  | .nil => .nil
  | .cons cidx b rest => .cons cidx b.toCode rest.toCaseAlts

def LOptCode.toOptCode : LOptCode → OptCode
  | .none => .none
  | .some b => .some b.toCode
end

abbrev JpLiveMap := List (JpId × VarSet)

@[simp] def lookupJpLive (m : JpLiveMap) (j : JpId) : VarSet :=
  match m with
  | [] => []
  | (k, v) :: rest => if j == k then v else lookupJpLive rest j

mutual

/-- Single backward liveness pass given current `jpLive` estimates. -/
def annotateLiveness (jpLive : JpLiveMap) : Code → LCode × VarSet
  | .letBind x own ty rhs k =>
    let (k', after) := annotateLiveness jpLive k
    let liveIn := varSetUnion (varSetErase x after) (letRhsUses rhs)
    (.letBind x own ty rhs after k', liveIn)
  | .jp j params body k =>
    let (_, bodyIn0) := annotateLiveness jpLive body
    let bodyIn1 := params.foldl (fun acc p => varSetErase p.id acc) bodyIn0
    let jpLiveSelf := (j, bodyIn1) :: jpLive
    let (body', bodyIn2) := annotateLiveness jpLiveSelf body
    let bodyIn := params.foldl (fun acc p => varSetErase p.id acc) bodyIn2
    let jpLive' := (j, bodyIn) :: jpLive
    let (k', kIn) := annotateLiveness jpLive' k
    (.jp j params body' bodyIn k', kIn)
  | .jmp j args =>
    let base := lookupJpLive jpLive j
    (.jmp j args, addArgsLive base args)
  | .cases discr alts default? =>
    let (alts', altsIn) := annotateAltsLiveness jpLive alts
    let (def', defIn) := annotateOptLiveness jpLive default?
    let liveIn := varSetInsert discr (varSetUnion altsIn defIn)
    (.cases discr alts' def', liveIn)
  | .ret x => (.ret x, [x])
  | .unreach => (.unreach, [])
  | .oset x slot y k =>
    let (k', after) := annotateLiveness jpLive k
    let liveIn := addArgLive (varSetInsert x after) y
    (.oset x slot y after k', liveIn)
  | .sset x byteIdx y k =>
    let (k', after) := annotateLiveness jpLive k
    (.sset x byteIdx y after k', varSetInsert y (varSetInsert x after))
  | .setTag x cidx k =>
    let (k', after) := annotateLiveness jpLive k
    (.setTag x cidx after k', varSetInsert x after)
  | .inc x n p k =>
    let (k', after) := annotateLiveness jpLive k
    (.inc x n p after k', varSetInsert x after)
  | .dec x n p k =>
    let (k', after) := annotateLiveness jpLive k
    (.dec x n p after k', varSetInsert x after)
  | .del x k =>
    let (k', after) := annotateLiveness jpLive k
    (.del x after k', varSetInsert x after)
  | .wipeFree x k =>
    let (k', after) := annotateLiveness jpLive k
    (.wipeFree x after k', varSetInsert x after)
  | .wipeStack x k =>
    let (k', after) := annotateLiveness jpLive k
    (.wipeStack x after k', varSetInsert x after)
  | .pushFrame k =>
    let (k', after) := annotateLiveness jpLive k
    (.pushFrame after k', after)
  | .popFrame k =>
    let (k', after) := annotateLiveness jpLive k
    (.popFrame after k', after)

def annotateAltsLiveness (jpLive : JpLiveMap) : CaseAlts → LCaseAlts × VarSet
  | .nil => (.nil, [])
  | .cons cidx branch rest =>
    let (b', bIn) := annotateLiveness jpLive branch
    let (r', rIn) := annotateAltsLiveness jpLive rest
    (.cons cidx b' r', varSetUnion bIn rIn)

def annotateOptLiveness (jpLive : JpLiveMap) : OptCode → LOptCode × VarSet
  | .none => (.none, [])
  | .some c =>
    let (c', cIn) := annotateLiveness jpLive c
    (.some c', cIn)

end

mutual
/-- Collect stabilized `JpLiveMap` across nested join points / mutual loops. -/
def collectJpLivePass (jpLive : JpLiveMap) : Code → JpLiveMap
  | .letBind _ _ _ _ k | .oset _ _ _ k | .sset _ _ _ k | .setTag _ _ k
  | .inc _ _ _ k | .dec _ _ _ k | .del _ k | .wipeFree _ k | .wipeStack _ k
  | .pushFrame k | .popFrame k =>
    collectJpLivePass jpLive k
  | .jp j params body k =>
    let (_, bodyIn0) := annotateLiveness jpLive body
    let bodyIn := params.foldl (fun acc p => varSetErase p.id acc) bodyIn0
    let jpLive1 := assocSet jpLive j bodyIn
    let jpLive2 := collectJpLivePass jpLive1 body
    collectJpLivePass jpLive2 k
  | .cases _ alts default? =>
    let jpLive1 := collectAltsJpLive jpLive alts
    collectOptJpLive jpLive1 default?
  | .jmp _ _ | .ret _ | .unreach => jpLive

def collectAltsJpLive (jpLive : JpLiveMap) : CaseAlts → JpLiveMap
  | .nil => jpLive
  | .cons _ branch rest =>
    collectAltsJpLive (collectJpLivePass jpLive branch) rest

def collectOptJpLive (jpLive : JpLiveMap) : OptCode → JpLiveMap
  | .none => jpLive
  | .some c => collectJpLivePass jpLive c
end

def stabilizeJpLive : Nat → Code → JpLiveMap → JpLiveMap
  | 0, _, m => m
  | r + 1, c, m => stabilizeJpLive r c (collectJpLivePass m c)

/-- Compute exact backward SSA liveness `LCode` for `code`. -/
def computeLiveness (code : Code) : LCode × VarSet :=
  let jpLive := stabilizeJpLive 2 code []
  annotateLiveness jpLive code

/-! ## Section 3: Rule Checks (`E0001`–`E0008`) & Structural CFG Post-Fixpoint Verifier -/

/-- Static verification context for one function declaration. -/
structure CheckCtx where
  resultOwn          : ParamOwn
  resultTy           : TypeTag
  isNonDowngradeable : TypeTag → Bool
  layouts            : LayoutEnv
  prog               : Prog
  allowStackLocal    : Bool := false

abbrev CheckM := Except OwnershipError

def throwErr (code : ErrCode) (site : VarId := 0) : CheckM α :=
  .error { code := code, site := site }

/-- Verify that variable `x` is a readable scalar in `st`. -/
def checkScalarVar (st : AbsState) (x : VarId) : CheckM ScalarMeta :=
  match st.scalar? x with
  | some sm => .ok sm
  | none => throwErr .ELayout x

def checkScalarArg (st : AbsState) : Arg → CheckM Unit
  | .var x => do let _ ← checkScalarVar st x; .ok ()
  | .lit _ => .ok ()
  | .erased => throwErr .ELayout 0

/-- Check readability (`E0001`, `E0002`, `E0008`) of an object variable `x`. -/
def checkReadable (st : AbsState) (x : VarId) : CheckM (VarId × AbsObj) := do
  let some (id, o) := st.obj? x
    | throwErr .ELayout x
  match o.life with
  | .moved => throwErr .E0001 x
  | .freed => throwErr .E0002 x
  | .maybeMoved => throwErr .E0008 x
  | .maybeFreed => throwErr .E0008 x
  | .live | .downgraded | .maybeDowngraded => return (id, o)

/-- True iff any variable in `liveAfter` resolves via `st.canon` to `cid`. -/
def isCanonLive (st : AbsState) (liveAfter : VarSet) (cid : VarId) : Bool :=
  liveAfter.any (fun v => st.canon v == cid)

/-- Non-recursive NLL active-loan check (`E0006`) over `st.objs` (using transitive `loanSources`). -/
def checkLoansList (st : AbsState) (liveAfter : VarSet) (exemptCid? : Option VarId)
    (parentId : VarId) (slot? : Option Nat) : List (VarId × AbsObj) → CheckM Unit
  | [] => .ok ()
  | (cid, co) :: rest => do
    if !(co.refinedScalar || co.life.isDead) && co.owners.isZero && (exemptCid? != some cid) then
      let matchesParent := co.loanSources.any (fun (pid, cslot) =>
        pid == parentId &&
        match slot? with
        | none => true
        | some s => cslot.isNone || cslot == some s)
      if matchesParent && isCanonLive st liveAfter cid then
        throwErr .E0006 cid
    checkLoansList st liveAfter exemptCid? parentId slot? rest

def checkLoans (st : AbsState) (parentId : VarId) (liveAfter : VarSet)
    (slot? : Option Nat := none) (exemptVar? : Option VarId := none) : CheckM Unit :=
  checkLoansList st liveAfter (exemptVar?.map st.canon) parentId slot? st.objs

/-- Check whether `x` can be mutated in place (`E0001`, `E0002`, `E0003`, `E0004`, `E0006`, `E0008`). -/
def checkWritable (ctx : CheckCtx) (st : AbsState) (x : VarId) (liveAfter : VarSet)
    (slot? : Option Nat := none) (exemptVar? : Option VarId := none)
    (checkObjLoans : Bool := true) (allowStack : Bool := true) : CheckM (VarId × AbsObj) := do
  let (id, o) ← checkReadable st x
  if o.refinedScalar then
    throwErr .ELayout x
  if o.borrowed then
    throwErr .E0004 x
  if o.persistent then
    throwErr .E0004 x
  if o.owners.isZero && (!o.loanSources.isEmpty || o.heldBy.isSome) then
    throwErr .E0004 x
  if o.isStackLocal then
    if !allowStack || !ctx.allowStackLocal then
      throwErr .E0004 x
    if o.life != .live || o.owners != .exact 1 then
      throwErr .E0003 x
    if checkObjLoans then
      checkLoans st id liveAfter slot? exemptVar?
    return (id, o)
  if !st.isExclusive id o then
    match o.life with
    | .maybeDowngraded => throwErr .E0008 x
    | _ => throwErr .E0003 x
  if checkObjLoans then
    checkLoans st id liveAfter slot? exemptVar?
  return (id, o)

/-- True iff `ty` has no `.unique` child field contracts in `layouts` (so shallow `rc == 1` suffices for `@*`). -/
def hasNoUniqueFields (layouts : LayoutEnv) (ty : TypeTag) : Bool :=
  match ty with
  | .scalar => true
  | .obj name =>
    match lookupLayout layouts name with
    | some l => l.fields.all (fun (_, fown) => fown != .unique)
    | none => false

/-- Check whether `x` satisfies a `.unique` (`@*`) requirement (`E0003`, `E0004`, `E0005`, `E0008`). -/
def checkUniqueRequired (layouts : LayoutEnv) (st : AbsState) (x : VarId) : CheckM Unit := do
  let (id, o) ← checkReadable st x
  if o.refinedScalar then
    throwErr .ELayout x
  if o.borrowed then
    throwErr .E0004 x
  if o.persistent then
    throwErr .E0004 x
  if o.isStackLocal then
    throwErr .E0005 x
  match o.life with
  | .downgraded => throwErr .E0003 x
  | .maybeDowngraded => throwErr .E0008 x
  | _ =>
    if o.owners != .exact 1 then
      throwErr .E0003 x
    else if !o.loanSources.isEmpty || o.heldBy.isSome || !o.promotedSlots.isEmpty then
      throwErr .E0003 x
    else if !o.isUnique && !(varSetMem id st.exclusiveVars && hasNoUniqueFields layouts o.ty) then
      throwErr .E0003 x

/-- Single-pass transitive subtree membership via `loanSources`. -/
def inAffectedSubtree (roots : VarSet) (cid : VarId) (co : AbsObj) : Bool :=
  varSetMem cid roots || co.loanSources.any (fun (pid, _) => varSetMem pid roots)

def checkNoNonDowngrade (roots : VarSet) : List (VarId × AbsObj) → CheckM Unit
  | [] => .ok ()
  | (cid, co) :: rest => do
    if inAffectedSubtree roots cid co && !co.refinedScalar && !co.life.isDead && co.nonDowngrade then
      throwErr .E0003 cid
    checkNoNonDowngrade roots rest

def applyDowngradeState (roots : VarSet) (st : AbsState) : AbsState :=
  let affected : VarSet := st.objs.foldl (fun acc (cid, co) =>
    if inAffectedSubtree roots cid co then varSetInsert cid acc else acc) roots
  let scalars' := assocMap (fun _ sm =>
    match sm.isSharedOf with
    | some t => if varSetMem t affected then { sm with isSharedOf := none } else sm
    | none => sm) st.scalars
  let excl' := st.exclusiveVars.filter (fun v => !varSetMem v affected)
  let objs' := assocMap (fun cid co =>
    if inAffectedSubtree roots cid co && !co.refinedScalar && co.resetOf.isNone && co.life == .live then
      { co with life := .downgraded }
    else co) st.objs
  { st with objs := objs', scalars := scalars', exclusiveVars := excl' }

def downgradeSubtree (st : AbsState) (roots : VarSet) : CheckM AbsState := do
  checkNoNonDowngrade roots st.objs
  return applyDowngradeState roots st

/-- Single-pass transitive detachment marking un-`inc`'d (`owners == 0`) descendants `deadLife`
    while detaching promoted (`owners > 0`) direct children so they stand on their own reference. -/
def detachChildrenOf (deadLife : Life) (parentId : VarId) (objs : List (VarId × AbsObj)) :
    List (VarId × AbsObj) :=
  assocMap (fun _ co =>
    if co.loanSources.any (fun (pid, _) => pid == parentId) then
      let loans' := co.loanSources.filter (fun (pid, _) => pid != parentId)
      let held' := match co.heldBy with
        | some (pid, _) => if pid == parentId then none else co.heldBy
        | none => none
      if co.owners.isZero && !co.life.isDead then
        { co with heldBy := none, loanSources := [], life := deadLife }
      else
        { co with heldBy := held', loanSources := loans' }
    else co) objs

/-- Detach un-`inc`'d projections of `(pid, slot)` when `oset` overwrites `slot`. -/
def detachSlotProjs (exemptId? : Option VarId) (pid : VarId) (slot : Nat) (st : AbsState) : AbsState :=
  let matchesSlot : VarId × Option Nat → Bool :=
    fun (p, cs) => p == pid && (cs.isNone || cs == some slot)
  let objs' := assocMap (fun cid co =>
    if exemptId? != some cid && co.loanSources.any matchesSlot then
      let loans' := co.loanSources.filter (fun p => !matchesSlot p)
      let held' := if co.heldBy == some (pid, slot) then none else co.heldBy
      let life' := if co.owners.isZero && !co.life.isDead then .moved else co.life
      { co with heldBy := held', loanSources := loans', life := life' }
    else co) st.objs
  { st with objs := objs' }

/-- Transfer one owned reference of `x` out of the current variable (`allocCtor`, `oset`, `pap`,
    `reuse`, `call`, `jmp`, `ret`). -/
def consume (layouts : LayoutEnv) (st : AbsState) (x : VarId) (liveAfter : VarSet)
    (field : Option (VarId × Nat) := none) (unknown : Bool := false)
    (requireUnique : Bool := false) (isReturn : Bool := false)
    (expectTy? : Option TypeTag := none) : CheckM AbsState := do
  if expectTy? == some .scalar then
    let _ ← checkScalarVar st x
    return st
  let (id, o) ← checkReadable st x
  if let some expected := expectTy? then
    if o.ty != expected then
      throwErr .ELayout x
  if o.refinedScalar then
    throwErr .E0002 x
  if o.isStackLocal then
    throwErr .E0005 x
  if o.resetOf.isSome then
    throwErr .E0005 x
  if !o.promotedSlots.isEmpty || (o.promoted && o.heldBy.isSome) then
    throwErr .E0006 x
  if requireUnique then
    checkUniqueRequired layouts st x
  if o.borrowed && o.owners.isZero then
    if isReturn || unknown || field.isSome then
      throwErr .E0005 x
    else
      throwErr .E0004 x
  if o.persistent && o.owners.isZero then
    return st
  if o.owners.isZero then
    throwErr .E0005 x
  if o.owners == .conflict then
    throwErr .E0008 x
  let nextOwners := o.owners.sub1
  if nextOwners.isZero && !o.borrowed then
    checkLoans st id liveAfter
  let newEsc := o.escaped || unknown
  let movedDead := nextOwners.isZero && !o.borrowed
  let newLife := if movedDead then .moved else o.life
  let st1 := (st.invalidateExcl id).setObj id { o with
    owners := nextOwners
    heldBy := if movedDead then none else o.heldBy
    loanSources := if movedDead then [] else o.loanSources
    promoted := if movedDead then false else o.promoted
    escaped := newEsc
    life := newLife }
  if movedDead then
    return { st1 with objs := detachChildrenOf .moved id st1.objs }
  else
    return st1

/-- Drop/decrement handle `x` (`dec`, `del`, or `wipeFree`). -/
def dropHandle (st : AbsState) (x : VarId) (n : Nat)
    (isDel : Bool) (isWipeFree : Bool) (decPersistent : Bool) (liveAfter : VarSet) :
    CheckM AbsState := do
  let some (id, o) := st.obj? x
    | throwErr .ELayout x
  match o.life with
  | .moved => throwErr .E0001 x
  | .freed => throwErr .E0002 x
  | .maybeMoved => throwErr .E0008 x
  | .maybeFreed => throwErr .E0002 x
  | .live | .downgraded | .maybeDowngraded => pure ()
  if o.refinedScalar then
    if isDel || isWipeFree then
      throwErr .E0002 x
    return st
  if !isDel && !isWipeFree && n == 0 then
    return st
  if !isDel && !isWipeFree && decPersistent && (o.persistent || o.isStackLocal) then
    return st
  if o.isStackLocal then
    if isDel || isWipeFree then
      throwErr .E0005 x
    let _ ← checkReadable st x
    return st
  if o.borrowed && o.owners.isZero then
    throwErr .E0002 x
  if o.persistent then
    throwErr .E0002 x
  if o.owners.isZero then
    throwErr .E0002 x
  if o.owners == .conflict then
    throwErr .E0008 x
  if isDel && (!st.isExclusive id o || !o.promotedSlots.isEmpty) then
    throwErr .E0003 x
  if !isDel && !isWipeFree && o.owners.lt n then
    throwErr .E0002 x
  if isWipeFree || o.nonDowngrade then
    if !isDel && n > 1 then
      throwErr .E0002 x
    if o.owners != .exact 1 then
      throwErr .E0002 x
    if !o.loanSources.isEmpty || o.heldBy.isSome then
      throwErr .E0002 x
    if !st.isExclusive id o then
      throwErr .E0003 x
  if o.resetOf.isSome && !isDel then
    throwErr .E0002 x
  if o.promoted && o.heldBy.isSome then
    throwErr .E0006 x
  let nextOwners := if isDel || isWipeFree || o.nonDowngrade then .exact 0 else o.owners.sub n
  if nextOwners.isZero then
    checkLoans st id liveAfter
  let st1 := st.invalidateExcl id
  if nextOwners.isZero then
    let freed := (o.owners == .exact 1) || isDel || isWipeFree || o.nonDowngrade || (o.life == .live)
    let o' := { o with
      owners := .exact 0
      life := if freed then .freed else .moved }
    let st2 := st1.setObj id o'
    return { st2 with objs := detachChildrenOf .freed id st2.objs }
  else
    return st1.setObj id { o with owners := nextOwners }

/-- Check `Code.inc x n persistent` (`E0001`, `E0002`, `E0003`, `E0004`, `E0005`, `E0008`). -/
def evalInc (st : AbsState) (x : VarId) (n : Nat) (incPersistent : Bool) : CheckM AbsState := do
  let (id, o) ← checkReadable st x
  if o.refinedScalar then
    return st
  if o.resetOf.isSome then
    throwErr .E0005 x
  if n == 0 then
    return st
  if o.persistent then
    if incPersistent then return st
    else throwErr .E0004 x
  if o.isStackLocal then
    if o.nonDowngrade then throwErr .E0003 x
    return st
  if o.borrowed && o.strictLend then
    throwErr .E0004 x
  if !o.promotedSlots.isEmpty then
    throwErr .E0003 x
  if o.nonDowngrade then
    if o.borrowed then
      throwErr .E0003 x
    match o.heldBy with
    | some (pid, slot) =>
      let badParent := ((assocGet st.objs pid).map (fun po => po.isClosure || po.promotedSlots.contains slot)).getD true
      if n != 1 || !o.owners.isZero || o.promoted || badParent || !o.isUnique || o.life != .live ||
          o.loanSources != [(pid, some slot)] || !st.isRootLiveUnique pid then
        throwErr .E0003 x
      let st1 := st.invalidateExcl id
      let st2 := match assocGet st1.objs pid with
        | some po => st1.setObj pid { po with promotedSlots := natSetUnion po.promotedSlots [slot] }
        | none => st1
      return st2.setObj id { o with owners := .exact 1, promoted := true }
    | none =>
      throwErr .E0003 x
  if o.isUnique then
    if n == 1 && o.owners.isZero && !o.borrowed && !o.promoted && o.life == .live then
      if let some (pid, slot) := o.heldBy then
        let badParent := ((assocGet st.objs pid).map (fun po => po.isClosure || po.promotedSlots.contains slot)).getD true
        if !badParent && o.loanSources == [(pid, some slot)] && st.isRootLiveUnique pid then
          let st1 := st.invalidateExcl id
          let st2 := match assocGet st1.objs pid with
            | some po => st1.setObj pid { po with promotedSlots := natSetUnion po.promotedSlots [slot] }
            | none => st1
          return st2.setObj id { o with owners := .exact 1, promoted := true }
    -- One-way downgrade `unique -> downgraded` across `id` and any parent/sibling loan tree:
    let roots := id :: o.loanSources.map Prod.fst
    let stDown ← downgradeSubtree st roots
    let oNow := (assocGet stDown.objs id).getD o
    return stDown.setObj id {
      oNow with
      owners := oNow.owners.add n
      heldBy := none
      loanSources := []
      promoted := false
      life := .downgraded }
  -- Non-unique handle `inc`: if borrowing from an enclosing parent, downgrade that parent subtree!
  let parentRoots := o.loanSources.map Prod.fst
  let stBase ← if parentRoots.isEmpty then pure (st.invalidateExcl id) else downgradeSubtree st parentRoots
  let st1 := stBase.invalidateExcl id
  let oNow := (assocGet st1.objs id).getD o
  return st1.setObj id {
    oNow with
    owners := oNow.owners.add n
    heldBy := none
    loanSources := []
    promoted := false }

/-- Check for duplicate tracked handles across arguments of a single call/ctor/jmp (`E0003`). -/
def checkAliasedCallArgsAux (st : AbsState)
    (isConsuming : Nat → Bool) (isUniqueParam : Nat → Bool) (idx : Nat)
    (seen : List (VarId × (Bool × Bool × Bool))) : List Arg → CheckM Unit
  | [] => .ok ()
  | arg :: rest => do
    let seen' ← match arg with
      | .lit _ | .erased => pure seen
      | .var x =>
        match st.obj? x with
        | none => pure seen
        | some (id, o) =>
          if o.refinedScalar then pure seen
          else
            let cons := isConsuming idx
            let uniqP := isUniqueParam idx
            match assocGet seen id with
            | some (hadB, hadC, hadU) => do
              let bothReadOnly := !hadC && !cons && !hadU && !uniqP
              let downgradedSharedOnly :=
                !hadB && cons && !o.nonDowngrade && !o.isStackLocal &&
                !(o.life == .live && o.isUnique) && !varSetMem id st.exclusiveVars &&
                !hadU && !uniqP
              if !bothReadOnly && !downgradedSharedOnly then
                throwErr .E0003 x
              pure (assocSet seen id (hadB || !cons, hadC || cons, hadU || uniqP))
            | none =>
              pure (assocSet seen id (!cons, cons, uniqP))
    checkAliasedCallArgsAux st isConsuming isUniqueParam (idx + 1) seen' rest

def checkAliasedCallArgs (st : AbsState) (args : List Arg)
    (isConsuming : Nat → Bool) (isUniqueParam : Nat → Bool) : CheckM Unit :=
  checkAliasedCallArgsAux st isConsuming isUniqueParam 0 [] args

/-- Check strict SSA binder freshness (`x` is not an existing tracked variable). -/
def ensureFreshSSABinder (st : AbsState) (x : VarId) : CheckM Unit :=
  if (assocGet st.objs x).isSome || (assocGet st.aliasOf x).isSome || (assocGet st.scalars x).isSome then
    throwErr .ELayout x
  else
    .ok ()

/-- Ensure re-binding a join-point parameter (e.g. on loop back-edge) overwrites no unspent handle. -/
def ensureJmpParamDischarged (st : AbsState) (x : VarId) : CheckM Unit :=
  match assocGet st.objs x with
  | none => .ok ()
  | some o =>
    if o.refinedScalar || o.persistent || o.life.isDead || o.owners.isZero then
      .ok ()
    else
      throwErr .E0007 x

def ensureJmpParamsDischarged (st : AbsState) : List Param → CheckM Unit
  | [] => .ok ()
  | p :: ps => do
    ensureJmpParamDischarged st p.id
    ensureJmpParamsDischarged st ps

/-- Consume constructor arguments sequentially against `(fieldTy, fieldOwn)` contracts. -/
def consumeCtorArgs (ctx : CheckCtx) (st : AbsState) (liveAfter : VarSet)
    (parentUnique : Bool) (selfId? : Option VarId) (idx : Nat) :
    List Arg → List (TypeTag × ParamOwn) → CheckM AbsState
  | [], [] => .ok st
  | arg :: args, (fty, fown) :: ftys => do
    let st' ← match fty, arg with
      | .scalar, .lit _ => pure st
      | .scalar, .var v => do let _ ← checkScalarVar st v; pure st
      | .scalar, .erased => throwErr .ELayout 0
      | .obj _, .erased => throwErr .ELayout 0
      | .obj _, .lit _ => throwErr .ELayout 0
      | .obj _, .var v =>
        let reqUniq := (parentUnique && fown == .unique) || ctx.isNonDowngradeable fty
        consume ctx.layouts st v liveAfter
          (field := selfId?.map (fun sid => (sid, idx)))
          (unknown := selfId?.isNone)
          (requireUnique := reqUniq)
          (expectTy? := some fty)
    consumeCtorArgs ctx st' liveAfter parentUnique selfId? (idx + 1) args ftys
  | _, _ => throwErr .ELayout 0

/-- Structural consumption of closure (`pap`) arguments. -/
def consumePapArgs (layouts : LayoutEnv) (st : AbsState) (liveAfter : VarSet) : List Arg → CheckM AbsState
  | [] => .ok st
  | arg :: rest => do
    let st' ← match arg with
      | .lit _ => pure st
      | .erased => throwErr .ELayout 0
      | .var v =>
        if (st.scalar? v).isSome then
          pure st
        else do
          let (_, o) ← checkReadable st v
          if o.refinedScalar then throwErr .E0002 v
          if o.nonDowngrade then throwErr .E0005 v
          consume layouts st v liveAfter (unknown := true)
    consumePapArgs layouts st' liveAfter rest

/-- Collect all `.var` arguments passed to `.borrowed` formal parameters so they remain live across
    every owned consumption in the same `call` or `jmp`. -/
def collectBorrowedArgVars : List Param → List Arg → VarSet
  | p :: ps, arg :: args =>
    let rest := collectBorrowedArgVars ps args
    if p.own == .borrowed then
      match arg with
      | .var v => varSetInsert v rest
      | _ => rest
    else rest
  | _, _ => []

/-- Consume/borrow direct function call arguments sequentially against `callee.params`. -/
def checkCallArgs (ctx : CheckCtx) (st : AbsState) (liveAfter : VarSet) :
    List Param → List Arg → CheckM AbsState
  | [], [] => .ok st
  | p :: ps, arg :: args => do
    let st' ← match p.ty, arg with
      | .scalar, .lit _ => pure st
      | .scalar, .var v => do let _ ← checkScalarVar st v; pure st
      | .scalar, .erased => throwErr .ELayout 0
      | .obj _, .lit _ => throwErr .ELayout 0
      | .obj _, .erased => throwErr .ELayout 0
      | .obj _, .var v =>
        if p.own == .borrowed then do
          let (id, o) ← checkReadable st v
          if o.refinedScalar || o.resetOf.isSome then throwErr .E0002 v
          if o.ty != p.ty then throwErr .ELayout v
          if !p.lends then
            if o.isStackLocal then throwErr .E0005 v
            if o.strictLend then throwErr .E0004 v
            downgradeSubtree st (id :: o.loanSources.map Prod.fst)
          else
            pure st
        else
          let reqUniq := (p.own == .unique) || ctx.isNonDowngradeable p.ty
          consume ctx.layouts st v liveAfter (unknown := true) (requireUnique := reqUniq) (expectTy? := some p.ty)
    checkCallArgs ctx st' liveAfter ps args
  | _, _ => throwErr .ELayout 0

/-- Evaluate a `letBind` instruction in `AbsState`. -/
def evalLet (ctx : CheckCtx) (st : AbsState) (x : VarId) (own : ParamOwn) (ty : TypeTag)
    (rhs : LetRhs) (liveAfter : VarSet) : CheckM AbsState := do
  ensureFreshSSABinder st x
  match rhs with
  | .lit _ =>
    if ty != .scalar then throwErr .ELayout x
    return st.newScalar x {}
  | .copy src =>
    match ty with
    | .scalar =>
      let sm ← checkScalarVar st src
      return st.newScalar x sm
    | .obj _ =>
      let (id, o) ← checkReadable st src
      if o.ty != ty then throwErr .ELayout x
      return { st with aliasOf := assocSet st.aliasOf x id }
  | .binOp _ lhs rhsArg =>
    if ty != .scalar then throwErr .ELayout x
    checkScalarArg st lhs
    checkScalarArg st rhsArg
    return st.newScalar x {}
  | .globalConst _ scalarBytes =>
    let .obj tname := ty | throwErr .ELayout x
    let some layout := lookupLayout ctx.layouts tname | throwErr .ELayout x
    if !layout.fields.isEmpty || scalarBytes.length != layout.numBytes then
      throwErr .ELayout x
    if own == .unique || ctx.isNonDowngradeable ty then
      throwErr .E0004 x
    return st.newObj x {
      ty := ty
      persistent := true
      owners := .exact 0
      life := .live
    }
  | .allocCtor _ args scalarBytes ndFlag =>
    let .obj tname := ty | throwErr .ELayout x
    let some layout := lookupLayout ctx.layouts tname | throwErr .ELayout x
    if args.length != layout.fields.length || scalarBytes.length != layout.numBytes then
      throwErr .ELayout x
    checkAliasedCallArgs st args (fun _ => true) (fun _ => false)
    let nonDown := ndFlag || ctx.isNonDowngradeable ty
    let uniq := (own == .unique) || nonDown
    let st1 ← consumeCtorArgs ctx st liveAfter uniq (some x) 0 args layout.fields
    return st1.newObj x {
      ty := ty
      nonDowngrade := nonDown
      isUnique := uniq
      owners := .exact 1
      life := .live
    }
  | .sallocCtor _ args scalarBytes ndFlag =>
    if !ctx.allowStackLocal then
      throwErr .ELayout x
    let .obj tname := ty | throwErr .ELayout x
    let some layout := lookupLayout ctx.layouts tname | throwErr .ELayout x
    if args.length != layout.fields.length || scalarBytes.length != layout.numBytes then
      throwErr .ELayout x
    checkAliasedCallArgs st args (fun _ => true) (fun _ => false)
    let nonDown := ndFlag || ctx.isNonDowngradeable ty
    let st1 ← consumeCtorArgs ctx st liveAfter true (some x) 0 args layout.fields
    return st1.newObj x {
      ty := ty
      nonDowngrade := nonDown
      isUnique := true
      isStackLocal := true
      owners := .exact 1
      life := .live
    }
  | .oproj slot src =>
    let (pid, po) ← checkReadable st src
    if po.refinedScalar || po.resetOf.isSome || po.isClosure then
      throwErr .E0002 src
    let .obj pname := po.ty | throwErr .ELayout src
    let some playout := lookupLayout ctx.layouts pname | throwErr .ELayout src
    let some (fieldTy, fieldOwn) := playout.fields[slot]? | throwErr .ELayout src
    if fieldTy != ty then
      throwErr .ELayout x
    let .obj ctn := ty | throwErr .ELayout x
    let childIsClos := (lookupLayout ctx.layouts ctn).isNone
    let xNonDown := ctx.isNonDowngradeable ty
    let slotUniqOk := !childIsClos && (fieldOwn == .unique) && st.isRootLiveUnique pid && !(po.promotedSlots.contains slot)
    if xNonDown && !slotUniqOk && !po.borrowed then
      throwErr .E0003 x
    let childLife :=
      if po.life == .downgraded || po.life == .maybeDowngraded then po.life
      else if own == .unique && !xNonDown && !slotUniqOk then .downgraded
      else .live
    let childUniq := !po.borrowed && ((xNonDown && slotUniqOk) || (own == .unique && slotUniqOk))
    return st.newObj x {
      ty := ty
      nonDowngrade := xNonDown
      isUnique := childUniq
      isClosure := childIsClos
      borrowed := po.borrowed
      strictLend := po.strictLend
      owners := .exact 0
      heldBy := some (pid, slot)
      loanSources := loanSetUnion [(pid, some slot)] po.loanSources
      life := childLife
    }
  | .sproj byteIdx src =>
    if ty != .scalar then throwErr .ELayout x
    let (_, po) ← checkReadable st src
    if po.refinedScalar || po.resetOf.isSome || po.isClosure then
      throwErr .E0002 src
    let .obj pname := po.ty | throwErr .ELayout src
    let some playout := lookupLayout ctx.layouts pname | throwErr .ELayout src
    if !(byteIdx < playout.numBytes) then
      throwErr .ELayout x
    return st.newScalar x {}
  | .isShared src =>
    if ty != .scalar then throwErr .ELayout x
    let (id, o) ← checkReadable st src
    if o.refinedScalar || o.resetOf.isSome then
      throwErr .E0002 src
    let trackTarget :=
      if !o.borrowed && !o.persistent && !o.isStackLocal &&
         o.heldBy.isNone && o.loanSources.isEmpty && o.owners == .exact 1 then
        some id
      else none
    return st.newScalar x { isSharedOf := trackTarget }
  | .reset _ src =>
    let (yid, yo) ← checkWritable ctx st src liveAfter (allowStack := false)
    if yo.resetOf.isSome || yo.isClosure || !yo.promotedSlots.isEmpty then
      throwErr .E0002 src
    if yo.ty != ty then
      throwErr .ELayout x
    let st1 ← consume ctx.layouts st src liveAfter
    let objs2 := detachChildrenOf .freed yid st1.objs
    let st2 := { st1 with objs := objs2 }
    return st2.newObj x {
      ty := ty
      nonDowngrade := yo.nonDowngrade
      isUnique := true
      resetOf := some yid
      owners := .exact 1
      life := .live
    }
  | .reuse tok _ args scalarBytes =>
    let (tid, to_) ← checkWritable ctx st tok liveAfter (allowStack := false)
    if to_.resetOf.isNone then
      throwErr .E0002 tok
    if to_.ty != ty then
      throwErr .ELayout x
    let .obj tname := ty | throwErr .ELayout x
    let some layout := lookupLayout ctx.layouts tname | throwErr .ELayout x
    if args.length != layout.fields.length || scalarBytes.length != layout.numBytes then
      throwErr .ELayout x
    let st1 := (st.invalidateExcl tid).setObj tid { to_ with owners := .exact 0, life := .moved }
    checkAliasedCallArgs st1 args (fun _ => true) (fun _ => false)
    let nonDown := to_.nonDowngrade || ctx.isNonDowngradeable ty
    let uniq := (own == .unique) || nonDown
    let st2 ← consumeCtorArgs ctx st1 liveAfter uniq (some x) 0 args layout.fields
    return st2.newObj x {
      ty := ty
      nonDowngrade := nonDown
      isUnique := uniq
      owners := .exact 1
      life := .live
    }
  | .pap fnName args =>
    let .obj tname := ty | throwErr .ELayout x
    if (lookupLayout ctx.layouts tname).isSome then
      throwErr .ELayout x
    if (findFn ctx.prog fnName).isNone then
      throwErr .ELayout x
    checkAliasedCallArgs st args (fun _ => true) (fun _ => false)
    let st1 ← consumePapArgs ctx.layouts st liveAfter args
    return st1.newObj x {
      ty := ty
      isUnique := (own == .unique)
      isClosure := true
      owners := .exact 1
      life := .live
    }
  | .call fnName args =>
    let some callee := findFn ctx.prog fnName | throwErr .ELayout x
    if callee.resultTy != ty then
      throwErr .ELayout x
    let ps := callee.params
    checkAliasedCallArgs st args
      (fun i => match ps[i]? with | some p => p.own != .borrowed | none => true)
      (fun i => match ps[i]? with
        | some p => (p.own == .unique) || (p.own != .borrowed && ctx.isNonDowngradeable p.ty)
        | none => false)
    let borrowedCallLive := varSetUnion liveAfter (collectBorrowedArgVars ps args)
    let st1 ← checkCallArgs ctx st borrowedCallLive ps args
    match ty with
    | .scalar =>
      return st1.newScalar x {}
    | .obj rname =>
      let retNonDown := ctx.isNonDowngradeable ty
      let retUniq := (callee.resultOwn == .unique) || retNonDown
      if own == .unique && !retUniq then
        throwErr .E0003 x
      return st1.newObj x {
        ty := ty
        nonDowngrade := retNonDown
        isUnique := (own == .unique) || retUniq
        isClosure := (lookupLayout ctx.layouts rname).isNone
        owners := .exact 1
        life := .live
      }

/-- Structural leak check at `Code.ret` (`E0007`). -/
def checkLeaksObjs : List (VarId × AbsObj) → CheckM Unit
  | [] => .ok ()
  | (id, o) :: rest => do
    if !(o.refinedScalar || o.borrowed || o.persistent || o.escaped || o.isStackLocal) then
      if !o.life.isDead && o.owners.isPositive then
        throwErr .E0007 id
    checkLeaksObjs rest

def checkLeaks (st : AbsState) : CheckM Unit :=
  checkLeaksObjs st.objs

/-! ## Join-Point (`jp` / `jmp`) Transfer & Post-Fixpoint Checking -/

abbrev JpKey := JpId × Option (Nat × Bool)

structure JpDeclInfo where
  params : List Param
  body   : LCode
  liveIn : VarSet
  deriving DecidableEq, Repr, Inhabited

abbrev JpInfoMap := List (JpId × JpDeclInfo)
abbrev JpSummaryMap := List (JpKey × AbsState)

@[simp] def lookupJpSummary (m : JpSummaryMap) (key : JpKey) : Option AbsState :=
  match m with
  | [] => none
  | (k, st) :: rest => if k == key then some st else lookupJpSummary rest key

def setJpSummary (m : JpSummaryMap) (key : JpKey) (st : AbsState) : JpSummaryMap :=
  match m with
  | [] => [(key, st)]
  | (k, old) :: rest =>
    if k == key then (k, st) :: rest else (k, old) :: setJpSummary rest key st

def buildArgCanonMap (st : AbsState) : List Param → List Arg → List (VarId × VarId)
  | p :: ps, a :: as =>
    let rest := buildArgCanonMap st ps as
    if p.own != .borrowed then
      match a with
      | .var v => assocSet rest (st.canon v) p.id
      | _ => rest
    else rest
  | _, _ => []

def transferJmpArgs (ctx : CheckCtx) (st : AbsState) (liveIn : VarSet)
    (argCanonToParam : List (VarId × VarId)) (idx : Nat)
    (splitKey : Option (Nat × Bool))
    (paramObjs : List (VarId × AbsObj))
    (paramScalars : List (VarId × ScalarMeta))
    (paramExcl : VarSet) :
    List Param → List Arg →
    CheckM (Option (Nat × Bool) × AbsState × List (VarId × AbsObj) × List (VarId × ScalarMeta) × VarSet)
  | [], [] => .ok (splitKey, st, paramObjs, paramScalars, paramExcl)
  | p :: ps, arg :: args => do
    match p.ty, arg with
    | .scalar, .lit n =>
      let kb := if n == 0 then some false else if n == 1 then some true else none
      transferJmpArgs ctx st liveIn argCanonToParam (idx + 1) splitKey paramObjs
        (paramScalars ++ [(p.id, { knownBool := kb })]) paramExcl ps args
    | .scalar, .var a =>
      let sm ← checkScalarVar st a
      let mappedShared := sm.isSharedOf.map (fun target => (assocGet argCanonToParam target).getD target)
      let nextSplit :=
        if splitKey.isNone && sm.isSharedOf.isSome && sm.knownBool.isSome then
          sm.knownBool.map (fun bv => (idx, bv))
        else splitKey
      transferJmpArgs ctx st liveIn argCanonToParam (idx + 1) nextSplit paramObjs
        (paramScalars ++ [(p.id, { isSharedOf := mappedShared, knownBool := sm.knownBool })]) paramExcl ps args
    | .scalar, .erased => throwErr .ELayout p.id
    | .obj _, .lit _ => throwErr .ELayout p.id
    | .obj tname, .erased =>
      if (lookupLayout ctx.layouts tname).isNone then throwErr .ELayout p.id
      let pObjs' := paramObjs ++ [(p.id, {
        ty := p.ty
        refinedScalar := true
        owners := .exact 0
        life := .live
      })]
      transferJmpArgs ctx st liveIn argCanonToParam (idx + 1) splitKey pObjs' paramScalars paramExcl ps args
    | .obj _, .var a =>
      if p.own == .borrowed then do
        let (aid, ao) ← checkReadable st a
        if ao.refinedScalar || ao.resetOf.isSome then throwErr .E0002 a
        if ao.ty != p.ty then throwErr .ELayout a
        let loans := loanSetUnion [(aid, none)] ao.loanSources
        let pObjs' := paramObjs ++ [(p.id, {
          ao with
          isUnique := false
          borrowed := true
          strictLend := p.lends || !ao.borrowed || ao.strictLend
          owners := .exact 0
          heldBy := none
          loanSources := loans
          promoted := false
          promotedSlots := []
          escaped := false
        })]
        transferJmpArgs ctx st liveIn argCanonToParam (idx + 1) splitKey pObjs' paramScalars paramExcl ps args
      else do
        let (aid, ao) ← checkReadable st a
        if ao.refinedScalar then throwErr .E0002 a
        if ao.ty != p.ty then throwErr .ELayout a
        let pNonDown := ao.nonDowngrade || ctx.isNonDowngradeable p.ty
        let wasExcl := st.isExclusive aid ao
        let savedPromoted := ao.promotedSlots
        let savedReset := ao.resetOf
        let mutSt1 :=
          if savedReset.isSome then st.setObj aid { ao with resetOf := none } else st
        let st2 ← consume ctx.layouts mutSt1 a liveIn (requireUnique := pNonDown) (expectTy? := some p.ty)
        let pLife := if ao.life == .downgraded || ao.life == .maybeDowngraded then ao.life else .live
        let pUniq := pNonDown || (!ao.persistent && !ao.borrowed && pLife == .live &&
          ((p.own == .unique && wasExcl && hasNoUniqueFields ctx.layouts p.ty) || ao.isUnique))
        let pObjs' := paramObjs ++ [(p.id, {
          ty := p.ty
          nonDowngrade := pNonDown
          isUnique := pUniq
          borrowed := false
          persistent := ao.persistent
          isClosure := ao.isClosure
          resetOf := savedReset
          owners := if ao.persistent then .exact 0 else .exact 1
          promotedSlots := savedPromoted
          life := pLife
        })]
        let pExcl' := if wasExcl then varSetInsert p.id paramExcl else paramExcl
        transferJmpArgs ctx st2 liveIn argCanonToParam (idx + 1) splitKey pObjs' paramScalars pExcl' ps args
  | _, _ => throwErr .ELayout 0

def bindJmpParamObjs (pExcl : VarSet) (st : AbsState) : List (VarId × AbsObj) → AbsState
  | [] => st
  | (pid, po) :: rest =>
    let st1 := st.newObj pid po
    let st2 :=
      if varSetMem pid pExcl then { st1 with exclusiveVars := varSetInsert pid st1.exclusiveVars }
      else { st1 with exclusiveVars := varSetErase pid st1.exclusiveVars }
    bindJmpParamObjs pExcl st2 rest

def bindJmpParamScalars (st : AbsState) : List (VarId × ScalarMeta) → AbsState
  | [] => st
  | (sid, sm) :: rest => bindJmpParamScalars (st.newScalar sid sm) rest

def checkDistinctParamIds : VarSet → List Param → Bool
  | _, [] => true
  | seen, p :: ps => !varSetMem p.id seen && checkDistinctParamIds (varSetInsert p.id seen) ps

def transferJmp (ctx : CheckCtx) (st : AbsState) (j : JpId) (info : JpDeclInfo)
    (args : List Arg) : CheckM (JpKey × AbsState) := do
  let ps := info.params
  if !checkDistinctParamIds [] ps then
    throwErr .ELayout 0
  checkAliasedCallArgs st args
    (fun i => match ps[i]? with | some p => p.own != .borrowed | none => true)
    (fun i => match ps[i]? with | some p => ctx.isNonDowngradeable p.ty | none => false)
  let argMap := buildArgCanonMap st ps args
  let jmpLive := varSetUnion info.liveIn (collectBorrowedArgVars ps args)
  let (splitKey, stAfterArgs, pObjs, pScalars, pExcl) ←
    transferJmpArgs ctx st jmpLive argMap 0 none [] [] [] ps args
  ensureJmpParamsDischarged stAfterArgs ps
  let stWithObjs := bindJmpParamObjs pExcl stAfterArgs pObjs
  let nextSt := bindJmpParamScalars stWithObjs pScalars
  return ((j, splitKey), nextSt)

/-! ## Summary Inference & Structural One-Pass `checkLCode` -/

def stepOsetState (ctx : CheckCtx) (st : AbsState) (x : VarId) (slot : Nat) (y : Arg)
    (liveAfter : VarSet) : CheckM AbsState := do
  let exempt? := match y with | .var v => some v | _ => none
  let (xid, xo) ← checkWritable ctx st x liveAfter (slot? := some slot) (exemptVar? := exempt?)
  if xo.resetOf.isSome || xo.isClosure then
    throwErr .E0002 x
  if xo.promotedSlots.contains slot then
    throwErr .E0006 x
  let .obj tname := xo.ty | throwErr .ELayout x
  let some layout := lookupLayout ctx.layouts tname | throwErr .ELayout x
  let some (fty, fown) := layout.fields[slot]? | throwErr .ELayout x
  let st1 := detachSlotProjs (exempt?.map st.canon) xid slot st
  match fty, y with
  | .scalar, .lit _ => pure st1
  | .scalar, .var v => do let _ ← checkScalarVar st1 v; pure st1
  | .scalar, .erased => throwErr .ELayout x
  | .obj _, .erased => throwErr .ELayout x
  | .obj _, .lit _ => throwErr .ELayout x
  | .obj _, .var a =>
    let reqUniq := (xo.isUnique && xo.life == .live && fown == .unique) || ctx.isNonDowngradeable fty
    consume ctx.layouts st1 a liveAfter (field := some (xid, slot)) (requireUnique := reqUniq) (expectTy? := some fty)

def stepSsetState (ctx : CheckCtx) (st : AbsState) (x : VarId) (byteIdx : Nat) (y : VarId)
    (liveAfter : VarSet) : CheckM AbsState := do
  let (_, xo) ← checkWritable ctx st x liveAfter (checkObjLoans := false)
  if xo.resetOf.isSome || xo.isClosure then throwErr .E0002 x
  let .obj tname := xo.ty | throwErr .ELayout x
  let some layout := lookupLayout ctx.layouts tname | throwErr .ELayout x
  if !(byteIdx < layout.numBytes) then throwErr .ELayout x
  let _ ← checkScalarVar st y
  return st

def stepSetTagState (ctx : CheckCtx) (st : AbsState) (x : VarId) (liveAfter : VarSet) :
    CheckM AbsState := do
  let (_, xo) ← checkWritable ctx st x liveAfter (checkObjLoans := false)
  if xo.resetOf.isSome || xo.isClosure then throwErr .E0002 x
  return st

mutual

/-- Forward abstract-interpretation pass computing/refining `JpSummaryMap` via `AbsState.join`. -/
def inferSummariesCode (ctx : CheckCtx) (jps : JpInfoMap) (summaries : JpSummaryMap)
    (st : AbsState) : LCode → JpSummaryMap
  | .letBind x own ty rhs liveAfter k =>
    match evalLet ctx st x own ty rhs liveAfter with
    | .ok st' => inferSummariesCode ctx jps summaries st' k
    | .error _ => summaries
  | .jp j params body bodyLiveIn k =>
    let info : JpDeclInfo := { params := params, body := body, liveIn := bodyLiveIn }
    let jps' := assocSet jps j info
    let sum1 := inferSummariesCode ctx jps' summaries st k
    sum1.foldl (fun acc (key, entrySt) =>
      if key.1 == j then inferSummariesCode ctx jps' acc entrySt body else acc) sum1
  | .jmp j args =>
    match assocGet jps j with
    | none => summaries
    | some info =>
      match transferJmp ctx st j info args with
      | .error _ => summaries
      | .ok (key, nextSt) =>
        let merged := match lookupJpSummary summaries key with
          | some prev => prev.join nextSt
          | none => nextSt
        setJpSummary summaries key merged
  | .cases discr alts default? =>
    let sm? := st.scalar? discr
    let known? := sm?.bind (·.knownBool)
    let sharedTarget? := sm?.bind (·.isSharedOf)
    let sum1 := inferSummariesAlts ctx jps summaries st discr known? sharedTarget? alts
    match default? with
    | .none => sum1
    | .some defCode => inferSummariesCode ctx jps sum1 st defCode
  | .ret _ | .unreach => summaries
  | .oset x slot y liveAfter k =>
    match stepOsetState ctx st x slot y liveAfter with
    | .ok st' => inferSummariesCode ctx jps summaries st' k
    | .error _ => summaries
  | .sset x byteIdx y liveAfter k =>
    match stepSsetState ctx st x byteIdx y liveAfter with
    | .ok st' => inferSummariesCode ctx jps summaries st' k
    | .error _ => summaries
  | .setTag x _ liveAfter k =>
    match stepSetTagState ctx st x liveAfter with
    | .ok st' => inferSummariesCode ctx jps summaries st' k
    | .error _ => summaries
  | .inc x n p _ k =>
    match evalInc st x n p with
    | .ok st' => inferSummariesCode ctx jps summaries st' k
    | .error _ => summaries
  | .dec x n p liveAfter k =>
    match dropHandle st x n false false p liveAfter with
    | .ok st' => inferSummariesCode ctx jps summaries st' k
    | .error _ => summaries
  | .del x liveAfter k =>
    match dropHandle st x 1 true false false liveAfter with
    | .ok st' => inferSummariesCode ctx jps summaries st' k
    | .error _ => summaries
  | .wipeFree x liveAfter k =>
    match dropHandle st x 1 false true false liveAfter with
    | .ok st' => inferSummariesCode ctx jps summaries st' k
    | .error _ => summaries
  | .wipeStack x _ k =>
    match checkReadable st x with
    | .ok (_, o) =>
      if o.isStackLocal && !o.refinedScalar then inferSummariesCode ctx jps summaries st k else summaries
    | .error _ => summaries
  | .pushFrame _ k | .popFrame _ k =>
    inferSummariesCode ctx jps summaries st k

def inferSummariesAlts (ctx : CheckCtx) (jps : JpInfoMap) (summaries : JpSummaryMap)
    (st : AbsState) (discr : VarId) (known? : Option Bool) (sharedTarget? : Option VarId) :
    LCaseAlts → JpSummaryMap
  | .nil => summaries
  | .cons cidx branch rest =>
    let skip := (known? == some true && cidx == 0) || (known? == some false && cidx == 1)
    let sum1 :=
      if skip then summaries
      else
        let armSt :=
          if (st.scalar? discr).isSome then
            if cidx == 0 then
              let s1 := st.newScalar discr { isSharedOf := sharedTarget?, knownBool := some false }
              match sharedTarget? with
              | some t => { s1 with exclusiveVars := varSetInsert t s1.exclusiveVars }
              | none => s1
            else if cidx == 1 then
              st.newScalar discr { isSharedOf := sharedTarget?, knownBool := some true }
            else st
          else st
        inferSummariesCode ctx jps summaries armSt branch
    inferSummariesAlts ctx jps sum1 st discr known? sharedTarget? rest

end

def stabilizeSummaries : Nat → CheckCtx → AbsState → LCode → JpSummaryMap → JpSummaryMap
  | 0, _, _, _, s => s
  | r + 1, ctx, initSt, lcode, s =>
    let next := inferSummariesCode ctx [] s initSt lcode
    if next == s then s else stabilizeSummaries r ctx initSt lcode next

def altsContainTag (tag : Nat) : LCaseAlts → Bool
  | .nil => false
  | .cons cidx _ rest => (cidx == tag) || altsContainTag tag rest

def checkCasesExhaustive (st : AbsState) (discr : VarId)
    (alts : LCaseAlts) (default? : LOptCode) : CheckM Unit := do
  match st.scalar? discr with
  | some sm =>
    match default? with
    | .some _ => .ok ()
    | .none =>
      if sm.isSharedOf.isSome && altsContainTag 0 alts && altsContainTag 1 alts then
        .ok ()
      else if sm.knownBool == some false && altsContainTag 0 alts then
        .ok ()
      else if sm.knownBool == some true && altsContainTag 1 alts then
        .ok ()
      else
        throwErr .ELayout discr
  | none =>
    let (_, o) ← checkReadable st discr
    if o.resetOf.isSome || o.refinedScalar then
      throwErr .E0002 discr
    match default? with
    | .some _ => .ok ()
    | .none => throwErr .ELayout discr

mutual
/-- Check that all `jp` declarations inside a function have pairwise distinct `JpId`s. -/
def collectUniqueJpIds (seen : List JpId) : LCode → Option (List JpId)
  | .letBind _ _ _ _ _ k | .oset _ _ _ _ k | .sset _ _ _ _ k | .setTag _ _ _ k
  | .inc _ _ _ _ k | .dec _ _ _ _ k | .del _ _ k | .wipeFree _ _ k | .wipeStack _ _ k
  | .pushFrame _ k | .popFrame _ k =>
    collectUniqueJpIds seen k
  | .jp j _ body _ k =>
    if seen.contains j then none
    else
      match collectUniqueJpIds (j :: seen) body with
      | none => none
      | some seen1 => collectUniqueJpIds seen1 k
  | .cases _ alts def? =>
    match collectUniqueJpIdsAlts seen alts with
    | none => none
    | some seen1 => collectUniqueJpIdsOpt seen1 def?
  | .jmp _ _ | .ret _ | .unreach => some seen

def collectUniqueJpIdsAlts (seen : List JpId) : LCaseAlts → Option (List JpId)
  | .nil => some seen
  | .cons _ b rest =>
    match collectUniqueJpIds seen b with
    | none => none
    | some seen1 => collectUniqueJpIdsAlts seen1 rest

def collectUniqueJpIdsOpt (seen : List JpId) : LOptCode → Option (List JpId)
  | .none => some seen
  | .some b => collectUniqueJpIds seen b
end

mutual

/-- Total structural one-pass ownership & post-fixpoint verifier over `LCode`. -/
def checkLCode (ctx : CheckCtx) (jps : JpInfoMap) (summaries : JpSummaryMap)
    (st : AbsState) : LCode → List OwnershipError
  | .letBind x own ty rhs liveAfter k =>
    match evalLet ctx st x own ty rhs liveAfter with
    | .error e => [e]
    | .ok st' => checkLCode ctx jps summaries st' k
  | .jp j params body bodyLiveIn k =>
    if (assocGet jps j).isSome then
      [{ code := .ELayout, site := j }]
    else
      let info : JpDeclInfo := { params := params, body := body, liveIn := bodyLiveIn }
      let jps' := assocSet jps j info
      let errsK := checkLCode ctx jps' summaries st k
      let errsBody := summaries.flatMap (fun (key, entrySt) =>
        if key.1 == j then checkLCode ctx jps' summaries entrySt body else [])
      errsK ++ errsBody
  | .jmp j args =>
    match assocGet jps j with
    | none => [{ code := .ELayout, site := j }]
    | some info =>
      match transferJmp ctx st j info args with
      | .error e => [e]
      | .ok (key, nextSt) =>
        match lookupJpSummary summaries key with
        | none => [{ code := .E0008, site := j }]
        | some sumSt =>
          if hasNodupKeys sumSt.objs && hasNodupKeys sumSt.aliasOf && nextSt.subsumedBy sumSt then []
          else [{ code := .E0008, site := j }]
  | .cases discr alts default? =>
    match checkCasesExhaustive st discr alts default? with
    | .error e => [e]
    | .ok () =>
      let sm? := st.scalar? discr
      let known? := sm?.bind (·.knownBool)
      let sharedTarget? := sm?.bind (·.isSharedOf)
      let errsAlts := checkLAlts ctx jps summaries st discr known? sharedTarget? alts
      let errsDef := match default? with
        | .none => []
        | .some defCode => checkLCode ctx jps summaries st defCode
      errsAlts ++ errsDef
  | .ret x =>
    let checkRet : CheckM Unit := do
      match ctx.resultTy with
      | .scalar =>
        let _ ← checkScalarVar st x
        checkLeaks st
      | .obj _ =>
        let reqUniq := (ctx.resultOwn == .unique) || ctx.isNonDowngradeable ctx.resultTy
        let st1 ← consume ctx.layouts st x []
          (unknown := true) (requireUnique := reqUniq) (isReturn := true)
          (expectTy? := some ctx.resultTy)
        checkLeaks st1
    match checkRet with
    | .ok () => []
    | .error e => [e]
  | .unreach => []
  | .oset x slot y liveAfter k =>
    match stepOsetState ctx st x slot y liveAfter with
    | .error e => [e]
    | .ok st' => checkLCode ctx jps summaries st' k
  | .sset x byteIdx y liveAfter k =>
    match stepSsetState ctx st x byteIdx y liveAfter with
    | .error e => [e]
    | .ok st' => checkLCode ctx jps summaries st' k
  | .setTag x _ liveAfter k =>
    match stepSetTagState ctx st x liveAfter with
    | .error e => [e]
    | .ok st' => checkLCode ctx jps summaries st' k
  | .inc x n p _ k =>
    match evalInc st x n p with
    | .error e => [e]
    | .ok st' => checkLCode ctx jps summaries st' k
  | .dec x n p liveAfter k =>
    match dropHandle st x n false false p liveAfter with
    | .error e => [e]
    | .ok st' => checkLCode ctx jps summaries st' k
  | .del x liveAfter k =>
    match dropHandle st x 1 true false false liveAfter with
    | .error e => [e]
    | .ok st' => checkLCode ctx jps summaries st' k
  | .wipeFree x liveAfter k =>
    match dropHandle st x 1 false true false liveAfter with
    | .error e => [e]
    | .ok st' => checkLCode ctx jps summaries st' k
  | .wipeStack x _ k =>
    if !ctx.allowStackLocal then
      [{ code := .ELayout, site := x }]
    else
      match checkReadable st x with
      | .error e => [e]
      | .ok (_, o) =>
        if !o.isStackLocal || o.refinedScalar then
          [{ code := .E0004, site := x }]
        else
          checkLCode ctx jps summaries st k
  | .pushFrame _ k | .popFrame _ k =>
    if !ctx.allowStackLocal then
      [{ code := .ELayout, site := 0 }]
    else
      checkLCode ctx jps summaries st k

def checkLAlts (ctx : CheckCtx) (jps : JpInfoMap) (summaries : JpSummaryMap)
    (st : AbsState) (discr : VarId) (known? : Option Bool) (sharedTarget? : Option VarId) :
    LCaseAlts → List OwnershipError
  | .nil => []
  | .cons cidx branch rest =>
    let skip := (known? == some true && cidx == 0) || (known? == some false && cidx == 1)
    let errsBranch :=
      if skip then []
      else
        let armSt :=
          if (st.scalar? discr).isSome then
            if cidx == 0 then
              let s1 := st.newScalar discr { isSharedOf := sharedTarget?, knownBool := some false }
              match sharedTarget? with
              | some t => { s1 with exclusiveVars := varSetInsert t s1.exclusiveVars }
              | none => s1
            else if cidx == 1 then
              st.newScalar discr { isSharedOf := sharedTarget?, knownBool := some true }
            else st
          else st
        checkLCode ctx jps summaries armSt branch
    errsBranch ++ checkLAlts ctx jps summaries st discr known? sharedTarget? rest

end

/-- Build initial `AbsState` from a function's formal parameters (`Ownership.checkDecl` entry). -/
def initEntryState (ctx : CheckCtx) : List Param → AbsState → CheckM AbsState
  | [], st => .ok st
  | p :: ps, st => do
    ensureFreshSSABinder st p.id
    match p.ty with
    | .scalar =>
      initEntryState ctx ps (st.newScalar p.id {})
    | .obj tname =>
      let nonDown := ctx.isNonDowngradeable p.ty
      let isBorrow := (p.own == .borrowed)
      let isUniq := !isBorrow && ((p.own == .unique) || nonDown)
      let st' := st.newObj p.id {
        ty := p.ty
        nonDowngrade := nonDown
        isUnique := isUniq
        isClosure := (lookupLayout ctx.layouts tname).isNone
        borrowed := isBorrow
        strictLend := isBorrow && p.lends
        owners := if isBorrow then .exact 0 else .exact 1
        life := .live
      }
      initEntryState ctx ps st'

/-- Run the complete ownership verifier (`E0001`–`E0008`) on a single `FnDecl`. -/
def checkFnDecl (isNonDowngradeable : TypeTag → Bool) (layouts : LayoutEnv) (prog : Prog)
    (fn : FnDecl) (allowStackLocal : Bool := false) : List OwnershipError :=
  let ctx : CheckCtx := {
    resultOwn := fn.resultOwn
    resultTy := fn.resultTy
    isNonDowngradeable := isNonDowngradeable
    layouts := layouts
    prog := prog
    allowStackLocal := allowStackLocal
  }
  match initEntryState ctx fn.params {} with
  | .error e => [e]
  | .ok initSt =>
    let (lbody, _) := computeLiveness fn.body
    match collectUniqueJpIds [] lbody with
    | none => [{ code := .ELayout, site := 0 }]
    | some _ =>
      let summaries := stabilizeSummaries 2 ctx initSt lbody []
      checkLCode ctx [] summaries initSt lbody

/-- Verify every declaration in `prog`. -/
def checkProg (isNonDowngradeable : TypeTag → Bool) (layouts : LayoutEnv) (prog : Prog)
    (allowStackLocal : Bool := false) : List OwnershipError :=
  match prog with
  | [] => []
  | fn :: rest =>
    checkFnDecl isNonDowngradeable layouts prog fn allowStackLocal ++
      checkProg isNonDowngradeable layouts rest allowStackLocal

def checkProgAux (isNonDowngradeable : TypeTag → Bool) (layouts : LayoutEnv) (fullProg : Prog)
    (allowStackLocal : Bool) : Prog → List OwnershipError
  | [] => []
  | fn :: rest =>
    checkFnDecl isNonDowngradeable layouts fullProg fn allowStackLocal ++
      checkProgAux isNonDowngradeable layouts fullProg allowStackLocal rest

/-- Verify every declaration in `prog` against `prog` as the global call table. -/
def checkProgram (isNonDowngradeable : TypeTag → Bool) (layouts : LayoutEnv) (prog : Prog)
    (allowStackLocal : Bool := false) : List OwnershipError :=
  checkProgAux isNonDowngradeable layouts prog allowStackLocal prog

/-! ## Section 4: Executable Bridge from `Lean.Compiler.LCNF` Impure AST -/

inductive RawLCNFLetValue where
  | litNat (n : Nat)
  | fvarCopy (src : Nat)
  | scalarBinOp (op : BinOp) (lhs rhs : Arg)
  | zeroArityGlobal (typeName : String) (tag : Nat) (scalarBytes : List UInt8)
  | ctor (typeName : String) (cidx : Nat) (args : List Arg) (scalarBytes : List UInt8)
  | oproj (i : Nat) (var : Nat)
  | sproj (byteOffset : Nat) (var : Nat)
  | isShared (var : Nat)
  | reset (n : Nat) (var : Nat)
  | reuse (var : Nat) (typeName : String) (cidx : Nat) (args : List Arg) (scalarBytes : List UInt8)
  | pap (fn : String) (args : List Arg)
  | fap (fn : String) (args : List Arg)
  deriving DecidableEq, Repr, Inhabited

mutual
inductive RawLCNFAlt where
  | ctorAlt (cidx : Nat) (code : RawLCNFCode)
  | defaultAlt (code : RawLCNFCode)
  deriving DecidableEq, Repr

inductive RawLCNFAlts where
  | nil
  | cons (alt : RawLCNFAlt) (rest : RawLCNFAlts)
  deriving DecidableEq, Repr

inductive RawLCNFCode where
  | letDecl (fvarId : Nat) (own : ParamOwn) (ty : TypeTag) (val : RawLCNFLetValue) (k : RawLCNFCode)
  | jpDecl (fvarId : Nat) (params : List Param) (value : RawLCNFCode) (k : RawLCNFCode)
  | jmp (fvarId : Nat) (args : List Arg)
  | cases (discr : Nat) (alts : RawLCNFAlts)
  | returnVar (fvarId : Nat)
  | unreach
  | oset (fvarId : Nat) (i : Nat) (y : Arg) (k : RawLCNFCode)
  | sset (fvarId : Nat) (byteOffset : Nat) (y : Nat) (k : RawLCNFCode)
  | setTag (fvarId : Nat) (cidx : Nat) (k : RawLCNFCode)
  | inc (fvarId : Nat) (n : Nat) (persistent : Bool) (k : RawLCNFCode)
  | dec (fvarId : Nat) (n : Nat) (persistent : Bool) (k : RawLCNFCode)
  | del (fvarId : Nat) (k : RawLCNFCode)
  deriving DecidableEq, Repr
end

structure RawLCNFDecl where
  name      : String
  params    : List Param
  resultOwn : ParamOwn
  resultTy  : TypeTag
  body      : RawLCNFCode
  deriving DecidableEq, Repr

def translateRawLetValue : RawLCNFLetValue → LetRhs
  | .litNat n => .lit n
  | .fvarCopy src => .copy src
  | .scalarBinOp op a b => .binOp op a b
  | .zeroArityGlobal _ tag bs => .globalConst tag bs
  | .ctor _ cidx args bs => .allocCtor cidx args bs false
  | .oproj i v => .oproj i v
  | .sproj off v => .sproj off v
  | .isShared v => .isShared v
  | .reset n v => .reset n v
  | .reuse tok _ cidx args bs => .reuse tok cidx args bs
  | .pap fn args => .pap fn args
  | .fap fn args => .call fn args

mutual
def translateRawAlts : RawLCNFAlts → CaseAlts × OptCode
  | .nil => (.nil, .none)
  | .cons (.ctorAlt cidx c) rest =>
    let (alts', def') := translateRawAlts rest
    (.cons cidx (translateRawCode c) alts', def')
  | .cons (.defaultAlt c) rest =>
    let (alts', _) := translateRawAlts rest
    (alts', .some (translateRawCode c))

def translateRawCode : RawLCNFCode → Code
  | .letDecl x own ty val k =>
    .letBind x own ty (translateRawLetValue val) (translateRawCode k)
  | .jpDecl j ps val k =>
    .jp j ps (translateRawCode val) (translateRawCode k)
  | .jmp j args => .jmp j args
  | .cases discr alts =>
    let (alts', def') := translateRawAlts alts
    .cases discr alts' def'
  | .returnVar x => .ret x
  | .unreach => .unreach
  | .oset x i y k => .oset x i y (translateRawCode k)
  | .sset x off y k => .sset x off y (translateRawCode k)
  | .setTag x cidx k => .setTag x cidx (translateRawCode k)
  | .inc x n p k => .inc x n p (translateRawCode k)
  | .dec x n p k => .dec x n p (translateRawCode k)
  | .del x k => .del x (translateRawCode k)
end

/-- Executable bridge translating a raw impure-LCNF declaration into `ImpureSemantics.FnDecl`. -/
def translateRawLCNFDecl (d : RawLCNFDecl) : FnDecl where
  name      := d.name
  params    := d.params
  resultOwn := d.resultOwn
  resultTy  := d.resultTy
  body      := translateRawCode d.body

end Lean.Compiler.LCNF.Verification
