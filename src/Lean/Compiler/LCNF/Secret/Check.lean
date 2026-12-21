/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
module

prelude
public import Lean.Compiler.LCNF.CompilerM
public import Lean.Compiler.LCNF.Secret.Contract
import Lean.Compiler.LCNF.ElimDead
import Lean.Compiler.LCNF.InferType
import Lean.Compiler.LCNF.Internalize
import Lean.Compiler.LCNF.NonDowngradeable
import Lean.Compiler.LCNF.PhaseExt
import Lean.Compiler.LCNF.Uniqueness.Check
import Lean.Compiler.LCNF.Uniqueness.Lend
import Init.Data.CT
import Init.Data.String.TakeDrop
import Init.Util
import Init.While

/-!
# Mono-phase `@[secret]` constant-time taint checker and `declassify%` lowering

Runs at the end of the `.mono` phase (right after `Uniqueness.checkAndStrip` and before
`extractClosed` / `toImpure`):

1. Verifies that every user declaration taking or returning a `@[secret]` heap type (`isSecretType`
   or `SecretBuffer`) uses `@*` unique ownership or `@&` non-escaping borrows, and that local
   `@[secret]` heap values are never duplicated into unmarked containers or captured by closures.
2. Runs fail-closed constant-time taint analysis on every `@[secret]` function (following
   compiler-synthesized batch/loop helpers to fixed point), rejecting secret control-flow splits,
   division/remainder, floating-point ops, `Nat`/`Int` bignum ops on secrets, secret shift counts,
   secret memory indexing, calls to non-`@[secret]` functions with secret arguments, and `@pub`
   results that are neither public nor declassified.
   Every other function of a checked batch that mentions a `@[secret]` type gets the same analysis
   with a narrower notion of secret: a value of a `@[secret]` type is an opaque handle it may pass
   on, and what it reads out of one (a field, a `SecretBuffer` byte or verdict) is secret and must
   not reach a branch, a variable-time operation, a non-`@[secret]` callee, or its own result.
3. Strips `lcDeclassify` (and `lcDeclassify._redArg`) into `CT.barrier64` on fixed-width words (or
   identity substitution after barrier).
-/

public section

namespace Lean.Compiler.LCNF.Secret

/-! ## Bounded constructor-aware taint lattice -/

inductive Taint where
  | pub
  | sec
  /-- Constructor value with tag secrecy `tagSec` and per-field taints `fields`. -/
  | ctor (tagSec : Bool) (fields : Array Taint)
  deriving Inhabited, BEq, Repr

namespace Taint

def isTagSec : Taint → Bool
  | .pub => false
  | .sec => true
  | .ctor tagSec _ => tagSec

partial def anySec : Taint → Bool
  | .pub => false
  | .sec => true
  | .ctor tagSec fields => tagSec || fields.any anySec

def normalize : Taint → Taint
  | .ctor false #[] => .pub
  | .ctor true #[] => .sec
  | t => t

partial def capDepth (maxDepth : Nat) : Taint → Taint
  | .pub => .pub
  | .sec => .sec
  | t@(.ctor tagSec fields) =>
    if maxDepth == 0 then
      if t.anySec then .sec else .pub
    else
      normalize (.ctor tagSec (fields.map (capDepth (maxDepth - 1))))

def field (t : Taint) (idx : Nat) : Taint :=
  match t with
  | .pub => .pub
  | .sec => .sec
  | .ctor tagSec fields =>
    if tagSec then .sec else fields[idx]?.getD .pub

partial def join : Taint → Taint → Taint
  | .sec, _ | _, .sec => .sec
  | .pub, t | t, .pub => t
  | .ctor tag1 f1, .ctor tag2 f2 =>
    let n := max f1.size f2.size
    let fields := (Array.range n).map fun i => join (f1[i]?.getD .pub) (f2[i]?.getD .pub)
    capDepth 4 (.ctor (tag1 || tag2) fields)

end Taint

private def joinTaintArrays (a b : Array Taint) : Array Taint :=
  let n := max a.size b.size
  (Array.range n).map fun i => Taint.join (a[i]?.getD .pub) (b[i]?.getD .pub)

private def mergeParamPub (prev? : Option (Array Bool)) (cur : Array Bool) : Array Bool :=
  match prev? with
  | none => cur
  | some prev =>
    let n := max prev.size cur.size
    (Array.range n).map fun i => (prev[i]?.getD false) && (cur[i]?.getD false)

/-! ## Classification of `.mono` primitive operations -/

private def isFixedUnsignedType (p : Name) : Bool :=
  p == `UInt8 || p == `UInt16 || p == `UInt32 || p == `UInt64 || p == `USize

private def isFixedSignedType (p : Name) : Bool :=
  p == `Int8 || p == `Int16 || p == `Int32 || p == `Int64 || p == `ISize

private def isFixedIntType (p : Name) : Bool :=
  isFixedUnsignedType p || isFixedSignedType p

private def isDivModPrim : Name → Bool
  | .str p op =>
    (isFixedIntType p || p == `Nat || p == `Int || p == `BitVec) &&
    (op == "div" || op == "mod" || op == "ediv" || op == "emod" ||
     op == "tdiv" || op == "tmod" || op == "fdiv" || op == "fmod" ||
     op == "udiv" || op == "umod" || op == "sdiv" || op == "smod" || op == "srem")
  | _ => false

private def isFloatPrim : Name → Bool
  | .str p _ => p == `Float || p == `Float32
  | _ => false

private def isFixedWidthShiftPrim : Name → Bool
  | .str p op => isFixedIntType p && (op == "shiftLeft" || op == "shiftRight")
  | _ => false

private def isFixedWidthCastOp (op : String) : Bool :=
  op == "toUInt8" || op == "toUInt16" || op == "toUInt32" || op == "toUInt64" || op == "toUSize" ||
  op == "toInt8" || op == "toInt16" || op == "toInt32" || op == "toInt64" || op == "toISize" ||
  op == "ofBitVec" || op == "toBitVec"

private def isSafeCTScalarPrim : Name → Bool
  | ``Bool.decEq | ``instDecidableEqBool
  | ``instDecidableEqUInt8 | ``instDecidableEqUInt16 | ``instDecidableEqUInt32
  | ``instDecidableEqUInt64 | ``instDecidableEqUSize
  | ``instDecidableEqInt8 | ``instDecidableEqInt16 | ``instDecidableEqInt32
  | ``instDecidableEqInt64 | ``instDecidableEqISize => true
  | .str p op =>
    isFixedIntType p &&
    (op == "add" || op == "sub" || op == "mul" || op == "neg" ||
     op == "land" || op == "lor" || op == "xor" || op == "complement" ||
     op == "decEq" || op == "decLt" || op == "decLe" ||
     isFixedWidthCastOp op)
  | _ => false

private def isBignumPrim : Name → Bool
  | .str `Nat _ => true
  | .str `Int _ => true
  | .str p op =>
    (isFixedIntType p || p == `Bool || p == `Char) &&
    (op == "toNat" || op == "ofNat" || op == "ofNatLT" || op == "ofNatCore" ||
     op == "ofNatClamp" || op == "ofNatTruncate" || op == "toInt" || op == "ofInt")
  | _ => false

/-- Returns index argument positions for memory-indexing primitives. -/
private def memoryIndexPositions? (f : Name) : Option (Array Nat × Bool) :=
  if f == ``SecretBuffer.uget then some (#[1], false)
  else if f == ``SecretBuffer.uset then some (#[1], false)
  else if f == ``Array.uget || f == ``Array.ugetBorrowed ||
          f == ``Array.getInternal || f == ``Array.getInternalBorrowed then
    some (#[2], false)
  else if f == ``Array.get!Internal || f == ``Array.get!InternalBorrowed then
    some (#[3], false)
  else if f == ``Array.uset || f == ``Array.set || f == ``Array.set! || f == ``Array.setIfInBounds then
    some (#[2], true)
  else if f == ``Array.swap || f == ``Array.swapIfInBounds then
    some (#[2, 3], true)
  else if f == ``ByteArray.uget || f == ``ByteArray.get || f == ``ByteArray.get! ||
          f == `FloatArray.uget || f == `FloatArray.get || f == `FloatArray.get! then
    some (#[1], false)
  else if f == ``ByteArray.uset || f == ``ByteArray.set || f == ``ByteArray.set! ||
          f == `FloatArray.uset || f == `FloatArray.set || f == `FloatArray.set! then
    some (#[1], true)
  else
    none

/-! ## Local `@[secret]` heap non-duplication check -/

private def isSecretMonoHeapType (type : Expr) : CoreM Bool := do
  match type.getAppFn with
  | .const n _ => isSecretHeapConst n
  | _ => return false

private def constArity? (batch : Array (Decl .pure)) (f : Name) : CompilerM (Option Nat) := do
  if let some d := batch.find? (·.name == f) then
    return some d.params.size
  if let some sig ← getImpureSignature? f then
    return some sig.params.size
  if let some d ← getMonoDecl? f then
    return some d.params.size
  if let some bits ← Uniqueness.getLends? f then
    return some bits.size
  return none

private partial def checkLocalSecretNoDup (batch : Array (Decl .pure)) (decl : Decl .pure) : CompilerM Bool := do
  let .code code := decl.value | return false
  let env ← getEnv
  unless declNeedsSecret env decl do return false
  let mut secretVars : FVarIdSet := {}
  for p in decl.params do
    if (← isSecretMonoHeapType p.type) then
      secretVars := secretVars.insert p.fvarId
  let (acode, _) := Uniqueness.annotate {} code
  let errs ← checkACode env decl.name acode secretVars |>.run #[]
  for msg in errs.2 do
    logError msg
  return !errs.2.isEmpty
where
  addDupErr (msg : String) : StateRefT (Array String) CompilerM Unit :=
    modify fun es => if es.contains msg then es else es.push msg

  checkACode (env : Environment) (root : Name) (code : Uniqueness.ACode) (secretVars : FVarIdSet) :
      StateRefT (Array String) CompilerM Unit := do
    match code with
    | .let ldecl live k =>
      let mut secretVars := secretVars
      if (← liftM (isSecretMonoHeapType ldecl.type)) then
        secretVars := secretVars.insert ldecl.fvarId
      match ldecl.value with
      | .const f _ args =>
        if let some (.ctorInfo ci) := env.find? f then
          if args.size < ci.numParams + ci.numFields then
            for a in args do
              if let .fvar x := a then
                if Std.TreeSet.contains secretVars x then
                  addDupErr s!"in `{root}`, `@[secret]` value cannot be captured by a closure (`{f}`)"
          else
            let mut seen : FVarIdSet := {}
            for a in args do
              if let .fvar x := a then
                if Std.TreeSet.contains secretVars x then
                  if Std.TreeSet.contains seen x || Std.TreeSet.contains live x then
                    addDupErr s!"in `{root}`, `@[secret]` value cannot be shared or duplicated across `{f}`; `@[secret]` values have unique ownership (`m_rc == 1`)"
                  seen := seen.insert x
        else if !isDeclassifyConst f && f != ``dbgTraceIfShared then
          let arity? ← liftM (constArity? batch f)
          if arity?.any (args.size < ·) then
            -- After `lambdaLifting`, closures are partial applications `.const f _ args`.
            for a in args do
              if let .fvar x := a then
                if Std.TreeSet.contains secretVars x then
                  addDupErr s!"in `{root}`, `@[secret]` value cannot be captured by a closure (`{f}`)"
          else if env.contains f || arity?.isSome then
            let mut consumed : FVarIdSet := {}
            for h : i in *...args.size do
              if let .fvar x := args[i] then
                if Std.TreeSet.contains secretVars x then
                  let lent ← liftM (Uniqueness.lendsAt {} f i)
                  if !lent then
                    if Std.TreeSet.contains consumed x || Std.TreeSet.contains live x then
                      addDupErr s!"in `{root}`, `@[secret]` value cannot be shared across `{f}`; lend via `@&` or move uniquely via `@*`"
                    consumed := consumed.insert x
            for h : i in *...args.size do
              if let .fvar x := args[i] then
                if Std.TreeSet.contains secretVars x && Std.TreeSet.contains consumed x then
                  let lent ← liftM (Uniqueness.lendsAt {} f i)
                  if lent then
                    addDupErr s!"in `{root}`, `@[secret]` value cannot be simultaneously consumed and borrowed in `{f}`"
      | .fvar _ args =>
        for a in args do
          if let .fvar x := a then
            if Std.TreeSet.contains secretVars x then
              addDupErr s!"in `{root}`, `@[secret]` value cannot be passed to an indirect closure call"
      | _ => pure ()
      checkACode env root k secretVars
    | .fn fdecl captured body k =>
      for x in captured do
        if Std.TreeSet.contains secretVars x then
          addDupErr s!"in `{root}`, `@[secret]` value cannot be captured by a closure (`{fdecl.binderName}`)"
      let mut inner := secretVars
      for p in fdecl.params do
        if (← liftM (isSecretMonoHeapType p.type)) then
          inner := inner.insert p.fvarId
      checkACode env root body inner
      checkACode env root k secretVars
    | .jp jdecl _ body k =>
      let mut inner := secretVars
      for p in jdecl.params do
        if (← liftM (isSecretMonoHeapType p.type)) then
          inner := inner.insert p.fvarId
      checkACode env root k secretVars
      checkACode env root body inner
    | .cases _ _ alts =>
      for (alt?, body) in alts do
        let mut inner := secretVars
        if let some (_, params) := alt? then
          for p in params do
            if (← liftM (isSecretMonoHeapType p.type)) then
              inner := inner.insert p.fvarId
        checkACode env root body inner
    | .jmp .. | .ret _ | .unreach => return

/-! ## Constant-time taint analysis -/

private structure Ctx where
  root : Name
  /--
  `false` when `root` is not `@[secret]`: taint then starts only where the contents of a
  `@[secret]` value are read, and values of `@[secret]` types themselves stay public handles.
  -/
  secretMode : Bool := true
  batch : Array (Decl .pure)
  inHelper? : Option Name := none
  stack : List Name := []

private structure St where
  taints : FVarIdMap Taint := {}
  strs : FVarIdMap String := {}
  jpParams : FVarIdMap (Array (Param .pure)) := {}
  jpTaints : FVarIdMap (Array Taint) := {}
  jpReached : FVarIdSet := {}
  topExits : Array Taint := #[]
  helperExits : Array Taint := #[]
  helperBacks : NameMap (Array Taint) := {}
  helperResults : NameMap Taint := {}
  helperAsked : NameSet := {}
  taggedHelpers : NameSet := {}
  helperParamPub : NameMap (Array Bool) := {}
  foreignDecls : NameMap (Option (Decl .pure)) := {}
  errors : Array String := #[]

private abbrev CheckM := ReaderT Ctx <| StateRefT St CompilerM

private def addError (msg : String) : CheckM Unit :=
  modify fun s => if s.errors.contains msg then s else { s with errors := s.errors.push msg }

/--
Reports that the function being checked does `what`. `secretHint` is the advice for a `@[secret]`
function; any other function is told to become `@[secret]` or declassify.
-/
private def addViolation (what : String) (secretHint : String := "") : CheckM Unit := do
  let ctx ← read
  if ctx.secretMode then
    addError s!"`@[secret]` function `{ctx.root}` {what}{secretHint}"
  else
    addError s!"function `{ctx.root}` {what}; mark `{ctx.root}` as `@[secret]` or use explicit `declassify%`"

/-- Taint of a value the analysis knows nothing about. -/
private def unknownTaint : CheckM Taint :=
  return if (← read).secretMode then .sec else .pub

private def taintOf (x : FVarId) : CheckM Taint := do
  match (← get).taints.get? x with
  | some t => return t
  | none => unknownTaint

/-- Whether a value of mono type `type` is a `@[secret]` object rather than data read out of one. -/
private def isSecretHandleType (env : Environment) (type : Expr) : Bool :=
  match type.getAppFn with
  | .const n _ => isSecretTypeOrBuf env n
  | _ => false

private def bindTaint (x : FVarId) (t : Taint) : CheckM Unit :=
  modify fun s => { s with taints := s.taints.insert x t }

private def argTaint : Arg .pure → CheckM Taint
  | .fvar x => taintOf x
  | .erased | .type _ => return .pub

private def describeFVar (x : FVarId) : CheckM String := do
  try
    let n ← getBinderName x
    if n.isAnonymous || n.isInternal then
      return "<expr>"
    else
      return toString n
  catch _ =>
    return "<expr>"

private def getForeignHelper? (f : Name) : CheckM (Option (Decl .pure)) := do
  if let some d? := (← get).foreignDecls.find? f then return d?
  let d? ← (← getMonoDecl? f).mapM fun d => liftM (m := CompilerM) d.internalize
  modify fun s => { s with foreignDecls := s.foreignDecls.insert f d? }
  return d?

private def findSynthesizedHelper? (f : Name) : CheckM (Option (Decl .pure × Bool)) := do
  let env ← getEnv
  let isSynth :=
    if !env.contains f then
      match f with
      | .str p "_redArg" => !env.contains p || isSecretFn env p
      | _ => true
    else
      false
  unless isSynth do return none
  if let some d := (← read).batch.find? (·.name == f) then
    return some (d, true)
  if let some d ← getForeignHelper? f then
    return some (d, false)
  return none

mutual

private partial def evalLet (ldecl : LetDecl .pure) (tail : Bool) : CheckM (Option Taint) := do
  let secretMode := (← read).secretMode
  let env ← getEnv
  match ldecl.value with
  | .lit (.str s) =>
    modify fun st => { st with strs := st.strs.insert ldecl.fvarId s }
    return some .pub
  | .lit _ | .erased =>
    return some .pub
  | .proj typeName idx s =>
    if !secretMode && isSecretTypeOrBuf env typeName then
      return some .sec
    return some ((← taintOf s).field idx)
  | .fvar f args =>
    if args.isEmpty then
      return some (← taintOf f)
    if (← taintOf f).anySec then
      addViolation "performs an indirect call through a secret function value"
    let argTaints ← args.mapM argTaint
    if argTaints.any Taint.anySec then
      addViolation "passes a secret value to an indirect closure call"
      return some .sec
    return some (if secretMode && exprMentionsSecretType env ldecl.type then .sec else .pub)
  | .const f _ args =>
    if isDeclassifyConst f then
      return some .pub
    if f == ``dbgTraceIfShared then
      if let #[_, .fvar tagVar, valArg] := args then
        if let some tag := (← get).strs.get? tagVar then
          if tag.startsWith "uniq:" || tag.startsWith "claim:" then
            return some (← argTaint valArg)
      let argTaints ← args.mapM argTaint
      if argTaints.any Taint.anySec then
        addViolation s!"calls non-`@[secret]` function `{f}` with a secret argument"
        return some .sec
      return some .pub
    if let some (.ctorInfo ctor) := env.find? f then
      let fieldArgs := if ctor.numParams ≤ args.size then args.extract ctor.numParams args.size else args
      let fieldTaints ← fieldArgs.mapM argTaint
      return some (Taint.capDepth 4 (.ctor false fieldTaints))
    if isDivModPrim f then
      let argTaints ← args.mapM argTaint
      if argTaints.any Taint.anySec then
        addViolation s!"uses variable-latency division/remainder `{f}` on a secret value"
        return some .sec
      return some .pub
    if isFloatPrim f then
      if !secretMode && !(← args.mapM argTaint).any Taint.anySec then
        return some .pub
      addViolation s!"uses floating-point operation `{f}`, which is not constant-time"
      return some .sec
    if isFixedWidthShiftPrim f then
      let countSec ← match args[1]? with
        | some a => pure (← argTaint a).anySec
        | none => pure false
      if countSec then
        addViolation s!"shifts by a secret shift count in `{f}`" "; shift amounts must be public"
        return some .sec
      let valSec ← match args[0]? with
        | some a => pure (← argTaint a).anySec
        | none => pure false
      return some (if valSec then .sec else .pub)
    if let some (idxPositions, isMutWrite) := memoryIndexPositions? f then
      let mut badIdx := false
      for pos in idxPositions do
        if let some a := args[pos]? then
          if (← argTaint a).anySec then
            badIdx := true
      if badIdx then
        addViolation s!"indexes memory (`{f}`) with a secret index"
        return some .sec
      if f == ``SecretBuffer.uget || f == ``SecretBuffer.uset then
        return some .sec
      let argTaints ← args.mapM argTaint
      let anyArgSec := argTaints.any Taint.anySec
      if isMutWrite && anyArgSec then
        addViolation s!"writes secret data into variable-capacity container via `{f}`" "; use `SecretBuffer` instead"
        return some .sec
      return some (if anyArgSec then .sec else .pub)
    if isBignumPrim f then
      let argTaints ← args.mapM argTaint
      if argTaints.any Taint.anySec then
        addViolation s!"uses arbitrary-precision `Nat`/`Int` operation `{f}` on a secret value" "; use fixed-width `UInt64`/`USize` arithmetic instead"
        return some .sec
      return some .pub
    if isSafeCTScalarPrim f then
      let argTaints ← args.mapM argTaint
      return some (if argTaints.any Taint.anySec then .sec else .pub)
    if isEffectiveSecretFn env f then
      let sig? ← liftM (getSecretSig? f)
      let argTaints ← args.mapM argTaint
      for h : i in *...argTaints.size do
        if (sig?.bind (·.paramPub[i]?)).getD false && argTaints[i].anySec then
          let pName := (sig?.bind (·.paramNames[i]?)).getD .anonymous
          let pLabel := if pName.isAnonymous || pName.isInternal then s!"parameter #{i + 1}" else s!"`{pName}`"
          addViolation s!"passes a secret value to `@pub` {pLabel} of `{f}`"
      if (sig?.map (·.resultPub)).getD false || secretPubResultExt.isTagged env f then
        return some .pub
      if f == ``SecretBuffer.ctEq then
        return some .sec
      if f == ``SecretBuffer.alloc then
        return some (← unknownTaint)
      if isBuiltinSecretFn f then
        return some (if argTaints.any Taint.anySec then .sec else .pub)
      if argTaints.any Taint.anySec then
        return some .sec
      if secretMode && (exprMentionsSecretType env ldecl.type || args.isEmpty) then
        return some .sec
      return some .pub
    if let some (hdecl, inBatch) ← findSynthesizedHelper? f then
      if inBatch && secretMode then
        modify fun s => { s with taggedHelpers := s.taggedHelpers.insert hdecl.name }
      return ← callHelper hdecl args tail
    let argTaints ← args.mapM argTaint
    if argTaints.any Taint.anySec then
      addViolation s!"calls non-`@[secret]` function `{f}` with a secret argument"
      return some .sec
    if secretMode then
      return some (if exprMentionsSecretType env ldecl.type then .sec else .pub)
    let readsSecret := (env.getProjectionFnInfo? f).any fun info => isSecretCtor env info.ctorName
    return some (if readsSecret then .sec else .pub)

private partial def callHelper (hdecl : Decl .pure) (args : Array (Arg .pure)) (tail : Bool) :
    CheckM (Option Taint) := do
  let .code body := hdecl.value | do
    let ts ← args.mapM argTaint
    return some (if ts.any Taint.anySec then .sec else .pub)
  let h := hdecl.name
  let argTaints ← args.mapM fun a => return Taint.capDepth 4 (← argTaint a)
  if args.size != hdecl.params.size then
    -- Partial/over application of a lifted helper: missing params are analyzed as unknown values.
    let ctx ← read
    if ctx.stack.contains h then
      return some .sec
    let saved ← get
    let unknown ← unknownTaint
    let mut entry := Array.emptyWithCapacity hdecl.params.size
    for idx in *...hdecl.params.size do
      let t := if idx < argTaints.size then argTaints[idx]! else unknown
      entry := entry.push t
      bindTaint hdecl.params[idx]!.fvarId t
    withReader (fun c => { c with inHelper? := some h, stack := h :: c.stack }) do
      walkCode body
    let st ← get
    let res := st.helperExits.foldl Taint.join .pub
    let pubFlags := entry.map fun t => !t.anySec
    let helperParamPub := st.helperParamPub.insert h (mergeParamPub (st.helperParamPub.find? h) pubFlags)
    set { saved with
      errors := st.errors
      taggedHelpers := st.taggedHelpers
      helperParamPub
      foreignDecls := st.foreignDecls }
    return some (if res.anySec || argTaints.any Taint.anySec then .sec else res)
  let ctx ← read
  if ctx.stack.contains h then
    let prev := ((← get).helperBacks.find? h).getD (hdecl.params.map fun _ => .pub)
    let merged := joinTaintArrays prev argTaints
    modify fun s => { s with helperBacks := s.helperBacks.insert h merged }
    if tail && ctx.inHelper? == some h then
      return none
    modify fun s => { s with helperAsked := s.helperAsked.insert h }
    return (← get).helperResults.find? h
  let saved ← get
  let unknown ← unknownTaint
  let mut entry := argTaints
  let mut result? : Option Taint := none
  repeat
    modify fun s => { saved with
      errors := s.errors
      taggedHelpers := s.taggedHelpers
      helperParamPub := s.helperParamPub
      foreignDecls := s.foreignDecls
      helperBacks := saved.helperBacks.erase h
      helperResults := match result? with
        | some r => saved.helperResults.insert h r
        | none => saved.helperResults.erase h
      helperAsked := saved.helperAsked.erase h
      helperExits := #[] }
    for idx in *...hdecl.params.size do
      bindTaint hdecl.params[idx]!.fvarId (entry[idx]?.getD unknown)
    withReader (fun c => { c with inHelper? := some h, stack := h :: c.stack }) do
      walkCode body
    let st ← get
    let entry' := match st.helperBacks.find? h with
      | some back => joinTaintArrays entry back
      | none => entry
    let result' :=
      if st.helperExits.isEmpty then result?
      else
        let joined := Taint.capDepth 4 (st.helperExits.foldl Taint.join .pub)
        some (match result? with | some old => Taint.join old joined | none => joined)
    if entry' == entry && result' == result? then
      break
    -- Only keep errors from the converged fixed-point pass.
    modify fun s => { s with errors := saved.errors }
    entry := entry'
    result? := result'
  let st ← get
  let exits := st.helperExits
  let pubFlags := entry.map fun t => !t.anySec
  let helperParamPub := st.helperParamPub.insert h (mergeParamPub (st.helperParamPub.find? h) pubFlags)
  set { saved with
    errors := st.errors
    taggedHelpers := st.taggedHelpers
    helperParamPub
    foreignDecls := st.foreignDecls }
  if exits.isEmpty then
    return none
  return some (Taint.capDepth 4 (exits.foldl Taint.join .pub))

private partial def walkCode (code : Code .pure) : CheckM Unit := do
  match code with
  | .let ldecl k =>
    let tail := match k with
      | .return y => y == ldecl.fvarId
      | _ => false
    let some t ← evalLet ldecl tail | return
    let isHandle := !(← read).secretMode && isSecretHandleType (← getEnv) ldecl.type
    bindTaint ldecl.fvarId (if isHandle then .pub else t)
    walkCode k
  | .fun fdecl k =>
    let saved ← get
    let unknown ← unknownTaint
    for p in fdecl.params do
      bindTaint p.fvarId (if p.type.isErased then .pub else unknown)
    withReader (fun c => { c with inHelper? := some fdecl.binderName }) do
      walkCode fdecl.value
    let st ← get
    set { saved with
      errors := st.errors
      taggedHelpers := st.taggedHelpers
      foreignDecls := st.foreignDecls }
    bindTaint fdecl.fvarId .pub
    walkCode k
  | .jp jdecl k =>
    modify fun s => { s with
      jpParams := s.jpParams.insert jdecl.fvarId jdecl.params
      jpTaints := s.jpTaints.erase jdecl.fvarId
      jpReached := Std.TreeSet.erase s.jpReached jdecl.fvarId }
    walkCode k
    let st ← get
    unless Std.TreeSet.contains st.jpReached jdecl.fvarId do return
    let ts := (st.jpTaints.get? jdecl.fvarId).getD #[]
    for h : i in *...jdecl.params.size do
      let t := if jdecl.params[i].type.isErased then .pub else ts[i]?.getD .sec
      bindTaint jdecl.params[i].fvarId t
    walkCode jdecl.value
  | .jmp j args =>
    let argTaints ← args.mapM fun a => return Taint.capDepth 4 (← argTaint a)
    modify fun s =>
      let merged := match s.jpTaints.get? j with
        | some prev => joinTaintArrays prev argTaints
        | none => argTaints
      { s with
        jpTaints := s.jpTaints.insert j merged
        jpReached := s.jpReached.insert j }
  | .cases c =>
    let env ← getEnv
    let readsSecret := !(← read).secretMode && isSecretTypeOrBuf env c.typeName
    let discrTaint ← if readsSecret then pure .sec else taintOf c.discr
    let secretBranch := c.alts.size > 1 && discrTaint.isTagSec
    if secretBranch then
      let vname ← describeFVar c.discr
      let hint := "; use `CT.select64` / `CT.mask64` or explicit `declassify%`"
      if vname == "<expr>" then
        addViolation "branches on a secret value" hint
      else
        addViolation s!"branches on secret value `{vname}`" hint
    let savedTaints := (← get).taints
    for alt in c.alts do
      modify fun s => { s with taints := savedTaints }
      match alt with
      | .alt _ params k =>
        for h : j in *...params.size do
          let ft :=
            if params[j].type.isErased then .pub
            else if readsSecret && isSecretHandleType env params[j].type then .pub
            else if secretBranch then .sec
            else discrTaint.field j
          bindTaint params[j].fvarId ft
        walkCode k
      | .default k =>
        walkCode k
    modify fun s => { s with taints := savedTaints }
  | .return x =>
    let t ← taintOf x
    if (← read).inHelper?.isSome then
      modify fun s => { s with helperExits := s.helperExits.push t }
    else
      modify fun s => { s with topExits := s.topExits.push t }
  | .unreach _ => return

end

private def checkSecretFn (decl : Decl .pure) (batch : Array (Decl .pure)) :
    CompilerM (Array String × NameSet × NameMap (Array Bool) × Bool) := do
  let .code code := decl.value | return (#[], {}, {}, false)
  let sig? ← getSecretSig? decl.name
  let mut initTaints : FVarIdMap Taint := {}
  for h : i in *...decl.params.size do
    let p := decl.params[i]
    let isPub := p.type.isErased || (sig?.bind (·.paramPub[i]?)).getD false
    initTaints := initTaints.insert p.fvarId (if isPub then .pub else .sec)
  let ctx : Ctx := { root := decl.name, batch }
  let (_, st) ← (walkCode code).run ctx |>.run { taints := initTaints }
  let env ← getEnv
  let mut errors := st.errors
  if (sig?.map (·.resultMarkedPub)).getD false && st.topExits.any (·.anySec) then
    errors := errors.push s!"`@[secret]` function `{decl.name}` returns a secret value as its `@pub` result; use explicit `declassify%` if the release is intended"
  let resultIsPub :=
    errors.isEmpty &&
    !st.topExits.isEmpty &&
    st.topExits.all (!·.anySec) &&
    !exprMentionsSecretType env decl.type.getForallBody
  return (errors, st.taggedHelpers, st.helperParamPub, resultIsPub)

/-- Analyzes a function that is not `@[secret]`. -/
private def checkSecretReader (decl : Decl .pure) (batch : Array (Decl .pure)) :
    CompilerM (Array String) := do
  let .code code := decl.value | return #[]
  let mut initTaints : FVarIdMap Taint := {}
  for p in decl.params do
    initTaints := initTaints.insert p.fvarId .pub
  let ctx : Ctx := { root := decl.name, batch, secretMode := false }
  let (_, st) ← (walkCode code).run ctx |>.run { taints := initTaints }
  let mut errors := st.errors
  -- Callers treat the result as public unless it is itself a `@[secret]` handle.
  if st.topExits.any (·.anySec) then
    errors := errors.push s!"function `{decl.name}` returns a value derived from a field of a `@[secret]` type; mark `{decl.name}` as `@[secret]` or use explicit `declassify%`"
  return errors

/-! ## Stripping `lcDeclassify` into `CT.barrier64` / identity -/

private partial def codeHasDeclassify : Code .pure → Bool
  | .let decl k =>
    (match decl.value with
     | .const f _ _ => isDeclassifyConst f
     | _ => false) || codeHasDeclassify k
  | .fun decl k | .jp decl k =>
    codeHasDeclassify decl.value || codeHasDeclassify k
  | .cases c =>
    c.alts.any fun alt => codeHasDeclassify alt.getCode
  | .jmp .. | .return _ | .unreach _ => false

private def extractDeclassifyArg? (val : LetValue .pure) : Option (Arg .pure) :=
  match val with
  | .const f _ args =>
    if f == ``lcDeclassify && args.size == 3 then
      some args[2]!
    else if f == ``lcDeclassify ++ `_redArg && args.size == 1 then
      some args[0]!
    else
      none
  | _ => none

private structure StripDeclassifyState where
  subst : FVarSubst .pure := {}
  changed : Bool := false

private def castWordToU64AndBack? (t : Expr) : Option (Name × Name) :=
  if t.isConstOf ``USize then some (``USize.toUInt64, ``UInt64.toUSize)
  else if t.isConstOf ``UInt8 then some (``UInt8.toUInt64, ``UInt64.toUInt8)
  else if t.isConstOf ``UInt16 then some (``UInt16.toUInt64, ``UInt64.toUInt16)
  else if t.isConstOf ``UInt32 then some (``UInt32.toUInt64, ``UInt64.toUInt32)
  else none

private partial def stripDeclassifyCode (code : Code .pure) :
    StateRefT StripDeclassifyState CompilerM (Code .pure) := do
  match code with
  | .let decl k =>
    if let some rawArg := extractDeclassifyArg? decl.value then
      let valArg ← match rawArg with
        | .fvar y => pure <| ((← get).subst[y]?).getD (.fvar y)
        | a => pure a
      modify fun s => { s with changed := true }
      if decl.type.isConstOf ``UInt64 then
        let decl ← decl.updateValue (.const ``CT.barrier64 [] #[valArg])
        return code.updateLet! decl (← stripDeclassifyCode k)
      else if let some (toU64, fromU64) := castWordToU64AndBack? decl.type then
        let u64Type := mkConst ``UInt64
        let d1 ← mkLetDecl (← mkFreshBinderName `_x) u64Type (.const toU64 [] #[valArg])
        let d2 ← mkLetDecl (← mkFreshBinderName `_x) u64Type (.const ``CT.barrier64 [] #[.fvar d1.fvarId])
        let decl ← decl.updateValue (.const fromU64 [] #[.fvar d2.fvarId])
        return .let d1 (.let d2 (.let decl (← stripDeclassifyCode k)))
      else
        eraseLetDecl decl
        modify fun s => { s with subst := s.subst.insert decl.fvarId valArg }
        return ← stripDeclassifyCode k
    return code.updateLet! decl (← stripDeclassifyCode k)
  | .fun decl k =>
    let decl ← decl.updateValue (← stripDeclassifyCode decl.value)
    return code.updateFun! decl (← stripDeclassifyCode k)
  | .jp decl k =>
    let decl ← decl.updateValue (← stripDeclassifyCode decl.value)
    return code.updateFun! decl (← stripDeclassifyCode k)
  | .cases c =>
    let alts ← c.alts.mapM fun alt => return alt.updateCode (← stripDeclassifyCode alt.getCode)
    return code.updateAlts! alts
  | .return _ | .jmp .. | .unreach _ =>
    return code

private def stripDeclassifyDecl (decl : Decl .pure) : CompilerM (Decl .pure) := do
  let .code code := decl.value | return decl
  unless codeHasDeclassify code do return decl
  let (code, st) ← (stripDeclassifyCode code).run {}
  unless st.changed do return decl
  let code ← if st.subst.isEmpty then pure code else replaceFVars code st.subst (translator := false)
  Decl.elimDeadVars { decl with value := .code code }

/-! ## Public entrypoints for `LCNF/Main.lean` -/

/--
Whether `Uniqueness.checkAndStrip` must run on `sccs` to validate `@*` / `@&` ownership of
`@[secret]` heap types and compute lending summaries (`Uniqueness.lendsAt`).
-/
def needsUniqueCheck (sccs : Array (Array (Decl .pure))) : CompilerM Bool := do
  let env ← getEnv
  let needed := sccs.any (·.any (declNeedsSecret env))
  if needed && !isNonDowngradeable env ``SecretBuffer then
    modifyEnv fun env =>
      registerNonDowngradeableType (registerNonDowngradeableType env ``SecretBuffer) ``SecretBufferPointed
  return needed

/--
Whether `Secret.checkAndStrip` must run on `sccs`. Zero `MetaM` or `NameGenerator` work on
unannotated batches.
-/
def needsSecretCheck (sccs : Array (Array (Decl .pure))) : CompilerM Bool := do
  let env ← getEnv
  return sccs.any (·.any (declNeedsSecret env))

/--
Validates `@[secret]` heap-type `@*`/`@&` contracts, runs fail-closed constant-time taint analysis
on `@[secret]` declarations (tagging compiler-synthesized batch helpers in `secretFnExt`), checks
that the other declarations mentioning `@[secret]` types do not use what they read out of one, and
strips `lcDeclassify` markers.
-/
private partial def stampSecretCode (batch : Array (Decl .pure)) (code : Code .pure) :
    CompilerM (Code .pure) := do
  match code with
  | .let decl k =>
    let isPartialOrConst ← match decl.value with
      | .const f _ args =>
        if args.isEmpty then pure true
        else if let some (.ctorInfo ci) := (← getEnv).find? f then
          pure (args.size < ci.numParams + ci.numFields)
        else
          pure ((← constArity? batch f).any (args.size < ·))
      | .lit _ | .erased => pure true
      | _ => pure false
    let decl ← if !isPartialOrConst && !decl.isUnique && (← isSecretMonoHeapType decl.type) then
        decl.updateOwn .unique
      else pure decl
    return code.updateLet! decl (← stampSecretCode batch k)
  | .fun fdecl k =>
    let fdecl ← fdecl.updateValue (← stampSecretCode batch fdecl.value)
    return code.updateFun! fdecl (← stampSecretCode batch k)
  | .jp jdecl k =>
    let params ← jdecl.params.mapM fun p => do
      if !p.borrow && !p.isUnique && (← isSecretMonoHeapType p.type) then
        p.updateOwn .unique
      else pure p
    let val ← stampSecretCode batch jdecl.value
    let jdecl ← jdecl.update jdecl.type params val
    return code.updateFun! jdecl (← stampSecretCode batch k)
  | .cases c =>
    let alts ← c.alts.mapM fun alt => do
      match alt with
      | .alt ctorName params k =>
        let params ← params.mapM fun p => do
          if !p.borrow && !p.isUnique && (← isSecretMonoHeapType p.type) then
            p.updateOwn .unique
          else pure p
        return .alt ctorName params (← stampSecretCode batch k)
      | .default k =>
        return .default (← stampSecretCode batch k)
    return code.updateAlts! alts
  | .jmp .. | .return _ | .unreach _ => return code

private def stampSecretDecl (batch : Array (Decl .pure)) (decl : Decl .pure) :
    CompilerM (Decl .pure) := do
  if Uniqueness.isFailedDecl (← getEnv) decl.name then return decl
  let params ← decl.params.mapM fun p => do
    if !p.borrow && !p.isUnique && (← isSecretMonoHeapType p.type) then
      p.updateOwn .unique
    else pure p
  let resultOwn ←
    if !decl.params.isEmpty && decl.resultOwn != .unique &&
        (← isSecretMonoHeapType decl.type.getForallBody) then
      pure .unique
    else
      pure decl.resultOwn
  let value ← match decl.value with
    | .code code => pure (.code (← stampSecretCode batch code))
    | v => pure v
  return { decl with params, resultOwn, value }

def checkAndStrip (sccs : Array (Array (Decl .pure))) :
    CompilerM (Array (Array (Decl .pure))) := do
  for scc in sccs do
    let env ← getEnv
    if scc.any fun d => d.value matches .code .. && (Uniqueness.lendExt.find? env d.name).isNone then
      Uniqueness.computeLends scc
  let batch := sccs.flatten
  for decl in batch do
    let sigFailed ← checkSecretOwnershipSig decl
    let dupFailed ← checkLocalSecretNoDup batch decl
    if sigFailed || dupFailed then
      Uniqueness.markFailedDecl decl.name
  let mut allErrors : Array String := #[]
  let mut helpersToTag : NameSet := {}
  let mut helperPubMap : NameMap (Array Bool) := {}
  for decl in batch do
    if isSecretFn (← getEnv) decl.name then
      let (errs, tagged, pubMap, resPub) ← checkSecretFn decl batch
      if resPub then
        modifyEnv (secretPubResultExt.tag · decl.name)
      if !errs.isEmpty then
        Uniqueness.markFailedDecl decl.name
        for h in tagged do
          Uniqueness.markFailedDecl h
      for e in errs do
        unless allErrors.contains e do
          allErrors := allErrors.push e
      for h in tagged do
        helpersToTag := helpersToTag.insert h
      for (h, flags) in pubMap do
        helperPubMap := helperPubMap.insert h (mergeParamPub (helperPubMap.find? h) flags)
  -- Synthesized helpers are judged where a user function calls them, with the taints of that call.
  for decl in batch do
    let env ← getEnv
    if isUserCheckedDecl env decl.name && !isSecretFn env decl.name && declNeedsSecret env decl then
      let errs ← checkSecretReader decl batch
      if !errs.isEmpty then
        Uniqueness.markFailedDecl decl.name
      for e in errs do
        unless allErrors.contains e do
          allErrors := allErrors.push e
  for h in helpersToTag do
    modifyEnv (secretFnExt.tag · h)
    if let some flags := helperPubMap.find? h then
      modifyEnv (secretHelperParamPubExt.insert · h flags)
  for e in allErrors do
    logError e
  let sccs ← sccs.mapM (·.mapM stripDeclassifyDecl)
  let batch' := sccs.flatten
  sccs.mapM (·.mapM (stampSecretDecl batch'))

end Lean.Compiler.LCNF.Secret
