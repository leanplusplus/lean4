/-
Copyright (c) 2026 Lean FRO, LLC. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Henrik Böving
-/
module

prelude
public import Lean.Compiler.LCNF.CompilerM
import Lean.Compiler.LCNF.EmitUtil
import Lean.Compiler.NameMangling
import Lean.Compiler.LCNF.PhaseExt
import Lean.Compiler.ExportAttr
import Lean.Compiler.ImplementedByAttr
import Lean.Compiler.ZeroAllocAttr
import Lean.Compiler.ModPkgExt
import Lean.Compiler.LCNF.SimpleGroundExpr
import Lean.Compiler.ClosedTermCache
import Lean.Runtime
import Lean.Compiler.LCNF.Internalize
import Lean.Compiler.InitAttr
import Init.Omega
import Init.While
import Init.Data.String.TakeDrop
import Init.Data.String.Legacy
import Lean.Compiler.LCNF.MonoTypes
import Lean.Compiler.LCNF.ToImpureType
import Lean.Compiler.LCNF.Secret.Basic
import Lean.Compiler.LCNF.Secret.Contract
import Lean.Compiler.LCNF.SimpCase
import Lean.Compiler.LCNF.PrettyPrinter
import Lean.Compiler.LCNF.StackAlloc
import Lean.Compiler.LCNF.UnboxScalars
import Lean.Compiler.LCNF.Uniqueness.Check
import Lean.Compiler.LCNF.Uniqueness.Instrument
import Lean.Data.Json

namespace Lean.Compiler.LCNF

def leanMainFn := "_lean_main"

namespace ImpureType

def Lean.Expr.toCType : Expr → String
  | float => "double"
  | float32 => "float"
  | uint8 => "uint8_t"
  | uint16 => "uint16_t"
  | uint32 => "uint32_t"
  | uint64 => "uint64_t"
  | usize => "size_t"
  | object => "lean_object*"
  | tagged => "lean_object*"
  | tobject => "lean_object*"
  | erased => "lean_object*"
  | void => "lean_object*"
  | _ => unreachable!

def Lean.Expr.unboxOpName (t : Expr) : String :=
  match t with
  | usize => "lean_unbox_usize"
  | uint32 => "lean_unbox_uint32"
  | uint64 => "lean_unbox_uint64"
  | float => "lean_unbox_float"
  | float32 => "lean_unbox_float32"
  | _ => "lean_unbox"

def Lean.Expr.boxOpName (t : Expr) : String :=
  match t with
  | usize => "lean_box_usize"
  | uint32 => "lean_box_uint32"
  | uint64 => "lean_box_uint64"
  | float => "lean_box_float"
  | float32 => "lean_box_float32"
  | _ => "lean_box"

def Lean.Expr.sprojOpName (t : Expr) : String :=
  match t with
  | float => "lean_ctor_get_float"
  | float32 => "lean_ctor_get_float32"
  | uint8 => "lean_ctor_get_uint8"
  | uint16 => "lean_ctor_get_uint16"
  | uint32 => "lean_ctor_get_uint32"
  | uint64 => "lean_ctor_get_uint64"
  | _ => unreachable!

def Lean.Expr.ssetOpName (t : Expr) : String :=
  match t with
  | float => "lean_ctor_set_float"
  | float32 => "lean_ctor_set_float32"
  | uint8 => "lean_ctor_set_uint8"
  | uint16 => "lean_ctor_set_uint16"
  | uint32 => "lean_ctor_set_uint32"
  | uint64 => "lean_ctor_set_uint64"
  | _ => unreachable!

def Lean.Expr.closedTermReadOpName (t : Expr) : String :=
  match t with
  | float => "lean_float_once"
  | float32 => "lean_float32_once"
  | uint8 => "lean_uint8_once"
  | uint16 => "lean_uint16_once"
  | uint32 => "lean_uint32_once"
  | uint64 => "lean_uint64_once"
  | usize => "lean_usize_once"
  | object | tobject | tagged | void => "lean_obj_once"
  | _ => unreachable!

end ImpureType

open ImpureType

public structure SecretCtorWipe where
  info : CtorInfo
  /-- `(objSlotIdx, childTypeName, leafChildInfo?)`: `some ci` emits inline
      `lean_wipe_release_ctor` for leaf single-ctor secret children; `none` invokes the per-type
      recursive wipe-release helper `_lean_wipe_release_<childTypeName>`. -/
  secretChildren : Array (Nat × Name × Option CtorInfo)
  deriving Inhabited

public inductive SecretWipeInfo where
  | single (ctor : SecretCtorWipe)
  | multi (typeName : Name) (hasScalar : Bool) (ctors : Array SecretCtorWipe)
  | container (hasScalar : Bool) (ctors : Array SecretCtorWipe)
  | array (elemTypeName : Name) (leafElemInfo? : Option CtorInfo)
  deriving Inhabited

/-- Pointer-passed secret object argument in `.secret.json` (compatible with `lean-bincheck`). -/
public structure SecretObjShape where
  reg : String
  ptrFields : Nat := 0
  deriving Inhabited, BEq, Repr

/-- Per-symbol audit contract emitted to `.secret.json` (x86-64 System V ABI `arg0..arg5`). -/
public structure SecretSymbolSpec where
  symbol : String
  secretRegs : Array String := #[]
  pubRegs : Array String := #[]
  objShapes : Array SecretObjShape := #[]
  expectWipeBytes : Nat := 0
  expectStackWipeBytes : Nat := 0
  retIsObjPtr : Bool := false
  tier : String := "fast"
  expectClean : Bool := true
  deriving Inhabited, BEq, Repr

/-- Top-level `.secret.json` manifest matching `LeanBinCheck.Manifest.SecretManifest`. -/
public structure SecretManifest where
  isa : String := "auto"
  symbols : Array SecretSymbolSpec := #[]
  deriving Inhabited, BEq, Repr

def SecretObjShape.toJson (o : SecretObjShape) : Json :=
  let ptrEntry : List (String × Json) :=
    if o.ptrFields > 0 then [("ptrFields", Json.num o.ptrFields)] else []
  Json.mkObj ([("reg", Json.str o.reg)] ++ ptrEntry)

def SecretSymbolSpec.toJson (s : SecretSymbolSpec) : Json :=
  let stackFields : List (String × Json) :=
    if s.expectStackWipeBytes > 0 then
      [("expectStackWipeBytes", Json.num s.expectStackWipeBytes)]
    else []
  let retObjFields : List (String × Json) :=
    if s.retIsObjPtr then [("retIsObjPtr", Json.bool true)] else []
  Json.mkObj ([
    ("symbol", Json.str s.symbol),
    ("secretRegs", Json.arr (s.secretRegs.map Json.str)),
    ("pubRegs", Json.arr (s.pubRegs.map Json.str)),
    ("objShapes", Json.arr (s.objShapes.map SecretObjShape.toJson)),
    ("expectWipeBytes", Json.num s.expectWipeBytes)
  ] ++ stackFields ++ retObjFields ++ [
    ("tier", Json.str s.tier),
    ("expectClean", Json.bool s.expectClean)
  ])

def SecretManifest.toJson (m : SecretManifest) : Json :=
  Json.mkObj [
    ("isa", Json.str m.isa),
    ("symbols", Json.arr (m.symbols.map SecretSymbolSpec.toJson))
  ]

public def SecretManifest.renderJson (m : SecretManifest) : String :=
  m.toJson.pretty ++ "\n"

/--
Metadata for a `.stackLocal` constructor allocation lowered onto the C function stack frame.
-/
public structure StackLocalInfo where
  fvarId : FVarId
  binderName : Name
  ctorInfo : CtorInfo
  deriving Inhabited

/--
External drop callback signature:
`(env, fnName, ctorInfo, cObjPtrExpr, cStackStructName, alreadyReleasedObjs) → Option cStatement`.
Returning `some stmt` emits `stmt` and suppresses the default object-field decrement sequence.
-/
public abbrev StackDropGenerator :=
  Environment → Name → CtorInfo → String → String → Bool → Option String

/--
External scope-exit epilogue callback signature:
`(env, fnName, ctorInfo, cObjPtrExpr, cStackStructName) → Option cStatement`.
-/
public abbrev StackScopeExitGenerator :=
  Environment → Name → CtorInfo → String → String → Option String

builtin_initialize stackScopeExitGeneratorsRef : IO.Ref (Array StackScopeExitGenerator) ←
  IO.mkRef #[]

/--
Register an optional C epilogue statement generator invoked before every `return` for each
`.stackLocal` constructor allocation in the returning function.
-/
public def registerStackScopeExitGenerator (gen : StackScopeExitGenerator) : IO Unit :=
  stackScopeExitGeneratorsRef.modify (·.push gen)

unsafe def getStackScopeExitGeneratorsUnsafe : Array StackScopeExitGenerator :=
  unsafeBaseIO stackScopeExitGeneratorsRef.get

@[implemented_by getStackScopeExitGeneratorsUnsafe]
opaque getStackScopeExitGenerators : Array StackScopeExitGenerator

/--
Optional hooks for `.stackLocal` constructor allocations, allowing downstream passes to customize
drop or scope-exit epilogue emission without duplicating stack lowering.
-/
public structure StackEmitHooks where
  /--
  Optional custom C statement generator at `dec` (`alreadyReleasedObjs = false`) or `del`
  (`alreadyReleasedObjs = true`) of a `.stackLocal` allocation. Returning `some stmt` emits `stmt`
  and suppresses the default object-field decrement sequence.
  -/
  onStackDrop? : Option StackDropGenerator := none
  /--
  Optional scope-exit epilogue C statement generator invoked before every `return` for each
  `.stackLocal` allocation in the current function.
  -/
  onStackScopeExit? : Option StackScopeExitGenerator := none
  deriving Inhabited

/-- Element representation for a stack-lowered `FixedArray α N`. -/
inductive FixedArrayElem where
  | scalar (ty : UnboxScalars.UnboxScalarTy)
  | struct (shape : UnboxScalars.UnboxReturnShape)
  deriving Inhabited, BEq

def FixedArrayElem.cType : FixedArrayElem → String
  | .scalar ty => ty.toCType
  | .struct sh => sh.structName

/-- How a scalar or struct element value is materialized in freestanding C99. -/
inductive FixedArrayVal where
  | scalarVar (x : FVarId)
  | scalarLit (bits : UInt64) (ty : UnboxScalars.UnboxScalarTy)
  | structLeaves (vals : Array UnboxScalars.UnboxLeafExpr)
  deriving Inhabited

/-- A single `FixedArray.replicate N init` lowered to `<elemCType> _fa_k[N];`. -/
structure FixedArrayInit where
  arrName : String
  len : Nat
  elem : FixedArrayElem
  initVal : FixedArrayVal
  deriving Inhabited

/-- A single `FixedArray.set`/`setU32` lowered to `_fa_k[idx] = val;`. -/
structure FixedArraySet where
  arrName : String
  idxFv : FVarId
  idxIsU32 : Bool
  val : FixedArrayVal
  deriving Inhabited

/-- A single `FixedArray.get`/`getU32`/`getD` lowered directly to `_fa_k[idx]`. -/
structure FixedArrayGet where
  arrName : String
  idxFv : FVarId
  idxIsU32 : Bool
  len : Nat
  elem : FixedArrayElem
  defaultVal? : Option FixedArrayVal := none
  deriving Inhabited

/-- Lowering plan for non-escaping stack-mutable `FixedArray α N` arrays in a function. -/
structure FixedArrayPlan where
  /-- Stack array declarations `(elemCType, arrName, len)`. -/
  decls : Array (String × String × Nat) := #[]
  /-- All `FVarId`s representing stack-lowered `FixedArray` handles (elide defs/jp params/RC). -/
  arrayVars : FVarIdSet := {}
  /-- Elided `.box` / `.ctor` / `get` result lets whose uses are completely lowered. -/
  elidedLets : FVarIdSet := {}
  /-- Elided `.sset`/`.uset` targets for scalarized struct elements. -/
  elidedScalarWrites : FVarIdSet := {}
  /-- `FixedArray.replicate` call sites. -/
  inits : Std.HashMap FVarId FixedArrayInit := {}
  /-- `FixedArray.set`/`setU32` call sites. -/
  sets : Std.HashMap FVarId FixedArraySet := {}
  /-- `FixedArray.get`/`getU32`/`getD` call sites. -/
  gets : Std.HashMap FVarId FixedArrayGet := {}
  /-- Scalar `unbox` lets reading a `FixedArrayGet` variable. -/
  scalarUnboxReads : Std.HashMap FVarId FixedArrayGet := {}
  /-- Struct `sproj`/`uproj`/`oproj` reads targeting a `FixedArrayGet` temp local `_fag_k`. -/
  structGetVars : Std.HashMap FVarId (String × UnboxScalars.UnboxReturnShape) := {}
  /-- Struct leaf reads (`sproj`/`uproj`/`unbox`) reading `_fag_k.f<j>`. -/
  structLeafReads : Std.HashMap FVarId (String × Nat) := {}
  /-- Unique `UnboxReturnShape`s whose C typedefs must be emitted. -/
  usedShapes : Array UnboxScalars.UnboxReturnShape := #[]
  deriving Inhabited

structure Context where
  /--
  Declarations from the current module in topologically sorted order.
  -/
  localDecls : Array (Decl .impure)
  /--
  Signatures of declarations from other modules.
  -/
  otherModuleDecls : Array (Signature .impure)
  /--
  The name of the current module
  -/
  modName : Name
  /--
  Whether to collect `.secret.json` manifest entries for emitted `@[secret]` functions.
  -/
  emitManifest : Bool := false
  /--
  Emit `.secret.json` automatically whenever the module contains at least one `@[secret]` symbol.
  -/
  emitIfNonEmpty : Bool := false
  /--
  The function that is currently being emitted.
  -/
  currFn : Name := default
  /--
  The parameters of the function that is currently being emitted.
  -/
  currParams : Array (Param .impure) := #[]
  /--
  Owned `@[secret]` constructor variables in the current function for unconditional wipe-on-free.
  -/
  secretWipeMap : Std.HashMap FVarId SecretWipeInfo := {}
  /--
  `.stackLocal` constructor allocations in `currFn`, keyed by `LetDecl.fvarId`.
  -/
  stackLocals : Std.HashMap FVarId StackLocalInfo := {}
  /--
  `.stackLocal` constructor allocations in `currFn` in deterministic declaration order.
  -/
  stackLocalOrder : Array StackLocalInfo := #[]
  /--
  Optional `.stackLocal` drop and scope-exit epilogue hooks.
  -/
  stackHooks : StackEmitHooks := {}
  /--
  Emit a per-function x86-64 epilogue stack-frame wipe before every `return` in `@[secret]` functions.
  -/
  wipeSecretFrame : Bool := false
  /--
  True iff `@*`-verified exclusivity checks may be elided in `currFn` (`#18`).
  -/
  canElideUniqueChecks : Bool := false
  /--
  `fap` `LetDecl.fvarId`s proven safe to lower to unchecked `*_unique` array/bytearray helpers (`#18`).
  -/
  uniqueMutSites : FVarIdSet := {}
  /--
  `reset` tokens in `currFn` proved statically unique (`#18`).
  -/
  uniqueResetTokens : FVarIdSet := {}
  /--
  Module-local self-tail-recursive loop-carried SROA plans (`declName ↦ (structTypeName, plan)`).
  -/
  localLoopPlans : Std.HashMap Name (String × StackAlloc.LoopAccPlan) := {}
  /--
  Module-local return-value stack SROA plans (`declName ↦ (structTypeName, plan)`).
  -/
  localRetPlans : Std.HashMap Name (String × StackAlloc.ReturnSroaPlan) := {}
  /--
  Active SROA virtual-variable table for `currFn`:
  maps any tracked node/leaf alias `FVarId` to `(accExpr, isPtr, shape, path)`.
  -/
  sroaVarLookup : Std.HashMap FVarId (String × Bool × StackAlloc.LoopAccShape × Array Nat) := {}
  /--
  Elided `box ty val` binders (`bx ↦ scalarVal`) whose values flow exclusively into SROA leaves.
  -/
  sroaElidedBoxes : Std.HashMap FVarId FVarId := {}
  /--
  `isShared` variables and `resetjp` `isShared` parameters statically folded to `0` (`Bool.false`).
  -/
  sroaKnownUnshared : FVarIdSet := {}
  /--
  Internal `.objCtor` `inc`/`dec` variables proven 1-to-1 balanced in `___sroa` and elided.
  -/
  sroaElidedIncs : FVarIdSet := {}
  sroaElidedDecs : FVarIdSet := {}
  /--
  Same-module caller calls lowered to `___sroa` (`callLetId ↦ (callIdx, structTypeName, CallerSroaCall)`).
  -/
  sroaByCallId : Std.HashMap FVarId (Nat × String × StackAlloc.CallerSroaCall) := {}
  /--
  Same-module caller calls lowered to `___ret_sroa` (`callLetId ↦ (callIdx, structTypeName, CallerReturnSroaCall)`).
  -/
  retSroaByCallId : Std.HashMap FVarId (Nat × String × StackAlloc.CallerReturnSroaCall) := {}
  /--
  Tail-forwarded calls inside a `___ret_sroa` body (`callLetId ↦ calleeName`).
  -/
  sroaRetTailForward : Std.HashMap FVarId Name := {}
  /--
  Map from `LetDecl.fvarId` to its `LetValue` in `currFn` (for `SimpleGroundExpr` initializer lookup).
  -/
  currLetValues : Std.HashMap FVarId (LetValue .impure) := {}
  /--
  When emitting a `___sroa` helper body, the omitted accumulator parameter index and whether it returns `void`.
  -/
  activeSroaAccIdx? : Option Nat := none
  activeSroaReturnsAcc : Bool := false
  /--
  Active unboxed-return callee plan when emitting `<fn>___unbox`.
  -/
  unboxCalleePlan? : Option UnboxScalars.CalleeUnboxPlan := none
  /--
  Caller call sites lowered to `<callee>___unbox` (`callLetId ↦ (cVarName, CallerUnboxCall)`).
  -/
  unboxByCallId : Std.HashMap FVarId (String × UnboxScalars.CallerUnboxCall) := {}
  /--
  Virtual `FVarId`s from `unboxByCallId` whose intermediate `oproj`/RC ops are elided.
  -/
  unboxVirtVars : FVarIdSet := {}
  /--
  Leaf-reading `LetDecl.fvarId`s (`unbox`/`sproj`/`uproj`) mapped to `(cVarName, leafIdx)`.
  -/
  unboxLeafReads : Std.HashMap FVarId (String × Nat) := {}
  /--
  `isShared` let vars and `jp` params on unboxed call results statically folded to `Bool.true` (never reuse).
  -/
  unboxKnownShared : FVarIdSet := {}
  /--
  Dead `resetjp` token params receiving `.erased` on all reachable paths (elide `del`).
  -/
  unboxKnownErased : FVarIdSet := {}
  /--
  Virtual `.optionShape` vars mapped to `(cVarName, tagLeafIdx)` for `cases` tag inspection.
  -/
  unboxOptionTags : Std.HashMap FVarId (String × Nat) := {}
  /--
  Active `@[value_type]` parameter / local scalarization plan for the current function body.
  -/
  vtPlan : UnboxScalars.ValueTypeLowering := {}
  /--
  Active stack-mutable `FixedArray` lowering plan for the current function body.
  -/
  faPlan : FixedArrayPlan := {}

structure State where
  buf : String := ""
  varMangleCache : Std.HashMap Name String := {}
  funMangleCache : Std.HashMap Name String := {}
  funInitMangleCache : Std.HashMap Name String := {}
  secretWipeHelperNames : Std.HashMap Name String := {}
  secretWipeHelperDecls : String := ""
  secretWipeHelperDefs : String := ""
  secretManifestSymbols : Array SecretSymbolSpec := #[]
  usedSecretFrameWipe : Bool := false
  sroaForwardDecls : String := ""
  sroaStructCounter : Nat := 0
  sroaStructByFields : Std.HashMap String String := {}
  emittedUnboxStructs : Std.HashSet String := {}

abbrev EmitM := ReaderT Context StateRefT State CompilerM

@[inline] def getModName : EmitM Name := return (← read).modName

@[inline] def getModInitFn (phases : IRPhases) : EmitM String := do
  let pkg? := (← getEnv).getModulePackage?
  return mkModuleInitializationFunctionName (phases := phases) (← getModName) pkg?

@[inline] def getCurrFn : EmitM Name := return (← read).currFn

@[inline] def getCurrParams : EmitM (Array (Param .impure)) := return (← read).currParams

@[inline] def getLocalDecls : EmitM (Array (Decl .impure)) := return (← read).localDecls

@[inline] def getOtherModuleDecls : EmitM (Array (Signature .impure)) :=
  return (← read).otherModuleDecls

class EmitToString (α : Type) where
  toEmitString : α → EmitM String

instance (priority := low) [ToString α] : EmitToString α where
  toEmitString x := return toString x

instance : EmitToString Name where
  toEmitString v := do
    modifyGet fun s =>
      if let some mangled := s.varMangleCache[v]? then
        (mangled, s)
      else
        let mangled := v.mangle (pre := "v_")
        (mangled, { s with varMangleCache := s.varMangleCache.insert v mangled })

def sroaFieldExpr (accExpr : String) (isPtr : Bool) (leafIdx : Nat) : String :=
  if isPtr then s!"{accExpr}->f{leafIdx}" else s!"{accExpr}.f{leafIdx}"

def sroaScalarCtorPtrExpr (accExpr : String) (isPtr : Bool) (leafIdx : Nat) : String :=
  s!"((lean_object*)&{sroaFieldExpr accExpr isPtr leafIdx}.m_header)"

/-- Map standard `@[unique_prim]` `Array`/`ByteArray` C runtime helpers to their unchecked
    exclusivity-elided `_unique` counterparts in `lean.h` when `decl.isUnique` holds (`#18`). -/
def uniqueArrayExternName? : String → Option String
  | "lean_array_uset"         => some "lean_array_uset_unique"
  | "lean_array_fset"         => some "lean_array_fset_unique"
  | "lean_array_set"          => some "lean_array_set_unique"
  | "lean_array_push"         => some "lean_array_push_unique"
  | "lean_array_pop"          => some "lean_array_pop_unique"
  | "lean_array_uswap"        => some "lean_array_uswap_unique"
  | "lean_array_fswap"        => some "lean_array_fswap_unique"
  | "lean_array_swap"         => some "lean_array_swap_unique"
  | "lean_array_mark_linear"  => some "lean_array_mark_linear_unique"
  | "lean_byte_array_uset"    => some "lean_byte_array_uset_unique"
  | "lean_byte_array_fset"    => some "lean_byte_array_fset_unique"
  | "lean_byte_array_set"     => some "lean_byte_array_set_unique"
  | "lean_byte_array_push"    => some "lean_byte_array_push_unique"
  | "lean_sarray_mark_linear" => some "lean_sarray_mark_linear_unique"
  | _                         => none

/-- Helpers that unconditionally return a fresh `m_rc == 1` array even when given a shared input
    (unlike bounds-checked `set!`/`swap`/`pop`, which may return a shared input unchanged on OOB/empty). -/
def isUnconditionallyExclusiveExtern : String → Bool
  | "lean_array_uset" | "lean_array_fset" | "lean_array_push"
  | "lean_byte_array_uset" | "lean_byte_array_fset" | "lean_byte_array_push" => true
  | _ => false

/-- Flow-sensitive analysis on post-RC impure LCNF returning `(safeMutSites, safeResetTokens)` (`#18`).
    A `uniqueArrayExternName?` call `f a ...` is placed in `safeMutSites` iff the mutated container `a`
    is proven unconditionally exclusive (`m_rc == 1`) at the call site:
    - born from an unconditional `@*` parameter (`p.isUnique && !p.borrow`), a fresh unique allocation/call
      (guarded against `@*?` conditional contracts), or an `@*` field projected once from a live unique parent,
    - never `inc`'d, `dec`'d, aliased, captured, stored, duplicated in `args`, or passed to a non-lending callee
      before the mutation. -/
partial def collectUniqueElisionSites (decl : Decl .impure) (code : Code .impure) :
    EmitM (FVarIdSet × FVarIdSet) := do
  let env ← getEnv
  let contract? ← if env.contains decl.name then Uniqueness.getContract? decl.name else pure none
  let hasCondParam := contract?.any fun c => c.params.any (·.mark == .cond)
  let initLive := decl.params.foldl (init := ({} : FVarIdSet)) fun s p =>
    if p.isUnique && !p.borrow then s.insert p.fvarId else s
  let (mutSites, resetToks, _) ← go env hasCondParam code initLive {} {} {} {} {}
  return (mutSites, resetToks)
where
  killVar (x : FVarId) (live : FVarIdSet) (kids : Std.HashMap FVarId (Array FVarId)) : FVarIdSet :=
    let live := live.erase x
    match kids[x]? with
    | none => live
    | some cs => cs.foldl (init := live) fun l c => killVar c l kids

  killArg (a : Arg .impure) (live : FVarIdSet) (kids : Std.HashMap FVarId (Array FVarId)) : FVarIdSet :=
    match a with
    | .fvar x => killVar x live kids
    | .erased => live

  intersectFVarSets (a b : FVarIdSet) : FVarIdSet :=
    a.foldl (init := ({} : FVarIdSet)) fun acc x => if b.contains x then acc.insert x else acc

  mergeKids (a b : Std.HashMap FVarId (Array FVarId)) : Std.HashMap FVarId (Array FVarId) :=
    b.fold (init := a) fun acc k cs =>
      let prev := acc.getD k #[]
      let merged := cs.foldl (init := prev) fun arr c => if arr.contains c then arr else arr.push c
      acc.insert k merged

  mergeProjSeen (a b : Std.HashSet (FVarId × Nat)) : Std.HashSet (FVarId × Nat) :=
    b.fold (init := a) fun acc k => acc.insert k

  firstCArgIndex? (ps : Array (Param .impure)) (args : Array (Arg .impure)) : Option Nat := Id.run do
    let n := min ps.size args.size
    for h : i in 0...n do
      let p := ps[i]!
      if !(p.type.isVoid || p.type.isErased) then
        return some i
    return none

  go (env : Environment) (hasCondParam : Bool) (c : Code .impure)
      (live : FVarIdSet) (kids : Std.HashMap FVarId (Array FVarId))
      (projSeen : Std.HashSet (FVarId × Nat))
      (mutSites resetToks : FVarIdSet)
      (jpIn : Std.HashMap FVarId (FVarIdSet × Array Bool × Std.HashMap FVarId (Array FVarId) × Std.HashSet (FVarId × Nat))) :
      EmitM (FVarIdSet × FVarIdSet × Std.HashMap FVarId (FVarIdSet × Array Bool × Std.HashMap FVarId (Array FVarId) × Std.HashSet (FVarId × Nat))) := do
    match c with
    | .let ld k =>
      let mut live := live
      let mut kids := kids
      let mut projSeen := projSeen
      let mut mutSites := mutSites
      let mut resetToks := resetToks
      match ld.value with
      | .fap fn args =>
        let externCfn? :=
          match getExternAttrData? env fn |>.bind (getExternEntryFor · `c) with
          | some (.standard _ cfn) => some cfn
          | _ => none
        match externCfn?.bind uniqueArrayExternName? with
        | some _ =>
          let cfn := externCfn?.getD ""
          let sig? ← getImpureSignature? fn
          let targetIdx? := sig?.bind fun s => firstCArgIndex? s.params args
          let mut targetWasLive := false
          match targetIdx? with
          | some tIdx =>
            if let some (.fvar target) := args[tIdx]? then
              let dupInOtherArgs := Id.run do
                for h : i in 0...args.size do
                  if i != tIdx && args[i] == .fvar target then return true
                return false
              if live.contains target && !dupInOtherArgs then
                targetWasLive := true
                mutSites := mutSites.insert ld.fvarId
              live := killVar target live kids
          | none => pure ()
          for h : i in 0...args.size do
            if some i != targetIdx? then
              if let .fvar y := args[i] then
                unless (← Uniqueness.lendsAt {} fn i) do
                  live := killVar y live kids
          let resExclusive :=
            if targetWasLive || isUnconditionallyExclusiveExtern cfn then
              true
            else if !hasCondParam && ld.isUnique then
              true
            else
              false
          if resExclusive then
            live := live.insert ld.fvarId
        | none =>
          for h : i in 0...args.size do
            if let .fvar y := args[i] then
              unless (← Uniqueness.lendsAt {} fn i) do
                live := killVar y live kids
          if !hasCondParam && ld.isUnique && !args.isEmpty then
            live := live.insert ld.fvarId
      | .oproj i x =>
        if projSeen.contains (x, i) then
          live := killVar x live kids
        else if !hasCondParam && ld.isUnique && live.contains x then
          projSeen := projSeen.insert (x, i)
          kids := kids.insert x ((kids.getD x #[]).push ld.fvarId)
          live := live.insert ld.fvarId
      | .reset _ x =>
        if ld.isUnique && live.contains x then
          resetToks := resetToks.insert ld.fvarId
        live := live.erase x
      | .ctor _ args =>
        for a in args do live := killArg a live kids
        if !hasCondParam && ld.isUnique then
          live := live.insert ld.fvarId
      | .reuse tok _ _ args =>
        live := killVar tok live kids
        for a in args do live := killArg a live kids
        if !hasCondParam && ld.isUnique then
          live := live.insert ld.fvarId
      | .pap _ args =>
        for a in args do live := killArg a live kids
      | .fvar f args =>
        live := killVar f live kids
        for a in args do live := killArg a live kids
      | .box _ y | .unbox y =>
        live := killVar y live kids
      | .uproj _ _ | .sproj _ _ _ | .lit _ | .erased | .isShared _ =>
        pure ()
      go env hasCondParam k live kids projSeen mutSites resetToks jpIn
    | .inc x _ _ _ k =>
      go env hasCondParam k (killVar x live kids) kids projSeen mutSites resetToks jpIn
    | .dec x _ _ _ _ k =>
      go env hasCondParam k (killVar x live kids) kids projSeen mutSites resetToks jpIn
    | .del x k =>
      go env hasCondParam k (live.erase x) kids projSeen mutSites resetToks jpIn
    | .oset _ _ y k =>
      go env hasCondParam k (killArg y live kids) kids projSeen mutSites resetToks jpIn
    | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k =>
      go env hasCondParam k live kids projSeen mutSites resetToks jpIn
    | .cases cs =>
      let mut m := mutSites
      let mut r := resetToks
      let mut j := jpIn
      for alt in cs.alts do
        let (m', r', j') ← go env hasCondParam alt.getCode live kids projSeen m r j
        m := m'; r := r'; j := j'
      return (m, r, j)
    | .jmp jId args =>
      let mut counts : Std.HashMap FVarId Nat := {}
      for a in args do
        if let .fvar x := a then
          counts := counts.insert x (counts.getD x 0 + 1)
      let argUniq := args.map fun
        | .fvar x => live.contains x && counts.getD x 0 == 1
        | .erased => false
      -- Kill all arguments (and their projected children) from `live` so a `jp` param `p_i`
      -- (including borrowed params from `PropagateBorrow`) cannot alias a still-live outer var.
      let liveAfterArgs := args.foldl (init := live) fun l a => killArg a l kids
      let jpIn' := match jpIn[jId]? with
        | none => jpIn.insert jId (liveAfterArgs, argUniq, kids, projSeen)
        | some (prevLive, prevArgs, prevKids, prevProjSeen) =>
          let mergedLive := intersectFVarSets prevLive liveAfterArgs
          let mergedArgs := prevArgs.mapIdx fun i b => b && argUniq.getD i false
          let mergedKids := mergeKids prevKids kids
          let mergedProj := mergeProjSeen prevProjSeen projSeen
          jpIn.insert jId (mergedLive, mergedArgs, mergedKids, mergedProj)
      return (mutSites, resetToks, jpIn')
    | .jp jd k =>
      let (mutSites, resetToks, jpIn) ← go env hasCondParam k live kids projSeen mutSites resetToks jpIn
      let incoming? := jpIn[jd.fvarId]?
      let jpIn := jpIn.erase jd.fvarId
      if StackAlloc.codeJumpsTo jd.fvarId jd.value then
        -- Fail-closed for looping join points: start with empty outer `live` inside the loop body.
        go env hasCondParam jd.value {} {} {} mutSites resetToks jpIn
      else
        match incoming? with
        | none => return (mutSites, resetToks, jpIn)
        | some (inLive, inArgs, inKids, inProjSeen) =>
          let mut jpLive := inLive
          for h : i in 0...jd.params.size do
            let p := jd.params[i]
            if !p.borrow && p.isUnique && inArgs.getD i false then
              jpLive := jpLive.insert p.fvarId
          go env hasCondParam jd.value jpLive inKids inProjSeen mutSites resetToks jpIn
    | .return _ | .unreach _ =>
      return (mutSites, resetToks, jpIn)

partial def collectLetValuesMap (code : Code .impure) : Std.HashMap FVarId (LetValue .impure) :=
  go code {}
where
  go (c : Code .impure) (acc : Std.HashMap FVarId (LetValue .impure)) :
      Std.HashMap FVarId (LetValue .impure) :=
    match c with
    | .let ld k => go k (acc.insert ld.fvarId ld.value)
    | .jp jd k => go k (go jd.value acc)
    | .cases cs => cs.alts.foldl (init := acc) fun a alt => go alt.getCode a
    | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) .. | .setTag (k := k) ..
    | .inc (k := k) .. | .dec (k := k) .. | .del (k := k) .. => go k acc
    | .return .. | .jmp .. | .unreach .. => acc

partial def collectBinderNamesMap (code : Code .impure) : Std.HashMap FVarId Name :=
  go code {}
where
  go (c : Code .impure) (acc : Std.HashMap FVarId Name) : Std.HashMap FVarId Name :=
    match c with
    | .let ld k => go k (acc.insert ld.fvarId ld.binderName)
    | .jp jd k => go k (go jd.value acc)
    | .cases cs => cs.alts.foldl (init := acc) fun a alt => go alt.getCode a
    | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) .. | .setTag (k := k) ..
    | .inc (k := k) .. | .dec (k := k) .. | .del (k := k) .. => go k acc
    | .return .. | .jmp .. | .unreach .. => acc

instance : EmitToString FVarId where
  toEmitString fvarId := do
    if let some (accExpr, isPtr, shape, path) := (← read).sroaVarLookup[fvarId]? then
      if shape.subShape? path matches some (.scalarCtor _) then
        if let some leafIdx := shape.leafIndex? path then
          return sroaScalarCtorPtrExpr accExpr isPtr leafIdx
    EmitToString.toEmitString (← getBinderName fvarId)

def stackStorageName (binderName : Name) : EmitM String := do
  return "_s_" ++ (← EmitToString.toEmitString binderName)

partial def collectStackLocals (code : Code .impure) : Array StackLocalInfo :=
  go code #[]
where
  go (c : Code .impure) (acc : Array StackLocalInfo) : Array StackLocalInfo :=
    match c with
    | .let ld k =>
      let acc := match ld.value with
        | .ctor info _ =>
          if ld.isStackLocal && info.isRef then
            acc.push { fvarId := ld.fvarId, binderName := ld.binderName, ctorInfo := info }
          else
            acc
        | _ => acc
      go k acc
    | .jp decl k =>
      let acc := go k acc
      go decl.value acc
    | .cases cs =>
      cs.alts.foldl (init := acc) fun acc alt => go alt.getCode acc
    | .del (k := k) .. | .dec (k := k) .. | .inc (k := k) .. | .setTag (k := k) ..
    | .sset (k := k) .. | .uset (k := k) .. | .oset (k := k) .. =>
      go k acc
    | .return .. | .jmp .. | .unreach .. => acc

def Arg.toCString (a : Arg .impure) : EmitM String := do
  match a with
  | .fvar fvarId => EmitToString.toEmitString fvarId
  | .erased => return "lean_box(0)"

instance : EmitToString (Arg .impure) where
  toEmitString a := a.toCString


@[inline] def emit [EmitToString α] (a : α) : EmitM Unit := do
  let str ← EmitToString.toEmitString a
  modify fun out => { out with buf := out.buf ++ str }

@[inline] def emitLn [EmitToString α] (a : α) : EmitM Unit := do
  emit a; emit "\n"

@[inline]
def emitCApp1 {α : Type} [EmitToString α] (fn : String) (arg : α) : EmitM Unit := do
  emit fn; emit "("; emit arg; emit ")"

@[inline]
def emitCApp2 {α β : Type} [EmitToString α] [EmitToString β] (fn : String) (arg1 : α) (arg2 : β) :
    EmitM Unit := do
  emit fn; emit "("; emit arg1; emit ", "; emit arg2; emit ")"

@[inline]
def emitCApp3 {α β γ : Type} [EmitToString α] [EmitToString β] [EmitToString γ] (fn : String)
    (arg1 : α) (arg2 : β) (arg3 : γ) : EmitM Unit := do
  emit fn; emit "("; emit arg1; emit ", "; emit arg2; emit ", "; emit arg3; emit ")"

def toStringArgs (ys : Array (Arg .impure)) : EmitM (List String) :=
  ys.toList.mapM (·.toCString)

def emitArgs (args : Array (Arg .impure)) : EmitM Unit := do
  for h : i in 0...args.size do
    if i > 0 then emit ", "
    emit args[i]

def emitLns [EmitToString α] (as : List α) : EmitM Unit :=
  as.forM fun a => emitLn a

@[inline] def withEmitBlock (x : EmitM α) : EmitM α := do
  emitLn "{"
  let ret ← x
  emitLn "}"
  return ret

def toDigit (c : Nat) : String :=
  String.singleton c.digitChar

def quoteString (s : String) : String :=
  let q := "\"";
  let q := s.foldl
    (fun q c => q ++
      if c == '\n' then "\\n"
      else if c == '\r' then "\\r"
      else if c == '\t' then "\\t"
      else if c == '\\' then "\\\\"
      else if c == '\"' then "\\\""
      else if c == '?' then "\\?" -- avoid trigraphs
      else if c.toNat <= 31 then
        -- Use octal escapes instead of hex escapes because C hex escapes are
        -- greedy: "\x01abc" would be parsed as the single escape \x01abc rather
        -- than \x01 followed by "abc".  Octal escapes consume at most 3 digits.
        let n := c.toNat
        "\\" ++ toDigit (n / 64) ++ toDigit ((n / 8) % 8) ++ toDigit (n % 8)
      -- TODO(Leo): we should use `\unnnn` for escaping unicode characters.
      else String.singleton c)
    q;
  q ++ "\""

def throwInvalidExportName (n : Name) : EmitM α :=
  throwError s!"invalid export name '{n}'"

def toCName (n : Name) : EmitM String := do
  if let some cached := (← get).funMangleCache[n]? then
    return cached
  let mangled ← go
  modify fun s => { s with funMangleCache := s.funMangleCache.insert n mangled }
  return mangled
where
  go : EmitM String := do
    let env ← getEnv
    -- TODO: we should support simple export names only
    match getExportNameFor? env n with
    | some (.str .anonymous s) => return s
    | some _                   => throwInvalidExportName n
    | none                     => return if n == `main then leanMainFn else getSymbolStem env n

def emitCName (n : Name) : EmitM Unit :=
  toCName n >>= emit

def toCInitName (n : Name) : EmitM String := do
  if let some cached := (← get).funInitMangleCache[n]? then
    return cached
  let mangled ← go
  modify fun s => { s with funInitMangleCache := s.funInitMangleCache.insert n mangled }
  return mangled
where
  go : EmitM String := do
    let env ← getEnv;
    -- TODO: we should support simple export names only
    match getExportNameFor? env n with
    | some (.str .anonymous s) => return "_init_" ++ s
    | some _                   => throwInvalidExportName n
    | none                     => return "_init_" ++ getSymbolStem env n

def emitCInitName (n : Name) : EmitM Unit :=
  toCInitName n >>= emit

def emitFileHeader : EmitM Unit := do
  let env ← getEnv
  let modName ← getModName
  emitLn "// Lean compiler output"
  emitLn s!"// Module: {modName}"
  emit "// Imports:"
  env.imports.forM fun m => emit (" " ++ toString m)
  emitLn ""
  emitLn "#include <lean/lean.h>"
  emitLns [
    "#if defined(__clang__)",
    "#pragma clang diagnostic ignored \"-Wunused-parameter\"",
    "#pragma clang diagnostic ignored \"-Wunused-label\"",
    "#elif defined(__GNUC__) && !defined(__CLANG__)",
    "#pragma GCC diagnostic ignored \"-Wunused-parameter\"",
    "#pragma GCC diagnostic ignored \"-Wunused-label\"",
    "#pragma GCC diagnostic ignored \"-Wunused-but-set-variable\"",
    "#endif",
    "#ifdef __cplusplus",
    "extern \"C\" {",
    "#endif"
  ]

def ctorScalarSizeExpression (usize : Nat) (ssize : Nat) : String :=
  if usize == 0 then
    s!"{ssize}"
  else if ssize == 0 then
    s!"sizeof(size_t)*{usize}"
  else
    s!"sizeof(size_t)*{usize} + {ssize}"

partial def hasSecretFnPrefix (env : Environment) : Name → Bool
  | .anonymous => false
  | n => Secret.isSecretFn env n || match n with
    | .str p _ | .num p _ => hasSecretFnPrefix env p
    | .anonymous => false

def hasSecretFnAfterAt (env : Environment) (n : Name) : Bool :=
  let rec go : List Name → Bool
    | [] => false
    | `_at_ :: rest =>
      let rec check (acc : Name) : List Name → Bool
        | [] => false
        | c :: cs =>
          let next := match c with
            | .str .anonymous s => .str acc s
            | .num .anonymous k => .num acc k
            | _ => acc ++ c
          Secret.isSecretFn env next || check next cs
      check .anonymous rest || go rest
    | _ :: rest => go rest
  go n.components

def isSecretFnForCodegen (env : Environment) (declName : Name) : Bool :=
  !isBoxedName declName &&
  ((`CT).isPrefixOf declName || hasSecretFnPrefix env declName || hasSecretFnAfterAt env declName)

/-- Declarations included in `.secret.json`: every non-boxed `@[secret]` user declaration,
built-in `CT`/`SecretBuffer` primitive, or taint-checked synthesized helper tagged in `secretFnExt`. -/
def isSecretFnForManifest (env : Environment) (declName : Name) : Bool :=
  !isBoxedName declName && Secret.isEffectiveSecretFn env declName

def monoResultForArity (type : Expr) (arity : Nat) : Expr :=
  match arity, type with
  | 0, _ => type
  | n + 1, .forallE _ _ b _ => monoResultForArity b n
  | _, _ => type.getForallBody

def instantiateForallPrefix (t : Expr) (args : Array Expr) : Expr :=
  let rec go (i : Nat) (e : Expr) (subst : List Expr) : Expr :=
    if h : i < args.size then
      match e with
      | .forallE _ _ b _ => go (i + 1) b (args[i] :: subst)
      | _ => e.instantiate subst.toArray
    else
      e.instantiate subst.toArray
  go 0 t []

def oprojMonoTypeForCtor? (env : Environment) (ctorName : Name) (typeArgs : Array Expr) (objIdx : Nat) :
    CoreM (Option Expr) := do
  let some (.ctorInfo cv) := env.find? ctorName | return none
  let some layout ← (try some <$> getCtorLayout ctorName catch _ => pure none) | return none
  if typeArgs.size < cv.numParams then return none
  let mut cur := instantiateForallPrefix cv.type (typeArgs.extract 0 cv.numParams)
  for j in 0...cv.numFields do
    let .forallE _ fieldTy body _ := cur | return none
    if let some (.object i _) := layout.fieldInfo[j]? then
      if i == objIdx then
        return some fieldTy.consumeMData
    cur := body.instantiate1 erasedExpr
  return none

def oprojMonoType? (env : Environment) (baseTy : Expr) (objIdx : Nat) :
    CoreM (Option Expr) := do
  let baseTy := baseTy.consumeMData
  let .const indName _ := baseTy.getAppFn.consumeMData | return none
  let some (.inductInfo iv) := env.find? indName | return none
  let [ctorName] := iv.ctors | return none
  oprojMonoTypeForCtor? env ctorName baseTy.getAppArgs objIdx

/-- Unwrap single-field trivial `@[secret]` structures (erased at runtime) to the underlying
    `@[secret]` inductive type name that owns the heap layout. -/
partial def resolveSecretInductive? (env : Environment) (typeName : Name) (visited : List Name := []) :
    CoreM (Option Name) := do
  if visited.contains typeName then return none
  unless Secret.isSecretType env typeName do return none
  let some (.inductInfo _) := env.find? typeName | return none
  if let some triv ← hasTrivialStructure? typeName then
    let some (.ctorInfo cv) := env.find? triv.ctorName | return none
    let mut cur := cv.type
    for _ in 0...(triv.numParams + triv.fieldIdx) do
      let .forallE _ _ body _ := cur | return none
      cur := body.instantiate1 erasedExpr
    let .forallE _ fieldTy _ _ := cur | return none
    let .const innerName _ := fieldTy.consumeMData.getAppFn.consumeMData | return none
    return ← resolveSecretInductive? env innerName (typeName :: visited)
  return some typeName

/-- Check whether `indName` (a non-trivial `@[secret]` inductive) has at least one heap constructor. -/
def secretInductiveHasRefCtor (env : Environment) (indName : Name) : CoreM Bool := do
  let some (.inductInfo iv) := env.find? indName | return false
  for c in iv.ctors do
    if let some layout ← (try some <$> getCtorLayout c catch _ => pure none) then
      if layout.ctorInfo.isRef then
        return true
  return false

/-- One-level check: does `ctorName` contain any object field whose resolved type is a
    `@[secret]` inductive with a heap representation? Always terminates even on recursive types. -/
def ctorHasSecretInductiveChild (env : Environment) (ctorName : Name) : CoreM Bool := do
  let some (.ctorInfo cv) := env.find? ctorName | return false
  if cv.numParams > 0 then return false
  let some layout ← (try some <$> getCtorLayout ctorName catch _ => pure none) | return false
  if layout.ctorInfo.size == 0 then return false
  let mut cur := cv.type
  for j in 0...cv.numFields do
    let .forallE _ fieldTy body _ := cur | break
    if let some (.object _ _) := layout.fieldInfo[j]? then
      if let .const childName _ := fieldTy.consumeMData.getAppFn.consumeMData then
        if let some resolved ← resolveSecretInductive? env childName then
          if ← secretInductiveHasRefCtor env resolved then
            return true
    cur := body.instantiate1 erasedExpr
  return false

def secretChildrenForCtor (env : Environment) (ctorName : Name) :
    CoreM (Array (Nat × Name × Option CtorInfo)) := do
  let some (.ctorInfo cv) := env.find? ctorName | return #[]
  if cv.numParams > 0 then return #[]
  let some layout ← (try some <$> getCtorLayout ctorName catch _ => pure none) | return #[]
  if layout.ctorInfo.size == 0 then return #[]
  let mut cur := cv.type
  let mut out := #[]
  for j in 0...cv.numFields do
    let .forallE _ fieldTy body _ := cur | break
    if let some (.object objIdx _) := layout.fieldInfo[j]? then
      if let .const childTypeName _ := fieldTy.consumeMData.getAppFn.consumeMData then
        if let some resolved ← resolveSecretInductive? env childTypeName then
          if let some (.inductInfo civ) := env.find? resolved then
            match civ.ctors with
            | [childCtor] =>
              if let some cl ← (try some <$> getCtorLayout childCtor catch _ => pure none) then
                if cl.ctorInfo.isRef then
                  if ← ctorHasSecretInductiveChild env childCtor then
                    out := out.push (objIdx, resolved, none)
                  else
                    out := out.push (objIdx, resolved, some cl.ctorInfo)
            | _ =>
              if ← secretInductiveHasRefCtor env resolved then
                out := out.push (objIdx, resolved, none)
    cur := body.instantiate1 erasedExpr
  return out

def secretWipeInfoForType? (env : Environment) (typeName : Name) :
    CoreM (Option SecretWipeInfo) := do
  let some resolved ← resolveSecretInductive? env typeName | return none
  let some (.inductInfo iv) := env.find? resolved | return none
  match iv.ctors with
  | [] => return none
  | [ctorName] =>
    let some layout ← (try some <$> getCtorLayout ctorName catch _ => pure none) | return none
    if !layout.ctorInfo.isRef then return none
    let kids ← secretChildrenForCtor env ctorName
    return some (.single { info := layout.ctorInfo, secretChildren := kids })
  | ctorNames =>
    let mut hasScalar := false
    let mut refCtors : Array SecretCtorWipe := #[]
    for c in ctorNames do
      let some layout ← (try some <$> getCtorLayout c catch _ => pure none) | return none
      if layout.ctorInfo.isScalar then
        hasScalar := true
      else if layout.ctorInfo.isRef then
        let kids ← secretChildrenForCtor env c
        refCtors := refCtors.push { info := layout.ctorInfo, secretChildren := kids }
    if refCtors.isEmpty then return none
    return some (.multi resolved hasScalar refCtors)

/-- Resolve a concrete field type expression to a `@[secret]` child wipe descriptor. -/
def secretChildEntryForExpr? (env : Environment) (fieldTy : Expr) :
    CoreM (Option (Name × Option CtorInfo)) := do
  let .const childTypeName _ := fieldTy.consumeMData.getAppFn.consumeMData | return none
  let some resolved ← resolveSecretInductive? env childTypeName | return none
  let some (.inductInfo civ) := env.find? resolved | return none
  match civ.ctors with
  | [childCtor] =>
    let some cl ← (try some <$> getCtorLayout childCtor catch _ => pure none) | return none
    if !cl.ctorInfo.isRef then return none
    if ← ctorHasSecretInductiveChild env childCtor then
      return some (resolved, none)
    else
      return some (resolved, some cl.ctorInfo)
  | _ =>
    if ← secretInductiveHasRefCtor env resolved then
      return some (resolved, none)
    else
      return none

/-- Resolve a concrete (possibly polymorphic) type expression to a `SecretWipeInfo`,
    handling direct `@[secret]` inductives, containers (`Prod`, `Option`, `Except`, user structs)
    holding `@[secret]` children, and `Array` of `@[secret]`. -/
def secretWipeInfoForExpr? (env : Environment) (mty : Expr) :
    CoreM (Option SecretWipeInfo) := do
  if !Secret.hasAnySecretType env then return none
  let ty := mty.consumeMData
  let .const typeName _ := ty.getAppFn.consumeMData | return none
  if let some w ← secretWipeInfoForType? env typeName then
    return some w
  let args := ty.getAppArgs
  if typeName == ``Array && args.size >= 1 then
    if let some (elemName, leafInfo?) ← secretChildEntryForExpr? env args[0]! then
      return some (.array elemName leafInfo?)
    return none
  let some (.inductInfo iv) := env.find? typeName | return none
  if args.size < iv.numParams then return none
  let mut hasScalar := false
  let mut refCtors : Array SecretCtorWipe := #[]
  for c in iv.ctors do
    let some (.ctorInfo cv) := env.find? c | continue
    let some layout ← (try some <$> getCtorLayout c catch _ => pure none) | continue
    if layout.ctorInfo.isScalar then
      hasScalar := true
    else if layout.ctorInfo.isRef && layout.ctorInfo.size > 0 then
      let mut cur := instantiateForallPrefix cv.type (args.extract 0 cv.numParams)
      let mut kids : Array (Nat × Name × Option CtorInfo) := #[]
      for j in 0...cv.numFields do
        let .forallE _ fieldTy body _ := cur | break
        if let some (.object objIdx _) := layout.fieldInfo[j]? then
          if let some (childName, leafInfo?) ← secretChildEntryForExpr? env fieldTy then
            kids := kids.push (objIdx, childName, leafInfo?)
        cur := body.instantiate1 erasedExpr
      if !kids.isEmpty then
        refCtors := refCtors.push { info := layout.ctorInfo, secretChildren := kids }
  if refCtors.isEmpty then return none
  return some (.container (hasScalar || refCtors.size < iv.ctors.length) refCtors)

structure SecretWipeScanState where
  varMono : Std.HashMap FVarId Expr := {}
  exactCtor : Std.HashMap FVarId CtorInfo := {}
  branchCtor : Std.HashMap FVarId CtorInfo := {}
  ctorFields : Std.HashMap FVarId (Array (Option Expr)) := {}
  jpArgs : Std.HashMap FVarId (Array (Option Expr × Option CtorInfo)) := {}

public partial def collectSecretWipeMap (decl : Decl .impure) (code : Code .impure) :
    CompilerM (Std.HashMap FVarId SecretWipeInfo) := do
  if isBoxedName decl.name then
    return {}
  let env ← getEnv
  let mut initSt : SecretWipeScanState := {}
  if let some monoDecl ← getMonoDecl? decl.name then
    let n := Nat.min decl.params.size monoDecl.params.size
    for i in 0...n do
      initSt := { initSt with varMono := initSt.varMono.insert decl.params[i]!.fvarId monoDecl.params[i]!.type }
  let (_, finalSt) ← visit code |>.run initSt
  let mut wipeMap : Std.HashMap FVarId SecretWipeInfo := {}
  for (fvarId, info) in finalSt.exactCtor do
    if Secret.isSecretCtor env info.name && info.isRef then
      let kids ← secretChildrenForCtor env info.name
      wipeMap := wipeMap.insert fvarId (.single { info, secretChildren := kids })
  for (fvarId, mty) in finalSt.varMono do
    unless wipeMap.contains fvarId do
      if let some w ← secretWipeInfoForExpr? env mty then
        wipeMap := wipeMap.insert fvarId w
  return wipeMap
where
  visit (c : Code .impure) : StateRefT SecretWipeScanState CompilerM Unit := do
    let env ← getEnv
    match c with
    | .let ld k =>
      match ld.value with
      | .ctor info args | .reuse _ info _ args =>
        let st ← get
        let fieldTys := args.map fun
          | .fvar x => st.varMono[x]?
          | .erased => none
        modify fun s => { s with ctorFields := s.ctorFields.insert ld.fvarId fieldTys }
        if Secret.isSecretCtor env info.name then
          modify fun s => { s with
            exactCtor := s.exactCtor.insert ld.fvarId info
            varMono := s.varMono.insert ld.fvarId (mkConst info.name.getPrefix) }
      | .reset _ orig =>
        let st ← get
        if let some ty := st.varMono[orig]? then
          modify fun s => { s with varMono := s.varMono.insert ld.fvarId ty }
        if let some ci := st.exactCtor[orig]? then
          modify fun s => { s with exactCtor := s.exactCtor.insert ld.fvarId ci }
      | .fap fn _ =>
        let baseFn := if isBoxedName fn then fn.getPrefix else fn
        let retTy? ← match ← getMonoDecl? baseFn with
          | some md => pure (some (monoResultForArity md.type md.params.size))
          | none => pure ((monoTypeExt.find? env baseFn).map (·.getForallBody))
        if let some retTy := retTy? then
          modify fun s => { s with varMono := s.varMono.insert ld.fvarId retTy }
      | .oproj idx base =>
        let st ← get
        let ty? ← match st.ctorFields[base]? >>= (·[idx]? |>.join) with
          | some ty => pure (some ty)
          | none =>
            match st.branchCtor[base]? with
            | some ci =>
              let typeArgs := (st.varMono[base]?).map (·.consumeMData.getAppArgs) |>.getD #[]
              oprojMonoTypeForCtor? env ci.name typeArgs idx
            | none =>
              match st.varMono[base]? with
              | some baseTy => oprojMonoType? env baseTy idx
              | none => pure none
        if let some ty := ty? then
          modify fun s => { s with varMono := s.varMono.insert ld.fvarId ty }
      | _ => pure ()
      visit k
    | .jp jpDecl k =>
      visit k
      let st ← get
      if let some argInfos := st.jpArgs[jpDecl.fvarId]? then
        for h : i in 0...jpDecl.params.size do
          if let some (ty?, ci?) := argInfos[i]? then
            let p := jpDecl.params[i]
            if let some ty := ty? then
              modify fun s => { s with varMono := s.varMono.insert p.fvarId ty }
            if let some ci := ci? then
              modify fun s => { s with exactCtor := s.exactCtor.insert p.fvarId ci }
      visit jpDecl.value
    | .jmp jpId args =>
      let st ← get
      let cur := args.map fun
        | .fvar x => (st.varMono[x]?, st.exactCtor[x]?)
        | .erased => (none, none)
      let merged := match st.jpArgs[jpId]? with
        | none => cur
        | some prev =>
          prev.mapIdx fun i (pty?, pci?) =>
            let (cty?, cci?) := cur.getD i (none, none)
            let sameCi? := match pci?, cci? with
              | some a, some b => if a == b then some a else none
              | _, _ => none
            (pty? <|> cty?, sameCi?)
      modify fun s => { s with jpArgs := s.jpArgs.insert jpId merged }
    | .cases cs =>
      for alt in cs.alts do
        match alt with
        | .ctorAlt info body =>
          let prevBranch := (← get).branchCtor
          modify fun s => { s with branchCtor := s.branchCtor.insert cs.discr info }
          if Secret.isSecretCtor env info.name then
            modify fun s => { s with varMono := s.varMono.insert cs.discr (mkConst info.name.getPrefix) }
            let prevCi? := (← get).exactCtor[cs.discr]?
            if cs.alts.size == 1 then
              modify fun s => { s with exactCtor := s.exactCtor.insert cs.discr info }
            visit body
            if let some prev := prevCi? then
              modify fun s => { s with exactCtor := s.exactCtor.insert cs.discr prev }
          else
            visit body
          modify fun s => { s with branchCtor := prevBranch }
        | .default body => visit body
    | .uset (k := k) .. | .sset (k := k) .. | .inc (k := k) .. | .setTag (k := k) ..
    | .dec (k := k) .. | .del (k := k) .. | .oset (k := k) .. => visit k
    | .return .. | .unreach .. => pure ()

structure GroundState where
  auxCounter : Nat := 0

abbrev GroundM := StateRefT GroundState EmitM

partial def emitGroundDecl (decl : Decl .impure) (cppBaseName : String) : EmitM Unit := do
  let some ground := getSimpleGroundExpr (← getEnv) decl.name | unreachable!
  discard <| compileGround ground |>.run {}
where
  compileGround (e : SimpleGroundExpr) : GroundM Unit := do
    let valueName ← compileGroundToValue e
    let declPrefix := if isClosedTermName (← getEnv) decl.name then "static" else "LEAN_EXPORT"
    emitLn <| s!"{declPrefix} const lean_object* {cppBaseName} = (const lean_object*)&{valueName};"

  compileGroundToValue (e : SimpleGroundExpr) : GroundM String := do
    match e with
    | .ctor cidx objArgs usizeArgs scalarArgs =>
      let val ← compileCtor cidx objArgs usizeArgs scalarArgs
      mkValueCLit "lean_ctor_object" val
    | .string data =>
      let leanStringTag := 249
      let header := mkHeader 0 0 leanStringTag
      let size := data.utf8ByteSize + 1 -- null byte
      let length := data.length
      let data : String := quoteString data
      mkValueCLit
        "lean_string_object"
        s!"\{.m_header = {header}, .m_size = {size}, .m_capacity = {size}, .m_length = {length}, .m_data = {data}}"
    | .pap func args =>
      let numFixed := args.size
      let leanClosureTag := 245
      let header := mkHeader s!"sizeof(lean_closure_object) + sizeof(void*)*{numFixed}" 0 leanClosureTag
      let funPtr := s!"(void*){← toCName func}"
      let arity := (← getImpureSignature? func).get!.params.size
      let args ← args.mapM groundArgToCLit
      let argArray := String.intercalate "," args.toList
      mkValueCLit
        "lean_closure_object"
        s!"\{.m_header = {header}, .m_fun = {funPtr}, .m_arity = {arity}, .m_num_fixed = {numFixed}, .m_objs = \{{argArray}} }"
    | .nameMkStr args =>
      let obj ← groundNameMkStrToCLit args
      mkValueCLit "lean_ctor_object" obj
    | .array elems =>
      let leanArrayTag := 246
      let header := mkHeader s!"sizeof(lean_array_object) + sizeof(void*)*{elems.size}" 0 leanArrayTag
      let elemLits ← elems.mapM groundArgToCLit
      let dataArray := String.intercalate "," elemLits.toList
      mkValueCLit
        "lean_array_object"
        s!"\{.m_header = {header}, .m_size = {elems.size}, .m_capacity = {elems.size}, .m_data = \{{dataArray}}}"
    | .byteArray data =>
      let leanScalarArrayTag := 248
      let elemSize : Nat := 1
      let header := mkHeader s!"sizeof(lean_sarray_object) + {data.size}" elemSize leanScalarArrayTag
      let dataLits := data.map toString
      let dataArray := String.intercalate "," dataLits.toList
      mkValueCLit
        "lean_sarray_object"
        s!"\{.m_header = {header}, .m_size = {data.size}, .m_capacity = {data.size}, .m_data = \{{dataArray}}}"
    | .reference refDecl => findValueDecl refDecl

  mkValueName (name : String) : String :=
    name ++ "_value"

  mkAuxValueName (name : String) (idx : Nat) : String :=
    mkValueName name ++ s!"_aux_{idx}"

  mkAuxDecl (type value : String) : GroundM String := do
    let idx ← modifyGet fun s => (s.auxCounter, { s with auxCounter := s.auxCounter + 1 })
    let name := mkAuxValueName cppBaseName idx
    emitLn <| s!"static const {type} {name} = {value};"
    return name

  mkValueCLit (type value : String) : GroundM String := do
    let valueName := mkValueName cppBaseName
    emitLn <| s!"static const {type} {valueName} = {value};"
    return valueName

  groundNameMkStrToCLit (args : Array (Name × UInt64)) : GroundM String := do
    assert! args.size > 0
    if h : args.size = 1 then
      let (ref, hash) := args[0]
      let hash := uint64ToByteArrayLE hash
      compileCtor 1 #[.tagged 0, .reference ref] #[] hash
    else
      let (ref, hash) := args.back!
      let args := args.pop
      let lit ← groundNameMkStrToCLit args
      let auxName ← mkAuxDecl "lean_ctor_object" lit
      let hash := uint64ToByteArrayLE hash
      compileCtor 1 #[.rawReference auxName, .reference ref] #[] hash

  groundArgToCLit (a : SimpleGroundArg) : GroundM String := do
    match a with
    | .tagged val => return s!"((lean_object*)(((size_t)({val}) << 1) | 1))"
    | .reference decl =>  return s!"((lean_object*)&{← findValueDecl decl})"
    | .rawReference decl => return s!"((lean_object*)&{decl})"

  findValueDecl (decl : Name) : GroundM String := do
    let mut decl := decl
    while true do
      if let some (.reference ref) := getSimpleGroundExpr (← getEnv) decl then
        decl := ref
      else
        break
    return mkValueName (← toCName decl)

  compileCtor (cidx : Nat) (objArgs : Array SimpleGroundArg) (usizeArgs : Array UInt64)
      (scalarArgs : Array UInt8) : GroundM String := do
    let header := mkCtorHeader objArgs.size usizeArgs.size scalarArgs.size cidx
    let objArgs ← objArgs.mapM groundArgToCLit
    let usizeArgs : Array String := usizeArgs.map fun val => s!"(lean_object*)(size_t)({val}ULL)"
    assert! scalarArgs.size % 8 == 0
    let scalarArgs : Array String := Id.run do
      let chunks := scalarArgs.size / 8
      let mut packed := Array.emptyWithCapacity chunks
      for h : idx in 0...chunks do
        have : idx * 8 + 7 < scalarArgs.size := by
          have : idx < scalarArgs.size / 8 := Std.Rco.lt_upper_of_mem h
          omega
        let b1 := scalarArgs[idx * 8]
        let b2 := scalarArgs[idx * 8 + 1]
        let b3 := scalarArgs[idx * 8 + 2]
        let b4 := scalarArgs[idx * 8 + 3]
        let b5 := scalarArgs[idx * 8 + 4]
        let b6 := scalarArgs[idx * 8 + 5]
        let b7 := scalarArgs[idx * 8 + 6]
        let b8 := scalarArgs[idx * 8 + 7]
        let lit := s!"LEAN_SCALAR_PTR_LITERAL({b1}, {b2}, {b3}, {b4}, {b5}, {b6}, {b7}, {b8})"
        packed := packed.push lit
      return packed
    let argArray := String.intercalate "," (objArgs ++ usizeArgs ++ scalarArgs).toList
    return s!"\{.m_header = {header}, .m_objs = \{{argArray}}}"

  mkCtorHeader (numObjs : Nat) (usize : Nat) (ssize : Nat) (tag : Nat) : String :=
    let size := s!"sizeof(lean_ctor_object) + sizeof(void*)*{numObjs} + {ctorScalarSizeExpression usize ssize}"
    mkHeader size numObjs tag

  mkHeader {α : Type} [ToString α] (csSz : α) (other : Nat) (tag : Nat) : String :=
    s!"\{.m_rc = 0, .m_cs_sz = {csSz}, .m_other = {other}, .m_tag = {tag}}"

def toOnceTokenName (cppBaseName : String) : String :=
  s!"{cppBaseName}_once"

@[inline]
def paramsWithoutVoid (ps : Array (Param .impure)) :=
  ps.filter (!·.type.isVoid)

@[inline]
def paramsWithoutErased (ps : Array (Param .impure)) :=
  ps.filter (!·.type.isErased)

structure FaScanState where
  defs : Std.HashMap FVarId (LetValue .impure) := {}
  uses : Std.HashMap FVarId Nat := {}
  scalarWrites : Std.HashMap FVarId (Array (Bool × Nat × Nat × FVarId × UnboxScalars.UnboxScalarTy)) := {}
  jps : Std.HashMap FVarId (FunDecl .impure) := {}
  jmpArgs : Std.HashMap FVarId (Array (Array (Arg .impure))) := {}
  deriving Inhabited

def faReplicateName : Name := `FixedArray.replicate
def faGetNames : Array Name := #[`FixedArray.get, `FixedArray.get._redArg, `FixedArray.getU32, `FixedArray.getU32._redArg]
def faGetIsU32 (fn : Name) : Bool := fn == `FixedArray.getU32 || fn == `FixedArray.getU32._redArg
def faGetDNames : Array Name := #[`FixedArray.getD, `FixedArray.getD._redArg]
def faSetNames : Array Name := #[`FixedArray.set, `FixedArray.set._redArg, `FixedArray.setU32, `FixedArray.setU32._redArg]
def faSetIsU32 (fn : Name) : Bool := fn == `FixedArray.setU32 || fn == `FixedArray.setU32._redArg

def faExtractNatLit? (defs : Std.HashMap FVarId (LetValue .impure)) (a : Arg .impure) : Option Nat :=
  match a with
  | .fvar fv =>
    match defs[fv]? with
    | some (.lit (.nat n)) => some n
    | _ => none
  | .erased => none

def faLitToU64? : LitValue → Option UInt64
  | .nat n => some n.toUInt64
  | .uint8 v => some v.toUInt64
  | .uint16 v => some v.toUInt64
  | .uint32 v => some v.toUInt64
  | .uint64 v => some v
  | .usize v => some v
  | .str _ => none

def faDecodeGroundWithElem? (ground : SimpleGroundExpr) (elem : FixedArrayElem) : Option FixedArrayVal :=
  match elem, ground with
  | .scalar .usize, .ctor 0 #[] #[uv] #[] =>
    some (.scalarLit uv .usize)
  | .scalar ty, .ctor 0 #[] #[] bytes =>
    match ty with
    | .uint8 => if bytes.size >= 1 then some (.scalarLit (bytes.getD 0 0).toUInt64 .uint8) else none
    | .uint16 =>
      if bytes.size >= 2 then
        let v := (bytes.getD 0 0).toUInt64 ||| ((bytes.getD 1 0).toUInt64 <<< 8)
        some (.scalarLit v .uint16)
      else none
    | .uint32 | .float32 =>
      if bytes.size >= 4 then
        let v := (bytes.getD 0 0).toUInt64 ||| ((bytes.getD 1 0).toUInt64 <<< 8) |||
                 ((bytes.getD 2 0).toUInt64 <<< 16) ||| ((bytes.getD 3 0).toUInt64 <<< 24)
        some (.scalarLit v ty)
      else none
    | .uint64 | .usize | .float =>
      if bytes.size >= 8 then
        let v : UInt64 := Id.run do
          let mut acc : UInt64 := 0
          for i in 0...8 do acc := acc ||| ((bytes.getD i 0).toUInt64 <<< (i * 8).toUInt64)
          return acc
        some (.scalarLit v ty)
      else none
  | .struct (.scalarCtor cidx numUsize _ slots), .ctor ci #[] usizeArgs scalarArgs =>
    if ci != cidx || usizeArgs.size != numUsize then none
    else Id.run do
      let mut out : Array UnboxScalars.UnboxLeafExpr := #[]
      for slot in slots do
        if slot.isUsize then
          let some uv := usizeArgs[slot.wordIdx]? | return none
          out := out.push (.lit uv .usize)
        else
          let off := slot.byteOffset
          match slot.ty with
          | .uint8 =>
            if off + 1 > scalarArgs.size then return none
            out := out.push (.lit (scalarArgs.getD off 0).toUInt64 .uint8)
          | .uint16 =>
            if off + 2 > scalarArgs.size then return none
            let v := (scalarArgs.getD off 0).toUInt64 ||| ((scalarArgs.getD (off + 1) 0).toUInt64 <<< 8)
            out := out.push (.lit v .uint16)
          | .uint32 | .float32 =>
            if off + 4 > scalarArgs.size then return none
            let v := (scalarArgs.getD off 0).toUInt64 ||| ((scalarArgs.getD (off + 1) 0).toUInt64 <<< 8) |||
                     ((scalarArgs.getD (off + 2) 0).toUInt64 <<< 16) ||| ((scalarArgs.getD (off + 3) 0).toUInt64 <<< 24)
            out := out.push (.lit v slot.ty)
          | .uint64 | .float =>
            if off + 8 > scalarArgs.size then return none
            let v : UInt64 := Id.run do
              let mut acc : UInt64 := 0
              for i in 0...8 do acc := acc ||| ((scalarArgs.getD (off + i) 0).toUInt64 <<< (i * 8).toUInt64)
              return acc
            out := out.push (.lit v slot.ty)
          | .usize => return none
      return some (.structLeaves out)
  | _, _ => none

def faExtractClosedDeclVal? (env : Environment) (cdecl : Decl .impure) : Option (FixedArrayElem × FixedArrayVal) :=
  if !cdecl.params.isEmpty then none
  else match cdecl.value with
    | .code body =>
      let rec go (c : Code .impure) (lits : Std.HashMap FVarId UInt64)
          (boxed : Std.HashMap FVarId (UnboxScalars.UnboxScalarTy × UInt64))
          (ctors : Std.HashMap FVarId (Nat × Nat × Nat × Name))
          (writes : Std.HashMap FVarId (Array (Bool × Nat × Nat × UInt64 × UnboxScalars.UnboxScalarTy)))
          : Option (FixedArrayElem × FixedArrayVal) :=
        match c with
        | .let ld k =>
          match ld.value with
          | .lit lv =>
            match faLitToU64? lv with
            | some u => go k (lits.insert ld.fvarId u) boxed ctors writes
            | none => none
          | .box bty rawFv =>
            match UnboxScalars.UnboxScalarTy.ofImpureType? bty, lits[rawFv]? with
            | some sty, some u => go k lits (boxed.insert ld.fvarId (sty, u)) ctors writes
            | _, _ => none
          | .ctor info #[] =>
            let tyName := info.name.getPrefix
            if info.size == 0 && (info.usize > 0 || info.ssize > 0) &&
               isValueType env tyName && !Secret.isSecretType env tyName then
              go k lits boxed (ctors.insert ld.fvarId (info.cidx, info.usize, info.ssize, tyName)) writes
            else none
          | _ => none
        | .uset x i y k =>
          match lits[y]? with
          | some u => go k lits boxed ctors (writes.insert x ((writes.getD x #[]).push (true, i, 0, u, .usize)))
          | none => none
        | .sset x i off y ty k =>
          match UnboxScalars.UnboxScalarTy.ofImpureType? ty, lits[y]? with
          | some sty, some u => go k lits boxed ctors (writes.insert x ((writes.getD x #[]).push (false, i, off, u, sty)))
          | _, _ => none
        | .return r =>
          if let some (sty, u) := boxed[r]? then
            some (.scalar sty, .scalarLit u sty)
          else if let some (cidx, nUsize, nSsize, _) := ctors[r]? then
            let ws := writes.getD r #[]
            if ws.isEmpty || ws.size > UnboxScalars.maxUnboxFields then none
            else
              let sorted := ws.qsort fun (u1, w1, b1, _, _) (u2, w2, b2, _, _) =>
                if u1 != u2 then u1 else if w1 != w2 then w1 < w2 else b1 < b2
              let slots := sorted.map fun (isU, wIdx, bOff, _, ty) =>
                ({ isUsize := isU, wordIdx := wIdx, byteOffset := bOff, ty } : UnboxScalars.ScalarFieldSlot)
              let leaves := sorted.map fun (_, _, _, u, ty) => UnboxScalars.UnboxLeafExpr.lit u ty
              some (.struct (.scalarCtor cidx nUsize nSsize slots), .structLeaves leaves)
          else none
        | _ => none
      go body {} {} {} {}
    | _ => none

def faExtractElemVal? (env : Environment) (localDeclMap : Std.HashMap Name (Decl .impure))
    (defs : Std.HashMap FVarId (LetValue .impure))
    (scalarWrites : Std.HashMap FVarId (Array (Bool × Nat × Nat × FVarId × UnboxScalars.UnboxScalarTy)))
    (a : Arg .impure) (expectedElem? : Option FixedArrayElem := none)
    : Option (FixedArrayElem × FixedArrayVal × FVarIdSet × FVarIdSet) :=
  match a with
  | .erased => none
  | .fvar fv =>
    match defs[fv]? with
    | some (.box bty rawFv) =>
      match UnboxScalars.UnboxScalarTy.ofImpureType? bty with
      | some sty => some (.scalar sty, .scalarVar rawFv, ({} : FVarIdSet).insert fv, {})
      | none => none
    | some (.ctor info #[]) =>
      let tyName := info.name.getPrefix
      if info.size != 0 || (info.usize == 0 && info.ssize == 0) ||
         !isValueType env tyName || Secret.isSecretType env tyName then none
      else
        let ws := scalarWrites.getD fv #[]
        if ws.isEmpty || ws.size > UnboxScalars.maxUnboxFields then none
        else
          let sorted := ws.qsort fun (u1, w1, b1, _, _) (u2, w2, b2, _, _) =>
            if u1 != u2 then u1 else if w1 != w2 then w1 < w2 else b1 < b2
          let slots := sorted.map fun (isU, wIdx, bOff, _, ty) =>
            ({ isUsize := isU, wordIdx := wIdx, byteOffset := bOff, ty } : UnboxScalars.ScalarFieldSlot)
          let leaves := sorted.map fun (_, _, _, sfv, _) => UnboxScalars.UnboxLeafExpr.fvar sfv
          some (.struct (.scalarCtor info.cidx info.usize info.ssize slots), .structLeaves leaves,
                ({} : FVarIdSet).insert fv, ({} : FVarIdSet).insert fv)
    | some (.fap constFn #[]) =>
      let groundRes :=
        if isSimpleGroundDecl env constFn then
          match getSimpleGroundExprWithResolvedRefs env constFn with
          | some g =>
            match expectedElem? with
            | some el => (faDecodeGroundWithElem? g el).map (el, ·, ({} : FVarIdSet).insert fv, ({} : FVarIdSet))
            | none =>
              match g with
              | .ctor 0 #[] #[uv] #[] => some (.scalar .usize, .scalarLit uv .usize, ({} : FVarIdSet).insert fv, {})
              | .ctor 0 #[] #[] bytes =>
                if bytes.size == 4 then
                  let v := (bytes.getD 0 0).toUInt64 ||| ((bytes.getD 1 0).toUInt64 <<< 8) |||
                           ((bytes.getD 2 0).toUInt64 <<< 16) ||| ((bytes.getD 3 0).toUInt64 <<< 24)
                  some (.scalar .uint32, .scalarLit v .uint32, ({} : FVarIdSet).insert fv, {})
                else if bytes.size == 8 then
                  let v : UInt64 := Id.run do
                    let mut acc : UInt64 := 0
                    for i in 0...8 do acc := acc ||| ((bytes.getD i 0).toUInt64 <<< (i * 8).toUInt64)
                    return acc
                  some (.scalar .uint64, .scalarLit v .uint64, ({} : FVarIdSet).insert fv, {})
                else none
              | _ => none
          | none => none
        else none
      match groundRes with
      | some r => some r
      | none =>
        match localDeclMap[constFn]? with
        | some cdecl =>
          (faExtractClosedDeclVal? env cdecl).map fun (el, v) => (el, v, ({} : FVarIdSet).insert fv, {})
        | none => none
    | _ => none

def declMentionsSecretType (env : Environment) (declName : Name) : Bool :=
  match env.find? declName with
  | some (.defnInfo di) =>
    UnboxScalars.exprMentionsSecretType env di.type ||
    UnboxScalars.exprMentionsSecretType env di.value
  | some ci => UnboxScalars.exprMentionsSecretType env ci.type
  | none => false

/-- Analyze non-escaping local `FixedArray.replicate` chains (including `jp` loops) in `decl`. -/
partial def analyzeFixedArrays (env : Environment) (localDecls : Array (Decl .impure)) (decl : Decl .impure) : FixedArrayPlan := Id.run do
  if isBoxedName decl.name then return {}
  -- Never lower any `FixedArray` in a declaration whose signature or body mentions a `@[secret]` type
  -- (catches both multi-field and single-field `@[secret]` structs erased to `UInt64` in mono IR).
  if declMentionsSecretType env decl.name then return {}
  let .code code := decl.value | return {}
  let localDeclMap : Std.HashMap Name (Decl .impure) :=
    localDecls.foldl (init := {}) fun m d => m.insert d.name d
  let bump (m : Std.HashMap FVarId Nat) (x : FVarId) := m.insert x (m.getD x 0 + 1)
  let bumpArg (m : Std.HashMap FVarId Nat) (a : Arg .impure) :=
    match a with | .fvar x => bump m x | .erased => m
  let rec scan (c : Code .impure) (st : FaScanState) : FaScanState :=
    match c with
    | .let ld k =>
      let ds := st.defs.insert ld.fvarId ld.value
      let us := match ld.value with
        | .oproj _ y | .uproj _ y | .sproj _ _ y | .reset _ y | .isShared y | .box _ y | .unbox y => bump st.uses y
        | .ctor _ args | .fap _ args | .pap _ args => args.foldl bumpArg st.uses
        | .fvar f args | .reuse f _ _ args => args.foldl bumpArg (bump st.uses f)
        | .lit _ | .erased => st.uses
      scan k { st with defs := ds, uses := us }
    | .jp jd k =>
      let st1 := scan jd.value { st with jps := st.jps.insert jd.fvarId jd }
      scan k st1
    | .jmp j args =>
      { st with uses := args.foldl bumpArg st.uses, jmpArgs := st.jmpArgs.insert j ((st.jmpArgs.getD j #[]).push args) }
    | .cases cs =>
      cs.alts.foldl (init := { st with uses := bump st.uses cs.discr }) fun acc alt => scan alt.getCode acc
    | .uset x i y k =>
      let prev := st.scalarWrites.getD x #[]
      scan k { st with uses := bump st.uses y, scalarWrites := st.scalarWrites.insert x (prev.push (true, i, 0, y, .usize)) }
    | .sset x i off y ty k =>
      let sw := match UnboxScalars.UnboxScalarTy.ofImpureType? ty with
        | some sty => st.scalarWrites.insert x ((st.scalarWrites.getD x #[]).push (false, i, off, y, sty))
        | none => st.scalarWrites
      scan k { st with uses := bump st.uses y, scalarWrites := sw }
    | .oset x _ y k => scan k { st with uses := bumpArg (bump st.uses x) y }
    | .setTag _ _ k | .dec _ _ _ _ _ k | .del _ k => scan k st
    | .inc _ _ _ _ k => scan k st
    | .return r => { st with uses := bump st.uses r }
    | .unreach _ => st
  let st := scan code {}
  let defs := st.defs
  let scalarWrites := st.scalarWrites
  let jps := st.jps
  let jmpArgs := st.jmpArgs
  let uses := st.uses
  -- Also recognize `FixedArray` `let` bindings created by `FixedArray.replicate`.
  let mut decls : Array (String × String × Nat) := #[]
  let mut arrayVars : FVarIdSet := {}
  let mut elidedLets : FVarIdSet := {}
  let mut elidedScalarWrites : FVarIdSet := {}
  let mut inits : Std.HashMap FVarId FixedArrayInit := {}
  let mut sets : Std.HashMap FVarId FixedArraySet := {}
  let mut gets : Std.HashMap FVarId FixedArrayGet := {}
  let mut scalarUnboxReads : Std.HashMap FVarId FixedArrayGet := {}
  let mut structGetVars : Std.HashMap FVarId (String × UnboxScalars.UnboxReturnShape) := {}
  let mut structLeafReads : Std.HashMap FVarId (String × Nat) := {}
  let mut usedShapes : Array UnboxScalars.UnboxReturnShape := #[]
  let mut faCounter : Nat := 0
  let mut fagCounter : Nat := 0
  for (repFv, defVal) in defs do
    let .fap fn args := defVal | continue
    if fn != faReplicateName || args.size < 3 then continue
    let some len := faExtractNatLit? defs args[args.size - 2]! | continue
    if len == 0 || len > 1024 then continue
    let initArg := args[args.size - 1]!
    -- Propagate equivalence class from `repFv` through `set`/`setU32` and `jp` params.
    let mut cls : FVarIdSet := ({} : FVarIdSet).insert repFv
    let mut changed := true
    while changed do
      changed := false
      for (fv, dv) in defs do
        if cls.contains fv then continue
        if let .fap sfn sargs := dv then
          if faSetNames.contains sfn && sargs.size >= 3 then
            let aArg := if sargs.size >= 6 then sargs[2]! else sargs[0]!
            if let .fvar aFv := aArg then
              if cls.contains aFv then
                cls := cls.insert fv
                changed := true
      for (jId, jd) in jps do
        let some incoming := jmpArgs[jId]? | continue
        if incoming.isEmpty then continue
        for h : pi in 0...jd.params.size do
          let pFv := jd.params[pi].fvarId
          if cls.contains pFv then continue
          let allInCls := incoming.all fun jargs =>
            match jargs[pi]? with
            | some (.fvar aFv) => cls.contains aFv
            | _ => false
          if allInCls then
            cls := cls.insert pFv
            changed := true
    -- Resolve `elem` + `initVal` (falling back to inferring `elem` from `set`/`setU32` if `init` is a ground struct).
    let initRes? := faExtractElemVal? env localDeclMap defs scalarWrites initArg
    let mut elem? : Option FixedArrayElem := initRes?.map (·.1)
    if elem?.isNone then
      for (_, dv) in defs do
        let .fap lfn largs := dv | continue
        if faSetNames.contains lfn && largs.size >= 3 then
          let aArg := if largs.size >= 6 then largs[2]! else largs[0]!
          let vArg := if largs.size >= 6 then largs[4]! else largs[2]!
          if let .fvar aFv := aArg then
            if cls.contains aFv then
              if let some (ve, _, _, _) := faExtractElemVal? env localDeclMap defs scalarWrites vArg then
                elem? := some ve
                break
    let some elem := elem? | continue
    let some (_, initVal, initElidL, initElidSW) :=
      initRes? <|> faExtractElemVal? env localDeclMap defs scalarWrites initArg (some elem) | continue
    -- Verify NO var in `cls` escapes anywhere in `code`.
    let rec okUses (c : Code .impure) : Bool :=
      match c with
      | .let ld k =>
        let ok := match ld.value with
          | .fap lfn largs =>
            if lfn == faReplicateName && ld.fvarId == repFv then true
            else if faSetNames.contains lfn && largs.size >= 3 then
              let aArg := if largs.size >= 6 then largs[2]! else largs[0]!
              let vArg := if largs.size >= 6 then largs[4]! else largs[2]!
              let aOk := match aArg with | .fvar x => !cls.contains x || cls.contains ld.fvarId | .erased => true
              let vOk := match vArg with | .fvar x => !cls.contains x | .erased => true
              aOk && vOk
            else if faGetNames.contains lfn && largs.size >= 2 then
              let aArg := if largs.size >= 5 then largs[2]! else largs[0]!
              let iArg := if largs.size >= 5 then largs[3]! else largs[1]!
              let iOk := match iArg with | .fvar x => !cls.contains x | .erased => true
              let _ := aArg
              iOk
            else if faGetDNames.contains lfn && largs.size >= 4 then
              let aArg := if largs.size >= 5 then largs[2]! else largs[1]!
              let _ := aArg
              true
            else
              !largs.any fun a => match a with | .fvar x => cls.contains x | .erased => false
          | .oproj _ x | .uproj _ x | .sproj _ _ x | .reset _ x | .isShared x | .box _ x | .unbox x => !cls.contains x
          | .ctor _ args | .pap _ args => !args.any fun a => match a with | .fvar x => cls.contains x | .erased => false
          | .fvar f args | .reuse f _ _ args => !cls.contains f && !args.any fun a => match a with | .fvar x => cls.contains x | .erased => false
          | .lit _ | .erased => true
        ok && okUses k
      | .jp jd k => okUses jd.value && okUses k
      | .jmp j jargs =>
        match jps[j]? with
        | none => !jargs.any fun a => match a with | .fvar x => cls.contains x | .erased => false
        | some jd => Id.run do
          for h : i in 0...jargs.size do
            if let .fvar x := jargs[i] then
              if cls.contains x then
                match jd.params[i]? with
                | some jp => if !cls.contains jp.fvarId then return false
                | none => return false
          return true
      | .cases cs => !cls.contains cs.discr && cs.alts.all fun alt => okUses alt.getCode
      | .oset x _ y k => !cls.contains x && (match y with | .fvar yf => !cls.contains yf | .erased => true) && okUses k
      | .uset x _ y k | .sset x _ _ y _ k => !cls.contains x && !cls.contains y && okUses k
      | .setTag x _ k => !cls.contains x && okUses k
      | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k => okUses k
      | .return r => !cls.contains r
      | .unreach _ => true
    if !okUses code then continue
    -- All `set` and `get` values must be compatible with `elem`.
    let mut localSets : Array (FVarId × FixedArraySet) := #[]
    let mut localGets : Array (FVarId × FixedArrayGet) := #[]
    let mut localElidL : FVarIdSet := initElidL
    let mut localElidSW : FVarIdSet := initElidSW
    let mut localConsumed : Std.HashMap FVarId Nat :=
      initElidL.foldl (init := {}) fun m x => m.insert x 1
    let bumpConsumed (m : Std.HashMap FVarId Nat) (s : FVarIdSet) : Std.HashMap FVarId Nat :=
      s.foldl (init := m) fun acc x => acc.insert x (acc.getD x 0 + 1)
    let mut validOps := true
    let arrName := s!"_fa_{faCounter}"
    for (fv, dv) in defs do
      let .fap lfn largs := dv | continue
      if faSetNames.contains lfn && largs.size >= 3 then
        let aArg := if largs.size >= 6 then largs[2]! else largs[0]!
        let iArg := if largs.size >= 6 then largs[3]! else largs[1]!
        let vArg := if largs.size >= 6 then largs[4]! else largs[2]!
        let .fvar aFv := aArg | continue
        if !cls.contains aFv then continue
        let .fvar iFv := iArg | validOps := false; break
        match faExtractElemVal? env localDeclMap defs scalarWrites vArg (some elem) with
        | some (ve, vv, elL, elSW) =>
          if ve != elem then validOps := false; break
          localSets := localSets.push (fv, { arrName, idxFv := iFv, idxIsU32 := faSetIsU32 lfn, val := vv })
          localConsumed := bumpConsumed localConsumed elL
          for x in elL do localElidL := localElidL.insert x
          for x in elSW do localElidSW := localElidSW.insert x
        | none => validOps := false; break
      else if faGetNames.contains lfn && largs.size >= 2 then
        let aArg := if largs.size >= 5 then largs[2]! else largs[0]!
        let iArg := if largs.size >= 5 then largs[3]! else largs[1]!
        let .fvar aFv := aArg | continue
        if !cls.contains aFv then continue
        let .fvar iFv := iArg | validOps := false; break
        localGets := localGets.push (fv, { arrName, idxFv := iFv, idxIsU32 := faGetIsU32 lfn, len, elem })
      else if faGetDNames.contains lfn && largs.size >= 4 then
        let aArg := if largs.size >= 5 then largs[2]! else largs[1]!
        let iArg := if largs.size >= 5 then largs[3]! else largs[2]!
        let dArg := if largs.size >= 5 then largs[4]! else largs[3]!
        let .fvar aFv := aArg | continue
        if !cls.contains aFv then continue
        let .fvar iFv := iArg | validOps := false; break
        match faExtractElemVal? env localDeclMap defs scalarWrites dArg (some elem) with
        | some (de, dv, elL, elSW) =>
          if de != elem then validOps := false; break
          localGets := localGets.push (fv, { arrName, idxFv := iFv, idxIsU32 := false, len, elem, defaultVal? := some dv })
          localConsumed := bumpConsumed localConsumed elL
          for x in elL do localElidL := localElidL.insert x
          for x in elSW do localElidSW := localElidSW.insert x
        | none => validOps := false; break
    if !validOps then continue
    -- Ensure no `get`/`getU32`/`getD` result escapes or flows into `.isShared`/`.reset`/calls.
    let getFvs : FVarIdSet := localGets.foldl (init := {}) fun s (fv, _) => s.insert fv
    let rec okGetUses (c : Code .impure) : Bool :=
      match c with
      | .let ld k =>
        let ok :=
          if getFvs.contains ld.fvarId then
            true
          else
            let argHasGet (args : Array (Arg .impure)) :=
              args.any fun a => match a with | .fvar x => getFvs.contains x | .erased => false
            match ld.value with
            | .unbox x =>
              match elem with
              | .scalar _ => true
              | .struct _ => !getFvs.contains x
            | .sproj _ _ x | .uproj _ x =>
              match elem with
              | .scalar _ => !getFvs.contains x
              | .struct _ => true
            | .oproj _ x | .reset _ x | .isShared x | .box _ x => !getFvs.contains x
            | .ctor _ args | .fap _ args | .pap _ args => !argHasGet args
            | .fvar f args | .reuse f _ _ args => !getFvs.contains f && !argHasGet args
            | .lit _ | .erased => true
        ok && okGetUses k
      | .jp jd k => okGetUses jd.value && okGetUses k
      | .jmp _ jargs =>
        !jargs.any fun a => match a with | .fvar x => getFvs.contains x | .erased => false
      | .cases cs => !getFvs.contains cs.discr && cs.alts.all fun alt => okGetUses alt.getCode
      | .oset x _ y k =>
        !getFvs.contains x && (match y with | .fvar yf => !getFvs.contains yf | .erased => true) && okGetUses k
      | .uset x _ y k | .sset x _ _ y _ k =>
        !getFvs.contains x && !getFvs.contains y && okGetUses k
      | .setTag x _ k => !getFvs.contains x && okGetUses k
      | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k => okGetUses k
      | .return r => !getFvs.contains r
      | .unreach _ => true
    if !okGetUses code then continue
    -- Commit this stack array!
    faCounter := faCounter + 1
    decls := decls.push (elem.cType, arrName, len)
    if let .struct sh := elem then
      if !usedShapes.any (·.structName == sh.structName) then
        usedShapes := usedShapes.push sh
    for x in cls do arrayVars := arrayVars.insert x
    -- Only elide element constructors / boxed scalars when ALL real uses were consumed by this array.
    for x in localElidL do
      if uses.getD x 0 <= localConsumed.getD x 0 then
        elidedLets := elidedLets.insert x
    for x in localElidSW do
      if uses.getD x 0 <= localConsumed.getD x 0 then
        elidedScalarWrites := elidedScalarWrites.insert x
    inits := inits.insert repFv { arrName, len, elem, initVal }
    for (fv, st) in localSets do sets := sets.insert fv st
    for (fv, gt) in localGets do
      gets := gets.insert fv gt
      match elem with
      | .scalar _ =>
        for (ufv, udv) in defs do
          if let .unbox src := udv then
            if src == fv then
              scalarUnboxReads := scalarUnboxReads.insert ufv gt
        elidedLets := elidedLets.insert fv
      | .struct sh =>
        let gName := s!"_fag_{fagCounter}"
        fagCounter := fagCounter + 1
        structGetVars := structGetVars.insert fv (gName, sh)
        for (sfv, sdv) in defs do
          match sdv with
          | .sproj n off src =>
            if src == fv then
              match sh with
              | .scalarCtor _ _ _ slots =>
                for h : j in 0...slots.size do
                  let sl := slots[j]
                  if !sl.isUsize && sl.wordIdx == n && sl.byteOffset == off then
                    structLeafReads := structLeafReads.insert sfv (gName, j)
              | _ => pure ()
          | .uproj i src =>
            if src == fv then
              match sh with
              | .scalarCtor _ _ _ slots =>
                for h : j in 0...slots.size do
                  let sl := slots[j]
                  if sl.isUsize && sl.wordIdx == i then
                    structLeafReads := structLeafReads.insert sfv (gName, j)
              | _ => pure ()
          | _ => pure ()
  return {
    decls, arrayVars, elidedLets, elidedScalarWrites,
    inits, sets, gets, scalarUnboxReads, structGetVars, structLeafReads, usedShapes
  }

def emitUnboxStructTypedef (shape : UnboxScalars.UnboxReturnShape) : EmitM Unit := do
  let name := shape.structName
  unless (← get).emittedUnboxStructs.contains name do
    modify fun s => { s with emittedUnboxStructs := s.emittedUnboxStructs.insert name }
    emit shape.renderTypedef

def vtCVarToString (cv : Sum FVarId String) : EmitM String :=
  match cv with
  | .inl fv => EmitToString.toEmitString fv
  | .inr s => pure s

def emitFnDecls : EmitM Unit := do
  let env ← getEnv
  (← getOtherModuleDecls).forM fun sig => do
    if isExternInline env sig.name then
      pure ()
    else
      match getExternNameFor env `c sig.name with
      | some externName => emitExternDecl sig externName
      | none =>
        emitFnDeclStandard sig true
        emitUnboxFnDeclIfNeeded sig true
  (← getLocalDecls).forM fun decl => do
    if isExternInline env decl.name then
      pure ()
    else
      match getExternNameFor env `c decl.name with
      | some externName => emitExternDecl decl.toSignature externName
      | none =>
        emitFnDecl decl false
        emitUnboxFnDeclIfNeeded decl.toSignature false
where
  emitUnboxFnDeclIfNeeded (sig : Signature .impure) (isExternal : Bool) : EmitM Unit := do
    let env ← getEnv
    if isSecretFnForCodegen env sig.name || (Secret.getSecretScrubBytes? env sig.name).isSome then
      return ()
    let usig? := UnboxScalars.getUnboxSig? env sig.name <|>
      (UnboxScalars.getUnboxReturnShape? env sig.name).map fun s => { retShape? := some s }
    let some usig := usig? | return ()
    if usig.retShape?.isNone && !usig.hasUnboxParams then return ()
    if let some retSh := usig.retShape? then
      emitUnboxStructTypedef retSh
    for pSh? in usig.paramShapes do
      if let some pSh := pSh? then
        emitUnboxStructTypedef pSh
    let cppBaseName ← toCName sig.name
    if isExternal then
      emit "extern "
    else
      emit "LEAN_EXPORT "
    let retCTy := match usig.retShape? with
      | some r => r.structName
      | none => sig.type.toCType
    emit retCTy; emit " "; emit cppBaseName; emit "___unbox("
    let mut emitted := false
    for h : i in 0...sig.params.size do
      let p := sig.params[i]
      if !p.type.isVoid then
        if emitted then emit ", "
        let pCTy := match usig.paramShapes[i]?.join with
          | some pSh => pSh.structName
          | none => p.type.toCType
        emit pCTy
        emitted := true
    emitLn ");"
  emitExternDecl (sig : Signature .impure) (externName : String) : EmitM Unit := do
    let env ← getEnv
    let extC := isExternC env sig.name
    emitFnDeclAux sig externName extC

  emitFnDecl (decl : Decl .impure) (isExternal : Bool) : EmitM Unit := do
    let env ← getEnv
    let cppBaseName ← toCName decl.name
    if isSimpleGroundDecl env decl.name then
      emitGroundDecl decl cppBaseName
    else if isClosedTermName env decl.name then
      emitFnDeclClosed decl cppBaseName
    else
      let emitSecretNoInline :=
        !isExternal && !decl.params.isEmpty &&
        (match decl.value with | .code _ => true | .extern .. => false) &&
        (isSecretFnForCodegen env decl.name ||
          (!isBoxedName decl.name && (Secret.getSecretScrubBytes? env decl.name).isSome))
      emitFnDeclStandard decl.toSignature isExternal emitSecretNoInline

  emitFnDeclClosed (decl : Decl .impure) (cppBaseName : String) : EmitM Unit := do
    emitLn s!"static lean_once_cell_t {toOnceTokenName cppBaseName} = LEAN_ONCE_CELL_INITIALIZER;"
    emitLn s!"static {decl.type.toCType} {cppBaseName};"

  emitFnDeclStandard (sig : Signature .impure) (isExternal : Bool) (emitSecretNoInline : Bool := false) : EmitM Unit := do
    let env ← getEnv
    let cppBaseName ← toCName sig.name
    emitFnDeclAux sig cppBaseName isExternal emitSecretNoInline

  emitFnDeclAux (sig : Signature .impure) (cppBaseName : String) (isExternal : Bool)
      (emitSecretNoInline : Bool := false) : EmitM Unit := do
    let ps := sig.params
    let env ← getEnv

    if emitSecretNoInline then
      emit "LEAN_SECRET_NO_SSP_ATTR "
    if ps.isEmpty then
      if isExternal then
        emit "extern "
      else
        emit "LEAN_EXPORT "
    else if !isExternal then
      emit "LEAN_EXPORT "
    emit <| sig.type.toCType ++ " " ++ cppBaseName
    unless ps.isEmpty do
      emit "("
      -- We omit void parameters, note that they are guaranteed not to occur in boxed functions
      let ps := paramsWithoutVoid ps
      -- We omit erased parameters for extern constants
      let ps := if isExternC env sig.name then paramsWithoutErased ps else ps
      if ps.size > closureMaxArgs && isBoxedName sig.name then
        emit "lean_object**"
      else
        ps.size.forM fun i _ => do
          if i > 0 then emit ", "
          emit ps[i].type.toCType
      emit ")"
    emitLn ";"

def offsetExpression (i : Nat) (offset : Nat) : String :=
  if i > 0 then
    if offset > 0 then
      s!"sizeof(void*)*{i} + {offset}"
    else
      s!"sizeof(void*)*{i}"
  else
    s!"{offset}"

def isTailCall (code : Code .impure) : EmitM Bool  :=
  match code with
  | .let { fvarId := fvarId, value := .fap declName _, .. } (.return fvarId') =>
    return fvarId == fvarId' && (← getCurrFn) == declName
  | _ => return false

def declareVars (code : Code .impure) : EmitM Bool :=
  go code false
where
  go (code : Code .impure) (didChange : Bool) : EmitM Bool := do
    let ctx ← read
    match code with
    | .let decl k =>
      if ← isTailCall code then
        return didChange
      else if ctx.sroaKnownUnshared.contains decl.fvarId || ctx.sroaElidedBoxes.contains decl.fvarId then
        go k didChange
      else if ctx.retSroaByCallId.contains decl.fvarId || ctx.sroaRetTailForward.contains decl.fvarId then
        go k didChange
      else if ctx.unboxVirtVars.contains decl.fvarId || ctx.unboxKnownShared.contains decl.fvarId then
        go k didChange
      else if ctx.vtPlan.virtVars.contains decl.fvarId then
        go k didChange
      else if ctx.faPlan.arrayVars.contains decl.fvarId || ctx.faPlan.elidedLets.contains decl.fvarId || ctx.faPlan.structGetVars.contains decl.fvarId then
        go k didChange
      else if ctx.unboxCalleePlan?.any (·.elidedLets.contains decl.fvarId) then
        go k didChange
      else if let some plan := ctx.unboxCalleePlan?.filter (·.forwardedCalls.contains decl.fvarId) then
        emit plan.shape.structName; emit " "; emit decl.binderName; emit "; "
        go k true
      else if let some (_, _, sc) := ctx.sroaByCallId[decl.fvarId]? then
        if sc.plan.returnsAcc then
          go k didChange
        else
          declareVar decl.binderName decl.type
          go k true
      else if let some (_, _, shape, path) := ctx.sroaVarLookup[decl.fvarId]? then
        match shape.subShape? path with
        | some (.objCtor ..) | some (.scalarCtor _) => go k didChange
        | some (.boxedScalar ty) =>
          declareVar decl.binderName ty
          go k true
        | some .obj | none =>
          declareVar decl.binderName decl.type
          go k true
      else
        declareVar decl.binderName decl.type
        go k true
    | .jp decl k =>
      let mut anyDecl := false
      for p in decl.params do
        if ctx.sroaKnownUnshared.contains p.fvarId || ctx.unboxKnownShared.contains p.fvarId || ctx.faPlan.arrayVars.contains p.fvarId then
          continue
        else if let some plan := ctx.unboxCalleePlan? then
          if plan.unboxedJpParams.contains p.fvarId then
            emit plan.shape.structName; emit " "; emit p.binderName; emit "; "
            anyDecl := true
            continue
        if let some (_, _, shape, path) := ctx.sroaVarLookup[p.fvarId]? then
          match shape.subShape? path with
          | some (.objCtor ..) | some (.scalarCtor _) => continue
          | some (.boxedScalar ty) =>
            declareVar p.binderName ty
            anyDecl := true
          | some .obj | none =>
            declareVar p.binderName p.type
            anyDecl := true
        else
          declareVar p.binderName p.type
          anyDecl := true
      go k (didChange || anyDecl)
    | .del (k := k) .. | .dec (k := k) .. | .inc (k := k) .. | .setTag (k := k) ..
    | .sset (k := k) .. | .uset (k := k) .. | .oset (k := k) .. => go k didChange
    | .cases .. | .return .. | .jmp .. | .unreach .. => return didChange

  declareVar (binderName : Name) (type : Expr) : EmitM Unit := do
    emit type.toCType; emit " "; emit binderName; emit "; "

def renderSroaStructFields (leaves : Array StackAlloc.LoopAccLeaf) : String := Id.run do
  let mut out := ""
  for h : i in 0...leaves.size do
    match leaves[i] with
    | .scalar ty => out := out ++ s!"{ty.toCType} f{i}; "
    | .sctor info =>
      let numPtrWords := info.size + info.usize
      out := out ++ s!"LEAN_STACK_CTOR(f{i}, {numPtrWords}, {info.ssize}); "
    | .obj => out := out ++ s!"lean_object* f{i}; "
  return out

def decodeUInt64LE (bs : Array UInt8) (off : Nat) : UInt64 := Id.run do
  let mut r : UInt64 := 0
  for i in 0...8 do
    let b := (bs.getD (off + i) 0).toUInt64
    r := r ||| (b <<< (i * 8).toUInt64)
  return r

def decodeUInt32LE (bs : Array UInt8) (off : Nat) : UInt32 := Id.run do
  let mut r : UInt32 := 0
  for i in 0...4 do
    let b := (bs.getD (off + i) 0).toUInt32
    r := r ||| (b <<< (i * 8).toUInt32)
  return r

/-- Attempt to emit compile-time SROA initialization of `accExpr` directly from a `SimpleGroundExpr`,
    returning `true` on success (zero heap allocs, zero RC ops). -/
partial def tryEmitInitSroaFromGround (shape : StackAlloc.LoopAccShape) (accExpr : String)
    (isPtr : Bool) (ground : SimpleGroundExpr) : EmitM Bool := do
  let env ← getEnv
  let (ok, stmts) ← go env shape #[] ground #[]
  if !ok then return false
  for stmt in stmts do
    emitLn stmt
  return true
where
  resolveArg (env : Environment) (a : SimpleGroundArg) : Option (Nat ⊕ (Name × SimpleGroundExpr)) :=
    match a with
    | .tagged v => some (.inl v)
    | .reference n =>
      match getSimpleGroundExprWithResolvedRefs env n with
      | some g => some (.inr (n, g))
      | none => none
    | .rawReference _ => none

  goArg (env : Environment) (sub : StackAlloc.LoopAccShape) (path : Array Nat)
      (a : SimpleGroundArg) (acc : Array String) : EmitM (Bool × Array String) := do
    match sub with
    | .obj =>
      let some k := shape.leafIndex? path | return (false, acc)
      let fld := sroaFieldExpr accExpr isPtr k
      match a with
      | .tagged val =>
        return (true, acc.push s!"{fld} = ((lean_object*)(((size_t)({val}) << 1) | 1));")
      | .reference refName =>
        let cname ← toCName refName
        return (true, acc.push s!"{fld} = ((lean_object*)({cname}));")
      | .rawReference _ => return (false, acc)
    | .boxedScalar ty =>
      let some k := shape.leafIndex? path | return (false, acc)
      let fld := sroaFieldExpr accExpr isPtr k
      match resolveArg env a with
      | some (.inl val) =>
        if ty == uint64 then return (true, acc.push s!"{fld} = {val}ULL;")
        else if ty == usize then return (true, acc.push s!"{fld} = ((size_t){val}ULL);")
        else if ty == uint32 then return (true, acc.push s!"{fld} = {val}U;")
        else if ty == uint16 || ty == uint8 then return (true, acc.push s!"{fld} = {val};")
        else return (false, acc)
      | some (.inr (_, .ctor 0 #[] #[] bytes)) =>
        if ty == uint64 && bytes.size >= 8 then
          let v := decodeUInt64LE bytes 0
          return (true, acc.push s!"{fld} = {v}ULL;")
        else if ty == usize && bytes.size >= 8 then
          let v := decodeUInt64LE bytes 0
          return (true, acc.push s!"{fld} = ((size_t){v}ULL);")
        else if ty == uint32 && bytes.size >= 4 then
          let v := decodeUInt32LE bytes 0
          return (true, acc.push s!"{fld} = {v}U;")
        else if ty == float && bytes.size >= 8 then
          let v := decodeUInt64LE bytes 0
          return (true, acc.push s!"\{ uint64_t _sb = {v}ULL; memcpy(&{fld}, &_sb, 8); }")
        else if ty == float32 && bytes.size >= 4 then
          let v := decodeUInt32LE bytes 0
          return (true, acc.push s!"\{ uint32_t _sb = {v}U; memcpy(&{fld}, &_sb, 4); }")
        else return (false, acc)
      | _ => return (false, acc)
    | .scalarCtor _ | .objCtor .. =>
      match resolveArg env a with
      | some (.inr (_, g)) => go env sub path g acc
      | _ => return (false, acc)

  go (env : Environment) (sub : StackAlloc.LoopAccShape) (path : Array Nat)
      (g : SimpleGroundExpr) (acc : Array String) : EmitM (Bool × Array String) := do
    match sub, g with
    | .objCtor info fields, .ctor ci objArgs usizeArgs scalarArgs =>
      if ci != info.cidx || objArgs.size != fields.size || !usizeArgs.isEmpty || !scalarArgs.isEmpty then
        return (false, acc)
      let mut stmts := acc
      for h : i in 0...fields.size do
        let (ok, next) ← goArg env fields[i] (path.push i) objArgs[i]! stmts
        if !ok then return (false, next)
        stmts := next
      return (true, stmts)
    | .scalarCtor info, .ctor ci objArgs usizeArgs scalarArgs =>
      if ci != info.cidx || !objArgs.isEmpty || usizeArgs.size != info.usize then
        return (false, acc)
      let some k := shape.leafIndex? path | return (false, acc)
      let fld := sroaFieldExpr accExpr isPtr k
      let numPtrWords := info.size + info.usize
      let mut stmts := acc
      if info.ssize % 8 != 0 then
        stmts := stmts.push s!"{fld}.m_data[LEAN_STACK_CTOR_WORDS({numPtrWords}, {info.ssize}) - 1] = 0;"
      stmts := stmts.push s!"lean_init_stack_ctor(&{fld}.m_header, sizeof({fld}), {info.cidx}, 0);"
      for h : i in 0...usizeArgs.size do
        stmts := stmts.push s!"{fld}.m_data[{i}] = (lean_stack_word_t){usizeArgs[i]}ULL;"
      let chunks := scalarArgs.size / 8
      for i in 0...chunks do
        let w := decodeUInt64LE scalarArgs (i * 8)
        stmts := stmts.push s!"{fld}.m_data[{usizeArgs.size + i}] = (lean_stack_word_t){w}ULL;"
      return (true, stmts)
    | _, .reference refName =>
      match getSimpleGroundExprWithResolvedRefs env refName with
      | some g' => go env sub path g' acc
      | none => return (false, acc)
    | _, _ => return (false, acc)

/-- Emit runtime `unpack_consume` transferring ownership from `objExpr` into SROA struct `accExpr`
    (preserving `m_rc == 1` on any exclusive `.obj` leaves inside exclusive `.objCtor` nodes). -/
partial def emitUnpackConsume (shape : StackAlloc.LoopAccShape) (accExpr : String) (isPtr : Bool)
    (objExpr : String) : EmitM Unit := do
  go shape #[] objExpr 0
where
  go (sub : StackAlloc.LoopAccShape) (path : Array Nat) (srcExpr : String) (depth : Nat) : EmitM Unit := do
    match sub with
    | .scalarCtor info =>
      let some k := shape.leafIndex? path | unreachable!
      let fld := sroaFieldExpr accExpr isPtr k
      let numPtrWords := info.size + info.usize
      let payloadSz := ctorScalarSizeExpression info.usize info.ssize
      if info.ssize % 8 != 0 then
        emitLn s!"{fld}.m_data[LEAN_STACK_CTOR_WORDS({numPtrWords}, {info.ssize}) - 1] = 0;"
      emitLn s!"lean_init_stack_ctor(&{fld}.m_header, sizeof({fld}), {info.cidx}, 0);"
      emitLn s!"lean_copy_bytes(&{fld}.m_data[0], (const uint8_t*)({srcExpr}) + sizeof(lean_ctor_object), {payloadSz});"
      emitLn s!"lean_dec_ref({srcExpr});"
    | .boxedScalar ty =>
      let some k := shape.leafIndex? path | unreachable!
      let fld := sroaFieldExpr accExpr isPtr k
      emitLn s!"{fld} = {ty.unboxOpName}({srcExpr});"
      emitLn s!"lean_dec({srcExpr});"
    | .obj =>
      let some k := shape.leafIndex? path | unreachable!
      let fld := sroaFieldExpr accExpr isPtr k
      emitLn s!"{fld} = {srcExpr};"
    | .objCtor _ fields =>
      withEmitBlock do
        let mut childVars : Array String := Array.emptyWithCapacity fields.size
        for i in 0...fields.size do
          let cv := s!"_uc_{depth}_{i}"
          childVars := childVars.push cv
          emitLn s!"lean_object* {cv} = lean_ctor_get({srcExpr}, {i});"
        emitLn s!"if (lean_is_exclusive({srcExpr}))"
        withEmitBlock do
          emitLn s!"lean_del_object({srcExpr});"
        emitLn "else"
        withEmitBlock do
          for cv in childVars do
            emitLn s!"lean_inc({cv});"
          emitLn s!"lean_dec_ref({srcExpr});"
        for h : i in 0...fields.size do
          go fields[i] (path.push i) childVars[i]! (depth + 1)

/-- Emit runtime `pack_alloc` materializing a heap `lean_object*` from SROA struct `accExpr`
    into `dstVar` (used only once at exported wrapper exit). -/
partial def emitPackAlloc (shape : StackAlloc.LoopAccShape) (accExpr : String) (isPtr : Bool)
    (dstVar : String) : EmitM Unit := do
  go shape #[] dstVar 0
where
  go (sub : StackAlloc.LoopAccShape) (path : Array Nat) (target : String) (depth : Nat) : EmitM Unit := do
    match sub with
    | .scalarCtor info =>
      let some k := shape.leafIndex? path | unreachable!
      let fld := sroaFieldExpr accExpr isPtr k
      let payloadSz := ctorScalarSizeExpression info.usize info.ssize
      emitLn s!"{target} = lean_alloc_ctor({info.cidx}, 0, {payloadSz});"
      emitLn s!"lean_copy_bytes((uint8_t*)({target}) + sizeof(lean_ctor_object), &{fld}.m_data[0], {payloadSz});"
    | .boxedScalar ty =>
      let some k := shape.leafIndex? path | unreachable!
      let fld := sroaFieldExpr accExpr isPtr k
      emitLn s!"{target} = {ty.boxOpName}({fld});"
    | .obj =>
      let some k := shape.leafIndex? path | unreachable!
      let fld := sroaFieldExpr accExpr isPtr k
      emitLn s!"{target} = {fld};"
    | .objCtor info fields =>
      withEmitBlock do
        let mut childVars : Array String := Array.emptyWithCapacity fields.size
        for h : i in 0...fields.size do
          let cv := s!"_pk_{depth}_{i}"
          childVars := childVars.push cv
          emitLn s!"lean_object* {cv};"
          go fields[i] (path.push i) cv (depth + 1)
        emitLn s!"{target} = lean_alloc_ctor({info.cidx}, {fields.size}, 0);"
        for h : i in 0...childVars.size do
          emitLn s!"lean_ctor_set({target}, {i}, {childVars[i]});"

/-- Emit freestanding-C99 `pack_alloc` materializing a heap `lean_object*` from an unboxed
    return struct `srcExpr` into `dstVar` (used only in the exported ABI wrapper `<fn>`). -/
partial def emitUnboxPackAlloc (shape : UnboxScalars.UnboxReturnShape) (srcExpr : String)
    (dstVar : String) : EmitM Unit := do
  let _ ← go shape 0 dstVar 0
where
  go (sub : UnboxScalars.UnboxReturnShape) (leafIdx : Nat) (target : String) (depth : Nat) :
      EmitM Nat := do
    match sub with
    | .unitVal =>
      emitLn s!"{target} = lean_box(0);"
      return leafIdx
    | .optionShape inner =>
      emitLn s!"if ({srcExpr}.f{leafIdx} == 0)"
      withEmitBlock do
        emitLn s!"{target} = lean_box(0);"
      emitLn "else"
      withEmitBlock do
        let iv := s!"_uopt_{depth}"
        emitLn s!"lean_object* {iv};"
        let nextIdx ← go inner (leafIdx + 1) iv (depth + 1)
        emitLn s!"{target} = lean_alloc_ctor(1, 1, 0);"
        emitLn s!"lean_ctor_set({target}, 0, {iv});"
        return nextIdx
    | .boxedScalar ty =>
      emitLn s!"{target} = {ty.boxOpName}({srcExpr}.f{leafIdx});"
      return leafIdx + 1
    | .scalarCtor cidx numUsize ssize slots =>
      let payloadSz := ctorScalarSizeExpression numUsize ssize
      emitLn s!"{target} = lean_alloc_ctor({cidx}, 0, {payloadSz});"
      let mut k := leafIdx
      for slot in slots do
        if slot.isUsize then
          emitLn s!"lean_ctor_set_usize({target}, {slot.wordIdx}, {srcExpr}.f{k});"
        else
          let offExpr := offsetExpression slot.wordIdx slot.byteOffset
          emitLn s!"{slot.ty.ssetOpName}({target}, {offExpr}, {srcExpr}.f{k});"
        k := k + 1
      return k
    | .objCtor cidx fields =>
      withEmitBlock do
        let mut k := leafIdx
        let mut childVars : Array String := Array.emptyWithCapacity fields.size
        for h : i in 0...fields.size do
          let cv := s!"_upk_{depth}_{i}"
          childVars := childVars.push cv
          emitLn s!"lean_object* {cv};"
          k ← go fields[i] k cv (depth + 1)
        emitLn s!"{target} = lean_alloc_ctor({cidx}, {fields.size}, 0);"
        for h : i in 0...childVars.size do
          emitLn s!"lean_ctor_set({target}, {i}, {childVars[i]});"
        return k
    | .mixedCtor cidx fields numUsize ssize slots =>
      withEmitBlock do
        let mut k := leafIdx
        let mut childVars : Array String := Array.emptyWithCapacity fields.size
        for h : i in 0...fields.size do
          let cv := s!"_upk_{depth}_{i}"
          childVars := childVars.push cv
          emitLn s!"lean_object* {cv};"
          k ← go fields[i] k cv (depth + 1)
        let payloadSz := ctorScalarSizeExpression numUsize ssize
        emitLn s!"{target} = lean_alloc_ctor({cidx}, {fields.size}, {payloadSz});"
        for h : i in 0...childVars.size do
          emitLn s!"lean_ctor_set({target}, {i}, {childVars[i]});"
        for slot in slots do
          if slot.isUsize then
            emitLn s!"lean_ctor_set_usize({target}, {slot.wordIdx}, {srcExpr}.f{k});"
          else
            let offExpr := offsetExpression slot.wordIdx slot.byteOffset
            emitLn s!"{slot.ty.ssetOpName}({target}, {offExpr}, {srcExpr}.f{k});"
          k := k + 1
        return k

/-- Runtime zero-alloc unpack of an owned `lean_object*` of known `UnboxReturnShape` into
    consecutive fields of `dstExpr` starting at `leafIdx`. -/
partial def emitUnboxUnpackObj (sub : UnboxScalars.UnboxReturnShape) (srcExpr : String)
    (dstExpr : String) (leafIdx : Nat) (owned : Bool) (depth : Nat := 0) : EmitM Nat := do
  match sub with
  | .unitVal => return leafIdx
  | .boxedScalar ty =>
    emitLn s!"{dstExpr}.f{leafIdx} = {ty.unboxOpName}({srcExpr});"
    if owned then
      emitLn s!"lean_dec({srcExpr});"
    return leafIdx + 1
  | .scalarCtor _ _ _ slots =>
    let mut k := leafIdx
    for slot in slots do
      if slot.isUsize then
        emitLn s!"{dstExpr}.f{k} = lean_ctor_get_usize({srcExpr}, {slot.wordIdx});"
      else
        let offExpr := offsetExpression slot.wordIdx slot.byteOffset
        emitLn s!"{dstExpr}.f{k} = {slot.ty.sprojOpName}({srcExpr}, {offExpr});"
      k := k + 1
    if owned then
      emitLn s!"lean_dec({srcExpr});"
    return k
  | .objCtor _ fields =>
    withEmitBlock do
      let mut k := leafIdx
      for h : i in 0...fields.size do
        let cv := s!"_unp_{depth}_{i}"
        emitLn s!"lean_object* {cv} = lean_ctor_get({srcExpr}, {i});"
        k ← emitUnboxUnpackObj fields[i] cv dstExpr k false (depth + 1)
      if owned then
        emitLn s!"lean_dec({srcExpr});"
      return k
  | .mixedCtor _ fields _ _ slots =>
    withEmitBlock do
      let mut k := leafIdx
      for h : i in 0...fields.size do
        let cv := s!"_unp_{depth}_{i}"
        emitLn s!"lean_object* {cv} = lean_ctor_get({srcExpr}, {i});"
        k ← emitUnboxUnpackObj fields[i] cv dstExpr k false (depth + 1)
      for slot in slots do
        if slot.isUsize then
          emitLn s!"{dstExpr}.f{k} = lean_ctor_get_usize({srcExpr}, {slot.wordIdx});"
        else
          let offExpr := offsetExpression slot.wordIdx slot.byteOffset
          emitLn s!"{dstExpr}.f{k} = {slot.ty.sprojOpName}({srcExpr}, {offExpr});"
        k := k + 1
      if owned then
        emitLn s!"lean_dec({srcExpr});"
      return k
  | .optionShape inner =>
    emitLn s!"if (lean_obj_tag({srcExpr}) == 0)"
    withEmitBlock do
      emitLn s!"{dstExpr}.f{leafIdx} = 0;"
      let innerTys := inner.flatten
      for h : i in 0...innerTys.size do
        emitLn s!"{dstExpr}.f{leafIdx + 1 + i} = {innerTys[i].formatLit 0};"
    emitLn "else"
    withEmitBlock do
      emitLn s!"{dstExpr}.f{leafIdx} = 1;"
      let cv := s!"_unp_opt_{depth}"
      emitLn s!"lean_object* {cv} = lean_ctor_get({srcExpr}, 0);"
      let nextIdx ← emitUnboxUnpackObj inner cv dstExpr (leafIdx + 1) false (depth + 1)
      if owned then
        emitLn s!"lean_dec_ref({srcExpr});"
      return nextIdx

def emitAssignUnboxLeaves (dstExpr : String) (vals : Array UnboxScalars.UnboxLeafExpr) : EmitM Unit := do
  let mut k : Nat := 0
  for leaf in vals do
    match leaf with
    | .fvar x =>
      emit s!"{dstExpr}.f{k} = "; emit x; emitLn ";"
      k := k + 1
    | .lit bits ty =>
      emitLn s!"{dstExpr}.f{k} = {ty.formatLit bits};"
      k := k + 1
    | .callLeaf cid leafIdx =>
      match (← read).unboxByCallId[cid]? with
      | some (varName, _) =>
        emitLn s!"{dstExpr}.f{k} = {varName}.f{leafIdx};"
        k := k + 1
      | none => unreachable!
    | .unpackObj x sub =>
      if let some (cv, xSh, baseIdx, _) := (← read).vtPlan.structRefs[x]? then
        if xSh == sub then
          let cvStr ← vtCVarToString cv
          for j in 0...sub.leafCount do
            emitLn s!"{dstExpr}.f{k + j} = {cvStr}.f{baseIdx + j};"
          k := k + sub.leafCount
          continue
      let xStr ← EmitToString.toEmitString x
      k ← emitUnboxUnpackObj sub xStr dstExpr k true 0

def emitLetDecl (decl : LetDecl .impure) : EmitM Unit := do
  let ctx ← read
  if ctx.sroaKnownUnshared.contains decl.fvarId || ctx.sroaElidedBoxes.contains decl.fvarId then
    return ()
  if let some x := Uniqueness.exclusiveGuardTarget? decl then
    -- A stack-held, scalar-replaced, unboxed, value-type, or FixedArray value is no heap cell that another reference can hold.
    unless ctx.stackLocals.contains x || ctx.sroaVarLookup.contains x || ctx.unboxVirtVars.contains x ||
           ctx.vtPlan.virtVars.contains x || ctx.faPlan.arrayVars.contains x || ctx.faPlan.structGetVars.contains x do
      emit x; emit " = "; emitCApp1 "lean_ctor_ensure_exclusive" x; emitLn ";"
    return ()
  if ctx.unboxKnownShared.contains decl.fvarId then
    return ()
  if ctx.unboxCalleePlan?.any (·.elidedLets.contains decl.fvarId) then
    return ()
  if ctx.unboxVirtVars.contains decl.fvarId && !ctx.unboxByCallId.contains decl.fvarId then
    return ()
  if let some (cName, _, leaves) := ctx.vtPlan.ctorInits[decl.fvarId]? then
    emitAssignUnboxLeaves cName leaves
    return ()
  if ctx.vtPlan.virtVars.contains decl.fvarId then
    return ()
  if let some (cVar, leafIdx) := ctx.vtPlan.leafReads[decl.fvarId]? then
    let cStr ← vtCVarToString cVar
    emit decl.binderName; emit " = "; emit cStr; emit ".f"; emit leafIdx; emitLn ";"
    return ()
  if let some init := ctx.faPlan.inits[decl.fvarId]? then
    let loopVar := s!"_fi_{init.arrName}"
    emitLn s!"for (size_t {loopVar} = 0; {loopVar} < {init.len}U; {loopVar}++)"
    withEmitBlock do
      match init.initVal with
      | .scalarVar x =>
        emit s!"{init.arrName}[{loopVar}] = "; emit x; emitLn ";"
      | .scalarLit bits ty =>
        emitLn s!"{init.arrName}[{loopVar}] = {ty.formatLit bits};"
      | .structLeaves vals =>
        emitAssignUnboxLeaves s!"{init.arrName}[{loopVar}]" vals
    return ()
  if let some st := ctx.faPlan.sets[decl.fvarId]? then
    let idxStr ← if st.idxIsU32 then EmitToString.toEmitString st.idxFv
                 else do pure s!"lean_unbox({← EmitToString.toEmitString st.idxFv})"
    match st.val with
    | .scalarVar x =>
      emit s!"{st.arrName}[{idxStr}] = "; emit x; emitLn ";"
    | .scalarLit bits ty =>
      emitLn s!"{st.arrName}[{idxStr}] = {ty.formatLit bits};"
    | .structLeaves vals =>
      emitAssignUnboxLeaves s!"{st.arrName}[{idxStr}]" vals
    return ()
  if let some gt := ctx.faPlan.scalarUnboxReads[decl.fvarId]? then
    let idxStr ← if gt.idxIsU32 then EmitToString.toEmitString gt.idxFv
                 else do pure s!"lean_unbox({← EmitToString.toEmitString gt.idxFv})"
    let inBoundsCond ←
      if gt.idxIsU32 then pure s!"{idxStr} < {gt.len}U"
      else do pure s!"lean_is_scalar({← EmitToString.toEmitString gt.idxFv}) && {idxStr} < {gt.len}U"
    match gt.defaultVal? with
    | none =>
      emit decl.binderName; emitLn s!" = {gt.arrName}[{idxStr}];"
    | some (.scalarVar d) =>
      let dStr ← EmitToString.toEmitString d
      emit decl.binderName; emitLn s!" = ({inBoundsCond} ? {gt.arrName}[{idxStr}] : {dStr});"
    | some (.scalarLit bits ty) =>
      emit decl.binderName; emitLn s!" = ({inBoundsCond} ? {gt.arrName}[{idxStr}] : {ty.formatLit bits});"
    | some (.structLeaves _) => unreachable!
    return ()
  if let some (gName, sh) := ctx.faPlan.structGetVars[decl.fvarId]? then
    let some gt := ctx.faPlan.gets[decl.fvarId]? | unreachable!
    let idxStr ← if gt.idxIsU32 then EmitToString.toEmitString gt.idxFv
                 else do pure s!"lean_unbox({← EmitToString.toEmitString gt.idxFv})"
    match gt.defaultVal? with
    | none =>
      emitLn s!"{sh.structName} {gName} = {gt.arrName}[{idxStr}];"
    | some (.structLeaves vals) =>
      let inBoundsCond ←
        if gt.idxIsU32 then pure s!"{idxStr} < {gt.len}U"
        else do pure s!"lean_is_scalar({← EmitToString.toEmitString gt.idxFv}) && {idxStr} < {gt.len}U"
      emitLn s!"{sh.structName} {gName};"
      emitLn s!"if ({inBoundsCond})"
      withEmitBlock do
        emitLn s!"{gName} = {gt.arrName}[{idxStr}];"
      emitLn "else"
      withEmitBlock do
        emitAssignUnboxLeaves gName vals
    | some _ => unreachable!
    return ()
  if let some (gName, leafIdx) := ctx.faPlan.structLeafReads[decl.fvarId]? then
    emit decl.binderName; emitLn s!" = {gName}.f{leafIdx};"
    return ()
  if ctx.faPlan.arrayVars.contains decl.fvarId || ctx.faPlan.elidedLets.contains decl.fvarId then
    return ()
  if let some (varName, leafIdx) := ctx.unboxLeafReads[decl.fvarId]? then
    emit decl.binderName; emit " = "; emit varName; emit ".f"; emit leafIdx; emitLn ";"
    return ()
  match decl.value with
  | .ctor info args => emitCtor info args
  | .reset n fvarId => emitReset n fvarId
  | .reuse fvarId info update args => emitReuse fvarId info update args
  | .oproj i fvarId => emitOproj i fvarId
  | .uproj i fvarId => emitUproj i fvarId
  | .sproj n offset fvarId => emitSproj n offset fvarId
  | .fap fn args => emitFap fn args
  | .pap fn args => emitPap fn args
  | .fvar fvarId args => emitAp fvarId args
  | .box ty fvarId => emitBox ty fvarId
  | .unbox fvarId => emitUnbox fvarId
  | .isShared fvarId => emitIsShared fvarId
  | .lit v => emitLit v
  | .erased => emitErased
where
  emitAllocCtor (info : CtorInfo) : EmitM Unit :=
    emitCApp3 "lean_alloc_ctor" info.cidx info.size (ctorScalarSizeExpression info.usize info.ssize)

  emitCtorSetArgs (targetId : FVarId) (args : Array (Arg .impure)) : EmitM Unit := do
    for h : i in 0...args.size do
      let arg := args[i]
      emitCApp3 "lean_ctor_set" targetId i arg; emitLn ";"

  emitCtor (info : CtorInfo) (args : Array (Arg .impure)) : EmitM Unit := do
    let ctx ← read
    if let some (accExpr, isPtr, shape, path) := ctx.sroaVarLookup[decl.fvarId]? then
      match shape.subShape? path with
      | some (.scalarCtor ci) =>
        let some k := shape.leafIndex? path | unreachable!
        let fld := sroaFieldExpr accExpr isPtr k
        let numPtrWords := ci.size + ci.usize
        if ci.ssize % 8 != 0 then
          emitLn s!"{fld}.m_data[LEAN_STACK_CTOR_WORDS({numPtrWords}, {ci.ssize}) - 1] = 0;"
        emitLn s!"lean_init_stack_ctor(&{fld}.m_header, sizeof({fld}), {ci.cidx}, 0);"
        return ()
      | some (.objCtor _ fields) =>
        for h : i in 0...args.size do
          let childPath := path.push i
          match fields[i]! with
          | .boxedScalar _ =>
            let some k := shape.leafIndex? childPath | unreachable!
            let fld := sroaFieldExpr accExpr isPtr k
            match args[i] with
            | .fvar yv =>
              if let some val := ctx.sroaElidedBoxes[yv]? then
                emit fld; emit " = "; emit val; emitLn ";"
              else
                emit fld; emit " = "; emit yv; emitLn ";"
            | .erased => unreachable!
          | .obj =>
            let some k := shape.leafIndex? childPath | unreachable!
            let fld := sroaFieldExpr accExpr isPtr k
            emit fld; emit " = "; emit args[i]; emitLn ";"
          | .scalarCtor _ | .objCtor .. => pure ()
        return ()
      | _ => pure ()
    if info.size == 0 && info.usize == 0 && info.ssize == 0 then do
      withEmitAssignment do emitCApp1 "lean_box" info.cidx
    else if let some sl := ctx.stackLocals[decl.fvarId]? then do
      let sname ← stackStorageName sl.binderName
      let numPtrWords := info.size + info.usize
      if info.ssize % 8 != 0 then
        emitLn s!"{sname}.m_data[LEAN_STACK_CTOR_WORDS({numPtrWords}, {info.ssize}) - 1] = 0;"
      withEmitAssignment do
        emit s!"lean_init_stack_ctor(&{sname}.m_header, sizeof({sname}), {info.cidx}, {info.size})"
      emitCtorSetArgs decl.fvarId args
    else do
      withEmitAssignment do emitAllocCtor info
      emitCtorSetArgs decl.fvarId args

  emitReset (n : Nat) (fvarId : FVarId) : EmitM Unit := do
    if (← read).canElideUniqueChecks && (← read).uniqueResetTokens.contains decl.fvarId then
      for i in 0...n do
        emitCApp2 "lean_ctor_release" fvarId i; emitLn ";"
      withEmitAssignment do emit fvarId
    else
      emit "if("; emitCApp1 "lean_is_exclusive" fvarId; emit ")"
      withEmitBlock do
        for i in 0...n do
          emitCApp2 "lean_ctor_release" fvarId i; emitLn ";"
        withEmitAssignment do emit fvarId
      emit "else"
      withEmitBlock do
        emitCApp1 "lean_dec_ref" fvarId; emitLn ";"
        withEmitAssignment do emit "lean_box(0)"

  emitReuse (fvarId : FVarId) (info : CtorInfo) (update : Bool) (args : Array (Arg .impure)) :
      EmitM Unit := do
    if (← read).canElideUniqueChecks && (← read).uniqueResetTokens.contains fvarId then
      withEmitAssignment do emit fvarId
      if update then
        emitCApp2 "lean_ctor_set_tag" decl.fvarId info.cidx; emitLn ";"
      emitCtorSetArgs decl.fvarId args
    else
      emit "if("; emitCApp1 "lean_is_scalar" fvarId; emit ")"
      withEmitBlock do
        withEmitAssignment do emitAllocCtor info
      emit "else"
      withEmitBlock do
        withEmitAssignment do emit fvarId
        if update then
          emitCApp2 "lean_ctor_set_tag" decl.fvarId info.cidx; emitLn ";"
      emitCtorSetArgs decl.fvarId args

  emitOproj (i : Nat) (fvarId : FVarId) : EmitM Unit := do
    if let some (accExpr, isPtr, shape, path) := (← read).sroaVarLookup[fvarId]? then
      if shape.subShape? path matches some (.objCtor _ _) then
        let childPath := path.push i
        match shape.subShape? childPath with
        | some (.boxedScalar _) | some .obj =>
          let some k := shape.leafIndex? childPath | unreachable!
          withEmitAssignment do emit (sroaFieldExpr accExpr isPtr k)
        | some (.objCtor ..) | some (.scalarCtor _) => return ()
        | none => unreachable!
        return ()
    withEmitAssignment do
      emitCApp2 "lean_ctor_get" fvarId i

  emitUproj (i : Nat) (fvarId : FVarId) : EmitM Unit := do
    withEmitAssignment do
      emitCApp2 "lean_ctor_get_usize" fvarId i

  emitSproj (n : Nat) (offset : Nat) (fvarId : FVarId) : EmitM Unit := do
    withEmitAssignment do
      emitCApp2 decl.type.sprojOpName fvarId (offsetExpression n offset)

  emitLeanFunReference (ty : Expr) (f : Name) : EmitM Unit := do
    let env ← getEnv
    if isSimpleGroundDecl env f then
      emit s!"((lean_object*)({← toCName f}))"
    else if isClosedTermName env f then
      let cname ← toCName f
      let cnameRef := s!"&{cname}"
      let tokenRef := s!"&{toOnceTokenName cname}"
      let initName ← toCInitName f
      emitCApp3 ty.closedTermReadOpName cnameRef tokenRef initName
    else
      emitCName f

  emitPrepareUnboxCallArgs (sig : Signature .impure) (usig? : Option UnboxScalars.UnboxSig)
      (args : Array (Arg .impure)) : EmitM (Array String) := do
    let ctx ← read
    let dTag ← EmitToString.toEmitString decl.binderName
    let mut out : Array String := #[]
    let mut tmpIdx : Nat := 0
    for h : i in 0...args.size do
      let p := sig.params[i]!
      if p.type.isVoid then continue
      let a := args[i]
      match usig?.bind (fun s => s.paramShapes[i]?.join) with
      | some pSh =>
        match a with
        | .fvar fv =>
          if let some (cv, xSh, baseIdx, isRoot) := ctx.vtPlan.structRefs[fv]? then
            if isRoot && xSh == pSh && baseIdx == 0 then
              out := out.push (← vtCVarToString cv)
              continue
            else if xSh == pSh then
              let cvStr ← vtCVarToString cv
              let tn := s!"_ua_{dTag}_{tmpIdx}"
              tmpIdx := tmpIdx + 1
              emitLn s!"{pSh.structName} {tn};"
              for j in 0...pSh.leafCount do
                emitLn s!"{tn}.f{j} = {cvStr}.f{baseIdx + j};"
              out := out.push tn
              continue
          let tn := s!"_ua_{dTag}_{tmpIdx}"
          tmpIdx := tmpIdx + 1
          let aStr ← EmitToString.toEmitString fv
          emitLn s!"{pSh.structName} {tn};"
          let _ ← emitUnboxUnpackObj pSh aStr tn 0 (!p.borrow) 0
          out := out.push tn
        | .erased =>
          let tn := s!"_ua_{dTag}_{tmpIdx}"
          tmpIdx := tmpIdx + 1
          emitLn s!"{pSh.structName} {tn} = \{0};"
          out := out.push tn
      | none =>
        out := out.push (← a.toCString)
    return out

  emitFap (fn : Name) (args : Array (Arg .impure)) : EmitM Unit := do
    let ctx ← read
    let env ← getEnv
    let calleeUsig? := UnboxScalars.getUnboxSig? env fn
    if let some plan := ctx.unboxCalleePlan? then
      if let some fwdCallee := plan.forwardedCalls[decl.fvarId]? then
        let some sig ← getImpureSignature? fwdCallee | unreachable!
        let fUsig? := UnboxScalars.getUnboxSig? env fwdCallee
        if fUsig?.any (·.hasUnboxParams) then
          let cArgs ← emitPrepareUnboxCallArgs sig fUsig? args
          withEmitAssignment do
            emit (← toCName fwdCallee); emit "___unbox("
            for h : i in 0...cArgs.size do
              if i > 0 then emit ", "
              emit cArgs[i]
            emit ")"
        else
          let (_, nonVoidArgs) :=
            sig.params.zip args |>.filter (fun (p, _) => !p.type.isVoid) |>.unzip
          withEmitAssignment do
            emit (← toCName fwdCallee); emit "___unbox("; emitArgs nonVoidArgs; emit ")"
        return ()
    if let some (varName, ucall) := ctx.unboxByCallId[decl.fvarId]? then
      let some sig ← getImpureSignature? ucall.calleeName | unreachable!
      let uUsig? := UnboxScalars.getUnboxSig? env ucall.calleeName
      if uUsig?.any (·.hasUnboxParams) then
        let cArgs ← emitPrepareUnboxCallArgs sig uUsig? args
        emit varName; emit " = "; emit (← toCName ucall.calleeName); emit "___unbox("
        for h : i in 0...cArgs.size do
          if i > 0 then emit ", "
          emit cArgs[i]
        emitLn ");"
      else
        let (_, nonVoidArgs) :=
          sig.params.zip args |>.filter (fun (p, _) => !p.type.isVoid) |>.unzip
        emit varName; emit " = "; emit (← toCName ucall.calleeName); emit "___unbox("
        emitArgs nonVoidArgs; emitLn ");"
      return ()
    if let some usig := calleeUsig? then
      if usig.hasUnboxParams then
        let some sig ← getImpureSignature? fn | unreachable!
        let cArgs ← emitPrepareUnboxCallArgs sig (some usig) args
        match usig.retShape? with
        | none =>
          withEmitAssignment do
            emit (← toCName fn); emit "___unbox("
            for h : i in 0...cArgs.size do
              if i > 0 then emit ", "
              emit cArgs[i]
            emit ")"
        | some retShape =>
          let dTag ← EmitToString.toEmitString decl.binderName
          let tn := s!"_ur_esc_{dTag}"
          emit retShape.structName; emit " "; emit tn; emit " = "; emit (← toCName fn); emit "___unbox("
          for h : i in 0...cArgs.size do
            if i > 0 then emit ", "
            emit cArgs[i]
          emitLn ");"
          let _ ← emitUnboxPackAlloc retShape tn dTag
        return ()
    if let some callee := ctx.sroaRetTailForward[decl.fvarId]? then
      let some sig ← getImpureSignature? callee | unreachable!
      let ps := sig.params
      let sroaFnName := (← toCName callee) ++ "___sroa"
      let mut callArgs : Array String := #[]
      for h : i in 0...args.size do
        if !(ps[i]?.map (·.type.isVoid) |>.getD false) then
          callArgs := callArgs.push (← args[i].toCString)
      callArgs := callArgs.push "_sroa_acc"
      emit sroaFnName; emit "("
      for h : i in 0...callArgs.size do
        if i > 0 then emit ", "
        emit callArgs[i]
      emitLn ");"
      return ()
    if let some (callIdx, _, _) := ctx.retSroaByCallId[decl.fvarId]? then
      let accVar := s!"_sroa_r_{callIdx}"
      let some sig ← getImpureSignature? fn | unreachable!
      let ps := sig.params
      let sroaFnName := (← toCName fn) ++ "___sroa"
      let mut callArgs : Array String := #[]
      for h : i in 0...args.size do
        if !(ps[i]?.map (·.type.isVoid) |>.getD false) then
          callArgs := callArgs.push (← args[i].toCString)
      callArgs := callArgs.push s!"&{accVar}"
      emit sroaFnName; emit "("
      for h : i in 0...callArgs.size do
        if i > 0 then emit ", "
        emit callArgs[i]
      emitLn ");"
      return ()
    if let some (callIdx, _, sc) := ctx.sroaByCallId[decl.fvarId]? then
      let accVar := s!"_sroa_c_{callIdx}"
      if sc.elidedInitNodes.isEmpty then
        let mut initFromGround := false
        if let .fvar iv := sc.initArg then
          if let some (.fap constFn #[]) := ctx.currLetValues[iv]? then
            if let some ground := getSimpleGroundExprWithResolvedRefs (← getEnv) constFn then
              initFromGround ← tryEmitInitSroaFromGround sc.plan.shape accVar false ground
        unless initFromGround do
          emitUnpackConsume sc.plan.shape accVar false (← sc.initArg.toCString)
      let some sig ← getImpureSignature? fn | unreachable!
      let ps := sig.params
      let sroaFnName := (← toCName fn) ++ "___sroa"
      let mut callArgs : Array String := #[]
      for h : i in 0...args.size do
        if i != sc.plan.accIdx && !(ps[i]?.map (·.type.isVoid) |>.getD false) then
          callArgs := callArgs.push (← args[i].toCString)
      callArgs := callArgs.push s!"&{accVar}"
      if sc.plan.returnsAcc then
        emit sroaFnName; emit "("
        for h : i in 0...callArgs.size do
          if i > 0 then emit ", "
          emit callArgs[i]
        emitLn ");"
      else
        withEmitAssignment do
          emit sroaFnName; emit "("
          for h : i in 0...callArgs.size do
            if i > 0 then emit ", "
            emit callArgs[i]
          emit ")"
      return ()
    let some sig ← getImpureSignature? fn | unreachable!
    let ps := sig.params
    match getExternAttrData? (← getEnv) fn |>.bind getCExternEntryFor with
    | some (.standard _ cfn) =>
      withEmitAssignment do
        let cfn :=
          if ctx.canElideUniqueChecks && ctx.uniqueMutSites.contains decl.fvarId then
            (uniqueArrayExternName? cfn).getD cfn
          else
            cfn
        let (_, args) :=
          ps.zip args
            |>.filter (fun (p, _) => !(p.type.isVoid || p.type.isErased))
            |>.unzip
        emit cfn; emit "("
        for h : i in 0...args.size do
          if i > 0 then emit ", "
          emit args[i]
        emit ")"
    | some (.inline _ pat) =>
      let trimmed := pat.trimAscii.toString
      let isStmt := trimmed.contains '\n' || trimmed.contains ';' || trimmed.startsWith "#"
      if isStmt then
        let resName ← EmitToString.toEmitString decl.binderName
        let (expanded, usedRes) := expandExternPatternWithResult pat (← toStringArgs args) (some resName)
        emitLn expanded
        if !usedRes then
          emitLhs decl.binderName
          if decl.type.isScalar then
            emitLn "0;"
          else
            emitLn "lean_box(0);"
      else
        withEmitAssignment do
          emit (expandExternPattern pat (← toStringArgs args))
    | some .opaque | none =>
      withEmitAssignment do
        emitLeanFunReference decl.type fn
        if args.size > 0 then
          let (_, args) :=
            ps.zip args
              |>.filter (fun (p, _) => !p.type.isVoid)
              |>.unzip
          emit "("; emitArgs args; emit ")"
    | _ => throwError s!"failed to emit extern application '{fn}'"

  emitPap (fn : Name) (args : Array (Arg .impure)) : EmitM Unit := do
    let some sig ← getImpureSignature? fn | unreachable!
    let arity := sig.params.size
    withEmitAssignment do
      emitCApp3 "lean_alloc_closure" s!"(void*)({← toCName fn})" arity args.size
    for h : i in 0...args.size do
      let arg := args[i]
      emitCApp3 "lean_closure_set" decl.fvarId i arg; emitLn ";"

  emitAp (fvarId : FVarId) (args : Array (Arg .impure)) : EmitM Unit := do
    assert! !args.isEmpty
    if args.size > closureMaxArgs then
      withEmitBlock do
        emit "lean_object* _aargs[] = {"; emitArgs args; emitLn "};"
        withEmitAssignment do
          emitCApp3 "lean_apply_m" fvarId args.size "_aargs"
    else
      withEmitAssignment do
        emit s!"lean_apply_{args.size}("; emit fvarId; emit ", "; emitArgs args; emit ")"

  emitBox (ty : Expr) (fvarId : FVarId) : EmitM Unit := do
    withEmitAssignment do
      emitCApp1 ty.boxOpName fvarId

  emitUnbox (fvarId : FVarId) : EmitM Unit := do
    if let some (_, _, shape, path) := (← read).sroaVarLookup[fvarId]? then
      if shape.subShape? path matches some (.boxedScalar _) then
        withEmitAssignment do emit fvarId
        return ()
    withEmitAssignment do
      emitCApp1 decl.type.unboxOpName fvarId

  emitIsShared (fvarId : FVarId) : EmitM Unit := do
    withEmitAssignment do
      emit "!"; emitCApp1 "lean_is_exclusive" fvarId

  emitLit (v : LitValue) : EmitM Unit := do
    withEmitAssignment do
      match v with
      | .uint8 v | .uint16 v | .uint32 v => emit v
      | .uint64 v => emit v; emit "ULL"
      | .usize v => emit "((size_t)"; emit v; emit "ULL)"
      | .nat v =>
        if v < UInt32.size then
          emit "lean_unsigned_to_nat("; emit v; emit "u)"
        else if v < UInt64.size then
          emit "lean_uint64_to_nat("; emit v; emit "ULL)"
        else
          emit "lean_cstr_to_nat(\""; emit v; emit "\")"
      | .str v =>
        emitCApp3 "lean_mk_string_unchecked" (quoteString v) v.utf8ByteSize v.length

  emitErased : EmitM Unit := do
    withEmitAssignment do
      emit "lean_box(0)"

  emitLhs (binderName : Name) : EmitM Unit := do
    emit binderName; emit " = "

  @[inline]
  withEmitAssignment {α : Type} (x : EmitM α) : EmitM α := do
    emitLhs decl.binderName
    let ret ← x
    emitLn ";"
    return ret

def emitTailCall (decl : LetDecl .impure) : EmitM Unit := do
  let .fap _ args := decl.value | unreachable!
  let ps ← getCurrParams
  assert! ps.size == args.size
  let skipIdx? := (← read).activeSroaAccIdx?
  let mut filtPs : Array (Param .impure) := #[]
  let mut filtArgs : Array (Arg .impure) := #[]
  for h : i in 0...ps.size do
    if skipIdx? != some i && !ps[i].type.isVoid then
      filtPs := filtPs.push ps[i]
      filtArgs := filtArgs.push args[i]!
  let (ps, args) := (filtPs, filtArgs)
  if overwriteParam ps args then
    withEmitBlock do
      for h : i in 0...ps.size do
        let p := ps[i]
        let arg := args[i]!
        unless paramEqArg p arg do
          emit p.type.toCType; emit " _tmp_"; emit i; emit " = "; emit arg; emitLn ";"

      for h : i in 0...ps.size do
        let p := ps[i]
        let arg := args[i]!
        unless paramEqArg p arg do
          emit p.binderName; emit " = _tmp_"; emit i; emitLn ";"
  else
    for p in ps, arg in args do
      unless paramEqArg p arg do
        emit p.binderName; emit " = "; emit arg; emitLn ";"
  emitLn "goto _start;"
where
  /--
  Given `[p_0, ..., p_{n-1}]`, `[arg_0, ..., arg_{n-1}]`, representing the assignments
  ```
  p_0 := arg_0,
  ...
  p_{n-1} := arg_{n-1}
  ```
  Return true iff we have `(i, j)` where `j > i`, and `arg_j == p_i`.
  That is, we have
  ```
  p_i := arg_i,
  ...
  p_j := p_i, -- p_i was overwritten above
  ```
  -/
  overwriteParam (ps : Array (Param .impure)) (args : Array (Arg .impure)) : Bool := Id.run do
    for h1 : i in 0...ps.size do
      let p := ps[i]
      for h2 : j in (i+1)...args.size do
        if paramEqArg p args[j] then
          return true
    return false

  paramEqArg (p : Param .impure) (arg : Arg .impure) : Bool :=
    match arg with
    | .fvar fvarId => p.fvarId == fvarId
    | .erased => false


mutual

partial def emitSecretCtorWipeExpr (vExpr : String) (cw : SecretCtorWipe) (alreadyReleasedObjs : Bool) :
    EmitM Unit := do
  let info := cw.info
  if alreadyReleasedObjs && info.size > 0 then
    emitCApp3 "lean_wipe_free_ctor" vExpr 0
      (ctorScalarSizeExpression (info.size + info.usize) info.ssize)
    emitLn ";"
  else
    for (slotIdx, childTypeName, leafChildInfo?) in cw.secretChildren do
      match leafChildInfo? with
      | some childInfo =>
        emit "lean_wipe_release_ctor(lean_ctor_get("; emit vExpr; emit ", "; emit slotIdx; emit "), "
        emit childInfo.size; emit ", "
        emit (ctorScalarSizeExpression childInfo.usize childInfo.ssize); emitLn ");"
      | none =>
        let helper ← ensureSecretWipeHelper childTypeName
        emit helper; emit "(lean_ctor_get("; emit vExpr; emit ", "; emit slotIdx; emitLn "));"
      emit "lean_ctor_set("; emit vExpr; emit ", "; emit slotIdx; emitLn ", lean_box(0));"
    emitCApp3 "lean_wipe_free_ctor" vExpr info.size
      (ctorScalarSizeExpression info.usize info.ssize)
    emitLn ";"

partial def emitContainerCtorWipeExpr (vExpr : String) (cw : SecretCtorWipe) : EmitM Unit := do
  for (slotIdx, childTypeName, leafChildInfo?) in cw.secretChildren do
    match leafChildInfo? with
    | some childInfo =>
      emit "lean_wipe_release_ctor(lean_ctor_get("; emit vExpr; emit ", "; emit slotIdx; emit "), "
      emit childInfo.size; emit ", "
      emit (ctorScalarSizeExpression childInfo.usize childInfo.ssize); emitLn ");"
    | none =>
      let helper ← ensureSecretWipeHelper childTypeName
      emit helper; emit "(lean_ctor_get("; emit vExpr; emit ", "; emit slotIdx; emitLn "));"
    emit "lean_ctor_set("; emit vExpr; emit ", "; emit slotIdx; emitLn ", lean_box(0));"

partial def emitSecretWipeExpr (vExpr : String) (wipeInfo : SecretWipeInfo) (alreadyReleasedObjs : Bool) :
    EmitM Unit := do
  match wipeInfo with
  | .single cw =>
    emitSecretCtorWipeExpr vExpr cw alreadyReleasedObjs
  | .multi _ hasScalar refCtors =>
    let emitSwitch : EmitM Unit := do
      emit "switch("; emitCApp1 "lean_obj_tag" vExpr; emitLn ")"
      withEmitBlock do
        for cw in refCtors do
          emit "case "; emit cw.info.cidx; emitLn ":"
          emitSecretCtorWipeExpr vExpr cw alreadyReleasedObjs
          emitLn "break;"
        emitLn "default: break;"
    if hasScalar then
      emit "if (!"; emitCApp1 "lean_is_scalar" vExpr; emitLn ")"
      withEmitBlock emitSwitch
    else
      emitSwitch
  | .container hasScalar refCtors =>
    if alreadyReleasedObjs then
      emitLn s!"lean_del_object({vExpr});"
    else
      let emitBody : EmitM Unit := do
        emitLn s!"if (lean_is_exclusive({vExpr}))"
        withEmitBlock do
          if refCtors.size == 1 then
            let cw := refCtors[0]!
            emitLn s!"if (lean_obj_tag({vExpr}) == {cw.info.cidx})"
            withEmitBlock do
              emitContainerCtorWipeExpr vExpr cw
          else
            emitLn s!"switch(lean_obj_tag({vExpr}))"
            withEmitBlock do
              for cw in refCtors do
                emitLn s!"case {cw.info.cidx}:"
                emitContainerCtorWipeExpr vExpr cw
                emitLn "break;"
              emitLn "default: break;"
          emitLn s!"lean_dec_ref({vExpr});"
        emitLn "else"
        withEmitBlock do
          emitLn s!"lean_dec_ref({vExpr});"
      if hasScalar then
        emitLn s!"if (!lean_is_scalar({vExpr}))"
        withEmitBlock emitBody
      else
        emitBody
  | .array elemTypeName leafElemInfo? =>
    if alreadyReleasedObjs then
      emitLn s!"lean_del_object({vExpr});"
    else
      emitLn s!"if (lean_is_exclusive({vExpr}))"
      withEmitBlock do
        emitLn s!"lean_object** _wa = lean_array_cptr({vExpr});"
        emitLn s!"size_t _wn = lean_array_size({vExpr});"
        emitLn "for (size_t _wi = 0; _wi < _wn; _wi++)"
        withEmitBlock do
          match leafElemInfo? with
          | some childInfo =>
            emitLn s!"lean_wipe_release_ctor(_wa[_wi], {childInfo.size}, {ctorScalarSizeExpression childInfo.usize childInfo.ssize});"
          | none =>
            let helper ← ensureSecretWipeHelper elemTypeName
            emitLn s!"{helper}(_wa[_wi]);"
          emitLn "_wa[_wi] = lean_box(0);"
        emitLn s!"lean_dec_ref({vExpr});"
      emitLn "else"
      withEmitBlock do
        emitLn s!"lean_dec_ref({vExpr});"

partial def ensureSecretWipeHelper (typeName : Name) : EmitM String := do
  if let some existing := (← get).secretWipeHelperNames[typeName]? then
    return existing
  let fnName := typeName.mangle (pre := "_lean_wipe_release_")
  modify fun s => {
    s with
    secretWipeHelperNames := s.secretWipeHelperNames.insert typeName fnName
    secretWipeHelperDecls := s.secretWipeHelperDecls ++ s!"static LEAN_NO_SIMD_ATTR void {fnName}(lean_object*);\n"
  }
  let wipeInfo? ← secretWipeInfoForType? (← getEnv) typeName
  let savedBuf := (← get).buf
  modify fun s => { s with buf := "" }
  emitLn s!"static LEAN_NO_SIMD_ATTR void {fnName}(lean_object* _o)"
  withEmitBlock do
    match wipeInfo? with
    | none =>
      emitLn "lean_dec(_o);"
    | some (.single cw) =>
      emitLn "if (lean_is_exclusive(_o))"
      withEmitBlock do
        emitSecretCtorWipeExpr "_o" cw (alreadyReleasedObjs := false)
      emitLn "else"
      withEmitBlock do
        emitLn "lean_dec_ref(_o);"
    | some (.multi _ hasScalar refCtors) =>
      if hasScalar then
        emitLn "if (lean_is_scalar(_o)) return;"
      emitLn "if (lean_is_exclusive(_o))"
      withEmitBlock do
        emitLn "switch(lean_obj_tag(_o))"
        withEmitBlock do
          for cw in refCtors do
            emit "case "; emit cw.info.cidx; emitLn ":"
            emitSecretCtorWipeExpr "_o" cw (alreadyReleasedObjs := false)
            emitLn "break;"
          emitLn "default: break;"
      emitLn "else"
      withEmitBlock do
        emitLn "lean_dec_ref(_o);"
    | some (.container ..) | some (.array ..) =>
      emitLn "lean_dec(_o);"
  let defCode := (← get).buf
  modify fun s => {
    s with
    buf := savedBuf
    secretWipeHelperDefs := s.secretWipeHelperDefs ++ defCode
  }
  return fnName

end

def codeLeadsDirectlyToReturn : Code .impure → Bool
  | .return _ => true
  | .dec (k := k) .. | .del (k := k) .. => codeLeadsDirectlyToReturn k
  | _ => false

mutual

partial def emitBasicBlock (code : Code .impure) : EmitM Unit := do
  match code with
  | .jp (k := k) .. => emitBasicBlock k
  | .let decl k =>
    if ← isTailCall code then
      emitTailCall decl
    else
      emitLetDecl decl
      emitBasicBlock k
  | .inc fvarId n check persistent k =>
    unless persistent do emitInc fvarId n check
    emitBasicBlock k
  | .dec fvarId n check persistent objs? k =>
    unless persistent do emitDec fvarId n check objs? (nextIsReturn := codeLeadsDirectlyToReturn k)
    emitBasicBlock k
  | .del fvarId k =>
    emitDel fvarId (nextIsReturn := codeLeadsDirectlyToReturn k)
    emitBasicBlock k
  | .setTag fvarId cidx k =>
    emitSetTag fvarId cidx
    emitBasicBlock k
  | .oset fvarId i y k =>
    emitOset fvarId i y
    emitBasicBlock k
  | .uset fvarId i y k =>
    emitUset fvarId i y
    emitBasicBlock k
  | .sset fvarId i offset y ty k =>
    emitSset fvarId i offset y ty
    emitBasicBlock k
  | .cases cs => emitCases cs
  | .return fvarId => emitReturn fvarId
  | .jmp fvarId args => emitJmp fvarId args
  | .unreach .. => emitUnreach
where
  emitInc (fvarId : FVarId) (n : Nat) (check : Bool) : EmitM Unit := do
    let ctx ← read
    if ctx.sroaElidedIncs.contains fvarId || ctx.unboxVirtVars.contains fvarId || ctx.vtPlan.virtVars.contains fvarId || ctx.faPlan.arrayVars.contains fvarId || ctx.faPlan.elidedLets.contains fvarId || ctx.faPlan.structGetVars.contains fvarId then
      return ()
    if let some (accExpr, isPtr, shape, path) := ctx.sroaVarLookup[fvarId]? then
      match shape.subShape? path with
      | some (.boxedScalar _) | some (.scalarCtor _) => return ()
      | some (.objCtor ..) =>
        for leafIdx in shape.objLeafIndicesAt path do
          let fld := sroaFieldExpr accExpr isPtr leafIdx
          if n == 1 then
            emitCApp1 "lean_inc" fld
          else
            emitCApp2 "lean_inc_n" fld n
          emitLn ";"
        return ()
      | some .obj | none => pure ()
    if ctx.stackLocals.contains fvarId then
      return ()
    if n == 1 then
      let incFn := if check then "lean_inc" else "lean_inc_ref"
      emitCApp1 incFn fvarId
    else
      let incFn := if check then "lean_inc_n" else "lean_inc_ref_n"
      emitCApp2 incFn fvarId n
    emitLn ";"

  emitSecretWipe (fvarId : FVarId) (wipeInfo : SecretWipeInfo) (alreadyReleasedObjs : Bool) :
      EmitM Unit := do
    let vExpr ← EmitToString.toEmitString fvarId
    emitSecretWipeExpr vExpr wipeInfo alreadyReleasedObjs

  emitStackSecretReleaseObjs (fvarId : FVarId) (sl : StackLocalInfo) (wipeInfo? : Option SecretWipeInfo) :
      EmitM Unit := do
    let vExpr ← EmitToString.toEmitString fvarId
    let secretKids : Array (Nat × Name × Option CtorInfo) :=
      match wipeInfo? with
      | some (.single cw) => cw.secretChildren
      | some (.multi _ _ refCtors) =>
        (refCtors.find? (·.info.name == sl.ctorInfo.name)).map (·.secretChildren) |>.getD #[]
      | some (.container _ refCtors) =>
        (refCtors.find? (·.info.name == sl.ctorInfo.name)).map (·.secretChildren) |>.getD #[]
      | some (.array ..) | none => #[]
    let mut handledSlots : Array Nat := #[]
    for (slotIdx, childTypeName, leafChildInfo?) in secretKids do
      handledSlots := handledSlots.push slotIdx
      match leafChildInfo? with
      | some childInfo =>
        emit "lean_wipe_release_ctor(lean_ctor_get("; emit vExpr; emit ", "; emit slotIdx; emit "), "
        emit childInfo.size; emit ", "
        emit (ctorScalarSizeExpression childInfo.usize childInfo.ssize); emitLn ");"
      | none =>
        let helper ← ensureSecretWipeHelper childTypeName
        emit helper; emit "(lean_ctor_get("; emit vExpr; emit ", "; emit slotIdx; emitLn "));"
      emit "lean_ctor_set("; emit vExpr; emit ", "; emit slotIdx; emitLn ", lean_box(0));"
    for i in 0...sl.ctorInfo.size do
      unless handledSlots.contains i do
        emit "lean_dec(lean_ctor_get("; emit vExpr; emit ", "; emit i; emitLn "));"

  emitStackSecretZeroizeNow (sl : StackLocalInfo) : EmitM Unit := do
    let info := sl.ctorInfo
    if info.size + info.usize > 0 || info.ssize > 0 then
      let sname ← stackStorageName sl.binderName
      let szExpr := ctorScalarSizeExpression (info.size + info.usize) info.ssize
      emitLn s!"lean_memzero_explicit(&{sname}.m_data[0], {szExpr});"

  emitDec (fvarId : FVarId) (n : Nat) (check : Bool) (objs? : Option Nat)
      (nextIsReturn : Bool := false) : EmitM Unit := do
    -- Anything else is unsupported at the moment
    assert! n == 1
    let ctx ← read
    if ctx.sroaElidedDecs.contains fvarId || ctx.unboxVirtVars.contains fvarId || ctx.vtPlan.virtVars.contains fvarId || ctx.faPlan.arrayVars.contains fvarId || ctx.faPlan.elidedLets.contains fvarId || ctx.faPlan.structGetVars.contains fvarId then
      return ()
    if let some (accExpr, isPtr, shape, path) := ctx.sroaVarLookup[fvarId]? then
      match shape.subShape? path with
      | some (.boxedScalar _) | some (.scalarCtor _) => return ()
      | some (.objCtor ..) =>
        for leafIdx in shape.objLeafIndicesAt path do
          let fld := sroaFieldExpr accExpr isPtr leafIdx
          emitCApp1 "lean_dec" fld; emitLn ";"
        return ()
      | some .obj | none => pure ()
    if let some sl := ctx.stackLocals[fvarId]? then
      let env ← getEnv
      let handled ← match ctx.stackHooks.onStackDrop? with
        | some gen =>
          let ptrExpr ← EmitToString.toEmitString sl.binderName
          let storageExpr ← stackStorageName sl.binderName
          match gen env ctx.currFn sl.ctorInfo ptrExpr storageExpr false with
          | some stmt => emitLn stmt; pure true
          | none => pure false
        | none => pure false
      unless handled do
        if Secret.isSecretCtor env sl.ctorInfo.name || ctx.secretWipeMap.contains fvarId then
          emitStackSecretReleaseObjs fvarId sl ctx.secretWipeMap[fvarId]?
          unless nextIsReturn do
            emitStackSecretZeroizeNow sl
        else
          for i in 0...sl.ctorInfo.size do
            emit "lean_dec(lean_ctor_get("; emit fvarId; emit ", "; emit i; emitLn "));"
    else if let some wipeInfo := ctx.secretWipeMap[fvarId]? then
      emitSecretWipe fvarId wipeInfo (alreadyReleasedObjs := false)
    else
      match objs? with
      | some objs =>
        emitCApp2 "lean_dec_ref_known" fvarId objs
      | none =>
        let decFn := if check then "lean_dec" else "lean_dec_ref"
        emitCApp1 decFn fvarId
      emitLn ";"

  emitDel (fvarId : FVarId) (nextIsReturn : Bool := false) : EmitM Unit := do
    let ctx ← read
    if ctx.unboxVirtVars.contains fvarId || ctx.unboxKnownErased.contains fvarId || ctx.vtPlan.virtVars.contains fvarId || ctx.faPlan.arrayVars.contains fvarId || ctx.faPlan.elidedLets.contains fvarId || ctx.faPlan.structGetVars.contains fvarId then
      return ()
    if let some sl := ctx.stackLocals[fvarId]? then
      let env ← getEnv
      let handled ← match ctx.stackHooks.onStackDrop? with
        | some gen =>
          let ptrExpr ← EmitToString.toEmitString sl.binderName
          let storageExpr ← stackStorageName sl.binderName
          match gen env ctx.currFn sl.ctorInfo ptrExpr storageExpr true with
          | some stmt => emitLn stmt; pure true
          | none => pure false
        | none => pure false
      unless handled do
        if (Secret.isSecretCtor env sl.ctorInfo.name || ctx.secretWipeMap.contains fvarId) && !nextIsReturn then
          emitStackSecretZeroizeNow sl
    else if let some wipeInfo := ctx.secretWipeMap[fvarId]? then
      emitSecretWipe fvarId wipeInfo (alreadyReleasedObjs := true)
    else
      emitCApp1 "lean_del_object" fvarId
      emitLn ";"

  emitSetTag (fvarId : FVarId) (cidx : Nat) : EmitM Unit := do
    emitCApp2 "lean_ctor_set_tag" fvarId cidx
    emitLn ";"

  emitOset (fvarId : FVarId) (i : Nat) (y : Arg .impure) : EmitM Unit := do
    let ctx ← read
    if let some (accExpr, isPtr, shape, path) := ctx.sroaVarLookup[fvarId]? then
      if shape.subShape? path matches some (.objCtor _ _) then
        let childPath := path.push i
        match shape.subShape? childPath with
        | some (.boxedScalar _) =>
          let some k := shape.leafIndex? childPath | unreachable!
          let fld := sroaFieldExpr accExpr isPtr k
          match y with
          | .fvar yv =>
            if let some val := ctx.sroaElidedBoxes[yv]? then
              emit fld; emit " = "; emit val; emitLn ";"
            else
              emit fld; emit " = "; emit yv; emitLn ";"
          | .erased => unreachable!
        | some .obj =>
          let some k := shape.leafIndex? childPath | unreachable!
          let fld := sroaFieldExpr accExpr isPtr k
          emit fld; emit " = "; emit y; emitLn ";"
        | some (.objCtor ..) | some (.scalarCtor _) => return ()
        | none => unreachable!
        return ()
    emitCApp3 "lean_ctor_set" fvarId i y
    emitLn ";"

  emitUset (fvarId : FVarId) (i : Nat) (y : FVarId) : EmitM Unit := do
    if (← read).unboxCalleePlan?.any (·.elidedScalarWrites.contains fvarId) || (← read).vtPlan.elidedScalarWrites.contains fvarId || (← read).faPlan.elidedScalarWrites.contains fvarId then
      return ()
    emitCApp3 "lean_ctor_set_usize" fvarId i y
    emitLn ";"

  emitSset (fvarId : FVarId) (i : Nat) (offset : Nat) (y : FVarId) (ty : Expr) : EmitM Unit := do
    if (← read).unboxCalleePlan?.any (·.elidedScalarWrites.contains fvarId) || (← read).vtPlan.elidedScalarWrites.contains fvarId || (← read).faPlan.elidedScalarWrites.contains fvarId then
      return ()
    emitCApp3 ty.ssetOpName fvarId (offsetExpression i offset) y
    emitLn ";"

  isIf (cs : Cases .impure) : EmitM (Option (Nat × Code .impure × Code .impure)) := do
    if h : cs.alts.size = 2 then
      match cs.alts[0] with
      | .ctorAlt info k => return some (info.cidx, k, cs.alts[1].getCode)
      | _ => return none
    else
      return none

  emitTag (fvarId : FVarId) : EmitM Unit := do
    if let some (varName, tagIdx) := (← read).unboxOptionTags[fvarId]? then
      emit s!"{varName}.f{tagIdx}"
      return ()
    let type ← getType fvarId
    if type.isObj then do
      emitCApp1 "lean_obj_tag" fvarId
    else
      emit fvarId

  emitCases (cs : Cases .impure) : EmitM Unit := do
    if (← read).sroaKnownUnshared.contains cs.discr then
      if let some (falseBr, _) := StackAlloc.splitBoolCases cs then
        emitCode falseBr
        return ()
    if (← read).unboxKnownShared.contains cs.discr then
      if let some (_, trueBr) := StackAlloc.splitBoolCases cs then
        emitCode trueBr
        return ()
    match ← isIf cs with
    | some (tag, t, e) =>
      emit "if ("; emitTag cs.discr; emit " == "; emit tag; emitLn ")";
      emitCode t
      emitLn "else"
      emitCode e
    | none =>
      emit "switch("; emitTag cs.discr; emitLn ")"
      withEmitBlock do
        let alts := ensureHasDefault cs.alts
        -- TODO: consider UB if no default?
        alts.forM fun alt => do
          match alt with
          | .ctorAlt info k =>
            emit "case "; emit info.cidx; emitLn ":"
            emitCode k
          | .default k =>
            emitLn "default: ";
            emitCode k

  emitReturn (fvarId : FVarId) : EmitM Unit := do
    let ctx ← read
    if !ctx.stackLocalOrder.isEmpty then
      let gens := getStackScopeExitGenerators
      let env ← getEnv
      for sl in ctx.stackLocalOrder do
        let storageExpr ← stackStorageName sl.binderName
        let ptrExpr := s!"((lean_object*)&{storageExpr}.m_header)"
        if Secret.isSecretCtor env sl.ctorInfo.name then
          if sl.ctorInfo.size + sl.ctorInfo.usize > 0 || sl.ctorInfo.ssize > 0 then
            let szExpr := ctorScalarSizeExpression (sl.ctorInfo.size + sl.ctorInfo.usize) sl.ctorInfo.ssize
            emitLn s!"lean_memzero_explicit(&{storageExpr}.m_data[0], {szExpr});"
        if let some hook := ctx.stackHooks.onStackScopeExit? then
          if let some stmt := hook env ctx.currFn sl.ctorInfo ptrExpr storageExpr then
            emitLn stmt
        for gen in gens do
          if let some stmt := gen env ctx.currFn sl.ctorInfo ptrExpr storageExpr then
            emitLn stmt
    if ctx.wipeSecretFrame then
      let ty ← getType fvarId
      if ty.isVoid then
        emitLn "LEAN_SECRET_WIPE_FRAME_VOID();"
      else if ty != ImpureType.float && ty != ImpureType.float32 then
        emit "LEAN_SECRET_WIPE_FRAME("; emit fvarId; emitLn ");"
    if ctx.activeSroaReturnsAcc then
      emitLn "return;"
    else if let some plan := ctx.unboxCalleePlan? then
      match plan.retExprs[fvarId]? with
      | some (.structVar x) =>
        emit "return "; emit x; emitLn ";"
      | some (.leaves vals) =>
        withEmitBlock do
          emit plan.shape.structName; emitLn " _ur_ret;"
          emitAssignUnboxLeaves "_ur_ret" vals
          emitLn "return _ur_ret;"
      | none => unreachable!
    else
      emit "return "; emit fvarId; emitLn ";"

  emitJmp (fvarId : FVarId) (args : Array (Arg .impure)) : EmitM Unit := do
    let some jpDecl ← findFunDecl? (pu := .impure) fvarId | unreachable!
    let ps := jpDecl.params
    if args.size != ps.size then
      throwError "invalid jump"
    let ctx ← read
    for arg in args, p in ps do
      if ctx.sroaKnownUnshared.contains p.fvarId || ctx.unboxKnownShared.contains p.fvarId || ctx.faPlan.arrayVars.contains p.fvarId then
        continue
      else if let some plan := ctx.unboxCalleePlan? then
        if plan.unboxedJpParams.contains p.fvarId then
          match arg with
          | .fvar argFv =>
            match plan.retExprs[argFv]? with
            | some (.structVar x) =>
              emit p.binderName; emit " = "; emit x; emitLn ";"
            | some (.leaves vals) =>
              let pStr ← EmitToString.toEmitString p.binderName
              emitAssignUnboxLeaves pStr vals
            | none => unreachable!
          | .erased => unreachable!
          continue
      if let some (_, _, shape, path) := ctx.sroaVarLookup[p.fvarId]? then
        match shape.subShape? path with
        | some (.objCtor ..) | some (.scalarCtor _) => continue
        | _ =>
          emit p.binderName; emit " = "; emit arg; emitLn ";"
      else
        emit p.binderName; emit " = "; emit arg; emitLn ";"
    emit "goto "; emit fvarId; emitLn ";"

  emitUnreach : EmitM Unit := do
    emitLn "lean_internal_panic_unreachable();"

partial def emitJoinPoints (code : Code .impure) : EmitM Unit := do
  match code with
  | .jp decl k =>
    emit decl.binderName; emitLn ":"
    emitCode decl.value
    emitJoinPoints k
  | .let (k := k) .. | .del (k := k) .. | .dec (k := k) .. | .inc (k := k) .. | .setTag (k := k) ..
  | .sset (k := k) .. | .uset (k := k) .. | .oset (k := k) .. => emitJoinPoints k
  | .cases .. | .return .. | .jmp .. | .unreach .. => return ()

partial def emitCode (code : Code .impure) : EmitM Unit := do
  withEmitBlock do
    let declared ← declareVars code
    if declared then emitLn ""
    emitBasicBlock code
    emitJoinPoints code

end

def isInlineScalarExternC (cfn : String) : Bool :=
  if cfn == "lean_ct_barrier_u64" || cfn == "lean_strict_or" || cfn == "lean_strict_and" then
    true
  else if cfn.endsWith "_nat" || cfn.endsWith "_nat_mk" || cfn.endsWith "_int" || cfn.endsWith "_int_sint" then
    false
  else
    cfn.startsWith "lean_uint8_" ||
    cfn.startsWith "lean_uint16_" ||
    cfn.startsWith "lean_uint32_" ||
    cfn.startsWith "lean_uint64_" ||
    cfn.startsWith "lean_usize_" ||
    cfn.startsWith "lean_int8_" ||
    cfn.startsWith "lean_int16_" ||
    cfn.startsWith "lean_int32_" ||
    cfn.startsWith "lean_int64_" ||
    cfn.startsWith "lean_isize_" ||
    cfn.startsWith "lean_bool_to_"

def isPureScalarOrProjLet (env : Environment) (decl : LetDecl .impure) : Bool :=
  match decl.value with
  | .sproj .. | .uproj .. | .oproj .. | .erased | .unbox .. => true
  | .lit (.str _) => false
  | .lit _ => true
  | .fap fn args =>
    if !decl.type.isScalar then
      false
    else if args.isEmpty && !isExtern env fn then
      true
    else
      match getExternAttrData? env fn |>.bind getCExternEntryFor with
      | some (.inline `c _) => true
      | some (.standard _ cfn) => isInlineScalarExternC cfn
      | _ => false
  | _ => false

partial def hoistScalarCtorAllocs (code : Code .impure) : EmitM (Code .impure) := do
  let env ← getEnv
  let rec go (c : Code .impure) (hoisted : Array (CodeDecl .impure))
      (pending : Array (CodeDecl .impure)) (sawProj : Bool) : EmitM (Code .impure) := do
    let flush (rest : Code .impure) : Code .impure :=
      attachCodeDecls hoisted (attachCodeDecls pending rest)
    match c with
    | .jp decl k =>
      let decl ← decl.updateValue (← hoistScalarCtorAllocs decl.value)
      go k hoisted (pending.push (.jp decl)) sawProj
    | .let decl k =>
      if ← isTailCall c then
        return flush c
      else
        match decl.value with
        | .ctor info args =>
          if !decl.isStackLocal && info.size == 0 && (info.usize > 0 || info.ssize > 0) && args.isEmpty && sawProj then
            go k (hoisted.push (.let decl)) pending sawProj
          else
            return flush (c.updateCont! (← go k #[] #[] false))
        | _ =>
          if isPureScalarOrProjLet env decl then
            let isProj := decl.value matches .sproj .. | .uproj ..
            go k hoisted (pending.push (.let decl)) (sawProj || isProj)
          else
            return flush (c.updateCont! (← go k #[] #[] false))
    | .cases cs =>
      let alts ← cs.alts.mapMonoM fun alt => do
        return alt.updateCode (← hoistScalarCtorAllocs alt.getCode)
      return flush (c.updateAlts! alts)
    | .inc (k := k) .. | .dec (k := k) .. | .del (k := k) .. | .setTag (k := k) ..
    | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) .. =>
      return flush (c.updateCont! (← go k #[] #[] false))
    | .return .. | .jmp .. | .unreach .. =>
      return flush c
  go code #[] #[] false

/-- Payload byte count guaranteed wiped by `lean_wipe_free_ctor` before its first `free` call
(on 64-bit targets where `sizeof(void*) == sizeof(size_t) == 8`). Returns `0` when a nested child
wipe-release frees a child before the parent is wiped, matching `lean-bincheck`'s minimum-across-
free-checkpoints semantics. -/
def ctorWipePayloadBytes (cw : SecretCtorWipe) (alreadyReleasedObjs : Bool) : Nat :=
  if !alreadyReleasedObjs && !cw.secretChildren.isEmpty then
    0
  else
    8 * (cw.info.size + cw.info.usize) + cw.info.ssize

def wipeInfoMinBytes (w : SecretWipeInfo) (alreadyReleasedObjs : Bool) : Nat :=
  match w with
  | .single cw => ctorWipePayloadBytes cw alreadyReleasedObjs
  | .multi _ hasScalar refCtors =>
    if hasScalar || refCtors.isEmpty then
      0
    else
      refCtors.foldl (init := ctorWipePayloadBytes refCtors[0]! alreadyReleasedObjs) fun acc cw =>
        Nat.min acc (ctorWipePayloadBytes cw alreadyReleasedObjs)
  | .container .. | .array .. => 0

def minOptNat : Option Nat → Option Nat → Option Nat
  | none, b => b
  | a, none => a
  | some a, some b => some (Nat.min a b)

def isInlineOrAllocLet (env : Environment) (decl : LetDecl .impure) : Bool :=
  if isPureScalarOrProjLet env decl then
    true
  else
    match decl.value with
    | .ctor .. | .reuse .. | .box .. | .isShared .. => true
    | _ => false

/-- Compute the minimum guaranteed wiped payload bytes across all reachable `free`/`ret`
checkpoints for owned `@*` secret object parameters in `trackedObjParams`. -/
partial def computeExpectWipeBytes (env : Environment) (currFn : Name)
    (code : Code .impure) (wipeMap : Std.HashMap FVarId SecretWipeInfo)
    (stackLocals : Std.HashMap FVarId StackLocalInfo)
    (trackedObjParams : FVarIdSet) : Nat :=
  if trackedObjParams.isEmpty then
    0
  else
    (go code {} {} {} 0 none).getD 0
where
  go (c : Code .impure) (jps : Std.HashMap FVarId (Code .impure)) (visitedJps : FVarIdSet)
      (wipedVars : FVarIdSet) (wiped : Nat) (minCp : Option Nat) : Option Nat :=
    match c with
    | .jp jd k =>
      go k (jps.insert jd.fvarId jd.value) visitedJps wipedVars wiped minCp
    | .jmp j _ =>
      if visitedJps.contains j then
        minOptNat minCp (some wiped)
      else if let some body := jps[j]? then
        go body jps (visitedJps.insert j) wipedVars wiped minCp
      else
        minOptNat minCp (some 0)
    | .let ld k =>
      let isSelfTail := match k with
        | .return y =>
          match ld.value with
          | .fap fn _ => y == ld.fvarId && fn == currFn
          | _ => false
        | _ => false
      if isSelfTail then
        minOptNat minCp (some wiped)
      else if isInlineOrAllocLet env ld then
        go k jps visitedJps wipedVars wiped minCp
      else
        -- Non-allocator external calls clear `wipedObjBytes` in `lean-bincheck`'s `stepCallAbs`.
        go k jps visitedJps {} 0 minCp
    | .dec x _ _ persistent _ k =>
      if persistent then
        go k jps visitedJps wipedVars wiped minCp
      else if let some sl := stackLocals[x]? then
        if sl.ctorInfo.size == 0 then
          go k jps visitedJps wipedVars wiped minCp
        else
          go k jps visitedJps {} 0 minCp
      else if trackedObjParams.contains x then
        match wipeMap[x]? with
        | some wi =>
          let b := if wipedVars.contains x then 0 else wipeInfoMinBytes wi (alreadyReleasedObjs := false)
          let wiped' := wiped + b
          let cp := if b > 0 then wiped' else wiped
          go k jps visitedJps (wipedVars.insert x) wiped' (minOptNat minCp (some cp))
        | none =>
          go k jps visitedJps {} 0 minCp
      else
        go k jps visitedJps {} 0 minCp
    | .del x k =>
      if stackLocals.contains x then
        go k jps visitedJps wipedVars wiped minCp
      else if trackedObjParams.contains x then
        match wipeMap[x]? with
        | some wi =>
          let b := if wipedVars.contains x then 0 else wipeInfoMinBytes wi (alreadyReleasedObjs := true)
          let wiped' := wiped + b
          go k jps visitedJps (wipedVars.insert x) wiped' (minOptNat minCp (some wiped'))
        | none =>
          go k jps visitedJps wipedVars wiped (minOptNat minCp (some wiped))
      else
        -- `lean_del_object` calls `lean_free_object`, which is a wipe checkpoint.
        go k jps visitedJps wipedVars wiped (minOptNat minCp (some wiped))
    | .inc (k := k) .. | .setTag (k := k) ..
    | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) .. =>
      go k jps visitedJps wipedVars wiped minCp
    | .cases cs =>
      cs.alts.foldl (init := none) fun acc alt =>
        minOptNat acc (go alt.getCode jps visitedJps wipedVars wiped minCp)
    | .return _ =>
      minOptNat minCp (some wiped)
    | .unreach _ =>
      none

/-- Payload bytes of a 64-bit `.stackLocal` constructor allocation (`sizeof(void*) == 8`). -/
def secretStackPayloadBytes64 (info : CtorInfo) : Nat :=
  8 * (info.size + info.usize) + info.ssize

/-- True iff `ty` is guaranteed to be represented at runtime as a heap-allocated object pointer
    (NEVER a tagged scalar such as `Nat`, `Int`, `Option`, `Except`, `Bool`, `Unit`, or any
    multi-constructor inductive). -/
def isGuaranteedHeapPtrType (env : Environment) (ty : Expr) (fuel : Nat := 8) : CoreM Bool := do
  match fuel with
  | 0 => return false
  | fuel' + 1 =>
    let ty := ty.consumeMData
    let .const n _ := ty.getAppFn.consumeMData | return false
    if Secret.isSecretTypeOrBuf env n && !Secret.isSecretType env n then
      return true
    let some (.inductInfo iv) := env.find? n | return false
    match iv.ctors with
    | [ctorName] =>
      if let some triv ← hasTrivialStructure? n then
        let some (.ctorInfo cv) := env.find? triv.ctorName | return false
        let args := ty.getAppArgs
        let mut cur := cv.type
        for pIdx in 0...triv.numParams do
          let .forallE _ _ body _ := cur | return false
          cur := body.instantiate1 (args.getD pIdx erasedExpr)
        for _ in 0...triv.fieldIdx do
          let .forallE _ _ body _ := cur | return false
          cur := body.instantiate1 erasedExpr
        let .forallE _ fieldTy _ _ := cur | return false
        return ← isGuaranteedHeapPtrType env fieldTy fuel'
      if let some layout ← (try some <$> getCtorLayout ctorName catch _ => pure none) then
        return layout.ctorInfo.isRef &&
          (layout.ctorInfo.size > 0 || layout.ctorInfo.usize > 0 || layout.ctorInfo.ssize > 0)
      return false
    | _ => return false

/-- Number of leading 64-bit object-pointer fields (`lean_ctor_object.m_objs[]`) in a single-ctor
    `@[secret]` struct/inductive type (e.g., `SecretLadder` has 19 object-pointer fields, while
    pure-scalar `SecretFe` has 0). Only returns `> 0` when EVERY `m_objs` field is a guaranteed
    heap-pointer-only type (never a tagged scalar like `Nat`/`Int`/`Option`/multi-ctor inductive),
    so `sail-audit` never treats tagged-scalar bits as a public pointer. -/
def secretObjPtrFieldCount (env : Environment) (monoType? : Option Expr) : CoreM Nat := do
  let some mt := monoType? | return 0
  let mt := mt.consumeMData
  let .const n _ := mt.getAppFn.consumeMData | return 0
  let some resolved ← resolveSecretInductive? env n | return 0
  let some (.inductInfo iv) := env.find? resolved | return 0
  match iv.ctors with
  | [ctorName] =>
    if let some layout ← (try some <$> getCtorLayout ctorName catch _ => pure none) then
      if layout.ctorInfo.isRef && layout.ctorInfo.size > 0 then
        let typeArgs := if resolved == n then mt.getAppArgs else #[]
        for objIdx in 0...layout.ctorInfo.size do
          let some fieldTy ← oprojMonoTypeForCtor? env ctorName typeArgs objIdx | return 0
          unless ← isGuaranteedHeapPtrType env fieldTy do
            return 0
        return layout.ctorInfo.size
    return 0
  | _ => return 0

/-- Build `.secret.json` symbol specs for a `@[secret]` declaration using x86-64 System V ABI
register mapping (`arg0..arg5` for integer/pointer parameters, `xmm0..xmm7` for float parameters). -/
def buildSecretManifestSpecs (decl : Decl .impure) (baseName : String)
    (scrubBytes? : Option Nat) (wipeMap : Std.HashMap FVarId SecretWipeInfo)
    (code : Code .impure) : CompilerM (Array SecretSymbolSpec) := do
  let env ← getEnv
  let paramPub? : Option (Array Bool) ← do
    if let some sig ← Secret.getSecretSig? decl.name then
      pure (some sig.paramPub)
    else
      pure (Secret.getSecretHelperParamPub? env decl.name)
  let monoParams? := (← getMonoDecl? decl.name).map (·.params)
  let mut secretRegs : Array String := #[]
  let mut pubRegs : Array String := #[]
  let mut objShapes : Array SecretObjShape := #[]
  let mut trackedObjParams : FVarIdSet := {}
  let mut gpIdx : Nat := 0
  let mut fpIdx : Nat := 0
  for h : i in 0...decl.params.size do
    let p := decl.params[i]
    if p.type.isVoid then
      continue
    let reg? : Option String ← do
      if p.type == ImpureType.float || p.type == ImpureType.float32 then
        let r := if fpIdx < 8 then some s!"xmm{fpIdx}" else none
        fpIdx := fpIdx + 1
        pure r
      else
        -- x86-64 System V ABI passes GP/pointer arguments 0..5 in rdi, rsi, rdx, rcx, r8, r9 (`arg0..arg5`).
        let r := if gpIdx < 6 then some s!"arg{gpIdx}" else none
        gpIdx := gpIdx + 1
        pure r
    let some reg := reg? | continue
    let monoTy? := (monoParams?.bind (·[i]?)).map (·.type)
    let isSecretHeapObj :=
      wipeMap.contains p.fvarId ||
      monoTy?.any fun mt =>
        match mt.consumeMData.getAppFn.consumeMData with
        | .const n _ => Secret.isSecretTypeOrBuf env n
        | _ => false
    let isPub := p.type.isErased || (paramPub?.bind (·[i]?)).getD false
    if isSecretHeapObj && p.type.isPossibleRef then
      let ptrFields ← secretObjPtrFieldCount env monoTy?
      objShapes := objShapes.push { reg, ptrFields }
      if !p.borrow && wipeMap.contains p.fvarId then
        trackedObjParams := trackedObjParams.insert p.fvarId
    else if isPub then
      pubRegs := pubRegs.push reg
    else if p.type.isPossibleRef then
      let ptrFields ← secretObjPtrFieldCount env monoTy?
      objShapes := objShapes.push { reg, ptrFields }
      if !p.borrow && wipeMap.contains p.fvarId then
        trackedObjParams := trackedObjParams.insert p.fvarId
    else
      secretRegs := secretRegs.push reg
  let stackLocalOrder := collectStackLocals code
  let stackLocals := stackLocalOrder.foldl (init := ({} : Std.HashMap FVarId StackLocalInfo))
    fun acc sl => acc.insert sl.fvarId sl
  let expectWipeBytes := computeExpectWipeBytes env decl.name code wipeMap stackLocals trackedObjParams
  let expectStackWipeBytes := stackLocalOrder.foldl (init := 0) fun acc sl =>
    if Secret.isSecretCtor env sl.ctorInfo.name then
      acc + secretStackPayloadBytes64 sl.ctorInfo
    else
      acc
  let retIsObjPtr ← do
    if decl.type.isPossibleRef && !decl.type.isErased then
      let monoRetTy? ← match ← getMonoDecl? decl.name with
        | some md => pure (some (monoResultForArity md.type md.params.size))
        | none    => pure ((monoTypeExt.find? env decl.name).map (·.getForallBody))
      match monoRetTy? with
      | some rty => isGuaranteedHeapPtrType env rty
      | none     => pure false
    else
      pure false
  if scrubBytes?.isSome then
    return #[
      { symbol := baseName ++ "___secret_body", secretRegs, pubRegs, objShapes, expectWipeBytes, expectStackWipeBytes, retIsObjPtr },
      { symbol := baseName, secretRegs, pubRegs, objShapes, expectWipeBytes := 0, expectStackWipeBytes := 0, retIsObjPtr }
    ]
  else
    return #[{ symbol := baseName, secretRegs, pubRegs, objShapes, expectWipeBytes, expectStackWipeBytes, retIsObjPtr }]

/--
Checks whether a call target `fn` is permitted inside a `@[zero_alloc]` declaration:
1. compile-time static ground constants (`isSimpleGroundDecl`),
2. any `@[zero_alloc]` declaration (including its compiler-made `_redArg`/`_impl`/`_scalar`/
   `_at_<owner>.spec_` helpers and `@[zero_alloc]` user `@[extern]`/`opaque` declarations), or
3. audited non-allocating primitives in `Lean.zeroAllocPrimitiveAllowlist`.

Lazily initialized closed terms (`isClosedTermName` / `lean_obj_once`) are NOT permitted.
-/
def isZeroAllocCalleeAllowed (env : Environment) (fn : Name) : Bool :=
  isSimpleGroundDecl env fn ||
  (zeroAllocOwner? env fn).isSome ||
  isZeroAllocAllowedPrimitive env fn

/--
Structural, transitive, deny-by-default audit for `@[zero_alloc]` over the lowered `Code .impure`
together with the active emission plans (`stackLocals`, `sroa*`, `unbox*`, `vtPlan`, `faPlan`).
Replaces the former C text scan.
-/
partial def auditZeroAllocIR (decl : Decl .impure) (cFnName : String) (code : Code .impure) : EmitM Unit := do
  let env ← getEnv
  let some owner := zeroAllocOwner? env decl.name | return ()
  if isBoxedName decl.name || isSimpleGroundDecl env decl.name || isClosedTermName env decl.name then
    return ()
  let ctx ← read
  let checkBoxIsTagged (ty : Expr) : Bool :=
    ty != ImpureType.usize && ty != ImpureType.uint32 && ty != ImpureType.uint64 &&
    ty != ImpureType.float && ty != ImpureType.float32
  let isLetElided (ld : LetDecl .impure) : Bool :=
    ctx.sroaKnownUnshared.contains ld.fvarId ||
    ctx.sroaElidedBoxes.contains ld.fvarId ||
    ctx.sroaVarLookup.contains ld.fvarId ||
    ctx.unboxKnownShared.contains ld.fvarId ||
    ctx.unboxCalleePlan?.any (·.elidedLets.contains ld.fvarId) ||
    ctx.unboxVirtVars.contains ld.fvarId ||
    ctx.unboxLeafReads.contains ld.fvarId ||
    ctx.unboxKnownErased.contains ld.fvarId ||
    ctx.unboxOptionTags.contains ld.fvarId ||
    ctx.vtPlan.ctorInits.contains ld.fvarId ||
    ctx.vtPlan.virtVars.contains ld.fvarId ||
    ctx.vtPlan.leafReads.contains ld.fvarId ||
    ctx.faPlan.inits.contains ld.fvarId ||
    ctx.faPlan.sets.contains ld.fvarId ||
    ctx.faPlan.gets.contains ld.fvarId ||
    ctx.faPlan.scalarUnboxReads.contains ld.fvarId ||
    ctx.faPlan.structGetVars.contains ld.fvarId ||
    ctx.faPlan.structLeafReads.contains ld.fvarId ||
    ctx.faPlan.arrayVars.contains ld.fvarId ||
    ctx.faPlan.elidedLets.contains ld.fvarId
  let isCallElided (ld : LetDecl .impure) : Bool :=
    ctx.sroaByCallId.contains ld.fvarId ||
    ctx.retSroaByCallId.contains ld.fvarId ||
    ctx.unboxByCallId.contains ld.fvarId
  let rec walk (c : Code .impure) (vs : Array String) : Array String :=
    if vs.size >= 8 then vs
    else match c with
    | .let ld k =>
      let vs :=
        if let some x := Uniqueness.exclusiveGuardTarget? ld then
          if ctx.stackLocals.contains x || ctx.sroaVarLookup.contains x || ctx.unboxVirtVars.contains x ||
             ctx.vtPlan.virtVars.contains x || ctx.faPlan.arrayVars.contains x || ctx.faPlan.structGetVars.contains x then
            vs
          else
            vs.push s!"un-elided `lean_ctor_ensure_exclusive` guard on `{x.name}`"
        else if isCallElided ld then
          match ld.value with
          | .fap fn _ =>
            if !isZeroAllocCalleeAllowed env fn then
              vs.push s!"calls non-`@[zero_alloc]` function `{fn}`"
            else vs
          | _ => vs
        else if isLetElided ld then
          vs
        else
          match ld.value with
          | .ctor info _ =>
            if info.isScalar || ctx.stackLocals.contains ld.fvarId then vs
            else vs.push s!"heap constructor allocation `{info.name}` (`size={info.size}`, `usize={info.usize}`, `ssize={info.ssize}`)"
          | .reuse resetFv info _ _ =>
            if ctx.stackLocals.contains ld.fvarId ||
               (ctx.canElideUniqueChecks && ctx.uniqueResetTokens.contains resetFv) then vs
            else vs.push s!"`reuse` allocation for `{info.name}` (fallback path allocates)"
          | .box bty _ =>
            if checkBoxIsTagged bty then vs
            else vs.push s!"heap-boxed scalar `{bty.boxOpName}`"
          | .pap fn _ =>
            vs.push s!"closure allocation (`pap {fn}`)"
          | .fvar _ _ =>
            vs.push s!"indirect closure application (`lean_apply_*`)"
          | .fap fn _ =>
            if !isZeroAllocCalleeAllowed env fn then
              vs.push s!"calls non-`@[zero_alloc]` function `{fn}`"
            else
              let isForwarded :=
                fn == decl.name ||
                ctx.unboxCalleePlan?.any (·.forwardedCalls.contains ld.fvarId)
              let callsPackingWrapper :=
                !isForwarded &&
                ((UnboxScalars.getUnboxReturnShape? env fn).isSome ||
                 (UnboxScalars.getUnboxSig? env fn).any (·.retShape?.isSome) ||
                 (ctx.localLoopPlans[fn]?.any (·.2.returnsAcc)) ||
                 ctx.localRetPlans.contains fn)
              if callsPackingWrapper then
                vs.push s!"calls heap-packing wrapper of `{fn}` (return value is not consumed unboxed)"
              else vs
          | .lit (.nat n) =>
            if n >= (1 <<< 63) then vs.push s!"big `Nat` literal allocation (`{n}`)" else vs
          | .lit (.str _) =>
            vs.push "string literal allocation"
          | .oproj .. | .uproj .. | .sproj .. | .unbox .. | .reset .. | .isShared .. | .lit _ | .erased => vs
      walk k vs
    | .jp jd k =>
      walk k (walk jd.value vs)
    | .cases cs =>
      cs.alts.foldl (init := vs) fun acc alt => walk alt.getCode acc
    | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k =>
      walk k vs
    | .jmp .. | .return .. | .unreach .. => vs
  let violations := walk code #[]
  if !violations.isEmpty then
    let details := String.intercalate "\n  " violations.toList
    throwError m!"@[zero_alloc] violation in `{cFnName}` (owned by `{owner}`):\n  {details}"

def emitDecl (decl : Decl .impure) : EmitM Unit := do
  let env ← getEnv
  if hasZeroAllocAttribute env decl.name then
    if let some impl := getImplementedBy? env decl.name then
      if !hasZeroAllocAttribute env impl then
        throwError m!"@[zero_alloc] violation on `{decl.name}`: `@[implemented_by {impl}]` target `{impl}` is not tagged `@[zero_alloc]`"
  if hasInitAttr env decl.name || isSimpleGroundDecl env decl.name then
    return ()
  match decl.value with
  | .extern .. =>
    if ((← read).emitManifest || (← read).emitIfNonEmpty) &&
       !Secret.isBuiltinSecretFn decl.name &&
       isSecretFnForManifest env decl.name && !decl.params.isEmpty then
      if let some externName := getExternNameFor env `c decl.name then
        let dummyCode : Code .impure := .unreach decl.type
        let wipeMap ← collectSecretWipeMap decl dummyCode
        let specs ← buildSecretManifestSpecs decl externName none wipeMap dummyCode
        modify fun s => { s with secretManifestSymbols := s.secretManifestSymbols ++ specs }
    return ()
  | .code code =>
    let baseName ← toCName decl.name
    let ps := decl.params
    let isSecret := isSecretFnForCodegen env decl.name
    let scrubBytes? :=
      if !ps.isEmpty && !isBoxedName decl.name then
        Secret.getSecretScrubBytes? env decl.name
      else
        none
    let wipeMap ← collectSecretWipeMap decl code
    if ((← read).emitManifest || (← read).emitIfNonEmpty) && isSecretFnForManifest env decl.name && !ps.isEmpty then
      let specs ← buildSecretManifestSpecs decl baseName scrubBytes? wipeMap code
      modify fun s => { s with secretManifestSymbols := s.secretManifestSymbols ++ specs }
    let psNoVoid := paramsWithoutVoid ps
    let emitParamList : EmitM Unit := do
      emit "("
      if psNoVoid.size > closureMaxArgs && isBoxedName decl.name then
        emit "lean_object** _args"
      else
        psNoVoid.size.forM fun i _ => do
          if i > 0 then emit ", "
          let p := psNoVoid[i]
          emit p.type.toCType; emit " "; emit p.binderName
      emit ")"
    let opts ← getOptions
    let canElideUniqueChecks :=
      !isBoxedName decl.name &&
      Uniqueness.mayElideExclusive env decl.name &&
      !Uniqueness.isFailedDecl env decl.name
    let (uniqueMutSites, uniqueResetTokens) ←
      if canElideUniqueChecks then collectUniqueElisionSites decl code else pure ({}, {})
    let currLetValues := collectLetValuesMap code
    let doFrameWipe := (isSecret || scrubBytes?.isSome) && !ps.isEmpty
    if doFrameWipe then
      modify fun s => { s with usedSecretFrameWipe := true }

    let packCallerUnbox (ucalls : Array UnboxScalars.CallerUnboxCall) :
        Array (String × String) ×
        Std.HashMap FVarId (String × UnboxScalars.CallerUnboxCall) ×
        FVarIdSet ×
        Std.HashMap FVarId (String × Nat) ×
        FVarIdSet ×
        FVarIdSet ×
        Std.HashMap FVarId (String × Nat) := Id.run do
      let mut decls : Array (String × String) := #[]
      let mut byCallId : Std.HashMap FVarId (String × UnboxScalars.CallerUnboxCall) := {}
      let mut virtVars : FVarIdSet := {}
      let mut leafReads : Std.HashMap FVarId (String × Nat) := {}
      let mut knownShared : FVarIdSet := {}
      let mut knownErased : FVarIdSet := {}
      let mut optionTags : Std.HashMap FVarId (String × Nat) := {}
      for h : i in 0...ucalls.size do
        let uc := ucalls[i]
        let varName := s!"_ur_{i}"
        decls := decls.push (uc.shape.structName, varName)
        byCallId := byCallId.insert uc.callLetId (varName, uc)
        for fv in uc.virtVars do
          virtVars := virtVars.insert fv
        for (fv, leafIdx) in uc.leafReads do
          leafReads := leafReads.insert fv (varName, leafIdx)
        for fv in uc.knownShared do
          knownShared := knownShared.insert fv
        for fv in uc.knownErased do
          knownErased := knownErased.insert fv
        for (fv, tagIdx) in uc.optionTagLeaves do
          optionTags := optionTags.insert fv (varName, tagIdx)
      return (decls, byCallId, virtVars, leafReads, knownShared, knownErased, optionTags)

    let computeCallerUnbox (skipIds : FVarIdSet) :
        Array (String × String) ×
        Std.HashMap FVarId (String × UnboxScalars.CallerUnboxCall) ×
        FVarIdSet ×
        Std.HashMap FVarId (String × Nat) ×
        FVarIdSet ×
        FVarIdSet ×
        Std.HashMap FVarId (String × Nat) :=
      if !compiler.unboxScalars.get opts || isSecret || scrubBytes?.isSome || isBoxedName decl.name then
        (#[], {}, {}, {}, {}, {}, {})
      else
        packCallerUnbox (UnboxScalars.analyzeCallerUnboxCalls env decl skipIds)

    if let some (sroaStructName, plan) := (← read).localLoopPlans[decl.name]? then
      let sroaFnName := baseName ++ "___sroa"
      let sroaRetCType := if plan.returnsAcc then "void" else decl.type.toCType
      let mut stackLocalOrder := collectStackLocals code
      let mut stackLocals := stackLocalOrder.foldl (init := ({} : Std.HashMap FVarId StackLocalInfo))
        fun acc sl => acc.insert sl.fvarId sl
      let mut sroaVarLookup : Std.HashMap FVarId (String × Bool × StackAlloc.LoopAccShape × Array Nat) := {}
      for (fv, path) in plan.varPaths do
        sroaVarLookup := sroaVarLookup.insert fv ("_sroa_acc", true, plan.shape, path)
      let mut sroaElidedBoxes := plan.unboxedBoxes
      let sroaKnownUnshared := plan.knownUnshared.union plan.knownUnsharedParams
      let mut sroaByCallId : Std.HashMap FVarId (Nat × String × StackAlloc.CallerSroaCall) := {}
      let mut callerSroaDecls : Array (String × String) := #[]
      if !isSecret && scrubBytes?.isNone then
        -- Promote per-iteration non-escaping ctors inside the flat `goto _start;` loop frame.
        let extraLoopStack ← StackAlloc.collectTailLoopStackLocalCtors decl
        if !extraLoopStack.isEmpty then
          let bNames := collectBinderNamesMap code
          for (fv, info) in extraLoopStack do
            if !stackLocals.contains fv && !sroaVarLookup.contains fv && !sroaElidedBoxes.contains fv then
              let bn := bNames.getD fv `stack_loop
              let sl : StackLocalInfo := { fvarId := fv, binderName := bn, ctorInfo := info }
              stackLocals := stackLocals.insert fv sl
              stackLocalOrder := stackLocalOrder.push sl
        -- Also lower non-overlapping calls to inner `___sroa` loops inside this `___sroa` body.
        let ctxRead ← read
        let planOnlyMap : Std.HashMap Name StackAlloc.LoopAccPlan :=
          ctxRead.localLoopPlans.fold (init := {}) fun acc k (_, p) => acc.insert k p
        let rawCallerCalls ← StackAlloc.analyzeCallerSroaCalls planOnlyMap decl
        let mut activeCallerCalls : Array StackAlloc.CallerSroaCall := #[]
        for sc in rawCallerCalls do
          let mut overlaps := sroaVarLookup.contains sc.callLetId || sroaElidedBoxes.contains sc.callLetId
          for (fv, _) in sc.elidedInitNodes do
            if sroaVarLookup.contains fv || sroaElidedBoxes.contains fv || stackLocals.contains fv then
              overlaps := true
          for (bx, _) in sc.elidedInitBoxes do
            if sroaVarLookup.contains bx || sroaElidedBoxes.contains bx then
              overlaps := true
          for (fv, _) in sc.resPaths do
            if sroaVarLookup.contains fv || sroaElidedBoxes.contains fv then
              overlaps := true
          if !overlaps then
            if let some (structName, _) := ctxRead.localLoopPlans[sc.calleeName]? then
              let idx := activeCallerCalls.size
              let varName := s!"_sroa_c_{idx}"
              activeCallerCalls := activeCallerCalls.push sc
              callerSroaDecls := callerSroaDecls.push (structName, varName)
              sroaByCallId := sroaByCallId.insert sc.callLetId (idx, structName, sc)
              for (fv, path) in sc.elidedInitNodes do
                sroaVarLookup := sroaVarLookup.insert fv (varName, false, sc.plan.shape, path)
              for (bx, val) in sc.elidedInitBoxes do
                sroaElidedBoxes := sroaElidedBoxes.insert bx val
              for (fv, path) in sc.resPaths do
                sroaVarLookup := sroaVarLookup.insert fv (varName, false, sc.plan.shape, path)
        if !activeCallerCalls.isEmpty then
          let existingIds := stackLocals.fold (init := ({} : FVarIdSet)) fun acc k _ => acc.insert k
          let extraRo ← StackAlloc.collectReadOnlyLoopBorrowCtors activeCallerCalls existingIds decl
          if !extraRo.isEmpty then
            let bNames := collectBinderNamesMap code
            for (fv, info) in extraRo do
              if !sroaVarLookup.contains fv && !sroaElidedBoxes.contains fv then
                let bn := bNames.getD fv `stack_ro
                let sl : StackLocalInfo := { fvarId := fv, binderName := bn, ctorInfo := info }
                stackLocals := stackLocals.insert fv sl
                stackLocalOrder := stackLocalOrder.push sl
      let mut sroaSkipIds : FVarIdSet := {}
      for (fv, _) in sroaVarLookup do sroaSkipIds := sroaSkipIds.insert fv
      for (fv, _) in sroaElidedBoxes do sroaSkipIds := sroaSkipIds.insert fv
      for (fv, _) in sroaByCallId do sroaSkipIds := sroaSkipIds.insert fv
      let (callerUnboxDecls, unboxByCallId, unboxVirtVars, unboxLeafReads, unboxKnownShared, unboxKnownErased, unboxOptionTags) :=
        computeCallerUnbox sroaSkipIds
      -- 1. Emit `static <ret> <baseName>___sroa(..., <sroaStructName>* _sroa_acc)`
      emit "static "; emit sroaRetCType; emit " "; emit sroaFnName; emit "("
      let mut emittedParam := false
      for h : i in 0...ps.size do
        if i != plan.accIdx && !ps[i].type.isVoid then
          if emittedParam then emit ", "
          emit ps[i].type.toCType; emit " "; emit ps[i].binderName
          emittedParam := true
      if emittedParam then emit ", "
      emit sroaStructName; emit "* _sroa_acc)"
      withEmitBlock do
        for (structName, varName) in callerSroaDecls do
          emitLn s!"{structName} {varName};"
        for (structName, varName) in callerUnboxDecls do
          emitLn s!"{structName} {varName};"
        for sl in stackLocalOrder do
          let sname ← stackStorageName sl.binderName
          let numPtrWords := sl.ctorInfo.size + sl.ctorInfo.usize
          emitLn s!"LEAN_STACK_CTOR({sname}, {numPtrWords}, {sl.ctorInfo.ssize});"
        emitLn "_start:"
        withReader (fun ctx => {
          ctx with
            currFn := decl.name
            currParams := ps
            secretWipeMap := wipeMap
            stackLocals
            stackLocalOrder
            wipeSecretFrame := false
            canElideUniqueChecks
            uniqueMutSites
            uniqueResetTokens
            sroaVarLookup
            sroaElidedBoxes
            sroaKnownUnshared
            sroaElidedIncs := plan.elidedIncs
            sroaElidedDecs := plan.elidedDecs
            sroaByCallId
            currLetValues
            activeSroaAccIdx? := some plan.accIdx
            activeSroaReturnsAcc := plan.returnsAcc
            unboxCalleePlan? := none
            unboxByCallId
            unboxVirtVars
            unboxLeafReads
            unboxKnownShared
            unboxKnownErased
            unboxOptionTags
        }) do
          auditZeroAllocIR decl sroaFnName code
          emitCode code
      -- 2. Emit exported ABI wrapper `LEAN_EXPORT <ret> <baseName>(...)`
      emit "LEAN_EXPORT "; emit decl.type.toCType; emit " "; emit baseName
      emitParamList
      withEmitBlock do
        emitLn s!"{sroaStructName} _sroa_acc;"
        let accParamName ← EmitToString.toEmitString ps[plan.accIdx]!.binderName
        emitUnpackConsume plan.shape "_sroa_acc" false accParamName
        if !plan.returnsAcc then
          emit decl.type.toCType; emit " _sroa_ret = "
        emit sroaFnName; emit "("
        let mut emittedArg := false
        for h : i in 0...ps.size do
          if i != plan.accIdx && !ps[i].type.isVoid then
            if emittedArg then emit ", "
            emit ps[i].binderName
            emittedArg := true
        if emittedArg then emit ", "
        emitLn "&_sroa_acc);"
        if plan.returnsAcc then
          emitLn "lean_object* _sroa_res;"
          emitPackAlloc plan.shape "_sroa_acc" false "_sroa_res"
          emitLn "return _sroa_res;"
        else
          emitLn "return _sroa_ret;"
      return ()

    if !isSecret && scrubBytes?.isNone && !isBoxedName decl.name then
      let usig? := UnboxScalars.getUnboxSig? env decl.name <|>
        (UnboxScalars.getUnboxReturnShape? env decl.name).map fun s => { retShape? := some s }
      let emitParamListWithShapes (pShapes : Array (Option UnboxScalars.UnboxReturnShape)) : EmitM Unit := do
        emit "("
        let mut emitted := false
        for h : i in 0...ps.size do
          let p := ps[i]
          if !p.type.isVoid then
            if emitted then emit ", "
            let pCTy := match pShapes[i]?.join with
              | some pSh => pSh.structName
              | none => p.type.toCType
            emit pCTy; emit " "; emit p.binderName
            emitted := true
        emit ")"
      let emitCallWrapperArgsWithUnpack (pShapes : Array (Option UnboxScalars.UnboxReturnShape)) : EmitM (Array String) := do
        let mut out : Array String := #[]
        for h : i in 0...ps.size do
          let p := ps[i]
          if !p.type.isVoid then
            match pShapes[i]?.join with
            | some pSh =>
              let pStr ← EmitToString.toEmitString p.binderName
              let tn := s!"_up_{i}"
              emitLn s!"{pSh.structName} {tn};"
              let _ ← emitUnboxUnpackObj pSh pStr tn 0 (!p.borrow) 0
              out := out.push tn
            | none =>
              out := out.push (← EmitToString.toEmitString p.binderName)
        return out
      if let some usig := usig? then
        if let some shape := usig.retShape? then
          let mut stackLocalOrder := collectStackLocals code
          let mut stackLocals := stackLocalOrder.foldl (init := ({} : Std.HashMap FVarId StackLocalInfo))
            fun acc sl => acc.insert sl.fvarId sl
          let mut sroaVarLookup : Std.HashMap FVarId (String × Bool × StackAlloc.LoopAccShape × Array Nat) := {}
          let mut sroaElidedBoxes : Std.HashMap FVarId FVarId := {}
          let mut sroaKnownUnshared : FVarIdSet := {}
          let mut sroaElidedIncs : FVarIdSet := {}
          let mut sroaElidedDecs : FVarIdSet := {}
          let mut sroaByCallId : Std.HashMap FVarId (Nat × String × StackAlloc.CallerSroaCall) := {}
          let mut retSroaByCallId : Std.HashMap FVarId (Nat × String × StackAlloc.CallerReturnSroaCall) := {}
          let mut callerSroaDecls : Array (String × String) := #[]
          let ctxRead ← read
          let planOnlyMap : Std.HashMap Name StackAlloc.LoopAccPlan :=
            ctxRead.localLoopPlans.fold (init := {}) fun acc k (_, p) => acc.insert k p
          let callerCalls ← StackAlloc.analyzeCallerSroaCalls planOnlyMap decl
          for h : idx in 0...callerCalls.size do
            let sc := callerCalls[idx]
            if let some (sName, _) := ctxRead.localLoopPlans[sc.calleeName]? then
              let varName := s!"_sroa_c_{idx}"
              callerSroaDecls := callerSroaDecls.push (sName, varName)
              sroaByCallId := sroaByCallId.insert sc.callLetId (idx, sName, sc)
              for (fv, path) in sc.elidedInitNodes do
                sroaVarLookup := sroaVarLookup.insert fv (varName, false, sc.plan.shape, path)
              for (bx, val) in sc.elidedInitBoxes do
                sroaElidedBoxes := sroaElidedBoxes.insert bx val
              for (fv, path) in sc.resPaths do
                sroaVarLookup := sroaVarLookup.insert fv (varName, false, sc.plan.shape, path)
          let retPlanMap : Std.HashMap Name StackAlloc.ReturnSroaPlan :=
            ctxRead.localRetPlans.fold (init := {}) fun acc k (_, p) => acc.insert k p
          let rawRetCalls ← StackAlloc.analyzeCallerReturnSroaCalls retPlanMap {} decl
          for rc in rawRetCalls do
            let mut overlaps := sroaVarLookup.contains rc.callLetId || sroaElidedBoxes.contains rc.callLetId || sroaByCallId.contains rc.callLetId
            for (fv, _) in rc.resPaths do
              if sroaVarLookup.contains fv || sroaElidedBoxes.contains fv then
                overlaps := true
            if !overlaps then
              if let some (sName, _) := ctxRead.localRetPlans[rc.calleeName]? then
                let idx := callerSroaDecls.size
                let varName := s!"_sroa_r_{idx}"
                callerSroaDecls := callerSroaDecls.push (sName, varName)
                retSroaByCallId := retSroaByCallId.insert rc.callLetId (idx, sName, rc)
                for (fv, path) in rc.resPaths do
                  sroaVarLookup := sroaVarLookup.insert fv (varName, false, rc.plan.shape, path)
          let mut sroaSkipIds : FVarIdSet := {}
          for (fv, _) in sroaVarLookup do sroaSkipIds := sroaSkipIds.insert fv
          for (fv, _) in sroaByCallId do sroaSkipIds := sroaSkipIds.insert fv
          for (fv, _) in retSroaByCallId do sroaSkipIds := sroaSkipIds.insert fv
          let uplan? :=
            match UnboxScalars.buildCalleePlan env decl shape sroaSkipIds with
            | some p => some (p, sroaSkipIds, false)
            | none =>
              (UnboxScalars.buildCalleePlan env decl shape {}).map (·, {}, true)
          if let some (uplan, effSkipIds, clearedSroa) := uplan? then
            if clearedSroa then
              sroaVarLookup := {}
              sroaElidedBoxes := {}
              sroaByCallId := {}
              retSroaByCallId := {}
              callerSroaDecls := #[]
            let vtPlan := UnboxScalars.analyzeValueTypeLowering env decl usig.paramShapes effSkipIds
            let faPlan := analyzeFixedArrays env (← read).localDecls decl
            for sh in vtPlan.usedShapes do
              emitUnboxStructTypedef sh
            for sh in faPlan.usedShapes do
              emitUnboxStructTypedef sh
            let unboxFnName := baseName ++ "___unbox"
            let structName := shape.structName
            let (callerUnboxDecls, unboxByCallId, unboxVirtVars, unboxLeafReads, unboxKnownShared, unboxKnownErased, unboxOptionTags) :=
              packCallerUnbox uplan.callerCalls
            if StackAlloc.hasStrictSelfTailCallsOnly decl.name decl.params.size code then
              let extraLoopStack ← StackAlloc.collectTailLoopStackLocalCtors decl
              if !extraLoopStack.isEmpty then
                let bNames := collectBinderNamesMap code
                for (fv, info) in extraLoopStack do
                  if !stackLocals.contains fv && !sroaVarLookup.contains fv && !sroaElidedBoxes.contains fv && !uplan.elidedLets.contains fv && !unboxVirtVars.contains fv && !vtPlan.virtVars.contains fv && !faPlan.arrayVars.contains fv then
                    let bn := bNames.getD fv `stack_loop
                    let sl : StackLocalInfo := { fvarId := fv, binderName := bn, ctorInfo := info }
                    stackLocals := stackLocals.insert fv sl
                    stackLocalOrder := stackLocalOrder.push sl
            -- 1. Emit `LEAN_EXPORT <structName> <baseName>___unbox(...)`
            emit "LEAN_EXPORT "; emit structName; emit " "; emit unboxFnName
            emitParamListWithShapes usig.paramShapes
            withEmitBlock do
              for (sName, varName) in callerSroaDecls do
                emitLn s!"{sName} {varName};"
              for (sName, varName) in callerUnboxDecls do
                emitLn s!"{sName} {varName};"
              for (sName, varName) in vtPlan.locals do
                emitLn s!"{sName} {varName};"
              for (elemCTy, arrName, arrLen) in faPlan.decls do
                emitLn s!"{elemCTy} {arrName}[{arrLen}];"
              for sl in stackLocalOrder do
                let sname ← stackStorageName sl.binderName
                let numPtrWords := sl.ctorInfo.size + sl.ctorInfo.usize
                emitLn s!"LEAN_STACK_CTOR({sname}, {numPtrWords}, {sl.ctorInfo.ssize});"
              emitLn "_start:"
              withReader (fun ctx => {
                ctx with
                  currFn := decl.name
                  currParams := ps
                  secretWipeMap := wipeMap
                  stackLocals
                  stackLocalOrder
                  wipeSecretFrame := false
                  canElideUniqueChecks
                  uniqueMutSites
                  uniqueResetTokens
                  sroaVarLookup
                  sroaElidedBoxes
                  sroaKnownUnshared
                  sroaElidedIncs
                  sroaElidedDecs
                  sroaByCallId
                  retSroaByCallId
                  currLetValues
                  activeSroaAccIdx? := none
                  activeSroaReturnsAcc := false
                  unboxCalleePlan? := some uplan
                  unboxByCallId
                  unboxVirtVars
                  unboxLeafReads
                  unboxKnownShared
                  unboxKnownErased
                  unboxOptionTags
                  vtPlan
                  faPlan
              }) do
                auditZeroAllocIR decl unboxFnName code
                emitCode code
            -- 2. Emit thin exported ABI wrapper `LEAN_EXPORT lean_object* <baseName>(...)`
            emit "LEAN_EXPORT "; emit decl.type.toCType; emit " "; emit baseName
            emitParamList
            withEmitBlock do
              let wArgs ← emitCallWrapperArgsWithUnpack usig.paramShapes
              emit structName; emit " _ur_res = "; emit unboxFnName; emit "("
              for h : i in 0...wArgs.size do
                if i > 0 then emit ", "
                emit wArgs[i]
              emitLn ");"
              emitLn "lean_object* _res;"
              emitUnboxPackAlloc shape "_ur_res" "_res"
              emitLn "return _res;"
            return ()
        else if usig.hasUnboxParams then
          let vtPlan := UnboxScalars.analyzeValueTypeLowering env decl usig.paramShapes
          let faPlan := analyzeFixedArrays env (← read).localDecls decl
          for sh in vtPlan.usedShapes do
            emitUnboxStructTypedef sh
          for sh in faPlan.usedShapes do
            emitUnboxStructTypedef sh
          let unboxFnName := baseName ++ "___unbox"
          let (callerUnboxDecls, unboxByCallId, unboxVirtVars, unboxLeafReads, unboxKnownShared, unboxKnownErased, unboxOptionTags) :=
            computeCallerUnbox {}
          let mut stackLocalOrder := collectStackLocals code
          let mut stackLocals := stackLocalOrder.foldl (init := ({} : Std.HashMap FVarId StackLocalInfo))
            fun acc sl => acc.insert sl.fvarId sl
          -- 1. Emit `LEAN_EXPORT <retCType> <baseName>___unbox(<unboxed params>)`
          emit "LEAN_EXPORT "; emit decl.type.toCType; emit " "; emit unboxFnName
          emitParamListWithShapes usig.paramShapes
          withEmitBlock do
            for (sName, varName) in callerUnboxDecls do
              emitLn s!"{sName} {varName};"
            for (sName, varName) in vtPlan.locals do
              emitLn s!"{sName} {varName};"
            for (elemCTy, arrName, arrLen) in faPlan.decls do
              emitLn s!"{elemCTy} {arrName}[{arrLen}];"
            for sl in stackLocalOrder do
              let sname ← stackStorageName sl.binderName
              let numPtrWords := sl.ctorInfo.size + sl.ctorInfo.usize
              emitLn s!"LEAN_STACK_CTOR({sname}, {numPtrWords}, {sl.ctorInfo.ssize});"
            emitLn "_start:"
            withReader (fun ctx => {
              ctx with
                currFn := decl.name
                currParams := ps
                secretWipeMap := wipeMap
                stackLocals
                stackLocalOrder
                wipeSecretFrame := false
                canElideUniqueChecks
                uniqueMutSites
                uniqueResetTokens
                currLetValues
                activeSroaAccIdx? := none
                activeSroaReturnsAcc := false
                unboxCalleePlan? := none
                unboxByCallId
                unboxVirtVars
                unboxLeafReads
                unboxKnownShared
                unboxKnownErased
                unboxOptionTags
                vtPlan
                faPlan
            }) do
              auditZeroAllocIR decl unboxFnName code
              emitCode code
          -- 2. Emit thin exported ABI wrapper `LEAN_EXPORT <retCType> <baseName>(...)`
          emit "LEAN_EXPORT "; emit decl.type.toCType; emit " "; emit baseName
          emitParamList
          withEmitBlock do
            let wArgs ← emitCallWrapperArgsWithUnpack usig.paramShapes
            emit decl.type.toCType; emit " _res = "; emit unboxFnName; emit "("
            for h : i in 0...wArgs.size do
              if i > 0 then emit ", "
              emit wArgs[i]
            emitLn ");"
            emitLn "return _res;"
          return ()

    if let some (sroaStructName, rplan) := (← read).localRetPlans[decl.name]? then
      let sroaFnName := baseName ++ "___sroa"
      let mut stackLocalOrder := collectStackLocals code
      let mut stackLocals := stackLocalOrder.foldl (init := ({} : Std.HashMap FVarId StackLocalInfo))
        fun acc sl => acc.insert sl.fvarId sl
      let mut sroaVarLookup : Std.HashMap FVarId (String × Bool × StackAlloc.LoopAccShape × Array Nat) := {}
      for (fv, path) in rplan.elidedNodes do
        sroaVarLookup := sroaVarLookup.insert fv ("_sroa_acc", true, rplan.shape, path)
      let mut sroaElidedBoxes := rplan.elidedBoxes
      let mut retSroaByCallId : Std.HashMap FVarId (Nat × String × StackAlloc.CallerReturnSroaCall) := {}
      let mut callerSroaDecls : Array (String × String) := #[]
      if !isSecret && scrubBytes?.isNone then
        -- Promote per-iteration non-escaping ctors (including 0-obj scalar ctors across non-looping `jp`s)
        -- inside the flat `goto _start;` loop frame.
        if StackAlloc.hasStrictSelfTailCallsOnly decl.name decl.params.size code then
          let extraLoopStack ← StackAlloc.collectTailLoopStackLocalCtors decl
          if !extraLoopStack.isEmpty then
            let bNames := collectBinderNamesMap code
            for (fv, info) in extraLoopStack do
              if !stackLocals.contains fv && !sroaVarLookup.contains fv && !sroaElidedBoxes.contains fv then
                let bn := bNames.getD fv `stack_loop
                let sl : StackLocalInfo := { fvarId := fv, binderName := bn, ctorInfo := info }
                stackLocals := stackLocals.insert fv sl
                stackLocalOrder := stackLocalOrder.push sl
        let ctxRead ← read
        let retPlanMap : Std.HashMap Name StackAlloc.ReturnSroaPlan :=
          ctxRead.localRetPlans.fold (init := {}) fun acc k (_, p) => acc.insert k p
        let skipIds := rplan.tailForwardCalls.fold (init := ({} : FVarIdSet)) fun acc k _ => acc.insert k
        let rawRetCalls ← StackAlloc.analyzeCallerReturnSroaCalls retPlanMap skipIds decl
        for rc in rawRetCalls do
          let mut overlaps := sroaVarLookup.contains rc.callLetId || sroaElidedBoxes.contains rc.callLetId
          for (fv, _) in rc.resPaths do
            if sroaVarLookup.contains fv || sroaElidedBoxes.contains fv then
              overlaps := true
          if !overlaps then
            if let some (structName, _) := ctxRead.localRetPlans[rc.calleeName]? then
              let idx := callerSroaDecls.size
              let varName := s!"_sroa_r_{idx}"
              callerSroaDecls := callerSroaDecls.push (structName, varName)
              retSroaByCallId := retSroaByCallId.insert rc.callLetId (idx, structName, rc)
              for (fv, path) in rc.resPaths do
                sroaVarLookup := sroaVarLookup.insert fv (varName, false, rc.plan.shape, path)
      let mut retUnboxSkipIds : FVarIdSet := {}
      for (fv, _) in sroaVarLookup do retUnboxSkipIds := retUnboxSkipIds.insert fv
      for (fv, _) in sroaElidedBoxes do retUnboxSkipIds := retUnboxSkipIds.insert fv
      for (fv, _) in retSroaByCallId do retUnboxSkipIds := retUnboxSkipIds.insert fv
      for (fv, _) in rplan.tailForwardCalls do retUnboxSkipIds := retUnboxSkipIds.insert fv
      let (callerUnboxDecls, unboxByCallId, unboxVirtVars, unboxLeafReads, unboxKnownShared, unboxKnownErased, unboxOptionTags) :=
        computeCallerUnbox retUnboxSkipIds
      -- 1. Emit `static void <baseName>___sroa(..., <sroaStructName>* _sroa_acc)`
      emit "static void "; emit sroaFnName; emit "("
      let mut emittedParam := false
      for h : i in 0...ps.size do
        if !ps[i].type.isVoid then
          if emittedParam then emit ", "
          emit ps[i].type.toCType; emit " "; emit ps[i].binderName
          emittedParam := true
      if emittedParam then emit ", "
      emit sroaStructName; emit "* _sroa_acc)"
      withEmitBlock do
        for (structName, varName) in callerSroaDecls do
          emitLn s!"{structName} {varName};"
        for (structName, varName) in callerUnboxDecls do
          emitLn s!"{structName} {varName};"
        for sl in stackLocalOrder do
          let sname ← stackStorageName sl.binderName
          let numPtrWords := sl.ctorInfo.size + sl.ctorInfo.usize
          emitLn s!"LEAN_STACK_CTOR({sname}, {numPtrWords}, {sl.ctorInfo.ssize});"
        emitLn "_start:"
        withReader (fun ctx => {
          ctx with
            currFn := decl.name
            currParams := ps
            secretWipeMap := wipeMap
            stackLocals
            stackLocalOrder
            wipeSecretFrame := false
            canElideUniqueChecks
            uniqueMutSites
            uniqueResetTokens
            sroaVarLookup
            sroaElidedBoxes
            retSroaByCallId
            sroaRetTailForward := rplan.tailForwardCalls
            currLetValues
            activeSroaAccIdx? := none
            activeSroaReturnsAcc := true
            unboxByCallId
            unboxVirtVars
            unboxLeafReads
            unboxKnownShared
            unboxKnownErased
            unboxOptionTags
        }) do
          auditZeroAllocIR decl sroaFnName code
          emitCode code
      -- 2. Emit exported ABI wrapper `LEAN_EXPORT lean_object* <baseName>(...)`
      emit "LEAN_EXPORT "; emit decl.type.toCType; emit " "; emit baseName
      emitParamList
      withEmitBlock do
        emitLn s!"{sroaStructName} _sroa_acc;"
        emit sroaFnName; emit "("
        let mut emittedArg := false
        for h : i in 0...ps.size do
          if !ps[i].type.isVoid then
            if emittedArg then emit ", "
            emit ps[i].binderName
            emittedArg := true
        if emittedArg then emit ", "
        emitLn "&_sroa_acc);"
        emitLn "lean_object* _sroa_res;"
        emitPackAlloc rplan.shape "_sroa_acc" false "_sroa_res"
        emitLn "return _sroa_res;"
      return ()

    let emitBody (auditName : String) (emitHeader : EmitM Unit) : EmitM Unit := do
      let code ← if isSecret || scrubBytes?.isSome then hoistScalarCtorAllocs code else pure code
      let mut stackLocalOrder := collectStackLocals code
      let mut stackLocals := stackLocalOrder.foldl (init := ({} : Std.HashMap FVarId StackLocalInfo))
        fun acc sl => acc.insert sl.fvarId sl
      let mut sroaVarLookup : Std.HashMap FVarId (String × Bool × StackAlloc.LoopAccShape × Array Nat) := {}
      let mut sroaElidedBoxes : Std.HashMap FVarId FVarId := {}
      let mut sroaKnownUnshared : FVarIdSet := {}
      let mut sroaElidedIncs : FVarIdSet := {}
      let mut sroaElidedDecs : FVarIdSet := {}
      let mut sroaByCallId : Std.HashMap FVarId (Nat × String × StackAlloc.CallerSroaCall) := {}
      let mut retSroaByCallId : Std.HashMap FVarId (Nat × String × StackAlloc.CallerReturnSroaCall) := {}
      let mut callerSroaDecls : Array (String × String) := #[]
      let mut jpSroaDecl? : Option String := none
      if !isSecret && scrubBytes?.isNone && !isBoxedName decl.name then
        let ctxRead ← read
        let planOnlyMap : Std.HashMap Name StackAlloc.LoopAccPlan :=
          ctxRead.localLoopPlans.fold (init := {}) fun acc k (_, p) => acc.insert k p
        let callerCalls ← StackAlloc.analyzeCallerSroaCalls planOnlyMap decl
        for h : idx in 0...callerCalls.size do
          let sc := callerCalls[idx]
          if let some (structName, _) := ctxRead.localLoopPlans[sc.calleeName]? then
            let varName := s!"_sroa_c_{idx}"
            callerSroaDecls := callerSroaDecls.push (structName, varName)
            sroaByCallId := sroaByCallId.insert sc.callLetId (idx, structName, sc)
            for (fv, path) in sc.elidedInitNodes do
              sroaVarLookup := sroaVarLookup.insert fv (varName, false, sc.plan.shape, path)
            for (bx, val) in sc.elidedInitBoxes do
              sroaElidedBoxes := sroaElidedBoxes.insert bx val
            for (fv, path) in sc.resPaths do
              sroaVarLookup := sroaVarLookup.insert fv (varName, false, sc.plan.shape, path)
        let retPlanMap : Std.HashMap Name StackAlloc.ReturnSroaPlan :=
          ctxRead.localRetPlans.fold (init := {}) fun acc k (_, p) => acc.insert k p
        let rawRetCalls ← StackAlloc.analyzeCallerReturnSroaCalls retPlanMap {} decl
        for rc in rawRetCalls do
          let mut overlaps := sroaVarLookup.contains rc.callLetId || sroaElidedBoxes.contains rc.callLetId
          for (fv, _) in rc.resPaths do
            if sroaVarLookup.contains fv || sroaElidedBoxes.contains fv then
              overlaps := true
          if !overlaps then
            if let some (structName, _) := ctxRead.localRetPlans[rc.calleeName]? then
              let idx := callerSroaDecls.size
              let varName := s!"_sroa_r_{idx}"
              callerSroaDecls := callerSroaDecls.push (structName, varName)
              retSroaByCallId := retSroaByCallId.insert rc.callLetId (idx, structName, rc)
              for (fv, path) in rc.resPaths do
                sroaVarLookup := sroaVarLookup.insert fv (varName, false, rc.plan.shape, path)
        if !callerCalls.isEmpty || !retSroaByCallId.isEmpty then
          let existingIds := stackLocals.fold (init := ({} : FVarIdSet)) fun acc k _ => acc.insert k
          let retRoCalls : Array (FVarId × Array Nat) :=
            retSroaByCallId.fold (init := #[]) fun acc cid (_, _, rc) =>
              acc.push (cid, rc.plan.readOnlyBorrowParams)
          let extraStack ← StackAlloc.collectReadOnlyLoopBorrowCtors callerCalls existingIds decl retRoCalls
          if !extraStack.isEmpty then
            let bNames := collectBinderNamesMap code
            for (fv, info) in extraStack do
              if !sroaVarLookup.contains fv && !sroaElidedBoxes.contains fv then
                let bn := bNames.getD fv `stack_ro
                let sl : StackLocalInfo := { fvarId := fv, binderName := bn, ctorInfo := info }
                stackLocals := stackLocals.insert fv sl
                stackLocalOrder := stackLocalOrder.push sl
        else if retSroaByCallId.isEmpty then
          if let some jplan ← StackAlloc.analyzeJpLoopAcc decl then
            jpSroaDecl? := some s!"struct \{ {renderSroaStructFields jplan.leaves}} _sroa_jp;"
            for (fv, path) in jplan.varPaths do
              sroaVarLookup := sroaVarLookup.insert fv ("_sroa_jp", false, jplan.shape, path)
            for (fv, path) in jplan.elidedInitNodes do
              sroaVarLookup := sroaVarLookup.insert fv ("_sroa_jp", false, jplan.shape, path)
            for (bx, val) in jplan.elidedInitBoxes do
              sroaElidedBoxes := sroaElidedBoxes.insert bx val
            for (bx, val) in jplan.unboxedBoxes do
              sroaElidedBoxes := sroaElidedBoxes.insert bx val
            sroaKnownUnshared := jplan.knownUnshared.union jplan.knownUnsharedParams
            sroaElidedIncs := jplan.elidedIncs
            sroaElidedDecs := jplan.elidedDecs
      let mut bodySkipIds : FVarIdSet := {}
      for (fv, _) in sroaVarLookup do bodySkipIds := bodySkipIds.insert fv
      for (fv, _) in sroaElidedBoxes do bodySkipIds := bodySkipIds.insert fv
      for (fv, _) in sroaByCallId do bodySkipIds := bodySkipIds.insert fv
      for (fv, _) in retSroaByCallId do bodySkipIds := bodySkipIds.insert fv
      let (callerUnboxDecls, unboxByCallId, unboxVirtVars, unboxLeafReads, unboxKnownShared, unboxKnownErased, unboxOptionTags) :=
        computeCallerUnbox bodySkipIds
      if !unboxByCallId.isEmpty && !isBoxedName decl.name then
        let localDecls := (← read).localDecls
        let unboxRoCalls : Array (FVarId × Array Nat) := Id.run do
          let mut out : Array (FVarId × Array Nat) := #[]
          for (cid, (_, uc)) in unboxByCallId do
            for calleeDecl in localDecls do
              if calleeDecl.name == uc.calleeName then
                let roPs := StackAlloc.collectRoBorrowParams calleeDecl
                if !roPs.isEmpty then
                  out := out.push (cid, roPs)
                break
          return out
        if !unboxRoCalls.isEmpty then
          let existingIds := stackLocals.fold (init := ({} : FVarIdSet)) fun acc k _ => acc.insert k
          let extraUnboxStack ← StackAlloc.collectReadOnlyLoopBorrowCtors #[] existingIds decl unboxRoCalls
          if !extraUnboxStack.isEmpty then
            let bNames := collectBinderNamesMap code
            for (fv, info) in extraUnboxStack do
              if !sroaVarLookup.contains fv && !sroaElidedBoxes.contains fv && !unboxVirtVars.contains fv then
                let bn := bNames.getD fv `stack_ro
                let sl : StackLocalInfo := { fvarId := fv, binderName := bn, ctorInfo := info }
                stackLocals := stackLocals.insert fv sl
                stackLocalOrder := stackLocalOrder.push sl
      let vtPlan :=
        if compiler.unboxScalars.get opts && !isSecret && scrubBytes?.isNone && !isBoxedName decl.name then
          UnboxScalars.analyzeValueTypeLowering env decl #[] bodySkipIds
        else {}
      let allLocalDecls := (← read).localDecls
      let faPlan :=
        if !isSecret && scrubBytes?.isNone && !isBoxedName decl.name then
          analyzeFixedArrays env allLocalDecls decl
        else {}
      for sh in vtPlan.usedShapes do
        emitUnboxStructTypedef sh
      for sh in faPlan.usedShapes do
        emitUnboxStructTypedef sh
      emitHeader
      withEmitBlock do
        if psNoVoid.size > closureMaxArgs && isBoxedName decl.name then
          psNoVoid.size.forM fun i _ => do
            let p := psNoVoid[i]
            emit "lean_object* "; emit p.binderName; emit " = _args["; emit i; emitLn "];"
        for (structName, varName) in callerSroaDecls do
          emitLn s!"{structName} {varName};"
        for (structName, varName) in callerUnboxDecls do
          emitLn s!"{structName} {varName};"
        for (structName, varName) in vtPlan.locals do
          emitLn s!"{structName} {varName};"
        for (elemCTy, arrName, arrLen) in faPlan.decls do
          emitLn s!"{elemCTy} {arrName}[{arrLen}];"
        if let some jpDeclStr := jpSroaDecl? then
          emitLn jpDeclStr
        for sl in stackLocalOrder do
          let sname ← stackStorageName sl.binderName
          let numPtrWords := sl.ctorInfo.size + sl.ctorInfo.usize
          emitLn s!"LEAN_STACK_CTOR({sname}, {numPtrWords}, {sl.ctorInfo.ssize});"
        -- goto marker for tail recursion
        emitLn "_start:"
        withReader (fun ctx => {
          ctx with
            currFn := decl.name
            currParams := ps
            secretWipeMap := wipeMap
            stackLocals
            stackLocalOrder
            wipeSecretFrame := doFrameWipe
            canElideUniqueChecks
            uniqueMutSites
            uniqueResetTokens
            sroaVarLookup
            sroaElidedBoxes
            sroaKnownUnshared
            sroaElidedIncs
            sroaElidedDecs
            sroaByCallId
            retSroaByCallId
            currLetValues
            activeSroaAccIdx? := none
            activeSroaReturnsAcc := false
            unboxCalleePlan? := none
            unboxByCallId
            unboxVirtVars
            unboxLeafReads
            unboxKnownShared
            unboxKnownErased
            unboxOptionTags
            vtPlan
            faPlan
        }) do
          auditZeroAllocIR decl auditName code
          emitCode code

    if let some scrubBytes := scrubBytes? then
      let bodyName := baseName ++ "___secret_body"
      emitBody bodyName do
        emit "static LEAN_SECRET_FN_ATTR LEAN_SECRET_NO_SSP_ATTR "
        emit decl.type.toCType; emit " "; emit bodyName
        emitParamList

      emit "LEAN_SECRET_FN_ATTR LEAN_SECRET_NO_SSP_ATTR LEAN_EXPORT "
      emit decl.type.toCType; emit " "; emit baseName
      emitParamList
      withEmitBlock do
        emit decl.type.toCType; emit " _res = "; emit bodyName; emit "("
        psNoVoid.size.forM fun i _ => do
          if i > 0 then emit ", "
          emit psNoVoid[i].binderName
        emitLn ");"
        emitCApp1 "lean_scrub_stack" scrubBytes; emitLn ";"
        if decl.type != ImpureType.float && decl.type != ImpureType.float32 then
          emitLn "LEAN_SECRET_WIPE_FRAME(_res);"
        emitLn "return _res;"
    else
      emitBody baseName do
        if isSecret then
          emit "LEAN_SECRET_FN_ATTR "
          if doFrameWipe then
            emit "LEAN_SECRET_NO_SSP_ATTR "
        if ps.isEmpty then
          emit "static "
        else
          -- make the symbol visible to the interpreter for native execution
          emit "LEAN_EXPORT "

        emit decl.type.toCType; emit " "

        if ps.isEmpty then
          emitCInitName decl.name
          emit "(void)"
        else
          emit baseName
          emitParamList

def emitFns : EmitM Unit := do
  let env ← getEnv
  for n in zeroAllocAttr.ext.getState env do
    if let some impl := getImplementedBy? env n then
      if !hasZeroAllocAttribute env impl then
        throwError m!"@[zero_alloc] violation on `{n}`: `@[implemented_by {impl}]` target `{impl}` is not tagged `@[zero_alloc]`"
  (← getLocalDecls).forM go
where
  go (decl : Decl .impure) : EmitM Unit := do
    try
      emitDecl decl
    catch err =>
      throwError m!"{err.toMessageData}\ncompiling:\n{decl.name}"

def withErrRet (emitIORes : EmitM Unit) : EmitM Unit := do
  emit "res = "; emitIORes; emitLn ";"
  emitLn "if (lean_io_result_is_error(res)) return res;"

def emitMarkPersistent (decl : Decl .impure) : EmitM Unit := do
  if decl.type.isObj then
    emitCApp1 "lean_mark_persistent" (← toCName decl.name); emitLn ";"

def emitDeclInit (decl : Decl .impure) (isBuiltin : Bool) : EmitM Unit := do
  let env ← getEnv
  if (isBuiltin && isIOUnitBuiltinInitFn env decl.name) || isIOUnitInitFn env decl.name then
    withErrRet do
      emitCName decl.name; emit "()"
    emitLn "lean_dec_ref(res);"
  else if decl.params.isEmpty then
    if let some initFn := (guard isBuiltin *> getBuiltinInitFnNameFor? env decl.name) <|> getInitFnNameFor? env decl.name then
      withErrRet do
        emitCName initFn; emit "()"
      emitCName decl.name
      if decl.type.isScalar then
        emitLn <| " = " ++ decl.type.unboxOpName ++ "(lean_io_result_get_value(res));"
      else
        emitLn " = lean_io_result_get_value(res);"
        emitMarkPersistent decl
      emitLn "lean_dec_ref(res);"
    else if !(isClosedTermName env decl.name || isSimpleGroundDecl env decl.name) then
      emitCName decl.name; emit " = "; emitCInitName decl.name; emitLn "();"
      emitMarkPersistent decl

def isKnownHeaderOnlyStdModule (modName : Name) : Bool :=
  modName == `Init.System.Volatile ||
  modName == `Init.Data.MutByteSlice ||
  modName == `Init.Data.DmaBuf ||
  modName == `Init.Data.ByteSpan

/--
Returns `true` if imported module `modIdx` may have local runtime initialization work.
Modules not scanned by this compiler version are treated conservatively as needing init unless
they are known pure header-only stdlib modules (`Volatile`, `MutByteSlice`, `DmaBuf`, `ByteSpan`).
-/
def modHasLocalRuntimeInit (env : Environment) (modIdx : ModuleIdx) : Bool := Id.run do
  let modName := env.header.moduleNames[modIdx]!
  if isKnownHeaderOnlyStdModule modName then
    return false
  if !modRuntimeInitScanned env modIdx then
    return true
  if modMarkedLocalRuntimeInit env modIdx then
    return true
  let some mdata := env.header.moduleData[modIdx]? | return true
  if mdata.constNames.any (fun n =>
      isIOUnitInitFn env n ||
      isIOUnitBuiltinInitFn env n ||
      hasInitAttr env n ||
      (getBuiltinInitFnNameFor? env n).isSome ||
      (getInitFnNameFor? env n).isSome) then
    return true
  for sig in impureSigExt.getModuleEntries env modIdx do
    if sig.params.isEmpty &&
       !isExtern env sig.name &&
       !isExternInline env sig.name &&
       !isClosedTermName env sig.name &&
       !isSimpleGroundDecl env sig.name then
      return true
  return false

/-- Mark `modName` and all its transitive imports active for `phases` as already initialized. -/
partial def markCoveredImports (env : Environment) (phases : IRPhases) (modName : Name) (covered : NameSet) : NameSet :=
  if covered.contains modName then covered
  else
    let covered := covered.insert modName
    match env.getModuleIdx? modName with
    | none => covered
    | some idx =>
      match env.header.moduleData[idx]? with
      | none => covered
      | some mdata =>
        mdata.imports.foldl (init := covered) fun acc imp =>
          if phases == .all || !imp.isMeta then
            markCoveredImports env phases imp.module acc
          else
            acc

/--
Collect the deduplicated list of imported module initializer calls needed by the current module,
eliding header-only `@[extern_inline]` modules that have zero local runtime init work whenever
all of their imports are already transitively initialized by another emitted import (such as `Init`).
-/
def collectEffectiveInitCalls (env : Environment) (phases : IRPhases) :
    EmitM (Array String) := do
  let activeImports := env.imports.filter fun imp =>
    phases == .all || imp.isMeta == (phases == .comptime)
  let mut emitted : NameSet := {}
  let mut covered : NameSet := {}
  let mut out : Array String := #[]
  if phases == .comptime then
    for imp in activeImports do
      let some idx := env.getModuleIdx? imp.module
        | throwError "(internal) import without module index"
      if !emitted.contains imp.module then
        emitted := emitted.insert imp.module
        let pkg? := env.getModulePackageByIdx? idx
        let fn := mkModuleInitializationFunctionName (phases := .runtime) imp.module pkg?
        emitLn s!"lean_object* {fn}(uint8_t builtin);"
        out := out.push fn
    return out
  -- Pass 1: emit direct imports that have local runtime init work.
  for imp in activeImports do
    let some idx := env.getModuleIdx? imp.module
      | throwError "(internal) import without module index"
    if modHasLocalRuntimeInit env idx then
      if !emitted.contains imp.module && !covered.contains imp.module then
        emitted := emitted.insert imp.module
        covered := markCoveredImports env phases imp.module covered
        let pkg? := env.getModulePackageByIdx? idx
        let fn := mkModuleInitializationFunctionName
          (phases := if phases == .all then .all else phases)
          imp.module pkg?
        emitLn s!"lean_object* {fn}(uint8_t builtin);"
        out := out.push fn
  -- Pass 2: for direct imports with no local runtime init work, only emit them if at least one
  -- of their own phase-active imports is NOT yet transitively covered.
  let allImportsCovered (idx : ModuleIdx) : Bool :=
    match env.header.moduleData[idx]? with
    | none => false
    | some mdata => mdata.imports.all fun sub =>
        (phases != .all && sub.isMeta) || covered.contains sub.module
  for imp in activeImports do
    if emitted.contains imp.module || covered.contains imp.module then
      continue
    let some idx := env.getModuleIdx? imp.module
      | throwError "(internal) import without module index"
    if !allImportsCovered idx then
      emitted := emitted.insert imp.module
      covered := markCoveredImports env phases imp.module covered
      let pkg? := env.getModulePackageByIdx? idx
      let fn := mkModuleInitializationFunctionName
        (phases := if phases == .all then .all else phases)
        imp.module pkg?
      emitLn s!"lean_object* {fn}(uint8_t builtin);"
      out := out.push fn
  return out

/--
Emits the module initializer for the given phases. Across all phases, the initializers of a module
reference those of every direct import, so its native code cannot be loaded without theirs;
outside of stage 0, `runInitAttrs` relies on this to skip looking up initializers of modules
importing interpreted ones.
-/
def emitInitFn (phases : IRPhases) : EmitM Unit := do
  let env ← getEnv
  let impInitFns ← collectEffectiveInitCalls env phases
  -- Every module initializes the runtime for itself so that external users of a Lean library do
  -- not have to. Modules using the `Lean` package call the full `lean_initialize` instead as
  -- module visibility can hide such an import from downstream modules (including the final
  -- executable's root); the `Lean` modules themselves are initialized by `lean_initialize` and so
  -- must not call it themselves.
  let modName ← getModName
  let leanInitFn? :=
    if phases == .comptime then
      none
    else if usesModuleFrom env `Lean && !(`Lean).isPrefixOf modName then
      some "lean_initialize"
    else
      some "lean_initialize_runtime_module"
  if let some fn := leanInitFn? then
    emitLn s!"void {fn}();"
  let initialized := s!"_G_{mkModuleInitializationPrefix phases}initialized"
  emitLns [
    s!"static bool {initialized} = false;",
    s!"LEAN_EXPORT lean_object* {← getModInitFn (phases := phases)}(uint8_t builtin) \{",
    "lean_object * res;",
    s!"if ({initialized}) return lean_io_result_mk_ok(lean_box(0));",
    s!"{initialized} = true;"
  ]
  if let some fn := leanInitFn? then
    emitLn s!"{fn}();"
  impInitFns.forM fun fn => do
    withErrRet do
      emit s!"{fn}(builtin)"
    emitLn "lean_dec_ref(res);"
  for decl in (← getLocalDecls) do
    if phases == .all || (phases == .comptime) == isMarkedMeta env decl.name then
      emitDeclInit decl (isBuiltin := phases != .comptime)
  emitLn "return lean_io_result_mk_ok(lean_box(0));"
  emitLn "}"

/-- Init function used before phase split under module system, keep for compatibility. -/
def emitLegacyInitFn : EmitM Unit := do
  let env ← getEnv
  let impInitFns ← collectEffectiveInitCalls env .all
  let initialized := s!"_G_initialized"
  emitLns [
    s!"static bool {initialized} = false;",
    s!"LEAN_EXPORT lean_object* {← getModInitFn (phases := .all)}(uint8_t builtin) \{",
    "lean_object * res;",
    s!"if ({initialized}) return lean_io_result_mk_ok(lean_box(0));",
    s!"{initialized} = true;"
  ]
  impInitFns.forM fun fn => do
    withErrRet do
      emit s!"{fn}(builtin)"
    emitLn "lean_dec_ref(res);"
  withErrRet do
    emit s!"{← getModInitFn (phases := .runtime)}(builtin)"
  emitLn "lean_dec_ref(res);"
  withErrRet do
    emit s!"{← getModInitFn (phases := .comptime)}(builtin)"
  emitLn "lean_dec_ref(res);"
  emitLn s!"return {← getModInitFn (phases := .all)}(builtin);"
  emitLn "}"

def emitMainFnIfNeeded : EmitM Unit := do
  if let some mainFn ← hasMainFn then
    emitMainFn mainFn
where
  hasMainFn : EmitM (Option (Decl .impure)) := do
    return (← getLocalDecls).find? (·.name == `main)

  emitMainFn (decl : Decl .impure) : EmitM Unit := do
    let .code .. := decl.value | throwError "Expected Lean function declaration as `main`"
    let ps := decl.params
    if ps.size != 1 && ps.size != 2 then
      throwError "invalid main function, incorrect arity when generating code"
    let env ← getEnv
    emitLns [
      "char ** lean_setup_args(int argc, char ** argv);",
      "#if defined(WIN32) || defined(_WIN32)",
      "#include <windows.h>",
      "#endif",
      "lean_object* run_main(int argc, char ** argv) {"
    ]
    if ps.size == 2 then
      emitLns [
        "    lean_object* in = lean_box(0);",
        "    int i = argc;",
        "    while (i > 1) {",
        "      lean_object* n;",
        "      i--;",
        "      n = lean_alloc_ctor(1,2,0); lean_ctor_set(n, 0, lean_mk_string(argv[i])); lean_ctor_set(n, 1, in);",
        "      in = n;",
        "    }"
      ]
      emitLn <| "    return " ++ leanMainFn ++ "(in);"
    else
      emitLn <| "    return " ++ leanMainFn ++ "();"
    emitLns [
      "}",
      "int main(int argc, char ** argv) {",
      "#if defined(WIN32) || defined(_WIN32)",
      "  SetErrorMode(SEM_FAILCRITICALERRORS);",
      "  SetConsoleOutputCP(CP_UTF8);",
      "#endif",
      "  lean_object* res;",
      "  argv = lean_setup_args(argc, argv);",
      s!"  res = {← getModInitFn (phases := if env.header.isModule then .runtime else .all)}(1 /* builtin */);",
      "  lean_io_mark_end_initialization();",
      "  if (lean_io_result_is_ok(res)) {",
      "    lean_dec_ref(res);",
      "    lean_init_task_manager();",
      "    res = lean_run_main(&run_main, argc, argv);",
      "  }"
    ]
    -- `IO _`
    let retTy := env.find? `main |>.get! |>.type |>.getForallBody
    -- either `UInt32` or `(P)Unit`
    let retTy := retTy.appArg!
    let hasExitCode := retTy.isConstOf ``UInt32
    -- finalize at least the task manager to avoid leak sanitizer false positives from tasks outliving the main thread
    emitLns [
      "  lean_finalize_task_manager();",
      "  if (lean_io_result_is_ok(res)) {",
      "    int ret = " ++ if hasExitCode then "lean_unbox_uint32(lean_io_result_get_value(res));" else "0;",
      "    lean_dec_ref(res);",
      "    return ret;",
      "  } else {",
      "    lean_io_result_show_error(res);",
      "    lean_dec_ref(res);",
      "    return 1;",
      "  }"]
    emitLn "}"

def emitFileFooter : EmitM Unit :=
  emitLns [
   "#ifdef __cplusplus",
   "}",
   "#endif"
  ]

def secretFrameWipeMacros : String :=
  "#ifndef LEAN_SECRET_WIPE_FRAME\n" ++
  "#if defined(__has_attribute)\n" ++
  "#  if __has_attribute(no_stack_protector)\n" ++
  "#    define LEAN_SECRET_NO_SSP_ATTR __attribute__((noinline, no_stack_protector))\n" ++
  "#  elif __has_attribute(noinline)\n" ++
  "#    define LEAN_SECRET_NO_SSP_ATTR __attribute__((noinline))\n" ++
  "#  else\n" ++
  "#    define LEAN_SECRET_NO_SSP_ATTR\n" ++
  "#  endif\n" ++
  "#elif defined(__clang__) || defined(__GNUC__)\n" ++
  "#  define LEAN_SECRET_NO_SSP_ATTR __attribute__((noinline))\n" ++
  "#else\n" ++
  "#  define LEAN_SECRET_NO_SSP_ATTR\n" ++
  "#endif\n" ++
  "#if defined(__x86_64__) && !defined(_WIN32) && (defined(__clang__) || defined(__GNUC__))\n" ++
  "#define LEAN_SECRET_WIPE_FRAME(res) do { \\\n" ++
  "    void *_lean_fp = __builtin_frame_address(0); \\\n" ++
  "    __asm__ __volatile__( \\\n" ++
  "        \"leaq -40(%1), %%rcx\\n\\t\" \\\n" ++
  "        \"subq $128, %%rsp\\n\\t\" \\\n" ++
  "        \"movq %%rsp, %%rdi\\n\\t\" \\\n" ++
  "        \"xorl %%eax, %%eax\\n\\t\" \\\n" ++
  "        \"1:\\n\\t\" \\\n" ++
  "        \"movq %%rax, (%%rdi)\\n\\t\" \\\n" ++
  "        \"addq $8, %%rdi\\n\\t\" \\\n" ++
  "        \"cmpq %%rcx, %%rdi\\n\\t\" \\\n" ++
  "        \"jne 1b\\n\\t\" \\\n" ++
  "        \"addq $128, %%rsp\\n\\t\" \\\n" ++
  "        : \"+r\"(res) \\\n" ++
  "        : \"r\"(_lean_fp) \\\n" ++
  "        : \"rax\", \"rcx\", \"rdi\", \"rbx\", \"r12\", \"r13\", \"r14\", \"r15\", \"cc\", \"memory\" \\\n" ++
  "    ); \\\n" ++
  "} while (0)\n" ++
  "#define LEAN_SECRET_WIPE_FRAME_VOID() do { \\\n" ++
  "    void *_lean_fp = __builtin_frame_address(0); \\\n" ++
  "    __asm__ __volatile__( \\\n" ++
  "        \"leaq -40(%0), %%rcx\\n\\t\" \\\n" ++
  "        \"subq $128, %%rsp\\n\\t\" \\\n" ++
  "        \"movq %%rsp, %%rdi\\n\\t\" \\\n" ++
  "        \"xorl %%eax, %%eax\\n\\t\" \\\n" ++
  "        \"1:\\n\\t\" \\\n" ++
  "        \"movq %%rax, (%%rdi)\\n\\t\" \\\n" ++
  "        \"addq $8, %%rdi\\n\\t\" \\\n" ++
  "        \"cmpq %%rcx, %%rdi\\n\\t\" \\\n" ++
  "        \"jne 1b\\n\\t\" \\\n" ++
  "        \"addq $128, %%rsp\\n\\t\" \\\n" ++
  "        : \\\n" ++
  "        : \"r\"(_lean_fp) \\\n" ++
  "        : \"rax\", \"rcx\", \"rdi\", \"rbx\", \"r12\", \"r13\", \"r14\", \"r15\", \"cc\", \"memory\" \\\n" ++
  "    ); \\\n" ++
  "} while (0)\n" ++
  "#else\n" ++
  "#define LEAN_SECRET_WIPE_FRAME(res) ((void)(res))\n" ++
  "#define LEAN_SECRET_WIPE_FRAME_VOID() ((void)0)\n" ++
  "#endif\n" ++
  "#endif\n"

def getOrCreateSroaStruct (leaves : Array StackAlloc.LoopAccLeaf) : EmitM (String × Option String) := do
  let fieldsStr := renderSroaStructFields leaves
  let st ← get
  if let some existing := st.sroaStructByFields[fieldsStr]? then
    return (existing, none)
  let idx := st.sroaStructCounter
  let structName := s!"_lean_sroa_t_{idx}"
  set {
    st with
    sroaStructCounter := idx + 1
    sroaStructByFields := st.sroaStructByFields.insert fieldsStr structName
  }
  return (structName, some s!"typedef struct \{ {fieldsStr}} {structName};\n")

def prepareLoopAccPlans (localDecls : Array (Decl .impure)) :
    EmitM (Std.HashMap Name (String × StackAlloc.LoopAccPlan) × String) := do
  let env ← getEnv
  let mut plans : Std.HashMap Name (String × StackAlloc.LoopAccPlan) := {}
  let mut fwdDecls := ""
  for decl in localDecls do
    if decl.params.isEmpty || decl.name == `main then
      continue
    if hasInitAttr env decl.name || isSimpleGroundDecl env decl.name || isBoxedName decl.name || isClosedTermName env decl.name then
      continue
    if isSecretFnForCodegen env decl.name || (Secret.getSecretScrubBytes? env decl.name).isSome then
      continue
    if (UnboxScalars.getUnboxSig? env decl.name).isSome || (UnboxScalars.getUnboxReturnShape? env decl.name).isSome then
      continue
    if let some plan ← StackAlloc.analyzeLoopAcc decl then
      let (structName, typedef?) ← getOrCreateSroaStruct plan.leaves
      plans := plans.insert decl.name (structName, plan)
      let baseName ← toCName decl.name
      let retCType := if plan.returnsAcc then "void" else decl.type.toCType
      let mut paramTys : Array String := #[]
      for h : i in 0...decl.params.size do
        if i != plan.accIdx && !decl.params[i].type.isVoid then
          paramTys := paramTys.push decl.params[i].type.toCType
      paramTys := paramTys.push s!"{structName}*"
      let paramsStr := String.intercalate ", " paramTys.toList
      if let some td := typedef? then
        fwdDecls := fwdDecls ++ td
      fwdDecls := fwdDecls ++ s!"static {retCType} {baseName}___sroa({paramsStr});\n"
  return (plans, fwdDecls)

def prepareReturnSroaPlans (localDecls : Array (Decl .impure))
    (localLoopPlans : Std.HashMap Name (String × StackAlloc.LoopAccPlan)) :
    EmitM (Std.HashMap Name (String × StackAlloc.ReturnSroaPlan) × String) := do
  let env ← getEnv
  -- Only emit return-SROA helpers for functions that are actually called by another non-boxed local decl.
  let mut localCalled : NameSet := {}
  for d in localDecls do
    if isBoxedName d.name then continue
    if let .code c := d.value then
      for callee in StackAlloc.collectAllCallees c do
        if callee != d.name then
          localCalled := localCalled.insert callee
  let mut plans : Std.HashMap Name (String × StackAlloc.ReturnSroaPlan) := {}
  let mut planOnly : Std.HashMap Name StackAlloc.ReturnSroaPlan := {}
  let mut fwdDecls := ""
  for decl in localDecls do
    if decl.params.isEmpty || decl.resultOwn == .unique || decl.name == `main then
      continue
    if localLoopPlans.contains decl.name || !localCalled.contains decl.name || plans.contains (decl.name ++ `_scalar) then
      continue
    if (getExportNameFor? env decl.name).isSome then
      continue
    if hasInitAttr env decl.name || isSimpleGroundDecl env decl.name || isBoxedName decl.name || isClosedTermName env decl.name then
      continue
    if isSecretFnForCodegen env decl.name || (Secret.getSecretScrubBytes? env decl.name).isSome then
      continue
    if (UnboxScalars.getUnboxSig? env decl.name).isSome || (UnboxScalars.getUnboxReturnShape? env decl.name).isSome then
      continue
    if let some plan ← StackAlloc.analyzeReturnSroa planOnly decl then
      let (structName, typedef?) ← getOrCreateSroaStruct plan.leaves
      plans := plans.insert decl.name (structName, plan)
      planOnly := planOnly.insert decl.name plan
      let baseName ← toCName decl.name
      let mut paramTys : Array String := #[]
      for h : i in 0...decl.params.size do
        if !decl.params[i].type.isVoid then
          paramTys := paramTys.push decl.params[i].type.toCType
      paramTys := paramTys.push s!"{structName}*"
      let paramsStr := String.intercalate ", " paramTys.toList
      if let some td := typedef? then
        fwdDecls := fwdDecls ++ td
      fwdDecls := fwdDecls ++ s!"static void {baseName}___sroa({paramsStr});\n"
  return (plans, fwdDecls)

def main : EmitM Unit := do
  emitFileHeader
  let afterHeader := (← get).buf
  modify fun s => { s with buf := "" }
  emitFnDecls
  let declsBuf := (← get).buf
  modify fun s => { s with buf := "" }
  let localDecls ← (← getLocalDecls).mapM (·.internalize (uniqueIdents := true))
  let (localLoopPlans, sroaFwdDecls) ← prepareLoopAccPlans localDecls
  let (localRetPlans, retSroaFwdDecls) ← prepareReturnSroaPlans localDecls localLoopPlans
  withReader (fun ctx => { ctx with localDecls, localLoopPlans, localRetPlans }) do
    emitFns
  let st ← get
  let fnsBuf := st.buf
  let frameWipePrefix := if st.usedSecretFrameWipe then secretFrameWipeMacros else ""
  modify fun s => { s with buf := afterHeader ++ frameWipePrefix ++ declsBuf ++ sroaFwdDecls ++ retSroaFwdDecls ++ st.secretWipeHelperDecls ++ st.secretWipeHelperDefs ++ fnsBuf }
  if (← getEnv).header.isModule then
    emitInitFn (phases := .runtime)
    emitInitFn (phases := .comptime)
    emitLegacyInitFn
  else
    emitInitFn (phases := .all)
  emitMainFnIfNeeded
  emitFileFooter

public def emitCWithManifestForDecls (modName : Name) (decls : Array Name)
    (emitManifest : Bool := false) (emitIfNonEmpty : Bool := false)
    (stackHooks : StackEmitHooks := {}) :
    CoreM (String × Option String) := do
  let (localDecls, otherModuleDecls) ← collectUsedDecls decls
  let env ← getEnv
  let indexMap := getImpureDeclIndices env decls
  let localDecls := localDecls.qsort fun l r => indexMap[l.name]! < indexMap[r.name]!
  let (_, { buf, secretManifestSymbols, .. }) ←
    main
      |>.run { localDecls, otherModuleDecls, modName, emitManifest, emitIfNonEmpty, stackHooks }
      |>.run {}
      |>.run (phase := .impure)
  let manifest? :=
    if emitManifest || (emitIfNonEmpty && !secretManifestSymbols.isEmpty) then
      some ({ isa := "auto", symbols := secretManifestSymbols } : SecretManifest).renderJson
    else
      none
  return (buf, manifest?)

public def emitCWithManifest (modName : Name) (emitManifest : Bool := false)
    (emitIfNonEmpty : Bool := false) : CoreM (String × Option String) := do
  emitCWithManifestForDecls modName (← getLocalImpureDecls)
    (emitManifest := emitManifest) (emitIfNonEmpty := emitIfNonEmpty)

public def emitCForDecls (modName : Name) (decls : Array Name)
    (stackHooks : StackEmitHooks := {}) : CoreM String := do
  return (← emitCWithManifestForDecls modName decls (emitManifest := false) (stackHooks := stackHooks)).1

public def emitCForDeclsWithScopeExit (modName : Name) (decls : Array Name)
    (onScopeExit : StackScopeExitGenerator) : CoreM String :=
  emitCForDecls modName decls { onStackScopeExit? := some onScopeExit }

public def emitC (modName : Name) : CoreM String := do
  emitCForDecls modName (← getLocalImpureDecls)

public def emitSecretManifestForDecls (modName : Name) (decls : Array Name) : CoreM String := do
  let (localDecls, otherModuleDecls) ← collectUsedDecls decls
  let env ← getEnv
  let indexMap := getImpureDeclIndices env decls
  let localDecls := localDecls.qsort fun l r => indexMap[l.name]! < indexMap[r.name]!
  let collect : EmitM Unit := do
    for decl in localDecls do
      let decl ← decl.internalize (uniqueIdents := true)
      if hasInitAttr env decl.name || isSimpleGroundDecl env decl.name then
        continue
      let ps := decl.params
      match decl.value with
      | .extern .. =>
        if !Secret.isBuiltinSecretFn decl.name && isSecretFnForManifest env decl.name && !ps.isEmpty then
          if let some externName := getExternNameFor env `c decl.name then
            let dummyCode : Code .impure := .unreach decl.type
            let wipeMap ← collectSecretWipeMap decl dummyCode
            let specs ← buildSecretManifestSpecs decl externName none wipeMap dummyCode
            modify fun s => { s with secretManifestSymbols := s.secretManifestSymbols ++ specs }
      | .code code =>
        if isSecretFnForManifest env decl.name && !ps.isEmpty then
          let baseName ← toCName decl.name
          let scrubBytes? :=
            if !isBoxedName decl.name then
              Secret.getSecretScrubBytes? env decl.name
            else
              none
          let wipeMap ← collectSecretWipeMap decl code
          let specs ← buildSecretManifestSpecs decl baseName scrubBytes? wipeMap code
          modify fun s => { s with secretManifestSymbols := s.secretManifestSymbols ++ specs }
  let (_, { secretManifestSymbols, .. }) ←
    collect
      |>.run { localDecls, otherModuleDecls, modName, emitManifest := true }
      |>.run {}
      |>.run (phase := .impure)
  return ({ isa := "auto", symbols := secretManifestSymbols } : SecretManifest).renderJson

public def emitSecretManifest (modName : Name) : CoreM String := do
  emitSecretManifestForDecls modName (← getLocalImpureDecls)

end Lean.Compiler.LCNF
