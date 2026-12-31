/-
Copyright (c) 2026 Lean FRO, LLC. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Henrik Böving
-/
module

prelude
public import Lean.Compiler.LCNF.PassManager
import Lean.Compiler.LCNF.PhaseExt
import Lean.Compiler.LCNF.StackAlloc
import Lean.Compiler.LCNF.ToImpureType
import Lean.Compiler.LCNF.Uniqueness.Instrument
import Lean.Compiler.LCNF.Secret.Basic
import Init.While

/-!
This pass expands pairs of reset-reuse instructions into explicit hot and cold paths. We do this on
the LCNF level rather than letting the backend do it because we can apply domain specific
optimizations at this point in time.

Whenever we encounter a `let token := reset nfields orig; k`, we create code of the shape (not
showing reference counting instructions):
```
jp resetjp token isShared :=
  k
cases isShared orig with
  | false -> jmp resetjp orig true
  | true -> jmp resetjp box(0) false
```
Then within the join point body `k` we turn `dec` instructions on `token` into `del` and expand
`let final := reuse token arg; k'` into another join point:
```
jp reusejp final :=
  k'
cases isShared with
  | false -> jmp reusejp token
  | true ->
    let x := alloc args
    jmp reusejp x
```

In addition to this we perform optimizations specific to the hot path for both the `resetjp` and
`reusejp`. For the former, we will frequently encounter the pattern:
```
let x_0 = proj[0] orig
inc x_0
...
let x_i = proj[i] orig
inc x_i
let token := reset nfields orig
```
On the hot path we do not free `orig`, thus there is no need to increment the reference counts of
the projections because the reference coming from `orig` will keep all of the projections alive
naturally (a form of "dynamic derived borrows" if you wish). On the cold path the reference counts
still have to happen though.

For `resetjp` we frequently encounter the pattern:
```
let final := reuse token args
set final[0] := x0
...
set final[i] := xi
```
On the hot path we know that `token` and `orig` refer to the same value. Thus, if we can detect that
one of the `xi` is of the shape `let xi := proj[i] orig`, we can omit the store on the hot path.
Just like with `reusejp` on the cold path we have to perform all the stores.
-/

namespace Lean.Compiler.LCNF

open ImpureType

abbrev Mask := Array (Option FVarId)

/--
Try to erase `inc` instructions on projections of `targetId` occurring in the tail of `ds`.
Return the updated `ds` and mask containing the `FVarId`s whose `inc` was removed.
-/
partial def eraseProjIncFor (nFields : Nat) (targetId : FVarId) (ds : Array (CodeDecl .impure)) :
    CompilerM (Array (CodeDecl .impure) × Mask) := do
  let mut ds := ds
  let mut keep := #[]
  let mut mask := Array.replicate nFields none
  while ds.size ≥ 2 do
    let d := ds.back!
    match d with
    | .let { value := .sproj .., .. } | .let { value := .uproj .., .. } =>
      ds := ds.pop
      keep := keep.push d
    | .inc z n c p =>
      assert! n > 0 -- 0 incs should not be happening
      let d' := ds[ds.size - 2]!
      let .let { fvarId := w, value := .oproj i x _, .. } := d'
        | break
      if !(w == z && targetId == x) then
        break
      if mask[i]!.isSome then
        /-
        Suppose we encounter a situation like
        ```
        let x.1 := proj[0] y
        inc x.1
        let x.2 := proj[0] y
        inc x.2
        ```
        The `inc x.2` will already have been removed. If we don't perform this check we will also
        remove `inc x.1` and have effectively removed two refcounts while only one was legal.
        -/
        keep := keep.push d
        keep := keep.push d'
        ds := ds.pop.pop
        continue
      /-
      Found
      ```
      let z := proj[i] targetId
      inc z n c
      ```
      We keep `proj`, and `inc` when `n > 1`
      -/
      ds := ds.pop.pop
      mask := mask.set! i (some z)
      keep := keep.push d'
      keep := if n == 1 then keep else keep.push (.inc z (n - 1) c p)
    | _ => break

  return (ds ++ keep.reverse, mask)

def mkIf (discr : FVarId) (discrType : Expr) (resultType : Expr) (t e : Code .impure) :
    CompilerM (Code .impure) := do
  return .cases <| .mk discrType.getAppFn.constName! resultType discr #[
    .ctorAlt { name := ``Bool.false, cidx := 0, size := 0, usize := 0, ssize := 0 } e,
    .ctorAlt { name := ``Bool.true, cidx := 1, size := 0, usize := 0, ssize := 0 } t,
  ]

def remapSets (targetId : FVarId) (sets : Array (CodeDecl .impure)) :
    CompilerM (Array (CodeDecl .impure)) :=
  return sets.map fun
    | .oset fvarId i y => .oset targetId i y
    | .sset fvarId i offset y ty => .sset targetId i offset y ty
    | .uset fvarId i y => .uset targetId i y
    | _ => unreachable!

def isSelfOset (mask : Mask) (fvarId : FVarId) (i : Nat) (y : Arg .impure) : CompilerM Bool := do
  match y with
  | .fvar y =>
    -- Only elide `oset fvarId [i] := y` when `eraseProjIncFor` kept slot `i` live for `y`
    -- (so slot `i` was NOT emptied via `dec unused` and `y` does not hold a separate `inc` ref).
    if mask[i]? != some (some y) then
      return false
    let some value ← findLetValue? (pu := .impure) y | return false
    let .oproj i' fvarId' := value | return false
    return i == i' && fvarId == fvarId'
  | .erased => return false

def isSelfUset (fvarId : FVarId) (i : Nat) (y : FVarId) : CompilerM Bool := do
  let some value ← findLetValue? (pu := .impure) y | return false
  let .uproj i' fvarId' := value | return false
  return i == i' && fvarId == fvarId'

def isSelfSset (fvarId : FVarId) (i : Nat) (offset : Nat) (y : FVarId) :
    CompilerM Bool := do
  let some value ← findLetValue? (pu := .impure) y | return false
  let .sproj i' offset' fvarId' := value | return false
  return i == i' && offset == offset' && fvarId == fvarId'

/--
Partition the set instructions in `sets` into a pair `(selfSets, necessarySets)` where `selfSets`
contain instructions that perform a set with the same value projected from `selfId` and
`necessarySets` all others.
-/
def partitionSelfSets (mask : Mask) (selfId : FVarId) (sets : Array (CodeDecl .impure)) :
    CompilerM (Array (CodeDecl .impure) × Array (CodeDecl .impure)) := do
  let mut necessarySets := #[]
  let mut selfSets := #[]
  for set in sets do
    let isSelfSet :=
      match set with
      | .oset _ i y => isSelfOset mask selfId i y
      | .uset _ i y => isSelfUset selfId i y
      | .sset _ i offset y _ => isSelfSset selfId i offset y
      | _ => unreachable!
    if ← isSelfSet then
      selfSets := selfSets.push set
    else
      necessarySets := necessarySets.push set

  return (selfSets, necessarySets)

def collectSucceedingSets (target : FVarId) (k : Code .impure) :
    CompilerM (Array (CodeDecl .impure) × Code .impure) := do
  let mut sets := #[]
  let mut k := k
  while true do
    match k with
    | .oset (fvarId := fvarId) (k := k') .. | .sset (fvarId := fvarId) (k := k') ..
    | .uset (fvarId := fvarId) (k := k') .. =>
      if target != fvarId then
        break
      sets := sets.push k.toCodeDecl!
      k := k'
    | _ => break
  return (sets, k)

structure UniqueTrack where
  uniqueVars : FVarIdHashSet := {}
  oprojParent : Std.HashMap FVarId FVarId := {}
  oprojChildren : Std.HashMap FVarId (Array FVarId) := {}
  oprojSeen : Std.HashMap (FVarId × Nat) FVarId := {}
  incSeen : FVarIdHashSet := {}
  downgraded : FVarIdHashSet := {}
  pendingHandoff : Std.HashMap FVarId FVarId := {}

/-- Downgrade `x` and all transitively projected `oproj` children, cancelling any pending handoffs. -/
partial def UniqueTrack.downgradeVar (tr : UniqueTrack) (x : FVarId) : UniqueTrack :=
  (go {} tr x).2
where
  go (visited : FVarIdHashSet) (tr : UniqueTrack) (v : FVarId) : FVarIdHashSet × UniqueTrack :=
    if visited.contains v then
      (visited, tr)
    else
      let visited := visited.insert v
      let tr := { tr with
        downgraded := tr.downgraded.insert v
        pendingHandoff := tr.pendingHandoff.erase v }
      match tr.oprojChildren[v]? with
      | none => (visited, tr)
      | some cs => cs.foldl (init := (visited, tr)) fun (vis, acc) c => go vis acc c

def UniqueTrack.downgradeArg (tr : UniqueTrack) : Arg .impure → UniqueTrack
  | .fvar x => tr.downgradeVar x
  | .erased => tr

/-- Return `true` iff `anc` is a strict `oproj` ancestor of `desc`. -/
def isOprojAncestor (oprojParent : Std.HashMap FVarId FVarId) (anc desc : FVarId) : Bool := Id.run do
  let mut cur := desc
  let mut seen : FVarIdHashSet := {}
  while !seen.contains cur do
    seen := seen.insert cur
    match oprojParent[cur]? with
    | some par =>
      if par == anc then return true
      cur := par
    | none => break
  return false

def UniqueTrack.join (a b : UniqueTrack) : UniqueTrack := Id.run do
  let uniqueVars := a.uniqueVars.fold (init := ({} : FVarIdHashSet)) fun acc x =>
    if b.uniqueVars.contains x then acc.insert x else acc
  let oprojParent := b.oprojParent.fold (init := a.oprojParent) (·.insert · ·)
  let oprojChildren := b.oprojChildren.fold (init := a.oprojChildren) fun acc p cs =>
    let prev := acc.getD p #[]
    let merged := cs.foldl (init := prev) fun arr c => if arr.contains c then arr else arr.push c
    acc.insert p merged
  let incSeen := b.incSeen.fold (init := a.incSeen) (·.insert ·)
  let mut downgraded := b.downgraded.fold (init := a.downgraded) (·.insert ·)
  let mut oprojSeen := a.oprojSeen
  for (k, v) in b.oprojSeen do
    match oprojSeen[k]? with
    | some prev =>
      if prev != v then
        downgraded := downgraded.insert prev |>.insert v
    | none =>
      oprojSeen := oprojSeen.insert k v
  let mut pendingHandoff := a.pendingHandoff
  for (child, par) in b.pendingHandoff do
    match pendingHandoff[child]? with
    | some prev =>
      if prev != par then
        downgraded := downgraded.insert child
        pendingHandoff := pendingHandoff.erase child
    | none =>
      pendingHandoff := pendingHandoff.insert child par
  pendingHandoff := downgraded.fold (init := pendingHandoff) (·.erase ·)
  return { uniqueVars, oprojParent, oprojChildren, oprojSeen, incSeen, downgraded, pendingHandoff }

structure UniqueResetScan where
  uniqueResets : FVarIdHashSet := {}
  /-- Variables that hold a cell this function allocated itself and did not let escape. -/
  fresh : FVarIdHashSet := {}
  /-- Unique resets whose target is unique by a `@*` promise, not by construction. -/
  promisedResets : FVarIdHashSet := {}
  jpParams : Std.HashMap FVarId (Array (Param .impure)) := {}
  jpTracks : Std.HashMap FVarId UniqueTrack := {}

/--
Collect `reset` `LetDecl.fvarId`s whose target is statically unique (`own == .unique`) and has not
been downgraded by an `inc`, a non-lending `.fap` call/borrow, a `.pap`/closure/ctor/oset escape,
or a join-point alias (except a single-owner `oproj` handoff whose parent was already dropped).

The second component holds the resets among them that need an exclusivity guard: the target is
unique because a `@*` contract says so, which an `@[extern]`/`@[export]` boundary can get wrong,
and the declaration is not compiled with `compiler.unique.elideExclusive`. A cell this function
allocated itself (`collectNonEscapingFreshCtors`, and what is reused from it) needs none.
-/
partial def collectUniqueResets (decl : Decl .impure) (code : Code .impure)
    (sccNames : NameSet := ({} : NameSet).insert decl.name)
    (isRecScc : Bool := StackAlloc.hasSccCallCycle #[decl]) :
    CompilerM (FVarIdHashSet × FVarIdHashSet) := do
  if isBoxedName decl.name || Uniqueness.compiler.unique.debug.get (← getOptions) ||
      Uniqueness.isFailedDecl (← getEnv) decl.name then
    return ({}, {})
  let nonEscapingFresh ← StackAlloc.collectNonEscapingFreshCtors decl code sccNames isRecScc
  let mut init : UniqueTrack := { uniqueVars := nonEscapingFresh }
  for p in decl.params do
    if p.isUnique then
      init := { init with uniqueVars := init.uniqueVars.insert p.fvarId }
  let (_, scan) ← (visit init code).run { fresh := nonEscapingFresh }
  -- The options in scope are those of the declaration, as in `saveImpure`. Constant-time code
  -- gets no guard: the test is a branch `lean-bincheck` does not allow there, and its cold path
  -- would copy a secret.
  let guarded :=
    if scan.promisedResets.isEmpty || Uniqueness.elideExclusiveRequested (← getOptions) ||
        Secret.isSecretFnOrHelper (← getEnv) decl.name then {} else scan.promisedResets
  return (scan.uniqueResets, guarded)
where
  visit (tr : UniqueTrack) (c : Code .impure) : StateRefT UniqueResetScan CompilerM Unit := do
    match c with
    | .let ld k =>
      let mut tr := tr
      if ld.isUnique && !(ld.value matches .fap _ #[]) then
        tr := { tr with uniqueVars := tr.uniqueVars.insert ld.fvarId }
      match ld.value with
      | .oproj i parent _ =>
        tr := { tr with
          oprojParent := tr.oprojParent.insert ld.fvarId parent
          oprojChildren := tr.oprojChildren.insert parent ((tr.oprojChildren.getD parent #[]).push ld.fvarId) }
        match tr.oprojSeen[(parent, i)]? with
        | some prev =>
          tr := (tr.downgradeVar prev).downgradeVar ld.fvarId
        | none =>
          tr := { tr with oprojSeen := tr.oprojSeen.insert (parent, i) ld.fvarId }
        if !tr.uniqueVars.contains parent || tr.downgraded.contains parent then
          tr := tr.downgradeVar ld.fvarId
      | .fap f args =>
        if f == ``dbgTraceIfShared then
          if let some (Arg.fvar orig) := args[2]? then
            if tr.downgraded.contains orig then
              tr := { tr with downgraded := tr.downgraded.insert ld.fvarId }
            if let some par := tr.pendingHandoff[orig]? then
              tr := { tr with pendingHandoff := tr.pendingHandoff.insert ld.fvarId par }
            tr := { tr with
              downgraded := tr.downgraded.insert orig
              pendingHandoff := tr.pendingHandoff.erase orig }
          else
            for a in args do
              tr := tr.downgradeArg a
        else
          let sig? ← getImpureSignature? f
          for h : i in 0...args.size do
            if let .fvar y := args[i] then
              let borrowed := (sig?.bind (·.params[i]?)).any (·.borrow)
              unless borrowed && (← Uniqueness.lendsAt {} f i) do
                tr := tr.downgradeVar y
      | .reset _ orig =>
        if tr.uniqueVars.contains orig && !tr.downgraded.contains orig && !tr.pendingHandoff.contains orig then
          modify fun s =>
            let s := { s with uniqueResets := s.uniqueResets.insert ld.fvarId }
            if s.fresh.contains orig then { s with fresh := s.fresh.insert ld.fvarId }
            else { s with promisedResets := s.promisedResets.insert ld.fvarId }
          tr := { tr with
            uniqueVars := tr.uniqueVars.insert ld.fvarId
            downgraded := tr.downgraded.insert orig
            pendingHandoff := tr.pendingHandoff.erase orig
            oprojChildren := tr.oprojChildren.erase orig }
        else
          tr := tr.downgradeVar orig
      | .reuse tok _ _ args =>
        if (← get).fresh.contains tok then
          modify fun s => { s with fresh := s.fresh.insert ld.fvarId }
        tr := tr.downgradeVar tok
        for a in args do
          tr := tr.downgradeArg a
      | .ctor _ args | .pap _ args =>
        for a in args do
          tr := tr.downgradeArg a
      | .fvar f args =>
        if args.isEmpty then
          if tr.downgraded.contains f || !tr.uniqueVars.contains f then
            tr := tr.downgradeVar ld.fvarId
          else if let some par := tr.pendingHandoff[f]? then
            tr := { tr with pendingHandoff := tr.pendingHandoff.insert ld.fvarId par }
        tr := tr.downgradeVar f
        for a in args do
          tr := tr.downgradeArg a
      | .box _ y | .unbox y =>
        tr := tr.downgradeVar y
      | .uproj _ _ | .sproj _ _ _ | .lit _ | .erased | .isShared _ =>
        pure ()
      visit tr k
    | .inc x n _ _ k =>
      let tr :=
        if n == 1 && !tr.incSeen.contains x && !tr.downgraded.contains x then
          match tr.oprojParent[x]? with
          | some parent =>
            if tr.uniqueVars.contains parent && !tr.downgraded.contains parent &&
                !tr.pendingHandoff.contains parent then
              { tr with
                incSeen := tr.incSeen.insert x
                pendingHandoff := tr.pendingHandoff.insert x parent }
            else
              { tr with incSeen := tr.incSeen.insert x }.downgradeVar x
          | none =>
            { tr with incSeen := tr.incSeen.insert x }.downgradeVar x
        else
          { tr with incSeen := tr.incSeen.insert x }.downgradeVar x
      visit tr k
    | .dec x n _ _ _ k =>
      let tr :=
        if n == 1 && !tr.downgraded.contains x && !tr.pendingHandoff.contains x then
          let pending := tr.pendingHandoff.fold (init := ({} : Std.HashMap FVarId FVarId)) fun acc child par =>
            if par == x then acc else acc.insert child par
          { tr with
            downgraded := tr.downgraded.insert x
            pendingHandoff := pending.erase x
            oprojChildren := tr.oprojChildren.erase x }
        else
          tr.downgradeVar x
      visit tr k
    | .del x k =>
      let tr :=
        if !tr.downgraded.contains x && !tr.pendingHandoff.contains x then
          let pending := tr.pendingHandoff.fold (init := ({} : Std.HashMap FVarId FVarId)) fun acc child par =>
            if par == x then acc else acc.insert child par
          { tr with
            downgraded := tr.downgraded.insert x
            pendingHandoff := pending.erase x
            oprojChildren := tr.oprojChildren.erase x }
        else
          tr.downgradeVar x
      visit tr k
    | .jp jpDecl k =>
      modify fun s => { s with jpParams := s.jpParams.insert jpDecl.fvarId jpDecl.params }
      visit tr k
      let jpTr? := (← get).jpTracks[jpDecl.fvarId]?
      modify fun s => { s with jpTracks := s.jpTracks.erase jpDecl.fvarId }
      if StackAlloc.codeJumpsTo jpDecl.fvarId jpDecl.value then
        visit {} jpDecl.value
      else if let some jpTr := jpTr? then
        visit jpTr jpDecl.value
    | .jmp jpId args =>
      let mut tr := tr
      let mut counts : Std.HashMap FVarId Nat := {}
      let mut argSet : FVarIdHashSet := {}
      for a in args do
        if let .fvar x := a then
          counts := counts.insert x (counts.getD x 0 + 1)
          argSet := argSet.insert x
      let mut paramUniq : Array FVarId := #[]
      let mut paramDown : Array FVarId := #[]
      let mut paramPending : Array (FVarId × FVarId) := #[]
      if let some params := (← get).jpParams[jpId]? then
        for h : i in 0...params.size do
          let p := params[i]
          match args[i]? with
          | some (.fvar x) =>
            let hasAncestor := args.any fun
              | .fvar y => y != x && (isOprojAncestor tr.oprojParent y x || isOprojAncestor tr.oprojParent x y)
              | .erased => false
            let aliased := counts.getD x 0 > 1 || hasAncestor
            if !p.borrow && !aliased && tr.uniqueVars.contains x && !tr.downgraded.contains x then
              paramUniq := paramUniq.push p.fvarId
              if let some par := tr.pendingHandoff[x]? then
                if argSet.contains par then
                  paramDown := paramDown.push p.fvarId
                else
                  paramPending := paramPending.push (p.fvarId, par)
            else
              paramDown := paramDown.push p.fvarId
          | _ =>
            paramDown := paramDown.push p.fvarId
      -- Kill/downgrade all passed arguments (and their projected children) in the outer track so
      -- a `jp` parameter (including borrowed params) cannot alias a still-unique outer variable.
      for a in args do
        tr := tr.downgradeArg a
      for fv in paramUniq do
        tr := { tr with uniqueVars := tr.uniqueVars.insert fv }
      for fv in paramDown do
        tr := { tr with downgraded := tr.downgraded.insert fv }
      for (fv, par) in paramPending do
        tr := { tr with pendingHandoff := tr.pendingHandoff.insert fv par }
      modify fun s =>
        let merged := match s.jpTracks[jpId]? with
          | some prev => prev.join tr
          | none => tr
        { s with jpTracks := s.jpTracks.insert jpId merged }
    | .cases cs =>
      for alt in cs.alts do
        visit tr alt.getCode
    | .oset _ _ y k =>
      visit (tr.downgradeArg y) k
    | .uset (k := k) .. | .sset (k := k) .. | .setTag (k := k) .. =>
      visit tr k
    | .return .. | .unreach .. => pure ()

structure ExpandState where
  uniqueResets : FVarIdHashSet := {}
  /-- The unique resets that get an exclusivity guard (`Uniqueness.exclusiveGuardTarget?`). -/
  guardedResets : FVarIdHashSet := {}
  mutatedVars : FVarIdHashSet := {}

abbrev ExpandM := StateRefT ExpandState CompilerM

partial def processResetContUnique (mask : Mask) (resetTokenId : FVarId) (code : Code .impure)
    (origAllocId : FVarId) (alreadyMutated : Bool) : CompilerM (Code .impure × Bool) := do
  match code with
  | .dec y n _ _ _ k =>
    if resetTokenId == y then
      assert! n == 1
      return (.del origAllocId k, false)
    else
      let (k, m) ← processResetContUnique mask resetTokenId k origAllocId alreadyMutated
      return (code.updateCont! k, m)
  | .let decl k =>
    match decl.value with
    | .reuse y c u xs =>
      if resetTokenId != y then
        let (k, m) ← processResetContUnique mask resetTokenId k origAllocId alreadyMutated
        return (code.updateCont! k, m)
      let (succeedingSets, k) ← collectSucceedingSets decl.fvarId k
      let (_, necessarySets) ←
        if alreadyMutated then pure (#[], succeedingSets)
        else partitionSelfSets mask origAllocId succeedingSets
      let remappedSets ← remapSets origAllocId necessarySets
      let reuseId := decl.fvarId
      eraseLetDecl decl
      let k ← replaceFVars k (({} : FVarSubst .impure).insert reuseId (.fvar origAllocId)) false
      let mut out := attachCodeDecls remappedSets k
      for h : idx in 0...xs.size do
        let selfSet ← if alreadyMutated then pure false else isSelfOset mask origAllocId idx xs[idx]
        if !selfSet then
          out := .oset origAllocId idx xs[idx] out
      if u then
        out := .setTag origAllocId c.cidx out
      return (out, true)
    | _ =>
      let (k, m) ← processResetContUnique mask resetTokenId k origAllocId alreadyMutated
      return (code.updateCont! k, m)
  | .cases cs =>
    let mut anyMut := false
    let mut alts := Array.emptyWithCapacity cs.alts.size
    for alt in cs.alts do
      let (k, m) ← processResetContUnique mask resetTokenId alt.getCode origAllocId alreadyMutated
      anyMut := anyMut || m
      alts := alts.push (alt.updateCode k)
    return (code.updateAlts! alts, anyMut)
  | .jp decl k =>
    let (val, m1) ← processResetContUnique mask resetTokenId decl.value origAllocId alreadyMutated
    let decl ← decl.updateValue val
    let (k, m2) ← processResetContUnique mask resetTokenId k origAllocId alreadyMutated
    return (code.updateFun! decl k, m1 || m2)
  | .uset (k := k) .. | .sset (k := k) .. | .inc (k := k) .. | .setTag (k := k) ..
  | .del (k := k) .. | .oset (k := k) .. =>
    let (k, m) ← processResetContUnique mask resetTokenId k origAllocId alreadyMutated
    return (code.updateCont! k, m)
  | .jmp .. | .return .. | .unreach .. =>
    return (code, false)

mutual

/--
Expand the matching `reuse`/`dec` for the allocation in `origAllocId` whose `reset` token is in
`resetTokenId`.
-/
partial def processResetCont (mask : Mask) (resetTokenId : FVarId) (code : Code .impure) (origAllocId : FVarId)
    (isSharedId : FVarId) (currentRetType : Expr) : CompilerM (Code .impure) := do
  match code with
  | .dec y n _ _ _ k =>
    if resetTokenId == y then
      assert! n == 1 -- n must be one since `resetToken := reset ...`
      return .del resetTokenId k
    else
      let k ← processResetCont mask resetTokenId k origAllocId isSharedId currentRetType
      return code.updateCont! k
  | .let decl k =>
    match decl.value with
    | .reuse y c u xs =>
      if resetTokenId != y then
        let k ← processResetCont mask resetTokenId k origAllocId isSharedId currentRetType
        return code.updateCont! k

      let (succeedingSets, k) ← collectSucceedingSets decl.fvarId k
      let (selfSets, necessarySets) ← partitionSelfSets mask origAllocId succeedingSets
      let k := attachCodeDecls necessarySets k

      let param := {
        fvarId := decl.fvarId,
        binderName := decl.binderName,
        type := decl.type,
        own := decl.own
      }
      let contJp ← mkFunDecl (← mkFreshBinderName `reusejp) currentRetType #[param] k

      let slowPath ← mkSlowPath decl c xs contJp.fvarId selfSets
      let fastPath ← mkFastPath mask resetTokenId c u xs contJp.fvarId origAllocId

      eraseLetDecl decl

      let reuse ← mkIf isSharedId uint8 currentRetType slowPath fastPath
      return .jp contJp reuse
    | _ =>
      let k ← processResetCont mask resetTokenId k origAllocId isSharedId currentRetType
      return code.updateCont! k
  | .cases cs =>
    return code.updateAlts! (← cs.alts.mapMonoM (·.mapCodeM (processResetCont mask resetTokenId · origAllocId isSharedId cs.resultType)))
  | .jp decl k =>
    let decl ← decl.updateValue (← processResetCont mask resetTokenId decl.value origAllocId isSharedId decl.type)
    let k ← processResetCont mask resetTokenId k origAllocId isSharedId currentRetType
    return code.updateFun! decl k
  | .uset (k := k) .. | .sset (k := k) .. | .inc (k := k) .. | .setTag (k := k) ..
  | .del (k := k) .. | .oset (k := k) .. =>
    let k ← processResetCont mask resetTokenId k origAllocId isSharedId currentRetType
    return code.updateCont! k
  | .jmp .. | .return .. | .unreach .. => return code
where
  /--
  On the slow path we have to:
  1. Make a fresh alloation
  2. Apply all the self sets as the fresh allocation is of course not in sync with the original one.
  3. Pass the fresh allocation to the joinpoint.
  -/
  mkSlowPath (decl : LetDecl .impure) (info : CtorInfo) (args : Array (Arg .impure))
      (contJpId : FVarId) (selfSets : Array (CodeDecl .impure)) : CompilerM (Code .impure) := do
    let allocDecl ← mkLetDecl (← mkFreshBinderName `reuseFailAlloc) decl.type (.ctor info args)
    let allocDecl ← allocDecl.updateOwn decl.own
    let mut code := .jmp contJpId #[.fvar allocDecl.fvarId]
    code := attachCodeDecls (← remapSets allocDecl.fvarId selfSets) code
    code := .let allocDecl code
    return code

  /--
  On the fast path path we have to:
  1. Make all non-self object sets to "simulate" the allocation (the remaining necessary sets will
     be made in the continuation)
  2. Pass the reused allocation to the joinpoint.
  -/
  mkFastPath (mask : Mask) (resetTokenId : FVarId) (info : CtorInfo) (update : Bool) (args : Array (Arg .impure))
      (contJpId : FVarId) (origAllocId : FVarId) : CompilerM (Code .impure) := do
    let mut code := .jmp contJpId #[.fvar resetTokenId]
    for h : idx in 0...args.size do
      if !(← isSelfOset mask origAllocId idx args[idx]) then
        code := .oset resetTokenId idx args[idx] code
    if update then
      code := .setTag resetTokenId info.cidx code
    return code

/--
Traverse `code` looking for reset-reuse pairs to expand while `ds` holds the instructions up to the
last branching point.
-/
partial def Code.expandResetReuse (code : Code .impure) (ds : Array (CodeDecl .impure))
    (currentRetType : Expr) : ExpandM (Code .impure) := do
  let collectAndGo (code : Code .impure) (ds : Array (CodeDecl .impure)) (k : Code .impure) :=
    let d := code.toCodeDecl!
    k.expandResetReuse (ds.push d) currentRetType
  match code with
  | .let decl k =>
    match decl.value with
    | .reset nFields origAllocId =>
      if (← get).uniqueResets.contains decl.fvarId then
        expandUnique ds decl nFields origAllocId k
      else
        expand ds decl nFields origAllocId k
    | _ => collectAndGo code ds k
  | .jp decl k =>
    let value ← decl.value.expandResetReuse #[] decl.type
    let decl ← decl.updateValue value
    k.expandResetReuse (ds.push (.jp decl)) currentRetType
  | .cases cs =>
    let alts ← cs.alts.mapMonoM (·.mapCodeM (·.expandResetReuse #[] cs.resultType))
    let code := code.updateAlts! alts
    return attachCodeDecls ds code
  | .uset (k := k) .. | .sset (k := k) .. | .inc (k := k) .. | .setTag (k := k) ..
  | .dec (k := k) .. | .del (k := k) .. | .oset (k := k) .. =>
    collectAndGo code ds k
  | .jmp .. | .return .. | .unreach .. =>
    return attachCodeDecls ds code
where
  expandUnique (ds : Array (CodeDecl .impure)) (decl : LetDecl .impure) (nFields : Nat)
      (origAllocId : FVarId) (k : Code .impure) : ExpandM (Code .impure) := do
    let (ds, mask) ← eraseProjIncFor nFields origAllocId ds
    let alreadyMutated := (← get).mutatedVars.contains origAllocId
    let (k, didMutate) ← processResetContUnique mask decl.fvarId k origAllocId alreadyMutated
    if didMutate then
      modify fun s => { s with mutatedVars := s.mutatedVars.insert origAllocId }
    let mut ds := ds
    if (← get).guardedResets.contains decl.fvarId then
      -- Before any field is released: the guard may replace the cell by a copy that holds its
      -- own reference to every field. Every pass reads it as an `isShared` nobody looks at.
      let guard ← mkLetDecl (← mkFreshBinderName Uniqueness.exclusiveGuardName) uint8
        (.isShared origAllocId)
      ds := ds.push (.let guard)
    for h : idx in 0...mask.size do
      if mask[idx].isSome then
        continue
      let fieldDecl ← mkLetDecl (← mkFreshBinderName `unused) tobject (.oproj idx origAllocId)
      ds := ds.push (.let fieldDecl)
      ds := ds.push (.dec fieldDecl.fvarId 1 true false none)
    eraseLetDecl decl
    k.expandResetReuse ds currentRetType

  /--
  Expand the reset in `decl` together with its matching `reuse`/`dec`s in its continuation `k`.
  -/
  expand (ds : Array (CodeDecl .impure)) (decl : LetDecl .impure) (nFields : Nat)
      (origAllocId : FVarId) (k : Code .impure) : ExpandM (Code .impure) := do
    let (ds, mask) ← eraseProjIncFor nFields origAllocId ds
    let isSharedParam ← mkParam (← mkFreshBinderName `isShared) uint8 false
    let k ← processResetCont mask decl.fvarId k origAllocId isSharedParam.fvarId currentRetType
    let k ← k.expandResetReuse #[] currentRetType
    let allocParam := {
      fvarId := decl.fvarId,
      binderName := decl.binderName,
      type := tobject,
      own := .shared
    }
    let resetJp ← mkFunDecl (← mkFreshBinderName `resetjp) currentRetType #[allocParam, isSharedParam] k
    let isSharedDecl ← mkLetDecl (← mkFreshBinderName `isSharedCheck) uint8 (.isShared origAllocId)
    let slowPath ← mkSlowPath origAllocId mask resetJp.fvarId isSharedDecl.fvarId
    let fastPath ← mkFastPath origAllocId mask resetJp.fvarId isSharedDecl.fvarId
    let mut reset ← mkIf isSharedDecl.fvarId uint8 currentRetType slowPath fastPath
    reset := .let isSharedDecl reset
    eraseLetDecl decl
    return attachCodeDecls ds (.jp resetJp reset)

  /--
  On the slow path we cannot reuse the allocation, this means we have to:
  1. Increments all variables projected from `origAllocId` that have not been incremented yet by
     the shared prologue. On the fast path they are kept alive naturally by the original allocation
     but here that is not necessarily the case.
  2. Decrement the value being reset (the natural behavior of a failed reset)
  3. Pass box(0) as a reuse value into the continuation join point
  -/
  mkSlowPath (origAllocId : FVarId) (mask : Mask) (resetJpId : FVarId) (isSharedId : FVarId) :
      CompilerM (Code .impure) := do
    let mut code := .jmp resetJpId #[.erased, .fvar isSharedId]
    code := .dec origAllocId 1 true false none code
    for fvarId? in mask do
      let some fvarId := fvarId? | continue
      code := .inc fvarId 1 true false code
    return code

  /--
  On the fast path we can reuse the allocation, this means we have to:
  1. decrement all unread fields as their parent allocation would usually be dropped at this point
     and we want to be garbage free.
  2. Pass the original allocation as a reuse value into the continuation join point
  -/
  mkFastPath (origAllocId : FVarId) (mask : Mask) (resetJpId : FVarId) (isSharedId : FVarId) :
      CompilerM (Code .impure) := do
    let mut code := .jmp resetJpId #[.fvar origAllocId, .fvar isSharedId]
    for h : idx in 0...mask.size do
      if mask[idx].isSome then
        continue
      let fieldDecl ← mkLetDecl (← mkFreshBinderName `unused) tobject (.oproj idx origAllocId)
      code := .let fieldDecl (.dec fieldDecl.fvarId 1 true false none code)
    return code

end

def Decl.expandResetReuse (decl : Decl .impure)
    (sccNames : NameSet := ({} : NameSet).insert decl.name)
    (isRecScc : Bool := StackAlloc.hasSccCallCycle #[decl]) : CompilerM (Decl .impure) := do
  if (← getConfig).resetReuse then
    let value ← decl.value.mapCodeM fun code => do
      let (uniqueResets, guardedResets) ← collectUniqueResets decl code sccNames isRecScc
      code.expandResetReuse #[] decl.type |>.run' { uniqueResets, guardedResets }
    let decl := { decl with value }
    return decl
  else
    return decl

public def expandResetReuse : Pass where
  phase := .impure
  phaseOut := .impure
  name := `expandResetReuse
  run := fun decls => do
    let sccNames := decls.foldl (init := ({} : NameSet)) fun acc d => acc.insert d.name
    let isRecScc := StackAlloc.hasSccCallCycle decls
    decls.mapM fun d => d.expandResetReuse sccNames isRecScc

builtin_initialize
  registerTraceClass `Compiler.expandResetReuse (inherited := true)

end Lean.Compiler.LCNF
