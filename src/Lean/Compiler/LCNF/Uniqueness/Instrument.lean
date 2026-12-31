/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
module

prelude
public import Lean.Compiler.LCNF.PassManager
public import Lean.Compiler.LCNF.Uniqueness.Check
import Lean.Compiler.LCNF.InferType
import Lean.Compiler.LCNF.ElimDead
import Lean.Compiler.LCNF.PhaseExt

/-!
# Contracts become markers

Inlining and specialisation move a function's body into other functions, so "check the contract
at the call" has no stable place to happen. Before any optimisation each `@*` binder therefore
gets a marker that travels with the code:

    let xs := dbgTraceIfShared "uniq:f/xs" xs₀     -- parameter, at entry
    let r  := dbgTraceIfShared "uniq:f/result" r₀  -- result, at each return

The check reads a marker as "this value must be unique here". Once the check has run the markers
are removed, unless `compiler.unique.debug` is set: then they stay, and `dbgTraceIfShared` reports
at run time any value the check wrongly took to be unique.
-/

public section

namespace Lean.Compiler.LCNF.Uniqueness

register_builtin_option compiler.unique.debug : Bool := {
  defValue := false
  descr := "(compiler) keep the run-time markers of `@*` contracts, so that a value wrongly taken to be unique is reported as `shared RC uniq:<declaration>/<binder>`"
}

register_builtin_option compiler.unique.elideExclusive : Bool := {
  defValue := false
  descr := "(compiler) trust `@*` contracts in the code generated for arrays and structures: a write in place to an array or to a structure the check took to be unique does not test the reference count. Off by default, so that a wrong promise (`claim%`, an `@[extern]` or `@[export]` boundary, an error of the check) costs a copy and does not give a wrong value"
}

register_builtin_option compiler.unique.keepRejected : Bool := {
  defValue := false
  descr := "(compiler) for the fuzzers and tests only: still generate code for a definition one of the checks rejected, so that it can be run to compare the verdict with what happens"
}

/--
Declarations compiled with `compiler.unique.elideExclusive` in scope. C is emitted once, at the end
of the module, with the command-line options; `saveImpure` records the decision here, where the
options of the declaration are the ones in scope.
-/
builtin_initialize elideExclusiveExt : EnvExtension (List Name × NameSet) ← mkOrderedDeclSetExt

def elideExclusiveRequested (opts : Options) : Bool :=
  compiler.unique.elideExclusive.get opts && !compiler.unique.debug.get opts

def markElideExclusive (env : Environment) (declName : Name) : Environment :=
  elideExclusiveExt.modifyState env fun s => (declName :: s.1, s.2.insert declName)

def mayElideExclusive (env : Environment) (declName : Name) : Bool :=
  (elideExclusiveExt.getState env).2.contains declName

/-- Binder name of the guard `expandResetReuse` puts before a write in place to a `@*` structure. -/
def exclusiveGuardName : Name := `exclusiveGuard

/--
`let exclusiveGuard.n := isShared x`, whose result nobody reads: `x` is unique by a `@*` contract
and its cell is written in place from here on. The passes after `expandResetReuse` see a read of
the reference count. The C emitter turns it into `x = lean_ctor_ensure_exclusive(x)`, which
replaces a cell that some other reference still holds by a copy.
-/
def exclusiveGuardTarget? (decl : LetDecl .impure) : Option FVarId :=
  match decl.value with
  | .isShared x => if decl.binderName.getPrefix == exclusiveGuardName then some x else none
  | _ => none

/-- Wrap every `return` of the function itself, not of a local function, in the result marker. -/
private partial def markReturns (tag : Tag) (code : Code .pure) : CompilerM (Code .pure) := do
  match code with
  | .let decl k => return code.updateLet! decl (← markReturns tag k)
  | .fun decl k => return code.updateFun! decl (← markReturns tag k)
  | .jp decl k =>
    let decl ← decl.updateValue (← markReturns tag decl.value)
    return code.updateFun! decl (← markReturns tag k)
  | .cases c =>
    let alts ← c.alts.mapM fun alt => return alt.updateCode (← markReturns tag alt.getCode)
    return code.updateAlts! alts
  | .return fvarId =>
    let type ← getType fvarId
    let (str, value) ← mkMarkerValue tag fvarId type
    let r ← mkLetDecl (← mkFreshBinderName `_r) type value
    return .let str (.let r (.return r.fvarId))
  | .jmp .. | .unreach .. => return code

/-- `fun p => body` becomes `fun p₀ => let p := dbgTraceIfShared tag p₀; body`. -/
private def markParam (tag : Tag) (p : Param .pure) (body : Code .pure) :
    CompilerM (Param .pure × Code .pure) := do
  let p₀ ← mkParam p.binderName p.type (borrow := false)
  let (str, value) ← mkMarkerValue tag p₀.fvarId p.type
  let decl : LetDecl .pure := { fvarId := p.fvarId, binderName := p.binderName, type := p.type, value }
  modifyLCtx fun lctx => (lctx.eraseParam p).addLetDecl decl
  return (p₀, .let str (.let decl body))

def instrumentDecl (decl : Decl .pure) : CompilerM (Decl .pure) := do
  let .code body := decl.value | return decl
  let some info := (← getEnv).find? decl.name | return decl
  unless (← mentionsMarkDeep (markedType (← getEnv) info)) do return decl
  let some contract ← getContract? decl.name | return decl
  if contract.result.mark == .hard && decl.params.isEmpty then
    markFailedDecl decl.name
    logError m!"`{.ofConstName decl.name}` is a constant, which is created once and shared, so its result cannot be `@*`"
    return decl
  unless contract.params.size == decl.params.size do return decl
  let mut body := body
  if contract.result.mark == .hard then
    body ← markReturns (.ofResult decl.name) body
  let mut params := decl.params
  for i in *...params.size do
    if contract.params[i]!.mark == .hard then
      let tag := Tag.ofParam decl.name (binderLabel contract.binderNames[i]! i contract.binderNames)
      let (p₀, body') ← markParam tag params[i]! body
      params := params.set! i p₀
      body := body'
  return { decl with params, value := .code body }

def instrument : Pass :=
  .mkPerDeclaration `uniqueInstrument .base instrumentDecl

/-! ## Removing the markers -/

private structure StripState where
  strs : FVarIdMap String := {}
  subst : FVarSubst .pure := {}

private partial def stripCode (code : Code .pure) : StateRefT StripState CompilerM (Code .pure) := do
  match code with
  | .let decl k =>
    if let .lit (.str s) := decl.value then
      modify fun st => { st with strs := st.strs.insert decl.fvarId s }
    if let .const ``dbgTraceIfShared _ #[_, .fvar tagVar, .fvar y] := decl.value then
      if let some tag := (← get).strs.get? tagVar then
        if tag.startsWith "uniq:" then
          eraseLetDecl decl
          modify fun st =>
            let y' : Arg .pure := (st.subst[y]?).getD (.fvar y)
            { st with subst := st.subst.insert decl.fvarId y' }
          return ← stripCode k
    return code.updateLet! decl (← stripCode k)
  | .fun decl k =>
    let decl ← decl.updateValue (← stripCode decl.value)
    return code.updateFun! decl (← stripCode k)
  | .jp decl k =>
    let decl ← decl.updateValue (← stripCode decl.value)
    return code.updateFun! decl (← stripCode k)
  | .cases c =>
    let alts ← c.alts.mapM fun alt => return alt.updateCode (← stripCode alt.getCode)
    return code.updateAlts! alts
  | .return _ | .jmp .. | .unreach .. => return code

/--
The join points of the form `jp j y := return y` that every jump reaches with a variable. A
result marker shared by several returns leaves one behind when it is removed.
-/
private partial def returnJps (code : Code .pure) (acc : Std.HashSet FVarId × Std.HashSet FVarId) :
    Std.HashSet FVarId × Std.HashSet FVarId :=
  match code with
  | .let _ k => returnJps k acc
  | .fun decl k => returnJps k (returnJps decl.value acc)
  | .jp decl k =>
    let acc := returnJps decl.value acc
    let acc := match decl.params, decl.value with
      | #[p], .return x => if x == p.fvarId then (acc.1.insert decl.fvarId, acc.2) else acc
      | _, _ => acc
    returnJps k acc
  | .cases c => c.alts.foldl (init := acc) fun acc alt => returnJps alt.getCode acc
  | .jmp _ #[.fvar _] => acc
  | .jmp j _ => (acc.1, acc.2.insert j)
  | .return _ | .unreach _ => acc

/--
Turn jumps to such join points back into returns. Otherwise a call that was a tail call before
the function got its `@*` result is not one after, and a loop becomes a recursion.
-/
private partial def inlineReturnJps (jps : Std.HashSet FVarId) (code : Code .pure) :
    CompilerM (Code .pure) := do
  match code with
  | .let decl k => return code.updateLet! decl (← inlineReturnJps jps k)
  | .fun decl k =>
    let decl ← decl.updateValue (← inlineReturnJps jps decl.value)
    return code.updateFun! decl (← inlineReturnJps jps k)
  | .jp decl k =>
    if jps.contains decl.fvarId then
      eraseFunDecl decl
      inlineReturnJps jps k
    else
      let decl ← decl.updateValue (← inlineReturnJps jps decl.value)
      return code.updateFun! decl (← inlineReturnJps jps k)
  | .cases c =>
    let alts ← c.alts.mapM fun alt => return alt.updateCode (← inlineReturnJps jps alt.getCode)
    return code.updateAlts! alts
  | .jmp j #[.fvar x] => if jps.contains j then return .return x else return code
  | .jmp .. | .return _ | .unreach _ => return code

private def stripMarkersWithSubst (decl : Decl .pure) : CompilerM (Decl .pure × FVarSubst .pure) := do
  let .code code := decl.value | return (decl, {})
  let (code, st) ← (stripCode code).run {}
  if st.subst.isEmpty then return (decl, {})
  let code ← replaceFVars code st.subst (translator := false)
  -- The tag strings have to be gone before a join point shows as a bare `return`.
  let decl ← Decl.elimDeadVars { decl with value := .code code }
  let .code code := decl.value | return (decl, st.subst)
  let (found, bad) := returnJps code ({}, {})
  let jps := bad.fold (init := found) fun acc j => acc.erase j
  if jps.isEmpty then return (decl, st.subst)
  return ({ decl with value := .code (← inlineReturnJps jps code) }, st.subst)

/--
Remove contract markers: they have been checked and cost a call each. A claim keeps its marker.
Nothing checked it, so it is tested when the program runs.
-/
def stripMarkers (decl : Decl .pure) : CompilerM (Decl .pure) :=
  return (← stripMarkersWithSubst decl).1

/-! ## Stamping verified uniqueness onto LCNF bindings -/

private structure StampState where
  jpIncoming : FVarIdMap (Array Bool) := {}
  /-- The same, counting the arguments that are unique where they are used (`uniqueAtUse`). -/
  jpIncomingUse : FVarIdMap (Array Bool) := {}

private def arityInBatchOrEnv? (batchArity : NameMap Nat) (f : Name) : CompilerM (Option Nat) := do
  if let some n := batchArity.find? f then return some n
  if let some sig ← getImpureSignature? f then return some sig.params.size
  if let some d ← getMonoDecl? f then return some d.params.size
  if let some c ← getContract? f then return some c.params.size
  return none

private def hasUniqueReturn (declResultUnique : NameSet) (batchArity : NameMap Nat)
    (f : Name) (numArgs : Nat) : CompilerM Bool := do
  if numArgs == 0 then return false
  if let some arity ← arityInBatchOrEnv? batchArity f then
    if numArgs != arity then return false
  if declResultUnique.contains f then return true
  if let some sig ← getImpureSignature? f then
    if sig.resultOwn == .unique then return true
  if let some c ← getContract? f then
    if c.params.size == numArgs && c.result.mark == .hard then return true
  return false

/--
Whether the binding `decl` holds a unique value, given the `let`s the check vouches for (`lets`)
and the variables already found unique (`vars`). Asked twice for each binding: with the bindings
that were the only reference where they were bound, and with all a demand relied on.
-/
private def letIsUnique (lets vars : FVarIdSet) (declResultUnique : NameSet)
    (batchArity : NameMap Nat) (strs : FVarIdMap String) (decl : LetDecl .pure) : CompilerM Bool := do
  if isScalarType decl.type || decl.type.isErased then return false
  if decl.isUnique || lets.contains decl.fvarId then return true
  match decl.value with
  | .const f _ args =>
    if f == ``dbgTraceIfShared then
      match args with
      | #[_, .fvar tagVar, .fvar y] =>
        let isClaim := (strs.get? tagVar).any (·.startsWith "claim:")
        return isClaim || vars.contains y
      | _ => return false
    else if args.isEmpty then
      return false
    else if (← getEnv).find? f matches some (.ctorInfo _) then
      return false
    else
      hasUniqueReturn declResultUnique batchArity f args.size
  | .proj typeName idx struct =>
    if vars.contains struct then
      let layout? ← getLayout? typeName
      return (layout?.bind fun l => (l.ctors[0]?.bind (l.fields? ·.1))).any
        fun fs => fs[idx]? matches some (.marked _)
    else return false
  | .fvar y #[] => return vars.contains y
  | _ => return false

/--
Stamp the bindings of `code`. `uniqueLets` are the `let`s that were the only reference to their
value where they were bound, `useLets` all the `let`s a demand relied on; `uniqueVars` and
`useVars` are the variables found unique so far in the one sense and in the other. A binding that
is unique only in the second sense is stamped `uniqueAtUse`: the check after reference counting
reads it as unique, and no pass writes in place on the strength of it.
-/
private partial def stampCode (uniqueLets useLets : FVarIdSet) (declResultUnique : NameSet)
    (batchArity : NameMap Nat) (uniqueVars useVars : FVarIdSet) (strs : FVarIdMap String)
    (code : Code .pure) : StateRefT StampState CompilerM (Code .pure) := do
  match code with
  | .let decl k =>
    let strs := match decl.value with
      | .lit (.str s) => strs.insert decl.fvarId s
      | _ => strs
    let isUniq ← letIsUnique uniqueLets uniqueVars declResultUnique batchArity strs decl
    let isUse ← if isUniq then pure true
      else letIsUnique useLets useVars declResultUnique batchArity strs decl
    let decl ← if isUniq then decl.updateOwn .unique
      else if isUse then decl.updateOwn .uniqueAtUse
      else pure decl
    let uniqueVars := if decl.isUnique then uniqueVars.insert decl.fvarId else uniqueVars
    let useVars := if decl.isUniqueAtUse then useVars.insert decl.fvarId else useVars
    return code.updateLet! decl
      (← stampCode uniqueLets useLets declResultUnique batchArity uniqueVars useVars strs k)
  | .fun fdecl k =>
    let val ← stampCode uniqueLets useLets declResultUnique batchArity {} {} strs fdecl.value
    let fdecl ← fdecl.updateValue val
    return code.updateFun! fdecl
      (← stampCode uniqueLets useLets declResultUnique batchArity uniqueVars useVars strs k)
  | .jp jdecl k =>
    let k ← stampCode uniqueLets useLets declResultUnique batchArity uniqueVars useVars strs k
    let incoming? := (← get).jpIncoming.get? jdecl.fvarId
    let incomingUse? := (← get).jpIncomingUse.get? jdecl.fvarId
    modify fun s => { s with
      jpIncoming := s.jpIncoming.erase jdecl.fvarId
      jpIncomingUse := s.jpIncomingUse.erase jdecl.fvarId }
    let mut jpParams := jdecl.params
    let mut jpUniqueVars := uniqueVars
    let mut jpUseVars := useVars
    for i in *...jpParams.size do
      let p := jpParams[i]!
      let canBeUnique := !p.borrow && !isScalarType p.type && !p.type.isErased
      let allArgsUniq := incoming?.any (·[i]?.getD false)
      let allArgsUse := incomingUse?.any (·[i]?.getD false)
      let p ← if canBeUnique && (p.isUnique || allArgsUniq) then p.updateOwn .unique
        else if canBeUnique && allArgsUse then p.updateOwn .uniqueAtUse
        else pure p
      jpParams := jpParams.set! i p
      if p.isUnique then
        jpUniqueVars := jpUniqueVars.insert p.fvarId
      if p.isUniqueAtUse then
        jpUseVars := jpUseVars.insert p.fvarId
    let val ← stampCode uniqueLets useLets declResultUnique batchArity jpUniqueVars jpUseVars strs jdecl.value
    let jdecl ← jdecl.update jdecl.type jpParams val
    return code.updateFun! jdecl k
  | .jmp j args =>
    let mut argCounts : FVarIdMap Nat := {}
    for a in args do
      if let .fvar x := a then
        argCounts := argCounts.insert x (argCounts.getD x 0 + 1)
    let uniqueIn (vars : FVarIdSet) : Array Bool := args.map fun
      | .fvar x => vars.contains x && argCounts.getD x 0 == 1
      | _ => false
    let cur := uniqueIn uniqueVars
    let curUse := uniqueIn useVars
    let merge (m : FVarIdMap (Array Bool)) (cur : Array Bool) : FVarIdMap (Array Bool) :=
      match m.get? j with
      | some prev => m.insert j (prev.mapIdx fun i b => b && cur.getD i false)
      | none => m.insert j cur
    modify fun s => { s with
      jpIncoming := merge s.jpIncoming cur
      jpIncomingUse := merge s.jpIncomingUse curUse }
    return code
  | .cases c =>
    let layout? ← getLayout? c.typeName
    let discrUniq := uniqueVars.contains c.discr
    let discrUse := useVars.contains c.discr
    let alts ← c.alts.mapM fun alt => do
      match alt with
      | .alt ctorName params k =>
        let fields? := if discrUse then layout?.bind (·.fields? ctorName) else none
        let mut params := params
        let mut altUniqueVars := uniqueVars
        let mut altUseVars := useVars
        for j in *...params.size do
          let p := params[j]!
          let canBeUnique := !p.borrow && !isScalarType p.type && !p.type.isErased
          let isMarked := fields?.any (·[j]? matches some (.marked _))
          let p ← if canBeUnique &&
              (p.isUnique || (discrUniq && isMarked) || uniqueLets.contains p.fvarId) then
              p.updateOwn .unique
            else if canBeUnique && (isMarked || useLets.contains p.fvarId) then
              p.updateOwn .uniqueAtUse
            else pure p
          params := params.set! j p
          if p.isUnique then
            altUniqueVars := altUniqueVars.insert p.fvarId
          if p.isUniqueAtUse then
            altUseVars := altUseVars.insert p.fvarId
        let k ← stampCode uniqueLets useLets declResultUnique batchArity altUniqueVars altUseVars strs k
        return .alt ctorName params k
      | .default k =>
        return .default (← stampCode uniqueLets useLets declResultUnique batchArity uniqueVars useVars strs k)
    return code.updateAlts! alts
  | .return _ | .unreach _ => return code

private partial def stampReliedOnly (relied : FVarIdSet) (code : Code .pure) : CompilerM (Code .pure) := do
  match code with
  | .let decl k =>
    let canBeUnique := !isScalarType decl.type && !decl.type.isErased
    let decl ← if canBeUnique && !decl.isUnique && relied.contains decl.fvarId then
        decl.updateOwn .unique
      else pure decl
    return code.updateLet! decl (← stampReliedOnly relied k)
  | .fun fdecl k =>
    let fdecl ← fdecl.updateValue (← stampReliedOnly relied fdecl.value)
    return code.updateFun! fdecl (← stampReliedOnly relied k)
  | .jp jdecl k =>
    let jdecl ← jdecl.updateValue (← stampReliedOnly relied jdecl.value)
    return code.updateFun! jdecl (← stampReliedOnly relied k)
  | .cases c =>
    let alts ← c.alts.mapM fun alt => return alt.updateCode (← stampReliedOnly relied alt.getCode)
    return code.updateAlts! alts
  | .jmp .. | .return _ | .unreach _ => return code

private def stampOwnership (res : BatchOwnership) (uniqueLets useLets : FVarIdSet)
    (sccs : Array (Array (Decl .pure))) : CompilerM (Array (Array (Decl .pure))) := do
  let env ← getEnv
  let mut batchArity : NameMap Nat := {}
  let mut declResultUnique : NameSet := {}
  for scc in sccs do
    for decl in scc do
      batchArity := batchArity.insert decl.name decl.params.size
      if decl.params.isEmpty || isScalarResult decl.type || res.failedDecls.contains decl.name then
        continue
      if res.helperResultUnique.contains decl.name ||
          (!env.contains decl.name && res.helperResultUnique.contains (.str decl.name "_redArg")) then
        declResultUnique := declResultUnique.insert decl.name
      else if env.contains decl.name then
        if let some c ← getContract? decl.name then
          if c.result.mark == .hard then
            declResultUnique := declResultUnique.insert decl.name
  sccs.mapM fun scc => scc.mapM fun decl => do
    if res.failedDecls.contains decl.name || isFailedDecl env decl.name then
      let value ← match decl.value with
        | .code code => pure (.code (← stampReliedOnly uniqueLets code))
        | v => pure v
      return { decl with value }
    let contract? ← if env.contains decl.name then getContract? decl.name else pure none
    let aligned := contract?.any (·.params.size == decl.params.size)
    let helperBits? := res.helperParamUnique.find? decl.name
    let redWrapperUniqFVars : FVarIdSet :=
      if !env.contains decl.name && helperBits?.isNone then
        let redName := Name.str decl.name "_redArg"
        match res.helperParamUnique.find? redName, decl.value with
        | some redBits, .code (.let { fvarId := r0, value := .const f _ redArgs, .. } (.return r1)) =>
          if f == redName && r0 == r1 then
            Id.run do
              let mut s : FVarIdSet := {}
              for j in *...redArgs.size do
                if redBits[j]?.getD false then
                  if let .fvar fv := redArgs[j]! then
                    s := s.insert fv
              return s
          else {}
        | _, _ => {}
      else {}
    let mut params := decl.params
    let mut uniqueVars : FVarIdSet := {}
    for i in *...params.size do
      let p := params[i]!
      let hardContract := aligned && contract?.any (·.params[i]!.mark == .hard)
      let helperUniq := helperBits?.any (·[i]?.getD false) || redWrapperUniqFVars.contains p.fvarId
      let p ← if !p.borrow && !isScalarType p.type && !p.type.isErased &&
          (p.isUnique || hardContract || helperUniq) then
          p.updateOwn .unique
        else pure p
      params := params.set! i p
      if p.isUnique then
        uniqueVars := uniqueVars.insert p.fvarId
    let resultOwn := if declResultUnique.contains decl.name then .unique else decl.resultOwn
    let value ← match decl.value with
      | .code code =>
        let (code, _) ← (stampCode uniqueLets useLets declResultUnique batchArity uniqueVars uniqueVars {} code).run {}
        pure (.code code)
      | v => pure v
    return { decl with params, resultOwn, value }

/-- The check, and what follows from it, for one batch at the end of the mono phase. -/
def checkAndStrip (sccs : Array (Array (Decl .pure))) : CompilerM (Array (Array (Decl .pure))) := do
  let res ← checkBatch sccs
  let debug := compiler.unique.debug.get (← getOptions)
  let mut uniqueLets := res.uniqueLets
  let sccs ← if debug then
      pure sccs
    else
      let mut out := Array.emptyWithCapacity sccs.size
      for scc in sccs do
        let mut sccOut := Array.emptyWithCapacity scc.size
        for decl in scc do
          let (decl', subst) ← stripMarkersWithSubst decl
          for x in res.uniqueLets do
            if let some (.fvar y) := subst[x]? then
              uniqueLets := uniqueLets.insert y
          sccOut := sccOut.push decl'
        out := out.push sccOut
      pure out
  -- Everything a demand relied on stays where it is, and is stamped. What was the only reference
  -- where it was bound is stamped `unique`; the rest `uniqueAtUse`, which the check after
  -- reference counting reads as unique and which licenses no write in place. The sets are looked
  -- up after the markers are gone, which can name an aliased `let`.
  setPinnedLets uniqueLets
  let mut stamped := uniqueLets
  for x in res.aliased do
    stamped := Std.TreeSet.erase stamped x
  stampOwnership res stamped uniqueLets sccs

end Lean.Compiler.LCNF.Uniqueness
