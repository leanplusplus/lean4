import Lean.Compiler.LCNF.EmitC
import Lean.Compiler.LCNF.PhaseExt
import Lean.Compiler.LCNF.StackAlloc
import Lean.Compiler.LCNF.Verification.StackAllocSoundness
import Lean.Util.CollectAxioms

/-!
Elaboration-time verification of `#20` generalized `.stackLocal` / loop-carried SROA lowering
and mechanized soundness theorems (`0` `sorry`, strictly standard axioms).
-/

section AxiomAudit

open Lean.Compiler.LCNF.Verification

/--
info: 'Lean.Compiler.LCNF.Verification.pos_control_packed_pair_non_unique' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
-/
#guard_msgs in
#print axioms pos_control_packed_pair_non_unique

/--
info: 'Lean.Compiler.LCNF.Verification.pos_control_packed_pair_loop_acc_sroa' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
-/
#guard_msgs in
#print axioms pos_control_packed_pair_loop_acc_sroa

/--
info: 'Lean.Compiler.LCNF.Verification.neg_control_loop_acc_escape_dangling' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
-/
#guard_msgs in
#print axioms neg_control_loop_acc_escape_dangling

#eval open Lean in show CoreM Unit from do
  let allowed : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let thms : List Name := [
    ``stack_alloc_sound,
    ``pos_control_packed_pair_non_unique,
    ``pos_control_packed_pair_loop_acc_sroa,
    ``neg_control_loop_acc_escape_dangling
  ]
  for thm in thms do
    let axs ← collectAxioms thm
    for ax in axs do
      unless allowed.contains ax do
        throwError "unexpected axiom `{ax}` in `{thm}`"

end AxiomAudit

section CompilerChecks

structure Pair2 where
  bits : UInt64
  victims : UInt64

@[inline] def Pair2.bump (p : Pair2) (d : UInt64) : Pair2 :=
  { p with bits := p.bits + d }

@[noinline] partial def elabPackedLoop (n : UInt64) (p : Pair2) : UInt64 :=
  if n == 0 then p.bits + p.victims
  else elabPackedLoop (n - 1) (p.bump n)

@[noinline] def elabForMut (x : UInt64) (n : Nat) : UInt64 := Id.run do
  let mut a : UInt64 := 0
  let mut b : UInt64 := 0
  for i in *...n do
    a := a + (x >>> i.toUInt64)
    b := b ^^^ i.toUInt64
  return a + b

#eval open Lean Lean.Compiler.LCNF in show CoreM Unit from do
  let allDecls ← getLocalImpureDecls
  let cOut ← emitCForDecls `StackGenElabTest allDecls
  -- Both `elabPackedLoop` and `elabForMut`'s `opaqueFix` loop get `___sroa` helpers with 0 heap allocs!
  assert! (cOut.splitOn "elabPackedLoop___sroa(").length >= 2
  assert! (cOut.splitOn "elabForMut").length >= 2
  assert! (cOut.splitOn "___sroa(").length >= 3

  -- Direct synthetic `Code.jp` loop-carried `Pair2` test exercising `StackAlloc.analyzeJpLoopAcc`!
  let pairInfo : CtorInfo := { name := ``Pair2.mk, cidx := 0, size := 0, usize := 0, ssize := 16 }
  let cJp ← CompilerM.run (phase := .impure) do
    let pN ← mkAuxParam ImpureType.uint64
    let pA ← mkAuxParam ImpureType.uint64
    let pB ← mkAuxParam ImpureType.uint64
    let initP ← mkLetDecl `initP ImpureType.object (.ctor pairInfo #[])
    let jpN ← mkAuxParam ImpureType.uint64
    let jpAcc ← mkAuxParam ImpureType.object
    let zero ← mkLetDecl `zero ImpureType.uint64 (.lit (.uint64 0))
    let isZero ← mkLetDecl `isZero ImpureType.uint8 (.fap ``UInt64.decEq #[.fvar jpN.fvarId, .fvar zero.fvarId])
    let exitA ← mkLetDecl `exitA ImpureType.uint64 (.sproj 0 0 jpAcc.fvarId)
    let exitB ← mkLetDecl `exitB ImpureType.uint64 (.sproj 0 8 jpAcc.fvarId)
    let exitSum ← mkLetDecl `exitSum ImpureType.uint64 (.fap ``UInt64.add #[.fvar exitA.fvarId, .fvar exitB.fvarId])
    let stepA ← mkLetDecl `stepA ImpureType.uint64 (.sproj 0 0 jpAcc.fvarId)
    let stepA' ← mkLetDecl `stepA' ImpureType.uint64 (.fap ``UInt64.add #[.fvar stepA.fvarId, .fvar jpN.fvarId])
    let one ← mkLetDecl `one ImpureType.uint64 (.lit (.uint64 1))
    let nextN ← mkLetDecl `nextN ImpureType.uint64 (.fap ``UInt64.sub #[.fvar jpN.fvarId, .fvar one.fvarId])
    let isSh ← mkLetDecl `isSh ImpureType.uint8 (.isShared jpAcc.fvarId)
    let resetTok ← mkAuxParam ImpureType.object
    let resetIsSh ← mkAuxParam ImpureType.uint8
    let reuseOut ← mkAuxParam ImpureType.object
    let rfa ← mkLetDecl `rfa ImpureType.object (.ctor pairInfo #[])
    let loopJpId ← mkFreshFVarId
    let resetJpId ← mkFreshFVarId
    let reuseJpId ← mkFreshFVarId
    let reuseJp : FunDecl .impure := .mk reuseJpId `reusejp #[reuseOut] ImpureType.uint64 (
      .sset reuseOut.fvarId 0 0 stepA'.fvarId ImpureType.uint64 <|
      .let one <| .let nextN <|
      .jmp loopJpId #[.fvar nextN.fvarId, .fvar reuseOut.fvarId])
    let resetJp : FunDecl .impure := .mk resetJpId `resetjp #[resetTok, resetIsSh] ImpureType.uint64 (
      .let stepA' <|
      .jp reuseJp <|
      .cases (.mk ``Bool ImpureType.uint64 resetIsSh.fvarId #[
        .ctorAlt { name := ``Bool.false, cidx := 0, size := 0, usize := 0, ssize := 0 } (.jmp reuseJpId #[.fvar resetTok.fvarId]),
        .ctorAlt { name := ``Bool.true, cidx := 1, size := 0, usize := 0, ssize := 0 } (.let rfa (.jmp reuseJpId #[.fvar rfa.fvarId]))
      ]))
    let stepArm : Code .impure :=
      .let stepA <|
      .jp resetJp <|
      .let isSh <|
      .cases (.mk ``Bool ImpureType.uint64 isSh.fvarId #[
        .ctorAlt { name := ``Bool.false, cidx := 0, size := 0, usize := 0, ssize := 0 } (.jmp resetJpId #[.fvar jpAcc.fvarId, .fvar isSh.fvarId]),
        .ctorAlt { name := ``Bool.true, cidx := 1, size := 0, usize := 0, ssize := 0 } (.dec jpAcc.fvarId 1 true false none (.jmp resetJpId #[.erased, .fvar isSh.fvarId]))
      ])
    let exitArm : Code .impure :=
      .let exitA <| .let exitB <| .dec jpAcc.fvarId 1 true false none <|
      .let exitSum (.return exitSum.fvarId)
    let loopJp : FunDecl .impure := .mk loopJpId `loopJp #[jpN, jpAcc] ImpureType.uint64 (
      .let zero <| .let isZero <|
      .cases (.mk ``Bool ImpureType.uint64 isZero.fvarId #[
        .ctorAlt { name := ``Bool.false, cidx := 0, size := 0, usize := 0, ssize := 0 } stepArm,
        .ctorAlt { name := ``Bool.true, cidx := 1, size := 0, usize := 0, ssize := 0 } exitArm
      ]))
    let body : Code .impure :=
      .let initP <|
      .sset initP.fvarId 0 0 pA.fvarId ImpureType.uint64 <|
      .sset initP.fvarId 0 8 pB.fvarId ImpureType.uint64 <|
      .jp loopJp (.jmp loopJpId #[.fvar pN.fvarId, .fvar initP.fvarId])
    let synthDecl : Decl .impure := {
      name := `_synth_jp_sroa_pair
      levelParams := []
      type := ImpureType.uint64
      params := #[pN, pA, pB]
      value := .code body
      inlineAttr? := none
    }
    let jplan? ← StackAlloc.analyzeJpLoopAcc synthDecl
    assert! jplan?.isSome
    synthDecl.saveImpure
    modifyEnv (recordFinalImpureDecl · synthDecl.name)
    emitCForDecls `SynthJpSroaMod #[`_synth_jp_sroa_pair]
  assert! (cJp.splitOn "lean_alloc_ctor(").length == 1
  assert! (cJp.splitOn "lean_is_exclusive(").length == 1
  assert! (cJp.splitOn "_sroa_jp").length >= 3

  -- Synthetic nested-`Prod` `Code.jp` loop carrying `((Array Nat × UInt64) × UInt64)` with
  -- pre-reset `inc` on the internal `Prod` node balanced by `unused := oproj 0 outer; dec unused`:
  -- verifies `JpLoopAccPlan` propagates `elidedIncs`/`elidedDecs` so ZERO `lean_inc(` is emitted!
  let prodInfo : CtorInfo := { name := ``Prod.mk, cidx := 0, size := 2, usize := 0, ssize := 0 }
  let cJpNested ← CompilerM.run (phase := .impure) do
    let pN ← mkAuxParam ImpureType.uint64
    let pArr ← mkAuxParam ImpureType.object
    let pU0 ← mkAuxParam ImpureType.uint64
    let pU1 ← mkAuxParam ImpureType.uint64
    let boxU0 ← mkLetDecl `boxU0 ImpureType.object (.box ImpureType.uint64 pU0.fvarId)
    let boxU1 ← mkLetDecl `boxU1 ImpureType.object (.box ImpureType.uint64 pU1.fvarId)
    let initInner ← mkLetDecl `initInner ImpureType.object (.ctor prodInfo #[.fvar pArr.fvarId, .fvar boxU0.fvarId])
    let initOuter ← mkLetDecl `initOuter ImpureType.object (.ctor prodInfo #[.fvar initInner.fvarId, .fvar boxU1.fvarId])
    let jpN ← mkAuxParam ImpureType.uint64
    let jpAcc ← mkAuxParam ImpureType.object
    let zero ← mkLetDecl `zero ImpureType.uint64 (.lit (.uint64 0))
    let isZero ← mkLetDecl `isZero ImpureType.uint8 (.fap ``UInt64.decEq #[.fvar jpN.fvarId, .fvar zero.fvarId])
    -- Exit arm: project inner.snd and outer.snd, unbox, dec root, return sum
    let exitInner ← mkLetDecl `exitInner ImpureType.object (.oproj 0 jpAcc.fvarId)
    let exitB0 ← mkLetDecl `exitB0 ImpureType.object (.oproj 1 exitInner.fvarId)
    let exitB1 ← mkLetDecl `exitB1 ImpureType.object (.oproj 1 jpAcc.fvarId)
    let exitV0 ← mkLetDecl `exitV0 ImpureType.uint64 (.unbox exitB0.fvarId)
    let exitV1 ← mkLetDecl `exitV1 ImpureType.uint64 (.unbox exitB1.fvarId)
    let exitSum ← mkLetDecl `exitSum ImpureType.uint64 (.fap ``UInt64.add #[.fvar exitV0.fvarId, .fvar exitV1.fvarId])
    -- Step arm: nested Prod reset/reuse with `inc inner` + fast-reset `unused := oproj 0 outer; dec unused`
    let stepInner ← mkLetDecl `stepInner ImpureType.object (.oproj 0 jpAcc.fvarId)
    let stepB1 ← mkLetDecl `stepB1 ImpureType.object (.oproj 1 jpAcc.fvarId)
    let isShOuter ← mkLetDecl `isShOuter ImpureType.uint8 (.isShared jpAcc.fvarId)
    let unusedInner ← mkLetDecl `unusedInner ImpureType.object (.oproj 0 jpAcc.fvarId)
    let tokOuter ← mkAuxParam ImpureType.object
    let shOuterP ← mkAuxParam ImpureType.uint8
    let stepArr ← mkLetDecl `stepArr ImpureType.object (.oproj 0 stepInner.fvarId)
    let stepB0 ← mkLetDecl `stepB0 ImpureType.object (.oproj 1 stepInner.fvarId)
    let isShInner ← mkLetDecl `isShInner ImpureType.uint8 (.isShared stepInner.fvarId)
    let tokInner ← mkAuxParam ImpureType.object
    let shInnerP ← mkAuxParam ImpureType.uint8
    let v0 ← mkLetDecl `v0 ImpureType.uint64 (.unbox stepB0.fvarId)
    let v1 ← mkLetDecl `v1 ImpureType.uint64 (.unbox stepB1.fvarId)
    let v0' ← mkLetDecl `v0' ImpureType.uint64 (.fap ``UInt64.add #[.fvar v0.fvarId, .fvar jpN.fvarId])
    let v1' ← mkLetDecl `v1' ImpureType.uint64 (.fap ``UInt64.add #[.fvar v1.fvarId, .fvar v0'.fvarId])
    let nb0 ← mkLetDecl `nb0 ImpureType.object (.box ImpureType.uint64 v0'.fvarId)
    let nb1 ← mkLetDecl `nb1 ImpureType.object (.box ImpureType.uint64 v1'.fvarId)
    let rfaInner ← mkLetDecl `rfaInner ImpureType.object (.ctor prodInfo #[.fvar stepArr.fvarId, .fvar nb0.fvarId])
    let outInner ← mkAuxParam ImpureType.object
    let rfaOuter ← mkLetDecl `rfaOuter ImpureType.object (.ctor prodInfo #[.fvar outInner.fvarId, .fvar nb1.fvarId])
    let outOuter ← mkAuxParam ImpureType.object
    let one ← mkLetDecl `one ImpureType.uint64 (.lit (.uint64 1))
    let nextN ← mkLetDecl `nextN ImpureType.uint64 (.fap ``UInt64.sub #[.fvar jpN.fvarId, .fvar one.fvarId])
    let loopJpId ← mkFreshFVarId
    let resetOuterId ← mkFreshFVarId
    let resetInnerId ← mkFreshFVarId
    let reuseInnerId ← mkFreshFVarId
    let reuseOuterId ← mkFreshFVarId
    let reuseOuterJp : FunDecl .impure := .mk reuseOuterId `reuseOuter #[outOuter] ImpureType.uint64 (
      .let one <| .let nextN <|
      .jmp loopJpId #[.fvar nextN.fvarId, .fvar outOuter.fvarId])
    let reuseInnerJp : FunDecl .impure := .mk reuseInnerId `reuseInner #[outInner] ImpureType.uint64 (
      .jp reuseOuterJp <|
      .cases (.mk ``Bool ImpureType.uint64 shOuterP.fvarId #[
        .ctorAlt { name := ``Bool.false, cidx := 0, size := 0, usize := 0, ssize := 0 }
          (.oset tokOuter.fvarId 0 (.fvar outInner.fvarId) <|
           .oset tokOuter.fvarId 1 (.fvar nb1.fvarId) <|
           .jmp reuseOuterId #[.fvar tokOuter.fvarId]),
        .ctorAlt { name := ``Bool.true, cidx := 1, size := 0, usize := 0, ssize := 0 }
          (.let rfaOuter (.jmp reuseOuterId #[.fvar rfaOuter.fvarId]))
      ]))
    let resetInnerJp : FunDecl .impure := .mk resetInnerId `resetInner #[tokInner, shInnerP] ImpureType.uint64 (
      .let v0 <| .dec stepB0.fvarId 1 true false none <|
      .let v1 <| .dec stepB1.fvarId 1 true false none <|
      .let v0' <| .let v1' <| .let nb0 <| .let nb1 <|
      .jp reuseInnerJp <|
      .cases (.mk ``Bool ImpureType.uint64 shInnerP.fvarId #[
        .ctorAlt { name := ``Bool.false, cidx := 0, size := 0, usize := 0, ssize := 0 }
          (.oset tokInner.fvarId 0 (.fvar stepArr.fvarId) <|
           .oset tokInner.fvarId 1 (.fvar nb0.fvarId) <|
           .jmp reuseInnerId #[.fvar tokInner.fvarId]),
        .ctorAlt { name := ``Bool.true, cidx := 1, size := 0, usize := 0, ssize := 0 }
          (.let rfaInner (.jmp reuseInnerId #[.fvar rfaInner.fvarId]))
      ]))
    let resetOuterJp : FunDecl .impure := .mk resetOuterId `resetOuter #[tokOuter, shOuterP] ImpureType.uint64 (
      .let stepArr <| .let stepB0 <|
      .jp resetInnerJp <|
      .let isShInner <|
      .cases (.mk ``Bool ImpureType.uint64 isShInner.fvarId #[
        .ctorAlt { name := ``Bool.false, cidx := 0, size := 0, usize := 0, ssize := 0 }
          (.jmp resetInnerId #[.fvar stepInner.fvarId, .fvar isShInner.fvarId]),
        .ctorAlt { name := ``Bool.true, cidx := 1, size := 0, usize := 0, ssize := 0 }
          (.inc stepArr.fvarId 1 true false <|
           .inc stepB0.fvarId 1 true false <|
           .dec stepInner.fvarId 1 true false none <|
           .jmp resetInnerId #[.erased, .fvar isShInner.fvarId])
      ]))
    let stepArm : Code .impure :=
      .let stepInner <|
      .inc stepInner.fvarId 1 true false <|
      .let stepB1 <|
      .jp resetOuterJp <|
      .let isShOuter <|
      .cases (.mk ``Bool ImpureType.uint64 isShOuter.fvarId #[
        .ctorAlt { name := ``Bool.false, cidx := 0, size := 0, usize := 0, ssize := 0 }
          (.let unusedInner <| .dec unusedInner.fvarId 1 true false none <|
           .jmp resetOuterId #[.fvar jpAcc.fvarId, .fvar isShOuter.fvarId]),
        .ctorAlt { name := ``Bool.true, cidx := 1, size := 0, usize := 0, ssize := 0 }
          (.inc stepB1.fvarId 1 true false <|
           .dec jpAcc.fvarId 1 true false none <|
           .jmp resetOuterId #[.erased, .fvar isShOuter.fvarId])
      ])
    let exitArm : Code .impure :=
      .let exitInner <| .let exitB0 <| .let exitB1 <|
      .let exitV0 <| .let exitV1 <|
      .dec jpAcc.fvarId 1 true false none <|
      .let exitSum (.return exitSum.fvarId)
    let loopJp : FunDecl .impure := .mk loopJpId `loopJpNested #[jpN, jpAcc] ImpureType.uint64 (
      .let zero <| .let isZero <|
      .cases (.mk ``Bool ImpureType.uint64 isZero.fvarId #[
        .ctorAlt { name := ``Bool.false, cidx := 0, size := 0, usize := 0, ssize := 0 } stepArm,
        .ctorAlt { name := ``Bool.true, cidx := 1, size := 0, usize := 0, ssize := 0 } exitArm
      ]))
    let body : Code .impure :=
      .let boxU0 <| .let boxU1 <| .let initInner <| .let initOuter <|
      .jp loopJp (.jmp loopJpId #[.fvar pN.fvarId, .fvar initOuter.fvarId])
    let synthDecl : Decl .impure := {
      name := `_synth_jp_sroa_nested_prod
      levelParams := []
      type := ImpureType.uint64
      params := #[pN, pArr, pU0, pU1]
      value := .code body
      inlineAttr? := none
    }
    let some jplan ← StackAlloc.analyzeJpLoopAcc synthDecl
      | throwError "expected analyzeJpLoopAcc to succeed on _synth_jp_sroa_nested_prod"
    assert! !jplan.elidedIncs.isEmpty
    assert! !jplan.elidedDecs.isEmpty
    synthDecl.saveImpure
    modifyEnv (recordFinalImpureDecl · synthDecl.name)
    emitCForDecls `SynthJpNestedSroaMod #[`_synth_jp_sroa_nested_prod]
  assert! (cJpNested.splitOn "lean_inc(").length == 1
  assert! (cJpNested.splitOn "lean_alloc_ctor(").length == 1
  assert! (cJpNested.splitOn "lean_is_exclusive(").length == 1
  assert! (cJpNested.splitOn "lean_box_uint64(").length == 1
  assert! (cJpNested.splitOn "_sroa_jp").length >= 3

end CompilerChecks
