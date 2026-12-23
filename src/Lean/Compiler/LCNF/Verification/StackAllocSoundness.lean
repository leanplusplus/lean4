/-
Copyright (c) 2026 Lean FRO, LLC. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
module

prelude
public import Lean.Compiler.LCNF.Verification.OwnershipSoundness

@[expose] public section

/-!
# Mechanized Non-Escaping Stack-Allocation Lowering Soundness (`StackAllocSoundness`)

Formalizes Layer 2 (`Lean.Compiler.LCNF.StackAlloc` + `EmitC` `.stackLocal` lowering) over the
independent small-step operational semantics in `ImpureSemantics.lean` and composes cleanly on top
of Layer 1 (`OwnershipSoundness.lean`):

- Identifies fresh fixed-layout constructor allocations (`allocCtor`) within `maxStackCtorWords`
  (`64` payload words) and per-function cumulative `maxStackFrameWords` (`512` stack words = 4 KiB),
  guarded against recursive SCCs by default (`isFnInRecursiveSCC`) with an explicit `allowRecursive`
  opt-in predicate, enforcing per-site join-point loop safety (`codeJumpsToJp`: outer candidates
  cannot remain live across looping `jp` back-edges while in-loop temporaries allocated and dropped
  within each iteration are promoted), non-escape (`ret`, heap stores, closures, `copy`, `reset`,
  `isShared`, `inc`, `jmp`), `@&` (`ParamOwn.borrowed`, `lends = true`) read-only borrowing, and
  explicit cleanup via `del` (or `dec x 1` for scalar-only constructors) prior to `ret`.
- Lowers eligible `allocCtor` sites to lexical stack-frame allocations `sallocCtor`
  (`HeaderKind.nonHeapZeroRC`, `m_rc = 0`) with elided `del` / no-op `dec` and automatic lexical
  frame pop at `ret`.
- Proves **`stack_alloc_sound`** (`0` `sorry`):
  1. Stack-lowered executions from well-formed entry states **never** reach
     `.stuck .danglingStackEscape` (nor `.useAfterFree`, `.doubleFree`, `.aliasedMutation`).
  2. Stack-lowered executions preserve **exact return values** (forward and backward halting
     equivalence up to heap-address bijection `ValHeapRel`, and literal equality on all scalars).
- Includes executable positive tests and concrete negative-control theorems proving programs with
  escaping stack pointers reach `.stuck .danglingStackEscape` on `ImpureSemantics` and are
  rejected by the stack-allocation eligibility analysis and ownership verifier.
-/

namespace Lean.Compiler.LCNF.Verification

/-! ## Section 1: Non-Escaping `.stackLocal` Eligibility Analysis & Lowering Pass -/

/-- Check that an unlowered `LetRhs` contains no pre-existing raw stack allocation. -/
def noRawStackOpsRhs : LetRhs → Bool
  | .sallocCtor _ _ _ _ => false
  | _ => true

mutual
/-- Check that an unlowered `Code` term contains no raw stack instructions
    (`sallocCtor`, `wipeStack`, `pushFrame`, `popFrame`). -/
def noRawStackOpsCode : Code → Bool
  | .letBind _ _ _ rhs k => noRawStackOpsRhs rhs && noRawStackOpsCode k
  | .jp _ _ body k => noRawStackOpsCode body && noRawStackOpsCode k
  | .jmp _ _ | .ret _ | .unreach => true
  | .cases _ alts def? => noRawStackOpsAlts alts && noRawStackOpsOpt def?
  | .oset _ _ _ k | .sset _ _ _ k | .setTag _ _ k
  | .inc _ _ _ k | .dec _ _ _ k | .del _ k | .wipeFree _ k =>
    noRawStackOpsCode k
  | .wipeStack _ _ | .pushFrame _ | .popFrame _ => false

def noRawStackOpsAlts : CaseAlts → Bool
  | .nil => true
  | .cons _ b rest => noRawStackOpsCode b && noRawStackOpsAlts rest

def noRawStackOpsOpt : OptCode → Bool
  | .none => true
  | .some b => noRawStackOpsCode b
end

def noRawStackOpsProg (prog : Prog) : Bool :=
  prog.all (fun fn => noRawStackOpsCode fn.body)

/-- Maximum payload word count (8-byte words beyond header) eligible per `.stackLocal` constructor site,
    matching `StackAlloc.maxStackCtorWords`. -/
def maxStackCtorWords : Nat := 64

/-- Maximum cumulative `.stackLocal` stack word budget per function frame (4 KiB = 512 8-byte words). -/
def maxStackFrameWords : Nat := 512

/-- Payload 8-byte word count of a fixed-layout constructor (`fields` pointers + rounded scalar bytes),
    matching `StackAlloc.ctorPayloadWords`. -/
def layoutPayloadWords (layout : CtorLayout) : Nat :=
  layout.fields.length + (layout.numBytes + 7) / 8

/-- Total stack-slot 8-byte word count including the 1-word `lean_object` header,
    matching `StackAlloc.ctorStackWords` (`1 + ctorPayloadWords`). -/
def layoutStackWords (layout : CtorLayout) : Nat :=
  1 + layoutPayloadWords layout

mutual
/-- True iff any `jmp j` inside `Code` targets `target` (detecting per-`jp` loop back-edges). -/
def codeJumpsToJp (target : JpId) : Code → Bool
  | .letBind _ _ _ _ k | .oset _ _ _ k | .sset _ _ _ k | .setTag _ _ k
  | .inc _ _ _ k | .dec _ _ _ k | .del _ k | .wipeFree _ k
  | .wipeStack _ k | .pushFrame k | .popFrame k =>
    codeJumpsToJp target k
  | .jp j _ body k =>
    (if j == target then false else codeJumpsToJp target body) || codeJumpsToJp target k
  | .jmp j _ => j == target
  | .cases _ alts def? => altsJumpToJp target alts || optJumpsToJp target def?
  | .ret _ | .unreach => false

def altsJumpToJp (target : JpId) : CaseAlts → Bool
  | .nil => false
  | .cons _ b rest => codeJumpsToJp target b || altsJumpToJp target rest

def optJumpsToJp (target : JpId) : OptCode → Bool
  | .none => false
  | .some b => codeJumpsToJp target b
end

mutual
/-- True iff `Code` contains any `Code.dec x _ _ _` targeting `v`. -/
def codeHasDecOn (v : VarId) : Code → Bool
  | .dec x _ _ k => (x == v) || codeHasDecOn v k
  | .letBind _ _ _ _ k | .oset _ _ _ k | .sset _ _ _ k | .setTag _ _ k
  | .inc _ _ _ k | .del _ k | .wipeFree _ k
  | .wipeStack _ k | .pushFrame k | .popFrame k =>
    codeHasDecOn v k
  | .jp _ _ body k => codeHasDecOn v body || codeHasDecOn v k
  | .cases _ alts def? => altsHaveDecOn v alts || optHasDecOn v def?
  | .jmp _ _ | .ret _ | .unreach => false

def altsHaveDecOn (v : VarId) : CaseAlts → Bool
  | .nil => false
  | .cons _ b rest => codeHasDecOn v b || altsHaveDecOn v rest

def optHasDecOn (v : VarId) : OptCode → Bool
  | .none => false
  | .some b => codeHasDecOn v b
end

mutual
/-- Collect direct call / partial-application target names in `Code` for recursive-SCC detection. -/
def callsInCode : Code → List String
  | .letBind _ _ _ (.call fn _) k => fn :: callsInCode k
  | .letBind _ _ _ (.pap fn _) k => fn :: callsInCode k
  | .letBind _ _ _ _ k | .oset _ _ _ k | .sset _ _ _ k | .setTag _ _ k
  | .inc _ _ _ k | .dec _ _ _ k | .del _ k | .wipeFree _ k
  | .wipeStack _ k | .pushFrame k | .popFrame k =>
    callsInCode k
  | .jp _ _ body k => callsInCode body ++ callsInCode k
  | .cases _ alts def? => callsInAlts alts ++ callsInOpt def?
  | .jmp _ _ | .ret _ | .unreach => []

def callsInAlts : CaseAlts → List String
  | .nil => []
  | .cons _ b rest => callsInCode b ++ callsInAlts rest

def callsInOpt : OptCode → List String
  | .none => []
  | .some b => callsInCode b
end

/-- Bounded call-graph reachability across `prog`. -/
def canReachCall : Nat → Prog → String → List String → Bool
  | 0, _, _, _ => false
  | fuel' + 1, prog, target, frontier =>
    frontier.contains target ||
    let next := frontier.foldr (fun fn acc =>
      match findFn prog fn with
      | some d => callsInCode d.body ++ acc
      | none => acc) []
    canReachCall fuel' prog target next

/-- True iff `fn` participates in a direct or mutual recursive cycle in `prog`. -/
def isFnInRecursiveSCC (prog : Prog) (fn : FnDecl) : Bool :=
  let initCallees := callsInCode fn.body
  initCallees.contains fn.name || canReachCall (prog.length + 1) prog fn.name initCallees

def argNotInSet (s : VarSet) : Arg → Bool
  | .var v => !varSetMem v s
  | .lit _ | .erased => true

def argsNotInSet (s : VarSet) : List Arg → Bool
  | [] => true
  | a :: rest => argNotInSet s a && argsNotInSet s rest

def argMentionsVar (v : VarId) : Arg → Bool
  | .var u => u == v
  | .lit _ | .erased => false

def argsMentionVar (v : VarId) : List Arg → Bool
  | [] => false
  | a :: rest => argMentionsVar v a || argsMentionVar v rest

def rhsMentionsVar (v : VarId) : LetRhs → Bool
  | .lit _ | .globalConst _ _ => false
  | .copy src | .oproj _ src | .sproj _ src | .isShared src | .reset _ src => src == v
  | .binOp _ l r => argMentionsVar v l || argMentionsVar v r
  | .allocCtor _ args _ _ | .sallocCtor _ args _ _ | .pap _ args | .call _ args =>
    argsMentionVar v args
  | .reuse tok _ args _ => (tok == v) || argsMentionVar v args

mutual
/-- True iff `v` occurs free (or before any binder of `v`) in `Code`. -/
def codeUsesVarFree (v : VarId) : Code → Bool
  | .letBind x _ _ rhs k =>
    rhsMentionsVar v rhs || (if x == v then false else codeUsesVarFree v k)
  | .jp _ ps body k =>
    let shadowed := ps.any (fun p => p.id == v)
    (if shadowed then false else codeUsesVarFree v body) || codeUsesVarFree v k
  | .jmp _ args => argsMentionVar v args
  | .cases discr alts def? =>
    (discr == v) || altsUseVarFree v alts || optUsesVarFree v def?
  | .ret x => x == v
  | .unreach => false
  | .oset x _ y k => (x == v) || argMentionsVar v y || codeUsesVarFree v k
  | .sset x _ y k => (x == v) || (y == v) || codeUsesVarFree v k
  | .setTag x _ k | .inc x _ _ k | .dec x _ _ k
  | .del x k | .wipeFree x k | .wipeStack x k =>
    (x == v) || codeUsesVarFree v k
  | .pushFrame k | .popFrame k => codeUsesVarFree v k

def altsUseVarFree (v : VarId) : CaseAlts → Bool
  | .nil => false
  | .cons _ b rest => codeUsesVarFree v b || altsUseVarFree v rest

def optUsesVarFree (v : VarId) : OptCode → Bool
  | .none => false
  | .some b => codeUsesVarFree v b
end

/-- Check that `ps` has pairwise distinct parameter `VarId`s. -/
def noDupParamIds : List Param → Bool
  | [] => true
  | p :: rest => !(rest.any (fun q => q.id == p.id)) && noDupParamIds rest

/-- Collect parameter `VarId`s corresponding to arguments in `args` that belong to `stackVars`. -/
def collectForwardedBorrowParams : List Param → List Arg → VarSet → Option VarSet
  | [], [], _ => some []
  | p :: ps, a :: as, stackVars =>
    match a with
    | .var v =>
      if varSetMem v stackVars then
        if p.own == .borrowed && p.lends then
          match collectForwardedBorrowParams ps as stackVars with
          | some rest => some (varSetInsert p.id rest)
          | none => none
        else
          none
      else
        collectForwardedBorrowParams ps as stackVars
    | .lit _ | .erased =>
      collectForwardedBorrowParams ps as stackVars
  | _, _, _ => none

mutual
def checkBorrowedCodeAux (callRec : Option (VarSet → Code → Bool)) (prog : Prog) (borrowed : VarSet) : Code → Bool
  | .letBind x _ _ rhs k =>
    !varSetMem x borrowed &&
    checkBorrowedRhsAux callRec prog borrowed rhs &&
    checkBorrowedCodeAux callRec prog borrowed k
  | .jp _ ps body k =>
    ps.all (fun p => !varSetMem p.id borrowed) &&
    checkBorrowedCodeAux callRec prog borrowed body &&
    checkBorrowedCodeAux callRec prog borrowed k
  | .jmp _ args =>
    argsNotInSet borrowed args
  | .cases _ alts def? =>
    checkBorrowedAltsAux callRec prog borrowed alts &&
    checkBorrowedOptAux callRec prog borrowed def?
  | .ret x =>
    !varSetMem x borrowed
  | .unreach => true
  | .oset x _ y k =>
    !varSetMem x borrowed && argNotInSet borrowed y &&
    checkBorrowedCodeAux callRec prog borrowed k
  | .sset x _ y k =>
    !varSetMem x borrowed && !varSetMem y borrowed &&
    checkBorrowedCodeAux callRec prog borrowed k
  | .setTag x _ k | .inc x _ _ k | .dec x _ _ k
  | .del x k | .wipeFree x k =>
    !varSetMem x borrowed && checkBorrowedCodeAux callRec prog borrowed k
  | .wipeStack _ _ | .pushFrame _ | .popFrame _ => false

def checkBorrowedAltsAux (callRec : Option (VarSet → Code → Bool)) (prog : Prog) (borrowed : VarSet) : CaseAlts → Bool
  | .nil => true
  | .cons _ b rest =>
    checkBorrowedCodeAux callRec prog borrowed b && checkBorrowedAltsAux callRec prog borrowed rest

def checkBorrowedOptAux (callRec : Option (VarSet → Code → Bool)) (prog : Prog) (borrowed : VarSet) : OptCode → Bool
  | .none => true
  | .some b => checkBorrowedCodeAux callRec prog borrowed b

def checkBorrowedRhsAux (callRec : Option (VarSet → Code → Bool)) (prog : Prog) (borrowed : VarSet) : LetRhs → Bool
  | .lit _ | .globalConst _ _ => true
  | .copy src | .isShared src | .reset _ src => !varSetMem src borrowed
  | .binOp _ l r => argNotInSet borrowed l && argNotInSet borrowed r
  | .allocCtor _ args _ _ | .pap _ args => argsNotInSet borrowed args
  | .sallocCtor _ _ _ _ => false
  | .oproj _ _ | .sproj _ _ => true
  | .reuse tok _ args _ => !varSetMem tok borrowed && argsNotInSet borrowed args
  | .call fnName args =>
    if argsNotInSet borrowed args then
      true
    else
      match callRec with
      | none => false
      | some recFn =>
        match findFn prog fnName with
        | none => false
        | some callee =>
          noDupParamIds callee.params &&
          match collectForwardedBorrowParams callee.params args borrowed with
          | none => false
          | some subBorrowed =>
            recFn subBorrowed callee.body
end

/-- Purely structurally-recursive fuel-bounded callee borrow checker (`0` `WellFounded.fix`). -/
def checkBorrowedRec : Nat → Prog → VarSet → Code → Bool
  | 0, prog, borrowed, c => checkBorrowedCodeAux none prog borrowed c
  | fuel' + 1, prog, borrowed, c =>
    checkBorrowedCodeAux (some (checkBorrowedRec fuel' prog)) prog borrowed c

mutual
/-- Read-only `@&` borrow verification (`StackAlloc.canBorrowStackArg` / `Uniqueness.lendsAt`):
    verifies that every parameter in `borrowed` is never rebound, returned, copied, stored into
    heap/closures, queried by `isShared`, mutated, incremented/decremented/freed, or passed to
    `jmp`, and is only read via `oproj`/`sproj`/`cases` or forwarded to `@&` borrowed parameters
    of non-recursive callees within `fuel` call depth. -/
def checkBorrowedCode (fuel : Nat) (prog : Prog) (borrowed : VarSet) : Code → Bool
  | .letBind x _ _ rhs k =>
    !varSetMem x borrowed &&
    checkBorrowedRhs fuel prog borrowed rhs &&
    checkBorrowedCode fuel prog borrowed k
  | .jp _ ps body k =>
    ps.all (fun p => !varSetMem p.id borrowed) &&
    checkBorrowedCode fuel prog borrowed body &&
    checkBorrowedCode fuel prog borrowed k
  | .jmp _ args =>
    argsNotInSet borrowed args
  | .cases _ alts def? =>
    checkBorrowedAlts fuel prog borrowed alts &&
    checkBorrowedOpt fuel prog borrowed def?
  | .ret x =>
    !varSetMem x borrowed
  | .unreach => true
  | .oset x _ y k =>
    !varSetMem x borrowed && argNotInSet borrowed y &&
    checkBorrowedCode fuel prog borrowed k
  | .sset x _ y k =>
    !varSetMem x borrowed && !varSetMem y borrowed &&
    checkBorrowedCode fuel prog borrowed k
  | .setTag x _ k | .inc x _ _ k | .dec x _ _ k
  | .del x k | .wipeFree x k =>
    !varSetMem x borrowed && checkBorrowedCode fuel prog borrowed k
  | .wipeStack _ _ | .pushFrame _ | .popFrame _ => false

def checkBorrowedAlts (fuel : Nat) (prog : Prog) (borrowed : VarSet) : CaseAlts → Bool
  | .nil => true
  | .cons _ b rest =>
    checkBorrowedCode fuel prog borrowed b && checkBorrowedAlts fuel prog borrowed rest

def checkBorrowedOpt (fuel : Nat) (prog : Prog) (borrowed : VarSet) : OptCode → Bool
  | .none => true
  | .some b => checkBorrowedCode fuel prog borrowed b

def checkBorrowedRhs (fuel : Nat) (prog : Prog) (borrowed : VarSet) : LetRhs → Bool
  | .lit _ | .globalConst _ _ => true
  | .copy src | .isShared src | .reset _ src => !varSetMem src borrowed
  | .binOp _ l r => argNotInSet borrowed l && argNotInSet borrowed r
  | .allocCtor _ args _ _ | .pap _ args => argsNotInSet borrowed args
  | .sallocCtor _ _ _ _ => false
  | .oproj _ _ | .sproj _ _ => true
  | .reuse tok _ args _ => !varSetMem tok borrowed && argsNotInSet borrowed args
  | .call fnName args =>
    if argsNotInSet borrowed args then
      true
    else
      match fuel with
      | 0 => false
      | fuel' + 1 =>
        match findFn prog fnName with
        | none => false
        | some callee =>
          noDupParamIds callee.params &&
          match collectForwardedBorrowParams callee.params args borrowed with
          | none => false
          | some subBorrowed =>
            checkBorrowedRec fuel' prog subBorrowed callee.body
end

private def borrowedCallOpt (fuel : Nat) (prog : Prog) : Option (VarSet → Code → Bool) :=
  match fuel with
  | 0 => none
  | fuel' + 1 => some (checkBorrowedRec fuel' prog)

mutual
private theorem checkBorrowedCodeAux_eq (fuel : Nat) (prog : Prog) (borrowed : VarSet) :
    ∀ (c : Code), checkBorrowedCodeAux (borrowedCallOpt fuel prog) prog borrowed c =
      checkBorrowedCode fuel prog borrowed c
  | .letBind _ _ _ rhs k => by
    simp [checkBorrowedCodeAux, checkBorrowedCode,
      checkBorrowedRhsAux_eq fuel prog borrowed rhs,
      checkBorrowedCodeAux_eq fuel prog borrowed k]
  | .jp _ _ body k => by
    simp [checkBorrowedCodeAux, checkBorrowedCode,
      checkBorrowedCodeAux_eq fuel prog borrowed body,
      checkBorrowedCodeAux_eq fuel prog borrowed k]
  | .jmp _ _ | .ret _ | .unreach | .wipeStack _ _ | .pushFrame _ | .popFrame _ => rfl
  | .cases _ alts def? => by
    simp [checkBorrowedCodeAux, checkBorrowedCode,
      checkBorrowedAltsAux_eq fuel prog borrowed alts,
      checkBorrowedOptAux_eq fuel prog borrowed def?]
  | .oset _ _ _ k | .sset _ _ _ k | .setTag _ _ k
  | .inc _ _ _ k | .dec _ _ _ k | .del _ k | .wipeFree _ k => by
    simp [checkBorrowedCodeAux, checkBorrowedCode,
      checkBorrowedCodeAux_eq fuel prog borrowed k]

private theorem checkBorrowedAltsAux_eq (fuel : Nat) (prog : Prog) (borrowed : VarSet) :
    ∀ (alts : CaseAlts), checkBorrowedAltsAux (borrowedCallOpt fuel prog) prog borrowed alts =
      checkBorrowedAlts fuel prog borrowed alts
  | .nil => rfl
  | .cons _ b rest => by
    simp [checkBorrowedAltsAux, checkBorrowedAlts,
      checkBorrowedCodeAux_eq fuel prog borrowed b,
      checkBorrowedAltsAux_eq fuel prog borrowed rest]

private theorem checkBorrowedOptAux_eq (fuel : Nat) (prog : Prog) (borrowed : VarSet) :
    ∀ (opt : OptCode), checkBorrowedOptAux (borrowedCallOpt fuel prog) prog borrowed opt =
      checkBorrowedOpt fuel prog borrowed opt
  | .none => rfl
  | .some b => checkBorrowedCodeAux_eq fuel prog borrowed b

private theorem checkBorrowedRhsAux_eq (fuel : Nat) (prog : Prog) (borrowed : VarSet) :
    ∀ (rhs : LetRhs), checkBorrowedRhsAux (borrowedCallOpt fuel prog) prog borrowed rhs =
      checkBorrowedRhs fuel prog borrowed rhs
  | .lit _ | .globalConst _ _ | .copy _ | .isShared _ | .reset _ _
  | .binOp _ _ _ | .allocCtor _ _ _ _ | .pap _ _ | .sallocCtor _ _ _ _
  | .oproj _ _ | .sproj _ _ | .reuse _ _ _ _ => rfl
  | .call _ _ => by cases fuel <;> rfl
end

theorem checkBorrowedRec_eq (fuel : Nat) (prog : Prog) (borrowed : VarSet) (c : Code) :
    checkBorrowedRec fuel prog borrowed c = checkBorrowedCode fuel prog borrowed c := by
  have h := checkBorrowedCodeAux_eq fuel prog borrowed c
  cases fuel <;> exact h

def varSetEq (a b : VarSet) : Bool :=
  a.all (fun x => varSetMem x b) && b.all (fun x => varSetMem x a)

mutual
/-- Structural lifecycle & non-escape verifier for a function's promoted `.stackLocal` candidate
    set `promoted`, tracking the subset `live ⊆ promoted` currently active at each program point:
    - Allocation: `x ∈ promoted` is bound only while `!varSetMem x live`, exclusively by a
      fixed-layout non-secret `LetRhs.allocCtor`, inserting `x` into `live`.
    - Non-escape: no `v ∈ promoted` ever appears in `ret`, `jmp`, `copy`, `binOp`, `allocCtor`,
      `reuse`, `pap`, `oset` value, `sset` value, `isShared`, `reset`, `inc`, `dec`, or `wipeFree`.
    - Local access & `@&` lending: any `v ∈ promoted` used as source of `oproj`/`sproj`/`cases`,
      target of `oset`/`sset`/`setTag`, or `@&` `checkBorrowedCode` call argument must satisfy
      `varSetMem v live`.
    - Lexical cleanup: `del x` requires `varSetMem x live` and erases `x` from `live`; every
      `ret` requires `live.isEmpty` (all promoted objects dropped before frame pop). -/
def checkPromotedCode (prog : Prog) (selfName : String) (layouts : LayoutEnv)
    (promoted : VarSet) (jpLive : List (JpId × VarSet)) (live : VarSet) : Code → Bool
  | .letBind x _ ty rhs k =>
    if varSetMem x promoted then
      if varSetMem x live then false
      else
        match ty, rhs with
        | .obj tname, .allocCtor _ args scalarBytes false =>
          match lookupLayout layouts tname with
          | none => false
          | some layout =>
            decide (layoutPayloadWords layout ≤ maxStackCtorWords) &&
            (args.length == layout.fields.length) &&
            (scalarBytes.length == layout.numBytes) &&
            (args.isEmpty || (!codeHasDecOn x k && jpLive.all (fun (_, exp) => !varSetMem x exp))) &&
            argsNotInSet promoted args &&
            checkPromotedCode prog selfName layouts promoted jpLive (varSetInsert x live) k
        | _, _ => false
    else
      checkPromotedRhs prog selfName promoted live rhs &&
      checkPromotedCode prog selfName layouts promoted jpLive live k
  | .jp j ps body k =>
    (assocGet jpLive j).isNone &&
    ps.all (fun p => !varSetMem p.id promoted) &&
    let isLoop := codeJumpsToJp j body
    let entryLive := promoted.filter (fun v => codeUsesVarFree v body)
    let jpLiveBody := if isLoop then assocSet jpLive j entryLive else jpLive
    -- Per-site loop safety: outer promoted candidates may not stay live across a looping `jp`
    -- back-edge (`!isLoop || entryLive.isEmpty`), while in-loop temporaries allocated inside `body`
    -- and dropped before `jmp j` back-edges (`entryLive = []`) are verified under `jpLiveBody`.
    (!isLoop || entryLive.isEmpty) &&
    checkPromotedCode prog selfName layouts promoted jpLiveBody entryLive body &&
    checkPromotedCode prog selfName layouts promoted (assocSet jpLive j entryLive) live k
  | .jmp j args =>
    argsNotInSet promoted args &&
    match assocGet jpLive j with
    | some expected => varSetEq live expected
    | none => false
  | .cases discr alts def? =>
    (!varSetMem discr promoted || varSetMem discr live) &&
    checkPromotedAlts prog selfName layouts promoted jpLive live alts &&
    checkPromotedOpt prog selfName layouts promoted jpLive live def?
  | .ret x =>
    live.isEmpty && !varSetMem x promoted
  | .unreach => true
  | .oset x _ y k =>
    (!varSetMem x promoted || varSetMem x live) &&
    argNotInSet promoted y &&
    checkPromotedCode prog selfName layouts promoted jpLive live k
  | .sset x _ y k =>
    (!varSetMem x promoted || varSetMem x live) &&
    !varSetMem y promoted &&
    checkPromotedCode prog selfName layouts promoted jpLive live k
  | .setTag x _ k =>
    (!varSetMem x promoted || varSetMem x live) &&
    checkPromotedCode prog selfName layouts promoted jpLive live k
  | .inc x _ _ k | .wipeFree x k =>
    !varSetMem x promoted &&
    checkPromotedCode prog selfName layouts promoted jpLive live k
  | .dec x n _ k =>
    if varSetMem x promoted then
      (n == 1) &&
      varSetMem x live &&
      checkPromotedCode prog selfName layouts promoted jpLive (varSetErase x live) k
    else
      checkPromotedCode prog selfName layouts promoted jpLive live k
  | .del x k =>
    if varSetMem x promoted then
      varSetMem x live &&
      checkPromotedCode prog selfName layouts promoted jpLive (varSetErase x live) k
    else
      checkPromotedCode prog selfName layouts promoted jpLive live k
  | .wipeStack _ _ | .pushFrame _ | .popFrame _ => false

def checkPromotedAlts (prog : Prog) (selfName : String) (layouts : LayoutEnv)
    (promoted : VarSet) (jpLive : List (JpId × VarSet)) (live : VarSet) : CaseAlts → Bool
  | .nil => true
  | .cons _ b rest =>
    checkPromotedCode prog selfName layouts promoted jpLive live b &&
    checkPromotedAlts prog selfName layouts promoted jpLive live rest

def checkPromotedOpt (prog : Prog) (selfName : String) (layouts : LayoutEnv)
    (promoted : VarSet) (jpLive : List (JpId × VarSet)) (live : VarSet) : OptCode → Bool
  | .none => true
  | .some b => checkPromotedCode prog selfName layouts promoted jpLive live b

def checkPromotedRhs (prog : Prog) (selfName : String) (promoted live : VarSet) : LetRhs → Bool
  | .lit _ | .globalConst _ _ => true
  | .copy src | .isShared src | .reset _ src => !varSetMem src promoted
  | .binOp _ l r => argNotInSet promoted l && argNotInSet promoted r
  | .allocCtor _ args _ _ | .pap _ args => argsNotInSet promoted args
  | .sallocCtor _ _ _ _ => false
  | .oproj _ src | .sproj _ src => !varSetMem src promoted || varSetMem src live
  | .reuse tok _ args _ => !varSetMem tok promoted && argsNotInSet promoted args
  | .call fnName args =>
    if argsNotInSet promoted args then
      true
    else
      -- Every promoted argument passed to `call` must be currently live, and `callee` must
      -- strictly borrow those argument positions without recursion back to `selfName`.
      args.all (fun a => match a with
        | .var v => !varSetMem v promoted || varSetMem v live
        | _ => true) &&
      (fnName != selfName) &&
      !canReachCall (prog.length + 1) prog selfName [fnName] &&
      match findFn prog fnName with
      | none => false
      | some callee =>
        noDupParamIds callee.params &&
        match collectForwardedBorrowParams callee.params args live with
        | none => false
        | some subBorrowed =>
          checkBorrowedCode prog.length prog subBorrowed callee.body
end

/-! ### Candidate Discovery & Stack-Allocation Lowering Rewrite -/

mutual
/-- Collect fixed-layout non-secret `allocCtor` binder candidates within `maxStackCtorWords`
    not colliding with `paramIds`. -/
def collectAllocCandidates (layouts : LayoutEnv) (paramIds : VarSet) : Code → VarSet
  | .letBind x _ (.obj tname) (.allocCtor _ args scalarBytes false) k =>
    let rest := collectAllocCandidates layouts paramIds k
    match lookupLayout layouts tname with
    | some layout =>
      if !varSetMem x paramIds &&
         decide (layoutPayloadWords layout ≤ maxStackCtorWords) &&
         args.length == layout.fields.length &&
         scalarBytes.length == layout.numBytes then
        varSetInsert x rest
      else rest
    | none => rest
  | .letBind _ _ _ _ k | .oset _ _ _ k | .sset _ _ _ k | .setTag _ _ k
  | .inc _ _ _ k | .dec _ _ _ k | .del _ k | .wipeFree _ k
  | .wipeStack _ k | .pushFrame k | .popFrame k =>
    collectAllocCandidates layouts paramIds k
  | .jp _ ps body k =>
    let paramIds' := ps.foldl (fun acc p => varSetInsert p.id acc) paramIds
    varSetUnion (collectAllocCandidates layouts paramIds' body)
                (collectAllocCandidates layouts paramIds' k)
  | .cases _ alts def? =>
    varSetUnion (collectAllocCandidatesAlts layouts paramIds alts)
                (collectAllocCandidatesOpt layouts paramIds def?)
  | .jmp _ _ | .ret _ | .unreach => []

def collectAllocCandidatesAlts (layouts : LayoutEnv) (paramIds : VarSet) : CaseAlts → VarSet
  | .nil => []
  | .cons _ b rest =>
    varSetUnion (collectAllocCandidates layouts paramIds b)
                (collectAllocCandidatesAlts layouts paramIds rest)

def collectAllocCandidatesOpt (layouts : LayoutEnv) (paramIds : VarSet) : OptCode → VarSet
  | .none => []
  | .some b => collectAllocCandidates layouts paramIds b
end

mutual
/-- Stack-slot words (`1 + layoutPayloadWords`) for candidate binder `target` at its allocation site(s) in `Code`. -/
def candidateWordsInCode (layouts : LayoutEnv) (target : VarId) : Code → Nat
  | .letBind x _ (.obj tname) (.allocCtor _ _ _ false) k =>
    let wHere :=
      if x == target then
        match lookupLayout layouts tname with
        | some layout => layoutStackWords layout
        | none => 0
      else 0
    wHere + candidateWordsInCode layouts target k
  | .letBind _ _ _ _ k | .oset _ _ _ k | .sset _ _ _ k | .setTag _ _ k
  | .inc _ _ _ k | .dec _ _ _ k | .del _ k | .wipeFree _ k
  | .wipeStack _ k | .pushFrame k | .popFrame k =>
    candidateWordsInCode layouts target k
  | .jp _ _ body k =>
    candidateWordsInCode layouts target body + candidateWordsInCode layouts target k
  | .cases _ alts def? =>
    candidateWordsInAlts layouts target alts + candidateWordsInOpt layouts target def?
  | .jmp _ _ | .ret _ | .unreach => 0

def candidateWordsInAlts (layouts : LayoutEnv) (target : VarId) : CaseAlts → Nat
  | .nil => 0
  | .cons _ b rest =>
    candidateWordsInCode layouts target b + candidateWordsInAlts layouts target rest

def candidateWordsInOpt (layouts : LayoutEnv) (target : VarId) : OptCode → Nat
  | .none => 0
  | .some b => candidateWordsInCode layouts target b
end

/-- Total stack frame payload words across a candidate set `cands`. -/
def totalPromotedWords (layouts : LayoutEnv) (body : Code) : VarSet → Nat
  | [] => 0
  | x :: rest => candidateWordsInCode layouts x body + totalPromotedWords layouts body rest

/-- Greedy prefix per-function stack frame budget selector matching `StackAlloc`
    (stops once `usedWords + ctorStackWords > maxStackFrameWords`, guaranteeing
    `totalPromotedWords ≤ remainingBudget`). -/
def selectWithinFrameBudget (remainingBudget : Nat) (layouts : LayoutEnv) (body : Code) :
    VarSet → VarSet
  | [] => []
  | x :: rest =>
    let w := candidateWordsInCode layouts x body
    if w ≤ remainingBudget then
      x :: selectWithinFrameBudget (remainingBudget - w) layouts body rest
    else
      []

theorem selectWithinFrameBudget_le (layouts : LayoutEnv) (body : Code) :
    ∀ (cands : VarSet) (budget : Nat),
      totalPromotedWords layouts body (selectWithinFrameBudget budget layouts body cands) ≤ budget
  | [], _ => Nat.zero_le _
  | x :: rest, budget => by
    unfold selectWithinFrameBudget
    dsimp only []
    by_cases hw : candidateWordsInCode layouts x body ≤ budget
    · simp only [hw, ↓reduceIte, totalPromotedWords]
      have ih := selectWithinFrameBudget_le layouts body rest (budget - candidateWordsInCode layouts x body)
      omega
    · simp only [hw, ↓reduceIte, totalPromotedWords]
      exact Nat.zero_le _

/-- Discover all valid non-escaping `.stackLocal` constructor binder IDs in `fn`, enforcing:
    1. No raw pre-lowered stack instructions (`noRawStackOpsCode`),
    2. Recursive-SCC guard (`!isFnInRecursiveSCC prog fn || allowRecursive fn.name`),
    3. Per-site non-escape, borrow-lending, and loop-back-edge lifecycle (`checkPromotedCode`),
    4. Per-function cumulative stack frame budget (`maxStackFrameWords = 512`). -/
def discoverStackLocals (layouts : LayoutEnv) (prog : Prog) (fn : FnDecl)
    (allowRecursive : String → Bool := fun _ => false) : VarSet :=
  if !noRawStackOpsCode fn.body then
    []
  else if isFnInRecursiveSCC prog fn && !allowRecursive fn.name then
    []
  else
    let paramIds := fn.params.map (·.id)
    let raw := collectAllocCandidates layouts paramIds fn.body
    let individual := raw.filter (fun x =>
      !varSetMem x paramIds &&
      checkPromotedCode prog fn.name layouts [x] [] [] fn.body)
    let budgeted := selectWithinFrameBudget maxStackFrameWords layouts fn.body individual
    if budgeted.all (fun x => !varSetMem x paramIds) &&
       checkPromotedCode prog fn.name layouts budgeted [] [] fn.body then
      budgeted
    else
      []

mutual
/-- Rewrite eligible `allocCtor` sites in `promoted` to `sallocCtor` (`m_rc = 0` lexical stack
    frame allocation) and elide their `del x` heap deallocations. -/
def lowerCodeToStack (promoted : VarSet) : Code → Code
  | .letBind x own ty rhs k =>
    let rhs' :=
      if varSetMem x promoted then
        match rhs with
        | .allocCtor tag args bytes sec => .sallocCtor tag args bytes sec
        | other => other
      else rhs
    .letBind x own ty rhs' (lowerCodeToStack promoted k)
  | .jp j ps body k =>
    .jp j ps (lowerCodeToStack promoted body) (lowerCodeToStack promoted k)
  | .jmp j args => .jmp j args
  | .cases discr alts def? =>
    .cases discr (lowerAltsToStack promoted alts) (lowerOptToStack promoted def?)
  | .ret x => .ret x
  | .unreach => .unreach
  | .oset x slot y k => .oset x slot y (lowerCodeToStack promoted k)
  | .sset x byteIdx y k => .sset x byteIdx y (lowerCodeToStack promoted k)
  | .setTag x cidx k => .setTag x cidx (lowerCodeToStack promoted k)
  | .inc x n p k => .inc x n p (lowerCodeToStack promoted k)
  | .dec x n p k => .dec x n p (lowerCodeToStack promoted k)
  | .del x k =>
    if varSetMem x promoted then
      lowerCodeToStack promoted k
    else
      .del x (lowerCodeToStack promoted k)
  | .wipeFree x k => .wipeFree x (lowerCodeToStack promoted k)
  | .wipeStack x k => .wipeStack x (lowerCodeToStack promoted k)
  | .pushFrame k => .pushFrame (lowerCodeToStack promoted k)
  | .popFrame k => .popFrame (lowerCodeToStack promoted k)

def lowerAltsToStack (promoted : VarSet) : CaseAlts → CaseAlts
  | .nil => .nil
  | .cons cidx b rest =>
    .cons cidx (lowerCodeToStack promoted b) (lowerAltsToStack promoted rest)

def lowerOptToStack (promoted : VarSet) : OptCode → OptCode
  | .none => .none
  | .some b => .some (lowerCodeToStack promoted b)
end

/-- Lower one `FnDecl` using `discoverStackLocals layouts prog fn allowRecursive`. -/
def lowerFnToStack (layouts : LayoutEnv) (prog : Prog) (fn : FnDecl)
    (allowRecursive : String → Bool := fun _ => false) : FnDecl :=
  let promoted := discoverStackLocals layouts prog fn allowRecursive
  if promoted.isEmpty then fn
  else { fn with body := lowerCodeToStack promoted fn.body }

/-- Lower every declaration in `prog` against `prog`'s call graph. -/
def lowerProgToStack (layouts : LayoutEnv) (prog : Prog)
    (allowRecursive : String → Bool := fun _ => false) : Prog :=
  prog.map (fun fn => lowerFnToStack layouts prog fn allowRecursive)

/-! ### Basic Structural Lemmas for `lowerCodeToStack` & `checkBorrowedCode` -/

mutual
theorem lowerCodeToStack_empty : ∀ (c : Code), lowerCodeToStack [] c = c
  | .letBind x own ty rhs k => by
    unfold lowerCodeToStack
    have hm : varSetMem x [] = false := rfl
    simp [hm, lowerCodeToStack_empty k]
  | .jp j ps body k => by
    simp [lowerCodeToStack, lowerCodeToStack_empty body, lowerCodeToStack_empty k]
  | .jmp _ _ | .ret _ | .unreach => rfl
  | .cases discr alts def? => by
    simp [lowerCodeToStack, lowerAltsToStack_empty alts, lowerOptToStack_empty def?]
  | .oset _ _ _ k | .sset _ _ _ k | .setTag _ _ k
  | .inc _ _ _ k | .dec _ _ _ k | .wipeFree _ k
  | .wipeStack _ k | .pushFrame k | .popFrame k => by
    simp [lowerCodeToStack, lowerCodeToStack_empty k]
  | .del x k => by
    unfold lowerCodeToStack
    have hm : varSetMem x [] = false := rfl
    simp [hm, lowerCodeToStack_empty k]

theorem lowerAltsToStack_empty : ∀ (alts : CaseAlts), lowerAltsToStack [] alts = alts
  | .nil => rfl
  | .cons _ b rest => by
    simp [lowerAltsToStack, lowerCodeToStack_empty b, lowerAltsToStack_empty rest]

theorem lowerOptToStack_empty : ∀ (opt : OptCode), lowerOptToStack [] opt = opt
  | .none => rfl
  | .some b => by simp [lowerOptToStack, lowerCodeToStack_empty b]
end

theorem findFn_lowerProgToStack (layouts : LayoutEnv) (fullProg : Prog)
    (allowRecursive : String → Bool := fun _ => false) :
    ∀ (ps : Prog) (name : String),
      findFn (ps.map (fun fn => lowerFnToStack layouts fullProg fn allowRecursive)) name =
        (findFn ps name).map (fun fn => lowerFnToStack layouts fullProg fn allowRecursive)
  | [], _ => rfl
  | f :: rest, name => by
    have hname : (lowerFnToStack layouts fullProg f allowRecursive).name = f.name := by
      unfold lowerFnToStack; dsimp only []; split <;> rfl
    simp only [List.map, findFn, hname]
    by_cases h : (f.name == name) = true
    · simp [h]
    · simp [Bool.eq_false_iff.mpr h, findFn_lowerProgToStack layouts fullProg allowRecursive rest name]

theorem discoverStackLocals_spec (layouts : LayoutEnv) (prog : Prog) (fn : FnDecl)
    (allowRecursive : String → Bool := fun _ => false) :
    let promoted := discoverStackLocals layouts prog fn allowRecursive
    promoted = [] ∨
    (noRawStackOpsCode fn.body = true ∧
     (isFnInRecursiveSCC prog fn = false ∨ allowRecursive fn.name = true) ∧
     totalPromotedWords layouts fn.body promoted ≤ maxStackFrameWords ∧
     (∀ x, varSetMem x promoted = true → !varSetMem x (fn.params.map (·.id)) = true) ∧
     checkPromotedCode prog fn.name layouts promoted [] [] fn.body = true) := by
  dsimp only []
  unfold discoverStackLocals
  by_cases h1 : (!noRawStackOpsCode fn.body) = true
  · simp [h1]
  · have hraw : noRawStackOpsCode fn.body = true := by
      cases hnr : noRawStackOpsCode fn.body <;> simp_all
    simp only [hraw, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
    by_cases hrec : (isFnInRecursiveSCC prog fn && !allowRecursive fn.name) = true
    · simp [hrec]
    · have hrecF : (isFnInRecursiveSCC prog fn && !allowRecursive fn.name) = false :=
        Bool.eq_false_iff.mpr hrec
      have hrec_or : isFnInRecursiveSCC prog fn = false ∨ allowRecursive fn.name = true := by
        cases h1r : isFnInRecursiveSCC prog fn <;> cases h2r : allowRecursive fn.name <;> simp_all
      simp only [hrecF, Bool.false_eq_true, ↓reduceIte]
      split
      · rename_i h2
        simp only [Bool.and_eq_true] at h2
        refine Or.inr ⟨trivial, hrec_or, selectWithinFrameBudget_le layouts fn.body _ maxStackFrameWords, ?_, h2.2⟩
        intro x hx
        unfold varSetMem at hx
        exact List.all_eq_true.mp h2.1 x (List.contains_iff_mem.mp hx)
      · exact Or.inl rfl

/-! ## Section 2: `decHeapAddr` Fuel Invariance & Heap/Stack Bisimulation Primitives -/

theorem countAlive_zero_dead {h : Heap} {i : Nat} {c : ObjCell}
    (h0 : countAlive h = 0) (g : h[i]? = some c) : c.alive = false := by
  cases hal : c.alive
  · rfl
  · have hpos := countAlive_pos_of_alive g hal
    omega

theorem decHeapAddr_countAlive_le :
    ∀ (fuel addr n : Nat) (h h' : Heap),
      decHeapAddr fuel addr n h = .ok h' → countAlive h' ≤ countAlive h
  | 0, _, _, _, _, hok => by simp [decHeapAddr] at hok
  | fuel' + 1, addr, n, h, h', hok => by
    unfold decHeapAddr at hok
    cases g : h[addr]? with
    | none => rw [g] at hok; simp at hok
    | some cell =>
      rw [g] at hok; dsimp only [] at hok
      by_cases hal : (!cell.alive) = true
      · simp [hal] at hok
      simp only [Bool.eq_false_iff.mpr hal, Bool.false_eq_true, ↓reduceIte] at hok
      have hal_t : cell.alive = true := by cases hca : cell.alive <;> simp_all
      cases hhdr : cell.header with
      | nonHeapZeroRC =>
        rw [hhdr] at hok; simp only [Except.ok.injEq] at hok; rw [← hok]; exact Nat.le_refl _
      | heapRC rc =>
        rw [hhdr] at hok; dsimp only [] at hok
        by_cases hlt1 : rc < n
        · simp [hlt1] at hok
        simp only [hlt1, ↓reduceIte] at hok
        by_cases hlt2 : n < rc
        · simp only [hlt2, ↓reduceIte, Except.ok.injEq] at hok; rw [← hok]
          rw [countAlive_set_same (c' := { cell with header := .heapRC (rc - n) }) g rfl]
          exact Nat.le_refl _
        simp only [hlt2, ↓reduceIte] at hok
        by_cases hcz : cellNeedsZeroize cell = true
        · simp [hcz] at hok
        simp only [Bool.eq_false_iff.mpr hcz, Bool.false_eq_true, ↓reduceIte] at hok
        have hdead : countAlive (h.set addr { cell with alive := false, header := .heapRC 0, isResetShell := false }) + 1 =
            countAlive h := countAlive_set_dead (c' := { cell with alive := false, header := .heapRC 0, isResetShell := false }) g hal_t rfl
        by_cases hrs : cell.isResetShell = true
        · simp only [hrs, ↓reduceIte, Except.ok.injEq] at hok; rw [← hok]; omega
        simp only [Bool.eq_false_iff.mpr hrs, Bool.false_eq_true, ↓reduceIte] at hok
        have hfold : ∀ (vs : List Val) (hAcc hOut : Heap),
            vs.foldlM (fun hCur v =>
              match v with
              | .ptr (.heap ca) => decHeapAddr fuel' ca 1 hCur
              | .ptr (.stack _ _) => .error .danglingStackEscape
              | .resetTok _ => .error .useAfterFree
              | .uninit | .scalar _ | .erased => .ok hCur) hAcc = .ok hOut →
            countAlive hOut ≤ countAlive hAcc := by
          intro vs
          induction vs with
          | nil =>
            intro hAcc hOut hf; simp [List.foldlM, Pure.pure, Except.pure] at hf; rw [← hf]; exact Nat.le_refl _
          | cons v rest ih =>
            intro hAcc hOut hf; rw [List.foldlM_cons] at hf
            cases v with
            | uninit | scalar _ | erased =>
              simpa [Bind.bind, Except.bind] using ih hAcc hOut hf
            | resetTok _ => simp [Bind.bind, Except.bind] at hf
            | ptr l =>
              cases l with
              | stack _ _ => simp [Bind.bind, Except.bind] at hf
              | heap ca =>
                dsimp only [Bind.bind, Except.bind] at hf
                cases hd : decHeapAddr fuel' ca 1 hAcc with
                | error _ => rw [hd] at hf; simp at hf
                | ok hMid =>
                  rw [hd] at hf; dsimp only [] at hf
                  have h1 := decHeapAddr_countAlive_le fuel' ca 1 hAcc hMid hd
                  have h2 := ih hMid hOut hf
                  omega
        have hle := hfold cell.fields _ h' hok
        omega

/-- `decHeapAddr` outcome is completely independent of `fuel` once `countAlive h ≤ fuel`. -/
theorem decHeapAddr_fuel_irrel_aux :
    ∀ (bound : Nat) {fuel₁ fuel₂ addr n : Nat} {h : Heap},
      countAlive h ≤ bound → bound ≤ fuel₁ → bound ≤ fuel₂ →
      decHeapAddr fuel₁ addr n h = decHeapAddr fuel₂ addr n h
  | 0, fuel₁, fuel₂, addr, n, h, hca, _, _ => by
    have hca0 : countAlive h = 0 := by omega
    have hzero : ∀ f, decHeapAddr f addr n h = .error .doubleFree := by
      intro f
      cases f with
      | zero => rfl
      | succ f' =>
        unfold decHeapAddr
        cases g : h[addr]? with
        | none => rfl
        | some c =>
          have hdead := countAlive_zero_dead hca0 g
          simp [hdead]
    rw [hzero fuel₁, hzero fuel₂]
  | bound' + 1, fuel₁, fuel₂, addr, n, h, hca, hle1, hle2 => by
    cases fuel₁ with
    | zero => omega
    | succ f₁ =>
      cases fuel₂ with
      | zero => omega
      | succ f₂ =>
        have hf1 : bound' ≤ f₁ := by omega
        have hf2 : bound' ≤ f₂ := by omega
        unfold decHeapAddr
        cases g : h[addr]? with
        | none => rfl
        | some cell =>
          dsimp only []
          by_cases hal : (!cell.alive) = true
          · simp [hal]
          simp only [Bool.eq_false_iff.mpr hal, Bool.false_eq_true, ↓reduceIte]
          have hal_t : cell.alive = true := by cases hca2 : cell.alive <;> simp_all
          cases cell.header with
          | nonHeapZeroRC => rfl
          | heapRC rc =>
            dsimp only []
            by_cases hlt1 : rc < n
            · simp [hlt1]
            simp only [hlt1, ↓reduceIte]
            by_cases hlt2 : n < rc
            · simp [hlt2]
            simp only [hlt2, ↓reduceIte]
            by_cases hcz : cellNeedsZeroize cell = true
            · simp [hcz]
            simp only [Bool.eq_false_iff.mpr hcz, Bool.false_eq_true, ↓reduceIte]
            by_cases hrs : cell.isResetShell = true
            · simp [hrs]
            simp only [Bool.eq_false_iff.mpr hrs, Bool.false_eq_true, ↓reduceIte]
            have hdead : countAlive (h.set addr { cell with alive := false, header := .heapRC 0, isResetShell := false }) ≤ bound' := by
              have hd := countAlive_set_dead (c' := { cell with alive := false, header := .heapRC 0, isResetShell := false }) g hal_t rfl
              omega
            have hfold : ∀ (vs : List Val) (hAcc : Heap),
                countAlive hAcc ≤ bound' →
                vs.foldlM (fun hCur v =>
                  match v with
                  | .ptr (.heap ca) => decHeapAddr f₁ ca 1 hCur
                  | .ptr (.stack _ _) => .error .danglingStackEscape
                  | .resetTok _ => .error .useAfterFree
                  | .uninit | .scalar _ | .erased => .ok hCur) hAcc =
                vs.foldlM (fun hCur v =>
                  match v with
                  | .ptr (.heap ca) => decHeapAddr f₂ ca 1 hCur
                  | .ptr (.stack _ _) => .error .danglingStackEscape
                  | .resetTok _ => .error .useAfterFree
                  | .uninit | .scalar _ | .erased => .ok hCur) hAcc := by
              intro vs
              induction vs with
              | nil => intros; rfl
              | cons v rest ih =>
                intro hAcc hAcc_le
                simp only [List.foldlM_cons]
                cases v with
                | uninit | scalar _ | erased =>
                  exact ih hAcc hAcc_le
                | resetTok _ => rfl
                | ptr l =>
                  cases l with
                  | stack _ _ => rfl
                  | heap ca =>
                    have heq_sub := decHeapAddr_fuel_irrel_aux bound' hAcc_le hf1 hf2 (addr := ca) (n := 1)
                    dsimp only [Bind.bind, Except.bind]
                    rw [← heq_sub]
                    cases hd1 : decHeapAddr f₁ ca 1 hAcc with
                    | error _ => rfl
                    | ok hMid =>
                      dsimp only []
                      have hmid_le : countAlive hMid ≤ bound' :=
                        Nat.le_trans (decHeapAddr_countAlive_le f₁ ca 1 hAcc hMid hd1) hAcc_le
                      exact ih hMid hmid_le
            exact hfold cell.fields _ hdead

theorem decHeapAddr_fuel_irrel {fuel₁ fuel₂ : Nat} (addr n : Nat) (h : Heap)
    (h1 : countAlive h ≤ fuel₁) (h2 : countAlive h ≤ fuel₂) :
    decHeapAddr fuel₁ addr n h = decHeapAddr fuel₂ addr n h :=
  decHeapAddr_fuel_irrel_aux (countAlive h) (Nat.le_refl _) h1 h2

theorem decFieldVals_fuel_irrel {fuel₁ fuel₂ : Nat} (vals : List Val) (h : Heap)
    (h1 : countAlive h ≤ fuel₁) (h2 : countAlive h ≤ fuel₂) :
    decFieldVals fuel₁ vals h = decFieldVals fuel₂ vals h := by
  unfold decFieldVals
  induction vals generalizing h with
  | nil => rfl
  | cons v rest ih =>
    simp only [List.foldlM_cons]
    cases v with
    | uninit | scalar _ | erased => exact ih h h1 h2
    | resetTok _ => rfl
    | ptr l =>
      cases l with
      | stack _ _ => rfl
      | heap ca =>
        have heq_sub := decHeapAddr_fuel_irrel ca 1 h h1 h2
        dsimp only [Bind.bind, Except.bind]
        rw [← heq_sub]
        cases hd1 : decHeapAddr fuel₁ ca 1 h with
        | error _ => rfl
        | ok hMid =>
          dsimp only []
          have hm := decHeapAddr_countAlive_le fuel₁ ca 1 h hMid hd1
          exact ih hMid (Nat.le_trans hm h1) (Nat.le_trans hm h2)

/-! ### Heap-Value Injection `ValHeapRel` & Memory State Bisimulation `HeapStackSim` -/

/-- `Val` contains no `.stack` pointer. -/
def NoStackPtr : Val → Prop
  | .ptr (.stack _ _) => False
  | _ => True

/-- Value relation relating non-stack heap/scalar values across the heap injection
    `πHeap : Nat → Option Nat` (automatically ensuring `NoStackPtr vS`). -/
def ValHeapRel (πHeap : Nat → Option Nat) : Val → Val → Prop
  | .scalar a, .scalar b => a = b
  | .erased, .erased => True
  | .uninit, .uninit => True
  | .resetTok aH, .resetTok aS => πHeap aH = some aS
  | .ptr (.heap aH), .ptr (.heap aS) => πHeap aH = some aS
  | _, _ => False

theorem valHeapRel_noStackPtr {πHeap : Nat → Option Nat} {vH vS : Val}
    (hr : ValHeapRel πHeap vH vS) : NoStackPtr vS := by
  cases vH <;> cases vS <;> try (cases hr; done)
  all_goals try trivial
  rename_i l1 l2
  cases l1 <;> cases l2 <;> try (cases hr; done)
  trivial

theorem valHeapRel_mono {π₁ π₂ : Nat → Option Nat}
    (hmono : ∀ a b, π₁ a = some b → π₂ a = some b)
    {vH vS : Val} (hr : ValHeapRel π₁ vH vS) :
    ValHeapRel π₂ vH vS := by
  cases vH with
  | scalar _ | erased | uninit => cases vS <;> exact hr
  | resetTok aH =>
    cases vS with
    | resetTok aS => exact hmono aH aS hr
    | _ => cases hr
  | ptr l1 =>
    cases l1 with
    | stack _ _ => cases vS <;> cases hr
    | heap aH =>
      cases vS with
      | ptr l2 =>
        cases l2 with
        | stack _ _ => cases hr
        | heap aS => exact hmono aH aS hr
      | _ => cases hr

/-- Pointwise `ValHeapRel` across two value lists (`Init`-only `List.Forall₂` specialized to `ValHeapRel`). -/
inductive ValsHeapRel (πHeap : Nat → Option Nat) : List Val → List Val → Prop where
  | nil : ValsHeapRel πHeap [] []
  | cons {vH vS : Val} {restH restS : List Val} :
      ValHeapRel πHeap vH vS → ValsHeapRel πHeap restH restS →
      ValsHeapRel πHeap (vH :: restH) (vS :: restS)

theorem valsHeapRel_mono {π₁ π₂ : Nat → Option Nat}
    (hmono : ∀ a b, π₁ a = some b → π₂ a = some b)
    {vsH vsS : List Val} (hrs : ValsHeapRel π₁ vsH vsS) :
    ValsHeapRel π₂ vsH vsS := by
  induction hrs with
  | nil => exact .nil
  | cons h _ ih => exact .cons (valHeapRel_mono hmono h) ih

/-- Pairwise distinct elements predicate (`Init`-only `List.Nodup`). -/
def ListNodup {α : Type} : List α → Prop
  | [] => True
  | x :: rest => (∀ y ∈ rest, y ≠ x) ∧ ListNodup rest

/-- Cell relation between an ordinary (non-promoted) heap cell in `heapH` and its image in `heapS`. -/
structure HeapCellRel (πHeap : Nat → Option Nat) (cH cS : ObjCell) : Prop where
  halive  : cS.alive = cH.alive
  hheader : cS.header = cH.header
  hkind   : cS.kind = cH.kind
  htag    : cS.tag = cH.tag
  hfields : cH.alive = true → cH.isResetShell = false → ValsHeapRel πHeap cH.fields cS.fields
  hbytes  : cS.bytes = cH.bytes
  hsecret : cS.secret = cH.secret
  hshell  : cS.isResetShell = cH.isResetShell

theorem heapCellRel_mono {π₁ π₂ : Nat → Option Nat}
    (hmono : ∀ a b, π₁ a = some b → π₂ a = some b)
    {cH cS : ObjCell} (hc : HeapCellRel π₁ cH cS) :
    HeapCellRel π₂ cH cS :=
  ⟨hc.1, hc.2, hc.3, hc.4, fun ha hs => valsHeapRel_mono hmono (hc.5 ha hs), hc.6, hc.7, hc.8⟩

/-- Cell relation between a live promoted virtual-stack cell in `heapH[aH]` and its concrete
    `.stackLocal` cell in `getStackCell framesS fid slotS`. -/
structure StackSlotRel (πHeap : Nat → Option Nat) (noObjFields : Bool) (cH cS : ObjCell) : Prop where
  haliveH  : cH.alive = true
  hheaderH : cH.header = .heapRC 1
  hshellH  : cH.isResetShell = false
  hsecH    : cH.secret = false
  haliveS  : cS.alive = true
  hheaderS : cS.header = .nonHeapZeroRC
  hshellS  : cS.isResetShell = false
  hsecS    : cS.secret = false
  hkind    : cS.kind = cH.kind
  htag     : cS.tag = cH.tag
  hfields  : ValsHeapRel πHeap cH.fields cS.fields
  hbytes   : cS.bytes = cH.bytes
  hnoObj   : noObjFields = true → cH.fields = []

theorem stackSlotRel_mono {π₁ π₂ : Nat → Option Nat} {noObjFields : Bool}
    (hmono : ∀ a b, π₁ a = some b → π₂ a = some b)
    {cH cS : ObjCell} (hc : StackSlotRel π₁ noObjFields cH cS) :
    StackSlotRel π₂ noObjFields cH cS :=
  ⟨hc.1, hc.2, hc.3, hc.4, hc.5, hc.6, hc.7, hc.8, hc.9, hc.10,
   valsHeapRel_mono hmono hc.11, hc.12, hc.13⟩

/-- Record of one currently-live promoted `.stackLocal` allocation across an active frame. -/
structure LivePromEntry where
  var         : VarId
  addrH       : Nat
  fidS        : Nat
  slotS       : Nat
  noObjFields : Bool := false
  deriving DecidableEq, Repr

/-- Complete memory bisimulation between unlowered `heapH` and lowered `(heapS, framesS)`. -/
structure HeapStackSim (πHeap : Nat → Option Nat) (allProm : List LivePromEntry)
    (heapH heapS : Heap) (framesS : StackFrames) : Prop where
  hdomH : ∀ aH aS, πHeap aH = some aS → aH < heapH.length ∧ aS < heapS.length
  hinj  : ∀ a1 a2 aS, πHeap a1 = some aS → πHeap a2 = some aS → a1 = a2
  hsurj : ∀ aS, aS < heapS.length → ∃ aH, πHeap aH = some aS
  hheap : ∀ aH aS, πHeap aH = some aS →
    ∃ cH cS, heapH[aH]? = some cH ∧ heapS[aS]? = some cS ∧ HeapCellRel πHeap cH cS
  hprom_disj : ∀ e ∈ allProm, πHeap e.addrH = none ∧ e.addrH < heapH.length
  hprom_nodupH : ListNodup (allProm.map (·.addrH))
  hprom_nodupS : ListNodup (allProm.map (fun e => (e.fidS, e.slotS)))
  hprom_cells : ∀ e ∈ allProm,
    ∃ cH cS, heapH[e.addrH]? = some cH ∧
      getStackCell framesS e.fidS e.slotS = some cS ∧
      StackSlotRel πHeap e.noObjFields cH cS
  hframes_noSec : ∀ f ∈ framesS, ∀ c ∈ f.slots, c.secret = false

/-! ## Section 3a: Operational Memory Step Lemmas & Checker Monotonicity -/

theorem valsHeapRel_length {πHeap : Nat → Option Nat} {vsH vsS : List Val}
    (hr : ValsHeapRel πHeap vsH vsS) : vsH.length = vsS.length := by
  induction hr with
  | nil => rfl
  | cons _ _ ih => simp [ih]

theorem valsHeapRel_getElem? {πHeap : Nat → Option Nat} {vsH vsS : List Val}
    (hr : ValsHeapRel πHeap vsH vsS) :
    ∀ (idx : Nat),
      (vsH[idx]? = none ∧ vsS[idx]? = none) ∨
      (∃ vH vS, vsH[idx]? = some vH ∧ vsS[idx]? = some vS ∧ ValHeapRel πHeap vH vS) := by
  induction hr with
  | nil => intro _; exact Or.inl ⟨rfl, rfl⟩
  | cons h _ ih =>
    intro idx
    cases idx with
    | zero => exact Or.inr ⟨_, _, rfl, rfl, h⟩
    | succ k => exact ih k

theorem valsHeapRel_set {πHeap : Nat → Option Nat} {vsH vsS : List Val}
    (hr : ValsHeapRel πHeap vsH vsS) (idx : Nat) {vH vS : Val}
    (hv : ValHeapRel πHeap vH vS) :
    ValsHeapRel πHeap (vsH.set idx vH) (vsS.set idx vS) := by
  induction hr generalizing idx with
  | nil => simp [List.set]; exact .nil
  | cons h _ ih =>
    cases idx with
    | zero => simp [List.set]; exact .cons hv ‹_›
    | succ k => simp [List.set]; exact .cons h (ih k)

theorem valsHeapRel_replicate (πHeap : Nat → Option Nat) (v : Val)
    (hv : ValHeapRel πHeap v v) :
    ∀ (n : Nat), ValsHeapRel πHeap (List.replicate n v) (List.replicate n v)
  | 0 => .nil
  | n + 1 => .cons hv (valsHeapRel_replicate πHeap v hv n)

theorem cellNeedsZeroize_congr {cH cS : ObjCell}
    (hsec : cS.secret = cH.secret) (hbytes : cS.bytes = cH.bytes) :
    cellNeedsZeroize cS = cellNeedsZeroize cH := by
  unfold cellNeedsZeroize; rw [hsec, hbytes]

theorem validateHeapStoredVal_sim {πHeap : Nat → Option Nat} {allProm : List LivePromEntry}
    {heapH heapS : Heap} {framesS : StackFrames}
    (hsim : HeapStackSim πHeap allProm heapH heapS framesS)
    {vH vS : Val} (hv : ValHeapRel πHeap vH vS) :
    validateHeapStoredVal heapS vS = validateHeapStoredVal heapH vH := by
  cases vH with
  | scalar n =>
    cases vS with
    | scalar m => rfl
    | _ => cases hv
  | erased =>
    cases vS with
    | erased => rfl
    | _ => cases hv
  | uninit =>
    cases vS with
    | uninit => rfl
    | _ => cases hv
  | resetTok _ =>
    cases vS with
    | resetTok _ => rfl
    | _ => cases hv
  | ptr l1 =>
    cases l1 with
    | stack _ _ => cases vS <;> cases hv
    | heap aH =>
      cases vS with
      | ptr l2 =>
        cases l2 with
        | stack _ _ => cases hv
        | heap aS =>
          obtain ⟨cH, cS, gH, gS, hrel⟩ := hsim.hheap aH aS hv
          unfold validateHeapStoredVal; dsimp only []
          rw [gH, gS]; dsimp only []; rw [hrel.halive, hrel.hshell]
      | _ => cases hv

theorem validateHeapStoredVals_sim {πHeap : Nat → Option Nat} {allProm : List LivePromEntry}
    {heapH heapS : Heap} {framesS : StackFrames}
    (hsim : HeapStackSim πHeap allProm heapH heapS framesS)
    {vsH vsS : List Val} (hvs : ValsHeapRel πHeap vsH vsS) :
    validateHeapStoredVals heapS vsS = validateHeapStoredVals heapH vsH := by
  induction hvs with
  | nil => rfl
  | cons hv _ ih =>
    unfold validateHeapStoredVals
    rw [validateHeapStoredVal_sim hsim hv, ih]

theorem validateLiveVal_eq_heapStored_of_noStack (heap : Heap) (frames : StackFrames)
    {v : Val} (hns : NoStackPtr v) :
    validateLiveVal heap frames v = validateHeapStoredVal heap v := by
  cases v with
  | scalar _ | erased | uninit | resetTok _ => rfl
  | ptr l =>
    cases l with
    | heap _ => rfl
    | stack _ _ => cases hns

theorem validateLiveVal_heap_sim {πHeap : Nat → Option Nat} {allProm : List LivePromEntry}
    {heapH heapS : Heap} {framesH framesS : StackFrames}
    (hsim : HeapStackSim πHeap allProm heapH heapS framesS)
    {vH vS : Val} (hv : ValHeapRel πHeap vH vS) :
    validateLiveVal heapS framesS vS = validateLiveVal heapH framesH vH := by
  have hnsS : NoStackPtr vS := valHeapRel_noStackPtr hv
  have hnsH : NoStackPtr vH := by
    cases vH with
    | ptr l => cases l with | heap _ => trivial | stack _ _ => cases vS <;> cases hv
    | _ => trivial
  rw [validateLiveVal_eq_heapStored_of_noStack heapS framesS hnsS,
      validateLiveVal_eq_heapStored_of_noStack heapH framesH hnsH]
  exact validateHeapStoredVal_sim hsim hv

theorem validateLiveVals_heap_sim {πHeap : Nat → Option Nat} {allProm : List LivePromEntry}
    {heapH heapS : Heap} {framesH framesS : StackFrames}
    (hsim : HeapStackSim πHeap allProm heapH heapS framesS)
    {vsH vsS : List Val} (hvs : ValsHeapRel πHeap vsH vsS) :
    validateLiveVals heapS framesS vsS = validateLiveVals heapH framesH vsH := by
  induction hvs with
  | nil => rfl
  | cons hv _ ih =>
    unfold validateLiveVals
    rw [validateLiveVal_heap_sim hsim hv, ih]

theorem validateLocalVal_heap_sim {πHeap : Nat → Option Nat} {allProm : List LivePromEntry}
    {heapH heapS : Heap} {framesH framesS : StackFrames}
    (hsim : HeapStackSim πHeap allProm heapH heapS framesS)
    {vH vS : Val} (hv : ValHeapRel πHeap vH vS) :
    validateLocalVal heapS framesS vS = validateLocalVal heapH framesH vH := by
  cases vH with
  | resetTok aH =>
    cases vS with
    | resetTok aS =>
      obtain ⟨cH, cS, gH, gS, hrel⟩ := hsim.hheap aH aS hv
      unfold validateLocalVal; dsimp only []
      rw [gH, gS]; dsimp only []; rw [hrel.halive, hrel.hshell, hrel.hheader]
    | _ => cases hv
  | scalar _ | erased | uninit =>
    cases vS <;> try (cases hv; done)
    all_goals rfl
  | ptr l1 =>
    cases l1 with
    | stack _ _ => cases vS <;> cases hv
    | heap aH =>
      cases vS with
      | ptr l2 =>
        cases l2 with
        | stack _ _ => cases hv
        | heap aS =>
          unfold validateLocalVal
          exact validateLiveVal_heap_sim hsim hv
      | _ => cases hv

theorem validateLocalVals_heap_sim {πHeap : Nat → Option Nat} {allProm : List LivePromEntry}
    {heapH heapS : Heap} {framesH framesS : StackFrames}
    (hsim : HeapStackSim πHeap allProm heapH heapS framesS)
    {vsH vsS : List Val} (hvs : ValsHeapRel πHeap vsH vsS) :
    validateLocalVals heapS framesS vsS = validateLocalVals heapH framesH vsH := by
  induction hvs with
  | nil => rfl
  | cons hv _ ih =>
    unfold validateLocalVals
    rw [validateLocalVal_heap_sim hsim hv, ih]

theorem validateReturnVal_heap_sim {πHeap : Nat → Option Nat} {allProm : List LivePromEntry}
    {heapH heapS : Heap} {framesS remH remS : StackFrames}
    (hsim : HeapStackSim πHeap allProm heapH heapS framesS)
    {vH vS : Val} (hv : ValHeapRel πHeap vH vS) :
    validateReturnVal heapS remS vS = validateReturnVal heapH remH vH := by
  cases vH with
  | scalar _ | erased | uninit | resetTok _ =>
    cases vS <;> try (cases hv; done)
    all_goals rfl
  | ptr l1 =>
    cases l1 with
    | stack _ _ => cases vS <;> cases hv
    | heap aH =>
      cases vS with
      | ptr l2 =>
        cases l2 with
        | stack _ _ => cases hv
        | heap aS =>
          obtain ⟨cH, cS, gH, gS, hrel⟩ := hsim.hheap aH aS hv
          unfold validateReturnVal; dsimp only []
          rw [gH, gS]; dsimp only []; rw [hrel.halive, hrel.hshell]
      | _ => cases hv

/-! ### `HeapStackSim` Update, Allocation, Stack-Update, & Elided-`del` Lemmas -/

theorem heapStackSim_set_heap {πHeap : Nat → Option Nat} {allProm : List LivePromEntry}
    {heapH heapS : Heap} {framesS : StackFrames}
    (hsim : HeapStackSim πHeap allProm heapH heapS framesS)
    {aH aS : Nat} (hπ : πHeap aH = some aS)
    {cH' cS' : ObjCell} (hrel' : HeapCellRel πHeap cH' cS') :
    HeapStackSim πHeap allProm (heapH.set aH cH') (heapS.set aS cS') framesS := by
  obtain ⟨haH_lt, haS_lt⟩ := hsim.hdomH aH aS hπ
  refine {
    hdomH := fun bH bS hb => by
      rw [List.length_set, List.length_set]; exact hsim.hdomH bH bS hb
    hinj := hsim.hinj
    hsurj := fun bS hbS => by
      rw [List.length_set] at hbS; exact hsim.hsurj bS hbS
    hheap := fun bH bS hb => by
      by_cases hba : bH = aH
      · subst hba
        have hbs : bS = aS := by rw [hπ] at hb; injection hb with e; exact e.symm
        subst hbs
        exact ⟨cH', cS', list_getElem?_set_self heapH bH cH' haH_lt,
          list_getElem?_set_self heapS bS cS' haS_lt, hrel'⟩
      · have hbs : bS ≠ aS := fun heq => hba (hsim.hinj bH aH aS (heq ▸ hb) hπ)
        rw [list_getElem?_set_ne heapH aH bH cH' hba,
            list_getElem?_set_ne heapS aS bS cS' hbs]
        exact hsim.hheap bH bS hb
    hprom_disj := fun e he => by
      rw [List.length_set]; exact hsim.hprom_disj e he
    hprom_nodupH := hsim.hprom_nodupH
    hprom_nodupS := hsim.hprom_nodupS
    hprom_cells := fun e he => by
      have hne : e.addrH ≠ aH := by
        intro heq; have hd := (hsim.hprom_disj e he).1; rw [heq, hπ] at hd; cases hd
      rw [list_getElem?_set_ne heapH aH e.addrH cH' hne]
      exact hsim.hprom_cells e he
    hframes_noSec := hsim.hframes_noSec
  }

def extendHeapMap (πHeap : Nat → Option Nat) (aH_new aS_new : Nat) : Nat → Option Nat :=
  fun a => if a == aH_new then some aS_new else πHeap a

theorem extendHeapMap_mono {πHeap : Nat → Option Nat} {aH_new aS_new : Nat} {heapH heapS : Heap}
    (hdom : ∀ aH aS, πHeap aH = some aS → aH < heapH.length ∧ aS < heapS.length)
    (heqH : aH_new = heapH.length) :
    ∀ a b, πHeap a = some b → extendHeapMap πHeap aH_new aS_new a = some b := by
  intro a b hab
  have hlt := (hdom a b hab).1
  have hne : (a == aH_new) = false := beq_eq_false_iff_ne.mpr (by omega)
  simp [extendHeapMap, hne, hab]

theorem heapStackSim_append_heap {πHeap : Nat → Option Nat} {allProm : List LivePromEntry}
    {heapH heapS : Heap} {framesS : StackFrames}
    (hsim : HeapStackSim πHeap allProm heapH heapS framesS)
    {cH cS : ObjCell}
    (hrel : HeapCellRel (extendHeapMap πHeap heapH.length heapS.length) cH cS) :
    HeapStackSim (extendHeapMap πHeap heapH.length heapS.length) allProm
      (heapH ++ [cH]) (heapS ++ [cS]) framesS := by
  let π' := extendHeapMap πHeap heapH.length heapS.length
  have hmono : ∀ a b, πHeap a = some b → π' a = some b :=
    extendHeapMap_mono hsim.hdomH rfl
  refine {
    hdomH := fun bH bS hb => by
      dsimp only [π', extendHeapMap] at hb
      by_cases heq : (bH == heapH.length) = true
      · have hbh := eq_of_beq heq; subst hbh
        simp only [beq_self_eq_true, ↓reduceIte, Option.some.injEq] at hb; subst hb
        simp
      · simp only [Bool.eq_false_iff.mpr heq, Bool.false_eq_true, ↓reduceIte] at hb
        have ⟨h1, h2⟩ := hsim.hdomH bH bS hb
        simp; omega
    hinj := fun a1 a2 bS h1 h2 => by
      dsimp only [π', extendHeapMap] at h1 h2
      by_cases e1 : (a1 == heapH.length) = true
      · have ha1 := eq_of_beq e1
        simp only [e1, ↓reduceIte, Option.some.injEq] at h1
        by_cases e2 : (a2 == heapH.length) = true
        · have ha2 := eq_of_beq e2; omega
        · simp only [Bool.eq_false_iff.mpr e2, Bool.false_eq_true, ↓reduceIte] at h2
          have hlt2 := (hsim.hdomH a2 bS h2).2; omega
      · simp only [Bool.eq_false_iff.mpr e1, Bool.false_eq_true, ↓reduceIte] at h1
        by_cases e2 : (a2 == heapH.length) = true
        · simp only [e2, ↓reduceIte, Option.some.injEq] at h2
          have hlt1 := (hsim.hdomH a1 bS h1).2; omega
        · simp only [Bool.eq_false_iff.mpr e2, Bool.false_eq_true, ↓reduceIte] at h2
          exact hsim.hinj a1 a2 bS h1 h2
    hsurj := fun bS hbS => by
      simp only [List.length_append, List.length_singleton] at hbS
      by_cases heq : bS = heapS.length
      · subst heq
        exact ⟨heapH.length, by simp [extendHeapMap]⟩
      · have hlt : bS < heapS.length := by omega
        obtain ⟨aH, haH⟩ := hsim.hsurj bS hlt
        exact ⟨aH, hmono aH bS haH⟩
    hheap := fun bH bS hb => by
      dsimp only [π', extendHeapMap] at hb
      by_cases heq : (bH == heapH.length) = true
      · have hbh := eq_of_beq heq; subst hbh
        simp only [beq_self_eq_true, ↓reduceIte, Option.some.injEq] at hb; subst hb
        exact ⟨cH, cS, list_getElem?_append_self heapH cH,
          list_getElem?_append_self heapS cS, hrel⟩
      · simp only [Bool.eq_false_iff.mpr heq, Bool.false_eq_true, ↓reduceIte] at hb
        have ⟨hltH, hltS⟩ := hsim.hdomH bH bS hb
        obtain ⟨cH0, cS0, gH0, gS0, hrel0⟩ := hsim.hheap bH bS hb
        rw [list_getElem?_append_left hltH, list_getElem?_append_left hltS]
        exact ⟨cH0, cS0, gH0, gS0, heapCellRel_mono hmono hrel0⟩
    hprom_disj := fun e he => by
      have ⟨hnone, hlt⟩ := hsim.hprom_disj e he
      have hne : (e.addrH == heapH.length) = false := beq_eq_false_iff_ne.mpr (by omega)
      exact ⟨by simp [extendHeapMap, hne, hnone], by simp; omega⟩
    hprom_nodupH := hsim.hprom_nodupH
    hprom_nodupS := hsim.hprom_nodupS
    hprom_cells := fun e he => by
      have hlt := (hsim.hprom_disj e he).2
      obtain ⟨cH0, cS0, gH0, gS0, hrel0⟩ := hsim.hprom_cells e he
      rw [list_getElem?_append_left hlt]
      exact ⟨cH0, cS0, gH0, gS0, stackSlotRel_mono hmono hrel0⟩
    hframes_noSec := hsim.hframes_noSec
  }

/-- Deep Perceus `decHeapAddr` lockstep simulation across `HeapStackSim`. -/
theorem decHeapAddr_sim :
    ∀ (bound : Nat) {fuelH fuelS : Nat} {πHeap : Nat → Option Nat} {allProm : List LivePromEntry}
      {heapH heapS : Heap} {framesS : StackFrames} {aH aS : Nat} (n : Nat),
      HeapStackSim πHeap allProm heapH heapS framesS →
      πHeap aH = some aS →
      countAlive heapH ≤ bound → countAlive heapS ≤ bound →
      bound ≤ fuelH → bound ≤ fuelS →
      ((∃ err, decHeapAddr fuelH aH n heapH = .error err ∧
               decHeapAddr fuelS aS n heapS = .error err) ∨
       (∃ heapH' heapS',
          decHeapAddr fuelH aH n heapH = .ok heapH' ∧
          decHeapAddr fuelS aS n heapS = .ok heapS' ∧
          HeapStackSim πHeap allProm heapH' heapS' framesS))
  | 0, fuelH, fuelS, πHeap, allProm, heapH, heapS, framesS, aH, aS, n, hsim, hπ, hcaH, hcaS, _, _ => by
    have hcaH0 : countAlive heapH = 0 := by omega
    have hcaS0 : countAlive heapS = 0 := by omega
    have hzH : decHeapAddr fuelH aH n heapH = .error .doubleFree := by
      cases fuelH with
      | zero => rfl
      | succ f =>
        unfold decHeapAddr
        cases g : heapH[aH]? with
        | none => rfl
        | some c => simp [countAlive_zero_dead hcaH0 g]
    have hzS : decHeapAddr fuelS aS n heapS = .error .doubleFree := by
      cases fuelS with
      | zero => rfl
      | succ f =>
        unfold decHeapAddr
        cases g : heapS[aS]? with
        | none => rfl
        | some c => simp [countAlive_zero_dead hcaS0 g]
    exact Or.inl ⟨.doubleFree, hzH, hzS⟩
  | bound' + 1, fuelH, fuelS, πHeap, allProm, heapH, heapS, framesS, aH, aS, n,
      hsim, hπ, hcaH, hcaS, hleH, hleS => by
    cases fuelH with
    | zero => omega
    | succ fH =>
      cases fuelS with
      | zero => omega
      | succ fS =>
        have hfH : bound' ≤ fH := by omega
        have hfS : bound' ≤ fS := by omega
        obtain ⟨cH, cS, gH, gS, hrel⟩ := hsim.hheap aH aS hπ
        unfold decHeapAddr
        rw [gH, gS]; dsimp only []
        have hal_eq : (!cS.alive) = (!cH.alive) := by rw [hrel.halive]
        rw [hal_eq]
        by_cases hal : (!cH.alive) = true
        · simp only [hal, ↓reduceIte]; exact Or.inl ⟨.doubleFree, rfl, rfl⟩
        simp only [Bool.eq_false_iff.mpr hal, Bool.false_eq_true, ↓reduceIte]
        have halH : cH.alive = true := by cases hca : cH.alive <;> simp_all
        have halS : cS.alive = true := by rw [hrel.halive]; exact halH
        cases hhdrH : cH.header with
        | nonHeapZeroRC =>
          have hhdrS : cS.header = .nonHeapZeroRC := hrel.hheader.trans hhdrH
          rw [hhdrS]; exact Or.inr ⟨heapH, heapS, rfl, rfl, hsim⟩
        | heapRC rc =>
          have hhdrS : cS.header = .heapRC rc := hrel.hheader.trans hhdrH
          rw [hhdrS]; dsimp only []
          by_cases hlt1 : rc < n
          · simp only [hlt1, ↓reduceIte]; exact Or.inl ⟨.doubleFree, rfl, rfl⟩
          simp only [hlt1, ↓reduceIte]
          by_cases hlt2 : n < rc
          · simp only [hlt2, ↓reduceIte]
            have hrel' : HeapCellRel πHeap
                { cH with header := .heapRC (rc - n) }
                { cS with header := .heapRC (rc - n) } :=
              ⟨hrel.halive, rfl, hrel.hkind, hrel.htag, hrel.hfields, hrel.hbytes, hrel.hsecret, hrel.hshell⟩
            exact Or.inr ⟨_, _, rfl, rfl, heapStackSim_set_heap hsim hπ hrel'⟩
          simp only [hlt2, ↓reduceIte]
          rw [cellNeedsZeroize_congr hrel.hsecret hrel.hbytes]
          by_cases hcz : cellNeedsZeroize cH = true
          · simp only [hcz, ↓reduceIte]; exact Or.inl ⟨.unwipedSecret, rfl, rfl⟩
          simp only [Bool.eq_false_iff.mpr hcz, Bool.false_eq_true, ↓reduceIte]
          let deadH : ObjCell := { cH with alive := false, header := .heapRC 0, isResetShell := false }
          let deadS : ObjCell := { cS with alive := false, header := .heapRC 0, isResetShell := false }
          have hrelDead : HeapCellRel πHeap deadH deadS :=
            ⟨rfl, rfl, hrel.hkind, hrel.htag, (fun h => by cases h), hrel.hbytes, hrel.hsecret, rfl⟩
          let hH1 := heapH.set aH deadH
          let hS1 := heapS.set aS deadS
          have hsim1 : HeapStackSim πHeap allProm hH1 hS1 framesS :=
            heapStackSim_set_heap hsim hπ hrelDead
          have hcaH1 : countAlive hH1 ≤ bound' := by
            dsimp only [hH1]; have hd := countAlive_set_dead (c' := deadH) gH halH rfl; omega
          have hcaS1 : countAlive hS1 ≤ bound' := by
            dsimp only [hS1]; have hd := countAlive_set_dead (c' := deadS) gS halS rfl; omega
          have hrs_eq : cS.isResetShell = cH.isResetShell := hrel.hshell
          by_cases hrs : cH.isResetShell = true
          · have hrsS : cS.isResetShell = true := hrs_eq.trans hrs
            simp only [hrs, hrsS, ↓reduceIte]; exact Or.inr ⟨hH1, hS1, rfl, rfl, hsim1⟩
          have hrsF : cH.isResetShell = false := Bool.eq_false_iff.mpr hrs
          have hrsSF : cS.isResetShell = false := hrs_eq.trans hrsF
          simp only [hrsF, hrsSF, Bool.false_eq_true, ↓reduceIte]
          have hfold2 : ∀ {vsH vsS : List Val},
              ValsHeapRel πHeap vsH vsS →
              ∀ (accH accS : Heap),
                HeapStackSim πHeap allProm accH accS framesS →
                countAlive accH ≤ bound' → countAlive accS ≤ bound' →
                ((∃ err,
                    vsH.foldlM (fun hCur v =>
                      match v with
                      | .ptr (.heap ca) => decHeapAddr fH ca 1 hCur
                      | .ptr (.stack _ _) => .error .danglingStackEscape
                      | .resetTok _ => .error .useAfterFree
                      | .uninit | .scalar _ | .erased => .ok hCur) accH = .error err ∧
                    vsS.foldlM (fun hCur v =>
                      match v with
                      | .ptr (.heap ca) => decHeapAddr fS ca 1 hCur
                      | .ptr (.stack _ _) => .error .danglingStackEscape
                      | .resetTok _ => .error .useAfterFree
                      | .uninit | .scalar _ | .erased => .ok hCur) accS = .error err) ∨
                 (∃ outH outS,
                    vsH.foldlM (fun hCur v =>
                      match v with
                      | .ptr (.heap ca) => decHeapAddr fH ca 1 hCur
                      | .ptr (.stack _ _) => .error .danglingStackEscape
                      | .resetTok _ => .error .useAfterFree
                      | .uninit | .scalar _ | .erased => .ok hCur) accH = .ok outH ∧
                    vsS.foldlM (fun hCur v =>
                      match v with
                      | .ptr (.heap ca) => decHeapAddr fS ca 1 hCur
                      | .ptr (.stack _ _) => .error .danglingStackEscape
                      | .resetTok _ => .error .useAfterFree
                      | .uninit | .scalar _ | .erased => .ok hCur) accS = .ok outS ∧
                    HeapStackSim πHeap allProm outH outS framesS)) := by
            intro vsH vsS hvrel
            induction hvrel with
            | nil =>
              intro accH accS hsimA _ _
              exact Or.inr ⟨accH, accS, rfl, rfl, hsimA⟩
            | @cons vH vS rH rS hv _ ih =>
              intro accH accS hsimA hcA_H hcA_S
              simp only [List.foldlM_cons]
              cases vH with
              | scalar _ | erased | uninit =>
                cases vS <;> try (cases hv; done)
                all_goals exact ih accH accS hsimA hcA_H hcA_S
              | resetTok _ =>
                cases vS <;> try (cases hv; done)
                exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
              | ptr l1 =>
                cases l1 with
                | stack _ _ => cases vS <;> cases hv
                | heap caH =>
                  cases vS with
                  | ptr l2 =>
                    cases l2 with
                    | stack _ _ => cases hv
                    | heap caS =>
                      dsimp only [Bind.bind, Except.bind]
                      rcases decHeapAddr_sim bound' 1 hsimA hv hcA_H hcA_S hfH hfS with
                        ⟨err, heH, heS⟩ | ⟨midH, midS, hoH, hoS, hsimMid⟩
                      · rw [heH, heS]; exact Or.inl ⟨err, rfl, rfl⟩
                      · rw [hoH, hoS]; dsimp only []
                        have hcM_H := Nat.le_trans (decHeapAddr_countAlive_le fH caH 1 accH midH hoH) hcA_H
                        have hcM_S := Nat.le_trans (decHeapAddr_countAlive_le fS caS 1 accS midS hoS) hcA_S
                        exact ih midH midS hsimMid hcM_H hcM_S
                  | _ => cases hv
          exact hfold2 (hrel.hfields halH hrsF) hH1 hS1 hsim1 hcaH1 hcaS1

theorem decFieldVals_sim {πHeap : Nat → Option Nat} {allProm : List LivePromEntry}
    {heapH heapS : Heap} {framesS : StackFrames} {vsH vsS : List Val}
    (hsim : HeapStackSim πHeap allProm heapH heapS framesS)
    (hvs : ValsHeapRel πHeap vsH vsS)
    {fuelH fuelS : Nat} (hfH : countAlive heapH ≤ fuelH) (hfS : countAlive heapS ≤ fuelS) :
    (∃ err, decFieldVals fuelH vsH heapH = .error err ∧
            decFieldVals fuelS vsS heapS = .error err) ∨
    (∃ heapH' heapS',
       decFieldVals fuelH vsH heapH = .ok heapH' ∧
       decFieldVals fuelS vsS heapS = .ok heapS' ∧
       HeapStackSim πHeap allProm heapH' heapS' framesS) := by
  unfold decFieldVals
  induction hvs generalizing heapH heapS with
  | nil => exact Or.inr ⟨heapH, heapS, rfl, rfl, hsim⟩
  | @cons vH vS rH rS hv _ ih =>
    simp only [List.foldlM_cons]
    cases vH with
    | scalar _ | erased | uninit =>
      cases vS <;> try (cases hv; done)
      all_goals exact ih hsim hfH hfS
    | resetTok _ =>
      cases vS <;> try (cases hv; done)
      exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
    | ptr l1 =>
      cases l1 with
      | stack _ _ => cases vS <;> cases hv
      | heap caH =>
        cases vS with
        | ptr l2 =>
          cases l2 with
          | stack _ _ => cases hv
          | heap caS =>
            dsimp only [Bind.bind, Except.bind]
            have hleM_H : countAlive heapH ≤ max (countAlive heapH) (countAlive heapS) :=
              Nat.le_max_left (countAlive heapH) (countAlive heapS)
            have hleM_S : countAlive heapS ≤ max (countAlive heapH) (countAlive heapS) :=
              Nat.le_max_right (countAlive heapH) (countAlive heapS)
            have heq_fH := decHeapAddr_fuel_irrel caH 1 heapH hfH hleM_H
            have heq_fS := decHeapAddr_fuel_irrel caS 1 heapS hfS hleM_S
            have hdec := decHeapAddr_sim (bound := max (countAlive heapH) (countAlive heapS))
              (fuelH := max (countAlive heapH) (countAlive heapS))
              (fuelS := max (countAlive heapH) (countAlive heapS))
              1 hsim hv hleM_H hleM_S (Nat.le_refl _) (Nat.le_refl _)
            rcases hdec with ⟨err, heH, heS⟩ | ⟨midH, midS, hoH, hoS, hsimMid⟩
            · have heH' : decHeapAddr fuelH caH 1 heapH = .error err := heq_fH.trans heH
              have heS' : decHeapAddr fuelS caS 1 heapS = .error err := heq_fS.trans heS
              rw [heH', heS']; exact Or.inl ⟨err, rfl, rfl⟩
            · have hoH' : decHeapAddr fuelH caH 1 heapH = .ok midH := heq_fH.trans hoH
              have hoS' : decHeapAddr fuelS caS 1 heapS = .ok midS := heq_fS.trans hoS
              rw [hoH', hoS']; dsimp only []
              have hmH := Nat.le_trans (decHeapAddr_countAlive_le fuelH caH 1 heapH midH hoH') hfH
              have hmS := Nat.le_trans (decHeapAddr_countAlive_le fuelS caS 1 heapS midS hoS') hfS
              exact ih hsimMid hmH hmS
        | _ => cases hv

/-! ### Stack-Frame Lookup, Update, Allocation, & Elided-`del` Lemmas -/

theorem getStackCell_cons_eq (top : StackFrame) (rest : StackFrames) (slot : Nat) :
    getStackCell (top :: rest) top.frameId slot = top.slots[slot]? := by
  simp [getStackCell]

theorem getStackCell_cons_ne (top : StackFrame) (rest : StackFrames) (fid slot : Nat)
    (hne : top.frameId ≠ fid) :
    getStackCell (top :: rest) fid slot = getStackCell rest fid slot := by
  have hbeq : (top.frameId == fid) = false := beq_eq_false_iff_ne.mpr hne
  simp [getStackCell, hbeq]

theorem setStackCell_self (top : StackFrame) (rest : StackFrames) (slot : Nat) (cell : ObjCell)
    (hlt : slot < top.slots.length) :
    setStackCell (top :: rest) top.frameId slot cell =
      some ({ top with slots := top.slots.set slot cell } :: rest) := by
  simp [setStackCell, hlt]

theorem getStackCell_setStackCell_spec :
    ∀ (frames frames' : StackFrames) (fid slot : Nat) (cell : ObjCell),
      setStackCell frames fid slot cell = some frames' →
      (∀ fid2 slot2,
        if fid2 = fid ∧ slot2 = slot then
          getStackCell frames' fid2 slot2 = some cell
        else
          getStackCell frames' fid2 slot2 = getStackCell frames fid2 slot2) ∧
      (cell.secret = false →
       (∀ f ∈ frames, ∀ c ∈ f.slots, c.secret = false) →
       (∀ f ∈ frames', ∀ c ∈ f.slots, c.secret = false)) ∧
      frames'.map (·.frameId) = frames.map (·.frameId)
  | [], _, _, _, _, hs => by simp [setStackCell] at hs
  | hd :: tl, frames', fid, slot, cell, hs => by
    have hsec_pres :
        cell.secret = false →
        (∀ f ∈ (hd :: tl), ∀ c ∈ f.slots, c.secret = false) →
        (∀ f ∈ frames', ∀ c ∈ f.slots, c.secret = false) :=
      fun hc hfr => setStackCell_noSecret hc hfr hs
    unfold setStackCell at hs
    by_cases hfid : (hd.frameId == fid) = true
    · have heq_fid := eq_of_beq hfid
      simp only [hfid, ↓reduceIte] at hs
      split at hs
      · rename_i hlt
        simp only [Option.some.injEq] at hs; subst hs
        refine ⟨?_, hsec_pres, rfl⟩
        intro fid2 slot2
        by_cases hf2 : fid2 = fid
        · subst hf2
          have hbf : (hd.frameId == fid2) = true := by simp [heq_fid]
          simp only [getStackCell, hbf, ↓reduceIte, true_and]
          by_cases hs2 : slot2 = slot
          · subst hs2; simp [list_getElem?_set_self hd.slots slot2 cell hlt]
          · simp [hs2, list_getElem?_set_ne hd.slots slot slot2 cell hs2]
        · have hne_hd : hd.frameId ≠ fid2 := fun h => hf2 (h.symm.trans heq_fid)
          have hbf2 : (hd.frameId == fid2) = false := beq_eq_false_iff_ne.mpr hne_hd
          simp [hf2, getStackCell, hbf2]
      · cases hs
    · simp only [Bool.eq_false_iff.mpr hfid, Bool.false_eq_true, ↓reduceIte] at hs
      cases hrec : setStackCell tl fid slot cell with
      | none => rw [hrec] at hs; cases hs
      | some tl' =>
        rw [hrec] at hs; simp only [Option.some.injEq] at hs; subst hs
        obtain ⟨hget_tl, _, hmap_tl⟩ := getStackCell_setStackCell_spec tl tl' fid slot cell hrec
        refine ⟨?_, hsec_pres, by simp [hmap_tl]⟩
        intro fid2 slot2
        by_cases hhd2 : (hd.frameId == fid2) = true
        · have heq2 := eq_of_beq hhd2
          have hne2 : fid2 ≠ fid := fun h => hfid (by simp [heq2, h])
          simp [hne2, getStackCell, hhd2]
        · simp only [getStackCell, Bool.eq_false_iff.mpr hhd2, Bool.false_eq_true, ↓reduceIte]
          exact hget_tl fid2 slot2

theorem listNodup_filter {α : Type} (p : α → Bool) :
    ∀ {xs : List α}, ListNodup xs → ListNodup (xs.filter p)
  | [], _ => trivial
  | x :: rest, ⟨hnot, hrest⟩ => by
    simp only [List.filter]
    split
    · refine ⟨?_, listNodup_filter p hrest⟩
      intro y hy
      exact hnot y (List.mem_filter.mp hy).1
    · exact listNodup_filter p hrest

theorem listNodup_map_filter {α β : Type} (f : α → β) (p : α → Bool) :
    ∀ {xs : List α}, ListNodup (xs.map f) → ListNodup ((xs.filter p).map f)
  | [], _ => trivial
  | x :: rest, ⟨hnot, hrest⟩ => by
    simp only [List.filter]
    split
    · simp only [List.map, ListNodup]
      refine ⟨?_, listNodup_map_filter f p hrest⟩
      intro y hy
      obtain ⟨a, ha, rfl⟩ := List.mem_map.mp hy
      exact hnot (f a) (List.mem_map.mpr ⟨a, (List.mem_filter.mp ha).1, rfl⟩)
    · exact listNodup_map_filter f p hrest

theorem listNodup_mem_inj {α β : Type} {f : α → β} :
    ∀ {xs : List α}, ListNodup (xs.map f) →
      ∀ {x y : α}, x ∈ xs → y ∈ xs → f x = f y → x = y
  | [], _, _, _, hx, _, _ => by cases hx
  | z :: rest, ⟨hnot, hrest⟩, x, y, hx, hy, hfeq => by
    cases hx with
    | head =>
      cases hy with
      | head => rfl
      | tail _ hyr =>
        exfalso
        exact hnot (f y) (List.mem_map.mpr ⟨y, hyr, rfl⟩) hfeq.symm
    | tail _ hxr =>
      cases hy with
      | head =>
        exfalso
        exact hnot (f x) (List.mem_map.mpr ⟨x, hxr, rfl⟩) hfeq
      | tail _ hyr =>
        exact listNodup_mem_inj hrest hxr hyr hfeq

/-- Executing an elided `del x` in `heapH` on any live promoted entry `e ∈ allProm` succeeds
    unconditionally (`.ok heapH'`) and preserves `HeapStackSim` after filtering out `e`. -/
theorem heapStackSim_elide_del {πHeap : Nat → Option Nat} {allProm : List LivePromEntry}
    {heapH heapS : Heap} {framesS : StackFrames}
    (hsim : HeapStackSim πHeap allProm heapH heapS framesS)
    {e : LivePromEntry} (he : e ∈ allProm) :
    ∃ heapH',
      execDel heapH (.ptr (.heap e.addrH)) = .ok heapH' ∧
      HeapStackSim πHeap (allProm.filter (fun d => d != e)) heapH' heapS framesS := by
  obtain ⟨cH, cS, gH, _, hslot⟩ := hsim.hprom_cells e he
  have hcz : cellNeedsZeroize cH = false := by
    unfold cellNeedsZeroize; simp [hslot.hsecH]
  have hdel : execDel heapH (.ptr (.heap e.addrH)) =
      .ok (heapH.set e.addrH { cH with alive := false, header := .heapRC 0, isResetShell := false }) := by
    unfold execDel; dsimp only []
    rw [gH]
    simp [hslot.haliveH, hslot.hheaderH, hcz]
  refine ⟨_, hdel, ?_⟩
  refine {
    hdomH := fun bH bS hb => by rw [List.length_set]; exact hsim.hdomH bH bS hb
    hinj := hsim.hinj
    hsurj := hsim.hsurj
    hheap := fun bH bS hb => by
      have hne : bH ≠ e.addrH := by
        intro heq; have hd := (hsim.hprom_disj e he).1; rw [← heq, hb] at hd; cases hd
      rw [list_getElem?_set_ne heapH e.addrH bH _ hne]
      exact hsim.hheap bH bS hb
    hprom_disj := fun d hd => by
      rw [List.length_set]; exact hsim.hprom_disj d (List.mem_filter.mp hd).1
    hprom_nodupH := listNodup_map_filter (fun d : LivePromEntry => d.addrH) (fun d => d != e) hsim.hprom_nodupH
    hprom_nodupS := listNodup_map_filter (fun d : LivePromEntry => (d.fidS, d.slotS)) (fun d => d != e) hsim.hprom_nodupS
    hprom_cells := fun d hd => by
      have ⟨hd_mem, hd_ne_b⟩ := List.mem_filter.mp hd
      have hd_ne : d ≠ e := by intro h; subst h; simp at hd_ne_b
      have haddr_ne : d.addrH ≠ e.addrH := fun ha =>
        hd_ne (listNodup_mem_inj hsim.hprom_nodupH hd_mem he ha)
      rw [list_getElem?_set_ne heapH e.addrH d.addrH _ haddr_ne]
      exact hsim.hprom_cells d hd_mem
    hframes_noSec := hsim.hframes_noSec
  }

/-- Updating a live promoted stack slot `(e.addrH, e.fidS, e.slotS)` in both `heapH` and `framesS`
    preserves `HeapStackSim`. -/
theorem heapStackSim_set_stack {πHeap : Nat → Option Nat} {allProm : List LivePromEntry}
    {heapH heapS : Heap} {framesS framesS' : StackFrames}
    (hsim : HeapStackSim πHeap allProm heapH heapS framesS)
    {e : LivePromEntry} (he : e ∈ allProm)
    {cH' cS' : ObjCell} (hslot' : StackSlotRel πHeap e.noObjFields cH' cS')
    (hsetS : setStackCell framesS e.fidS e.slotS cS' = some framesS') :
    HeapStackSim πHeap allProm (heapH.set e.addrH cH') heapS framesS' := by
  have hltH := (hsim.hprom_disj e he).2
  obtain ⟨hgetS, hnoSecS, _⟩ := getStackCell_setStackCell_spec framesS framesS' e.fidS e.slotS cS' hsetS
  refine {
    hdomH := fun bH bS hb => by rw [List.length_set]; exact hsim.hdomH bH bS hb
    hinj := hsim.hinj
    hsurj := hsim.hsurj
    hheap := fun bH bS hb => by
      have hne : bH ≠ e.addrH := by
        intro heq; have hd := (hsim.hprom_disj e he).1; rw [← heq, hb] at hd; cases hd
      rw [list_getElem?_set_ne heapH e.addrH bH cH' hne]
      exact hsim.hheap bH bS hb
    hprom_disj := fun d hd => by rw [List.length_set]; exact hsim.hprom_disj d hd
    hprom_nodupH := hsim.hprom_nodupH
    hprom_nodupS := hsim.hprom_nodupS
    hprom_cells := fun d hd => by
      by_cases hde : d = e
      · subst hde
        have hgs := hgetS d.fidS d.slotS
        simp only [true_and, ↓reduceIte] at hgs
        exact ⟨cH', cS', list_getElem?_set_self heapH d.addrH cH' hltH, hgs, hslot'⟩
      · have haddr_ne : d.addrH ≠ e.addrH := fun ha =>
          hde (listNodup_mem_inj hsim.hprom_nodupH hd he ha)
        have hpair_ne : ¬(d.fidS = e.fidS ∧ d.slotS = e.slotS) := by
          intro ⟨hf, hs⟩
          exact hde (listNodup_mem_inj hsim.hprom_nodupS hd he (Prod.ext hf hs))
        have hgs := hgetS d.fidS d.slotS
        simp only [hpair_ne, ↓reduceIte] at hgs
        rw [list_getElem?_set_ne heapH e.addrH d.addrH cH' haddr_ne, hgs]
        exact hsim.hprom_cells d hd
    hframes_noSec := hnoSecS hslot'.hsecS hsim.hframes_noSec
  }

/-- Allocating a promoted constructor (`allocCtor` in `heapH`, `sallocCtor` in `topS :: remS`)
    preserves `HeapStackSim` WITHOUT changing `πHeap`. -/
theorem heapStackSim_alloc_stack {πHeap : Nat → Option Nat} {allProm : List LivePromEntry}
    {heapH heapS : Heap} {topS : StackFrame} {remS : StackFrames}
    (hsim : HeapStackSim πHeap allProm heapH heapS (topS :: remS))
    (x : VarId) (noObj : Bool) {cH cS : ObjCell} (hslot : StackSlotRel πHeap noObj cH cS) :
    let topS' := { topS with slots := topS.slots ++ [cS] }
    let newEntry : LivePromEntry := {
      var := x, addrH := heapH.length, fidS := topS.frameId, slotS := topS.slots.length,
      noObjFields := noObj }
    HeapStackSim πHeap (newEntry :: allProm) (heapH ++ [cH]) heapS (topS' :: remS) := by
  intro topS' newEntry
  have hπ_new : πHeap heapH.length = none := by
    cases g : πHeap heapH.length with
    | none => rfl
    | some aS => have hlt := (hsim.hdomH heapH.length aS g).1; omega
  refine {
    hdomH := fun bH bS hb => by
      have ⟨h1, h2⟩ := hsim.hdomH bH bS hb
      exact ⟨by simp; omega, h2⟩
    hinj := hsim.hinj
    hsurj := hsim.hsurj
    hheap := fun bH bS hb => by
      have hlt := (hsim.hdomH bH bS hb).1
      rw [list_getElem?_append_left hlt]
      exact hsim.hheap bH bS hb
    hprom_disj := fun d hd => by
      cases hd with
      | head => exact ⟨hπ_new, by simp [newEntry]⟩
      | tail _ hdr =>
        have ⟨hn, hlt⟩ := hsim.hprom_disj d hdr
        exact ⟨hn, by simp; omega⟩
    hprom_nodupH := by
      simp only [List.map, ListNodup]
      refine ⟨?_, hsim.hprom_nodupH⟩
      intro addr ha
      obtain ⟨d, hd, rfl⟩ := List.mem_map.mp ha
      have hlt := (hsim.hprom_disj d hd).2
      dsimp only [newEntry]; omega
    hprom_nodupS := by
      simp only [List.map, ListNodup]
      refine ⟨?_, hsim.hprom_nodupS⟩
      intro pr hpr
      obtain ⟨d, hd, rfl⟩ := List.mem_map.mp hpr
      obtain ⟨_, _, _, gS, _⟩ := hsim.hprom_cells d hd
      intro heq
      rcases Prod.mk.inj heq with ⟨hfid_eq, hsl_eq⟩
      dsimp only [newEntry] at hfid_eq hsl_eq
      rw [hfid_eq, getStackCell_cons_eq] at gS
      cases hlt_sl : decide (d.slotS < topS.slots.length) with
      | true =>
        have hlt2 := of_decide_eq_true hlt_sl
        omega
      | false =>
        have hge : topS.slots.length ≤ d.slotS := by
          have hn := of_decide_eq_false hlt_sl; omega
        rw [list_getElem?_ge_none _ hge] at gS; cases gS
    hprom_cells := fun d hd => by
      cases hd with
      | head =>
        dsimp only [newEntry, topS']
        rw [list_getElem?_append_self heapH cH,
            getStackCell_cons_eq { topS with slots := topS.slots ++ [cS] } remS topS.slots.length,
            list_getElem?_append_self topS.slots cS]
        exact ⟨cH, cS, rfl, rfl, hslot⟩
      | tail _ hdr =>
        have hltH := (hsim.hprom_disj d hdr).2
        obtain ⟨cH0, cS0, gH0, gS0, hrel0⟩ := hsim.hprom_cells d hdr
        rw [list_getElem?_append_left hltH]
        by_cases hfid : d.fidS = topS.frameId
        · rw [hfid, getStackCell_cons_eq] at gS0
          have hltS : d.slotS < topS.slots.length := by
            by_cases hlt2 : d.slotS < topS.slots.length
            · exact hlt2
            · have hge : topS.slots.length ≤ d.slotS := by omega
              rw [list_getElem?_ge_none _ hge] at gS0; cases gS0
          have gS' : getStackCell (topS' :: remS) d.fidS d.slotS = some cS0 := by
            rw [hfid, getStackCell_cons_eq]
            dsimp only [topS']
            rw [list_getElem?_append_left hltS]
            exact gS0
          exact ⟨cH0, cS0, gH0, gS', hrel0⟩
        · have hne_top : topS.frameId ≠ d.fidS := fun h => hfid h.symm
          rw [getStackCell_cons_ne topS remS d.fidS d.slotS hne_top] at gS0
          have gS' : getStackCell (topS' :: remS) d.fidS d.slotS = some cS0 := by
            rw [getStackCell_cons_ne topS' remS d.fidS d.slotS hne_top]
            exact gS0
          exact ⟨cH0, cS0, gH0, gS', hrel0⟩
    hframes_noSec := fun f hf c hci => by
      cases hf with
      | head =>
        rcases List.mem_append.mp hci with h1 | h2
        · exact hsim.hframes_noSec topS (List.Mem.head _) c h1
        · cases h2 with
          | head => exact hslot.hsecS
          | tail _ hnil => cases hnil
      | tail _ hft => exact hsim.hframes_noSec f (List.Mem.tail _ hft) c hci
  }

/-! ### Checker Antitonicity (`checkBorrowedCode`) & Extensionality (`checkPromotedCode`) -/

theorem argNotInSet_anti {s₁ s₂ : VarSet}
    (hsub : ∀ u, varSetMem u s₁ = true → varSetMem u s₂ = true) (a : Arg) :
    argNotInSet s₂ a = true → argNotInSet s₁ a = true := by
  cases a with
  | lit _ | erased => intros; rfl
  | var u =>
    unfold argNotInSet; dsimp only []
    cases hm1 : varSetMem u s₁
    · intros; rfl
    · rw [hsub u hm1]; simp

theorem argsNotInSet_anti {s₁ s₂ : VarSet}
    (hsub : ∀ u, varSetMem u s₁ = true → varSetMem u s₂ = true) :
    ∀ (args : List Arg), argsNotInSet s₂ args = true → argsNotInSet s₁ args = true
  | [], _ => rfl
  | a :: rest, h => by
    simp only [argsNotInSet, Bool.and_eq_true] at h ⊢
    exact ⟨argNotInSet_anti hsub a h.1, argsNotInSet_anti hsub rest h.2⟩

theorem varSetMem_insert_iff (x y : VarId) (s : VarSet) :
    varSetMem x (varSetInsert y s) = true ↔ x = y ∨ varSetMem x s = true := by
  unfold varSetInsert varSetMem
  by_cases hc : s.contains y = true
  · simp only [hc, ↓reduceIte, List.contains_iff_mem]
    constructor
    · intro hx; exact Or.inr hx
    · intro h; rcases h with rfl | hx
      · exact List.contains_iff_mem.mp hc
      · exact hx
  · simp only [Bool.eq_false_iff.mpr hc, Bool.false_eq_true, ↓reduceIte, List.contains_iff_mem,
      List.mem_cons]

theorem varSetMem_erase_iff (x y : VarId) (s : VarSet) :
    varSetMem x (varSetErase y s) = true ↔ x ≠ y ∧ varSetMem x s = true := by
  unfold varSetErase varSetMem
  simp only [List.contains_iff_mem, List.mem_filter, bne_iff_ne]
  exact ⟨fun ⟨h1, h2⟩ => ⟨h2, h1⟩, fun ⟨h1, h2⟩ => ⟨h2, h1⟩⟩

theorem collectForwardedBorrowParams_mono {s₁ s₂ : VarSet}
    (hsub : ∀ u, varSetMem u s₁ = true → varSetMem u s₂ = true) :
    ∀ (ps : List Param) (args : List Arg) (out₂ : VarSet),
      collectForwardedBorrowParams ps args s₂ = some out₂ →
      ∃ out₁, collectForwardedBorrowParams ps args s₁ = some out₁ ∧
        (∀ u, varSetMem u out₁ = true → varSetMem u out₂ = true)
  | [], [], _, h => by
    simp only [collectForwardedBorrowParams, Option.some.injEq] at h; subst h
    exact ⟨[], rfl, fun _ hu => hu⟩
  | [], _ :: _, _, h => by simp [collectForwardedBorrowParams] at h
  | _ :: _, [], _, h => by simp [collectForwardedBorrowParams] at h
  | p :: ps, a :: as, out₂, h => by
    unfold collectForwardedBorrowParams at h ⊢
    cases a with
    | lit _ | erased =>
      exact collectForwardedBorrowParams_mono hsub ps as out₂ h
    | var v =>
      by_cases hm1 : varSetMem v s₁ = true
      · have hm2 := hsub v hm1
        simp only [hm1, hm2, ↓reduceIte] at h ⊢
        split at h
        · rename_i hown
          simp only [hown, ↓reduceIte]
          cases hc2 : collectForwardedBorrowParams ps as s₂ with
          | none => rw [hc2] at h; cases h
          | some r₂ =>
            rw [hc2] at h; simp only [Option.some.injEq] at h; subst h
            obtain ⟨r₁, hc1, hr_sub⟩ := collectForwardedBorrowParams_mono hsub ps as r₂ hc2
            rw [hc1]
            refine ⟨varSetInsert p.id r₁, rfl, fun u hu => ?_⟩
            rcases (varSetMem_insert_iff u p.id r₁).mp hu with rfl | hur
            · exact (varSetMem_insert_iff p.id p.id r₂).mpr (Or.inl rfl)
            · exact (varSetMem_insert_iff u p.id r₂).mpr (Or.inr (hr_sub u hur))
        · cases h
      · simp only [Bool.eq_false_iff.mpr hm1, Bool.false_eq_true, ↓reduceIte]
        by_cases hm2 : varSetMem v s₂ = true
        · simp only [hm2, ↓reduceIte] at h
          split at h
          · cases hc2 : collectForwardedBorrowParams ps as s₂ with
            | none => rw [hc2] at h; cases h
            | some r₂ =>
              rw [hc2] at h; simp only [Option.some.injEq] at h; subst h
              obtain ⟨r₁, hc1, hr_sub⟩ := collectForwardedBorrowParams_mono hsub ps as r₂ hc2
              exact ⟨r₁, hc1, fun u hu => (varSetMem_insert_iff u p.id r₂).mpr (Or.inr (hr_sub u hu))⟩
          · cases h
        · simp only [Bool.eq_false_iff.mpr hm2, Bool.false_eq_true, ↓reduceIte] at h
          exact collectForwardedBorrowParams_mono hsub ps as out₂ h

mutual
theorem checkBorrowedCode_anti :
    ∀ (fuel : Nat) (prog : Prog) {s₁ s₂ : VarSet},
      (∀ u, varSetMem u s₁ = true → varSetMem u s₂ = true) →
      ∀ (c : Code), checkBorrowedCode fuel prog s₂ c = true →
        checkBorrowedCode fuel prog s₁ c = true
  | fuel, prog, s₁, s₂, hsub, .letBind x own ty rhs k, h => by
    unfold checkBorrowedCode at h ⊢
    simp only [Bool.and_eq_true, Bool.not_eq_true'] at h ⊢
    have hx1 : varSetMem x s₁ = false := by
      cases hm : varSetMem x s₁
      · rfl
      · rw [hsub x hm] at h; cases h.1.1
    exact ⟨⟨hx1, checkBorrowedRhs_anti fuel prog hsub rhs h.1.2⟩,
      checkBorrowedCode_anti fuel prog hsub k h.2⟩
  | fuel, prog, s₁, s₂, hsub, .jp j ps body k, h => by
    unfold checkBorrowedCode at h ⊢
    simp only [Bool.and_eq_true] at h ⊢
    refine ⟨⟨List.all_eq_true.mpr (fun p hp => ?_),
      checkBorrowedCode_anti fuel prog hsub body h.1.2⟩,
      checkBorrowedCode_anti fuel prog hsub k h.2⟩
    have hp2 := List.all_eq_true.mp h.1.1 p hp
    cases hm : varSetMem p.id s₁
    · rfl
    · rw [hsub p.id hm] at hp2; simp at hp2
  | fuel, prog, s₁, s₂, hsub, .jmp _ args, h => by
    unfold checkBorrowedCode at h ⊢
    exact argsNotInSet_anti hsub args h
  | fuel, prog, s₁, s₂, hsub, .cases _ alts def?, h => by
    unfold checkBorrowedCode at h ⊢
    simp only [Bool.and_eq_true] at h ⊢
    exact ⟨checkBorrowedAlts_anti fuel prog hsub alts h.1,
      checkBorrowedOpt_anti fuel prog hsub def? h.2⟩
  | _, _, s₁, _, hsub, .ret x, h => by
    unfold checkBorrowedCode at h ⊢
    cases hm : varSetMem x s₁
    · rfl
    · rw [hsub x hm] at h; simp at h
  | _, _, _, _, _, .unreach, _ => by unfold checkBorrowedCode; rfl
  | fuel, prog, s₁, s₂, hsub, .oset x _ y k, h => by
    unfold checkBorrowedCode at h ⊢
    simp only [Bool.and_eq_true] at h ⊢
    have hx1 : (!varSetMem x s₁) = true := by
      cases hm : varSetMem x s₁
      · rfl
      · rw [hsub x hm] at h; simp at h
    exact ⟨⟨hx1, argNotInSet_anti hsub y h.1.2⟩, checkBorrowedCode_anti fuel prog hsub k h.2⟩
  | fuel, prog, s₁, s₂, hsub, .sset x _ y k, h => by
    unfold checkBorrowedCode at h ⊢
    simp only [Bool.and_eq_true] at h ⊢
    have hx1 : (!varSetMem x s₁) = true := by
      cases hm : varSetMem x s₁
      · rfl
      · rw [hsub x hm] at h; simp at h
    have hy1 : (!varSetMem y s₁) = true := by
      cases hm : varSetMem y s₁
      · rfl
      · rw [hsub y hm] at h; simp at h
    exact ⟨⟨hx1, hy1⟩, checkBorrowedCode_anti fuel prog hsub k h.2⟩
  | fuel, prog, s₁, s₂, hsub, .setTag x _ k, h
  | fuel, prog, s₁, s₂, hsub, .inc x _ _ k, h
  | fuel, prog, s₁, s₂, hsub, .dec x _ _ k, h
  | fuel, prog, s₁, s₂, hsub, .del x k, h
  | fuel, prog, s₁, s₂, hsub, .wipeFree x k, h => by
    unfold checkBorrowedCode at h ⊢
    simp only [Bool.and_eq_true] at h ⊢
    have hx1 : (!varSetMem x s₁) = true := by
      cases hm : varSetMem x s₁
      · rfl
      · rw [hsub x hm] at h; simp at h
    exact ⟨hx1, checkBorrowedCode_anti fuel prog hsub k h.2⟩
  | _, _, _, _, _, .wipeStack _ _, h
  | _, _, _, _, _, .pushFrame _, h
  | _, _, _, _, _, .popFrame _, h => by simp [checkBorrowedCode] at h

theorem checkBorrowedAlts_anti :
    ∀ (fuel : Nat) (prog : Prog) {s₁ s₂ : VarSet},
      (∀ u, varSetMem u s₁ = true → varSetMem u s₂ = true) →
      ∀ (alts : CaseAlts), checkBorrowedAlts fuel prog s₂ alts = true →
        checkBorrowedAlts fuel prog s₁ alts = true
  | _, _, _, _, _, .nil, _ => by unfold checkBorrowedAlts; rfl
  | fuel, prog, s₁, s₂, hsub, .cons _ b rest, h => by
    unfold checkBorrowedAlts at h ⊢
    simp only [Bool.and_eq_true] at h ⊢
    exact ⟨checkBorrowedCode_anti fuel prog hsub b h.1,
      checkBorrowedAlts_anti fuel prog hsub rest h.2⟩

theorem checkBorrowedOpt_anti :
    ∀ (fuel : Nat) (prog : Prog) {s₁ s₂ : VarSet},
      (∀ u, varSetMem u s₁ = true → varSetMem u s₂ = true) →
      ∀ (opt : OptCode), checkBorrowedOpt fuel prog s₂ opt = true →
        checkBorrowedOpt fuel prog s₁ opt = true
  | _, _, _, _, _, .none, _ => by unfold checkBorrowedOpt; rfl
  | fuel, prog, s₁, s₂, hsub, .some b, h => by
    unfold checkBorrowedOpt at h ⊢
    exact checkBorrowedCode_anti fuel prog hsub b h

theorem checkBorrowedRhs_anti :
    ∀ (fuel : Nat) (prog : Prog) {s₁ s₂ : VarSet},
      (∀ u, varSetMem u s₁ = true → varSetMem u s₂ = true) →
      ∀ (rhs : LetRhs), checkBorrowedRhs fuel prog s₂ rhs = true →
        checkBorrowedRhs fuel prog s₁ rhs = true
  | _, _, _, _, _, .lit _, _ | _, _, _, _, _, .globalConst _ _, _
  | _, _, _, _, _, .oproj _ _, _ | _, _, _, _, _, .sproj _ _, _ => by
    unfold checkBorrowedRhs; rfl
  | _, _, s₁, _, hsub, .copy src, h
  | _, _, s₁, _, hsub, .isShared src, h
  | _, _, s₁, _, hsub, .reset _ src, h => by
    unfold checkBorrowedRhs at h ⊢
    dsimp only [] at h ⊢
    cases hm : varSetMem src s₁
    · simp
    · rw [hsub src hm] at h; simp at h
  | _, _, _, _, hsub, .binOp _ l r, h => by
    unfold checkBorrowedRhs at h ⊢
    simp only [Bool.and_eq_true] at h ⊢
    exact ⟨argNotInSet_anti hsub l h.1, argNotInSet_anti hsub r h.2⟩
  | _, _, _, _, hsub, .allocCtor _ args _ _, h
  | _, _, _, _, hsub, .pap _ args, h => by
    unfold checkBorrowedRhs at h ⊢
    exact argsNotInSet_anti hsub args h
  | _, _, _, _, _, .sallocCtor _ _ _ _, h => by simp [checkBorrowedRhs] at h
  | _, _, s₁, _, hsub, .reuse tok _ args _, h => by
    unfold checkBorrowedRhs at h ⊢
    simp only [Bool.and_eq_true] at h ⊢
    have ht : (!varSetMem tok s₁) = true := by
      cases hm : varSetMem tok s₁
      · rfl
      · rw [hsub tok hm] at h; simp at h
    exact ⟨ht, argsNotInSet_anti hsub args h.2⟩
  | fuel, prog, s₁, s₂, hsub, .call fnName args, h => by
    unfold checkBorrowedRhs at h ⊢
    by_cases ha1 : argsNotInSet s₁ args = true
    · simp [ha1]
    · have ha2 : argsNotInSet s₂ args = false := by
        cases h2 : argsNotInSet s₂ args
        · rfl
        · exfalso; exact ha1 (argsNotInSet_anti hsub args h2)
      simp only [Bool.eq_false_iff.mpr ha1, ha2, Bool.false_eq_true, ↓reduceIte] at h ⊢
      cases fuel with
      | zero => cases h
      | succ fuel' =>
        cases hfind : findFn prog fnName with
        | none => rw [hfind] at h; cases h
        | some callee =>
          rw [hfind] at h; dsimp only [] at h ⊢
          simp only [Bool.and_eq_true] at h ⊢
          refine ⟨h.1, ?_⟩
          cases hcol2 : collectForwardedBorrowParams callee.params args s₂ with
          | none => rw [hcol2] at h; cases h.2
          | some sub₂ =>
            rw [hcol2] at h; dsimp only [] at h
            obtain ⟨sub₁, hcol1, hsub_inner⟩ :=
              collectForwardedBorrowParams_mono hsub callee.params args sub₂ hcol2
            rw [hcol1]; dsimp only []
            rw [checkBorrowedRec_eq] at h ⊢
            exact checkBorrowedCode_anti fuel' prog hsub_inner callee.body h.2
end

theorem varSetEq_iff (a b : VarSet) :
    varSetEq a b = true ↔ (∀ v, varSetMem v a = varSetMem v b) := by
  unfold varSetEq
  simp only [Bool.and_eq_true, List.all_eq_true]
  constructor
  · intro ⟨hab, hba⟩ v
    cases hva : varSetMem v a <;> cases hvb : varSetMem v b
    · rfl
    · exfalso
      have hm := hba v (List.contains_iff_mem.mp hvb)
      rw [hva] at hm; cases hm
    · exfalso
      have hm := hab v (List.contains_iff_mem.mp hva)
      rw [hvb] at hm; cases hm
    · rfl
  · intro heq
    refine ⟨fun x hx => ?_, fun x hx => ?_⟩
    · rw [← heq x]; exact List.contains_iff_mem.mpr hx
    · rw [heq x]; exact List.contains_iff_mem.mpr hx

theorem checkPromotedRhs_live_ext {prog : Prog} {selfName : String} {promoted l₁ l₂ : VarSet}
    (hlive : ∀ v, varSetMem v l₁ = varSetMem v l₂) (rhs : LetRhs) :
    checkPromotedRhs prog selfName promoted l₁ rhs = true →
    checkPromotedRhs prog selfName promoted l₂ rhs = true := by
  cases rhs with
  | lit _ | globalConst _ _ | copy _ | isShared _ | reset _ _
  | binOp _ _ _ | allocCtor _ _ _ _ | pap _ _ | sallocCtor _ _ _ _ | reuse _ _ _ _ =>
    unfold checkPromotedRhs; exact id
  | oproj _ src | sproj _ src =>
    unfold checkPromotedRhs; dsimp only []; rw [hlive src]; exact id
  | call fnName args =>
    unfold checkPromotedRhs
    by_cases ha : argsNotInSet promoted args = true
    · simp [ha]
    · simp only [Bool.eq_false_iff.mpr ha, Bool.false_eq_true, ↓reduceIte, Bool.and_eq_true,
        List.all_eq_true]
      intro ⟨⟨⟨hargs, hself⟩, hnr⟩, hrest⟩
      refine ⟨⟨⟨fun a hma => ?_, hself⟩, hnr⟩, ?_⟩
      · have h1 := hargs a hma
        cases a with
        | lit _ | erased => rfl
        | var v => dsimp only [] at h1 ⊢; rw [← hlive v]; exact h1
      · cases hfind : findFn prog fnName with
        | none => rw [hfind] at hrest; cases hrest
        | some callee =>
          rw [hfind] at hrest; dsimp only [] at hrest ⊢
          simp only [Bool.and_eq_true] at hrest ⊢
          refine ⟨hrest.1, ?_⟩
          cases hcol1 : collectForwardedBorrowParams callee.params args l₁ with
          | none => rw [hcol1] at hrest; cases hrest.2
          | some sub₁ =>
            rw [hcol1] at hrest; dsimp only [] at hrest
            have hsub12 : ∀ u, varSetMem u l₂ = true → varSetMem u l₁ = true := by
              intro u hu; rw [hlive u]; exact hu
            obtain ⟨sub₂, hcol2, hsub_out⟩ :=
              collectForwardedBorrowParams_mono hsub12 callee.params args sub₁ hcol1
            rw [hcol2]; dsimp only []
            exact checkBorrowedCode_anti prog.length prog hsub_out callee.body hrest.2

mutual
/-- `checkPromotedCode` is invariant under set-equivalent `live` lists (`∀ v, varSetMem v l₁ = varSetMem v l₂`). -/
theorem checkPromotedCode_live_ext {prog : Prog} {selfName : String} {layouts : LayoutEnv}
    {promoted : VarSet} :
    ∀ (jpLive : List (JpId × VarSet)) {l₁ l₂ : VarSet} (c : Code),
      (∀ v, varSetMem v l₁ = varSetMem v l₂) →
      checkPromotedCode prog selfName layouts promoted jpLive l₁ c = true →
      checkPromotedCode prog selfName layouts promoted jpLive l₂ c = true
  | jpLive, l₁, l₂, .letBind x own ty rhs k, hlive, h => by
    unfold checkPromotedCode at h ⊢
    by_cases hxp : varSetMem x promoted = true
    · simp only [hxp, ↓reduceIte] at h ⊢
      rw [← hlive x]
      by_cases hxl : varSetMem x l₁ = true
      · simp [hxl] at h
      · simp only [Bool.eq_false_iff.mpr hxl, Bool.false_eq_true, ↓reduceIte] at h ⊢
        cases ty with
        | scalar => cases h
        | obj tname =>
          cases rhs with
          | allocCtor tag args bytes sec =>
            cases sec with
            | true => cases h
            | false =>
              dsimp only [] at h ⊢
              cases hlay : lookupLayout layouts tname with
              | none => rw [hlay] at h; cases h
              | some layout =>
                rw [hlay] at h
                dsimp only [] at h ⊢
                simp only [Bool.and_eq_true] at h ⊢
                refine ⟨h.1, checkPromotedCode_live_ext jpLive k ?_ h.2⟩
                intro v
                cases hv1 : varSetMem v (varSetInsert x l₁) <;>
                  cases hv2 : varSetMem v (varSetInsert x l₂)
                · rfl
                · exfalso
                  rcases (varSetMem_insert_iff v x l₂).mp hv2 with rfl | hvl2
                  · have ht := (varSetMem_insert_iff v v l₁).mpr (Or.inl rfl); rw [hv1] at ht; cases ht
                  · rw [← hlive v] at hvl2
                    have ht := (varSetMem_insert_iff v x l₁).mpr (Or.inr hvl2); rw [hv1] at ht; cases ht
                · exfalso
                  rcases (varSetMem_insert_iff v x l₁).mp hv1 with rfl | hvl1
                  · have ht := (varSetMem_insert_iff v v l₂).mpr (Or.inl rfl); rw [hv2] at ht; cases ht
                  · rw [hlive v] at hvl1
                    have ht := (varSetMem_insert_iff v x l₂).mpr (Or.inr hvl1); rw [hv2] at ht; cases ht
                · rfl
          | _ => cases h
    · simp only [Bool.eq_false_iff.mpr hxp, Bool.false_eq_true, ↓reduceIte, Bool.and_eq_true] at h ⊢
      exact ⟨checkPromotedRhs_live_ext hlive rhs h.1, checkPromotedCode_live_ext jpLive k hlive h.2⟩
  | jpLive, l₁, l₂, .jp j ps body k, hlive, h => by
    unfold checkPromotedCode at h ⊢
    simp only [Bool.and_eq_true] at h ⊢
    exact ⟨h.1, h.2.1, checkPromotedCode_live_ext _ k hlive h.2.2⟩
  | jpLive, l₁, l₂, .jmp j args, hlive, h => by
    unfold checkPromotedCode at h ⊢
    simp only [Bool.and_eq_true] at h ⊢
    refine ⟨h.1, ?_⟩
    cases hjl : assocGet jpLive j with
    | none => rw [hjl] at h; cases h.2
    | some expected =>
      rw [hjl] at h
      dsimp only [] at h ⊢
      have heq1 := (varSetEq_iff l₁ expected).mp h.2
      exact (varSetEq_iff l₂ expected).mpr (fun v => (hlive v).symm.trans (heq1 v))
  | jpLive, l₁, l₂, .cases discr alts def?, hlive, h => by
    unfold checkPromotedCode at h ⊢
    simp only [Bool.and_eq_true] at h ⊢
    rw [← hlive discr]
    exact ⟨⟨h.1.1, checkPromotedAlts_live_ext jpLive alts hlive h.1.2⟩,
      checkPromotedOpt_live_ext jpLive def? hlive h.2⟩
  | _, l₁, l₂, .ret x, hlive, h => by
    unfold checkPromotedCode at h ⊢
    simp only [Bool.and_eq_true] at h ⊢
    refine ⟨?_, h.2⟩
    cases hl2 : l₂ with
    | nil => rfl
    | cons v rest =>
      have hm2 : varSetMem v (v :: rest) = true := by simp [varSetMem]
      rw [← hl2, ← hlive v] at hm2
      cases l₁ with
      | nil => simp [varSetMem] at hm2
      | cons _ _ => simp [List.isEmpty] at h
  | _, _, _, .unreach, _, _ => rfl
  | jpLive, l₁, l₂, .oset x _ y k, hlive, h => by
    unfold checkPromotedCode at h ⊢
    simp only [Bool.and_eq_true] at h ⊢
    rw [← hlive x]
    exact ⟨h.1, checkPromotedCode_live_ext jpLive k hlive h.2⟩
  | jpLive, l₁, l₂, .sset x _ y k, hlive, h => by
    unfold checkPromotedCode at h ⊢
    simp only [Bool.and_eq_true] at h ⊢
    rw [← hlive x]
    exact ⟨h.1, checkPromotedCode_live_ext jpLive k hlive h.2⟩
  | jpLive, l₁, l₂, .setTag x _ k, hlive, h => by
    unfold checkPromotedCode at h ⊢
    simp only [Bool.and_eq_true] at h ⊢
    rw [← hlive x]
    exact ⟨h.1, checkPromotedCode_live_ext jpLive k hlive h.2⟩
  | jpLive, l₁, l₂, .inc x _ _ k, hlive, h
  | jpLive, l₁, l₂, .wipeFree x k, hlive, h => by
    unfold checkPromotedCode at h ⊢
    simp only [Bool.and_eq_true] at h ⊢
    exact ⟨h.1, checkPromotedCode_live_ext jpLive k hlive h.2⟩
  | jpLive, l₁, l₂, .dec x n _ k, hlive, h => by
    unfold checkPromotedCode at h ⊢
    by_cases hxp : varSetMem x promoted = true
    · simp only [hxp, ↓reduceIte, Bool.and_eq_true] at h ⊢
      rw [← hlive x]
      refine ⟨h.1, checkPromotedCode_live_ext jpLive k ?_ h.2⟩
      intro v
      cases hv1 : varSetMem v (varSetErase x l₁) <;>
        cases hv2 : varSetMem v (varSetErase x l₂)
      · rfl
      · exfalso
        obtain ⟨hne, hvl2⟩ := (varSetMem_erase_iff v x l₂).mp hv2
        rw [← hlive v] at hvl2
        have ht := (varSetMem_erase_iff v x l₁).mpr ⟨hne, hvl2⟩; rw [hv1] at ht; cases ht
      · exfalso
        obtain ⟨hne, hvl1⟩ := (varSetMem_erase_iff v x l₁).mp hv1
        rw [hlive v] at hvl1
        have ht := (varSetMem_erase_iff v x l₂).mpr ⟨hne, hvl1⟩; rw [hv2] at ht; cases ht
      · rfl
    · simp only [Bool.eq_false_iff.mpr hxp, Bool.false_eq_true, ↓reduceIte] at h ⊢
      exact checkPromotedCode_live_ext jpLive k hlive h
  | jpLive, l₁, l₂, .del x k, hlive, h => by
    unfold checkPromotedCode at h ⊢
    by_cases hxp : varSetMem x promoted = true
    · simp only [hxp, ↓reduceIte, Bool.and_eq_true] at h ⊢
      rw [← hlive x]
      refine ⟨h.1, checkPromotedCode_live_ext jpLive k ?_ h.2⟩
      intro v
      cases hv1 : varSetMem v (varSetErase x l₁) <;>
        cases hv2 : varSetMem v (varSetErase x l₂)
      · rfl
      · exfalso
        obtain ⟨hne, hvl2⟩ := (varSetMem_erase_iff v x l₂).mp hv2
        rw [← hlive v] at hvl2
        have ht := (varSetMem_erase_iff v x l₁).mpr ⟨hne, hvl2⟩; rw [hv1] at ht; cases ht
      · exfalso
        obtain ⟨hne, hvl1⟩ := (varSetMem_erase_iff v x l₁).mp hv1
        rw [hlive v] at hvl1
        have ht := (varSetMem_erase_iff v x l₂).mpr ⟨hne, hvl1⟩; rw [hv2] at ht; cases ht
      · rfl
    · simp only [Bool.eq_false_iff.mpr hxp, Bool.false_eq_true, ↓reduceIte] at h ⊢
      exact checkPromotedCode_live_ext jpLive k hlive h
  | _, _, _, .wipeStack _ _, _, h
  | _, _, _, .pushFrame _, _, h
  | _, _, _, .popFrame _, _, h => by simp [checkPromotedCode] at h

theorem checkPromotedAlts_live_ext {prog : Prog} {selfName : String} {layouts : LayoutEnv}
    {promoted : VarSet} :
    ∀ (jpLive : List (JpId × VarSet)) {l₁ l₂ : VarSet} (alts : CaseAlts),
      (∀ v, varSetMem v l₁ = varSetMem v l₂) →
      checkPromotedAlts prog selfName layouts promoted jpLive l₁ alts = true →
      checkPromotedAlts prog selfName layouts promoted jpLive l₂ alts = true
  | _, _, _, .nil, _, _ => by unfold checkPromotedAlts; rfl
  | jpLive, _, _, .cons _ b rest, hlive, h => by
    unfold checkPromotedAlts at h ⊢
    simp only [Bool.and_eq_true] at h ⊢
    exact ⟨checkPromotedCode_live_ext jpLive b hlive h.1,
      checkPromotedAlts_live_ext jpLive rest hlive h.2⟩

theorem checkPromotedOpt_live_ext {prog : Prog} {selfName : String} {layouts : LayoutEnv}
    {promoted : VarSet} :
    ∀ (jpLive : List (JpId × VarSet)) {l₁ l₂ : VarSet} (opt : OptCode),
      (∀ v, varSetMem v l₁ = varSetMem v l₂) →
      checkPromotedOpt prog selfName layouts promoted jpLive l₁ opt = true →
      checkPromotedOpt prog selfName layouts promoted jpLive l₂ opt = true
  | _, _, _, .none, _, _ => by unfold checkPromotedOpt; rfl
  | jpLive, _, _, .some b, hlive, h => by
    unfold checkPromotedOpt at h ⊢
    exact checkPromotedCode_live_ext jpLive b hlive h
end

/-! ## Section 3b: Per-Frame Environment, Join-Point, Call-Stack, and Machine Bisimulation -/

@[simp] def findPromByVar : List LivePromEntry → VarId → Option LivePromEntry
  | [], _ => none
  | e :: rest, x => if x == e.var then some e else findPromByVar rest x

theorem findPromByVar_some :
    ∀ {es : List LivePromEntry} {x : VarId} {e : LivePromEntry},
      findPromByVar es x = some e → e ∈ es ∧ e.var = x
  | [], _, _, h => by simp at h
  | hd :: tl, x, e, h => by
    unfold findPromByVar at h
    by_cases hx : (x == hd.var) = true
    · simp only [hx, ↓reduceIte, Option.some.injEq] at h; subst h
      exact ⟨List.Mem.head _, (eq_of_beq hx).symm⟩
    · simp only [Bool.eq_false_iff.mpr hx, Bool.false_eq_true, ↓reduceIte] at h
      obtain ⟨hm, hv⟩ := findPromByVar_some h
      exact ⟨List.Mem.tail _ hm, hv⟩

theorem findPromByVar_isSome_eq_varSetMem :
    ∀ (es : List LivePromEntry) (x : VarId),
      (findPromByVar es x).isSome = varSetMem x (es.map (·.var))
  | [], _ => rfl
  | hd :: tl, x => by
    unfold findPromByVar varSetMem
    simp only [List.map]
    by_cases hx : (x == hd.var) = true
    · have heq := eq_of_beq hx; subst heq
      simp
    · have hbf : (x == hd.var) = false := Bool.eq_false_iff.mpr hx
      simp only [hbf, Bool.false_eq_true, ↓reduceIte]
      rw [findPromByVar_isSome_eq_varSetMem tl x]
      unfold varSetMem
      rw [List.contains_cons]
      simp [hbf]

theorem findPromByVar_none_of_not_mem {es : List LivePromEntry} {x : VarId}
    (h : varSetMem x (es.map (·.var)) = false) :
    findPromByVar es x = none := by
  have his := findPromByVar_isSome_eq_varSetMem es x
  rw [h] at his
  cases hf : findPromByVar es x with
  | none => rfl
  | some _ => rw [hf] at his; cases his

theorem findPromByVar_filter_self :
    ∀ {es : List LivePromEntry} {x : VarId} {e : LivePromEntry},
      ListNodup (es.map (·.var)) →
      e ∈ es → e.var = x →
      findPromByVar (es.filter (fun d => d != e)) x = none ∧
      (∀ y, y ≠ x → findPromByVar (es.filter (fun d => d != e)) y = findPromByVar es y)
  | [], _, _, _, hmem, _ => by cases hmem
  | hd :: tl, x, e, ⟨hnot, htl⟩, hmem, hvar => by
    cases hmem with
    | head =>
      subst hvar
      have hkeep : ∀ (r : List LivePromEntry),
          (∀ y ∈ r.map (·.var), y ≠ hd.var) →
          r.filter (fun d => d != hd) = r := by
        intro r
        induction r with
        | nil => intros; rfl
        | cons a r' ihr =>
          intro hnr
          have hne_a : a ≠ hd := fun ha => by
            subst ha; exact hnr a.var (List.Mem.head _) rfl
          have hbne : (a != hd) = true := bne_iff_ne.mpr hne_a
          simp [List.filter, hbne, ihr (fun y hy => hnr y (List.Mem.tail _ hy))]
      have hbe_f : (hd != hd) = false := by simp
      simp only [List.filter, hbe_f, hkeep tl hnot]
      refine ⟨?_, ?_⟩
      · apply findPromByVar_none_of_not_mem
        cases hmem2 : varSetMem hd.var (tl.map (·.var))
        · rfl
        · exfalso
          exact hnot hd.var (List.contains_iff_mem.mp hmem2) rfl
      · intro y hy
        have hby : (y == hd.var) = false := beq_eq_false_iff_ne.mpr hy
        simp [hby]
    | tail _ hmem_tl =>
      have hne_hd : hd ≠ e := fun h => by
        subst h
        exact hnot hd.var (List.mem_map.mpr ⟨hd, hmem_tl, rfl⟩) rfl
      have hbne : (hd != e) = true := bne_iff_ne.mpr hne_hd
      obtain ⟨hself_tl, hother_tl⟩ := findPromByVar_filter_self htl hmem_tl hvar
      simp only [List.filter, hbne]
      refine ⟨?_, ?_⟩
      · have hne_var : x ≠ hd.var := by
          intro hxv; rw [← hvar] at hxv
          exact hnot e.var (List.mem_map.mpr ⟨e, hmem_tl, rfl⟩) hxv
        have hbx : (x == hd.var) = false := beq_eq_false_iff_ne.mpr hne_var
        simp [hbx, hself_tl]
      · intro y hy
        by_cases hyhd : (y == hd.var) = true
        · simp [hyhd]
        · simp [Bool.eq_false_iff.mpr hyhd, hother_tl y hy]

theorem varSetMem_filter_self {es : List LivePromEntry} {x : VarId} {e : LivePromEntry}
    (hnd : ListNodup (es.map (·.var))) (hmem : e ∈ es) (hvar : e.var = x) :
    ∀ v, varSetMem v ((es.filter (fun d => d != e)).map (·.var)) =
         varSetMem v (varSetErase x (es.map (·.var))) := by
  obtain ⟨hself, hother⟩ := findPromByVar_filter_self hnd hmem hvar
  intro v
  rw [← findPromByVar_isSome_eq_varSetMem]
  by_cases hvx : v = x
  · subst hvx
    rw [hself]
    cases he : varSetMem v (varSetErase v (es.map (·.var)))
    · rfl
    · exfalso; exact ((varSetMem_erase_iff v v _).mp he).1 rfl
  · rw [hother v hvx, findPromByVar_isSome_eq_varSetMem]
    cases hl : varSetMem v (es.map (·.var)) <;>
      cases hr : varSetMem v (varSetErase x (es.map (·.var)))
    · rfl
    · exfalso; have h2 := ((varSetMem_erase_iff v x _).mp hr).2; rw [hl] at h2; cases h2
    · exfalso; have h2 := (varSetMem_erase_iff v x _).mpr ⟨hvx, hl⟩; rw [hr] at h2; cases h2
    · rfl

/-- Option-lifted `ValHeapRel`. -/
def OptValHeapRel (πHeap : Nat → Option Nat) : Option Val → Option Val → Prop
  | none, none => True
  | some vH, some vS => ValHeapRel πHeap vH vS
  | _, _ => False

theorem optValHeapRel_mono {π₁ π₂ : Nat → Option Nat}
    (hmono : ∀ a b, π₁ a = some b → π₂ a = some b)
    {oH oS : Option Val} (hr : OptValHeapRel π₁ oH oS) :
    OptValHeapRel π₂ oH oS := by
  cases oH <;> cases oS <;> try exact hr
  exact valHeapRel_mono hmono hr

/-- Environment relation between unlowered `envH` and stack-lowered `envS` for one activation. -/
def EnvStackRel (πHeap : Nat → Option Nat) (promoted : VarSet)
    (liveEntries borrowedEntries : List LivePromEntry) (envH envS : Env) : Prop :=
  ∀ z : VarId,
    match findPromByVar liveEntries z with
    | some e =>
      envLookup envH z = some (.ptr (.heap e.addrH)) ∧
      envLookup envS z = some (.ptr (.stack e.fidS e.slotS))
    | none =>
      match findPromByVar borrowedEntries z with
      | some b =>
        envLookup envH z = some (.ptr (.heap b.addrH)) ∧
        envLookup envS z = some (.ptr (.stack b.fidS b.slotS))
      | none =>
        if varSetMem z promoted then True
        else OptValHeapRel πHeap (envLookup envH z) (envLookup envS z)

theorem envStackRel_mono {π₁ π₂ : Nat → Option Nat}
    (hmono : ∀ a b, π₁ a = some b → π₂ a = some b)
    {promoted : VarSet} {liveEntries borrowedEntries : List LivePromEntry} {envH envS : Env}
    (henv : EnvStackRel π₁ promoted liveEntries borrowedEntries envH envS) :
    EnvStackRel π₂ promoted liveEntries borrowedEntries envH envS := by
  intro z
  have hz := henv z
  cases hfl : findPromByVar liveEntries z with
  | some _ => rw [hfl] at hz; exact hz
  | none =>
    rw [hfl] at hz
    cases hfb : findPromByVar borrowedEntries z with
    | some _ => rw [hfb] at hz; exact hz
    | none =>
      rw [hfb] at hz
      dsimp only [] at hz ⊢
      by_cases hzp : varSetMem z promoted = true
      · simp [hzp]
      · simp only [Bool.eq_false_iff.mpr hzp, Bool.false_eq_true, ↓reduceIte] at hz ⊢
        exact optValHeapRel_mono hmono hz

theorem envStackRel_lookup_nonStack {πHeap : Nat → Option Nat} {promoted : VarSet}
    {liveEntries borrowedEntries : List LivePromEntry} {envH envS : Env}
    (henv : EnvStackRel πHeap promoted liveEntries borrowedEntries envH envS)
    (hlive_sub : ∀ e ∈ liveEntries, varSetMem e.var promoted = true)
    {z : VarId} (hnp : varSetMem z promoted = false)
    (hnb : findPromByVar borrowedEntries z = none) :
    OptValHeapRel πHeap (envLookup envH z) (envLookup envS z) := by
  have hz := henv z
  have hnl : findPromByVar liveEntries z = none := by
    cases hfl : findPromByVar liveEntries z with
    | none => rfl
    | some e =>
      obtain ⟨hm, hvar⟩ := findPromByVar_some hfl
      have hp := hlive_sub e hm
      rw [hvar, hnp] at hp; cases hp
  rw [hnl, hnb] at hz
  simp [hnp] at hz
  exact hz

theorem evalArgRaw_nonStack_sim {πHeap : Nat → Option Nat} {promoted : VarSet}
    {liveEntries borrowedEntries : List LivePromEntry} {envH envS : Env}
    (henv : EnvStackRel πHeap promoted liveEntries borrowedEntries envH envS)
    (hlive_sub : ∀ e ∈ liveEntries, varSetMem e.var promoted = true)
    {a : Arg} (hnp : argNotInSet promoted a = true)
    (hnb : ∀ b ∈ borrowedEntries, argNotInSet [b.var] a = true) :
    (evalArgRaw envH a = none ∧ evalArgRaw envS a = none) ∨
    (∃ vH vS, evalArgRaw envH a = some vH ∧ evalArgRaw envS a = some vS ∧ ValHeapRel πHeap vH vS) := by
  cases a with
  | lit n => exact Or.inr ⟨.scalar n, .scalar n, rfl, rfl, rfl⟩
  | erased => exact Or.inr ⟨.erased, .erased, rfl, rfl, trivial⟩
  | var z =>
    have hzp : varSetMem z promoted = false := by
      unfold argNotInSet at hnp; simpa using hnp
    have hzb : findPromByVar borrowedEntries z = none := by
      cases hfb : findPromByVar borrowedEntries z with
      | none => rfl
      | some b =>
        obtain ⟨hmb, hvb⟩ := findPromByVar_some hfb
        have hb1 := hnb b hmb
        unfold argNotInSet varSetMem at hb1
        rw [hvb] at hb1; simp at hb1
    have hopt := envStackRel_lookup_nonStack henv hlive_sub hzp hzb
    unfold evalArgRaw; dsimp only []
    cases gH : envLookup envH z <;> cases gS : envLookup envS z
    · exact Or.inl ⟨rfl, rfl⟩
    · rw [gH, gS] at hopt; cases hopt
    · rw [gH, gS] at hopt; cases hopt
    · rw [gH, gS] at hopt; exact Or.inr ⟨_, _, rfl, rfl, hopt⟩

theorem evalArgsRaw_nonStack_sim {πHeap : Nat → Option Nat} {promoted : VarSet}
    {liveEntries borrowedEntries : List LivePromEntry} {envH envS : Env}
    (henv : EnvStackRel πHeap promoted liveEntries borrowedEntries envH envS)
    (hlive_sub : ∀ e ∈ liveEntries, varSetMem e.var promoted = true) :
    ∀ {args : List Arg},
      argsNotInSet promoted args = true →
      (∀ b ∈ borrowedEntries, argsNotInSet [b.var] args = true) →
      (evalArgsRaw envH args = none ∧ evalArgsRaw envS args = none) ∨
      (∃ vsH vsS, evalArgsRaw envH args = some vsH ∧ evalArgsRaw envS args = some vsS ∧
        ValsHeapRel πHeap vsH vsS)
  | [], _, _ => Or.inr ⟨[], [], rfl, rfl, .nil⟩
  | a :: rest, hnp, hnb => by
    simp only [argsNotInSet, Bool.and_eq_true] at hnp
    have hnb_a : ∀ b ∈ borrowedEntries, argNotInSet [b.var] a = true := by
      intro b hb; have h := hnb b hb; simp only [argsNotInSet, Bool.and_eq_true] at h; exact h.1
    have hnb_r : ∀ b ∈ borrowedEntries, argsNotInSet [b.var] rest = true := by
      intro b hb; have h := hnb b hb; simp only [argsNotInSet, Bool.and_eq_true] at h; exact h.2
    unfold evalArgsRaw
    rcases evalArgRaw_nonStack_sim henv hlive_sub hnp.1 hnb_a with
      ⟨hnH, hnS⟩ | ⟨vH, vS, hsH, hsS, hv⟩
    · rw [hnH, hnS]; exact Or.inl ⟨rfl, rfl⟩
    · rw [hsH, hsS]
      rcases evalArgsRaw_nonStack_sim henv hlive_sub hnp.2 hnb_r with
        ⟨hrnH, hrnS⟩ | ⟨vsH, vsS, hrsH, hrsS, hvs⟩
      · rw [hrnH, hrnS]; exact Or.inl ⟨rfl, rfl⟩
      · rw [hrsH, hrsS]; exact Or.inr ⟨vH :: vsH, vS :: vsS, rfl, rfl, .cons hv hvs⟩

theorem envStackRel_bind_nonStack {πHeap : Nat → Option Nat} {promoted : VarSet}
    {liveEntries borrowedEntries : List LivePromEntry} {envH envS : Env}
    (henv : EnvStackRel πHeap promoted liveEntries borrowedEntries envH envS)
    (hlive_sub : ∀ e ∈ liveEntries, varSetMem e.var promoted = true)
    {x : VarId} (hxp : varSetMem x promoted = false)
    (hxb : findPromByVar borrowedEntries x = none)
    {vH vS : Val} (hv : ValHeapRel πHeap vH vS) :
    EnvStackRel πHeap promoted liveEntries borrowedEntries (envBind envH x vH) (envBind envS x vS) := by
  intro z
  by_cases hzx : z = x
  · subst hzx
    have hxl : findPromByVar liveEntries z = none := by
      cases hfl : findPromByVar liveEntries z with
      | none => rfl
      | some e =>
        obtain ⟨hm, hvar⟩ := findPromByVar_some hfl
        have hp := hlive_sub e hm; rw [hvar, hxp] at hp; cases hp
    rw [hxl, hxb]; simp [hxp, OptValHeapRel]; exact hv
  · have hz := henv z
    cases hfl : findPromByVar liveEntries z with
    | some e =>
      rw [hfl] at hz
      rw [envLookup_bind_ne _ _ _ _ hzx, envLookup_bind_ne _ _ _ _ hzx]; exact hz
    | none =>
      rw [hfl] at hz
      cases hfb : findPromByVar borrowedEntries z with
      | some b =>
        rw [hfb] at hz
        rw [envLookup_bind_ne _ _ _ _ hzx, envLookup_bind_ne _ _ _ _ hzx]; exact hz
      | none =>
        rw [hfb] at hz
        dsimp only [] at hz ⊢
        by_cases hzp : varSetMem z promoted = true
        · simp [hzp]
        · simp only [Bool.eq_false_iff.mpr hzp, Bool.false_eq_true, ↓reduceIte] at hz ⊢
          rw [envLookup_bind_ne _ _ _ _ hzx, envLookup_bind_ne _ _ _ _ hzx]; exact hz

theorem envStackRel_bindParams_nonStack {πHeap : Nat → Option Nat} {promoted : VarSet}
    {liveEntries borrowedEntries : List LivePromEntry}
    (hlive_sub : ∀ e ∈ liveEntries, varSetMem e.var promoted = true) :
    ∀ {ps : List Param} {vsH vsS : List Val} {envH envS : Env},
      ValsHeapRel πHeap vsH vsS →
      EnvStackRel πHeap promoted liveEntries borrowedEntries envH envS →
      ps.all (fun p => !varSetMem p.id promoted) = true →
      (∀ b ∈ borrowedEntries, ps.all (fun p => !varSetMem p.id [b.var]) = true) →
      (bindParams ps vsH (some envH) = none ∧ bindParams ps vsS (some envS) = none) ∨
      (∃ envH' envS',
        bindParams ps vsH (some envH) = some envH' ∧
        bindParams ps vsS (some envS) = some envS' ∧
        EnvStackRel πHeap promoted liveEntries borrowedEntries envH' envS')
  | [], vsH, vsS, envH, envS, hvs, henv, _, _ => by
    cases hvs with
    | nil => exact Or.inr ⟨envH, envS, rfl, rfl, henv⟩
    | cons _ _ => exact Or.inl ⟨rfl, rfl⟩
  | p :: ps, vsH, vsS, envH, envS, hvs, henv, hnp, hnb => by
    cases hvs with
    | nil => exact Or.inl ⟨rfl, rfl⟩
    | cons hv hvs_rest =>
      simp only [List.all_cons, Bool.and_eq_true, Bool.not_eq_true'] at hnp
      have hpb : findPromByVar borrowedEntries p.id = none := by
        cases hfb : findPromByVar borrowedEntries p.id with
        | none => rfl
        | some b =>
          obtain ⟨hmb, hvb⟩ := findPromByVar_some hfb
          have hb1 := hnb b hmb
          simp only [List.all_cons, Bool.and_eq_true] at hb1
          unfold varSetMem at hb1; rw [hvb] at hb1; simp at hb1
      have hnb_rest : ∀ b ∈ borrowedEntries, ps.all (fun q => !varSetMem q.id [b.var]) = true := by
        intro b hb; have h := hnb b hb; simp only [List.all_cons, Bool.and_eq_true] at h; exact h.2
      have henv1 := envStackRel_bind_nonStack henv hlive_sub hnp.1 hpb hv
      unfold bindParams
      exact envStackRel_bindParams_nonStack hlive_sub hvs_rest henv1 hnp.2 hnb_rest

theorem envStackRel_alloc_prom {πHeap : Nat → Option Nat} {promoted : VarSet}
    {liveEntries borrowedEntries : List LivePromEntry} {envH envS : Env}
    (henv : EnvStackRel πHeap promoted liveEntries borrowedEntries envH envS)
    {x : VarId} {aH fidS slotS : Nat} {noObj : Bool} :
    let newEntry : LivePromEntry := {
      var := x, addrH := aH, fidS := fidS, slotS := slotS, noObjFields := noObj }
    EnvStackRel πHeap promoted (newEntry :: liveEntries) borrowedEntries
      (envBind envH x (.ptr (.heap aH))) (envBind envS x (.ptr (.stack fidS slotS))) := by
  intro newEntry z
  by_cases hzx : z = x
  · subst hzx
    simp [newEntry]
  · have hbeq : (z == newEntry.var) = false := beq_eq_false_iff_ne.mpr hzx
    simp only [findPromByVar, hbeq, Bool.false_eq_true, ↓reduceIte]
    have hz := henv z
    cases hfl : findPromByVar liveEntries z with
    | some _ =>
      rw [hfl] at hz
      rw [envLookup_bind_ne _ _ _ _ hzx, envLookup_bind_ne _ _ _ _ hzx]; exact hz
    | none =>
      rw [hfl] at hz
      cases hfb : findPromByVar borrowedEntries z with
      | some _ =>
        rw [hfb] at hz
        rw [envLookup_bind_ne _ _ _ _ hzx, envLookup_bind_ne _ _ _ _ hzx]; exact hz
      | none =>
        rw [hfb] at hz
        dsimp only [] at hz ⊢
        by_cases hzp : varSetMem z promoted = true
        · simp [hzp]
        · simp only [Bool.eq_false_iff.mpr hzp, Bool.false_eq_true, ↓reduceIte] at hz ⊢
          rw [envLookup_bind_ne _ _ _ _ hzx, envLookup_bind_ne _ _ _ _ hzx]; exact hz

theorem envStackRel_elide_del {πHeap : Nat → Option Nat} {promoted : VarSet}
    {liveEntries borrowedEntries : List LivePromEntry} {envH envS : Env}
    (henv : EnvStackRel πHeap promoted liveEntries borrowedEntries envH envS)
    (hnd : ListNodup (liveEntries.map (·.var)))
    {x : VarId} {e : LivePromEntry}
    (hxp : varSetMem x promoted = true)
    (hxb : findPromByVar borrowedEntries x = none)
    (he_mem : e ∈ liveEntries) (he_var : e.var = x) :
    EnvStackRel πHeap promoted (liveEntries.filter (fun d => d != e)) borrowedEntries envH envS := by
  obtain ⟨hself, hother⟩ := findPromByVar_filter_self hnd he_mem he_var
  intro z
  by_cases hzx : z = x
  · subst hzx
    rw [hself, hxb]; simp [hxp]
  · rw [hother z hzx]; exact henv z

/-! ### Join-Point Pool, Frame, Call-Stack, and Machine Invariants -/

inductive JpLiveInv (progH : Prog) (selfName : String) (layouts : LayoutEnv) (promoted : VarSet)
    (jpEnvH jpEnvS : JpEnv) : List (JpId × VarSet) → Prop where
  | nil :
      JpLiveInv progH selfName layouts promoted jpEnvH jpEnvS []
  | extend {jpLive : List (JpId × VarSet)}
      {j : JpId} {exp : VarSet} {closH : JpClosure} :
      JpLiveInv progH selfName layouts promoted jpEnvH jpEnvS jpLive →
      assocGet jpLive j = none →
      closH.params.all (fun p => !varSetMem p.id promoted) = true →
      (checkPromotedCode progH selfName layouts promoted jpLive exp closH.body = true ∨
       checkPromotedCode progH selfName layouts promoted (assocSet jpLive j exp) exp closH.body = true) →
      jpLookup jpEnvH j = some closH →
      jpLookup jpEnvS j = some { params := closH.params, body := lowerCodeToStack promoted closH.body } →
      JpLiveInv progH selfName layouts promoted jpEnvH jpEnvS (assocSet jpLive j exp)

theorem jpLiveInv_jpBind {progH : Prog} {selfName : String} {layouts : LayoutEnv} {promoted : VarSet}
    {jpEnvH jpEnvS : JpEnv} {jpLive : List (JpId × VarSet)}
    (hinv : JpLiveInv progH selfName layouts promoted jpEnvH jpEnvS jpLive)
    {jNew : JpId} {expNew : VarSet} {closNew : JpClosure}
    (hnone : assocGet jpLive jNew = none)
    (hps : closNew.params.all (fun p => !varSetMem p.id promoted) = true)
    (hbody :
      checkPromotedCode progH selfName layouts promoted jpLive expNew closNew.body = true ∨
      checkPromotedCode progH selfName layouts promoted (assocSet jpLive jNew expNew) expNew closNew.body = true) :
    let closNewS : JpClosure := { params := closNew.params, body := lowerCodeToStack promoted closNew.body }
    JpLiveInv progH selfName layouts promoted
      (jpBind jpEnvH jNew closNew) (jpBind jpEnvS jNew closNewS)
      (assocSet jpLive jNew expNew) := by
  intro closNewS
  have hkeep : ∀ {jpl}, JpLiveInv progH selfName layouts promoted jpEnvH jpEnvS jpl →
      assocGet jpl jNew = none →
      JpLiveInv progH selfName layouts promoted
        (jpBind jpEnvH jNew closNew) (jpBind jpEnvS jNew closNewS) jpl := by
    intro jpl h0
    induction h0 with
    | nil => intro _; exact .nil
    | @extend jpl0 j0 exp0 clos0 _ hnone0 hps0 hbody0 hlH0 hlS0 ih =>
      intro hn0
      have hjne : jNew ≠ j0 := by
        intro heq; subst heq
        rw [assocGet_assocSet_eq] at hn0; cases hn0
      have hnone_prev : assocGet jpl0 jNew = none := by
        rw [assocGet_assocSet_ne jpl0 j0 jNew exp0 hjne] at hn0; exact hn0
      have hj0ne : j0 ≠ jNew := fun h => hjne h.symm
      exact .extend (ih hnone_prev) hnone0 hps0 hbody0
        (by rw [jpLookup_bind_ne _ _ _ _ hj0ne]; exact hlH0)
        (by rw [jpLookup_bind_ne _ _ _ _ hj0ne]; exact hlS0)
  exact .extend (hkeep hinv hnone) hnone hps hbody
    (jpLookup_bind_eq jpEnvH jNew closNew)
    (jpLookup_bind_eq jpEnvS jNew closNewS)

theorem jpLiveInv_lookup {progH : Prog} {selfName : String} {layouts : LayoutEnv} {promoted : VarSet}
    {jpEnvH jpEnvS : JpEnv} {jpLive : List (JpId × VarSet)}
    (hinv : JpLiveInv progH selfName layouts promoted jpEnvH jpEnvS jpLive)
    {j : JpId} {exp : VarSet} (hget : assocGet jpLive j = some exp) :
    ∃ jpLiveDecl closH,
      jpLookup jpEnvH j = some closH ∧
      jpLookup jpEnvS j = some { params := closH.params, body := lowerCodeToStack promoted closH.body } ∧
      closH.params.all (fun p => !varSetMem p.id promoted) = true ∧
      checkPromotedCode progH selfName layouts promoted jpLiveDecl exp closH.body = true ∧
      JpLiveInv progH selfName layouts promoted jpEnvH jpEnvS jpLiveDecl ∧
      (∀ j0 e0, assocGet jpLiveDecl j0 = some e0 → assocGet jpLive j0 = some e0) := by
  induction hinv with
  | nil => simp [assocGet] at hget
  | @extend jpl0 j0 exp0 clos0 hinv0 hnone0 hps0 hbody0 hlH0 hlS0 ih =>
    have hsub0 : ∀ k ek, assocGet jpl0 k = some ek → assocGet (assocSet jpl0 j0 exp0) k = some ek := by
      intro k ek hgk
      have hkne : k ≠ j0 := fun heq => by subst heq; rw [hnone0] at hgk; cases hgk
      rw [assocGet_assocSet_ne jpl0 j0 k exp0 hkne]; exact hgk
    by_cases heq : j = j0
    · subst heq
      rw [assocGet_assocSet_eq] at hget
      injection hget with hexp; subst hexp
      rcases hbody0 with hbDag | hbLoop
      · exact ⟨jpl0, clos0, hlH0, hlS0, hps0, hbDag, hinv0, hsub0⟩
      · exact ⟨assocSet jpl0 j exp0, clos0, hlH0, hlS0, hps0, hbLoop,
          .extend hinv0 hnone0 hps0 (Or.inr hbLoop) hlH0 hlS0, fun _ _ h => h⟩
    · rw [assocGet_assocSet_ne jpl0 j0 j exp0 heq] at hget
      obtain ⟨jplD, cD, h1, h2, h3, h4, h5, hsubD⟩ := ih hget
      exact ⟨jplD, cD, h1, h2, h3, h4, h5, fun k ek hk => hsub0 k ek (hsubD k ek hk)⟩

/-- Invariant guaranteeing `Code.dec x 1` on a promoted variable only targets scalar-only (`noObjFields = true`) slots. -/
def PromNoDecInv (jpEnvH : JpEnv) (jpLive : List (JpId × VarSet))
    (liveEntries : List LivePromEntry) (codeH : Code) : Prop :=
  ∀ e ∈ liveEntries,
    e.noObjFields = true ∨
    (codeHasDecOn e.var codeH = false ∧
     ∀ j exp closH, assocGet jpLive j = some exp → varSetMem e.var exp = true →
       jpLookup jpEnvH j = some closH → codeHasDecOn e.var closH.body = false)

/-- Per-frame promoted-set invariant (covers non-promoted functions, promoted DAG functions, and per-site loop functions). -/
def PromFrameInv (layouts : LayoutEnv) (progH : Prog) (topFid : Nat)
    (promoted : VarSet) (liveEntries : List LivePromEntry)
    (jpEnvH jpEnvS : JpEnv) (codeH codeS : Code) : Prop :=
  codeS = lowerCodeToStack promoted codeH ∧
  ListNodup (liveEntries.map (·.var)) ∧
  (∀ e ∈ liveEntries, e.fidS = topFid ∧ varSetMem e.var promoted = true) ∧
  ((promoted = [] ∧ liveEntries = [] ∧ jpEnvS = jpEnvH ∧
    noRawStackOpsCode codeH = true ∧
    (∀ j c, jpLookup jpEnvH j = some c → noRawStackOpsCode c.body = true)) ∨
   (∃ selfName jpLive,
    checkPromotedCode progH selfName layouts promoted jpLive (liveEntries.map (·.var)) codeH = true ∧
    JpLiveInv progH selfName layouts promoted jpEnvH jpEnvS jpLive ∧
    PromNoDecInv jpEnvH jpLive liveEntries codeH))

/-- Per-frame incoming `@&` borrowed stack-parameter invariant. -/
def BorrowFrameInv (progH : Prog) (outerProm : List LivePromEntry)
    (promoted : VarSet) (borrowedEntries : List LivePromEntry)
    (jpEnvH : JpEnv) (codeH : Code) : Prop :=
  ListNodup (borrowedEntries.map (·.var)) ∧
  (∀ x, varSetMem x promoted = true → findPromByVar borrowedEntries x = none) ∧
  (∀ b ∈ borrowedEntries,
    (∃ xOrig, { b with var := xOrig } ∈ outerProm) ∧
    (∃ fuelB,
      checkBorrowedCode fuelB progH [b.var] codeH = true ∧
      (∀ j c, jpLookup jpEnvH j = some c →
        c.params.all (fun p => !varSetMem p.id [b.var]) = true ∧
        checkBorrowedCode fuelB progH [b.var] c.body = true)))

/-- Telescoping call-stack bisimulation (`CallStackSim`), completely independent of `heapH`, `heapS`,
    and the active top stack frame's `slots`! -/
inductive CallStackSim (layouts : LayoutEnv) (progH : Prog) (πHeap : Nat → Option Nat) :
    List LivePromEntry → StackFrames → StackFrames → List CallCont → List CallCont → Nat → Prop where
  | nil (minFid : Nat) :
      CallStackSim layouts progH πHeap [] [] [] [] [] minFid
  | cons {outerProm0 : List LivePromEntry}
      {topCallerH topCallerS : StackFrame} {remH0 remS0 : StackFrames}
      {csRestH csRestS : List CallCont} {contH contS : CallCont}
      {promotedC : VarSet} {liveEntriesC borrowedEntriesC : List LivePromEntry}
      {minFid : Nat} :
      topCallerH.frameId = topCallerS.frameId →
      topCallerH.slots = [] →
      topCallerS.frameId < minFid →
      contH.callerFrameDepth = (topCallerH :: remH0).length →
      contS.callerFrameDepth = (topCallerS :: remS0).length →
      contS.retVar = contH.retVar →
      varSetMem contH.retVar promotedC = false →
      findPromByVar borrowedEntriesC contH.retVar = none →
      EnvStackRel πHeap promotedC liveEntriesC borrowedEntriesC contH.callerEnv contS.callerEnv →
      PromFrameInv layouts progH topCallerS.frameId promotedC liveEntriesC
        contH.callerJpEnv contS.callerJpEnv contH.contCode contS.contCode →
      BorrowFrameInv progH outerProm0 promotedC borrowedEntriesC contH.callerJpEnv contH.contCode →
      CallStackSim layouts progH πHeap outerProm0 remH0 remS0 csRestH csRestS topCallerS.frameId →
      CallStackSim layouts progH πHeap (liveEntriesC ++ outerProm0)
        (topCallerH :: remH0) (topCallerS :: remS0)
        (contH :: csRestH) (contS :: csRestS) minFid

theorem callStackSim_mono {layouts : LayoutEnv} {progH : Prog} {π₁ π₂ : Nat → Option Nat}
    (hmono : ∀ a b, π₁ a = some b → π₂ a = some b)
    {outerProm : List LivePromEntry} {remH remS : StackFrames}
    {csH csS : List CallCont} {minFid : Nat}
    (hcs : CallStackSim layouts progH π₁ outerProm remH remS csH csS minFid) :
    CallStackSim layouts progH π₂ outerProm remH remS csH csS minFid := by
  induction hcs with
  | nil mf => exact .nil mf
  | cons hfid hsl hlt hdH hdS hrv hrp hrb henv hprom hbor _ ih =>
    exact .cons hfid hsl hlt hdH hdS hrv hrp hrb (envStackRel_mono hmono henv) hprom hbor ih

theorem callStackSim_outerProm_fid_lt {layouts : LayoutEnv} {progH : Prog} {πHeap : Nat → Option Nat}
    {outerProm : List LivePromEntry} {remH remS : StackFrames}
    {csH csS : List CallCont} {minFid : Nat}
    (hcs : CallStackSim layouts progH πHeap outerProm remH remS csH csS minFid) :
    ∀ e ∈ outerProm, e.fidS < minFid := by
  induction hcs with
  | nil _ => intro _ h; cases h
  | cons _ _ hlt _ _ _ _ _ _ hprom _ _ ih =>
    intro e he
    rcases List.mem_append.mp he with h1 | h2
    · have hf := (hprom.2.2.1 e h1).1; omega
    · have h2lt := ih e h2; omega

/-- Full small-step machine bisimulation between `(progH, sH)` and `(lowerProgToStack layouts progH, sS)`. -/
def MachineStackSim (layouts : LayoutEnv) (progH : Prog) (sH sS : MachineState) : Prop :=
  noRawStackOpsProg progH = true ∧
  sS.nextFrameId = sH.nextFrameId ∧
  ∃ (πHeap : Nat → Option Nat)
    (topH topS : StackFrame) (remH remS : StackFrames)
    (outerProm : List LivePromEntry)
    (promoted : VarSet) (liveEntries borrowedEntries : List LivePromEntry),
    sH.stackFrames = topH :: remH ∧
    sS.stackFrames = topS :: remS ∧
    topH.frameId = topS.frameId ∧
    topH.slots = [] ∧
    topS.frameId < sS.nextFrameId ∧
    HeapStackSim πHeap (liveEntries ++ outerProm) sH.heap sS.heap sS.stackFrames ∧
    EnvStackRel πHeap promoted liveEntries borrowedEntries sH.env sS.env ∧
    PromFrameInv layouts progH topS.frameId promoted liveEntries sH.jpEnv sS.jpEnv sH.code sS.code ∧
    BorrowFrameInv progH outerProm promoted borrowedEntries sH.jpEnv sH.code ∧
    CallStackSim layouts progH πHeap outerProm remH remS sH.callStack sS.callStack topS.frameId

/-! ### Stuttering Elided-`del` Unfolding in `sH` -/

def elidedDelCount (promoted : VarSet) : Code → Nat
  | .del x k => if varSetMem x promoted then 1 + elidedDelCount promoted k else 0
  | _ => 0

/-- If `sH.code = .del x k` with `varSetMem x promoted = true`, `sH` steps deterministically
    to `k` while `sS` stays at `sS` (`sS.code = lowerCodeToStack promoted (.del x k) = lowerCodeToStack promoted k`),
    preserving `MachineStackSim` and strictly decreasing `elidedDelCount`. -/
theorem step_elidedDel_preserves {layouts : LayoutEnv} {progH : Prog} {sH sS : MachineState}
    (hrawP : noRawStackOpsProg progH = true)
    (hnextEq : sS.nextFrameId = sH.nextFrameId)
    {πHeap : Nat → Option Nat}
    {topH topS : StackFrame} {remH remS : StackFrames}
    {outerProm : List LivePromEntry}
    {promoted : VarSet} {liveEntries borrowedEntries : List LivePromEntry}
    (hfrH : sH.stackFrames = topH :: remH)
    (hfrS : sS.stackFrames = topS :: remS)
    (hfidEq : topH.frameId = topS.frameId)
    (htopEmpty : topH.slots = [])
    (hfidLt : topS.frameId < sS.nextFrameId)
    (hheap : HeapStackSim πHeap (liveEntries ++ outerProm) sH.heap sS.heap sS.stackFrames)
    (henv : EnvStackRel πHeap promoted liveEntries borrowedEntries sH.env sS.env)
    (hprom : PromFrameInv layouts progH topS.frameId promoted liveEntries sH.jpEnv sS.jpEnv sH.code sS.code)
    (hbor : BorrowFrameInv progH outerProm promoted borrowedEntries sH.jpEnv sH.code)
    (hcs : CallStackSim layouts progH πHeap outerProm remH remS sH.callStack sS.callStack topS.frameId)
    {x : VarId} {k : Code} (hcodeH : sH.code = .del x k) (hxp : varSetMem x promoted = true) :
    ∃ sH' liveEntries',
      step progH sH = .next sH' ∧
      sH'.code = k ∧
      sH'.nextFrameId = sH.nextFrameId ∧
      sH'.stackFrames = topH :: remH ∧
      sH'.callStack = sH.callStack ∧
      sH'.jpEnv = sH.jpEnv ∧
      sH'.env = sH.env ∧
      HeapStackSim πHeap (liveEntries' ++ outerProm) sH'.heap sS.heap sS.stackFrames ∧
      EnvStackRel πHeap promoted liveEntries' borrowedEntries sH'.env sS.env ∧
      PromFrameInv layouts progH topS.frameId promoted liveEntries' sH'.jpEnv sS.jpEnv sH'.code sS.code ∧
      BorrowFrameInv progH outerProm promoted borrowedEntries sH'.jpEnv sH'.code := by
  have _ := hrawP
  have _ := hnextEq
  have _ := hfrH
  have _ := hfrS
  have _ := hfidEq
  have _ := htopEmpty
  have _ := hfidLt
  rcases hprom with ⟨hcodeS, hndL, hliveProps, hpromCases⟩
  rcases hpromCases with ⟨hpe, _, _, _, _⟩ | ⟨selfName, jpLive, hchkP, hpool, hnodec⟩
  · subst hpe; simp [varSetMem] at hxp
  rw [hcodeH] at hchkP hcodeS
  unfold checkPromotedCode at hchkP
  simp only [hxp, ↓reduceIte, Bool.and_eq_true] at hchkP
  rcases hchkP with ⟨hxlive, hchkK⟩
  have hisSome : (findPromByVar liveEntries x).isSome = true := by
    rw [findPromByVar_isSome_eq_varSetMem]; exact hxlive
  cases hfindL : findPromByVar liveEntries x with
  | none => rw [hfindL] at hisSome; cases hisSome
  | some e =>
    obtain ⟨he_memL, he_var⟩ := findPromByVar_some hfindL
    have he_memAll : e ∈ liveEntries ++ outerProm := List.mem_append_left outerProm he_memL
    obtain ⟨heapH', hdel_ok, hheap'⟩ := heapStackSim_elide_del hheap he_memAll
    have hfilter_outer : outerProm.filter (fun d => d != e) = outerProm := by
      have he_fid := (hliveProps e he_memL).1
      have houter_lt := callStackSim_outerProm_fid_lt hcs
      have hkeep : ∀ (xs : List LivePromEntry),
          (∀ d ∈ xs, d.fidS < topS.frameId) → xs.filter (fun d => d != e) = xs := by
        intro xs
        induction xs with
        | nil => intros; rfl
        | cons d r ihr =>
          intro hlt_all
          have hd_lt := hlt_all d (List.Mem.head _)
          have hne : d ≠ e := fun h => by rw [h, he_fid] at hd_lt; omega
          have hb : (d != e) = true := bne_iff_ne.mpr hne
          simp [List.filter, hb, ihr (fun d2 hd2 => hlt_all d2 (List.Mem.tail _ hd2))]
      exact hkeep outerProm houter_lt
    rw [List.filter_append, hfilter_outer] at hheap'
    have henv_x := henv x
    rw [hfindL] at henv_x; dsimp only [] at henv_x
    have hstep : step progH sH = .next { sH with heap := heapH', code := k } := by
      unfold step; rw [hcodeH]; dsimp only []
      rw [henv_x.1]; dsimp only []; rw [hdel_ok]
    let liveEntries' := liveEntries.filter (fun d => d != e)
    have hxb : findPromByVar borrowedEntries x = none := hbor.2.1 x hxp
    have henv' : EnvStackRel πHeap promoted liveEntries' borrowedEntries sH.env sS.env :=
      envStackRel_elide_del henv hndL hxp hxb he_memL he_var
    have hdel_eq : lowerCodeToStack promoted (.del x k) =
        if varSetMem x promoted then lowerCodeToStack promoted k
        else .del x (lowerCodeToStack promoted k) := rfl
    have hcodeS' : sS.code = lowerCodeToStack promoted k := by
      rw [hcodeS, hdel_eq]; simp [hxp]
    have hndL' : ListNodup (liveEntries'.map (·.var)) :=
      listNodup_map_filter (fun d : LivePromEntry => d.var) (fun d => d != e) hndL
    have hliveProps' : ∀ d ∈ liveEntries', d.fidS = topS.frameId ∧ varSetMem d.var promoted = true :=
      fun d hd => hliveProps d (List.mem_filter.mp hd).1
    have hchkK' : checkPromotedCode progH selfName layouts promoted jpLive
        (liveEntries'.map (·.var)) k = true :=
      checkPromotedCode_live_ext jpLive k
        (fun v => (varSetMem_filter_self hndL he_memL he_var v).symm) hchkK
    have hbor' : BorrowFrameInv progH outerProm promoted borrowedEntries sH.jpEnv k := by
      refine ⟨hbor.1, hbor.2.1, fun b hb => ?_⟩
      obtain ⟨horig, fuelB, hcb, hjpb⟩ := hbor.2.2 b hb
      rw [hcodeH] at hcb; unfold checkBorrowedCode at hcb
      simp only [Bool.and_eq_true] at hcb
      exact ⟨horig, fuelB, hcb.2, hjpb⟩
    have hnodec' : PromNoDecInv sH.jpEnv jpLive liveEntries' k := by
      intro d hd
      rcases hnodec d (List.mem_filter.mp hd).1 with h1 | ⟨h2, h3⟩
      · exact Or.inl h1
      · rw [hcodeH] at h2; unfold codeHasDecOn at h2
        exact Or.inr ⟨h2, h3⟩
    exact ⟨{ sH with heap := heapH', code := k }, liveEntries', hstep, rfl, rfl, hfrH, rfl, rfl, rfl,
      hheap', henv', ⟨hcodeS', hndL', hliveProps', Or.inr ⟨selfName, jpLive, hchkK', hpool, hnodec'⟩⟩, hbor'⟩

def isElidedDel (promoted : VarSet) : Code → Bool
  | .del x _ => varSetMem x promoted
  | _ => false

/-- Finite multi-step `.next` chain in `progH` (`d` deterministic internal steps). -/
inductive StepsToNext (prog : Prog) : Nat → MachineState → MachineState → Prop where
  | zero (s : MachineState) : StepsToNext prog 0 s s
  | succ {d : Nat} {s s1 s2 : MachineState} :
      step prog s = .next s1 → StepsToNext prog d s1 s2 → StepsToNext prog (d + 1) s s2

theorem stepsToNext_stepsN {prog : Prog} :
    ∀ {d : Nat} {s1 s2 : MachineState},
      StepsToNext prog d s1 s2 →
      (∀ m, stepsN prog (d + m) s1 = stepsN prog m s2) ∧
      (∀ n, n < d → ∃ sMid, stepsN prog n s1 = .running sMid)
  | 0, s, _, .zero _ =>
    ⟨fun m => by simp, fun _ hlt => by omega⟩
  | d + 1, s, s2, .succ hstep hrest => by
    obtain ⟨hadd, hlt_run⟩ := stepsToNext_stepsN hrest
    refine ⟨fun m => ?_, fun n hlt => ?_⟩
    · have heq : d + 1 + m = (d + m) + 1 := by omega
      rw [heq, stepsN_succ, hstep]
      exact hadd m
    · cases n with
      | zero => exact ⟨s, rfl⟩
      | succ n' =>
        rw [stepsN_succ, hstep]
        exact hlt_run n' (by omega)

def rawDelPrefix : Code → Nat
  | .del _ k => 1 + rawDelPrefix k
  | _ => 0

theorem unfold_elidedDels_go {layouts : LayoutEnv} {progH : Prog} :
    ∀ (bound : Nat) {sH sS : MachineState},
      rawDelPrefix sH.code ≤ bound →
      MachineStackSim layouts progH sH sS →
      ∃ (d : Nat) (sH₁ : MachineState)
        (πHeap : Nat → Option Nat)
        (topH topS : StackFrame) (remH remS : StackFrames)
        (outerProm : List LivePromEntry)
        (promoted : VarSet) (liveEntries borrowedEntries : List LivePromEntry),
        StepsToNext progH d sH sH₁ ∧
        isElidedDel promoted sH₁.code = false ∧
        noRawStackOpsProg progH = true ∧
        sS.nextFrameId = sH₁.nextFrameId ∧
        sH₁.stackFrames = topH :: remH ∧
        sS.stackFrames = topS :: remS ∧
        topH.frameId = topS.frameId ∧
        topH.slots = [] ∧
        topS.frameId < sS.nextFrameId ∧
        HeapStackSim πHeap (liveEntries ++ outerProm) sH₁.heap sS.heap sS.stackFrames ∧
        EnvStackRel πHeap promoted liveEntries borrowedEntries sH₁.env sS.env ∧
        PromFrameInv layouts progH topS.frameId promoted liveEntries sH₁.jpEnv sS.jpEnv sH₁.code sS.code ∧
        BorrowFrameInv progH outerProm promoted borrowedEntries sH₁.jpEnv sH₁.code ∧
        CallStackSim layouts progH πHeap outerProm remH remS sH₁.callStack sS.callStack topS.frameId
  | 0, sH, sS, hle, hms => by
    obtain ⟨hrawP, hnextEq, πHeap, topH, topS, remH, remS, outerProm,
      promoted, liveEntries, borrowedEntries,
      hfrH, hfrS, hfidEq, htopE, hfidLt, hheap, henv, hprom, hbor, hcs⟩ := hms
    have hnot : isElidedDel promoted sH.code = false := by
      cases hc : sH.code <;> simp [rawDelPrefix, hc] at hle ⊢
      all_goals rfl
    exact ⟨0, sH, πHeap, topH, topS, remH, remS, outerProm, promoted, liveEntries, borrowedEntries,
      .zero sH, hnot, hrawP, hnextEq, hfrH, hfrS, hfidEq, htopE, hfidLt, hheap, henv, hprom, hbor, hcs⟩
  | bound' + 1, sH, sS, hle, hms => by
    obtain ⟨hrawP, hnextEq, πHeap, topH, topS, remH, remS, outerProm,
      promoted, liveEntries, borrowedEntries,
      hfrH, hfrS, hfidEq, htopE, hfidLt, hheap, henv, hprom, hbor, hcs⟩ := hms
    by_cases hel : isElidedDel promoted sH.code = true
    · cases hc : sH.code with
      | del x k =>
        rw [hc] at hel; unfold isElidedDel at hel
        obtain ⟨sH', liveEntries', hstep, hcode', hnext', hfrH', hcs_eq, hjp_eq, henv_eq,
          hheap', henv', hprom', hbor'⟩ :=
          step_elidedDel_preserves hrawP hnextEq hfrH hfrS hfidEq htopE hfidLt
            hheap henv hprom hbor hcs hc hel
        have hle' : rawDelPrefix sH'.code ≤ bound' := by
          rw [hcode']; rw [hc] at hle; unfold rawDelPrefix at hle; omega
        have hcs' : CallStackSim layouts progH πHeap outerProm remH remS sH'.callStack sS.callStack topS.frameId := by
          rw [hcs_eq]; exact hcs
        have hms' : MachineStackSim layouts progH sH' sS :=
          ⟨hrawP, hnextEq.trans hnext'.symm, πHeap, topH, topS, remH, remS, outerProm,
           promoted, liveEntries', borrowedEntries,
           hfrH', hfrS, hfidEq, htopE, hfidLt, hheap', henv', hprom', hbor', hcs'⟩
        obtain ⟨d, sH₁, π1, tH1, tS1, rH1, rS1, oP1, pr1, lE1, bE1,
          hsteps, restProps⟩ := unfold_elidedDels_go bound' hle' hms'
        exact ⟨d + 1, sH₁, π1, tH1, tS1, rH1, rS1, oP1, pr1, lE1, bE1,
          .succ hstep hsteps, restProps⟩
      | _ => rw [hc] at hel; simp [isElidedDel] at hel
    · exact ⟨0, sH, πHeap, topH, topS, remH, remS, outerProm, promoted, liveEntries, borrowedEntries,
        .zero sH, Bool.eq_false_iff.mpr hel, hrawP, hnextEq, hfrH, hfrS, hfidEq, htopE, hfidLt,
        hheap, henv, hprom, hbor, hcs⟩

/-! ## Section 3c: Instruction-Level Lockstep Helpers (Reads, Writes, and Calls) -/

/-- Unified cell-read simulation across `liveEntries`, `borrowedEntries`, and ordinary heap variables. -/
theorem readLiveCell_env_sim {πHeap : Nat → Option Nat} {outerProm : List LivePromEntry}
    {heapH heapS : Heap} {framesH framesS : StackFrames}
    {promoted : VarSet} {liveEntries borrowedEntries : List LivePromEntry}
    {envH envS : Env}
    (hheap : HeapStackSim πHeap (liveEntries ++ outerProm) heapH heapS framesS)
    (henv : EnvStackRel πHeap promoted liveEntries borrowedEntries envH envS)
    (_hlive_sub : ∀ e ∈ liveEntries, varSetMem e.var promoted = true)
    (hbor_outer : ∀ b ∈ borrowedEntries, ∃ xOrig, { b with var := xOrig } ∈ outerProm)
    {src : VarId}
    (hprom_ok : (!varSetMem src promoted || varSetMem src (liveEntries.map (·.var))) = true) :
    (envLookup envH src = none ∧ envLookup envS src = none) ∨
    (∃ n, envLookup envH src = some (.scalar n) ∧ envLookup envS src = some (.scalar n)) ∨
    (∃ vH vS err,
      envLookup envH src = some vH ∧ envLookup envS src = some vS ∧
      (∀ n, vH ≠ .scalar n) ∧ (∀ n, vS ≠ .scalar n) ∧
      readLiveCell heapH framesH vH = .error err ∧
      readLiveCell heapS framesS vS = .error err) ∨
    (∃ vH vS cH cS,
      envLookup envH src = some vH ∧ envLookup envS src = some vS ∧
      (∀ n, vH ≠ .scalar n) ∧ (∀ n, vS ≠ .scalar n) ∧
      readLiveCell heapH framesH vH = .ok cH ∧
      readLiveCell heapS framesS vS = .ok cS ∧
      cS.tag = cH.tag ∧ cS.bytes = cH.bytes ∧ ValsHeapRel πHeap cH.fields cS.fields) := by
  have hz := henv src
  cases hfl : findPromByVar liveEntries src with
  | some e =>
    rw [hfl] at hz; dsimp only [] at hz
    obtain ⟨hmL, _⟩ := findPromByVar_some hfl
    obtain ⟨cH, cS, gH, gS, hslot⟩ := hheap.hprom_cells e (List.mem_append_left outerProm hmL)
    have hrH : readLiveCell heapH framesH (.ptr (.heap e.addrH)) = .ok cH := by
      unfold readLiveCell; dsimp only []; rw [gH]; simp [hslot.haliveH, hslot.hshellH]
    have hrS : readLiveCell heapS framesS (.ptr (.stack e.fidS e.slotS)) = .ok cS := by
      unfold readLiveCell; dsimp only []; rw [gS]; simp [hslot.haliveS]
    exact Or.inr (Or.inr (Or.inr ⟨_, _, cH, cS, hz.1, hz.2,
      (fun _ h => by cases h), (fun _ h => by cases h),
      hrH, hrS, hslot.htag, hslot.hbytes, hslot.hfields⟩))
  | none =>
    rw [hfl] at hz
    have hnot_live : varSetMem src (liveEntries.map (·.var)) = false := by
      rw [← findPromByVar_isSome_eq_varSetMem, hfl]; rfl
    have hnot_prom : varSetMem src promoted = false := by
      rw [hnot_live] at hprom_ok; simpa using hprom_ok
    cases hfb : findPromByVar borrowedEntries src with
    | some b =>
      rw [hfb] at hz; dsimp only [] at hz
      obtain ⟨hmB, _⟩ := findPromByVar_some hfb
      obtain ⟨xOrig, hmOuter⟩ := hbor_outer b hmB
      let bOrig : LivePromEntry := { b with var := xOrig }
      obtain ⟨cH, cS, gH, gS, hslot⟩ := hheap.hprom_cells bOrig (List.mem_append_right liveEntries hmOuter)
      have hrH : readLiveCell heapH framesH (.ptr (.heap b.addrH)) = .ok cH := by
        unfold readLiveCell; dsimp only []; rw [gH]; simp [hslot.haliveH, hslot.hshellH]
      have hrS : readLiveCell heapS framesS (.ptr (.stack b.fidS b.slotS)) = .ok cS := by
        unfold readLiveCell; dsimp only []; rw [gS]; simp [hslot.haliveS]
      exact Or.inr (Or.inr (Or.inr ⟨_, _, cH, cS, hz.1, hz.2,
        (fun _ h => by cases h), (fun _ h => by cases h),
        hrH, hrS, hslot.htag, hslot.hbytes, hslot.hfields⟩))
    | none =>
      rw [hfb] at hz; dsimp only [] at hz
      simp only [hnot_prom, Bool.false_eq_true, ↓reduceIte] at hz
      cases gH : envLookup envH src <;> cases gS : envLookup envS src
      · exact Or.inl ⟨rfl, rfl⟩
      · rw [gH, gS] at hz; cases hz
      · rw [gH, gS] at hz; cases hz
      · rename_i vH vS
        rw [gH, gS] at hz
        cases vH with
        | scalar n =>
          cases vS with
          | scalar m =>
            change n = m at hz; subst hz
            exact Or.inr (Or.inl ⟨n, rfl, rfl⟩)
          | _ => cases hz
        | erased =>
          cases vS with
          | erased =>
            exact Or.inr (Or.inr (Or.inl ⟨.erased, .erased, .useAfterFree, rfl, rfl,
              (fun _ h => by cases h), (fun _ h => by cases h), rfl, rfl⟩))
          | _ => cases hz
        | uninit =>
          cases vS with
          | uninit =>
            exact Or.inr (Or.inr (Or.inl ⟨.uninit, .uninit, .useAfterFree, rfl, rfl,
              (fun _ h => by cases h), (fun _ h => by cases h), rfl, rfl⟩))
          | _ => cases hz
        | resetTok aH =>
          cases vS with
          | resetTok aS =>
            exact Or.inr (Or.inr (Or.inl ⟨.resetTok aH, .resetTok aS, .useAfterFree, rfl, rfl,
              (fun _ h => by cases h), (fun _ h => by cases h), rfl, rfl⟩))
          | _ => cases hz
        | ptr l1 =>
          cases l1 with
          | stack _ _ => cases vS <;> cases hz
          | heap aH =>
            cases vS with
            | ptr l2 =>
              cases l2 with
              | stack _ _ => cases hz
              | heap aS =>
                obtain ⟨cH, cS, gcH, gcS, hrel⟩ := hheap.hheap aH aS hz
                by_cases hbad : (!cH.alive || cH.isResetShell) = true
                · have hbadS : (!cS.alive || cS.isResetShell) = true := by
                    rw [hrel.halive, hrel.hshell]; exact hbad
                  have hrH : readLiveCell heapH framesH (.ptr (.heap aH)) = .error .useAfterFree := by
                    unfold readLiveCell; dsimp only []; rw [gcH]; simp [hbad]
                  have hrS : readLiveCell heapS framesS (.ptr (.heap aS)) = .error .useAfterFree := by
                    unfold readLiveCell; dsimp only []; rw [gcS]; simp [hbadS]
                  exact Or.inr (Or.inr (Or.inl ⟨_, _, .useAfterFree, rfl, rfl,
                    (fun _ h => by cases h), (fun _ h => by cases h), hrH, hrS⟩))
                · have hokH : (!cH.alive || cH.isResetShell) = false := Bool.eq_false_iff.mpr hbad
                  have hokS : (!cS.alive || cS.isResetShell) = false := by
                    rw [hrel.halive, hrel.hshell]; exact hokH
                  have hrH : readLiveCell heapH framesH (.ptr (.heap aH)) = .ok cH := by
                    unfold readLiveCell; dsimp only []; rw [gcH]; simp [hokH]
                  have hrS : readLiveCell heapS framesS (.ptr (.heap aS)) = .ok cS := by
                    unfold readLiveCell; dsimp only []; rw [gcS]; simp [hokS]
                  have halH : cH.alive = true := by
                    cases h1 : cH.alive <;> cases h2 : cH.isResetShell <;> simp_all
                  have hrsH : cH.isResetShell = false := by
                    cases h1 : cH.alive <;> cases h2 : cH.isResetShell <;> simp_all
                  exact Or.inr (Or.inr (Or.inr ⟨_, _, cH, cS, rfl, rfl,
                    (fun _ h => by cases h), (fun _ h => by cases h),
                    hrH, hrS, hrel.htag, hrel.hbytes, hrel.hfields halH hrsH⟩))
            | _ => cases hz

def checkSingleCalleeParam (heap : Heap) (frames : StackFrames) (p : Param) (v : Val) :
    Except ErrorKind Unit := do
  validateLiveVal heap frames v
  if p.own == .unique then
    match v with
    | .ptr (.heap a) =>
      match heap[a]? with
      | some c =>
        if c.alive && !c.isResetShell && c.header == .heapRC 1 then .ok ()
        else .error .aliasedMutation
      | none => .error .useAfterFree
    | .ptr (.stack _ _) => .error .danglingStackEscape
    | .scalar _ | .erased => .ok ()
    | .resetTok _ | .uninit => .error .useAfterFree
  else if p.own == .shared then
    match v with
    | .ptr (.stack _ _) => .error .danglingStackEscape
    | _ => .ok ()

theorem checkCalleeEntryParams_cons_eq (heap : Heap) (frames : StackFrames)
    (p : Param) (ps : List Param) (v : Val) (vs : List Val) :
    checkCalleeEntryParams heap frames (p :: ps) (v :: vs) =
      (checkSingleCalleeParam heap frames p v >>= fun _ =>
        checkCalleeEntryParams heap frames ps vs) := by
  conv => lhs; unfold checkCalleeEntryParams
  unfold checkSingleCalleeParam
  cases validateLiveVal heap frames v with
  | error _ => rfl
  | ok u =>
    cases u
    dsimp only [Bind.bind, Except.bind, Pure.pure, Except.pure]
    by_cases hu : (p.own == .unique) = true
    · simp only [hu, ↓reduceIte]
      cases v with
      | scalar _ | erased | resetTok _ | uninit => rfl
      | ptr l =>
        cases l with
        | stack _ _ => rfl
        | heap a =>
          dsimp only []
          cases heap[a]? with
          | none => rfl
          | some c =>
            dsimp only []
            cases (c.alive && !c.isResetShell && c.header == .heapRC 1) <;> rfl
    · simp only [Bool.eq_false_iff.mpr hu, Bool.false_eq_true, ↓reduceIte]
      by_cases hsh : (p.own == .shared) = true
      · simp only [hsh, ↓reduceIte]
        cases v with
        | ptr l => cases l <;> rfl
        | _ => rfl
      · simp [Bool.eq_false_iff.mpr hsh]

theorem checkSingleCalleeParam_heap_sim {πHeap : Nat → Option Nat} {allProm : List LivePromEntry}
    {heapH heapS : Heap} {framesH framesS : StackFrames}
    (hheap : HeapStackSim πHeap allProm heapH heapS framesS)
    (p : Param) {vH vS : Val} (hv : ValHeapRel πHeap vH vS) :
    checkSingleCalleeParam heapS framesS p vS = checkSingleCalleeParam heapH framesH p vH := by
  unfold checkSingleCalleeParam
  rw [validateLiveVal_heap_sim hheap hv]
  cases validateLiveVal heapH framesH vH with
  | error _ => rfl
  | ok u =>
    cases u
    dsimp only [Bind.bind, Except.bind]
    by_cases hu : (p.own == .unique) = true
    · simp only [hu, ↓reduceIte]
      cases vH with
      | scalar _ | erased | resetTok _ | uninit =>
        cases vS <;> try (cases hv; done)
        all_goals rfl
      | ptr l1 =>
        cases l1 with
        | stack _ _ => cases vS <;> cases hv
        | heap aH =>
          cases vS with
          | ptr l2 =>
            cases l2 with
            | stack _ _ => cases hv
            | heap aS =>
              obtain ⟨cH, cS, gH, gS, hrel⟩ := hheap.hheap aH aS hv
              dsimp only []; rw [gH, gS]; dsimp only []
              rw [hrel.halive, hrel.hshell, hrel.hheader]
          | _ => cases hv
    · simp only [Bool.eq_false_iff.mpr hu, Bool.false_eq_true, ↓reduceIte]
      by_cases hsh : (p.own == .shared) = true
      · simp only [hsh, ↓reduceIte]
        cases vH with
        | scalar _ | erased | resetTok _ | uninit =>
          cases vS <;> try (cases hv; done)
          all_goals rfl
        | ptr l1 =>
          cases l1 with
          | stack _ _ => cases vS <;> cases hv
          | heap _ =>
            cases vS with
            | ptr l2 => cases l2 with | stack _ _ => cases hv | heap _ => rfl
            | _ => cases hv
      · simp [Bool.eq_false_iff.mpr hsh]

/-- `checkCalleeEntryParams` simulation when all arguments are non-stack (`ValsHeapRel πHeap`). -/
theorem checkCalleeEntryParams_heap_sim {πHeap : Nat → Option Nat} {allProm : List LivePromEntry}
    {heapH heapS : Heap} {framesH framesS : StackFrames}
    (hheap : HeapStackSim πHeap allProm heapH heapS framesS) :
    ∀ (ps : List Param) {vsH vsS : List Val},
      ValsHeapRel πHeap vsH vsS →
      checkCalleeEntryParams heapS framesS ps vsS = checkCalleeEntryParams heapH framesH ps vsH
  | [], _, _, .nil => rfl
  | [], _, _, .cons _ _ => rfl
  | _ :: _, _, _, .nil => rfl
  | p :: ps, _, _, @ValsHeapRel.cons _ vH vS _ _ hv hrest => by
    rw [checkCalleeEntryParams_cons_eq, checkCalleeEntryParams_cons_eq,
      checkSingleCalleeParam_heap_sim hheap p hv,
      checkCalleeEntryParams_heap_sim (framesH := framesH) hheap ps hrest]

theorem collectForwardedBorrowParams_length :
    ∀ (ps : List Param) (args : List Arg) (s out : VarSet),
      collectForwardedBorrowParams ps args s = some out → ps.length = args.length
  | [], [], _, _, _ => rfl
  | [], _ :: _, _, _, h => by simp [collectForwardedBorrowParams] at h
  | _ :: _, [], _, _, h => by simp [collectForwardedBorrowParams] at h
  | p :: ps, a :: as, s, out, h => by
    unfold collectForwardedBorrowParams at h
    cases a with
    | lit _ | erased =>
      simp [collectForwardedBorrowParams_length ps as s out h]
    | var v =>
      by_cases hm : varSetMem v s = true
      · simp only [hm, ↓reduceIte] at h
        split at h
        · cases hc : collectForwardedBorrowParams ps as s with
          | none => rw [hc] at h; cases h
          | some r => simp [collectForwardedBorrowParams_length ps as s r hc]
        · cases h
      · simp only [Bool.eq_false_iff.mpr hm, Bool.false_eq_true, ↓reduceIte] at h
        simp [collectForwardedBorrowParams_length ps as s out h]

/-- Interprocedural call argument & parameter binding simulation (`processCallParams_sim`) when
    `ps.length = args.length` and `noDupParamIds ps = true` (stack-borrowing calls). -/
theorem processCallParams_sim {πHeap : Nat → Option Nat} {progH : Prog}
    {outerProm : List LivePromEntry}
    {heapH heapS : Heap} {framesH framesS : StackFrames}
    {promoted : VarSet} {liveEntries borrowedEntries : List LivePromEntry}
    {envH envS : Env}
    (hheap : HeapStackSim πHeap (liveEntries ++ outerProm) heapH heapS framesS)
    (henv : EnvStackRel πHeap promoted liveEntries borrowedEntries envH envS)
    (hlive_sub : ∀ e ∈ liveEntries, varSetMem e.var promoted = true)
    (hbor_outer : ∀ b ∈ borrowedEntries, ∃ xOrig, { b with var := xOrig } ∈ outerProm)
    {calleeBody : Code} {promotedCallee : VarSet} :
    ∀ (ps : List Param) (args : List Arg)
      (accEnvH accEnvS : Env) (accBorrowed : List LivePromEntry),
      ps.length = args.length →
      noDupParamIds ps = true →
      (∀ p ∈ ps, varSetMem p.id promotedCallee = false) →
      (∀ p ∈ ps, ∀ b ∈ accBorrowed, p.id ≠ b.var) →
      ListNodup (accBorrowed.map (·.var)) →
      (∀ x, varSetMem x promotedCallee = true → findPromByVar accBorrowed x = none) →
      (∀ b ∈ accBorrowed,
        (∃ xOrig, { b with var := xOrig } ∈ liveEntries ++ outerProm) ∧
        (∃ fuelB, checkBorrowedCode fuelB progH [b.var] calleeBody = true)) →
      EnvStackRel πHeap promotedCallee [] accBorrowed accEnvH accEnvS →
      (∀ a ∈ args, (match a with
        | .var v => !varSetMem v promoted || varSetMem v (liveEntries.map (·.var))
        | _ => true) = true) →
      (argsNotInSet (liveEntries.map (·.var)) args = true ∨
       (∃ subL, collectForwardedBorrowParams ps args (liveEntries.map (·.var)) = some subL ∧
         checkBorrowedCode progH.length progH subL calleeBody = true)) →
      (∀ b ∈ borrowedEntries,
        argsNotInSet [b.var] args = true ∨
        (∃ fuelB' subB,
          collectForwardedBorrowParams ps args [b.var] = some subB ∧
          checkBorrowedCode fuelB' progH subB calleeBody = true)) →
      (evalArgsRaw envH args = none ∧ evalArgsRaw envS args = none) ∨
      (∃ vsH vsS err,
        evalArgsRaw envH args = some vsH ∧ evalArgsRaw envS args = some vsS ∧
        checkCalleeEntryParams heapH framesH ps vsH = .error err ∧
        checkCalleeEntryParams heapS framesS ps vsS = .error err) ∨
      (∃ vsH vsS outEnvH outEnvS outBorrowed,
        evalArgsRaw envH args = some vsH ∧ evalArgsRaw envS args = some vsS ∧
        checkCalleeEntryParams heapH framesH ps vsH = .ok () ∧
        checkCalleeEntryParams heapS framesS ps vsS = .ok () ∧
        bindParams ps vsH (some accEnvH) = some outEnvH ∧
        bindParams ps vsS (some accEnvS) = some outEnvS ∧
        ListNodup (outBorrowed.map (·.var)) ∧
        (∀ x, varSetMem x promotedCallee = true → findPromByVar outBorrowed x = none) ∧
        (∀ b ∈ outBorrowed,
          (∃ xOrig, { b with var := xOrig } ∈ liveEntries ++ outerProm) ∧
          (∃ fuelB, checkBorrowedCode fuelB progH [b.var] calleeBody = true)) ∧
        EnvStackRel πHeap promotedCallee [] outBorrowed outEnvH outEnvS)
  | [], [], accEnvH, accEnvS, accBorrowed, _, _, _, _, hndAcc, hdisjAcc, hborAcc, henvAcc, _, _, _ =>
    Or.inr (Or.inr ⟨[], [], accEnvH, accEnvS, accBorrowed, rfl, rfl, rfl, rfl, rfl, rfl,
      hndAcc, hdisjAcc, hborAcc, henvAcc⟩)
  | [], _ :: _, _, _, _, hlen, _, _, _, _, _, _, _, _, _, _ => by simp at hlen
  | _ :: _, [], _, _, _, hlen, _, _, _, _, _, _, _, _, _, _ => by simp at hlen
  | p :: ps, a :: as, accEnvH, accEnvS, accBorrowed,
      hlen, hndPs, hdisjP, hfreshP, hndAcc, hdisjAcc, hborAcc, henvAcc, hargsOk, hfwdL, hfwdB => by
    have hlen' : ps.length = as.length := by simp at hlen; exact hlen
    unfold noDupParamIds at hndPs
    simp only [Bool.and_eq_true] at hndPs
    have hp_not_in_ps : ∀ q ∈ ps, q.id ≠ p.id := by
      intro q hq heq
      have hany : (ps.any (fun r => r.id == p.id)) = true :=
        List.any_eq_true.mpr ⟨q, hq, by simp [heq]⟩
      rw [hany] at hndPs; simp at hndPs
    have hdisjP_hd : varSetMem p.id promotedCallee = false := hdisjP p (List.Mem.head _)
    have hdisjP_tl : ∀ q ∈ ps, varSetMem q.id promotedCallee = false :=
      fun q hq => hdisjP q (List.Mem.tail _ hq)
    have hfreshP_hd : ∀ b ∈ accBorrowed, p.id ≠ b.var := hfreshP p (List.Mem.head _)
    have hfreshP_tl : ∀ q ∈ ps, ∀ b ∈ accBorrowed, q.id ≠ b.var :=
      fun q hq => hfreshP q (List.Mem.tail _ hq)
    have hp_not_acc : findPromByVar accBorrowed p.id = none := by
      apply findPromByVar_none_of_not_mem
      cases hm : varSetMem p.id (accBorrowed.map (·.var))
      · rfl
      · exfalso
        obtain ⟨b, hb, hbeq⟩ := List.mem_map.mp (List.contains_iff_mem.mp hm)
        exact hfreshP_hd b hb hbeq.symm
    have hargsOk_hd := hargsOk a (List.Mem.head _)
    have hargsOk_tl : ∀ a2 ∈ as, (match a2 with
        | .var v => !varSetMem v promoted || varSetMem v (liveEntries.map (·.var))
        | _ => true) = true := fun a2 ha2 => hargsOk a2 (List.Mem.tail _ ha2)
    -- Step `hfwdL` and `hfwdB` onto tail `(ps, as)`:
    have hfwdL_tl :
        argsNotInSet (liveEntries.map (·.var)) as = true ∨
        (∃ subL', collectForwardedBorrowParams ps as (liveEntries.map (·.var)) = some subL' ∧
          checkBorrowedCode progH.length progH subL' calleeBody = true) := by
      rcases hfwdL with hnotL | ⟨subL, hcolL, hchkL⟩
      · simp only [argsNotInSet, Bool.and_eq_true] at hnotL; exact Or.inl hnotL.2
      · unfold collectForwardedBorrowParams at hcolL
        cases a with
        | lit _ | erased => exact Or.inr ⟨subL, hcolL, hchkL⟩
        | var v =>
          by_cases hmv : varSetMem v (liveEntries.map (·.var)) = true
          · simp only [hmv, ↓reduceIte] at hcolL
            split at hcolL
            · cases hc : collectForwardedBorrowParams ps as (liveEntries.map (·.var)) with
              | none => rw [hc] at hcolL; cases hcolL
              | some rL =>
                rw [hc] at hcolL; simp only [Option.some.injEq] at hcolL; subst hcolL
                exact Or.inr ⟨rL, rfl, checkBorrowedCode_anti progH.length progH
                  (fun u hu => (varSetMem_insert_iff u p.id rL).mpr (Or.inr hu)) calleeBody hchkL⟩
            · cases hcolL
          · simp only [Bool.eq_false_iff.mpr hmv, Bool.false_eq_true, ↓reduceIte] at hcolL
            exact Or.inr ⟨subL, hcolL, hchkL⟩
    have hfwdB_tl : ∀ b ∈ borrowedEntries,
        argsNotInSet [b.var] as = true ∨
        (∃ fuelB' subB',
          collectForwardedBorrowParams ps as [b.var] = some subB' ∧
          checkBorrowedCode fuelB' progH subB' calleeBody = true) := by
      intro b hb
      rcases hfwdB b hb with hnotB | ⟨fuelB', subB, hcolB, hchkB⟩
      · simp only [argsNotInSet, Bool.and_eq_true] at hnotB; exact Or.inl hnotB.2
      · unfold collectForwardedBorrowParams at hcolB
        cases a with
        | lit _ | erased => exact Or.inr ⟨fuelB', subB, hcolB, hchkB⟩
        | var v =>
          by_cases hmv : varSetMem v [b.var] = true
          · simp only [hmv, ↓reduceIte] at hcolB
            split at hcolB
            · cases hc : collectForwardedBorrowParams ps as [b.var] with
              | none => rw [hc] at hcolB; cases hcolB
              | some rB =>
                rw [hc] at hcolB; simp only [Option.some.injEq] at hcolB; subst hcolB
                exact Or.inr ⟨fuelB', rB, rfl, checkBorrowedCode_anti fuelB' progH
                  (fun u hu => (varSetMem_insert_iff u p.id rB).mpr (Or.inr hu)) calleeBody hchkB⟩
            · cases hcolB
          · simp only [Bool.eq_false_iff.mpr hmv, Bool.false_eq_true, ↓reduceIte] at hcolB
            exact Or.inr ⟨fuelB', subB, hcolB, hchkB⟩
    -- Helper for the borrowed-stack-arg case (used identically when `a = .var v` hits `liveEntries` or `borrowedEntries`):
    have finish_stack_arg : ∀ (srcEntry : LivePromEntry) (fuelP : Nat),
        evalArgRaw envH a = some (.ptr (.heap srcEntry.addrH)) →
        evalArgRaw envS a = some (.ptr (.stack srcEntry.fidS srcEntry.slotS)) →
        (∃ xOrig, { srcEntry with var := xOrig } ∈ liveEntries ++ outerProm) →
        p.own = .borrowed →
        checkBorrowedCode fuelP progH [p.id] calleeBody = true →
        (evalArgsRaw envH (a :: as) = none ∧ evalArgsRaw envS (a :: as) = none) ∨
        (∃ vsH vsS err,
          evalArgsRaw envH (a :: as) = some vsH ∧ evalArgsRaw envS (a :: as) = some vsS ∧
          checkCalleeEntryParams heapH framesH (p :: ps) vsH = .error err ∧
          checkCalleeEntryParams heapS framesS (p :: ps) vsS = .error err) ∨
        (∃ vsH vsS outEnvH outEnvS outBorrowed,
          evalArgsRaw envH (a :: as) = some vsH ∧ evalArgsRaw envS (a :: as) = some vsS ∧
          checkCalleeEntryParams heapH framesH (p :: ps) vsH = .ok () ∧
          checkCalleeEntryParams heapS framesS (p :: ps) vsS = .ok () ∧
          bindParams (p :: ps) vsH (some accEnvH) = some outEnvH ∧
          bindParams (p :: ps) vsS (some accEnvS) = some outEnvS ∧
          ListNodup (outBorrowed.map (·.var)) ∧
          (∀ x, varSetMem x promotedCallee = true → findPromByVar outBorrowed x = none) ∧
          (∀ b ∈ outBorrowed,
            (∃ xOrig, { b with var := xOrig } ∈ liveEntries ++ outerProm) ∧
            (∃ fuelB, checkBorrowedCode fuelB progH [b.var] calleeBody = true)) ∧
          EnvStackRel πHeap promotedCallee [] outBorrowed outEnvH outEnvS) := by
      intro srcEntry fuelP hevH hevS ⟨xOrig, hmOrig⟩ hp_own hchkP
      obtain ⟨cH, cS, gH, gS, hslot⟩ := hheap.hprom_cells { srcEntry with var := xOrig } hmOrig
      have hvalH : validateLiveVal heapH framesH (.ptr (.heap srcEntry.addrH)) = .ok () := by
        unfold validateLiveVal; dsimp only []; rw [gH]; simp [hslot.haliveH, hslot.hshellH]
      have hvalS : validateLiveVal heapS framesS (.ptr (.stack srcEntry.fidS srcEntry.slotS)) = .ok () := by
        unfold validateLiveVal; dsimp only []; rw [gS]; simp [hslot.haliveS]
      let pEntry : LivePromEntry := { srcEntry with var := p.id }
      let accBorrowed' := pEntry :: accBorrowed
      have hfreshP_tl' : ∀ q ∈ ps, ∀ b ∈ accBorrowed', q.id ≠ b.var := by
        intro q hq b hb
        dsimp only [accBorrowed'] at hb
        cases hb with
        | head => exact hp_not_in_ps q hq
        | tail _ hbr => exact hfreshP_tl q hq b hbr
      have hndAcc' : ListNodup (accBorrowed'.map (·.var)) := by
        simp only [accBorrowed', List.map, ListNodup]
        refine ⟨?_, hndAcc⟩
        intro y hy
        obtain ⟨b, hb, rfl⟩ := List.mem_map.mp hy
        exact fun heq => hfreshP_hd b hb heq.symm
      have hdisjAcc' : ∀ x, varSetMem x promotedCallee = true → findPromByVar accBorrowed' x = none := by
        intro x hx
        have hne_xp : (x == p.id) = false := beq_eq_false_iff_ne.mpr (fun heq => by
          rw [heq, hdisjP_hd] at hx; cases hx)
        simp [accBorrowed', findPromByVar, pEntry, hne_xp, hdisjAcc x hx]
      have hborAcc' : ∀ b ∈ accBorrowed',
          (∃ xO, { b with var := xO } ∈ liveEntries ++ outerProm) ∧
          (∃ fB, checkBorrowedCode fB progH [b.var] calleeBody = true) := by
        intro b hb
        dsimp only [accBorrowed'] at hb
        cases hb with
        | head => exact ⟨⟨xOrig, hmOrig⟩, ⟨fuelP, hchkP⟩⟩
        | tail _ hbr => exact hborAcc b hbr
      have henvAcc' : EnvStackRel πHeap promotedCallee [] accBorrowed'
          (envBind accEnvH p.id (.ptr (.heap srcEntry.addrH)))
          (envBind accEnvS p.id (.ptr (.stack srcEntry.fidS srcEntry.slotS))) := by
        intro z
        simp only [findPromByVar]
        by_cases hzp : z = p.id
        · subst hzp
          simp [accBorrowed', findPromByVar, pEntry]
        · have hbz : (z == p.id) = false := beq_eq_false_iff_ne.mpr hzp
          simp only [accBorrowed', findPromByVar, pEntry, hbz, Bool.false_eq_true, ↓reduceIte]
          have hz0 := henvAcc z
          simp only [findPromByVar] at hz0
          cases hfb : findPromByVar accBorrowed z with
          | some _ =>
            rw [hfb] at hz0
            rw [envLookup_bind_ne _ _ _ _ hzp, envLookup_bind_ne _ _ _ _ hzp]; exact hz0
          | none =>
            rw [hfb] at hz0; dsimp only [] at hz0 ⊢
            by_cases hzm : varSetMem z promotedCallee = true
            · simp [hzm]
            · simp only [Bool.eq_false_iff.mpr hzm, Bool.false_eq_true, ↓reduceIte] at hz0 ⊢
              rw [envLookup_bind_ne _ _ _ _ hzp, envLookup_bind_ne _ _ _ _ hzp]; exact hz0
      have hrec := processCallParams_sim (framesH := framesH) hheap henv hlive_sub hbor_outer ps as
        (envBind accEnvH p.id (.ptr (.heap srcEntry.addrH)))
        (envBind accEnvS p.id (.ptr (.stack srcEntry.fidS srcEntry.slotS)))
        accBorrowed' hlen' hndPs.2 hdisjP_tl hfreshP_tl' hndAcc' hdisjAcc' hborAcc' henvAcc'
        hargsOk_tl hfwdL_tl hfwdB_tl
      have hceeH : ∀ vsRest,
          checkCalleeEntryParams heapH framesH (p :: ps) (.ptr (.heap srcEntry.addrH) :: vsRest) =
            checkCalleeEntryParams heapH framesH ps vsRest := by
        intro vsRest; rw [checkCalleeEntryParams_cons_eq]
        have h1 : checkSingleCalleeParam heapH framesH p (.ptr (.heap srcEntry.addrH)) = .ok () := by
          unfold checkSingleCalleeParam; rw [hvalH, hp_own]; rfl
        rw [h1]; rfl
      have hceeS : ∀ vsRest,
          checkCalleeEntryParams heapS framesS (p :: ps) (.ptr (.stack srcEntry.fidS srcEntry.slotS) :: vsRest) =
            checkCalleeEntryParams heapS framesS ps vsRest := by
        intro vsRest; rw [checkCalleeEntryParams_cons_eq]
        have h1 : checkSingleCalleeParam heapS framesS p (.ptr (.stack srcEntry.fidS srcEntry.slotS)) = .ok () := by
          unfold checkSingleCalleeParam; rw [hvalS, hp_own]; rfl
        rw [h1]; rfl
      rcases hrec with ⟨hnH, hnS⟩ | ⟨vsH, vsS, err, hsH, hsS, heH, heS⟩ |
        ⟨vsH, vsS, outH, outS, outB, hsH, hsS, hoH, hoS, hbH, hbS, hndO, hdisjO, hborO, henvO⟩
      · unfold evalArgsRaw; rw [hevH, hevS, hnH, hnS]; exact Or.inl ⟨rfl, rfl⟩
      · unfold evalArgsRaw; rw [hevH, hevS, hsH, hsS]
        exact Or.inr (Or.inl ⟨_, _, err, rfl, rfl, by rw [hceeH, heH], by rw [hceeS, heS]⟩)
      · unfold evalArgsRaw; rw [hevH, hevS, hsH, hsS]
        exact Or.inr (Or.inr ⟨_, _, outH, outS, outB, rfl, rfl,
          by rw [hceeH, hoH], by rw [hceeS, hoS], hbH, hbS, hndO, hdisjO, hborO, henvO⟩)
    -- Helper for any non-stack argument `a`:
    have finish_nonStack_arg :
        argNotInSet promoted a = true →
        (∀ b ∈ borrowedEntries, argNotInSet [b.var] a = true) →
        (evalArgsRaw envH (a :: as) = none ∧ evalArgsRaw envS (a :: as) = none) ∨
        (∃ vsH vsS err,
          evalArgsRaw envH (a :: as) = some vsH ∧ evalArgsRaw envS (a :: as) = some vsS ∧
          checkCalleeEntryParams heapH framesH (p :: ps) vsH = .error err ∧
          checkCalleeEntryParams heapS framesS (p :: ps) vsS = .error err) ∨
        (∃ vsH vsS outEnvH outEnvS outBorrowed,
          evalArgsRaw envH (a :: as) = some vsH ∧ evalArgsRaw envS (a :: as) = some vsS ∧
          checkCalleeEntryParams heapH framesH (p :: ps) vsH = .ok () ∧
          checkCalleeEntryParams heapS framesS (p :: ps) vsS = .ok () ∧
          bindParams (p :: ps) vsH (some accEnvH) = some outEnvH ∧
          bindParams (p :: ps) vsS (some accEnvS) = some outEnvS ∧
          ListNodup (outBorrowed.map (·.var)) ∧
          (∀ x, varSetMem x promotedCallee = true → findPromByVar outBorrowed x = none) ∧
          (∀ b ∈ outBorrowed,
            (∃ xOrig, { b with var := xOrig } ∈ liveEntries ++ outerProm) ∧
            (∃ fuelB, checkBorrowedCode fuelB progH [b.var] calleeBody = true)) ∧
          EnvStackRel πHeap promotedCallee [] outBorrowed outEnvH outEnvS) := by
      intro hnp_a hnb_a
      rcases evalArgRaw_nonStack_sim henv hlive_sub hnp_a hnb_a with
        ⟨hnH, hnS⟩ | ⟨vH, vS, hevH, hevS, hv⟩
      · unfold evalArgsRaw; rw [hnH, hnS]; exact Or.inl ⟨rfl, rfl⟩
      · have henvAcc' := envStackRel_bind_nonStack henvAcc (fun _ h => by cases h) hdisjP_hd hp_not_acc hv
        have hrec := processCallParams_sim (framesH := framesH) hheap henv hlive_sub hbor_outer ps as
          (envBind accEnvH p.id vH) (envBind accEnvS p.id vS) accBorrowed
          hlen' hndPs.2 hdisjP_tl hfreshP_tl hndAcc hdisjAcc hborAcc henvAcc'
          hargsOk_tl hfwdL_tl hfwdB_tl
        have hhead := checkSingleCalleeParam_heap_sim (framesH := framesH) hheap p hv
        rcases hrec with ⟨hnrH, hnrS⟩ | ⟨vsH, vsS, err, hsrH, hsrS, heH, heS⟩ |
          ⟨vsH, vsS, outH, outS, outB, hsrH, hsrS, hoH, hoS, hbH, hbS, hndO, hdisjO, hborO, henvO⟩
        · unfold evalArgsRaw; rw [hevH, hevS, hnrH, hnrS]; exact Or.inl ⟨rfl, rfl⟩
        · unfold evalArgsRaw; rw [hevH, hevS, hsrH, hsrS]
          cases hg : checkSingleCalleeParam heapH framesH p vH with
          | error e0 =>
            have hgS : checkSingleCalleeParam heapS framesS p vS = .error e0 := hhead.trans hg
            exact Or.inr (Or.inl ⟨vH :: vsH, vS :: vsS, e0, rfl, rfl,
              by rw [checkCalleeEntryParams_cons_eq, hg]; rfl,
              by rw [checkCalleeEntryParams_cons_eq, hgS]; rfl⟩)
          | ok u0 =>
            cases u0
            have hgS : checkSingleCalleeParam heapS framesS p vS = .ok () := hhead.trans hg
            exact Or.inr (Or.inl ⟨vH :: vsH, vS :: vsS, err, rfl, rfl,
              by rw [checkCalleeEntryParams_cons_eq, hg]; exact heH,
              by rw [checkCalleeEntryParams_cons_eq, hgS]; exact heS⟩)
        · unfold evalArgsRaw; rw [hevH, hevS, hsrH, hsrS]
          cases hg : checkSingleCalleeParam heapH framesH p vH with
          | error e0 =>
            have hgS : checkSingleCalleeParam heapS framesS p vS = .error e0 := hhead.trans hg
            exact Or.inr (Or.inl ⟨vH :: vsH, vS :: vsS, e0, rfl, rfl,
              by rw [checkCalleeEntryParams_cons_eq, hg]; rfl,
              by rw [checkCalleeEntryParams_cons_eq, hgS]; rfl⟩)
          | ok u0 =>
            cases u0
            have hgS : checkSingleCalleeParam heapS framesS p vS = .ok () := hhead.trans hg
            exact Or.inr (Or.inr ⟨vH :: vsH, vS :: vsS, outH, outS, outB, rfl, rfl,
              by rw [checkCalleeEntryParams_cons_eq, hg]; exact hoH,
              by rw [checkCalleeEntryParams_cons_eq, hgS]; exact hoS,
              hbH, hbS, hndO, hdisjO, hborO, henvO⟩)
    cases a with
    | lit _ => exact finish_nonStack_arg rfl (fun _ _ => rfl)
    | erased => exact finish_nonStack_arg rfl (fun _ _ => rfl)
    | var v =>
      cases hfl : findPromByVar liveEntries v with
      | some e =>
        obtain ⟨hmL, _⟩ := findPromByVar_some hfl
        have hmv_live : varSetMem v (liveEntries.map (·.var)) = true := by
          rw [← findPromByVar_isSome_eq_varSetMem, hfl]; rfl
        rcases hfwdL with hnotL | ⟨subL, hcolL, hchkL⟩
        · simp only [argsNotInSet, argNotInSet, hmv_live] at hnotL; cases hnotL
        · unfold collectForwardedBorrowParams at hcolL
          simp only [hmv_live, ↓reduceIte] at hcolL
          by_cases hown : (p.own == .borrowed && p.lends) = true
          · simp only [hown, ↓reduceIte] at hcolL
            cases hc : collectForwardedBorrowParams ps as (liveEntries.map (·.var)) with
            | none => rw [hc] at hcolL; cases hcolL
            | some rL =>
              rw [hc] at hcolL; simp only [Option.some.injEq] at hcolL; subst hcolL
              simp only [Bool.and_eq_true] at hown
              have hp_own : p.own = .borrowed := eq_of_beq hown.1
              have hchkP : checkBorrowedCode progH.length progH [p.id] calleeBody = true :=
                checkBorrowedCode_anti progH.length progH
                  (fun u hu => by
                    unfold varSetMem at hu; simp only [List.contains_cons, List.contains_nil, Bool.or_false] at hu
                    have hu_eq := eq_of_beq hu; subst hu_eq
                    exact (varSetMem_insert_iff p.id p.id rL).mpr (Or.inl rfl))
                  calleeBody hchkL
              have hz := henv v; rw [hfl] at hz; dsimp only [] at hz
              exact finish_stack_arg e progH.length hz.1 hz.2
                ⟨e.var, List.mem_append_left outerProm hmL⟩ hp_own hchkP
          · simp [Bool.eq_false_iff.mpr hown] at hcolL
      | none =>
        cases hfb : findPromByVar borrowedEntries v with
        | some b =>
          obtain ⟨hmB, hveq⟩ := findPromByVar_some hfb
          have hmv_b : varSetMem v [b.var] = true := by
            unfold varSetMem; simp [hveq]
          rcases hfwdB b hmB with hnotB | ⟨fuelB', subB, hcolB, hchkB⟩
          · simp only [argsNotInSet, argNotInSet, hmv_b] at hnotB; cases hnotB
          · unfold collectForwardedBorrowParams at hcolB
            simp only [hmv_b, ↓reduceIte] at hcolB
            by_cases hown : (p.own == .borrowed && p.lends) = true
            · simp only [hown, ↓reduceIte] at hcolB
              cases hc : collectForwardedBorrowParams ps as [b.var] with
              | none => rw [hc] at hcolB; cases hcolB
              | some rB =>
                rw [hc] at hcolB; simp only [Option.some.injEq] at hcolB; subst hcolB
                simp only [Bool.and_eq_true] at hown
                have hp_own : p.own = .borrowed := eq_of_beq hown.1
                have hchkP : checkBorrowedCode fuelB' progH [p.id] calleeBody = true :=
                  checkBorrowedCode_anti fuelB' progH
                    (fun u hu => by
                      unfold varSetMem at hu; simp only [List.contains_cons, List.contains_nil, Bool.or_false] at hu
                      have hu_eq := eq_of_beq hu; subst hu_eq
                      exact (varSetMem_insert_iff p.id p.id rB).mpr (Or.inl rfl))
                    calleeBody hchkB
                have hz := henv v; rw [hfl, hfb] at hz; dsimp only [] at hz
                obtain ⟨xOrig, hmOuter⟩ := hbor_outer b hmB
                exact finish_stack_arg b fuelB' hz.1 hz.2
                  ⟨xOrig, List.mem_append_right liveEntries hmOuter⟩ hp_own hchkP
            · simp [Bool.eq_false_iff.mpr hown] at hcolB
        | none =>
          have hnot_live : varSetMem v (liveEntries.map (·.var)) = false := by
            rw [← findPromByVar_isSome_eq_varSetMem, hfl]; rfl
          dsimp only [] at hargsOk_hd
          rw [hnot_live] at hargsOk_hd
          have hnp_v : argNotInSet promoted (.var v) = true := by
            unfold argNotInSet; simpa using hargsOk_hd
          have hnb_v : ∀ b ∈ borrowedEntries, argNotInSet [b.var] (.var v) = true := by
            intro b hb
            unfold argNotInSet varSetMem
            have hne : v ≠ b.var := by
              intro heq; subst heq
              have his : (findPromByVar borrowedEntries b.var).isSome = true := by
                rw [findPromByVar_isSome_eq_varSetMem]
                exact List.contains_iff_mem.mpr (List.mem_map.mpr ⟨b, hb, rfl⟩)
              rw [hfb] at his; cases his
            simp [hne]
          exact finish_nonStack_arg hnp_v hnb_v

/-! ## Section 3d: Non-Elided Single-Step Lockstep Bisimulation (`lockstep_nonElided`) -/

theorem noRawStackOpsProg_findFn :
    ∀ {prog : Prog} {fnName : String} {callee : FnDecl},
      noRawStackOpsProg prog = true →
      findFn prog fnName = some callee →
      noRawStackOpsCode callee.body = true
  | [], _, _, _, hf => by simp [findFn] at hf
  | f :: rest, fnName, callee, hraw, hf => by
    unfold noRawStackOpsProg at hraw
    simp only [List.all_cons, Bool.and_eq_true] at hraw
    unfold findFn at hf
    by_cases heq : (f.name == fnName) = true
    · simp only [heq, ↓reduceIte, Option.some.injEq] at hf; subst hf; exact hraw.1
    · simp only [Bool.eq_false_iff.mpr heq, Bool.false_eq_true, ↓reduceIte] at hf
      exact noRawStackOpsProg_findFn hraw.2 hf

theorem lowerCodeToStack_letBind_not_mem {promoted : VarSet} {x : VarId}
    (h : varSetMem x promoted = false) (own : ParamOwn) (ty : TypeTag) (rhs : LetRhs) (k : Code) :
    lowerCodeToStack promoted (.letBind x own ty rhs k) =
      .letBind x own ty rhs (lowerCodeToStack promoted k) := by
  have h1 : lowerCodeToStack promoted (.letBind x own ty rhs k) =
      .letBind x own ty
        (if varSetMem x promoted then
          match rhs with | .allocCtor t a bs s => .sallocCtor t a bs s | o => o
        else rhs)
        (lowerCodeToStack promoted k) := rfl
  rw [h1]; simp [h]

theorem match_opt1_err {α β : Type} (o : Option α) (f : α → Except ErrorKind β)
    (mkNext : β → StepOutcome) {err : ErrorKind}
    (h : (match o with | some v => f v | none => .error .useAfterFree) = .error err) :
    (match o with
     | some v => match f v with | .ok b => mkNext b | .error e => .stuck e
     | none => .stuck .useAfterFree) = .stuck err := by
  cases o with
  | none => injection h with he; rw [← he]
  | some v => dsimp only [] at h ⊢; rw [h]

theorem match_opt1_ok {α β : Type} (o : Option α) (f : α → Except ErrorKind β)
    (mkNext : β → StepOutcome) {val : β}
    (h : (match o with | some v => f v | none => .error .useAfterFree) = .ok val) :
    (match o with
     | some v => match f v with | .ok b => mkNext b | .error e => .stuck e
     | none => .stuck .useAfterFree) = mkNext val := by
  cases o with
  | none => cases h
  | some v => dsimp only [] at h ⊢; rw [h]

theorem match_opt2_err {α₁ α₂ β : Type} (o₁ : Option α₁) (o₂ : Option α₂)
    (f : α₁ → α₂ → Except ErrorKind β) (mkNext : β → StepOutcome) {err : ErrorKind}
    (h : (match o₁, o₂ with | some v₁, some v₂ => f v₁ v₂ | _, _ => .error .useAfterFree) = .error err) :
    (match o₁, o₂ with
     | some v₁, some v₂ => match f v₁ v₂ with | .ok b => mkNext b | .error e => .stuck e
     | _, _ => .stuck .useAfterFree) = .stuck err := by
  cases o₁ <;> cases o₂
  · injection h with he; rw [← he]
  · injection h with he; rw [← he]
  · injection h with he; rw [← he]
  · dsimp only [] at h ⊢; rw [h]

theorem match_opt2_ok {α₁ α₂ β : Type} (o₁ : Option α₁) (o₂ : Option α₂)
    (f : α₁ → α₂ → Except ErrorKind β) (mkNext : β → StepOutcome) {val : β}
    (h : (match o₁, o₂ with | some v₁, some v₂ => f v₁ v₂ | _, _ => .error .useAfterFree) = .ok val) :
    (match o₁, o₂ with
     | some v₁, some v₂ => match f v₁ v₂ with | .ok b => mkNext b | .error e => .stuck e
     | _, _ => .stuck .useAfterFree) = mkNext val := by
  cases o₁ <;> cases o₂
  · cases h
  · cases h
  · cases h
  · dsimp only [] at h ⊢; rw [h]

theorem match_opt2_pair_ok {α₁ α₂ γ₁ γ₂ : Type} (o₁ : Option α₁) (o₂ : Option α₂)
    (f : α₁ → α₂ → Except ErrorKind (γ₁ × γ₂)) (mkNext : γ₁ → γ₂ → StepOutcome) {v₁ : γ₁} {v₂ : γ₂}
    (h : (match o₁, o₂ with | some a₁, some a₂ => f a₁ a₂ | _, _ => .error .useAfterFree) = .ok (v₁, v₂)) :
    (match o₁, o₂ with
     | some a₁, some a₂ => match f a₁ a₂ with | .ok (b₁, b₂) => mkNext b₁ b₂ | .error e => .stuck e
     | _, _ => .stuck .useAfterFree) = mkNext v₁ v₂ := by
  cases o₁ <;> cases o₂
  · cases h
  · cases h
  · cases h
  · dsimp only [] at h ⊢; rw [h]

theorem argsNotInSet_empty : ∀ (args : List Arg), argsNotInSet [] args = true
  | [] => rfl
  | a :: rest => by cases a <;> exact argsNotInSet_empty rest

theorem paramsNotInEmpty : ∀ (ps : List Param), ps.all (fun p => !varSetMem p.id []) = true
  | [] => rfl
  | _ :: rest => paramsNotInEmpty rest

theorem lowerFnToStack_params_body (layouts : LayoutEnv) (progH : Prog) (callee : FnDecl)
    (allowRecursive : String → Bool := fun _ => false) :
    let calleeS := lowerFnToStack layouts progH callee allowRecursive
    let promotedCallee := discoverStackLocals layouts progH callee allowRecursive
    calleeS.params = callee.params ∧
    calleeS.body = lowerCodeToStack promotedCallee callee.body := by
  dsimp only []
  unfold lowerFnToStack
  dsimp only []
  split
  · rename_i h
    have hempty : discoverStackLocals layouts progH callee allowRecursive = [] := by
      cases hd : discoverStackLocals layouts progH callee allowRecursive with
      | nil => rfl
      | cons _ _ => rw [hd] at h; cases h
    simp [hempty, lowerCodeToStack_empty]
  · exact ⟨rfl, rfl⟩

theorem selectCaseAlt_noDec {v : VarId} (tag : Nat) :
    ∀ {alts : CaseAlts} {def? : OptCode} {branch : Code},
      selectCaseAlt tag alts def? = some branch →
      altsHaveDecOn v alts = false →
      optHasDecOn v def? = false →
      codeHasDecOn v branch = false
  | .nil, .none, _, hs, _, _ => by simp [selectCaseAlt] at hs
  | .nil, .some c, _, hs, _, hd => by
    simp only [selectCaseAlt, Option.some.injEq] at hs; subst hs
    simpa [optHasDecOn] using hd
  | .cons cidx b rest, def?, branch, hs, ha, hd => by
    unfold altsHaveDecOn at ha
    simp only [Bool.or_eq_false_iff] at ha
    unfold selectCaseAlt at hs
    by_cases h : (tag == cidx) = true
    · simp only [h, ↓reduceIte, Option.some.injEq] at hs; subst hs; exact ha.1
    · simp only [Bool.eq_false_iff.mpr h, Bool.false_eq_true, ↓reduceIte] at hs
      exact selectCaseAlt_noDec tag hs ha.2 hd

theorem assocGet_some_mem {α : Type} :
    ∀ {m : List (VarId × α)} {k : VarId} {v : α},
      assocGet m k = some v → (k, v) ∈ m
  | [], _, _, h => by simp [assocGet] at h
  | (k0, v0) :: rest, k, v, h => by
    unfold assocGet at h
    by_cases hk : (k == k0) = true
    · have heq := eq_of_beq hk; subst heq
      simp only [beq_self_eq_true, ↓reduceIte, Option.some.injEq] at h; subst h
      exact List.Mem.head _
    · simp only [Bool.eq_false_iff.mpr hk, Bool.false_eq_true, ↓reduceIte] at h
      exact List.Mem.tail _ (assocGet_some_mem h)

theorem selectCaseAlt_lower (promoted : VarSet) (tag : Nat) :
    ∀ (alts : CaseAlts) (def? : OptCode),
      selectCaseAlt tag (lowerAltsToStack promoted alts) (lowerOptToStack promoted def?) =
        (selectCaseAlt tag alts def?).map (lowerCodeToStack promoted)
  | .nil, .none => rfl
  | .nil, .some c => rfl
  | .cons cidx b rest, def? => by
    unfold lowerAltsToStack selectCaseAlt
    by_cases h : (tag == cidx) = true
    · simp [h]
    · simp [Bool.eq_false_iff.mpr h, selectCaseAlt_lower promoted tag rest def?]

theorem selectCaseAlt_noRaw (tag : Nat) :
    ∀ {alts : CaseAlts} {def? : OptCode} {branch : Code},
      selectCaseAlt tag alts def? = some branch →
      noRawStackOpsAlts alts = true →
      noRawStackOpsOpt def? = true →
      noRawStackOpsCode branch = true
  | .nil, .none, _, hs, _, _ => by simp [selectCaseAlt] at hs
  | .nil, .some c, _, hs, _, hd => by
    simp only [selectCaseAlt, Option.some.injEq] at hs; subst hs; exact hd
  | .cons cidx b rest, def?, branch, hs, ha, hd => by
    unfold noRawStackOpsAlts at ha
    simp only [Bool.and_eq_true] at ha
    unfold selectCaseAlt at hs
    by_cases h : (tag == cidx) = true
    · simp only [h, ↓reduceIte, Option.some.injEq] at hs; subst hs; exact ha.1
    · simp only [Bool.eq_false_iff.mpr h, Bool.false_eq_true, ↓reduceIte] at hs
      exact selectCaseAlt_noRaw tag hs ha.2 hd

theorem selectCaseAlt_promoted {prog : Prog} {selfName : String} {layouts : LayoutEnv}
    {promoted : VarSet} {jpLive : List (JpId × VarSet)} {live : VarSet} (tag : Nat) :
    ∀ {alts : CaseAlts} {def? : OptCode} {branch : Code},
      selectCaseAlt tag alts def? = some branch →
      checkPromotedAlts prog selfName layouts promoted jpLive live alts = true →
      checkPromotedOpt prog selfName layouts promoted jpLive live def? = true →
      checkPromotedCode prog selfName layouts promoted jpLive live branch = true
  | .nil, .none, _, hs, _, _ => by simp [selectCaseAlt] at hs
  | .nil, .some c, _, hs, _, hd => by
    simp only [selectCaseAlt, Option.some.injEq] at hs; subst hs; exact hd
  | .cons cidx b rest, def?, branch, hs, ha, hd => by
    unfold checkPromotedAlts at ha
    simp only [Bool.and_eq_true] at ha
    unfold selectCaseAlt at hs
    by_cases h : (tag == cidx) = true
    · simp only [h, ↓reduceIte, Option.some.injEq] at hs; subst hs; exact ha.1
    · simp only [Bool.eq_false_iff.mpr h, Bool.false_eq_true, ↓reduceIte] at hs
      exact selectCaseAlt_promoted tag hs ha.2 hd

theorem selectCaseAlt_borrowed {fuel : Nat} {prog : Prog} {borrowed : VarSet} (tag : Nat) :
    ∀ {alts : CaseAlts} {def? : OptCode} {branch : Code},
      selectCaseAlt tag alts def? = some branch →
      checkBorrowedAlts fuel prog borrowed alts = true →
      checkBorrowedOpt fuel prog borrowed def? = true →
      checkBorrowedCode fuel prog borrowed branch = true
  | .nil, .none, _, hs, _, _ => by simp [selectCaseAlt] at hs
  | .nil, .some c, _, hs, _, hd => by
    simp only [selectCaseAlt, Option.some.injEq] at hs; subst hs
    simpa [checkBorrowedOpt] using hd
  | .cons cidx b rest, def?, branch, hs, ha, hd => by
    unfold checkBorrowedAlts at ha
    simp only [Bool.and_eq_true] at ha
    unfold selectCaseAlt at hs
    by_cases h : (tag == cidx) = true
    · simp only [h, ↓reduceIte, Option.some.injEq] at hs; subst hs; exact ha.1
    · simp only [Bool.eq_false_iff.mpr h, Bool.false_eq_true, ↓reduceIte] at hs
      exact selectCaseAlt_borrowed tag hs ha.2 hd

theorem findPromByVar_none_of_all_ne {x : VarId} :
    ∀ {es : List LivePromEntry}, (∀ b ∈ es, x ≠ b.var) → findPromByVar es x = none
  | [], _ => rfl
  | hd :: tl, hall => by
    have h1 : (x == hd.var) = false := beq_eq_false_iff_ne.mpr (hall hd (List.Mem.head _))
    simp [findPromByVar, h1, findPromByVar_none_of_all_ne (fun b hb => hall b (List.Mem.tail _ hb))]

theorem validateLiveVals_eq_heapStoredVals {πHeap : Nat → Option Nat} {allProm : List LivePromEntry}
    {heapH heapS : Heap} {framesS : StackFrames}
    (hsim : HeapStackSim πHeap allProm heapH heapS framesS) :
    ∀ {vsH vsS : List Val},
      ValsHeapRel πHeap vsH vsS →
      validateLiveVals heapS framesS vsS = validateHeapStoredVals heapH vsH
  | _, _, .nil => rfl
  | _, _, @ValsHeapRel.cons _ vH vS _ _ hv hrest => by
    unfold validateLiveVals validateHeapStoredVals
    have hnsS : NoStackPtr vS := valHeapRel_noStackPtr hv
    rw [validateLiveVal_eq_heapStored_of_noStack heapS framesS hnsS,
        validateHeapStoredVal_sim hsim hv,
        validateLiveVals_eq_heapStoredVals hsim hrest]

theorem checkFrameWiped_of_noSecret (f : StackFrame)
    (hns : ∀ c ∈ f.slots, c.secret = false) :
    checkFrameWiped f = true := by
  unfold checkFrameWiped
  cases hany : f.slots.any cellNeedsZeroize with
  | false => rfl
  | true =>
    obtain ⟨c, hc, hcz⟩ := List.any_eq_true.mp hany
    unfold cellNeedsZeroize at hcz
    rw [hns c hc] at hcz; cases hcz

theorem heapStackSim_pop_top {πHeap : Nat → Option Nat} {outerProm : List LivePromEntry}
    {heapH heapS : Heap} {topS : StackFrame} {remS : StackFrames}
    (hsim : HeapStackSim πHeap outerProm heapH heapS (topS :: remS))
    (houter_lt : ∀ d ∈ outerProm, d.fidS < topS.frameId) :
    HeapStackSim πHeap outerProm heapH heapS remS := {
  hdomH := hsim.hdomH
  hinj := hsim.hinj
  hsurj := hsim.hsurj
  hheap := hsim.hheap
  hprom_disj := hsim.hprom_disj
  hprom_nodupH := hsim.hprom_nodupH
  hprom_nodupS := hsim.hprom_nodupS
  hprom_cells := fun d hd => by
    have hlt := houter_lt d hd
    have hne : topS.frameId ≠ d.fidS := by omega
    obtain ⟨cH, cS, gH, gS, hslot⟩ := hsim.hprom_cells d hd
    rw [getStackCell_cons_ne topS remS d.fidS d.slotS hne] at gS
    exact ⟨cH, cS, gH, gS, hslot⟩
  hframes_noSec := fun f hf c hci => hsim.hframes_noSec f (List.Mem.tail _ hf) c hci
}

/-- Modular simulation for `execOset` across both stack-local targets (`liveEntries`) and heap targets. -/
theorem execOset_sim {πHeap : Nat → Option Nat} {outerProm : List LivePromEntry}
    {heapH heapS : Heap} {framesH : StackFrames} {topS : StackFrame} {remS : StackFrames}
    {promoted : VarSet} {liveEntries borrowedEntries : List LivePromEntry}
    {envH envS : Env}
    (hheap : HeapStackSim πHeap (liveEntries ++ outerProm) heapH heapS (topS :: remS))
    (henv : EnvStackRel πHeap promoted liveEntries borrowedEntries envH envS)
    (hliveProps : ∀ e ∈ liveEntries, e.fidS = topS.frameId ∧ varSetMem e.var promoted = true)
    {x : VarId} (slot : Nat) {y : Arg}
    (hx_ok : (!varSetMem x promoted || varSetMem x (liveEntries.map (·.var))) = true)
    (hxb : findPromByVar borrowedEntries x = none)
    (hy_np : argNotInSet promoted y = true)
    (hy_nb : ∀ b ∈ borrowedEntries, argNotInSet [b.var] y = true) :
    ((match envLookup envH x, evalArgRaw envH y with
      | some target, some yVal => execOset heapH framesH target slot yVal
      | _, _ => .error .useAfterFree) =
     (match envLookup envS x, evalArgRaw envS y with
      | some target, some yVal => execOset heapS (topS :: remS) target slot yVal
      | _, _ => .error .useAfterFree) ∧ False) ∨
    (∃ err,
      (match envLookup envH x, evalArgRaw envH y with
       | some t, some v => execOset heapH framesH t slot v
       | _, _ => .error .useAfterFree) = .error err ∧
      (match envLookup envS x, evalArgRaw envS y with
       | some t, some v => execOset heapS (topS :: remS) t slot v
       | _, _ => .error .useAfterFree) = .error err) ∨
    (∃ heapH' heapS' topS',
      (match envLookup envH x, evalArgRaw envH y with
       | some t, some v => execOset heapH framesH t slot v
       | _, _ => .error .useAfterFree) = .ok (heapH', framesH) ∧
      (match envLookup envS x, evalArgRaw envS y with
       | some t, some v => execOset heapS (topS :: remS) t slot v
       | _, _ => .error .useAfterFree) = .ok (heapS', topS' :: remS) ∧
      topS'.frameId = topS.frameId ∧
      HeapStackSim πHeap (liveEntries ++ outerProm) heapH' heapS' (topS' :: remS)) := by
  have hlive_sub : ∀ e ∈ liveEntries, varSetMem e.var promoted = true :=
    fun e he => (hliveProps e he).2
  rcases evalArgRaw_nonStack_sim henv hlive_sub hy_np hy_nb with
    ⟨hyH_none, hyS_none⟩ | ⟨vYH, vYS, hyH, hyS, hvY⟩
  · rw [hyH_none, hyS_none]
    cases envLookup envH x <;> cases envLookup envS x <;> exact Or.inr (Or.inl ⟨.useAfterFree, rfl, rfl⟩)
  · rw [hyH, hyS]
    cases hfl : findPromByVar liveEntries x with
    | some e =>
      obtain ⟨hmL, _⟩ := findPromByVar_some hfl
      have he_fid : e.fidS = topS.frameId := (hliveProps e hmL).1
      have hz := henv x; rw [hfl] at hz; dsimp only [] at hz
      rw [hz.1, hz.2]; dsimp only []
      obtain ⟨cH, cS, gH, gS, hslot⟩ := hheap.hprom_cells e (List.mem_append_left outerProm hmL)
      have hval_eq : validateLiveVal heapS (topS :: remS) vYS = validateHeapStoredVal heapH vYH := by
        rw [validateLiveVal_eq_heapStored_of_noStack heapS (topS :: remS) (valHeapRel_noStackPtr hvY)]
        exact validateHeapStoredVal_sim hheap hvY
      unfold execOset; dsimp only []
      rw [gH, gS]; dsimp only []
      have hnotH : (!cH.alive || cH.isResetShell) = false := by simp [hslot.haliveH, hslot.hshellH]
      have hhdrH : (cH.header != .heapRC 1) = false := by simp [hslot.hheaderH]
      have hnotS : (!cS.alive) = false := by simp [hslot.haliveS]
      rw [hnotH, hhdrH, hnotS]
      simp only [Bool.false_eq_true, ↓reduceIte]
      rw [hval_eq]
      cases hvalH : validateHeapStoredVal heapH vYH with
      | error e0 => exact Or.inr (Or.inl ⟨e0, rfl, rfl⟩)
      | ok u0 =>
        cases u0; dsimp only [Bind.bind, Except.bind]
        have hflen : cH.fields.length = cS.fields.length := valsHeapRel_length hslot.hfields
        by_cases hsl : slot < cH.fields.length
        · have hslS : slot < cS.fields.length := by omega
          simp only [hsl, hslS, ↓reduceIte]
          have gS_top := gS
          rw [he_fid, getStackCell_cons_eq] at gS_top
          have hslot_lt : e.slotS < topS.slots.length := by
            by_cases hlt : e.slotS < topS.slots.length
            · exact hlt
            · rw [list_getElem?_ge_none _ (by omega)] at gS_top; cases gS_top
          let cH' := { cH with fields := cH.fields.set slot vYH }
          let cS' := { cS with fields := cS.fields.set slot vYS }
          have hsetS : setStackCell (topS :: remS) e.fidS e.slotS cS' =
              some ({ topS with slots := topS.slots.set e.slotS cS' } :: remS) := by
            rw [he_fid]; exact setStackCell_self topS remS e.slotS cS' hslot_lt
          rw [hsetS]; dsimp only []
          have hslot' : StackSlotRel πHeap e.noObjFields cH' cS' :=
            ⟨hslot.haliveH, hslot.hheaderH, hslot.hshellH, hslot.hsecH,
             hslot.haliveS, hslot.hheaderS, hslot.hshellS, hslot.hsecS,
             hslot.hkind, hslot.htag, valsHeapRel_set hslot.hfields slot hvY, hslot.hbytes,
             fun hno => by rw [hslot.hnoObj hno] at hsl; cases hsl⟩
          exact Or.inr (Or.inr ⟨heapH.set e.addrH cH', heapS,
            { topS with slots := topS.slots.set e.slotS cS' }, rfl, rfl, rfl,
            heapStackSim_set_stack hheap (List.mem_append_left outerProm hmL) hslot' hsetS⟩)
        · have hslS : ¬(slot < cS.fields.length) := by omega
          simp only [hsl, hslS, ↓reduceIte]
          exact Or.inr (Or.inl ⟨.useAfterFree, rfl, rfl⟩)
    | none =>
      have hnot_live : varSetMem x (liveEntries.map (·.var)) = false := by
        rw [← findPromByVar_isSome_eq_varSetMem, hfl]; rfl
      have hxp : varSetMem x promoted = false := by rw [hnot_live] at hx_ok; simpa using hx_ok
      have hopt := envStackRel_lookup_nonStack henv hlive_sub hxp hxb
      cases gxH : envLookup envH x <;> cases gxS : envLookup envS x
      · exact Or.inr (Or.inl ⟨.useAfterFree, rfl, rfl⟩)
      · rw [gxH, gxS] at hopt; cases hopt
      · rw [gxH, gxS] at hopt; cases hopt
      · rename_i vXH vXS
        rw [gxH, gxS] at hopt; dsimp only []
        cases vXH with
        | scalar _ | erased | uninit | resetTok _ =>
          cases vXS <;> try (cases hopt; done)
          all_goals exact Or.inr (Or.inl ⟨.useAfterFree, rfl, rfl⟩)
        | ptr l1 =>
          cases l1 with
          | stack _ _ => cases vXS <;> cases hopt
          | heap aH =>
            cases vXS with
            | ptr l2 =>
              cases l2 with
              | stack _ _ => cases hopt
              | heap aS =>
                obtain ⟨cH, cS, gH, gS, hrel⟩ := hheap.hheap aH aS hopt
                unfold execOset; dsimp only []
                rw [gH, gS]; dsimp only []
                have hcond1 : (!cS.alive || cS.isResetShell) = (!cH.alive || cH.isResetShell) := by
                  rw [hrel.halive, hrel.hshell]
                rw [hcond1]
                by_cases hc1 : (!cH.alive || cH.isResetShell) = true
                · simp only [hc1, ↓reduceIte]; exact Or.inr (Or.inl ⟨.useAfterFree, rfl, rfl⟩)
                simp only [Bool.eq_false_iff.mpr hc1, Bool.false_eq_true, ↓reduceIte]
                have halH : cH.alive = true := by cases h1 : cH.alive <;> cases h2 : cH.isResetShell <;> simp_all
                have hrsH : cH.isResetShell = false := by cases h1 : cH.alive <;> cases h2 : cH.isResetShell <;> simp_all
                have hcond2 : (cS.header != .heapRC 1) = (cH.header != .heapRC 1) := by rw [hrel.hheader]
                rw [hcond2]
                by_cases hc2 : (cH.header != .heapRC 1) = true
                · simp only [hc2, ↓reduceIte]; exact Or.inr (Or.inl ⟨.aliasedMutation, rfl, rfl⟩)
                simp only [Bool.eq_false_iff.mpr hc2, Bool.false_eq_true, ↓reduceIte]
                rw [validateHeapStoredVal_sim hheap hvY]
                cases validateHeapStoredVal heapH vYH with
                | error e0 => exact Or.inr (Or.inl ⟨e0, rfl, rfl⟩)
                | ok u0 =>
                  cases u0; dsimp only [Bind.bind, Except.bind]
                  have hfrel := hrel.hfields halH hrsH
                  have hflen : cH.fields.length = cS.fields.length := valsHeapRel_length hfrel
                  by_cases hsl : slot < cH.fields.length
                  · have hslS : slot < cS.fields.length := by omega
                    simp only [hsl, hslS, ↓reduceIte]
                    have hrel' : HeapCellRel πHeap
                        { cH with fields := cH.fields.set slot vYH }
                        { cS with fields := cS.fields.set slot vYS } :=
                      ⟨hrel.halive, hrel.hheader, hrel.hkind, hrel.htag,
                       fun _ _ => valsHeapRel_set hfrel slot hvY,
                       hrel.hbytes, hrel.hsecret, hrel.hshell⟩
                    exact Or.inr (Or.inr ⟨_, _, topS, rfl, rfl, rfl,
                      heapStackSim_set_heap hheap hopt hrel'⟩)
                  · have hslS : ¬(slot < cS.fields.length) := by omega
                    simp only [hsl, hslS, ↓reduceIte]
                    exact Or.inr (Or.inl ⟨.useAfterFree, rfl, rfl⟩)
            | _ => cases hopt

/-- Modular simulation for `execSset` across both stack-local targets (`liveEntries`) and heap targets. -/
theorem execSset_sim {πHeap : Nat → Option Nat} {outerProm : List LivePromEntry}
    {heapH heapS : Heap} {framesH : StackFrames} {topS : StackFrame} {remS : StackFrames}
    {promoted : VarSet} {liveEntries borrowedEntries : List LivePromEntry}
    {envH envS : Env}
    (hheap : HeapStackSim πHeap (liveEntries ++ outerProm) heapH heapS (topS :: remS))
    (henv : EnvStackRel πHeap promoted liveEntries borrowedEntries envH envS)
    (hliveProps : ∀ e ∈ liveEntries, e.fidS = topS.frameId ∧ varSetMem e.var promoted = true)
    {x : VarId} (byteIdx : Nat) {y : VarId}
    (hx_ok : (!varSetMem x promoted || varSetMem x (liveEntries.map (·.var))) = true)
    (hxb : findPromByVar borrowedEntries x = none)
    (hyp : varSetMem y promoted = false)
    (hyb : findPromByVar borrowedEntries y = none) :
    (∃ err,
      (match envLookup envH x, envLookup envH y with
       | some t, some v => execSset heapH framesH t byteIdx v
       | _, _ => .error .useAfterFree) = .error err ∧
      (match envLookup envS x, envLookup envS y with
       | some t, some v => execSset heapS (topS :: remS) t byteIdx v
       | _, _ => .error .useAfterFree) = .error err) ∨
    (∃ heapH' heapS' topS',
      (match envLookup envH x, envLookup envH y with
       | some t, some v => execSset heapH framesH t byteIdx v
       | _, _ => .error .useAfterFree) = .ok (heapH', framesH) ∧
      (match envLookup envS x, envLookup envS y with
       | some t, some v => execSset heapS (topS :: remS) t byteIdx v
       | _, _ => .error .useAfterFree) = .ok (heapS', topS' :: remS) ∧
      topS'.frameId = topS.frameId ∧
      HeapStackSim πHeap (liveEntries ++ outerProm) heapH' heapS' (topS' :: remS)) := by
  have hlive_sub : ∀ e ∈ liveEntries, varSetMem e.var promoted = true :=
    fun e he => (hliveProps e he).2
  have hopty := envStackRel_lookup_nonStack henv hlive_sub hyp hyb
  cases gyH : envLookup envH y <;> cases gyS : envLookup envS y
  · cases envLookup envH x <;> cases envLookup envS x <;> exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
  · rw [gyH, gyS] at hopty; cases hopty
  · rw [gyH, gyS] at hopty; cases hopty
  · rename_i vYH vYS
    rw [gyH, gyS] at hopty
    cases vYH with
    | erased | uninit =>
      cases vYS <;> try (cases hopty; done)
      all_goals (cases envLookup envH x <;> cases envLookup envS x <;> exact Or.inl ⟨.useAfterFree, rfl, rfl⟩)
    | resetTok _ =>
      cases vYS with
      | resetTok _ =>
        cases envLookup envH x <;> cases envLookup envS x <;> exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
      | _ => cases hopty
    | ptr l1 =>
      cases l1 with
      | stack _ _ => cases vYS <;> cases hopty
      | heap _ =>
        cases vYS with
        | ptr l2 =>
          cases l2 with
          | stack _ _ => cases hopty
          | heap _ =>
            cases envLookup envH x <;> cases envLookup envS x <;> exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
        | _ => cases hopty
    | scalar ny =>
      cases vYS with
      | scalar ny2 =>
        change ny = ny2 at hopty; subst hopty
        cases hfl : findPromByVar liveEntries x with
        | some e =>
          obtain ⟨hmL, _⟩ := findPromByVar_some hfl
          have he_fid : e.fidS = topS.frameId := (hliveProps e hmL).1
          have hz := henv x; rw [hfl] at hz; dsimp only [] at hz
          rw [hz.1, hz.2]; dsimp only []
          obtain ⟨cH, cS, gH, gS, hslot⟩ := hheap.hprom_cells e (List.mem_append_left outerProm hmL)
          unfold execSset; dsimp only []
          rw [gH, gS]; dsimp only []
          have hnotH : (!cH.alive || cH.isResetShell) = false := by simp [hslot.haliveH, hslot.hshellH]
          have hhdrH : (cH.header != .heapRC 1) = false := by simp [hslot.hheaderH]
          have hnotS : (!cS.alive) = false := by simp [hslot.haliveS]
          rw [hnotH, hhdrH, hnotS]
          simp only [Bool.false_eq_true, ↓reduceIte]
          have hblen : cS.bytes.length = cH.bytes.length := by rw [hslot.hbytes]
          by_cases hbi : byteIdx < cH.bytes.length
          · have hbiS : byteIdx < cS.bytes.length := by omega
            simp only [hbi, hbiS, ↓reduceIte]
            have gS_top := gS
            rw [he_fid, getStackCell_cons_eq] at gS_top
            have hslot_lt : e.slotS < topS.slots.length := by
              by_cases hlt : e.slotS < topS.slots.length
              · exact hlt
              · rw [list_getElem?_ge_none _ (by omega)] at gS_top; cases gS_top
            let b8 : UInt8 := UInt8.ofNat (ny % 256)
            let cH' := { cH with bytes := cH.bytes.set byteIdx b8 }
            let cS' := { cS with bytes := cS.bytes.set byteIdx b8 }
            have hsetS : setStackCell (topS :: remS) e.fidS e.slotS cS' =
                some ({ topS with slots := topS.slots.set e.slotS cS' } :: remS) := by
              rw [he_fid]; exact setStackCell_self topS remS e.slotS cS' hslot_lt
            rw [hsetS]; dsimp only []
            have hslot' : StackSlotRel πHeap e.noObjFields cH' cS' :=
              ⟨hslot.haliveH, hslot.hheaderH, hslot.hshellH, hslot.hsecH,
               hslot.haliveS, hslot.hheaderS, hslot.hshellS, hslot.hsecS,
               hslot.hkind, hslot.htag, hslot.hfields,
               by dsimp only [cH', cS']; rw [hslot.hbytes], hslot.hnoObj⟩
            exact Or.inr ⟨heapH.set e.addrH cH', heapS,
              { topS with slots := topS.slots.set e.slotS cS' }, rfl, rfl, rfl,
              heapStackSim_set_stack hheap (List.mem_append_left outerProm hmL) hslot' hsetS⟩
          · have hbiS : ¬(byteIdx < cS.bytes.length) := by omega
            simp only [hbi, hbiS, ↓reduceIte]
            exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
        | none =>
          have hnot_live : varSetMem x (liveEntries.map (·.var)) = false := by
            rw [← findPromByVar_isSome_eq_varSetMem, hfl]; rfl
          have hxp : varSetMem x promoted = false := by rw [hnot_live] at hx_ok; simpa using hx_ok
          have hoptx := envStackRel_lookup_nonStack henv hlive_sub hxp hxb
          cases gxH : envLookup envH x <;> cases gxS : envLookup envS x
          · exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
          · rw [gxH, gxS] at hoptx; cases hoptx
          · rw [gxH, gxS] at hoptx; cases hoptx
          · rename_i vXH vXS
            rw [gxH, gxS] at hoptx; dsimp only []
            cases vXH with
            | scalar _ | erased | uninit | resetTok _ =>
              cases vXS <;> try (cases hoptx; done)
              all_goals exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
            | ptr l1 =>
              cases l1 with
              | stack _ _ => cases vXS <;> cases hoptx
              | heap aH =>
                cases vXS with
                | ptr l2 =>
                  cases l2 with
                  | stack _ _ => cases hoptx
                  | heap aS =>
                    obtain ⟨cH, cS, gH, gS, hrel⟩ := hheap.hheap aH aS hoptx
                    unfold execSset; dsimp only []
                    rw [gH, gS]; dsimp only []
                    have hcond1 : (!cS.alive || cS.isResetShell) = (!cH.alive || cH.isResetShell) := by
                      rw [hrel.halive, hrel.hshell]
                    rw [hcond1]
                    by_cases hc1 : (!cH.alive || cH.isResetShell) = true
                    · simp only [hc1, ↓reduceIte]; exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
                    simp only [Bool.eq_false_iff.mpr hc1, Bool.false_eq_true, ↓reduceIte]
                    have hcond2 : (cS.header != .heapRC 1) = (cH.header != .heapRC 1) := by rw [hrel.hheader]
                    rw [hcond2]
                    by_cases hc2 : (cH.header != .heapRC 1) = true
                    · simp only [hc2, ↓reduceIte]; exact Or.inl ⟨.aliasedMutation, rfl, rfl⟩
                    simp only [Bool.eq_false_iff.mpr hc2, Bool.false_eq_true, ↓reduceIte]
                    have hblen : cS.bytes.length = cH.bytes.length := by rw [hrel.hbytes]
                    by_cases hbi : byteIdx < cH.bytes.length
                    · have hbiS : byteIdx < cS.bytes.length := by omega
                      simp only [hbi, hbiS, ↓reduceIte]
                      have hrel' : HeapCellRel πHeap
                          { cH with bytes := cH.bytes.set byteIdx (UInt8.ofNat (ny % 256)) }
                          { cS with bytes := cS.bytes.set byteIdx (UInt8.ofNat (ny % 256)) } :=
                        ⟨hrel.halive, hrel.hheader, hrel.hkind, hrel.htag, hrel.hfields,
                         by dsimp only []; rw [hrel.hbytes], hrel.hsecret, hrel.hshell⟩
                      exact Or.inr ⟨_, _, topS, rfl, rfl, rfl,
                        heapStackSim_set_heap hheap hoptx hrel'⟩
                    · have hbiS : ¬(byteIdx < cS.bytes.length) := by omega
                      simp only [hbi, hbiS, ↓reduceIte]
                      exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
                | _ => cases hoptx
      | _ => cases hopty

/-- Modular simulation for `execSetTag` across both stack-local targets (`liveEntries`) and heap targets. -/
theorem execSetTag_sim {πHeap : Nat → Option Nat} {outerProm : List LivePromEntry}
    {heapH heapS : Heap} {framesH : StackFrames} {topS : StackFrame} {remS : StackFrames}
    {promoted : VarSet} {liveEntries borrowedEntries : List LivePromEntry}
    {envH envS : Env}
    (hheap : HeapStackSim πHeap (liveEntries ++ outerProm) heapH heapS (topS :: remS))
    (henv : EnvStackRel πHeap promoted liveEntries borrowedEntries envH envS)
    (hliveProps : ∀ e ∈ liveEntries, e.fidS = topS.frameId ∧ varSetMem e.var promoted = true)
    {x : VarId} (cidx : Nat)
    (hx_ok : (!varSetMem x promoted || varSetMem x (liveEntries.map (·.var))) = true)
    (hxb : findPromByVar borrowedEntries x = none) :
    (∃ err,
      (match envLookup envH x with
       | some t => execSetTag heapH framesH t cidx
       | none => .error .useAfterFree) = .error err ∧
      (match envLookup envS x with
       | some t => execSetTag heapS (topS :: remS) t cidx
       | none => .error .useAfterFree) = .error err) ∨
    (∃ heapH' heapS' topS',
      (match envLookup envH x with
       | some t => execSetTag heapH framesH t cidx
       | none => .error .useAfterFree) = .ok (heapH', framesH) ∧
      (match envLookup envS x with
       | some t => execSetTag heapS (topS :: remS) t cidx
       | none => .error .useAfterFree) = .ok (heapS', topS' :: remS) ∧
      topS'.frameId = topS.frameId ∧
      HeapStackSim πHeap (liveEntries ++ outerProm) heapH' heapS' (topS' :: remS)) := by
  have hlive_sub : ∀ e ∈ liveEntries, varSetMem e.var promoted = true :=
    fun e he => (hliveProps e he).2
  cases hfl : findPromByVar liveEntries x with
  | some e =>
    obtain ⟨hmL, _⟩ := findPromByVar_some hfl
    have he_fid : e.fidS = topS.frameId := (hliveProps e hmL).1
    have hz := henv x; rw [hfl] at hz; dsimp only [] at hz
    rw [hz.1, hz.2]; dsimp only []
    obtain ⟨cH, cS, gH, gS, hslot⟩ := hheap.hprom_cells e (List.mem_append_left outerProm hmL)
    unfold execSetTag; dsimp only []
    rw [gH, gS]; dsimp only []
    have hnotH : (!cH.alive || cH.isResetShell) = false := by simp [hslot.haliveH, hslot.hshellH]
    have hhdrH : (cH.header != .heapRC 1) = false := by simp [hslot.hheaderH]
    have hnotS : (!cS.alive) = false := by simp [hslot.haliveS]
    rw [hnotH, hhdrH, hnotS]
    simp only [Bool.false_eq_true, ↓reduceIte]
    have gS_top := gS
    rw [he_fid, getStackCell_cons_eq] at gS_top
    have hslot_lt : e.slotS < topS.slots.length := by
      by_cases hlt : e.slotS < topS.slots.length
      · exact hlt
      · rw [list_getElem?_ge_none _ (by omega)] at gS_top; cases gS_top
    let cH' := { cH with tag := cidx }
    let cS' := { cS with tag := cidx }
    have hsetS : setStackCell (topS :: remS) e.fidS e.slotS cS' =
        some ({ topS with slots := topS.slots.set e.slotS cS' } :: remS) := by
      rw [he_fid]; exact setStackCell_self topS remS e.slotS cS' hslot_lt
    rw [hsetS]
    have hslot' : StackSlotRel πHeap e.noObjFields cH' cS' :=
      ⟨hslot.haliveH, hslot.hheaderH, hslot.hshellH, hslot.hsecH,
       hslot.haliveS, hslot.hheaderS, hslot.hshellS, hslot.hsecS,
       hslot.hkind, rfl, hslot.hfields, hslot.hbytes, hslot.hnoObj⟩
    exact Or.inr ⟨heapH.set e.addrH cH', heapS,
      { topS with slots := topS.slots.set e.slotS cS' }, rfl, rfl, rfl,
      heapStackSim_set_stack hheap (List.mem_append_left outerProm hmL) hslot' hsetS⟩
  | none =>
    have hnot_live : varSetMem x (liveEntries.map (·.var)) = false := by
      rw [← findPromByVar_isSome_eq_varSetMem, hfl]; rfl
    have hxp : varSetMem x promoted = false := by rw [hnot_live] at hx_ok; simpa using hx_ok
    have hoptx := envStackRel_lookup_nonStack henv hlive_sub hxp hxb
    cases gxH : envLookup envH x <;> cases gxS : envLookup envS x
    · exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
    · rw [gxH, gxS] at hoptx; cases hoptx
    · rw [gxH, gxS] at hoptx; cases hoptx
    · rename_i vXH vXS
      rw [gxH, gxS] at hoptx; dsimp only []
      cases vXH with
      | scalar _ | erased | uninit | resetTok _ =>
        cases vXS <;> try (cases hoptx; done)
        all_goals exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
      | ptr l1 =>
        cases l1 with
        | stack _ _ => cases vXS <;> cases hoptx
        | heap aH =>
          cases vXS with
          | ptr l2 =>
            cases l2 with
            | stack _ _ => cases hoptx
            | heap aS =>
              obtain ⟨cH, cS, gH, gS, hrel⟩ := hheap.hheap aH aS hoptx
              unfold execSetTag; dsimp only []
              rw [gH, gS]; dsimp only []
              have hcond1 : (!cS.alive || cS.isResetShell) = (!cH.alive || cH.isResetShell) := by
                rw [hrel.halive, hrel.hshell]
              rw [hcond1]
              by_cases hc1 : (!cH.alive || cH.isResetShell) = true
              · simp only [hc1, ↓reduceIte]; exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
              simp only [Bool.eq_false_iff.mpr hc1, Bool.false_eq_true, ↓reduceIte]
              have hcond2 : (cS.header != .heapRC 1) = (cH.header != .heapRC 1) := by rw [hrel.hheader]
              rw [hcond2]
              by_cases hc2 : (cH.header != .heapRC 1) = true
              · simp only [hc2, ↓reduceIte]; exact Or.inl ⟨.aliasedMutation, rfl, rfl⟩
              simp only [Bool.eq_false_iff.mpr hc2, Bool.false_eq_true, ↓reduceIte]
              have hrel' : HeapCellRel πHeap { cH with tag := cidx } { cS with tag := cidx } :=
                ⟨hrel.halive, hrel.hheader, hrel.hkind, rfl, hrel.hfields,
                 hrel.hbytes, hrel.hsecret, hrel.hshell⟩
              exact Or.inr ⟨_, _, topS, rfl, rfl, rfl, heapStackSim_set_heap hheap hoptx hrel'⟩
          | _ => cases hoptx

/-- Modular simulation for `execInc`, `execDec`, non-promoted `execDel`, and `execWipeFree`. -/
theorem execInc_sim {πHeap : Nat → Option Nat} {allProm : List LivePromEntry}
    {heapH heapS : Heap} {framesH framesS : StackFrames}
    (hheap : HeapStackSim πHeap allProm heapH heapS framesS)
    {oH oS : Option Val} (hopt : OptValHeapRel πHeap oH oS) (n : Nat) :
    (∃ err,
      (match oH with | some v => execInc heapH framesH v n | none => .error .useAfterFree) = .error err ∧
      (match oS with | some v => execInc heapS framesS v n | none => .error .useAfterFree) = .error err) ∨
    (∃ heapH' heapS',
      (match oH with | some v => execInc heapH framesH v n | none => .error .useAfterFree) = .ok heapH' ∧
      (match oS with | some v => execInc heapS framesS v n | none => .error .useAfterFree) = .ok heapS' ∧
      HeapStackSim πHeap allProm heapH' heapS' framesS) := by
  cases oH <;> cases oS
  · exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
  · cases hopt
  · cases hopt
  · rename_i vH vS
    dsimp only []
    cases vH with
    | scalar _ | erased =>
      cases vS <;> try (cases hopt; done)
      all_goals exact Or.inr ⟨heapH, heapS, rfl, rfl, hheap⟩
    | resetTok _ | uninit =>
      cases vS <;> try (cases hopt; done)
      all_goals exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
    | ptr l1 =>
      cases l1 with
      | stack _ _ => cases vS <;> cases hopt
      | heap aH =>
        cases vS with
        | ptr l2 =>
          cases l2 with
          | stack _ _ => cases hopt
          | heap aS =>
            obtain ⟨cH, cS, gH, gS, hrel⟩ := hheap.hheap aH aS hopt
            unfold execInc; dsimp only []
            rw [gH, gS]; dsimp only []
            have hc1 : (!cS.alive || cS.isResetShell) = (!cH.alive || cH.isResetShell) := by
              rw [hrel.halive, hrel.hshell]
            rw [hc1]
            by_cases hbad : (!cH.alive || cH.isResetShell) = true
            · simp only [hbad, ↓reduceIte]; exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
            simp only [Bool.eq_false_iff.mpr hbad, Bool.false_eq_true, ↓reduceIte]
            cases hhdrH : cH.header with
            | nonHeapZeroRC =>
              rw [hrel.hheader.trans hhdrH]
              exact Or.inr ⟨heapH, heapS, rfl, rfl, hheap⟩
            | heapRC rc =>
              rw [hrel.hheader.trans hhdrH]
              have hrel' : HeapCellRel πHeap
                  { cH with header := .heapRC (rc + n) }
                  { cS with header := .heapRC (rc + n) } :=
                ⟨hrel.halive, rfl, hrel.hkind, hrel.htag, hrel.hfields,
                 hrel.hbytes, hrel.hsecret, hrel.hshell⟩
              exact Or.inr ⟨_, _, rfl, rfl, heapStackSim_set_heap hheap hopt hrel'⟩
        | _ => cases hopt

theorem execDec_sim {πHeap : Nat → Option Nat} {allProm : List LivePromEntry}
    {heapH heapS : Heap} {framesH framesS : StackFrames}
    (hheap : HeapStackSim πHeap allProm heapH heapS framesS)
    {oH oS : Option Val} (hopt : OptValHeapRel πHeap oH oS) (n : Nat) (p : Bool) :
    (∃ err,
      (match oH with | some v => execDec heapH framesH v n p | none => .error .useAfterFree) = .error err ∧
      (match oS with | some v => execDec heapS framesS v n p | none => .error .useAfterFree) = .error err) ∨
    (∃ heapH' heapS',
      (match oH with | some v => execDec heapH framesH v n p | none => .error .useAfterFree) = .ok heapH' ∧
      (match oS with | some v => execDec heapS framesS v n p | none => .error .useAfterFree) = .ok heapS' ∧
      HeapStackSim πHeap allProm heapH' heapS' framesS) := by
  cases oH <;> cases oS
  · exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
  · cases hopt
  · cases hopt
  · rename_i vH vS
    dsimp only []
    unfold execDec
    by_cases hn0 : (n == 0) = true
    · simp only [hn0, ↓reduceIte]; exact Or.inr ⟨heapH, heapS, rfl, rfl, hheap⟩
    simp only [Bool.eq_false_iff.mpr hn0, Bool.false_eq_true, ↓reduceIte]
    cases vH with
    | scalar _ | erased =>
      cases vS <;> try (cases hopt; done)
      all_goals exact Or.inr ⟨heapH, heapS, rfl, rfl, hheap⟩
    | resetTok _ | uninit =>
      cases vS <;> try (cases hopt; done)
      all_goals exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
    | ptr l1 =>
      cases l1 with
      | stack _ _ => cases vS <;> cases hopt
      | heap aH =>
        cases vS with
        | ptr l2 =>
          cases l2 with
          | stack _ _ => cases hopt
          | heap aS =>
            dsimp only []
            let B := max heapH.length heapS.length
            have hcaH : countAlive heapH ≤ B :=
              Nat.le_trans (countAlive_le_length heapH) (Nat.le_max_left _ _)
            have hcaS : countAlive heapS ≤ B :=
              Nat.le_trans (countAlive_le_length heapS) (Nat.le_max_right _ _)
            rw [decHeapAddr_fuel_irrel aH n heapH (countAlive_le_length heapH) hcaH,
                decHeapAddr_fuel_irrel aS n heapS (countAlive_le_length heapS) hcaS]
            exact decHeapAddr_sim B n hheap hopt hcaH hcaS (Nat.le_refl _) (Nat.le_refl _)
        | _ => cases hopt

theorem execDel_nonProm_sim {πHeap : Nat → Option Nat} {allProm : List LivePromEntry}
    {heapH heapS : Heap} {framesS : StackFrames}
    (hheap : HeapStackSim πHeap allProm heapH heapS framesS)
    {oH oS : Option Val} (hopt : OptValHeapRel πHeap oH oS) :
    (∃ err,
      (match oH with | some v => execDel heapH v | none => .error .useAfterFree) = .error err ∧
      (match oS with | some v => execDel heapS v | none => .error .useAfterFree) = .error err) ∨
    (∃ heapH' heapS',
      (match oH with | some v => execDel heapH v | none => .error .useAfterFree) = .ok heapH' ∧
      (match oS with | some v => execDel heapS v | none => .error .useAfterFree) = .ok heapS' ∧
      HeapStackSim πHeap allProm heapH' heapS' framesS) := by
  have finishAddr : ∀ {aH aS : Nat}, πHeap aH = some aS →
      (∃ err,
        ((match heapH[aH]? with
         | none => .error .doubleFree
         | some c =>
           if !c.alive then .error .doubleFree
           else if c.header != HeaderKind.heapRC 1 then .error .aliasedMutation
           else if cellNeedsZeroize c then .error .unwipedSecret
           else .ok (heapH.set aH { c with alive := false, header := .heapRC 0, isResetShell := false })) : Except ErrorKind Heap) = .error err ∧
        ((match heapS[aS]? with
         | none => .error .doubleFree
         | some c =>
           if !c.alive then .error .doubleFree
           else if c.header != HeaderKind.heapRC 1 then .error .aliasedMutation
           else if cellNeedsZeroize c then .error .unwipedSecret
           else .ok (heapS.set aS { c with alive := false, header := .heapRC 0, isResetShell := false })) : Except ErrorKind Heap) = .error err) ∨
      (∃ heapH' heapS',
        ((match heapH[aH]? with
         | none => .error .doubleFree
         | some c =>
           if !c.alive then .error .doubleFree
           else if c.header != HeaderKind.heapRC 1 then .error .aliasedMutation
           else if cellNeedsZeroize c then .error .unwipedSecret
           else .ok (heapH.set aH { c with alive := false, header := .heapRC 0, isResetShell := false })) : Except ErrorKind Heap) = .ok heapH' ∧
        ((match heapS[aS]? with
         | none => .error .doubleFree
         | some c =>
           if !c.alive then .error .doubleFree
           else if c.header != HeaderKind.heapRC 1 then .error .aliasedMutation
           else if cellNeedsZeroize c then .error .unwipedSecret
           else .ok (heapS.set aS { c with alive := false, header := .heapRC 0, isResetShell := false })) : Except ErrorKind Heap) = .ok heapS' ∧
        HeapStackSim πHeap allProm heapH' heapS' framesS) := by
    intro aH aS hπ
    obtain ⟨cH, cS, gH, gS, hrel⟩ := hheap.hheap aH aS hπ
    rw [gH, gS]; dsimp only []
    have hc1 : (!cS.alive) = (!cH.alive) := by rw [hrel.halive]
    rw [hc1]
    by_cases h1 : (!cH.alive) = true
    · simp only [h1, ↓reduceIte]; exact Or.inl ⟨.doubleFree, rfl, rfl⟩
    simp only [Bool.eq_false_iff.mpr h1, Bool.false_eq_true, ↓reduceIte]
    have hc2 : (cS.header != .heapRC 1) = (cH.header != .heapRC 1) := by rw [hrel.hheader]
    rw [hc2]
    by_cases h2 : (cH.header != .heapRC 1) = true
    · simp only [h2, ↓reduceIte]; exact Or.inl ⟨.aliasedMutation, rfl, rfl⟩
    simp only [Bool.eq_false_iff.mpr h2, Bool.false_eq_true, ↓reduceIte]
    rw [cellNeedsZeroize_congr hrel.hsecret hrel.hbytes]
    by_cases h3 : cellNeedsZeroize cH = true
    · simp only [h3, ↓reduceIte]; exact Or.inl ⟨.unwipedSecret, rfl, rfl⟩
    simp only [Bool.eq_false_iff.mpr h3, Bool.false_eq_true, ↓reduceIte]
    have hrel' : HeapCellRel πHeap
        { cH with alive := false, header := .heapRC 0, isResetShell := false }
        { cS with alive := false, header := .heapRC 0, isResetShell := false } :=
      ⟨rfl, rfl, hrel.hkind, hrel.htag, (fun h => by cases h), hrel.hbytes, hrel.hsecret, rfl⟩
    exact Or.inr ⟨_, _, rfl, rfl, heapStackSim_set_heap hheap hπ hrel'⟩
  cases oH <;> cases oS
  · exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
  · cases hopt
  · cases hopt
  · rename_i vH vS
    dsimp only []
    cases vH with
    | scalar _ | erased | uninit =>
      cases vS <;> try (cases hopt; done)
      all_goals exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
    | resetTok aH =>
      cases vS with
      | resetTok aS => exact finishAddr hopt
      | _ => cases hopt
    | ptr l1 =>
      cases l1 with
      | stack _ _ => cases vS <;> cases hopt
      | heap aH =>
        cases vS with
        | ptr l2 =>
          cases l2 with
          | stack _ _ => cases hopt
          | heap aS => exact finishAddr hopt
        | _ => cases hopt

theorem execWipeFree_sim {πHeap : Nat → Option Nat} {allProm : List LivePromEntry}
    {heapH heapS : Heap} {framesS : StackFrames}
    (hheap : HeapStackSim πHeap allProm heapH heapS framesS)
    {oH oS : Option Val} (hopt : OptValHeapRel πHeap oH oS) :
    (∃ err,
      (match oH with | some v => execWipeFree heapH v | none => .error .useAfterFree) = .error err ∧
      (match oS with | some v => execWipeFree heapS v | none => .error .useAfterFree) = .error err) ∨
    (∃ heapH' heapS',
      (match oH with | some v => execWipeFree heapH v | none => .error .useAfterFree) = .ok heapH' ∧
      (match oS with | some v => execWipeFree heapS v | none => .error .useAfterFree) = .ok heapS' ∧
      HeapStackSim πHeap allProm heapH' heapS' framesS) := by
  cases oH <;> cases oS
  · exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
  · cases hopt
  · cases hopt
  · rename_i vH vS
    dsimp only []
    cases vH with
    | scalar _ | erased | uninit | resetTok _ =>
      cases vS <;> try (cases hopt; done)
      all_goals exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
    | ptr l1 =>
      cases l1 with
      | stack _ _ => cases vS <;> cases hopt
      | heap aH =>
        cases vS with
        | ptr l2 =>
          cases l2 with
          | stack _ _ => cases hopt
          | heap aS =>
            obtain ⟨cH, cS, gH, gS, hrel⟩ := hheap.hheap aH aS hopt
            unfold execWipeFree; dsimp only []
            rw [gH, gS]; dsimp only []
            have hc1 : (!cS.alive) = (!cH.alive) := by rw [hrel.halive]
            rw [hc1]
            by_cases h1 : (!cH.alive) = true
            · simp only [h1, ↓reduceIte]; exact Or.inl ⟨.doubleFree, rfl, rfl⟩
            simp only [Bool.eq_false_iff.mpr h1, Bool.false_eq_true, ↓reduceIte]
            have halH : cH.alive = true := by cases hca : cH.alive <;> simp_all
            have hc2 : (cS.header != .heapRC 1) = (cH.header != .heapRC 1) := by rw [hrel.hheader]
            rw [hc2]
            by_cases h2 : (cH.header != .heapRC 1) = true
            · simp only [h2, ↓reduceIte]; exact Or.inl ⟨.aliasedMutation, rfl, rfl⟩
            simp only [Bool.eq_false_iff.mpr h2, Bool.false_eq_true, ↓reduceIte]
            rw [hrel.hshell]
            by_cases h3 : cH.isResetShell = true
            · simp only [h3, ↓reduceIte]; exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
            have hrsH : cH.isResetShell = false := Bool.eq_false_iff.mpr h3
            simp only [hrsH, Bool.false_eq_true, ↓reduceIte]
            have hfrel := hrel.hfields halH hrsH
            let wipedH : ObjCell := {
              cH with
              alive := false
              header := .heapRC 0
              fields := List.replicate cH.fields.length .erased
              bytes := List.replicate cH.bytes.length 0
              isResetShell := false
            }
            let wipedS : ObjCell := {
              cS with
              alive := false
              header := .heapRC 0
              fields := List.replicate cS.fields.length .erased
              bytes := List.replicate cS.bytes.length 0
              isResetShell := false
            }
            have hrelW : HeapCellRel πHeap wipedH wipedS :=
              ⟨rfl, rfl, hrel.hkind, hrel.htag, (fun h => by cases h),
               by dsimp only [wipedH, wipedS]; rw [hrel.hbytes], hrel.hsecret, rfl⟩
            let hWH := heapH.set aH wipedH
            let hWS := heapS.set aS wipedS
            have hsimW : HeapStackSim πHeap allProm hWH hWS framesS :=
              heapStackSim_set_heap hheap hopt hrelW
            exact decFieldVals_sim hsimW hfrel
              (countAlive_le_length hWH) (countAlive_le_length hWS)
        | _ => cases hopt

/-- Helper advancing `PromFrameInv` onto a continuation `k` when neither `liveEntries` nor `jpEnv` changed. -/
theorem promFrameInv_step_cont {layouts : LayoutEnv} {progH : Prog} {topFid : Nat}
    {promoted : VarSet} {liveEntries : List LivePromEntry}
    {jpEnvH jpEnvS : JpEnv} {k : Code}
    (hndL : ListNodup (liveEntries.map (·.var)))
    (hliveProps : ∀ e ∈ liveEntries, e.fidS = topFid ∧ varSetMem e.var promoted = true)
    (hbr :
      (promoted = [] ∧ liveEntries = [] ∧ jpEnvS = jpEnvH ∧
        noRawStackOpsCode k = true ∧
        (∀ j c, jpLookup jpEnvH j = some c → noRawStackOpsCode c.body = true)) ∨
      (∃ selfName jpLive,
        checkPromotedCode progH selfName layouts promoted jpLive (liveEntries.map (·.var)) k = true ∧
        JpLiveInv progH selfName layouts promoted jpEnvH jpEnvS jpLive ∧
        PromNoDecInv jpEnvH jpLive liveEntries k)) :
    PromFrameInv layouts progH topFid promoted liveEntries jpEnvH jpEnvS k (lowerCodeToStack promoted k) :=
  ⟨rfl, hndL, hliveProps, hbr⟩

/-- Main non-elided lockstep bisimulation step (`isElidedDel promoted sH.code = false`):
    1 transition of `(progH, sH)` matches 1 transition of `(lowerProgToStack layouts progH allowRecursive, sS)`
    in exact lockstep (`.stuck e` ↔ `.stuck e`, `.halted` ↔ `.halted` with `ValHeapRel`,
    `.next` ↔ `.next` preserving `MachineStackSim`). -/
theorem lockstep_nonElided {layouts : LayoutEnv} {progH : Prog}
    {allowRecursive : String → Bool} {sH sS : MachineState}
    (hrawP : noRawStackOpsProg progH = true)
    (hnextEq : sS.nextFrameId = sH.nextFrameId)
    {πHeap : Nat → Option Nat}
    {topH topS : StackFrame} {remH remS : StackFrames}
    {outerProm : List LivePromEntry}
    {promoted : VarSet} {liveEntries borrowedEntries : List LivePromEntry}
    (hfrH : sH.stackFrames = topH :: remH)
    (hfrS : sS.stackFrames = topS :: remS)
    (hfidEq : topH.frameId = topS.frameId)
    (htopEmpty : topH.slots = [])
    (hfidLt : topS.frameId < sS.nextFrameId)
    (hheap : HeapStackSim πHeap (liveEntries ++ outerProm) sH.heap sS.heap sS.stackFrames)
    (henv : EnvStackRel πHeap promoted liveEntries borrowedEntries sH.env sS.env)
    (hprom : PromFrameInv layouts progH topS.frameId promoted liveEntries sH.jpEnv sS.jpEnv sH.code sS.code)
    (hbor : BorrowFrameInv progH outerProm promoted borrowedEntries sH.jpEnv sH.code)
    (hcs : CallStackSim layouts progH πHeap outerProm remH remS sH.callStack sS.callStack topS.frameId)
    (hnotEl : isElidedDel promoted sH.code = false) :
    let progS := lowerProgToStack layouts progH allowRecursive
    (∃ err, step progH sH = .stuck err ∧ step progS sS = .stuck err) ∨
    (∃ vH vS hH hS πOut allPromOut framesOut,
      step progH sH = .halted vH hH ∧ step progS sS = .halted vS hS ∧
      ValHeapRel πOut vH vS ∧ HeapStackSim πOut allPromOut hH hS framesOut) ∨
    (∃ sH' sS',
      step progH sH = .next sH' ∧ step progS sS = .next sS' ∧
      MachineStackSim layouts progH sH' sS') := by
  intro progS
  rcases hprom with ⟨hcodeS, hndL, hliveProps, hpromCases⟩
  have hlive_sub : ∀ e ∈ liveEntries, varSetMem e.var promoted = true :=
    fun e he => (hliveProps e he).2
  have hbor_outer : ∀ b ∈ borrowedEntries, ∃ xOrig, { b with var := xOrig } ∈ outerProm :=
    fun b hb => (hbor.2.2 b hb).1
  have hheapS : HeapStackSim πHeap (liveEntries ++ outerProm) sH.heap sS.heap (topS :: remS) := by
    rw [← hfrS]; exact hheap
  cases hcH : sH.code with
  | unreach =>
    rw [hcH] at hcodeS
    have hsH : step progH sH = .halted .erased sH.heap := by unfold step; rw [hcH]
    have hsS : step progS sS = .halted .erased sS.heap := by unfold step; rw [hcodeS]; rfl
    exact Or.inr (Or.inl ⟨.erased, .erased, sH.heap, sS.heap, πHeap,
      liveEntries ++ outerProm, sS.stackFrames, hsH, hsS, trivial, hheap⟩)
  | wipeStack x k =>
    rcases hpromCases with ⟨_, _, _, hrawC, _⟩ | ⟨_, _, hchkP, _⟩
    · rw [hcH] at hrawC; simp [noRawStackOpsCode] at hrawC
    · rw [hcH] at hchkP; simp [checkPromotedCode] at hchkP
  | pushFrame k =>
    rcases hpromCases with ⟨_, _, _, hrawC, _⟩ | ⟨_, _, hchkP, _⟩
    · rw [hcH] at hrawC; simp [noRawStackOpsCode] at hrawC
    · rw [hcH] at hchkP; simp [checkPromotedCode] at hchkP
  | popFrame k =>
    rcases hpromCases with ⟨_, _, _, hrawC, _⟩ | ⟨_, _, hchkP, _⟩
    · rw [hcH] at hrawC; simp [noRawStackOpsCode] at hrawC
    · rw [hcH] at hchkP; simp [checkPromotedCode] at hchkP
  | jp j ps body k =>
    rw [hcH] at hcodeS
    have hlow_eq : lowerCodeToStack promoted (.jp j ps body k) =
        .jp j ps (lowerCodeToStack promoted body) (lowerCodeToStack promoted k) := rfl
    rw [hlow_eq] at hcodeS
    have hsH : step progH sH = .next { sH with jpEnv := jpBind sH.jpEnv j { params := ps, body := body }, code := k } := by
      unfold step; rw [hcH]
    have hsS : step progS sS = .next { sS with jpEnv := jpBind sS.jpEnv j { params := ps, body := lowerCodeToStack promoted body }, code := lowerCodeToStack promoted k } := by
      unfold step; rw [hcodeS]
    have hbor' : BorrowFrameInv progH outerProm promoted borrowedEntries
        (jpBind sH.jpEnv j { params := ps, body := body }) k := by
      refine ⟨hbor.1, hbor.2.1, fun b hb => ?_⟩
      obtain ⟨horig, fuelB, hcb, hjpb⟩ := hbor.2.2 b hb
      rw [hcH] at hcb; unfold checkBorrowedCode at hcb
      simp only [Bool.and_eq_true] at hcb
      refine ⟨horig, fuelB, hcb.2, fun j0 c0 hl0 => ?_⟩
      by_cases heq : j0 = j
      · subst heq; rw [jpLookup_bind_eq] at hl0; injection hl0 with ec; subst ec; exact ⟨hcb.1.1, hcb.1.2⟩
      · rw [jpLookup_bind_ne _ _ _ _ heq] at hl0; exact hjpb j0 c0 hl0
    have hprom' : PromFrameInv layouts progH topS.frameId promoted liveEntries
        (jpBind sH.jpEnv j { params := ps, body := body })
        (jpBind sS.jpEnv j { params := ps, body := lowerCodeToStack promoted body })
        k (lowerCodeToStack promoted k) := by
      apply promFrameInv_step_cont hndL hliveProps
      rcases hpromCases with ⟨hpe, hle, hjpe, hrawC, hrawJp⟩ | ⟨selfName, jpLive, hchkP, hjpinv, hnodec⟩
      · subst hpe; subst hle
        rw [hcH] at hrawC; unfold noRawStackOpsCode at hrawC
        simp only [Bool.and_eq_true] at hrawC
        refine Or.inl ⟨rfl, rfl, by rw [hjpe, lowerCodeToStack_empty], hrawC.2, fun j0 c0 hl0 => ?_⟩
        by_cases heq : j0 = j
        · subst heq; rw [jpLookup_bind_eq] at hl0; injection hl0 with ec; subst ec; exact hrawC.1
        · rw [jpLookup_bind_ne _ _ _ _ heq] at hl0; exact hrawJp j0 c0 hl0
      · rw [hcH] at hchkP; unfold checkPromotedCode at hchkP
        simp only [Bool.and_eq_true] at hchkP
        have hnone : assocGet jpLive j = none := by
          cases hg : assocGet jpLive j with
          | none => rfl
          | some _ => rw [hg] at hchkP; simp at hchkP
        let entryLive := promoted.filter (fun v => codeUsesVarFree v body)
        have hbody_or :
            checkPromotedCode progH selfName layouts promoted jpLive entryLive body = true ∨
            checkPromotedCode progH selfName layouts promoted (assocSet jpLive j entryLive) entryLive body = true := by
          have hb := hchkP.2.1.2
          by_cases hloop : codeJumpsToJp j body = true
          · simp only [hloop, ↓reduceIte] at hb; exact Or.inr hb
          · simp only [Bool.eq_false_iff.mpr hloop, Bool.false_eq_true, ↓reduceIte] at hb; exact Or.inl hb
        have hnodec' : PromNoDecInv (jpBind sH.jpEnv j { params := ps, body := body })
            (assocSet jpLive j entryLive) liveEntries k := by
          intro e he
          rcases hnodec e he with h1 | ⟨h2, h3⟩
          · exact Or.inl h1
          · rw [hcH] at h2; unfold codeHasDecOn at h2
            simp only [Bool.or_eq_false_iff] at h2
            refine Or.inr ⟨h2.2, fun j0 exp0 clos0 hget0 hmem0 hjl0 => ?_⟩
            by_cases heq : j0 = j
            · subst heq
              rw [jpLookup_bind_eq] at hjl0; injection hjl0 with ec; subst ec; exact h2.1
            · rw [assocGet_assocSet_ne jpLive j j0 entryLive heq] at hget0
              rw [jpLookup_bind_ne _ _ _ _ heq] at hjl0
              exact h3 j0 exp0 clos0 hget0 hmem0 hjl0
        exact Or.inr ⟨selfName, assocSet jpLive j entryLive, hchkP.2.2,
          jpLiveInv_jpBind hjpinv hnone hchkP.1.2 hbody_or, hnodec'⟩
    exact Or.inr (Or.inr ⟨_, _, hsH, hsS, hrawP, hnextEq, πHeap, topH, topS, remH, remS,
      outerProm, promoted, liveEntries, borrowedEntries,
      hfrH, hfrS, hfidEq, htopEmpty, hfidLt, hheap, henv, hprom', hbor', hcs⟩)
  | jmp j args =>
    rw [hcH] at hcodeS
    have hlow_eq : lowerCodeToStack promoted (.jmp j args) = .jmp j args := rfl
    rw [hlow_eq] at hcodeS
    have hargs_nb : ∀ b ∈ borrowedEntries, argsNotInSet [b.var] args = true := by
      intro b hb
      obtain ⟨_, _, hcb, _⟩ := hbor.2.2 b hb
      rw [hcH] at hcb; unfold checkBorrowedCode at hcb; exact hcb
    have hargs_np : argsNotInSet promoted args = true := by
      rcases hpromCases with ⟨hpe, _, _, _, _⟩ | ⟨_, _, hchkP, _⟩
      · subst hpe; exact argsNotInSet_empty args
      · rw [hcH] at hchkP; unfold checkPromotedCode at hchkP
        simp only [Bool.and_eq_true] at hchkP; exact hchkP.1
    unfold step; rw [hcH, hcodeS]; dsimp only []
    rcases evalArgsRaw_nonStack_sim henv hlive_sub hargs_np hargs_nb with
      ⟨hnH, hnS⟩ | ⟨vsH, vsS, hevH, hevS, hvs⟩
    · rw [hnH, hnS]
      cases jpLookup sH.jpEnv j <;> cases jpLookup sS.jpEnv j <;> exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
    · rw [hevH, hevS]
      rcases hpromCases with ⟨hpe, hle, hjpe, _, hrawJp⟩ | ⟨selfName, jpLive, hchkP, hjpinv, hnodec⟩
      · subst hpe; subst hle; rw [hjpe]
        cases hjl : jpLookup sH.jpEnv j with
        | none => exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
        | some clos =>
          dsimp only []
          rw [validateLocalVals_heap_sim hheap hvs]
          cases validateLocalVals sH.heap sH.stackFrames vsH with
          | error e0 => exact Or.inl ⟨e0, rfl, rfl⟩
          | ok u0 =>
            cases u0; dsimp only []
            have hps_np : clos.params.all (fun p => !varSetMem p.id []) = true :=
              paramsNotInEmpty clos.params
            have hps_nb : ∀ b ∈ borrowedEntries, clos.params.all (fun p => !varSetMem p.id [b.var]) = true := by
              intro b hb
              obtain ⟨_, _, _, hjpb⟩ := hbor.2.2 b hb
              exact (hjpb j clos hjl).1
            rcases envStackRel_bindParams_nonStack hlive_sub hvs henv hps_np hps_nb with
              ⟨hbnH, hbnS⟩ | ⟨envH', envS', hbsH, hbsS, henv'⟩
            · rw [hbnH, hbnS]; exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
            · rw [hbsH, hbsS]
              have hbor' : BorrowFrameInv progH outerProm [] borrowedEntries sH.jpEnv clos.body := by
                refine ⟨hbor.1, hbor.2.1, fun b hb => ?_⟩
                obtain ⟨horig, fuelB, _, hjpb⟩ := hbor.2.2 b hb
                exact ⟨horig, fuelB, (hjpb j clos hjl).2, hjpb⟩
              have hprom' : PromFrameInv layouts progH topS.frameId [] [] sH.jpEnv sH.jpEnv clos.body clos.body :=
                ⟨(lowerCodeToStack_empty clos.body).symm, hndL, hliveProps,
                  Or.inl ⟨rfl, rfl, rfl, hrawJp j clos hjl, hrawJp⟩⟩
              exact Or.inr (Or.inr ⟨_, _, rfl, rfl, hrawP, hnextEq, πHeap, topH, topS, remH, remS,
                outerProm, [], [], borrowedEntries,
                hfrH, hfrS, hfidEq, htopEmpty, hfidLt, hheap, henv', hprom', hbor', hcs⟩)
      · rw [hcH] at hchkP; unfold checkPromotedCode at hchkP
        simp only [Bool.and_eq_true] at hchkP
        cases hget : assocGet jpLive j with
        | none => rw [hget] at hchkP; cases hchkP.2
        | some exp =>
          rw [hget] at hchkP; dsimp only [] at hchkP
          obtain ⟨jpLiveDecl, closH, hjlH, hjlS, hps_np, hbodyP, hjpinvDecl, hsubDecl⟩ :=
            jpLiveInv_lookup hjpinv hget
          rw [hjlH, hjlS]; dsimp only []
          rw [validateLocalVals_heap_sim hheap hvs]
          cases validateLocalVals sH.heap sH.stackFrames vsH with
          | error e0 => exact Or.inl ⟨e0, rfl, rfl⟩
          | ok u0 =>
            cases u0; dsimp only []
            have hps_nb : ∀ b ∈ borrowedEntries, closH.params.all (fun p => !varSetMem p.id [b.var]) = true := by
              intro b hb
              obtain ⟨_, _, _, hjpb⟩ := hbor.2.2 b hb
              exact (hjpb j closH hjlH).1
            rcases envStackRel_bindParams_nonStack hlive_sub hvs henv hps_np hps_nb with
              ⟨hbnH, hbnS⟩ | ⟨envH', envS', hbsH, hbsS, henv'⟩
            · rw [hbnH, hbnS]; exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
            · rw [hbsH, hbsS]
              have hveq := (varSetEq_iff (liveEntries.map (·.var)) exp).mp hchkP.2
              have hbodyP' : checkPromotedCode progH selfName layouts promoted jpLiveDecl
                  (liveEntries.map (·.var)) closH.body = true :=
                checkPromotedCode_live_ext jpLiveDecl closH.body (fun v => (hveq v).symm) hbodyP
              have hnodec' : PromNoDecInv sH.jpEnv jpLiveDecl liveEntries closH.body := by
                intro e he
                rcases hnodec e he with h1 | ⟨_, h3⟩
                · exact Or.inl h1
                · have hm_exp : varSetMem e.var exp = true := by
                    rw [← hveq e.var]
                    exact List.contains_iff_mem.mpr (List.mem_map.mpr ⟨e, he, rfl⟩)
                  exact Or.inr ⟨h3 j exp closH hget hm_exp hjlH,
                    fun j0 e0 c0 hg0 hm0 hjl0 => h3 j0 e0 c0 (hsubDecl j0 e0 hg0) hm0 hjl0⟩
              have hprom' : PromFrameInv layouts progH topS.frameId promoted liveEntries
                  sH.jpEnv sS.jpEnv closH.body (lowerCodeToStack promoted closH.body) :=
                ⟨rfl, hndL, hliveProps, Or.inr ⟨selfName, jpLiveDecl, hbodyP', hjpinvDecl, hnodec'⟩⟩
              have hbor' : BorrowFrameInv progH outerProm promoted borrowedEntries sH.jpEnv closH.body := by
                refine ⟨hbor.1, hbor.2.1, fun b hb => ?_⟩
                obtain ⟨horig, fuelB, _, hjpb⟩ := hbor.2.2 b hb
                exact ⟨horig, fuelB, (hjpb j closH hjlH).2, hjpb⟩
              exact Or.inr (Or.inr ⟨_, _, rfl, rfl, hrawP, hnextEq, πHeap, topH, topS, remH, remS,
                outerProm, promoted, liveEntries, borrowedEntries,
                hfrH, hfrS, hfidEq, htopEmpty, hfidLt, hheap, henv', hprom', hbor', hcs⟩)
  | cases discr alts def? =>
    rw [hcH] at hcodeS
    have hlow_eq : lowerCodeToStack promoted (.cases discr alts def?) =
        .cases discr (lowerAltsToStack promoted alts) (lowerOptToStack promoted def?) := rfl
    rw [hlow_eq] at hcodeS
    have hdiscr_ok : (!varSetMem discr promoted || varSetMem discr (liveEntries.map (·.var))) = true := by
      rcases hpromCases with ⟨hpe, _, _, _, _⟩ | ⟨_, _, hchkP, _⟩
      · subst hpe; rfl
      · rw [hcH] at hchkP; unfold checkPromotedCode at hchkP
        simp only [Bool.and_eq_true] at hchkP; exact hchkP.1.1
    unfold step; rw [hcH, hcodeS]; dsimp only []
    have finishTag : ∀ (tag : Nat),
        (∃ err,
          (match selectCaseAlt tag alts def? with
           | some branch => StepOutcome.next { sH with code := branch }
           | none => .stuck .useAfterFree) = .stuck err ∧
          (match selectCaseAlt tag (lowerAltsToStack promoted alts) (lowerOptToStack promoted def?) with
           | some branch => StepOutcome.next { sS with code := branch }
           | none => .stuck .useAfterFree) = .stuck err) ∨
        (∃ sH' sS',
          (match selectCaseAlt tag alts def? with
           | some branch => StepOutcome.next { sH with code := branch }
           | none => .stuck .useAfterFree) = .next sH' ∧
          (match selectCaseAlt tag (lowerAltsToStack promoted alts) (lowerOptToStack promoted def?) with
           | some branch => StepOutcome.next { sS with code := branch }
           | none => .stuck .useAfterFree) = .next sS' ∧
          MachineStackSim layouts progH sH' sS') := by
      intro tag
      rw [selectCaseAlt_lower promoted tag alts def?]
      cases hsel : selectCaseAlt tag alts def? with
      | none => exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
      | some branch =>
        dsimp only [Option.map]
        have hbor' : BorrowFrameInv progH outerProm promoted borrowedEntries sH.jpEnv branch := by
          refine ⟨hbor.1, hbor.2.1, fun b hb => ?_⟩
          obtain ⟨horig, fuelB, hcb, hjpb⟩ := hbor.2.2 b hb
          rw [hcH] at hcb; unfold checkBorrowedCode at hcb
          simp only [Bool.and_eq_true] at hcb
          exact ⟨horig, fuelB, selectCaseAlt_borrowed tag hsel hcb.1 hcb.2, hjpb⟩
        have hprom' : PromFrameInv layouts progH topS.frameId promoted liveEntries
            sH.jpEnv sS.jpEnv branch (lowerCodeToStack promoted branch) := by
          apply promFrameInv_step_cont hndL hliveProps
          rcases hpromCases with ⟨hpe, hle, hjpe, hrawC, hrawJp⟩ | ⟨selfName, jpLive, hchkP, hjpinv, hnodec⟩
          · subst hpe; subst hle
            rw [hcH] at hrawC; unfold noRawStackOpsCode at hrawC
            simp only [Bool.and_eq_true] at hrawC
            exact Or.inl ⟨rfl, rfl, hjpe, selectCaseAlt_noRaw tag hsel hrawC.1 hrawC.2, hrawJp⟩
          · rw [hcH] at hchkP; unfold checkPromotedCode at hchkP
            simp only [Bool.and_eq_true] at hchkP
            have hnodec' : PromNoDecInv sH.jpEnv jpLive liveEntries branch := by
              intro e he
              rcases hnodec e he with h1 | ⟨h2, h3⟩
              · exact Or.inl h1
              · rw [hcH] at h2; unfold codeHasDecOn at h2
                simp only [Bool.or_eq_false_iff] at h2
                exact Or.inr ⟨selectCaseAlt_noDec tag hsel h2.1 h2.2, h3⟩
            exact Or.inr ⟨selfName, jpLive, selectCaseAlt_promoted tag hsel hchkP.1.2 hchkP.2, hjpinv, hnodec'⟩
        exact Or.inr ⟨_, _, rfl, rfl, hrawP, hnextEq, πHeap, topH, topS, remH, remS,
          outerProm, promoted, liveEntries, borrowedEntries,
          hfrH, hfrS, hfidEq, htopEmpty, hfidLt, hheap, henv, hprom', hbor', hcs⟩
    rcases readLiveCell_env_sim (framesH := sH.stackFrames) hheap henv hlive_sub hbor_outer hdiscr_ok with
      ⟨hnH, hnS⟩ | ⟨n, hscH, hscS⟩ | ⟨vH, vS, err, hvH, hvS, hnsH, hnsS, hrH, hrS⟩ |
      ⟨vH, vS, cH, cS, hvH, hvS, _, _, hrH, hrS, htag, _, _⟩
    · rw [hnH, hnS]; exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
    · rw [hscH, hscS]; dsimp only [extractTag]
      rcases finishTag n with h1 | h2
      · exact Or.inl h1
      · exact Or.inr (Or.inr h2)
    · rw [hvH, hvS]; dsimp only []
      have hexH : extractTag sH.heap sH.stackFrames vH = .error err := by
        cases vH with
        | scalar m => exfalso; exact hnsH m rfl
        | ptr _ => unfold extractTag; rw [hrH]; rfl
        | resetTok _ | uninit | erased =>
          simp [readLiveCell] at hrH; subst hrH; rfl
      have hexS : extractTag sS.heap sS.stackFrames vS = .error err := by
        cases vS with
        | scalar m => exfalso; exact hnsS m rfl
        | ptr _ => unfold extractTag; rw [hrS]; rfl
        | resetTok _ | uninit | erased =>
          simp [readLiveCell] at hrS; subst hrS; rfl
      rw [hexH, hexS]; exact Or.inl ⟨err, rfl, rfl⟩
    · rw [hvH, hvS]; dsimp only []
      have hexH : extractTag sH.heap sH.stackFrames vH = .ok cH.tag := by
        cases vH with
        | ptr _ => unfold extractTag; rw [hrH]; rfl
        | _ => simp [readLiveCell] at hrH
      have hexS : extractTag sS.heap sS.stackFrames vS = .ok cH.tag := by
        cases vS with
        | ptr _ => unfold extractTag; dsimp only [Bind.bind, Except.bind]; rw [hrS]; dsimp only []; rw [htag]
        | _ => simp [readLiveCell] at hrS
      rw [hexH, hexS]; dsimp only []
      rcases finishTag cH.tag with h1 | h2
      · exact Or.inl h1
      · exact Or.inr (Or.inr h2)
  | ret x =>
    rw [hcH] at hcodeS
    have hlow_eq : lowerCodeToStack promoted (.ret x) = .ret x := rfl
    rw [hlow_eq] at hcodeS
    have ⟨hlive_nil, hxp⟩ : liveEntries = [] ∧ varSetMem x promoted = false := by
      rcases hpromCases with ⟨hpe, hle, _, _, _⟩ | ⟨_, _, hchkP, _⟩
      · subst hpe; exact ⟨hle, rfl⟩
      · rw [hcH] at hchkP; unfold checkPromotedCode at hchkP
        simp only [Bool.and_eq_true, Bool.not_eq_true'] at hchkP
        refine ⟨?_, hchkP.2⟩
        cases hl : liveEntries with
        | nil => rfl
        | cons _ _ => rw [hl] at hchkP; simp [List.isEmpty] at hchkP
    have hxb : findPromByVar borrowedEntries x = none := by
      apply findPromByVar_none_of_all_ne
      intro b hb
      obtain ⟨_, _, hcb, _⟩ := hbor.2.2 b hb
      rw [hcH] at hcb; unfold checkBorrowedCode at hcb
      intro heq; subst heq; simp [varSetMem] at hcb
    have hopt := envStackRel_lookup_nonStack henv hlive_sub hxp hxb
    unfold step; rw [hcH, hcodeS]; dsimp only []
    cases gxH : envLookup sH.env x <;> cases gxS : envLookup sS.env x
    · exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
    · rw [gxH, gxS] at hopt; cases hopt
    · rw [gxH, gxS] at hopt; cases hopt
    · rename_i retValH retValS
      rw [gxH, gxS] at hopt; dsimp only []
      have hwipedH : checkFrameWiped topH = true :=
        checkFrameWiped_of_noSecret topH (fun c hci => by rw [htopEmpty] at hci; cases hci)
      have hwipedS : checkFrameWiped topS = true :=
        checkFrameWiped_of_noSecret topS (hheapS.hframes_noSec topS (List.Mem.head _))
      generalize hcsH_eq : sH.callStack = csH at hcs ⊢
      generalize hcsS_eq : sS.callStack = csS at hcs ⊢
      cases hcs with
      | nil _ =>
        rw [hfrH, hfrS]
        have hpopH : popFramesTo [topH] 0 = .ok [] := by
          unfold popFramesTo; simp [hwipedH, popFramesTo]
        have hpopS : popFramesTo [topS] 0 = .ok [] := by
          unfold popFramesTo; simp [hwipedS, popFramesTo]
        dsimp only []
        rw [hpopH, hpopS]; dsimp only []
        rw [validateReturnVal_heap_sim hheap hopt]
        cases validateReturnVal sH.heap [] retValH with
        | error e0 => exact Or.inl ⟨e0, rfl, rfl⟩
        | ok u0 =>
          cases u0
          subst hlive_nil
          have hheap_end : HeapStackSim πHeap [] sH.heap sS.heap [] :=
            heapStackSim_pop_top hheapS (fun _ h => by cases h)
          exact Or.inr (Or.inl ⟨retValH, retValS, sH.heap, sS.heap, πHeap, [], [],
            rfl, rfl, hopt, hheap_end⟩)
      | @cons outerProm0 topCallerH topCallerS remH0 remS0 csRestH csRestS contH contS
          promotedC liveEntriesC borrowedEntriesC _
          hfidC htopEC hltC hdH hdS hrvC hrpC hrbC henvC hpromC hborC hcs0 =>
        rw [hfrH, hfrS]; dsimp only []
        have hpopH : popFramesTo (topH :: topCallerH :: remH0) contH.callerFrameDepth =
            .ok (topCallerH :: remH0) := by
          rw [hdH]
          unfold popFramesTo
          have hle1 : ¬((topH :: topCallerH :: remH0).length ≤ (topCallerH :: remH0).length) := by
            simp
          simp only [hle1, ↓reduceIte, hwipedH, Bool.not_true, Bool.false_eq_true]
          unfold popFramesTo
          simp
        have hpopS : popFramesTo (topS :: topCallerS :: remS0) contS.callerFrameDepth =
            .ok (topCallerS :: remS0) := by
          rw [hdS]
          unfold popFramesTo
          have hle1 : ¬((topS :: topCallerS :: remS0).length ≤ (topCallerS :: remS0).length) := by
            simp
          simp only [hle1, ↓reduceIte, hwipedS, Bool.not_true, Bool.false_eq_true]
          unfold popFramesTo
          simp
        rw [hpopH, hpopS]; dsimp only []
        rw [validateReturnVal_heap_sim hheap hopt]
        cases validateReturnVal sH.heap (topCallerH :: remH0) retValH with
        | error e0 => exact Or.inl ⟨e0, rfl, rfl⟩
        | ok u0 =>
          cases u0; dsimp only []
          subst hlive_nil
          have houter_lt : ∀ d ∈ (liveEntriesC ++ outerProm0), d.fidS < topS.frameId :=
            callStackSim_outerProm_fid_lt (.cons hfidC htopEC hltC hdH hdS hrvC hrpC hrbC henvC hpromC hborC hcs0)
          have hheap_caller : HeapStackSim πHeap (liveEntriesC ++ outerProm0)
              sH.heap sS.heap (topCallerS :: remS0) :=
            heapStackSim_pop_top hheapS houter_lt
          have hliveC_sub : ∀ e ∈ liveEntriesC, varSetMem e.var promotedC = true :=
            fun e he => (hpromC.2.2.1 e he).2
          rw [hrvC]
          have henv_caller := envStackRel_bind_nonStack henvC hliveC_sub hrpC hrbC hopt
          have hlt_next : topCallerS.frameId < sS.nextFrameId := Nat.lt_trans hltC hfidLt
          exact Or.inr (Or.inr ⟨_, _, rfl, rfl, hrawP, hnextEq, πHeap,
            topCallerH, topCallerS, remH0, remS0, outerProm0,
            promotedC, liveEntriesC, borrowedEntriesC,
            rfl, rfl, hfidC, htopEC, hlt_next, hheap_caller, henv_caller, hpromC, hborC, hcs0⟩)
  | oset x slot y k =>
    rw [hcH] at hcodeS
    have hlow_eq : lowerCodeToStack promoted (.oset x slot y k) = .oset x slot y (lowerCodeToStack promoted k) := rfl
    rw [hlow_eq] at hcodeS
    have ⟨hx_ok, hy_np, hprom_k⟩ :
        (!varSetMem x promoted || varSetMem x (liveEntries.map (·.var))) = true ∧
        argNotInSet promoted y = true ∧
        PromFrameInv layouts progH topS.frameId promoted liveEntries sH.jpEnv sS.jpEnv k (lowerCodeToStack promoted k) := by
      rcases hpromCases with ⟨hpe, hle, hjpe, hrawC, hrawJp⟩ | ⟨selfName, jpLive, hchkP, hjpinv, hnodec⟩
      · subst hpe; subst hle
        rw [hcH] at hrawC; unfold noRawStackOpsCode at hrawC
        exact ⟨rfl, (by cases y <;> rfl),
          promFrameInv_step_cont hndL hliveProps (Or.inl ⟨rfl, rfl, hjpe, hrawC, hrawJp⟩)⟩
      · rw [hcH] at hchkP; unfold checkPromotedCode at hchkP
        simp only [Bool.and_eq_true] at hchkP
        have hnodec' : PromNoDecInv sH.jpEnv jpLive liveEntries k := by
          intro e he; rcases hnodec e he with h1 | ⟨h2, h3⟩
          · exact Or.inl h1
          · rw [hcH] at h2; unfold codeHasDecOn at h2; exact Or.inr ⟨h2, h3⟩
        exact ⟨hchkP.1.1, hchkP.1.2,
          promFrameInv_step_cont hndL hliveProps (Or.inr ⟨selfName, jpLive, hchkP.2, hjpinv, hnodec'⟩)⟩
    have hxb : findPromByVar borrowedEntries x = none := by
      apply findPromByVar_none_of_all_ne; intro b hb
      obtain ⟨_, _, hcb, _⟩ := hbor.2.2 b hb
      rw [hcH] at hcb; unfold checkBorrowedCode at hcb
      simp only [Bool.and_eq_true] at hcb
      intro heq; subst heq; simp [varSetMem] at hcb
    have hy_nb : ∀ b ∈ borrowedEntries, argNotInSet [b.var] y = true := by
      intro b hb
      obtain ⟨_, _, hcb, _⟩ := hbor.2.2 b hb
      rw [hcH] at hcb; unfold checkBorrowedCode at hcb
      simp only [Bool.and_eq_true] at hcb; exact hcb.1.2
    have hbor_k : BorrowFrameInv progH outerProm promoted borrowedEntries sH.jpEnv k := by
      refine ⟨hbor.1, hbor.2.1, fun b hb => ?_⟩
      obtain ⟨horig, fuelB, hcb, hjpb⟩ := hbor.2.2 b hb
      rw [hcH] at hcb; unfold checkBorrowedCode at hcb
      simp only [Bool.and_eq_true] at hcb
      exact ⟨horig, fuelB, hcb.2, hjpb⟩
    unfold step; rw [hcH, hcodeS, hfrS]; dsimp only []
    rcases execOset_sim (framesH := sH.stackFrames) hheapS henv hliveProps slot hx_ok hxb hy_np hy_nb with
      ⟨_, hf⟩ | ⟨err, heH, heS⟩ | ⟨heapH', heapS', topS', hoH, hoS, hfid_top', hheap'⟩
    · cases hf
    · refine Or.inl ⟨err, ?_, ?_⟩
      · cases g1 : envLookup sH.env x <;> cases g2 : evalArgRaw sH.env y <;>
          rw [g1, g2] at heH <;> dsimp only [] at heH ⊢
        · injection heH with e; rw [← e]
        · injection heH with e; rw [← e]
        · injection heH with e; rw [← e]
        · rw [heH]
      · cases g1 : envLookup sS.env x <;> cases g2 : evalArgRaw sS.env y <;>
          rw [g1, g2] at heS <;> dsimp only [] at heS ⊢
        · injection heS with e; rw [← e]
        · injection heS with e; rw [← e]
        · injection heS with e; rw [← e]
        · rw [heS]
    · have hsH_eq :
          (match envLookup sH.env x, evalArgRaw sH.env y with
           | some target, some yVal =>
             match execOset sH.heap sH.stackFrames target slot yVal with
             | .ok (heap', frames') => StepOutcome.next { sH with heap := heap', stackFrames := frames', code := k }
             | .error e => .stuck e
           | _, _ => .stuck .useAfterFree) =
          .next { sH with heap := heapH', stackFrames := sH.stackFrames, code := k } := by
        cases g1 : envLookup sH.env x <;> cases g2 : evalArgRaw sH.env y <;>
          rw [g1, g2] at hoH <;> dsimp only [] at hoH ⊢
        · cases hoH
        · cases hoH
        · cases hoH
        · rw [hoH]
      have hsS_eq :
          (match envLookup sS.env x, evalArgRaw sS.env y with
           | some target, some yVal =>
             match execOset sS.heap (topS :: remS) target slot yVal with
             | .ok (heap', frames') => StepOutcome.next { sS with heap := heap', stackFrames := frames', code := lowerCodeToStack promoted k }
             | .error e => .stuck e
           | _, _ => .stuck .useAfterFree) =
          .next { sS with heap := heapS', stackFrames := topS' :: remS, code := lowerCodeToStack promoted k } := by
        cases g1 : envLookup sS.env x <;> cases g2 : evalArgRaw sS.env y <;>
          rw [g1, g2] at hoS <;> dsimp only [] at hoS ⊢
        · cases hoS
        · cases hoS
        · cases hoS
        · rw [hoS]
      have hprom_k' : PromFrameInv layouts progH topS'.frameId promoted liveEntries sH.jpEnv sS.jpEnv k (lowerCodeToStack promoted k) := by
        rw [hfid_top']; exact hprom_k
      have hcs' : CallStackSim layouts progH πHeap outerProm remH remS sH.callStack sS.callStack topS'.frameId := by
        rw [hfid_top']; exact hcs
      exact Or.inr (Or.inr ⟨_, _, hsH_eq, hsS_eq, hrawP, hnextEq, πHeap, topH, topS', remH, remS,
        outerProm, promoted, liveEntries, borrowedEntries,
        hfrH, rfl, hfidEq.trans hfid_top'.symm, htopEmpty, by rw [hfid_top']; exact hfidLt,
        hheap', henv, hprom_k', hbor_k, hcs'⟩)
  | sset x byteIdx y k =>
    rw [hcH] at hcodeS
    have hlow_eq : lowerCodeToStack promoted (.sset x byteIdx y k) = .sset x byteIdx y (lowerCodeToStack promoted k) := rfl
    rw [hlow_eq] at hcodeS
    have ⟨hx_ok, hyp, hprom_k⟩ :
        (!varSetMem x promoted || varSetMem x (liveEntries.map (·.var))) = true ∧
        varSetMem y promoted = false ∧
        PromFrameInv layouts progH topS.frameId promoted liveEntries sH.jpEnv sS.jpEnv k (lowerCodeToStack promoted k) := by
      rcases hpromCases with ⟨hpe, hle, hjpe, hrawC, hrawJp⟩ | ⟨selfName, jpLive, hchkP, hjpinv, hnodec⟩
      · subst hpe; subst hle
        rw [hcH] at hrawC; unfold noRawStackOpsCode at hrawC
        exact ⟨rfl, rfl, promFrameInv_step_cont hndL hliveProps (Or.inl ⟨rfl, rfl, hjpe, hrawC, hrawJp⟩)⟩
      · rw [hcH] at hchkP; unfold checkPromotedCode at hchkP
        simp only [Bool.and_eq_true, Bool.not_eq_true'] at hchkP
        have hnodec' : PromNoDecInv sH.jpEnv jpLive liveEntries k := by
          intro e he; rcases hnodec e he with h1 | ⟨h2, h3⟩
          · exact Or.inl h1
          · rw [hcH] at h2; unfold codeHasDecOn at h2; exact Or.inr ⟨h2, h3⟩
        exact ⟨hchkP.1.1, hchkP.1.2,
          promFrameInv_step_cont hndL hliveProps (Or.inr ⟨selfName, jpLive, hchkP.2, hjpinv, hnodec'⟩)⟩
    have hxb : findPromByVar borrowedEntries x = none := by
      apply findPromByVar_none_of_all_ne; intro b hb
      obtain ⟨_, _, hcb, _⟩ := hbor.2.2 b hb
      rw [hcH] at hcb; unfold checkBorrowedCode at hcb
      simp only [Bool.and_eq_true] at hcb
      intro heq; subst heq; simp [varSetMem] at hcb
    have hyb : findPromByVar borrowedEntries y = none := by
      apply findPromByVar_none_of_all_ne; intro b hb
      obtain ⟨_, _, hcb, _⟩ := hbor.2.2 b hb
      rw [hcH] at hcb; unfold checkBorrowedCode at hcb
      simp only [Bool.and_eq_true] at hcb
      intro heq; subst heq; simp [varSetMem] at hcb
    have hbor_k : BorrowFrameInv progH outerProm promoted borrowedEntries sH.jpEnv k := by
      refine ⟨hbor.1, hbor.2.1, fun b hb => ?_⟩
      obtain ⟨horig, fuelB, hcb, hjpb⟩ := hbor.2.2 b hb
      rw [hcH] at hcb; unfold checkBorrowedCode at hcb
      simp only [Bool.and_eq_true] at hcb
      exact ⟨horig, fuelB, hcb.2, hjpb⟩
    unfold step; rw [hcH, hcodeS, hfrS]; dsimp only []
    rcases execSset_sim (framesH := sH.stackFrames) hheapS henv hliveProps byteIdx hx_ok hxb hyp hyb with
      ⟨err, heH, heS⟩ | ⟨heapH', heapS', topS', hoH, hoS, hfid_top', hheap'⟩
    · refine Or.inl ⟨err, ?_, ?_⟩
      · cases g1 : envLookup sH.env x <;> cases g2 : envLookup sH.env y <;>
          rw [g1, g2] at heH <;> dsimp only [] at heH ⊢
        · injection heH with e; rw [← e]
        · injection heH with e; rw [← e]
        · injection heH with e; rw [← e]
        · rw [heH]
      · cases g1 : envLookup sS.env x <;> cases g2 : envLookup sS.env y <;>
          rw [g1, g2] at heS <;> dsimp only [] at heS ⊢
        · injection heS with e; rw [← e]
        · injection heS with e; rw [← e]
        · injection heS with e; rw [← e]
        · rw [heS]
    · have hsH_eq :
          (match envLookup sH.env x, envLookup sH.env y with
           | some target, some yVal =>
             match execSset sH.heap sH.stackFrames target byteIdx yVal with
             | .ok (heap', frames') => StepOutcome.next { sH with heap := heap', stackFrames := frames', code := k }
             | .error e => .stuck e
           | _, _ => .stuck .useAfterFree) =
          .next { sH with heap := heapH', stackFrames := sH.stackFrames, code := k } := by
        cases g1 : envLookup sH.env x <;> cases g2 : envLookup sH.env y <;>
          rw [g1, g2] at hoH <;> dsimp only [] at hoH ⊢
        · cases hoH
        · cases hoH
        · cases hoH
        · rw [hoH]
      have hsS_eq :
          (match envLookup sS.env x, envLookup sS.env y with
           | some target, some yVal =>
             match execSset sS.heap (topS :: remS) target byteIdx yVal with
             | .ok (heap', frames') => StepOutcome.next { sS with heap := heap', stackFrames := frames', code := lowerCodeToStack promoted k }
             | .error e => .stuck e
           | _, _ => .stuck .useAfterFree) =
          .next { sS with heap := heapS', stackFrames := topS' :: remS, code := lowerCodeToStack promoted k } := by
        cases g1 : envLookup sS.env x <;> cases g2 : envLookup sS.env y <;>
          rw [g1, g2] at hoS <;> dsimp only [] at hoS ⊢
        · cases hoS
        · cases hoS
        · cases hoS
        · rw [hoS]
      have hprom_k' : PromFrameInv layouts progH topS'.frameId promoted liveEntries sH.jpEnv sS.jpEnv k (lowerCodeToStack promoted k) := by
        rw [hfid_top']; exact hprom_k
      have hcs' : CallStackSim layouts progH πHeap outerProm remH remS sH.callStack sS.callStack topS'.frameId := by
        rw [hfid_top']; exact hcs
      exact Or.inr (Or.inr ⟨_, _, hsH_eq, hsS_eq, hrawP, hnextEq, πHeap, topH, topS', remH, remS,
        outerProm, promoted, liveEntries, borrowedEntries,
        hfrH, rfl, hfidEq.trans hfid_top'.symm, htopEmpty, by rw [hfid_top']; exact hfidLt,
        hheap', henv, hprom_k', hbor_k, hcs'⟩)
  | setTag x cidx k =>
    rw [hcH] at hcodeS
    have hlow_eq : lowerCodeToStack promoted (.setTag x cidx k) = .setTag x cidx (lowerCodeToStack promoted k) := rfl
    rw [hlow_eq] at hcodeS
    have ⟨hx_ok, hprom_k⟩ :
        (!varSetMem x promoted || varSetMem x (liveEntries.map (·.var))) = true ∧
        PromFrameInv layouts progH topS.frameId promoted liveEntries sH.jpEnv sS.jpEnv k (lowerCodeToStack promoted k) := by
      rcases hpromCases with ⟨hpe, hle, hjpe, hrawC, hrawJp⟩ | ⟨selfName, jpLive, hchkP, hjpinv, hnodec⟩
      · subst hpe; subst hle
        rw [hcH] at hrawC; unfold noRawStackOpsCode at hrawC
        exact ⟨rfl, promFrameInv_step_cont hndL hliveProps (Or.inl ⟨rfl, rfl, hjpe, hrawC, hrawJp⟩)⟩
      · rw [hcH] at hchkP; unfold checkPromotedCode at hchkP
        simp only [Bool.and_eq_true] at hchkP
        have hnodec' : PromNoDecInv sH.jpEnv jpLive liveEntries k := by
          intro e he; rcases hnodec e he with h1 | ⟨h2, h3⟩
          · exact Or.inl h1
          · rw [hcH] at h2; unfold codeHasDecOn at h2; exact Or.inr ⟨h2, h3⟩
        exact ⟨hchkP.1, promFrameInv_step_cont hndL hliveProps (Or.inr ⟨selfName, jpLive, hchkP.2, hjpinv, hnodec'⟩)⟩
    have hxb : findPromByVar borrowedEntries x = none := by
      apply findPromByVar_none_of_all_ne; intro b hb
      obtain ⟨_, _, hcb, _⟩ := hbor.2.2 b hb
      rw [hcH] at hcb; unfold checkBorrowedCode at hcb
      simp only [Bool.and_eq_true] at hcb
      intro heq; subst heq; simp [varSetMem] at hcb
    have hbor_k : BorrowFrameInv progH outerProm promoted borrowedEntries sH.jpEnv k := by
      refine ⟨hbor.1, hbor.2.1, fun b hb => ?_⟩
      obtain ⟨horig, fuelB, hcb, hjpb⟩ := hbor.2.2 b hb
      rw [hcH] at hcb; unfold checkBorrowedCode at hcb
      simp only [Bool.and_eq_true] at hcb
      exact ⟨horig, fuelB, hcb.2, hjpb⟩
    unfold step; rw [hcH, hcodeS, hfrS]; dsimp only []
    rcases execSetTag_sim (framesH := sH.stackFrames) hheapS henv hliveProps cidx hx_ok hxb with
      ⟨err, heH, heS⟩ | ⟨heapH', heapS', topS', hoH, hoS, hfid_top', hheap'⟩
    · refine Or.inl ⟨err, ?_, ?_⟩
      · cases g : envLookup sH.env x with
        | none => rw [g] at heH; injection heH with e; rw [← e]
        | some v => rw [g] at heH; dsimp only [] at heH ⊢; rw [heH]
      · cases g : envLookup sS.env x with
        | none => rw [g] at heS; injection heS with e; rw [← e]
        | some v => rw [g] at heS; dsimp only [] at heS ⊢; rw [heS]
    · have hsH_ok :
          (match envLookup sH.env x with
           | some target =>
             match execSetTag sH.heap sH.stackFrames target cidx with
             | .ok (h1, f1) => StepOutcome.next { sH with heap := h1, stackFrames := f1, code := k }
             | .error e => .stuck e
           | none => .stuck .useAfterFree) =
          .next { sH with heap := heapH', stackFrames := sH.stackFrames, code := k } := by
        cases g : envLookup sH.env x with
        | none => rw [g] at hoH; cases hoH
        | some v => rw [g] at hoH; dsimp only [] at hoH ⊢; rw [hoH]
      have hsS_ok :
          (match envLookup sS.env x with
           | some target =>
             match execSetTag sS.heap (topS :: remS) target cidx with
             | .ok (h1, f1) => StepOutcome.next { sS with heap := h1, stackFrames := f1, code := lowerCodeToStack promoted k }
             | .error e => .stuck e
           | none => .stuck .useAfterFree) =
          .next { sS with heap := heapS', stackFrames := topS' :: remS, code := lowerCodeToStack promoted k } := by
        cases g : envLookup sS.env x with
        | none => rw [g] at hoS; cases hoS
        | some v => rw [g] at hoS; dsimp only [] at hoS ⊢; rw [hoS]
      have hprom_k' : PromFrameInv layouts progH topS'.frameId promoted liveEntries sH.jpEnv sS.jpEnv k (lowerCodeToStack promoted k) := by
        rw [hfid_top']; exact hprom_k
      have hcs' : CallStackSim layouts progH πHeap outerProm remH remS sH.callStack sS.callStack topS'.frameId := by
        rw [hfid_top']; exact hcs
      exact Or.inr (Or.inr ⟨_, _, hsH_ok, hsS_ok, hrawP, hnextEq, πHeap, topH, topS', remH, remS,
        outerProm, promoted, liveEntries, borrowedEntries,
        hfrH, rfl, hfidEq.trans hfid_top'.symm, htopEmpty, by rw [hfid_top']; exact hfidLt,
        hheap', henv, hprom_k', hbor_k, hcs'⟩)
  | inc x n p k =>
    rw [hcH] at hcodeS
    have hlow_eq : lowerCodeToStack promoted (.inc x n p k) = .inc x n p (lowerCodeToStack promoted k) := rfl
    rw [hlow_eq] at hcodeS
    have ⟨hxp, hprom_k⟩ :
        varSetMem x promoted = false ∧
        PromFrameInv layouts progH topS.frameId promoted liveEntries sH.jpEnv sS.jpEnv k (lowerCodeToStack promoted k) := by
      rcases hpromCases with ⟨hpe, hle, hjpe, hrawC, hrawJp⟩ | ⟨selfName, jpLive, hchkP, hjpinv, hnodec⟩
      · subst hpe; subst hle
        rw [hcH] at hrawC; unfold noRawStackOpsCode at hrawC
        exact ⟨rfl, promFrameInv_step_cont hndL hliveProps (Or.inl ⟨rfl, rfl, hjpe, hrawC, hrawJp⟩)⟩
      · rw [hcH] at hchkP; unfold checkPromotedCode at hchkP
        simp only [Bool.and_eq_true, Bool.not_eq_true'] at hchkP
        have hnodec' : PromNoDecInv sH.jpEnv jpLive liveEntries k := by
          intro e he; rcases hnodec e he with h1 | ⟨h2, h3⟩
          · exact Or.inl h1
          · rw [hcH] at h2; unfold codeHasDecOn at h2; exact Or.inr ⟨h2, h3⟩
        exact ⟨hchkP.1, promFrameInv_step_cont hndL hliveProps (Or.inr ⟨selfName, jpLive, hchkP.2, hjpinv, hnodec'⟩)⟩
    have hxb : findPromByVar borrowedEntries x = none := by
      apply findPromByVar_none_of_all_ne; intro b hb
      obtain ⟨_, _, hcb, _⟩ := hbor.2.2 b hb
      rw [hcH] at hcb; unfold checkBorrowedCode at hcb
      simp only [Bool.and_eq_true] at hcb
      intro heq; subst heq; simp [varSetMem] at hcb
    have hbor_k : BorrowFrameInv progH outerProm promoted borrowedEntries sH.jpEnv k := by
      refine ⟨hbor.1, hbor.2.1, fun b hb => ?_⟩
      obtain ⟨horig, fuelB, hcb, hjpb⟩ := hbor.2.2 b hb
      rw [hcH] at hcb; unfold checkBorrowedCode at hcb
      simp only [Bool.and_eq_true] at hcb
      exact ⟨horig, fuelB, hcb.2, hjpb⟩
    have hopt := envStackRel_lookup_nonStack henv hlive_sub hxp hxb
    unfold step; rw [hcH, hcodeS]; dsimp only []
    rcases execInc_sim (framesH := sH.stackFrames) hheap hopt n with
      ⟨err, heH, heS⟩ | ⟨heapH', heapS', hoH, hoS, hheap'⟩
    · refine Or.inl ⟨err, ?_, ?_⟩
      · cases g : envLookup sH.env x with
        | none => rw [g] at heH; injection heH with e; rw [← e]
        | some v => rw [g] at heH; dsimp only [] at heH ⊢; rw [heH]
      · cases g : envLookup sS.env x with
        | none => rw [g] at heS; injection heS with e; rw [← e]
        | some v => rw [g] at heS; dsimp only [] at heS ⊢; rw [heS]
    · have hsH_ok :
          (match envLookup sH.env x with
           | some v => match execInc sH.heap sH.stackFrames v n with
             | .ok h1 => StepOutcome.next { sH with heap := h1, code := k }
             | .error e => .stuck e
           | none => .stuck .useAfterFree) = .next { sH with heap := heapH', code := k } := by
        cases g : envLookup sH.env x with
        | none => rw [g] at hoH; cases hoH
        | some v => rw [g] at hoH; dsimp only [] at hoH ⊢; rw [hoH]
      have hsS_ok :
          (match envLookup sS.env x with
           | some v => match execInc sS.heap sS.stackFrames v n with
             | .ok h1 => StepOutcome.next { sS with heap := h1, code := lowerCodeToStack promoted k }
             | .error e => .stuck e
           | none => .stuck .useAfterFree) = .next { sS with heap := heapS', code := lowerCodeToStack promoted k } := by
        cases g : envLookup sS.env x with
        | none => rw [g] at hoS; cases hoS
        | some v => rw [g] at hoS; dsimp only [] at hoS ⊢; rw [hoS]
      exact Or.inr (Or.inr ⟨_, _, hsH_ok, hsS_ok, hrawP, hnextEq, πHeap, topH, topS, remH, remS,
        outerProm, promoted, liveEntries, borrowedEntries,
        hfrH, hfrS, hfidEq, htopEmpty, hfidLt, hheap', henv, hprom_k, hbor_k, hcs⟩)
  | dec x n p k =>
    rw [hcH] at hcodeS
    have hlow_eq : lowerCodeToStack promoted (.dec x n p k) = .dec x n p (lowerCodeToStack promoted k) := rfl
    rw [hlow_eq] at hcodeS
    have hxb : findPromByVar borrowedEntries x = none := by
      apply findPromByVar_none_of_all_ne; intro b hb
      obtain ⟨_, _, hcb, _⟩ := hbor.2.2 b hb
      rw [hcH] at hcb; unfold checkBorrowedCode at hcb
      simp only [Bool.and_eq_true] at hcb
      intro heq; subst heq; simp [varSetMem] at hcb
    have hbor_k : BorrowFrameInv progH outerProm promoted borrowedEntries sH.jpEnv k := by
      refine ⟨hbor.1, hbor.2.1, fun b hb => ?_⟩
      obtain ⟨horig, fuelB, hcb, hjpb⟩ := hbor.2.2 b hb
      rw [hcH] at hcb; unfold checkBorrowedCode at hcb
      simp only [Bool.and_eq_true] at hcb
      exact ⟨horig, fuelB, hcb.2, hjpb⟩
    by_cases hxpT : varSetMem x promoted = true
    · -- Promoted scalar-only `.stackLocal` drop via `dec x 1` (1-to-1 lockstep: frees `e.addrH` in `sH`, `m_rc = 0` no-op in `sS`)
      rcases hpromCases with ⟨hpe, _, _, _, _⟩ | ⟨selfName, jpLive, hchkP, hjpinv, hnodec⟩
      · subst hpe; simp [varSetMem] at hxpT
      rw [hcH] at hchkP; unfold checkPromotedCode at hchkP
      simp only [hxpT, ↓reduceIte, Bool.and_eq_true] at hchkP
      have hn1 : n = 1 := eq_of_beq hchkP.1.1
      subst hn1
      have hxlive : varSetMem x (liveEntries.map (·.var)) = true := hchkP.1.2
      have hisSome : (findPromByVar liveEntries x).isSome = true := by
        rw [findPromByVar_isSome_eq_varSetMem]; exact hxlive
      cases hfindL : findPromByVar liveEntries x with
      | none => rw [hfindL] at hisSome; cases hisSome
      | some e =>
        obtain ⟨he_memL, he_var⟩ := findPromByVar_some hfindL
        have he_noObj : e.noObjFields = true := by
          rcases hnodec e he_memL with hno | ⟨h2, _⟩
          · exact hno
          · rw [hcH, he_var] at h2; unfold codeHasDecOn at h2; simp at h2
        have he_memAll : e ∈ liveEntries ++ outerProm := List.mem_append_left outerProm he_memL
        obtain ⟨cH, cS, gH, gS, hslot⟩ := hheap.hprom_cells e he_memAll
        have hcH_fields : cH.fields = [] := hslot.hnoObj he_noObj
        obtain ⟨heapH', hdel_ok, hheap'⟩ := heapStackSim_elide_del hheap he_memAll
        have hcz : cellNeedsZeroize cH = false := by
          unfold cellNeedsZeroize; simp [hslot.hsecH]
        have hdel_val : heapH' = sH.heap.set e.addrH { cH with alive := false, header := .heapRC 0, isResetShell := false } := by
          unfold execDel at hdel_ok; dsimp only [] at hdel_ok
          rw [gH] at hdel_ok
          simp [hslot.haliveH, hslot.hheaderH, hcz] at hdel_ok
          exact hdel_ok.symm
        have hlt_addr : e.addrH < sH.heap.length := (hheap.hprom_disj e he_memAll).2
        have hdecH : execDec sH.heap sH.stackFrames (.ptr (.heap e.addrH)) 1 p = .ok heapH' := by
          unfold execDec; dsimp only []
          cases hlen : sH.heap.length with
          | zero => omega
          | succ fl =>
            unfold decHeapAddr
            rw [gH]; dsimp only []
            simp [hslot.haliveH, hslot.hheaderH, hcz, hslot.hshellH, hcH_fields,
              Pure.pure, Except.pure, hdel_val]
        have hdecS : execDec sS.heap sS.stackFrames (.ptr (.stack e.fidS e.slotS)) 1 p = .ok sS.heap := by
          unfold execDec; dsimp only []
          rw [gS]; simp [hslot.haliveS]
        have hfilter_outer : outerProm.filter (fun d => d != e) = outerProm := by
          have he_fid := (hliveProps e he_memL).1
          have houter_lt := callStackSim_outerProm_fid_lt hcs
          have hkeep : ∀ (xs : List LivePromEntry),
              (∀ d ∈ xs, d.fidS < topS.frameId) → xs.filter (fun d => d != e) = xs := by
            intro xs
            induction xs with
            | nil => intros; rfl
            | cons d r ihr =>
              intro hlt_all
              have hd_lt := hlt_all d (List.Mem.head _)
              have hne : d ≠ e := fun h => by rw [h, he_fid] at hd_lt; omega
              have hb : (d != e) = true := bne_iff_ne.mpr hne
              simp [List.filter, hb, ihr (fun d2 hd2 => hlt_all d2 (List.Mem.tail _ hd2))]
          exact hkeep outerProm houter_lt
        rw [List.filter_append, hfilter_outer] at hheap'
        have henv_x := henv x; rw [hfindL] at henv_x; dsimp only [] at henv_x
        have hsH_step : step progH sH = .next { sH with heap := heapH', code := k } := by
          unfold step; rw [hcH]; dsimp only []; rw [henv_x.1]; dsimp only []; rw [hdecH]
        have hsS_step : step progS sS = .next { sS with heap := sS.heap, code := lowerCodeToStack promoted k } := by
          unfold step; rw [hcodeS]; dsimp only []; rw [henv_x.2]; dsimp only []; rw [hdecS]
        let liveEntries' := liveEntries.filter (fun d => d != e)
        have henv' : EnvStackRel πHeap promoted liveEntries' borrowedEntries sH.env sS.env :=
          envStackRel_elide_del henv hndL hxpT hxb he_memL he_var
        have hndL' : ListNodup (liveEntries'.map (·.var)) :=
          listNodup_map_filter (fun d : LivePromEntry => d.var) (fun d => d != e) hndL
        have hliveProps' : ∀ d ∈ liveEntries', d.fidS = topS.frameId ∧ varSetMem d.var promoted = true :=
          fun d hd => hliveProps d (List.mem_filter.mp hd).1
        have hchkK' : checkPromotedCode progH selfName layouts promoted jpLive
            (liveEntries'.map (·.var)) k = true :=
          checkPromotedCode_live_ext jpLive k
            (fun v => (varSetMem_filter_self hndL he_memL he_var v).symm) hchkP.2
        have hnodec' : PromNoDecInv sH.jpEnv jpLive liveEntries' k := by
          intro d hd
          rcases hnodec d (List.mem_filter.mp hd).1 with h1 | ⟨h2, h3⟩
          · exact Or.inl h1
          · rw [hcH] at h2; unfold codeHasDecOn at h2
            simp only [Bool.or_eq_false_iff] at h2
            exact Or.inr ⟨h2.2, h3⟩
        have hprom_k' : PromFrameInv layouts progH topS.frameId promoted liveEntries'
            sH.jpEnv sS.jpEnv k (lowerCodeToStack promoted k) :=
          ⟨rfl, hndL', hliveProps', Or.inr ⟨selfName, jpLive, hchkK', hjpinv, hnodec'⟩⟩
        exact Or.inr (Or.inr ⟨_, _, hsH_step, hsS_step, hrawP, hnextEq, πHeap, topH, topS, remH, remS,
          outerProm, promoted, liveEntries', borrowedEntries,
          hfrH, hfrS, hfidEq, htopEmpty, hfidLt, hheap', henv', hprom_k', hbor_k, hcs⟩)
    · -- Non-promoted `dec x n p k`
      have hxp : varSetMem x promoted = false := Bool.eq_false_iff.mpr hxpT
      have hprom_k :
          PromFrameInv layouts progH topS.frameId promoted liveEntries sH.jpEnv sS.jpEnv k (lowerCodeToStack promoted k) := by
        rcases hpromCases with ⟨hpe, hle, hjpe, hrawC, hrawJp⟩ | ⟨selfName, jpLive, hchkP, hjpinv, hnodec⟩
        · subst hpe; subst hle
          rw [hcH] at hrawC; unfold noRawStackOpsCode at hrawC
          exact promFrameInv_step_cont hndL hliveProps (Or.inl ⟨rfl, rfl, hjpe, hrawC, hrawJp⟩)
        · rw [hcH] at hchkP; unfold checkPromotedCode at hchkP
          simp only [hxp, Bool.false_eq_true, ↓reduceIte] at hchkP
          have hnodec' : PromNoDecInv sH.jpEnv jpLive liveEntries k := by
            intro e he; rcases hnodec e he with h1 | ⟨h2, h3⟩
            · exact Or.inl h1
            · rw [hcH] at h2; unfold codeHasDecOn at h2
              simp only [Bool.or_eq_false_iff] at h2
              exact Or.inr ⟨h2.2, h3⟩
          exact promFrameInv_step_cont hndL hliveProps (Or.inr ⟨selfName, jpLive, hchkP, hjpinv, hnodec'⟩)
      have hopt := envStackRel_lookup_nonStack henv hlive_sub hxp hxb
      unfold step; rw [hcH, hcodeS]; dsimp only []
      rcases execDec_sim (framesH := sH.stackFrames) hheap hopt n p with
        ⟨err, heH, heS⟩ | ⟨heapH', heapS', hoH, hoS, hheap'⟩
      · refine Or.inl ⟨err, ?_, ?_⟩
        · cases g : envLookup sH.env x with
          | none => rw [g] at heH; injection heH with e; rw [← e]
          | some v => rw [g] at heH; dsimp only [] at heH ⊢; rw [heH]
        · cases g : envLookup sS.env x with
          | none => rw [g] at heS; injection heS with e; rw [← e]
          | some v => rw [g] at heS; dsimp only [] at heS ⊢; rw [heS]
      · have hsH_ok :
            (match envLookup sH.env x with
             | some v => match execDec sH.heap sH.stackFrames v n p with
               | .ok h1 => StepOutcome.next { sH with heap := h1, code := k }
               | .error e => .stuck e
             | none => .stuck .useAfterFree) = .next { sH with heap := heapH', code := k } := by
          cases g : envLookup sH.env x with
          | none => rw [g] at hoH; cases hoH
          | some v => rw [g] at hoH; dsimp only [] at hoH ⊢; rw [hoH]
        have hsS_ok :
            (match envLookup sS.env x with
             | some v => match execDec sS.heap sS.stackFrames v n p with
               | .ok h1 => StepOutcome.next { sS with heap := h1, code := lowerCodeToStack promoted k }
               | .error e => .stuck e
             | none => .stuck .useAfterFree) = .next { sS with heap := heapS', code := lowerCodeToStack promoted k } := by
          cases g : envLookup sS.env x with
          | none => rw [g] at hoS; cases hoS
          | some v => rw [g] at hoS; dsimp only [] at hoS ⊢; rw [hoS]
        exact Or.inr (Or.inr ⟨_, _, hsH_ok, hsS_ok, hrawP, hnextEq, πHeap, topH, topS, remH, remS,
          outerProm, promoted, liveEntries, borrowedEntries,
          hfrH, hfrS, hfidEq, htopEmpty, hfidLt, hheap', henv, hprom_k, hbor_k, hcs⟩)
  | del x k =>
    have hxp : varSetMem x promoted = false := by
      rw [hcH] at hnotEl; exact hnotEl
    rw [hcH] at hcodeS
    have hlow_eq : lowerCodeToStack promoted (.del x k) =
        if varSetMem x promoted then lowerCodeToStack promoted k
        else .del x (lowerCodeToStack promoted k) := rfl
    rw [hlow_eq] at hcodeS
    simp only [hxp, Bool.false_eq_true, ↓reduceIte] at hcodeS
    have hprom_k :
        PromFrameInv layouts progH topS.frameId promoted liveEntries sH.jpEnv sS.jpEnv k (lowerCodeToStack promoted k) := by
      rcases hpromCases with ⟨hpe, hle, hjpe, hrawC, hrawJp⟩ | ⟨selfName, jpLive, hchkP, hjpinv, hnodec⟩
      · subst hpe; subst hle
        rw [hcH] at hrawC; unfold noRawStackOpsCode at hrawC
        exact promFrameInv_step_cont hndL hliveProps (Or.inl ⟨rfl, rfl, hjpe, hrawC, hrawJp⟩)
      · rw [hcH] at hchkP; unfold checkPromotedCode at hchkP
        simp only [hxp, Bool.false_eq_true, ↓reduceIte] at hchkP
        have hnodec' : PromNoDecInv sH.jpEnv jpLive liveEntries k := by
          intro e he; rcases hnodec e he with h1 | ⟨h2, h3⟩
          · exact Or.inl h1
          · rw [hcH] at h2; unfold codeHasDecOn at h2; exact Or.inr ⟨h2, h3⟩
        exact promFrameInv_step_cont hndL hliveProps (Or.inr ⟨selfName, jpLive, hchkP, hjpinv, hnodec'⟩)
    have hxb : findPromByVar borrowedEntries x = none := by
      apply findPromByVar_none_of_all_ne; intro b hb
      obtain ⟨_, _, hcb, _⟩ := hbor.2.2 b hb
      rw [hcH] at hcb; unfold checkBorrowedCode at hcb
      simp only [Bool.and_eq_true] at hcb
      intro heq; subst heq; simp [varSetMem] at hcb
    have hbor_k : BorrowFrameInv progH outerProm promoted borrowedEntries sH.jpEnv k := by
      refine ⟨hbor.1, hbor.2.1, fun b hb => ?_⟩
      obtain ⟨horig, fuelB, hcb, hjpb⟩ := hbor.2.2 b hb
      rw [hcH] at hcb; unfold checkBorrowedCode at hcb
      simp only [Bool.and_eq_true] at hcb
      exact ⟨horig, fuelB, hcb.2, hjpb⟩
    have hopt := envStackRel_lookup_nonStack henv hlive_sub hxp hxb
    unfold step; rw [hcH, hcodeS]; dsimp only []
    rcases execDel_nonProm_sim hheap hopt with
      ⟨err, heH, heS⟩ | ⟨heapH', heapS', hoH, hoS, hheap'⟩
    · refine Or.inl ⟨err, ?_, ?_⟩
      · cases g : envLookup sH.env x with
        | none => rw [g] at heH; injection heH with e; rw [← e]
        | some v => rw [g] at heH; dsimp only [] at heH ⊢; rw [heH]
      · cases g : envLookup sS.env x with
        | none => rw [g] at heS; injection heS with e; rw [← e]
        | some v => rw [g] at heS; dsimp only [] at heS ⊢; rw [heS]
    · have hsH_ok :
          (match envLookup sH.env x with
           | some v => match execDel sH.heap v with
             | .ok h1 => StepOutcome.next { sH with heap := h1, code := k }
             | .error e => .stuck e
           | none => .stuck .useAfterFree) = .next { sH with heap := heapH', code := k } := by
        cases g : envLookup sH.env x with
        | none => rw [g] at hoH; cases hoH
        | some v => rw [g] at hoH; dsimp only [] at hoH ⊢; rw [hoH]
      have hsS_ok :
          (match envLookup sS.env x with
           | some v => match execDel sS.heap v with
             | .ok h1 => StepOutcome.next { sS with heap := h1, code := lowerCodeToStack promoted k }
             | .error e => .stuck e
           | none => .stuck .useAfterFree) = .next { sS with heap := heapS', code := lowerCodeToStack promoted k } := by
        cases g : envLookup sS.env x with
        | none => rw [g] at hoS; cases hoS
        | some v => rw [g] at hoS; dsimp only [] at hoS ⊢; rw [hoS]
      exact Or.inr (Or.inr ⟨_, _, hsH_ok, hsS_ok, hrawP, hnextEq, πHeap, topH, topS, remH, remS,
        outerProm, promoted, liveEntries, borrowedEntries,
        hfrH, hfrS, hfidEq, htopEmpty, hfidLt, hheap', henv, hprom_k, hbor_k, hcs⟩)
  | wipeFree x k =>
    rw [hcH] at hcodeS
    have hlow_eq : lowerCodeToStack promoted (.wipeFree x k) = .wipeFree x (lowerCodeToStack promoted k) := rfl
    rw [hlow_eq] at hcodeS
    have ⟨hxp, hprom_k⟩ :
        varSetMem x promoted = false ∧
        PromFrameInv layouts progH topS.frameId promoted liveEntries sH.jpEnv sS.jpEnv k (lowerCodeToStack promoted k) := by
      rcases hpromCases with ⟨hpe, hle, hjpe, hrawC, hrawJp⟩ | ⟨selfName, jpLive, hchkP, hjpinv, hnodec⟩
      · subst hpe; subst hle
        rw [hcH] at hrawC; unfold noRawStackOpsCode at hrawC
        exact ⟨rfl, promFrameInv_step_cont hndL hliveProps (Or.inl ⟨rfl, rfl, hjpe, hrawC, hrawJp⟩)⟩
      · rw [hcH] at hchkP; unfold checkPromotedCode at hchkP
        simp only [Bool.and_eq_true, Bool.not_eq_true'] at hchkP
        have hnodec' : PromNoDecInv sH.jpEnv jpLive liveEntries k := by
          intro e he; rcases hnodec e he with h1 | ⟨h2, h3⟩
          · exact Or.inl h1
          · rw [hcH] at h2; unfold codeHasDecOn at h2; exact Or.inr ⟨h2, h3⟩
        exact ⟨hchkP.1, promFrameInv_step_cont hndL hliveProps (Or.inr ⟨selfName, jpLive, hchkP.2, hjpinv, hnodec'⟩)⟩
    have hxb : findPromByVar borrowedEntries x = none := by
      apply findPromByVar_none_of_all_ne; intro b hb
      obtain ⟨_, _, hcb, _⟩ := hbor.2.2 b hb
      rw [hcH] at hcb; unfold checkBorrowedCode at hcb
      simp only [Bool.and_eq_true] at hcb
      intro heq; subst heq; simp [varSetMem] at hcb
    have hbor_k : BorrowFrameInv progH outerProm promoted borrowedEntries sH.jpEnv k := by
      refine ⟨hbor.1, hbor.2.1, fun b hb => ?_⟩
      obtain ⟨horig, fuelB, hcb, hjpb⟩ := hbor.2.2 b hb
      rw [hcH] at hcb; unfold checkBorrowedCode at hcb
      simp only [Bool.and_eq_true] at hcb
      exact ⟨horig, fuelB, hcb.2, hjpb⟩
    have hopt := envStackRel_lookup_nonStack henv hlive_sub hxp hxb
    unfold step; rw [hcH, hcodeS]; dsimp only []
    rcases execWipeFree_sim hheap hopt with
      ⟨err, heH, heS⟩ | ⟨heapH', heapS', hoH, hoS, hheap'⟩
    · refine Or.inl ⟨err, ?_, ?_⟩
      · cases g : envLookup sH.env x with
        | none => rw [g] at heH; injection heH with e; rw [← e]
        | some v => rw [g] at heH; dsimp only [] at heH ⊢; rw [heH]
      · cases g : envLookup sS.env x with
        | none => rw [g] at heS; injection heS with e; rw [← e]
        | some v => rw [g] at heS; dsimp only [] at heS ⊢; rw [heS]
    · have hsH_ok :
          (match envLookup sH.env x with
           | some v => match execWipeFree sH.heap v with
             | .ok h1 => StepOutcome.next { sH with heap := h1, code := k }
             | .error e => .stuck e
           | none => .stuck .useAfterFree) = .next { sH with heap := heapH', code := k } := by
        cases g : envLookup sH.env x with
        | none => rw [g] at hoH; cases hoH
        | some v => rw [g] at hoH; dsimp only [] at hoH ⊢; rw [hoH]
      have hsS_ok :
          (match envLookup sS.env x with
           | some v => match execWipeFree sS.heap v with
             | .ok h1 => StepOutcome.next { sS with heap := h1, code := lowerCodeToStack promoted k }
             | .error e => .stuck e
           | none => .stuck .useAfterFree) = .next { sS with heap := heapS', code := lowerCodeToStack promoted k } := by
        cases g : envLookup sS.env x with
        | none => rw [g] at hoS; cases hoS
        | some v => rw [g] at hoS; dsimp only [] at hoS ⊢; rw [hoS]
      exact Or.inr (Or.inr ⟨_, _, hsH_ok, hsS_ok, hrawP, hnextEq, πHeap, topH, topS, remH, remS,
        outerProm, promoted, liveEntries, borrowedEntries,
        hfrH, hfrS, hfidEq, htopEmpty, hfidLt, hheap', henv, hprom_k, hbor_k, hcs⟩)
  | letBind x own ty rhs k =>
    have hxb : findPromByVar borrowedEntries x = none := by
      apply findPromByVar_none_of_all_ne; intro b hb
      obtain ⟨_, _, hcb, _⟩ := hbor.2.2 b hb
      rw [hcH] at hcb; unfold checkBorrowedCode at hcb
      simp only [Bool.and_eq_true] at hcb
      intro heq; subst heq; simp [varSetMem] at hcb
    have hbor_k : BorrowFrameInv progH outerProm promoted borrowedEntries sH.jpEnv k := by
      refine ⟨hbor.1, hbor.2.1, fun b hb => ?_⟩
      obtain ⟨horig, fuelB, hcb, hjpb⟩ := hbor.2.2 b hb
      rw [hcH] at hcb; unfold checkBorrowedCode at hcb
      simp only [Bool.and_eq_true] at hcb
      exact ⟨horig, fuelB, hcb.2, hjpb⟩
    have hrhs_bor : ∀ b ∈ borrowedEntries, ∃ fuelB, checkBorrowedRhs fuelB progH [b.var] rhs = true := by
      intro b hb
      obtain ⟨_, fuelB, hcb, _⟩ := hbor.2.2 b hb
      rw [hcH] at hcb; unfold checkBorrowedCode at hcb
      simp only [Bool.and_eq_true] at hcb
      exact ⟨fuelB, hcb.1.2⟩
    by_cases hxp : varSetMem x promoted = true
    · -- Promoted `.stackLocal` constructor allocation (`allocCtor` -> `sallocCtor`)
      rcases hpromCases with ⟨hpe, _, _, _, _⟩ | ⟨selfName, jpLive, hchkP, hjpinv, hnodec⟩
      · subst hpe; simp [varSetMem] at hxp
      rw [hcH] at hchkP hcodeS
      unfold checkPromotedCode at hchkP
      simp only [hxp, ↓reduceIte] at hchkP
      by_cases hxlive : varSetMem x (liveEntries.map (·.var)) = true
      · simp [hxlive] at hchkP
      have hxliveF : varSetMem x (liveEntries.map (·.var)) = false := Bool.eq_false_iff.mpr hxlive
      simp only [hxliveF, Bool.false_eq_true, ↓reduceIte] at hchkP
      cases ty with
      | scalar => cases hchkP
      | obj tname =>
        cases rhs with
        | allocCtor tag args scalarBytes sec =>
          cases sec with
          | true => cases hchkP
          | false =>
            dsimp only [] at hchkP
            cases hlay : lookupLayout layouts tname with
            | none => rw [hlay] at hchkP; cases hchkP
            | some layout =>
              rw [hlay] at hchkP; dsimp only [] at hchkP
              simp only [Bool.and_eq_true] at hchkP
              have hargs_dec_ok :
                  (args.isEmpty || (!codeHasDecOn x k && jpLive.all (fun (_, exp) => !varSetMem x exp))) = true :=
                hchkP.1.1.2
              have hargs_np : argsNotInSet promoted args = true := hchkP.1.2
              have hchk_k : checkPromotedCode progH selfName layouts promoted jpLive
                  (varSetInsert x (liveEntries.map (·.var))) k = true := hchkP.2
              have hargs_nb : ∀ b ∈ borrowedEntries, argsNotInSet [b.var] args = true := by
                intro b hb
                obtain ⟨_, hrb⟩ := hrhs_bor b hb
                unfold checkBorrowedRhs at hrb; exact hrb
              have hlow_eq : lowerCodeToStack promoted (.letBind x own (.obj tname) (.allocCtor tag args scalarBytes false) k) =
                  .letBind x own (.obj tname) (.sallocCtor tag args scalarBytes false) (lowerCodeToStack promoted k) := by
                have h1 : lowerCodeToStack promoted (.letBind x own (.obj tname) (.allocCtor tag args scalarBytes false) k) =
                  .letBind x own (.obj tname)
                    (if varSetMem x promoted then .sallocCtor tag args scalarBytes false else .allocCtor tag args scalarBytes false)
                    (lowerCodeToStack promoted k) := rfl
                rw [h1]; simp [hxp]
              rw [hlow_eq] at hcodeS
              unfold step; rw [hcH, hcodeS]; dsimp only []
              rcases evalArgsRaw_nonStack_sim henv hlive_sub hargs_np hargs_nb with
                ⟨hnH, hnS⟩ | ⟨vsH, vsS, hevH, hevS, hvs⟩
              · rw [hnH, hnS]; exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
              · rw [hevH, hevS]; dsimp only []
                rw [validateLiveVals_eq_heapStoredVals hheap hvs]
                cases validateHeapStoredVals sH.heap vsH with
                | error e0 => exact Or.inl ⟨e0, rfl, rfl⟩
                | ok u0 =>
                  cases u0; dsimp only []
                  rw [hfrS]; dsimp only [allocInTopFrame]
                  let cH : ObjCell := {
                    alive := true, header := .heapRC 1, kind := .ctor, tag := tag,
                    fields := vsH, bytes := scalarBytes, secret := false, isResetShell := false }
                  let cS : ObjCell := {
                    alive := true, header := .nonHeapZeroRC, kind := .ctor, tag := tag,
                    fields := vsS, bytes := scalarBytes, secret := false, isResetShell := false }
                  have hvs_empty_of_args : args.isEmpty = true → vsH = [] := by
                    intro hae
                    cases args with
                    | nil => simp [evalArgsRaw] at hevH; exact hevH
                    | cons _ _ => cases hae
                  have hslot : StackSlotRel πHeap args.isEmpty cH cS :=
                    ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, hvs, rfl, hvs_empty_of_args⟩
                  let topS' : StackFrame := { topS with slots := topS.slots ++ [cS] }
                  let newEntry : LivePromEntry := {
                    var := x, addrH := sH.heap.length, fidS := topS.frameId, slotS := topS.slots.length,
                    noObjFields := args.isEmpty }
                  have hheap' : HeapStackSim πHeap ((newEntry :: liveEntries) ++ outerProm)
                      (sH.heap ++ [cH]) sS.heap (topS' :: remS) := by
                    simpa [List.cons_append] using heapStackSim_alloc_stack hheapS x args.isEmpty hslot
                  have henv' : EnvStackRel πHeap promoted (newEntry :: liveEntries) borrowedEntries
                      (envBind sH.env x (.ptr (.heap sH.heap.length)))
                      (envBind sS.env x (.ptr (.stack topS.frameId topS.slots.length))) :=
                    envStackRel_alloc_prom henv
                  have hndL' : ListNodup ((newEntry :: liveEntries).map (·.var)) := by
                    simp only [List.map, ListNodup, newEntry]
                    refine ⟨?_, hndL⟩
                    intro y hy heq
                    rw [heq] at hy
                    have hm : varSetMem x (liveEntries.map (·.var)) = true :=
                      List.contains_iff_mem.mpr hy
                    rw [hxliveF] at hm; cases hm
                  have hliveProps' : ∀ d ∈ (newEntry :: liveEntries),
                      d.fidS = topS'.frameId ∧ varSetMem d.var promoted = true := by
                    intro d hd
                    cases hd with
                    | head => exact ⟨rfl, hxp⟩
                    | tail _ hdt => exact hliveProps d hdt
                  have hchk_k' : checkPromotedCode progH selfName layouts promoted jpLive
                      ((newEntry :: liveEntries).map (·.var)) k = true := by
                    apply checkPromotedCode_live_ext jpLive k _ hchk_k
                    intro v
                    simp only [List.map, newEntry]
                    cases hv1 : varSetMem v (varSetInsert x (liveEntries.map (·.var))) <;>
                      cases hv2 : varSetMem v (x :: liveEntries.map (·.var))
                    · rfl
                    · exfalso
                      unfold varSetMem at hv2
                      rcases List.mem_cons.mp (List.contains_iff_mem.mp hv2) with rfl | hvm
                      · have ht := (varSetMem_insert_iff v v (liveEntries.map (·.var))).mpr (Or.inl rfl)
                        rw [hv1] at ht; cases ht
                      · have ht := (varSetMem_insert_iff v x (liveEntries.map (·.var))).mpr
                          (Or.inr (List.contains_iff_mem.mpr hvm))
                        rw [hv1] at ht; cases ht
                    · exfalso
                      rcases (varSetMem_insert_iff v x (liveEntries.map (·.var))).mp hv1 with rfl | hvm
                      · have ht : varSetMem v (v :: liveEntries.map (·.var)) = true := by simp [varSetMem]
                        rw [hv2] at ht; cases ht
                      · have ht : varSetMem v (x :: liveEntries.map (·.var)) = true :=
                          List.contains_iff_mem.mpr (List.Mem.tail _ (List.contains_iff_mem.mp hvm))
                        rw [hv2] at ht; cases ht
                    · rfl
                  have hnodec' : PromNoDecInv sH.jpEnv jpLive (newEntry :: liveEntries) k := by
                    intro d hd
                    cases hd with
                    | head =>
                      by_cases hae : args.isEmpty = true
                      · exact Or.inl hae
                      · simp only [Bool.eq_false_iff.mpr hae, Bool.false_or, Bool.and_eq_true,
                          Bool.not_eq_true', List.all_eq_true] at hargs_dec_ok
                        refine Or.inr ⟨hargs_dec_ok.1, fun j0 exp0 _ hg0 hm0 _ => ?_⟩
                        have hnot_m := hargs_dec_ok.2 (j0, exp0) (assocGet_some_mem hg0)
                        rw [hm0] at hnot_m; cases hnot_m
                    | tail _ hdt =>
                      rcases hnodec d hdt with h1 | ⟨h2, h3⟩
                      · exact Or.inl h1
                      · rw [hcH] at h2; unfold codeHasDecOn at h2; exact Or.inr ⟨h2, h3⟩
                  have hprom' : PromFrameInv layouts progH topS'.frameId promoted (newEntry :: liveEntries)
                      sH.jpEnv sS.jpEnv k (lowerCodeToStack promoted k) :=
                    ⟨rfl, hndL', hliveProps', Or.inr ⟨selfName, jpLive, hchk_k', hjpinv, hnodec'⟩⟩
                  exact Or.inr (Or.inr ⟨_, _, rfl, rfl, hrawP, hnextEq, πHeap, topH, topS', remH, remS,
                    outerProm, promoted, newEntry :: liveEntries, borrowedEntries,
                    hfrH, rfl, hfidEq, htopEmpty, hfidLt, hheap', henv', hprom', hbor_k, hcs⟩)
        | _ => cases hchkP
    · -- Non-promoted `letBind x own ty rhs k` (`varSetMem x promoted = false`)
      have hxpF : varSetMem x promoted = false := Bool.eq_false_iff.mpr hxp
      rw [hcH] at hcodeS
      rw [lowerCodeToStack_letBind_not_mem hxpF own ty rhs k] at hcodeS
      have ⟨hprom_k, hrhs_ok⟩ :
          PromFrameInv layouts progH topS.frameId promoted liveEntries sH.jpEnv sS.jpEnv k (lowerCodeToStack promoted k) ∧
          ((promoted = [] ∧ liveEntries = [] ∧ noRawStackOpsRhs rhs = true) ∨
           (∃ selfName, checkPromotedRhs progH selfName promoted (liveEntries.map (·.var)) rhs = true)) := by
        rcases hpromCases with ⟨hpe, hle, hjpe, hrawC, hrawJp⟩ | ⟨selfName, jpLive, hchkP, hjpinv, hnodec⟩
        · subst hpe; subst hle
          rw [hcH] at hrawC; unfold noRawStackOpsCode at hrawC
          simp only [Bool.and_eq_true] at hrawC
          exact ⟨promFrameInv_step_cont hndL hliveProps (Or.inl ⟨rfl, rfl, hjpe, hrawC.2, hrawJp⟩),
            Or.inl ⟨rfl, rfl, hrawC.1⟩⟩
        · rw [hcH] at hchkP; unfold checkPromotedCode at hchkP
          simp only [hxpF, Bool.false_eq_true, ↓reduceIte, Bool.and_eq_true] at hchkP
          have hnodec' : PromNoDecInv sH.jpEnv jpLive liveEntries k := by
            intro e he; rcases hnodec e he with h1 | ⟨h2, h3⟩
            · exact Or.inl h1
            · rw [hcH] at h2; unfold codeHasDecOn at h2; exact Or.inr ⟨h2, h3⟩
          exact ⟨promFrameInv_step_cont hndL hliveProps (Or.inr ⟨selfName, jpLive, hchkP.2, hjpinv, hnodec'⟩),
            Or.inr ⟨selfName, hchkP.1⟩⟩
      cases rhs with
      | sallocCtor _ _ _ _ =>
        rcases hrhs_ok with ⟨_, _, hr⟩ | ⟨_, hr⟩
        · simp [noRawStackOpsRhs] at hr
        · simp [checkPromotedRhs] at hr
      | lit n =>
        unfold step; rw [hcH, hcodeS]; dsimp only []
        have henv' := envStackRel_bind_nonStack (vH := .scalar n) (vS := .scalar n) henv hlive_sub hxpF hxb rfl
        exact Or.inr (Or.inr ⟨_, _, rfl, rfl, hrawP, hnextEq, πHeap, topH, topS, remH, remS,
          outerProm, promoted, liveEntries, borrowedEntries,
          hfrH, hfrS, hfidEq, htopEmpty, hfidLt, hheap, henv', hprom_k, hbor_k, hcs⟩)
      | copy src =>
        have hsrc_np : varSetMem src promoted = false := by
          rcases hrhs_ok with ⟨hpe, _, _⟩ | ⟨_, hr⟩
          · subst hpe; rfl
          · unfold checkPromotedRhs at hr; simpa using hr
        have hsrc_nb : findPromByVar borrowedEntries src = none := by
          apply findPromByVar_none_of_all_ne; intro b hb
          obtain ⟨_, hrb⟩ := hrhs_bor b hb; unfold checkBorrowedRhs at hrb
          intro heq; subst heq; simp [varSetMem] at hrb
        have hopt := envStackRel_lookup_nonStack henv hlive_sub hsrc_np hsrc_nb
        unfold step; rw [hcH, hcodeS]; dsimp only []
        cases gH : envLookup sH.env src <;> cases gS : envLookup sS.env src
        · exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
        · rw [gH, gS] at hopt; cases hopt
        · rw [gH, gS] at hopt; cases hopt
        · rename_i vH vS
          rw [gH, gS] at hopt; dsimp only []
          rw [validateLocalVal_heap_sim hheap hopt]
          cases validateLocalVal sH.heap sH.stackFrames vH with
          | error e0 => exact Or.inl ⟨e0, rfl, rfl⟩
          | ok u0 =>
            cases u0; dsimp only []
            have henv' := envStackRel_bind_nonStack henv hlive_sub hxpF hxb hopt
            exact Or.inr (Or.inr ⟨_, _, rfl, rfl, hrawP, hnextEq, πHeap, topH, topS, remH, remS,
              outerProm, promoted, liveEntries, borrowedEntries,
              hfrH, hfrS, hfidEq, htopEmpty, hfidLt, hheap, henv', hprom_k, hbor_k, hcs⟩)
      | binOp op l r =>
        have ⟨hl_np, hr_np⟩ : argNotInSet promoted l = true ∧ argNotInSet promoted r = true := by
          rcases hrhs_ok with ⟨hpe, _, _⟩ | ⟨_, hr⟩
          · subst hpe; exact ⟨by cases l <;> rfl, by cases r <;> rfl⟩
          · unfold checkPromotedRhs at hr; simp only [Bool.and_eq_true] at hr; exact hr
        have hl_nb : ∀ b ∈ borrowedEntries, argNotInSet [b.var] l = true := by
          intro b hb; obtain ⟨_, hrb⟩ := hrhs_bor b hb
          unfold checkBorrowedRhs at hrb; simp only [Bool.and_eq_true] at hrb; exact hrb.1
        have hr_nb : ∀ b ∈ borrowedEntries, argNotInSet [b.var] r = true := by
          intro b hb; obtain ⟨_, hrb⟩ := hrhs_bor b hb
          unfold checkBorrowedRhs at hrb; simp only [Bool.and_eq_true] at hrb; exact hrb.2
        unfold step; rw [hcH, hcodeS]; dsimp only []
        rcases evalArgRaw_nonStack_sim henv hlive_sub hl_np hl_nb with
          ⟨hlnH, hlnS⟩ | ⟨vLH, vLS, hlsH, hlsS, hvL⟩
        · rw [hlnH, hlnS]; exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
        · rw [hlsH, hlsS]
          rcases evalArgRaw_nonStack_sim henv hlive_sub hr_np hr_nb with
            ⟨hrnH, hrnS⟩ | ⟨vRH, vRS, hrsH, hrsS, hvR⟩
          · rw [hrnH, hrnS]
            cases vLH <;> cases vLS <;> exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
          · rw [hrsH, hrsS]
            cases vLH with
            | erased | uninit =>
              cases vLS <;> try (cases hvL; done)
              all_goals (cases vRH <;> cases vRS <;> exact Or.inl ⟨.useAfterFree, rfl, rfl⟩)
            | resetTok _ =>
              cases vLS with
              | resetTok _ => cases vRH <;> cases vRS <;> exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
              | _ => cases hvL
            | ptr l1 =>
              cases l1 with
              | stack _ _ => cases vLS <;> cases hvL
              | heap _ =>
                cases vLS with
                | ptr l2 =>
                  cases l2 with
                  | stack _ _ => cases hvL
                  | heap _ => cases vRH <;> cases vRS <;> exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
                | _ => cases hvL
            | scalar a =>
              cases vLS with
              | scalar a2 =>
                change a = a2 at hvL; subst hvL
                cases vRH with
                | erased | uninit =>
                  cases vRS <;> try (cases hvR; done)
                  all_goals exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
                | resetTok _ =>
                  cases vRS with
                  | resetTok _ => exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
                  | _ => cases hvR
                | ptr l1 =>
                  cases l1 with
                  | stack _ _ => cases vRS <;> cases hvR
                  | heap _ =>
                    cases vRS with
                    | ptr l2 =>
                      cases l2 with
                      | stack _ _ => cases hvR
                      | heap _ => exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
                    | _ => cases hvR
                | scalar b =>
                  cases vRS with
                  | scalar b2 =>
                    change b = b2 at hvR; subst hvR
                    have henv' := envStackRel_bind_nonStack
                      (vH := .scalar (evalBinOp op a b)) (vS := .scalar (evalBinOp op a b))
                      henv hlive_sub hxpF hxb rfl
                    exact Or.inr (Or.inr ⟨_, _, rfl, rfl, hrawP, hnextEq, πHeap, topH, topS, remH, remS,
                      outerProm, promoted, liveEntries, borrowedEntries,
                      hfrH, hfrS, hfidEq, htopEmpty, hfidLt, hheap, henv', hprom_k, hbor_k, hcs⟩)
                  | _ => cases hvR
              | _ => cases hvL
      | globalConst tag scalarBytes =>
        unfold step; rw [hcH, hcodeS]; dsimp only []
        let π' := extendHeapMap πHeap sH.heap.length sS.heap.length
        have hmono : ∀ a b, πHeap a = some b → π' a = some b :=
          extendHeapMap_mono hheap.hdomH rfl
        have hrelC : HeapCellRel π'
            { alive := true, header := .nonHeapZeroRC, kind := .ctor, tag := tag,
              fields := [], bytes := scalarBytes, secret := false, isResetShell := false }
            { alive := true, header := .nonHeapZeroRC, kind := .ctor, tag := tag,
              fields := [], bytes := scalarBytes, secret := false, isResetShell := false } :=
          ⟨rfl, rfl, rfl, rfl, fun _ _ => .nil, rfl, rfl, rfl⟩
        have hheap' := heapStackSim_append_heap hheap hrelC
        have hvNew : ValHeapRel π' (.ptr (.heap sH.heap.length)) (.ptr (.heap sS.heap.length)) := by
          simp [ValHeapRel, π', extendHeapMap]
        have henv' := envStackRel_bind_nonStack (envStackRel_mono hmono henv) hlive_sub hxpF hxb hvNew
        have hcs' := callStackSim_mono hmono hcs
        exact Or.inr (Or.inr ⟨_, _, rfl, rfl, hrawP, hnextEq, π', topH, topS, remH, remS,
          outerProm, promoted, liveEntries, borrowedEntries,
          hfrH, hfrS, hfidEq, htopEmpty, hfidLt, hheap', henv', hprom_k, hbor_k, hcs'⟩)
      | allocCtor tag args scalarBytes sec =>
        have hargs_np : argsNotInSet promoted args = true := by
          rcases hrhs_ok with ⟨hpe, _, _⟩ | ⟨_, hr⟩
          · subst hpe; exact argsNotInSet_empty args
          · unfold checkPromotedRhs at hr; exact hr
        have hargs_nb : ∀ b ∈ borrowedEntries, argsNotInSet [b.var] args = true := by
          intro b hb; obtain ⟨_, hrb⟩ := hrhs_bor b hb
          unfold checkBorrowedRhs at hrb; exact hrb
        unfold step; rw [hcH, hcodeS]; dsimp only []
        rcases evalArgsRaw_nonStack_sim henv hlive_sub hargs_np hargs_nb with
          ⟨hnH, hnS⟩ | ⟨vsH, vsS, hevH, hevS, hvs⟩
        · rw [hnH, hnS]; exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
        · rw [hevH, hevS]; dsimp only []
          rw [validateHeapStoredVals_sim hheap hvs]
          cases validateHeapStoredVals sH.heap vsH with
          | error e0 => exact Or.inl ⟨e0, rfl, rfl⟩
          | ok u0 =>
            cases u0; dsimp only []
            let π' := extendHeapMap πHeap sH.heap.length sS.heap.length
            have hmono : ∀ a b, πHeap a = some b → π' a = some b :=
              extendHeapMap_mono hheap.hdomH rfl
            have hrelC : HeapCellRel π'
                { alive := true, header := .heapRC 1, kind := .ctor, tag := tag,
                  fields := vsH, bytes := scalarBytes, secret := sec, isResetShell := false }
                { alive := true, header := .heapRC 1, kind := .ctor, tag := tag,
                  fields := vsS, bytes := scalarBytes, secret := sec, isResetShell := false } :=
              ⟨rfl, rfl, rfl, rfl, fun _ _ => valsHeapRel_mono hmono hvs, rfl, rfl, rfl⟩
            have hheap' := heapStackSim_append_heap hheap hrelC
            have hvNew : ValHeapRel π' (.ptr (.heap sH.heap.length)) (.ptr (.heap sS.heap.length)) := by
              simp [ValHeapRel, π', extendHeapMap]
            have henv' := envStackRel_bind_nonStack (envStackRel_mono hmono henv) hlive_sub hxpF hxb hvNew
            have hcs' := callStackSim_mono hmono hcs
            exact Or.inr (Or.inr ⟨_, _, rfl, rfl, hrawP, hnextEq, π', topH, topS, remH, remS,
              outerProm, promoted, liveEntries, borrowedEntries,
              hfrH, hfrS, hfidEq, htopEmpty, hfidLt, hheap', henv', hprom_k, hbor_k, hcs'⟩)
      | pap fnName args =>
        have hargs_np : argsNotInSet promoted args = true := by
          rcases hrhs_ok with ⟨hpe, _, _⟩ | ⟨_, hr⟩
          · subst hpe; exact argsNotInSet_empty args
          · unfold checkPromotedRhs at hr; exact hr
        have hargs_nb : ∀ b ∈ borrowedEntries, argsNotInSet [b.var] args = true := by
          intro b hb; obtain ⟨_, hrb⟩ := hrhs_bor b hb
          unfold checkBorrowedRhs at hrb; exact hrb
        unfold step; rw [hcH, hcodeS]; dsimp only []
        rcases evalArgsRaw_nonStack_sim henv hlive_sub hargs_np hargs_nb with
          ⟨hnH, hnS⟩ | ⟨vsH, vsS, hevH, hevS, hvs⟩
        · rw [hnH, hnS]; exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
        · rw [hevH, hevS]; dsimp only []
          rw [validateHeapStoredVals_sim hheap hvs]
          cases validateHeapStoredVals sH.heap vsH with
          | error e0 => exact Or.inl ⟨e0, rfl, rfl⟩
          | ok u0 =>
            cases u0; dsimp only []
            let π' := extendHeapMap πHeap sH.heap.length sS.heap.length
            have hmono : ∀ a b, πHeap a = some b → π' a = some b :=
              extendHeapMap_mono hheap.hdomH rfl
            have hrelC : HeapCellRel π'
                { alive := true, header := .heapRC 1, kind := .closure fnName, tag := 0,
                  fields := vsH, bytes := [], secret := false, isResetShell := false }
                { alive := true, header := .heapRC 1, kind := .closure fnName, tag := 0,
                  fields := vsS, bytes := [], secret := false, isResetShell := false } :=
              ⟨rfl, rfl, rfl, rfl, fun _ _ => valsHeapRel_mono hmono hvs, rfl, rfl, rfl⟩
            have hheap' := heapStackSim_append_heap hheap hrelC
            have hvNew : ValHeapRel π' (.ptr (.heap sH.heap.length)) (.ptr (.heap sS.heap.length)) := by
              simp [ValHeapRel, π', extendHeapMap]
            have henv' := envStackRel_bind_nonStack (envStackRel_mono hmono henv) hlive_sub hxpF hxb hvNew
            have hcs' := callStackSim_mono hmono hcs
            exact Or.inr (Or.inr ⟨_, _, rfl, rfl, hrawP, hnextEq, π', topH, topS, remH, remS,
              outerProm, promoted, liveEntries, borrowedEntries,
              hfrH, hfrS, hfidEq, htopEmpty, hfidLt, hheap', henv', hprom_k, hbor_k, hcs'⟩)
      | oproj slot src =>
        have hsrc_ok : (!varSetMem src promoted || varSetMem src (liveEntries.map (·.var))) = true := by
          rcases hrhs_ok with ⟨hpe, _, _⟩ | ⟨_, hr⟩
          · subst hpe; rfl
          · unfold checkPromotedRhs at hr; exact hr
        unfold step; rw [hcH, hcodeS]; dsimp only []
        rcases readLiveCell_env_sim (framesH := sH.stackFrames) hheap henv hlive_sub hbor_outer hsrc_ok with
          ⟨hnH, hnS⟩ | ⟨n, hscH, hscS⟩ | ⟨vH, vS, err, hvH, hvS, _, _, hrH, hrS⟩ |
          ⟨vH, vS, cH, cS, hvH, hvS, _, _, hrH, hrS, _, _, hfrel⟩
        · rw [hnH, hnS]; exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
        · rw [hscH, hscS]; exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
        · rw [hvH, hvS]; dsimp only []; rw [hrH, hrS]; exact Or.inl ⟨err, rfl, rfl⟩
        · rw [hvH, hvS]; dsimp only []; rw [hrH, hrS]; dsimp only []
          rcases valsHeapRel_getElem? hfrel slot with
            ⟨hfnH, hfnS⟩ | ⟨fvH, fvS, hfsH, hfsS, hfv⟩
          · rw [hfnH, hfnS]; exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
          · rw [hfsH, hfsS]
            have finishOprojNonUninit :
                (match some fvH with
                 | none => StepOutcome.stuck .useAfterFree
                 | some .uninit => .stuck .useAfterFree
                 | some fv =>
                   match validateLiveVal sH.heap sH.stackFrames fv with
                   | .error e => .stuck e
                   | .ok () => .next { sH with env := envBind sH.env x fv, code := k }) =
                (match validateLiveVal sH.heap sH.stackFrames fvH with
                 | .error e => .stuck e
                 | .ok () => .next { sH with env := envBind sH.env x fvH, code := k }) →
                (match some fvS with
                 | none => StepOutcome.stuck .useAfterFree
                 | some .uninit => .stuck .useAfterFree
                 | some fv =>
                   match validateLiveVal sS.heap sS.stackFrames fv with
                   | .error e => .stuck e
                   | .ok () => .next { sS with env := envBind sS.env x fv, code := lowerCodeToStack promoted k }) =
                (match validateLiveVal sS.heap sS.stackFrames fvS with
                 | .error e => .stuck e
                 | .ok () => .next { sS with env := envBind sS.env x fvS, code := lowerCodeToStack promoted k }) →
                (∃ err,
                  (match some fvH with
                   | none => StepOutcome.stuck .useAfterFree
                   | some .uninit => .stuck .useAfterFree
                   | some fv =>
                     match validateLiveVal sH.heap sH.stackFrames fv with
                     | .error e => .stuck e
                     | .ok () => .next { sH with env := envBind sH.env x fv, code := k }) = .stuck err ∧
                  (match some fvS with
                   | none => StepOutcome.stuck .useAfterFree
                   | some .uninit => .stuck .useAfterFree
                   | some fv =>
                     match validateLiveVal sS.heap sS.stackFrames fv with
                     | .error e => .stuck e
                     | .ok () => .next { sS with env := envBind sS.env x fv, code := lowerCodeToStack promoted k }) = .stuck err) ∨
                (∃ vH vS hH hS πOut allPromOut framesOut,
                  (match some fvH with
                   | none => StepOutcome.stuck .useAfterFree
                   | some .uninit => .stuck .useAfterFree
                   | some fv =>
                     match validateLiveVal sH.heap sH.stackFrames fv with
                     | .error e => .stuck e
                     | .ok () => .next { sH with env := envBind sH.env x fv, code := k }) = .halted vH hH ∧
                  (match some fvS with
                   | none => StepOutcome.stuck .useAfterFree
                   | some .uninit => .stuck .useAfterFree
                   | some fv =>
                     match validateLiveVal sS.heap sS.stackFrames fv with
                     | .error e => .stuck e
                     | .ok () => .next { sS with env := envBind sS.env x fv, code := lowerCodeToStack promoted k }) = .halted vS hS ∧
                  ValHeapRel πOut vH vS ∧ HeapStackSim πOut allPromOut hH hS framesOut) ∨
                (∃ sH' sS',
                  (match some fvH with
                   | none => StepOutcome.stuck .useAfterFree
                   | some .uninit => .stuck .useAfterFree
                   | some fv =>
                     match validateLiveVal sH.heap sH.stackFrames fv with
                     | .error e => .stuck e
                     | .ok () => .next { sH with env := envBind sH.env x fv, code := k }) = .next sH' ∧
                  (match some fvS with
                   | none => StepOutcome.stuck .useAfterFree
                   | some .uninit => .stuck .useAfterFree
                   | some fv =>
                     match validateLiveVal sS.heap sS.stackFrames fv with
                     | .error e => .stuck e
                     | .ok () => .next { sS with env := envBind sS.env x fv, code := lowerCodeToStack promoted k }) = .next sS' ∧
                  MachineStackSim layouts progH sH' sS') := by
              intro h1 h2
              rw [h1, h2, validateLiveVal_heap_sim hheap hfv]
              cases validateLiveVal sH.heap sH.stackFrames fvH with
              | error e0 => exact Or.inl ⟨e0, rfl, rfl⟩
              | ok u0 =>
                cases u0; dsimp only []
                have henv' := envStackRel_bind_nonStack henv hlive_sub hxpF hxb hfv
                exact Or.inr (Or.inr ⟨_, _, rfl, rfl, hrawP, hnextEq, πHeap, topH, topS, remH, remS,
                  outerProm, promoted, liveEntries, borrowedEntries,
                  hfrH, hfrS, hfidEq, htopEmpty, hfidLt, hheap, henv', hprom_k, hbor_k, hcs⟩)
            cases fvH with
            | uninit =>
              cases fvS with
              | uninit => exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
              | _ => cases hfv
            | scalar _ =>
              cases fvS with
              | scalar _ => exact finishOprojNonUninit rfl rfl
              | _ => cases hfv
            | erased =>
              cases fvS with
              | erased => exact finishOprojNonUninit rfl rfl
              | _ => cases hfv
            | resetTok _ =>
              cases fvS with
              | resetTok _ => exact finishOprojNonUninit rfl rfl
              | _ => cases hfv
            | ptr l1 =>
              cases l1 with
              | stack _ _ => cases fvS <;> cases hfv
              | heap _ =>
                cases fvS with
                | ptr l2 =>
                  cases l2 with
                  | stack _ _ => cases hfv
                  | heap _ => exact finishOprojNonUninit rfl rfl
                | _ => cases hfv
      | sproj byteIdx src =>
        have hsrc_ok : (!varSetMem src promoted || varSetMem src (liveEntries.map (·.var))) = true := by
          rcases hrhs_ok with ⟨hpe, _, _⟩ | ⟨_, hr⟩
          · subst hpe; rfl
          · unfold checkPromotedRhs at hr; exact hr
        unfold step; rw [hcH, hcodeS]; dsimp only []
        rcases readLiveCell_env_sim (framesH := sH.stackFrames) hheap henv hlive_sub hbor_outer hsrc_ok with
          ⟨hnH, hnS⟩ | ⟨n, hscH, hscS⟩ | ⟨vH, vS, err, hvH, hvS, _, _, hrH, hrS⟩ |
          ⟨vH, vS, cH, cS, hvH, hvS, _, _, hrH, hrS, _, hbytes, _⟩
        · rw [hnH, hnS]; exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
        · rw [hscH, hscS]; exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
        · rw [hvH, hvS]; dsimp only []; rw [hrH, hrS]; exact Or.inl ⟨err, rfl, rfl⟩
        · rw [hvH, hvS]; dsimp only []; rw [hrH, hrS]; dsimp only []
          rw [hbytes]
          cases cH.bytes[byteIdx]? with
          | none => exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
          | some b8 =>
            dsimp only []
            have henv' := envStackRel_bind_nonStack
              (vH := .scalar b8.toNat) (vS := .scalar b8.toNat)
              henv hlive_sub hxpF hxb rfl
            exact Or.inr (Or.inr ⟨_, _, rfl, rfl, hrawP, hnextEq, πHeap, topH, topS, remH, remS,
              outerProm, promoted, liveEntries, borrowedEntries,
              hfrH, hfrS, hfidEq, htopEmpty, hfidLt, hheap, henv', hprom_k, hbor_k, hcs⟩)
      | isShared src =>
        have hsrc_np : varSetMem src promoted = false := by
          rcases hrhs_ok with ⟨hpe, _, _⟩ | ⟨_, hr⟩
          · subst hpe; rfl
          · unfold checkPromotedRhs at hr; simpa using hr
        have hsrc_nb : findPromByVar borrowedEntries src = none := by
          apply findPromByVar_none_of_all_ne; intro b hb
          obtain ⟨_, hrb⟩ := hrhs_bor b hb; unfold checkBorrowedRhs at hrb
          intro heq; subst heq; simp [varSetMem] at hrb
        have hopt := envStackRel_lookup_nonStack henv hlive_sub hsrc_np hsrc_nb
        unfold step; rw [hcH, hcodeS]; dsimp only []
        cases gH : envLookup sH.env src <;> cases gS : envLookup sS.env src
        · exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
        · rw [gH, gS] at hopt; cases hopt
        · rw [gH, gS] at hopt; cases hopt
        · rename_i vH vS
          rw [gH, gS] at hopt; dsimp only []
          cases vH with
          | scalar _ | erased | uninit | resetTok _ =>
            cases vS <;> try (cases hopt; done)
            all_goals exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
          | ptr l1 =>
            cases l1 with
            | stack _ _ => cases vS <;> cases hopt
            | heap aH =>
              cases vS with
              | ptr l2 =>
                cases l2 with
                | stack _ _ => cases hopt
                | heap aS =>
                  obtain ⟨cH, cS, gcH, gcS, hrel⟩ := hheap.hheap aH aS hopt
                  unfold readLiveCell; dsimp only []
                  rw [gcH, gcS]; dsimp only []
                  have hc1 : (!cS.alive || cS.isResetShell) = (!cH.alive || cH.isResetShell) := by
                    rw [hrel.halive, hrel.hshell]
                  rw [hc1]
                  by_cases hbad : (!cH.alive || cH.isResetShell) = true
                  · simp only [hbad, ↓reduceIte]; exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
                  simp only [Bool.eq_false_iff.mpr hbad, Bool.false_eq_true, ↓reduceIte]
                  rw [hrel.hheader]
                  let flag : Nat := if cH.header == .heapRC 1 then 0 else 1
                  have henv' := envStackRel_bind_nonStack
                    (vH := .scalar flag) (vS := .scalar flag)
                    henv hlive_sub hxpF hxb rfl
                  exact Or.inr (Or.inr ⟨_, _, rfl, rfl, hrawP, hnextEq, πHeap, topH, topS, remH, remS,
                    outerProm, promoted, liveEntries, borrowedEntries,
                    hfrH, hfrS, hfidEq, htopEmpty, hfidLt, hheap, henv', hprom_k, hbor_k, hcs⟩)
              | _ => cases hopt
      | reset n src =>
        have hsrc_np : varSetMem src promoted = false := by
          rcases hrhs_ok with ⟨hpe, _, _⟩ | ⟨_, hr⟩
          · subst hpe; rfl
          · unfold checkPromotedRhs at hr; simpa using hr
        have hsrc_nb : findPromByVar borrowedEntries src = none := by
          apply findPromByVar_none_of_all_ne; intro b hb
          obtain ⟨_, hrb⟩ := hrhs_bor b hb; unfold checkBorrowedRhs at hrb
          intro heq; subst heq; simp [varSetMem] at hrb
        have hopt := envStackRel_lookup_nonStack henv hlive_sub hsrc_np hsrc_nb
        unfold step; rw [hcH, hcodeS]; dsimp only []
        cases gH : envLookup sH.env src <;> cases gS : envLookup sS.env src
        · exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
        · rw [gH, gS] at hopt; cases hopt
        · rw [gH, gS] at hopt; cases hopt
        · rename_i vH vS
          rw [gH, gS] at hopt
          cases vH with
          | scalar _ | erased | uninit | resetTok _ =>
            cases vS <;> try (cases hopt; done)
            all_goals exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
          | ptr l1 =>
            cases l1 with
            | stack _ _ => cases vS <;> cases hopt
            | heap aH =>
              cases vS with
              | ptr l2 =>
                cases l2 with
                | stack _ _ => cases hopt
                | heap aS =>
                  dsimp only []
                  obtain ⟨cH, cS, gcH, gcS, hrel⟩ := hheap.hheap aH aS hopt
                  rw [gcH, gcS]; dsimp only []
                  have hc1 : (!cS.alive || cS.isResetShell) = (!cH.alive || cH.isResetShell) := by
                    rw [hrel.halive, hrel.hshell]
                  rw [hc1]
                  by_cases hbad : (!cH.alive || cH.isResetShell) = true
                  · simp only [hbad, ↓reduceIte]; exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
                  simp only [Bool.eq_false_iff.mpr hbad, Bool.false_eq_true, ↓reduceIte]
                  have halH : cH.alive = true := by cases h1 : cH.alive <;> cases h2 : cH.isResetShell <;> simp_all
                  have hrsH : cH.isResetShell = false := by cases h1 : cH.alive <;> cases h2 : cH.isResetShell <;> simp_all
                  have hc2 : (cS.header != .heapRC 1) = (cH.header != .heapRC 1) := by rw [hrel.hheader]
                  rw [hc2]
                  by_cases hnot1 : (cH.header != .heapRC 1) = true
                  · simp only [hnot1, ↓reduceIte]; exact Or.inl ⟨.aliasedMutation, rfl, rfl⟩
                  simp only [Bool.eq_false_iff.mpr hnot1, Bool.false_eq_true, ↓reduceIte]
                  let shellH : ObjCell := {
                    cH with fields := List.replicate cH.fields.length .uninit, isResetShell := true }
                  let shellS : ObjCell := {
                    cS with fields := List.replicate cS.fields.length .uninit, isResetShell := true }
                  have hrelSh : HeapCellRel πHeap shellH shellS :=
                    ⟨hrel.halive, hrel.hheader, hrel.hkind, hrel.htag,
                     (fun _ hs => by cases hs), hrel.hbytes, hrel.hsecret, rfl⟩
                  let hShH := sH.heap.set aH shellH
                  let hShS := sS.heap.set aS shellS
                  have hsimSh : HeapStackSim πHeap (liveEntries ++ outerProm) hShH hShS sS.stackFrames :=
                    heapStackSim_set_heap hheap hopt hrelSh
                  rcases decFieldVals_sim hsimSh (hrel.hfields halH hrsH)
                      (countAlive_le_length hShH) (countAlive_le_length hShS) with
                    ⟨err, heH, heS⟩ | ⟨outH, outS, hoH, hoS, hheap'⟩
                  · rw [heH, heS]; exact Or.inl ⟨err, rfl, rfl⟩
                  · rw [hoH, hoS]; dsimp only []
                    have henv' := envStackRel_bind_nonStack
                      (vH := .resetTok aH) (vS := .resetTok aS)
                      henv hlive_sub hxpF hxb hopt
                    exact Or.inr (Or.inr ⟨_, _, rfl, rfl, hrawP, hnextEq, πHeap, topH, topS, remH, remS,
                      outerProm, promoted, liveEntries, borrowedEntries,
                      hfrH, hfrS, hfidEq, htopEmpty, hfidLt, hheap', henv', hprom_k, hbor_k, hcs⟩)
              | _ => cases hopt
      | reuse tok tag args scalarBytes =>
        have ⟨htok_np, hargs_np⟩ : varSetMem tok promoted = false ∧ argsNotInSet promoted args = true := by
          rcases hrhs_ok with ⟨hpe, _, _⟩ | ⟨_, hr⟩
          · subst hpe
            exact ⟨rfl, argsNotInSet_empty args⟩
          · unfold checkPromotedRhs at hr
            simp only [Bool.and_eq_true, Bool.not_eq_true'] at hr; exact hr
        have htok_nb : findPromByVar borrowedEntries tok = none := by
          apply findPromByVar_none_of_all_ne; intro b hb
          obtain ⟨_, hrb⟩ := hrhs_bor b hb; unfold checkBorrowedRhs at hrb
          simp only [Bool.and_eq_true] at hrb
          intro heq; subst heq; simp [varSetMem] at hrb
        have hargs_nb : ∀ b ∈ borrowedEntries, argsNotInSet [b.var] args = true := by
          intro b hb; obtain ⟨_, hrb⟩ := hrhs_bor b hb
          unfold checkBorrowedRhs at hrb; simp only [Bool.and_eq_true] at hrb; exact hrb.2
        have hopt := envStackRel_lookup_nonStack henv hlive_sub htok_np htok_nb
        unfold step; rw [hcH, hcodeS]; dsimp only []
        rcases evalArgsRaw_nonStack_sim henv hlive_sub hargs_np hargs_nb with
          ⟨hanH, hanS⟩ | ⟨vsH, vsS, hasH, hasS, hvs⟩
        · rw [hanH, hanS]
          refine Or.inl ⟨.useAfterFree, ?_, ?_⟩
          · cases envLookup sH.env tok with
            | none => rfl
            | some v => cases v <;> rfl
          · cases envLookup sS.env tok with
            | none => rfl
            | some v => cases v <;> rfl
        · rw [hasH, hasS]
          cases gH : envLookup sH.env tok <;> cases gS : envLookup sS.env tok
          · exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
          · rw [gH, gS] at hopt; cases hopt
          · rw [gH, gS] at hopt; cases hopt
          · rename_i vTH vTS
            rw [gH, gS] at hopt
            cases vTH with
            | scalar _ =>
              cases vTS with
              | scalar _ => exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
              | _ => cases hopt
            | erased | uninit =>
              cases vTS <;> try (cases hopt; done)
              all_goals exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
            | ptr l1 =>
              cases l1 with
              | stack _ _ => cases vTS <;> cases hopt
              | heap _ =>
                cases vTS with
                | ptr l2 =>
                  cases l2 with
                  | stack _ _ => cases hopt
                  | heap _ => exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
                | _ => cases hopt
            | resetTok aH =>
              cases vTS with
              | resetTok aS =>
                dsimp only []
                obtain ⟨cH, cS, gcH, gcS, hrel⟩ := hheap.hheap aH aS hopt
                rw [gcH, gcS]; dsimp only []
                have hc1 : (!cS.alive || !cS.isResetShell) = (!cH.alive || !cH.isResetShell) := by
                  rw [hrel.halive, hrel.hshell]
                rw [hc1]
                by_cases hbad : (!cH.alive || !cH.isResetShell) = true
                · simp only [hbad, ↓reduceIte]; exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
                simp only [Bool.eq_false_iff.mpr hbad, Bool.false_eq_true, ↓reduceIte]
                have hc2 : (cS.header != .heapRC 1) = (cH.header != .heapRC 1) := by rw [hrel.hheader]
                rw [hc2]
                by_cases hnot1 : (cH.header != .heapRC 1) = true
                · simp only [hnot1, ↓reduceIte]; exact Or.inl ⟨.aliasedMutation, rfl, rfl⟩
                simp only [Bool.eq_false_iff.mpr hnot1, Bool.false_eq_true, ↓reduceIte]
                rw [validateHeapStoredVals_sim hheap hvs]
                cases validateHeapStoredVals sH.heap vsH with
                | error e0 => exact Or.inl ⟨e0, rfl, rfl⟩
                | ok u0 =>
                  cases u0; dsimp only []
                  have hrelR : HeapCellRel πHeap
                      { cH with tag := tag, fields := vsH, bytes := scalarBytes, isResetShell := false }
                      { cS with tag := tag, fields := vsS, bytes := scalarBytes, isResetShell := false } :=
                    ⟨hrel.halive, hrel.hheader, hrel.hkind, rfl, fun _ _ => hvs, rfl, hrel.hsecret, rfl⟩
                  have hheap' := heapStackSim_set_heap hheap hopt hrelR
                  have henv' := envStackRel_bind_nonStack
                    (vH := .ptr (.heap aH)) (vS := .ptr (.heap aS))
                    henv hlive_sub hxpF hxb hopt
                  exact Or.inr (Or.inr ⟨_, _, rfl, rfl, hrawP, hnextEq, πHeap, topH, topS, remH, remS,
                    outerProm, promoted, liveEntries, borrowedEntries,
                    hfrH, hfrS, hfidEq, htopEmpty, hfidLt, hheap', henv', hprom_k, hbor_k, hcs⟩)
              | _ => cases hopt
      | call fnName args =>
        unfold step; rw [hcH, hcodeS]; dsimp only []
        have hfindS : findFn progS fnName =
            (findFn progH fnName).map (fun fn => lowerFnToStack layouts progH fn allowRecursive) :=
          findFn_lowerProgToStack layouts progH allowRecursive progH fnName
        rw [hfindS]
        cases hfind : findFn progH fnName with
        | none =>
          dsimp only [Option.map]
          cases evalArgsRaw sH.env args <;> cases evalArgsRaw sS.env args <;>
            exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
        | some callee =>
          dsimp only [Option.map]
          let calleeS := lowerFnToStack layouts progH callee allowRecursive
          let promotedCallee := discoverStackLocals layouts progH callee allowRecursive
          obtain ⟨hcal_params, hcal_body⟩ := lowerFnToStack_params_body layouts progH callee allowRecursive
          have ⟨hdisjCal, hpromCal⟩ :
              (∀ p ∈ callee.params, varSetMem p.id promotedCallee = false) ∧
              PromFrameInv layouts progH sS.nextFrameId promotedCallee []
                [] [] callee.body calleeS.body := by
            rcases discoverStackLocals_spec layouts progH callee allowRecursive with
              hnil | ⟨_, _, _, hnotP, hchkCal⟩
            · have heq_nil : promotedCallee = [] := hnil
              refine ⟨fun _ _ => by rw [heq_nil]; rfl, ?_⟩
              unfold PromFrameInv
              refine ⟨hcal_body, trivial, (fun _ hm => by cases hm), ?_⟩
              rw [heq_nil]
              exact Or.inl ⟨rfl, rfl, rfl, noRawStackOpsProg_findFn hrawP hfind,
                fun _ _ hl => by simp [jpLookup] at hl⟩
            · refine ⟨fun p hp => ?_, ?_⟩
              · cases hm : varSetMem p.id promotedCallee
                · rfl
                · have hnp := hnotP p.id hm
                  have hmp : varSetMem p.id (callee.params.map (·.id)) = true :=
                    List.contains_iff_mem.mpr (List.mem_map.mpr ⟨p, hp, rfl⟩)
                  rw [hmp] at hnp; simp at hnp
              · unfold PromFrameInv
                exact ⟨hcal_body, trivial, (fun _ hm => by cases hm),
                  Or.inr ⟨callee.name, [], hchkCal, .nil, (fun _ hm => by cases hm)⟩⟩
          have henvEmpty : EnvStackRel πHeap promotedCallee [] [] [] [] := by
            intro z
            simp only [findPromByVar]
            by_cases hzm : varSetMem z promotedCallee = true
            · simp [hzm]
            · simp [Bool.eq_false_iff.mpr hzm, envLookup, OptValHeapRel]
          by_cases hnoStackArgs :
              argsNotInSet promoted args = true ∧
              (∀ b ∈ borrowedEntries, argsNotInSet [b.var] args = true)
          · -- Subcase 1: No promoted or borrowed stack arguments passed to `call`
            rcases evalArgsRaw_nonStack_sim henv hlive_sub hnoStackArgs.1 hnoStackArgs.2 with
              ⟨hnH, hnS⟩ | ⟨vsH, vsS, hevH, hevS, hvs⟩
            · rw [hnH, hnS]; exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
            · rw [hevH, hevS]; dsimp only []
              rw [hcal_params, checkCalleeEntryParams_heap_sim (framesH := sH.stackFrames) hheap callee.params hvs]
              cases checkCalleeEntryParams sH.heap sH.stackFrames callee.params vsH with
              | error e0 => exact Or.inl ⟨e0, rfl, rfl⟩
              | ok u0 =>
                cases u0; dsimp only []
                have hps_np : callee.params.all (fun p => !varSetMem p.id promotedCallee) = true :=
                  List.all_eq_true.mpr (fun p hp => by simp [hdisjCal p hp])
                have hps_nb : ∀ b ∈ ([] : List LivePromEntry),
                    callee.params.all (fun p => !varSetMem p.id [b.var]) = true :=
                  fun _ hm => by cases hm
                rcases envStackRel_bindParams_nonStack (fun _ hm => by cases hm) hvs henvEmpty hps_np hps_nb with
                  ⟨hbnH, hbnS⟩ | ⟨cEnvH, cEnvS, hbsH, hbsS, henvCal⟩
                · rw [hbnH, hbnS]; exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
                · rw [hbsH, hbsS]; dsimp only []
                  let cFrameH : StackFrame := { frameId := sH.nextFrameId, slots := [] }
                  let cFrameS : StackFrame := { frameId := sS.nextFrameId, slots := [] }
                  have hheapCal : HeapStackSim πHeap ([] ++ (liveEntries ++ outerProm))
                      sH.heap sS.heap (cFrameS :: sS.stackFrames) := by
                    rw [hfrS]
                    exact {
                      hdomH := hheapS.hdomH
                      hinj := hheapS.hinj
                      hsurj := hheapS.hsurj
                      hheap := hheapS.hheap
                      hprom_disj := hheapS.hprom_disj
                      hprom_nodupH := hheapS.hprom_nodupH
                      hprom_nodupS := hheapS.hprom_nodupS
                      hprom_cells := fun d hd => by
                        dsimp only [List.nil_append] at hd
                        obtain ⟨cH0, cS0, gH0, gS0, hsl0⟩ := hheapS.hprom_cells d hd
                        have hd_lt : d.fidS < sS.nextFrameId := by
                          rcases List.mem_append.mp hd with hL | hO
                          · rw [(hliveProps d hL).1]; exact hfidLt
                          · exact Nat.lt_trans (callStackSim_outerProm_fid_lt hcs d hO) hfidLt
                        have hne : cFrameS.frameId ≠ d.fidS := by dsimp only [cFrameS]; omega
                        rw [← getStackCell_cons_ne cFrameS (topS :: remS) d.fidS d.slotS hne] at gS0
                        exact ⟨cH0, cS0, gH0, gS0, hsl0⟩
                      hframes_noSec := fun f hf c hci => by
                        cases hf with
                        | head => cases hci
                        | tail _ hft => exact hheapS.hframes_noSec f hft c hci
                    }
                  have hborCal : BorrowFrameInv progH (liveEntries ++ outerProm) promotedCallee [] [] callee.body :=
                    ⟨trivial, fun _ _ => rfl, fun _ hm => by cases hm⟩
                  have hcsCal : CallStackSim layouts progH πHeap (liveEntries ++ outerProm)
                      (topH :: remH) (topS :: remS)
                      ({ retVar := x, callerEnv := sH.env, callerJpEnv := sH.jpEnv,
                         callerFrameDepth := sH.stackFrames.length, contCode := k } :: sH.callStack)
                      ({ retVar := x, callerEnv := sS.env, callerJpEnv := sS.jpEnv,
                         callerFrameDepth := sS.stackFrames.length, contCode := lowerCodeToStack promoted k } :: sS.callStack)
                      cFrameS.frameId :=
                    .cons hfidEq htopEmpty hfidLt (by rw [hfrH]) (by rw [hfrS]) rfl hxpF hxb
                      henv hprom_k hbor_k hcs
                  exact Or.inr (Or.inr ⟨_, _, rfl, rfl, hrawP, by simp [hnextEq], πHeap,
                    cFrameH, cFrameS, topH :: remH, topS :: remS,
                    liveEntries ++ outerProm, promotedCallee, [], [],
                    by simp [cFrameH, hfrH], by simp [cFrameS, hfrS], hnextEq.symm, rfl,
                    Nat.lt_succ_self _, hheapCal, henvCal, hpromCal, hborCal, hcsCal⟩)
          · -- Subcase 2: At least one promoted or borrowed stack argument passed to `call`
            have ⟨hndCal, hlenCal, hargsOk, hfwdL, hfwdB⟩ :
                noDupParamIds callee.params = true ∧
                callee.params.length = args.length ∧
                (∀ a ∈ args, (match a with
                  | .var v => !varSetMem v promoted || varSetMem v (liveEntries.map (·.var))
                  | _ => true) = true) ∧
                (argsNotInSet (liveEntries.map (·.var)) args = true ∨
                 (∃ subL, collectForwardedBorrowParams callee.params args (liveEntries.map (·.var)) = some subL ∧
                   checkBorrowedCode progH.length progH subL callee.body = true)) ∧
                (∀ b ∈ borrowedEntries,
                  argsNotInSet [b.var] args = true ∨
                  (∃ fuelB' subB,
                    collectForwardedBorrowParams callee.params args [b.var] = some subB ∧
                    checkBorrowedCode fuelB' progH subB callee.body = true)) := by
              have hfwdB_all : ∀ b ∈ borrowedEntries,
                  argsNotInSet [b.var] args = true ∨
                  (∃ fuelB' subB,
                    collectForwardedBorrowParams callee.params args [b.var] = some subB ∧
                    checkBorrowedCode fuelB' progH subB callee.body = true ∧
                    noDupParamIds callee.params = true) := by
                intro b hb
                obtain ⟨fuelB, hrb⟩ := hrhs_bor b hb
                unfold checkBorrowedRhs at hrb
                by_cases hnb : argsNotInSet [b.var] args = true
                · exact Or.inl hnb
                · simp only [Bool.eq_false_iff.mpr hnb, Bool.false_eq_true, ↓reduceIte] at hrb
                  cases fuelB with
                  | zero => cases hrb
                  | succ fuelB' =>
                    rw [hfind] at hrb; dsimp only [] at hrb
                    simp only [Bool.and_eq_true] at hrb
                    cases hcol : collectForwardedBorrowParams callee.params args [b.var] with
                    | none => rw [hcol] at hrb; cases hrb.2
                    | some subB =>
                      rw [hcol] at hrb; dsimp only [] at hrb
                      rw [checkBorrowedRec_eq] at hrb
                      exact Or.inr ⟨fuelB', subB, rfl, hrb.2, hrb.1⟩
              by_cases hap : argsNotInSet promoted args = true
              · -- `argsNotInSet promoted args = true`, so some `b₀ ∈ borrowedEntries` has `argsNotInSet [b₀.var] args = false`
                have hexB : ∃ b₀ ∈ borrowedEntries, argsNotInSet [b₀.var] args = false := by
                  have hfindB : ∀ (bs : List LivePromEntry),
                      (∀ b ∈ bs, argsNotInSet [b.var] args = true) ∨
                      (∃ b₀ ∈ bs, argsNotInSet [b₀.var] args = false) := by
                    intro bs
                    induction bs with
                    | nil => exact Or.inl (fun _ h => by cases h)
                    | cons hd tl ih =>
                      cases ha_hd : argsNotInSet [hd.var] args with
                      | false => exact Or.inr ⟨hd, List.Mem.head _, ha_hd⟩
                      | true =>
                        rcases ih with hall | ⟨b₀, hm0, hf0⟩
                        · exact Or.inl (fun b hb => by cases hb with | head => exact ha_hd | tail _ hbt => exact hall b hbt)
                        · exact Or.inr ⟨b₀, List.Mem.tail _ hm0, hf0⟩
                  rcases hfindB borrowedEntries with hall | hex
                  · exfalso; exact hnoStackArgs ⟨hap, hall⟩
                  · exact hex
                obtain ⟨b₀, hmb0, hfb0⟩ := hexB
                rcases hfwdB_all b₀ hmb0 with htrue | ⟨_, subB0, hcol0, _, hnd0⟩
                · rw [hfb0] at htrue; cases htrue
                · have hlen0 := collectForwardedBorrowParams_length callee.params args [b₀.var] subB0 hcol0
                  have haL : argsNotInSet (liveEntries.map (·.var)) args = true :=
                    argsNotInSet_anti (fun u hu => by
                      obtain ⟨e, he, rfl⟩ := List.mem_map.mp (List.contains_iff_mem.mp hu)
                      exact hlive_sub e he) args hap
                  have hargsOk_triv : ∀ a ∈ args, (match a with
                      | .var v => !varSetMem v promoted || varSetMem v (liveEntries.map (·.var))
                      | _ => true) = true := by
                    have haux : ∀ (as : List Arg), argsNotInSet promoted as = true →
                        ∀ a ∈ as, (match a with
                          | .var v => !varSetMem v promoted || varSetMem v (liveEntries.map (·.var))
                          | _ => true) = true := by
                      intro as
                      induction as with
                      | nil => intro _ _ h; cases h
                      | cons a tl ih =>
                        intro hna a2 ha2
                        simp only [argsNotInSet, Bool.and_eq_true] at hna
                        cases ha2 with
                        | head =>
                          cases a with
                          | lit _ | erased => rfl
                          | var v => unfold argNotInSet at hna; simp [hna.1]
                        | tail _ htl => exact ih hna.2 a2 htl
                    exact haux args hap
                  exact ⟨hnd0, hlen0, hargsOk_triv, Or.inl haL,
                    fun b hb => (hfwdB_all b hb).elim Or.inl (fun ⟨f', s', hc, hck, _⟩ => Or.inr ⟨f', s', hc, hck⟩)⟩
              · -- `argsNotInSet promoted args = false`
                rcases hrhs_ok with ⟨hpe, _, _⟩ | ⟨selfName, hr⟩
                · subst hpe
                  exfalso; exact hap (argsNotInSet_empty args)
                · unfold checkPromotedRhs at hr
                  simp only [Bool.eq_false_iff.mpr hap, Bool.false_eq_true, ↓reduceIte,
                    Bool.and_eq_true, List.all_eq_true] at hr
                  rw [hfind] at hr; dsimp only [] at hr
                  simp only [Bool.and_eq_true] at hr
                  cases hcolL : collectForwardedBorrowParams callee.params args (liveEntries.map (·.var)) with
                  | none => rw [hcolL] at hr; cases hr.2.2
                  | some subL =>
                    rw [hcolL] at hr; dsimp only [] at hr
                    have hlenL := collectForwardedBorrowParams_length callee.params args (liveEntries.map (·.var)) subL hcolL
                    exact ⟨hr.2.1, hlenL, hr.1.1.1, Or.inr ⟨subL, rfl, hr.2.2⟩,
                      fun b hb => (hfwdB_all b hb).elim Or.inl (fun ⟨f', s', hc, hck, _⟩ => Or.inr ⟨f', s', hc, hck⟩)⟩
            rcases processCallParams_sim (framesH := sH.stackFrames) hheap henv hlive_sub hbor_outer
                (calleeBody := callee.body) (promotedCallee := promotedCallee)
                callee.params args [] [] []
                hlenCal hndCal hdisjCal (fun _ _ _ hm => by cases hm) trivial
                (fun _ _ => rfl) (fun _ hm => by cases hm) henvEmpty
                hargsOk hfwdL hfwdB with
              ⟨hnH, hnS⟩ | ⟨vsH, vsS, err, hevH, hevS, heH, heS⟩ |
              ⟨vsH, vsS, cEnvH, cEnvS, outBorrowed, hevH, hevS, hoH, hoS, hbH, hbS, hndO, hdisjO, hborO, henvCal⟩
            · rw [hnH, hnS]; exact Or.inl ⟨.useAfterFree, rfl, rfl⟩
            · rw [hevH, hevS]; dsimp only []; rw [hcal_params, heH, heS]; exact Or.inl ⟨err, rfl, rfl⟩
            · rw [hevH, hevS]; dsimp only []; rw [hcal_params, hoH, hoS]; dsimp only []; rw [hbH, hbS]; dsimp only []
              let cFrameH : StackFrame := { frameId := sH.nextFrameId, slots := [] }
              let cFrameS : StackFrame := { frameId := sS.nextFrameId, slots := [] }
              have hheapCal : HeapStackSim πHeap ([] ++ (liveEntries ++ outerProm))
                  sH.heap sS.heap (cFrameS :: sS.stackFrames) := by
                rw [hfrS]
                exact {
                  hdomH := hheapS.hdomH
                  hinj := hheapS.hinj
                  hsurj := hheapS.hsurj
                  hheap := hheapS.hheap
                  hprom_disj := hheapS.hprom_disj
                  hprom_nodupH := hheapS.hprom_nodupH
                  hprom_nodupS := hheapS.hprom_nodupS
                  hprom_cells := fun d hd => by
                    dsimp only [List.nil_append] at hd
                    obtain ⟨cH0, cS0, gH0, gS0, hsl0⟩ := hheapS.hprom_cells d hd
                    have hd_lt : d.fidS < sS.nextFrameId := by
                      rcases List.mem_append.mp hd with hL | hO
                      · rw [(hliveProps d hL).1]; exact hfidLt
                      · exact Nat.lt_trans (callStackSim_outerProm_fid_lt hcs d hO) hfidLt
                    have hne : cFrameS.frameId ≠ d.fidS := by dsimp only [cFrameS]; omega
                    rw [← getStackCell_cons_ne cFrameS (topS :: remS) d.fidS d.slotS hne] at gS0
                    exact ⟨cH0, cS0, gH0, gS0, hsl0⟩
                  hframes_noSec := fun f hf c hci => by
                    cases hf with
                    | head => cases hci
                    | tail _ hft => exact hheapS.hframes_noSec f hft c hci
                }
              have hborCal : BorrowFrameInv progH (liveEntries ++ outerProm) promotedCallee outBorrowed [] callee.body := by
                refine ⟨hndO, hdisjO, fun b hb => ?_⟩
                obtain ⟨horig, fuelB, hcb⟩ := hborO b hb
                exact ⟨horig, fuelB, hcb, fun _ _ hl => by simp [jpLookup] at hl⟩
              have hcsCal : CallStackSim layouts progH πHeap (liveEntries ++ outerProm)
                  (topH :: remH) (topS :: remS)
                  ({ retVar := x, callerEnv := sH.env, callerJpEnv := sH.jpEnv,
                     callerFrameDepth := sH.stackFrames.length, contCode := k } :: sH.callStack)
                  ({ retVar := x, callerEnv := sS.env, callerJpEnv := sS.jpEnv,
                     callerFrameDepth := sS.stackFrames.length, contCode := lowerCodeToStack promoted k } :: sS.callStack)
                  cFrameS.frameId :=
                .cons hfidEq htopEmpty hfidLt (by rw [hfrH]) (by rw [hfrS]) rfl hxpF hxb
                  henv hprom_k hbor_k hcs
              exact Or.inr (Or.inr ⟨_, _, rfl, rfl, hrawP, by simp [hnextEq], πHeap,
                cFrameH, cFrameS, topH :: remH, topS :: remS,
                liveEntries ++ outerProm, promotedCallee, [], outBorrowed,
                by simp [cFrameH, hfrH], by simp [cFrameS, hfrS], hnextEq.symm, rfl,
                Nat.lt_succ_self _, hheapCal, henvCal, hpromCal, hborCal, hcsCal⟩)

/-! ## Section 4: Multi-Step Bisimulation, `stack_alloc_sound`, and Positive/Negative Controls -/

/-- Backward multi-step reflection from stack-lowered execution `lowerProgToStack` to unlowered `progH`:
    1. Every `.stuck err` state reached by the lowered program is also reached by `progH`.
    2. Every `.halted vS hS` outcome reached by the lowered program corresponds to a `.halted vH hH`
       outcome of `progH` related by `ValHeapRel` (hence `NoStackPtr vS` and identical scalars) and `HeapStackSim`. -/
theorem stepsN_stack_backward {layouts : LayoutEnv} {progH : Prog}
    {allowRecursive : String → Bool} :
    ∀ (n : Nat) {sH sS : MachineState},
      MachineStackSim layouts progH sH sS →
      let progS := lowerProgToStack layouts progH allowRecursive
      (∀ err, stepsN progS n sS = .stuck err → ∃ m, stepsN progH m sH = .stuck err) ∧
      (∀ vS hS, stepsN progS n sS = .halted vS hS →
        ∃ m vH hH πOut allPromOut framesOut,
          stepsN progH m sH = .halted vH hH ∧
          ValHeapRel πOut vH vS ∧
          HeapStackSim πOut allPromOut hH hS framesOut)
  | 0, _, _, _ => by
    refine ⟨fun _ h => by simp [stepsN] at h, fun _ _ h => by simp [stepsN] at h⟩
  | n' + 1, sH, sS, hms => by
    dsimp only []
    obtain ⟨d, sH₁, π1, topH1, topS1, remH1, remS1, outer1, prom1, live1, bor1,
      hsteps, hnotEl, hrawP, hnextEq, hfrH1, hfrS1, hfidEq1, htopE1, hfidLt1,
      hheap1, henv1, hprom1, hbor1, hcs1⟩ :=
      unfold_elidedDels_go (rawDelPrefix sH.code) (Nat.le_refl _) hms
    have hadd := (stepsToNext_stepsN hsteps).1
    rcases lockstep_nonElided (allowRecursive := allowRecursive)
        hrawP hnextEq hfrH1 hfrS1 hfidEq1 htopE1 hfidLt1
        hheap1 henv1 hprom1 hbor1 hcs1 hnotEl with
      ⟨err0, hstH, hstS⟩ |
      ⟨vH0, vS0, hH0, hS0, πOut, allPromOut, framesOut, hhaH, hhaS, hvrel, hheapOut⟩ |
      ⟨sH', sS', hnxH, hnxS, hms'⟩
    · refine ⟨fun err h => ?_, fun vS hS h => ?_⟩
      · rw [stepsN_succ, hstS] at h
        injection h with ee; subst ee
        exact ⟨d + 1, by rw [hadd 1, stepsN_succ, hstH]⟩
      · rw [stepsN_succ, hstS] at h; cases h
    · refine ⟨fun err h => ?_, fun vS hS h => ?_⟩
      · rw [stepsN_succ, hhaS] at h; cases h
      · rw [stepsN_succ, hhaS] at h
        injection h with ev eh; subst ev; subst eh
        exact ⟨d + 1, vH0, hH0, πOut, allPromOut, framesOut,
          by rw [hadd 1, stepsN_succ, hhaH], hvrel, hheapOut⟩
    · obtain ⟨ih_stuck, ih_halt⟩ :=
        stepsN_stack_backward (allowRecursive := allowRecursive) n' hms'
      refine ⟨fun err h => ?_, fun vS hS h => ?_⟩
      · rw [stepsN_succ, hnxS] at h
        obtain ⟨m', hm'⟩ := ih_stuck err h
        exact ⟨d + (m' + 1), by rw [hadd (m' + 1), stepsN_succ, hnxH]; exact hm'⟩
      · rw [stepsN_succ, hnxS] at h
        obtain ⟨m', vH0, hH0, πOut, allPromOut, framesOut, hm', hvrel, hheapOut⟩ :=
          ih_halt vS hS h
        exact ⟨d + (m' + 1), vH0, hH0, πOut, allPromOut, framesOut,
          by rw [hadd (m' + 1), stepsN_succ, hnxH]; exact hm', hvrel, hheapOut⟩

/-- Forward multi-step simulation from unlowered `progH` to stack-lowered `lowerProgToStack`:
    every terminating execution of `progH` in `m` steps terminates in `n ≤ m` steps on the
    stack-lowered program with return values related by `ValHeapRel` and heaps related by `HeapStackSim`. -/
theorem stepsN_heap_forward_aux {layouts : LayoutEnv} {progH : Prog}
    {allowRecursive : String → Bool} :
    ∀ (bound m : Nat) {sH sS : MachineState} {vH : Val} {hH : Heap},
      m ≤ bound →
      MachineStackSim layouts progH sH sS →
      stepsN progH m sH = .halted vH hH →
      ∃ n vS hS πOut allPromOut framesOut,
        n ≤ m ∧
        stepsN (lowerProgToStack layouts progH allowRecursive) n sS = .halted vS hS ∧
        ValHeapRel πOut vH vS ∧
        HeapStackSim πOut allPromOut hH hS framesOut
  | 0, m, _, _, _, _, hm, _, hhalt => by
    have hm0 : m = 0 := by omega
    subst hm0; simp [stepsN] at hhalt
  | bound' + 1, m, sH, sS, vH, hH, hm, hms, hhalt => by
    obtain ⟨d, sH₁, π1, topH1, topS1, remH1, remS1, outer1, prom1, live1, bor1,
      hsteps, hnotEl, hrawP, hnextEq, hfrH1, hfrS1, hfidEq1, htopE1, hfidLt1,
      hheap1, henv1, hprom1, hbor1, hcs1⟩ :=
      unfold_elidedDels_go (rawDelPrefix sH.code) (Nat.le_refl _) hms
    obtain ⟨hadd, hlt_run⟩ := stepsToNext_stepsN hsteps
    cases Nat.lt_or_ge m d with
    | inl hlt =>
      obtain ⟨sMid, hrun⟩ := hlt_run m hlt
      rw [hrun] at hhalt; cases hhalt
    | inr hge =>
      have hm_eq : d + (m - d) = m := by omega
      rw [← hm_eq, hadd (m - d)] at hhalt
      cases hr : m - d with
      | zero =>
        rw [hr] at hhalt; simp [stepsN] at hhalt
      | succ r' =>
        rw [hr] at hhalt
        have hr'_le : r' ≤ bound' := by omega
        rcases lockstep_nonElided (allowRecursive := allowRecursive)
            hrawP hnextEq hfrH1 hfrS1 hfidEq1 htopE1 hfidLt1
            hheap1 henv1 hprom1 hbor1 hcs1 hnotEl with
          ⟨err0, hstH, _⟩ |
          ⟨vH0, vS0, hH0, hS0, πOut, allPromOut, framesOut, hhaH, hhaS, hvrel, hheapOut⟩ |
          ⟨sH', sS', hnxH, hnxS, hms'⟩
        · rw [stepsN_succ, hstH] at hhalt; cases hhalt
        · rw [stepsN_succ, hhaH] at hhalt
          injection hhalt with ev eh; subst ev; subst eh
          exact ⟨1, vS0, hS0, πOut, allPromOut, framesOut,
            by omega, by rw [stepsN_succ, hhaS], hvrel, hheapOut⟩
        · rw [stepsN_succ, hnxH] at hhalt
          obtain ⟨n', vS0, hS0, πOut, allPromOut, framesOut, hn'_le, hhaS', hvrel, hheapOut⟩ :=
            stepsN_heap_forward_aux (allowRecursive := allowRecursive) bound' r' hr'_le hms' hhalt
          exact ⟨n' + 1, vS0, hS0, πOut, allPromOut, framesOut,
            by omega, by rw [stepsN_succ, hnxS]; exact hhaS', hvrel, hheapOut⟩

theorem stepsN_heap_forward {layouts : LayoutEnv} {progH : Prog}
    {allowRecursive : String → Bool} {m : Nat} {sH sS : MachineState} {vH : Val} {hH : Heap}
    (hms : MachineStackSim layouts progH sH sS)
    (hhalt : stepsN progH m sH = .halted vH hH) :
    ∃ n vS hS πOut allPromOut framesOut,
      n ≤ m ∧
      stepsN (lowerProgToStack layouts progH allowRecursive) n sS = .halted vS hS ∧
      ValHeapRel πOut vH vS ∧
      HeapStackSim πOut allPromOut hH hS framesOut :=
  stepsN_heap_forward_aux m m (Nat.le_refl m) hms hhalt

private theorem getElem?_isSome_iff_lt {α : Type} :
    ∀ (xs : List α) (i : Nat), (∃ x, xs[i]? = some x) ↔ i < xs.length
  | [], _ => ⟨(fun ⟨_, h⟩ => by cases h), (fun h => by cases h)⟩
  | a :: _, 0 => ⟨(fun _ => Nat.zero_lt_succ _), (fun _ => ⟨a, rfl⟩)⟩
  | _ :: rest, i + 1 => by
    have ih := getElem?_isSome_iff_lt rest i
    exact ⟨fun ⟨x, h⟩ => Nat.succ_lt_succ (ih.mp ⟨x, h⟩),
           fun h => ih.mpr (Nat.lt_of_succ_lt_succ h)⟩

/-- Initial entry state `(mkEntryState fn heap₀ env₀)` satisfies `MachineStackSim` with its
    stack-lowered counterpart `(mkEntryState (lowerFnToStack layouts prog fn allowRecursive) heap₀ env₀)`
    for any well-formed Layer-1 `EntryArgsWF`. -/
theorem mkEntryState_stackSim {isNonDowngradeable : TypeTag → Bool}
    {layouts : LayoutEnv} {prog : Prog} {fn : FnDecl}
    {allowRecursive : String → Bool} {heap₀ : Heap} {env₀ : Env}
    (hrawP : noRawStackOpsProg prog = true)
    (hrawFn : noRawStackOpsCode fn.body = true)
    (hwf : EntryArgsWF isNonDowngradeable layouts fn heap₀ env₀) :
    MachineStackSim layouts prog
      (mkEntryState fn heap₀ env₀)
      (mkEntryState (lowerFnToStack layouts prog fn allowRecursive) heap₀ env₀) := by
  obtain ⟨τ₀, excl₀, shared₀, cs₀, _htyped₀, hmap_p, hbind₀, hbnd₀, hready₀⟩ := hwf
  let _ := τ₀; let _ := excl₀; let _ := shared₀; let _ := hmap_p
  let π₀ : Nat → Option Nat := fun a => if a < heap₀.length then some a else none
  have hval_safe : ∀ {v : Val}, ValHeapSafe heap₀.length v → ValHeapRel π₀ v v := by
    intro v hs
    cases v with
    | scalar _ => rfl
    | erased => trivial
    | resetTok _ | uninit => cases hs
    | ptr l =>
      cases l with
      | stack _ _ => cases hs
      | heap a =>
        have ha : a < heap₀.length := hs
        simp [ValHeapRel, π₀, ha]
  have hvals_safe : ∀ {vs : List Val},
      (∀ v ∈ vs, ValHeapSafe heap₀.length v) → ValsHeapRel π₀ vs vs := by
    intro vs
    induction vs with
    | nil => intro _; exact .nil
    | cons v r ih =>
      intro hall
      exact .cons (hval_safe (hall v (List.Mem.head _)))
                  (ih (fun u hu => hall u (List.Mem.tail _ hu)))
  let rootFrame : StackFrame := { frameId := 0, slots := [] }
  have hheap₀ : HeapStackSim π₀ [] heap₀ heap₀ [rootFrame] := {
    hdomH := fun aH aS hπ => by
      dsimp only [π₀] at hπ
      split at hπ
      · rename_i hlt; injection hπ with heq; subst heq; exact ⟨hlt, hlt⟩
      · cases hπ
    hinj := fun a1 a2 aS h1 h2 => by
      dsimp only [π₀] at h1 h2
      split at h1
      · split at h2
        · cases h1; cases h2; rfl
        · cases h2
      · cases h1
    hsurj := fun aS hlt => ⟨aS, by simp [π₀, hlt]⟩
    hheap := fun aH aS hπ => by
      dsimp only [π₀] at hπ
      split at hπ
      · rename_i hlt
        injection hπ with heq; subst heq
        obtain ⟨c, gc⟩ := (getElem?_isSome_iff_lt heap₀ aH).mpr hlt
        refine ⟨c, c, gc, gc, ⟨rfl, rfl, rfl, rfl, ?_, rfl, rfl, rfl⟩⟩
        intro hal hsh
        exact hvals_safe ((hbnd₀.1 aH c gc).1 ⟨hal, hsh⟩)
      · cases hπ
    hprom_disj := fun _ hm => by cases hm
    hprom_nodupH := trivial
    hprom_nodupS := trivial
    hprom_cells := fun _ hm => by cases hm
    hframes_noSec := fun f hf c hci => by
      cases hf with
      | head => cases hci
      | tail _ hnil => cases hnil
  }
  have hcs_vals : ValsHeapRel π₀ (cs₀.map (·.val)) (cs₀.map (·.val)) := by
    apply hvals_safe
    intro v hv
    obtain ⟨item, hm, rfl⟩ := List.mem_map.mp hv
    have hr := hready₀ item hm
    unfold CallReadyAtEnd at hr
    cases hty : item.param.ty with
    | scalar =>
      rw [hty] at hr; dsimp only [] at hr
      obtain ⟨nv, hnv⟩ := hr; rw [hnv]; trivial
    | obj tname =>
      rw [hty] at hr; dsimp only [] at hr
      obtain ⟨hval, _, ⟨c, gc, _, _⟩, _⟩ := hr
      rw [hval]
      exact (getElem?_isSome_iff_lt heap₀ item.addr).mp ⟨c, gc⟩
  let fnS := lowerFnToStack layouts prog fn allowRecursive
  let promoted := discoverStackLocals layouts prog fn allowRecursive
  obtain ⟨_hfn_params, hfn_body⟩ := lowerFnToStack_params_body layouts prog fn allowRecursive
  have ⟨hdisjP, hprom₀⟩ :
      (∀ p ∈ fn.params, varSetMem p.id promoted = false) ∧
      PromFrameInv layouts prog 0 promoted [] [] [] fn.body fnS.body := by
    rcases discoverStackLocals_spec layouts prog fn allowRecursive with
      hnil | ⟨_, _, _, hnotP, hchkFn⟩
    · have heq_nil : promoted = [] := hnil
      refine ⟨fun _ _ => by rw [heq_nil]; rfl, ?_⟩
      unfold PromFrameInv
      refine ⟨hfn_body, trivial, (fun _ hm => by cases hm), ?_⟩
      rw [heq_nil]
      exact Or.inl ⟨rfl, rfl, rfl, hrawFn, fun _ _ hl => by simp [jpLookup] at hl⟩
    · refine ⟨fun p hp => ?_, ?_⟩
      · cases hm : varSetMem p.id promoted
        · rfl
        · have hnp := hnotP p.id hm
          have hmp : varSetMem p.id (fn.params.map (·.id)) = true :=
            List.contains_iff_mem.mpr (List.mem_map.mpr ⟨p, hp, rfl⟩)
          rw [hmp] at hnp; simp at hnp
      · unfold PromFrameInv
        exact ⟨hfn_body, trivial, (fun _ hm => by cases hm),
          Or.inr ⟨fn.name, [], hchkFn, .nil, (fun _ hm => by cases hm)⟩⟩
  have henvEmpty : EnvStackRel π₀ promoted [] [] [] [] := by
    intro z
    simp only [findPromByVar]
    by_cases hzm : varSetMem z promoted = true
    · simp [hzm]
    · simp [Bool.eq_false_iff.mpr hzm, envLookup, OptValHeapRel]
  have hps_np : fn.params.all (fun p => !varSetMem p.id promoted) = true :=
    List.all_eq_true.mpr (fun p hp => by simp [hdisjP p hp])
  have hps_nb : ∀ b ∈ ([] : List LivePromEntry),
      fn.params.all (fun p => !varSetMem p.id [b.var]) = true :=
    fun _ hm => by cases hm
  have henv₀ : EnvStackRel π₀ promoted [] [] env₀ env₀ := by
    rcases envStackRel_bindParams_nonStack (fun _ hm => by cases hm)
        hcs_vals henvEmpty hps_np hps_nb with
      ⟨hbnH, _⟩ | ⟨eH, eS, hbH, hbS, hrel⟩
    · rw [hbind₀] at hbnH; cases hbnH
    · rw [hbind₀] at hbH hbS
      injection hbH with eeH; injection hbS with eeS
      subst eeH; subst eeS; exact hrel
  have hbor₀ : BorrowFrameInv prog [] promoted [] [] fn.body :=
    ⟨trivial, fun _ _ => rfl, fun _ hm => by cases hm⟩
  exact ⟨hrawP, rfl, π₀, rootFrame, rootFrame, [], [], [], promoted, [], [],
    rfl, rfl, rfl, rfl, Nat.zero_lt_one, hheap₀, henv₀, hprom₀, hbor₀, .nil 0⟩

/-- **Layer 2 Master Soundness Theorem (`stack_alloc_sound`)**:
    For any Layer-1 ownership-verified impure-LCNF program `prog` and function `fn` with no raw
    pre-lowered stack instructions, lowering non-escaping fixed-layout `allocCtor` + `del`/`dec`
    allocations to lexical stack-frame `sallocCtor` (`m_rc = 0`, `HeaderKind.nonHeapZeroRC`) +
    automatic lexical frame pop (`lowerProgToStack` / `lowerFnToStack`):
    1. **Never** reaches `.stuck .danglingStackEscape` (nor `.useAfterFree`, `.doubleFree`,
       or `.aliasedMutation`) at any step count `fuel`.
    2. **Forward Return-Value Preservation**: every halting execution of `prog` halts in at most
       as many steps on `lowerProgToStack` with return values related by `ValHeapRel` (hence
       `NoStackPtr` and exact literal equality on all scalars).
    3. **Backward Return-Value Preservation**: every halting execution of `lowerProgToStack`
       corresponds to a halting execution of `prog` with return values related by `ValHeapRel`. -/
theorem stack_alloc_sound {isNonDowngradeable : TypeTag → Bool} {layouts : LayoutEnv}
    {prog : Prog} {fn : FnDecl} {heap₀ : Heap} {env₀ : Env}
    (allowRecursive : String → Bool := fun _ => false)
    (hprog : checkProgram isNonDowngradeable layouts prog false = [])
    (hfn : checkFnDecl isNonDowngradeable layouts prog fn false = [])
    (hrawP : noRawStackOpsProg prog = true)
    (hrawFn : noRawStackOpsCode fn.body = true)
    (hwf : EntryArgsWF isNonDowngradeable layouts fn heap₀ env₀) :
    let progS := lowerProgToStack layouts prog allowRecursive
    let fnS := lowerFnToStack layouts prog fn allowRecursive
    let sH₀ := mkEntryState fn heap₀ env₀
    let sS₀ := mkEntryState fnS heap₀ env₀
    (∀ fuel,
      stepsN progS fuel sS₀ ≠ .stuck .danglingStackEscape ∧
      stepsN progS fuel sS₀ ≠ .stuck .useAfterFree ∧
      stepsN progS fuel sS₀ ≠ .stuck .doubleFree ∧
      stepsN progS fuel sS₀ ≠ .stuck .aliasedMutation) ∧
    (∀ m vH hH,
      stepsN prog m sH₀ = .halted vH hH →
      ∃ n vS hS πOut,
        n ≤ m ∧
        stepsN progS n sS₀ = .halted vS hS ∧
        ValHeapRel πOut vH vS ∧
        NoStackPtr vS) ∧
    (∀ n vS hS,
      stepsN progS n sS₀ = .halted vS hS →
      ∃ m vH hH πOut,
        stepsN prog m sH₀ = .halted vH hH ∧
        ValHeapRel πOut vH vS ∧
        NoStackPtr vS) := by
  dsimp only []
  have hms₀ : MachineStackSim layouts prog
      (mkEntryState fn heap₀ env₀)
      (mkEntryState (lowerFnToStack layouts prog fn allowRecursive) heap₀ env₀) :=
    mkEntryState_stackSim hrawP hrawFn hwf
  refine ⟨?_, ?_, ?_⟩
  · intro fuel
    have hback := (stepsN_stack_backward (allowRecursive := allowRecursive) fuel hms₀).1
    have hnot : ∀ err, err ≠ .unwipedSecret →
        stepsN (lowerProgToStack layouts prog allowRecursive) fuel
          (mkEntryState (lowerFnToStack layouts prog fn allowRecursive) heap₀ env₀) ≠ .stuck err := by
      intro err hne hstS
      obtain ⟨m, hstH⟩ := hback err hstS
      exact hne (ownership_check_sound hprog hfn hwf m err hstH)
    exact ⟨hnot .danglingStackEscape (by decide),
           hnot .useAfterFree (by decide),
           hnot .doubleFree (by decide),
           hnot .aliasedMutation (by decide)⟩
  · intro m vH hH hhaltH
    obtain ⟨n, vS, hS, πOut, _, _, hn_le, hhaltS, hvrel, _⟩ :=
      stepsN_heap_forward (allowRecursive := allowRecursive) hms₀ hhaltH
    exact ⟨n, vS, hS, πOut, hn_le, hhaltS, hvrel, valHeapRel_noStackPtr hvrel⟩
  · intro n vS hS hhaltS
    obtain ⟨m, vH, hH, πOut, _, _, hhaltH, hvrel, _⟩ :=
      (stepsN_stack_backward (allowRecursive := allowRecursive) n hms₀).2 vS hS hhaltS
    exact ⟨m, vH, hH, πOut, hhaltH, hvrel, valHeapRel_noStackPtr hvrel⟩

/-- Scalar return-value equivalence corollary of `stack_alloc_sound`:
    the stack-lowered program halts with `.scalar k` iff the unlowered program halts with `.scalar k`. -/
theorem stack_alloc_scalar_equiv {isNonDowngradeable : TypeTag → Bool} {layouts : LayoutEnv}
    {prog : Prog} {fn : FnDecl} {heap₀ : Heap} {env₀ : Env}
    (allowRecursive : String → Bool := fun _ => false)
    (hprog : checkProgram isNonDowngradeable layouts prog false = [])
    (hfn : checkFnDecl isNonDowngradeable layouts prog fn false = [])
    (hrawP : noRawStackOpsProg prog = true)
    (hrawFn : noRawStackOpsCode fn.body = true)
    (hwf : EntryArgsWF isNonDowngradeable layouts fn heap₀ env₀)
    (k : Nat) :
    (∃ m hH, stepsN prog m (mkEntryState fn heap₀ env₀) = .halted (.scalar k) hH) ↔
    (∃ n hS,
      stepsN (lowerProgToStack layouts prog allowRecursive) n
        (mkEntryState (lowerFnToStack layouts prog fn allowRecursive) heap₀ env₀) =
        .halted (.scalar k) hS) := by
  have ⟨_, hfwd, hbwd⟩ := stack_alloc_sound allowRecursive hprog hfn hrawP hrawFn hwf
  constructor
  · rintro ⟨m, hH, hm⟩
    obtain ⟨n, vS, hS, πOut, _, hn, hvrel, _⟩ := hfwd m (.scalar k) hH hm
    cases vS with
    | scalar k' =>
      have heq : k = k' := hvrel
      subst heq; exact ⟨n, hS, hn⟩
    | _ => cases hvrel
  · rintro ⟨n, hS, hn⟩
    obtain ⟨m, vH, hH, πOut, hm, hvrel, _⟩ := hbwd n (.scalar k) hS hn
    cases vH with
    | scalar k' =>
      have heq : k' = k := hvrel
      subst heq; exact ⟨m, hH, hm⟩
    | ptr l => cases l <;> cases hvrel
    | _ => cases hvrel

/-- **Layer 2 Total Safety Theorem (`stack_alloc_total_safety`)**:
    When no cell in `heap₀`, `prog`, or `fn` sets `ObjCell.secret = true`, the stack-lowered program
    NEVER reaches `.stuck err` for ANY `err : ErrorKind` (all 5 `ErrorKind`s excluded). -/
theorem stack_alloc_total_safety {isNonDowngradeable : TypeTag → Bool} {layouts : LayoutEnv}
    {prog : Prog} {fn : FnDecl} {heap₀ : Heap} {env₀ : Env}
    (allowRecursive : String → Bool := fun _ => false)
    (hprog : checkProgram isNonDowngradeable layouts prog false = [])
    (hfn : checkFnDecl isNonDowngradeable layouts prog fn false = [])
    (hrawP : noRawStackOpsProg prog = true)
    (hrawFn : noRawStackOpsCode fn.body = true)
    (hwf : EntryArgsWF isNonDowngradeable layouts fn heap₀ env₀)
    (hprog_ns : Prog.noSecret prog = true)
    (hfn_ns : fn.body.noSecret = true)
    (hheap_ns : HeapNoSecret heap₀)
    (fuel : Nat) (err : ErrorKind) :
    stepsN (lowerProgToStack layouts prog allowRecursive) fuel
      (mkEntryState (lowerFnToStack layouts prog fn allowRecursive) heap₀ env₀) ≠ .stuck err := by
  intro hstS
  have hms₀ := mkEntryState_stackSim (allowRecursive := allowRecursive) hrawP hrawFn hwf
  obtain ⟨m, hstH⟩ := (stepsN_stack_backward (allowRecursive := allowRecursive) fuel hms₀).1 err hstS
  exact ownership_check_total_safety hprog hfn hwf hprog_ns hfn_ns hheap_ns m err hstH

/-! ### Raw Impure-LCNF Translation Bridge Satisfies `noRawStackOpsCode` -/

theorem translateRawLetValue_noRawStackOps (v : RawLCNFLetValue) :
    noRawStackOpsRhs (translateRawLetValue v) = true := by
  cases v <;> rfl

mutual
theorem translateRawAlts_noRawStackOps :
    ∀ (alts : RawLCNFAlts),
      noRawStackOpsAlts (translateRawAlts alts).1 = true ∧
      noRawStackOpsOpt (translateRawAlts alts).2 = true
  | .nil => ⟨rfl, rfl⟩
  | .cons (.ctorAlt _ c) rest => by
    obtain ⟨h1, h2⟩ := translateRawAlts_noRawStackOps rest
    have hc := translateRawCode_noRawStackOps c
    unfold translateRawAlts
    cases htr : translateRawAlts rest with
    | mk a d =>
      rw [htr] at h1 h2
      dsimp only [] at h1 h2 ⊢
      exact ⟨by simp [noRawStackOpsAlts, hc, h1], h2⟩
  | .cons (.defaultAlt c) rest => by
    obtain ⟨h1, _⟩ := translateRawAlts_noRawStackOps rest
    have hc := translateRawCode_noRawStackOps c
    unfold translateRawAlts
    cases htr : translateRawAlts rest with
    | mk a d =>
      rw [htr] at h1
      dsimp only [] at h1 ⊢
      exact ⟨h1, by simp [noRawStackOpsOpt, hc]⟩

theorem translateRawCode_noRawStackOps :
    ∀ (c : RawLCNFCode), noRawStackOpsCode (translateRawCode c) = true
  | .letDecl _ _ _ val k => by
    simp [translateRawCode, noRawStackOpsCode,
      translateRawLetValue_noRawStackOps val, translateRawCode_noRawStackOps k]
  | .jpDecl _ _ val k => by
    simp [translateRawCode, noRawStackOpsCode,
      translateRawCode_noRawStackOps val, translateRawCode_noRawStackOps k]
  | .jmp _ _ | .returnVar _ | .unreach => rfl
  | .cases _ alts => by
    obtain ⟨h1, h2⟩ := translateRawAlts_noRawStackOps alts
    unfold translateRawCode
    cases htr : translateRawAlts alts with
    | mk a d =>
      rw [htr] at h1 h2
      simp [noRawStackOpsCode, h1, h2]
  | .oset _ _ _ k | .sset _ _ _ k | .setTag _ _ k
  | .inc _ _ _ k | .dec _ _ _ k | .del _ k => by
    simp [translateRawCode, noRawStackOpsCode, translateRawCode_noRawStackOps k]
end

theorem translateRawLCNFDecl_noRawStackOps (d : RawLCNFDecl) :
    noRawStackOpsCode (translateRawLCNFDecl d).body = true :=
  translateRawCode_noRawStackOps d.body

/-! ## Section 5: Executable Positive & Negative-Control Suite -/

def stackTestLayouts : LayoutEnv :=
  [ ("Box",    { fields := [], numBytes := 1 })
  , ("Pair64", { fields := [], numBytes := 16 })
  , ("Holder", { fields := [(.obj "Box", .unique)], numBytes := 0 })
  , ("Big60",  { fields := [], numBytes := 480 }) ]

/-- Read-only `@&` borrowed callee (`sumPair64 (p : @& Pair64)`). -/
def fnSumPair64 : FnDecl := {
  name := "sumPair64"
  params := [{ id := 1, ty := .obj "Pair64", own := .borrowed, lends := true }]
  resultOwn := .shared
  resultTy := .scalar
  body :=
    .letBind 2 .shared .scalar (.sproj 0 1)
    (.letBind 3 .shared .scalar (.sproj 1 1)
    (.letBind 4 .shared .scalar (.binOp .add (.var 2) (.var 3))
    (.ret 4)))
}

/-- Caller allocating a non-escaping `Pair64`, borrowing it via `@&` to `sumPair64`, and dropping via `dec`. -/
def fnUsePairStack : FnDecl := {
  name := "usePairStack"
  params := []
  resultOwn := .shared
  resultTy := .scalar
  body :=
    .letBind 10 .unique (.obj "Pair64")
      (.allocCtor 0 [] [19, 23, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] false)
    (.letBind 11 .shared .scalar (.call "sumPair64" [.var 10])
    (.dec 10 1 true
    (.ret 11)))
}

def progPairStack : Prog := [fnSumPair64, fnUsePairStack]

def isHaltedScalarWithHeapLen (o : ExecOutcome) (expectedVal expectedHeapLen : Nat) : Bool :=
  match o with
  | .halted (.scalar n) h => (n == expectedVal) && (h.length == expectedHeapLen)
  | _ => false

/-- Positive control 1 (`usePairStack` + `@&` `sumPair64`):
    1. Accepted by Layer 1 `checkProgram`,
    2. `discoverStackLocals` promotes binder `10` (`Pair64`),
    3. Both unlowered and stack-lowered executions return `.scalar 42`, and the stack-lowered
       execution finishes with **`finalHeap = []` (`0` heap allocations)**. -/
theorem pos_control_stack_alloc_borrow :
    checkProgram layer1NonDowngrade stackTestLayouts progPairStack false = [] ∧
    discoverStackLocals stackTestLayouts progPairStack fnUsePairStack = [10] ∧
    (∃ hH, hH.length = 1 ∧
      stepsN progPairStack 20 (mkEntryState fnUsePairStack [] []) = .halted (.scalar 42) hH) ∧
    stepsN (lowerProgToStack stackTestLayouts progPairStack) 20
      (mkEntryState (lowerFnToStack stackTestLayouts progPairStack fnUsePairStack) [] []) =
      .halted (.scalar 42) [] := by
  refine ⟨by decide, by decide, ?_, by decide⟩
  have hok : isHaltedScalarWithHeapLen
      (stepsN progPairStack 20 (mkEntryState fnUsePairStack [] [])) 42 1 = true := by decide
  cases h : stepsN progPairStack 20 (mkEntryState fnUsePairStack [] []) with
  | running _ | stuck _ => rw [h] at hok; cases hok
  | halted v finalH =>
    rw [h] at hok
    cases v with
    | scalar n =>
      unfold isHaltedScalarWithHeapLen at hok
      simp only [Bool.and_eq_true, beq_iff_eq] at hok
      exact ⟨finalH, hok.2, hok.1 ▸ rfl⟩
    | _ => unfold isHaltedScalarWithHeapLen at hok; cases hok

/-- Tail-recursive `jp`/`jmp` loop allocating, mutating, reading, and freeing an in-loop temporary
    `Box` (`id = 10`) on every iteration (`i = 1, 2, 3`, returning `1 + 2 + 3 = 6`). -/
def fnLoopTemp : FnDecl := {
  name := "loopTemp"
  params := []
  resultOwn := .shared
  resultTy := .scalar
  body :=
    .letBind 20 .shared .scalar (.lit 3)
    (.letBind 21 .shared .scalar (.lit 1)
    (.letBind 22 .shared .scalar (.lit 0)
    (.jp 1 [{ id := 1, ty := .scalar, own := .shared },
            { id := 2, ty := .scalar, own := .shared }]
      (.letBind 3 .shared .scalar (.binOp .lt (.var 20) (.var 1))
       (.cases 3 (.cons 0
         (.letBind 10 .unique (.obj "Box") (.allocCtor 0 [] [0] false)
          (.sset 10 0 1
          (.letBind 11 .shared .scalar (.sproj 0 10)
          (.del 10
          (.letBind 12 .shared .scalar (.binOp .add (.var 2) (.var 11))
          (.letBind 13 .shared .scalar (.binOp .add (.var 1) (.lit 1))
          (.jmp 1 [.var 13, .var 12])))))))
         .nil) (.some (.ret 2))))
      (.jmp 1 [.var 21, .var 22]))))
}

/-- Positive control 2 (per-site `jp` loop safety — in-loop temporary promoted!):
    `fnLoopTemp` contains a looping `jp` back-edge, yet `discoverStackLocals` promotes the in-loop
    temporary `10` (`entryLive = []` across `jp 1`), and running 3 loop iterations produces
    `.scalar 6` with **`finalHeap = []` (`0` heap allocations across all 3 iterations)**! -/
theorem pos_control_in_loop_temp_promoted :
    discoverStackLocals stackTestLayouts [fnLoopTemp] fnLoopTemp = [10] ∧
    stepsN (lowerProgToStack stackTestLayouts [fnLoopTemp]) 60
      (mkEntryState (lowerFnToStack stackTestLayouts [fnLoopTemp] fnLoopTemp) [] []) =
      .halted (.scalar 6) [] := by
  decide

/-- Loop-carried outer candidate (`id = 5`) allocated BEFORE `jp 1` and read across loop back-edges,
    paired in the same function with an in-loop temporary (`id = 10`) dropped before `jmp 1`. -/
def fnLoopCarriedAndInner : FnDecl := {
  name := "loopCarriedAndInner"
  params := []
  resultOwn := .shared
  resultTy := .scalar
  body :=
    .letBind 5 .unique (.obj "Box") (.allocCtor 0 [] [10] false)
    (.letBind 20 .shared .scalar (.lit 2)
    (.letBind 21 .shared .scalar (.lit 1)
    (.letBind 22 .shared .scalar (.lit 0)
    (.jp 1 [{ id := 1, ty := .scalar, own := .shared },
            { id := 2, ty := .scalar, own := .shared }]
      (.letBind 3 .shared .scalar (.binOp .lt (.var 20) (.var 1))
       (.cases 3 (.cons 0
         (.letBind 6 .shared .scalar (.sproj 0 5)
          (.letBind 10 .unique (.obj "Box") (.allocCtor 0 [] [0] false)
          (.sset 10 0 6
          (.letBind 11 .shared .scalar (.sproj 0 10)
          (.del 10
          (.letBind 12 .shared .scalar (.binOp .add (.var 2) (.var 11))
          (.letBind 13 .shared .scalar (.binOp .add (.var 1) (.lit 1))
          (.jmp 1 [.var 13, .var 12]))))))))
         .nil)
         (.some (.del 5 (.ret 2)))))
      (.jmp 1 [.var 21, .var 22])))))
}

/-- Negative/mixed control 3 (per-site `jp` loop safety — outer loop-carried allocation `5` stays on
    the heap because `5 ∈ entryLive` across `jp 1`'s back-edge, while in-loop temporary `10` in the
    same function IS promoted to `.stackLocal`!). -/
theorem neg_control_loop_carried_stays_on_heap :
    discoverStackLocals stackTestLayouts [fnLoopCarriedAndInner] fnLoopCarriedAndInner = [10] := by
  decide

/-- Helper constructing `k` sequential non-escaping `Big60` (`61` stack words each) allocations. -/
def mkBig60Chain : Nat → VarId → Code
  | 0, accVar => .ret accVar
  | k + 1, accVar =>
    let boxId := 100 + k
    let valId := 200 + k
    let nextAcc := 300 + k
    .letBind boxId .unique (.obj "Big60") (.allocCtor 0 [] (List.replicate 480 1) false)
    (.letBind valId .shared .scalar (.sproj 0 boxId)
    (.del boxId
    (.letBind nextAcc .shared .scalar (.binOp .add (.var accVar) (.var valId))
    (mkBig60Chain k nextAcc))))

def fnNineBig60 : FnDecl := {
  name := "nineBig60"
  params := []
  resultOwn := .shared
  resultTy := .scalar
  body := .letBind 1 .shared .scalar (.lit 0) (mkBig60Chain 9 1)
}

set_option maxRecDepth 32768 in
/-- Positive control 4 (per-function 512-word stack frame budget cap):
    Each `Big60` slot occupies `layoutStackWords = 1 + 60 = 61` words (`60 ≤ maxStackCtorWords = 64`).
    Out of 9 eligible allocations (`9 * 61 = 549 > 512`), `discoverStackLocals` greedily promotes
    the first 8 (`8 * 61 = 488 ≤ maxStackFrameWords = 512`) and leaves the 9th on the heap. -/
theorem pos_control_frame_budget_cap :
    (discoverStackLocals stackTestLayouts [fnNineBig60] fnNineBig60).length = 8 ∧
    totalPromotedWords stackTestLayouts fnNineBig60.body
      (discoverStackLocals stackTestLayouts [fnNineBig60] fnNineBig60) = 488 := by
  decide

/-- Direct recursive function allocating a non-escaping `Box` (`id = 10`) in each frame. -/
def fnRecBox : FnDecl := {
  name := "recBox"
  params := [{ id := 1, ty := .scalar, own := .shared }]
  resultOwn := .shared
  resultTy := .scalar
  body :=
    .cases 1 (.cons 0 (.ret 1) .nil)
      (.some
        (.letBind 10 .unique (.obj "Box") (.allocCtor 0 [] [1] false)
        (.letBind 11 .shared .scalar (.sproj 0 10)
        (.del 10
        (.letBind 12 .shared .scalar (.binOp .sub (.var 1) (.var 11))
        (.letBind 13 .shared .scalar (.call "recBox" [.var 12])
        (.ret 13)))))))
}

/-- Positive/negative control 5 (recursive-SCC guard + `allowRecursive` opt-in):
    `fnRecBox` is detected as recursive (`isFnInRecursiveSCC = true`), skipped by default
    (`discoverStackLocals = []`), and safely promoted (`= [10]`) when opted in via `allowRecursive`. -/
theorem pos_control_recursive_scc_guard :
    isFnInRecursiveSCC [fnRecBox] fnRecBox = true ∧
    discoverStackLocals stackTestLayouts [fnRecBox] fnRecBox = [] ∧
    discoverStackLocals stackTestLayouts [fnRecBox] fnRecBox (fun nm => nm == "recBox") = [10] := by
  decide

/-- Concrete escaping program 1: returning a `.stackLocal` pointer directly from its frame. -/
def fnBadStackReturnRaw : FnDecl := {
  name := "badStackReturnRaw"
  params := []
  resultOwn := .unique
  resultTy := .obj "Box"
  body :=
    .letBind 1 .unique (.obj "Box") (.sallocCtor 0 [] [7] false)
    (.ret 1)
}

def fnUnloweredReturnEscape : FnDecl := {
  name := "unloweredReturnEscape"
  params := []
  resultOwn := .unique
  resultTy := .obj "Box"
  body :=
    .letBind 1 .unique (.obj "Box") (.allocCtor 0 [] [7] false)
    (.ret 1)
}

/-- Negative control 6 (returning a `.stackLocal` pointer):
    1. Executing `sallocCtor` + `ret` reaches `.stuck .danglingStackEscape` on `ImpureSemantics`,
    2. `discoverStackLocals` rejects `fnUnloweredReturnEscape` (`= []`), keeping returned objects on heap. -/
theorem neg_control_stack_return_escape :
    stepsN [fnBadStackReturnRaw] 5 (mkEntryState fnBadStackReturnRaw [] []) =
      .stuck .danglingStackEscape ∧
    discoverStackLocals stackTestLayouts [fnUnloweredReturnEscape] fnUnloweredReturnEscape = [] := by
  decide

/-- Concrete escaping program 2: storing a `.stackLocal` pointer into a heap constructor field (`oset` / `allocCtor`). -/
def fnBadStackHeapStoreRaw : FnDecl := {
  name := "badStackHeapStoreRaw"
  params := []
  resultOwn := .unique
  resultTy := .obj "Holder"
  body :=
    .letBind 1 .unique (.obj "Box") (.sallocCtor 0 [] [9] false)
    (.letBind 2 .unique (.obj "Holder") (.allocCtor 0 [.var 1] [] false)
    (.ret 2))
}

def fnUnloweredHeapStoreEscape : FnDecl := {
  name := "unloweredHeapStoreEscape"
  params := []
  resultOwn := .unique
  resultTy := .obj "Holder"
  body :=
    .letBind 1 .unique (.obj "Box") (.allocCtor 0 [] [9] false)
    (.letBind 2 .unique (.obj "Holder") (.allocCtor 0 [.var 1] [] false)
    (.del 1
    (.ret 2)))
}

/-- Negative control 7 (storing a `.stackLocal` pointer into heap memory):
    1. Storing a `.stackLocal` pointer into an `allocCtor` heap field reaches `.stuck .danglingStackEscape`,
    2. `discoverStackLocals` rejects `fnUnloweredHeapStoreEscape` (`= []`). -/
theorem neg_control_stack_heap_store_escape :
    stepsN [fnBadStackHeapStoreRaw] 5 (mkEntryState fnBadStackHeapStoreRaw [] []) =
      .stuck .danglingStackEscape ∧
    discoverStackLocals stackTestLayouts [fnUnloweredHeapStoreEscape] fnUnloweredHeapStoreEscape = [] := by
  decide

/-- Callee taking an owned `@*` (`ParamOwn.unique`) `Box` parameter and freeing it via `del`. -/
def fnConsumeOwnedBox : FnDecl := {
  name := "consumeOwnedBox"
  params := [{ id := 1, ty := .obj "Box", own := .unique, lends := false }]
  resultOwn := .shared
  resultTy := .scalar
  body :=
    .letBind 2 .shared .scalar (.sproj 0 1)
    (.del 1
    (.ret 2))
}

def fnBadStackOwnedCallRaw : FnDecl := {
  name := "badStackOwnedCallRaw"
  params := []
  resultOwn := .shared
  resultTy := .scalar
  body :=
    .letBind 10 .unique (.obj "Box") (.sallocCtor 0 [] [5] false)
    (.letBind 11 .shared .scalar (.call "consumeOwnedBox" [.var 10])
    (.ret 11))
}

def fnUnloweredOwnedCallEscape : FnDecl := {
  name := "unloweredOwnedCallEscape"
  params := []
  resultOwn := .shared
  resultTy := .scalar
  body :=
    .letBind 10 .unique (.obj "Box") (.allocCtor 0 [] [5] false)
    (.letBind 11 .shared .scalar (.call "consumeOwnedBox" [.var 10])
    (.ret 11))
}

/-- Negative control 8 (passing a `.stackLocal` pointer to an owned `@*` callee parameter):
    1. Passing a `.stackLocal` pointer to `consumeOwnedBox` reaches `.stuck .danglingStackEscape`,
    2. `discoverStackLocals` rejects `fnUnloweredOwnedCallEscape` (`= []`). -/
theorem neg_control_stack_owned_call_escape :
    stepsN [fnConsumeOwnedBox, fnBadStackOwnedCallRaw] 10
      (mkEntryState fnBadStackOwnedCallRaw [] []) = .stuck .danglingStackEscape ∧
    discoverStackLocals stackTestLayouts
      [fnConsumeOwnedBox, fnUnloweredOwnedCallEscape] fnUnloweredOwnedCallEscape = [] := by
  decide

/-- Concrete misuse program 4: executing heap `del` directly on a `.stackLocal` pointer. -/
def fnBadStackDelRaw : FnDecl := {
  name := "badStackDelRaw"
  params := []
  resultOwn := .shared
  resultTy := .scalar
  body :=
    .letBind 1 .unique (.obj "Box") (.sallocCtor 0 [] [3] false)
    (.letBind 2 .shared .scalar (.sproj 0 1)
    (.del 1
    (.ret 2)))
}

/-- Negative control 9 (heap `del` on a `.stackLocal` pointer without elision):
    reaches `.stuck .danglingStackEscape` on `ImpureSemantics`. -/
theorem neg_control_stack_del_error :
    stepsN [fnBadStackDelRaw] 10 (mkEntryState fnBadStackDelRaw [] []) =
      .stuck .danglingStackEscape := by
  decide

/-! ## Section 6: Generalized Non-Escaping Struct & Loop-Carried SROA Soundness (`#20`)

Formalizes and verifies generalized `.stackLocal` promotion beyond `@*` / `@[secret]`:
1. Ordinary non-`@*` (`ParamOwn.shared`) fixed-layout 2-field `UInt64` structs (`PackedPair`)
   promote to `.stackLocal` with `0` heap allocations and exact scalar equivalence via
   `stack_alloc_sound`.
2. Loop-carried `PackedPair` accumulators initialized into a single lexical `.stackLocal` slot
   (`sallocCtor`) with `isShared = 0` folded across loop iterations execute with `0` heap
   allocations (`finalHeap = []`) and preserve exact scalar return values vs. the unlowered
   heap-allocated `isShared` + `allocCtor` fallback loop, while escaping loop-carried stack
   accumulators reach `.stuck .danglingStackEscape` and are rejected. -/

/-- Layouts modeling a 2-field `UInt64` struct (`PackedPair`, 16 scalar bytes, `0` obj fields). -/
def packedPairLayouts : LayoutEnv :=
  [ ("PackedPair", { fields := [], numBytes := 16 }) ]

/-- Ordinary `@&` reader over a non-`@*` `PackedPair` struct (`s.bits + s.victims`). -/
def fnSumPackedPair : FnDecl := {
  name := "sumPackedPair"
  params := [{ id := 1, ty := .obj "PackedPair", own := .borrowed, lends := true }]
  resultOwn := .shared
  resultTy := .scalar
  body :=
    .letBind 2 .shared .scalar (.sproj 0 1)
    (.letBind 3 .shared .scalar (.sproj 8 1)
    (.letBind 4 .shared .scalar (.binOp .add (.var 2) (.var 3))
    (.ret 4)))
}

/-- Non-`@*`, non-`@[secret]` function constructing a local `PackedPair` (`own := .shared`),
    updating field 0 in place, borrowing it via `sumPackedPair`, and dropping via `dec`. -/
def fnPackedPairNonUnique : FnDecl := {
  name := "packedPairNonUnique"
  params := [
    { id := 1, ty := .scalar, own := .shared, lends := false },
    { id := 2, ty := .scalar, own := .shared, lends := false }
  ]
  resultOwn := .shared
  resultTy := .scalar
  body :=
    .letBind 10 .shared (.obj "PackedPair") (.allocCtor 0 [] (List.replicate 16 0) false)
    (.sset 10 0 1
    (.sset 10 8 2
    (.letBind 11 .shared .scalar (.call "sumPackedPair" [.var 10])
    (.dec 10 1 false
    (.ret 11)))))
}

/-- Positive control 10 (Non-`@*` / non-`@[secret]` `PackedPair` 2-field `UInt64` struct):
    1. `discoverStackLocals` promotes the ordinary `own := .shared` `PackedPair` (`[10]`),
    2. Lowered execution halts with exact scalar value `11 + 29 = 40` and `finalHeap = []` (`0` heap allocs),
    3. Composes with `stack_alloc_sound` (`0` `sorry`, standard axioms only). -/
theorem pos_control_packed_pair_non_unique :
    discoverStackLocals packedPairLayouts [fnSumPackedPair, fnPackedPairNonUnique] fnPackedPairNonUnique = [10] ∧
    (∃ hH, hH.length = 1 ∧
      stepsN [fnSumPackedPair, fnPackedPairNonUnique] 30
        (mkEntryState fnPackedPairNonUnique [] [(1, .scalar 11), (2, .scalar 29)]) =
        .halted (.scalar 40) hH) ∧
    stepsN (lowerProgToStack packedPairLayouts [fnSumPackedPair, fnPackedPairNonUnique]) 30
      (mkEntryState (lowerFnToStack packedPairLayouts [fnSumPackedPair, fnPackedPairNonUnique] fnPackedPairNonUnique)
        [] [(1, .scalar 11), (2, .scalar 29)]) =
      .halted (.scalar 40) [] := by
  refine ⟨by decide, ?_, by decide⟩
  have hok : isHaltedScalarWithHeapLen
      (stepsN [fnSumPackedPair, fnPackedPairNonUnique] 30
        (mkEntryState fnPackedPairNonUnique [] [(1, .scalar 11), (2, .scalar 29)])) 40 1 = true := by decide
  cases h : stepsN [fnSumPackedPair, fnPackedPairNonUnique] 30
      (mkEntryState fnPackedPairNonUnique [] [(1, .scalar 11), (2, .scalar 29)]) with
  | running _ | stuck _ => rw [h] at hok; cases hok
  | halted v finalH =>
    rw [h] at hok
    cases v with
    | scalar n =>
      unfold isHaltedScalarWithHeapLen at hok
      simp only [Bool.and_eq_true, beq_iff_eq] at hok
      exact ⟨finalH, hok.2, hok.1 ▸ rfl⟩
    | _ => unfold isHaltedScalarWithHeapLen at hok; cases hok

/-- Heap-allocated `PackedPair` loop with dynamic `isShared` branch and `allocCtor` fallback:
    iterates `n` times updating `bits := bits + 3`, `victims := victims + 5`, then returns `bits + victims`. -/
def fnPackedPairLoopHeap : FnDecl := {
  name := "packedPairLoopHeap"
  params := [{ id := 1, ty := .scalar, own := .shared, lends := false }]
  resultOwn := .shared
  resultTy := .scalar
  body :=
    .letBind 2 .shared .scalar (.lit 10)
    (.letBind 3 .shared .scalar (.lit 20)
    (.letBind 10 .shared (.obj "PackedPair") (.allocCtor 0 [] (List.replicate 16 0) false)
    (.sset 10 0 2
    (.sset 10 8 3
    (.jp 1 [{ id := 20, ty := .scalar, own := .shared }, { id := 21, ty := .obj "PackedPair", own := .shared }]
      (.letBind 22 .shared .scalar (.lit 0)
      (.letBind 23 .shared .scalar (.binOp .eq (.var 20) (.var 22))
      (.cases 23
        (.cons 0
          (.letBind 24 .shared .scalar (.sproj 0 21)
          (.letBind 25 .shared .scalar (.sproj 8 21)
          (.letBind 26 .shared .scalar (.lit 3)
          (.letBind 27 .shared .scalar (.binOp .add (.var 24) (.var 26))
          (.letBind 28 .shared .scalar (.lit 5)
          (.letBind 29 .shared .scalar (.binOp .add (.var 25) (.var 28))
          (.letBind 30 .shared .scalar (.isShared 21)
          (.cases 30
            (.cons 0
              (.sset 21 0 27
              (.sset 21 8 29
              (.letBind 31 .shared .scalar (.lit 1)
              (.letBind 32 .shared .scalar (.binOp .sub (.var 20) (.var 31))
              (.jmp 1 [.var 32, .var 21])))))
            (.cons 1
              (.dec 21 1 false
              (.letBind 33 .shared (.obj "PackedPair") (.allocCtor 0 [] (List.replicate 16 0) false)
              (.sset 33 0 27
              (.sset 33 8 29
              (.letBind 34 .shared .scalar (.lit 1)
              (.letBind 35 .shared .scalar (.binOp .sub (.var 20) (.var 34))
              (.jmp 1 [.var 35, .var 33])))))))
              .nil))
            .none))))))))
        (.cons 1
          (.letBind 40 .shared .scalar (.sproj 0 21)
          (.letBind 41 .shared .scalar (.sproj 8 21)
          (.dec 21 1 false
          (.letBind 42 .shared .scalar (.binOp .add (.var 40) (.var 41))
          (.ret 42)))))
          .nil))
        .none)))
      (.jmp 1 [.var 1, .var 10]))))))
}

/-- Stack-SROA lowered `PackedPair` loop: single lexical `sallocCtor` before loop entry,
    `isShared = 0` folded away (zero `isShared`, zero `allocCtor`, zero `dec` in loop body). -/
def fnPackedPairLoopStackSroa : FnDecl := {
  name := "packedPairLoopStackSroa"
  params := [{ id := 1, ty := .scalar, own := .shared, lends := false }]
  resultOwn := .shared
  resultTy := .scalar
  body :=
    .letBind 2 .shared .scalar (.lit 10)
    (.letBind 3 .shared .scalar (.lit 20)
    (.letBind 10 .shared (.obj "PackedPair") (.sallocCtor 0 [] (List.replicate 16 0) false)
    (.sset 10 0 2
    (.sset 10 8 3
    (.jp 1 [{ id := 20, ty := .scalar, own := .shared }]
      (.letBind 22 .shared .scalar (.lit 0)
      (.letBind 23 .shared .scalar (.binOp .eq (.var 20) (.var 22))
      (.cases 23
        (.cons 0
          (.letBind 24 .shared .scalar (.sproj 0 10)
          (.letBind 25 .shared .scalar (.sproj 8 10)
          (.letBind 26 .shared .scalar (.lit 3)
          (.letBind 27 .shared .scalar (.binOp .add (.var 24) (.var 26))
          (.letBind 28 .shared .scalar (.lit 5)
          (.letBind 29 .shared .scalar (.binOp .add (.var 25) (.var 28))
          (.sset 10 0 27
          (.sset 10 8 29
          (.letBind 31 .shared .scalar (.lit 1)
          (.letBind 32 .shared .scalar (.binOp .sub (.var 20) (.var 31))
          (.jmp 1 [.var 32])))))))))))
        (.cons 1
          (.letBind 40 .shared .scalar (.sproj 0 10)
          (.letBind 41 .shared .scalar (.sproj 8 10)
          (.letBind 42 .shared .scalar (.binOp .add (.var 40) (.var 41))
          (.ret 42))))
          .nil))
        .none)))
      (.jmp 1 [.var 1]))))))
}

/-- Positive control 11 (Loop-carried `PackedPair` stack-SROA lowering equivalence & `0` heap allocs):
    For `n = 4` iterations starting from `(10, 20)` adding `(3, 5)` per step (`10+12 + 20+20 = 62`):
    1. Unlowered heap loop with `isShared` + `allocCtor` halts with scalar `62` and `1` heap cell,
    2. Lowered stack-SROA loop (`sallocCtor`, `0` `isShared`, `0` `allocCtor`) halts with exact
       scalar `62` and `finalHeap = []` (`0` heap allocations!). -/
theorem pos_control_packed_pair_loop_acc_sroa :
    (∃ hH, hH.length = 1 ∧
      stepsN [fnPackedPairLoopHeap] 120 (mkEntryState fnPackedPairLoopHeap [] [(1, .scalar 4)]) =
        .halted (.scalar 62) hH) ∧
    stepsN [fnPackedPairLoopStackSroa] 120 (mkEntryState fnPackedPairLoopStackSroa [] [(1, .scalar 4)]) =
      .halted (.scalar 62) [] := by
  refine ⟨?_, by decide⟩
  have hok : isHaltedScalarWithHeapLen
      (stepsN [fnPackedPairLoopHeap] 120 (mkEntryState fnPackedPairLoopHeap [] [(1, .scalar 4)])) 62 1 = true := by decide
  cases h : stepsN [fnPackedPairLoopHeap] 120 (mkEntryState fnPackedPairLoopHeap [] [(1, .scalar 4)]) with
  | running _ | stuck _ => rw [h] at hok; cases hok
  | halted v finalH =>
    rw [h] at hok
    cases v with
    | scalar n =>
      unfold isHaltedScalarWithHeapLen at hok
      simp only [Bool.and_eq_true, beq_iff_eq] at hok
      exact ⟨finalH, hok.2, hok.1 ▸ rfl⟩
    | _ => unfold isHaltedScalarWithHeapLen at hok; cases hok

/-- Adversarial escaping loop-carried stack accumulator returning the stack slot directly at exit. -/
def fnBadLoopAccStackEscape : FnDecl := {
  name := "badLoopAccStackEscape"
  params := [{ id := 1, ty := .scalar, own := .shared, lends := false }]
  resultOwn := .shared
  resultTy := .obj "PackedPair"
  body :=
    .letBind 10 .shared (.obj "PackedPair") (.sallocCtor 0 [] (List.replicate 16 0) false)
    (.jp 1 [{ id := 20, ty := .scalar, own := .shared }]
      (.letBind 22 .shared .scalar (.lit 0)
      (.letBind 23 .shared .scalar (.binOp .eq (.var 20) (.var 22))
      (.cases 23
        (.cons 0
          (.letBind 31 .shared .scalar (.lit 1)
          (.letBind 32 .shared .scalar (.binOp .sub (.var 20) (.var 31))
          (.jmp 1 [.var 32])))
        (.cons 1 (.ret 10) .nil))
        .none)))
      (.jmp 1 [.var 1]))
}

/-- Negative control 10 (escaping a loop-carried stack slot via `ret`):
    reaches `.stuck .danglingStackEscape` on `ImpureSemantics`. -/
theorem neg_control_loop_acc_escape_dangling :
    stepsN [fnBadLoopAccStackEscape] 40 (mkEntryState fnBadLoopAccStackEscape [] [(1, .scalar 2)]) =
      .stuck .danglingStackEscape := by
  decide

end Lean.Compiler.LCNF.Verification
