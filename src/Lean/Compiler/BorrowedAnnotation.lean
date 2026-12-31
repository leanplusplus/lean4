/-
Copyright (c) 2020 Microsoft Corporation. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Leonardo de Moura
-/
module

prelude
public import Lean.Expr
public import Lean.Util.ReplaceExpr
public import Lean.Util.FindExpr
public import Lean.EnvExtension
public import Lean.Syntax

public section
namespace Lean

def markBorrowed (e : Expr) : Expr :=
  mkAnnotation `borrowed e

def isMarkedBorrowed (e : Expr) : Bool :=
  annotation? `borrowed e |>.isSome

/-- `@* T`: a value with exactly one reference. Like `@&`, an annotation the kernel does not see. -/
def markUnique (e : Expr) : Expr :=
  mkAnnotation `unique e

def isMarkedUnique (e : Expr) : Bool :=
  annotation? `unique e |>.isSome

/-- `@*? T`: unique if the caller's arguments marked the same way are. -/
def markUniqueIf (e : Expr) : Expr :=
  mkAnnotation `uniqueIf e

def isMarkedUniqueIf (e : Expr) : Bool :=
  annotation? `uniqueIf e |>.isSome

/-- `@pub T`: public (non-secret) parameter or result in a `@[secret]` declaration. -/
def markPublic (e : Expr) : Expr :=
  mkAnnotation `pub e

def isMarkedPublic (e : Expr) : Bool :=
  annotation? `pub e |>.isSome

/-- Removes every `@pub` mark in `e`, leaving `@*` and `@*?` intact. -/
partial def Expr.erasePublicMarks (e : Expr) : Expr :=
  e.replace fun e =>
    if isMarkedPublic e then some e.mdataExpr!.erasePublicMarks else none

/-- Removes every `@*` and `@*?` mark in `e`, leaving `@pub` intact. -/
partial def Expr.eraseOnlyUniqueMarks (e : Expr) : Expr :=
  e.replace fun e =>
    if isMarkedUnique e || isMarkedUniqueIf e then some e.mdataExpr!.eraseOnlyUniqueMarks else none

/-- Removes every `@*`, `@*?`, and `@pub` mark in `e`. -/
partial def Expr.eraseUniqueMarks (e : Expr) : Expr :=
  e.replace fun e =>
    if isMarkedUnique e || isMarkedUniqueIf e || isMarkedPublic e then
      some e.mdataExpr!.eraseUniqueMarks
    else
      none

/--
A type as it is inferred for a value, in contrast to a type somebody wrote: a mark at its head is
dropped, with every mark below that head. A contract is part of a signature only where the
signature states it, so the type of `f x` must not repeat the mark on the result of `f`.
-/
def Expr.dropInferredUniqueMarks (e : Expr) : Expr :=
  if isMarkedUnique e || isMarkedUniqueIf e || isMarkedPublic e then
    e.eraseUniqueMarks
  else if isMarkedBorrowed e &&
      (isMarkedUnique e.mdataExpr! || isMarkedUniqueIf e.mdataExpr! || isMarkedPublic e.mdataExpr!) then
    e.eraseUniqueMarks
  else
    e

/--
`after` is `before` with its metavariables assigned. Removes the marks of `after` in the positions
that were a metavariable in `before`: those parts were inferred, not written.
-/
partial def Expr.eraseUniqueMarksAtHoles (before after : Expr) : Expr :=
  if !before.hasExprMVar then after
  else if before.getAppFn.isMVar then after.eraseUniqueMarks
  else match before, after with
    | .forallE _ d₁ b₁ _, .forallE _ d₂ b₂ _ =>
      after.updateForallE! (eraseUniqueMarksAtHoles d₁ d₂) (eraseUniqueMarksAtHoles b₁ b₂)
    | .lam _ d₁ b₁ _, .lam _ d₂ b₂ _ =>
      after.updateLambdaE! (eraseUniqueMarksAtHoles d₁ d₂) (eraseUniqueMarksAtHoles b₁ b₂)
    | .app f₁ a₁, .app f₂ a₂ =>
      after.updateApp! (eraseUniqueMarksAtHoles f₁ f₂) (eraseUniqueMarksAtHoles a₁ a₂)
    | .mdata _ e₁, .mdata _ e₂ => after.updateMData! (eraseUniqueMarksAtHoles e₁ e₂)
    | _, _ => after

def Expr.hasUniqueMarks (e : Expr) : Bool :=
  (e.find? fun e => isMarkedUnique e || isMarkedUniqueIf e).isSome

def Expr.hasPublicMarks (e : Expr) : Bool :=
  (e.find? isMarkedPublic).isSome

def Expr.hasCompilerMarks (e : Expr) : Bool :=
  (e.find? fun e => isMarkedUnique e || isMarkedUniqueIf e || isMarkedPublic e).isSome

/-- Whether `e` contains a function type that carries a `@*` or `@*?` mark, on it or inside it. -/
def Expr.hasMarkedArrow (e : Expr) : Bool :=
  e.hasUniqueMarks && (e.find? fun e =>
    (e.isForall && e.hasUniqueMarks) ||
    ((isMarkedUnique e || isMarkedUniqueIf e) && e.consumeMData.isForall)).isSome

/--
The binder of the signature `type` whose type holds a mark that nothing reads, the anonymous name
for the result. The uniqueness check reads a mark on a parameter and on the result of a
declaration, also on a type argument there (`Array (@* ByteArray)`), but not one in the type of a
function that is passed or stored as a value.
-/
def Expr.inertUniqueMark? : Expr → Option Name
  | .forallE n d b _ => if d.hasMarkedArrow then some n else b.inertUniqueMark?
  | e => if e.hasMarkedArrow then some .anonymous else none

/-- The task primitives: the check knows their callback by name, and their signature states it. -/
def isUniqueCallbackPrim (declName : Name) : Bool :=
  declName == `Task.spawnUnique || declName == `UniqueTask.spawn ||
  declName == `BaseIO.asTaskUnique || declName == `EIO.asTaskUnique || declName == `IO.asTaskUnique

def inertUniqueMarkMsg (binder : Name) : String :=
  let loc := if binder.isAnonymous || binder.hasMacroScopes then "" else s!" (in the type of `{binder}`)"
  s!"`@*` inside a function type is not checked yet{loc}: a function that is passed or stored as a value takes shared arguments. Remove the mark, or put it on a parameter or on the result of a definition"

/--
The signature of a definition as it was written, with its `@*` and `@*?` marks. The type the
environment holds for the definition has none: type checking, unification and every tactic see
the plain type, and only the uniqueness check reads this. A mark kept in the type itself would be
seen by everything that compares types.
-/
builtin_initialize uniqueSigExt : MapDeclarationExtension Expr ←
  mkMapDeclarationExtension (exportEntriesFn := fun _ s =>
    -- A private definition can be called from code that another module inlines.
    let ents := s.toArray
    { exported := ents, server := ents, «private» := ents })

/--
The signature of a definition as it was written, with its `@pub` marks. Like `uniqueSigExt`, the
environment's type holds none so type checking, unification, and tactics see the plain type.
-/
builtin_initialize secretSigExt : MapDeclarationExtension Expr ←
  mkMapDeclarationExtension (exportEntriesFn := fun _ s =>
    let ents := s.toArray
    { exported := ents, server := ents, «private» := ents })

/--
Where the file being elaborated names declarations that have a recorded signature: by the
declaration named, the declaration whose body names it and the place. Read only to give a
contract error the position of a call.
-/
builtin_initialize uniqueCallSiteExt : EnvExtension (NameMap (Array (Name × Syntax.Range))) ←
  registerEnvExtension (pure {}) (asyncMode := .local)

def recordUniqueCallSite (env : Environment) (declName within : Name) (range : Syntax.Range) :
    Environment :=
  uniqueCallSiteExt.modifyState env fun m =>
    m.insert declName (((m.find? declName).getD #[]).push (within, range))

/-- The type of `info` with the uniqueness marks its declaration wrote. -/
def markedType (env : Environment) (info : ConstantInfo) : Expr :=
  (uniqueSigExt.find? env info.name).getD info.type

/-- The type of `info` with the `@pub` marks its declaration wrote. -/
def secretMarkedType (env : Environment) (info : ConstantInfo) : Expr :=
  (secretSigExt.find? env info.name).getD info.type

/--
`decl` without `@*`, `@*?`, or `@pub` marks in the types of what it declares, together with the
uniqueness-marked and `@pub`-marked signatures of its definitions.
-/
def Declaration.takeCompilerMarks (decl : Declaration) :
    Declaration × Array (Name × Expr) × Array (Name × Expr) :=
  match decl with
  | .defnDecl val =>
    if val.type.hasCompilerMarks then
      let u := if val.type.hasUniqueMarks then #[(val.name, val.type.erasePublicMarks)] else #[]
      let s := if val.type.hasPublicMarks then #[(val.name, val.type)] else #[]
      (.defnDecl { val with type := val.type.eraseUniqueMarks, value := val.value.eraseUniqueMarks }, u, s)
    else (decl, #[], #[])
  | .opaqueDecl val =>
    if val.type.hasCompilerMarks then
      let u := if val.type.hasUniqueMarks then #[(val.name, val.type.erasePublicMarks)] else #[]
      let s := if val.type.hasPublicMarks then #[(val.name, val.type)] else #[]
      (.opaqueDecl { val with type := val.type.eraseUniqueMarks, value := val.value.eraseUniqueMarks }, u, s)
    else (decl, #[], #[])
  | .mutualDefnDecl vals =>
    if vals.any (·.type.hasCompilerMarks) then
      (.mutualDefnDecl (vals.map fun val =>
          { val with type := val.type.eraseUniqueMarks, value := val.value.eraseUniqueMarks }),
        vals.toArray.filterMap fun val =>
          if val.type.hasUniqueMarks then some (val.name, val.type.erasePublicMarks) else none,
        vals.toArray.filterMap fun val =>
          if val.type.hasPublicMarks then some (val.name, val.type) else none)
    else (decl, #[], #[])
  | .thmDecl val =>
    if val.type.hasCompilerMarks then
      (.thmDecl { val with type := val.type.eraseUniqueMarks }, #[], #[])
    else (decl, #[], #[])
  | .axiomDecl val =>
    if val.type.hasCompilerMarks then
      (.axiomDecl { val with type := val.type.eraseUniqueMarks }, #[], #[])
    else (decl, #[], #[])
  | .inductDecl lparams nparams types isUnsafe =>
    -- A constructor keeps the `@*` marks of its fields in its type and drops `@pub` marks.
    let hasPub := types.any fun t => t.type.hasPublicMarks || t.ctors.any (·.type.hasPublicMarks)
    let uMarked := types.foldl (init := #[]) fun acc type =>
      type.ctors.foldl (init := acc) fun acc ctor =>
        if ctor.type.hasUniqueMarks then acc.push (ctor.name, ctor.type.erasePublicMarks) else acc
    let sMarked := types.foldl (init := #[]) fun acc type =>
      type.ctors.foldl (init := acc) fun acc ctor =>
        if ctor.type.hasPublicMarks then acc.push (ctor.name, ctor.type) else acc
    let decl' := if hasPub then
      .inductDecl lparams nparams (types.map fun t =>
        { t with
          type := t.type.erasePublicMarks
          ctors := t.ctors.map fun c => { c with type := c.type.erasePublicMarks } }) isUnsafe
    else decl
    (decl', uMarked, sMarked)
  | _ => (decl, #[], #[])

def Declaration.takeUniqueMarks (decl : Declaration) : Declaration × Array (Name × Expr) :=
  let (decl', u, _) := decl.takeCompilerMarks
  (decl', u)

end Lean
