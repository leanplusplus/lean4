/-
Copyright (c) 2026 Lean FRO, LLC. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
module

prelude
public import Lean.Compiler.LCNF.Internalize
public import Lean.Compiler.LCNF.Simp
import Lean.Compiler.LCNF.Secret.Basic
import Lean.Compiler.LCNF.Uniqueness.Contract

public section

namespace Lean.Compiler.LCNF

register_builtin_option compiler.scalarizeLoops : Bool := {
  defValue := true
  descr := "(compiler) scalarize idiomatic while/for/let mut loops into flat unboxed goto _start loops"
}

namespace ScalarizeLoops

/-!
# Stage A: Join-Point Continuation Fusion (`fuseLoopJpContinuations`)

In `while` / `for` loops compiled through `repeatM.erased` or `Range.forIn'.loop`, the loop body
often contains local continuation functions `fun _f ... : ST.Out lcAny (ForInStep Acc)` (from `if`
joins inside `do`-blocks) whose every call flows directly into the loop's step join point:
```
jp _jp.step (_y : ST.Out lcAny (ForInStep Acc)) : ST.Out lcAny Acc := ...
...
fun _f1 (ps...) : ST.Out lcAny (ForInStep Acc) := ...
fun _f2 (ps...) : ST.Out lcAny (ForInStep Acc) :=
  ...
  let _r := _f1 args
  return _r
...
let _r := _f2 args
jmp _jp.step _r
```
Because `_f1` and `_f2` are called before `jmp _jp.step _r` rather than in tail position,
`findJoinPoints` cannot turn them into join points, so `lambdaLifting` lifts them into high-arity
top-level functions (`___lam__0`, `___lam__1`) passed as closures via `lean_apply_10+`, preventing
`ForInStep` and `Prod` fusion.

Stage A pushes `jmp _jp.step` into every such local `fun` `_f` and converts `_f` into a `jp`
returning `ST.Out lcAny Acc`. Subsequent `simp` then fuses `ST.Out.mk` + `ForInStep.yield/done`
directly into tail calls / returns.
-/

namespace FuseJp

structure CandInfo where
  arity : Nat
  /-- Candidates `h` that must be disqualified if this candidate is disqualified. -/
  deps : FVarIdSet := {}
  called : Bool := false
  deriving Inhabited

structure FindState where
  cands : Std.HashMap FVarId CandInfo := {}

abbrev FindM := StateRefT FindState CompilerM

private partial def disqualify (f : FVarId) : FindM Unit := do
  let some info := (← get).cands[f]? | return
  modify fun s => { s with cands := s.cands.erase f }
  for d in info.deps do
    disqualify d

private def disqualifyArg (a : Arg .pure) : FindM Unit := do
  match a with
  | .fvar x => disqualify x
  | .erased | .type _ => pure ()

private def disqualifyLetValue (v : LetValue .pure) : FindM Unit := do
  match v with
  | .fvar f args => disqualify f; args.forM disqualifyArg
  | .const _ _ args => args.forM disqualifyArg
  | .proj _ _ x => disqualify x
  | .lit _ | .erased => pure ()

private def addDep (parent child : FVarId) : FindM Unit := do
  modify fun s =>
    match s.cands[parent]? with
    | some info => { s with cands := s.cands.insert parent { info with deps := info.deps.insert child } }
    | none => s

private def markCalled (f : FVarId) : FindM Unit := do
  modify fun s =>
    match s.cands[f]? with
    | some info => { s with cands := s.cands.insert f { info with called := true } }
    | none => s

private partial def codeMentionsVar (target : FVarId) (c : Code .pure) : Bool :=
  match c with
  | .let ld k =>
    let inVal := match ld.value with
      | .fvar f args => f == target || args.any (· == .fvar target)
      | .const _ _ args => args.any (· == .fvar target)
      | .proj _ _ x => x == target
      | .lit _ | .erased => false
    inVal || codeMentionsVar target k
  | .fun fd k | .jp fd k =>
    codeMentionsVar target fd.value || codeMentionsVar target k
  | .cases cs =>
    cs.discr == target || cs.alts.any fun alt => codeMentionsVar target alt.getCode
  | .jmp j args => j == target || args.any (· == .fvar target)
  | .return r => r == target
  | .unreach _ => false

/-- Scan `code` (the continuation of `jp targetJp`) to find the maximal set of local `fun`s
    whose every call either feeds directly into `jmp targetJp #[.fvar r]` or tail-calls into
    another candidate `fun`. -/
private partial def scan (targetJp : FVarId) (targetInTy : Expr) (enclosingFun : Option FVarId)
    (code : Code .pure) : FindM Unit := do
  match code with
  | .fun fd k =>
    let mut eligible := false
    if !codeMentionsVar targetJp fd.value then
      let retTy ← fd.value.inferType
      if retTy == targetInTy then
        match enclosingFun with
        | none => eligible := true
        | some parent =>
          if (← get).cands.contains parent then
            eligible := true
    if eligible then
      modify fun s => { s with cands := s.cands.insert fd.fvarId { arity := fd.params.size } }
      if let some parent := enclosingFun then
        addDep parent fd.fvarId
      scan targetJp targetInTy (some fd.fvarId) fd.value
    else
      -- Inside a non-candidate `fun`, any mention of a candidate disqualifies it.
      scanDisqualify fd.value
    scan targetJp targetInTy enclosingFun k
  | .jp jd k =>
    scan targetJp targetInTy enclosingFun jd.value
    scan targetJp targetInTy enclosingFun k
  | .let ld k =>
    match ld.value, k with
    | .fvar f args, .jmp j #[.fvar r] =>
      if j == targetJp && r == ld.fvarId && enclosingFun.isNone then
        if let some info := (← get).cands[f]? then
          if args.size == info.arity then
            markCalled f
            args.forM disqualifyArg
            return
      disqualifyLetValue ld.value
      scan targetJp targetInTy enclosingFun k
    | .fvar f args, .return r =>
      if r == ld.fvarId then
        if let some g := enclosingFun then
          if (← get).cands.contains g then
            if let some info := (← get).cands[f]? then
              if args.size == info.arity then
                markCalled f
                addDep g f
                args.forM disqualifyArg
                return
      disqualifyLetValue ld.value
      scan targetJp targetInTy enclosingFun k
    | _, _ =>
      disqualifyLetValue ld.value
      scan targetJp targetInTy enclosingFun k
  | .cases cs =>
    disqualify cs.discr
    for alt in cs.alts do
      scan targetJp targetInTy enclosingFun alt.getCode
  | .jmp _ args =>
    args.forM disqualifyArg
  | .return r =>
    disqualify r
  | .unreach _ => pure ()
where
  scanDisqualify (c : Code .pure) : FindM Unit := do
    match c with
    | .let ld k => disqualifyLetValue ld.value; scanDisqualify k
    | .fun fd k | .jp fd k => scanDisqualify fd.value; scanDisqualify k
    | .cases cs => disqualify cs.discr; cs.alts.forM fun alt => scanDisqualify alt.getCode
    | .jmp _ args => args.forM disqualifyArg
    | .return r => disqualify r
    | .unreach _ => pure ()

/-- Rewrite the body of a fused `fun` (now a `jp`) so its returns jump to `targetJp` (or to
    another fused `jp` in `fused`). -/
private partial def rewriteFusedBody (targetJp : FVarId) (targetOutTy : Expr)
    (fused : FVarIdSet) (code : Code .pure) : CompilerM (Code .pure) := do
  match code with
  | .let ld (.return r) =>
    if r == ld.fvarId then
      if let .fvar g args := ld.value then
        if fused.contains g then
          eraseLetDecl ld
          return .jmp g args
    let k ← rewriteFusedBody targetJp targetOutTy fused (.return r)
    return code.updateLet! ld k
  | .let ld k =>
    let k ← rewriteFusedBody targetJp targetOutTy fused k
    return code.updateLet! ld k
  | .fun fd k =>
    if fused.contains fd.fvarId then
      let bodyNew ← rewriteFusedBody targetJp targetOutTy fused fd.value
      let typeNew ← mkForallParams fd.params targetOutTy
      let fdNew ← fd.update typeNew fd.params bodyNew
      let kNew ← rewriteFusedBody targetJp targetOutTy fused k
      return .jp fdNew kNew
    else
      let kNew ← rewriteFusedBody targetJp targetOutTy fused k
      return code.updateFun! fd kNew
  | .jp jd k =>
    let bodyNew ← rewriteFusedBody targetJp targetOutTy fused jd.value
    let typeNew ← mkForallParams jd.params targetOutTy
    let jdNew ← jd.update typeNew jd.params bodyNew
    let kNew ← rewriteFusedBody targetJp targetOutTy fused k
    return code.updateFun! jdNew kNew
  | .cases cs =>
    let altsNew ← cs.alts.mapMonoM fun alt =>
      return alt.updateCode (← rewriteFusedBody targetJp targetOutTy fused alt.getCode)
    return code.updateCases! targetOutTy cs.discr altsNew
  | .return r =>
    return .jmp targetJp #[.fvar r]
  | .jmp .. => return code
  | .unreach _ => return .unreach targetOutTy

/-- Rewrite the continuation `k` of `jp targetJp`, converting every `fun` in `fused` into a `jp`
    and rewriting `let r := f args; jmp targetJp #[.fvar r]` into `jmp f args`. -/
private partial def rewriteOuter (targetJp : FVarId) (targetOutTy : Expr)
    (fused : FVarIdSet) (code : Code .pure) : CompilerM (Code .pure) := do
  match code with
  | .fun fd k =>
    if fused.contains fd.fvarId then
      let bodyNew ← rewriteFusedBody targetJp targetOutTy fused fd.value
      let typeNew ← mkForallParams fd.params targetOutTy
      let fdNew ← fd.update typeNew fd.params bodyNew
      let kNew ← rewriteOuter targetJp targetOutTy fused k
      return .jp fdNew kNew
    else
      let kNew ← rewriteOuter targetJp targetOutTy fused k
      return code.updateFun! fd kNew
  | .jp jd k =>
    let bodyNew ← rewriteOuter targetJp targetOutTy fused jd.value
    let jdNew ← jd.update' jd.type bodyNew
    let kNew ← rewriteOuter targetJp targetOutTy fused k
    return code.updateFun! jdNew kNew
  | .let ld (.jmp j #[.fvar r]) =>
    if j == targetJp && r == ld.fvarId then
      if let .fvar f args := ld.value then
        if fused.contains f then
          eraseLetDecl ld
          return .jmp f args
    return code
  | .let ld k =>
    let kNew ← rewriteOuter targetJp targetOutTy fused k
    return code.updateLet! ld kNew
  | .cases cs =>
    let altsNew ← cs.alts.mapMonoM fun alt =>
      return alt.updateCode (← rewriteOuter targetJp targetOutTy fused alt.getCode)
    return code.updateAlts! altsNew
  | .jmp .. | .return .. | .unreach .. => return code

partial def visitCode (code : Code .pure) : StateRefT Bool CompilerM (Code .pure) := do
  match code with
  | .jp jd k =>
    let bodyNew ← visitCode jd.value
    let jd ← jd.update' jd.type bodyNew
    let mut kNew ← visitCode k
    if jd.params.size == 1 then
      let targetInTy := jd.params[0]!.type
      let (_, st) ← (scan jd.fvarId targetInTy none kNew).run {}
      let mut fused : FVarIdSet := {}
      for (f, info) in st.cands do
        if info.called then
          fused := fused.insert f
      if !fused.isEmpty then
        let targetOutTy ← jd.value.inferType
        kNew ← rewriteOuter jd.fvarId targetOutTy fused kNew
        set true
    return code.updateFun! jd kNew
  | .fun fd k =>
    let bodyNew ← visitCode fd.value
    let fd ← fd.update' fd.type bodyNew
    let kNew ← visitCode k
    return code.updateFun! fd kNew
  | .let ld k =>
    return code.updateLet! ld (← visitCode k)
  | .cases cs =>
    let altsNew ← cs.alts.mapMonoM fun alt => return alt.updateCode (← visitCode alt.getCode)
    return code.updateAlts! altsNew
  | .jmp .. | .return .. | .unreach .. => return code

def runOnDecl (decl : Decl .pure) : CompilerM (Decl .pure × Bool) := do
  let .code code := decl.value | return (decl, false)
  let (codeNew, changed) ← (visitCode code).run false
  if changed then
    return ({ decl with value := .code codeNew }, true)
  else
    return (decl, false)

end FuseJp

/-!
# Stage B: Self-Tail-Recursive `Prod` Accumulator Scalarization (`scalarizeLoopParams`)

After Stage A + `simp`, idiomatic `while` and `for _ in [:N]` loops lower to self-tail-recursive
functions `loop (inv...) (acc : Prod T_0 (Prod T_1 ...)) (state)` where `acc` is a nested `Prod`
carrying all `let mut` variables (and optional early-`return` `Option` slot).

Stage B flattens `acc` into `k` direct parameters `(a_0 : T_0) ... (a_{k-1} : T_{k-1})` in a
helper `loop._scalar`, replacing `loop` with an `@[inline]` wrapper that unpacks `acc` and calls
`loop._scalar`. Every `cases` on `acc` (and any `jp` carrying a `Prod` accumulator) is eliminated,
every recursive call passes the unboxed scalar leaves directly, and `Prod.mk` is only materialized
at loop exit (where `StackAlloc` / `EmitC` return-SROA can eliminate it too).
-/

namespace ParamSroa

def maxProdLeaves : Nat := 32

inductive ProdTree where
  | leaf (ty : Expr)
  | prod (fst snd : ProdTree)
  deriving Inhabited, BEq

partial def ProdTree.numLeaves : ProdTree → Nat
  | .leaf _ => 1
  | .prod a b => a.numLeaves + b.numLeaves

partial def ProdTree.leafTypes (t : ProdTree) (acc : Array Expr := #[]) : Array Expr :=
  match t with
  | .leaf ty => acc.push ty
  | .prod a b => b.leafTypes (a.leafTypes acc)

partial def ProdTree.toMonoExpr : ProdTree → Expr
  | .leaf ty => ty
  | .prod a b => mkApp2 (mkConst ``Prod) a.toMonoExpr b.toMonoExpr

/-- Return `true` iff `ty` is a fixed-width unboxed scalar type in mono LCNF. -/
def isScalarMonoType (ty : Expr) : Bool :=
  match ty with
  | .const name _ =>
    name == ``UInt8 || name == ``UInt16 || name == ``UInt32 || name == ``UInt64 ||
    name == ``USize || name == ``Bool || name == ``Float || name == ``Float32
  | _ => false

/-- Return `true` iff `ty` is a scalar or nested `Prod` of scalars (up to 8 leaves). -/
partial def isScalarProdMonoType (ty : Expr) : Bool :=
  let (ok, n) := go ty (true, 0)
  ok && n >= 1 && n <= 8
where
  go (e : Expr) (st : Bool × Nat) : Bool × Nat :=
    if !st.1 || st.2 > 8 then (false, st.2) else
    match e with
    | .app (.app (.const ``Prod _) a) b => go b (go a st)
    | _ => if isScalarMonoType e then (true, st.2 + 1) else (false, st.2)

/-- Extract `T` if `ty` is `Option T` where `T` is an integer/bool scalar or nested `Prod`
    of integer/bool scalars (so a zero/false default is trivially constructible in mono LCNF). -/
def isIntOrBoolScalarMonoType (ty : Expr) : Bool :=
  match ty with
  | .const name _ =>
    name == ``UInt8 || name == ``UInt16 || name == ``UInt32 || name == ``UInt64 ||
    name == ``USize || name == ``Bool
  | _ => false

partial def isIntOrBoolScalarProdMonoType (ty : Expr) : Bool :=
  let (ok, n) := go ty (true, 0)
  ok && n >= 1 && n <= 8
where
  go (e : Expr) (st : Bool × Nat) : Bool × Nat :=
    if !st.1 || st.2 > 8 then (false, st.2) else
    match e with
    | .app (.app (.const ``Prod _) a) b => go b (go a st)
    | _ => if isIntOrBoolScalarMonoType e then (true, st.2 + 1) else (false, st.2)

def optionScalarInner? (ty : Expr) : Option Expr :=
  match ty with
  | .app (.const ``Option _) inner =>
    if isIntOrBoolScalarProdMonoType inner then some inner else none
  | _ => none

/-- Return `true` iff `t` contains at least one fixed-width scalar leaf or an `Option` of
    a scalar/scalar-`Prod` (early-return loop slot). Prevents scalarizing pure-heap `Prod`
    accumulators like `Prod Nat (Array UInt8)`. -/
partial def ProdTree.hasScalarOrOptionLeaf : ProdTree → Bool
  | .leaf ty => isScalarMonoType ty || (optionScalarInner? ty).isSome
  | .prod a b => a.hasScalarOrOptionLeaf || b.hasScalarOrOptionLeaf

/-- Recognize a nested `Prod` type with `2 .. maxProdLeaves` leaves in mono LCNF
    containing at least one scalar or scalar-`Option` leaf. -/
partial def ProdTree.ofMonoType? (ty : Expr) : Option ProdTree :=
  let t := go ty
  let n := t.numLeaves
  if n >= 2 && n <= maxProdLeaves && t.hasScalarOrOptionLeaf then some t else none
where
  go (e : Expr) : ProdTree :=
    match e with
    | .app (.app (.const ``Prod _) a) b => .prod (go a) (go b)
    | _ => .leaf e

/-- Check that `code` has `>= 1` strict self-tail-call to `selfName` with `arity` args and
    `0` non-tail or under-applied calls to `selfName`. -/
partial def hasStrictSelfTailCallsOnly (selfName : Name) (arity : Nat) (code : Code .pure) : Bool :=
  let (cnt, bad) := go code (0, false)
  cnt > 0 && !bad
where
  go (c : Code .pure) (st : Nat × Bool) : Nat × Bool :=
    if st.2 then st else
    match c with
    | .let ld k =>
      match ld.value with
      | .const fn _ args =>
        if fn == selfName then
          match k with
          | .return r =>
            if r == ld.fvarId && args.size == arity then (st.1 + 1, false)
            else (st.1, true)
          | _ => (st.1, true)
        else
          go k st
      | _ => go k st
    | .fun fd k | .jp fd k =>
      go k (go fd.value st)
    | .cases cs =>
      cs.alts.foldl (init := st) fun acc alt => go alt.getCode acc
    | .jmp .. | .return .. | .unreach .. => st

/-- Pre-analysis state: tracks which `FVarId`s have a known `ProdTree` decomposition and which
    `jp` parameters can be flattened along with the loop accumulator. -/
structure AnalyzeState where
  knownProd : Std.HashMap FVarId ProdTree := {}
  /-- For each `jp`, maps param index `j` to its `ProdTree` if every `jmp` passes a known `ProdTree`. -/
  jpScalars : Std.HashMap FVarId (Std.HashMap Nat ProdTree) := {}
  ok : Bool := true

private partial def collectJmpArgs (targetJp : FVarId) (c : Code .pure)
    (acc : Array (Array (Arg .pure))) : Array (Array (Arg .pure)) :=
  match c with
  | .jmp j args => if j == targetJp then acc.push args else acc
  | .let _ k => collectJmpArgs targetJp k acc
  | .fun fd k => collectJmpArgs targetJp k (collectJmpArgs targetJp fd.value acc)
  | .jp jd k =>
    if jd.fvarId == targetJp then collectJmpArgs targetJp k acc
    else collectJmpArgs targetJp k (collectJmpArgs targetJp jd.value acc)
  | .cases cs => cs.alts.foldl (init := acc) fun a alt => collectJmpArgs targetJp alt.getCode a
  | .return .. | .unreach .. => acc

/-- Analyze `code` to verify that every recursive tail call to `selfName` passes a statically
    known `ProdTree` for parameter `accIdx`, and discover any `jp` parameters that carry `ProdTree`s
    into those recursive calls. -/
private partial def analyzeFlow (selfName : Name) (accIdx : Nat) (rootTree : ProdTree)
    (c : Code .pure) (st : AnalyzeState) : AnalyzeState :=
  if !st.ok then st else
  match c with
  | .let ld k =>
    match ld.value with
    | .const fn _ args =>
      if fn == selfName then
        let argOk := match args[accIdx]? with
          | some (.fvar v) => st.knownProd[v]? == some rootTree
          | _ => false
        { st with ok := argOk }
      else if fn == ``Prod.mk && args.size == 4 then
        let (ft, stTy) := match ld.type with
          | .app (.app (.const ``Prod _) a) b => (a, b)
          | _ => (Expr.const ``lcAny [], Expr.const ``lcAny [])
        let t0 := match args[2]! with
          | .fvar x => st.knownProd[x]?.getD (.leaf ft)
          | _ => .leaf ft
        let t1 := match args[3]! with
          | .fvar x => st.knownProd[x]?.getD (.leaf stTy)
          | _ => .leaf stTy
        analyzeFlow selfName accIdx rootTree k { st with knownProd := st.knownProd.insert ld.fvarId (.prod t0 t1) }
      else
        analyzeFlow selfName accIdx rootTree k st
    | _ => analyzeFlow selfName accIdx rootTree k st
  | .cases cs =>
    match cs.alts with
    | #[.alt ctorName params body] =>
      if ctorName == ``Prod.mk && params.size == 2 then
        if let some (.prod ft stTree) := st.knownProd[cs.discr]? then
          let kp := st.knownProd.insert params[0]!.fvarId ft |>.insert params[1]!.fvarId stTree
          analyzeFlow selfName accIdx rootTree body { st with knownProd := kp }
        else
          let discrTree : ProdTree := .prod (.leaf params[0]!.type) (.leaf params[1]!.type)
          let kp := st.knownProd.insert cs.discr discrTree
          let stBody := analyzeFlow selfName accIdx rootTree body { st with knownProd := kp }
          { stBody with knownProd := stBody.knownProd.erase cs.discr }
      else
        analyzeFlow selfName accIdx rootTree body st
    | _ =>
      cs.alts.foldl (init := st) fun acc alt => analyzeFlow selfName accIdx rootTree alt.getCode acc
  | .jp jd k =>
    -- First analyze `k` so all `let Prod.mk` before `jmp jd` are in `st.knownProd`!
    -- Note: `k` may jump to `jd`; we check which params of `jd` receive a known `ProdTree` at EVERY `jmp jd`.
    let stK := analyzeFlow selfName accIdx rootTree k st
    if !stK.ok then stK else
    let jumps := collectJmpArgs jd.fvarId k #[]
    let (jpMap, kpBody) := Id.run do
      let mut jpMap : Std.HashMap Nat ProdTree := {}
      let mut kpBody := stK.knownProd
      if !jumps.isEmpty then
        for h : j in 0...jd.params.size do
          let jpParam := jd.params[j]
          if let some pTree := ProdTree.ofMonoType? jpParam.type then
            let allKnown := jumps.all fun jargs =>
              match jargs[j]? with
              | some (.fvar v) => stK.knownProd[v]? == some pTree
              | _ => false
            if allKnown then
              jpMap := jpMap.insert j pTree
              kpBody := kpBody.insert jpParam.fvarId pTree
      return (jpMap, kpBody)
    let stJ := if jpMap.isEmpty then stK else { stK with jpScalars := stK.jpScalars.insert jd.fvarId jpMap }
    analyzeFlow selfName accIdx rootTree jd.value { stJ with knownProd := kpBody }
  | .fun fd k =>
    let st1 := analyzeFlow selfName accIdx rootTree fd.value st
    analyzeFlow selfName accIdx rootTree k st1
  | .jmp .. | .return .. | .unreach .. => st

/-- Virtual representation of a decomposed `Prod` value during rewriting. -/
inductive ProdVal where
  | leaf (ty : Expr) (arg : Arg .pure)
  | node (fst snd : ProdVal)
  deriving Inhabited

partial def ProdVal.flattenArgs (v : ProdVal) (acc : Array (Arg .pure) := #[]) : Array (Arg .pure) :=
  match v with
  | .leaf _ a => acc.push a
  | .node f s => s.flattenArgs (f.flattenArgs acc)

partial def ProdVal.toMonoType : ProdVal → Expr
  | .leaf ty _ => ty
  | .node f s => mkApp2 (mkConst ``Prod) f.toMonoType s.toMonoType

/-- Build a `ProdVal` matching `tree` from a slice of leaf `Param`s starting at `offset`. -/
partial def mkProdValFromParams (tree : ProdTree) (params : Array (Param .pure)) (offset : Nat) :
    ProdVal × Nat :=
  match tree with
  | .leaf ty => (.leaf ty (.fvar params[offset]!.fvarId), offset + 1)
  | .prod a b =>
    let (va, off1) := mkProdValFromParams a params offset
    let (vb, off2) := mkProdValFromParams b params off1
    (.node va vb, off2)

structure RewriteCtx where
  selfName : Name
  auxName : Name
  accIdx : Nat
  jpScalars : Std.HashMap FVarId (Std.HashMap Nat ProdTree)
  /-- Virtual `Prod` values currently in scope (mapped by original `FVarId`). -/
  prodVals : Std.HashMap FVarId ProdVal := {}
  /-- Substituted `FVarId`s (old -> new `Arg`). -/
  subst : Std.HashMap FVarId (Arg .pure) := {}
  /-- Remapped `jp` FVarIds (old -> new). -/
  jpMap : Std.HashMap FVarId FVarId := {}

abbrev RewriteM := ReaderT RewriteCtx CompilerM

private def remapFVar (x : FVarId) : RewriteM (Arg .pure) := do
  match (← read).subst[x]? with
  | some a => return a
  | none => return .fvar x

private def remapArg (a : Arg .pure) : RewriteM (Arg .pure) := do
  match a with
  | .fvar x => remapFVar x
  | .erased | .type _ => return a

/-- Materialize a virtual `ProdVal` into a chain of `let _p := Prod.mk ◾ ◾ a b` bindings,
    returning `(finalArg, wrapperFn)` where `wrapperFn k` prepends the `let` bindings before `k`. -/
private partial def materializeProdVal (pv : ProdVal) :
    CompilerM (Arg .pure × (Code .pure → Code .pure)) := do
  match pv with
  | .leaf _ a => return (a, id)
  | .node f s =>
    let (fa, wf) ← materializeProdVal f
    let (sa, ws) ← materializeProdVal s
    let ty := pv.toMonoType
    let ld ← mkLetDecl (← mkFreshBinderName `_p) ty (.const ``Prod.mk [] #[.erased, .erased, fa, sa])
    return (.fvar ld.fvarId, fun k => wf (ws (.let ld k)))

/-- Materialize an `Arg` if it refers to a virtual `.node` in `prodVals`, otherwise remap it. -/
private def materializeArg (a : Arg .pure) :
    RewriteM (Arg .pure × (Code .pure → Code .pure)) := do
  match a with
  | .fvar x =>
    if let some pv := (← read).prodVals[x]? then
      materializeProdVal pv
    else
      return (← remapFVar x, id)
  | .erased | .type _ => return (a, id)

private def materializeFVar (x : FVarId) :
    RewriteM (FVarId × (Code .pure → Code .pure)) := do
  let (a, w) ← materializeArg (.fvar x)
  match a with
  | .fvar y => return (y, w)
  | _ =>
    let ld ← mkLetDeclErased
    return (ld.fvarId, fun k => w (.let ld k))

private def materializeArgs (args : Array (Arg .pure)) :
    RewriteM (Array (Arg .pure) × (Code .pure → Code .pure)) := do
  let mut out := Array.emptyWithCapacity args.size
  let mut wrap : Code .pure → Code .pure := id
  for a in args do
    let (a', w) ← materializeArg a
    out := out.push a'
    wrap := fun k => wrap (w k)
  return (out, wrap)

private def argToProdVal (a : Arg .pure) (fallbackTy : Expr) : RewriteM ProdVal := do
  match a with
  | .fvar x =>
    if let some pv := (← read).prodVals[x]? then
      return pv
    else
      let a' ← remapFVar x
      let ty ← match a' with
        | .fvar y => getType y
        | _ => pure fallbackTy
      return .leaf ty a'
  | _ => return .leaf fallbackTy a

private def freshParam (p : Param .pure) : CompilerM (Param .pure) :=
  mkParam p.binderName p.type p.borrow

private partial def rewriteCode (code : Code .pure) : RewriteM (Code .pure) := do
  match code with
  | .let ld k =>
    match ld.value with
    | .const fn us args =>
      let ctx ← read
      if fn == ctx.selfName then
        -- Recursive self-tail-call! Expand `args[ctx.accIdx]` into its flat leaf arguments.
        let mut expandedArgs : Array (Arg .pure) := #[]
        let mut wrap : Code .pure → Code .pure := id
        for h : i in 0...args.size do
          if i == ctx.accIdx then
            match args[i] with
            | .fvar v =>
              let some pv := ctx.prodVals[v]?
                | throwError "ScalarizeLoops internal error: missing ProdVal for recursive arg"
              expandedArgs := pv.flattenArgs expandedArgs
            | _ => throwError "ScalarizeLoops internal error: non-fvar recursive arg"
          else
            let (a', w) ← materializeArg args[i]
            expandedArgs := expandedArgs.push a'
            wrap := fun c => wrap (w c)
        let ldNew ← mkLetDecl (← mkFreshBinderName `_x) ld.type (.const ctx.auxName [] expandedArgs)
        let kNew ← withReader (fun c => { c with subst := c.subst.insert ld.fvarId (.fvar ldNew.fvarId) }) do
          rewriteCode k
        return wrap (.let ldNew kNew)
      else if fn == ``Prod.mk && args.size == 4 then
        -- Record as virtual `ProdVal`; materialize lazily only if needed at an exit or opaque use.
        let (ft, st) := match ld.type with
          | .app (.app (.const ``Prod _) a) b => (a, b)
          | _ => (Expr.const ``lcAny [], Expr.const ``lcAny [])
        let fv ← argToProdVal args[2]! ft
        let sv ← argToProdVal args[3]! st
        withReader (fun c => { c with prodVals := c.prodVals.insert ld.fvarId (.node fv sv) }) do
          rewriteCode k
      else
        let (args', wrap) ← materializeArgs args
        let ldNew ← mkLetDecl (← mkFreshBinderName `_x) ld.type (.const fn us args')
        let kNew ← withReader (fun c => { c with subst := c.subst.insert ld.fvarId (.fvar ldNew.fvarId) }) do
          rewriteCode k
        return wrap (.let ldNew kNew)
    | .fvar f args =>
      let (f', wf) ← materializeFVar f
      let (args', wa) ← materializeArgs args
      let ldNew ← mkLetDecl (← mkFreshBinderName `_x) ld.type (.fvar f' args')
      let kNew ← withReader (fun c => { c with subst := c.subst.insert ld.fvarId (.fvar ldNew.fvarId) }) do
        rewriteCode k
      return wf (wa (.let ldNew kNew))
    | .proj typeName idx x =>
      let (x', wx) ← materializeFVar x
      let ldNew ← mkLetDecl (← mkFreshBinderName `_x) ld.type (.proj typeName idx x')
      let kNew ← withReader (fun c => { c with subst := c.subst.insert ld.fvarId (.fvar ldNew.fvarId) }) do
        rewriteCode k
      return wx (.let ldNew kNew)
    | .lit _ | .erased =>
      let ldNew ← mkLetDecl (← mkFreshBinderName `_x) ld.type ld.value
      let kNew ← withReader (fun c => { c with subst := c.subst.insert ld.fvarId (.fvar ldNew.fvarId) }) do
        rewriteCode k
      return .let ldNew kNew
  | .cases cs =>
    let ctx ← read
    if let #[.alt ctorName params body] := cs.alts then
      if ctorName == ``Prod.mk && params.size == 2 then
        if let some (.node fv sv) := ctx.prodVals[cs.discr]? then
          let p0 := params[0]!.fvarId
          let p1 := params[1]!.fvarId
          let prodVals' := ctx.prodVals.insert p0 fv |>.insert p1 sv
          let subst' := match fv with
            | .leaf _ a => ctx.subst.insert p0 a
            | .node .. => ctx.subst
          let subst' := match sv with
            | .leaf _ a => subst'.insert p1 a
            | .node .. => subst'
          return ← withReader (fun c => { c with prodVals := prodVals', subst := subst' }) do
            rewriteCode body
    let (discr', w) ← materializeFVar cs.discr
    let altsNew : Array (Alt .pure) ← cs.alts.mapM fun alt => do
      match alt with
      | .default body => return Alt.default (← rewriteCode body)
      | .alt ctorName params body =>
        let mut paramsNew := Array.emptyWithCapacity params.size
        let mut subst' := (← read).subst
        for p in params do
          let pNew ← freshParam p
          paramsNew := paramsNew.push pNew
          subst' := subst'.insert p.fvarId (.fvar pNew.fvarId)
        let mut prodVals' := (← read).prodVals
        if ctorName == ``Prod.mk && paramsNew.size == 2 && !prodVals'.contains cs.discr then
          let pvDiscr : ProdVal := .node
            (.leaf paramsNew[0]!.type (.fvar paramsNew[0]!.fvarId))
            (.leaf paramsNew[1]!.type (.fvar paramsNew[1]!.fvarId))
          prodVals' := prodVals'.insert cs.discr pvDiscr
        let bodyNew ← withReader (fun c => { c with subst := subst', prodVals := prodVals' }) (rewriteCode body)
        return Alt.alt ctorName paramsNew bodyNew
    return w (.cases (Cases.mk cs.typeName cs.resultType discr' altsNew))
  | .jp jd k =>
    let ctx ← read
    let scalarMap := ctx.jpScalars[jd.fvarId]?.getD {}
    let mut paramsNew : Array (Param .pure) := #[]
    let mut prodValsBody := ctx.prodVals
    let mut substBody := ctx.subst
    for h : j in 0...jd.params.size do
      let p := jd.params[j]
      if let some pTree := scalarMap[j]? then
        let leafTys := pTree.leafTypes
        let mut leafPs := Array.emptyWithCapacity leafTys.size
        for h2 : li in 0...leafTys.size do
          let lp ← mkParam (p.binderName.appendIndexAfter li) leafTys[li] false
          leafPs := leafPs.push lp
          paramsNew := paramsNew.push lp
        let (pv, _) := mkProdValFromParams pTree leafPs 0
        prodValsBody := prodValsBody.insert p.fvarId pv
      else
        let pNew ← freshParam p
        paramsNew := paramsNew.push pNew
        substBody := substBody.insert p.fvarId (.fvar pNew.fvarId)
    let bodyNew ← withReader (fun c => { c with prodVals := prodValsBody, subst := substBody }) do
      rewriteCode jd.value
    let bodyTy ← bodyNew.inferType
    let jpType ← mkForallParams paramsNew bodyTy
    let jdNew ← mkFunDecl jd.binderName jpType paramsNew bodyNew
    let kNew ← withReader (fun c => { c with jpMap := c.jpMap.insert jd.fvarId jdNew.fvarId }) do
      rewriteCode k
    return .jp jdNew kNew
  | .fun fd k =>
    let mut paramsNew := Array.emptyWithCapacity fd.params.size
    let mut substBody := (← read).subst
    for p in fd.params do
      let pNew ← freshParam p
      paramsNew := paramsNew.push pNew
      substBody := substBody.insert p.fvarId (.fvar pNew.fvarId)
    let bodyNew ← withReader (fun c => { c with subst := substBody }) (rewriteCode fd.value)
    let bodyTy ← bodyNew.inferType
    let fType ← mkForallParams paramsNew bodyTy
    let fdNew ← mkFunDecl fd.binderName fType paramsNew bodyNew
    let kNew ← withReader (fun c => { c with subst := c.subst.insert fd.fvarId (.fvar fdNew.fvarId) }) do
      rewriteCode k
    return .fun fdNew kNew
  | .jmp j args =>
    let ctx ← read
    let jNew := ctx.jpMap[j]?.getD j
    let scalarMap := ctx.jpScalars[j]?.getD {}
    let mut argsNew : Array (Arg .pure) := #[]
    let mut wrap : Code .pure → Code .pure := id
    for h : i in 0...args.size do
      if scalarMap.contains i then
        match args[i] with
        | .fvar v =>
          let some pv := ctx.prodVals[v]?
            | throwError "ScalarizeLoops internal error: missing ProdVal for jmp arg"
          argsNew := pv.flattenArgs argsNew
        | _ => throwError "ScalarizeLoops internal error: non-fvar jmp arg"
      else
        let (a', w) ← materializeArg args[i]
        argsNew := argsNew.push a'
        wrap := fun c => wrap (w c)
    return wrap (.jmp jNew argsNew)
  | .return r =>
    let (r', w) ← materializeFVar r
    return w (.return r')
  | .unreach ty => return .unreach ty

/-- Build nested `cases` unpacking `var` according to `tree`, passing collected leaf `FVarId`s
    to `cont`. Used for the `@[inline]` wrapper `decl`. -/
private partial def unpackProdTree (tree : ProdTree) (var : FVarId) (resultType : Expr)
    (leaves : Array FVarId) (cont : Array FVarId → CompilerM (Code .pure)) : CompilerM (Code .pure) := do
  match tree with
  | .leaf _ => cont (leaves.push var)
  | .prod a b =>
    let pf ← mkParam `_fst a.toMonoExpr false
    let ps ← mkParam `_snd b.toMonoExpr false
    let body ← unpackProdTree a pf.fvarId resultType leaves fun leaves1 =>
      unpackProdTree b ps.fvarId resultType leaves1 cont
    return .cases (Cases.mk ``Prod resultType var #[.alt ``Prod.mk #[pf, ps] body])

/-- Return `true` iff `code` calls any `._scalar` helper (or a decl that was scalarized to
    `._scalar`, e.g. an unrolled first-iteration `repeatM.erased` wrapper). -/
private partial def codeCallsScalarLoop (scalarizedNames : NameSet) (code : Code .pure) :
    CompilerM Bool := do
  match code with
  | .let ld k =>
    let hit ← match ld.value with
      | .const fn _ _ =>
        if fn matches .str _ "_scalar" || scalarizedNames.contains fn then pure true
        else pure ((← getDecl? (fn ++ `_scalar)).isSome)
      | _ => pure false
    if hit then return true else codeCallsScalarLoop scalarizedNames k
  | .fun fd k | .jp fd k =>
    if ← codeCallsScalarLoop scalarizedNames fd.value then return true
    codeCallsScalarLoop scalarizedNames k
  | .cases cs =>
    for alt in cs.alts do
      if ← codeCallsScalarLoop scalarizedNames alt.getCode then return true
    return false
  | .jmp .. | .return .. | .unreach .. => return false

/-- Return `true` iff `code` destructures `target` via `cases target | Prod.mk ...`. -/
private partial def codeDestructuresProd (target : FVarId) (code : Code .pure) : Bool :=
  match code with
  | .cases cs =>
    if cs.discr == target && cs.alts.size == 1 then
      match cs.alts[0]! with
      | .alt ctorName params _ => ctorName == ``Prod.mk && params.size == 2
      | _ => false
    else
      cs.alts.any fun alt => codeDestructuresProd target alt.getCode
  | .let _ k => codeDestructuresProd target k
  | .fun fd k | .jp fd k => codeDestructuresProd target fd.value || codeDestructuresProd target k
  | .jmp .. | .return .. | .unreach .. => false

private partial def codeCallsSelf (selfName : Name) (code : Code .pure) : Bool :=
  match code with
  | .let ld k =>
    (match ld.value with | .const fn _ _ => fn == selfName | _ => false) || codeCallsSelf selfName k
  | .fun fd k | .jp fd k => codeCallsSelf selfName fd.value || codeCallsSelf selfName k
  | .cases cs => cs.alts.any fun alt => codeCallsSelf selfName alt.getCode
  | .jmp .. | .return .. | .unreach .. => false

private def exprMentionsSecretType (env : Environment) (e : Expr) : Bool :=
  e.getUsedConstants.any (Secret.isSecretType env)

private partial def codeCallsStrictUnique (env : Environment) (code : Code .pure) : CoreM Bool := do
  match code with
  | .let ld k =>
    let hit ← match ld.value with
      | .const fn _ _ =>
        match uniqueSigExt.find? env fn with
        | some sig => Uniqueness.demandsUnique sig
        | none => pure false
      | _ => pure false
    if hit then return true else codeCallsStrictUnique env k
  | .fun fd k | .jp fd k =>
    if ← codeCallsStrictUnique env fd.value then return true
    codeCallsStrictUnique env k
  | .cases cs =>
    for alt in cs.alts do
      if ← codeCallsStrictUnique env alt.getCode then return true
    return false
  | .jmp .. | .return .. | .unreach .. => return false

def runOnDecl (selfTailOnly : Bool) (scalarizedNames : NameSet) (decl : Decl .pure) :
    CompilerM (Array (Decl .pure)) := do
  let .code code := decl.value | return #[decl]
  if decl.params.isEmpty then return #[decl]
  if decl.name matches .str _ "_scalar" then return #[decl]
  -- Preserve `@[secret]` and `@*` contracts (parameter positions are part of their ABI).
  let env ← getEnv
  if Secret.isSecretFn env decl.name || (secretSigExt.find? env decl.name).isSome ||
      exprMentionsSecretType env decl.type then
    return #[decl]
  if let some info := env.find? decl.name then
    if (← Uniqueness.mentionsMarkDeep (markedType env info)) then
      return #[decl]
  if (← Uniqueness.mentionsMarkDeep decl.type) then
    return #[decl]
  let isSelfTail := hasStrictSelfTailCallsOnly decl.name decl.params.size code
  if selfTailOnly then
    unless isSelfTail do return #[decl]
  else
    if isSelfTail || codeCallsSelf decl.name code then return #[decl]
    unless (← codeCallsScalarLoop scalarizedNames code) do return #[decl]
  -- Find first parameter whose type is a nested `Prod` tree and whose recursive calls are all known.
  let mut found? : Option (Nat × ProdTree × Std.HashMap FVarId (Std.HashMap Nat ProdTree)) := none
  let mut callsStrictUnique? : Option Bool := none
  for h : accIdx in 0...decl.params.size do
    let p := decl.params[accIdx]
    if let some rootTree := ProdTree.ofMonoType? p.type then
      let hasObjLeaf := rootTree.leafTypes.any fun ty =>
        !isScalarMonoType ty && (optionScalarInner? ty).isNone
      if hasObjLeaf then
        if exprMentionsSecretType env p.type then
          continue
        let callsUniq ← match callsStrictUnique? with
          | some b => pure b
          | none =>
            let b ← codeCallsStrictUnique env code
            callsStrictUnique? := some b
            pure b
        if callsUniq then
          continue
      if isSelfTail then
        let initSt : AnalyzeState := { knownProd := ({} : Std.HashMap FVarId ProdTree).insert p.fvarId rootTree }
        let st := analyzeFlow decl.name accIdx rootTree code initSt
        if st.ok then
          found? := some (accIdx, rootTree, st.jpScalars)
          break
      else if codeDestructuresProd p.fvarId code then
        let initSt : AnalyzeState := { knownProd := ({} : Std.HashMap FVarId ProdTree).insert p.fvarId rootTree }
        let st := analyzeFlow decl.name accIdx rootTree code initSt
        found? := some (accIdx, rootTree, st.jpScalars)
        break
  let some (accIdx, rootTree, jpScalars) := found? | return #[decl]
  let auxName := decl.name ++ `_scalar
  if (← getDecl? auxName).isSome then return #[decl]
  trace[Compiler.scalarizeLoops] "scalarizing {decl.name} param #{accIdx} ({rootTree.numLeaves} leaves, selfTail={isSelfTail}) -> {auxName}"
  -- Build `auxDecl` with flattened leaf parameters.
  let mut auxParams : Array (Param .pure) := #[]
  let mut substInit : Std.HashMap FVarId (Arg .pure) := {}
  let mut prodValsInit : Std.HashMap FVarId ProdVal := {}
  for h : i in 0...decl.params.size do
    let p := decl.params[i]
    if i == accIdx then
      let leafTys := rootTree.leafTypes
      let mut leafPs := Array.emptyWithCapacity leafTys.size
      for h2 : li in 0...leafTys.size do
        let lp ← mkParam (p.binderName.appendIndexAfter li) leafTys[li] false
        leafPs := leafPs.push lp
        auxParams := auxParams.push lp
      let (pv, _) := mkProdValFromParams rootTree leafPs 0
      prodValsInit := prodValsInit.insert p.fvarId pv
    else
      let pNew ← freshParam p
      auxParams := auxParams.push pNew
      substInit := substInit.insert p.fvarId (.fvar pNew.fvarId)
  let ctx : RewriteCtx := {
    selfName := decl.name
    auxName
    accIdx
    jpScalars
    prodVals := prodValsInit
    subst := substInit
  }
  let auxBody ← (rewriteCode code).run ctx
  let auxRetTy ← auxBody.inferType
  let auxType ← mkForallParams auxParams auxRetTy
  let auxDecl : Decl .pure := {
    decl with
    name := auxName
    levelParams := []
    type := auxType
    params := auxParams
    value := .code auxBody
    inlineAttr? := none
    recursive := isSelfTail
  }
  auxDecl.saveMono
  -- Build `@[inline]` wrapper `decl` unpacking `params[accIdx]` and calling `auxDecl`.
  let mut wrapParams : Array (Param .pure) := Array.emptyWithCapacity decl.params.size
  for p in decl.params do
    wrapParams := wrapParams.push (← freshParam p)
  let accWrapParam := wrapParams[accIdx]!
  let wrapCode ← unpackProdTree rootTree accWrapParam.fvarId auxRetTy #[] fun leafFVars => do
    let mut callArgs : Array (Arg .pure) := #[]
    for h : i in 0...wrapParams.size do
      if i == accIdx then
        for lf in leafFVars do
          callArgs := callArgs.push (.fvar lf)
      else
        callArgs := callArgs.push (.fvar wrapParams[i].fvarId)
    let callDecl ← mkLetDecl (← mkFreshBinderName `_x) auxRetTy (.const auxName [] callArgs)
    return .let callDecl (.return callDecl.fvarId)
  let wrapType ← mkForallParams wrapParams auxRetTy
  let wrapDecl : Decl .pure := {
    decl with
    params := wrapParams
    type := wrapType
    value := .code wrapCode
    inlineAttr? := some .inline
    recursive := false
  }
  wrapDecl.saveMono
  -- Erase original `decl` params & body from LCtx.
  decl.erase
  return #[auxDecl, wrapDecl]

end ParamSroa

end ScalarizeLoops

def scalarizeLoops : Pass where
  phase := .mono
  phaseOut := .mono
  name := `scalarizeLoops
  run := fun decls => do
    unless compiler.scalarizeLoops.get (← getOptions) do
      return decls
    let mut pass1 : Array (Decl .pure) := Array.emptyWithCapacity decls.size
    let mut scalarizedNames : NameSet := {}
    for decl in decls do
      -- Stage A: fuse `ForInStep`/`Sum` loop-body continuation `fun`s into `jp`s.
      let (decl, fused) ← ScalarizeLoops.FuseJp.runOnDecl decl
      -- If Stage A fused continuations, run `simp` immediately so `ForInStep` collapses
      -- into direct self-tail-calls before Stage B analyzes the loop accumulator.
      let decl ← if fused then decl.simp {} else pure decl
      -- Stage B (pass 1): scalarize self-tail-recursive `Prod` accumulators into flat parameters.
      let scalarized ← ScalarizeLoops.ParamSroa.runOnDecl true scalarizedNames decl
      if scalarized.size > 1 then
        scalarizedNames := scalarizedNames.insert decl.name
      for d in scalarized do
        pass1 := pass1.push d
    -- Stage B (pass 2): scalarize non-recursive first-iteration wrappers (e.g. `repeatM.erased`
    -- entry wrappers) calling a scalarized loop, regardless of declaration order in the SCC.
    let mut out : Array (Decl .pure) := Array.emptyWithCapacity pass1.size
    for decl in pass1 do
      if scalarizedNames.contains decl.name then
        out := out.push decl
      else
        let scalarized ← ScalarizeLoops.ParamSroa.runOnDecl false scalarizedNames decl
        for d in scalarized do
          out := out.push d
    return out

builtin_initialize
  registerTraceClass `Compiler.scalarizeLoops (inherited := true)

end Lean.Compiler.LCNF
