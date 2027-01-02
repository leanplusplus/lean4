/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
module

prelude
public import Lean.Attributes
import Init.Data.String.Legacy
import Init.Data.String.Modify
import Init.Data.String.TakeDrop
import Lean.Data.Name

public section

namespace Lean

/--
Instructs the compiler (`EmitC`) to verify structurally over the lowered impure IR and
emission plans (`StackAlloc`, `UnboxScalars`, `ValueType`, `FixedArray`) that this declaration
(and any compiler-synthesized helper or specialization of it) performs **zero** heap allocations,
zero boxed scalar allocations, zero closure allocations/applications, zero un-elided
`lean_ctor_ensure_exclusive` guards, and calls **only** `@[zero_alloc]` declarations or
primitives in `zeroAllocPrimitiveAllowlist`.

The check is **transitive and deny-by-default**:
- Arbitrary-precision `Nat` arithmetic (`Nat.add`, `Nat.sub`, `Nat.mul`, etc.) and `Nat.blt`
  are rejected; only non-allocating `Nat` comparisons (`Nat.beq`, `Nat.ble`, `Nat.decEq`,
  `Nat.decLt`, `Nat.decLe`) are allowed.
- User `@[extern]` / `opaque` declarations are not implicitly trusted; annotate them with
  `@[zero_alloc]` to attest they do not allocate.
- Only compile-time static ground constants are allowed; lazily initialized closed terms
  (`lean_obj_once`) are rejected.
- Tagged scalar boxing (`UInt8`/`UInt16`/`Bool`/`Char`, i.e. `lean_box`) is permitted;
  heap-boxed scalar types (`UInt32`/`UInt64`/`USize`/`Float`/`Float32`) are rejected.
- Owner matching is exact: user-written declarations are never trusted or audited by suffix.
-/
@[builtin_doc]
builtin_initialize zeroAllocAttr : TagAttribute ←
  registerTagAttribute `zero_alloc
    "verify transitively on lowered IR and emission plans that the declaration performs zero heap allocations, zero boxed scalar allocations, zero closure applications, zero lazy closed-term initializers, and zero un-elided exclusive guards"

/--
Audited single-file allowlist of core non-allocating primitives callable from `@[zero_alloc]`
functions without needing an explicit `@[zero_alloc]` attribute. User `@[extern]`/`opaque`
declarations must be marked `@[zero_alloc]` explicitly.
Printed and locked by `tests/elab/zero_alloc_allowlist.lean`.
-/
def zeroAllocPrimitiveAllowlist : Array Name := #[
  -- Non-allocating read-only container queries
  `Array.getInternal,
  `Array.getInternalBorrowed,
  `Array.size,
  `Array.uget,
  `Array.ugetBorrowed,
  -- Boolean conversions
  `Bool.toISize,
  `Bool.toInt16,
  `Bool.toInt32,
  `Bool.toInt64,
  `Bool.toInt8,
  `Bool.toUInt16,
  `Bool.toUInt32,
  `Bool.toUInt64,
  `Bool.toUInt8,
  `Bool.toUSize,
  -- ByteArray read-only queries
  `ByteArray.get,
  `ByteArray.get!,
  `ByteArray.size,
  `ByteArray.uget,
  -- Char
  `Char.ofNatAux,
  -- Zero-copy DMA ownership tokens (`Init.Data.DmaBuf`)
  `DmaBuf.fromPa,
  `DmaBuf.intoPa,
  `DmaBuf.pa,
  -- Fixed-width signed integers (`ISize`, `Int8`..`Int64`; excludes `.toInt`/`.ofNat`/`.ofInt`)
  `ISize.abs, `ISize.add, `ISize.complement, `ISize.decEq, `ISize.decLe, `ISize.decLt,
  `ISize.div, `ISize.land, `ISize.lor, `ISize.mod, `ISize.mul, `ISize.neg,
  `ISize.shiftLeft, `ISize.shiftRight, `ISize.sub,
  `ISize.toInt16, `ISize.toInt32, `ISize.toInt64, `ISize.toInt8, `ISize.xor,
  `Int16.abs, `Int16.add, `Int16.complement, `Int16.decEq, `Int16.decLe, `Int16.decLt,
  `Int16.div, `Int16.land, `Int16.lor, `Int16.mod, `Int16.mul, `Int16.neg,
  `Int16.shiftLeft, `Int16.shiftRight, `Int16.sub,
  `Int16.toISize, `Int16.toInt32, `Int16.toInt64, `Int16.toInt8, `Int16.xor,
  `Int32.abs, `Int32.add, `Int32.complement, `Int32.decEq, `Int32.decLe, `Int32.decLt,
  `Int32.div, `Int32.land, `Int32.lor, `Int32.mod, `Int32.mul, `Int32.neg,
  `Int32.shiftLeft, `Int32.shiftRight, `Int32.sub,
  `Int32.toISize, `Int32.toInt16, `Int32.toInt64, `Int32.toInt8, `Int32.xor,
  `Int64.abs, `Int64.add, `Int64.complement, `Int64.decEq, `Int64.decLe, `Int64.decLt,
  `Int64.div, `Int64.land, `Int64.lor, `Int64.mod, `Int64.mul, `Int64.neg,
  `Int64.shiftLeft, `Int64.shiftRight, `Int64.sub,
  `Int64.toISize, `Int64.toInt16, `Int64.toInt32, `Int64.toInt8, `Int64.xor,
  `Int8.abs, `Int8.add, `Int8.complement, `Int8.decEq, `Int8.decLe, `Int8.decLt,
  `Int8.div, `Int8.land, `Int8.lor, `Int8.mod, `Int8.mul, `Int8.neg,
  `Int8.shiftLeft, `Int8.shiftRight, `Int8.sub,
  `Int8.toISize, `Int8.toInt16, `Int8.toInt32, `Int8.toInt64, `Int8.xor,
  -- Mutable raw byte slices (`Init.Data.MutByteSlice`)
  `MutByteSlice.rawLoadU16BE,
  `MutByteSlice.rawLoadU16LE,
  `MutByteSlice.rawLoadU32BE,
  `MutByteSlice.rawLoadU32LE,
  `MutByteSlice.rawLoadU64BE,
  `MutByteSlice.rawLoadU64LE,
  `MutByteSlice.rawLoadU8,
  `MutByteSlice.rawStoreU16BE,
  `MutByteSlice.rawStoreU16LE,
  `MutByteSlice.rawStoreU32BE,
  `MutByteSlice.rawStoreU32LE,
  `MutByteSlice.rawStoreU64BE,
  `MutByteSlice.rawStoreU64LE,
  `MutByteSlice.rawStoreU8,
  `MutByteSlice.zeroLoop,
  -- Strictly non-allocating `Nat` comparisons ONLY (no `Nat` arithmetic/shifts, no `Nat.blt`)
  `Nat.beq,
  `Nat.ble,
  `Nat.decEq,
  `Nat.decLe,
  `Nat.decLt,
  -- String byte size query
  `String.utf8ByteSize,
  -- Fixed-width unsigned integers (`UInt8`..`UInt64`, `USize`; excludes `UInt*.ofNat`, `UInt64.toNat`, `USize.toNat`)
  `UInt16.add, `UInt16.complement, `UInt16.decEq, `UInt16.decLe, `UInt16.decLt,
  `UInt16.div, `UInt16.land, `UInt16.lor, `UInt16.mod, `UInt16.mul, `UInt16.neg,
  `UInt16.ofNatLT, `UInt16.shiftLeft, `UInt16.shiftRight, `UInt16.sub,
  `UInt16.toNat, `UInt16.toUInt32, `UInt16.toUInt64, `UInt16.toUInt8, `UInt16.toUSize, `UInt16.xor,
  `UInt32.add, `UInt32.complement, `UInt32.decEq, `UInt32.decLe, `UInt32.decLt,
  `UInt32.div, `UInt32.land, `UInt32.lor, `UInt32.mod, `UInt32.mul, `UInt32.neg,
  `UInt32.ofNatLT, `UInt32.shiftLeft, `UInt32.shiftRight, `UInt32.sub,
  `UInt32.toNat, `UInt32.toUInt16, `UInt32.toUInt64, `UInt32.toUInt8, `UInt32.toUSize, `UInt32.xor,
  `UInt64.add, `UInt64.complement, `UInt64.decEq, `UInt64.decLe, `UInt64.decLt,
  `UInt64.div, `UInt64.land, `UInt64.lor, `UInt64.mod, `UInt64.mul, `UInt64.neg,
  `UInt64.ofNatLT, `UInt64.shiftLeft, `UInt64.shiftRight, `UInt64.sub,
  `UInt64.toUInt16, `UInt64.toUInt32, `UInt64.toUInt8, `UInt64.toUSize, `UInt64.xor,
  `UInt8.add, `UInt8.complement, `UInt8.decEq, `UInt8.decLe, `UInt8.decLt,
  `UInt8.div, `UInt8.land, `UInt8.lor, `UInt8.mod, `UInt8.mul, `UInt8.neg,
  `UInt8.ofNatLT, `UInt8.shiftLeft, `UInt8.shiftRight, `UInt8.sub,
  `UInt8.toNat, `UInt8.toUInt16, `UInt8.toUInt32, `UInt8.toUInt64, `UInt8.toUSize, `UInt8.xor,
  `USize.add, `USize.complement, `USize.decEq, `USize.decLe, `USize.decLt,
  `USize.div, `USize.land, `USize.lor, `USize.mod, `USize.mul, `USize.neg,
  `USize.ofNat, `USize.ofNat32, `USize.ofNatLT, `USize.shiftLeft, `USize.shiftRight, `USize.sub,
  `USize.toUInt16, `USize.toUInt32, `USize.toUInt64, `USize.toUInt8, `USize.xor,
  -- Volatile MMIO primitives (`Init.System.Volatile`)
  `Volatile.cpuPause,
  `Volatile.fence,
  `Volatile.load16,
  `Volatile.load32,
  `Volatile.load64,
  `Volatile.load8,
  `Volatile.store16,
  `Volatile.store32,
  `Volatile.store64,
  `Volatile.store8,
  -- Compiler-erased markers / helpers
  `dbgTraceIfShared
]

private def zeroAllocAllowlistSet : NameSet :=
  zeroAllocPrimitiveAllowlist.foldl (init := {}) fun s n => s.insert n

private partial def stripRedArgImpl (n : Name) : Name :=
  match n with
  | .str p "_redArg" | .str p "_impl" => stripRedArgImpl p
  | _ => n

/--
Exact allowlist membership check. Compiler-synthesized `_redArg`/`_impl` variants are accepted
ONLY when `env` does not contain a user-written constant with that exact name.
-/
def isZeroAllocAllowedPrimitive (env : Environment) (n : Name) : Bool :=
  zeroAllocAllowlistSet.contains n ||
  (!env.contains n && zeroAllocAllowlistSet.contains (stripRedArgImpl n))

def hasZeroAllocAttribute (env : Environment) (declName : Name) : Bool :=
  zeroAllocAttr.hasTag env declName

/-- Recursively strip compiler-synthesized helper suffixes (`_redArg`, `_impl`, `_scalar`). -/
partial def stripZeroAllocAuxSuffix (n : Name) : Name :=
  match n with
  | .str p "_redArg" | .str p "_impl" | .str p "_scalar" => stripZeroAllocAuxSuffix p
  | _ => n

private def extractZeroAllocAtSpecCaller? (declName : Name) : Option Name :=
  let comps := declName.components
  let rec afterAt : List Name → Option (List Name)
    | [] => none
    | .str .anonymous "_at_" :: rest => some rest
    | _ :: rest => afterAt rest
  match afterAt comps with
  | none => none
  | some rest =>
    let callerComps := rest.takeWhile fun
      | .str .anonymous seg => !seg.startsWith "spec_" && seg != "spec"
      | _ => true
    if callerComps.isEmpty || callerComps.length == rest.length then none
    else
      let rebuilt := callerComps.foldl (init := Name.anonymous) fun p c =>
        match c with
        | .str .anonymous s => .str p s
        | .num .anonymous k => .num p k
        | _ => p
      some rebuilt

/--
Returns the `@[zero_alloc]` owning declaration if `declName` is tagged `@[zero_alloc]`,
or is a compiler-synthesized (`!env.contains declName`) `_redArg`/`_impl`/`_scalar` helper or
`_at_<owner>.spec_` specialization whose exact owner `Name` is tagged `@[zero_alloc]`.

User-written declarations (`env.contains declName`) are matched ONLY by their own `@[zero_alloc]`
attribute — never by suffix or `_at_` collision, and never via fuzzy `.` vs `_` matching.
Boxed wrappers (`_boxed`) are excluded because they intentionally wrap the ABI boundary.
-/
partial def zeroAllocOwner? (env : Environment) (declName : Name) : Option Name :=
  match declName with
  | .str _ "_boxed" => none
  | _ =>
    if hasZeroAllocAttribute env declName then
      some declName
    else if env.contains declName then
      none
    else
      let stripped := stripZeroAllocAuxSuffix declName
      if stripped != declName && hasZeroAllocAttribute env stripped then
        some stripped
      else
        match extractZeroAllocAtSpecCaller? stripped with
        | some caller =>
          if hasZeroAllocAttribute env caller then
            some caller
          else if !env.contains caller then
            let cStripped := stripZeroAllocAuxSuffix caller
            if cStripped != caller && hasZeroAllocAttribute env cStripped then
              some cStripped
            else none
          else none
        | none => none

end Lean
