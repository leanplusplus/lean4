import Lean.Compiler.LCNF.NonDowngradeable
import Lean.Compiler.LCNF.OwnershipCheck
import Lean.Compiler.LCNF.StackAlloc
import Lean.Compiler.LCNF.PhaseExt
import Lean.Compiler.LCNF.Secret.Contract
import Lean.Compiler.LCNF.Verification.SecretZeroizeSoundness
import Lean.Util.CollectAxioms

/-!
# Layer 3 Mechanized Soundness & Live `@[secret]` Compiler Correspondence Tests (`SecretZeroizeSoundness`)

1. Audits kernel axioms (`0` `sorry`, strictly `⊆ [propext, Classical.choice, Quot.sound]`) across
   `secret_zeroize_sound`, `secret_zeroize_scalar_equiv`, and all 6 positive and negative control
   theorems (`pos_control_secret_stack_zeroize`, `pos_control_secret_heap_and_stack_combined`,
   `neg_control_secret_missing_heap_wipe`, `neg_control_secret_missing_stack_wipe`,
   `neg_control_secret_write_after_wipe`, `neg_control_secret_downgrade_rejected`).
2. Verifies Layer 1 `isNonDowngradeable` registration on `@[secret]` types (`isNonDowngradeable env ``SecFe = true`).
3. Translates real compiled `@[secret]` `Lean.Compiler.LCNF.Decl .impure` declarations (temporary
   stack-allocated `@[secret]` `SecFe`, escaping `@*` heap-allocated `@[secret]` `SecFe`, and
   combined heap `wipeFree` + stack `wipeStack`) through `RawLCNFDecl → translateRawLCNFDecl`,
   asserting:
   - exact 1-to-1 `.stackLocal` candidate agreement between `StackAlloc.collectStackLocalCtors` and
     `Verification.discoverStackLocals`,
   - acceptance by both Layer 1 `Verification.checkProgram` (`isNonDowngradeable := isSecretCorrespType`)
     and Layer 3 `Verification.checkSecretProg`,
   - concrete `ImpureSemantics.stepsN` execution of `lowerProgToSecretZeroize` halting cleanly with
     `0` heap allocations on pure stack temporaries and 100% zeroed (`0x00`) secret bytes on
     combined heap + stack executions (`checkHaltedAllSecretsZeroed`).
-/

section AxiomAudit

open Lean.Compiler.LCNF.Verification

/-- info: 'Lean.Compiler.LCNF.Verification.secret_zeroize_sound' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms secret_zeroize_sound

/-- info: 'Lean.Compiler.LCNF.Verification.secret_zeroize_scalar_equiv' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms secret_zeroize_scalar_equiv

#eval open Lean in show CoreM Unit from do
  let allowed : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let thms : List Name := [
    ``secret_zeroize_sound,
    ``secret_zeroize_scalar_equiv,
    ``pos_control_secret_stack_zeroize,
    ``pos_control_secret_heap_and_stack_combined,
    ``neg_control_secret_missing_heap_wipe,
    ``neg_control_secret_missing_stack_wipe,
    ``neg_control_secret_write_after_wipe,
    ``neg_control_secret_downgrade_rejected
  ]
  for thm in thms do
    let axs ← collectAxioms thm
    for ax in axs do
      unless allowed.contains ax do
        throwError "unexpected axiom `{ax}` in `{thm}`"

end AxiomAudit

namespace SecretZeroizeCorrespondence

@[secret]
structure SecFe where
  w0 : UInt64
  w1 : UInt64

@[noinline, secret]
def secFeReadXor (a b : @& SecFe) : UInt64 :=
  declassify% "xor" ((a.w0 + b.w0) ^^^ (a.w1 + b.w1))

/-- 1. Two non-escaping `@[secret] SecFe` temporaries: both promoted to `.stackLocal` and wiped via `wipeStack`. -/
@[noinline, secret]
def correspSecretStackOnly (x0 x1 y0 y1 : UInt64) : UInt64 :=
  let a : @* SecFe := ⟨x0, x1⟩
  let b : @* SecFe := ⟨y0, y1⟩
  secFeReadXor a b

/-- 2. Escaping `@*` `@[secret] SecFe`: kept on heap (`discoverStackLocals = []`). -/
@[noinline, secret]
def correspSecretEscapeHeap (x0 x1 : UInt64) : @* SecFe :=
  ⟨x0, x1⟩

/-- 3. Combined escaping heap `@* SecFe` (`wipeFree`) + local `.stackLocal` `SecFe` (`wipeStack`). -/
@[noinline, secret]
def correspSecretHeapAndStack (x0 x1 y0 y1 : UInt64) : UInt64 :=
  let h := correspSecretEscapeHeap x0 x1
  let s : @* SecFe := ⟨y0, y1⟩
  secFeReadXor h s

open Lean
open Lean.Compiler
open Lean.Compiler.LCNF
open Lean.Compiler.LCNF.Verification

private def secFeTypeName : String := (``SecFe).toString

private def isSecretCorrespType : Verification.TypeTag → Bool
  | .obj nm => nm == secFeTypeName
  | .scalar => false

private def secretCorrespLayouts : Verification.LayoutEnv :=
  [(secFeTypeName, { fields := [], numBytes := 16 })]

private def mapOwn : LCNF.Ownership → Verification.ParamOwn
  | .shared => .shared
  | .borrowed => .borrowed
  | .unique | .uniqueAtUse | .stackLocal => .unique

private def monoExprToTypeTag (e : Expr) : Verification.TypeTag :=
  match e.consumeMData.getAppFn.consumeMData with
  | .const n _ =>
    if n == ``SecFe then .obj secFeTypeName else .scalar
  | _ => .scalar

private structure BridgeSt where
  nextId : Nat := 1
  ids : Std.HashMap FVarId Nat := {}
  revIds : Std.HashMap Nat FVarId := {}
  varTys : Std.HashMap FVarId Verification.TypeTag := {}
  ctorBytes : Std.HashMap FVarId (List Nat) := {}

private abbrev BridgeM := StateRefT BridgeSt CompilerM

private def idOf (x : FVarId) : BridgeM Nat := do
  if let some n := (← get).ids[x]? then return n
  let st ← get
  let n := st.nextId
  set { st with nextId := n + 1, ids := st.ids.insert x n, revIds := st.revIds.insert n x }
  return n

private def translateArg (a : LCNF.Arg .impure) : BridgeM Verification.Arg := do
  match a with
  | .fvar x => return .var (← idOf x)
  | .erased => return .erased

private def inferCallRetTag (env : Environment) (fn : Name) : CompilerM Verification.TypeTag := do
  let baseFn := if isBoxedName fn then fn.getPrefix else fn
  if let some md ← getMonoDecl? baseFn then
    return monoExprToTypeTag md.type.getForallBody
  if let some info := env.find? baseFn then
    return monoExprToTypeTag info.type.getForallBody
  return .scalar

private partial def translateCode (code : LCNF.Code .impure) : BridgeM RawLCNFCode := do
  let env ← getEnv
  match code with
  | .let ld k =>
    let xid ← idOf ld.fvarId
    let own := mapOwn ld.own
    let (ty, rhs) ← match ld.value with
      | .lit (.uint64 v) => pure (.scalar, RawLCNFLetValue.litNat v.toNat)
      | .lit (.uint32 v) => pure (.scalar, RawLCNFLetValue.litNat v.toNat)
      | .lit (.uint16 v) => pure (.scalar, RawLCNFLetValue.litNat v.toNat)
      | .lit (.uint8 v)  => pure (.scalar, RawLCNFLetValue.litNat v.toNat)
      | .lit (.usize v)  => pure (.scalar, RawLCNFLetValue.litNat v.toNat)
      | .lit (.nat v)    => pure (.scalar, RawLCNFLetValue.litNat v)
      | .lit _           => pure (.scalar, RawLCNFLetValue.litNat 0)
      | .erased          => pure (.scalar, RawLCNFLetValue.litNat 0)
      | .sproj slot off y =>
        pure (.scalar, RawLCNFLetValue.sproj (slot * 8 + off) (← idOf y))
      | .uproj slot y =>
        pure (.scalar, RawLCNFLetValue.sproj (slot * 8) (← idOf y))
      | .oproj slot y =>
        pure (.scalar, RawLCNFLetValue.oproj slot (← idOf y))
      | .isShared y =>
        pure (.scalar, RawLCNFLetValue.isShared (← idOf y))
      | .ctor info args =>
        let tname := info.name.getPrefix.toString
        let nargs ← args.toList.mapM translateArg
        let nbytes := match lookupLayout secretCorrespLayouts tname with
          | some l => l.numBytes
          | none => info.usize * 8 + info.ssize
        -- Populate non-zero sentinel secret bytes `[0x5a, ...]` so missing wipe would hit `.stuck .unwipedSecret`!
        let initBytes := List.replicate nbytes 0x5a
        pure (.obj tname, RawLCNFLetValue.ctor tname info.cidx nargs initBytes)
      | .reset n y =>
        let yty := ((← get).varTys[y]?).getD (.obj secFeTypeName)
        pure (yty, RawLCNFLetValue.reset n (← idOf y))
      | .reuse tok info _ args =>
        let tname := info.name.getPrefix.toString
        let nargs ← args.toList.mapM translateArg
        let nbytes := match lookupLayout secretCorrespLayouts tname with
          | some l => l.numBytes
          | none => info.usize * 8 + info.ssize
        pure (.obj tname, RawLCNFLetValue.reuse (← idOf tok) tname info.cidx nargs (List.replicate nbytes 0x5a))
      | .pap fn args =>
        let nargs ← args.toList.mapM translateArg
        pure (.obj "closure", RawLCNFLetValue.pap fn.toString nargs)
      | .fap fn args =>
        let nargs ← args.toList.mapM translateArg
        if fn == ``UInt64.add && nargs.length == 2 then
          pure (.scalar, RawLCNFLetValue.scalarBinOp .add nargs[0]! nargs[1]!)
        else if fn == ``UInt64.sub && nargs.length == 2 then
          pure (.scalar, RawLCNFLetValue.scalarBinOp .sub nargs[0]! nargs[1]!)
        else if fn == ``UInt64.xor && nargs.length == 2 then
          pure (.scalar, RawLCNFLetValue.scalarBinOp .xor nargs[0]! nargs[1]!)
        else if fn == ``CT.barrier64 then
          match nargs.reverse.find? (fun a => a != .erased) with
          | some (.var vid) => pure (.scalar, RawLCNFLetValue.fvarCopy vid)
          | _ => pure (.scalar, RawLCNFLetValue.litNat 0)
        else
          let rty ← inferCallRetTag env fn
          pure (rty, RawLCNFLetValue.fap fn.toString nargs)
      | .box _ y | .unbox y =>
        let yty := ((← get).varTys[y]?).getD .scalar
        pure (yty, RawLCNFLetValue.fvarCopy (← idOf y))
      | .fvar g _ =>
        let gty := ((← get).varTys[g]?).getD .scalar
        pure (gty, RawLCNFLetValue.fvarCopy (← idOf g))
    modify fun s => { s with varTys := s.varTys.insert ld.fvarId ty }
    return .letDecl xid own ty rhs (← translateCode k)
  | .jp jd k =>
    let jid ← idOf jd.fvarId
    let mut ps : List Verification.Param := []
    for p in jd.params do
      let pid ← idOf p.fvarId
      let pty : Verification.TypeTag :=
        if p.type == ImpureType.object || p.type == ImpureType.tobject then .obj secFeTypeName else .scalar
      modify fun s => { s with varTys := s.varTys.insert p.fvarId pty }
      ps := ps ++ [{ id := pid, ty := pty, own := if p.borrow then .borrowed else mapOwn p.own }]
    return .jpDecl jid ps (← translateCode jd.value) (← translateCode k)
  | .jmp j args =>
    return .jmp (← idOf j) (← args.toList.mapM translateArg)
  | .cases cs =>
    let did ← idOf cs.discr
    let rec buildAlts : List (LCNF.Alt .impure) → BridgeM RawLCNFAlts
      | [] => return .nil
      | [.default body] => return .cons (.defaultAlt (← translateCode body)) .nil
      | [.ctorAlt _ body] => return .cons (.defaultAlt (← translateCode body)) .nil
      | (.ctorAlt info body) :: rest =>
        return .cons (.ctorAlt info.cidx (← translateCode body)) (← buildAlts rest)
      | (.default body) :: rest =>
        return .cons (.defaultAlt (← translateCode body)) (← buildAlts rest)
    return .cases did (← buildAlts cs.alts.toList)
  | .return x => return .returnVar (← idOf x)
  | .unreach _ => return .unreach
  | .inc x n chk _ k => return .inc (← idOf x) n chk (← translateCode k)
  | .dec x n chk _ _ k => return .dec (← idOf x) n chk (← translateCode k)
  | .del x k => return .del (← idOf x) (← translateCode k)
  | .oset x slot y k => return .oset (← idOf x) slot (← translateArg y) (← translateCode k)
  | .uset x slot y k => return .sset (← idOf x) (slot * 8) (← idOf y) (← translateCode k)
  | .sset x slot off y _ k =>
    return .sset (← idOf x) (slot * 8 + off) (← idOf y) (← translateCode k)
  | .setTag x tag k => return .setTag (← idOf x) tag (← translateCode k)

private def translateImpureDecl (d : LCNF.Decl .impure) : CompilerM (FnDecl × Std.HashMap FVarId Nat) := do
  let env ← getEnv
  let .code body := d.value | throwError "expected code decl for `{d.name}`"
  let (fnDecl, st) ← (show BridgeM FnDecl from do
    let mut ps : List Verification.Param := []
    for h : i in [0 : d.params.size] do
      let p := d.params[i]
      let pid ← idOf p.fvarId
      let pty : Verification.TypeTag :=
        if p.type == ImpureType.object || p.type == ImpureType.tobject then .obj secFeTypeName else .scalar
      modify fun s => { s with varTys := s.varTys.insert p.fvarId pty }
      let own := if p.borrow then .borrowed else mapOwn p.own
      ps := ps ++ [{ id := pid, ty := pty, own := own, lends := p.borrow }]
    let rty ← inferCallRetTag env d.name
    let rawDecl : RawLCNFDecl := {
      name := d.name.toString
      params := ps
      resultOwn := mapOwn d.resultOwn
      resultTy := rty
      body := ← translateCode body
    }
    return translateRawLCNFDecl rawDecl
  ).run {}
  return (fnDecl, st.ids)

private def sameNatSet (a b : List Nat) : Bool :=
  a.all (b.contains ·) && b.all (a.contains ·)

#eval show CoreM Unit from do
  let env ← getEnv
  -- 1. Layer 1 non-downgradeable hook must mark `@[secret] SecFe` as non-downgradeable.
  unless isNonDowngradeable env ``SecFe do
    throwError "expected `@[secret] SecFe` to be registered via `registerNonDowngradeableType`"

  -- 2. Bridge real compiled `Decl .impure` declarations and run full 3-layer verification + execution.
  let declNames := #[
    ``secFeReadXor,
    ``correspSecretStackOnly,
    ``correspSecretEscapeHeap,
    ``correspSecretHeapAndStack
  ]
  let mut decls : Array (LCNF.Decl .impure) := #[]
  for nm in declNames do
    let some d ← getLocalImpureDecl? nm
      | throwError "missing impure decl `{nm}`"
    decls := decls.push d

  CompilerM.run (phase := .impure) do
    let mut prog : Prog := []
    let mut fnMap : Std.HashMap Name (LCNF.Decl .impure × FnDecl × Std.HashMap FVarId Nat) := {}
    for d in decls do
      let (fnDecl, ids) ← translateImpureDecl d
      prog := prog ++ [fnDecl]
      fnMap := fnMap.insert d.name (d, fnDecl, ids)

    -- Layer 1 ownership verification (`isNonDowngradeable := isSecretCorrespType`):
    let l1Errs := checkProgram isSecretCorrespType secretCorrespLayouts prog false
    unless l1Errs.isEmpty do
      throwError "Layer 1 `checkProgram` rejected clean `@[secret]` program: {repr l1Errs}"

    -- Layer 3 secret typing & drop-lowering verification:
    unless checkSecretProg isSecretCorrespType secretCorrespLayouts prog do
      throwError "Layer 3 `checkSecretProg` rejected clean `@[secret]` program"

    -- Layer 2 1-to-1 `.stackLocal` candidate agreement on every compiled `@[secret]` decl:
    for d in decls do
      let (_, fnDecl, ids) := fnMap[d.name]!
      let scc : NameSet := ({} : NameSet).insert d.name
      let isRec := StackAlloc.hasSccCallCycle #[d]
      let realPromoted ← StackAlloc.collectStackLocalCtors scc d isRec
      let mut realVarIds : List Nat := []
      for (fv, _) in realPromoted do
        let some vid := ids[fv]? | throwError "missing mapped id in `{d.name}`"
        realVarIds := vid :: realVarIds
      let specVarIds := discoverStackLocals secretCorrespLayouts prog fnDecl
      unless sameNatSet realVarIds specVarIds do
        throwError "1-to-1 stack-local mismatch on `{d.name}`: compiler={realVarIds} vs proof={specVarIds}"

    let (_, stackOnlyFn, _) := fnMap[``correspSecretStackOnly]!
    unless (discoverStackLocals secretCorrespLayouts prog stackOnlyFn).length == 2 do
      throwError "expected both `SecFe` temporaries in `correspSecretStackOnly` to promote to `.stackLocal`"

    let (_, escapeFn, _) := fnMap[``correspSecretEscapeHeap]!
    unless (discoverStackLocals secretCorrespLayouts prog escapeFn).isEmpty do
      throwError "expected escaping `SecFe` in `correspSecretEscapeHeap` to remain on heap"

    let (_, combinedFn, _) := fnMap[``correspSecretHeapAndStack]!
    unless (discoverStackLocals secretCorrespLayouts prog combinedFn).length == 1 do
      throwError "expected exactly 1 `.stackLocal` `SecFe` in `correspSecretHeapAndStack`"

    -- Execute `lowerProgToSecretZeroize` on `ImpureSemantics.stepsN`:
    let loweredProg := lowerProgToSecretZeroize isSecretCorrespType secretCorrespLayouts prog
    let mkScalarEnv (fn : FnDecl) (vals : List Nat) : Env :=
      (fn.params.zip vals).map fun (p, v) => (p.id, .scalar v)

    -- (a) Pure stack-allocated `@[secret]` execution: `0` heap cells allocated, `0` `.stuck .unwipedSecret`!
    let loweredStackFn := lowerFnToSecretZeroize isSecretCorrespType secretCorrespLayouts prog stackOnlyFn
    let outStack := stepsN loweredProg 80 (mkEntryState loweredStackFn [] (mkScalarEnv loweredStackFn [10, 3, 20, 4]))
    match outStack with
    | .halted (.scalar res) finalHeap =>
      let expected := Nat.xor (10 + 20) (3 + 4)
      unless res == expected && finalHeap.isEmpty do
        throwError "unexpected `correspSecretStackOnly` outcome: res={res} (expected {expected}), heapLen={finalHeap.length}"
    | other =>
      throwError "`correspSecretStackOnly` failed on `ImpureSemantics`: {repr other}"

    -- (b) Combined heap `wipeFree` + stack `wipeStack` execution: 1 heap secret cell, 100% zeroed (`0x00`)!
    let loweredCombFn := lowerFnToSecretZeroize isSecretCorrespType secretCorrespLayouts prog combinedFn
    let outComb := stepsN loweredProg 100 (mkEntryState loweredCombFn [] (mkScalarEnv loweredCombFn [11, 5, 31, 9]))
    let expectedComb := Nat.xor (11 + 31) (5 + 9)
    unless checkHaltedAllSecretsZeroed outComb expectedComb 1 do
      throwError "`correspSecretHeapAndStack` did not halt with 100% zeroized heap+stack secrets: {repr outComb}"
end SecretZeroizeCorrespondence

namespace NestedSecretAdversarial

@[secret] structure DeepL1 where
  a : UInt64
  b : UInt64

@[secret] structure DeepL2 where
  l1 : DeepL1
  other : DeepL1

@[secret] structure DeepL3 where
  l2 : DeepL2
  d : UInt64

@[secret, noinline] def cleanDeepRead (flag : @pub Bool) (x : @* DeepL3) : UInt64 :=
  if flag then 0 else declassify% "deep" (x.l2.l1.a ^^^ x.l2.l1.b ^^^ x.d)

open Lean Lean.Compiler.LCNF

#eval show CoreM Unit from do
  let some cleanDecl ← getLocalImpureDecl? ``cleanDeepRead
    | throwError "missing `cleanDeepRead`"
  let .code cleanBody := cleanDecl.value
    | throwError "expected code body for `cleanDeepRead`"
  CompilerM.run (phase := .impure) do
    let (cleanErrs, tracked, _) ← Ownership.checkDecl cleanDecl (forceTrack := true)
    unless tracked > 0 && cleanErrs.isEmpty do
      throwError "expected `cleanDeepRead` (tracked={tracked}) to pass `Ownership.checkDecl`, got: {cleanErrs}"

    -- Adversarial 1: swap `inc l1 1` to AFTER `dec x 1` on `cleanDeepRead`'s real `.impure` AST
    -- (`let l2 := oproj[0] x; let l1 := oproj[0] l2; ... dec x; inc l1` -> classic 2-level UAF!).
    let rec mkSwapIncAfterDec (c : Code .impure) : Option (Code .impure) :=
      match c with
      | .cases cs => do
        let mut swapped := false
        let mut alts := cs.alts
        for i in [0 : alts.size] do
          if !swapped then
            if let some body' := mkSwapIncAfterDec alts[i]!.getCode then
              alts := alts.set! i (alts[i]!.updateCode body')
              swapped := true
        guard swapped
        return c.updateAlts! alts
      | .let ld k => return .let ld (← mkSwapIncAfterDec k)
      | .inc l1Fv 1 chk pers k =>
        let rec insertAfterFirstDec : Code .impure → Option (Code .impure)
          | .dec xFv n dchk dpers dobjs dk =>
            some (.dec xFv n dchk dpers dobjs (.inc l1Fv 1 chk pers dk))
          | .let ld lk => return .let ld (← insertAfterFirstDec lk)
          | _ => none
        insertAfterFirstDec k
      | _ => none

    let some uafBody := mkSwapIncAfterDec cleanBody
      | throwError "failed to locate `inc l1; ... dec x` pattern in `cleanDeepRead`"
    let (uafErrs, uafTracked, _) ← Ownership.checkDecl { cleanDecl with value := .code uafBody } (forceTrack := true)
    if uafTracked == 0 || uafErrs.isEmpty then
      throwError "adversarial 2-level `dec x; inc l1` UAF must be rejected by `Ownership.checkDecl` (tracked={uafTracked})"

    -- Adversarial 2: change `inc l1 1` to `inc l1 2` on `cleanDeepRead`'s real `.impure` AST.
    let rec mkInc2 (c : Code .impure) : Option (Code .impure) :=
      match c with
      | .cases cs => do
        let mut hit := false
        let mut alts := cs.alts
        for i in [0 : alts.size] do
          if !hit then
            if let some body' := mkInc2 alts[i]!.getCode then
              alts := alts.set! i (alts[i]!.updateCode body')
              hit := true
        guard hit
        return c.updateAlts! alts
      | .let ld k => return .let ld (← mkInc2 k)
      | .inc l1Fv 1 chk pers k => some (.inc l1Fv 2 chk pers (.dec l1Fv 1 false false none k))
      | _ => none

    let some inc2Body := mkInc2 cleanBody
      | throwError "failed to locate `inc l1 1` in `cleanDeepRead`"
    let (inc2Errs, _, _) ← Ownership.checkDecl { cleanDecl with value := .code inc2Body } (forceTrack := true)
    if inc2Errs.isEmpty then
      throwError "adversarial 2-level `inc l1 2` on `@[secret]` must be rejected by `Ownership.checkDecl`"

    -- Adversarial 3: drop `inc l1 1` (`dropinc` fault on `cleanDeepRead`) -> UAF on `l1` after `dec x`!
    let nonDown ← Ownership.collectNonDowngradeableVars cleanDecl cleanBody
    let trackedSet := Ownership.collectTrackedVars cleanDecl nonDown cleanBody
    let (dropIncBody, changed) ← Ownership.mutate "dropinc" cleanDecl trackedSet cleanBody
    unless changed do
      throwError "expected `dropinc` mutation to fire on `cleanDeepRead`"
    let (dropIncErrs, _, _) ← Ownership.checkDecl { cleanDecl with value := .code dropIncBody } (forceTrack := true)
    if dropIncErrs.isEmpty then
      throwError "adversarial 2-level `dropinc` UAF on `@[secret]` must be rejected by `Ownership.checkDecl`"
end NestedSecretAdversarial
