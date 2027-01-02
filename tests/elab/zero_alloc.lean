import Lean.Compiler.LCNF.EmitC
import Lean.Compiler.ZeroAllocAttr
import Init.Data.MutByteSlice

/-!
Tests for `@[zero_alloc]` transitive, deny-by-default structural IR + plan guard.
-/

@[zero_alloc, extern c inline "((#1) + 1U)"]
def trustedExtInc (x : UInt32) : UInt32 := x + 1

@[zero_alloc, noinline]
def goodScalarLoop (n : UInt32) : UInt64 := Id.run do
  let mut acc : UInt64 := 0
  let mut i : UInt32 := 0
  while i < n do
    acc := acc + i.toUInt64 * 3 + 1
    i := i + 1
  return acc

@[zero_alloc, noinline]
def goodUnboxedPair (k : UInt32) (flag : Bool) : BaseIO (UInt16 × Bool) := do
  if k == 0 then return (0, false)
  return ((k &&& 0xFFFF).toUInt16, flag)

@[zero_alloc, noinline]
def goodSliceRewrite (pkt : @& MutByteSlice) (val : UInt32) : BaseIO Bool := do
  if pkt.size < 42 then return false
  let et ← pkt.getU16BE 12
  if et != 0x0800 then return false
  pkt.setU32BE 26 val
  if pkt.size < 60 then
    pkt.zeroRange pkt.size (60 - pkt.size)
  return true

@[zero_alloc, noinline]
def goodTrustedExtern (x : UInt32) : UInt32 :=
  trustedExtInc x

@[zero_alloc, noinline]
def goodNatCmp (a b : @& Nat) : Bool :=
  a < b || a == b

#eval open Lean Lean.Compiler.LCNF in show CoreM Unit from do
  -- 1. Passing `@[zero_alloc]` declarations emit cleanly with 0 structural IR violations
  let allDecls ← getLocalImpureDecls
  -- Confirm `goodScalarLoop` really produced a directly-scalarized `_scalar` helper
  let hasScalar := allDecls.any fun d => d.toString.contains "goodScalarLoop" && d.toString.contains "_scalar"
  if !hasScalar then
    throwError "expected ScalarizeLoops `_scalar` helper for `goodScalarLoop`"
  let cCode ← emitCForDecls `ZeroAllocGood allDecls
  assert! cCode.contains "_scalar"

#eval show IO Unit from do
  assert! goodScalarLoop 10 == 145
  let (p, b) ← goodUnboxedPair 42 true
  assert! p == 42 && b == true
  assert! goodNatCmp 3 4 == true
  assert! goodNatCmp 5 4 == false

-- 2. Negative checks: verify `@[zero_alloc]` rejects heap ctors, boxed scalars, closures,
--    transitive non-`@[zero_alloc]` calls, untagged externs, `Nat` arithmetic, scalarized
--    loops with forbidden ops, and un-elided `lean_ctor_ensure_exclusive` guards.
@[noinline]
def badAllocCtorImpl (x : UInt32) : List UInt32 :=
  [x, x + 1, x + 2]

@[noinline]
def opaqueBox {α : Type} (x : α) : α := x

@[noinline]
def badBoxU64Impl (x : UInt64) : UInt64 :=
  opaqueBox (x + 1)

@[noinline]
def badApplyImpl (f : UInt32 → UInt32) (x : UInt32) : UInt32 :=
  f (x + 1)

@[noinline]
def nonZeroAllocHelper (x : UInt32) : UInt32 :=
  x + 7

@[noinline]
def badTransitiveCallImpl (x : UInt32) : UInt32 :=
  nonZeroAllocHelper x

@[extern c inline "((#1) + 1U)"]
def untaggedExtInc (x : UInt32) : UInt32 := x + 1

@[noinline]
def badUntaggedExternImpl (x : UInt32) : UInt32 :=
  untaggedExtInc x

@[noinline]
def badNatAddImpl (a b : @& Nat) : Nat :=
  a + b

@[noinline]
def badScalarLoopImpl (n : UInt32) : Nat := Id.run do
  let mut acc : Nat := 0
  let mut i : UInt32 := 0
  while i < n do
    acc := acc + 1
    i := i + 1
  return acc

@[noinline]
def badPapImpl (flag : Bool) (x : UInt32) : Option (UInt32 → UInt32) :=
  if flag then some (UInt32.add x) else none

structure PairBox where
  a : Nat
  b : Nat

@[noinline]
def badUnelidedGuardImpl (p : @* PairBox) (v : Nat) : @* PairBox :=
  { p with a := v }

#eval open Lean Lean.Compiler.LCNF in show CoreM Unit from do
  let checkReject (target : Name) (expectedSub : String) : CoreM Unit := do
    let env ← getEnv
    let env' := zeroAllocAttr.ext.addEntry env target
    let allDecls ← getLocalImpureDecls
    let mut caught := false
    try
      withEnv env' do
        let _ ← emitCForDecls `ZeroAllocBad allDecls
    catch e =>
      let msg ← e.toMessageData.toString
      if !msg.contains "@[zero_alloc] violation" || !msg.contains expectedSub then
        throwError s!"unexpected @[zero_alloc] error for {target}:\n{msg}"
      caught := true
    if !caught then
      throwError s!"expected @[zero_alloc] violation for {target}"
  checkReject ``badAllocCtorImpl "heap constructor allocation"
  checkReject ``badBoxU64Impl "heap-boxed scalar"
  checkReject ``badApplyImpl "indirect closure application"
  checkReject ``badTransitiveCallImpl "calls non-`@[zero_alloc]` function `nonZeroAllocHelper`"
  checkReject ``badUntaggedExternImpl "calls non-`@[zero_alloc]` function `untaggedExtInc`"
  checkReject ``badNatAddImpl "calls non-`@[zero_alloc]` function `Nat.add`"
  checkReject ``badScalarLoopImpl "calls non-`@[zero_alloc]` function"
  checkReject ``badPapImpl "closure allocation"
  checkReject ``badUnelidedGuardImpl "un-elided `lean_ctor_ensure_exclusive`"

-- 3. Regression tests for REVIEW-ergonomics-v5 blockers 11-14 and should-fixes
@[zero_alloc, noinline]
def zaPair (x : UInt64) : UInt64 × UInt64 := (x, x + 1)

@[zero_alloc, noinline]
def zaIdPoly {α : Type} (x : α) : α := x

@[noinline]
def badCallsWrapperPoly (x : UInt64) : UInt64 := (zaIdPoly (zaPair x)).1

@[noinline]
def badClosedTerm (i : UInt64) : UInt64 :=
  if i == 0 then 0 else ((List.range 100).toArray).size.toUInt64

@[noinline]
def badNatBlt (a b : @& Nat) : Bool := Nat.blt a b

@[noinline]
def badU64OfNat (n : @& Nat) : UInt64 := UInt64.ofNat n

@[noinline]
def Nat.beq._impl (x : UInt64) : List UInt64 := [x, x + 1]

@[noinline]
def badSuffixSpoof (x : UInt64) : UInt64 :=
  match Nat.beq._impl x with | a :: _ => a | _ => 0

@[extern "alloc_thing_za"]
opaque badExtHelper._impl (x : UInt64) : List UInt64

@[noinline]
def badExtHelper (x : UInt64) : UInt64 :=
  match badExtHelper._impl x with | a :: _ => a | _ => 0

-- Innocent untagged `Foo_bar` alongside tagged `Foo.bar` must compile cleanly
@[zero_alloc, noinline]
def Foo.bar (x : UInt64) : UInt64 := x + 1

@[noinline]
def Foo_bar (n : UInt64) : List UInt64 := Id.run do
  let mut acc : List UInt64 := []
  let mut i : UInt64 := 0
  while i < n do
    acc := i :: acc
    i := i + 1
  return acc

#eval open Lean Lean.Compiler.LCNF in show CoreM Unit from do
  let checkReject (target : Name) (expectedSub : String) : CoreM Unit := do
    let env ← getEnv
    let env' := zeroAllocAttr.ext.addEntry env target
    let allDecls ← getLocalImpureDecls
    let mut caught := false
    try
      withEnv env' do
        let _ ← emitCForDecls `ZeroAllocReviewBad allDecls
    catch e =>
      let msg ← e.toMessageData.toString
      if !msg.contains "@[zero_alloc] violation" || !msg.contains expectedSub then
        throwError s!"unexpected @[zero_alloc] error for {target}:\n{msg}"
      caught := true
    if !caught then
      throwError s!"expected @[zero_alloc] violation for {target}"
  checkReject ``badCallsWrapperPoly "calls heap-packing wrapper"
  checkReject ``badClosedTerm "calls non-`@[zero_alloc]` function"
  checkReject ``badNatBlt "calls non-`@[zero_alloc]` function `Nat.blt`"
  checkReject ``badU64OfNat "calls non-`@[zero_alloc]` function `UInt64.ofNat`"
  checkReject ``badSuffixSpoof "calls non-`@[zero_alloc]` function `Nat.beq._impl`"
  checkReject ``badExtHelper "calls non-`@[zero_alloc]` function `badExtHelper._impl`"
  -- Confirm `Foo_bar` is NOT falsely treated as owned by `Foo.bar`
  let allDecls ← getLocalImpureDecls
  let _ ← emitCForDecls `ZeroAllocInnocentFooBar allDecls
