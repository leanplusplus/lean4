/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
module

prelude
public import Lean.Compiler.LCNF.CompilerM
public import Lean.Compiler.LCNF.Secret.Basic
import Lean.Compiler.ValueTypeAttr
import Lean.Attributes
import Lean.Compiler.BorrowedAnnotation
import Lean.Compiler.ExternAttr
import Lean.Compiler.LCNF.MonoTypes
import Lean.Compiler.LCNF.NonDowngradeable
import Lean.Compiler.LCNF.Uniqueness.Contract
import Lean.Compiler.LCNF.Uniqueness.Lend
import Lean.Meta.Basic
import Lean.Meta.CompletionName
import Lean.Meta.WHNF
import Lean.Meta.InferType
import Init.Data.CT
import Init.Util
import Init.While

/-!
# `@[secret]` attribute registration and declaration contracts

Registers the `@[secret]` (and `@[secret scrub]`) attribute on fixed-layout types and function
declarations, provides built-in contracts for `CT.*` and `SecretBuffer.*` (which are compiled by
`stage0` before `@[secret]` and `@pub` exist), and validates that every declaration taking or
returning a `@[secret]` heap type uses `@*` unique ownership or `@&` non-escaping lending.
-/

public section

namespace Lean.Compiler.LCNF.Secret

/--Secrecy contract of a function: which parameters and whether the return value are `@pub`. -/
structure SecretSig where
  paramPub : Array Bool
  paramNames : Array Name
  resultPub : Bool
  /-- The result carries an explicit `@pub`, which the body has to justify. -/
  resultMarkedPub : Bool := false
  deriving Inhabited

/-- Built-in `@[secret]` functions defined in `Init.Data.CT`. -/
def isBuiltinSecretFn (declName : Name) : Bool :=
  declName == ``CT.barrier64 || declName == ``CT.mask64 ||
  declName == ``CT.select64 || declName == ``CT.isZero64 ||
  declName == ``SecretBuffer.alloc || declName == ``SecretBuffer.size ||
  declName == ``SecretBuffer.uget || declName == ``SecretBuffer.uset ||
  declName == ``SecretBuffer.ctEq || declName == ``SecretBuffer.wipe

/-- Whether `declName` is marked `@[secret]` or is a built-in constant-time primitive. -/
def isEffectiveSecretFn (env : Environment) (declName : Name) : Bool :=
  isSecretFn env declName || isBuiltinSecretFn declName

/-- Whether `typeName` is a `@[secret]` type or `SecretBuffer`. -/
def isSecretTypeOrBuf (env : Environment) (typeName : Name) : Bool :=
  isSecretType env typeName || typeName == ``SecretBuffer || typeName == ``SecretBufferPointed

/--
`@[secret]` functions whose bodies explicitly declassify every return path (such as `feCtEq`), so
their return value carries `.pub` taint when called from other `@[secret]` functions.
-/
builtin_initialize secretPubResultExt : TagDeclarationExtension ←
  mkTagDeclarationExtension (asyncMode := .sync)

def builtinSecretSig? (declName : Name) : Option SecretSig :=
  if declName == ``CT.barrier64 then
    some { paramPub := #[false], paramNames := #[`x], resultPub := false }
  else if declName == ``CT.mask64 then
    some { paramPub := #[false], paramNames := #[`bit], resultPub := false }
  else if declName == ``CT.select64 then
    some { paramPub := #[false, false, false], paramNames := #[`m, `a, `b], resultPub := false }
  else if declName == ``CT.isZero64 then
    some { paramPub := #[false], paramNames := #[`x], resultPub := false }
  else if declName == ``SecretBuffer.alloc then
    some { paramPub := #[true], paramNames := #[`cap], resultPub := false }
  else if declName == ``SecretBuffer.size then
    some { paramPub := #[false], paramNames := #[`b], resultPub := true }
  else if declName == ``SecretBuffer.uget then
    some { paramPub := #[false, true], paramNames := #[`b, `i], resultPub := false }
  else if declName == ``SecretBuffer.uset then
    some { paramPub := #[false, true, false], paramNames := #[`b, `i, `v], resultPub := false }
  else if declName == ``SecretBuffer.ctEq then
    some { paramPub := #[false, false], paramNames := #[`a, `b], resultPub := false }
  else if declName == ``SecretBuffer.wipe then
    some { paramPub := #[false], paramNames := #[`b], resultPub := true }
  else
    none

private def isFixedWidthScalarConst (n : Name) : Bool :=
  n == ``UInt8 || n == ``UInt16 || n == ``UInt32 || n == ``UInt64 || n == ``USize ||
  n == ``Int8 || n == ``Int16 || n == ``Int32 || n == ``Int64 || n == ``ISize ||
  n == ``Bool || n == ``Char || n == ``Unit || n == ``PUnit

private def isDynamicContainerConst (n : Name) : Bool :=
  n == ``ByteArray || n == ``Array || n == ``String || n == ``FloatArray ||
  n == ``List || n == ``Subarray

structure PeelInfo where
  expr : Expr
  hasUnique : Bool := false
  hasUniqueIf : Bool := false
  hasBorrowed : Bool := false
  hasPub : Bool := false

/-- Peel `@*`, `@*?`, `@&`, and `@pub` annotations in any order from the head of `e`. -/
partial def peelAllMarks (e : Expr) (acc : PeelInfo := { expr := e }) : PeelInfo :=
  if let some t := annotation? `unique e then
    peelAllMarks t { acc with expr := t, hasUnique := true }
  else if let some t := annotation? `uniqueIf e then
    peelAllMarks t { acc with expr := t, hasUniqueIf := true }
  else if let some t := annotation? `borrowed e then
    peelAllMarks t { acc with expr := t, hasBorrowed := true }
  else if let some t := annotation? `pub e then
    peelAllMarks t { acc with expr := t, hasPub := true }
  else
    { acc with expr := e }

/-- Run `MetaM` without disturbing the compiler's `NameGenerator` or environment caches. -/
def withIsolatedMeta (x : MetaM α) : CoreM α := do
  let ngen ← getNGen
  let env ← getEnv
  try x.run' finally
    setNGen ngen
    setEnv env

private def isEnumInductive (env : Environment) (ind : InductiveVal) : Bool :=
  ind.ctors.all fun c =>
    match env.find? c with
    | some (.ctorInfo ci) => ci.numFields == 0
    | _ => false

/-- Validate that a field of a `@[secret]` type has a fixed, zeroizable layout. -/
private partial def checkFixedSecretFieldType (selfIndName : Name) (origFieldType : Expr)
    (t : Expr) : MetaM Unit := do
  let p := peelAllMarks t
  if (← Meta.isProp p.expr) then return
  match p.expr.getAppFn with
  | .const n _ =>
    let env ← getEnv
    if isFixedWidthScalarConst n then
      return
    if isDynamicContainerConst n then
      throwError "cannot mark `{.ofConstName selfIndName}` as `@[secret]`: field of type `{origFieldType}` uses variable-capacity container `{.ofConstName n}`, which may reallocate without zeroizing old memory; use fixed-capacity `SecretBuffer` instead"
    if n == ``Nat || n == ``Int then
      throwError "cannot mark `{.ofConstName selfIndName}` as `@[secret]`: field of type `{origFieldType}` uses arbitrary-precision `{.ofConstName n}`; use fixed-width `UInt64` or `SecretBuffer` instead"
    if n == ``SecretBuffer || n == ``SecretBufferPointed || n == selfIndName || isSecretType env n then
      return
    match env.find? n with
    | some (.defnInfo _) =>
      if let some unfolded ← Meta.withTransparency .all (Meta.unfoldDefinition? p.expr) then
        checkFixedSecretFieldType selfIndName origFieldType unfolded
      else
        throwError "cannot mark `{.ofConstName selfIndName}` as `@[secret]`: unsupported field type `{origFieldType}`"
    | some (.inductInfo ind) =>
      if isEnumInductive env ind then return
      throwError "cannot mark `{.ofConstName selfIndName}` as `@[secret]`: field type `{origFieldType}` is not a fixed-width scalar, `@[secret]` type, or `SecretBuffer`"
    | _ =>
      throwError "cannot mark `{.ofConstName selfIndName}` as `@[secret]`: unsupported field type `{origFieldType}`"
  | .forallE .. =>
    throwError "cannot mark `{.ofConstName selfIndName}` as `@[secret]`: function/closure field `{origFieldType}` cannot be deterministically zeroized"
  | _ =>
    throwError "cannot mark `{.ofConstName selfIndName}` as `@[secret]`: unsupported field type `{origFieldType}`"

private def validateSecretInductive (declName : Name) (ind : InductiveVal) : AttrM Unit := do
  if isDynamicContainerConst declName then
    throwError "cannot mark `{.ofConstName declName}` as `@[secret]`: variable-capacity containers may reallocate without zeroizing old memory; use fixed-capacity `SecretBuffer` instead"
  if ind.numParams > 0 then
    throwError "cannot mark polymorphic type `{.ofConstName declName}` as `@[secret]`: `@[secret]` types must have a fixed compile-time layout"
  if ind.ctors.isEmpty then
    throwError "cannot mark empty type `{.ofConstName declName}` as `@[secret]`"
  withIsolatedMeta do
    for ctorName in ind.ctors do
      let some (.ctorInfo ctor) := (← getEnv).find? ctorName | continue
      Meta.forallTelescope ctor.type fun xs _ => do
        for h : j in ind.numParams...xs.size do
          let fieldType ← xs[j].fvarId!.getType
          checkFixedSecretFieldType declName fieldType fieldType

private def parseSecretAttrArgs (stx : Syntax) : AttrM (Option Nat) := do
  match stx with
  | .missing => return none
  | _ =>
    if stx.getKind == `Lean.Parser.Attr.simple then
      if stx[1].isNone then return none
      let arg := stx[1][0]
      if arg.isIdent then
        if arg.getId == `scrub then
          return some 256
        else
          throwErrorAt arg "Invalid `[secret]` argument `{arg}`: expected `scrub` or stack-scrub byte count"
      else if let some n := arg.isNatLit? <|> (if arg.getNumArgs > 0 then arg[0].isNatLit? else none) then
        if n == 0 then
          throwErrorAt arg "Invalid `[secret]` stack-scrub byte count: must be positive"
        return some n
      else
        throwErrorAt arg "Invalid `[secret]` argument: expected `scrub` or stack-scrub byte count"
    else
      throwErrorAt stx "Invalid `[secret]` attribute syntax"

builtin_initialize
  registerBuiltinAttribute {
    name := `secret
    descr := "confidential constant-time codegen and deterministic zeroization"
    applicationTime := .afterTypeChecking
    add := fun declName stx kind => do
      unless kind == .global do throwAttrMustBeGlobal `secret kind
      if isDynamicContainerConst declName then
        throwError "cannot mark `{.ofConstName declName}` as `@[secret]`: variable-capacity containers may reallocate without zeroizing old memory; use fixed-capacity `SecretBuffer` instead"
      let scrub? ← parseSecretAttrArgs stx
      let env ← getEnv
      let some info := env.find? declName
        | throwError "unknown declaration `{.ofConstName declName}`"
      match info with
      | .inductInfo ind =>
        if scrub?.isSome then
          throwError "`@[secret scrub]` can only be applied to function definitions, not type `{.ofConstName declName}`"
        if isValueType env declName then
          throwError "cannot mark `@[value_type]` `{.ofConstName declName}` as `@[secret]`: `@[value_type]` types lower to plain C structs without zeroization"
        validateSecretInductive declName ind
        modifyEnv (fun env => registerNonDowngradeableType (secretTypeExt.tag env declName) declName)
      | .opaqueInfo val | .axiomInfo val =>
        if val.type.getForallBody == .sort .zero then
          throwError "cannot mark proposition `{.ofConstName declName}` as `@[secret]`"
        else if val.type.getForallBody.isSort then
          if scrub?.isSome then
            throwError "`@[secret scrub]` can only be applied to function definitions, not type `{.ofConstName declName}`"
          if isValueType env declName then
            throwError "cannot mark `@[value_type]` `{.ofConstName declName}` as `@[secret]`: `@[value_type]` types lower to plain C structs without zeroization"
          modifyEnv (fun env => registerNonDowngradeableType (secretTypeExt.tag env declName) declName)
        else
          modifyEnv (secretFnExt.tag · declName)
          if let some n := scrub? then
            modifyEnv (secretScrubExt.insert · declName n)
      | .defnInfo val =>
        if val.type.getForallBody == .sort .zero then
          throwError "cannot mark proposition `{.ofConstName declName}` as `@[secret]`"
        else if val.type.getForallBody.isSort then
          if (val.value.find? fun
              | .const n _ => isDynamicContainerConst n
              | _ => false).isSome then
            throwError "cannot mark `{.ofConstName declName}` as `@[secret]`: variable-capacity containers (`ByteArray`, `Array`, `String`) may reallocate without zeroizing old memory; use fixed-capacity `SecretBuffer` instead"
          throwError "cannot mark type alias `{.ofConstName declName}` as `@[secret]`; declare a fixed-layout `@[secret] structure` or use `SecretBuffer`"
        else
          modifyEnv (secretFnExt.tag · declName)
          if let some n := scrub? then
            modifyEnv (secretScrubExt.insert · declName n)
      | .thmInfo _ =>
        throwError "cannot mark theorem `{.ofConstName declName}` as `@[secret]`"
      | _ =>
        throwError "`@[secret]` can only be applied to fixed-layout types or function declarations"
  }

/-! ## `@pub` signature contracts and `@[secret]` heap-type ownership checks -/

private def computeSecretSig (declName : Name) : MetaM (Option SecretSig) := do
  let env ← getEnv
  let some info := env.find? declName | return none
  let type := secretMarkedType env info
  Meta.forallTelescope type fun xs body => do
    let mut paramPub := #[]
    let mut paramNames := #[]
    for x in xs do
      let ldecl ← x.fvarId!.getDecl
      paramNames := paramNames.push ldecl.userName
      let p := peelAllMarks ldecl.type
      let isErased ← Meta.isTypeFormer x <||> Meta.isProp p.expr
      paramPub := paramPub.push (p.hasPub || isErased)
    let pb := peelAllMarks body
    let bodyIsUnit := pb.expr.isConstOf ``Unit || pb.expr.isConstOf ``PUnit
    let resPub := pb.hasPub || bodyIsUnit || (← Meta.isProp pb.expr)
    return some { paramPub, paramNames, resultPub := resPub, resultMarkedPub := pb.hasPub }

def getSecretSig? (declName : Name) : CoreM (Option SecretSig) := do
  if let some sig := builtinSecretSig? declName then
    return some sig
  try withIsolatedMeta (computeSecretSig declName) catch _ => return none

/--
Whether `typeName` is a `@[secret]` heap object type at runtime (either `SecretBuffer`, a
`@[secret]` `opaque` type, or a `@[secret]` inductive/structure that is neither a nullary enum nor
unboxed to a scalar via `hasTrivialStructure?`).
-/
partial def isSecretHeapConst (typeName : Name) (stack : List Name := []) : CoreM Bool := do
  if typeName == ``SecretBuffer || typeName == ``SecretBufferPointed then
    return true
  if stack.contains typeName then
    return false
  let env ← getEnv
  if isSecretType env typeName then
    match env.find? typeName with
    | some (.opaqueInfo _) | some (.axiomInfo _) => return true
    | some (.inductInfo ind) =>
      if isEnumInductive env ind then return false
      if let some triv ← hasTrivialStructure? typeName then
        let some (.ctorInfo ctor) := env.find? triv.ctorName | return false
        let fieldTypes := getParamTypes ctor.type
        if let some ft := fieldTypes[triv.numParams + triv.fieldIdx]? then
          let p := peelAllMarks ft
          if let .const child _ := p.expr.getAppFn then
            return ← isSecretHeapConst child (typeName :: stack)
          return false
        return false
      return true
    | _ => return false
  return false

/--
Finds a `@[secret]` heap type mentioned inside `type` (unfolding non-secret type definitions such
as `Id`, `IO`, or user `abbrev`s). Runs in `MetaM` inside `withIsolatedMeta`.
-/
partial def findSecretHeapType? (type : Expr) (stack : List Name := []) : MetaM (Option Name) := do
  let p := peelAllMarks type.headBeta
  if (← Meta.isProp p.expr) then return none
  match p.expr with
  | .forallE _ d b _ =>
    if let some n ← findSecretHeapType? d stack then return some n
    if !b.hasLooseBVars then findSecretHeapType? b stack else return none
  | .proj ``Subtype 0 inner =>
    if let .const ``SecretBufferPointed _ := inner.getAppFn then
      return some ``SecretBuffer
    return none
  | _ =>
    let fn := p.expr.getAppFn
    let args := p.expr.getAppArgs
    match fn with
    | .const n _ =>
      if n == ``SecretBuffer || n == ``SecretBufferPointed then
        return some ``SecretBuffer
      if (← liftM (isSecretHeapConst n)) then
        return some n
      for a in args do
        if let some found ← findSecretHeapType? a stack then
          return some found
      let env ← getEnv
      if !stack.contains n && !isFixedWidthScalarConst n then
        if let some (.defnInfo info) := env.find? n then
          if info.type.getForallBody.isSort || args.size > 0 then
            if let some unfolded ← Meta.withTransparency .all (Meta.unfoldDefinition? p.expr) then
              return ← findSecretHeapType? unfolded (n :: stack)
      return none
    | _ => return none

/--
Checks that every `@[secret]` heap type position in `type` is governed by a hard `@*` uniqueness
mark (`isMarkedUnique`, never conditional `@*?` or unannotated shared reference counting).
-/
partial def allSecretHeapHardUnique (type : Expr) (inheritedHard : Bool := false)
    (stack : List Name := []) : MetaM Bool := do
  let p := peelAllMarks type.headBeta
  if p.hasBorrowed then
    -- `@&` is only valid at the top of a parameter binder, handled by the caller.
    return (← findSecretHeapType? p.expr stack).isNone
  let hard := inheritedHard || p.hasUnique
  if (← Meta.isProp p.expr) then return true
  match p.expr with
  | .forallE bName d b _ =>
    let domOk ← do
      let pd := peelAllMarks d
      if pd.hasBorrowed then pure true
      else allSecretHeapHardUnique d false stack
    if !domOk then return false
    if b.hasLooseBVars then
      Meta.withLocalDeclD bName d fun fvar =>
        allSecretHeapHardUnique (b.instantiate1 fvar) false stack
    else
      allSecretHeapHardUnique b false stack
  | .proj ``Subtype 0 inner =>
    if let .const ``SecretBufferPointed _ := inner.getAppFn then
      return hard
    return true
  | _ =>
    let fn := p.expr.getAppFn
    let args := p.expr.getAppArgs
    match fn with
    | .const n _ =>
      if n == ``SecretBuffer || n == ``SecretBufferPointed then
        return hard
      if (← liftM (isSecretHeapConst n)) then
        return hard
      let env ← getEnv
      if !stack.contains n && !isFixedWidthScalarConst n then
        if let some (.defnInfo _) := env.find? n then
          if let some unfolded ← Meta.withTransparency .all (Meta.unfoldDefinition? p.expr) then
            return ← allSecretHeapHardUnique unfolded hard (n :: stack)
      -- Type arguments of inductive containers (`Prod`, `Option`, `Array`, `EST.Out`, ...) require
      -- `@*` on the secret element argument itself (matching `Uniqueness.readType`).
      for a in args do
        unless (← allSecretHeapHardUnique a false stack) do
          return false
      return true
    | _ => return true

/-- Whether `declName` is a compiler-generated auxiliary declaration for an inductive type
(eliminators, `ctorIdx`, `casesOn`, `recOn`, `noConfusion`, and their `_redArg`/`_impl` helpers),
including during `addAndCompile` before `markAuxRecursor` / `addToCompletionBlackList` are applied. -/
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

/-- Whether `declName` is a user declaration whose signature must obey `@*` / `@&` on `@[secret]` types. -/
def isUserCheckedDecl (env : Environment) (declName : Name) : Bool :=
  env.contains declName &&
  !isBuiltinSecretFn declName &&
  !env.isProjectionFn declName &&
  !isInductiveAuxDecl env declName &&
  Meta.allowCompletion env declName

/--
Verify that `decl` never passes or returns a `@[secret]` heap type as a shared reference-counted
value: parameters of `@[secret]` heap types must carry `@*` or `@&` (with `Uniqueness.lendsAt`
confirming `@&` keeps no reference), and return types containing `@[secret]` heap types must carry
`@*`.
-/
private partial def checkSecretOwnershipSigWalk (decl : Decl .pure) (curr : Expr) (idx : Nat)
    (errs : Array MessageData) : MetaM (Array MessageData) := do
  let peeled := peelAllMarks curr
  match peeled.expr with
  | .forallE bName dom body _ =>
    let mut errs := errs
    if let some secName ← findSecretHeapType? dom then
      let p := peelAllMarks dom
      let label := if bName.isAnonymous || bName.isInternal then s!"parameter #{idx + 1}" else s!"`{bName}`"
      if p.hasBorrowed then
        if decl.value matches .code .. && idx < decl.params.size then
          unless (← liftM (Uniqueness.lendsAt {} decl.name idx)) do
            errs := errs.push m!"parameter {label} of `@[secret]` type `{.ofConstName secName}` in `{.ofConstName decl.name}` is marked `@&`, but `{.ofConstName decl.name}` keeps or returns a reference to it"
      else
        unless (← allSecretHeapHardUnique dom false) do
          errs := errs.push m!"parameter {label} of `@[secret]` type `{.ofConstName secName}` in `{.ofConstName decl.name}` must be marked `@*` (unique owner) or `@&` (non-escaping borrow); shared reference-counted `@[secret]` values are forbidden"
    if body.hasLooseBVars then
      Meta.withLocalDeclD bName dom fun fvar =>
        checkSecretOwnershipSigWalk decl (body.instantiate1 fvar) (idx + 1) errs
    else
      checkSecretOwnershipSigWalk decl body (idx + 1) errs
  | _ =>
    let mut errs := errs
    if let some secName ← findSecretHeapType? curr then
      let p := peelAllMarks curr
      if p.hasBorrowed || !(← allSecretHeapHardUnique curr false) then
        errs := errs.push m!"return type of `{.ofConstName decl.name}` contains `@[secret]` type `{.ofConstName secName}` without `@*`; returned `@[secret]` values must be uniquely owned (`@*`)"
    return errs

def checkSecretOwnershipSig (decl : Decl .pure) : CompilerM Bool := do
  let env ← getEnv
  unless isUserCheckedDecl env decl.name do return false
  let some info := env.find? decl.name | return false
  let uType := markedType env info
  let errs ← withIsolatedMeta (checkSecretOwnershipSigWalk decl uType 0 #[])
  for err in errs do
    logError err
  return !errs.isEmpty

/-! ## Fast demand predicates (zero `MetaM` / zero `NGen` on unannotated modules) -/

/-- Pure `Environment` check whether `e` directly names a `@[secret]` type or `SecretBuffer`. -/
partial def exprMentionsSecretType (env : Environment) (e : Expr) (depth : Nat := 0) : Bool :=
  (e.find? fun
    | .const n _ =>
      if isSecretTypeOrBuf env n then true
      else if depth < 4 then
        match env.find? n with
        | some (.defnInfo val) =>
          val.type.getForallBody.isSort && exprMentionsSecretType env val.value (depth + 1)
        | _ => false
      else false
    | _ => false).isSome

def isDeclassifyConst (n : Name) : Bool :=
  n == ``lcDeclassify || n == ``lcDeclassify ++ `_redArg

partial def codeMentionsSecret (env : Environment) (code : Code .pure) : Bool :=
  match code with
  | .let decl k =>
    let inType := exprMentionsSecretType env decl.type
    let inVal := match decl.value with
      | .const f _ _ =>
        isSecretFn env f || isSecretCtor env f || isSecretTypeOrBuf env f ||
        isDeclassifyConst f ||
        f == ``SecretBuffer.alloc || f == ``SecretBuffer.size ||
        f == ``SecretBuffer.uget || f == ``SecretBuffer.uset ||
        f == ``SecretBuffer.ctEq || f == ``SecretBuffer.wipe
      | .proj typeName _ _ => isSecretTypeOrBuf env typeName
      | _ => false
    inType || inVal || codeMentionsSecret env k
  | .fun decl k | .jp decl k =>
    decl.params.any (fun p => exprMentionsSecretType env p.type) ||
    codeMentionsSecret env decl.value || codeMentionsSecret env k
  | .cases c =>
    isSecretTypeOrBuf env c.typeName ||
    exprMentionsSecretType env c.resultType ||
    c.alts.any fun alt => codeMentionsSecret env alt.getCode
  | .jmp .. | .return _ | .unreach _ => false

def declNeedsSecret (env : Environment) (decl : Decl .pure) : Bool :=
  if isInductiveAuxDecl env decl.name then
    false
  else if isSecretFn env decl.name || (secretSigExt.find? env decl.name).isSome then
    true
  else if exprMentionsSecretType env decl.type || decl.params.any (fun p => exprMentionsSecretType env p.type) then
    true
  else if let some info := env.find? decl.name then
    if exprMentionsSecretType env (markedType env info) then
      true
    else
      match decl.value with
      | .code code => codeMentionsSecret env code
      | .extern .. => false
  else
    match decl.value with
    | .code code => codeMentionsSecret env code
    | .extern .. => false

end Lean.Compiler.LCNF.Secret
