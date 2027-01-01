/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
module

prelude
public import Lean.EnvExtension
import Init.Data.String.TakeDrop

/-!
# `@[secret]` declaration tables

Shared environment extensions read by both the mono-phase secrecy/uniqueness checks and the
impure/C lowering passes (`ExpandResetReuse`, `ExplicitRC`, `ExtractClosed`, `SimpleGroundExpr`,
`EmitC`). See `doc/dev/secret.md`.
-/

public section

namespace Lean.Compiler.LCNF.Secret

/-- Inductive/structure or opaque types marked `@[secret]`. -/
builtin_initialize secretTypeExt : TagDeclarationExtension ←
  mkTagDeclarationExtension (asyncMode := .sync)

/-- Functions marked `@[secret]`. -/
builtin_initialize secretFnExt : TagDeclarationExtension ←
  mkTagDeclarationExtension (asyncMode := .sync)

/-- Optional epilogue stack-scrub byte count on `@[secret (scrub := N)]` functions. -/
builtin_initialize secretScrubExt : MapDeclarationExtension Nat ←
  mkMapDeclarationExtension (asyncMode := .sync)

/-- Inferred `@pub` parameter flags for compiler-synthesized helpers tagged in `secretFnExt`. -/
builtin_initialize secretHelperParamPubExt : MapDeclarationExtension (Array Bool) ←
  mkMapDeclarationExtension (asyncMode := .sync)

def isSecretType (env : Environment) (typeName : Name) : Bool :=
  secretTypeExt.isTagged env typeName

/-- Whether any `@[secret]` type is registered locally or in an imported module. -/
def hasAnySecretType (env : Environment) : Bool :=
  !(secretTypeExt.getState env).isEmpty || checkMods 0
where
  checkMods (modIdx : Nat) : Bool :=
    if modIdx >= env.header.moduleData.size then false
    else if !(secretTypeExt.getModuleEntries env modIdx).isEmpty then true
    else checkMods (modIdx + 1)
  termination_by env.header.moduleData.size - modIdx

def isSecretCtor (env : Environment) (ctorName : Name) : Bool :=
  match ctorName with
  | .str p _ => secretTypeExt.isTagged env p
  | _ => false

def isSecretFn (env : Environment) (declName : Name) : Bool :=
  secretFnExt.isTagged env declName

def getSecretScrubBytes? (env : Environment) (declName : Name) : Option Nat :=
  secretScrubExt.find? env declName

def getSecretHelperParamPub? (env : Environment) (declName : Name) : Option (Array Bool) :=
  secretHelperParamPubExt.find? env declName

/--
Whether `declName` is compiled as constant-time code: a `@[secret]` function, or a helper the
compiler made from one (`f._redArg`, `f._lam_0`, `f._boxed`, a specialization `g._at_.f.spec_0`).

The name alone decides nothing. A declaration the user wrote (one the environment has a constant
for) counts only if it is tagged `@[secret]` itself, whatever it is called; so does every helper the
secrecy check tagged. Any other name must be compiler-made, and must lead back to a tagged function
through compiler-made components only: stripping `_`-prefixed components and `spec_n` from the end,
or taking the caller that follows an `_at_`.
-/
def isSecretFnOrHelper (env : Environment) (declName : Name) : Bool :=
  isSecretFn env declName ||
    (!env.contains declName && (go declName || callers declName.components))
where
  /-- `n` is tagged, or is compiler-made and its last component is: strip it and look again. -/
  go : Name → Bool
    | .anonymous => false
    | n@(.str p s) =>
      isSecretFn env n ||
        (!env.contains n && (s.startsWith "_" || s.startsWith "spec_") && go p)
    | n@(.num ..) => isSecretFn env n
  mkName (cs : List Name) : Name :=
    cs.foldl (init := .anonymous) fun acc c =>
      match c with
      | .str .anonymous s => .str acc s
      | .num .anonymous k => .num acc k
      | _ => acc ++ c
  /-- The callers a specialization was made in: what follows each `_at_`. -/
  callers : List Name → Bool
    | [] => false
    | `_at_ :: rest => go (mkName rest) || callers rest
    | _ :: rest => callers rest

end Lean.Compiler.LCNF.Secret
