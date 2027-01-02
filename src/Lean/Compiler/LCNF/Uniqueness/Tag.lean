/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
module

prelude
public import Lean.Compiler.LCNF.CompilerM
public import Lean.Compiler.LCNF.Uniqueness.Contract
import Lean.Compiler.LCNF.InferType
import Lean.Compiler.LCNF.MonoTypes
import Lean.Compiler.LCNF.ToImpureType
import Init.Data.String.Basic

/-!
# Contract markers and their tags

A marker is `dbgTraceIfShared tag x`. The tag names the declaration and the binder whose contract
the value `x` has to meet, and optionally a position below that binder:

    uniq:f/xs        the parameter `xs` of `f`
    uniq:f/result    the result of `f`
    uniq:f/xs#1.0    child 0 of child 1 of the declared shape of `xs`

Positions appear when a marker meets a constructor (`pushMarker?`).
-/

public section

namespace Lean.Compiler.LCNF.Uniqueness

/--
How a binder is named in messages and marker tags. A tag is read back by name, so a name that
could be taken for something else there is replaced by the binder's position: `result` (the tag of
the declaration's result), a name with a character the tag's syntax uses, and a name that another
binder of the same declaration (`binders`) also has.
-/
def binderLabel (binder : Name) (index : Nat) (binders : Array Name := #[]) : String :=
  let s := toString binder
  let ownName := !binder.isAnonymous && !binder.hasMacroScopes && s != "result"
    && !(s.any fun c => c == '#' || c == '/' || c == ' ')
    && (binders.filter (· == binder)).size ≤ 1
  if ownName then s else s!"argument {index + 1}"

structure Tag where
  decl : Name
  /-- `binderLabel` of a parameter, or `result`. -/
  label : String
  /-- Children to descend through in the binder's declared shape. -/
  path : Array Nat := #[]
  deriving Inhabited

namespace Tag

def ofParam (declName : Name) (label : String) : Tag := { decl := declName, label }
def ofResult (declName : Name) : Tag := { decl := declName, label := "result" }

protected def toString (t : Tag) : String :=
  let path := t.path.foldl (init := "") fun acc i => acc ++ (if acc.isEmpty then "#" else ".") ++ toString i
  s!"uniq:{t.decl}/{t.label}{path}"

def parse? (s : String) : Option Tag :=
  if s.startsWith "uniq:" then
    -- The declaration's name is everything before the last `/`.
    let (decl?, rest) := (s.drop 5).toString.foldl (init := (none, "")) fun (decl?, label) c =>
      if c == '/' then
        (some (match decl? with | some d => d ++ "/" ++ label | none => label), "")
      else (decl?, label.push c)
    let (label, path, cur, inPath) :=
      rest.foldl (init := ("", (#[] : Array Nat), 0, false)) fun (label, path, cur, inPath) c =>
        if !inPath then
          if c == '#' then (label, path, 0, true) else (label.push c, path, cur, false)
        else if c == '.' then (label, path.push cur, 0, true)
        else (label, path, cur * 10 + (c.toNat - '0'.toNat), true)
    let path := if inPath then path.push cur else path
    decl?.map fun d => { decl := d.toName, label, path }
  else none

/-- The declared shape the tagged value has to meet. -/
def shape? (t : Tag) : CoreM (Option TShape) := do
  let some c ← getContract? t.decl | return none
  let ts? := if t.label == "result" then some c.result else
    c.params.size.fold (init := none) fun i _ acc =>
      if binderLabel c.binderNames[i]! i c.binderNames == t.label then some c.params[i]! else acc
  return ts?.map fun ts => t.path.foldl (init := ts) fun ts i =>
    match ts with
    | .node _ kids => kids[i]?.getD .plain
    | _ => .plain

end Tag

private def typeLevel (type : Expr) : CompilerM Level := do
  match (← InferType.Pure.getLevel? type |>.run {}) with
  | some u => return u.dec.getD .zero
  | none => return .zero

/-- The string literal and the call that make up a marker around `y`. -/
def mkMarkerValue (tag : Tag) (y : FVarId) (type : Expr) :
    CompilerM (LetDecl .pure × LetValue .pure) := do
  let str ← mkAuxLetDecl (.lit (.str tag.toString))
  let u ← typeLevel type
  return (str, .const ``dbgTraceIfShared [u] #[.type type, .fvar str.fvarId, .fvar y])

/--
A marker around a constructor application moves to the fields that carry a mark:

    let r  := C a b                         let a' := dbgTraceIfShared "uniq:f/x#0" a
    let r' := dbgTraceIfShared "uniq:f/x" r   ↦   let r' := C a' b

The cell itself is new, so nothing is asked of it. Without this a marker left by an inlined
function hides the constructor from every later `cases`, and the pair a monadic action returns
is built only to be taken apart.
-/
private def pushMarkerCore (decl : LetDecl .pure) : CompilerM (Option (Array (CodeDecl .pure))) := do
  let .const ``dbgTraceIfShared _ #[_, .fvar tagVar, .fvar r] := decl.value | return none
  let some (.lit (.str tagStr)) ← findLetValue? (pu := .pure) tagVar | return none
  let some tag := Tag.parse? tagStr | return none
  let some rDecl ← findLetDecl? (pu := .pure) r | return none
  let .const ctorName us args := rDecl.value | return none
  let some (.ctorInfo ctor) := (← getEnv).find? ctorName | return none
  unless args.size == ctor.numParams + ctor.numFields do return none
  let some ts ← tag.shape? | return none
  -- For each field: the tag its value has to meet, if any.
  let mut fieldTags : Array (Option Tag) := Array.replicate ctor.numFields none
  let self? ← match (← hasTrivialStructure? ctor.induct) with
    | some info => pure (some info)
    | none => hasTrivialImpureStructure? ctor.induct
  if let some info := self? then
    -- The structure is its one relevant field, and so is its shape.
    fieldTags := fieldTags.set! info.fieldIdx (some tag)
  else
    let .node _ kids := ts | return none
    let some layout ← getLayout? ctor.induct | return none
    let some fields := layout.fields? ctorName | return none
    for h : j in *...ctor.numFields do
      let kid? := match fields[j]? with
        | some (.param i) => some i
        | some (.marked k) => some (layout.numParams + k)
        | _ => none
      if let some kid := kid? then
        if (kids[kid]?.getD .plain).hasMark then
          fieldTags := fieldTags.set! j (some { tag with path := tag.path.push kid })
  let mut decls : Array (CodeDecl .pure) := #[]
  let mut args := args
  for h : j in *...ctor.numFields do
    let some fieldTag := fieldTags[j]! | continue
    let .fvar a := args[ctor.numParams + j]! | continue
    let type ← getType a
    let (str, value) ← mkMarkerValue fieldTag a type
    let marked ← mkLetDecl (← getBinderName a) type value
    decls := decls.push (.let str) |>.push (.let marked)
    args := args.set! (ctor.numParams + j) (.fvar marked.fvarId)
  let decl ← decl.updateValue (.const ctorName us args)
  return some (decls.push (.let decl))

@[inherit_doc pushMarkerCore, inline]
def pushMarker? (decl : LetDecl .pure) : CompilerM (Option (Array (CodeDecl .pure))) := do
  -- Asked of every `let` the simplifier visits.
  unless decl.value matches .const ``dbgTraceIfShared .. do return none
  pushMarkerCore decl

end Lean.Compiler.LCNF.Uniqueness
