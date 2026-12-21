/-
Copyright (c) 2026 Lean FRO, LLC. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
module

prelude
public import Lean.EnvExtension

public section

namespace Lean.Compiler.LCNF

/--
Persistent environment extension recording type names whose unique (`@*`) ownership is
non-downgradeable: handles of these types may never be shared via root `inc`, hoisted into
persistent globals, or captured in closures, and must hold exclusive ownership when dropped.

In pure Layer 1 (`uniqueness`), no types are registered by default (`isNonDowngradeable` returns
`false` for all built-in types). Downstream attributes or extensions may register types via
`registerNonDowngradeableType` or `registerNonDowngradeableTypePredicate`.
-/
builtin_initialize nonDowngradeableTypeExt : SimplePersistentEnvExtension Name NameSet ←
  registerSimplePersistentEnvExtension {
    addImportedFn := fun as => as.foldl (init := {}) fun acc a => a.foldl (init := acc) (·.insert ·)
    addEntryFn := (·.insert ·)
    asyncMode := .sync
  }

/-- Mark `typeName` as having non-downgradeable unique ownership in `env`. -/
def registerNonDowngradeableType (env : Environment) (typeName : Name) : Environment :=
  nonDowngradeableTypeExt.addEntry env typeName

private builtin_initialize nonDowngradeablePredsRef : IO.Ref (Array (Environment → Name → Bool)) ←
  IO.mkRef #[]

/--
Register an environment predicate for non-downgradeable types (for example from a
`builtin_initialize` block of a downstream compiler attribute).
-/
def registerNonDowngradeableTypePredicate (pred : Environment → Name → Bool) : IO Unit :=
  nonDowngradeablePredsRef.modify (·.push pred)

private unsafe def evalNonDowngradeablePredsUnsafe (env : Environment) (typeName : Name) : Bool :=
  let preds := unsafeBaseIO nonDowngradeablePredsRef.get
  preds.any (fun p => p env typeName)

@[implemented_by evalNonDowngradeablePredsUnsafe]
private opaque evalNonDowngradeablePreds (env : Environment) (typeName : Name) : Bool

private unsafe def hasNonDowngradeablePredsUnsafe : Bool :=
  !(unsafeBaseIO nonDowngradeablePredsRef.get).isEmpty

@[implemented_by hasNonDowngradeablePredsUnsafe]
private opaque hasNonDowngradeablePreds : Bool

/-- Return `true` iff any non-downgradeable types or predicates are active in `env`. -/
def hasAnyNonDowngradeableTypes (env : Environment) : Bool :=
  !(nonDowngradeableTypeExt.getState env).isEmpty || hasNonDowngradeablePreds

/-- Return `true` iff `typeName` has non-downgradeable ownership in `env`. -/
def isNonDowngradeable (env : Environment) (typeName : Name) : Bool :=
  (nonDowngradeableTypeExt.getState env).contains typeName ||
  evalNonDowngradeablePreds env typeName

/-- Return `true` iff `ctorName` is a constructor of a non-downgradeable inductive type in `env`. -/
def isNonDowngradeableCtor (env : Environment) (ctorName : Name) : Bool :=
  match env.find? ctorName with
  | some (.ctorInfo cv) => isNonDowngradeable env cv.induct
  | _ => false

/-- Return `true` iff the head constant of LCNF mono type `ty` is non-downgradeable in `env`. -/
def isNonDowngradeableMonoType (env : Environment) (ty : Expr) : Bool :=
  match ty.consumeMData.getAppFn.consumeMData with
  | .const n _ => isNonDowngradeable env n
  | _ => false

/-- Return `true` iff the result type of LCNF mono function type `ty` is non-downgradeable in `env`. -/
def isNonDowngradeableMonoResult (env : Environment) (ty : Expr) : Bool :=
  isNonDowngradeableMonoType env ty.getForallBody

end Lean.Compiler.LCNF
