/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
module

prelude
public import Lean.Compiler.LCNF.CompilerM
import Lean.Compiler.BorrowedAnnotation
import Lean.Compiler.ExternAttr
import Lean.Compiler.LCNF.MonoTypes
import Lean.Compiler.LCNF.ToImpureType
import Lean.Compiler.LCNF.Secret.Basic
import Lean.Meta.Basic
import Lean.Meta.WHNF
import Lean.Meta.InferType

/-!
# Uniqueness contracts read from declared types

`@* T` and `@*? T` are metadata on types in the environment. This file turns a declared type into
a `TShape`: which positions of a value the type speaks about, and what it says of each. See
`doc/dev/uniqueness.md`.
-/

public section

namespace Lean.Compiler.LCNF.Uniqueness

/-- What a type says about one position: nothing, "unique if the arguments are" or "unique". -/
inductive Mark where
  | none | cond | hard
  deriving Inhabited, BEq, Repr

def Mark.max : Mark → Mark → Mark
  | .hard, _ | _, .hard => .hard
  | .cond, _ | _, .cond => .cond
  | .none, .none => .none

/--
A declared type, position by position. A `node` has one child per parameter of its inductive
type, then one per field of that type declared `@*`.
-/
inductive TShape where
  /-- Not tracked: a scalar, a function, a type the checker does not follow. -/
  | plain
  /-- A type parameter of the declaration the type belongs to, by binder index. -/
  | tvar (idx : Nat)
  | node (mark : Mark) (kids : Array TShape)
  deriving Inhabited, BEq, Repr

def TShape.mark : TShape → Mark
  | .node m _ => m
  | _ => .none

partial def TShape.hasMark : TShape → Bool
  | .node m kids => m != .none || kids.any (·.hasMark)
  | _ => false

partial def TShape.hasHard : TShape → Bool
  | .node m kids => m == .hard || kids.any (·.hasHard)
  | _ => false

partial def TShape.hasTVar : TShape → Bool
  | .tvar _ => true
  | .node _ kids => kids.any (·.hasTVar)
  | .plain => false

partial def TShape.mentions (i : Nat) : TShape → Bool
  | .tvar j => i == j
  | .node _ kids => kids.any (·.mentions i)
  | .plain => false

/-- Where a constructor field's value lives in the tree of the value that holds it. -/
inductive FieldPos where
  /-- The field's type is the `i`-th parameter of the inductive type. -/
  | param (i : Nat)
  /-- The field is declared `@*`; `k` counts such fields over all constructors. -/
  | marked (k : Nat)
  | untracked
  deriving Inhabited, BEq, Repr

structure IndLayout where
  numParams : Nat
  /-- `(constructor, field index)` of every field declared `@*`, in order. -/
  marked : Array (Name × Nat)
  ctors : Array (Name × Array FieldPos)
  /--
  Parameters whose values can also sit in a field the check does not follow (the tail of a list).
  Nothing can be said about the values at such a parameter's position.
  -/
  opaqueParams : Array Bool
  /--
  The field that represents the whole structure at run time, if there is one: the value in `ST.Out`,
  the result of every `IO` function. Such a structure is not a value of its own. Its shape is that
  of the field.
  -/
  self? : Option Nat := none
  deriving Inhabited

def IndLayout.numKids (l : IndLayout) : Nat := l.numParams + l.marked.size

def IndLayout.fields? (l : IndLayout) (ctorName : Name) : Option (Array FieldPos) :=
  l.ctors.findSome? fun (n, fs) => if n == ctorName then some fs else none

/-- A declaration's contract: one `TShape` per binder of its type, and one for the result. -/
structure Contract where
  params : Array TShape
  binderNames : Array Name
  /-- Binders declared `@&`. -/
  borrowed : Array Bool
  result : TShape
  /--
  Whether type parameters may stand for unique values. True only for the built-in table: nothing
  checks that an arbitrary polymorphic function uses a value of type `α` once.
  -/
  trusted : Bool := false
  /--
  For a trusted contract, whether a binder's type names a type parameter that its shape does not
  list: `α` in `f : Unit → α` or in `x : @* α`. The result may then hold a value of type `α` about
  which nothing is known.
  -/
  hides : Array Bool := #[]
  deriving Inhabited

def Contract.hasMark (c : Contract) : Bool :=
  c.result.hasMark || c.params.any (·.hasMark)

def Contract.hasHardParam (c : Contract) : Bool :=
  c.params.any (·.hasHard)

/-- Strip `@*`, `@*?`, `@&` and `@pub` from the head of a type. -/
partial def peelMarks (type : Expr) (m : Mark := .none) : Expr × Mark :=
  match annotation? `unique type with
  | some t => peelMarks t .hard
  | none =>
    match annotation? `uniqueIf type with
    | some t => peelMarks t (m.max .cond)
    | none =>
      match annotation? `borrowed type with
      | some t => peelMarks t m
      | none =>
        match annotation? `pub type with
        | some t => peelMarks t m
        | none => (type, m)

def mentionsMark (type : Expr) : Bool :=
  (type.find? fun e => (annotation? `unique e).isSome || (annotation? `uniqueIf e).isSome).isSome

register_builtin_option compiler.unique.unsafeMerge : Bool := {
  defValue := false
  descr := "(compiler) for measurement only: let identical calls with a `@*` result be merged into one, which makes two values the check takes to be distinct the same object"
}

structure Cache where
  layouts : PHashMap Name (Option IndLayout) := {}
  contracts : PHashMap Name (Option Contract) := {}
  /-- The declarations being compiled together. -/
  batch : Array Name := #[]
  /-- Whether the source of any of them asks for a unique value; computed on first use. -/
  batchDemands? : Option Bool := none
  /-- Type definitions, by whether a mark is written in them or in the types they name. -/
  markedDefs : PHashMap Name Bool := {}
  /-- Constants, by whether their type promises a unique value. -/
  uniqueResults : PHashMap Name Bool := {}
  deriving Inhabited

-- `sync`: each batch is compiled on an environment branch of its own, and what one batch worked
-- out about a declaration holds for the next. What a realization worked out is dropped.
builtin_initialize cacheExt : EnvExtension Cache ←
  registerEnvExtension (pure {}) (asyncMode := .sync) (replay? := some fun _ _ _ s => s)

/--
The `let`s of the batch being compiled that a demand of the uniqueness check relied on. Each holds
a value the check took to be made anew on every run, so `extractClosed` leaves it where it is.
This is not the ownership stamp: a `let` listed here may have been a second reference when bound.
-/
builtin_initialize pinnedLetsExt : EnvExtension FVarIdSet ←
  registerEnvExtension (pure {}) (asyncMode := .local)

def setPinnedLets (s : FVarIdSet) : CoreM Unit :=
  modifyEnv (pinnedLetsExt.setState · s)

def isPinnedLet (env : Environment) (x : FVarId) : Bool :=
  Std.TreeSet.contains (pinnedLetsExt.getState env) x

mutual

/-- Whether a mark is written in the definition of a type, or in those of the types it names. -/
partial def defMentionsMark (declName : Name) : CoreM Bool := do
  if let some b := (cacheExt.getState (← getEnv)).markedDefs.find? declName then return b
  let b ← match (← getEnv).find? declName with
    | some (.defnInfo info) =>
      if info.type.getForallBody.isSort then mentionsMarkDeep info.value else pure false
    | _ => pure false
  modifyEnv (cacheExt.modifyState · fun s => { s with markedDefs := s.markedDefs.insert declName b })
  return b

/-- `mentionsMark`, also for a mark inside a type definition: `abbrev Buf := @* ByteArray`. -/
partial def mentionsMarkDeep (type : Expr) : CoreM Bool := do
  if mentionsMark type then return true
  type.getUsedConstants.anyM defMentionsMark

end

open Meta

/--
Peel marks, unfold definitions, and repeat until the head is stable. Definitions are unfolded one
at a time, since `whnf` drops a mark at the head of what it unfolds.
-/
private partial def headOf (type : Expr) (m : Mark) : MetaM (Expr × Mark) := do
  let (t, m) := peelMarks type.headBeta m
  if let some t' ← withTransparency .all <| unfoldDefinition? t then
    return ← headOf t' m
  let t' ← withTransparency .all <| whnf t
  if t' == t then return (t, m) else headOf t' m

private def computeLayout (indName : Name) : MetaM (Option IndLayout) := do
  let some (.inductInfo ind) := (← getEnv).find? indName | return none
  let mut marked := #[]
  let mut ctors := #[]
  let mut opaqueParams := Array.replicate ind.numParams false
  for ctorName in ind.ctors do
    let some (.ctorInfo ctor) := (← getEnv).find? ctorName | return none
    let (fields, marked', hidden') ← forallTelescope ctor.type fun xs _ => do
      let mut fields := #[]
      let mut marked := marked
      let mut hidden := opaqueParams
      let params := xs.extract 0 ind.numParams
      for h : j in ind.numParams...xs.size do
        let fieldType := (← xs[j].fvarId!.getDecl).type
        let (t, m) := peelMarks fieldType
        if m == .none && !(← mentionsMarkDeep t) then
          match params.findIdx? (· == t) with
          | some i => fields := fields.push (.param i)
          | none =>
            fields := fields.push .untracked
            for h : i in *...params.size do
              if t.containsFVar params[i].fvarId! then
                hidden := hidden.set! i true
        else
          fields := fields.push (.marked marked.size)
          marked := marked.push (ctorName, j - ind.numParams)
      return (fields, marked, hidden)
    marked := marked'
    opaqueParams := hidden'
    ctors := ctors.push (ctorName, fields)
  let self? := (← hasTrivialImpureStructure? indName).map (·.fieldIdx)
  return some { numParams := ind.numParams, marked, ctors, opaqueParams, self? }

/--
Run `x` so that it leaves no trace. What is read off a type here holds no variable, and the
variables of the code being compiled must be numbered as they are without this feature: the order
of the reference-count decrements that `explicitRc` emits, and that of the join points `toLCNF`
makes for the alternatives of a match, depend on them. So the name supply is put back. So is the
environment: the compiler fills caches in it as it goes (which structures are represented by their
one field, for instance), each on first use and each taking names, and one filled here would be
found full later.
-/
private def withOwnNames (x : MetaM α) : CoreM α := do
  let ngen ← getNGen
  let env ← getEnv
  try x.run' finally
    setNGen ngen
    let own := cacheExt.getState (← getEnv)
    setEnv (cacheExt.setState env own)

def getLayout? (indName : Name) : CoreM (Option IndLayout) := do
  if let some l := (cacheExt.getState (← getEnv)).layouts.find? indName then
    return l
  let l ← try withOwnNames (computeLayout indName) catch _ => pure none
  modifyEnv (cacheExt.modifyState · fun c => { c with layouts := c.layouts.insert indName l })
  return l

/--
Read a declared type. `tvars` are the type parameters in scope. `inherit` is the mark a holder
passes down to a field declared `@*`. `stack` stops at a type that contains itself.
-/
partial def readType (tvars : Array (FVarId × Nat)) (type : Expr) (inherit : Mark := .none)
    (stack : List Name := []) : MetaM TShape := do
  let (t, m) ← headOf type inherit
  match t.getAppFn with
  | .fvar fvarId =>
    if m != .none then
      return .node m #[]
    match tvars.find? (·.1 == fvarId) with
    | some (_, idx) => return if t.isApp then .plain else .tvar idx
    | none => return .plain
  | .const indName _ =>
    match (← getEnv).find? indName with
    | some (.opaqueInfo _) | some (.axiomInfo _) =>
      return if m != .none && indName != ``Float && indName != ``Float32 && !t.isErased then .node m #[] else .plain
    | some (.inductInfo ind) =>
      let args := t.getAppArgs
      if args.size < ind.numParams then return .plain
      if let some info ← hasTrivialStructure? indName then
        let some (.ctorInfo ctor) := (← getEnv).find? info.ctorName | return .plain
        let ctorType ← instantiateForall ctor.type (args.extract 0 info.numParams)
        return ← forallTelescope ctorType fun xs _ => do
          let some x := xs[info.fieldIdx]? | return .plain
          let fieldType := (← x.fvarId!.getDecl).type
          if fieldType.hasAnyFVar (fun f => xs.any (·.fvarId! == f)) then return .plain
          -- A `@*` field is unique when its structure is. A structure with one field is represented
          -- by that field, but its type is not thereby marked wherever it is written.
          let fieldType := if m == .none then (peelMarks fieldType .none).1 else fieldType
          readType tvars fieldType m stack
      if let some info ← hasTrivialImpureStructure? indName then
        let some (.ctorInfo ctor) := (← getEnv).find? info.ctorName | return .plain
        -- A mark on a type that cannot be read still asks for a unique value.
        let orUnread (ts : TShape) : TShape :=
          if ts matches .plain && m != .none then .node m #[] else ts
        let mut declared := ctor.type
        for _ in *...(info.numParams + info.fieldIdx) do
          declared := declared.bindingBody!
        let depth := info.numParams + info.fieldIdx
        -- A mark in the argument for a parameter, as in `BaseIO (@* α)`, is written by the user of
        -- the type and counts. One in the structure counts when the structure is marked.
        if let (.bvar b, _) := peelMarks declared.bindingDomain! then
          if b < depth && depth - 1 - b < info.numParams then
            return orUnread (← readType tvars args[depth - 1 - b]! m stack)
        let ctorType ← instantiateForall ctor.type (args.extract 0 info.numParams)
        return orUnread <| ← forallTelescope ctorType fun xs _ => do
          let some x := xs[info.fieldIdx]? | return .plain
          let fieldType := (← x.fvarId!.getDecl).type
          if fieldType.hasAnyFVar (fun f => xs.any (·.fvarId! == f)) then return .plain
          let fieldType := if m == .none then (peelMarks fieldType .none).1 else fieldType
          readType tvars fieldType m stack
      let some layout ← getLayout? indName | return .plain
      let mut kids := #[]
      let mut m := m
      for i in *...ind.numParams do
        let arg := args[i]!
        let kid ← if (← isTypeFormer arg) && !(← isProp arg) then readType tvars arg .none stack else pure .plain
        -- A mark on a part implies the mark on what holds it.
        m := m.max kid.mark
        kids := kids.push kid
      for (ctorName, fieldIdx) in layout.marked do
        if m == .none || stack.contains indName then
          kids := kids.push .plain
        else
          let some (.ctorInfo ctor) := (← getEnv).find? ctorName | return .plain
          let ctorType ← instantiateForall ctor.type (args.extract 0 ind.numParams)
          let kid ← forallTelescope ctorType fun xs _ => do
            let some x := xs[fieldIdx]? | return .plain
            let fieldType := (← x.fvarId!.getDecl).type
            if fieldType.hasAnyFVar (fun f => xs.any (·.fvarId! == f)) then return .plain
            readType tvars fieldType m (indName :: stack)
          kids := kids.push kid
      return .node m kids
    | _ => return .plain
  | _ =>
    if m != .none then
      if let .proj ``Subtype 0 _ := t then
        return .node m #[]
    return .plain

/--
The binders of a declared type. A type that carries a mark is also opened through definitions:
`StateM (@* σ) α` has the state as one more parameter and as a part of the result, which is how
the function is compiled.
-/
private def contractTelescope (type : Expr) (k : Array Expr → Expr → MetaM α) : MetaM α := do
  if (← mentionsMarkDeep type) then
    withTransparency .all <| forallTelescopeReducing type k
  else
    forallTelescope type k

/--
`@[unique_prim]` on a primitive says that its signature is its whole contract and is taken on
trust, as the code of an `extern` is: an argument it borrows it does not keep, and the values of
its type parameters in its result are the ones it was given, each in at most one place. So
`Array.push (xs : @*? Array α) (v : α) : @*? Array α` puts `v` into the array and nowhere else.
-/
builtin_initialize uniquePrimAttr : TagAttribute ←
  registerTagAttribute `unique_prim "the signature of this primitive is its uniqueness contract, taken on trust"

private def computeContract (declName : Name) : MetaM (Option Contract) := do
  let some info := (← getEnv).find? declName | return none
  let trusted := uniquePrimAttr.hasTag (← getEnv) declName
  contractTelescope (markedType (← getEnv) info) fun xs body => do
    let mut tvars := #[]
    for h : i in *...xs.size do
      if (← isTypeFormer xs[i]) then
        tvars := tvars.push (xs[i].fvarId!, i)
    let mut params := #[]
    let mut binderNames := #[]
    let mut borrowed := #[]
    let mut hides := #[]
    for x in xs do
      let decl ← x.fvarId!.getDecl
      binderNames := binderNames.push decl.userName
      let isBorrowed := (annotation? `borrowed decl.type).isSome
      borrowed := borrowed.push isBorrowed
      -- A `@&` parameter is only looked at, so marks inside its type ask nothing of the caller.
      -- A trusted primitive may hand a part of it back, which its type says.
      params := params.push (← if isBorrowed && !trusted then pure .plain else
        readType tvars ((annotation? `borrowed decl.type).getD decl.type))
      let ts := params.back!
      let relevant ← pure trusted <&&> notM (isTypeFormer x <||> isProp decl.type)
      hides := hides.push <| relevant && tvars.any fun (tv, i) =>
        decl.type.containsFVar tv && !ts.mentions i
    let result ← readType tvars body
    -- What an action returns is not known to come from its arguments.
    let result ← if result matches .tvar _ then
        let (head, _) ← headOf body .none
        pure (if head.getAppFn matches .const .. then .node .none #[result] else result)
      else pure result
    return some { params, binderNames, borrowed, result, trusted, hides }

/-!
## The built-in table

The array primitives state their contracts in their signatures in `Init`, with `@[unique_prim]`.
What is left here is what a signature cannot say yet: a read that may return a default value held
elsewhere.
-/

private def arr (m : Mark) : TShape := .node m #[.tvar 0]

private def prim (params : Array TShape) (result : TShape) (borrowed : Array Nat := #[]) : Contract :=
  { params, result, trusted := true
    binderNames := params.map fun _ => .anonymous
    borrowed := params.mapIdx fun i _ => borrowed.contains i }

def primTable : List (Name × Contract) := [
  -- Out of range these return `default`, a value held elsewhere: the result is not followed, and
  -- an element now has a holder the check does not see.
  (``Array.get!Internal, prim #[.plain, .plain, arr .none, .plain] (.node .none #[.tvar 0]) (borrowed := #[2])),
  (``Array.get!InternalBorrowed,
    prim #[.plain, .plain, arr .none, .plain] (.node .none #[.tvar 0]) (borrowed := #[2]))
]

def primContract? (declName : Name) : Option Contract :=
  primTable.lookup declName

/-- Whether a signature states a contract: then it is read, and the table is not consulted. -/
private def statesContract (env : Environment) (declName : Name) : Bool :=
  uniquePrimAttr.hasTag env declName ||
  (env.find? declName).any fun info =>
    (markedType env info).hasUniqueMarks

/-- Reads through which a part of the array comes back: the result is another holder of it. -/
def isElementRead (declName : Name) : Bool :=
  declName == ``Array.getInternal || declName == ``Array.uget ||
  declName == ``Array.getInternalBorrowed || declName == ``Array.ugetBorrowed

/-- Types whose values cannot refer to anything a caller holds. -/
def isScalarType (type : Expr) : Bool :=
  match (peelMarks type).1.getAppFn with
  | .const n _ => [``Nat, ``Int, ``Bool, ``Unit, ``PUnit, ``Char, ``UInt8, ``UInt16, ``UInt32, ``UInt64,
      ``USize, ``Int8, ``Int16, ``Int32, ``Int64, ``ISize, ``Float, ``Float32, ``Ordering, ``Decidable,
      ``lcErased].contains n
  | .sort _ => true
  | _ => false

def isScalarResult (type : Expr) : Bool :=
  isScalarType type.getForallBody

/-- Stores that replace one element: with `isElementRead`, the two halves of taking one out. -/
def isElementStore (declName : Name) : Bool :=
  declName == ``Array.set || declName == ``Array.uset

def getContract? (declName : Name) : CoreM (Option Contract) := do
  if let some c := (cacheExt.getState (← getEnv)).contracts.find? declName then
    return c
  if let some c := primContract? declName then
    unless statesContract (← getEnv) declName do return some c
  let c ← try withOwnNames (computeContract declName) catch _ => pure none
  modifyEnv (cacheExt.modifyState · fun s => { s with contracts := s.contracts.insert declName c })
  return c

/-- The contract of a primitive that is taken on trust, from its signature or from the table. -/
def trustedContract? (declName : Name) : CoreM (Option Contract) := do
  let env ← getEnv
  if uniquePrimAttr.hasTag env declName then
    return (← getContract? declName).filter (·.trusted)
  let some c := primContract? declName | return none
  if statesContract env declName then return none
  return some c

/-- Whether a string is the name of a uniqueness marker: of a contract (`uniq:`) or of a claim. -/
def isMarkerName (s : String) : Bool :=
  s.startsWith "uniq:" || s.startsWith "claim:"

/--
Whether each call of `declName` returns a value of its own, so that two identical calls must stay
two calls.
-/
def hasUniqueResult (declName : Name) : CoreM Bool := do
  if compiler.unique.unsafeMerge.get (← getOptions) then return false
  if declName == ``UniqueTask.take || declName == ``UniqueTask.spawn || declName == ``Task.spawnUnique then
    return true
  let env ← getEnv
  if let some b := (cacheExt.getState env).uniqueResults.find? declName then return b
  let b ← match env.find? declName with
    | some info =>
      let body := (markedType env info).getForallBody
      pure (body.find? fun e => (annotation? `unique e).isSome).isSome <||>
        body.getUsedConstants.anyM defMentionsMark
    | none => pure false
  modifyEnv (cacheExt.modifyState · fun s => { s with uniqueResults := s.uniqueResults.insert declName b })
  return b

/--
Declarations whose compiled code asks for a unique value: it holds a contract marker or a claim,
or calls something that asks. Inlining one of them brings the demand along.
-/
builtin_initialize demandExt : TagDeclarationExtension ←
  mkTagDeclarationExtension (asyncMode := .sync)

/--
Whether a function of this type asks its caller for a unique value: `@*` in a parameter. A marked
result whose head is a definition counts, since it may unfold to a function, as a state monad
does.
-/
partial def demandsUnique (type : Expr) : CoreM Bool := do
  match type with
  | .forallE _ d b _ =>
    if (d.find? fun e => (annotation? `unique e).isSome).isSome then return true
    if (← d.getUsedConstants.anyM defMentionsMark) then return true
    demandsUnique b
  | .mdata _ e => demandsUnique e
  | _ =>
    match type.getAppFn with
    | .const n _ =>
      if ((← getEnv).find? n).any (· matches .defnInfo ..) then mentionsMarkDeep type else return false
    | _ => return false

/--
The imported declarations that ask for a unique value: those recorded as asking where they were
compiled (`demandExt`) and those whose recorded signature (`uniqueSigExt`) asks. Worked out once,
when the imports are loaded, because the question is put for every call in every batch.
-/
builtin_initialize importedAskExt : PersistentEnvExtension Unit Unit NameSet ←
  registerPersistentEnvExtension {
    mkInitial := pure {}
    addImportedFn := fun _ => ImportM.runCoreM do
      let env ← getEnv
      let mut s : NameSet := {}
      for entries in (demandExt.toEnvExtension.getState env).importedEntries do
        for n in entries do
          s := s.insert n
      for entries in (uniqueSigExt.toEnvExtension.getState env).importedEntries do
        for (n, type) in entries do
          if (← demandsUnique type) then s := s.insert n
      return s
    addEntryFn := fun s _ => s
    exportEntriesFn := fun _ => #[]
    asyncMode := .local
  }

/-- The declarations that ask for a unique value, as far as they are known when a batch is compiled. -/
structure Asking where
  imported : NameSet
  /-- Declarations of this module recorded as asking. -/
  tags : NameSet
  /-- The recorded signatures of this module. -/
  sigs : NameMap Expr

def getAsking : CoreM Asking := do
  let env ← getEnv
  return {
    imported := importedAskExt.getState env
    tags := demandExt.getState env
    sigs := uniqueSigExt.getState (asyncMode := .sync) env }

/-- `asks`, for all but the declarations of this module that have a recorded signature. -/
def Asking.asksPlain (a : Asking) (declName : Name) : Bool :=
  declName == ``dbgTraceIfShared || a.imported.contains declName || a.tags.contains declName

/-- Whether a call of `declName` is a reason to check the code around it. -/
def Asking.asks (a : Asking) (declName : Name) : CoreM Bool := do
  if a.asksPlain declName then return true
  match a.sigs.find? declName with
  | some type => demandsUnique type
  | none => return false

/-- Whether `e` names a declaration that asks. -/
def Asking.asksIn (a : Asking) (e : Expr) : CoreM Bool := do
  let plain := e.find? fun
    | .const n _ => a.asksPlain n
    | _ => false
  if plain.isSome then return true
  if a.sigs.isEmpty then return false
  e.getUsedConstants.anyM a.asks

def setBatch (declNames : Array Name) : CoreM Unit :=
  modifyEnv (cacheExt.modifyState · fun s => { s with batch := declNames, batchDemands? := none })

/--
Whether the source of the batch being compiled has a mark in a signature, calls something that
asks for a unique value, or makes a claim. Only then do identical allocations have to stay apart:
code that asks for no unique value is compiled as if this feature did not exist.
-/
def batchDemands : CoreM Bool := do
  let env ← getEnv
  let cache := cacheExt.getState env
  if let some b := cache.batchDemands? then return b
  let asking ← getAsking
  let mut b := false
  for n in cache.batch do
    let base := (Compiler.isUnsafeRecName? n).getD n
    if Secret.isSecretFn env base || (secretSigExt.find? env base).isSome then
      b := true
      break
    let some info := env.find? (Compiler.mkUnsafeRecName n) <|> env.find? n | continue
    if (← mentionsMarkDeep (markedType env info)) then
      b := true
      break
    if let some value := info.value? (allowOpaque := true) then
      if (← asking.asksIn value) then
        b := true
        break
  modifyEnv (cacheExt.modifyState · fun s => { s with batchDemands? := some b })
  return b

end Lean.Compiler.LCNF.Uniqueness
