/-
Copyright (c) 2026 Lean FRO, LLC. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
module

prelude
public import Lean.Compiler.LCNF.CompilerM
public import Lean.Compiler.LCNF.PassManager
public import Lean.EnvExtension
import Lean.Compiler.LCNF.PhaseExt
import Lean.Compiler.LCNF.MonoTypes
import Lean.Compiler.LCNF.ToImpureType
import Lean.Compiler.LCNF.SimpleGroundExpr
import Lean.Compiler.LCNF.StackAlloc
import Lean.Compiler.LCNF.Secret.Basic
import Lean.Compiler.LCNF.Secret.Contract
import Lean.Compiler.InitAttr
import Lean.Compiler.ClosedTermCache
public import Lean.Compiler.ValueTypeAttr

/-!
Automatic unboxed return optimization for functions returning small scalar `Prod`/structures
(including `BaseIO (UInt16 × Bool)`, `BaseIO (Bool × Bool)`, nested scalar tuples, and monomorphic
scalar structures).

When `compiler.unboxScalars` is enabled (the default), eligible functions are recorded in
`unboxReturnExt` with their `UnboxReturnShape`. `EmitC` emits a freestanding-C99-compatible
`<baseName>___unbox` entrypoint returning a flat C struct (with zero `lean_alloc_ctor` and zero
`lean_box_uint*`), keeps `<baseName>` as a thin ABI wrapper for escaping/interpreter callers, and
rewrites non-escaping call sites (both same-module and cross-module) to call `<baseName>___unbox`
directly.
-/

public section

namespace Lean.Compiler.LCNF

register_builtin_option compiler.unboxScalars : Bool := {
  defValue := true
  descr := "(compiler) unbox small scalar struct and tuple returns into C structs across call/return boundaries"
}

namespace UnboxScalars

open ImpureType

/-- Maximum number of flattened scalar fields eligible for unboxed struct return. -/
def maxUnboxFields : Nat := 16

/-- Maximum nesting depth when traversing `UnboxReturnShape` trees. -/
def maxUnboxDepth : Nat := 16

/-- Scalar leaf types supported in unboxed C return structs (C99 freestanding compatible). -/
inductive UnboxScalarTy where
  | uint8
  | uint16
  | uint32
  | uint64
  | usize
  | float
  | float32
  deriving Inhabited, BEq, Hashable, Repr

namespace UnboxScalarTy

def ofImpureType? : Expr → Option UnboxScalarTy
  | ImpureType.uint8   => some .uint8
  | ImpureType.uint16  => some .uint16
  | ImpureType.uint32  => some .uint32
  | ImpureType.uint64  => some .uint64
  | ImpureType.usize   => some .usize
  | ImpureType.float   => some .float
  | ImpureType.float32 => some .float32
  | _                  => none

def toImpureType : UnboxScalarTy → Expr
  | .uint8   => ImpureType.uint8
  | .uint16  => ImpureType.uint16
  | .uint32  => ImpureType.uint32
  | .uint64  => ImpureType.uint64
  | .usize   => ImpureType.usize
  | .float   => ImpureType.float
  | .float32 => ImpureType.float32

def toCType : UnboxScalarTy → String
  | .uint8   => "uint8_t"
  | .uint16  => "uint16_t"
  | .uint32  => "uint32_t"
  | .uint64  => "uint64_t"
  | .usize   => "size_t"
  | .float   => "double"
  | .float32 => "float"

def shortTag : UnboxScalarTy → String
  | .uint8   => "u8"
  | .uint16  => "u16"
  | .uint32  => "u32"
  | .uint64  => "u64"
  | .usize   => "us"
  | .float   => "f64"
  | .float32 => "f32"

def boxOpName : UnboxScalarTy → String
  | .usize   => "lean_box_usize"
  | .uint32  => "lean_box_uint32"
  | .uint64  => "lean_box_uint64"
  | .float   => "lean_box_float"
  | .float32 => "lean_box_float32"
  | .uint8 | .uint16 => "lean_box"

def unboxOpName : UnboxScalarTy → String
  | .usize   => "lean_unbox_usize"
  | .uint32  => "lean_unbox_uint32"
  | .uint64  => "lean_unbox_uint64"
  | .float   => "lean_unbox_float"
  | .float32 => "lean_unbox_float32"
  | .uint8 | .uint16 => "lean_unbox"

def sprojOpName : UnboxScalarTy → String
  | .float   => "lean_ctor_get_float"
  | .float32 => "lean_ctor_get_float32"
  | .uint8   => "lean_ctor_get_uint8"
  | .uint16  => "lean_ctor_get_uint16"
  | .uint32  => "lean_ctor_get_uint32"
  | .uint64  => "lean_ctor_get_uint64"
  | .usize   => "lean_ctor_get_usize"

def ssetOpName : UnboxScalarTy → String
  | .float   => "lean_ctor_set_float"
  | .float32 => "lean_ctor_set_float32"
  | .uint8   => "lean_ctor_set_uint8"
  | .uint16  => "lean_ctor_set_uint16"
  | .uint32  => "lean_ctor_set_uint32"
  | .uint64  => "lean_ctor_set_uint64"
  | .usize   => "lean_ctor_set_usize"

/-- Render a compile-time bit-pattern literal in freestanding C99 (no libc / `memcpy`). -/
def formatLit (val : UInt64) : UnboxScalarTy → String
  | .uint8   => s!"((uint8_t){val.toUInt8}U)"
  | .uint16  => s!"((uint16_t){val.toUInt16}U)"
  | .uint32  => s!"{val.toUInt32}U"
  | .uint64  => s!"{val}ULL"
  | .usize   => s!"((size_t){val}ULL)"
  | .float   => s!"(((union \{ uint64_t u; double d; })\{ .u = {val}ULL }).d)"
  | .float32 => s!"(((union \{ uint32_t u; float f; })\{ .u = {val.toUInt32}U }).f)"

end UnboxScalarTy

/-- A single scalar field slot inside a pure-scalar constructor (`size == 0`). -/
structure ScalarFieldSlot where
  isUsize : Bool
  wordIdx : Nat
  byteOffset : Nat
  ty : UnboxScalarTy
  deriving Inhabited, BEq, Hashable, Repr

/-- Tree describing the runtime layout of an unboxed scalar return value. -/
inductive UnboxReturnShape where
  /-- An erased / 1-constructor unit value (`Unit` / `PUnit`, always `lean_box(0)`, 0 leaves). -/
  | unitVal
  /-- A boxed scalar `lean_object*` (e.g. a `UInt16`, `Bool`, `UInt64` field of `Prod`). -/
  | boxedScalar (ty : UnboxScalarTy)
  /-- A monomorphic pure-scalar constructor (`size == 0`, `usize + ssize > 0`). -/
  | scalarCtor (cidx : Nat) (numUsize : Nat) (ssize : Nat) (fields : Array ScalarFieldSlot)
  /-- A single-constructor object-field struct (e.g. `Prod.mk`) whose fields are all unboxable. -/
  | objCtor (cidx : Nat) (fields : Array UnboxReturnShape)
  /-- A single-constructor struct mixing unboxable object fields and scalar/usize fields
      (e.g. `structure EthHdr where dst : Mac48; src : Mac48; ethType : UInt16`). -/
  | mixedCtor (cidx : Nat) (objFields : Array UnboxReturnShape) (numUsize : Nat) (ssize : Nat)
      (scalarFields : Array ScalarFieldSlot)
  /-- `Option α` where `α` is an `UnboxReturnShape`: 1 `uint8` tag leaf (`0 = none`, `1 = some`)
      followed by `inner.flatten` payload leaves. -/
  | optionShape (inner : UnboxReturnShape)
  deriving Inhabited, BEq, Hashable, Repr

namespace UnboxReturnShape

partial def flatten : UnboxReturnShape → Array UnboxScalarTy
  | .unitVal => #[]
  | .boxedScalar ty => #[ty]
  | .scalarCtor _ _ _ fields => fields.map (·.ty)
  | .objCtor _ fields => fields.foldl (init := #[]) fun acc f => acc ++ f.flatten
  | .mixedCtor _ objFields _ _ sFields =>
    objFields.foldl (init := #[]) (fun acc f => acc ++ f.flatten) ++ sFields.map (·.ty)
  | .optionShape inner => #[.uint8] ++ inner.flatten

partial def leafCount : UnboxReturnShape → Nat
  | .unitVal => 0
  | .boxedScalar _ => 1
  | .scalarCtor _ _ _ fields => fields.size
  | .objCtor _ fields => fields.foldl (init := 0) fun acc f => acc + f.leafCount
  | .mixedCtor _ objFields _ _ sFields =>
    objFields.foldl (init := 0) (fun acc f => acc + f.leafCount) + sFields.size
  | .optionShape inner => 1 + inner.leafCount

/-- Canonical freestanding-C99 struct type name shared across translation units. -/
def structName (shape : UnboxReturnShape) : String :=
  let tags := shape.flatten.map (·.shortTag)
  "_lean_ur_" ++ String.intercalate "_" tags.toList

/-- Guarded C99 `typedef struct { ... } _lean_ur_...;` definition. -/
def renderTypedef (shape : UnboxReturnShape) : String :=
  let name := shape.structName
  let leaves := shape.flatten
  let fields := Id.run do
    let mut s := ""
    for h : i in 0...leaves.size do
      s := s ++ s!"{leaves[i].toCType} f{i}; "
    return s
  s!"#ifndef _LEAN_UR_DEF_{name}\n#define _LEAN_UR_DEF_{name}\ntypedef struct \{ {fields}} {name};\n#endif\n"

/-- Navigate to the sub-shape at object-field path `path`. -/
def subShape? (shape : UnboxReturnShape) (path : Array Nat) : Option UnboxReturnShape := Id.run do
  let mut cur := shape
  for idx in path do
    match cur with
    | .objCtor _ fields | .mixedCtor _ fields _ _ _ =>
      let some nxt := fields[idx]? | return none
      cur := nxt
    | .optionShape inner =>
      if idx == 0 then cur := inner else return none
    | _ => return none
  return some cur

/-- Starting flat leaf index for the sub-shape at `path`. -/
def leafBaseIndex? (shape : UnboxReturnShape) (path : Array Nat) : Option Nat := Id.run do
  let mut cur := shape
  let mut base : Nat := 0
  for idx in path do
    match cur with
    | .objCtor _ fields | .mixedCtor _ fields _ _ _ =>
      if idx >= fields.size then return none
      for j in 0...idx do
        base := base + fields[j]!.leafCount
      cur := fields[idx]!
    | .optionShape inner =>
      if idx == 0 then
        base := base + 1
        cur := inner
      else return none
    | _ => return none
  return some base

end UnboxReturnShape

/-- Persistent cross-module map from declaration name to its unboxed return shape. -/
builtin_initialize unboxReturnExt : MapDeclarationExtension UnboxReturnShape ←
  mkMapDeclarationExtension (asyncMode := .sync)

def setUnboxReturnShape (env : Environment) (declName : Name) (shape : UnboxReturnShape) :
    Environment :=
  unboxReturnExt.insert env declName shape

def getUnboxReturnShape? (env : Environment) (declName : Name) : Option UnboxReturnShape :=
  unboxReturnExt.find? env declName

/-- Combined unboxed calling convention for `___unbox` entrypoints supporting both
    unboxed return shapes and by-value `@[value_type]` parameters. -/
structure UnboxSig where
  /-- Unboxed return struct shape, or `none` if return uses the standard C type. -/
  retShape? : Option UnboxReturnShape := none
  /-- Per-parameter unboxed `@[value_type]` shape (aligned with `decl.params`). -/
  paramShapes : Array (Option UnboxReturnShape) := #[]
  deriving Inhabited, BEq, Repr

def UnboxSig.hasUnboxParams (sig : UnboxSig) : Bool :=
  sig.paramShapes.any (·.isSome)

/-- Persistent cross-module map from declaration name to its full `UnboxSig`. -/
builtin_initialize unboxSigExt : MapDeclarationExtension UnboxSig ←
  mkMapDeclarationExtension (asyncMode := .sync)

def setUnboxSig (env : Environment) (declName : Name) (sig : UnboxSig) : Environment :=
  unboxSigExt.insert env declName sig

def getUnboxSig? (env : Environment) (declName : Name) : Option UnboxSig :=
  unboxSigExt.find? env declName

/-- A single chunk populating one or more contiguous leaves of an unboxed return struct. -/
inductive UnboxLeafExpr where
  | fvar (x : FVarId)
  | lit (bits : UInt64) (ty : UnboxScalarTy)
  | callLeaf (callId : FVarId) (leafIdx : Nat)
  /-- Runtime zero-alloc unpack of an owned `lean_object*` variable `x` of known shape `sub`
      into `sub.leafCount` consecutive leaves starting at the current leaf index. -/
  | unpackObj (x : FVarId) (sub : UnboxReturnShape)
  deriving Inhabited, BEq

/-- How a return value or `jp` argument materializes the callee's unboxed return struct. -/
inductive UnboxRetExpr where
  /-- Already a C variable of `<structName>` (forwarded `___unbox` call or unboxed `jp` param). -/
  | structVar (x : FVarId)
  /-- Explicit leaf expressions to populate `_ur_ret.f0, _ur_ret.f1, ...`. -/
  | leaves (vals : Array UnboxLeafExpr)
  deriving Inhabited

/-- Caller lowering plan for a single non-escaping call `let callLetId := calleeName args...`. -/
structure CallerUnboxCall where
  callLetId : FVarId
  calleeName : Name
  shape : UnboxReturnShape
  /-- Virtual `FVarId`s (`callLetId` and all intermediate `oproj` results) whose defs & RC ops are elided. -/
  virtVars : FVarIdSet
  /-- Mapping from leaf-reading `LetDecl.fvarId` (`unbox`, `sproj`, `uproj`) to flat leaf index `k`. -/
  leafReads : Std.HashMap FVarId Nat
  /-- `isShared` let vars and `jp` params statically folded to `1` (`Bool.true`, never reuse). -/
  knownShared : FVarIdSet := {}
  /-- Dead `resetjp` token params that receive `.erased` on all reachable paths (elide `del`). -/
  knownErased : FVarIdSet := {}
  /-- Virtual `.optionShape` vars mapped to their tag leaf index (for `cases` tag inspection). -/
  optionTagLeaves : Std.HashMap FVarId Nat := {}
  /-- Virtual subtrees (`.boxedScalar`, `.objCtor`, `.scalarCtor`, `.optionShape`) mapped to
      `(subShape, baseLeafIdx)` for callee return forwarding. -/
  virtSubtreeMap : Std.HashMap FVarId (UnboxReturnShape × Nat) := {}
  /-- `ctor` `LetDecl.fvarId`s that consumed a virtual `.boxedScalar` var (must be elided by callee). -/
  ctorConsumers : FVarIdSet := {}
  deriving Inhabited

/-- Callee lowering plan used by `EmitC` when emitting `<fn>___unbox`. -/
structure CalleeUnboxPlan where
  shape : UnboxReturnShape
  /-- `LetDecl.fvarId`s elided because they only construct intermediate boxed/ctor return values. -/
  elidedLets : FVarIdSet
  /-- `FVarId`s of `scalarCtor` allocations whose `sset`/`uset` initializers are elided. -/
  elidedScalarWrites : FVarIdSet
  /-- `LetDecl.fvarId`s of forwarded calls to another `___unbox` callee with the exact same `shape`. -/
  forwardedCalls : Std.HashMap FVarId Name
  /-- `Param.fvarId`s of join points that carry the unboxed `<structName>` directly. -/
  unboxedJpParams : FVarIdSet
  /-- Mapping from each returned `FVarId` (and each `jmp` arg feeding an `unboxedJpParam`)
      to its `UnboxRetExpr`. -/
  retExprs : Std.HashMap FVarId UnboxRetExpr
  /-- Caller unbox calls integrated into this callee (including `knownShared` / `callLeaf` forwarding). -/
  callerCalls : Array CallerUnboxCall := #[]
  deriving Inhabited

private def monoResultForArity (type : Expr) (arity : Nat) : Expr :=
  match arity, type with
  | 0, _ => type
  | n + 1, .forallE _ _ b _ => monoResultForArity b n
  | _, _ => type.getForallBody

/-- Infer a candidate `UnboxReturnShape` from a mono return type `monoTy` (if it is a non-recursive
    single-constructor scalar struct or nested `Prod`/struct of scalars within `maxUnboxFields`). -/
partial def monoTypeToUnboxShape? (monoTy : Expr) (depth : Nat := 0) :
    CoreM (Option UnboxReturnShape) := do
  if depth > maxUnboxDepth then return none
  let ty := monoTy.consumeMData
  let fn := ty.getAppFn.consumeMData
  let args := ty.getAppArgs
  let .const declName _ := fn | return none
  -- Never unpack `@[secret]` types (or composites containing them) into plain C structs.
  if Secret.isSecretType (← getEnv) declName then return none
  -- Unwrap trivial impure structures (e.g. `ST.Out IO.RealWorld α`, `Subtype`, single-field structs).
  if let some info ← hasTrivialImpureStructure? declName then
    if args.size < info.numParams then return none
    let ctorType ← getOtherDeclBaseType info.ctorName []
    let paramTypes := getParamTypes (← instantiateForall ctorType args[*...info.numParams])
    let some fieldTy := paramTypes[info.fieldIdx]? | return none
    let fieldMono ← toMonoType fieldTy
    return ← monoTypeToUnboxShape? fieldMono (depth + 1)
  -- At top level (`depth == 0`), a bare scalar is already unboxed; only unbox composite structs.
  if depth > 0 then
    let impTy ← toImpureType ty
    if let some sty := UnboxScalarTy.ofImpureType? impTy then
      return some (.boxedScalar sty)
  let env ← getEnv
  let some (.inductInfo iv) := env.find? declName | return none
  -- `Option α` where `α` is an unboxable scalar shape (e.g. `Option (UInt16 × Bool)` in `for` early return).
  if declName == ``Option && args.size >= 1 then
    let innerMono ← toMonoType args[0]!
    let some innerShape ← monoTypeToUnboxShape? innerMono (depth + 1) | return none
    let res := UnboxReturnShape.optionShape innerShape
    if res.leafCount > maxUnboxFields then return none
    return some res
  if iv.isRec || iv.ctors.length != 1 then return none
  let ctorName := iv.ctors[0]!
  -- Guard against inductives without compiled layouts (e.g. `Prop` formers).
  let layout? : Option CtorLayout ←
    try pure (some (← getCtorLayout ctorName))
    catch _ => pure none
  let some layout := layout? | return none
  let ci := layout.ctorInfo
  if ci.size == 0 then
    -- 1-constructor enum (`Unit` / `PUnit`) inside a composite tuple: 0 scalar leaves.
    if ci.usize == 0 && ci.ssize == 0 then
      return if depth > 0 then some .unitVal else none
    let mut slots : Array ScalarFieldSlot := #[]
    for fi in layout.fieldInfo do
      match fi with
      | .usize i =>
        slots := slots.push { isUsize := true, wordIdx := i, byteOffset := 0, ty := .usize }
      | .scalar _ offset styExpr =>
        let some sty := UnboxScalarTy.ofImpureType? styExpr | return none
        slots := slots.push { isUsize := false, wordIdx := ci.size + ci.usize, byteOffset := offset, ty := sty }
      | .erased | .void => pure ()
      | .object .. | .spilled .. => return none
    if slots.isEmpty || slots.size > maxUnboxFields then return none
    return some (.scalarCtor ci.cidx ci.usize ci.ssize slots)
  else if ci.usize == 0 && ci.ssize == 0 then
    -- Object-field constructor (e.g. `Prod.mk`), all fields must themselves be unboxable.
    if args.size < iv.numParams then return none
    let ctorType ← getOtherDeclBaseType ctorName []
    let paramTypes := getParamTypes (← instantiateForall ctorType args[*...iv.numParams])
    let mut objShapes : Array (Option UnboxReturnShape) := Array.replicate ci.size none
    for h : fIdx in 0...layout.fieldInfo.size do
      match layout.fieldInfo[fIdx] with
      | .object objIdx _ =>
        let some fBaseTy := paramTypes[fIdx]? | return none
        let fMonoTy ← toMonoType fBaseTy
        let some sub ← monoTypeToUnboxShape? fMonoTy (depth + 1) | return none
        if objIdx < objShapes.size then
          objShapes := objShapes.set! objIdx (some sub)
        else
          return none
      | .erased | .void => pure ()
      | .usize .. | .scalar .. | .spilled .. => return none
    let mut children : Array UnboxReturnShape := #[]
    for s? in objShapes do
      let some s := s? | return none
      children := children.push s
    let res := UnboxReturnShape.objCtor ci.cidx children
    if res.leafCount == 0 || res.leafCount > maxUnboxFields then return none
    return some res
  else
    -- Mixed object + scalar/usize fields in one single-ctor struct (e.g. `EthHdr`).
    if args.size < iv.numParams then return none
    let ctorType ← getOtherDeclBaseType ctorName []
    let paramTypes := getParamTypes (← instantiateForall ctorType args[*...iv.numParams])
    let mut objShapes : Array (Option UnboxReturnShape) := Array.replicate ci.size none
    let mut slots : Array ScalarFieldSlot := #[]
    for h : fIdx in 0...layout.fieldInfo.size do
      match layout.fieldInfo[fIdx] with
      | .object objIdx _ =>
        let some fBaseTy := paramTypes[fIdx]? | return none
        let fMonoTy ← toMonoType fBaseTy
        let some sub ← monoTypeToUnboxShape? fMonoTy (depth + 1) | return none
        if objIdx < objShapes.size then
          objShapes := objShapes.set! objIdx (some sub)
        else
          return none
      | .usize i =>
        slots := slots.push { isUsize := true, wordIdx := i, byteOffset := 0, ty := .usize }
      | .scalar _ offset styExpr =>
        let some sty := UnboxScalarTy.ofImpureType? styExpr | return none
        slots := slots.push { isUsize := false, wordIdx := ci.size + ci.usize, byteOffset := offset, ty := sty }
      | .erased | .void => pure ()
      | .spilled .. => return none
    let mut children : Array UnboxReturnShape := #[]
    for s? in objShapes do
      let some s := s? | return none
      children := children.push s
    let res := UnboxReturnShape.mixedCtor ci.cidx children ci.usize ci.ssize slots
    if res.leafCount == 0 || res.leafCount > maxUnboxFields then return none
    return some res

private def decodeUInt16LE (bs : Array UInt8) (off : Nat) : UInt64 :=
  let b0 := (bs.getD off 0).toUInt64
  let b1 := (bs.getD (off + 1) 0).toUInt64
  b0 ||| (b1 <<< 8)

private def decodeUInt32LE (bs : Array UInt8) (off : Nat) : UInt64 :=
  let b0 := (bs.getD off 0).toUInt64
  let b1 := (bs.getD (off + 1) 0).toUInt64
  let b2 := (bs.getD (off + 2) 0).toUInt64
  let b3 := (bs.getD (off + 3) 0).toUInt64
  b0 ||| (b1 <<< 8) ||| (b2 <<< 16) ||| (b3 <<< 24)

private def decodeUInt64LE (bs : Array UInt8) (off : Nat) : UInt64 := Id.run do
  let mut r : UInt64 := 0
  for i in 0...8 do
    let b := (bs.getD (off + i) 0).toUInt64
    r := r ||| (b <<< (i * 8).toUInt64)
  return r

/-- Extract compile-time scalar leaves from a `SimpleGroundExpr` matching `shape`. -/
private partial def extractGroundLeaves (env : Environment) (shape : UnboxReturnShape)
    (g : SimpleGroundExpr) : Option (Array UnboxLeafExpr) :=
  go shape g #[]
where
  goArg (sub : UnboxReturnShape) (a : SimpleGroundArg) (acc : Array UnboxLeafExpr) :
      Option (Array UnboxLeafExpr) :=
    match sub with
    | .unitVal =>
      match a with
      | .tagged 0 => some acc
      | _ => none
    | .optionShape inner =>
      match a with
      | .tagged 0 =>
        let zeros := inner.flatten.map fun ty => UnboxLeafExpr.lit 0 ty
        some (acc.push (.lit 0 .uint8) ++ zeros)
      | .reference n =>
        match getSimpleGroundExprWithResolvedRefs env n with
        | some (.ctor 1 objArgs #[] #[]) =>
          if objArgs.size == 1 then
            goArg inner objArgs[0]! (acc.push (.lit 1 .uint8))
          else none
        | _ => none
      | _ => none
    | .boxedScalar ty =>
      match a with
      | .tagged v =>
        match ty with
        | .uint8 | .uint16 | .uint32 | .uint64 | .usize =>
          some (acc.push (.lit v.toUInt64 ty))
        | .float | .float32 => none
      | .reference n =>
        match getSimpleGroundExprWithResolvedRefs env n with
        | some (.ctor 0 #[] #[uv] #[]) =>
          match ty with
          | .usize => some (acc.push (.lit uv .usize))
          | _ => none
        | some (.ctor 0 #[] #[] bytes) =>
          match ty with
          | .uint64 | .usize | .float =>
            if bytes.size >= 8 then some (acc.push (.lit (decodeUInt64LE bytes 0) ty)) else none
          | .uint32 | .float32 =>
            if bytes.size >= 4 then some (acc.push (.lit (decodeUInt32LE bytes 0) ty)) else none
          | .uint16 =>
            if bytes.size >= 2 then some (acc.push (.lit (decodeUInt16LE bytes 0) ty)) else none
          | .uint8 =>
            if bytes.size >= 1 then some (acc.push (.lit (bytes.getD 0 0).toUInt64 ty)) else none
        | _ => none
      | .rawReference _ => none
    | .scalarCtor .. | .objCtor .. | .mixedCtor .. =>
      match a with
      | .reference n =>
        match getSimpleGroundExprWithResolvedRefs env n with
        | some g' => go sub g' acc
        | none => none
      | _ => none

  go (sub : UnboxReturnShape) (g : SimpleGroundExpr) (acc : Array UnboxLeafExpr) :
      Option (Array UnboxLeafExpr) :=
    match sub, g with
    | _, .reference n =>
      match getSimpleGroundExprWithResolvedRefs env n with
      | some g' => go sub g' acc
      | none => none
    | .boxedScalar .usize, .ctor 0 #[] #[uv] #[] =>
      some (acc.push (.lit uv .usize))
    | .boxedScalar ty, .ctor 0 #[] #[] bytes =>
      match ty with
      | .uint64 | .usize | .float =>
        if bytes.size >= 8 then some (acc.push (.lit (decodeUInt64LE bytes 0) ty)) else none
      | .uint32 | .float32 =>
        if bytes.size >= 4 then some (acc.push (.lit (decodeUInt32LE bytes 0) ty)) else none
      | .uint16 =>
        if bytes.size >= 2 then some (acc.push (.lit (decodeUInt16LE bytes 0) ty)) else none
      | .uint8 =>
        if bytes.size >= 1 then some (acc.push (.lit (bytes.getD 0 0).toUInt64 ty)) else none
    | .scalarCtor cidx numUsize _ slots, .ctor ci #[] usizeArgs scalarArgs =>
      if ci != cidx || usizeArgs.size != numUsize then none
      else Id.run do
        let mut out := acc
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
              out := out.push (.lit (decodeUInt16LE scalarArgs off) .uint16)
            | .uint32 | .float32 =>
              if off + 4 > scalarArgs.size then return none
              out := out.push (.lit (decodeUInt32LE scalarArgs off) slot.ty)
            | .uint64 | .float =>
              if off + 8 > scalarArgs.size then return none
              out := out.push (.lit (decodeUInt64LE scalarArgs off) slot.ty)
            | .usize => return none
        return some out
    | .optionShape inner, .ctor 1 objArgs #[] #[] =>
      if objArgs.size == 1 then
        goArg inner objArgs[0]! (acc.push (.lit 1 .uint8))
      else none
    | .objCtor cidx childShapes, .ctor ci objArgs #[] #[] =>
      if ci != cidx || objArgs.size != childShapes.size then none
      else Id.run do
        let mut out := acc
        for h : i in 0...childShapes.size do
          let some next := goArg childShapes[i] objArgs[i]! out | return none
          out := next
        return some out
    | _, _ => none

private structure CalleeScan where
  defs : Std.HashMap FVarId (LetValue .impure) := {}
  uses : Std.HashMap FVarId Nat := {}
  /-- Writes `(isUsize, wordIdx, byteOffset, valFVar, ty)` targeting each `FVarId`. -/
  scalarWrites : Std.HashMap FVarId (Array (Bool × Nat × Nat × FVarId × UnboxScalarTy)) := {}
  /-- Join points by `FVarId`. -/
  jps : Std.HashMap FVarId (FunDecl .impure) := {}
  /-- Map from `jp` parameter `FVarId` to `(jpId, paramIdx)`. -/
  jpParamOwner : Std.HashMap FVarId (FVarId × Nat) := {}
  /-- Incoming `jmp` argument lists per `jpId`. -/
  jmpArgs : Std.HashMap FVarId (Array (Array (Arg .impure))) := {}
  /-- All non-tail-call `.return r` variables. -/
  returns : Array FVarId := #[]

private partial def scanCalleeCode (selfName : Name) (knownShared : FVarIdSet) (code : Code .impure) : CalleeScan :=
  go code {}
where
  bump (m : Std.HashMap FVarId Nat) (x : FVarId) : Std.HashMap FVarId Nat :=
    m.insert x (m.getD x 0 + 1)

  bumpArg (m : Std.HashMap FVarId Nat) (a : Arg .impure) : Std.HashMap FVarId Nat :=
    match a with | .fvar x => bump m x | .erased => m

  go (c : Code .impure) (st : CalleeScan) : CalleeScan :=
    match c with
    | .let ld (.return r) =>
      let isSelfTail :=
        if r == ld.fvarId then
          match ld.value with
          | .fap fn _ => fn == selfName
          | _ => false
        else false
      if isSelfTail then
        -- Self-tail-call: does not produce a `return` value, jumps to `_start`.
        let uses := match ld.value with
          | .fap _ args => args.foldl bumpArg st.uses
          | _ => st.uses
        { st with defs := st.defs.insert ld.fvarId ld.value, uses }
      else
        -- Regular let followed by return.
        let st := recordLet ld st
        { st with uses := bump st.uses r, returns := st.returns.push r }
    | .let ld k =>
      go k (recordLet ld st)
    | .jp jd k =>
      let jpParamOwner := Id.run do
        let mut m := st.jpParamOwner
        for h : i in 0...jd.params.size do
          m := m.insert jd.params[i].fvarId (jd.fvarId, i)
        return m
      let st := { st with jps := st.jps.insert jd.fvarId jd, jpParamOwner }
      let st := go jd.value st
      go k st
    | .jmp j args =>
      let uses := args.foldl bumpArg st.uses
      let prev := st.jmpArgs.getD j #[]
      { st with uses, jmpArgs := st.jmpArgs.insert j (prev.push args) }
    | .cases cs =>
      if knownShared.contains cs.discr then
        match StackAlloc.splitBoolCases cs with
        | some (_, trueBr) => go trueBr st
        | none =>
          let st := { st with uses := bump st.uses cs.discr }
          cs.alts.foldl (init := st) fun acc alt => go alt.getCode acc
      else
        let st := { st with uses := bump st.uses cs.discr }
        cs.alts.foldl (init := st) fun acc alt => go alt.getCode acc
    | .oset x _ y k =>
      go k { st with uses := bumpArg (bump st.uses x) y }
    | .uset x i y k =>
      let prev := st.scalarWrites.getD x #[]
      let w := (true, i, 0, y, UnboxScalarTy.usize)
      go k { st with uses := bump st.uses y, scalarWrites := st.scalarWrites.insert x (prev.push w) }
    | .sset x i off y ty k =>
      let st := match UnboxScalarTy.ofImpureType? ty with
        | some sty =>
          let prev := st.scalarWrites.getD x #[]
          { st with scalarWrites := st.scalarWrites.insert x (prev.push (false, i, off, y, sty)) }
        | none => { st with uses := bump st.uses x }
      go k { st with uses := bump st.uses y }
    | .inc x _ _ persistent k =>
      if persistent then go k st else go k { st with uses := bump st.uses x }
    | .setTag x _ k | .dec x _ _ _ _ k | .del x k =>
      go k { st with uses := bump st.uses x }
    | .return r =>
      { st with uses := bump st.uses r, returns := st.returns.push r }
    | .unreach _ => st

  recordLet (ld : LetDecl .impure) (st : CalleeScan) : CalleeScan :=
    let defs := st.defs.insert ld.fvarId ld.value
    let uses := match ld.value with
      | .oproj _ y | .uproj _ y | .sproj _ _ y | .reset _ y | .isShared y | .box _ y | .unbox y =>
        bump st.uses y
      | .ctor _ args | .fap _ args | .pap _ args => args.foldl bumpArg st.uses
      | .fvar f args | .reuse f _ _ args => args.foldl bumpArg (bump st.uses f)
      | .lit _ | .erased => st.uses
    { st with defs, uses }

private structure CallerCheckState where
  virt : Std.HashMap FVarId (Array Nat) := {}
  reads : Std.HashMap FVarId Nat := {}
  knownShared : FVarIdSet := {}
  knownErased : FVarIdSet := {}
  jpShared : Std.HashMap FVarId (Array Bool) := {}
  jpErased : Std.HashMap FVarId (Array Bool) := {}
  optionTags : Std.HashMap FVarId Nat := {}
  ctorCons : FVarIdSet := {}

private def findScalarSlotIdx? (slots : Array ScalarFieldSlot) (isUsize : Bool) (wIdx bOff : Nat)
    (ty : UnboxScalarTy) : Option Nat := Id.run do
  for h : i in 0...slots.size do
    let s := slots[i]
    if s.isUsize == isUsize && s.wordIdx == wIdx && s.byteOffset == bOff && s.ty == ty then
      return some i
  return none

/-- Analyze a caller declaration `decl` and return all non-escaping calls to `___unbox` callees
    whose return values can be lowered to direct C struct locals with zero heap allocation.
    When `allowCtorForwarding` is `true`, virtual subtrees may be passed to `.ctor` allocations
    (recorded in `ctorConsumers`) or directly returned (verified by `buildCalleePlan`). -/
partial def analyzeCallerUnboxCalls (env : Environment) (decl : Decl .impure)
    (skipCallIds : FVarIdSet := {}) (allowCtorForwarding : Bool := false) :
    Array CallerUnboxCall := Id.run do
  if isBoxedName decl.name then return #[]
  let .code code := decl.value | return #[]
  let calls := collectCalls env code #[]
  let mut out : Array CallerUnboxCall := #[]
  for (callId, calleeName, shape) in calls do
    if skipCallIds.contains callId then continue
    if let some (virtVars, leafReads, knownShared, knownErased, optionTagLeaves, virtSubtreeMap, ctorConsumers) :=
        verifyNonEscaping callId shape code allowCtorForwarding then
      out := out.push {
        callLetId := callId, calleeName, shape, virtVars, leafReads,
        knownShared, knownErased, optionTagLeaves, virtSubtreeMap, ctorConsumers
      }
  return out
where
  collectCalls (env : Environment) (c : Code .impure)
      (acc : Array (FVarId × Name × UnboxReturnShape)) :
      Array (FVarId × Name × UnboxReturnShape) :=
    match c with
    | .let ld (.return r) =>
      let isSelfTail :=
        if r == ld.fvarId then
          match ld.value with
          | .fap fn _ => fn == decl.name
          | _ => false
        else false
      if isSelfTail then
        acc
      else
        match ld.value with
        | .fap fn _ =>
          match getUnboxReturnShape? env fn with
          | some shape => acc.push (ld.fvarId, fn, shape)
          | none => acc
        | _ => acc
    | .let ld k =>
      let acc := match ld.value with
        | .fap fn _ =>
          match getUnboxReturnShape? env fn with
          | some shape => acc.push (ld.fvarId, fn, shape)
          | none => acc
        | _ => acc
      collectCalls env k acc
    | .jp jd k => collectCalls env k (collectCalls env jd.value acc)
    | .cases cs => cs.alts.foldl (init := acc) fun a alt => collectCalls env alt.getCode a
    | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) .. | .setTag (k := k) ..
    | .inc (k := k) .. | .dec (k := k) .. | .del (k := k) .. => collectCalls env k acc
    | .return .. | .jmp .. | .unreach .. => acc

  argClean (virt : Std.HashMap FVarId (Array Nat)) (a : Arg .impure) : Bool :=
    match a with | .fvar x => !virt.contains x | .erased => true

  checkCode (callId : FVarId) (shape : UnboxReturnShape) (allowCtorFwd : Bool) (c : Code .impure)
      (st : CallerCheckState) : Bool × CallerCheckState :=
    match c with
    | .let ld k =>
      if ld.fvarId == callId then
        checkCode callId shape allowCtorFwd k st
      else
        let (ok, st') := match ld.value with
          | .oproj i x =>
            match st.virt[x]? with
            | some π =>
              match shape.subShape? π with
              | some (.objCtor _ fields) =>
                if i < fields.size then
                  (true, { st with virt := st.virt.insert ld.fvarId (π.push i) })
                else (false, st)
              | some (.optionShape _) =>
                if i == 0 then
                  (true, { st with virt := st.virt.insert ld.fvarId (π.push 0) })
                else (false, st)
              | _ => (false, st)
            | none => (true, st)
          | .unbox x =>
            match st.virt[x]? with
            | some π =>
              match shape.subShape? π, shape.leafBaseIndex? π with
              | some (.boxedScalar sty), some leafIdx =>
                if UnboxScalarTy.ofImpureType? ld.type == some sty then
                  (true, { st with reads := st.reads.insert ld.fvarId leafIdx })
                else (false, st)
              | _, _ => (false, st)
            | none => (true, st)
          | .sproj n off x =>
            match st.virt[x]? with
            | some π =>
              match shape.subShape? π, shape.leafBaseIndex? π, UnboxScalarTy.ofImpureType? ld.type with
              | some (.scalarCtor _ _ _ slots), some baseIdx, some sty =>
                match findScalarSlotIdx? slots false n off sty with
                | some j => (true, { st with reads := st.reads.insert ld.fvarId (baseIdx + j) })
                | none => (false, st)
              | _, _, _ => (false, st)
            | none => (true, st)
          | .uproj i x =>
            match st.virt[x]? with
            | some π =>
              match shape.subShape? π, shape.leafBaseIndex? π with
              | some (.scalarCtor _ _ _ slots), some baseIdx =>
                match findScalarSlotIdx? slots true i 0 .usize with
                | some j => (true, { st with reads := st.reads.insert ld.fvarId (baseIdx + j) })
                | none => (false, st)
              | _, _ => (false, st)
            | none => (true, st)
          | .isShared x =>
            if st.virt.contains x then
              -- Statically fold `isShared` on a virtual unboxed struct to `Bool.true` (never reuse).
              (true, { st with knownShared := st.knownShared.insert ld.fvarId })
            else
              (true, st)
          | .ctor _ args =>
            if args.all (argClean st.virt) then
              (true, st)
            else if allowCtorFwd then
              let allVirtValid := args.all fun a =>
                match a with
                | .fvar y =>
                  match st.virt[y]? with
                  | none => true
                  | some π => (shape.subShape? π).isSome
                | .erased => true
              if allVirtValid then
                (true, { st with ctorCons := st.ctorCons.insert ld.fvarId })
              else
                (false, st)
            else
              (false, st)
          | .reset _ x | .box _ x => (!st.virt.contains x, st)
          | .fap _ args | .pap _ args => (args.all (argClean st.virt), st)
          | .fvar f args | .reuse f _ _ args =>
            (!st.virt.contains f && args.all (argClean st.virt), st)
          | .lit _ | .erased => (true, st)
        if !ok then (false, st')
        else checkCode callId shape allowCtorFwd k st'
    | .jp jd k =>
      let (okK, st1) := checkCode callId shape allowCtorFwd k st
      if !okK then (false, st1)
      else
        let (ksBody, keBody) := Id.run do
          let mut ks := st1.knownShared
          let mut ke := st1.knownErased
          if let some flags := st1.jpShared[jd.fvarId]? then
            for h : i in 0...jd.params.size do
              if flags.getD i false then
                ks := ks.insert jd.params[i].fvarId
          if let some flags := st1.jpErased[jd.fvarId]? then
            for h : i in 0...jd.params.size do
              if flags.getD i false then
                ke := ke.insert jd.params[i].fvarId
          return (ks, ke)
        let stBody := { st1 with
          knownShared := ksBody
          knownErased := keBody
          jpShared := st1.jpShared.erase jd.fvarId
          jpErased := st1.jpErased.erase jd.fvarId
        }
        checkCode callId shape allowCtorFwd jd.value stBody
    | .jmp j args =>
      if !args.all (argClean st.virt) then
        (false, st)
      else
        let curShared := args.map fun
          | .fvar x => st.knownShared.contains x
          | .erased => false
        let mergedShared := match st.jpShared[j]? with
          | none => curShared
          | some prev => prev.mapIdx fun i b => b && curShared.getD i false
        let curErased := args.map fun
          | .erased => true
          | .fvar x => st.knownErased.contains x
        let mergedErased := match st.jpErased[j]? with
          | none => curErased
          | some prev => prev.mapIdx fun i b => b && curErased.getD i false
        (true, { st with
          jpShared := st.jpShared.insert j mergedShared
          jpErased := st.jpErased.insert j mergedErased
        })
    | .cases cs =>
      if let some π := st.virt[cs.discr]? then
        -- Allow `cases` on a virtual `.optionShape` var by inspecting its `uint8` tag leaf!
        match shape.subShape? π, shape.leafBaseIndex? π with
        | some (.optionShape _), some tagIdx =>
          let st0 := { st with optionTags := st.optionTags.insert cs.discr tagIdx }
          cs.alts.foldl (init := (true, st0)) fun (ok, acc) alt =>
            if !ok then (false, acc) else checkCode callId shape allowCtorFwd alt.getCode acc
        | _, _ => (false, st)
      else if st.knownShared.contains cs.discr then
        match StackAlloc.splitBoolCases cs with
        | some (_, trueBr) => checkCode callId shape allowCtorFwd trueBr st
        | none => (false, st)
      else
        cs.alts.foldl (init := (true, st)) fun (ok, acc) alt =>
          if !ok then (false, acc) else checkCode callId shape allowCtorFwd alt.getCode acc
    | .oset x _ y k =>
      if st.virt.contains x || !argClean st.virt y then (false, st)
      else checkCode callId shape allowCtorFwd k st
    | .uset x _ y k | .sset x _ _ y _ k =>
      if st.virt.contains x || st.virt.contains y then (false, st)
      else checkCode callId shape allowCtorFwd k st
    | .setTag x _ k =>
      if st.virt.contains x then (false, st) else checkCode callId shape allowCtorFwd k st
    | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k =>
      -- RC ops on virtual vars in `shape` (and `del` on dead `knownErased` tokens) are safe to elide.
      checkCode callId shape allowCtorFwd k st
    | .return r =>
      if st.virt.contains r then
        (allowCtorFwd, st)
      else
        (true, st)
    | .unreach _ => (true, st)

  verifyNonEscaping (callId : FVarId) (shape : UnboxReturnShape) (code : Code .impure)
      (allowCtorFwd : Bool) :
      Option (FVarIdSet × Std.HashMap FVarId Nat × FVarIdSet × FVarIdSet ×
              Std.HashMap FVarId Nat × Std.HashMap FVarId (UnboxReturnShape × Nat) × FVarIdSet) :=
    let initSt : CallerCheckState := { virt := ({} : Std.HashMap FVarId (Array Nat)).insert callId #[] }
    let (ok, st) := checkCode callId shape allowCtorFwd code initSt
    if !ok then none
    else
      let vSet := st.virt.fold (init := ({} : FVarIdSet)) fun acc k _ => acc.insert k
      let subMap := st.virt.fold (init := ({} : Std.HashMap FVarId (UnboxReturnShape × Nat))) fun acc fv π =>
        match shape.subShape? π, shape.leafBaseIndex? π with
        | some sub, some baseIdx => acc.insert fv (sub, baseIdx)
        | _, _ => acc
      some (vSet, st.reads, st.knownShared, st.knownErased, st.optionTags, subMap, st.ctorCons)

/-- Verify that every return path of `decl` produces `shape` without heap allocation, and build
    the `CalleeUnboxPlan` for `EmitC`. Returns `none` if any return path cannot be unboxed. -/
partial def buildCalleePlan (env : Environment) (decl : Decl .impure) (shape : UnboxReturnShape)
    (skipCallerCallIds : FVarIdSet := {}) : Option CalleeUnboxPlan := do
  let .code code := decl.value | none
  -- First discover caller unbox calls inside `decl` (including `isShared` folding & subtree forwarding).
  let candCalls := analyzeCallerUnboxCalls env decl skipCallerCallIds (allowCtorForwarding := true)
  let mut allKnownShared : FVarIdSet := {}
  let mut virtSubtreeOwner : Std.HashMap FVarId (FVarId × UnboxReturnShape × Nat) := {}
  for uc in candCalls do
    for fv in uc.knownShared do
      allKnownShared := allKnownShared.insert fv
    for (fv, (sub, baseIdx)) in uc.virtSubtreeMap do
      virtSubtreeOwner := virtSubtreeOwner.insert fv (uc.callLetId, sub, baseIdx)
  let scan := scanCalleeCode decl.name allKnownShared code
  if scan.returns.isEmpty then none
  let mut worklist : Array FVarId := scan.returns
  let mut unboxedJpParams : FVarIdSet := {}
  let mut visitedRoots : FVarIdSet := {}
  let mut elidedLets : FVarIdSet := {}
  let mut elidedScalarWrites : FVarIdSet := {}
  let mut forwardedCalls : Std.HashMap FVarId Name := {}
  let mut retExprs : Std.HashMap FVarId UnboxRetExpr := {}
  let mut hasDirectUnbox : Bool := false
  let mut idx : Nat := 0
  while idx < worklist.size do
    let r := worklist[idx]!
    idx := idx + 1
    if visitedRoots.contains r then continue
    visitedRoots := visitedRoots.insert r
    -- Case 1: `r` is a `jp` parameter used ONLY as a return / forwarded `jp` arg.
    if let some (jpId, pIdx) := scan.jpParamOwner[r]? then
      let some jd := scan.jps[jpId]? | none
      if StackAlloc.codeJumpsTo jpId jd.value then none
      if scan.uses.getD r 0 != 1 then none
      let some incoming := scan.jmpArgs[jpId]? | none
      if incoming.isEmpty then none
      unboxedJpParams := unboxedJpParams.insert r
      retExprs := retExprs.insert r (.structVar r)
      for jArgs in incoming do
        let some (.fvar argFv) := jArgs[pIdx]? | none
        worklist := worklist.push argFv
      continue
    -- Case 2: `r` is a forwarded call to another `___unbox` callee with the exact same `shape`.
    if let some (.fap callee _) := scan.defs[r]? then
      let calleeSameShape :=
        callee == decl.name || getUnboxReturnShape? env callee == some shape
      if calleeSameShape && scan.uses.getD r 0 == 1 then
        forwardedCalls := forwardedCalls.insert r callee
        retExprs := retExprs.insert r (.structVar r)
        hasDirectUnbox := true
        continue
    -- Case 3: `r` is a `SimpleGroundExpr`, local `.ctor`/`.box` tree, `scalarCtor`, or `callLeaf` subtree.
    let (leaves, elidL, elidSW, didDirect) ← matchSubtree env scan virtSubtreeOwner shape r #[] #[] #[] false
    if didDirect then hasDirectUnbox := true
    retExprs := retExprs.insert r (.leaves leaves)
    for fv in elidL do
      elidedLets := elidedLets.insert fv
    for fv in elidSW do
      elidedScalarWrites := elidedScalarWrites.insert fv
  -- Avoid unboxing pure identity/forwarding functions that never construct or forward an unboxed value.
  if !hasDirectUnbox then none
  -- If any candidate call with `knownShared` was dropped (e.g. forwarded or non-elided ctor),
  -- re-run excluding those calls so `scanCalleeCode`'s `allKnownShared` matches `EmitC`'s
  -- `unboxKnownShared` 1-to-1 (preventing `emitJmp` from reaching a skipped `jmp` branch).
  let droppedWithShared := candCalls.filter fun uc =>
    !uc.knownShared.isEmpty &&
    (forwardedCalls.contains uc.callLetId || !uc.ctorConsumers.all (elidedLets.contains ·))
  if !droppedWithShared.isEmpty then
    let nextSkip := droppedWithShared.foldl (init := skipCallerCallIds) fun s uc => s.insert uc.callLetId
    return ← buildCalleePlan env decl shape nextSkip
  -- Keep only caller calls that don't overlap `forwardedCalls` and whose `ctorConsumers` were ALL elided.
  let activeCallerCalls := candCalls.filter fun uc =>
    !forwardedCalls.contains uc.callLetId &&
    uc.ctorConsumers.all (elidedLets.contains ·)
  -- Verify that every `callLeaf` referenced in `retExprs` belongs to an active caller call!
  let activeCallIdSet := activeCallerCalls.foldl (init := ({} : FVarIdSet)) fun s uc => s.insert uc.callLetId
  for (_, re) in retExprs do
    if let .leaves vals := re then
      for leaf in vals do
        if let .callLeaf cid _ := leaf then
          if !activeCallIdSet.contains cid then none
  return {
    shape
    elidedLets
    elidedScalarWrites
    forwardedCalls
    unboxedJpParams
    retExprs
    callerCalls := activeCallerCalls
  }
where
  matchSubtree (env : Environment) (scan : CalleeScan)
      (virtSubtreeOwner : Std.HashMap FVarId (FVarId × UnboxReturnShape × Nat))
      (sub : UnboxReturnShape) (v : FVarId)
      (accLeaves : Array UnboxLeafExpr) (accElidL : Array FVarId) (accElidSW : Array FVarId)
      (accDirect : Bool) :
      Option (Array UnboxLeafExpr × Array FVarId × Array FVarId × Bool) := do
    -- `.unitVal` carries 0 scalar leaves; accept any `FVarId` (param, `ctor_0`, etc.).
    if sub == .unitVal then
      let elidL :=
        match scan.defs[v]? with
        | some (.ctor info #[]) =>
          if info.cidx == 0 && !info.isRef && scan.uses.getD v 0 == 1 then accElidL.push v else accElidL
        | _ => accElidL
      return (accLeaves, elidL, accElidSW, accDirect)
    -- Check if `v` is a virtual subtree from an inner `CallerUnboxCall` with matching shape!
    if let some (cid, vShape, baseIdx) := virtSubtreeOwner[v]? then
      if vShape == sub then
        let mut leaves := accLeaves
        for i in 0...sub.leafCount do
          leaves := leaves.push (.callLeaf cid (baseIdx + i))
        return (leaves, accElidL, accElidSW, true)
    match scan.defs[v]? with
    | none =>
      -- Parameter (e.g. `b__0 : Option (UInt16 × Bool)` at loop exit): runtime zero-alloc unpack!
      return (accLeaves.push (.unpackObj v sub), accElidL, accElidSW, accDirect)
    | some defVal =>
      let canElide := scan.uses.getD v 0 == 1
      match defVal with
      | .fap constFn #[] =>
        if !isSimpleGroundDecl env constFn then
          return (accLeaves.push (.unpackObj v sub), accElidL, accElidSW, accDirect)
        let g ← getSimpleGroundExprWithResolvedRefs env constFn
        let gLeaves ← extractGroundLeaves env sub g
        let elidL := if canElide then accElidL.push v else accElidL
        return (accLeaves ++ gLeaves, elidL, accElidSW, true)
      | .box bty scalarVal =>
        match sub with
        | .boxedScalar sty =>
          if UnboxScalarTy.ofImpureType? bty != some sty then none
          if !canElide then
            return (accLeaves.push (.unpackObj v sub), accElidL, accElidSW, accDirect)
          return (accLeaves.push (.fvar scalarVal), accElidL.push v, accElidSW, true)
        | _ => none
      | .ctor info args =>
        match sub with
        | .optionShape inner =>
          if info.cidx == 0 && !info.isRef && args.isEmpty then
            -- `Option.none`: tag = 0, payload leaves zero-initialized
            let zeros := inner.flatten.map fun ty => UnboxLeafExpr.lit 0 ty
            let elidL := if canElide then accElidL.push v else accElidL
            return (accLeaves.push (.lit 0 .uint8) ++ zeros, elidL, accElidSW, true)
          else if info.cidx == 1 && info.size == 1 && info.usize == 0 && info.ssize == 0 && args.size == 1 then
            -- `Option.some ch`: tag = 1, followed by `inner` leaves
            if !canElide then
              return (accLeaves.push (.unpackObj v sub), accElidL, accElidSW, accDirect)
            let .fvar ch := args[0]! | none
            matchSubtree env scan virtSubtreeOwner inner ch (accLeaves.push (.lit 1 .uint8)) (accElidL.push v) accElidSW true
          else
            none
        | .objCtor cidx childShapes =>
          if info.cidx != cidx || info.size != childShapes.size || info.usize != 0 || info.ssize != 0 then
            none
          if args.size != childShapes.size then none
          if !canElide then
            return (accLeaves.push (.unpackObj v sub), accElidL, accElidSW, accDirect)
          let mut leaves := accLeaves
          let mut elidL := accElidL.push v
          let mut elidSW := accElidSW
          let mut dir := true
          for h : i in 0...childShapes.size do
            match args[i]! with
            | .fvar ch =>
              let (l', eL', eSW', d') ← matchSubtree env scan virtSubtreeOwner childShapes[i] ch leaves elidL elidSW dir
              leaves := l'; elidL := eL'; elidSW := eSW'; dir := d'
            | .erased =>
              if childShapes[i] == .unitVal then pure () else none
          return (leaves, elidL, elidSW, dir)
        | .scalarCtor cidx numUsize ssize slots =>
          if info.cidx != cidx || info.size != 0 || info.usize != numUsize || info.ssize != ssize then
            none
          if !args.isEmpty then none
          if !canElide then
            return (accLeaves.push (.unpackObj v sub), accElidL, accElidSW, accDirect)
          let writes := scan.scalarWrites.getD v #[]
          if writes.size != slots.size then none
          let mut leaves := accLeaves
          for slot in slots do
            let matching := writes.filter fun (isU, wIdx, bOff, _, ty) =>
              isU == slot.isUsize && wIdx == slot.wordIdx && bOff == slot.byteOffset && ty == slot.ty
            if matching.size != 1 then none
            let (_, _, _, valFv, _) := matching[0]!
            leaves := leaves.push (.fvar valFv)
          return (leaves, accElidL.push v, accElidSW.push v, true)
        | .mixedCtor cidx childShapes numUsize ssize slots =>
          if info.cidx != cidx || info.size != childShapes.size || info.usize != numUsize || info.ssize != ssize then
            none
          if args.size != childShapes.size then none
          if !canElide then
            return (accLeaves.push (.unpackObj v sub), accElidL, accElidSW, accDirect)
          let writes := scan.scalarWrites.getD v #[]
          if writes.size != slots.size then none
          let mut leaves := accLeaves
          let mut elidL := accElidL.push v
          let mut elidSW := accElidSW
          let mut dir := true
          for h : i in 0...childShapes.size do
            match args[i]! with
            | .fvar ch =>
              let (l', eL', eSW', d') ← matchSubtree env scan virtSubtreeOwner childShapes[i] ch leaves elidL elidSW dir
              leaves := l'; elidL := eL'; elidSW := eSW'; dir := d'
            | .erased =>
              if childShapes[i] == .unitVal then pure () else none
          for slot in slots do
            let matching := writes.filter fun (isU, wIdx, bOff, _, ty) =>
              isU == slot.isUsize && wIdx == slot.wordIdx && bOff == slot.byteOffset && ty == slot.ty
            if matching.size != 1 then none
            let (_, _, _, valFv, _) := matching[0]!
            leaves := leaves.push (.fvar valFv)
          return (leaves, elidL, elidSW.push v, dir)
        | .boxedScalar _ | .unitVal => none
      | _ => none

private def monoParamTypesForArity (type : Expr) : Nat → Array Expr
  | 0 => #[]
  | n + 1 =>
    match type with
    | .forallE _ d b _ => #[d] ++ monoParamTypesForArity b n
    | _ => #[]

/-- Infer `UnboxReturnShape` for each parameter whose mono type is marked `@[value_type]`. -/
def analyzeUnboxParamShapes (env : Environment) (decl : Decl .impure) :
    CoreM (Array (Option UnboxReturnShape)) := do
  let paramTys? : Option (Array Expr) ← match ← getMonoDecl? decl.name with
    | some md =>
      if md.params.size == decl.params.size then
        pure (some (md.params.map (·.type)))
      else
        pure (some (monoParamTypesForArity md.type decl.params.size))
    | none =>
      pure ((monoTypeExt.find? env decl.name).map fun t => monoParamTypesForArity t decl.params.size)
  let some paramTys := paramTys? | return Array.replicate decl.params.size none
  let mut out : Array (Option UnboxReturnShape) := Array.emptyWithCapacity decl.params.size
  for h : i in 0...decl.params.size do
    let p := decl.params[i]
    if !p.type.isObj then
      out := out.push none
    else
      let some pTy := paramTys[i]? | out := out.push none; continue
      let pTy := pTy.consumeMData
      let .const tyName _ := pTy.getAppFn.consumeMData | out := out.push none; continue
      if isValueType env tyName then
        let shape? ← monoTypeToUnboxShape? pTy 0
        out := out.push shape?
      else
        out := out.push none
  return out

/-- Scalarization plan for `@[value_type]` parameters, local constructors, and `jp` loop params. -/
structure ValueTypeLowering where
  /-- Local C struct declarations `(structName, cVarName)` to emit at function entry. -/
  locals : Array (String × String) := #[]
  /-- Virtual `FVarId`s whose definitions and RC ops are elided. -/
  virtVars : FVarIdSet := {}
  /-- Scalar field reads (`sproj`/`uproj`/`unbox`) mapped to `(cVar, leafIdx)`. -/
  leafReads : Std.HashMap FVarId ((Sum FVarId String) × Nat) := {}
  /-- Local `ctor` initializations mapped to `(cVarName, shape, leafExprs)`. -/
  ctorInits : Std.HashMap FVarId (String × UnboxReturnShape × Array UnboxLeafExpr) := {}
  /-- `sset`/`uset` targets elided because the owning `scalarCtor` is scalarized. -/
  elidedScalarWrites : FVarIdSet := {}
  /-- Virtual `FVarId`s mapped to `(cVar, shape, baseLeafIdx, isRoot)` for direct by-value passing. -/
  structRefs : Std.HashMap FVarId ((Sum FVarId String) × UnboxReturnShape × Nat × Bool) := {}
  /-- `jp` parameters lowered to `shape.structName` by value. -/
  jpParamShapes : Std.HashMap FVarId UnboxReturnShape := {}
  /-- Unique `UnboxReturnShape`s whose C typedefs must be emitted. -/
  usedShapes : Array UnboxReturnShape := #[]
  deriving Inhabited

/-- Returns `true` if `code` contains any call to `target`. -/
private partial def codeCallsDecl (target : Name) (c : Code .impure) : Bool :=
  match c with
  | .let ld k =>
    let hit := match ld.value with
      | .fap fn _ | .pap fn _ => fn == target
      | _ => false
    hit || codeCallsDecl target k
  | .jp jd k => codeCallsDecl target jd.value || codeCallsDecl target k
  | .cases cs => cs.alts.any fun alt => codeCallsDecl target alt.getCode
  | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) .. | .setTag (k := k) ..
  | .inc (k := k) .. | .dec (k := k) .. | .del (k := k) .. => codeCallsDecl target k
  | .jmp .. | .return .. | .unreach .. => false

/-- Infer a pure `scalarCtor` `UnboxReturnShape` from an impure `CtorInfo` + `scalarWrites`. -/
private def inferLocalScalarShape? (info : CtorInfo)
    (writes : Array (Bool × Nat × Nat × FVarId × UnboxScalarTy)) :
    Option (UnboxReturnShape × Array UnboxLeafExpr) :=
  if info.size != 0 || (info.usize == 0 && info.ssize == 0) then none
  else if writes.isEmpty || writes.size > maxUnboxFields then none
  else
    let sorted := writes.qsort fun (isU1, w1, b1, _, _) (isU2, w2, b2, _, _) =>
      if isU1 != isU2 then isU1
      else if w1 != w2 then w1 < w2
      else b1 < b2
    let slots := sorted.map fun (isU, wIdx, bOff, _, ty) =>
      ({ isUsize := isU, wordIdx := wIdx, byteOffset := bOff, ty } : ScalarFieldSlot)
    let leaves := sorted.map fun (_, _, _, fv, _) => UnboxLeafExpr.fvar fv
    some (.scalarCtor info.cidx info.usize info.ssize slots, leaves)

/--
Analyze `@[value_type]` parameters and non-escaping local pure-scalar constructors
(and matching `jp` loop params) in `decl` so they lower to plain C99 value structs with
zero `lean_object` header or RC.
-/
partial def analyzeValueTypeLowering (env : Environment) (decl : Decl .impure)
    (paramShapes : Array (Option UnboxReturnShape) := #[])
    (skipIds : FVarIdSet := {}) : ValueTypeLowering := Id.run do
  if isBoxedName decl.name then return {}
  let .code code := decl.value | return {}
  let scan := scanCalleeCode decl.name {} code
  -- Map each scalarized `FVarId` to `(cVar, fullShape, path, baseLeafIdx)`.
  let mut virtMap : Std.HashMap FVarId ((Sum FVarId String) × UnboxReturnShape × Array Nat × Nat) := {}
  let mut usedShapes : Array UnboxReturnShape := #[]
  let mut locals : Array (String × String) := #[]
  let mut ctorInits : Std.HashMap FVarId (String × UnboxReturnShape × Array UnboxLeafExpr) := {}
  let mut elidedScalarWrites : FVarIdSet := {}
  let mut jpParamShapes : Std.HashMap FVarId UnboxReturnShape := {}
  let addShape (arr : Array UnboxReturnShape) (sh : UnboxReturnShape) : Array UnboxReturnShape :=
    if arr.any (fun s => s.structName == sh.structName) then arr else arr.push sh
  -- Helper: check if every use of a root value-type variable `v` (with shape `sh`) is non-escaping.
  let rec usesNonEscaping (sh : UnboxReturnShape) (c : Code .impure)
      (virt : Std.HashMap FVarId (Array Nat))
      (allowedJpParams : FVarIdSet := {})
      (allowedReturn : Bool := false)
      (allowScalarWrites : Bool := false) : Bool :=
    match c with
    | .let ld k =>
      let (ok, virt') := match ld.value with
        | .oproj i x =>
          match virt[x]? with
          | some π =>
            match sh.subShape? π with
            | some (.objCtor _ fs) | some (.mixedCtor _ fs _ _ _) =>
              if i < fs.size then (true, virt.insert ld.fvarId (π.push i)) else (false, virt)
            | _ => (false, virt)
          | none => (true, virt)
        | .sproj _ _ x | .uproj _ x | .unbox x => (true, virt)
        | .fap fn args =>
          let usig? := getUnboxSig? env fn
          let ok := Id.run do
            for h : j in 0...args.size do
              if let .fvar y := args[j] then
                if let some π := virt[y]? then
                  match usig?.bind (fun s => s.paramShapes[j]?.join), sh.subShape? π with
                  | some pSh, some ySh =>
                    if pSh != ySh then return false
                  | _, _ => return false
            return true
          (ok, virt)
        | .ctor _ args =>
          let hasV := args.any fun a => match a with | .fvar y => virt.contains y | .erased => false
          (!hasV, virt)
        | .reset _ x | .box _ x | .isShared x => (!virt.contains x, virt)
        | .pap _ args =>
          let hasV := args.any fun a => match a with | .fvar y => virt.contains y | .erased => false
          (!hasV, virt)
        | .fvar f args | .reuse f _ _ args =>
          (!virt.contains f && !args.any (fun a => match a with | .fvar y => virt.contains y | .erased => false), virt)
        | .lit _ | .erased => (true, virt)
      if !ok then false else usesNonEscaping sh k virt' allowedJpParams allowedReturn allowScalarWrites
    | .jp jd k =>
      usesNonEscaping sh k virt allowedJpParams allowedReturn allowScalarWrites &&
      usesNonEscaping sh jd.value virt allowedJpParams allowedReturn allowScalarWrites
    | .jmp j args =>
      match scan.jps[j]? with
      | none => !args.any fun a => match a with | .fvar y => virt.contains y | .erased => false
      | some jd => Id.run do
        for h : i in 0...args.size do
          if let .fvar y := args[i] then
            if let some π := virt[y]? then
              match jd.params[i]? with
              | some jp =>
                if !allowedJpParams.contains jp.fvarId || sh.subShape? π != some sh then
                  return false
              | none => return false
        return true
    | .cases cs =>
      !virt.contains cs.discr && cs.alts.all fun alt => usesNonEscaping sh alt.getCode virt allowedJpParams allowedReturn allowScalarWrites
    | .oset x _ y k =>
      !virt.contains x && (match y with | .fvar yf => !virt.contains yf | .erased => true) &&
      usesNonEscaping sh k virt allowedJpParams allowedReturn allowScalarWrites
    | .uset x _ y k | .sset x _ _ y _ k =>
      if allowScalarWrites && virt.contains x && !virt.contains y then
        usesNonEscaping sh k virt allowedJpParams allowedReturn allowScalarWrites
      else
        !virt.contains x && !virt.contains y && usesNonEscaping sh k virt allowedJpParams allowedReturn allowScalarWrites
    | .setTag x _ k => !virt.contains x && usesNonEscaping sh k virt allowedJpParams allowedReturn allowScalarWrites
    | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k => usesNonEscaping sh k virt allowedJpParams allowedReturn allowScalarWrites
    | .return r => allowedReturn || !virt.contains r
    | .unreach _ => true
  -- 1. Seed `@[value_type]` parameters (only when emitting `<fn>___unbox`).
  for h : i in 0...decl.params.size do
    if let some (some sh) := paramShapes[i]? then
      let p := decl.params[i]
      if !skipIds.contains p.fvarId then
        if usesNonEscaping sh code (({} : Std.HashMap FVarId (Array Nat)).insert p.fvarId #[]) (allowScalarWrites := false) then
          virtMap := virtMap.insert p.fvarId (.inl p.fvarId, sh, #[], 0)
          usedShapes := addShape usedShapes sh
  -- 2. Scalar-struct local ctors passed directly to `___unbox` param slots (no `lean_alloc_ctor`).
  let mut vtCounter : Nat := 0
  let unboxArgVars : FVarIdSet := Id.run do
    let rec go (c : Code .impure) (acc : FVarIdSet) : FVarIdSet :=
      match c with
      | .let ld k =>
        let acc := match ld.value with
          | .fap fn args =>
            match getUnboxSig? env fn with
            | some usig => Id.run do
              let mut a := acc
              for h : j in 0...args.size do
                if (usig.paramShapes[j]?.join).isSome then
                  if let .fvar y := args[j] then
                    a := a.insert y
              return a
            | none => acc
          | _ => acc
        go k acc
      | .jp jd k => go k (go jd.value acc)
      | .cases cs => cs.alts.foldl (init := acc) fun a alt => go alt.getCode a
      | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) .. | .setTag (k := k) ..
      | .inc (k := k) .. | .dec (k := k) .. | .del (k := k) .. => go k acc
      | .jmp .. | .return .. | .unreach .. => acc
    return go code {}
  -- Only scalarize local `scalarCtor`s that match an `___unbox` parameter slot expecting the exact shape.
  let scalarCtorShapes : Std.HashMap FVarId (UnboxReturnShape × Array UnboxLeafExpr) := Id.run do
    let mut m := {}
    for (fv, defVal) in scan.defs do
      if skipIds.contains fv || virtMap.contains fv then continue
      if !unboxArgVars.contains fv then continue
      if let .ctor info #[] := defVal then
        if let some (sh, leaves) := inferLocalScalarShape? info (scan.scalarWrites.getD fv #[]) then
          m := m.insert fv (sh, leaves)
    return m
  for (fv, (sh, leaves)) in scalarCtorShapes do
    if usesNonEscaping sh code (({} : Std.HashMap FVarId (Array Nat)).insert fv #[]) (allowScalarWrites := true) then
      let cName := s!"_vt_{vtCounter}"
      vtCounter := vtCounter + 1
      locals := locals.push (sh.structName, cName)
      usedShapes := addShape usedShapes sh
      ctorInits := ctorInits.insert fv (cName, sh, leaves)
      elidedScalarWrites := elidedScalarWrites.insert fv
      virtMap := virtMap.insert fv (.inr cName, sh, #[], 0)
  -- 3. Propagate leaf reads & nested `oproj` for all scalarized value-type variables.
  let rec propReads (c : Code .impure)
      (vm : Std.HashMap FVarId ((Sum FVarId String) × UnboxReturnShape × Array Nat × Nat))
      (lr : Std.HashMap FVarId ((Sum FVarId String) × Nat)) :
      Std.HashMap FVarId ((Sum FVarId String) × UnboxReturnShape × Array Nat × Nat) ×
      Std.HashMap FVarId ((Sum FVarId String) × Nat) :=
    match c with
    | .let ld k =>
      let (vm', lr') := match ld.value with
        | .oproj i x =>
          match vm[x]? with
          | some (cVar, rootSh, π, _) =>
            let π' := π.push i
            match rootSh.subShape? π', rootSh.leafBaseIndex? π' with
            | some _, some bIdx => (vm.insert ld.fvarId (cVar, rootSh, π', bIdx), lr)
            | _, _ => (vm, lr)
          | none => (vm, lr)
        | .unbox x =>
          match vm[x]? with
          | some (cVar, rootSh, π, bIdx) =>
            match rootSh.subShape? π with
            | some (.boxedScalar _) => (vm, lr.insert ld.fvarId (cVar, bIdx))
            | _ => (vm, lr)
          | none => (vm, lr)
        | .sproj n off x =>
          match vm[x]? with
          | some (cVar, rootSh, π, bIdx) =>
            match rootSh.subShape? π, UnboxScalarTy.ofImpureType? ld.type with
            | some (.scalarCtor _ _ _ slots), some sty =>
              match findScalarSlotIdx? slots false n off sty with
              | some j => (vm, lr.insert ld.fvarId (cVar, bIdx + j))
              | none => (vm, lr)
            | some (.mixedCtor _ objFields _ _ slots), some sty =>
              match findScalarSlotIdx? slots false n off sty with
              | some j =>
                let objLeafTotal := objFields.foldl (init := 0) fun a f => a + f.leafCount
                (vm, lr.insert ld.fvarId (cVar, bIdx + objLeafTotal + j))
              | none => (vm, lr)
            | _, _ => (vm, lr)
          | none => (vm, lr)
        | .uproj i x =>
          match vm[x]? with
          | some (cVar, rootSh, π, bIdx) =>
            match rootSh.subShape? π with
            | some (.scalarCtor _ _ _ slots) =>
              match findScalarSlotIdx? slots true i 0 .usize with
              | some j => (vm, lr.insert ld.fvarId (cVar, bIdx + j))
              | none => (vm, lr)
            | some (.mixedCtor _ objFields _ _ slots) =>
              match findScalarSlotIdx? slots true i 0 .usize with
              | some j =>
                let objLeafTotal := objFields.foldl (init := 0) fun a f => a + f.leafCount
                (vm, lr.insert ld.fvarId (cVar, bIdx + objLeafTotal + j))
              | none => (vm, lr)
            | _ => (vm, lr)
          | none => (vm, lr)
        | _ => (vm, lr)
      propReads k vm' lr'
    | .jp jd k =>
      let (vm1, lr1) := propReads jd.value vm lr
      propReads k vm1 lr1
    | .cases cs => cs.alts.foldl (init := (vm, lr)) fun (vma, lra) alt => propReads alt.getCode vma lra
    | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) .. | .setTag (k := k) ..
    | .inc (k := k) .. | .dec (k := k) .. | .del (k := k) .. => propReads k vm lr
    | .jmp .. | .return .. | .unreach .. => (vm, lr)
  let (vmAfter, lrAfter) := propReads code virtMap {}
  let virtVars := vmAfter.fold (init := ({} : FVarIdSet)) fun s fv _ => s.insert fv
  let structRefs := vmAfter.fold (init := ({} : Std.HashMap FVarId ((Sum FVarId String) × UnboxReturnShape × Nat × Bool))) fun m fv (cv, rsh, π, bIdx) =>
    match rsh.subShape? π with
    | some sub => m.insert fv (cv, sub, bIdx, π.isEmpty)
    | none => m
  return {
    locals
    virtVars
    leafReads := lrAfter
    ctorInits
    elidedScalarWrites
    structRefs
    jpParamShapes
    usedShapes
  }

/-- Returns `true` if `e` (unfolding type aliases/abbrevs and inductive fields) mentions any
    `@[secret]` type — catches single-field `@[secret]` structures that erase to `UInt64` in mono IR. -/
partial def exprMentionsSecretType (env : Environment) (e : Expr)
    (visited : NameSet := {}) (depth : Nat := 0) : Bool :=
  if depth > 8 then false
  else match e.consumeMData with
  | .const n _ =>
    if Secret.isSecretType env n then true
    else if visited.contains n then false
    else
      let visited := visited.insert n
      match env.find? n with
      | some (.defnInfo di) =>
        if di.hints.isAbbrev || di.type.getForallBody.isSort then
          exprMentionsSecretType env di.value visited (depth + 1)
        else false
      | some (.inductInfo iv) =>
        iv.ctors.any fun ctorName =>
          match env.find? ctorName with
          | some (.ctorInfo cv) =>
            let rec checkFields (k : Nat) (t : Expr) : Bool :=
              match k, t with
              | 0, _ => false
              | k' + 1, .forallE _ d b _ =>
                exprMentionsSecretType env d visited (depth + 1) || checkFields k' b
              | _, _ => false
            let rec skipParams (k : Nat) (t : Expr) : Expr :=
              match k, t with
              | 0, _ => t
              | k' + 1, .forallE _ _ b _ => skipParams k' b
              | _, _ => t
            checkFields cv.numFields (skipParams cv.numParams cv.type)
          | _ => false
      | _ => false
  | .app f a =>
    exprMentionsSecretType env f visited depth || exprMentionsSecretType env a visited depth
  | .forallE _ d b _ | .lam _ d b _ =>
    exprMentionsSecretType env d visited depth || exprMentionsSecretType env b visited depth
  | .letE _ t v b _ =>
    exprMentionsSecretType env t visited depth ||
    exprMentionsSecretType env v visited depth ||
    exprMentionsSecretType env b visited depth
  | .proj _ _ s => exprMentionsSecretType env s visited depth
  | _ => false

/-- Analyze a single impure declaration and register its `UnboxReturnShape` and `UnboxSig` if eligible. -/
def analyzeDecl (decl : Decl .impure) : CompilerM Unit := do
  let opts ← getOptions
  if !compiler.unboxScalars.get opts then return ()
  let env ← getEnv
  if decl.params.isEmpty then return ()
  if decl.name == `main || isBoxedName decl.name then return ()
  if hasInitAttr env decl.name || isSimpleGroundDecl env decl.name || isClosedTermName env decl.name then
    return ()
  if Secret.isEffectiveSecretFn env decl.name || Secret.isSecretFnOrHelper env decl.name ||
     (`CT).isPrefixOf decl.name || (Secret.getSecretScrubBytes? env decl.name).isSome then
    return ()
  let .code code := decl.value | return ()
  -- Never unpack declarations whose base signature mentions any `@[secret]` type (including single-field).
  let baseTyMentionsSecret :=
    match env.find? decl.name with
    | some ci => exprMentionsSecretType env ci.type
    | none => false
  if baseTyMentionsSecret then return ()
  -- Skip declarations already owned by `StackAlloc.analyzeLoopAcc` (`___sroa`) so `EmitC` never conflicts.
  if (← StackAlloc.analyzeLoopAcc decl).isSome then return ()
  let paramShapes : Array (Option UnboxReturnShape) ←
    if codeCallsDecl decl.name code then
      pure (Array.replicate decl.params.size none)
    else
      let rawParamShapes ← analyzeUnboxParamShapes env decl
      if rawParamShapes.any (·.isSome) then
        let vt := analyzeValueTypeLowering env decl rawParamShapes
        pure <| rawParamShapes.mapIdx fun i sh? =>
          match sh? with
          | some sh =>
            if vt.structRefs.contains decl.params[i]!.fvarId then some sh else none
          | none => none
      else
        pure rawParamShapes
  let mut retShape? : Option UnboxReturnShape := none
  if decl.type.isObj then
    let monoRetTy? : Option Expr ← match ← getMonoDecl? decl.name with
      | some md => pure (some (monoResultForArity md.type md.params.size))
      | none    => pure ((monoTypeExt.find? env decl.name).map fun t => monoResultForArity t decl.params.size)
    if let some monoRetTy := monoRetTy? then
      if let some shape ← monoTypeToUnboxShape? monoRetTy then
        if (buildCalleePlan env decl shape).isSome then
          modifyEnv (setUnboxReturnShape · decl.name shape)
          retShape? := some shape
  if retShape?.isSome || paramShapes.any (·.isSome) then
    modifyEnv (setUnboxSig · decl.name { retShape?, paramShapes })

end UnboxScalars

def unboxScalars : Pass where
  phase := .impure
  name := `unboxScalars
  run := fun decls => do
    for decl in decls do
      UnboxScalars.analyzeDecl decl
    return decls

builtin_initialize
  registerTraceClass `Compiler.unboxScalars (inherited := true)

end Lean.Compiler.LCNF
