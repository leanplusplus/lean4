/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
import Lean.Elab.Command
import Lean.OriginalConstKind
import Lean.Util.CollectAxioms
import Lean.Compiler.ImplementedByAttr
import Lean.Compiler.ExternAttr
import Lean.Compiler.BinCheck.Manifest
import Lean.Compiler.BinCheck.Doit
import Lean.Compiler.BinCheck.Binary
import Lean.Compiler.BinCheck.Audit
import Lean.Compiler.BinCheck.MachOArm64
import Lean.Compiler.BinCheck.Sail.Types
import Lean.Compiler.BinCheck.Sail.DecoderX86
import Lean.Compiler.BinCheck.Sail.ElfExtract
import Lean.Compiler.BinCheck.Sail.Semantics
import Lean.Compiler.BinCheck.Sail.Analyze
import Lean.Compiler.BinCheck.Sail.Soundness

/-!
# Soundness & Hygiene Axiom Gate (`#assert_axioms` / `#assert_all_axioms`)

Mechanically verifies at compile time that:
1. The raw-byte x86-64 Sail-subset soundness theorems (`Lean.Compiler.BinCheck.Sail.sail_taint_sound`,
   `Lean.Compiler.BinCheck.Sail.sail_free_wipe_zero`, `Lean.Compiler.BinCheck.Sail.step_sound`,
   `Lean.Compiler.BinCheck.Sail.exec_postFixpoint_sound`) and all opcode-allowlist facts depend ONLY on
   standard Lean foundational axioms (`propext`, `Quot.sound`, `Classical.choice`).
2. Every declaration across all imported core modules (`Lean.Compiler.BinCheck.Manifest`,
   `Lean.Compiler.BinCheck.Doit`, `Lean.Compiler.BinCheck.Binary`, `Lean.Compiler.BinCheck.Audit`, and
   `Lean.Compiler.BinCheck.Sail.{Types,DecoderX86,ElfExtract,Semantics,Analyze,Soundness}`):
   - depends ONLY on `[propext, Quot.sound, Classical.choice]`, rejecting `sorryAx`,
     `Lean.ofReduceBool`, `Lean.trustCompiler`, and any custom axioms;
   - contains ZERO `unsafe` definitions (which also rejects `partial`);
   - contains ZERO `@[extern]` declarations;
   - contains ZERO `@[implemented_by]` overrides.

(Note: the legacy `objdump`-parsing path in `Audit.lean` still has no soundness theorem;
the kernel-checked soundness proof applies specifically to the zero-`objdump` raw-byte
`Lean.Compiler.BinCheck.Sail.*` pipeline.)
-/

namespace Lean.Compiler.BinCheck.Gate

open Lean Lean.Elab.Command

private def allowedAxioms : List Name :=
  [``propext, ``Quot.sound, ``Classical.choice]

private partial def verifyAxiomsMemo (env : Environment) (checkedEnv : Kernel.Environment)
    (binCheckPrefix : Name) (c : Name) : StateM (NameMap (Option Name)) (Option Name) := do
  if let some res := (← get).find? c then
    return res
  modify (·.insert c none)
  let modNames := env.header.moduleNames
  let isTargetMod : Bool :=
    match env.getModuleIdxFor? c with
    | some idx =>
      if h : idx.toNat < modNames.size then
        binCheckPrefix.isPrefixOf modNames[idx.toNat]
      else true
    | none => false
  let checkExpr (e : Expr) : StateM (NameMap (Option Name)) (Option Name) := do
    for u in e.getUsedConstants do
      if let some bad ← verifyAxiomsMemo env checkedEnv binCheckPrefix u then
        return some bad
    return none
  let bad? : Option Name ←
    match checkedEnv.find? c with
    | some (.axiomInfo v) =>
      if isTargetMod then
        pure (some c)
      else if allowedAxioms.contains c then
        checkExpr v.type
      else if (env.getModuleIdxFor? c).isSome && !(Lean.getOriginalConstKind? env c matches some .axiom) then
        checkExpr v.type
      else
        pure (some c)
    | some (.defnInfo v)   => do match ← checkExpr v.type with | some b => pure (some b) | none => checkExpr v.value
    | some (.thmInfo v)    => do match ← checkExpr v.type with | some b => pure (some b) | none => checkExpr v.value
    | some (.opaqueInfo v) => do match ← checkExpr v.type with | some b => pure (some b) | none => checkExpr v.value
    | some (.quotInfo _)   => pure none
    | some (.ctorInfo v)   => checkExpr v.type
    | some (.recInfo v)    => checkExpr v.type
    | some (.inductInfo v) => do
      if let some b ← checkExpr v.type then
        pure (some b)
      else
        let mut badCtor : Option Name := none
        for ctor in v.ctors do
          if badCtor.isNone then
            badCtor ← verifyAxiomsMemo env checkedEnv binCheckPrefix ctor
        pure badCtor
    | none => pure (some c)
  modify (·.insert c bad?)
  return bad?

private def isAutoCtorIdx (env : Environment) (declName : Name) : Bool :=
  let checked := (env.setExporting false).checked.get
  match declName with
  | .str p s =>
    if s == "ctorIdx" then
      (checked.find? p matches some (.inductInfo _)) &&
      Lean.Compiler.getImplementedBy? env declName == some (.str declName "_impl")
    else if s == "_impl" then
      match p with
      | .str indName s2 => s2 == "ctorIdx" && (checked.find? indName matches some (.inductInfo _))
      | _ => false
    else false
  | _ => false

private def checkDeclFast (env : Environment) (declName : Name) (ci : ConstantInfo)
    (badAx? : Option Name) : Option String :=
  if isAutoCtorIdx env declName then
    if let some bad := badAx? then
      some s!"{declName}: forbidden axiom `{bad}`"
    else
      none
  else if ci.isUnsafe then
    some s!"{declName}: uses `unsafe` (or `partial`)"
  else if Lean.isExtern env declName then
    some s!"{declName}: uses `@[extern]`"
  else if let some impl := Lean.Compiler.getImplementedBy? env declName then
    some s!"{declName}: uses `@[implemented_by {impl}]`"
  else if let some bad := badAx? then
    some s!"{declName}: forbidden axiom or unloaded target declaration `{bad}`"
  else
    none

/-- `#assert_axioms <decl>` fails elaboration if `<decl>` uses `sorryAx`, extra axioms,
    `unsafe`, `@[extern]`, or `@[implemented_by]`. -/
elab "#assert_axioms " id:ident : command => do
  let env ← getEnv
  let declName ← liftCoreM <| Lean.Elab.realizeGlobalConstNoOverloadWithInfo id
  let some ci := env.find? declName
    | throwError "declaration `{declName}` not found"
  let checkedEnv := (env.setExporting false).checked.get
  let badAx? := (verifyAxiomsMemo env checkedEnv `Lean.Compiler.BinCheck declName).run' {}
  if let some err := checkDeclFast env declName ci badAx? then
    throwError "axiom gate failed: {err}"

/-- `#assert_all_axioms <Prefix>` fails elaboration if ANY declaration in any imported module
    whose name begins with `<Prefix>` uses `sorryAx`, extra axioms, `unsafe`, `@[extern]`,
    or `@[implemented_by]`. -/
elab "#assert_all_axioms " ns:ident : command => do
  let env ← getEnv
  let prefixName := ns.getId
  let modNames := env.header.moduleNames
  let modData := env.header.moduleData
  let mut targets : Array (Name × ConstantInfo) := #[]
  for h : i in 0...modNames.size do
    let modName := modNames[i]
    if prefixName.isPrefixOf modName then
      if h2 : i < modData.size then
        for ci in modData[i].constants do
          targets := targets.push (modName, ci)
  if targets.isEmpty then
    throwError "axiom gate failed: no declarations found under module prefix `{prefixName}`"
  let checkedEnv := (env.setExporting false).checked.get
  let results : Array (Option Name) :=
    (targets.mapM fun ((_, ci) : Name × ConstantInfo) => verifyAxiomsMemo env checkedEnv prefixName ci.name).run' {}
  let mut failures : Array String := #[]
  for h : j in 0...targets.size do
    let (modName, ci) := targets[j]
    let badAx? := results[j]!
    if let some err := checkDeclFast env ci.name ci badAx? then
      failures := failures.push s!"[{modName}] {err}"
  if !failures.isEmpty then
    let report := String.intercalate "\n  - " failures.toList
    throwError "axiom gate failed ({failures.size} violation(s) across {targets.size} declarations under `{prefixName}`):\n  - {report}"

-- Enforce axioms and hygiene on the opcode-allowlist classification facts:
#assert_axioms Lean.Compiler.BinCheck.Doit.doitX86_rejects_div_lock_simd
#assert_axioms Lean.Compiler.BinCheck.Doit.doitX86_rejects_non_doit_scalar
#assert_axioms Lean.Compiler.BinCheck.Doit.doitX86_accepts_2026_02_23_additions
#assert_axioms Lean.Compiler.BinCheck.Doit.ditArm64_rejects_udiv_atomic_neon
#assert_axioms Lean.Compiler.BinCheck.Doit.ditArm64_rejects_non_dit_structural
#assert_axioms Lean.Compiler.BinCheck.Doit.ditArm64_accepts_2026_09_additions
#assert_axioms Lean.Compiler.BinCheck.Doit.structural_disjoint_vendor_lists
#assert_axioms Lean.Compiler.BinCheck.Doit.doitX86_implies_not_div_atomic_simd
#assert_axioms Lean.Compiler.BinCheck.Doit.ditArm64_implies_not_div_atomic_simd

-- Enforce axioms and hygiene on the Sail-subset non-circular soundness theorems:
#assert_axioms Lean.Compiler.BinCheck.Sail.init_relCompat
#assert_axioms Lean.Compiler.BinCheck.Sail.relCompat_mono
#assert_axioms Lean.Compiler.BinCheck.Sail.step_sound
#assert_axioms Lean.Compiler.BinCheck.Sail.exec_postFixpoint_sound
#assert_axioms Lean.Compiler.BinCheck.Sail.sail_taint_sound
#assert_axioms Lean.Compiler.BinCheck.Sail.sail_free_wipe_zero
#assert_axioms Lean.Compiler.BinCheck.Sail.sail_stack_wipe_zero

-- Enforce full module-wide hygiene across Manifest, Doit, Binary, Audit, and Sail core:
#assert_all_axioms Lean.Compiler.BinCheck

end Lean.Compiler.BinCheck.Gate
