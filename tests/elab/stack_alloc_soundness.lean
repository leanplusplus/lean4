import Lean.Compiler.LCNF.StackAlloc
import Lean.Compiler.LCNF.PhaseExt
import Lean.Compiler.LCNF.Uniqueness.Lend
import Lean.Compiler.LCNF.Verification.StackAllocSoundness
import Lean.Util.CollectAxioms

/-!
# Layer 2 Mechanized Soundness & 1-to-1 Compiler Correspondence Tests (`StackAllocSoundness`)

1. Audits kernel axioms (`0` `sorry`, strictly `⊆ [propext, Classical.choice, Quot.sound]`) across
   `stack_alloc_sound`, `stack_alloc_scalar_equiv`, `stack_alloc_total_safety`,
   `translateRawLCNFDecl_noRawStackOps`, and all 9 positive and negative control theorems.
2. Translates real compiled `Lean.Compiler.LCNF.Decl .impure` declarations (plus synthetic
   `Code.jp` back-edge loop and `objs > 0` `del`/`dec` declarations) through
   `RawLCNFDecl → translateRawLCNFDecl` and asserts **exact 1-to-1 candidate-set equality** between
   `Lean.Compiler.LCNF.StackAlloc.collectStackLocalCtors` and
   `Lean.Compiler.LCNF.Verification.discoverStackLocals`, plus `ImpureSemantics.stepsN` execution.
-/

section AxiomAudit

open Lean.Compiler.LCNF.Verification

/-- info: 'Lean.Compiler.LCNF.Verification.stack_alloc_sound' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms stack_alloc_sound

/-- info: 'Lean.Compiler.LCNF.Verification.stack_alloc_scalar_equiv' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms stack_alloc_scalar_equiv

/-- info: 'Lean.Compiler.LCNF.Verification.stack_alloc_total_safety' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms stack_alloc_total_safety

#eval open Lean in show CoreM Unit from do
  let allowed : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let thms : List Name := [
    ``stack_alloc_sound,
    ``stack_alloc_scalar_equiv,
    ``stack_alloc_total_safety,
    ``translateRawLCNFDecl_noRawStackOps,
    ``pos_control_stack_alloc_borrow,
    ``pos_control_in_loop_temp_promoted,
    ``neg_control_loop_carried_stays_on_heap,
    ``pos_control_frame_budget_cap,
    ``pos_control_recursive_scc_guard,
    ``neg_control_stack_return_escape,
    ``neg_control_stack_heap_store_escape,
    ``neg_control_stack_owned_call_escape,
    ``neg_control_stack_del_error
  ]
  for thm in thms do
    let axs ← collectAxioms thm
    for ax in axs do
      unless allowed.contains ax do
        throwError "unexpected axiom `{ax}` in `{thm}`"

end AxiomAudit

namespace StackAllocCorrespondence

structure Pair64 where
  a : UInt64
  b : UInt64

@[inline] def mkPair64 (a b : UInt64) : @* Pair64 :=
  { a, b }

@[inline] def bumpPair64 (p : @* Pair64) (da : UInt64) : @* Pair64 :=
  { p with a := p.a + da }

@[noinline] def sumPair64 (p : @& Pair64) : UInt64 :=
  p.a + p.b

@[noinline] def diffPair64 (p : @& Pair64) : UInt64 :=
  p.a - p.b

/-- 1. Non-escaping `@*` scalar struct borrowed by `@&` callee and projected locally. -/
@[noinline] def correspBorrowPair (x y : UInt64) : UInt64 :=
  let p := mkPair64 x y
  sumPair64 p + p.a

/-- 2. Non-escaping `@*` scalar struct updated in place (`expandUnique`) and borrowed. -/
@[noinline] def correspInplaceBump (x y : UInt64) : UInt64 :=
  let p := mkPair64 x y
  let p := bumpPair64 p 5
  sumPair64 p

/-- 3. Non-escaping `@*` scalar struct live across `cases` and a merge `jp`. -/
@[noinline] def correspBranchJp (flag : Bool) (x y : UInt64) : UInt64 :=
  let p := mkPair64 x y
  let r := if flag then sumPair64 p else diffPair64 p
  r + p.b

/-- 60-payload-word (`61` stack-word) struct for frame-budget correspondence testing. -/
structure Big60 where
  w00 : UInt64 := 0
  w01 : UInt64 := 0
  w02 : UInt64 := 0
  w03 : UInt64 := 0
  w04 : UInt64 := 0
  w05 : UInt64 := 0
  w06 : UInt64 := 0
  w07 : UInt64 := 0
  w08 : UInt64 := 0
  w09 : UInt64 := 0
  w10 : UInt64 := 0
  w11 : UInt64 := 0
  w12 : UInt64 := 0
  w13 : UInt64 := 0
  w14 : UInt64 := 0
  w15 : UInt64 := 0
  w16 : UInt64 := 0
  w17 : UInt64 := 0
  w18 : UInt64 := 0
  w19 : UInt64 := 0
  w20 : UInt64 := 0
  w21 : UInt64 := 0
  w22 : UInt64 := 0
  w23 : UInt64 := 0
  w24 : UInt64 := 0
  w25 : UInt64 := 0
  w26 : UInt64 := 0
  w27 : UInt64 := 0
  w28 : UInt64 := 0
  w29 : UInt64 := 0
  w30 : UInt64 := 0
  w31 : UInt64 := 0
  w32 : UInt64 := 0
  w33 : UInt64 := 0
  w34 : UInt64 := 0
  w35 : UInt64 := 0
  w36 : UInt64 := 0
  w37 : UInt64 := 0
  w38 : UInt64 := 0
  w39 : UInt64 := 0
  w40 : UInt64 := 0
  w41 : UInt64 := 0
  w42 : UInt64 := 0
  w43 : UInt64 := 0
  w44 : UInt64 := 0
  w45 : UInt64 := 0
  w46 : UInt64 := 0
  w47 : UInt64 := 0
  w48 : UInt64 := 0
  w49 : UInt64 := 0
  w50 : UInt64 := 0
  w51 : UInt64 := 0
  w52 : UInt64 := 0
  w53 : UInt64 := 0
  w54 : UInt64 := 0
  w55 : UInt64 := 0
  w56 : UInt64 := 0
  w57 : UInt64 := 0
  w58 : UInt64 := 0
  w59 : UInt64 := 0

@[inline] def mkBig60 (x : UInt64) : @* Big60 :=
  { w00 := x, w59 := x + 1 }

@[noinline] def readBig60 (b : @& Big60) : UInt64 :=
  b.w00 + b.w59

/-- 4. 10 x 61-word structs (610 > 512): first 8 (488 words <= 512) promote, last 2 stay on heap. -/
@[noinline] def correspTenBig60 (x : UInt64) : UInt64 :=
  let b1 := mkBig60 (x + 1)
  let b2 := mkBig60 (x + 2)
  let b3 := mkBig60 (x + 3)
  let b4 := mkBig60 (x + 4)
  let b5 := mkBig60 (x + 5)
  let b6 := mkBig60 (x + 6)
  let b7 := mkBig60 (x + 7)
  let b8 := mkBig60 (x + 8)
  let b9 := mkBig60 (x + 9)
  let b10 := mkBig60 (x + 10)
  readBig60 b1 + readBig60 b2 + readBig60 b3 + readBig60 b4 + readBig60 b5 +
    readBig60 b6 + readBig60 b7 + readBig60 b8 + readBig60 b9 + readBig60 b10

/-- 5a. Recursive SCC skipped by default (`allowRecursive = false`). -/
@[noinline] partial def correspRecSkip (steps : UInt64) (acc : UInt64) : UInt64 :=
  if steps == 0 then acc
  else
    let p := mkPair64 steps acc
    correspRecSkip (steps - 1) (acc + sumPair64 p)

set_option compiler.stackAlloc.allowRecursive true in
/-- 5b. Recursive SCC opted in (`allowRecursive = true`): per-iteration `p` promoted. -/
@[noinline] partial def correspRecOptIn (steps : UInt64) (acc : UInt64) : UInt64 :=
  if steps == 0 then acc
  else
    let p := mkPair64 steps acc
    correspRecOptIn (steps - 1) (acc + sumPair64 p)

/-- 6. Escape via `return`. -/
@[noinline] def correspReturnEscape (x y : UInt64) : @* Pair64 :=
  mkPair64 x y

structure PairHolder where
  fst : Pair64
  tag : UInt64

/-- 7. Escape via heap constructor field store. -/
@[noinline] def correspStoreEscape (x y : UInt64) : PairHolder :=
  let p := mkPair64 x y
  { fst := p, tag := 7 }

@[noinline] def addPairClosure (p : Pair64) (z : UInt64) : UInt64 :=
  sumPair64 p + z

/-- 8. Escape via closure capture (`pap`). -/
@[noinline] def correspPapEscape (x y : UInt64) : (UInt64 → UInt64) × UInt64 :=
  let p := mkPair64 x y
  (addPairClosure p, 0)

@[noinline] def consumeOwnedPair (p : @* Pair64) : UInt64 :=
  p.a + p.b

/-- 9. Escape via owned `@*` parameter transfer. -/
@[noinline] def correspOwnedCallEscape (x y : UInt64) : UInt64 :=
  let p := mkPair64 x y
  consumeOwnedPair p

@[noinline] def retainBorrowPair (p : @& Pair64) : Pair64 :=
  p

/-- 10. Escape via `@&` parameter that retains/returns its argument (`lends = false`). -/
@[noinline] def correspRetainBorrowEscape (x y : UInt64) : Pair64 :=
  let p := mkPair64 x y
  retainBorrowPair p

@[noinline] partial def recBorrowWalk (n : UInt64) (p : @& Pair64) : UInt64 :=
  if n == 0 then p.a else recBorrowWalk (n - 1) p

/-- 11. Adversarial recursive `@&` callee forwarding borrowed pointer along a call cycle: rejected by both. -/
@[noinline] def correspRecBorrowCallee (n x y : UInt64) : UInt64 :=
  let p := mkPair64 x y
  recBorrowWalk n p

/-- 12. Struct with pointer field (`objs = 1`) dropped via `Code.dec`: conservatively kept on heap by both. -/
@[noinline] def scoreHolder (h : @& PairHolder) : UInt64 :=
  sumPair64 h.fst + h.tag

@[noinline] def correspObjFieldDecFallback (inner : Pair64) (k : UInt64) : UInt64 :=
  let h : PairHolder := { fst := inner, tag := k }
  scoreHolder h

mutual
  /-- 13. Mutual recursion (`mutualEven` <-> `mutualOdd`) detected even via single-decl call reachability. -/
  @[noinline] partial def mutualEven (n : UInt64) (acc : UInt64) : UInt64 :=
    if n == 0 then acc
    else
      let p := mkPair64 n acc
      mutualOdd (n - 1) (acc + sumPair64 p)

  @[noinline] partial def mutualOdd (n : UInt64) (acc : UInt64) : UInt64 :=
    if n == 0 then acc + 1
    else mutualEven (n - 1) (acc + 1)
end

open Lean
open Lean.Compiler
open Lean.Compiler.LCNF
open Lean.Compiler.LCNF.Verification

private def mapOwn : LCNF.Ownership → Verification.ParamOwn
  | .shared => .shared
  | .borrowed => .borrowed
  | .unique | .uniqueAtUse | .stackLocal => .unique

private def correspLayouts : Verification.LayoutEnv :=
  [ ("StackAllocCorrespondence.Pair64",     { fields := [], numBytes := 16 })
  , ("StackAllocCorrespondence.Big60",      { fields := [], numBytes := 480 })
  , ("StackAllocCorrespondence.PairHolder", { fields := [(.obj "StackAllocCorrespondence.Pair64", .shared)], numBytes := 8 }) ]

private def monoExprToTypeTag (e : Expr) : Verification.TypeTag :=
  match e.consumeMData.getAppFn.consumeMData with
  | .const n _ =>
    if n == ``Pair64 || n == ``Big60 || n == ``PairHolder then
      .obj n.toString
    else
      .scalar
  | _ => .scalar

private structure BridgeSt where
  nextId : Nat := 1
  ids : Std.HashMap FVarId Nat := {}
  varTys : Std.HashMap FVarId Verification.TypeTag := {}
  isSharedVars : FVarIdSet := {}

private abbrev BridgeM := StateRefT BridgeSt CompilerM

private def idOf (x : FVarId) : BridgeM Nat := do
  if let some n := (← get).ids[x]? then return n
  let st ← get
  let n := st.nextId
  set { st with nextId := n + 1, ids := st.ids.insert x n }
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

private def isRefImpureTy (ty : Expr) : Bool :=
  ty == ImpureType.object || ty == ImpureType.tobject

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
        let pty := ((← get).varTys[y]?).getD (.obj "StackAllocCorrespondence.PairHolder")
        let cty := match pty with
          | .obj pname =>
            match lookupLayout correspLayouts pname >>= (·.fields[slot]?) with
            | some (ft, _) => ft
            | none => .obj "StackAllocCorrespondence.Pair64"
          | .scalar => .obj "StackAllocCorrespondence.Pair64"
        pure (cty, RawLCNFLetValue.oproj slot (← idOf y))
      | .isShared y =>
        modify fun s => { s with isSharedVars := s.isSharedVars.insert ld.fvarId }
        pure (.scalar, RawLCNFLetValue.isShared (← idOf y))
      | .ctor info args =>
        let tname := info.name.getPrefix.toString
        let nargs ← args.toList.mapM translateArg
        let nbytes := match lookupLayout correspLayouts tname with
          | some l => l.numBytes
          | none => info.usize * 8 + info.ssize
        pure (.obj tname, RawLCNFLetValue.ctor tname info.cidx nargs (List.replicate nbytes 0))
      | .reset n y =>
        let yty := ((← get).varTys[y]?).getD (.obj "StackAllocCorrespondence.Pair64")
        pure (yty, RawLCNFLetValue.reset n (← idOf y))
      | .reuse tok info _ args =>
        let tname := info.name.getPrefix.toString
        let nargs ← args.toList.mapM translateArg
        let nbytes := match lookupLayout correspLayouts tname with
          | some l => l.numBytes
          | none => info.usize * 8 + info.ssize
        pure (.obj tname, RawLCNFLetValue.reuse (← idOf tok) tname info.cidx nargs (List.replicate nbytes 0))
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
        else if fn == ``UInt64.decEq && nargs.length == 2 then
          pure (.scalar, RawLCNFLetValue.scalarBinOp .eq nargs[0]! nargs[1]!)
        else if fn == ``UInt64.decLt && nargs.length == 2 then
          pure (.scalar, RawLCNFLetValue.scalarBinOp .lt nargs[0]! nargs[1]!)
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
      let pty := if isRefImpureTy p.type then Verification.TypeTag.obj "StackAllocCorrespondence.Pair64" else .scalar
      modify fun s => { s with varTys := s.varTys.insert p.fvarId pty }
      let vp : Verification.Param := {
        id := pid
        ty := pty
        own := if p.borrow then .borrowed else mapOwn p.own
      }
      ps := ps ++ [vp]
    let val' ← translateCode jd.value
    let k' ← translateCode k
    return .jpDecl jid ps val' k'
  | .jmp j args =>
    return .jmp (← idOf j) (← args.toList.mapM translateArg)
  | .cases cs =>
    let did ← idOf cs.discr
    let isSharedDiscr := (← get).isSharedVars.contains cs.discr
    let rec buildAlts (alts : List (LCNF.Alt .impure)) : BridgeM RawLCNFAlts := do
      match alts with
      | [] => return .nil
      | [last] =>
        match last with
        | .default body => return .cons (.defaultAlt (← translateCode body)) .nil
        | .ctorAlt info body =>
          if isSharedDiscr then
            return .cons (.ctorAlt info.cidx (← translateCode body)) .nil
          else
            return .cons (.defaultAlt (← translateCode body)) .nil
      | a :: rest =>
        let head ← match a with
          | .ctorAlt info body => pure (RawLCNFAlt.ctorAlt info.cidx (← translateCode body))
          | .default body => pure (RawLCNFAlt.defaultAlt (← translateCode body))
        return .cons head (← buildAlts rest)
    return .cases did (← buildAlts cs.alts.toList)
  | .return x => return .returnVar (← idOf x)
  | .unreach _ => return .unreach
  | .oset x i y k => return .oset (← idOf x) i (← translateArg y) (← translateCode k)
  | .sset x slot off y _ k => return .sset (← idOf x) (slot * 8 + off) (← idOf y) (← translateCode k)
  | .uset x slot y k => return .sset (← idOf x) (slot * 8) (← idOf y) (← translateCode k)
  | .setTag x cidx k => return .setTag (← idOf x) cidx (← translateCode k)
  | .inc x n _ p k => return .inc (← idOf x) n p (← translateCode k)
  | .dec x n _ p _ k => return .dec (← idOf x) n p (← translateCode k)
  | .del x k => return .del (← idOf x) (← translateCode k)

private def translateImpureDeclWithMap (d : LCNF.Decl .impure) :
    CompilerM (FnDecl × Std.HashMap FVarId Nat) := do
  let mono? ← getMonoDecl? d.name
  let action : BridgeM RawLCNFDecl := do
    let mut ps : List Verification.Param := []
    for h : i in *...d.params.size do
      let p := d.params[i]
      let pid ← idOf p.fvarId
      let pty := match mono? >>= (·.params[i]?) with
        | some mp => if isRefImpureTy p.type then monoExprToTypeTag mp.type else .scalar
        | none => if isRefImpureTy p.type then Verification.TypeTag.obj "StackAllocCorrespondence.Pair64" else .scalar
      modify fun s => { s with varTys := s.varTys.insert p.fvarId pty }
      let lends ← Uniqueness.lendsAt {} d.name i
      let vp : Verification.Param := {
        id := pid
        ty := pty
        own := if p.borrow then .borrowed else mapOwn p.own
        lends := lends
      }
      ps := ps ++ [vp]
    let resTy := match mono? with
      | some md => if isRefImpureTy d.type then monoExprToTypeTag md.type.getForallBody else .scalar
      | none => if isRefImpureTy d.type then Verification.TypeTag.obj "StackAllocCorrespondence.Pair64" else .scalar
    let .code body := d.value | throwError "expected code"
    let rawBody ← translateCode body
    return {
      name := d.name.toString
      params := ps
      resultOwn := mapOwn d.resultOwn
      resultTy := resTy
      body := rawBody
    }
  let (raw, st) ← action.run {}
  return (translateRawLCNFDecl raw, st.ids)

private def sameNatSet (a b : List Nat) : Bool :=
  a.all (b.contains ·) && b.all (a.contains ·)

#eval show CoreM Unit from do
  let helperNames : Array Name := #[
    ``sumPair64, ``diffPair64, ``readBig60, ``addPairClosure,
    ``consumeOwnedPair, ``retainBorrowPair, ``recBorrowWalk, ``scoreHolder, ``mutualOdd
  ]
  let mut progHelpers : Prog := []
  for hn in helperNames do
    let some hd ← getLocalImpureDecl? hn | throwError "missing helper {hn}"
    let (vfn, _) ← CompilerM.run (phase := .impure) (translateImpureDeclWithMap hd)
    progHelpers := progHelpers ++ [vfn]

  let checkCorrespondence (fnName : Name) (expectedCount : Nat) (allowRecOpt : Bool := false) :
      CoreM Unit := do
    let some d ← getLocalImpureDecl? fnName | throwError "missing decl {fnName}"
    let isRec := StackAlloc.hasSccCallCycle #[d]
    let scc : NameSet := ({} : NameSet).insert d.name
    let (compilerPromoted, vfn, idMap) ←
      withOptions (fun o => compiler.stackAlloc.allowRecursive.set o allowRecOpt) do
        CompilerM.run (phase := .impure) do
          let prom ← StackAlloc.collectStackLocalCtors scc d isRec
          let (vf, m) ← translateImpureDeclWithMap d
          return (prom, vf, m)
    let mut compilerIds : List Nat := []
    for (fv, _) in compilerPromoted do
      let some vid := idMap[fv]? | throwError "missing mapped id in {fnName}"
      compilerIds := vid :: compilerIds
    let prog := progHelpers ++ [vfn]
    let allowPred : String → Bool := fun nm => allowRecOpt && nm == vfn.name
    let verifIds := discoverStackLocals correspLayouts prog vfn allowPred
    unless compilerPromoted.size == expectedCount do
      throwError "{fnName}: StackAlloc promoted {compilerPromoted.size}, expected {expectedCount}"
    unless sameNatSet compilerIds verifIds do
      throwError "{fnName}: 1-to-1 mismatch! StackAlloc={compilerIds} vs StackAllocSoundness={verifIds}"

  -- Positive promotions (1-to-1 exact candidate match)
  checkCorrespondence ``correspBorrowPair 1
  checkCorrespondence ``correspInplaceBump 1
  checkCorrespondence ``correspBranchJp 1
  checkCorrespondence ``correspTenBig60 8

  -- Recursive-SCC default skip vs. opt-in promotion (1-to-1 exact match, including mutual recursion)
  checkCorrespondence ``correspRecSkip 0 (allowRecOpt := false)
  checkCorrespondence ``correspRecOptIn 0 (allowRecOpt := false)
  checkCorrespondence ``correspRecOptIn 1 (allowRecOpt := true)
  checkCorrespondence ``mutualEven 0 (allowRecOpt := false)
  checkCorrespondence ``mutualEven 1 (allowRecOpt := true)

  -- Negative / fail-closed escape controls (1-to-1 exact rejection = 0)
  checkCorrespondence ``correspReturnEscape 0
  checkCorrespondence ``correspStoreEscape 0
  checkCorrespondence ``correspPapEscape 0
  checkCorrespondence ``correspOwnedCallEscape 0
  checkCorrespondence ``correspRetainBorrowEscape 0
  checkCorrespondence ``correspRecBorrowCallee 0
  checkCorrespondence ``correspObjFieldDecFallback 0

  -- Execute bridged `correspBorrowPair` (with concrete args 19, 23 -> `(19 + 23) + 19 = 61`)
  -- on `ImpureSemantics.stepsN`, confirming exact scalar result and `finalHeap = []` (`0` heap allocs)!
  let some dSum ← getLocalImpureDecl? ``sumPair64 | throwError "missing sumPair64"
  let (vSumPair, _) ← CompilerM.run (phase := .impure) (translateImpureDeclWithMap dSum)
  let some dBorrow ← getLocalImpureDecl? ``correspBorrowPair | throwError "missing correspBorrowPair"
  let (vBorrow, _) ← CompilerM.run (phase := .impure) (translateImpureDeclWithMap dBorrow)
  let progBorrow : Prog := [vSumPair, vBorrow]
  let ownErrs := checkProgram layer1NonDowngrade correspLayouts progBorrow false
  unless ownErrs.isEmpty do
    throwError "unexpected OwnershipSoundness errors on progBorrow: {repr ownErrs}"
  let env0 : Verification.Env :=
    [(vBorrow.params[0]!.id, .scalar 19), (vBorrow.params[1]!.id, .scalar 23)]
  let outH := stepsN progBorrow 40 (mkEntryState vBorrow [] env0)
  let outS := stepsN (lowerProgToStack correspLayouts progBorrow) 40
    (mkEntryState (lowerFnToStack correspLayouts progBorrow vBorrow) [] env0)
  match outH, outS with
  | .halted (.scalar rH) hH, .halted (.scalar rS) hS =>
    assert! rH == 61 && rS == 61
    assert! hH.length == 1 && hS.isEmpty
  | _, _ => throwError "unexpected execution outcome on bridged correspBorrowPair"

  -- Synthetic 1-to-1 correspondence tests for:
  -- (A) `Code.jp` back-edge loop (`preDropped` + `inLoopTemp` promoted; `outerAcross` + `inLoopCarried` rejected)
  -- (B) `objs = 1` (`PairHolder`) dropped via explicit child `oproj`+`dec` + `Code.del` (promoted by BOTH!)
  let pairInfo : CtorInfo := { name := ``Pair64.mk, cidx := 0, size := 0, usize := 0, ssize := 16 }
  let holderInfo : CtorInfo := { name := ``PairHolder.mk, cidx := 0, size := 1, usize := 0, ssize := 8 }
  CompilerM.run (phase := .impure) do
    -- (A) `Code.jp` back-edge loop
    let pFlag ← mkAuxParam ImpureType.uint8
    let preDropped ← mkLetDecl `preDropped ImpureType.object (.ctor pairInfo #[])
    let outerAcross ← mkLetDecl `outerAcross ImpureType.object (.ctor pairInfo #[])
    let jpCarryParam ← mkAuxParam ImpureType.object
    let inLoopTemp ← mkLetDecl `inLoopTemp ImpureType.object (.ctor pairInfo #[])
    let inLoopCarried ← mkLetDecl `inLoopCarried ImpureType.object (.ctor pairInfo #[])
    let retVal ← mkLetDecl `retVal ImpureType.uint64 (.lit (.uint64 0))
    let loopJpId ← mkFreshFVarId
    let exitBranch : LCNF.Code .impure :=
      .dec jpCarryParam.fvarId 1 true false (some 0) <|
      .dec outerAcross.fvarId 1 true false (some 0) <|
      .let retVal (.return retVal.fvarId)
    let stepBranch : LCNF.Code .impure :=
      .let inLoopTemp <|
      .dec inLoopTemp.fvarId 1 true false (some 0) <|
      .let inLoopCarried <|
      .dec jpCarryParam.fvarId 1 true false (some 0) <|
      .jmp loopJpId #[.fvar inLoopCarried.fvarId]
    let loopBody : LCNF.Code .impure :=
      .cases (.mk ``Bool ImpureType.uint64 pFlag.fvarId #[
        .ctorAlt { name := ``Bool.false, cidx := 0, size := 0, usize := 0, ssize := 0 } exitBranch,
        .default stepBranch
      ])
    let loopJp : FunDecl .impure := .mk loopJpId `loopJp #[jpCarryParam] ImpureType.uint64 loopBody
    let initCarry ← mkLetDecl `initCarry ImpureType.object (.erased)
    let loopDecl : LCNF.Decl .impure := {
      name := `_corresp_jp_loop
      levelParams := []
      type := ImpureType.uint64
      params := #[pFlag]
      value := .code (
        .let preDropped <|
        .dec preDropped.fvarId 1 true false (some 0) <|
        .let outerAcross <|
        .let initCarry <|
        .jp loopJp (.jmp loopJpId #[.fvar initCarry.fvarId]))
      inlineAttr? := none
    }
    let loopProm ← StackAlloc.collectStackLocalCtors ({} : NameSet) loopDecl false
    let (vLoop, loopMap) ← translateImpureDeclWithMap loopDecl
    let cLoopIds := loopProm.fold (init := ([] : List Nat)) fun acc fv _ => loopMap[fv]! :: acc
    let vLoopIds := discoverStackLocals correspLayouts [vLoop] vLoop
    assert! loopProm.size == 2
    assert! sameNatSet cLoopIds vLoopIds

    -- (B) `objs = 1` (`PairHolder`) cleaned up via child release + `del`
    let pChild ← mkAuxParam ImpureType.object
    let holderDeclLet ← mkLetDecl `holderLocal ImpureType.object (.ctor holderInfo #[.fvar pChild.fvarId])
    let projChild ← mkLetDecl `projChild ImpureType.object (.oproj 0 holderDeclLet.fvarId)
    let retZero ← mkLetDecl `retZero ImpureType.uint64 (.lit (.uint64 9))
    let holderDelDecl : LCNF.Decl .impure := {
      name := `_corresp_holder_del
      levelParams := []
      type := ImpureType.uint64
      params := #[pChild]
      value := .code (
        .let holderDeclLet <|
        .let projChild <|
        .dec projChild.fvarId 1 true false none <|
        .del holderDeclLet.fvarId <|
        .let retZero (.return retZero.fvarId))
      inlineAttr? := none
    }
    let holderProm ← StackAlloc.collectStackLocalCtors ({} : NameSet) holderDelDecl false
    let (vHolder, holderMap) ← translateImpureDeclWithMap holderDelDecl
    let cHolderIds := holderProm.fold (init := ([] : List Nat)) fun acc fv _ => holderMap[fv]! :: acc
    let vHolderIds := discoverStackLocals correspLayouts [vHolder] vHolder
    assert! holderProm.size == 1
    assert! sameNatSet cHolderIds vHolderIds

end StackAllocCorrespondence
