import Lean.Compiler.LCNF.EmitC
import Lean.Compiler.LCNF.PhaseExt
import Lean.Compiler.LCNF.UnboxScalars

/-!
Tests for `compiler.unboxScalars`:
- `BaseIO (UInt16 × Bool)` (with closed-constant + dynamic return paths)
- `BaseIO (Bool × Bool)` (calling a `BaseIO (UInt16 × Bool)` callee)
- Nested scalar tuples `BaseIO (UInt64 × UInt64 × Bool)`
- Monomorphic scalar structures (`size == 0`, `ssize > 0`)
- Verifies 0 `lean_alloc_ctor` and 0 `lean_box_uint*` inside `___unbox` callees and non-escaping callers
- Verifies `set_option compiler.unboxScalars false` disables unboxing and produces identical runtime results
-/

structure ScalarTriple where
  a : UInt32
  b : UInt16
  c : Bool
  deriving BEq, Repr

@[noinline] def lookupPort (key : UInt32) (flag : Bool) : BaseIO (UInt16 × Bool) := do
  if key == 0 then
    return (0, false)
  else if flag then
    return ((key &&& 0xFFFF).toUInt16, true)
  else
    return (((key >>> 1) &&& 0xFFFF).toUInt16, false)

@[noinline] def translatePkt (key : UInt32) (flag : Bool) : BaseIO (Bool × Bool) := do
  if key == 0xFFFFFFFF then
    return (false, false)
  let (port, isNew) ← lookupPort key flag
  if port == 0 then
    return (false, false)
  return (true, isNew)

@[noinline] def benchCounters (n : UInt64) : BaseIO (UInt64 × UInt64 × Bool) := do
  if n == 0 then
    return (0, 0, false)
  return (n * 3, n * 7 + 1, (n &&& 1) == 1)

@[noinline] def mkScalarTriple (x : UInt32) : BaseIO ScalarTriple := do
  return { a := x + 1, b := (x &&& 0xFFFF).toUInt16, c := (x &&& 1) == 1 }

@[noinline] def constUsizeStep (x : UInt32) : Option (UInt64 × USize) :=
  if x == 0 then none else some (x.toUInt64 + 7, 29)

/-- Regression test: non-elided heap ctor (`uses[tr] > 1`, freed on `false` arm, returned on `true` arm)
    must be unpacked via `.unpackObj` and `lean_dec`'d on the return path (never leaked). -/
@[noinline] def nonElidedBranchReturn (flag : Bool) (x : UInt32) : Option (UInt64 × ScalarTriple) :=
  let tr : ScalarTriple := { a := x + 1, b := (x &&& 0xFFFF).toUInt16, c := (x &&& 1) == 1 }
  if flag then
    some (x.toUInt64 + tr.a.toUInt64, tr)
  else
    none

@[noinline] def probeEarlyReturn (base : UInt32) (target : UInt32) : BaseIO (UInt16 × Bool) := do
  for i in [:8] do
    let idx := (base + i.toUInt32) &&& 1023
    if idx == target then
      return ((40000 + idx).toUInt16, false)
    if idx == target + 1 then
      return ((40000 + idx).toUInt16, true)
  return ((40000 + base).toUInt16, true)

@[noinline] def callAllUnboxed (key : UInt32) (flag : Bool) (n : UInt64) : BaseIO UInt64 := do
  let (ok, isNew) ← translatePkt key flag
  let (c1, c2, odd) ← benchCounters n
  let tr ← mkScalarTriple key
  let acc : UInt64 := c1 + c2 + tr.a.toUInt64 + tr.b.toUInt64
  let acc := if ok then acc + 100 else acc
  let acc := if isNew then acc + 10 else acc
  let acc := if odd then acc + 1 else acc
  let acc := if tr.c then acc + 5 else acc
  return acc

-- A/B comparison twins compiled with `compiler.unboxScalars := false`
set_option compiler.unboxScalars false in
@[noinline] def lookupPortBoxed (key : UInt32) (flag : Bool) : BaseIO (UInt16 × Bool) := do
  if key == 0 then
    return (0, false)
  else if flag then
    return ((key &&& 0xFFFF).toUInt16, true)
  else
    return (((key >>> 1) &&& 0xFFFF).toUInt16, false)

set_option compiler.unboxScalars false in
@[noinline] def translatePktBoxed (key : UInt32) (flag : Bool) : BaseIO (Bool × Bool) := do
  if key == 0xFFFFFFFF then
    return (false, false)
  let (port, isNew) ← lookupPortBoxed key flag
  if port == 0 then
    return (false, false)
  return (true, isNew)

set_option compiler.unboxScalars false in
@[noinline] def benchCountersBoxed (n : UInt64) : BaseIO (UInt64 × UInt64 × Bool) := do
  if n == 0 then
    return (0, 0, false)
  return (n * 3, n * 7 + 1, (n &&& 1) == 1)

set_option compiler.unboxScalars false in
@[noinline] def mkScalarTripleBoxed (x : UInt32) : BaseIO ScalarTriple := do
  return { a := x + 1, b := (x &&& 0xFFFF).toUInt16, c := (x &&& 1) == 1 }

set_option compiler.unboxScalars false in
@[noinline] def probeEarlyReturnBoxed (base : UInt32) (target : UInt32) : BaseIO (UInt16 × Bool) := do
  for i in [:8] do
    let idx := (base + i.toUInt32) &&& 1023
    if idx == target then
      return ((40000 + idx).toUInt16, false)
    if idx == target + 1 then
      return ((40000 + idx).toUInt16, true)
  return ((40000 + base).toUInt16, true)

set_option compiler.unboxScalars false in
@[noinline] def callAllBoxed (key : UInt32) (flag : Bool) (n : UInt64) : BaseIO UInt64 := do
  let (ok, isNew) ← translatePktBoxed key flag
  let (c1, c2, odd) ← benchCountersBoxed n
  let tr ← mkScalarTripleBoxed key
  let acc : UInt64 := c1 + c2 + tr.a.toUInt64 + tr.b.toUInt64
  let acc := if ok then acc + 100 else acc
  let acc := if isNew then acc + 10 else acc
  let acc := if odd then acc + 1 else acc
  let acc := if tr.c then acc + 5 else acc
  return acc

-- Escaping call site: safely falls back to the exported `lean_object*` ABI wrapper
@[noinline] def escapingStore (key : UInt32) (flag : Bool) : BaseIO (Array (UInt16 × Bool)) := do
  let p ← lookupPort key flag
  return #[p]

private def extractFnBody (cCode : String) (sigPrefix : String) : Option String :=
  -- Skip forward declarations (`...);`) and find the actual function definition (`...)\n{`).
  let parts := cCode.splitOn sigPrefix
  Id.run do
    for part in parts.drop 1 do
      let lineEnd := (part.splitOn "\n").headD ""
      if !lineEnd.endsWith ";" then
        let bodyParts := part.splitOn "\nLEAN_EXPORT "
        return some bodyParts[0]!
    return none

private def countSubstr (haystack needle : String) : Nat :=
  (haystack.splitOn needle).length - 1

#eval open Lean Lean.Compiler.LCNF in show CoreM Unit from do
  let env ← getEnv
  -- 1. Check `unboxReturnExt` registration for `true` vs `false`
  assert! (UnboxScalars.getUnboxReturnShape? env ``lookupPort).isSome
  assert! (UnboxScalars.getUnboxReturnShape? env ``translatePkt).isSome
  assert! (UnboxScalars.getUnboxReturnShape? env ``benchCounters).isSome
  assert! (UnboxScalars.getUnboxReturnShape? env ``mkScalarTriple).isSome
  assert! (UnboxScalars.getUnboxReturnShape? env ``constUsizeStep).isSome
  assert! (UnboxScalars.getUnboxReturnShape? env ``probeEarlyReturn).isSome
  assert! (UnboxScalars.getUnboxReturnShape? env ``lookupPortBoxed).isNone
  assert! (UnboxScalars.getUnboxReturnShape? env ``translatePktBoxed).isNone
  assert! (UnboxScalars.getUnboxReturnShape? env ``benchCountersBoxed).isNone
  assert! (UnboxScalars.getUnboxReturnShape? env ``mkScalarTripleBoxed).isNone

  -- 2. Emit C and inspect generated `___unbox` callees and caller bodies
  let allDecls ← getLocalImpureDecls
  let cCode ← emitCForDecls `UnboxScalarsTest allDecls

  -- Verify canonical freestanding C99 struct typedefs are present
  assert! countSubstr cCode "_lean_ur_u16_u8" > 0
  assert! countSubstr cCode "_lean_ur_u8_u8" > 0
  assert! countSubstr cCode "_lean_ur_u64_u64_u8" > 0
  assert! countSubstr cCode "_lean_ur_u32_u16_u8" > 0
  assert! countSubstr cCode "_lean_ur_u8_u16_u8" > 0

  -- Verify 0 `lean_alloc_ctor` and 0 `lean_box_uint` inside every `___unbox` callee and `callAllUnboxed`
  for fnSig in [
    "l_lookupPort___unbox(",
    "l_translatePkt___unbox(",
    "l_benchCounters___unbox(",
    "l_mkScalarTriple___unbox(",
    "l_constUsizeStep___unbox(",
    "l_probeEarlyReturn___unbox(",
    "l_callAllUnboxed("
  ] do
    let some body := extractFnBody cCode fnSig
      | throwError s!"expected C function definition containing `{fnSig}`"
    let nAlloc := countSubstr body "lean_alloc_ctor"
    let nBoxU := countSubstr body "lean_box_uint"
    if nAlloc != 0 || nBoxU != 0 then
      throwError s!"{fnSig} had lean_alloc_ctor={nAlloc}, lean_box_uint={nBoxU}:\n{body}"

  -- Verify `callAllUnboxed` actually calls the `___unbox` entrypoints
  let some callerBody := extractFnBody cCode "l_callAllUnboxed("
    | throwError "missing l_callAllUnboxed"
  assert! countSubstr callerBody "l_translatePkt___unbox(" == 1
  assert! countSubstr callerBody "l_benchCounters___unbox(" == 1
  assert! countSubstr callerBody "l_mkScalarTriple___unbox(" == 1

  -- Verify `nonElidedBranchReturn___unbox` never leaks a non-elided `lean_alloc_ctor`
  if let some neBody := extractFnBody cCode "l_nonElidedBranchReturn___unbox(" then
    let nAlloc := countSubstr neBody "lean_alloc_ctor"
    if nAlloc > 0 then
      let nDec := countSubstr neBody "lean_dec"
      if nDec == 0 then
        throwError s!"l_nonElidedBranchReturn___unbox allocates ({nAlloc}) without freeing:\n{neBody}"

  -- Verify `compiler.unboxScalars false` twins DO allocate with `lean_alloc_ctor` and have no `___unbox`
  assert! countSubstr cCode "l_lookupPortBoxed___unbox" == 0
  let some boxedBody := extractFnBody cCode "l_lookupPortBoxed("
    | throwError "missing l_lookupPortBoxed"
  assert! countSubstr boxedBody "lean_alloc_ctor" > 0

-- 3. Verify identical runtime results (`compiler.unboxScalars` true vs false)
#eval show IO Unit from do
  for key in [0, 1, 42, 0x12345, 0xFFFFFFFF] do
    for flag in [false, true] do
      for n in [0, 1, 7, 1000] do
        let u ← callAllUnboxed key flag n
        let b ← callAllBoxed key flag n
        assert! u == b
        let (p1, f1) ← lookupPort key flag
        let (p2, f2) ← lookupPortBoxed key flag
        assert! p1 == p2 && f1 == f2
        let (ok1, n1) ← translatePkt key flag
        let (ok2, n2) ← translatePktBoxed key flag
        assert! ok1 == ok2 && n1 == n2
  let arr ← escapingStore 1234 true
  assert! arr == #[(1234, true)]
  assert! constUsizeStep 0 == none
  assert! constUsizeStep 5 == some (12, 29)
  assert! nonElidedBranchReturn false 7 == none
  assert! nonElidedBranchReturn true 7 == some (15, { a := 8, b := 7, c := true })
  for (base, tgt) in [(10, 13), (10, 100), (1020, 2)] do
    let r1 ← probeEarlyReturn base tgt
    let r2 ← probeEarlyReturnBoxed base tgt
    assert! r1 == r2
