/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
module

prelude
public import Lean.Attributes
import Lean.Meta.Basic
import Lean.Meta.WHNF
import Lean.Compiler.LCNF.Secret.Basic

public section

namespace Lean

/-- Maximum number of flattened scalar leaves permitted in a `@[value_type]` struct. -/
def maxValueTypeFields : Nat := 16

/-- Persistent tag extension storing declarations marked `@[value_type]`. -/
builtin_initialize valueTypeExt : TagDeclarationExtension ←
  mkTagDeclarationExtension (asyncMode := .sync)

/--
Returns `true` if `declName` is marked `@[value_type]` or is a built-in value-type struct
(`MutByteSlice`).
-/
def isValueType (env : Environment) (declName : Name) : Bool :=
  valueTypeExt.isTagged env declName || declName.toString == "MutByteSlice"

private def isBuiltinValueScalar (n : Name) : Bool :=
  n == ``UInt8 || n == ``UInt16 || n == ``UInt32 || n == ``UInt64 || n == ``USize ||
  n == ``Float || n == ``Float32 || n == ``Bool

private partial def countValueTypeLeaves (env : Environment) (ty : Expr) (stack : List Name) :
    MetaM (Except String Nat) := do
  let ty ← Meta.whnfD ty
  if ← (Meta.isProp ty <||> Meta.isTypeFormerType ty) then
    return .ok 0
  let fn := ty.getAppFn.consumeMData
  let .const declName _ := fn
    | return .error s!"field type `{ty}` is not a fixed scalar or `@[value_type]` structure"
  if isBuiltinValueScalar declName then
    return .ok 1
  if Compiler.LCNF.Secret.isSecretType env declName then
    return .error s!"`@[secret]` type `{declName}` cannot be lowered to a plain C `@[value_type]` struct"
  if stack.contains declName then
    return .error s!"recursive type `{declName}` cannot be marked `@[value_type]`"
  let some (.inductInfo iv) := env.find? declName
    | return .error s!"field type `{declName}` is not a fixed scalar or `@[value_type]` structure"
  if iv.isRec then
    return .error s!"recursive type `{declName}` cannot be marked `@[value_type]`"
  -- Nullary enum (all constructors have zero relevant fields) counts as 1 scalar leaf.
  if iv.ctors.length > 1 then
    let mut allNullary := true
    for ctorName in iv.ctors do
      let some (.ctorInfo ci) := env.find? ctorName | allNullary := false; break
      let hasRel ← Meta.forallTelescope ci.type fun ps _ => do
        for p in ps[ci.numParams...*] do
          let pt ← p.fvarId!.getType
          if !(← (Meta.isProp pt <||> Meta.isTypeFormerType pt)) then
            return true
        return false
      if hasRel then
        allNullary := false
        break
    if allNullary then
      return .ok 1
    else
      return .error s!"multi-constructor type `{declName}` with fields cannot be inside `@[value_type]`"
  if !isValueType env declName && !stack.isEmpty then
    return .error s!"nested field structure `{declName}` is not marked `@[value_type]`"
  if iv.ctors.length != 1 then
    return .error s!"`{declName}` must have exactly one constructor"
  let some (.ctorInfo ci) := env.find? iv.ctors[0]!
    | return .error s!"missing constructor info for `{declName}`"
  let args := ty.getAppArgs
  if args.size < iv.numParams then
    return .error s!"missing type parameters for `{declName}`"
  let ctorTy := ci.type
  let total : Except String Nat ← Meta.forallTelescope ctorTy fun ps _ => do
    let mut count := 0
    let subst := args.extract 0 iv.numParams
    for p in ps[iv.numParams...*] do
      let pt ← p.fvarId!.getType
      let pt := pt.replaceFVars (ps.extract 0 iv.numParams) subst
      match ← countValueTypeLeaves env pt (declName :: stack) with
      | .error e => return Except.error e
      | .ok k => count := count + k
    return Except.ok count
  match total with
  | .error e => return .error e
  | .ok k =>
    if k > maxValueTypeFields then
      return .error s!"`{declName}` flattens to {k} scalar fields (maximum is {maxValueTypeFields})"
    return .ok k

/--
Marks a non-recursive single-constructor pure-scalar structure (or composition of `@[value_type]`
structures, with at most 16 flattened scalar fields) to lower to a plain by-value C struct with
no `lean_object` header or reference counting across parameters, returns, locals, and loops.
-/
@[builtin_doc]
builtin_initialize
  registerBuiltinAttribute {
    name := `value_type
    descr := "lower a pure-scalar structure to a plain by-value C struct (no lean_object header or RC)"
    applicationTime := .afterTypeChecking
    add := fun declName stx kind => do
      Attribute.Builtin.ensureNoArgs stx
      unless kind == .global do
        throwAttrMustBeGlobal `value_type kind
      let env ← getEnv
      let some (.inductInfo iv) := env.find? declName
        | throwError "invalid `@[value_type]` on `{declName}`: expected a structure or single-constructor inductive"
      if iv.isRec || iv.ctors.length != 1 || iv.numIndices != 0 then
        throwError "invalid `@[value_type]` on `{declName}`: must be a non-recursive, non-indexed single-constructor structure"
      if iv.numParams != 0 then
        throwError "invalid `@[value_type]` on `{declName}`: polymorphic structures are not yet supported"
      if Compiler.LCNF.Secret.isSecretType env declName then
        throwError "invalid `@[value_type]` on `{declName}`: `@[secret]` types cannot be lowered to plain C structs"
      let res ← Meta.MetaM.run' <| countValueTypeLeaves env (mkConst declName) []
      match res with
      | .error msg =>
        throwError "invalid `@[value_type]` on `{declName}`: {msg}"
      | .ok 0 =>
        throwError "invalid `@[value_type]` on `{declName}`: must have at least one scalar field"
      | .ok _ =>
        modifyEnv (valueTypeExt.tag · declName)
  }

end Lean
