/-
Copyright (c) 2026 Lean FRO, LLC. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Henrik Böving
-/
module

prelude
public import Lean.Compiler.LCNF.PassManager
import Lean.Compiler.LCNF.StackAlloc
import Lean.Compiler.LCNF.ToImpureType
import Lean.Compiler.LCNF.Uniqueness.Instrument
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
  incSeen : FVarIdHashSet := {}
  downgraded : FVarIdHashSet := {}
  pendingHandoff : Std.HashMap FVarId FVarId := {}

def UniqueTrack.join (a b : UniqueTrack) : UniqueTrack where
  uniqueVars := b.uniqueVars.fold (init := a.uniqueVars) (·.insert ·)
  oprojParent := b.oprojParent.fold (init := a.oprojParent) (·.insert · ·)
  incSeen := b.incSeen.fold (init := a.incSeen) (·.insert ·)
  downgraded := b.downgraded.fold (init := a.downgraded) (·.insert ·)
  pendingHandoff := b.pendingHandoff.fold (init := a.pendingHandoff) (·.insert · ·)

structure UniqueResetScan where
  uniqueResets : FVarIdHashSet := {}
  jpParams : Std.HashMap FVarId (Array (Param .impure)) := {}
  jpTracks : Std.HashMap FVarId UniqueTrack := {}

/--
Collect `reset` `LetDecl.fvarId`s whose target is statically unique (`own == .unique`) and has not
been downgraded by an `inc` (except a single-owner `oproj` handoff whose parent was already dropped).
-/
partial def collectUniqueResets (decl : Decl .impure) (code : Code .impure)
    (sccNames : NameSet := ({} : NameSet).insert decl.name)
    (isRecScc : Bool := StackAlloc.hasSccCallCycle #[decl]) :
    CompilerM FVarIdHashSet := do
  if isBoxedName decl.name || Uniqueness.compiler.unique.debug.get (← getOptions) ||
      Uniqueness.isFailedDecl (← getEnv) decl.name then
    return {}
  let nonEscapingFresh ← StackAlloc.collectNonEscapingFreshCtors decl code sccNames isRecScc
  let mut init : UniqueTrack := { uniqueVars := nonEscapingFresh }
  for p in decl.params do
    if p.isUnique then
      init := { init with uniqueVars := init.uniqueVars.insert p.fvarId }
  let (_, scan) ← (visit init code).run {}
  return scan.uniqueResets
where
  visit (tr : UniqueTrack) (c : Code .impure) : StateM UniqueResetScan Unit := do
    match c with
    | .let ld k =>
      let mut tr := tr
      if ld.isUnique then
        tr := { tr with uniqueVars := tr.uniqueVars.insert ld.fvarId }
      match ld.value with
      | .oproj _ parent _ =>
        tr := { tr with oprojParent := tr.oprojParent.insert ld.fvarId parent }
      | .fap f args =>
        if f == ``dbgTraceIfShared then
          if let some (Arg.fvar orig) := args[2]? then
            if tr.downgraded.contains orig then
              tr := { tr with downgraded := tr.downgraded.insert ld.fvarId }
            if let some par := tr.pendingHandoff[orig]? then
              tr := { tr with pendingHandoff := tr.pendingHandoff.insert ld.fvarId par }
      | .reset _ orig =>
        if tr.uniqueVars.contains orig && !tr.downgraded.contains orig && !tr.pendingHandoff.contains orig then
          modify fun s => { s with uniqueResets := s.uniqueResets.insert ld.fvarId }
          tr := { tr with uniqueVars := tr.uniqueVars.insert ld.fvarId }
      | _ => pure ()
      visit tr k
    | .inc x n _ _ k =>
      let tr :=
        if n == 1 && !tr.incSeen.contains x then
          match tr.oprojParent[x]? with
          | some parent =>
            if tr.uniqueVars.contains parent && !tr.downgraded.contains parent then
              { tr with
                incSeen := tr.incSeen.insert x
                pendingHandoff := tr.pendingHandoff.insert x parent }
            else
              { tr with incSeen := tr.incSeen.insert x, downgraded := tr.downgraded.insert x }
          | none =>
            { tr with incSeen := tr.incSeen.insert x, downgraded := tr.downgraded.insert x }
        else
          { tr with
            incSeen := tr.incSeen.insert x
            downgraded := tr.downgraded.insert x
            pendingHandoff := tr.pendingHandoff.erase x }
      visit tr k
    | .dec x _ _ _ _ k | .del x k =>
      let pending := tr.pendingHandoff.fold (init := ({} : Std.HashMap FVarId FVarId)) fun acc child par =>
        if par == x then acc else acc.insert child par
      visit { tr with pendingHandoff := pending } k
    | .jp jpDecl k =>
      modify fun s => { s with jpParams := s.jpParams.insert jpDecl.fvarId jpDecl.params }
      visit tr k
      let jpTr := ((← get).jpTracks[jpDecl.fvarId]?).getD tr
      let mut jpTr := jpTr
      for p in jpDecl.params do
        if p.isUnique then
          jpTr := { jpTr with uniqueVars := jpTr.uniqueVars.insert p.fvarId }
      visit jpTr jpDecl.value
    | .jmp jpId args =>
      let mut tr := tr
      if let some params := (← get).jpParams[jpId]? then
        for h : i in 0...params.size do
          if let some (.fvar x) := args[i]? then
            let p := params[i]
            if tr.downgraded.contains x then
              tr := { tr with downgraded := tr.downgraded.insert p.fvarId }
            if let some par := tr.pendingHandoff[x]? then
              tr := { tr with pendingHandoff := tr.pendingHandoff.insert p.fvarId par }
      modify fun s =>
        let merged := match s.jpTracks[jpId]? with
          | some prev => prev.join tr
          | none => tr
        { s with jpTracks := s.jpTracks.insert jpId merged }
    | .cases cs =>
      for alt in cs.alts do
        visit tr alt.getCode
    | .uset (k := k) .. | .sset (k := k) .. | .setTag (k := k) .. | .oset (k := k) .. =>
      visit tr k
    | .return .. | .unreach .. => pure ()

structure ExpandState where
  uniqueResets : FVarIdHashSet := {}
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
      let uniqueResets ← collectUniqueResets decl code sccNames isRecScc
      code.expandResetReuse #[] decl.type |>.run' { uniqueResets }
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
