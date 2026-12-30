structure ScalarTriple where
  a : UInt32
  b : UInt16
  c : Bool
  deriving BEq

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

@[noinline] def escapingStore (key : UInt32) (flag : Bool) : BaseIO (Array (UInt16 × Bool)) := do
  let p ← lookupPort key flag
  return #[p]

@[noinline] def probeEarlyReturn (base : UInt32) (target : UInt32) : BaseIO (UInt16 × Bool) := do
  for i in [:8] do
    let idx := (base + i.toUInt32) &&& 1023
    if idx == target then
      return ((40000 + idx).toUInt16, false)
    if idx == target + 1 then
      return ((40000 + idx).toUInt16, true)
  return ((40000 + base).toUInt16, true)

set_option compiler.unboxScalars false in
@[noinline] def probeEarlyReturnBoxed (base : UInt32) (target : UInt32) : BaseIO (UInt16 × Bool) := do
  for i in [:8] do
    let idx := (base + i.toUInt32) &&& 1023
    if idx == target then
      return ((40000 + idx).toUInt16, false)
    if idx == target + 1 then
      return ((40000 + idx).toUInt16, true)
  return ((40000 + base).toUInt16, true)

def main : IO Unit := do
  let mut checksum : UInt64 := 0
  for key in [0, 1, 42, 0x12345, 0xFFFFFFFF] do
    for flag in [false, true] do
      for n in [0, 1, 7, 1000] do
        let u ← callAllUnboxed key flag n
        let b ← callAllBoxed key flag n
        if u != b then
          throw <| IO.userError s!"mismatch for ({key}, {flag}, {n}): unboxed={u} boxed={b}"
        let (p1, f1) ← lookupPort key flag
        let (p2, f2) ← lookupPortBoxed key flag
        if p1 != p2 || f1 != f2 then
          throw <| IO.userError s!"lookupPort mismatch for ({key}, {flag})"
        let (ok1, n1) ← translatePkt key flag
        let (ok2, n2) ← translatePktBoxed key flag
        if ok1 != ok2 || n1 != n2 then
          throw <| IO.userError s!"translatePkt mismatch for ({key}, {flag})"
        checksum := checksum + u
  let arr ← escapingStore 1234 true
  if arr != #[(1234, true)] then
    throw <| IO.userError "escapingStore mismatch"
  for (base, tgt) in [(10, 13), (10, 100), (1020, 2)] do
    let (p1, n1) ← probeEarlyReturn base tgt
    let (p2, n2) ← probeEarlyReturnBoxed base tgt
    if p1 != p2 || n1 != n2 then
      throw <| IO.userError s!"probeEarlyReturn mismatch for ({base}, {tgt})"
  IO.println s!"ok checksum={checksum}"
