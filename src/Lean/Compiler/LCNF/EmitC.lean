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
import Lean.Compiler.ModPkgExt
import Lean.Compiler.LCNF.SimpleGroundExpr
import Lean.Compiler.ClosedTermCache
import Lean.Runtime
import Lean.Compiler.LCNF.Internalize
import Lean.Compiler.InitAttr
import Init.Omega
import Init.While
import Init.Data.String.TakeDrop
import Lean.Compiler.LCNF.MonoTypes
import Lean.Compiler.LCNF.ToImpureType
import Lean.Compiler.LCNF.Secret.Basic
import Lean.Compiler.LCNF.Secret.Contract
import Lean.Compiler.LCNF.SimpCase
import Lean.Compiler.LCNF.PrettyPrinter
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

instance : EmitToString FVarId where
  toEmitString fvarId := do EmitToString.toEmitString (← getBinderName fvarId)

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
      if let .const typeName _ := mty.consumeMData.getAppFn.consumeMData then
        if let some w ← secretWipeInfoForType? env typeName then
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

def emitFnDecls : EmitM Unit := do
  (← getOtherModuleDecls).forM fun sig => do
    match getExternNameFor (← getEnv) `c sig.name with
    | some externName => emitExternDecl sig externName
    | none => emitFnDeclStandard sig true
  (← getLocalDecls).forM fun decl => do
    match getExternNameFor (← getEnv) `c decl.name with
    | some externName => emitExternDecl decl.toSignature externName
    | none => emitFnDecl decl false
where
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
    match code with
    | .let decl k =>
      if ← isTailCall code then
        return didChange
      else
        declareVar decl.binderName decl.type
        go k true
    | .jp decl k =>
      declareParams decl.params
      go k (didChange || !decl.params.isEmpty)
    | .del (k := k) .. | .dec (k := k) .. | .inc (k := k) .. | .setTag (k := k) ..
    | .sset (k := k) .. | .uset (k := k) .. | .oset (k := k) .. => go k didChange
    | .cases .. | .return .. | .jmp .. | .unreach .. => return didChange


  declareVar (binderName : Name) (type : Expr) : EmitM Unit := do
    emit type.toCType; emit " "; emit binderName; emit "; "

  declareParams (ps : Array (Param .impure)) : EmitM Unit := do
    ps.forM fun p => declareVar p.binderName p.type

def emitLetDecl (decl : LetDecl .impure) : EmitM Unit := do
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
    if info.size == 0 && info.usize == 0 && info.ssize == 0 then do
      withEmitAssignment do emitCApp1 "lean_box" info.cidx
    else if let some sl := (← read).stackLocals[decl.fvarId]? then do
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

  emitFap (fn : Name) (args : Array (Arg .impure)) : EmitM Unit := do
    let some sig ← getImpureSignature? fn | unreachable!
    let ps := sig.params
    withEmitAssignment do
      match getExternAttrData? (← getEnv) fn |>.bind (getExternEntryFor · `c) with
      | some (.standard _ fn) =>
        let (_, args) :=
          ps.zip args
            |>.filter (fun (p, _) => !(p.type.isVoid || p.type.isErased))
            |>.unzip
        emit fn; emit "("
        for h : i in 0...args.size do
          if i > 0 then emit ", "
          emit args[i]
        emit ")"
      | some (.inline _ pat) =>
        emit (expandExternPattern pat (← toStringArgs args))
      | some .opaque | none =>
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
  let (ps, args) := ps.zip args |>.filter (fun (p, _) => !p.type.isVoid) |>.unzip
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
    if (← read).stackLocals.contains fvarId then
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
      | none => #[]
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
    emitCApp3 "lean_ctor_set" fvarId i y
    emitLn ";"

  emitUset (fvarId : FVarId) (i : Nat) (y : FVarId) : EmitM Unit := do
    emitCApp3 "lean_ctor_set_usize" fvarId i y
    emitLn ";"

  emitSset (fvarId : FVarId) (i : Nat) (offset : Nat) (y : FVarId) (ty : Expr) : EmitM Unit := do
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
    let type ← getType fvarId
    if type.isObj then do
      emitCApp1 "lean_obj_tag" fvarId
    else
      emit fvarId

  emitCases (cs : Cases .impure) : EmitM Unit := do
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
    emit "return "; emit fvarId; emitLn ";"

  emitJmp (fvarId : FVarId) (args : Array (Arg .impure)) : EmitM Unit := do
    let some jpDecl ← findFunDecl? (pu := .impure) fvarId | unreachable!
    let ps := jpDecl.params
    if args.size != ps.size then
      throwError "invalid jump"
    for arg in args, p in ps do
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
      match getExternAttrData? env fn |>.bind (getExternEntryFor · `c) with
      | some (.inline _ _) => true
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

def emitDecl (decl : Decl .impure) : EmitM Unit := do
  let env ← getEnv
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
    let doFrameWipe := (isSecret || scrubBytes?.isSome) && !ps.isEmpty
    if doFrameWipe then
      modify fun s => { s with usedSecretFrameWipe := true }
    let emitBody : EmitM Unit := do
      let code ← if isSecret || scrubBytes?.isSome then hoistScalarCtorAllocs code else pure code
      let stackLocalOrder := collectStackLocals code
      let stackLocals := stackLocalOrder.foldl (init := ({} : Std.HashMap FVarId StackLocalInfo))
        fun acc sl => acc.insert sl.fvarId sl
      withEmitBlock do
        if psNoVoid.size > closureMaxArgs && isBoxedName decl.name then
          psNoVoid.size.forM fun i _ => do
            let p := psNoVoid[i]
            emit "lean_object* "; emit p.binderName; emit " = _args["; emit i; emitLn "];"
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
        }) do
          emitCode code

    if let some scrubBytes := scrubBytes? then
      let bodyName := baseName ++ "___secret_body"
      emit "static LEAN_SECRET_FN_ATTR LEAN_SECRET_NO_SSP_ATTR "
      emit decl.type.toCType; emit " "; emit bodyName
      emitParamList
      emitBody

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

      emitBody

def emitFns : EmitM Unit := do
  (← getLocalDecls).forM go
where
  go (decl : Decl .impure) : EmitM Unit := do
    let decl ← decl.internalize (uniqueIdents := true)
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

/--
Emits the module initializer for the given phases. Across all phases, the initializers of a module
reference those of every direct import, so its native code cannot be loaded without theirs;
outside of stage 0, `runInitAttrs` relies on this to skip looking up initializers of modules
importing interpreted ones.
-/
def emitInitFn (phases : IRPhases) : EmitM Unit := do
  let env ← getEnv
  let impInitFns ← env.imports.filterMapM fun imp => do
    if phases != .all && imp.isMeta != (phases == .comptime) then
      return none
    let some idx := env.getModuleIdx? imp.module
      | throwError "(internal) import without module index" -- should be unreachable
    let pkg? := env.getModulePackageByIdx? idx
    let fn := mkModuleInitializationFunctionName (phases := if phases == .all then .all else if imp.isMeta then .runtime else phases) imp.module pkg?
    emitLn s!"lean_object* {fn}(uint8_t builtin);"
    return some fn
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
  let impInitFns ← env.imports.filterMapM fun imp => do
    let some idx := env.getModuleIdx? imp.module
      | throwError "(internal) import without module index" -- should be unreachable
    let pkg? := env.getModulePackageByIdx? idx
    let fn := mkModuleInitializationFunctionName imp.module pkg?
    emitLn s!"lean_object* {fn}(uint8_t builtin);"
    return some fn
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

def main : EmitM Unit := do
  emitFileHeader
  let afterHeader := (← get).buf
  modify fun s => { s with buf := "" }
  emitFnDecls
  let declsBuf := (← get).buf
  modify fun s => { s with buf := "" }
  emitFns
  let st ← get
  let fnsBuf := st.buf
  let frameWipePrefix := if st.usedSecretFrameWipe then secretFrameWipeMacros else ""
  modify fun s => { s with buf := afterHeader ++ frameWipePrefix ++ declsBuf ++ st.secretWipeHelperDecls ++ st.secretWipeHelperDefs ++ fnsBuf }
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
