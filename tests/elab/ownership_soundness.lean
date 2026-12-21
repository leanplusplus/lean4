import Lean.Compiler.LCNF.OwnershipCheck
import Lean.Compiler.LCNF.Types
import Lean.Compiler.LCNF.PhaseExt
import Lean.Compiler.LCNF.Internalize
import Lean.Compiler.LCNF.Verification.OwnershipSoundness
import Lean.Elab.Command

/-!
# Layer 1 Mechanized Soundness & Direct Single-Checker Correspondence Tests (`OwnershipSoundness`)

1. Verifies `#print axioms` (`0` `sorry`, strictly `[propext, Classical.choice, Quot.sound]`) across
   `ownership_check_sound`, `ownership_check_memory_safe`, `ownership_check_total_safety`, positive
   execution proofs, and negative-control theorems `neg_control_E0001`–`neg_control_E0008`.
2. Exercises real compiled `Lean.Compiler.LCNF.Decl .impure` declarations (clean, `reset`/`reuse`/
   `isShared`/`oset`/`del`, indirect `.fvar` closure calls, and all `Ownership.mutate` fault
   injections including `papcapture` and `osetborrow`) through the production single-checker bridge
   `Ownership.translateToCore` + `Verification.checkFnDecl` and `Ownership.checkDecl`, plus
   concrete execution on `ImpureSemantics.stepsN`.
3. Regression-tests all 4 adversarial soundness bugs (`OwnerCount.conflict` at `jp`, promoted child
   after parent move, non-single-owner `inc 2` on projected child, and borrowed call argument live
   across consuming `fap`), verifying rejection by both `Ownership.checkDecl` and
   `Verification.checkFnDecl` and witnessing concrete `.stuck` execution on `ImpureSemantics.stepsN`.
-/

section AxiomAudit

open Lean.Compiler.LCNF.Verification

/-- info: 'Lean.Compiler.LCNF.Verification.ownership_check_sound' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms ownership_check_sound

/-- info: 'Lean.Compiler.LCNF.Verification.ownership_check_memory_safe' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms ownership_check_memory_safe

/--
info: 'Lean.Compiler.LCNF.Verification.ownership_check_total_safety' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
-/
#guard_msgs in
#print axioms ownership_check_total_safety

/--
info: 'Lean.Compiler.LCNF.Verification.positive_bumpFresh_accepted_and_executes' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
-/
#guard_msgs in
#print axioms positive_bumpFresh_accepted_and_executes

/--
info: 'Lean.Compiler.LCNF.Verification.positive_takeFstClean_accepted' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
-/
#guard_msgs in
#print axioms positive_takeFstClean_accepted

/--
info: 'Lean.Compiler.LCNF.Verification.positive_resetDiamond_accepted' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
-/
#guard_msgs in
#print axioms positive_resetDiamond_accepted

/--
info: 'Lean.Compiler.LCNF.Verification.positive_mutatingLoop_accepted_and_executes' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
-/
#guard_msgs in
#print axioms positive_mutatingLoop_accepted_and_executes

/-- info: 'Lean.Compiler.LCNF.Verification.neg_control_E0001' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms neg_control_E0001

/-- info: 'Lean.Compiler.LCNF.Verification.neg_control_E0002' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms neg_control_E0002

/-- info: 'Lean.Compiler.LCNF.Verification.neg_control_E0003' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms neg_control_E0003

/-- info: 'Lean.Compiler.LCNF.Verification.neg_control_E0004' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms neg_control_E0004

/-- info: 'Lean.Compiler.LCNF.Verification.neg_control_E0005' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms neg_control_E0005

/-- info: 'Lean.Compiler.LCNF.Verification.neg_control_E0006' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms neg_control_E0006

/-- info: 'Lean.Compiler.LCNF.Verification.neg_control_E0007' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms neg_control_E0007

/-- info: 'Lean.Compiler.LCNF.Verification.neg_control_E0008' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms neg_control_E0008

end AxiomAudit

/-! ## Direct Correspondence Against Real Compiled `Lean.Compiler.LCNF` Declarations -/

namespace CorrespondenceTest

structure CorrespBox where
  a : UInt64
  b : UInt64

structure CorrespPair where
  fst : @* CorrespBox
  snd : @* CorrespBox

structure CorrespLocked where
  v : UInt64
  w : UInt64

open Lean Elab Command in
#eval show CommandElabM Unit from do
  modifyEnv (Lean.Compiler.LCNF.registerNonDowngradeableType · ``CorrespLocked)

@[noinline] def correspIdBox (x : UInt64) : @* CorrespBox :=
  { a := x, b := x }

@[noinline] def correspAlloc (x : UInt64) : @* CorrespBox :=
  { a := x, b := x + 1 }

@[noinline] def correspConsume (b : @* CorrespBox) : @* CorrespBox :=
  { b with a := b.a + 1 }

@[noinline] def correspBump (x : UInt64) : @* CorrespBox :=
  let b := correspAlloc x
  { b with a := b.a + 1 }

@[noinline] def correspBorrowRead (b : @& CorrespBox) : UInt64 :=
  b.a + b.b

@[noinline] def correspTakeFst (p : @* CorrespPair) : @* CorrespBox :=
  correspConsume p.fst

@[noinline] def correspBranchUse (flag : Bool) (b : @* CorrespBox) : UInt64 :=
  if flag then b.a else b.b

@[noinline] def correspMergeAfterIf (flag : Bool) (b : @* CorrespBox) : UInt64 :=
  let n : UInt64 := if flag then 1 else 2
  n + b.a

@[noinline] def correspLockedRead (k : @* CorrespLocked) : UInt64 :=
  k.v

@[noinline] def correspLockedId (k : @* CorrespLocked) : @* CorrespLocked :=
  k

@[noinline] def correspUpdatePair (flag : Bool) (p : @* CorrespPair) (x : UInt64) : @* CorrespPair :=
  if flag then
    { p with fst := correspAlloc x }
  else
    { p with snd := correspAlloc x }

@[noinline] def correspIndirectApply (f : @* CorrespBox → UInt64) (b : @* CorrespBox) : UInt64 :=
  f b

@[noinline] def correspSinkPair (p : CorrespPair) : UInt64 :=
  p.fst.a

@[noinline] def correspConsumePair (p : @* CorrespPair) : @* CorrespPair :=
  p

@[noinline] def correspBorrowAndConsumePair (x : @& CorrespBox) (p : @* CorrespPair) : UInt64 :=
  x.a + p.snd.a

open Lean
open Lean.Compiler
open Lean.Compiler.LCNF
open Lean.Compiler.LCNF.Verification

private def hasErrCode (errs : Array String) (code : String) : Bool :=
  errs.any fun s => (s.splitOn s!"[{code}]").length > 1

private def boolFalseCtor : CtorInfo :=
  { name := ``Bool.false, cidx := 0, size := 0, usize := 0, ssize := 0 }

private def boolTrueCtor : CtorInfo :=
  { name := ``Bool.true, cidx := 1, size := 0, usize := 0, ssize := 0 }

private def boxCtorInfo : CtorInfo :=
  { name := ``CorrespBox.mk, cidx := 0, size := 0, usize := 0, ssize := 16 }

#eval show CoreM Unit from do
  let loadDecl (n : Name) : CoreM (LCNF.Decl .impure) := do
    let some d ← getLocalImpureDecl? n
      | throwError m!"missing compiled impure decl {n}"
    return d

  let dIdBox ← loadDecl ``correspIdBox
  let dAlloc ← loadDecl ``correspAlloc
  let dConsume ← loadDecl ``correspConsume
  let dBump ← loadDecl ``correspBump
  let dBorrow ← loadDecl ``correspBorrowRead
  let dTakeFst ← loadDecl ``correspTakeFst
  let dBranch ← loadDecl ``correspBranchUse
  let dMerge ← loadDecl ``correspMergeAfterIf
  let dLocked ← loadDecl ``correspLockedRead
  let dLockedId ← loadDecl ``correspLockedId
  let dUpdatePair ← loadDecl ``correspUpdatePair
  let dIndirect ← loadDecl ``correspIndirectApply
  let dSinkPair ← loadDecl ``correspSinkPair
  let dBorrowConsume ← loadDecl ``correspBorrowAndConsumePair

  CompilerM.run (phase := .impure) do
    let checkBothClean (d : LCNF.Decl .impure) : CompilerM Ownership.TranslatedDecl := do
      let d ← d.internalize
      let (realErrs, _, _) ← Ownership.checkDecl d (forceTrack := true)
      unless realErrs.isEmpty do
        throwError m!"Ownership.checkDecl unexpectedly rejected {d.name}: {realErrs}"
      let tr ← Ownership.translateToCore d
      let verifErrs := Verification.checkFnDecl tr.isNonDowngradeable tr.layouts tr.prog tr.fn false
      unless verifErrs.isEmpty do
        throwError m!"Verification.checkFnDecl unexpectedly rejected {d.name}: {repr verifErrs}"
      return tr

    let checkSyntheticReject (d : LCNF.Decl .impure) (expectedStr : String)
        (expectedCode : Verification.ErrCode) : CompilerM Ownership.TranslatedDecl := do
      let (realErrs, _, _) ← Ownership.checkDecl d (forceTrack := true)
      unless hasErrCode realErrs expectedStr do
        throwError m!"expected Ownership.checkDecl [{expectedStr}] on {d.name}, got {realErrs}"
      let tr ← Ownership.translateToCore d
      let verifErrs := Verification.checkFnDecl tr.isNonDowngradeable tr.layouts tr.prog tr.fn false
      unless verifErrs.any (·.code == expectedCode) do
        throwError m!"expected Verification.checkFnDecl {repr expectedCode} on {d.name}, got {repr verifErrs}"
      return tr

    -- 1. Clean correspondence across all 13 compiled declarations (including `ExpandResetReuse`
    --    `isShared`/`resetjp`/`reusejp`/`oset`/`del` in `correspUpdatePair` and `.fvar` indirect
    --    application in `correspIndirectApply`):
    let trIdBox ← checkBothClean dIdBox
    let _ ← checkBothClean dAlloc
    let _ ← checkBothClean dConsume
    let _ ← checkBothClean dBump
    let _ ← checkBothClean dBorrow
    let _ ← checkBothClean dTakeFst
    let _ ← checkBothClean dBranch
    let _ ← checkBothClean dMerge
    let _ ← checkBothClean dLocked
    let _ ← checkBothClean dLockedId
    let _ ← checkBothClean dUpdatePair
    let _ ← checkBothClean dIndirect
    let _ ← checkBothClean dSinkPair
    let _ ← checkBothClean dBorrowConsume

    -- Concrete execution of production `Ownership.translateToCore` output for `correspIdBox 10`:
    let idParamId := trIdBox.fn.params[0]!.id
    match stepsN trIdBox.prog 30 (mkEntryState trIdBox.fn [] [(idParamId, .scalar 10)]) with
    | .halted (.ptr (.heap _)) _ => pure ()
    | other => throwError m!"unexpected execution result for translated correspIdBox: {repr other}"

    -- 2. Direct pre-expand `LetValue.isShared` + `LetValue.reset` + `LetValue.reuse` + `Code.del`
    --    synthetic `Decl .impure` correspondence AND concrete `ImpureSemantics.stepsN` execution:
    do
      let pBox : LCNF.Param .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `b, type := ImpureType.object, own := .shared }
      let pVal : LCNF.Param .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `v, type := ImpureType.uint64, own := .shared }
      let shDecl : LCNF.LetDecl .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `sh, type := ImpureType.uint8,
          value := .isShared pBox.fvarId }
      let tokDecl : LCNF.LetDecl .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `tok, type := ImpureType.object,
          value := .reset 0 pBox.fvarId }
      let reusedDecl : LCNF.LetDecl .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `reused, type := ImpureType.object,
          value := .reuse tokDecl.fvarId boxCtorInfo false #[], own := .unique }
      let freshDecl : LCNF.LetDecl .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `fresh, type := ImpureType.object,
          value := .ctor boxCtorInfo #[], own := .unique }
      let fastArm : LCNF.Code .impure :=
        .let tokDecl (.let reusedDecl
          (.sset reusedDecl.fvarId 0 0 pVal.fvarId ImpureType.uint64 (.return reusedDecl.fvarId)))
      let slowArm : LCNF.Code .impure :=
        .dec pBox.fvarId 1 false false none
          (.let freshDecl
            (.sset freshDecl.fvarId 0 0 pVal.fvarId ImpureType.uint64 (.return freshDecl.fvarId)))
      let rawBody : LCNF.Code .impure :=
        .let shDecl (.cases ⟨``Bool, ImpureType.object, shDecl.fvarId,
          #[.ctorAlt boolFalseCtor fastArm, .ctorAlt boolTrueCtor slowArm]⟩)
      let dRawReset : LCNF.Decl .impure := {
        name := `_test_raw_reset_reuse
        levelParams := []
        type := ImpureType.object
        params := #[pBox, pVal]
        resultOwn := .unique
        value := .code rawBody
        inlineAttr? := none
      }
      let (rErrs, _, _) ← Ownership.checkDecl dRawReset (forceTrack := true)
      unless rErrs.isEmpty do
        throwError m!"Ownership.checkDecl unexpectedly rejected _test_raw_reset_reuse: {rErrs}"
      let trReset ← Ownership.translateToCore dRawReset
      let vErrs := Verification.checkFnDecl trReset.isNonDowngradeable trReset.layouts trReset.prog trReset.fn false
      unless vErrs.isEmpty do
        throwError m!"Verification.checkFnDecl unexpectedly rejected _test_raw_reset_reuse: {repr vErrs}"
      let bId := trReset.fn.params[0]!.id
      let vId := trReset.fn.params[1]!.id
      let cellUnique : ObjCell :=
        { alive := true, header := .heapRC 1, tag := 0, fields := [], bytes := List.replicate 16 0 }
      let cellShared : ObjCell :=
        { alive := true, header := .heapRC 2, tag := 0, fields := [], bytes := List.replicate 16 0 }
      -- Exclusive (`rc = 1`) takes in-place `reset`/`reuse` fast path (reusing heap addr `0`):
      match stepsN trReset.prog 30 (mkEntryState trReset.fn [cellUnique] [(bId, .ptr (.heap 0)), (vId, .scalar 77)]) with
      | .halted (.ptr (.heap 0)) _ => pure ()
      | other => throwError m!"expected fast-path in-place reuse at addr 0, got {repr other}"
      -- Shared (`rc = 2`) takes slow path (`dec` + fresh `ctor` at heap addr `1`):
      match stepsN trReset.prog 30 (mkEntryState trReset.fn [cellShared] [(bId, .ptr (.heap 0)), (vId, .scalar 77)]) with
      | .halted (.ptr (.heap 1)) _ => pure ()
      | other => throwError m!"expected slow-path fresh allocation at addr 1, got {repr other}"

    -- 3. Fault-injection correspondence across all `Ownership.mutate` fault kinds (`E0001`–`E0008`
    --    including `papcapture` and `osetborrow`):
    let checkBothReject (base : LCNF.Decl .impure) (fault : String)
        (expectedStr : String) (expectedCode : Verification.ErrCode) : CompilerM Unit := do
      let d ← base.internalize
      let .code body := d.value | throwError "expected code"
      let nonDownVars ← Ownership.collectNonDowngradeableVars d body
      let tracked := Ownership.collectTrackedVars d nonDownVars body
      let (body', changed) ← Ownership.mutate fault d tracked body
      unless changed do
        throwError m!"Ownership.mutate {fault} did not fire on {d.name}"
      let dMut := { d with value := .code body' }
      let (realErrs, _, _) ← Ownership.checkDecl dMut (forceTrack := true)
      unless hasErrCode realErrs expectedStr do
        throwError m!"expected Ownership.checkDecl [{expectedStr}] on {d.name}/{fault}, got {realErrs}"
      let trMut ← Ownership.translateToCore dMut
      let verifErrs := Verification.checkFnDecl trMut.isNonDowngradeable trMut.layouts trMut.prog trMut.fn false
      unless verifErrs.any (·.code == expectedCode) do
        throwError m!"expected Verification.checkFnDecl {repr expectedCode} on {d.name}/{fault}, got {repr verifErrs}"

    checkBothReject dTakeFst "useaftermove" "E0001" .E0001
    checkBothReject dBranch "dupdec" "E0002" .E0002
    checkBothReject dConsume "rootinc" "E0003" .E0003
    checkBothReject dLocked "rootinc" "E0003" .E0003
    checkBothReject dBorrow "writeborrow" "E0004" .E0004
    checkBothReject dBorrow "retborrow" "E0005" .E0005
    checkBothReject dLockedId "papcapture" "E0005" .E0005
    checkBothReject dTakeFst "osetborrow" "E0006" .E0006
    checkBothReject dTakeFst "dropinc" "E0006" .E0006
    checkBothReject dBranch "dropdec" "E0007" .E0007
    checkBothReject dMerge "branchdec" "E0008" .E0008

    -- 4. Regression Suite for All 4 Adversarial Soundness Repros (#101):
    let advLayouts : LayoutEnv :=
      [ ("Box",  { fields := [], numBytes := 16 })
      , ("Pair", { fields := [(.obj "Box", .unique), (.obj "Box", .unique)], numBytes := 0 }) ]
    let mkPairHeap : Heap :=
      [ { alive := true, header := .heapRC 1, tag := 0, fields := [], bytes := List.replicate 16 7 }
      , { alive := true, header := .heapRC 1, tag := 0, fields := [], bytes := List.replicate 16 9 }
      , { alive := true, header := .heapRC 1, tag := 0, fields := [.ptr (.heap 0), .ptr (.heap 1)], bytes := [] } ]

    -- Repro 1 (`OwnerCount.conflict` at `jp` merge: borrowed param `b` `inc 1` on `Bool.false`,
    -- untouched on `Bool.true`, merged at `jp`, then `dec b 1` / `return b`):
    do
      let pFlag : LCNF.Param .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `flag, type := ImpureType.uint8, own := .shared }
      let pBorrow : LCNF.Param .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `b, type := ImpureType.object, own := .borrowed }
      let zDecl : LCNF.LetDecl .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `z, type := ImpureType.uint64, value := .lit (.uint64 0) }
      let jpDec : LCNF.FunDecl .impure :=
        ⟨← mkFreshFVarId, `jDec, #[], ImpureType.uint64,
          .dec pBorrow.fvarId 1 false false none (.let zDecl (.return zDecl.fvarId))⟩
      let bodyDec : LCNF.Code .impure :=
        .jp jpDec (.cases ⟨``Bool, ImpureType.uint64, pFlag.fvarId, #[
          .ctorAlt boolFalseCtor (.inc pBorrow.fvarId 1 false false (.jmp jpDec.fvarId #[])),
          .ctorAlt boolTrueCtor (.jmp jpDec.fvarId #[])
        ]⟩)
      let dRepro1Dec : LCNF.Decl .impure := {
        name := `_repro1_conflict_dec, levelParams := [], type := ImpureType.uint64,
        params := #[pFlag, pBorrow], resultOwn := .shared, value := .code bodyDec, inlineAttr? := none
      }
      let _ ← checkSyntheticReject dRepro1Dec "E0008" .E0008

      let jpRet : LCNF.FunDecl .impure :=
        ⟨← mkFreshFVarId, `jRet, #[], ImpureType.object, .return pBorrow.fvarId⟩
      let bodyRet : LCNF.Code .impure :=
        .jp jpRet (.cases ⟨``Bool, ImpureType.object, pFlag.fvarId, #[
          .ctorAlt boolFalseCtor (.inc pBorrow.fvarId 1 false false (.jmp jpRet.fvarId #[])),
          .ctorAlt boolTrueCtor (.jmp jpRet.fvarId #[])
        ]⟩)
      let dRepro1Ret : LCNF.Decl .impure := {
        name := `_repro1_conflict_ret, levelParams := [], type := ImpureType.object,
        params := #[pFlag, pBorrow], resultOwn := .shared, value := .code bodyRet, inlineAttr? := none
      }
      let _ ← checkSyntheticReject dRepro1Ret "E0008" .E0008

      -- Concrete `ImpureSemantics` witness: caller lends `b` (`rc = 1`) on `flag = 1` (`Bool.true`),
      -- `repro1` drops `b` without having `inc`'d it, and caller's read hits `.stuck .useAfterFree`:
      let fnRepro1Callee := translateRawLCNFDecl {
        name := "repro1Callee"
        params := [{ id := 1, ty := .scalar, own := .shared }, { id := 2, ty := .obj "Box", own := .borrowed }]
        resultOwn := .shared
        resultTy := .scalar
        body := .jpDecl 10 []
          (.dec 2 1 false (.letDecl 3 .shared .scalar (.litNat 0) (.returnVar 3)))
          (.cases 1 (.cons (.ctorAlt 0 (.inc 2 1 false (.jmp 10 [])))
                    (.cons (.defaultAlt (.jmp 10 [])) .nil)))
      }
      let fnRepro1Caller := translateRawLCNFDecl {
        name := "repro1Caller"
        params := [{ id := 1, ty := .obj "Box", own := .unique }]
        resultOwn := .shared
        resultTy := .scalar
        body :=
          .letDecl 2 .shared .scalar (.litNat 1)
          (.letDecl 3 .shared .scalar (.fap "repro1Callee" [.var 2, .var 1])
          (.letDecl 4 .shared .scalar (.sproj 0 1)
          (.dec 1 1 false (.returnVar 4))))
      }
      let boxHeap : Heap :=
        [{ alive := true, header := .heapRC 1, tag := 0, fields := [], bytes := List.replicate 16 5 }]
      match stepsN [fnRepro1Callee, fnRepro1Caller] 30 (mkEntryState fnRepro1Caller boxHeap [(1, .ptr (.heap 0))]) with
      | .stuck .useAfterFree => pure ()
      | other => throwError m!"expected Repro 1 ImpureSemantics .stuck .useAfterFree, got {repr other}"

    -- Repro 2 (Promoted child stays `@*` after parent is moved:
    -- `a := oproj 0 p; inc a 1; _ := correspSinkPair p; return a` with `resultOwn := .unique`):
    do
      let pPair : LCNF.Param .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `p, type := ImpureType.object, own := .unique }
      let aDecl : LCNF.LetDecl .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `a, type := ImpureType.object,
          value := .oproj 0 pPair.fvarId, own := .unique }
      let sinkCall : LCNF.LetDecl .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `_u, type := ImpureType.uint64,
          value := .fap ``correspSinkPair #[.fvar pPair.fvarId], own := .shared }
      let body2 : LCNF.Code .impure :=
        .let aDecl (.inc aDecl.fvarId 1 false false (.let sinkCall (.return aDecl.fvarId)))
      let dRepro2 : LCNF.Decl .impure := {
        name := `_repro2_promoted_parent_moved, levelParams := [], type := ImpureType.object,
        params := #[pPair], resultOwn := .unique, value := .code body2, inlineAttr? := none
      }
      let _ ← checkSyntheticReject dRepro2 "E0006" .E0006

      -- Concrete `ImpureSemantics` witness: `retainSink` moves `p` into a live container (so `p`
      -- remains alive holding 1 ref to `a`, giving `rc(a) = 2`), and mutating the supposedly-`@*`
      -- returned `a` via `sset` hits `.stuck .aliasedMutation`:
      let fnRetainPair := translateRawLCNFDecl {
        name := "retainPair"
        params := [{ id := 1, ty := .obj "Pair", own := .shared }]
        resultOwn := .shared
        resultTy := .obj "Pair"
        body := .returnVar 1
      }
      let fnRepro2 := translateRawLCNFDecl {
        name := "repro2MutateAfterMove"
        params := [{ id := 1, ty := .obj "Pair", own := .unique }]
        resultOwn := .unique
        resultTy := .obj "Box"
        body :=
          .letDecl 2 .unique (.obj "Box") (.oproj 0 1)
          (.inc 2 1 false
          (.letDecl 3 .shared (.obj "Pair") (.fap "retainPair" [.var 1])
          (.letDecl 4 .shared .scalar (.litNat 99)
          (.sset 2 0 4
          (.dec 3 1 false (.returnVar 2))))))
      }
      let r2Errs := Verification.checkFnDecl (fun _ => false) advLayouts [fnRetainPair, fnRepro2] fnRepro2 false
      unless r2Errs.any (·.code == .E0006) do
        throwError m!"expected Verification.checkFnDecl .E0006 on fnRepro2, got {repr r2Errs}"
      match stepsN [fnRetainPair, fnRepro2] 30 (mkEntryState fnRepro2 mkPairHeap [(1, .ptr (.heap 2))]) with
      | .stuck .aliasedMutation => pure ()
      | other => throwError m!"expected Repro 2 ImpureSemantics .stuck .aliasedMutation, got {repr other}"

    -- Repro 3 (Non-single-owner `inc a 2` on projected child failing to downgrade parent:
    -- `a := oproj 0 p; inc a 2; b := oproj 0 p; inc b 1; dec p 1; sset b[0,0] := 42; dec a 2; return b`):
    do
      let pPair : LCNF.Param .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `p, type := ImpureType.object, own := .unique }
      let aDecl : LCNF.LetDecl .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `a, type := ImpureType.object,
          value := .oproj 0 pPair.fvarId, own := .shared }
      let bDecl : LCNF.LetDecl .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `b, type := ImpureType.object,
          value := .oproj 0 pPair.fvarId, own := .unique }
      let vDecl : LCNF.LetDecl .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `v, type := ImpureType.uint64,
          value := .lit (.uint64 42), own := .shared }
      let body3 : LCNF.Code .impure :=
        .let aDecl
          (.inc aDecl.fvarId 2 false false
            (.let bDecl
              (.inc bDecl.fvarId 1 false false
                (.dec pPair.fvarId 1 false false none
                  (.let vDecl
                    (.sset bDecl.fvarId 0 0 vDecl.fvarId ImpureType.uint64
                      (.dec aDecl.fvarId 2 false false none
                        (.return bDecl.fvarId))))))))
      let dRepro3 : LCNF.Decl .impure := {
        name := `_repro3_child_inc2_alias, levelParams := [], type := ImpureType.object,
        params := #[pPair], resultOwn := .shared, value := .code body3, inlineAttr? := none
      }
      let tr3 ← checkSyntheticReject dRepro3 "E0003" .E0003

      -- Direct execution of `tr3.fn` (translated from `dRepro3` by `Ownership.translateToCore`!) on
      -- `ImpureSemantics.stepsN` hits `.stuck .aliasedMutation` (`rc(slot 0) = 3 != 1` at `sset b`):
      let p3Id := tr3.fn.params[0]!.id
      match stepsN tr3.prog 30 (mkEntryState tr3.fn mkPairHeap [(p3Id, .ptr (.heap 2))]) with
      | .stuck .aliasedMutation => pure ()
      | other => throwError m!"expected Repro 3 ImpureSemantics .stuck .aliasedMutation, got {repr other}"

    -- Repro 4 (Borrowed call args omitted from `liveAfter` during `fap`:
    -- `a := oproj 0 p; r := correspBorrowAndConsumePair a p; return r`):
    do
      let pPair : LCNF.Param .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `p, type := ImpureType.object, own := .unique }
      let aDecl : LCNF.LetDecl .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `a, type := ImpureType.object,
          value := .oproj 0 pPair.fvarId, own := .shared }
      let rDecl : LCNF.LetDecl .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `r, type := ImpureType.uint64,
          value := .fap ``correspBorrowAndConsumePair #[.fvar aDecl.fvarId, .fvar pPair.fvarId], own := .shared }
      let body4 : LCNF.Code .impure :=
        .let aDecl (.let rDecl (.return rDecl.fvarId))
      let dRepro4 : LCNF.Decl .impure := {
        name := `_repro4_borrow_live_across_fap, levelParams := [], type := ImpureType.uint64,
        params := #[pPair], resultOwn := .shared, value := .code body4, inlineAttr? := none
      }
      let _ ← checkSyntheticReject dRepro4 "E0006" .E0006

      -- Concrete `ImpureSemantics` witness: `fBorrowConsume (x : @& Box) (p : @* Pair)` frees `p`
      -- (`dec p 1`, dropping `a`'s sole reference `1 -> 0`) and then reads `sproj 0 x` -> `.stuck .useAfterFree`:
      let fnBorrowConsume := translateRawLCNFDecl {
        name := "fBorrowConsume"
        params := [{ id := 1, ty := .obj "Box", own := .borrowed }, { id := 2, ty := .obj "Pair", own := .unique }]
        resultOwn := .shared
        resultTy := .scalar
        body :=
          .dec 2 1 false
          (.letDecl 3 .shared .scalar (.sproj 0 1)
          (.returnVar 3))
      }
      let fnRepro4 := translateRawLCNFDecl {
        name := "repro4Caller"
        params := [{ id := 1, ty := .obj "Pair", own := .unique }]
        resultOwn := .shared
        resultTy := .scalar
        body :=
          .letDecl 2 .shared (.obj "Box") (.oproj 0 1)
          (.letDecl 3 .shared .scalar (.fap "fBorrowConsume" [.var 2, .var 1])
          (.returnVar 3))
      }
      let r4Errs := Verification.checkFnDecl (fun _ => false) advLayouts [fnBorrowConsume, fnRepro4] fnRepro4 false
      unless r4Errs.any (·.code == .E0006) do
        throwError m!"expected Verification.checkFnDecl .E0006 on fnRepro4, got {repr r4Errs}"
      match stepsN [fnBorrowConsume, fnRepro4] 30 (mkEntryState fnRepro4 mkPairHeap [(1, .ptr (.heap 2))]) with
      | .stuck .useAfterFree => pure ()
      | other => throwError m!"expected Repro 4 ImpureSemantics .stuck .useAfterFree, got {repr other}"

    -- Repro 5 (`sharedFieldCopyFromUniqueParent` UAF #109:
    -- `let x := oproj[0] p; dec p 1; inc x 1; return x` with `p : @* Obj`, `x : Obj` shared):
    do
      let pPair : LCNF.Param .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `p, type := ImpureType.object, own := .unique }
      let xDecl : LCNF.LetDecl .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `x, type := ImpureType.object,
          value := .oproj 0 pPair.fvarId, own := .shared }
      let body5 : LCNF.Code .impure :=
        .let xDecl
          (.dec pPair.fvarId 1 false false none
            (.inc xDecl.fvarId 1 false false
              (.return xDecl.fvarId)))
      let dRepro5 : LCNF.Decl .impure := {
        name := `_repro5_shared_oproj_dec_parent_before_inc, levelParams := [], type := ImpureType.object,
        params := #[pPair], resultOwn := .shared, value := .code body5, inlineAttr? := none
      }
      let tr5 ← checkSyntheticReject dRepro5 "E0006" .E0006
      let p5Id := tr5.fn.params[0]!.id
      match stepsN tr5.prog 30 (mkEntryState tr5.fn mkPairHeap [(p5Id, .ptr (.heap 2))]) with
      | .stuck .useAfterFree => pure ()
      | other => throwError m!"expected Repro 5 ImpureSemantics .stuck .useAfterFree, got {repr other}"

    -- Repro 6 (`isArrayBorrowFn` UAF #109:
    -- `let x := Array.ugetBorrowed arr idx; dec arr 1; inc x 1; return x` with `arr : @* Obj`, `idx : USize`):
    do
      let pArr : LCNF.Param .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `arr, type := ImpureType.object, own := .unique }
      let pIdx : LCNF.Param .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `idx, type := ImpureType.usize, own := .shared }
      let xDecl : LCNF.LetDecl .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `x, type := ImpureType.object,
          value := .fap ``Array.ugetBorrowed #[.erased, .fvar pArr.fvarId, .fvar pIdx.fvarId, .erased],
          own := .shared }
      let body6 : LCNF.Code .impure :=
        .let xDecl
          (.dec pArr.fvarId 1 false false none
            (.inc xDecl.fvarId 1 false false
              (.return xDecl.fvarId)))
      let dRepro6 : LCNF.Decl .impure := {
        name := `_repro6_ugetBorrowed_dec_arr_before_inc, levelParams := [], type := ImpureType.object,
        params := #[pArr, pIdx], resultOwn := .shared, value := .code body6, inlineAttr? := none
      }
      let tr6 ← checkSyntheticReject dRepro6 "E0006" .E0006
      let arr6Id := tr6.fn.params[0]!.id
      let idx6Id := tr6.fn.params[1]!.id
      match stepsN tr6.prog 30 (mkEntryState tr6.fn mkPairHeap [(arr6Id, .ptr (.heap 2)), (idx6Id, .scalar 0)]) with
      | .stuck .useAfterFree => pure ()
      | other => throwError m!"expected Repro 6 ImpureSemantics .stuck .useAfterFree, got {repr other}"

    -- Repro 7 (Move parent via consuming `.fap` before `inc x 1` on shared child projection:
    -- `let x := oproj[0] p; _u := correspConsumePair p; dec _u 1; inc x 1; return x` -> `E0006`):
    do
      let pPair : LCNF.Param .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `p, type := ImpureType.object, own := .unique }
      let xDecl : LCNF.LetDecl .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `x, type := ImpureType.object,
          value := .oproj 0 pPair.fvarId, own := .shared }
      let moveCall : LCNF.LetDecl .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `_u, type := ImpureType.object,
          value := .fap ``correspConsumePair #[.fvar pPair.fvarId], own := .unique }
      let body7 : LCNF.Code .impure :=
        .let xDecl (.let moveCall (.dec moveCall.fvarId 1 false false none (.inc xDecl.fvarId 1 false false (.return xDecl.fvarId))))
      let dRepro7 : LCNF.Decl .impure := {
        name := `_repro7_shared_oproj_move_parent_before_inc, levelParams := [], type := ImpureType.object,
        params := #[pPair], resultOwn := .shared, value := .code body7, inlineAttr? := none
      }
      let _ ← checkSyntheticReject dRepro7 "E0006" .E0006

    -- Repro 8 (2-level nested UAF `Array.ugetBorrowed` -> `oproj` -> `dec arr 1` -> `inc f 1` -> `E0006`):
    do
      let pArr : LCNF.Param .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `arr, type := ImpureType.object, own := .unique }
      let pIdx : LCNF.Param .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `idx, type := ImpureType.usize, own := .shared }
      let eDecl : LCNF.LetDecl .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `e, type := ImpureType.object,
          value := .fap ``Array.ugetBorrowed #[.erased, .fvar pArr.fvarId, .fvar pIdx.fvarId, .erased],
          own := .shared }
      let fDecl : LCNF.LetDecl .impure :=
        { fvarId := ← mkFreshFVarId, binderName := `f, type := ImpureType.object,
          value := .oproj 0 eDecl.fvarId, own := .shared }
      let body8 : LCNF.Code .impure :=
        .let eDecl (.let fDecl (.dec pArr.fvarId 1 false false none (.inc fDecl.fvarId 1 false false (.return fDecl.fvarId))))
      let dRepro8 : LCNF.Decl .impure := {
        name := `_repro8_nested_borrow_dec_arr_before_inc, levelParams := [], type := ImpureType.object,
        params := #[pArr, pIdx], resultOwn := .shared, value := .code body8, inlineAttr? := none
      }
      let _ ← checkSyntheticReject dRepro8 "E0006" .E0006

end CorrespondenceTest
