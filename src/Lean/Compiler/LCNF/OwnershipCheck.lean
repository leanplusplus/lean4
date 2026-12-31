/-
Copyright (c) 2026 Lean FRO, LLC. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
module

prelude
public import Lean.Compiler.LCNF.PassManager
public import Lean.Compiler.LCNF.NonDowngradeable
public import Lean.Compiler.LCNF.Verification.OwnershipCore
import Lean.AuxRecursor
import Lean.Compiler.LCNF.Internalize
import Lean.Compiler.LCNF.MonoTypes
import Lean.Compiler.LCNF.PhaseExt
import Lean.Compiler.LCNF.ToImpureType
import Lean.Compiler.LCNF.Uniqueness.Check
import Lean.Compiler.LCNF.Uniqueness.Contract
import Lean.Compiler.LCNF.Uniqueness.Instrument

/-!
# Post-RC CFG/NLL Ownership Verifier Adapter (`E0001`–`E0008`)

Thin `CompilerM` adapter running at the end of the impure phase on the exact code the C emitter
sees. Pre-collects constructor layouts, impure callee signatures, non-downgradeable types
(`Lean.Compiler.LCNF.isNonDowngradeable`), and `VarId ↔ FVarId` source maps, translates `Decl .impure`
into `Lean.Compiler.LCNF.Verification.RawLCNFDecl` (`FnDecl`), and executes the kernel-proved pure
`Lean.Compiler.LCNF.Verification.checkFnDecl` directly — with zero duplicate checker state or rules.
-/

public section

namespace Lean.Compiler.LCNF

register_builtin_option compiler.ownership.check : Bool := {
  defValue := true
  descr := "after reference counting, verify CFG/NLL ownership and borrow invariants (`E0001`–`E0008`) via `Verification.checkFnDecl` on `@*` and non-downgradeable handles"
}

register_builtin_option compiler.ownership.testFault : String := {
  defValue := ""
  descr := "(for tests of the ownership check) plant a fault in the code that is checked, never in the code that is compiled: `dropinc`, `dupdec`, `dropdec`, `useaftermove`, `rootinc`, `writeborrow`, `papcapture`, `retborrow`, `osetborrow`, or `branchdec`"
}

register_builtin_option compiler.ownership.checkBorrowEscape : Bool := {
  defValue := false
  descr := "after reference counting, warn when an explicit `@&` borrowed parameter escapes (inserts hidden `inc`/`dec`, is promoted to owned, or triggers `lean_mark_mt`)"
}

register_builtin_option compiler.ownership.borrowEscapeAsError : Bool := {
  defValue := false
  descr := "when true, report explicit `@&` borrow escapes as compiler errors instead of warnings (implies `compiler.ownership.checkBorrowEscape`)"
}

namespace Ownership

open ImpureType
open Lean.Compiler.LCNF.Verification

/-! ## Declaration Screening & Non-Downgradeable Mono-Type Propagation -/

partial def isInductiveAuxDecl (env : Environment) (declName : Name) : Bool :=
  isAuxRecursor env declName ||
  isNoConfusion env declName ||
  match declName with
  | .str p "_redArg" | .str p "_impl" | .str p "_boxed" =>
    isInductiveAuxDecl env p
  | .str p "ctorElim" | .str p "ctorIdx" | .str p "casesOn" | .str p "recOn" | .str p "below" =>
    (env.find? p matches some (.inductInfo _))
  | .str p "elim" =>
    (env.find? p matches some (.ctorInfo _))
  | _ => false

def extractClosedStrLit? (d : Decl .impure) : Option String :=
  if !d.params.isEmpty then none
  else
    match d.value with
    | .code (.let ld (.return r)) =>
      if ld.fvarId == r then
        match ld.value with
        | .lit (.str s) => some s
        | _ => none
      else none
    | _ => none

def isArrayBorrowFn (f : Name) : Bool :=
  f == ``Array.getInternalBorrowed || f == ``Array.get!InternalBorrowed || f == ``Array.ugetBorrowed

private def monoResultForArity (type : Expr) : Nat → Expr
  | 0 => type
  | n + 1 =>
    match type with
    | .forallE _ _ b _ => monoResultForArity (b.instantiate1 erasedExpr) n
    | _ => type.getForallBody

private def instantiateForallPrefix (t : Expr) (args : Array Expr) : Expr :=
  let rec go (i : Nat) (e : Expr) (subst : List Expr) : Expr :=
    if h : i < args.size then
      match e with
      | .forallE _ _ b _ => go (i + 1) b (args[i] :: subst)
      | _ => e.instantiate subst.toArray
    else
      e.instantiate subst.toArray
  go 0 t []

private def oprojMonoTypeForCtor? (env : Environment) (ctorName : Name) (typeArgs : Array Expr)
    (objIdx : Nat) : CoreM (Option Expr) := do
  let some (.ctorInfo cv) := env.find? ctorName | return none
  let some layout ← (try some <$> getCtorLayout ctorName catch _ => pure none) | return none
  if typeArgs.size < cv.numParams then return none
  let mut cur := instantiateForallPrefix cv.type (typeArgs.extract 0 cv.numParams)
  for j in 0...cv.numFields do
    let .forallE _ fieldTy body _ := cur | return none
    if let some (.object i _) := layout.fieldInfo[j]? then
      if i == objIdx then
        return some fieldTy.consumeMData
    cur := body.instantiate1 erasedExpr
  return none

private def oprojMonoType? (env : Environment) (baseTy : Expr) (objIdx : Nat) :
    CoreM (Option Expr) := do
  let baseTy := baseTy.consumeMData
  let .const indName _ := baseTy.getAppFn.consumeMData | return none
  let some (.inductInfo iv) := env.find? indName | return none
  let [ctorName] := iv.ctors | return none
  oprojMonoTypeForCtor? env ctorName baseTy.getAppArgs objIdx

private partial def isResolvedNonDowngradeable (env : Environment) (mty : Expr)
    (visited : List Name := []) : CoreM Bool := do
  let .const typeName _ := mty.consumeMData.getAppFn.consumeMData | return false
  if visited.contains typeName then return false
  if isNonDowngradeable env typeName then return true
  let some (.inductInfo _) := env.find? typeName | return false
  if let some triv ← hasTrivialStructure? typeName then
    let some (.ctorInfo cv) := env.find? triv.ctorName | return false
    let mut cur := cv.type
    for _ in 0...(triv.numParams + triv.fieldIdx) do
      let .forallE _ _ body _ := cur | return false
      cur := body.instantiate1 erasedExpr
    let .forallE _ fieldTy _ _ := cur | return false
    return ← isResolvedNonDowngradeable env fieldTy (typeName :: visited)
  return false

private structure NonDownScanState where
  varMono : Std.HashMap FVarId Expr := {}
  possibleRef : FVarIdSet := {}
  branchCtor : Std.HashMap FVarId CtorInfo := {}
  ctorFields : Std.HashMap FVarId (Array (Option Expr)) := {}
  jpArgs : Std.HashMap FVarId (Array (Option Expr)) := {}

/--
Collect all `FVarId`s in `decl` whose monomorphic type resolves to a registered non-downgradeable
heap type (`isNonDowngradeable`). Returns `{}` in `O(1)` when no non-downgradeable types exist.
-/
partial def collectNonDowngradeableVars (decl : Decl .impure) (code : Code .impure) :
    CompilerM FVarIdSet := do
  if isBoxedName decl.name then return {}
  let env ← getEnv
  unless hasAnyNonDowngradeableTypes env do return {}
  let mut initSt : NonDownScanState := {}
  for p in decl.params do
    if p.type.isPossibleRef then
      initSt := { initSt with possibleRef := initSt.possibleRef.insert p.fvarId }
  if let some monoDecl ← getMonoDecl? decl.name then
    let n := Nat.min decl.params.size monoDecl.params.size
    for i in 0...n do
      initSt := { initSt with varMono := initSt.varMono.insert decl.params[i]!.fvarId monoDecl.params[i]!.type }
  let (_, finalSt) ← visit code |>.run initSt
  let mut out : FVarIdSet := {}
  for (fvarId, mty) in finalSt.varMono do
    if finalSt.possibleRef.contains fvarId then
      if ← isResolvedNonDowngradeable env mty then
        out := out.insert fvarId
  return out
where
  visit (c : Code .impure) : StateRefT NonDownScanState CompilerM Unit := do
    let env ← getEnv
    match c with
    | .let ld k =>
      if ld.type.isPossibleRef then
        modify fun s => { s with possibleRef := s.possibleRef.insert ld.fvarId }
      match ld.value with
      | .ctor info args | .reuse _ info _ args =>
        let st ← get
        let fieldTys := args.map fun
          | .fvar x => st.varMono[x]?
          | .erased => none
        modify fun s => { s with
          ctorFields := s.ctorFields.insert ld.fvarId fieldTys
          varMono := if info.isRef then s.varMono.insert ld.fvarId (mkConst info.name.getPrefix) else s.varMono
        }
      | .reset _ orig =>
        let st ← get
        if let some ty := st.varMono[orig]? then
          modify fun s => { s with varMono := s.varMono.insert ld.fvarId ty }
      | .fap fn args =>
        if fn == ``dbgTraceIfShared then
          if let some (Arg.fvar orig) := args[2]? then
            let st ← get
            if let some ty := st.varMono[orig]? then
              modify fun s => { s with varMono := s.varMono.insert ld.fvarId ty }
        else
          let baseFn := if isBoxedName fn then fn.getPrefix else fn
          let retTy? ← match ← getMonoDecl? baseFn with
            | some md => pure (some (monoResultForArity md.type md.params.size))
            | none =>
              match monoTypeExt.find? env baseFn with
              | some mty => pure (some mty.getForallBody)
              | none => pure ((env.find? baseFn).map (·.type.getForallBody))
          if let some retTy := retTy? then
            modify fun s => { s with varMono := s.varMono.insert ld.fvarId retTy }
      | .oproj idx base =>
        let st ← get
        let ty? ← match st.ctorFields[base]? >>= (·[idx]? |>.join) with
          | some ty => pure (some ty)
          | none =>
            match st.branchCtor[base]? with
            | some ci =>
              let typeArgs := (st.varMono[base]?).map (·.consumeMData.getAppArgs) |>.getD #[]
              oprojMonoTypeForCtor? env ci.name typeArgs idx
            | none =>
              match st.varMono[base]? with
              | some baseTy => oprojMonoType? env baseTy idx
              | none => pure none
        if let some ty := ty? then
          modify fun s => { s with varMono := s.varMono.insert ld.fvarId ty }
      | _ => pure ()
      visit k
    | .jp jpDecl k =>
      for p in jpDecl.params do
        if p.type.isPossibleRef then
          modify fun s => { s with possibleRef := s.possibleRef.insert p.fvarId }
      visit k
      let st ← get
      if let some argTys := st.jpArgs[jpDecl.fvarId]? then
        for h : i in 0...jpDecl.params.size do
          if let some (some ty) := argTys[i]? then
            modify fun s => { s with varMono := s.varMono.insert jpDecl.params[i].fvarId ty }
      visit jpDecl.value
    | .jmp jpId args =>
      let st ← get
      let cur := args.map fun
        | .fvar x => st.varMono[x]?
        | .erased => none
      let merged := match st.jpArgs[jpId]? with
        | none => cur
        | some prev => prev.mapIdx fun i pty? => pty? <|> cur.getD i none
      modify fun s => { s with jpArgs := s.jpArgs.insert jpId merged }
    | .cases cs =>
      for alt in cs.alts do
        match alt with
        | .ctorAlt info body =>
          let prevBranch := (← get).branchCtor
          modify fun s => { s with branchCtor := s.branchCtor.insert cs.discr info }
          if isNonDowngradeableCtor env info.name then
            modify fun s => { s with varMono := s.varMono.insert cs.discr (mkConst info.name.getPrefix) }
          visit body
          modify fun s => { s with branchCtor := prevBranch }
        | .default body =>
          visit body
    | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k
    | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k =>
      visit k
    | .return _ | .unreach _ => pure ()

partial def codeHasUniqueOrReset (code : Code .impure) : Bool :=
  match code with
  | .let decl k =>
    decl.isUniqueAtUse || (decl.value matches .reset .. | .reuse ..) || codeHasUniqueOrReset k
  | .jp decl k =>
    decl.params.any (·.isUniqueAtUse) || codeHasUniqueOrReset decl.value || codeHasUniqueOrReset k
  | .cases cs => cs.alts.any fun alt => codeHasUniqueOrReset alt.getCode
  | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k
  | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k => codeHasUniqueOrReset k
  | .jmp .. | .return .. | .unreach .. => false

partial def codeHasUnique (code : Code .impure) : Bool :=
  match code with
  | .let decl k =>
    decl.isUniqueAtUse || codeHasUnique k
  | .jp decl k =>
    decl.params.any (·.isUniqueAtUse) || codeHasUnique decl.value || codeHasUnique k
  | .cases cs => cs.alts.any fun alt => codeHasUnique alt.getCode
  | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k
  | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k => codeHasUnique k
  | .jmp .. | .return .. | .unreach .. => false

partial def collectClaimTracked (code : Code .impure) : FVarIdSet := Id.run do
  let mut tracked : FVarIdSet := {}
  let mut jpParams : Std.HashMap FVarId (Array (LCNF.Param .impure)) := {}
  let rec seed (c : Code .impure) (acc : FVarIdSet)
      (jps : Std.HashMap FVarId (Array (LCNF.Param .impure))) :
      FVarIdSet × Std.HashMap FVarId (Array (LCNF.Param .impure)) :=
    match c with
    | .let decl k =>
      let acc := match decl.value with
        | .fap f args =>
          if f == ``dbgTraceIfShared then
            match args[2]? with
            | some (LCNF.Arg.fvar y) => acc.insert y
            | _ => acc
          else acc
        | _ => acc
      seed k acc jps
    | .jp decl k =>
      let jps := jps.insert decl.fvarId decl.params
      let (acc, jps) := seed decl.value acc jps
      seed k acc jps
    | .cases cs =>
      cs.alts.foldl (init := (acc, jps)) fun (a, j) alt => seed alt.getCode a j
    | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k
    | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k => seed k acc jps
    | .jmp .. | .return .. | .unreach .. => (acc, jps)
  let (t0, jps) := seed code {} {}
  tracked := t0
  jpParams := jps
  if tracked.isEmpty then return tracked
  let rec step (c : Code .impure) (acc : FVarIdSet) : FVarIdSet :=
    match c with
    | .let decl k =>
      let acc :=
        if acc.contains decl.fvarId then
          match decl.value with
          | .oproj _ parent | .reset _ parent => acc.insert parent
          | .fap f args =>
            if f == ``dbgTraceIfShared then
              match args[2]? with
              | some (LCNF.Arg.fvar y) => acc.insert y
              | _ => acc
            else acc
          | _ => acc
        else acc
      step k acc
    | .jp decl k =>
      step k (step decl.value acc)
    | .jmp j args =>
      match jpParams[j]? with
      | some ps =>
        Id.run do
          let mut a := acc
          for h : i in *...ps.size do
            if a.contains ps[i].fvarId then
              if let some (.fvar v) := args[i]? then
                a := a.insert v
          return a
      | none => acc
    | .cases cs =>
      cs.alts.foldl (init := acc) fun a alt => step alt.getCode a
    | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k
    | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k => step k acc
    | .return .. | .unreach .. => acc
  for _ in *...16 do
    let next := step code tracked
    if next.size == tracked.size then break
    tracked := next
  return tracked

private inductive DbgTraceTagKind where
  | claim
  | uniqMarker
  | other
  deriving BEq

private def dbgTraceTagKind (closedStrs : Std.HashMap Name String) (arg : LCNF.Arg .impure) :
    CompilerM DbgTraceTagKind := do
  let .fvar tv := arg | return .other
  let s? ← match ← findLetValue? (pu := .impure) tv with
    | some (.lit (.str s)) => pure (some s)
    | some (.fap fn #[]) =>
      if let some s := closedStrs[fn]? then
        pure (some s)
      else if let some d ← getLocalImpureDecl? fn then
        pure (extractClosedStrLit? d)
      else
        pure none
    | _ => pure none
  let some s := s? | return .other
  if s.startsWith "claim:" then return .claim
  if s.startsWith "uniq:" then return .uniqMarker
  return .other

private def calleeParamRequiresUnique (f : Name) (ps : Array (LCNF.Param .impure)) (i : Nat) :
    CompilerM Bool := do
  if (ps[i]?.map (·.isUniqueAtUse)).getD false then
    return true
  if let some c ← Uniqueness.getContract? f then
    if c.params.size == ps.size then
      if let some ts := c.params[i]? then
        return ts.mark == .hard
  return false

private def calleeResultIsUnique (f : Name) (sig? : Option (Signature .impure)) (numArgs : Nat) :
    CompilerM Bool := do
  if numArgs == 0 then return false
  if sig?.any (·.resultOwn == .unique) then return true
  if let some c ← Uniqueness.getContract? f then
    if c.params.size == numArgs && c.result.mark == .hard then return true
  return false

/-- Pre-scan 2-parameter `resetjp` join points jumped to with `.erased` in arg 0 (`(erasedIdx, isSharedIdx)`). -/
private partial def computeJpErasedParamIdx (body : Code .impure) :
    Std.HashMap FVarId (Nat × Nat) × FVarIdSet := Id.run do
  let rec collectJps (c : Code .impure) (m : Std.HashMap FVarId (FunDecl .impure)) :
      Std.HashMap FVarId (FunDecl .impure) :=
    match c with
    | .jp jd k => collectJps k (collectJps jd.value (m.insert jd.fvarId jd))
    | .let _ k | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k
    | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k => collectJps k m
    | .cases cs => cs.alts.foldl (init := m) fun a alt => collectJps alt.getCode a
    | .jmp .. | .return .. | .unreach .. => m
  let jpDecls := collectJps body {}
  let rec findErasedJmps (c : Code .impure) (acc : Std.HashMap FVarId (Nat × Nat)) :
      Std.HashMap FVarId (Nat × Nat) :=
    match c with
    | .jmp j args =>
      if args.size == 2 && (args[0]! matches .erased) then
        if jpDecls.contains j then acc.insert j (0, 1) else acc
      else acc
    | .jp jd k => findErasedJmps k (findErasedJmps jd.value acc)
    | .let _ k | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k
    | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k => findErasedJmps k acc
    | .cases cs => cs.alts.foldl (init := acc) fun a alt => findErasedJmps alt.getCode a
    | .return .. | .unreach .. => acc
  let erasedMap := findErasedJmps body {}
  let mut objParams : FVarIdSet := {}
  for (j, (eIdx, _)) in erasedMap do
    if let some jd := jpDecls[j]? then
      if let some p := jd.params[eIdx]? then
        objParams := objParams.insert p.fvarId
  return (erasedMap, objParams)

/--
Collect `FVarId`s guarded by `LetValue.isShared y` anywhere in `c`. The exclusivity guard of a
`@*` structure write (`Uniqueness.exclusiveGuardTarget?`) does not count: it is a safety net under
a write that still relies on the `@*` promise, so the check demands the same with and without it.
-/
private partial def collectIsSharedTargets (c : Code .impure) (acc : FVarIdSet := {}) : FVarIdSet :=
  match c with
  | .let ld k =>
    let acc := match ld.value with
      | .isShared y => if (Uniqueness.exclusiveGuardTarget? ld).isSome then acc else acc.insert y
      | _ => acc
    collectIsSharedTargets k acc
  | .jp jd k => collectIsSharedTargets k (collectIsSharedTargets jd.value acc)
  | .cases cs => cs.alts.foldl (init := acc) fun a alt => collectIsSharedTargets alt.getCode a
  | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k
  | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k => collectIsSharedTargets k acc
  | .jmp .. | .return .. | .unreach .. => acc

/-- Collect `FVarId`s that are stamped `@*` or flow into a `@*`-requiring position (`call`, `return`,
    `@*` `jp` param, unguarded in-place mutation, `claimTracked`, `nonDownVars`, or ancestor of one). -/
private partial def collectUniqueUsedVars (d : Decl .impure) (code : Code .impure)
    (nonDownVars claimTracked resetJpObjParams : FVarIdSet) : CompilerM FVarIdSet := do
  let shTargets := (collectIsSharedTargets code).union resetJpObjParams
  let mut initSet : FVarIdSet := nonDownVars.union claimTracked
  for p in d.params do
    if p.isUniqueAtUse then initSet := initSet.insert p.fvarId
  let jpMapRef ← IO.mkRef ({} : Std.HashMap FVarId (Array (LCNF.Param .impure)))
  let rec seed (c : Code .impure) (acc : FVarIdSet) : CompilerM FVarIdSet := do
    match c with
    | .let ld k =>
      let mut acc := if ld.isUniqueAtUse then acc.insert ld.fvarId else acc
      match ld.value with
      | .fap f args =>
        if !args.isEmpty && f != ``dbgTraceIfShared && !isArrayBorrowFn f then
          let sig? ← getImpureSignature? f
          let ps := (sig?.map (·.params)).getD #[]
          for h : i in *...args.size do
            if let .fvar v := args[i] then
              if ← calleeParamRequiresUnique f ps i then
                acc := acc.insert v
      | .reset _ y =>
        if !shTargets.contains y then acc := acc.insert y
      | _ => pure ()
      seed k acc
    | .jp jd k =>
      let m ← liftM (m := IO) jpMapRef.get
      liftM (m := IO) <| jpMapRef.set (m.insert jd.fvarId jd.params)
      let mut acc := acc
      for p in jd.params do
        if p.isUniqueAtUse then acc := acc.insert p.fvarId
      acc ← seed jd.value acc
      seed k acc
    | .cases cs =>
      cs.alts.foldlM (init := acc) fun a alt => seed alt.getCode a
    | .return x =>
      return if d.resultOwn == .unique then acc.insert x else acc
    | .oset x _ _ k | .uset x _ _ k | .sset x _ _ _ _ k | .setTag x _ k =>
      let acc := if !shTargets.contains x then acc.insert x else acc
      seed k acc
    | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k => seed k acc
    | .jmp .. | .unreach .. => return acc
  let mut tracked ← seed code initSet
  let jpParams ← liftM (m := IO) jpMapRef.get
  let rec propStep (c : Code .impure) (acc : FVarIdSet) : FVarIdSet :=
    match c with
    | .let ld k =>
      let acc :=
        if acc.contains ld.fvarId then
          match ld.value with
          | .oproj _ parent | .reset _ parent => acc.insert parent
          | .fap f args =>
            if f == ``dbgTraceIfShared then
              match args[2]? with
              | some (LCNF.Arg.fvar y) => acc.insert y
              | _ => acc
            else acc
          | _ => acc
        else acc
      propStep k acc
    | .jp jd k => propStep k (propStep jd.value acc)
    | .jmp j args =>
      match jpParams[j]? with
      | some ps =>
        Id.run do
          let mut a := acc
          for h : i in *...ps.size do
            if a.contains ps[i].fvarId && !resetJpObjParams.contains ps[i].fvarId then
              if let some (LCNF.Arg.fvar v) := args[i]? then
                a := a.insert v
          return a
      | none => acc
    | .cases cs => cs.alts.foldl (init := acc) fun a alt => propStep alt.getCode a
    | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k
    | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k => propStep k acc
    | .return .. | .unreach .. => acc
  for _ in *...16 do
    let next := propStep code tracked
    if next.size == tracked.size then break
    tracked := next
  return tracked

/-- Check whether `c` contains any `uniqUsed` `oproj` on `(parent, slot)`. -/
private partial def hasUniqUsedOprojOnSlot (uniqUsed : FVarIdSet) (parent : FVarId) (slot : Nat)
    (c : Code .impure) : Bool :=
  match c with
  | .let ld k =>
    let hit := uniqUsed.contains ld.fvarId &&
      (match ld.value with | .oproj s p => p == parent && s == slot | _ => false)
    hit || hasUniqUsedOprojOnSlot uniqUsed parent slot k
  | .jp jd k =>
    hasUniqUsedOprojOnSlot uniqUsed parent slot jd.value || hasUniqUsedOprojOnSlot uniqUsed parent slot k
  | .cases cs => cs.alts.any fun alt => hasUniqUsedOprojOnSlot uniqUsed parent slot alt.getCode
  | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k
  | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k => hasUniqUsedOprojOnSlot uniqUsed parent slot k
  | .jmp .. | .return .. | .unreach .. => false

private def prettyVarName (n : Name) : Name :=
  match n with
  | .num p _ => if !p.isAnonymous && !p.getRoot.toString.startsWith "_" then p else n
  | _ => n

private def mapOwn : LCNF.Ownership → Verification.ParamOwn
  | .shared => .shared
  | .borrowed => .borrowed
  | .unique | .uniqueAtUse | .stackLocal => .unique

/-! ## Raw Impure-LCNF → `OwnershipCore` Translation Bridge -/

/-- Collect free variable uses in a raw `Code .impure` subtree (for scalar-arm & `eraseProjIncFor` analysis). -/
private partial def codeFreeUses (jpUses : Std.HashMap FVarId FVarIdSet) (c : Code .impure) : FVarIdSet :=
  let addArg (s : FVarIdSet) : LCNF.Arg .impure → FVarIdSet
    | .fvar x => s.insert x
    | .erased => s
  match c with
  | .let ld k =>
    let u := (codeFreeUses jpUses k).erase ld.fvarId
    match ld.value with
    | .ctor _ as | .fap _ as | .pap _ as => as.foldl addArg u
    | .fvar g as => as.foldl addArg (u.insert g)
    | .oproj _ y | .uproj _ y | .sproj _ _ y | .reset _ y | .box _ y | .unbox y | .isShared y =>
      u.insert y
    | .reuse x _ _ as => as.foldl addArg (u.insert x)
    | .lit _ | .erased => u
  | .jp jd k =>
    let bu0 := codeFreeUses jpUses jd.value
    let bu := jd.params.foldl (init := bu0) fun acc p => acc.erase p.fvarId
    let jpUses' := jpUses.insert jd.fvarId bu
    (codeFreeUses jpUses' k).union bu
  | .jmp j as => as.foldl addArg (jpUses.getD j {})
  | .cases cs =>
    cs.alts.foldl (init := ({} : FVarIdSet).insert cs.discr) fun acc alt =>
      acc.union (codeFreeUses jpUses alt.getCode)
  | .return x => ({} : FVarIdSet).insert x
  | .unreach _ => {}
  | .oset x _ y k => addArg ((codeFreeUses jpUses k).insert x) y
  | .uset x _ y k | .sset x _ _ y _ k => ((codeFreeUses jpUses k).insert x).insert y
  | .setTag x _ k | .inc x _ _ _ k | .dec x _ _ _ _ k | .del x k => (codeFreeUses jpUses k).insert x

/-- Check whether `x` receives any `Code.inc` inside `c`. -/
private partial def hasIncIn (x : FVarId) (c : Code .impure) : Bool :=
  match c with
  | .inc y _ _ _ k => y == x || hasIncIn x k
  | .let _ k | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k
  | .dec _ _ _ _ _ k | .del _ k => hasIncIn x k
  | .jp jd k => hasIncIn x jd.value || hasIncIn x k
  | .cases cs => cs.alts.any fun alt => hasIncIn x alt.getCode
  | .jmp .. | .return .. | .unreach .. => false

/-- Check that `child` is `inc`'d in `c`, and on every path in `c` that `inc`s `child`, `Code.inc child`
    strictly precedes any `dec`, `del`, `oset`/`setTag`, `reset`, or consuming use of `parent`. -/
private partial def incStrictlyBeforeParentMod (child parent : FVarId) (c : Code .impure) : Bool :=
  hasIncIn child c && go c
where
  argIsParent : LCNF.Arg .impure → Bool
    | .fvar v => v == parent
    | .erased => false
  go (code : Code .impure) : Bool :=
    if !hasIncIn child code then true
    else match code with
      | .inc v n _ _ k =>
        if v == child && n > 0 then true
        else if v == parent then false
        else go k
      | .dec v _ _ _ _ k | .del v k | .oset v _ _ k | .setTag v _ k =>
        if v == parent then false else go k
      | .uset _ _ _ k | .sset _ _ _ _ _ k => go k
      | .let ld k =>
        let killsParent := match ld.value with
          | .reset _ p => p == parent
          | .ctor _ as | .reuse _ _ _ as | .pap _ as => as.any argIsParent
          | .fvar g as => g == parent || as.any argIsParent
          | _ => false
        if killsParent then false else go k
      | .cases cs =>
        if cs.discr == parent then false
        else cs.alts.all fun alt => go alt.getCode
      | .jp jd k => go jd.value && go k
      | .jmp _ as => !as.any argIsParent
      | .return v => v != parent
      | .unreach .. => true

/-- Check whether `x` receives any `Code.dec` inside `c`. -/
private partial def hasDecIn (x : FVarId) (c : Code .impure) : Bool :=
  match c with
  | .dec y _ _ _ _ k => y == x || hasDecIn x k
  | .let _ k | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k
  | .inc _ _ _ _ k | .del _ k => hasDecIn x k
  | .jp jd k => hasDecIn x jd.value || hasDecIn x k
  | .cases cs => cs.alts.any fun alt => hasDecIn x alt.getCode
  | .jmp .. | .return .. | .unreach .. => false

/-- Check whether `x` is reused/freed as a shell via `Code.oset` or `Code.del` inside `c`. -/
private partial def hasOsetOrDelIn (x : FVarId) (c : Code .impure) : Bool :=
  match c with
  | .oset y _ _ k | .del y k => y == x || hasOsetOrDelIn x k
  | .let _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k
  | .inc _ _ _ _ k | .dec _ _ _ _ _ k => hasOsetOrDelIn x k
  | .jp jd k => hasOsetOrDelIn x jd.value || hasOsetOrDelIn x k
  | .cases cs => cs.alts.any fun alt => hasOsetOrDelIn x alt.getCode
  | .jmp .. | .return .. | .unreach .. => false

/-- Check whether `x` is freed as a shell via `Code.del` inside `c`. -/
private partial def hasDelIn (x : FVarId) (c : Code .impure) : Bool :=
  match c with
  | .del y k => y == x || hasDelIn x k
  | .let _ k | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k
  | .inc _ _ _ _ k | .dec _ _ _ _ _ k => hasDelIn x k
  | .jp jd k => hasDelIn x jd.value || hasDelIn x k
  | .cases cs => cs.alts.any fun alt => hasDelIn x alt.getCode
  | .jmp .. | .return .. | .unreach .. => false

/-- Check whether every path in `c` either `oset`s or `del`s `x` (and never `dec`s `x`). -/
private partial def everyPathOsetsOrDels (x : FVarId) (c : Code .impure) : Bool :=
  match c with
  | .oset y _ _ k => y == x || everyPathOsetsOrDels x k
  | .del y k => y == x || everyPathOsetsOrDels x k
  | .dec y _ _ _ _ k => if y == x then false else everyPathOsetsOrDels x k
  | .let _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k
  | .inc _ _ _ _ k => everyPathOsetsOrDels x k
  | .jp jd k => everyPathOsetsOrDels x jd.value || everyPathOsetsOrDels x k
  | .cases cs => !cs.alts.isEmpty && cs.alts.all fun alt => everyPathOsetsOrDels x alt.getCode
  | .jmp .. | .return .. => false
  | .unreach .. => true

/-- Check whether `c` is a compiler-specialized `._at_.` helper declaration. -/
private def isAtSpecHelperName (n : Name) : Bool :=
  n.components.any fun | .str .anonymous "_at_" => true | _ => false

/-- Check whether `k` overwrites `arr[idx]` via `Array.uset`/`Array.set` before `elem` is used. -/
private partial def hasArrayStoreBeforeElemUse (arr idx elem : FVarId) (c : Code .impure) : Bool :=
  let argUsesElem : LCNF.Arg .impure → Bool
    | .fvar v => v == elem
    | .erased => false
  match c with
  | .let ld k =>
    match ld.value with
    | .fap g args =>
      if args.any argUsesElem then false
      else if (g == ``Array.uset || g == ``Array.set) &&
          (args[1]? == some (LCNF.Arg.fvar arr)) && (args[2]? == some (LCNF.Arg.fvar idx)) then
        true
      else
        hasArrayStoreBeforeElemUse arr idx elem k
    | .ctor _ as | .pap _ as =>
      if as.any argUsesElem then false else hasArrayStoreBeforeElemUse arr idx elem k
    | .lit _ | .erased => hasArrayStoreBeforeElemUse arr idx elem k
    | _ => false
  | .inc v _ _ _ k | .dec v _ _ _ _ k =>
    if v == elem then false else hasArrayStoreBeforeElemUse arr idx elem k
  | _ => false

/-- Check whether `body` returns any object `FVarId` (e.g. after `retborrow` fault on a scalar fn). -/
private partial def bodyReturnsObjVar (knownObjs : FVarIdSet) (c : Code .impure) : Bool :=
  match c with
  | .let ld k =>
    let knownObjs := if ld.type.isPossibleRef then knownObjs.insert ld.fvarId else knownObjs
    bodyReturnsObjVar knownObjs k
  | .jp jd k =>
    let knownBody := jd.params.foldl (init := knownObjs) fun acc p =>
      if p.type.isPossibleRef then acc.insert p.fvarId else acc
    bodyReturnsObjVar knownBody jd.value || bodyReturnsObjVar knownObjs k
  | .cases cs => cs.alts.any fun alt => bodyReturnsObjVar knownObjs alt.getCode
  | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k
  | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k => bodyReturnsObjVar knownObjs k
  | .return x => knownObjs.contains x
  | .jmp .. | .unreach .. => false

/-- Check whether `x` is mutated via `oset` inside `c`. -/
private partial def collectOsetSlotsOn (x : FVarId) (c : Code .impure) : Array Nat :=
  match c with
  | .oset y slot _ k =>
    let rest := collectOsetSlotsOn x k
    if y == x && !rest.contains slot then #[slot] ++ rest else rest
  | .let _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k
  | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k => collectOsetSlotsOn x k
  | .jp jd k =>
    let a := collectOsetSlotsOn x jd.value
    (collectOsetSlotsOn x k).foldl (init := a) fun acc s => if acc.contains s then acc else acc.push s
  | .cases cs =>
    cs.alts.foldl (init := #[]) fun acc alt =>
      (collectOsetSlotsOn x alt.getCode).foldl (init := acc) fun a s => if a.contains s then a else a.push s
  | .jmp .. | .return .. | .unreach .. => #[]

/-- Detect whether `c` starts with an immediate `dec u 1` and never uses `u` afterward (`ExpandResetReuse` unused-slot drop). -/
private def isImmediateUnusedDrop (u : FVarId) : Code .impure → Option (Code .impure)
  | .dec y 1 _ _ _ k =>
    if y == u && !(codeFreeUses {} k).contains u then some k else none
  | _ => none

/-- Check whether `c` contains an `ExpandResetReuse` unread-field drop `let u := oproj slot parent; dec u 1` on `(parent, slot)`. -/
private partial def hasUnusedDropOnSlot (parent : FVarId) (slot : Nat) (c : Code .impure) : Bool :=
  match c with
  | .let ld k =>
    let hit := match ld.value with
      | .oproj s p => p == parent && s == slot && (isImmediateUnusedDrop ld.fvarId k).isSome
      | _ => false
    hit || hasUnusedDropOnSlot parent slot k
  | .jp jd k => hasUnusedDropOnSlot parent slot jd.value || hasUnusedDropOnSlot parent slot k
  | .cases cs => cs.alts.any fun alt => hasUnusedDropOnSlot parent slot alt.getCode
  | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k
  | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k => hasUnusedDropOnSlot parent slot k
  | .jmp .. | .return .. | .unreach .. => false

/-- Extract `(incVars, resetJpId, isSharedId)` from a `resetjp` slow-path `Bool.true` arm:
    `inc f_1; ...; inc f_m; dec orig; jmp resetJp #[.erased, .fvar isSharedId]`. -/
private partial def matchResetSlowArm? (orig : FVarId) (c : Code .impure) (incs : Array FVarId := #[]) :
    Option (Array FVarId × FVarId × FVarId) :=
  match c with
  | .inc v 1 _ _ k => matchResetSlowArm? orig k (incs.push v)
  | .dec d 1 _ _ _ (.jmp jpId #[.erased, .fvar shId]) =>
    if d == orig then some (incs, jpId, shId) else none
  | _ => none

/-- Match `resetjp` fast-path `Bool.false` arm ending in `jmp resetJp #[.fvar orig, .fvar shId]`. -/
private partial def matchResetFastArm? (orig : FVarId) (resetJp : FVarId) (shId : FVarId)
    (c : Code .impure) : Bool :=
  match c with
  | .jmp jpId #[.fvar a, .fvar s] => jpId == resetJp && a == orig && s == shId
  | .let ld (.dec u 1 _ _ _ k) =>
    match ld.value with
    | .oproj _ p => p == orig && u == ld.fvarId && matchResetFastArm? orig resetJp shId k
    | _ => false
  | _ => false

/-- Detect `.jp resetJpDecl (.let shDecl (.cases cs))` where `shDecl` is `.isShared orig` and `cs`
    is an `ExpandResetReuse.expand` fast/slow diamond on `orig`. -/
private def matchResetJpBlockOn? (orig : FVarId) (c : Code .impure) : Option FVarId :=
  match c with
  | .jp jd (.let shLd (.cases cs)) =>
    match shLd.value with
    | .isShared y =>
      if y != orig || cs.alts.size != 2 then none
      else
        match cs.alts.toList with
        | [.ctorAlt i0 b0, .ctorAlt i1 b1] =>
          let (falseArm?, trueArm?) :=
            if i0.name == ``Bool.false && i1.name == ``Bool.true then (some b0, some b1)
            else if i1.name == ``Bool.false && i0.name == ``Bool.true then (some b1, some b0)
            else (none, none)
          match falseArm?, trueArm? with
          | some bFalse, some bTrue =>
            match matchResetSlowArm? orig bTrue with
            | some (_, rJpId, shId) =>
              if rJpId == jd.fvarId && shId == shLd.fvarId && matchResetFastArm? orig rJpId shId bFalse then
                some jd.fvarId
              else none
            | none => none
          | _, _ => none
        | _ => none
    | _ => none
  | _ => none

/-- True iff `c` (after any remaining sibling `oproj`s on `orig`) immediately enters a `resetjp` diamond on `orig`. -/
private partial def isFollowedByResetJpOn (orig : FVarId) (c : Code .impure) : Bool :=
  if (matchResetJpBlockOn? orig c).isSome then true
  else match c with
    | .let ld k =>
      match ld.value with
      | .oproj _ p => p == orig && isFollowedByResetJpOn orig k
      | _ => false
    | _ => false

/-- Strip `let u := oproj _ orig; dec u 1` fast-path unread-slot drops when `orig` was pre-dismantled. -/
private partial def stripFastArmUnusedDrops (orig : FVarId) (c : Code .impure) : Code .impure :=
  match c with
  | .let ld (.dec u 1 _ _ _ k) =>
    match ld.value with
    | .oproj _ p => if p == orig && u == ld.fvarId then stripFastArmUnusedDrops orig k else c
    | _ => c
  | _ => c

/-- Strip `inc f_i 1` slow-path field increments when `orig` was pre-dismantled before `resetjp`. -/
private partial def stripSlowArmFieldIncs (c : Code .impure) : Code .impure :=
  match c with
  | .inc _ 1 _ _ k => stripSlowArmFieldIncs k
  | _ => c

/-- Union-find & layout accumulator for typing all object `VarId`s of one `Decl .impure`. -/
private structure UFState where
  parent : Std.HashMap Nat Nat := {}
  nonDownNodes : Std.HashSet Nat := {}
  closureNodes : Std.HashSet Nat := {}
  structNodes : Std.HashSet Nat := {}
  maxBytes : Std.HashMap Nat Nat := {}
  /-- `(node, slot) ↦ (slotChildNode, requiresUniqueField)` -/
  slotMap : Std.HashMap (Nat × Nat) (Nat × Bool) := {}
  nextNode : Nat := 100000

private partial def ufFind (st : UFState) (x : Nat) : Nat :=
  match st.parent[x]? with
  | some p => if p == x then x else ufFind st p
  | none => x

private def ufUnion (st : UFState) (a b : Nat) : UFState :=
  let ra := ufFind st a
  let rb := ufFind st b
  if ra == rb then st else { st with parent := st.parent.insert ra rb }

private def ufEnsureSlot (st : UFState) (node : Nat) (slot : Nat) (reqUniq : Bool := false) :
    UFState × Nat :=
  let r := ufFind st node
  let st := { st with structNodes := st.structNodes.insert r }
  match st.slotMap[(r, slot)]? with
  | some (childNode, oldU) =>
    let st := if reqUniq && !oldU then
        { st with slotMap := st.slotMap.insert (r, slot) (childNode, true) }
      else st
    (st, childNode)
  | none =>
    let fresh := st.nextNode
    let st := { st with
      nextNode := fresh + 1
      slotMap := st.slotMap.insert (r, slot) (fresh, reqUniq)
    }
    (st, fresh)

private def ufNoteBytes (st : UFState) (node : Nat) (minBytes : Nat) : UFState :=
  let r := ufFind st node
  let cur := st.maxBytes.getD r 8
  { st with
    structNodes := st.structNodes.insert r
    maxBytes := st.maxBytes.insert r (Nat.max cur minBytes)
  }

/-- Output of translating a `Decl .impure` into `Verification.OwnershipCore`. -/
structure TranslatedDecl where
  isNonDowngradeable : Verification.TypeTag → Bool
  layouts : Verification.LayoutEnv
  prog : Verification.Prog
  fn : Verification.FnDecl
  varNames : Std.HashMap Verification.VarId Name
  trackedCount : Nat

private structure BridgeState where
  nextVarId : Nat := 1
  uf : UFState := {}
  varNames : Std.HashMap Nat Name := {}
  objVars : Std.HashSet Nat := {}
  /-- `VarId`s of persistent zero-arity globals (lifted to synthetic borrowed entry params with `lends := false`). -/
  globalConsts : Array (Nat × Nat) := #[]
  isSharedVars : FVarIdSet := {}
  /-- Active `oproj` bindings `(fvarId, varId, parentFVar, slot, wantUniq, explicitUniq)` in lexical scope. -/
  oprojInScope : Array (FVarId × Nat × FVarId × Nat × Bool × Bool) := #[]
  /-- `resetjp` `isShared` formal param `FVarId ↦ erasedObjParamVarId` (for dropping dummy token on `cidx == 1`). -/
  resetJpSharedToObj : Std.HashMap FVarId Nat := {}
  /-- Pre-dismantled `resetjp` `FVarId ↦ (origFVar, #[(slot, projFVar)])`. -/
  preDismantledResetJps : Std.HashMap FVarId (FVarId × Array (Nat × FVarId)) := {}
  /-- `resetjp` `isShared` formal param `FVarId ↦ (resetObjParamFVar, resetObjParamVid, #[(slot, projFVar)])`. -/
  resetJpSharedToExtracted : Std.HashMap FVarId (FVarId × Nat × Array (Nat × FVarId)) := {}

private abbrev BridgeM := StateRefT BridgeState CompilerM

private def mintVar (name : Name) (isObj : Bool) (isNonDown : Bool := false)
    (isClos : Bool := false) : BridgeM Nat := do
  let st ← get
  let id := st.nextVarId
  let mut uf := st.uf
  if isNonDown then uf := { uf with nonDownNodes := uf.nonDownNodes.insert id }
  if isClos then uf := { uf with closureNodes := uf.closureNodes.insert id }
  let objVars := if isObj then st.objVars.insert id else st.objVars
  set { st with
    nextVarId := id + 1
    uf
    varNames := st.varNames.insert id (prettyVarName name)
    objVars
  }
  return id

private def unifyVars (a b : Nat) : BridgeM Unit :=
  modify fun s => { s with uf := ufUnion s.uf a b }

private def ensureSlotVar (parentVar : Nat) (slot : Nat) (reqUniq : Bool := false) : BridgeM Nat := do
  let st ← get
  let (uf', childNode) := ufEnsureSlot st.uf parentVar slot reqUniq
  set { st with uf := uf' }
  return childNode

private def noteScalarBytes (parentVar : Nat) (minBytes : Nat) : BridgeM Unit :=
  modify fun s => { s with uf := ufNoteBytes s.uf parentVar minBytes }

private def markStructVar (v : Nat) : BridgeM Unit :=
  modify fun s => { s with uf := { s.uf with structNodes := s.uf.structNodes.insert (ufFind s.uf v) } }

/--
Intermediate untyped `RawLCNFCode` skeleton referencing `UFState` node IDs for `TypeTag`s; resolved
to concrete `TypeTag` strings and padded constructor layouts once union-find completes.
-/
private inductive PreLetVal where
  | litNat (n : Nat)
  | copy (src : Nat)
  | binOp (op : Verification.BinOp) (lhs rhs : Verification.Arg)
  | globalConst (node : Nat)
  | dummyObj (node : Nat)
  | dummySharedObj (node : Nat)
  | ctor (node : Nat) (cidx : Nat) (args : List Verification.Arg) (argUniqs : List Bool := [])
  | oproj (slot : Nat) (src : Nat)
  | sproj (byteOff : Nat) (src : Nat)
  | isShared (src : Nat)
  | reset (n : Nat) (src : Nat)
  | reuse (tok : Nat) (node : Nat) (cidx : Nat) (args : List Verification.Arg) (argUniqs : List Bool := [])
  | pap (fn : String) (args : List Verification.Arg)
  | call (fn : String) (args : List Verification.Arg)

mutual
private inductive PreAlt where
  | ctorAlt (cidx : Nat) (code : PreCode)
  | defaultAlt (code : PreCode)

private inductive PreCode where
  | letDecl (x : Nat) (own : Verification.ParamOwn) (tyNode? : Option Nat) (val : PreLetVal) (k : PreCode)
  | jpDecl (j : Nat) (params : List (Nat × Option Nat × Verification.ParamOwn)) (body : PreCode) (k : PreCode)
  | jmp (j : Nat) (args : List Verification.Arg)
  | cases (discr : Nat) (alts : List PreAlt)
  | ret (x : Nat)
  | unreach
  | oset (x : Nat) (slot : Nat) (y : Verification.Arg) (k : PreCode)
  | sset (x : Nat) (byteOff : Nat) (y : Nat) (k : PreCode)
  | setTag (x : Nat) (cidx : Nat) (k : PreCode)
  | inc (x : Nat) (n : Nat) (p : Bool) (k : PreCode)
  | dec (x : Nat) (n : Nat) (p : Bool) (k : PreCode)
  | del (x : Nat) (k : PreCode)
end

private structure PreCallee where
  name : String
  params : List (Nat × Option Nat × Verification.ParamOwn × Bool)
  resultOwn : Verification.ParamOwn
  resultTyNode? : Option Nat

private structure ScopeCtx where
  closedStrs : Std.HashMap Name String
  nonDownVars : FVarIdSet
  claimTracked : FVarIdSet
  uniqUsed : FVarIdSet
  retTyNode? : Option Nat
  borrowedFVars : FVarIdSet
  persistentFVars : FVarIdSet
  /-- Persistent zero-arity globals (`fvar ↦ origGlobalVid`) never erased on `_pconst` minting so
      borrowed uses read `origGlobalVid` and subsequent `inc`s after consumption re-arm `persistentFVars`. -/
  persistentRootFVars : Std.HashMap FVarId Nat := {}
  /-- Remaining owned references on the currently active `_pconst` binding for a persistent global. -/
  persistentOwnedRem : Std.HashMap FVarId Nat := {}
  /-- Non-`@*` projections (`childFVar ↦ rootParentFVar`) copied out via `inc` from a `@*` container before
      any modification/drop of `rootParentFVar` (retaining real `.oproj` loan up to `inc`, then rebinding to `.dummySharedObj`). -/
  sharedProjCopyFVars : Std.HashMap FVarId FVarId := {}
  /-- Non-`@*`, non-`nonDown` projections (`childFVar ↦ (parentFVar, origProjVid)`) from owned parents. -/
  projParentFVars : Std.HashMap FVarId (FVarId × Nat) := {}
  /-- Active detached shared copies of non-unique `oproj`s (`childFVar ↦ (origProjVid, remainingOwnedRefs)`). -/
  detachedProjOrig : Std.HashMap FVarId (Nat × Nat) := {}
  /-- Variables refined to a runtime scalar tag inside a `cases` arm (`info.isScalar` / `defaultIsScalar`). -/
  scalarRefinedFVars : FVarIdSet := {}
  /-- Non-scalar `cases` scrutinees whose exact constructor is known in the current arm (`discr ↦ ctorName`). -/
  knownAltCtor : Std.HashMap FVarId Name := {}
  /-- Transitive root `@*` container `FVarId` for borrowed element/field projections (`childFVar ↦ rootParentFVar`). -/
  borrowedRootFVars : Std.HashMap FVarId FVarId := {}
  uniqueHintFVars : FVarIdSet := {}
  /-- Un-`inc`'d `oproj` `FVarId`s (`owners == 0`, so never auto-dropped on scalar `ctorAlt`s). -/
  unownedProjFVars : FVarIdSet := {}
  /-- `oproj` `FVarId`s that already executed `Code.inc` prior to a container dismantle. -/
  incdProjFVars : FVarIdSet := {}
  /-- Owned `FVarId`s duplicated via `Code.inc` in the current scope. -/
  incdFVars : FVarIdSet := {}
  /-- Dummy `resetjp` object tokens already dropped on the current path. -/
  droppedResetTokens : Std.HashSet Nat := {}
  /-- Dismantled containers already re-shelled on the current path. -/
  dismantledFVars : FVarIdSet := {}
  /-- Fields taken out of a dismantled container (`container ↦ (slot, child)`) that the current path has
      not overwritten. Such a field is still in the container: when the container is handed on, the
      model puts the child back (`writeBack`). -/
  pendingWriteBack : Std.HashMap FVarId (Array (Nat × FVarId)) := {}
  varMap : Std.HashMap FVarId Nat := {}
  jpParamMap : Std.HashMap FVarId (Array (FVarId × Nat × Bool × Bool)) := {}

private def allocDummyObjFor (targetNode : Nat) (forBorrow : Bool := false) :
    BridgeM (Nat × (PreCode → PreCode)) := do
  let vid ← mintVar `_dummy true
  unifyVars vid targetNode
  markStructVar vid
  if forBorrow then
    modify fun s => { s with globalConsts := s.globalConsts.push (vid, targetNode) }
    return (vid, fun k => .letDecl vid .shared (some vid) (.globalConst vid) k)
  else
    return (vid, fun k => .letDecl vid .unique (some vid) (.dummyObj vid) k)

/-- True iff every path in `c` consumes/drops/returns `x` or passes `x` explicitly to a `jmp`,
    rather than leaving `x` as an unpassed free variable of an outer join point. -/
private partial def isPassedToJmpOrConsumed (x : FVarId) (c : Code .impure) : CompilerM Bool := do
  match c with
  | .let ld k =>
    let consumed ← match ld.value with
      | .ctor _ as | .reuse _ _ _ as | .pap _ as => pure (as.any (· == .fvar x))
      | .fvar g as => pure (g == x || as.any (· == .fvar x))
      | .fap f as =>
        if !as.any (· == .fvar x) then pure false
        else
          let ps := ((← getImpureSignature? f).map (·.params)).getD #[]
          pure <| (List.range as.size).any fun i =>
            as[i]! == .fvar x && !((ps[i]?.map (·.borrow)).getD false)
      | _ => pure false
    if consumed then return true
    isPassedToJmpOrConsumed x k
  | .dec v _ _ _ _ k => if v == x then return true else isPassedToJmpOrConsumed x k
  | .del v k => if v == x then return true else isPassedToJmpOrConsumed x k
  | .oset _ _ y k => if y == .fvar x then return true else isPassedToJmpOrConsumed x k
  | .inc _ _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k => isPassedToJmpOrConsumed x k
  | .jp _ k => isPassedToJmpOrConsumed x k
  | .cases cs => cs.alts.allM fun alt => isPassedToJmpOrConsumed x alt.getCode
  | .jmp _ args => return args.any (· == .fvar x)
  | .return v => return v == x
  | .unreach _ => return true

private def consumeOwnedRef (ctx : ScopeCtx) (v : FVarId) (count : Nat := 1) : ScopeCtx :=
  let ctx := match ctx.persistentOwnedRem[v]?, ctx.persistentRootFVars[v]? with
    | some rem, some origVid =>
      if rem <= count then
        { ctx with
          varMap := ctx.varMap.insert v origVid
          persistentFVars := ctx.persistentFVars.insert v
          persistentOwnedRem := ctx.persistentOwnedRem.erase v
          incdFVars := ctx.incdFVars.erase v }
      else
        { ctx with persistentOwnedRem := ctx.persistentOwnedRem.insert v (rem - count) }
    | _, _ => ctx
  match ctx.detachedProjOrig[v]? with
  | some (origVid, rem) =>
    if rem <= count then
      { ctx with
        varMap := ctx.varMap.insert v origVid
        unownedProjFVars := ctx.unownedProjFVars.insert v
        detachedProjOrig := ctx.detachedProjOrig.erase v
        incdFVars := ctx.incdFVars.erase v }
    else
      { ctx with detachedProjOrig := ctx.detachedProjOrig.insert v (origVid, rem - count) }
  | none => ctx

private def consumeOwnedArgs (ctx : ScopeCtx) (args : Array (LCNF.Arg .impure)) : ScopeCtx :=
  args.foldl (init := ctx) fun c a =>
    match a with
    | .fvar v => consumeOwnedRef c v 1
    | .erased => c

/-- Convert an `Arg .impure` into a `Verification.Arg` matching expected `.obj targetNode` or `.scalar`. -/
private def lowerArgFor (ctx : ScopeCtx) (a : LCNF.Arg .impure) (expectObjNode? : Option Nat)
    (forBorrow : Bool := false) : BridgeM (Verification.Arg × (PreCode → PreCode)) := do
  match expectObjNode?, a with
  | none, .erased => return (.lit 0, id)
  | none, .fvar x =>
    let vid := ctx.varMap.getD x 0
    if (← get).objVars.contains vid then
      return (.lit 0, id)
    else
      return (.var vid, id)
  | some targetNode, .erased =>
    let (d, w) ← allocDummyObjFor targetNode forBorrow
    return (.var d, w)
  | some targetNode, .fvar x =>
    if ctx.scalarRefinedFVars.contains x then
      let (d, w) ← allocDummyObjFor targetNode forBorrow
      return (.var d, w)
    if forBorrow then
      if let some origVid := ctx.persistentRootFVars[x]? then
        if (← get).objVars.contains origVid then
          unifyVars origVid targetNode
          return (.var origVid, id)
    let vid := ctx.varMap.getD x 0
    if (← get).objVars.contains vid then
      unifyVars vid targetNode
      return (.var vid, id)
    else
      let (boxId, w) ← allocDummyObjFor targetNode forBorrow
      return (.var boxId, w)

/--
Translate `Decl .impure` into `TranslatedDecl` ready for `Verification.checkFnDecl`.
-/
partial def translateToCore (d : Decl .impure)
    (closedStrs : Std.HashMap Name String := {}) : CompilerM TranslatedDecl := do
  let .code body := d.value | return {
    isNonDowngradeable := fun _ => false, layouts := [], prog := [],
    fn := { name := d.name.toString, params := [], resultOwn := .shared, resultTy := .scalar, body := .unreach },
    varNames := {}, trackedCount := 0
  }
  let nonDownVars ← collectNonDowngradeableVars d body
  let claimTracked := collectClaimTracked body
  let (jpErasedParamIdx, resetJpObjParams) := computeJpErasedParamIdx body
  let uniqUsed ← collectUniqueUsedVars d body nonDownVars claimTracked resetJpObjParams

  let isSpecHelper :=
    isAtSpecHelperName d.name && !d.params.any (·.isUniqueAtUse) && nonDownVars.isEmpty &&
    (d.resultOwn == .unique || codeHasUniqueOrReset body)

  let action : BridgeM (List (Nat × Option Nat × Verification.ParamOwn) × Option Nat × PreCode × Array PreCallee × Nat) := do
    let mut varMap : Std.HashMap FVarId Nat := {}
    let mut borrowedFVars : FVarIdSet := {}
    let mut uniqueHintFVars : FVarIdSet := {}
    let mut knownObjs : FVarIdSet := {}
    let mut preParams : List (Nat × Option Nat × Verification.ParamOwn) := []
    let mut trackedCount := nonDownVars.size
    for p in d.params do
      let isObj := p.type.isPossibleRef
      if isObj then knownObjs := knownObjs.insert p.fvarId
      let isND := isObj && nonDownVars.contains p.fvarId
      let seedClaim := isObj && !p.borrow && claimTracked.contains p.fvarId
      let specUniq := isObj && !p.borrow && isSpecHelper && !hasIncIn p.fvarId body
      let pOwn : Verification.ParamOwn :=
        if !isObj then .shared
        else if p.borrow then .borrowed
        else if p.isUniqueAtUse || isND || seedClaim || specUniq then .unique
        else .shared
      if isObj && (p.isUniqueAtUse || isND || p.borrow || seedClaim || specUniq) then
        trackedCount := trackedCount + 1
      if pOwn == .unique then
        uniqueHintFVars := uniqueHintFVars.insert p.fvarId
      if p.borrow then
        borrowedFVars := borrowedFVars.insert p.fvarId
      let vid ← mintVar p.binderName isObj isND
      varMap := varMap.insert p.fvarId vid
      preParams := preParams ++ [(vid, if isObj then some vid else none, pOwn)]

    let retIsObj := d.type.isPossibleRef || bodyReturnsObjVar knownObjs body
    let retNode? ← if retIsObj then
        let r ← mintVar `_ret true
        pure (some r)
      else pure none

    let calleesBox ← IO.mkRef (#[] : Array PreCallee)

    let rec go (ctx : ScopeCtx) (code : Code .impure) : BridgeM PreCode := do
      let isAtSpecFn := isAtSpecHelperName d.name
      let mkUnpromoteCall (srcVid : Nat) (isNDChild : Bool) : BridgeM (Nat × (PreCode → PreCode)) := do
        let cleanVid ← mintVar `_unprom true isNDChild
        unifyVars cleanVid srcVid
        markStructVar cleanVid
        let pid ← mintVar `_upArg true
        unifyVars pid srcVid
        let stubName := s!"__unprom@{cleanVid}"
        let cs ← liftM (m := IO) calleesBox.get
        liftM (m := IO) <| calleesBox.set (cs.push {
          name := stubName
          params := [(pid, some pid, .unique, true)]
          resultOwn := .unique
          resultTyNode? := some cleanVid
        })
        return (cleanVid, fun inner => .letDecl cleanVid .unique (some cleanVid) (.call stubName [.var srcVid]) inner)

      let lowerCtorSlotArg (ctx : ScopeCtx) (a : LCNF.Arg .impure) (sNode : Nat) :
          BridgeM (Verification.Arg × (PreCode → PreCode) × Bool) := do
        if isAtSpecFn then
          if let .fvar v := a then
            if ctx.incdFVars.contains v && !ctx.nonDownVars.contains v then
              let vid := ctx.varMap.getD v 0
              if (← get).objVars.contains vid then
                unifyVars vid sNode
                let cvid ← mintVar `_varField true false
                unifyVars cvid sNode
                markStructVar cvid
                let pid ← mintVar `_vfArg true
                unifyVars pid sNode
                let stubName := s!"__var_field@{cvid}"
                let cs ← liftM (m := IO) calleesBox.get
                liftM (m := IO) <| calleesBox.set (cs.push {
                  name := stubName
                  params := [(pid, some pid, .shared, true)]
                  resultOwn := .unique
                  resultTyNode? := some cvid
                })
                return (.var cvid, fun inner => .letDecl cvid .unique (some cvid) (.call stubName [.var vid]) inner, true)
        let isUniqArg ← match a with
          | .erased => pure true
          | .fvar v =>
            if ctx.scalarRefinedFVars.contains v then pure true
            else
              let vid := ctx.varMap.getD v 0
              if !(← get).objVars.contains vid then pure true
              else pure (ctx.uniqueHintFVars.contains v || ctx.nonDownVars.contains v)
        let (va, vw) ← lowerArgFor ctx a (some sNode)
        return (va, vw, isUniqArg)

      -- Helper to dismantle an `ExpandResetReuse` container `pfv` (or pre-`resetjp` container):
      let dismantleContainer (ctx : ScopeCtx) (pfv : FVarId) (restCode : Code .impure)
          (forResetJp? : Option FVarId := none) : BridgeM (ScopeCtx × (PreCode → PreCode)) := do
        let some origVid := ctx.varMap[pfv]? | return (ctx, id)
        let overwritten := collectOsetSlotsOn pfv restCode
        let liveAfter := codeFreeUses {} restCode
        let extractAll := forResetJp?.isSome
        -- Latest un-`inc`'d projection per slot of `pfv`:
        let mut bySlot : Std.HashMap Nat (FVarId × Nat × Bool × Bool) := {}
        for (cfv, cvid, p, slot, wU, expU) in (← get).oprojInScope do
          if p == pfv && !ctx.incdProjFVars.contains cfv then
            bySlot := bySlot.insert slot (cfv, cvid, wU, expU)
        -- Remove old `oprojInScope` entries for `pfv` so `del` never double-promotes consumed slots:
        modify fun st => { st with
          oprojInScope := st.oprojInScope.filter fun (_, _, p, _, _, _) => p != pfv }
        let maxSlot := bySlot.fold (init := overwritten.foldl (init := 0) (fun m s => Nat.max m (s + 1)))
          fun m s _ => Nat.max m (s + 1)
        let shellVid ← mintVar `_shell true (ctx.nonDownVars.contains pfv)
        unifyVars shellVid origVid
        markStructVar shellVid
        let mut dummyWraps : PreCode → PreCode := id
        let mut unpromWraps : PreCode → PreCode := id
        let mut ctorArgs : List Verification.Arg := []
        let mut uniqIncList : Array Nat := #[]
        let mut sharedAfterDec : Array (Nat × Nat) := #[]
        let mut reprojs : Array (FVarId × Nat × Nat × Bool × Bool) := #[]
        let mut borrowedKeep : Array (Nat × Nat) := #[]
        let mut extractedPairs : Array (Nat × FVarId) := #[]
        let mut nextVarMap := ctx.varMap.insert pfv shellVid
        let mut nextUnowned := ctx.unownedProjFVars
        let mut nextBorrowed := ctx.borrowedFVars
        for s in 0...maxSlot do
          let sNode ← ensureSlotVar shellVid s
          match bySlot[s]? with
          | some (cfv, cvid, wU, expU) =>
            if extractAll || overwritten.contains s then
              if liveAfter.contains cfv then
                nextUnowned := nextUnowned.erase cfv
                extractedPairs := extractedPairs.push (s, cfv)
                if wU then
                  uniqIncList := uniqIncList.push cvid
                  let (cleanVid, uw) ← mkUnpromoteCall cvid (ctx.nonDownVars.contains cfv)
                  unpromWraps := unpromWraps ∘ uw
                  nextVarMap := nextVarMap.insert cfv cleanVid
                else
                  let freshShared ← mintVar `_extShared true false
                  unifyVars freshShared cvid
                  unifyVars freshShared sNode
                  markStructVar freshShared
                  nextVarMap := nextVarMap.insert cfv freshShared
                  sharedAfterDec := sharedAfterDec.push (freshShared, sNode)
              let (d, dw) ← allocDummyObjFor sNode false
              dummyWraps := dummyWraps ∘ dw
              ctorArgs := ctorArgs ++ [.var d]
            else
              if expU then
                uniqIncList := uniqIncList.push cvid
                unifyVars cvid sNode
                ctorArgs := ctorArgs ++ [.var cvid]
                if liveAfter.contains cfv then
                  let rvid ← mintVar `_reproj true (ctx.nonDownVars.contains cfv)
                  unifyVars rvid sNode
                  nextVarMap := nextVarMap.insert cfv rvid
                  nextUnowned := nextUnowned.insert cfv
                  reprojs := reprojs.push (cfv, rvid, s, wU, expU)
              else
                let (d, dw) ← allocDummyObjFor sNode false
                dummyWraps := dummyWraps ∘ dw
                ctorArgs := ctorArgs ++ [.var d]
                if liveAfter.contains cfv then
                  let bvid ← mintVar `_keepBorrow true false
                  unifyVars bvid cvid
                  unifyVars bvid sNode
                  markStructVar bvid
                  modify fun st => { st with globalConsts := st.globalConsts.push (bvid, sNode) }
                  nextVarMap := nextVarMap.insert cfv bvid
                  nextBorrowed := nextBorrowed.insert cfv
                  nextUnowned := nextUnowned.insert cfv
                  borrowedKeep := borrowedKeep.push (bvid, sNode)
          | none =>
            let (d, dw) ← allocDummyObjFor sNode false
            dummyWraps := dummyWraps ∘ dw
            ctorArgs := ctorArgs ++ [.var d]
        if let some rJpId := forResetJp? then
          modify fun st => { st with
            preDismantledResetJps := st.preDismantledResetJps.insert rJpId (pfv, extractedPairs) }
        for (cfv, rvid, s, wU, expU) in reprojs do
          modify fun st => { st with oprojInScope := st.oprojInScope.push (cfv, rvid, pfv, s, wU, expU) }
        let wrap (inner : PreCode) : PreCode := Id.run do
          let mut bodyWithReprojs := inner
          for (bvid, _) in borrowedKeep.reverse do
            bodyWithReprojs := .letDecl bvid .shared (some bvid) (.globalConst bvid) bodyWithReprojs
          for (_, rvid, s, wU, _) in reprojs.reverse do
            let own : Verification.ParamOwn := if wU then .unique else .shared
            bodyWithReprojs := .letDecl rvid own (some rvid) (.oproj s shellVid) bodyWithReprojs
          for (fvid, sNode) in sharedAfterDec.reverse do
            bodyWithReprojs := .letDecl fvid .shared (some sNode) (.dummySharedObj sNode) bodyWithReprojs
          bodyWithReprojs := unpromWraps bodyWithReprojs
          let mut out : PreCode :=
            dummyWraps (.letDecl shellVid .unique (some shellVid) (.ctor shellVid 0 ctorArgs) bodyWithReprojs)
          out := .dec origVid 1 false out
          for cvid in uniqIncList do
            out := .inc cvid 1 false out
          out := .setTag origVid 0 out
          return out
        let ctx' := { ctx with
          varMap := nextVarMap
          borrowedFVars := nextBorrowed
          unownedProjFVars := nextUnowned
          dismantledFVars := if forResetJp?.isSome then ctx.dismantledFVars else ctx.dismantledFVars.insert pfv
          pendingWriteBack :=
            if forResetJp?.isSome then ctx.pendingWriteBack
            else ctx.pendingWriteBack.insert pfv ((ctx.pendingWriteBack.getD pfv #[]) ++ extractedPairs)
        }
        return (ctx', wrap)

      -- `dismantleContainer` takes a field out of the container when some path overwrites its slot. On a
      -- path that does not, the compiled code leaves the field where it is, and the container is handed
      -- on with it. The model says so with an `oset` of the child just before the container is consumed.
      -- If that path had dropped the child, the `oset` is a use after move and the check reports it.
      let writeBack (ctx : ScopeCtx) (preWrap : PreCode → PreCode)
          (consumedArgs : Array (LCNF.Arg .impure)) : BridgeM (ScopeCtx × (PreCode → PreCode)) := do
        let mut pending := ctx.pendingWriteBack
        let mut wrap : PreCode → PreCode := preWrap
        for a in consumedArgs do
          if let .fvar v := a then
            if let some slots := pending[v]? then
              if let some shellVid := ctx.varMap[v]? then
                for (slot, cfv) in slots do
                  if let some cvid := ctx.varMap[cfv]? then
                    wrap := wrap ∘ (fun inner => .oset shellVid slot (.var cvid) inner)
              pending := pending.erase v
        return ({ ctx with pendingWriteBack := pending }, wrap)

      -- Detect `ExpandResetReuse` `expandUnique` un-`inc`'d slot move before consuming instruction:
      let maybeDismantle (ctx : ScopeCtx) (consumedArgs : Array (LCNF.Arg .impure))
          (restK : Code .impure) : BridgeM (ScopeCtx × (PreCode → PreCode)) := do
        let mut targetParent? : Option FVarId := none
        for a in consumedArgs do
          if let .fvar v := a then
            for (cfv, _, pfv, _, _, _) in (← get).oprojInScope do
              if cfv == v && !ctx.dismantledFVars.contains pfv &&
                  !ctx.borrowedFVars.contains pfv && !ctx.persistentFVars.contains pfv &&
                  !ctx.incdProjFVars.contains cfv &&
                  !hasDecIn pfv code && hasOsetOrDelIn pfv restK then
                targetParent? := some pfv
                break
        let some pfv := targetParent? | return (ctx, id)
        dismantleContainer ctx pfv code

      match code with
      | .let ld k =>
        -- Pattern 1: `ExpandResetReuse` unread-field immediate drop `let unused := oproj slot orig; dec unused 1 k`:
        if let .oproj slot orig := ld.value then
          if ld.type.isPossibleRef then
            if let some kAfterDrop := isImmediateUnusedDrop ld.fvarId k then
              if let some origVid := ctx.varMap[orig]? then
                if (← get).objVars.contains origVid then
                  if !ctx.dismantledFVars.contains orig && !ctx.borrowedFVars.contains orig &&
                      !ctx.persistentFVars.contains orig && !hasDecIn orig kAfterDrop &&
                      everyPathOsetsOrDels orig kAfterDrop then
                    let (ctx', dWrap) ← dismantleContainer ctx orig kAfterDrop
                    return dWrap (← go ctx' kAfterDrop)
                  else if (match stripFastArmUnusedDrops orig kAfterDrop with
                      | .jmp j #[.fvar a, _] => a == orig && jpErasedParamIdx.contains j
                      | _ => false) then
                    return ← go ctx kAfterDrop
                  else
                    let sNode ← ensureSlotVar origVid slot
                    let (d, dw) ← allocDummyObjFor sNode false
                    return dw (.oset origVid slot (.var d) (← go ctx kAfterDrop))

        let isND := ld.type.isPossibleRef && ctx.nonDownVars.contains ld.fvarId
        let seedClaim := ld.type.isPossibleRef && ctx.claimTracked.contains ld.fvarId
        match ld.value with
        | .lit (.uint64 v) =>
          let x ← mintVar ld.binderName false
          let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x }
          return .letDecl x .shared none (.litNat v.toNat) (← go ctx' k)
        | .lit (.uint32 v) =>
          let x ← mintVar ld.binderName false
          let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x }
          return .letDecl x .shared none (.litNat v.toNat) (← go ctx' k)
        | .lit (.uint16 v) =>
          let x ← mintVar ld.binderName false
          let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x }
          return .letDecl x .shared none (.litNat v.toNat) (← go ctx' k)
        | .lit (.uint8 v) =>
          let x ← mintVar ld.binderName false
          let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x }
          return .letDecl x .shared none (.litNat v.toNat) (← go ctx' k)
        | .lit (.usize v) =>
          let x ← mintVar ld.binderName false
          let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x }
          return .letDecl x .shared none (.litNat v.toNat) (← go ctx' k)
        | .lit (.nat v) =>
          if ld.type.isPossibleRef then
            -- Only a `Nat` too big for a scalar is still an object here (`ExplicitBoxing` types the
            -- rest `tagged`): like a string literal left in a body, a new object the code owns
            -- (`lean_cstr_to_nat`) and frees with a `dec`.
            let x ← mintVar ld.binderName true isND
            markStructVar x
            let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x }
            return .letDecl x .unique (some x) (.dummyObj x) (← go ctx' k)
          else
            let x ← mintVar ld.binderName false
            let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x }
            return .letDecl x .shared none (.litNat v) (← go ctx' k)
        | .lit (.str _) =>
          -- A string literal left in a body (`compiler.extract_closed false`, or a body
          -- `extract_closed` does not lift) is a new object the code owns (`lean_mk_string_unchecked`):
          -- the code frees it with a `dec` when it is done. A lifted one reaches here as a `.fap` of its
          -- persistent closed constant instead.
          if ld.type.isPossibleRef then
            let x ← mintVar ld.binderName true isND
            markStructVar x
            let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x }
            return .letDecl x .unique (some x) (.dummyObj x) (← go ctx' k)
          else
            let x ← mintVar ld.binderName false
            let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x }
            return .letDecl x .shared none (.litNat 0) (← go ctx' k)
        | .erased =>
          if ld.type.isPossibleRef then
            let x ← mintVar ld.binderName true
            markStructVar x
            modify fun s => { s with globalConsts := s.globalConsts.push (x, x) }
            let ctx' := { ctx with
              varMap := ctx.varMap.insert ld.fvarId x
              persistentFVars := ctx.persistentFVars.insert ld.fvarId
              persistentRootFVars := ctx.persistentRootFVars.insert ld.fvarId x
            }
            return .letDecl x .shared (some x) (.globalConst x) (← go ctx' k)
          else
            let x ← mintVar ld.binderName false
            let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x }
            return .letDecl x .shared none (.litNat 0) (← go ctx' k)
        | .sproj slot off y =>
          let yid := ctx.varMap.getD y 0
          let byteIdx := slot * 8 + off
          let x ← mintVar ld.binderName false
          let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x }
          if (← get).objVars.contains yid then
            noteScalarBytes yid (byteIdx + 8)
            return .letDecl x .shared none (.sproj byteIdx yid) (← go ctx' k)
          else
            return .letDecl x .shared none (.litNat 0) (← go ctx' k)
        | .uproj slot y =>
          let yid := ctx.varMap.getD y 0
          let byteIdx := slot * 8
          let x ← mintVar ld.binderName false
          let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x }
          if (← get).objVars.contains yid then
            noteScalarBytes yid (byteIdx + 8)
            return .letDecl x .shared none (.sproj byteIdx yid) (← go ctx' k)
          else
            return .letDecl x .shared none (.litNat 0) (← go ctx' k)
        | .unbox y =>
          let yid := ctx.varMap.getD y 0
          let x ← mintVar ld.binderName false
          let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x }
          if (← get).objVars.contains yid then
            noteScalarBytes yid 8
            return .letDecl x .shared none (.sproj 0 yid) (← go ctx' k)
          else
            return .letDecl x .shared none (.copy yid) (← go ctx' k)
        | .box _ y =>
          let yid := ctx.varMap.getD y 0
          let own : Verification.ParamOwn := if ld.isUniqueAtUse || seedClaim then .unique else .shared
          let x ← mintVar ld.binderName true isND
          let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x }
          if (← get).objVars.contains yid then
            unifyVars x yid
            return .letDecl x .shared (some x) (.copy yid) (← go ctx' k)
          else
            markStructVar x
            return .letDecl x own (some x) (.ctor x 0 []) (← go ctx' k)
        | .isShared y =>
          let (ctx, preWrap) ← maybeDismantle ctx #[.fvar y] k
          let yid := ctx.varMap.getD y 0
          let x ← mintVar ld.binderName false
          modify fun s => { s with isSharedVars := s.isSharedVars.insert ld.fvarId }
          let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x }
          if (← get).objVars.contains yid then
            return preWrap (.letDecl x .shared none (.isShared yid) (← go ctx' k))
          else
            return preWrap (.letDecl x .shared none (.litNat 1) (← go ctx' k))
        | .oproj slot y =>
          let yid := ctx.varMap.getD y 0
          if ld.type.isPossibleRef && (← get).objVars.contains yid then
            let explicitUniq := ld.isUniqueAtUse || isND
            let wantUniq := explicitUniq || seedClaim ||
              (ctx.uniqueHintFVars.contains y && !ctx.borrowedFVars.contains y && ctx.uniqUsed.contains ld.fvarId)
            let sNode ← ensureSlotVar yid slot wantUniq
            let x ← mintVar ld.binderName true isND
            unifyVars x sNode
            let bFVars := if ctx.borrowedFVars.contains y then ctx.borrowedFVars.insert ld.fvarId else ctx.borrowedFVars
            let nextProjsSameParent : Bool := match k with
              | .let nextLd _ => match nextLd.value with | .oproj _ p' => p' == y | _ => false
              | _ => false
            -- Shared (non-`@*`) field whose slot ownership (`1` RC) is transferred directly from an
            -- `ExpandResetReuse` `expandUnique` parent `y` (all paths `oset`/`del` `y` with no `dec y`
            -- and no unread-slot drop on `(y, slot)`): bind immediately as a detached `.dummySharedObj`
            -- (`owners = 1`) so any subsequent `inc` adds a second reference (`owners = 1 + n`).
            let parentTransfersSharedSlot :=
              !wantUniq && ctx.uniqueHintFVars.contains y && !ctx.borrowedFVars.contains y &&
              !ctx.persistentFVars.contains y && !hasUniqUsedOprojOnSlot ctx.uniqUsed y slot k &&
              !hasDecIn y k && everyPathOsetsOrDels y k &&
              ((collectOsetSlotsOn y k).contains slot || hasDelIn y k) &&
              !hasUnusedDropOnSlot y slot k
            if parentTransfersSharedSlot then
              markStructVar x
              let readTmp ← mintVar `_projRead false
              let ctx1 := { ctx with varMap := ctx.varMap.insert ld.fvarId x }
              let (ctx2, dWrap) ←
                if !nextProjsSameParent && !ctx1.dismantledFVars.contains y then
                  dismantleContainer ctx1 y k
                else
                  pure (ctx1, id)
              -- The slot is overwritten on some path only: on the others the field is still in `y`.
              let ctx2 := { ctx2 with pendingWriteBack :=
                ctx2.pendingWriteBack.insert y ((ctx2.pendingWriteBack.getD y #[]).push (slot, ld.fvarId)) }
              return .letDecl readTmp .shared none (.isShared yid)
                (.letDecl x .shared (some x) (.dummySharedObj x) (dWrap (← go ctx2 k)))
            -- Shared (non-`@*`) field copied out via `inc` from a `@*` container (or its borrowed element
            -- projection) on a slot that never has `@*` projections, where `inc` strictly precedes any
            -- modification/drop of `rootP`: emit real `.oproj slot yid` (preserving the `x → rootP` active
            -- loan in `OwnershipCore` up to `Code.inc`) and rebind to `.dummySharedObj` at `Code.inc` after
            -- probing both `rootP` and `x`.
            let bRoots := match ctx.borrowedRootFVars[y]? with
              | some r => ctx.borrowedRootFVars.insert ld.fvarId r
              | none => ctx.borrowedRootFVars
            let sharedRoot? : Option FVarId :=
              if ctx.uniqueHintFVars.contains y && !ctx.borrowedFVars.contains y then some y
              else ctx.borrowedRootFVars[y]?
            let sharedFieldCopyFromUniqueParent :=
              match sharedRoot? with
              | some rootP =>
                !wantUniq && !isFollowedByResetJpOn y k &&
                incStrictlyBeforeParentMod ld.fvarId rootP k &&
                !hasUniqUsedOprojOnSlot ctx.uniqUsed y slot k &&
                (rootP != y || hasDecIn y k || hasOsetOrDelIn y k)
              | none => false
            if let (true, some rootP) := (sharedFieldCopyFromUniqueParent, sharedRoot?) then
              let ctx' := { ctx with
                varMap := ctx.varMap.insert ld.fvarId x
                borrowedFVars := bFVars.insert ld.fvarId
                borrowedRootFVars := bRoots
                sharedProjCopyFVars := ctx.sharedProjCopyFVars.insert ld.fvarId rootP
                unownedProjFVars := ctx.unownedProjFVars.insert ld.fvarId
              }
              return .letDecl x .shared (some x) (.oproj slot yid) (← go ctx' k)
            else
              -- Multi-level unique non-downgradeable projection chain (`rootP -> ... -> y -> x`)
              -- where the intermediate projection `y` is un-`inc`'d, un-borrowed, and dead in `k`
              -- with no sibling live/promoted projections: probe `y` for readability and attach `x`
              -- directly to `(rootP, rootSlot)` so `inc x 1; ... dec rootP 1` promotes & unpromotes `x`.
              let collapsedRoot? : Option (FVarId × Nat × Nat) ← do
                if isND && wantUniq && !ctx.incdProjFVars.contains y &&
                    !ctx.borrowedFVars.contains y && !ctx.persistentFVars.contains y then
                  let usesK := codeFreeUses {} k
                  if !usesK.contains y then
                    let scopeProjs := (← get).oprojInScope
                    match scopeProjs.findRev? (fun (cfv, _, _, _, wU, _) => cfv == y && wU) with
                    | some (_, _, rootP, rootSlot, _, _) =>
                      let hasConflict := scopeProjs.any fun (cfv, _, p, s, _, _) =>
                        cfv != y && (p == y || (p == rootP && s == rootSlot)) &&
                        (ctx.incdProjFVars.contains cfv || usesK.contains cfv)
                      if !hasConflict then
                        if let some rootVid := ctx.varMap[rootP]? then
                          if (← get).objVars.contains rootVid then
                            pure (some (rootP, rootVid, rootSlot))
                          else pure none
                        else pure none
                      else pure none
                    | none => pure none
                  else pure none
                else pure none
              if let some (rootP, rootVid, rootSlot) := collapsedRoot? then
                let rootSlotNode ← ensureSlotVar rootVid rootSlot true
                unifyVars x rootSlotNode
                let readMid ← mintVar `_midProjRead false
                modify fun s => { s with oprojInScope := s.oprojInScope.push (ld.fvarId, x, rootP, rootSlot, true, true) }
                let ctx1 := { ctx with
                  varMap := ctx.varMap.insert ld.fvarId x
                  borrowedFVars := bFVars
                  borrowedRootFVars := bRoots
                  uniqueHintFVars := ctx.uniqueHintFVars.insert ld.fvarId
                  unownedProjFVars := ctx.unownedProjFVars.insert ld.fvarId
                }
                return .letDecl readMid .shared none (.isShared yid)
                  (.letDecl x .unique (some x) (.oproj rootSlot rootVid) (← go ctx1 k))
              let own : Verification.ParamOwn := if wantUniq then .unique else .shared
              modify fun s => { s with oprojInScope := s.oprojInScope.push (ld.fvarId, x, y, slot, wantUniq, wantUniq) }
              let uHints := if wantUniq then ctx.uniqueHintFVars.insert ld.fvarId else ctx.uniqueHintFVars
              let projParents :=
                if !wantUniq && !isND && !seedClaim && !ctx.uniqueHintFVars.contains y &&
                    !ctx.borrowedFVars.contains y && !ctx.persistentFVars.contains y &&
                    !isFollowedByResetJpOn y k && !hasUniqUsedOprojOnSlot ctx.uniqUsed y slot k then
                  ctx.projParentFVars.insert ld.fvarId (y, x)
                else ctx.projParentFVars
              let ctx1 := { ctx with
                varMap := ctx.varMap.insert ld.fvarId x
                borrowedFVars := bFVars
                borrowedRootFVars := bRoots
                projParentFVars := projParents
                uniqueHintFVars := uHints
                unownedProjFVars := ctx.unownedProjFVars.insert ld.fvarId
              }
              let nextImmediateSelfInc : Bool := match k with
                | .inc z _ _ _ _ => z == ld.fvarId
                | _ => false
              let (ctx2, dWrap) ←
                if !nextProjsSameParent && !nextImmediateSelfInc && !ctx1.dismantledFVars.contains y &&
                    !ctx1.borrowedFVars.contains y && !ctx1.persistentFVars.contains y then
                  if ctx1.uniqueHintFVars.contains y then
                    if let some rJpId := matchResetJpBlockOn? y k then
                      dismantleContainer ctx1 y k (forResetJp? := some rJpId)
                    else if !hasDecIn y k && everyPathOsetsOrDels y k then
                      dismantleContainer ctx1 y k
                    else
                      pure (ctx1, id)
                  else if !hasDecIn y k && everyPathOsetsOrDels y k then
                    dismantleContainer ctx1 y k
                  else
                    pure (ctx1, id)
                else
                  pure (ctx1, id)
              return .letDecl x own (some x) (.oproj slot yid) (dWrap (← go ctx2 k))
          else
            let x ← mintVar ld.binderName false
            let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x }
            if (← get).objVars.contains yid then
              noteScalarBytes yid 8
              return .letDecl x .shared none (.sproj 0 yid) (← go ctx' k)
            else
              return .letDecl x .shared none (.litNat 0) (← go ctx' k)
        | .ctor info args =>
          if !info.isRef then
            if ld.type.isPossibleRef then
              let x ← mintVar ld.binderName true
              markStructVar x
              let own : Verification.ParamOwn := if ld.isUniqueAtUse || isND || seedClaim then .unique else .shared
              let uHints := if own == .unique then ctx.uniqueHintFVars.insert ld.fvarId else ctx.uniqueHintFVars
              let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x, uniqueHintFVars := uHints }
              return .letDecl x own (some x) (.ctor x info.cidx []) (← go ctx' k)
            else
              let x ← mintVar ld.binderName false
              let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x }
              return .letDecl x .shared none (.litNat info.cidx) (← go ctx' k)
          let (ctx, preWrap) ← maybeDismantle ctx args k
          let (ctx, preWrap) ← writeBack ctx preWrap args
          let x ← mintVar ld.binderName true isND
          markStructVar x
          if info.ssize + info.usize * 8 > 0 then
            noteScalarBytes x (info.ssize + info.usize * 8)
          let mut preBinds : PreCode → PreCode := preWrap
          let mut cargs : List Verification.Arg := []
          let mut argUniqs : List Bool := []
          for h : i in *...args.size do
            let sNode ← ensureSlotVar x i
            let (ca, w, isU) ← lowerCtorSlotArg ctx args[i] sNode
            preBinds := preBinds ∘ w
            cargs := cargs ++ [ca]
            argUniqs := argUniqs ++ [isU]
          let own : Verification.ParamOwn := if ld.isUniqueAtUse || isND || seedClaim then .unique else .shared
          let uHints := if own == .unique then ctx.uniqueHintFVars.insert ld.fvarId else ctx.uniqueHintFVars
          let ctx := consumeOwnedArgs ctx args
          let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x, uniqueHintFVars := uHints }
          return preBinds (.letDecl x own (some x) (.ctor x info.cidx cargs argUniqs) (← go ctx' k))
        | .reset n y =>
          let yid := ctx.varMap.getD y 0
          let x ← mintVar ld.binderName true isND
          unifyVars x yid
          markStructVar x
          let own : Verification.ParamOwn := if ld.isUniqueAtUse || isND then .unique else .shared
          let uHints := if own == .unique then ctx.uniqueHintFVars.insert ld.fvarId else ctx.uniqueHintFVars
          let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x, uniqueHintFVars := uHints }
          return .letDecl x own (some x) (.reset n yid) (← go ctx' k)
        | .reuse tok info _ args =>
          let (ctx, preWrap) ← maybeDismantle ctx args k
          let (ctx, preWrap) ← writeBack ctx preWrap args
          let tid := ctx.varMap.getD tok 0
          let x ← mintVar ld.binderName true isND
          unifyVars x tid
          markStructVar x
          let mut preBinds : PreCode → PreCode := preWrap
          let mut cargs : List Verification.Arg := []
          let mut argUniqs : List Bool := []
          for h : i in *...args.size do
            let sNode ← ensureSlotVar x i
            let (ca, w, isU) ← lowerCtorSlotArg ctx args[i] sNode
            preBinds := preBinds ∘ w
            cargs := cargs ++ [ca]
            argUniqs := argUniqs ++ [isU]
          let own : Verification.ParamOwn := if ld.isUniqueAtUse || isND || seedClaim then .unique else .shared
          let uHints := if own == .unique then ctx.uniqueHintFVars.insert ld.fvarId else ctx.uniqueHintFVars
          let ctx := consumeOwnedArgs ctx args
          let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x, uniqueHintFVars := uHints }
          return preBinds (.letDecl x own (some x) (.reuse tid x info.cidx cargs argUniqs) (← go ctx' k))
        | .pap fn args =>
          let (ctx, preWrap) ← maybeDismantle ctx args k
          let (ctx, preWrap) ← writeBack ctx preWrap args
          let x ← mintVar ld.binderName true false true
          let stubName := s!"{fn}@pap{x}"
          let mut preBinds : PreCode → PreCode := preWrap
          let mut papArgs : List Verification.Arg := []
          let mut stubParams : List (Nat × Option Nat × Verification.ParamOwn × Bool) := []
          for h : i in *...args.size do
            match args[i] with
            | .erased =>
              let pid ← mintVar `_p false
              stubParams := stubParams ++ [(pid, none, .shared, true)]
              papArgs := papArgs ++ [.lit 0]
            | .fvar v =>
              let vid := ctx.varMap.getD v 0
              let isObjArg := (← get).objVars.contains vid
              let pid ← mintVar `_p isObjArg
              if isObjArg then unifyVars pid vid
              stubParams := stubParams ++ [(pid, if isObjArg then some pid else none, .shared, true)]
              papArgs := papArgs ++ [.var vid]
          -- Ensure `stubParams` has > `papArgs.length` params so it represents a partial application target:
          let extraPid ← mintVar `_extra false
          stubParams := stubParams ++ [(extraPid, none, .shared, true)]
          let cs ← liftM (m := IO) calleesBox.get
          liftM (m := IO) <| calleesBox.set (cs.push {
            name := stubName, params := stubParams, resultOwn := .shared, resultTyNode? := none })
          let own : Verification.ParamOwn := if ld.isUniqueAtUse then .unique else .shared
          let ctx := consumeOwnedArgs ctx args
          let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x }
          return preBinds (.letDecl x own (some x) (.pap stubName papArgs) (← go ctx' k))
        | .fvar g args =>
          let (ctx, preWrap) ← maybeDismantle ctx (#[.fvar g] ++ args) k
          let (ctx, preWrap) ← writeBack ctx preWrap (#[.fvar g] ++ args)
          let gid := ctx.varMap.getD g 0
          let retObj := ld.type.isPossibleRef
          let x ← mintVar ld.binderName retObj isND
          let stubName := s!"__apply@{x}"
          let mut preBinds : PreCode → PreCode := preWrap
          -- Non-downgradeable args may not cross indirect closure calls (`E0005` via `pap` check):
          for a in args do
            if let .fvar v := a then
              if ctx.nonDownVars.contains v then
                let vid := ctx.varMap.getD v 0
                if (← get).objVars.contains vid then
                  let papChk ← mintVar `_ndClosChk true false true
                  let p1 ← mintVar `_p true
                  unifyVars p1 vid
                  let p2 ← mintVar `_p2 false
                  let cs ← liftM (m := IO) calleesBox.get
                  liftM (m := IO) <| calleesBox.set (cs.push {
                    name := s!"__nd_clos@{papChk}",
                    params := [(p1, some p1, .shared, true), (p2, none, .shared, true)],
                    resultOwn := .shared, resultTyNode? := none })
                  preBinds := preBinds ∘ (fun inner =>
                    .letDecl papChk .shared (some papChk) (.pap s!"__nd_clos@{papChk}" [.var vid])
                      (.dec papChk 1 false inner))
          let mut callArgs : List Verification.Arg := []
          let mut stubParams : List (Nat × Option Nat × Verification.ParamOwn × Bool) := []
          if (← get).objVars.contains gid then
            let gpid ← mintVar `_fn true
            unifyVars gpid gid
            stubParams := stubParams ++ [(gpid, some gpid, .shared, true)]
            callArgs := callArgs ++ [.var gid]
          for a in args do
            match a with
            | .erased =>
              let pid ← mintVar `_p false
              stubParams := stubParams ++ [(pid, none, .shared, true)]
              callArgs := callArgs ++ [.lit 0]
            | .fvar v =>
              let vid := ctx.varMap.getD v 0
              let isObjArg := (← get).objVars.contains vid
              let pid ← mintVar `_p isObjArg
              if isObjArg then unifyVars pid vid
              stubParams := stubParams ++ [(pid, if isObjArg then some pid else none, .shared, true)]
              callArgs := callArgs ++ [.var vid]
          let resOwn : Verification.ParamOwn := if retObj && (ld.isUniqueAtUse || isND || seedClaim) then .unique else .shared
          let cs ← liftM (m := IO) calleesBox.get
          liftM (m := IO) <| calleesBox.set (cs.push {
            name := stubName, params := stubParams, resultOwn := resOwn,
            resultTyNode? := if retObj then some x else none })
          let ctx := consumeOwnedArgs ctx (#[.fvar g] ++ args)
          let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x }
          return preBinds (.letDecl x resOwn (if retObj then some x else none) (.call stubName callArgs) (← go ctx' k))
        | .fap f args =>
          if args.isEmpty then
            if ld.type.isPossibleRef then
              let x ← mintVar ld.binderName true isND
              markStructVar x
              modify fun s => { s with globalConsts := s.globalConsts.push (x, x) }
              let ctx' := { ctx with
                varMap := ctx.varMap.insert ld.fvarId x
                persistentFVars := ctx.persistentFVars.insert ld.fvarId
                persistentRootFVars := ctx.persistentRootFVars.insert ld.fvarId x
              }
              return .letDecl x .shared (some x) (.globalConst x) (← go ctx' k)
            else
              let x ← mintVar ld.binderName false
              let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x }
              return .letDecl x .shared none (.litNat 0) (← go ctx' k)
          if isArrayBorrowFn f then
            -- Derived borrow from `args[arrIdx]` (`Array`), after checking readability of all args:
            let mut preChk : PreCode → PreCode := id
            for a in args do
              if let .fvar v := a then
                let vid := ctx.varMap.getD v 0
                if (← get).objVars.contains vid then
                  let tmp ← mintVar `_arrRead false
                  preChk := preChk ∘ (fun inner => .letDecl tmp .shared none (.isShared vid) inner)
            let arrIdx := if f == ``Array.get!InternalBorrowed then 2 else 1
            if let some (LCNF.Arg.fvar parent) := args[arrIdx]? then
              let pid := ctx.varMap.getD parent 0
              if ld.type.isPossibleRef && (← get).objVars.contains pid then
                let sNode ← ensureSlotVar pid 0 false
                let x ← mintVar ld.binderName true isND
                unifyVars x sNode
                let rootParent? : Option FVarId :=
                  if ctx.uniqueHintFVars.contains parent && !ctx.borrowedFVars.contains parent then some parent
                  else ctx.borrowedRootFVars[parent]?
                let bRoots := match rootParent? with
                  | some rootP => ctx.borrowedRootFVars.insert ld.fvarId rootP
                  | none => ctx.borrowedRootFVars
                let shCopy := match rootParent? with
                  | some rootP =>
                    if !ctx.uniqUsed.contains ld.fvarId && !isND &&
                        incStrictlyBeforeParentMod ld.fvarId rootP k then
                      ctx.sharedProjCopyFVars.insert ld.fvarId rootP
                    else ctx.sharedProjCopyFVars
                  | none => ctx.sharedProjCopyFVars
                let ctx' := { ctx with
                  varMap := ctx.varMap.insert ld.fvarId x
                  borrowedFVars := ctx.borrowedFVars.insert ld.fvarId
                  borrowedRootFVars := bRoots
                  sharedProjCopyFVars := shCopy
                  unownedProjFVars := ctx.unownedProjFVars.insert ld.fvarId
                }
                return preChk (.letDecl x .shared (some x) (.oproj 0 pid) (← go ctx' k))
            let x ← mintVar ld.binderName false
            let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x }
            return preChk (.letDecl x .shared none (.litNat 0) (← go ctx' k))
          if f == ``dbgTraceIfShared then
            let tagKind ← match args[1]? with
              | some ta => dbgTraceTagKind ctx.closedStrs ta
              | none => pure .other
            let mut tagChk : PreCode → PreCode := id
            if let some (LCNF.Arg.fvar tv) := args[1]? then
              let tvid := ctx.varMap.getD tv 0
              if (← get).objVars.contains tvid then
                let tmp ← mintVar `_tagRead false
                tagChk := fun inner => .letDecl tmp .shared none (.isShared tvid) inner
            let some (LCNF.Arg.fvar y) := args[2]? | return ← go ctx k
            let (ctx, preWrap) ← maybeDismantle ctx #[.fvar y] k
            let yid := ctx.varMap.getD y 0
            if !(← get).objVars.contains yid then
              let x ← mintVar ld.binderName false
              let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x }
              return preWrap (tagChk (.letDecl x .shared none (.copy yid) (← go ctx' k)))
            let isClaim := tagKind == .claim
            if isClaim || (tagKind == .uniqMarker && ld.isUniqueAtUse) then
              -- `claim%` / verified `uniq:` marker: requires unique ownership of `y` and transfers
              -- it to `x` via a `.unique`-requiring identity callee.
              let x ← mintVar ld.binderName true (isND || ctx.nonDownVars.contains y)
              unifyVars x yid
              markStructVar x
              let pid ← mintVar `_claimArg true
              unifyVars pid yid
              let stubName := s!"__claim@{x}"
              let cs ← liftM (m := IO) calleesBox.get
              liftM (m := IO) <| calleesBox.set (cs.push {
                name := stubName,
                params := [(pid, some pid, .unique, true)],
                resultOwn := .unique,
                resultTyNode? := some x
              })
              let ctx' := { ctx with
                varMap := ctx.varMap.insert ld.fvarId x
                uniqueHintFVars := ctx.uniqueHintFVars.insert ld.fvarId
              }
              return preWrap (tagChk (.letDecl x .unique (some x) (.call stubName [.var yid]) (← go ctx' k)))
            else
              -- Plain `dbgTraceIfShared`: consumes 1 owned reference (rejecting un-`inc`'d borrowed
              -- handles with `E0004`), returning an alias when owned.
              if ctx.borrowedFVars.contains y then
                let x ← mintVar ld.binderName true isND
                unifyVars x yid
                let pid ← mintVar `_trArg true
                unifyVars pid yid
                let stubName := s!"__trace@{x}"
                let cs ← liftM (m := IO) calleesBox.get
                liftM (m := IO) <| calleesBox.set (cs.push {
                  name := stubName,
                  params := [(pid, some pid, .shared, true)],
                  resultOwn := .shared,
                  resultTyNode? := some x
                })
                let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x }
                return preWrap (tagChk (.letDecl x .shared (some x) (.call stubName [.var yid]) (← go ctx' k)))
              else
                let x ← mintVar ld.binderName true isND
                unifyVars x yid
                let uHints := if ctx.uniqueHintFVars.contains y then ctx.uniqueHintFVars.insert ld.fvarId else ctx.uniqueHintFVars
                let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x, uniqueHintFVars := uHints }
                return preWrap (tagChk (.letDecl x .shared (some x) (.copy yid) (← go ctx' k)))
          -- General direct call `.fap f args`:
          let sig? ← getImpureSignature? f
          let ps := (sig?.map (·.params)).getD #[]
          let mut consumingArgs : Array (LCNF.Arg .impure) := #[]
          for h : i in *...args.size do
            if !((ps[i]?.map (·.borrow)).getD false) then
              consumingArgs := consumingArgs.push args[i]
          let (ctx, preWrap) ← maybeDismantle ctx consumingArgs k
          let (ctx, preWrap) ← writeBack ctx preWrap consumingArgs
          let retObj := ld.type.isPossibleRef
          let arraySwapUniq : Bool :=
            if f == ``Array.uget || f == ``Array.getInternal then
              match args[1]?, args[2]? with
              | some (LCNF.Arg.fvar arr), some (LCNF.Arg.fvar idx) =>
                ctx.uniqueHintFVars.contains arr && hasArrayStoreBeforeElemUse arr idx ld.fvarId k
              | _, _ => false
            else false
          let retUniq ← do
            if arraySwapUniq || (f == `UniqueTask.take && ld.isUniqueAtUse) then pure true
            else calleeResultIsUnique f sig? args.size
          let x ← mintVar ld.binderName retObj isND
          let stubName := s!"{f}@{x}"
          let mut preBinds : PreCode → PreCode := preWrap
          let mut postChecks : PreCode → PreCode := id
          let mut callArgs : List Verification.Arg := []
          let mut stubParams : List (Nat × Option Nat × Verification.ParamOwn × Bool) := []
          -- Detect downgradeable values passed to the same `.fap` as both a borrowed (`@&`) and
          -- a non-unique consuming (owned) argument: `OwnershipCore` rejects same-call borrowed +
          -- consumed aliasing (`NoConsumedCanon`), so check readability before and after the call
          -- (catching missing `inc` via `E0001` post-call) while keeping `@*` / `nonDownVars` strict.
          let curObjVars0 := (← get).objVars
          let mut borrowFVars : FVarIdSet := {}
          let mut sharedConsumeFVars : FVarIdSet := {}
          let mut uniqConsumeFVars : FVarIdSet := {}
          for h : i in *...args.size do
            if let .fvar v := args[i] then
              if curObjVars0.contains (ctx.varMap.getD v 0) then
                let isBorrow := (ps[i]?.map (·.borrow)).getD false
                let reqU ← calleeParamRequiresUnique f ps i
                if isBorrow then borrowFVars := borrowFVars.insert v
                else if reqU then uniqConsumeFVars := uniqConsumeFVars.insert v
                else sharedConsumeFVars := sharedConsumeFVars.insert v
          let mut aliasedBorrowConsume : FVarIdSet := {}
          let mut aliasedDetachedOrigBorrow : Std.HashMap FVarId Nat := {}
          for v in borrowFVars do
            if sharedConsumeFVars.contains v && !uniqConsumeFVars.contains v &&
                !ctx.nonDownVars.contains v && !ctx.persistentRootFVars.contains v &&
                !ctx.scalarRefinedFVars.contains v then
              match ctx.detachedProjOrig[v]? with
              | some (origVid, 1) =>
                if curObjVars0.contains origVid then
                  aliasedDetachedOrigBorrow := aliasedDetachedOrigBorrow.insert v origVid
                else
                  aliasedBorrowConsume := aliasedBorrowConsume.insert v
              | _ =>
                aliasedBorrowConsume := aliasedBorrowConsume.insert v
          for v in aliasedBorrowConsume do
            let vid := ctx.varMap.getD v 0
            let preProbe ← mintVar `_abPre false
            let postProbe ← mintVar `_abPost false
            preBinds := preBinds ∘ (fun inner => .letDecl preProbe .shared none (.isShared vid) inner)
            postChecks := postChecks ∘ (fun inner => .letDecl postProbe .shared none (.isShared vid) inner)
          for h : i in *...args.size do
            let isBorrow := (ps[i]?.map (·.borrow)).getD false
            let reqU ← calleeParamRequiresUnique f ps i
            if isBorrow then
              if let .fvar v := args[i] then
                if aliasedBorrowConsume.contains v then
                  continue
                if let some origVid := aliasedDetachedOrigBorrow[v]? then
                  let pid ← mintVar `_p true
                  unifyVars origVid pid
                  stubParams := stubParams ++ [(pid, some pid, .borrowed, true)]
                  callArgs := callArgs ++ [.var origVid]
                  continue
            let curObjVars := (← get).objVars
            let argIsObj : Bool := match args[i] with
              | .fvar v => curObjVars.contains (ctx.varMap.getD v 0)
              | .erased => false
            let pid ← mintVar `_p argIsObj
            let pidOpt : Option Nat := match argIsObj with
              | true => some pid
              | false => none
            let (ca, w) ← lowerArgFor ctx args[i] pidOpt isBorrow
            preBinds := preBinds ∘ w
            let pOwn : Verification.ParamOwn :=
              if !argIsObj then .shared
              else if isBorrow then .borrowed
              else if reqU then .unique
              else .shared
            stubParams := stubParams ++ [(pid, pidOpt, pOwn, true)]
            callArgs := callArgs ++ [ca]
          let stubResOwn : Verification.ParamOwn :=
            if retObj && (ld.isUniqueAtUse || retUniq || isND) then .unique else .shared
          let letOwn : Verification.ParamOwn :=
            if retObj && (ld.isUniqueAtUse || retUniq || isND || seedClaim) then .unique else .shared
          let cs ← liftM (m := IO) calleesBox.get
          liftM (m := IO) <| calleesBox.set (cs.push {
            name := stubName,
            params := stubParams,
            resultOwn := if seedClaim then .unique else stubResOwn,
            resultTyNode? := if retObj then some x else none
          })
          let uHints := if letOwn == .unique then ctx.uniqueHintFVars.insert ld.fvarId else ctx.uniqueHintFVars
          let ctx := consumeOwnedArgs ctx consumingArgs
          let ctx' := { ctx with varMap := ctx.varMap.insert ld.fvarId x, uniqueHintFVars := uHints }
          return preBinds (.letDecl x letOwn (if retObj then some x else none) (.call stubName callArgs) (postChecks (← go ctx' k)))

      | .jp jd k =>
        let jid ← mintVar jd.binderName false
        let varMapWithJp := ctx.varMap.insert jd.fvarId jid
        let mut jpPs : List (Nat × Option Nat × Verification.ParamOwn) := []
        let mut jpArr : Array (FVarId × Nat × Bool × Bool) := #[]
        let mut bodyVarMap := varMapWithJp
        let mut bodyBorrowed := ctx.borrowedFVars
        let mut bodyUniqHints := ctx.uniqueHintFVars
        for p in jd.params do
          let isObj := p.type.isPossibleRef
          let isND := isObj && ctx.nonDownVars.contains p.fvarId
          let seedClaim := isObj && !p.borrow && ctx.claimTracked.contains p.fvarId
          let isReturnJpUniq :=
            isObj && !p.borrow && d.resultOwn == .unique && jd.params.size == 1 &&
            (match jd.value with | .return r => r == p.fvarId | _ => false)
          let pid ← mintVar p.binderName isObj isND
          let pOwn : Verification.ParamOwn :=
            if !isObj then .shared
            else if p.borrow then .borrowed
            else if p.isUniqueAtUse || isND || seedClaim || isReturnJpUniq then .unique
            else .shared
          if p.borrow then bodyBorrowed := bodyBorrowed.insert p.fvarId
          if pOwn == .unique then bodyUniqHints := bodyUniqHints.insert p.fvarId
          bodyVarMap := bodyVarMap.insert p.fvarId pid
          jpPs := jpPs ++ [(pid, if isObj then some pid else none, pOwn)]
          jpArr := jpArr.push (p.fvarId, pid, isObj, p.borrow)
        let swapResetJp := jpErasedParamIdx.contains jd.fvarId && jpPs.length == 2
        if let some (erasedIdx, shIdx) := jpErasedParamIdx[jd.fvarId]? then
          if h1 : erasedIdx < jpArr.size then
            if h2 : shIdx < jpArr.size then
              let preExt? := (← get).preDismantledResetJps[jd.fvarId]?
              modify fun s => { s with
                resetJpSharedToObj := s.resetJpSharedToObj.insert jpArr[shIdx].1 jpArr[erasedIdx].2.1
                resetJpSharedToExtracted := match preExt? with
                  | some (_, extPairs) =>
                    s.resetJpSharedToExtracted.insert jpArr[shIdx].1 (jpArr[erasedIdx].1, jpArr[erasedIdx].2.1, extPairs)
                  | none => s.resetJpSharedToExtracted
              }
        let jpMap' := ctx.jpParamMap.insert jd.fvarId jpArr
        let savedProjs := (← get).oprojInScope
        let k' ← go { ctx with varMap := varMapWithJp, jpParamMap := jpMap' } k
        modify fun s => { s with oprojInScope := savedProjs }
        let mut bodyUnowned := ctx.unownedProjFVars
        if let some (_, shIdx) := jpErasedParamIdx[jd.fvarId]? then
          if h2 : shIdx < jpArr.size then
            if let some (_, _, extPairs) := (← get).resetJpSharedToExtracted[jpArr[shIdx].1]? then
              for (_, cfv) in extPairs do
                bodyUnowned := bodyUnowned.erase cfv
        -- The body is reached from jumps in `k`. A slot that `k` writes may have been written by then,
        -- so it is not put back in the body.
        let bodyPending := ctx.pendingWriteBack.fold (init := ctx.pendingWriteBack) fun acc c slots =>
          let written := collectOsetSlotsOn c k
          acc.insert c (slots.filter fun (slot, _) => !written.contains slot)
        let body' ← go { ctx with
          varMap := bodyVarMap, borrowedFVars := bodyBorrowed,
          uniqueHintFVars := bodyUniqHints, unownedProjFVars := bodyUnowned,
          jpParamMap := jpMap', pendingWriteBack := bodyPending } jd.value
        modify fun s => { s with oprojInScope := savedProjs }
        let finalJpPs := if swapResetJp then [jpPs[1]!, jpPs[0]!] else jpPs
        return .jpDecl jid finalJpPs body' k'

      | .jmp j args =>
        let some jpArr := ctx.jpParamMap[j]? | return .unreach
        let jid := ctx.varMap.getD j 0
        let mut ownedArgs : Array (LCNF.Arg .impure) := #[]
        for h : i in *...jpArr.size do
          if !jpArr[i].2.2.2 then ownedArgs := ownedArgs.push (args.getD i .erased)
        let (ctx, wb) ← writeBack ctx id ownedArgs
        let mut preBinds : PreCode → PreCode := wb
        let mut jargs : List Verification.Arg := []
        for h : i in *...jpArr.size do
          let (pfv, pid, isObj, isBorrow) := jpArr[i]
          let rawArg := args.getD i .erased
          let pidOpt : Option Nat := match isObj with | true => some pid | false => none
          -- Avoid UF slot poisoning when passing a known `Except.error` value into a join point
          -- whose parameter may have a different `Except.ok` payload type.
          let retagged? ← do
            if isObj && !isBorrow then
              if let .fvar v := rawArg then
                if ctx.knownAltCtor[v]? == some ``Except.error && !ctx.nonDownVars.contains v then
                  let vid := ctx.varMap.getD v 0
                  if (← get).objVars.contains vid then
                    let jUniq := ctx.uniqueHintFVars.contains pfv || ctx.nonDownVars.contains pfv
                    let pOwn : Verification.ParamOwn := if jUniq then .unique else .shared
                    let retVid ← mintVar `_retagJp true
                    unifyVars retVid pid
                    let spid ← mintVar `_rtArg true
                    unifyVars spid vid
                    let stubName := s!"__retag_err@{retVid}"
                    let cs ← liftM (m := IO) calleesBox.get
                    liftM (m := IO) <| calleesBox.set (cs.push {
                      name := stubName, params := [(spid, some spid, pOwn, true)],
                      resultOwn := pOwn, resultTyNode? := some retVid })
                    pure (some (Verification.Arg.var retVid,
                      fun inner => PreCode.letDecl retVid pOwn (some retVid) (.call stubName [.var vid]) inner))
                  else pure none
                else pure none
              else pure none
            else pure none
          let (ja, w) ← match retagged? with
            | some pair => pure pair
            | none => lowerArgFor ctx rawArg pidOpt isBorrow
          preBinds := preBinds ∘ w
          jargs := jargs ++ [ja]
        let swapResetJp := jpErasedParamIdx.contains j && jargs.length == 2
        let finalJArgs := if swapResetJp then [jargs[1]!, jargs[0]!] else jargs
        return preBinds (.jmp jid finalJArgs)

      | .cases cs =>
        -- Detect `ExpandResetReuse.expand` `resetjp` `cases isSharedCheck` diamond WITH projected pointer fields:
        if (← get).isSharedVars.contains cs.discr && cs.alts.size == 2 then
          match cs.alts.toList with
          | [.ctorAlt i0 b0, .ctorAlt i1 b1] =>
            do
              let (falseArm?, trueArm?) :=
                if i0.name == ``Bool.false && i1.name == ``Bool.true then (some b0, some b1)
                else if i1.name == ``Bool.false && i0.name == ``Bool.true then (some b1, some b0)
                else (none, none)
              if let (some bFalse, some bTrue) := (falseArm?, trueArm?) then
                let orig? : Option FVarId := Id.run do
                  let rec findOrig : Code .impure → Option FVarId
                    | .inc _ 1 _ _ rest => findOrig rest
                    | .dec d 1 _ _ _ (.jmp _ #[.erased, _]) => some d
                    | _ => none
                  return findOrig bTrue
                if let some orig := orig? then
                  if let some (incFVars, resetJpId, shFVar) := matchResetSlowArm? orig bTrue then
                    if matchResetFastArm? orig resetJpId shFVar bFalse then
                      -- Case A: `orig` was ALREADY pre-dismantled right before `jp resetJpId`:
                      if let some (preOrig, _) := (← get).preDismantledResetJps[resetJpId]? then
                        if preOrig == orig then
                          let savedProjs := (← get).oprojInScope
                          let cleanFalse := stripFastArmUnusedDrops orig bFalse
                          let cleanTrue := stripSlowArmFieldIncs bTrue
                          let preFalse ← go ctx cleanFalse
                          modify fun s => { s with oprojInScope := savedProjs }
                          let preTrue ← go ctx cleanTrue
                          modify fun s => { s with oprojInScope := savedProjs }
                          let did := ctx.varMap.getD cs.discr 0
                          return .cases did [.ctorAlt 0 preFalse, .ctorAlt 1 preTrue, .defaultAlt .unreach]
                      -- Case B: `!incFVars.isEmpty` and `orig` was not pre-dismantled:
                      if !incFVars.isEmpty then
                        if let some origVid := ctx.varMap[orig]? then
                          if let some jpArr := ctx.jpParamMap[resetJpId]? then
                            let savedProjs := (← get).oprojInScope
                            let preTrue ← go ctx bTrue
                            modify fun s => { s with oprojInScope := savedProjs }
                            let shellVid ← mintVar `_resetShell true (ctx.nonDownVars.contains orig)
                            unifyVars shellVid origVid
                            if h0 : 0 < jpArr.size then unifyVars shellVid jpArr[0].2.1
                            markStructVar shellVid
                            let mut projSlots : Array (FVarId × Nat × Nat) := #[]
                            for fv in incFVars do
                              for (cfv, cvid, p, slot, _, _) in savedProjs do
                                if cfv == fv && p == orig then
                                  projSlots := projSlots.push (cfv, cvid, slot)
                            let overwritten := collectOsetSlotsOn (if h0 : 0 < jpArr.size then jpArr[0].1 else orig) body
                            let maxSlot := projSlots.foldl
                              (init := overwritten.foldl (init := 0) (fun m s => Nat.max m (s + 1)))
                              fun m (_, _, s) => Nat.max m (s + 1)
                            let mut selfBySlot : Std.HashMap Nat Nat := {}
                            let mut movedCvid : Array Nat := #[]
                            let mut movedPairs : Array (Nat × FVarId) := #[]
                            for (cfv, cvid, slot) in projSlots do
                              if overwritten.contains slot then
                                movedCvid := movedCvid.push cvid
                                movedPairs := movedPairs.push (slot, cfv)
                              else
                                selfBySlot := selfBySlot.insert slot cvid
                            if h0 : 0 < jpArr.size then
                              if h1 : 1 < jpArr.size then
                                if !movedPairs.isEmpty then
                                  modify fun s => { s with
                                    resetJpSharedToExtracted :=
                                      s.resetJpSharedToExtracted.insert jpArr[1].1 (jpArr[0].1, jpArr[0].2.1, movedPairs)
                                  }
                            let mut dummyWraps : PreCode → PreCode := id
                            let mut ctorArgs : List Verification.Arg := []
                            for s in 0...maxSlot do
                              let sNode ← ensureSlotVar shellVid s
                              if let some svid := selfBySlot[s]? then
                                unifyVars svid sNode
                                ctorArgs := ctorArgs ++ [.var svid]
                              else
                                let (d, dw) ← allocDummyObjFor sNode false
                                dummyWraps := dummyWraps ∘ dw
                                ctorArgs := ctorArgs ++ [.var d]
                            let rJpVid := ctx.varMap.getD resetJpId 0
                            let shFalseVid ← mintVar `_shFalse false
                            let swapResetJp := jpErasedParamIdx.contains resetJpId && jpArr.size == 2
                            let jmpArgs : List Verification.Arg :=
                              if swapResetJp then [.var shFalseVid, .var shellVid] else [.var shellVid, .var shFalseVid]
                            let mut preFalse : PreCode :=
                              dummyWraps (.letDecl shellVid .unique (some shellVid) (.ctor shellVid 0 ctorArgs)
                                (.letDecl shFalseVid .shared none (.isShared shellVid)
                                  (.cases shFalseVid [
                                    .ctorAlt 0 (.jmp rJpVid jmpArgs),
                                    .ctorAlt 1 .unreach,
                                    .defaultAlt .unreach
                                  ])))
                            preFalse := .dec origVid 1 false preFalse
                            for (_, svid) in selfBySlot do
                              preFalse := .inc svid 1 false preFalse
                            for cvid in movedCvid do
                              preFalse := .inc cvid 1 false preFalse
                            preFalse := .setTag origVid 0 preFalse
                            let did := ctx.varMap.getD cs.discr 0
                            return .cases did [.ctorAlt 0 preFalse, .ctorAlt 1 preTrue, .defaultAlt .unreach]
          | _ => pure ()

        let did := ctx.varMap.getD cs.discr 0
        let discrIsObj := (← get).objVars.contains did
        let defaultIsScalar ← do
          if discrIsObj && cs.alts.any (· matches .default _) then
            let env ← getEnv
            match env.find? cs.typeName with
            | some (.inductInfo iv) =>
              let matched := cs.alts.foldl (init := ({} : NameSet)) fun acc a =>
                match a with | .ctorAlt ci _ => acc.insert ci.name | .default _ => acc
              let mut allRemScalar := true
              for c in iv.ctors do
                unless matched.contains c do
                  let layout? ← (try some <$> getCtorLayout c catch _ => pure none)
                  if !(layout?.any (·.ctorInfo.isScalar)) then
                    allRemScalar := false; break
              pure allRemScalar
            | _ => pure false
          else pure false

        let canAutoDropDiscr :=
          discrIsObj && !ctx.borrowedFVars.contains cs.discr &&
          !ctx.persistentFVars.contains cs.discr && !ctx.unownedProjFVars.contains cs.discr
        let resetDummyObj? := (← get).resetJpSharedToObj[cs.discr]?
        let resetExtracted? := (← get).resetJpSharedToExtracted[cs.discr]?
        let trueArmUses : FVarIdSet := cs.alts.foldl (init := {}) fun acc a =>
          match a with
          | .ctorAlt ci b => if ci.cidx == 1 then acc.union (codeFreeUses {} b) else acc
          | .default _ => acc
        let mut preAlts : List PreAlt := []
        let mut hasDefault := false
        let savedProjs := (← get).oprojInScope
        for alt in cs.alts do
          modify fun s => { s with oprojInScope := savedProjs }
          match alt with
          | .ctorAlt info armBody =>
            let dropResetDummy : Bool :=
              match resetDummyObj? with
              | some objVid => info.cidx == 1 && !ctx.droppedResetTokens.contains objVid
              | none => false
            let armCtx := match resetDummyObj? with
              | some objVid =>
                if info.cidx == 1 then { ctx with droppedResetTokens := ctx.droppedResetTokens.insert objVid }
                else ctx
              | none => ctx
            let armUsesDiscr := (codeFreeUses {} armBody).contains cs.discr
            let isScalarDiscrArm := info.isScalar && discrIsObj && !ctx.nonDownVars.contains cs.discr
            let armCtx :=
              if isScalarDiscrArm && armUsesDiscr then
                { armCtx with scalarRefinedFVars := armCtx.scalarRefinedFVars.insert cs.discr }
              else if info.isRef then
                { armCtx with knownAltCtor := armCtx.knownAltCtor.insert cs.discr info.name }
              else armCtx
            let mut armPre ← go armCtx armBody
            if info.cidx == 0 then
              if let some (objFVar, objVid, extPairs) := resetExtracted? then
                let armOsets := collectOsetSlotsOn objFVar armBody
                for (s, cfv) in extPairs do
                  if trueArmUses.contains cfv && !armOsets.contains s then
                    let sNode ← ensureSlotVar objVid s
                    let (ya, yw, _) ← lowerCtorSlotArg armCtx (.fvar cfv) sNode
                    armPre := yw (.oset objVid s ya armPre)
            armPre := match resetDummyObj? with
              | some objVid => if dropResetDummy then .dec objVid 1 false armPre else armPre
              | none => armPre
            armPre :=
              if info.isScalar && canAutoDropDiscr &&
                  (!armUsesDiscr || (!hasDecIn cs.discr armBody && !hasDelIn cs.discr armBody)) then
                .dec did 1 false armPre
              else armPre
            preAlts := preAlts ++ [.ctorAlt info.cidx armPre]
          | .default armBody =>
            hasDefault := true
            let armUsesDiscr := (codeFreeUses {} armBody).contains cs.discr
            let isScalarDiscrArm := defaultIsScalar && discrIsObj && !ctx.nonDownVars.contains cs.discr
            let armCtx :=
              if isScalarDiscrArm && armUsesDiscr then
                { ctx with scalarRefinedFVars := ctx.scalarRefinedFVars.insert cs.discr }
              else ctx
            let armPre ← go armCtx armBody
            let armPre :=
              if defaultIsScalar && canAutoDropDiscr &&
                  (!armUsesDiscr || (!hasDecIn cs.discr armBody && !hasDelIn cs.discr armBody)) then
                .dec did 1 false armPre
              else armPre
            preAlts := preAlts ++ [.defaultAlt armPre]
        modify fun s => { s with oprojInScope := savedProjs }
        if !hasDefault then
          preAlts := preAlts ++ [.defaultAlt .unreach]
        return .cases did preAlts

      | .return x =>
        let (ctx, wb) ← writeBack ctx id #[.fvar x]
        -- Returning a known `Except.error` scrutinee directly (`| Except.error => return x`)
        -- changes only the phantom `Except.ok` type parameter; consume `x` without unifying
        -- its `Except.ok` slot with `retTyNode?` so `@*`/secret payloads don't poison callers.
        if let some rn := ctx.retTyNode? then
          if ctx.knownAltCtor[x]? == some ``Except.error && !ctx.nonDownVars.contains x then
            let xid := ctx.varMap.getD x 0
            if (← get).objVars.contains xid then
              let retOwn : Verification.ParamOwn := if d.resultOwn == .unique then .unique else .shared
              let retVid ← mintVar `_retagRet true
              unifyVars retVid rn
              let spid ← mintVar `_rtArg true
              unifyVars spid xid
              let stubName := s!"__retag_err@{retVid}"
              let cs ← liftM (m := IO) calleesBox.get
              liftM (m := IO) <| calleesBox.set (cs.push {
                name := stubName, params := [(spid, some spid, retOwn, true)],
                resultOwn := retOwn, resultTyNode? := some retVid })
              return wb (.letDecl retVid retOwn (some retVid) (.call stubName [.var xid]) (.ret retVid))
        let (ra, w) ← lowerArgFor ctx (.fvar x) ctx.retTyNode?
        match ra with
        | .var vid => return wb (w (.ret vid))
        | _ =>
          let z ← mintVar `_retLit false
          return wb (w (.letDecl z .shared none (.litNat 0) (.ret z)))

      | .unreach _ => return .unreach

      | .oset x slot y k =>
        let (ctx, preWrap) ← maybeDismantle ctx #[y] k
        let (ctx, preWrap) ← writeBack ctx preWrap #[y]
        let ctx := match ctx.pendingWriteBack[x]? with
          | some slots =>
            { ctx with pendingWriteBack := ctx.pendingWriteBack.insert x (slots.filter (·.1 != slot)) }
          | none => ctx
        let xid := ctx.varMap.getD x 0
        let sNode ← ensureSlotVar xid slot
        let (ya, w) ← lowerArgFor ctx y (some sNode)
        let ctx' := consumeOwnedArgs ctx #[y]
        return preWrap (w (.oset xid slot ya (← go ctx' k)))

      | .sset x slot off y _ k =>
        let xid := ctx.varMap.getD x 0
        let byteIdx := slot * 8 + off
        noteScalarBytes xid (byteIdx + 8)
        let (ya, w) ← lowerArgFor ctx (.fvar y) none
        match ya with
        | .var yid => return w (.sset xid byteIdx yid (← go ctx k))
        | _ =>
          let z ← mintVar `_s false
          return w (.letDecl z .shared none (.litNat 0) (.sset xid byteIdx z (← go ctx k)))

      | .uset x slot y k =>
        let xid := ctx.varMap.getD x 0
        let byteIdx := slot * 8
        noteScalarBytes xid (byteIdx + 8)
        let (ya, w) ← lowerArgFor ctx (.fvar y) none
        match ya with
        | .var yid => return w (.sset xid byteIdx yid (← go ctx k))
        | _ =>
          let z ← mintVar `_u false
          return w (.letDecl z .shared none (.litNat 0) (.sset xid byteIdx z (← go ctx k)))

      | .setTag x cidx k =>
        return .setTag (ctx.varMap.getD x 0) cidx (← go ctx k)

      | .inc x n _ p k =>
        let xid := ctx.varMap.getD x 0
        if let some parentFVar := ctx.sharedProjCopyFVars[x]? then
          if (← get).objVars.contains xid && n > 0 then
            let parentVid := ctx.varMap.getD parentFVar 0
            let readChild ← mintVar `_shChildRead false
            let xOwned ← mintVar `_shProj true
            unifyVars xOwned xid
            markStructVar xOwned
            let ctx' := { ctx with
              varMap := ctx.varMap.insert x xOwned
              borrowedFVars := ctx.borrowedFVars.erase x
              borrowedRootFVars := ctx.borrowedRootFVars.erase x
              sharedProjCopyFVars := ctx.sharedProjCopyFVars.erase x
              unownedProjFVars := ctx.unownedProjFVars.erase x
              incdProjFVars := ctx.incdProjFVars.insert x
              incdFVars := if n > 1 then ctx.incdFVars.insert x else ctx.incdFVars
            }
            let k' ← go ctx' k
            let body := if n > 1 then .inc xOwned (n - 1) false k' else k'
            let inner : PreCode :=
              .letDecl readChild .shared none (.isShared xid)
                (.letDecl xOwned .shared (some xOwned) (.dummySharedObj xOwned) body)
            if (← get).objVars.contains parentVid then
              let readParent ← mintVar `_shParentRead false
              return .letDecl readParent .shared none (.isShared parentVid) inner
            else
              return inner
        if p && ctx.persistentFVars.contains x && !ctx.claimTracked.contains x &&
            (← get).objVars.contains xid && n > 0 then
          let xOwned ← mintVar `_pconst true
          unifyVars xOwned xid
          markStructVar xOwned
          let ctx' := { ctx with
            varMap := ctx.varMap.insert x xOwned
            persistentFVars := ctx.persistentFVars.erase x
            persistentOwnedRem := ctx.persistentOwnedRem.insert x n
            unownedProjFVars := ctx.unownedProjFVars.erase x
            incdFVars := if n > 1 then ctx.incdFVars.insert x else ctx.incdFVars
          }
          let k' ← go ctx' k
          let body := if n > 1 then .inc xOwned (n - 1) false k' else k'
          return .letDecl xOwned .unique (some xOwned) (.dummyObj xOwned) body
        if let some rem := ctx.persistentOwnedRem[x]? then
          if (← get).objVars.contains xid && n > 0 then
            let ctx' := { ctx with
              persistentOwnedRem := ctx.persistentOwnedRem.insert x (rem + n)
              incdFVars := ctx.incdFVars.insert x
            }
            return .inc xid n false (← go ctx' k)
        if ctx.unownedProjFVars.contains x && !ctx.uniqueHintFVars.contains x &&
            !ctx.nonDownVars.contains x && !ctx.claimTracked.contains x &&
            (← get).objVars.contains xid && n > 0 then
          if let some (parentFVar, origProjVid) := ctx.projParentFVars[x]? then
            if (← isPassedToJmpOrConsumed x k) then
              let parentVid := ctx.varMap.getD parentFVar 0
              let readChild ← mintVar `_shChildRead false
              let xOwned ← mintVar `_shProj true
              unifyVars xOwned origProjVid
              markStructVar xOwned
              let ctx' := { ctx with
                varMap := ctx.varMap.insert x xOwned
                unownedProjFVars := ctx.unownedProjFVars.erase x
                incdProjFVars := ctx.incdProjFVars.insert x
                detachedProjOrig := ctx.detachedProjOrig.insert x (origProjVid, n)
                incdFVars := if n > 1 then ctx.incdFVars.insert x else ctx.incdFVars
              }
              let k' ← go ctx' k
              let body := if n > 1 then .inc xOwned (n - 1) false k' else k'
              let inner : PreCode :=
                .letDecl readChild .shared none (.isShared origProjVid)
                  (.letDecl xOwned .shared (some xOwned) (.dummySharedObj xOwned) body)
              if (← get).objVars.contains parentVid then
                let readParent ← mintVar `_shParentRead false
                return .letDecl readParent .shared none (.isShared parentVid) inner
              else
                return inner
        if let some (origProjVid, rem) := ctx.detachedProjOrig[x]? then
          if (← get).objVars.contains xid && n > 0 then
            let ctx' := { ctx with
              detachedProjOrig := ctx.detachedProjOrig.insert x (origProjVid, rem + n)
              incdFVars := ctx.incdFVars.insert x
            }
            return .inc xid n false (← go ctx' k)
        let wasOwned := !ctx.unownedProjFVars.contains x
        let ctx' := { ctx with
          unownedProjFVars := ctx.unownedProjFVars.erase x
          incdProjFVars := ctx.incdProjFVars.insert x
          incdFVars := if wasOwned && n > 0 then ctx.incdFVars.insert x else ctx.incdFVars
        }
        if (← get).objVars.contains xid then
          return .inc xid n p (← go ctx' k)
        else
          go ctx' k

      | .dec x n _ p _ k =>
        let xid := ctx.varMap.getD x 0
        if (← get).objVars.contains xid then
          let liveInK := codeFreeUses {} k
          let mut unpromWraps : PreCode → PreCode := id
          let mut nextVarMap := ctx.varMap
          let mut hadUnprom := false
          for (cfv, cvid, pfv, _, wU, _) in (← get).oprojInScope do
            if pfv == x && wU && ctx.incdProjFVars.contains cfv &&
                !ctx.incdFVars.contains cfv && liveInK.contains cfv then
              let (cleanVid, uw) ← mkUnpromoteCall cvid (ctx.nonDownVars.contains cfv)
              unpromWraps := unpromWraps ∘ uw
              nextVarMap := nextVarMap.insert cfv cleanVid
              hadUnprom := true
          if hadUnprom then
            modify fun st => { st with
              oprojInScope := st.oprojInScope.filter fun (_, _, pfv, _, _, _) => pfv != x }
          let ctx' := consumeOwnedRef { ctx with varMap := nextVarMap } x n
          return .dec xid n p (unpromWraps (← go ctx' k))
        else
          go ctx k

      | .del x k =>
        let xid := ctx.varMap.getD x 0
        if (← get).objVars.contains xid then
          let liveInK := codeFreeUses {} k
          let mut promoteCvids : Array Nat := #[]
          for (cfv, cvid, p, _, _, _) in (← get).oprojInScope do
            if p == x && liveInK.contains cfv && !hasIncIn cfv k &&
                !ctx.incdProjFVars.contains cfv && !promoteCvids.contains cvid then
              promoteCvids := promoteCvids.push cvid
          let ctx' := { ctx with droppedResetTokens := ctx.droppedResetTokens.insert xid }
          let k' ← go ctx' k
          if !promoteCvids.isEmpty then
            let mut out : PreCode := .dec xid 1 false k'
            for cvid in promoteCvids do
              out := .inc cvid 1 false out
            return out
          else
            return .del xid k'
        else
          go ctx k

    -- Fix `jp` `varMap` registration inside `go` by wrapping `jp` binding:
    let initCtx : ScopeCtx := {
      closedStrs
      nonDownVars
      claimTracked
      uniqUsed
      retTyNode? := retNode?
      borrowedFVars
      persistentFVars := {}
      persistentRootFVars := {}
      uniqueHintFVars
      varMap
    }
    let preBody ← go initCtx body
    let preCallees ← liftM (m := IO) calleesBox.get
    return (preParams, retNode?, preBody, preCallees, trackedCount)

  let ((preParams, retNode?, preBody, preCallees, trackedCount), st) ← action.run {}
  let mut uf := st.uf

  -- Congruence-closure fixpoint on `uf.slotMap` so unified parent nodes recursively unify child slot nodes:
  let mut slotCongChanged := true
  while slotCongChanged do
    slotCongChanged := false
    let mut seenSlots : Std.HashMap (Nat × Nat) Nat := {}
    for ((n, slot), (child, _)) in uf.slotMap do
      let r := ufFind uf n
      let cr := ufFind uf child
      match seenSlots[(r, slot)]? with
      | some prevCr =>
        let rPrev := ufFind uf prevCr
        if rPrev != cr then
          uf := ufUnion uf rPrev cr
          slotCongChanged := true
      | none =>
        seenSlots := seenSlots.insert (r, slot) cr

  -- Propagate `nonDownNodes`, `closureNodes`, `structNodes`, `maxBytes`, and `slotMap` to canonical UF roots:
  let canonRoot (n : Nat) : Nat := ufFind uf n
  let mut finalNonDown : Std.HashSet Nat := {}
  for n in uf.nonDownNodes do
    finalNonDown := finalNonDown.insert (canonRoot n)
  let mut finalStruct : Std.HashSet Nat := {}
  for n in uf.structNodes do
    finalStruct := finalStruct.insert (canonRoot n)
  let mut rootSlots : Std.HashMap (Nat × Nat) (Nat × Bool) := {}
  let mut rootMaxSlot : Std.HashMap Nat Nat := {}
  for ((n, slot), (child, reqU)) in uf.slotMap do
    let r := canonRoot n
    let cr := canonRoot child
    finalStruct := finalStruct.insert r
    rootMaxSlot := rootMaxSlot.insert r (Nat.max (rootMaxSlot.getD r 0) (slot + 1))
    let prevU := (rootSlots[(r, slot)]?.map (·.2)).getD false
    rootSlots := rootSlots.insert (r, slot) (cr, prevU || reqU)
  let mut rootClos : Std.HashSet Nat := {}
  for n in uf.closureNodes do
    let r := canonRoot n
    if !finalStruct.contains r then
      rootClos := rootClos.insert r
  let mut rootBytes : Std.HashMap Nat Nat := {}
  for (n, b) in uf.maxBytes do
    let r := canonRoot n
    rootBytes := rootBytes.insert r (Nat.max (rootBytes.getD r 8) b)
  -- Also ensure every non-closure object root has a layout entry:
  for v in st.objVars do
    let r := canonRoot v
    if !rootClos.contains r then
      finalStruct := finalStruct.insert r
  if let some rn := retNode? then
    let r := canonRoot rn
    if !rootClos.contains r then
      finalStruct := finalStruct.insert r

  let typeNameOfRoot (r : Nat) : String :=
    if finalNonDown.contains r then s!"nd_ty_{r}"
    else if !finalStruct.contains r then s!"clos_ty_{r}"
    else s!"ty_{r}"

  let tagOfNode? : Option Nat → Verification.TypeTag
    | none => .scalar
    | some n => .obj (typeNameOfRoot (canonRoot n))

  -- Build `LayoutEnv` for all `finalStruct` roots:
  let mut layoutsMap : Std.HashMap Nat Verification.CtorLayout := {}
  for r in finalStruct do
    let numFields := rootMaxSlot.getD r 0
    let numBytes := rootBytes.getD r 8
    let mut fields : List (Verification.TypeTag × Verification.ParamOwn) := []
    for s in 0...numFields do
      let (childRoot, reqU) := match rootSlots[(r, s)]? with
        | some (c, u) => (canonRoot c, u)
        | none => (r, false)
      fields := fields ++ [(.obj (typeNameOfRoot childRoot), if reqU then .unique else .shared)]
    layoutsMap := layoutsMap.insert r { fields, numBytes }

  let layouts : Verification.LayoutEnv :=
    layoutsMap.fold (init := []) fun acc r l => (typeNameOfRoot r, l) :: acc

  -- Lift all persistent zero-arity object constants (`globalConsts`) to synthetic borrowed entry
  -- params (`own := .borrowed, lends := false`): un-`inc`'d reads have `owners = 0` (no leak),
  -- `inc[persistent]` adds owned shared references that join cleanly with non-persistent variables,
  -- and `claim%` or direct mutation still triggers `E0004` via `o.borrowed == true`.
  let mut extraBorrowedParams : List Verification.Param := []
  let mut liftedGlobalSeen : Std.HashSet Nat := {}
  for (gvid, gnode) in st.globalConsts do
    unless liftedGlobalSeen.contains gvid do
      liftedGlobalSeen := liftedGlobalSeen.insert gvid
      let r := canonRoot gnode
      extraBorrowedParams := extraBorrowedParams ++ [{
        id := gvid + 500000
        ty := .obj (typeNameOfRoot r)
        own := .borrowed
        lends := false
      }]

  -- Provide per-struct-root zero-arg dummy constructors (`resultOwn := .unique`) for `.erased` /
  -- tagged-scalar padding slots, plus `.shared` extractors for dismantled non-`@*` fields:
  let mut dummyCallees : List Verification.FnDecl := []
  for r in finalStruct do
    dummyCallees := dummyCallees ++ [
      { name := s!"__mk_dummy_{r}"
        params := []
        resultOwn := .unique
        resultTy := .obj (typeNameOfRoot r)
        body := .unreach },
      { name := s!"__mk_shared_{r}"
        params := []
        resultOwn := .shared
        resultTy := .obj (typeNameOfRoot r)
        body := .unreach }
    ]
  for r in rootClos do
    dummyCallees := dummyCallees ++ [{
      name := s!"__mk_shared_{r}"
      params := []
      resultOwn := .shared
      resultTy := .obj (typeNameOfRoot r)
      body := .unreach
    }]

  -- Materialize `PreCode → RawLCNFCode`, padding `ctor`/`reuse` up to `layout.fields.length`:
  let nextPadRef ← IO.mkRef (st.nextVarId + 600000)
  let padCtorArgs (r : Nat) (args : List Verification.Arg) :
      IO (List Verification.Arg × (RawLCNFCode → RawLCNFCode)) := do
    let some layout := layoutsMap[r]? | return (args, id)
    if args.length >= layout.fields.length then
      return (args.take layout.fields.length, id)
    let mut outArgs := args
    let mut wrap : RawLCNFCode → RawLCNFCode := id
    for s in args.length...layout.fields.length do
      let (fty, _) := layout.fields[s]!
      let .obj ftname := fty | continue
      let childRoot := match rootSlots[(r, s)]? with | some (c, _) => canonRoot c | none => r
      let padId ← nextPadRef.modifyGet fun n => (n, n + 1)
      let stubN := s!"__mk_dummy_{childRoot}"
      wrap := wrap ∘ (fun k => .letDecl padId .unique (.obj ftname) (.fap stubN []) k)
      outArgs := outArgs ++ [.var padId]
    return (outArgs, wrap)

  let rec materializeCode (pc : PreCode) : IO RawLCNFCode := do
    match pc with
    | .letDecl x own tyN? val k =>
      let k' ← materializeCode k
      let ty := tagOfNode? tyN?
      match val with
      | .litNat n => return .letDecl x own .scalar (.litNat n) k'
      | .copy src => return .letDecl x own ty (.fvarCopy src) k'
      | .binOp op l r => return .letDecl x own .scalar (.scalarBinOp op l r) k'
      | .globalConst node =>
        let r := canonRoot node
        return .letDecl x .shared (.obj (typeNameOfRoot r)) (.fvarCopy (x + 500000)) k'
      | .dummyObj node =>
        let r := canonRoot node
        let tname := typeNameOfRoot r
        return .letDecl x .unique (.obj tname) (.fap s!"__mk_dummy_{r}" []) k'
      | .dummySharedObj node =>
        let r := canonRoot node
        let tname := typeNameOfRoot r
        return .letDecl x .shared (.obj tname) (.fap s!"__mk_shared_{r}" []) k'
      | .ctor node cidx args argUniqs =>
        let r := canonRoot node
        let tname := typeNameOfRoot r
        let nb := match layoutsMap[r]? with | some l => l.numBytes | none => 8
        let allUniqFieldsMet := match layoutsMap[r]? with
          | some l =>
            (List.range l.fields.length).all fun idx =>
              match l.fields[idx]? with
              | some (_, .unique) => argUniqs[idx]?.getD true
              | _ => true
          | none => true
        let effOwn : Verification.ParamOwn := if own == .unique || allUniqFieldsMet then .unique else .shared
        let (pargs, wrap) ← padCtorArgs r args
        return wrap (.letDecl x effOwn (.obj tname) (.ctor tname cidx pargs (List.replicate nb 0)) k')
      | .oproj slot src => return .letDecl x own ty (.oproj slot src) k'
      | .sproj off src => return .letDecl x own .scalar (.sproj off src) k'
      | .isShared src => return .letDecl x own .scalar (.isShared src) k'
      | .reset n src => return .letDecl x own ty (.reset n src) k'
      | .reuse tok node cidx args argUniqs =>
        let r := canonRoot node
        let tname := typeNameOfRoot r
        let nb := match layoutsMap[r]? with | some l => l.numBytes | none => 8
        let allUniqFieldsMet := match layoutsMap[r]? with
          | some l =>
            (List.range l.fields.length).all fun idx =>
              match l.fields[idx]? with
              | some (_, .unique) => argUniqs[idx]?.getD true
              | _ => true
          | none => true
        let effOwn : Verification.ParamOwn := if own == .unique || allUniqFieldsMet then .unique else .shared
        let (pargs, wrap) ← padCtorArgs r args
        return wrap (.letDecl x effOwn (.obj tname) (.reuse tok tname cidx pargs (List.replicate nb 0)) k')
      | .pap fn args => return .letDecl x own ty (.pap fn args) k'
      | .call fn args => return .letDecl x own ty (.fap fn args) k'
    | .jpDecl j ps body k =>
      let mps : List Verification.Param := ps.map fun (pid, tn?, pown) =>
        { id := pid, ty := tagOfNode? tn?, own := pown, lends := false }
      return .jpDecl j mps (← materializeCode body) (← materializeCode k)
    | .jmp j args => return .jmp j args
    | .cases discr alts =>
      let rec matAlts : List PreAlt → IO RawLCNFAlts
        | [] => return .nil
        | .ctorAlt cidx c :: rest => return .cons (.ctorAlt cidx (← materializeCode c)) (← matAlts rest)
        | .defaultAlt c :: rest => return .cons (.defaultAlt (← materializeCode c)) (← matAlts rest)
      return .cases discr (← matAlts alts)
    | .ret x => return .returnVar x
    | .unreach => return .unreach
    | .oset x s y k => return .oset x s y (← materializeCode k)
    | .sset x b y k => return .sset x b y (← materializeCode k)
    | .setTag x c k => return .setTag x c (← materializeCode k)
    | .inc x n p k => return .inc x n p (← materializeCode k)
    | .dec x n p k => return .dec x n p (← materializeCode k)
    | .del x k => return .del x (← materializeCode k)

  let rawBody ← liftM (m := IO) (materializeCode preBody)

  let formalParams : List Verification.Param :=
    (preParams.map fun (pid, tn?, pown) =>
      { id := pid, ty := tagOfNode? tn?, own := pown, lends := false }) ++ extraBorrowedParams

  let rawDecl : RawLCNFDecl := {
    name := d.name.toString
    params := formalParams
    resultOwn := if retNode?.isSome && d.resultOwn == .unique then .unique else .shared
    resultTy := tagOfNode? retNode?
    body := rawBody
  }
  let fn := translateRawLCNFDecl rawDecl

  let calleeDecls : List Verification.FnDecl :=
    (preCallees.toList.map fun pc => {
      name := pc.name
      params := pc.params.map fun (pid, tn?, pown, plends) =>
        { id := pid, ty := tagOfNode? tn?, own := pown, lends := plends }
      resultOwn := pc.resultOwn
      resultTy := tagOfNode? pc.resultTyNode?
      body := .unreach
    }) ++ dummyCallees

  let nonDownPred : Verification.TypeTag → Bool
    | .scalar => false
    | .obj s => s.startsWith "nd_ty_"

  return {
    isNonDowngradeable := nonDownPred
    layouts
    prog := calleeDecls ++ [fn]
    fn
    varNames := st.varNames
    trackedCount
  }

/-! ## Diagnostic Formatting from `Verification.OwnershipError` -/

private def errCodeStr : Verification.ErrCode → String
  | .E0001 => "E0001"
  | .E0002 => "E0002"
  | .E0003 => "E0003"
  | .E0004 => "E0004"
  | .E0005 => "E0005"
  | .E0006 => "E0006"
  | .E0007 => "E0007"
  | .E0008 => "E0008"
  | .ELayout => "ELayout"

private def formatOwnershipError (root : Name) (varNames : Std.HashMap Nat Name)
    (e : Verification.OwnershipError) : String :=
  let vname := (varNames[e.site]?).getD `_
  let code := errCodeStr e.code
  let detail := match e.code with
    | .E0001 => s!"`{vname}` is used after it was moved"
    | .E0002 => s!"`{vname}` is used or freed after it was freed, or dropped without an owned reference"
    | .E0003 => s!"`{vname}` violates uniqueness or aliasing exclusivity (`@*`)"
    | .E0004 => s!"cannot mutate, claim, or consume borrowed or persistent handle `{vname}`"
    | .E0005 => s!"borrowed, reset-token, or non-downgradeable handle `{vname}` escapes illegally"
    | .E0006 => s!"cannot mutate, consume, or free handle while `{vname}` is still borrowed"
    | .E0007 => s!"`{vname}` is neither returned, passed on nor freed on some path"
    | .E0008 => s!"`{vname}` has conflicting ownership or lifecycle state across a control-flow merge"
    | .ELayout => s!"internal ownership layout mismatch at `{vname}`"
  s!"ownership [{code}]: in `{root}`, {detail}"

/--
Check one declaration by translating it to `Verification.FnDecl` and executing the kernel-proved
pure `Verification.checkFnDecl` directly.
-/
def checkDecl (d : Decl .impure) (forceTrack : Bool := false)
    (closedStrs : Std.HashMap Name String := {}) :
    CompilerM (Array String × Nat × Nat) := do
  if isBoxedName d.name then return (#[], 0, 0)
  let .code body := d.value | return (#[], 0, 0)
  let nonDownVars ← collectNonDowngradeableVars d body
  let claimTracked := collectClaimTracked body
  let hasTracked :=
    forceTrack || !nonDownVars.isEmpty || !claimTracked.isEmpty ||
    d.resultOwn == .unique || d.params.any (·.isUniqueAtUse) || codeHasUnique body
  unless hasTracked do return (#[], 0, 0)
  let tr ← translateToCore d closedStrs
  -- What the verified core is given, so that a verdict can be replayed outside the compiler.
  trace[Compiler.ownershipCheck] "{d.name}\nlayouts:\n{repr tr.layouts}\nprog:\n{repr tr.prog}"
  let coreErrs := Verification.checkFnDecl tr.isNonDowngradeable tr.layouts tr.prog tr.fn false
  let mut msgs : Array String := #[]
  for e in coreErrs do
    let m := formatOwnershipError d.name tr.varNames e
    unless msgs.contains m do
      msgs := msgs.push m
  return (msgs, tr.trackedCount, coreErrs.length)

/-! ## Test Fault Injection (`compiler.ownership.testFault`) -/

partial def collectTrackedVars (d : Decl .impure) (nonDownVars : FVarIdSet)
    (code : Code .impure) : FVarIdSet :=
  let init := d.params.foldl (init := ({} : FVarIdSet)) fun acc p =>
    if p.isUniqueAtUse || nonDownVars.contains p.fvarId then
      acc.insert p.fvarId
    else acc
  go init code
where
  go (acc : FVarIdSet) (c : Code .impure) : FVarIdSet :=
    match c with
    | .let ld k =>
      let fromParent := match ld.value with
        | .oproj _ parent => acc.contains parent
        | _ => false
      let acc :=
        if ld.isUniqueAtUse || nonDownVars.contains ld.fvarId || fromParent then
          acc.insert ld.fvarId
        else acc
      go acc k
    | .jp jd k =>
      let acc := jd.params.foldl (init := acc) fun a p =>
        if p.isUniqueAtUse || nonDownVars.contains p.fvarId then a.insert p.fvarId else a
      go (go acc jd.value) k
    | .cases cs => cs.alts.foldl (init := acc) fun a alt => go a alt.getCode
    | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k
    | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k => go acc k
    | .jmp .. | .return .. | .unreach .. => acc

/--
Test hook: plant a deliberate fault in the copy of the code passed to `checkDecl` (never in the
code that is compiled), so that every rule `E0001`–`E0008` is exercised directly.
-/
partial def mutate (kind : String) (d : Decl .impure) (tracked : FVarIdSet) (code : Code .impure) :
    CompilerM (Code .impure × Bool) := do
  if kind == "rootinc" then
    if let some p := d.params.find? fun p => !p.borrow && tracked.contains p.fvarId then
      return (.inc p.fvarId 1 false false code, true)
    return (code, false)
  if kind == "writeborrow" then
    if let some p := d.params.find? fun p => p.borrow && p.type.isPossibleRef then
      return (.setTag p.fvarId 0 code, true)
    return (code, false)
  if kind == "retborrow" then
    if let some p := d.params.find? fun p => p.borrow && p.type.isPossibleRef then
      let (c', ok) ← (replaceFirstReturn p.fvarId code).run false
      return (c', ok)
    return (code, false)
  if kind == "papcapture" then
    if let some p := d.params.find? fun p => tracked.contains p.fvarId then
      let (c', ok) ← (insertPapCapture d.name p.fvarId code).run false
      return (c', ok)
    return (code, false)
  if kind == "branchdec" then
    if let some p := d.params.find? fun p => !p.borrow && tracked.contains p.fvarId then
      let (c', ok) ← (insertBranchDec p.fvarId code).run false
      return (c', ok)
    return (code, false)
  (go code).run false
where
  hit (x : FVarId) : StateT Bool CompilerM Bool := do
    if (← get) || !tracked.contains x then return false
    set true; return true

  replaceFirstReturn (target : FVarId) (c : Code .impure) : StateT Bool CompilerM (Code .impure) := do
    match c with
    | .return _ =>
      if !(← get) then set true; return .return target
      return c
    | .let _ k | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k
    | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k =>
      return c.updateCont! (← replaceFirstReturn target k)
    | .jp jd k =>
      let jd ← jd.updateValue (← replaceFirstReturn target jd.value)
      return c.updateFun! jd (← replaceFirstReturn target k)
    | .cases cs =>
      let alts ← cs.alts.mapM fun alt => return alt.updateCode (← replaceFirstReturn target alt.getCode)
      return c.updateAlts! alts
    | .jmp .. | .unreach .. => return c

  insertPapCapture (fnName : Name) (target : FVarId) (c : Code .impure) :
      StateT Bool CompilerM (Code .impure) := do
    match c with
    | .return _ =>
      if !(← get) then
        set true
        let papDecl ← mkLetDecl (← mkFreshBinderName `_papFault) ImpureType.object (.pap fnName #[.fvar target])
        return .let papDecl (.dec papDecl.fvarId 1 true false none (.unreach d.type))
      return c
    | .let _ k | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k
    | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k =>
      return c.updateCont! (← insertPapCapture fnName target k)
    | .jp jd k =>
      let jd ← jd.updateValue (← insertPapCapture fnName target jd.value)
      return c.updateFun! jd (← insertPapCapture fnName target k)
    | .cases cs =>
      let alts ← cs.alts.mapM fun alt => return alt.updateCode (← insertPapCapture fnName target alt.getCode)
      return c.updateAlts! alts
    | .jmp .. | .unreach .. => return c

  insertBranchDec (target : FVarId) (c : Code .impure) : StateT Bool CompilerM (Code .impure) := do
    match c with
    | .cases cs =>
      if !(← get) && cs.alts.size >= 2 then
        set true
        let alt0 := cs.alts[0]!
        let alts := cs.alts.set! 0 (alt0.updateCode (.dec target 1 false false none alt0.getCode))
        return c.updateAlts! alts
      let alts ← cs.alts.mapM fun alt => return alt.updateCode (← insertBranchDec target alt.getCode)
      return c.updateAlts! alts
    | .let _ k | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k
    | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k =>
      return c.updateCont! (← insertBranchDec target k)
    | .jp jd k =>
      let jd ← jd.updateValue (← insertBranchDec target jd.value)
      return c.updateFun! jd (← insertBranchDec target k)
    | .jmp .. | .return .. | .unreach .. => return c

  go (c : Code .impure) : StateT Bool CompilerM (Code .impure) := do
    match c with
    | .inc x _ _ _ k =>
      if kind == "dropinc" then
        if ← hit x then return k
      return c.updateCont! (← go k)
    | .dec x _ _ _ _ k | .del x k =>
      if kind == "dropdec" then
        if ← hit x then return k
      if kind == "dupdec" then
        if ← hit x then return .dec x 1 false false none c
      return c.updateCont! (← go k)
    | .let ld k =>
      if kind == "useaftermove" then
        if let .fap f args := ld.value then
          if !args.isEmpty then
            let ps := ((← getImpureSignature? f).map (·.params)).getD #[]
            for h : i in *...args.size do
              if let .fvar a := args[i] then
                if !((ps[i]?.map (·.borrow)).getD false) then
                  if ← hit a then
                    let chk ← mkLetDecl (← mkFreshBinderName `_uam) ImpureType.uint8 (.isShared a)
                    return c.updateCont! (.let chk k)
      if kind == "osetborrow" then
        if let .oproj slot parent := ld.value then
          if ← hit parent then
            return c.updateCont! (.oset parent slot .erased k)
      return c.updateCont! (← go k)
    | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k | .oset _ _ _ k =>
      return c.updateCont! (← go k)
    | .jp decl k =>
      let decl ← decl.updateValue (← go decl.value)
      return c.updateFun! decl (← go k)
    | .cases cs =>
      let alts ← cs.alts.mapM fun alt => return alt.updateCode (← go alt.getCode)
      return c.updateAlts! alts
    | .jmp .. | .return .. | .unreach .. => return c

/-! ## Explicit `@&` Borrow-Escape Diagnostic (`compiler.ownership.checkBorrowEscape`) -/

private partial def isMarkedBorrowedDeep (e : Expr) : Bool :=
  if (annotation? `borrowed e).isSome then true
  else match annotation? `unique e <|> annotation? `uniqueIf e <|> annotation? `pub e with
    | some inner => isMarkedBorrowedDeep inner
    | none => false

/-- Extract `(paramIdx, binderName)` of binders explicitly annotated `@&` in a declaration's type. -/
private def collectExplicitBorrowBinders (type : Expr) (maxParams : Nat) : Array (Nat × Name) := Id.run do
  let mut out := #[]
  let mut cur := type
  let mut i := 0
  while i < maxParams do
    match cur with
    | .mdata _ e => cur := e
    | .forallE binderName d b _ =>
      if isMarkedBorrowedDeep d then
        out := out.push (i, binderName)
      cur := b
      i := i + 1
    | _ => break
  return out

private def displayDeclName (declName : Name) : Name :=
  let base := (Compiler.isUnsafeRecName? declName).getD declName
  match base with
  | .str p "_redArg" => p
  | n => n

/--
Collect the parameters of `d` that were explicitly annotated `@&` by the user and have a
reference-counted impure type (`isPossibleRef`).
-/
private def collectExplicitBorrowParams (env : Environment) (d : Decl .impure) :
    CompilerM (Array (LCNF.Param .impure × Name)) := do
  let resolveSourceType? : Option (Expr × Bool) :=
    if let some info := env.find? d.name then
      some (info.type, false)
    else if let some base := Compiler.isUnsafeRecName? d.name then
      (env.find? base).map (·.type, false)
    else if let .str base "_redArg" := d.name then
      (env.find? base).map (·.type, true)
    else
      none
  let some (srcType, isRedArg) := resolveSourceType? | return #[]
  if !isRedArg then
    let binders := collectExplicitBorrowBinders srcType d.params.size
    let mut out := #[]
    for (idx, bname) in binders do
      if let some p := d.params[idx]? then
        if p.type.isPossibleRef then
          out := out.push (p, prettyVarName bname)
    return out
  else
    let .str base "_redArg" := d.name | return #[]
    let mut totalBinders := 0
    let mut cur := srcType
    while true do
      match cur with
      | .mdata _ e => cur := e
      | .forallE _ _ b _ => totalBinders := totalBinders + 1; cur := b
      | _ => break
    let binders := collectExplicitBorrowBinders srcType totalBinders
    if binders.isEmpty then return #[]
    -- Try exact parameter index mapping from the mono wrapper `base`, falling back to binder names.
    if let some monoWrapper ← getMonoDecl? base then
      if let .code (.let { fvarId := r0, value := .const f _ redArgs, .. } (.return r1)) := monoWrapper.value then
        if f == d.name && r0 == r1 && redArgs.size == d.params.size then
          let mut fvarToIdx : Std.HashMap FVarId Nat := {}
          for h : i in *...monoWrapper.params.size do
            fvarToIdx := fvarToIdx.insert monoWrapper.params[i].fvarId i
          let mut out := #[]
          for h : j in *...redArgs.size do
            if let .fvar fv := redArgs[j] then
              if let some origIdx := fvarToIdx[fv]? then
                if let some (_, bname) := binders.find? (·.1 == origIdx) then
                  let p := d.params[j]!
                  if p.type.isPossibleRef then
                    out := out.push (p, prettyVarName bname)
          return out
    let mut out := #[]
    for p in d.params do
      if p.type.isPossibleRef then
        if let some (_, bname) := binders.find? (fun (_, bn) => bn == p.binderName) then
          out := out.push (p, prettyVarName bname)
    return out

/-- Whether argument `argIdx` of a call to `callee` triggers `lean_mark_mt` at runtime. -/
private def isMtPromotingCallArg (callee : Name) (argIdx : Nat) : Bool :=
  match callee with
  | `Task.spawn => argIdx == 1
  | `Task.map => argIdx == 2 || argIdx == 3
  | `Task.bind => argIdx == 2 || argIdx == 3
  | `Task.spawnUnique => argIdx == 3
  | `UniqueTask.spawn => argIdx == 3
  | `BaseIO.asTask => argIdx == 1
  | `BaseIO.asTaskUnique => argIdx == 3
  | `BaseIO.mapTask => argIdx == 2 || argIdx == 3
  | `BaseIO.bindTask => argIdx == 2 || argIdx == 3
  | `Runtime.markMultiThreaded => argIdx == 1
  | `IO.Promise.resolve => argIdx == 1
  | _ => false

private def argContainsFVar (args : Array (LCNF.Arg .impure)) (x : FVarId) : Bool :=
  args.any fun
    | .fvar v => v == x
    | .erased => false

private def mtPromotingArgHit (callee : Name) (args : Array (LCNF.Arg .impure)) (x : FVarId) : Bool := Id.run do
  for h : i in *...args.size do
    if let .fvar v := args[i] then
      if v == x && isMtPromotingCallArg callee i then
        return true
  return false

/--
Inspect the continuation immediately following `Code.inc x` (skipping consecutive `inc`s) to explain
why `x` escaped and triggered an `inc`/`dec` (or `lean_mark_mt` promotion).
-/
private partial def describeBorrowIncConsumer (x : FVarId)
    (mtConsumedClosures : Std.HashMap FVarId Name) (k : Code .impure) : String :=
  match k with
  | .inc _ _ _ _ next => describeBorrowIncConsumer x mtConsumedClosures next
  | .let ld _ =>
    match ld.value with
    | .pap fn args =>
      if argContainsFVar args x then
        if let some mtFn := mtConsumedClosures[ld.fvarId]? then
          s!"captured in closure passed to `{mtFn}` (triggers `lean_mark_mt` promotion and hidden `inc`/`dec`)"
        else
          s!"captured in closure `{fn}` (inserts hidden `inc`/`dec`)"
      else
        "inserts hidden `inc`/`dec`"
    | .ctor info args | .reuse _ info _ args =>
      if argContainsFVar args x then
        s!"stored in constructor `{info.name}` (inserts hidden `inc`/`dec`)"
      else
        "inserts hidden `inc`/`dec`"
    | .fap callee args =>
      if mtPromotingArgHit callee args x then
        s!"passed to `{callee}` (triggers `lean_mark_mt` promotion and hidden `inc`/`dec`)"
      else if argContainsFVar args x then
        s!"passed to owned parameter of `{callee}` (inserts hidden `inc`/`dec`)"
      else
        "inserts hidden `inc`/`dec`"
    | .fvar g args =>
      if g == x || argContainsFVar args x then
        "passed to indirect call (inserts hidden `inc`/`dec`)"
      else
        "inserts hidden `inc`/`dec`"
    | _ => "inserts hidden `inc`/`dec`"
  | .return y =>
    if y == x then "returned from function (inserts hidden `inc`/`dec`)"
    else "inserts hidden `inc`/`dec`"
  | .jmp _ args =>
    if argContainsFVar args x then "passed to owned join-point parameter (inserts hidden `inc`/`dec`)"
    else "inserts hidden `inc`/`dec`"
  | _ => "inserts hidden `inc`/`dec`"

/--
Check a declaration for escapes of explicit `@&` parameters after RC insertion:
1. `@&` parameter silently promoted to owned by `inferBorrow` (e.g. `@[export]`, `reset`/`reuse`,
   or tail-call preservation).
2. Hidden `inc` inserted on an explicit `@&` parameter (or a value derived from it via `oproj` /
   borrowed array read / join point) due to closure capture, constructor storage, owned call,
   return, or `lean_mark_mt` promotion.
3. Direct or closure-mediated `lean_mark_mt` promotion of an explicit `@&` parameter.
-/
partial def checkBorrowEscapeDecl (d : Decl .impure) : CompilerM (Array String) := do
  let .code body := d.value | return #[]
  let env ← getEnv
  let explicitBorrows ← collectExplicitBorrowParams env d
  if explicitBorrows.isEmpty then return #[]
  let declDisplay := displayDeclName d.name
  let mut msgs : Array String := #[]
  let mut rootNames : Std.HashMap FVarId Name := {}
  let mut varNames : Std.HashMap FVarId Name := {}
  let mut derivedFrom : Std.HashMap FVarId FVarId := {}
  let mut promotedToOwned : FVarIdSet := {}
  for (p, bname) in explicitBorrows do
    rootNames := rootNames.insert p.fvarId bname
    varNames := varNames.insert p.fvarId bname
    derivedFrom := derivedFrom.insert p.fvarId p.fvarId
    if !p.borrow then
      promotedToOwned := promotedToOwned.insert p.fvarId
      let msg := s!"borrow escape: in `{declDisplay}`, explicit `@&` parameter `{bname}` was promoted to owned (triggers hidden `inc`/`dec`)"
      unless msgs.contains msg do msgs := msgs.push msg

  -- Collect join-point parameters and propagate borrow derivation (`oproj`, borrowed array reads, `jmp`).
  let rec collectJpsAndNames (c : Code .impure)
      (jps : Std.HashMap FVarId (Array (LCNF.Param .impure)))
      (vnames : Std.HashMap FVarId Name) :
      Std.HashMap FVarId (Array (LCNF.Param .impure)) × Std.HashMap FVarId Name :=
    match c with
    | .let ld k =>
      let vnames := vnames.insert ld.fvarId (prettyVarName ld.binderName)
      collectJpsAndNames k jps vnames
    | .jp jd k =>
      let jps := jps.insert jd.fvarId jd.params
      let vnames := jd.params.foldl (init := vnames) fun m p => m.insert p.fvarId (prettyVarName p.binderName)
      let (jps, vnames) := collectJpsAndNames jd.value jps vnames
      collectJpsAndNames k jps vnames
    | .cases cs =>
      cs.alts.foldl (init := (jps, vnames)) fun (j, v) alt => collectJpsAndNames alt.getCode j v
    | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k
    | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k => collectJpsAndNames k jps vnames
    | .jmp .. | .return .. | .unreach .. => (jps, vnames)
  let (jpParams, allVarNames) := collectJpsAndNames body {} varNames

  let rec propDerived (c : Code .impure) (m : Std.HashMap FVarId FVarId) : Std.HashMap FVarId FVarId :=
    match c with
    | .let ld k =>
      let m := match ld.value with
        | .oproj _ base =>
          match m[base]? with
          | some root => m.insert ld.fvarId root
          | none => m
        | .fap f args =>
          if isArrayBorrowFn f then
            match args[1]? with
            | some (LCNF.Arg.fvar base) =>
              match m[base]? with
              | some root => m.insert ld.fvarId root
              | none => m
            | _ => m
          else m
        | _ => m
      propDerived k m
    | .jp jd k => propDerived k (propDerived jd.value m)
    | .jmp j args =>
      match jpParams[j]? with
      | some ps => Id.run do
        let mut m := m
        for h : i in *...ps.size do
          if let some (LCNF.Arg.fvar v) := args[i]? then
            if let some root := m[v]? then
              if !m.contains ps[i].fvarId then
                m := m.insert ps[i].fvarId root
        return m
      | none => m
    | .cases cs => cs.alts.foldl (init := m) fun acc alt => propDerived alt.getCode acc
    | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k
    | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k => propDerived k m
    | .return .. | .unreach .. => m
  for _ in *...8 do
    let next := propDerived body derivedFrom
    if next.size == derivedFrom.size then break
    derivedFrom := next

  -- Collect closures capturing explicit `@&` borrows and calls that promote closures via `lean_mark_mt`.
  let rec collectClosuresAndMt (c : Code .impure)
      (cloBorrows : Std.HashMap FVarId (Array FVarId))
      (mtClosures : Std.HashMap FVarId Name) :
      Std.HashMap FVarId (Array FVarId) × Std.HashMap FVarId Name :=
    match c with
    | .let ld k =>
      let (cloBorrows, mtClosures) := match ld.value with
        | .pap _ args =>
          let roots := args.foldl (init := #[]) fun acc a =>
            match a with
            | .fvar v =>
              match derivedFrom[v]? with
              | some r => if acc.contains r then acc else acc.push r
              | none => acc
            | .erased => acc
          let cloBorrows := if roots.isEmpty then cloBorrows else cloBorrows.insert ld.fvarId roots
          (cloBorrows, mtClosures)
        | .fap callee args =>
          let mtClosures := Id.run do
            let mut mt := mtClosures
            for h : i in *...args.size do
              if let .fvar v := args[i] then
                if isMtPromotingCallArg callee i then
                  mt := mt.insert v callee
            return mt
          (cloBorrows, mtClosures)
        | _ => (cloBorrows, mtClosures)
      collectClosuresAndMt k cloBorrows mtClosures
    | .jp jd k =>
      let (cb, mt) := collectClosuresAndMt jd.value cloBorrows mtClosures
      collectClosuresAndMt k cb mt
    | .cases cs =>
      cs.alts.foldl (init := (cloBorrows, mtClosures)) fun (cb, mt) alt =>
        collectClosuresAndMt alt.getCode cb mt
    | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k
    | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k => collectClosuresAndMt k cloBorrows mtClosures
    | .jmp .. | .return .. | .unreach .. => (cloBorrows, mtClosures)
  let (cloBorrows, mtConsumedClosures) := collectClosuresAndMt body {} {}

  -- Scan `body` for `inc` on any explicit `@&` (or derived value) and direct/closure MT promotions.
  let rec scan (c : Code .impure) (acc : Array String) : Array String :=
    let pushMsg (acc : Array String) (msg : String) : Array String :=
      if acc.contains msg then acc else acc.push msg
    match c with
    | .inc x n _ _ k =>
      let acc :=
        if n > 0 then
          match derivedFrom[x]? with
          | some root =>
            let rootName := rootNames[root]?.getD `_
            let reason := describeBorrowIncConsumer x mtConsumedClosures k
            let msg :=
              if x == root then
                s!"borrow escape: in `{declDisplay}`, explicit `@&` parameter `{rootName}` escapes — {reason}"
              else
                let xName := allVarNames[x]?.getD `_
                s!"borrow escape: in `{declDisplay}`, value `{xName}` derived from explicit `@&` parameter `{rootName}` escapes — {reason}"
            pushMsg acc msg
          | none => acc
        else acc
      scan k acc
    | .let ld k =>
      let acc := match ld.value with
        | .fap callee args => Id.run do
          let mut acc := acc
          for h : i in *...args.size do
            if let .fvar v := args[i] then
              if isMtPromotingCallArg callee i then
                if let some root := derivedFrom[v]? then
                  if promotedToOwned.contains root then
                    let rootName := rootNames[root]?.getD `_
                    acc := pushMsg acc
                      s!"borrow escape: in `{declDisplay}`, explicit `@&` parameter `{rootName}` escapes — passed to `{callee}` (triggers `lean_mark_mt` promotion)"
                if let some roots := cloBorrows[v]? then
                  for root in roots do
                    if promotedToOwned.contains root then
                      let rootName := rootNames[root]?.getD `_
                      acc := pushMsg acc
                        s!"borrow escape: in `{declDisplay}`, explicit `@&` parameter `{rootName}` escapes — captured in closure passed to `{callee}` (triggers `lean_mark_mt` promotion)"
          return acc
        | _ => acc
      scan k acc
    | .jp jd k => scan k (scan jd.value acc)
    | .cases cs => cs.alts.foldl (init := acc) fun a alt => scan alt.getCode a
    | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k
    | .dec _ _ _ _ _ k | .del _ k => scan k acc
    | .jmp .. | .return .. | .unreach .. => acc
  return scan body msgs

end Ownership

/-- The CFG/NLL ownership verifier pass at the end of the impure phase. -/
def ownershipCheck : Pass where
  name := `ownershipCheck
  phase := .impure
  phaseOut := .impure
  run decls := do
    let opts ← getOptions
    let runOwnCheck := compiler.ownership.check.get opts
    let runBorrowErr := compiler.ownership.borrowEscapeAsError.get opts
    let runBorrowCheck := runBorrowErr || compiler.ownership.checkBorrowEscape.get opts
    unless runOwnCheck || runBorrowCheck do return decls
    let kind := compiler.ownership.testFault.get opts
    let env ← getEnv
    let mut closedStrs : Std.HashMap Name String := {}
    if runOwnCheck then
      for d in decls do
        if let some s := Ownership.extractClosedStrLit? d then
          closedStrs := closedStrs.insert d.name s
    for d in decls do
      if isBoxedName d.name || Ownership.isInductiveAuxDecl env d.name then continue
      if runBorrowCheck then
        let borrowMsgs ← Ownership.checkBorrowEscapeDecl d
        for m in borrowMsgs do
          if runBorrowErr then logError m else logWarning m
      unless runOwnCheck do continue
      if kind.isEmpty && Uniqueness.isFailedDecl env d.name then continue
      let d' ← match d.value with
        | .code body =>
          if kind.isEmpty then pure d else
            let nonDownVars ← Ownership.collectNonDowngradeableVars d body
            let tracked := Ownership.collectTrackedVars d nonDownVars body
            let (body', changed) ← Ownership.mutate kind d tracked body
            pure (if changed then { d with value := .code body' } else d)
        | _ => pure d
      let (errs, _, _) ← Ownership.checkDecl d' (forceTrack := !kind.isEmpty) (closedStrs := closedStrs)
      for e in errs do logError e
    return decls

builtin_initialize
  registerTraceClass `Compiler.ownershipCheck (inherited := true)

end Lean.Compiler.LCNF
