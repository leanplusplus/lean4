/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
module

prelude
public import Lean.Compiler.LCNF.CompilerM
public import Lean.Compiler.LCNF.Uniqueness.State
public import Lean.Compiler.LCNF.Uniqueness.Lend
public import Lean.Compiler.LCNF.Uniqueness.Tag
import Lean.Compiler.LCNF.PhaseExt
import Lean.Compiler.LCNF.Secret.Basic
import Lean.Compiler.ExportAttr
import Lean.Compiler.LCNF.Internalize
import Init.While
import Init.Data.String.Basic

/-!
# The uniqueness check

Runs on typed code at the end of the mono phase, over one batch: a declaration and the helpers
the compiler made for it. See `doc/dev/uniqueness.md` for the rules.

A declaration the user wrote is checked against its declared type and is seen by its callers only
through that type. A helper the compiler made (a specialised loop, a lifted lambda) has no
declared type, so it is followed in the state of each caller.
-/

public section

namespace Lean.Compiler.LCNF.Uniqueness

/-! ## Code with the variables that are live after each binding -/

inductive ACode where
  | let (decl : LetDecl .pure) (live : FVarIdSet) (k : ACode)
  | fn (decl : FunDecl .pure) (captured : FVarIdSet) (body : ACode) (k : ACode)
  | jp (decl : FunDecl .pure) (live : FVarIdSet) (body : ACode) (k : ACode)
  | jmp (fvarId : FVarId) (args : Array (Arg .pure))
  | cases (typeName : Name) (discr : FVarId) (alts : Array (Option (Name × Array (Param .pure)) × ACode))
  | ret (fvarId : FVarId)
  | unreach
  deriving Inhabited

private def eraseVar (s : FVarIdSet) (x : FVarId) : FVarIdSet := Std.TreeSet.erase s x
private def hasVar (s : FVarIdSet) (x : FVarId) : Bool := Std.TreeSet.contains s x

private def argVars (args : Array (Arg .pure)) (s : FVarIdSet) : FVarIdSet :=
  args.foldl (init := s) fun s a => match a with
    | .fvar x => s.insert x
    | _ => s

private def valueVars (v : LetValue .pure) (s : FVarIdSet) : FVarIdSet :=
  match v with
  | .const _ _ args => argVars args s
  | .fvar f args => argVars args (s.insert f)
  | .proj _ _ x => s.insert x
  | .lit _ | .erased => s

/-- `jps` gives, for each join point in scope, the variables its body needs from outside. -/
partial def annotate (jps : FVarIdMap FVarIdSet) (code : Code .pure) : ACode × FVarIdSet :=
  match code with
  | .let decl k =>
    let (k, fv) := annotate jps k
    (.let decl fv k, valueVars decl.value (eraseVar fv decl.fvarId))
  | .fun decl k =>
    let (body, bfv) := annotate jps decl.value
    let captured := decl.params.foldl (init := bfv) fun s p => eraseVar s p.fvarId
    let (k, fv) := annotate jps k
    (.fn decl captured body k, captured.union (eraseVar fv decl.fvarId))
  | .jp decl k =>
    let (body, bfv) := annotate jps decl.value
    let free := decl.params.foldl (init := bfv) fun s p => eraseVar s p.fvarId
    let (k, fv) := annotate (jps.insert decl.fvarId free) k
    (.jp decl bfv body k, fv)
  | .jmp j args => (.jmp j args, argVars args ((jps.get? j).getD {}))
  | .cases c =>
    let (alts, fv) := c.alts.foldl (init := (#[], ({} : FVarIdSet).insert c.discr)) fun (alts, fv) alt =>
      match alt with
      | .alt ctorName params k =>
        let (k, kfv) := annotate jps k
        let kfv := params.foldl (init := kfv) fun s p => eraseVar s p.fvarId
        (alts.push (some (ctorName, params), k), fv.union kfv)
      | .default k =>
        let (k, kfv) := annotate jps k
        (alts.push (none, k), fv.union kfv)
    (.cases c.typeName c.discr alts, fv)
  | .return x => (.ret x, ({} : FVarIdSet).insert x)
  | .unreach _ => (.unreach, {})

/-! ## The monad -/

inductive FrameKind where
  /-- The declaration being checked; `result` is what its type promises, if the arities agree. -/
  | top (result : Option TShape)
  /-- A compiler-made helper, followed in its caller's state. -/
  | helper (name : Name)
  /-- A function value: called later, from a state the check does not see. -/
  | lambda
  deriving Inhabited

/--
The declaration as its author named it: `p` for the `p._redArg` and the `p._scalar` the compiler
made of it.
-/
private def writtenName (env : Environment) : Name → Name
  | .str p "_redArg" => writtenName env p
  -- A `_scalar` that is in the environment is a name its author wrote, not one a pass made.
  | n@(.str p "_scalar") => if env.contains n then n else writtenName env p
  | n => n

/-- Whether `f` is a unique-transfer task-spawning primitive (`Task.spawnUnique` / `UniqueTask.spawn` / `BaseIO.asTaskUnique`). -/
private def isUniqueTaskSpawn (f : Name) : Bool :=
  f == ``Task.spawnUnique || f == ``UniqueTask.spawn || f == ``BaseIO.asTaskUnique

/--
Collect `FVarId`s used at most once in `code`, exclusively as the callback (`args[3]`) of a full
`Task.spawnUnique`, `UniqueTask.spawn`, or `BaseIO.asTaskUnique` call — or passed once into a
captured parameter of a batch-local callback helper whose body uses that parameter exclusively as
a unique task callback (as produced when `lambdaLifting` hoists nested task lambdas).
-/
private partial def collectUniqueTaskCallbacks (batch : Array (Decl .pure)) (code : ACode) :
    FVarIdSet := Id.run do
  -- Record every variable's total use sites: (fvarId -> array of `(ownerFnVar?, ownerDeclName?, paramIdx?)`).
  -- Any var used anywhere outside a single task-cb or single-use nested-cb-forwarding slot is excluded.
  let rec directCbs (c : ACode) (cb o : FVarIdSet) : FVarIdSet × FVarIdSet :=
    let addOtherArgs (o : FVarIdSet) (args : Array (Arg .pure)) : FVarIdSet :=
      args.foldl (init := o) fun o a => match a with | .fvar x => o.insert x | _ => o
    match c with
    | .let decl _ k =>
      let (cb, o) := match decl.value with
        | .const f _ args =>
          if isUniqueTaskSpawn f && args.size >= 5 then
            Id.run do
              let mut cb := cb
              let mut o := o
              for h : i in *...args.size do
                if let .fvar x := args[i] then
                  if i == 3 then
                    if hasVar cb x then o := o.insert x else cb := cb.insert x
                  else
                    o := o.insert x
              return (cb, o)
          else
            (cb, addOtherArgs o args)
        | .fvar f args => (cb, addOtherArgs (o.insert f) args)
        | .proj _ _ x => (cb, o.insert x)
        | .lit _ | .erased => (cb, o)
      directCbs k cb o
    | .fn _ captured _ k =>
      let o := captured.foldl (init := o) fun o x => o.insert x
      directCbs k cb o
    | .jp _ _ body k =>
      let (cb, o) := directCbs body cb o
      directCbs k cb o
    | .jmp _ args => (cb, addOtherArgs o args)
    | .cases _ discr alts =>
      let o := o.insert discr
      alts.foldl (init := (cb, o)) fun (cb, o) (_, alt) => directCbs alt cb o
    | .ret x => (cb, o.insert x)
    | .unreach => (cb, o)
  let rec collectBindings (c : ACode) (m : FVarIdMap (Name × Array (Arg .pure))) :
      FVarIdMap (Name × Array (Arg .pure)) :=
    match c with
    | .let decl _ k =>
      let m := match decl.value with
        | .const f _ args => m.insert decl.fvarId (f, args)
        | _ => m
      collectBindings k m
    | .fn _ _ _ k => collectBindings k m
    | .jp _ _ body k => collectBindings k (collectBindings body m)
    | .cases _ _ alts => alts.foldl (init := m) fun m (_, alt) => collectBindings alt m
    | .jmp .. | .ret _ | .unreach => m
  let rec countUses (c : ACode) (counts : FVarIdMap Nat) : FVarIdMap Nat :=
    let bump (m : FVarIdMap Nat) (x : FVarId) : FVarIdMap Nat := m.insert x (m.getD x 0 + 1)
    let bumpArgs (m : FVarIdMap Nat) (args : Array (Arg .pure)) : FVarIdMap Nat :=
      args.foldl (init := m) fun m a => match a with | .fvar x => bump m x | _ => m
    match c with
    | .let decl _ k =>
      let counts := match decl.value with
        | .const _ _ args => bumpArgs counts args
        | .fvar f args => bumpArgs (bump counts f) args
        | .proj _ _ x => bump counts x
        | .lit _ | .erased => counts
      countUses k counts
    | .fn _ captured _ k =>
      let counts := captured.foldl (init := counts) fun m x => bump m x
      countUses k counts
    | .jp _ _ body k => countUses k (countUses body counts)
    | .jmp _ args => bumpArgs counts args
    | .cases _ discr alts =>
      let counts := bump counts discr
      alts.foldl (init := counts) fun m (_, alt) => countUses alt m
    | .ret x => bump counts x
    | .unreach => counts
  let (cb0, o0) := directCbs code {} {}
  let mut out : FVarIdSet := {}
  for x in cb0 do
    unless hasVar o0 x do
      out := out.insert x
  if out.isEmpty then return out
  let bindings := collectBindings code {}
  let useCounts := countUses code {}
  -- Fixpoint: if `v ∈ out` is `let v := hdecl capArgs` where `hdecl` is a batch-local helper whose
  -- body uses `hdecl.params[i]` exclusively as a unique task callback, and `capArgs[i] = .fvar a`
  -- has `useCounts[a] == 1`, then `a` is also exclusively a unique task callback.
  let mut work : List FVarId := out.toList
  while !work.isEmpty do
    let v :: rest := work | break
    work := rest
    let some (fnName, capArgs) := bindings.get? v | continue
    let some hdecl := batch.find? (·.name == fnName) | continue
    let .code hcode := hdecl.value | continue
    let (hacode, _) := annotate {} hcode
    let innerCbs := collectUniqueTaskCallbacks batch hacode
    for h : i in *...capArgs.size do
      if let .fvar a := capArgs[i] then
        if let some p := hdecl.params[i]? then
          if hasVar innerCbs p.fvarId && useCounts.getD a 0 == 1 && !hasVar out a then
            out := out.insert a
            work := a :: work
  return out

/-- A callback deferred until its unique `Task.spawnUnique` / `UniqueTask.spawn` / `BaseIO.asTaskUnique` call site. -/
inductive PendingTaskFn where
  | helper (decl : Decl .pure) (foreign : Bool) (capArgs : Array (Arg .pure))
  | localFun (params : Array (Param .pure)) (body : ACode)
  | known (name : Name) (contract : Contract) (capCount : Nat)

structure Ctx where
  /-- The declaration being judged, by the name its author gave it. -/
  root : Name
  batch : Array (Decl .pure)
  kind : FrameKind
  /-- Variables of enclosing frames that are used after the call being followed. -/
  outerLive : FVarIdSet := {}
  stack : List Name := []
  lamStack : List Name := []
  /-- Inside a helper of another batch, whose constants are already hoisted. -/
  foreign : Bool := false
  /-- Function values used exclusively as the callback of a unique task spawn in this frame. -/
  uniqueTaskFns : FVarIdSet := {}

/-- A verdict against the program, with what is known about where in the source it arose. -/
structure Err where
  msg : String
  /-- The declaration whose call the error is about, if it is about a call. -/
  callee? : Option Name := none
  /-- The source name of the variable passed, if it has one. -/
  passed? : Option Name := none

structure St where
  cur : PState := {}
  jumps : FVarIdMap (Array PState) := {}
  jpParams : FVarIdMap (Array (Param .pure)) := {}
  exits : Array (PState × FVarId) := #[]
  /-- Recursive calls of helpers being followed, with the callee's parameters bound. -/
  backs : Array (Name × PState) := #[]
  /-- What each helper being followed has been seen to return so far. -/
  results : NameMap RShape := {}
  /-- Helpers whose entry in `results` a call has used. -/
  asked : NameSet := {}
  errors : Array Err := #[]
  relied : FVarIdSet := {}
  /-- Local `let` bindings known unconditionally unique (non-escaped, non-conditional). -/
  uniqueLets : FVarIdSet := {}
  /-- `let`s whose value had another holder where they were bound. Stamped `uniqueAtUse` at most. -/
  aliased : FVarIdSet := {}
  /-- Batch-local helper parameters proven unconditionally unique across all calls and back-edges. -/
  helperParamUnique : NameMap (Array Bool) := {}
  /-- Batch-local helpers whose exits all return an unconditionally unique value. -/
  helperResultUnique : NameMap Bool := {}
  /-- Batch-local helpers followed while checking the current root declaration. -/
  calledHelpers : NameSet := {}
  /-- Constants whose value is a scalar. -/
  scalarConsts : NameMap Bool := {}
  strs : FVarIdMap String := {}
  closed : FVarIdSet := {}
  acodes : NameMap ACode := {}
  foreignDecls : NameMap (Option (Decl .pure)) := {}
  pendingTaskFns : FVarIdMap PendingTaskFn := {}

abbrev M := ReaderT Ctx <| StateRefT St CompilerM

private def modifyCur (f : PState → PState) : M Unit :=
  modify fun s => { s with cur := f s.cur }

private def modifyGetCur (f : PState → α × PState) : M α :=
  modifyGet fun s => let (a, cur) := f s.cur; (a, { s with cur })

private def shapeOf (x : FVarId) : M Shape :=
  return (← get).cur.shape x

private def argShape (a : Arg .pure) : M Shape :=
  return (← get).cur.argShape a

private def escapeArgs (args : Array (Arg .pure)) : M Unit :=
  modifyCur fun s => args.foldl (init := s) fun s a => s.escape (s.argShape a)

private def addError (msg : String) (callee? : Option Name := none)
    (passed? : Option (Arg .pure) := none) : M Unit := do
  let passed? ← match passed? with
    | some (.fvar x) => do
      -- Only a name the author wrote: the compiler's own have more than one part.
      match (← getBinderName x) with
      | n@(.str .anonymous s) => pure (if s.startsWith "_" then none else some n)
      | _ => pure none
    | _ => pure none
  modify fun s =>
    if s.errors.any (·.msg == msg) then s else { s with errors := s.errors.push { msg, callee?, passed? } }

private def recordUniqueLet (x : FVarId) : M Unit := do
  unless (← read).foreign do
    modify fun s => { s with uniqueLets := s.uniqueLets.insert x }

private def recordHelperParams (declName : Name) (bits : Array Bool) : M Unit :=
  modify fun s =>
    let merged := match s.helperParamUnique.find? declName with
      | some prev => prev.mapIdx fun i b => b && bits.getD i false
      | none => bits
    { s with helperParamUnique := s.helperParamUnique.insert declName merged }

private def recordHelperResult (declName : Name) (isUniq : Bool) : M Unit :=
  modify fun s =>
    let merged := match s.helperResultUnique.find? declName with
      | some prev => prev && isUniq
      | none => isUniq
    { s with helperResultUnique := s.helperResultUnique.insert declName merged }

/-- Every shape that holds a reference once the current call has taken its arguments. -/
private def holders (live : FVarIdSet) (args : Array (Arg .pure)) : M (Array Shape) := do
  let s := (← get).cur
  let mut hs := #[]
  for x in live do
    hs := hs.push (s.shape x)
  for x in (← read).outerLive do
    unless hasVar live x do hs := hs.push (s.shape x)
  for a in args do
    if let .fvar x := a then hs := hs.push (s.shape x)
  return hs.filter (· matches .node ..)

private def countIn (s : PState) (hs : Array Shape) (root : Nat) : Nat :=
  hs.foldl (init := 0) fun n h => n + s.count root h

/--
Does `sh` meet what `ts` asks: at every marked position a token that has not escaped and that
`hs` holds exactly once.
-/
private partial def meets (s : PState) (hs : Array Shape) (sh : Shape) (ts : TShape) : Bool :=
  match ts with
  | .node m kids =>
    if m == .none then true else
    match sh with
    | .bot => true
    | .shared => false
    | .node t skids =>
      let r := s.find t
      let tok := s.toks[r]!
      !tok.escaped && !(m == .hard && tok.cond) && countIn s hs r == 1 &&
        kids.size.all fun i _ => meets s hs (skids[i]?.getD .shared) kids[i]!
  | _ => true

/-- Every part of `sh` whose value `hs` does not hold exactly once has a holder out of sight. -/
private partial def escapeUnlessSole (s : PState) (hs : Array Shape) : Shape → PState
  | sh@(.node t kids) =>
    if countIn s hs (s.find t) == 1 then kids.foldl (escapeUnlessSole · hs) s else s.escape sh
  | _ => s

private partial def anyCond (s : PState) (sh : Shape) (ts : TShape) : Bool :=
  match ts, sh with
  | .node m kids, .node t skids =>
    m != .none && (s.toks[s.find t]!.cond || kids.size.any fun i _ => anyCond s (skids[i]?.getD .shared) kids[i]!)
  | _, _ => false

private partial def sitesOf (s : PState) (sh : Shape) (ts : TShape) (acc : List FVarId) : List FVarId :=
  match ts, sh with
  | .node m kids, .node t skids =>
    if m == .none then acc else
    kids.size.fold (init := s.toks[s.find t]!.sites ++ acc) fun i _ acc =>
      sitesOf s (skids[i]?.getD .shared) kids[i]! acc
  | _, _ => acc

/-- The check concluded something from these tokens being unique: their values must stay fresh. -/
private def rely (sh : Shape) (ts : TShape) : M Unit :=
  modify fun s => { s with relied := (sitesOf s.cur sh ts []).foldl (·.insert ·) s.relied }

/--
`x` has just been bound. If something else holds its value here, a `unique` stamp on the binding
is wrong even where a later demand finds the value unique, the other holder having died by then:
that stamp is read as a fact about the binding, and `expandResetReuse` and `emitC` drop the
exclusivity test on the strength of it. Such a binding is stamped `uniqueAtUse` instead.
-/
private def recordIfAliased (x : FVarId) (live : FVarIdSet) : M Unit := do
  unless (← read).foreign do
    let s := (← get).cur
    let sh := s.shape x
    if sh matches .node .. then
      let hs ← holders (eraseVar live x) #[.fvar x]
      unless meets s hs sh (.node .hard #[]) do
        modify fun st => { st with aliased := st.aliased.insert x }

/--
A value of declared type `ts` about which nothing else is known. `bound` gives the shapes of type
variables; `condOk` says whether `@*?` positions are unique, `condFlag` whether only conditionally.
-/
private partial def instantiate (ts : TShape) (bound : Array (Nat × Shape)) (unbound : Shape)
    (condOk condFlag : Bool) (sites : List FVarId) : M Shape := do
  match ts with
  | .plain => return .shared
  | .tvar i => return (bound.findSome? fun (j, sh) => if i == j then some sh else none).getD unbound
  | .node m kids =>
    if m == .none || (m == .cond && !condOk) then
      -- What goes into a value the check does not follow has a holder it cannot see.
      for (i, sh) in bound do
        if ts.mentions i then modifyCur (·.escape sh)
      return .shared
    let t ← modifyGetCur (·.fresh sites (cond := m == .cond && condFlag))
    return .node t (← kids.mapM (instantiate · bound unbound condOk condFlag sites))

inductive Callee where
  | ctor (info : ConstructorVal)
  | known (c : Contract)
  /-- Seen only through the "keeps nothing" bits: its arguments are lent or escape. -/
  | plain
  | helper (decl : Decl .pure) (foreign : Bool)

/--
The saved code of a declaration of another batch. Saved code has its variables renumbered from 1,
so it gets fresh ones before it is read next to other code.
-/
private def foreignDecl? (f : Name) : M (Option (Decl .pure)) := do
  if let some decl? := (← get).foreignDecls.find? f then return decl?
  let decl? ← (← getMonoDecl? f).mapM fun decl => liftM (m := CompilerM) decl.internalize
  modify fun s => { s with foreignDecls := s.foreignDecls.insert f decl? }
  return decl?

private inductive Template where
  | no
  | followed (decl : Decl .pure) (foreign : Bool)
  | unseen

/--
Whether any local instance parameter of `p` survived arity reduction into `p._redArg`
(read directly from `p`'s `ReduceArity` wrapper in `batch`, before `ToMono` unboxes 1-field classes).
-/
private def redArgKeepsLocalInst (batch : Array (Decl .pure)) (p : Name) (redName : Name)
    (infoType : Expr) : CoreM Bool := do
  let some wrapper := batch.find? (·.name == p) | return true
  let .code (.let { fvarId := r0, value := .const f _ redArgs, .. } (.return r1)) := wrapper.value
    | return true
  unless f == redName && r0 == r1 do return true
  let mut kept : FVarIdSet := {}
  for a in redArgs do
    if let .fvar fv := a then kept := kept.insert fv
  let mut t := infoType
  for param in wrapper.params do
    let .forallE _ d b bi := t | break
    let isInst := bi.isInstImplicit || (bi.isImplicit && (← isArrowClass? d).isSome)
    if isInst && kept.contains param.fvarId then
      return true
    t := b
  return false

/--
Whether calls of `decl` are expanded where they are used, so that it is judged there and not on
its own. `p._redArg` is what is left of `p` when unused parameters are dropped.
-/
private def isTemplate (batch : Array (Decl .pure)) (decl : Decl .pure) : CoreM Bool := do
  if (← decl.isTemplateLike) then return true
  let .str p "_redArg" := decl.name | return false
  let env ← getEnv
  if hasSpecializeAttribute env p || (← isInstanceReducible p) then return true
  let some info := env.find? p | return false
  if hasNospecializeAttribute env p || !(← hasLocalInst info.type) then return false
  redArgKeepsLocalInst batch p decl.name info.type

private def templateDecl? (f : Name) : M Template := do
  let (decl, foreign) ← match (← read).batch.find? (·.name == f) with
    | some decl => pure (decl, false)
    | none =>
      match (← foreignDecl? f) with
      | some decl => pure (decl, true)
      | none =>
        let env ← getEnv
        let inlined := (getInlineAttribute? env f).any (· != .noinline)
        return if inlined || hasSpecializeAttribute env f then .unseen else .no
  unless (← decl.isTemplateLike) do return .no
  if decl.value matches .code .. then return .followed decl foreign else return .unseen

private def classify (f : Name) : M Callee := do
  let env ← getEnv
  match env.find? f with
  | some (.ctorInfo info) => return .ctor info
  | some _ =>
    if let some c ← trustedContract? f then return .known c
    let some c ← getContract? f | return .plain
    let some info := (← getEnv).find? f | return .known c
    let marked ← mentionsMarkDeep (markedType env info)
    unless marked || demandExt.isTagged env f do return .known c
    -- A function that is always inlined or specialised is checked where its body ends up, not on
    -- its own. Where a call of it stays a call, its body is followed like that of a helper. If the
    -- body cannot be seen, a marked function is taken at what it asks for and nothing it promises
    -- is relied on; an unmarked one that asks for a unique value inside cannot be judged at all.
    match (← templateDecl? f) with
    | .followed decl foreign => return .helper decl foreign
    | .unseen =>
      if marked then return .known { c with result := .plain }
      addError (callee? := f) s!"`{f}` asks for a unique value and is checked where it is used, but its body cannot be seen in `{(← read).root}`"
      return .known c
    | .no => return .known c
  | none =>
    if let .str p "_redArg" := f then
      if env.contains p then
        -- The part of `p` that is left when unused parameters are dropped: judged as `p` is.
        unless demandExt.isTagged env f do return .plain
        let (decl?, foreign) ← match (← read).batch.find? (·.name == f) with
          | some decl => pure (some decl, false)
          | none => pure (← foreignDecl? f, true)
        let some decl := decl? | return .plain
        if (← isTemplate (← read).batch decl) then return .helper decl foreign
        return .plain
    if let some decl := (← read).batch.find? (·.name == f) then
      return .helper decl false
    if let some decl ← foreignDecl? f then
      return .helper decl true
    return .plain

/--
A constant is made once and then shared, unless its value is a scalar. Its saved code says which,
so the answer is the same whether or not the compiler expanded the constant.
-/
private partial def constIsScalar (f : Name) : M Bool := do
  if let some b := (← get).scalarConsts.find? f then return b
  modify fun s => { s with scalarConsts := s.scalarConsts.insert f false }
  let b ← (do
    let decl? ← match (← read).batch.find? (·.name == f) with
      | some decl => pure (some decl)
      | none => foreignDecl? f
    let some decl := decl? | return false
    unless decl.params.isEmpty do return false
    let .code code := decl.value | return false
    go code {})
  modify fun s => { s with scalarConsts := s.scalarConsts.insert f b }
  return b
where
  go (code : Code .pure) (scalars : FVarIdSet) : M Bool := do
    match code with
    | .let d k =>
      let b ← match d.value with
        | .lit (.str _) => pure false
        | .lit _ | .erased => pure true
        | .fvar y #[] => pure (hasVar scalars y)
        | .const g _ args =>
          match (← getEnv).find? g with
          | some (.ctorInfo info) => pure (info.numFields == 0)
          | _ => if args.isEmpty then constIsScalar g else pure false
        | _ => pure false
      go k (if b then scalars.insert d.fvarId else scalars)
    | .return y => return hasVar scalars y
    | _ => return false

/--
A bound on how many tracked values can be nested in a value of this type: one for the value, the
deepest of its type arguments, and the deepest of its fields declared `@*`. A type inside itself
counts once, as it does where a contract is read.
-/
private partial def typeDepth (type : Expr) (stack : List Name := []) : CoreM Nat := do
  let type := type.consumeMData
  let .const n _ := type.getAppFn | return 0
  let mut d := 0
  for a in type.getAppArgs do
    d := max d (← typeDepth a stack)
  if stack.contains n then return 1 + d
  let some layout ← getLayout? n | return 1 + d
  let mut own := 0
  for (ctorName, fieldIdx) in layout.marked do
    let some (.ctorInfo ctor) := (← getEnv).find? ctorName | continue
    let mut t := ctor.type
    for _ in *...(ctor.numParams + fieldIdx) do
      t := t.bindingBody!
    if t.isForall then
      own := max own (← typeDepth t.bindingDomain! (n :: stack))
  return 1 + d + own

private def kidAt (sh : Shape) (i : Nat) : Shape :=
  match sh with
  | .node _ kids => kids[i]?.getD .shared
  | sh => sh

private def fieldShape (layout? : Option IndLayout) (ctorName : Name) (holder : Shape) (j : Nat) : Shape :=
  match layout?.bind fun l => (l.fields? ctorName).map (l, ·) with
  | none => .shared
  | some (l, fields) =>
    if let some i := l.self? then if i == j then holder else .shared else
    match fields[j]? with
    | some (.param i) => kidAt holder i
    | some (.marked k) => kidAt holder (l.numParams + k)
    | _ => .shared

private def bind (x : FVarId) (sh : Shape) : M Unit := do
  let foreign := (← read).foreign
  modifyCur fun s =>
    let s := if foreign then s else s.addSite x sh
    { s with shapes := s.shapes.insert x sh }

private def ctorRule (x : FVarId) (info : ConstructorVal) (args : Array (Arg .pure)) : M Shape := do
  if info.numFields == 0 then return .bot
  let some layout ← getLayout? info.induct | escapeArgs args; return .shared
  let some fields := layout.fields? info.name | escapeArgs args; return .shared
  if args.size != info.numParams + info.numFields then escapeArgs args; return .shared
  if let some i := layout.self? then
    let arg := args[info.numParams + i]!
    if let .fvar a := arg then
      if isScalarType (← getType a) then return .bot
    return ← argShape arg
  let mut kids : Array Shape := (Array.range layout.numKids).map fun i =>
    if layout.opaqueParams[i]?.getD false then .shared else .bot
  for h : j in *...fields.size do
    let sh ← argShape args[info.numParams + j]!
    match fields[j] with
    | .param i =>
      let kid ← modifyGetCur (·.coexist kids[i]! sh)
      kids := kids.set! i kid
    | .marked k => kids := kids.set! (layout.numParams + k) sh
    | .untracked => modifyCur (·.escape sh)
  let t ← modifyGetCur (·.fresh [x])
  return .node t kids

/-- The parts of `sh` at the type variables of `ts`. -/
private partial def bindTVars (ts : TShape) (sh : Shape) (acc : Array (Nat × Shape)) : Array (Nat × Shape) :=
  match ts with
  | .tvar i => acc.push (i, sh)
  | .node _ kids => kids.size.fold (init := acc) fun j _ acc => bindTVars kids[j]! (kidAt sh j) acc
  | .plain => acc

/--
Every token of `sh`, a part of the element `v` read from `xs`, has no holder in `hs` but `xs`
and the `nv` references to `v`.
-/
private partial def partsHeldAsElement (s : PState) (hs : Array Shape) (shx shv : Shape) (nv : Nat) :
    Shape → Bool
  | .node t kids =>
    let r := s.find t
    countIn s hs r == s.count r shx + nv * s.count r shv &&
      kids.all (partsHeldAsElement s hs shx shv nv)
  | _ => true

/--
Taking an element out: `v := xs[i]` followed by a store to `xs[i]`. Once the slot is overwritten
`v` is the only reference to what was there, provided `xs` is unique and nothing else got hold of
an element, or of a part of this one, in between.
-/
private def takeElement (xs i : FVarId) (args : Array (Arg .pure)) (live : FVarIdSet) : M Unit := do
  let s := (← get).cur
  let cands := s.reads.foldl (init := #[]) fun acc v (xs', i') =>
    if xs' == xs && i' == i && (hasVar live v || args.contains (.fvar v)) then acc.push v else acc
  let #[v] := cands | return
  let .node tx kx := s.shape xs | return
  let some (Shape.node te _) := kx[0]? | return
  let .node tv _ := s.shape v | return
  let hs ← holders live args
  let rx := s.find tx
  let re := s.find te
  if s.toks[rx]!.escaped || countIn s hs rx != 1 then return
  if s.find tv != re || s.toks[re]!.escaped then return
  let expected := 1 + (if hasVar live v then 1 else 0) + (args.filter (· == .fvar v)).size
  if countIn s hs re != expected then return
  -- A part of the element that was read out of `v` before the store (a `cases` on `v`, a
  -- projection) is one more holder of that part, and the new tokens of `v` would forget it.
  unless partsHeldAsElement s hs (s.shape xs) (s.shape v) (expected - 1) (s.shape v) do return
  let sh ← modifyGetCur (·.refresh (s.shape v))
  modifyCur fun s => { s with shapes := s.shapes.insert v sh }

private def callKnown (x : FVarId) (f : Name) (c : Contract) (args : Array (Arg .pure))
    (live : FVarIdSet) : M Shape := do
  let root := (← read).root
  if args.size != c.params.size then
    if c.hasHardParam then
      addError (callee? := f) s!"`{f}` has a `@*` parameter and is used as a function value in `{root}`; call it with all its arguments"
    escapeArgs args
    return .shared
  let hs ← holders live args
  let mut condOk := true
  let mut condFlag := false
  let mut sites := [x]
  for h : i in *...args.size do
    let ts := c.params[i]!
    if ts.mark == .none then continue
    let s := (← get).cur
    let sh := s.argShape args[i]
    if meets s hs sh ts then
      rely sh ts
      if ts.mark == .hard then
        if let .fvar a := args[i] then
          recordUniqueLet a
      if ts.mark == .cond then
        condFlag := condFlag || anyCond s sh ts
        if let .node t _ := sh then sites := s.toks[s.find t]!.sites ++ sites
    else if ts.mark == .cond then
      condOk := false
    else
      addError (callee? := f) (passed? := args[i]) s!"`{f}` needs `{binderLabel c.binderNames[i]! i c.binderNames}` unique (`@*`), but in `{root}` the value passed may have another reference"
  let mut bound : Array (Nat × Shape) := #[]
  for h : i in *...args.size do
    let ts := c.params[i]!
    let sh ← argShape args[i]
    if c.trusted then
      for (k, part) in bindTVars ts sh #[] do
        if !condOk then
          modifyCur (·.escape part)
        match bound.findIdx? (·.1 == k) with
        | some idx =>
          let merged ← modifyGetCur (·.coexist bound[idx]!.2 part)
          bound := bound.set! idx (k, merged)
        | none => bound := bound.push (k, part)
    match ts with
    | .node .none _ | .plain =>
      unless (← lendsAt {} f i) do modifyCur (·.escape sh)
    | .tvar _ =>
      unless c.trusted || (← lendsAt {} f i) do modifyCur (·.escape sh)
    | .node .cond _ =>
      unless condOk do modifyCur (·.escape sh)
    | .node .hard _ => pure ()
  -- A type variable no argument gives a value for has none, unless an argument hides it.
  let unbound := if c.trusted && !c.hides.contains true then .bot else .shared
  let res ← instantiate c.result bound unbound condOk condFlag sites
  if args.size > 0 && (c.result.mark == .hard || (c.result.mark == .cond && condOk && !condFlag)) then
    if let .node t _ := res then
      let s := (← get).cur
      let tok := s.toks[s.find t]!
      if !tok.escaped && !tok.cond then
        recordUniqueLet x
  return res

private def callPlain (f : Name) (args : Array (Arg .pure)) : M Shape := do
  for h : i in *...args.size do
    unless (← lendsAt {} f i) do
      modifyCur fun s => s.escape (s.argShape args[i])
  return .shared

/-- `dbgTraceIfShared tag y`: a contract marker that inlining carried here, a claim, or neither. -/
private def markerRule (x : FVarId) (args : Array (Arg .pure)) (live : FVarIdSet) : M Shape := do
  let #[_, .fvar tagVar, .fvar y] := args | escapeArgs args; return .shared
  let sh ← shapeOf y
  -- A marker whose name cannot be read here cannot be checked. That is an error, not a pass.
  let some tag := (← get).strs.get? tagVar
    | addError s!"in `{(← read).root}`, a `dbgTraceIfShared` call has a name that is not a string literal in this function, so if it is a uniqueness marker its contract cannot be checked; give it a literal name"
      return sh
  if tag.startsWith "claim:" then
    recordUniqueLet x
    let t ← modifyGetCur (·.fresh [x])
    return .node t (match sh with | .node _ kids => kids | _ => #[])
  -- Any other name is a call the program makes itself.
  unless isMarkerName tag do return sh
  let some tag := Tag.parse? tag
    | addError s!"in `{(← read).root}`, the uniqueness marker `{tag}` cannot be read, so its contract cannot be checked"
      return sh
  let some ts ← tag.shape?
    | addError s!"in `{(← read).root}`, the uniqueness marker of `{tag.decl}` names `{tag.label}`, which its contract does not have, so it cannot be checked"
      return sh
  let declName := tag.decl
  let label := tag.label
  let hs ← holders live #[.fvar y]
  let s := (← get).cur
  if meets s hs sh ts then
    rely sh ts
    if ts.mark == .hard then
      recordUniqueLet y
  else
    let root := (← read).root
    if label == "result" then
      addError (callee? := declName) s!"the result of `{declName}` is declared unique (`@*`), but in `{root}` it may have another reference"
    else
      addError (callee? := declName) (passed? := some (.fvar y)) s!"`{declName}` needs `{label}` unique (`@*`), but in `{root}` the value passed may have another reference"
  return sh

private def isClosedValue (v : LetValue .pure) : M Bool := do
  let closed := (← get).closed
  match v with
  | .lit _ | .erased => return true
  | .const _ _ args => return args.all fun
    | .fvar x => hasVar closed x
    | _ => true
  | _ => return false

private def helperACode (decl : Decl .pure) : M (Option ACode) := do
  if let some a := (← get).acodes.find? decl.name then return some a
  let .code code := decl.value | return none
  let (a, _) := annotate {} code
  modify fun s => { s with acodes := s.acodes.insert decl.name a }
  return some a

/--
Build a fresh shape in the current `lambdaFrame` for the uniquely transferred `@*` payload of
`Task.spawnUnique` / `BaseIO.asTaskUnique`. Every position that was sole and unescaped on the
sending thread stays unique (fresh unescaped token) in the receiving task; aliased/escaped
sub-parts degrade to `.shared`.
-/
private partial def transferUniqueShape (srcState : PState) (hs : Array Shape) : Shape → M Shape
  | .bot => return .bot
  | .shared => return .shared
  | .node t kids => do
    let r := srcState.find t
    let tok := srcState.toks[r]!
    if !tok.escaped && !tok.cond && countIn srcState hs r == 1 then
      let t' ← modifyGetCur (·.fresh [])
      let kids' ← kids.mapM (transferUniqueShape srcState hs)
      return .node t' kids'
    else
      return .shared

mutual

/-- Check a `Task.spawnUnique`, `UniqueTask.spawn`, or `BaseIO.asTaskUnique` transfer site. -/
partial def callUniqueTaskSpawn (x : FVarId) (f : Name) (args : Array (Arg .pure)) (live : FVarIdSet) :
    M Shape := do
  let arg := args[2]!
  let cbArg := args[3]!
  let st ← get
  let pending? := match cbArg with
    | .fvar cb => st.pendingTaskFns.get? cb
    | _ => none
  let reqTs : TShape := match pending? with
    | some (.known _ calleeC capCount) =>
      match calleeC.params[capCount]? with
      | some (.node m kids) => .node (m.max .hard) kids
      | _ => .node .hard #[]
    | _ => .node .hard #[]
  let hs ← holders live args
  let srcState := (← get).cur
  let sh := srcState.argShape arg
  let argOk := meets srcState hs sh reqTs
  if argOk then
    rely sh reqTs
    if let .fvar a := arg then
      recordUniqueLet a
      for site in sitesOf srcState sh reqTs [] do
        recordUniqueLet site
  else
    let root := (← read).root
    addError (callee? := f) (passed? := arg) s!"`{f}` needs `arg` unique (`@*`), but in `{root}` the value passed may have another reference"
  let isRoundTrip := f == ``UniqueTask.spawn
  let retSh ← match pending? with
    | some (.helper hdecl foreign capArgs) =>
      let capCount := capArgs.size
      if let some body ← helperACode hdecl then
        if !foreign then
          modify fun s => { s with calledHelpers := s.calledHelpers.insert hdecl.name }
        if !foreign && argOk && capCount < hdecl.params.size && !hdecl.params[capCount]!.borrow then
          let bits := (Array.replicate hdecl.params.size false).set! capCount true
          recordHelperParams hdecl.name bits
        withReader (fun c => { c with foreign := c.foreign || foreign }) do
          lambdaFrameWithUniqueArg (some hdecl.name) hdecl.params body capArgs srcState hs sh argOk isRoundTrip
      else
        pure .shared
    | some (.localFun params body) =>
      lambdaFrameWithUniqueArg none params body #[] srcState hs sh argOk isRoundTrip
    | some (.known _ calleeC capCount) =>
      if isRoundTrip then
        let bound := if calleeC.trusted then
            match calleeC.params[capCount]? with
            | some pts => bindTVars pts sh #[]
            | none => #[]
          else #[]
        instantiate calleeC.result bound (if calleeC.trusted && !calleeC.hides.contains true then .bot else .shared) argOk false [x]
      else
        pure .shared
    | none => pure .shared
  escapeArgs args
  if isRoundTrip then
    recordUniqueLet x
    let t ← modifyGetCur (·.fresh [x])
    return .node t #[retSh]
  else
    return .shared

/-- The shape of a `let`'s value, or `none` if control does not come back here. -/
partial def evalLet (decl : LetDecl .pure) (live : FVarIdSet) (tail : Bool) : M (Option Shape) := do
  let x := decl.fvarId
  match decl.value with
  | .lit (.str s) =>
    modify fun st => { st with strs := st.strs.insert x s }
    return some .shared
  | .lit _ | .erased => return some .bot
  | .proj typeName idx struct =>
    let layout? ← getLayout? typeName
    let ctorName := (layout?.bind (·.ctors[0]?)).map (·.1) |>.getD .anonymous
    return some (fieldShape layout? ctorName (← shapeOf struct) idx)
  | .fvar f args =>
    if args.isEmpty then return some (← shapeOf f)
    escapeArgs args
    return some .shared
  | .const f _ args =>
    if f == ``dbgTraceIfShared then
      return some (← markerRule x args live)
    if isUniqueTaskSpawn f && args.size >= 5 then
      return some (← callUniqueTaskSpawn x f args live)
    match (← classify f) with
    | .ctor info => return some (← ctorRule x info args)
    | .plain =>
      if args.isEmpty && (← constIsScalar f) then return some .bot
      return some (← callPlain f args)
    | .known c =>
      if args.isEmpty && (← constIsScalar f) then return some .bot
      if args.size < c.params.size && hasVar (← read).uniqueTaskFns x then
        let otherHard := (List.range c.params.size).any fun i =>
          i != args.size && c.params[i]!.hasHard
        if !otherHard then
          escapeArgs args
          modify fun s => { s with pendingTaskFns := s.pendingTaskFns.insert x (.known f c args.size) }
          return some .shared
      if isElementStore f then
        if let (some (Arg.fvar xs), some (Arg.fvar i)) := (args[1]?, args[2]?) then
          takeElement xs i args live
      let sh ← callKnown x f c args live
      if isElementRead f then
        if let (some (Arg.fvar xs), some (Arg.fvar i)) := (args[1]?, args[2]?) then
          modifyCur fun s => { s with reads := s.reads.insert x (xs, i) }
      return some sh
    | .helper hdecl foreign =>
      if args.size < hdecl.params.size && hasVar (← read).uniqueTaskFns x then
        escapeArgs args
        modify fun s => { s with pendingTaskFns := s.pendingTaskFns.insert x (.helper hdecl foreign args) }
        return some .shared
      callHelper x hdecl foreign args live tail

/-- A function value: its body runs later, when nothing is known about what it is given. -/
partial def lambdaFrame (name? : Option Name) (params : Array (Param .pure)) (body : ACode) : M Unit := do
  if let some name := name? then
    if (← read).lamStack.contains name then return
  let saved ← get
  modifyCur fun s => params.foldl (init := s) fun s p => { s with shapes := s.shapes.insert p.fvarId .shared }
  let taskFns := collectUniqueTaskCallbacks (← read).batch body
  withReader (fun c => { c with
      kind := .lambda, outerLive := {}, uniqueTaskFns := taskFns
      lamStack := match name? with | some n => n :: c.lamStack | none => c.lamStack }) do
    run body
  modify fun s => { saved with
    errors := s.errors, relied := s.relied, uniqueLets := s.uniqueLets, aliased := s.aliased,
    helperParamUnique := s.helperParamUnique, helperResultUnique := s.helperResultUnique,
    calledHelpers := s.calledHelpers, strs := s.strs, acodes := s.acodes, jpParams := s.jpParams }

/--
A `Task.spawnUnique` / `UniqueTask.spawn` / `BaseIO.asTaskUnique` callback frame: captured
parameters stay `.shared` (since `lean_mark_mt` runs on the closure), while `params[capArgs.size]`
receives the transferred unique shape of `arg`. Any captured argument that was itself a deferred
unique task callback is forwarded into `pendingTaskFns` for the corresponding parameter so nested
unique task spawns work cleanly across `lambdaLifting`. When `collectReturn` is true
(`UniqueTask.spawn`), exits are collected and transferred back to the caller as the `UniqueTask`'s
payload shape.
-/
partial def lambdaFrameWithUniqueArg (name? : Option Name) (params : Array (Param .pure)) (body : ACode)
    (capArgs : Array (Arg .pure)) (srcState : PState) (hs : Array Shape) (srcSh : Shape) (argOk : Bool)
    (collectReturn : Bool) : M Shape := do
  if let some name := name? then
    if (← read).lamStack.contains name then return .shared
  let argIdx := capArgs.size
  let saved ← get
  let argSh ← if argOk then
      transferUniqueShape srcState hs srcSh
    else
      let t' ← modifyGetCur (·.fresh [])
      pure (.node t' #[])
  let mut innerPending := saved.pendingTaskFns
  for h : i in *...capArgs.size do
    if let .fvar a := capArgs[i] then
      if let some pfn := saved.pendingTaskFns.get? a then
        if let some p := params[i]? then
          innerPending := innerPending.insert p.fvarId pfn
  modify fun s => { s with
    exits := #[]
    pendingTaskFns := innerPending
    cur := params.size.fold (init := s.cur) fun i _ cur =>
      let sh := if i == argIdx && !params[i]!.borrow then argSh else .shared
      { cur with shapes := cur.shapes.insert params[i]!.fvarId sh } }
  let taskFns := collectUniqueTaskCallbacks (← read).batch body
  let frameKind : FrameKind := if collectReturn then .helper (name?.getD `_uniqueTask) else .lambda
  withReader (fun c => { c with
      kind := frameKind, outerLive := {}, uniqueTaskFns := taskFns
      lamStack := match name? with | some n => n :: c.lamStack | none => c.lamStack }) do
    run body
  let exits := (← get).exits
  modify fun s => { saved with
    errors := s.errors, relied := s.relied, uniqueLets := s.uniqueLets, aliased := s.aliased,
    helperParamUnique := s.helperParamUnique, helperResultUnique := s.helperResultUnique,
    calledHelpers := s.calledHelpers, strs := s.strs, acodes := s.acodes, jpParams := s.jpParams }
  if !collectReturn || exits.isEmpty then
    return .shared
  let r0 := exits[0]!.2
  let exitStates := exits.map fun (s, r) => { s with shapes := s.shapes.insert r0 (s.shape r) }
  let merged := mergeStates exitStates #[r0]
  let mergedSh := merged.shape r0
  transferUniqueShape merged #[mergedSh] mergedSh

partial def callHelper (x : FVarId) (decl : Decl .pure) (foreign : Bool) (args : Array (Arg .pure))
    (live : FVarIdSet) (tail : Bool) : M (Option Shape) := do
  let some body ← helperACode decl | return some (← callPlain decl.name args)
  let h := decl.name
  let ctx ← read
  if args.size != decl.params.size then
    escapeArgs args
    withReader (fun c => { c with foreign := c.foreign || foreign }) do
      lambdaFrame (some h) decl.params body
    return some .shared
  let bindParams (s : PState) : PState :=
    let shs := args.map s.argShape
    decl.params.size.fold (init := s) fun i _ s => { s with shapes := s.shapes.insert decl.params[i]!.fvarId shs[i]! }
  -- A borrowed parameter is held by the caller until the call returns. A helper of this batch is
  -- made to own a value that moves into it; one already compiled is as its signature says.
  let mut held : Array FVarId := #[]
  let sig? ← if foreign then getImpureSignature? h else pure none
  let curState := (← get).cur
  let callHs ← holders live args
  let hDemands := !foreign && demandExt.isTagged (← getEnv) h
  let mut paramUniqBits := Array.replicate decl.params.size false
  if !foreign then
    modify fun s => { s with calledHelpers := s.calledHelpers.insert h }
  for hp : i in *...decl.params.size do
    let .fvar a := args[i]! | continue
    let sh := curState.shape a
    unless sh matches .node .. do continue
    if hasVar live a || hasVar ctx.outerLive a then continue
    let borrowed := if foreign then (sig?.bind (·.params[i]?)).all (·.borrow) else decl.params[i].borrow
    if borrowed then held := held.push a
    else if hDemands then
      if meets curState callHs sh (.node .hard #[]) then
        paramUniqBits := paramUniqBits.set! i true
        recordUniqueLet a
        -- Ensure `ExtractClosed` will not hoist an argument passed to a `.unique` helper param.
        for site in sitesOf curState sh (.node .hard #[]) [] do
          recordUniqueLet site
  if hDemands then
    recordHelperParams h paramUniqBits
  if ctx.stack.contains h then
    let innermost := match ctx.kind with
      | .helper n => n == h
      | _ => false
    if tail && innermost then
      modify fun s => { s with backs := s.backs.push (h, bindParams s.cur) }
      return none
    -- The call's result is used. An argument that nothing else holds moves into the callee, so
    -- the callee sees it as its caller did; any other has a holder the callee cannot see.
    let hs ← holders live args
    modifyCur fun s => held.foldl (init := s) fun s a => s.escape (s.shape a)
    modifyCur fun s => args.foldl (init := s) fun s a => escapeUnlessSole s hs (s.argShape a)
    modify fun s => { s with backs := s.backs.push (h, bindParams s.cur), asked := s.asked.insert h }
    -- Until a path that returns has been followed, this call does not come back.
    let some r := (← get).results.find? h | return none
    return some (← modifyGetCur (·.adopt r))
  let outer := held.foldl (·.insert ·) (ctx.outerLive.union live)
  let vars := decl.params.map (·.fvarId) ++ outer.toArray
  let saved ← get
  let mut entry := bindParams saved.cur
  let mut result? : Option RShape := none
  -- A loop may not nest tracked values deeper than its types say or than what it was entered
  -- with. That is what makes the states it can reach finitely many.
  let mut limits := #[]
  for p in decl.params do
    limits := limits.push (max (← typeDepth p.type) (entry.shape p.fvarId).depth)
  let resultDepth ← typeDepth decl.type.getForallBody
  let mut resultLimit? : Option Nat := none
  repeat
    modify fun s => { s with
      cur := entry, errors := saved.errors, relied := saved.relied, uniqueLets := saved.uniqueLets,
      exits := #[], backs := saved.backs
      results := match result? with | some r => s.results.insert h r | none => s.results.erase h
      asked := s.asked.erase h }
    withReader (fun c => { c with
        kind := .helper h, outerLive := outer, stack := h :: c.stack, foreign := c.foreign || foreign,
        uniqueTaskFns := collectUniqueTaskCallbacks c.batch body }) do
      run body
    let st ← get
    let backs := st.backs.filterMap fun (n, s) => if n == h then some s else none
    if backs.isEmpty then break
    let mut entry' := mergeStates (#[entry] ++ backs) vars
    for hp : i in *...decl.params.size do
      let (sh, s) := entry'.cut (entry'.shape decl.params[i].fvarId) limits[i]!
      entry' := { s with shapes := s.shapes.insert decl.params[i].fvarId sh }
    let mut result' := result?
    if st.asked.contains h then
      for (s, r) in st.exits do
        let sh := s.shape r
        let hs := (outer.toArray.map s.shape).push sh |>.filter (· matches .node ..)
        let new := RShape.ofShape s hs sh
        let limit := resultLimit?.getD (max resultDepth new.depth)
        resultLimit? := some limit
        let new := new.cut limit
        result' := some (match result' with | some old => old.join new | none => new)
    let sameResult := match result?, result' with
      | none, none => true
      | some a, some b => a.same b
      | _, _ => false
    if canonical entry' vars == canonical entry vars && sameResult then break
    entry := entry'
    result? := result'
  let exits := (← get).exits
  modify fun s => { s with
    exits := saved.exits, backs := s.backs.filter (·.1 != h), jumps := saved.jumps
    results := match saved.results.find? h with | some r => s.results.insert h r | none => s.results.erase h
    asked := if saved.asked.contains h then s.asked.insert h else s.asked.erase h }
  if exits.isEmpty then return none
  if !foreign && !decl.params.isEmpty && demandExt.isTagged (← getEnv) h then
    let allExitsUniq := exits.all fun (s, r) =>
      let sh := s.shape r
      let hs := (outer.toArray.map s.shape).push sh |>.filter (· matches .node ..)
      meets s hs sh (.node .hard #[])
    recordHelperResult h allExitsUniq
    if allExitsUniq then
      recordUniqueLet x
  let states := exits.map fun (s, r) => { s with shapes := s.shapes.insert x (s.shape r) }
  let merged := mergeStates states (outer.toArray.push x)
  modify fun s => { s with cur := merged }
  return some (merged.shape x)

partial def run (code : ACode) : M Unit := do
  match code with
  | .let decl live k =>
    let tail := match k with
      | .ret y => y == decl.fvarId
      | _ => false
    let some sh ← evalLet decl live tail | return
    let sh ← if (← read).foreign && (← isClosedValue decl.value) then
        modify fun s => { s with closed := s.closed.insert decl.fvarId, cur := s.cur.escape sh }
        pure (match sh with | .node .. => Shape.shared | sh => sh)
      else pure sh
    bind decl.fvarId sh
    recordIfAliased decl.fvarId live
    run k
  | .fn decl captured body k =>
    modifyCur fun s => captured.foldl (init := s) fun s x => s.escape (s.shape x)
    if hasVar (← read).uniqueTaskFns decl.fvarId && decl.params.size >= 1 then
      modify fun s => { s with pendingTaskFns := s.pendingTaskFns.insert decl.fvarId (.localFun decl.params body) }
    else
      lambdaFrame none decl.params body
    bind decl.fvarId .shared
    run k
  | .jp decl live body k =>
    modify fun s => { s with jpParams := s.jpParams.insert decl.fvarId decl.params }
    run k
    let states := ((← get).jumps.get? decl.fvarId).getD #[]
    modify fun s => { s with jumps := s.jumps.erase decl.fvarId }
    if states.isEmpty then return
    let vars := decl.params.map (·.fvarId) ++ live.toArray ++ (← read).outerLive.toArray
    modify fun s => { s with cur := mergeStates states vars }
    run body
  | .jmp j args =>
    let some params := (← get).jpParams.get? j | return
    modify fun s =>
      let shs := args.map s.cur.argShape
      let st := params.size.fold (init := s.cur) fun i _ st =>
        { st with shapes := st.shapes.insert params[i]!.fvarId (shs[i]?.getD .shared) }
      { s with jumps := s.jumps.insert j (((s.jumps.get? j).getD #[]).push st) }
  | .cases typeName discr alts =>
    let entry := (← get).cur
    let layout? ← getLayout? typeName
    let holder := entry.shape discr
    for (alt?, k) in alts do
      modify fun s => { s with cur := entry }
      if let some (ctorName, params) := alt? then
        for h : j in *...params.size do
          modifyCur fun s => { s with shapes := s.shapes.insert params[j].fvarId (fieldShape layout? ctorName holder j) }
      run k
  | .ret x =>
    match (← read).kind with
    | .top (some ts) =>
      let s := (← get).cur
      let sh := s.shape x
      if meets s #[sh] sh ts then
        rely sh ts
      else if ts.mark != .none then
        let root := (← read).root
        addError s!"the result of `{root}` is declared unique (`@*`), but in `{root}` it may have another reference"
    | .top none | .lambda => return
    | .helper _ => modify fun s => { s with exits := s.exits.push (s.cur, x) }
  | .unreach => return

end

/-! ## Checking a batch -/

/-- Declarations in the current batch that already failed frontend uniqueness or secret checking. -/
builtin_initialize failedDeclsExt : EnvExtension NameSet ←
  registerEnvExtension (pure {}) (asyncMode := .local)

def resetFailedDecls : CoreM Unit :=
  modifyEnv (failedDeclsExt.setState · {})

def markFailedDecl (declName : Name) : CoreM Unit :=
  modifyEnv (failedDeclsExt.modifyState · (·.insert declName))

private def extractAtSpecCaller? (declName : Name) : Option Name :=
  let comps := declName.components
  let rec afterAt : List Name → Option (List Name)
    | [] => none
    | .str .anonymous "_at_" :: rest => some rest
    | _ :: rest => afterAt rest
  match afterAt comps with
  | none => none
  | some rest =>
    let callerComps := rest.takeWhile fun
      | .str .anonymous seg => !seg.startsWith "spec_"
      | _ => true
    if callerComps.isEmpty || callerComps.length == rest.length then none
    else some (callerComps.foldl (init := Name.anonymous) fun p c =>
      match c with
      | .str .anonymous s => .str p s
      | .num .anonymous n => .num p n
      | _ => p)

partial def isFailedDecl (env : Environment) (declName : Name) : Bool :=
  let s := failedDeclsExt.getState env
  if s.contains declName then true
  else if (extractAtSpecCaller? declName).any s.contains then true
  else match declName with
    | .str p seg =>
      if seg == "_redArg" || (seg == "_scalar" && !env.contains declName) || seg == "_boxed" || seg == "_impl" ||
         seg.startsWith "_lam_" || seg.startsWith "_jp_" || seg.startsWith "_closed_" then
        isFailedDecl env p
      else false
    | .num p _ => isFailedDecl env p
    | _ => false

/-- Ownership facts gathered by `checkBatch` for stamping onto the batch's LCNF declarations. -/
structure BatchOwnership where
  uniqueLets : FVarIdSet := {}
  /-- `let`s of `uniqueLets` that were not the only reference to their value where they were bound. -/
  aliased : FVarIdSet := {}
  helperParamUnique : NameMap (Array Bool) := {}
  helperResultUnique : NameSet := {}
  failedDecls : NameSet := {}

/-- Whether calls of `f` are expanded where they are made, so that its kept code says little. -/
private def expandedWhereUsed (f : Name) : CoreM Bool := do
  let f := match f with
    | .str p "_redArg" => p
    | _ => f
  let env ← getEnv
  if (getInlineAttribute? env f).any (· != .noinline) || hasSpecializeAttribute env f then return true
  let some info := env.find? f | return false
  return !hasNospecializeAttribute env f && (← hasLocalInst info.type)

/-- Whether `code` calls a function it was given, or one that is expanded where it is used. -/
private partial def callsExpanded (self : Name) (code : Code .pure) : CoreM Bool := do
  match code with
  | .let decl k =>
    match decl.value with
    | .fvar _ args => if !args.isEmpty then return true
    | .const f _ _ =>
      if f != self && f != .str self "_redArg" && (← expandedWhereUsed f) then return true
    | _ => pure ()
    callsExpanded self k
  | .fun decl k | .jp decl k => callsExpanded self decl.value <||> callsExpanded self k
  | .cases c => c.alts.anyM fun alt => callsExpanded self alt.getCode
  | .jmp .. | .return _ | .unreach _ => return false

/--
Whether the contract written on a function that is inlined can be held against the code kept for
it. That code is not specialised, so it says what the function does only where nothing in it waits
for a use: no function or instance among the parameters, and no call that is itself expanded.
-/
private def hasOwnContract (decl : Decl .pure) : CoreM Bool := do
  let env ← getEnv
  let some info := env.find? decl.name | return false
  unless (← mentionsMarkDeep (markedType env info)) do return false
  if hasSpecializeAttribute env decl.name || (← isInstanceReducible decl.name) then return false
  if !hasNospecializeAttribute env decl.name && (← hasLocalInst decl.type) then return false
  if decl.params.any (·.type matches .forallE ..) then return false
  let .code code := decl.value | return false
  return !(← callsExpanded decl.name code)

private partial def isRoot (batch : Array (Decl .pure)) (decl : Decl .pure) : CoreM Bool := do
  let env ← getEnv
  -- Checked where it is inlined or specialised, and where a call of it survives. An exported one
  -- is also called by code that was never checked, so its own copy is judged like any function.
  if env.contains decl.name then
    return isExport env decl.name || !(← decl.isTemplateLike) || (← hasOwnContract decl)
  if let .str p "_redArg" := decl.name then return env.contains p && !(← isTemplate batch decl)
  -- `ScalarizeLoops` moves the body of `p` to `p._scalar` and leaves an `@[inline]` wrapper under
  -- the name `p`. The body is judged where `p` was: as a root unless `p` itself was a template
  -- before the pass put `@[inline]` on it.
  if let .str p "_scalar" := decl.name then
    return ← isRoot batch { decl with name := p, inlineAttr? := Lean.Compiler.getInlineAttribute? env p }
  return false

private def checkDecl (decl : Decl .pure) : M Unit := do
  let .code code := decl.value | return
  let contract? ← if (← getEnv).contains decl.name then getContract? decl.name else pure none
  let aligned := contract?.any (·.params.size == decl.params.size)
  for h : i in *...decl.params.size do
    let ts := if aligned then contract?.bind (·.params[i]?) |>.getD .plain else .plain
    let sh ← instantiate ts #[] .shared (condOk := true) (condFlag := true) []
    -- Nothing is claimed of a `@&` parameter or its parts: the caller holds it throughout.
    let sh := if decl.params[i].borrow then .shared else sh
    modifyCur fun s => { s with shapes := s.shapes.insert decl.params[i].fvarId sh }
  let result := if aligned then contract?.map (·.result) else none
  let (body, _) := annotate {} code
  let root := writtenName (← getEnv) decl.name
  withReader (fun c => { c with
      root, kind := .top result,
      uniqueTaskFns := collectUniqueTaskCallbacks c.batch body }) do
    run body

private partial def demandsIn (asking : Asking) (code : Code .pure) : CoreM Bool := do
  match code with
  | .let decl k =>
    if let .const f _ _ := decl.value then
      if (← asking.asks f) then return true
    demandsIn asking k
  | .fun decl k | .jp decl k => demandsIn asking decl.value <||> demandsIn asking k
  | .cases c => c.alts.anyM fun alt => demandsIn asking alt.getCode
  | .jmp .. | .return _ | .unreach _ => return false

private def demands (code : Code .pure) : CoreM Bool := do
  demandsIn (← getAsking) code

private def declDemands (decl : Decl .pure) : CoreM Bool := do
  if let some info := (← getEnv).find? decl.name then
    if (← mentionsMarkDeep (markedType (← getEnv) info)) then return true
  match decl.value with
  | .code code => demands code
  | .extern .. => return false

/--
Whether the callers of `decl` have to be checked: its type asks them for a unique argument, or its
code asks for a unique value and may be expanded into theirs. A promise alone, `@*` on a result or
`@*?`, asks nothing of a caller, so marks on a primitive do not make every user of it checked code.
-/
private def declAsks (decl : Decl .pure) : CoreM Bool := do
  let env ← getEnv
  if let some info := env.find? decl.name then
    if (← demandsUnique (markedType env info)) then return true
  match decl.value with
  | .code code =>
    -- Only propagate internal demand upward when `decl` may be expanded into its callers
    -- (templates, compiler-made helpers, or non-`@[noinline]` non-recursive functions).
    if env.contains decl.name && !(← decl.isTemplateLike) &&
        (decl.noinlineAttr || (decl.recursive && !decl.inlineIfReduceAttr)) then
      return false
    demands code
  | .extern .. => return false

/--
Whether anything in the batch asks for a unique value. If not, there is nothing to check and the
batch is compiled exactly as it would be without this feature.
-/
def needsCheck (sccs : Array (Array (Decl .pure))) : CompilerM Bool := do
  sccs.anyM (·.anyM (declDemands ·))

builtin_initialize registerTraceClass `Compiler.unique.count
builtin_initialize registerTraceClass `Compiler.unique.ngen

private def traceAllocs (scc : Array (Decl .pure)) : CompilerM Unit := do
  unless (← isTracingEnabledFor `Compiler.unique.count) do return
  for decl in scc do
    let (sites, inside) ← Lend.allocStats decl
    if sites > 0 then
      addTrace `Compiler.unique.count m!"allocs {sites} inside {inside} in {decl.name}"

private partial def selfCalls (f : Name) (arity : Nat) : Code .pure → Nat × Nat
  | .let decl k =>
    let (calls, tails) := selfCalls f arity k
    match decl.value with
    | .const g _ args =>
      if g != f then (calls, tails) else
        let tail := args.size == arity && match k with
          | .return x => x == decl.fvarId
          | _ => false
        (calls + 1, if tail then tails + 1 else tails)
    | _ => (calls, tails)
  | .fun decl k | .jp decl k =>
    let (c₁, t₁) := selfCalls f arity decl.value
    let (c₂, t₂) := selfCalls f arity k
    (c₁ + c₂, t₁ + t₂)
  | .cases c => c.alts.foldl (init := (0, 0)) fun (calls, tails) alt =>
    let (c, t) := selfCalls f arity alt.getCode
    (calls + c, tails + t)
  | .jmp .. | .return _ | .unreach _ => (0, 0)

/--
For the design note: helpers the compiler made that call themselves, with how many of those calls
are tail calls and how many other declarations of the batch call the helper.
-/
def traceLoops (sccs : Array (Array (Decl .pure))) : CompilerM Unit := do
  unless (← isTracingEnabledFor `Compiler.unique.count) do return
  let env ← getEnv
  let batch := sccs.flatten
  for decl in batch do
    if env.contains decl.name then continue
    if let .str p "_redArg" := decl.name then
      if env.contains p then continue
    let .code code := decl.value | continue
    let (calls, tails) := selfCalls decl.name decl.params.size code
    if calls == 0 then continue
    let mut callers := 0
    let mut sites := 0
    for other in batch do
      if other.name == decl.name then continue
      -- The wrapper that `reduceArity` leaves in front of the helper is not a caller of its own.
      if decl.name == .str other.name "_redArg" then continue
      let .code code := other.value | continue
      let (n, _) := selfCalls decl.name decl.params.size code
      if n > 0 then
        callers := callers + 1
        sites := sites + n
    addTrace `Compiler.unique.count
      m!"loop selfcalls {calls} tail {tails} callers {callers} sites {sites} in {decl.name}"

/-- What a group that is not checked still owes: its lending facts, and asking for nothing. -/
def withoutCheck (scc : Array (Decl .pure)) : CompilerM Unit := do
  computeLends scc
  traceAllocs scc
  for decl in scc do
    if (← declDemands decl) then
      throwError "uniqueness: `{decl.name}` came to ask for a unique value after its group was found to ask for none"

/--
Where the source of `root` names `callee`: the first place, and how many there are. The compiled
code keeps no positions, so this is read from what the elaborator recorded.
-/
private def callSite? (root callee : Name) : CoreM (Option (Syntax.Range × Nat)) := do
  let root := writtenName (← getEnv) root
  if root == callee then return none
  let some sites := (uniqueCallSiteExt.getState (← getEnv)).find? callee | return none
  let mut inside : Array Syntax.Range := #[]
  for (within, site) in sites do
    if within == root && !inside.any (·.start == site.start) then
      inside := inside.push site
  let some first := inside[0]? | return none
  let first := inside.foldl (init := first) fun a r => if r.start < a.start then r else a
  return some (first, inside.size)

/-- Reports `e` at the call it is about, or where the declaration is if that cannot be found. -/
private def report (root : Name) (e : Err) : CoreM Unit := do
  let some callee := e.callee? | logError e.msg
  let some (range, n) ← callSite? root callee | logError e.msg
  if n == 1 then
    logAt (.ofRange range) e.msg
  else
    let passed := match e.passed? with
      | some x => s!" The value passed is `{x}`."
      | none => ""
    logAt (.ofRange range) s!"{e.msg}\n\nNote: `{callee}` is named {n} times in this declaration, and the compiled code does not say which of them this is. The first is shown.{passed}"

/--
Check every user-written declaration of the batch, report what fails, and record which bindings
the verdict depends on. `sccs` is the batch as the rest of the pipeline will see it.
-/
def checkBatch (sccs : Array (Array (Decl .pure))) : CompilerM BatchOwnership := do
  for scc in sccs do
    computeLends scc
    traceAllocs scc
  let batch := sccs.flatten
  -- Groups come callees first; within a group a call can precede what it calls, so repeat until
  -- nothing new is tagged. Each round tags at least one more declaration of the group.
  for scc in sccs do
    let mut changed := true
    while changed do
      changed := false
      for decl in scc do
        if !demandExt.isTagged (← getEnv) decl.name && (← declAsks decl) then
          modifyEnv (demandExt.tag · decl.name)
          changed := true
  let mut errors := #[]
  let mut uniqueLets : FVarIdSet := {}
  let mut aliased : FVarIdSet := {}
  let mut helperParamUnique : NameMap (Array Bool) := {}
  let mut helperResultUniqueMap : NameMap Bool := {}
  let mut failedDecls : NameSet := {}
  let env ← getEnv
  let hasCheckedRedArg (name : Name) : CoreM Bool := do
    for seg in ["_redArg", "_scalar"] do
      if let some made := batch.find? (·.name == Name.str name seg) then
        if (← isRoot batch made) then return true
    return false
  for decl in batch do
    if !(← isRoot batch decl) then
      -- Unchecked template definitions (`@[inline]` / `@[specialize]`) are judged at their call
      -- and specialization sites rather than on their generic fallback body.
      -- A `ReduceArity` wrapper around a checked `_redArg` is not an unchecked template.
      if env.contains decl.name && !Secret.isSecretFn env decl.name && !(← hasCheckedRedArg decl.name) then
        failedDecls := failedDecls.insert decl.name
      continue
    let ctx : Ctx := { root := writtenName (← getEnv) decl.name, batch, kind := .top none }
    let ((), s) ← (checkDecl decl).run ctx |>.run {}
    for e in s.errors do
      unless errors.any (·.2.msg == e.msg) do errors := errors.push (decl.name, e)
    uniqueLets := uniqueLets.union s.relied
    aliased := aliased.union s.aliased
    if !s.errors.isEmpty then
      failedDecls := failedDecls.insert decl.name
      let wName := writtenName (← getEnv) decl.name
      if wName != decl.name then
        failedDecls := failedDecls.insert wName
      for h in s.calledHelpers do
        failedDecls := failedDecls.insert h
    else
      uniqueLets := uniqueLets.union s.uniqueLets
      for (h, bits) in s.helperParamUnique do
        let merged := match helperParamUnique.find? h with
          | some prev => prev.mapIdx fun i b => b && bits.getD i false
          | none => bits
        helperParamUnique := helperParamUnique.insert h merged
      for (h, isUniq) in s.helperResultUnique do
        let merged := match helperResultUniqueMap.find? h with
          | some prev => prev && isUniq
          | none => isUniq
        helperResultUniqueMap := helperResultUniqueMap.insert h merged
  for (root, e) in errors do
    report root e
  for n in failedDecls do
    markFailedDecl n
  let mut helperResultUnique : NameSet := {}
  for (h, isUniq) in helperResultUniqueMap do
    if isUniq && !failedDecls.contains h then
      helperResultUnique := helperResultUnique.insert h
  return { uniqueLets, aliased, helperParamUnique, helperResultUnique, failedDecls }

builtin_initialize
  registerTraceClass `Compiler.unique (inherited := true)

end Lean.Compiler.LCNF.Uniqueness
