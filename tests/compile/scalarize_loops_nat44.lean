/-!
End-to-end compile, C-IR zero-alloc, and A/B equivalence (`compiler.scalarizeLoops` true vs false)
tests reproducing all three idiomatic `SiloX86/Nat44.lean` `BaseIO` loop patterns:
1. `for i in [:8]` with `let mut` + early `return (natPort, isNew)` (and scalar early-return variant),
2. Nested `while running` / `while batch < 64` with 12+ `let mut` scalars (`UInt32`, `UInt64`, `Bool`)
   + `break` + inner `for _ in [:200]` spin loop,
3. Bounded `for _ in [:200]` spin loops with `break` (1 and 2 `let mut` scalars).
-/

@[noinline] def simRd32 (addr : UInt64) : BaseIO UInt32 :=
  pure ((addr ^^^ (addr >>> 7)).toUInt32)

@[noinline] def simWr32 (_addr : UInt64) (_v : UInt32) : BaseIO Unit :=
  pure ()

@[noinline] def simRd64 (addr : UInt64) : BaseIO UInt64 :=
  pure (addr * 0x9E3779B97F4A7C15)

@[noinline] def simWr64 (_addr : UInt64) (_v : UInt64) : BaseIO Unit :=
  pure ()

@[noinline] def simPause : BaseIO Unit :=
  pure ()

@[noinline] def simTimeMs (tick : UInt32) : BaseIO UInt64 :=
  pure tick.toUInt64

structure MiniSlice where
  ptr : UInt64
  len : UInt32

@[noinline] def borrowMiniSlice (s : @& MiniSlice) : BaseIO UInt64 :=
  pure (s.ptr + s.len.toUInt64)

/-- Issue #3 regression: 0-obj-field scalar struct (`MiniSlice`, like `MutByteSlice`) created inside
    a `while` loop, passed across a non-looping join point (`if len < 60`), and borrowed via `@&`:
    must be promoted to `LEAN_STACK_CTOR` with 0 `lean_alloc_ctor`. -/
@[export lean_test_loops_slice_jp_opt]
def sliceJpLoopOpt (base : UInt64) (n : UInt32) : BaseIO UInt64 := do
  let mut i : UInt32 := 0
  let mut acc : UInt64 := 0
  while i < n do
    let rawLen : UInt32 := (← simRd32 (base + i.toUInt64)) &&& 127
    let pktLen : UInt32 := if rawLen < 60 then 60 else rawLen
    let s : MiniSlice := { ptr := base + i.toUInt64 * 16, len := pktLen }
    if rawLen < 60 then
      simWr32 (base + i.toUInt64) rawLen
    let v ← borrowMiniSlice s
    acc := acc + v
    i := i + 1
  return acc

/-- Issue #1 regression: `while` loop carrying pure-heap `Prod Nat (Array UInt8)` (0 scalar leaves)
    must pass ownership check cleanly. -/
def heapProdWhileLoop (n : Nat) : BaseIO Nat := do
  let mut i : Nat := 0
  let mut arr : Array UInt8 := #[]
  while i < n do
    arr := arr.push i.toUInt8
    i := i + 1
  return arr.size

/-! ### Optimized (`compiler.scalarizeLoops := true`, default) -/

/-- Shape 1: `for i in [:8]` with `let mut firstIdx : UInt32` + early `return (natPort, isNew)`. -/
@[export lean_test_loops_probe_for_opt]
def probeForOpt (tblPa : UInt64) (baseIdx : UInt32) (proto : UInt8)
    (targetMeta : UInt32) (pktBytes : UInt64) : BaseIO (UInt16 × Bool) := do
  let mut firstIdx : UInt32 := baseIdx
  for i in [:8] do
    let idx := (baseIdx + i.toUInt32) &&& 1023
    if i == 0 then firstIdx := idx
    let ePa := tblPa + idx.toUInt64 * 32
    let metaW ← simRd32 ePa
    if (metaW &&& 0xFF) == targetMeta then
      let natPort : UInt16 := 40000 + idx.toUInt16
      simWr32 (ePa + 0) ((natPort.toUInt32 <<< 16) ||| (proto.toUInt32 <<< 8) ||| 1)
      simWr64 (ePa + 16) pktBytes
      return (natPort, true)
    let eProto := ((metaW >>> 8) &&& 0xFF).toUInt8
    if eProto == proto then
      let p ← simRd64 (ePa + 16)
      simWr64 (ePa + 16) (p + pktBytes)
      return ((metaW >>> 16).toUInt16, false)
  let ePa := tblPa + firstIdx.toUInt64 * 32
  let natPort : UInt16 := 40000 + firstIdx.toUInt16
  simWr32 (ePa + 0) ((natPort.toUInt32 <<< 16) ||| (proto.toUInt32 <<< 8) ||| 1)
  return (natPort, true)

/-- Shape 3a: bounded `for _ in [:200]` spin loop with 1 `let mut` + `break`. -/
@[export lean_test_loops_spin_break_opt]
def spinBreakOpt (dTdhR : UInt64) (mask nextTail : UInt32) : BaseIO UInt32 := do
  let mut dTdh := (← simRd32 dTdhR) &&& mask
  for i in [:200] do
    if nextTail != dTdh then break
    simPause
    dTdh := (← simRd32 (dTdhR + i.toUInt64)) &&& mask
  return dTdh

/-- Shape 3b: bounded `for _ in [:200]` spin loop with 2 `let mut` scalars + `break`. -/
@[export lean_test_loops_spin_multi_opt]
def spinBreakMultiOpt (dTdhR : UInt64) (mask nextTail : UInt32) : BaseIO UInt64 := do
  let mut dTdh := (← simRd32 dTdhR) &&& mask
  let mut spins : UInt32 := 0
  for i in [:200] do
    if nextTail != dTdh then break
    simPause
    dTdh := (← simRd32 (dTdhR + i.toUInt64)) &&& mask
    spins := spins + 1
  return (dTdh.toUInt64 <<< 32) ||| spins.toUInt64

/-- Shape 2: nested `while running` / `while batch < 64` with 12+ `let mut` scalars
    (`UInt32`, `UInt64`, `Bool`) + `break` + inner `for _ in [:200]` spin. -/
@[export lean_test_loops_nested_while_opt]
def nestedWhileOpt (sRBase dTBase sRdtR dTdhR dTdtR : UInt64) (mask : UInt32)
    (endMs : UInt64) : BaseIO UInt64 := do
  let mut rxCur : UInt32 := 0
  let mut txTail : UInt32 := 0
  let mut dTdh : UInt32 := (← simRd32 dTdhR) &&& mask
  let mut rxMatchPkts : UInt64 := 0
  let mut txFwdPkts : UInt64 := 0
  let mut wireBytes : UInt64 := 0
  let mut txDrops : UInt64 := 0
  let mut newFlows : UInt64 := 0
  let mut allRxPkts : UInt64 := 0
  let mut allRxBytes : UInt64 := 0
  let mut outer : UInt32 := 0
  let mut running : Bool := true
  while running do
    let mut batch : UInt32 := 0
    let mut batchTx : UInt32 := 0
    let mut lastRdt : UInt32 := 0
    while batch < 64 do
      let rdPa := sRBase + rxCur.toUInt64 * 16
      let status ← simRd32 (rdPa + 8)
      if (status &&& 0x3F) == 0 && batch >= 12 then break
      let rawLen := ((← simRd32 (rdPa + 12)) &&& 0x3FF) + 64
      let matched := rawLen >= 42 && rawLen <= 1536
      if matched then
        rxMatchPkts := rxMatchPkts + 1
        let nextTail := (txTail + 1) &&& mask
        if nextTail == dTdh then
          for k in [:200] do
            dTdh := (← simRd32 (dTdhR + k.toUInt64)) &&& mask
            if nextTail != dTdh then break
            simPause
        if nextTail == dTdh then
          txDrops := txDrops + 1
        else
          let tdPa := dTBase + txTail.toUInt64 * 16
          simWr32 (tdPa + 8) rawLen
          txTail := nextTail
          batchTx := batchTx + 1
          txFwdPkts := txFwdPkts + 1
          wireBytes := wireBytes + rawLen.toUInt64
          if (rawLen &&& 1) == 1 then
            newFlows := newFlows + 1
      simWr64 (rdPa + 8) 0
      lastRdt := rxCur
      rxCur := (rxCur + 1) &&& mask
      batch := batch + 1
      allRxPkts := allRxPkts + 1
      allRxBytes := allRxBytes + rawLen.toUInt64
    if batch > 0 then
      simWr32 sRdtR lastRdt
      if batchTx > 0 then
        simWr32 dTdtR txTail
    outer := outer + 1
    if (outer &&& 0x3) == 0 then
      if (← simTimeMs outer) >= endMs then
        running := false
  return rxMatchPkts + txFwdPkts * 3 + wireBytes * 5 + txDrops * 7 +
    newFlows * 11 + allRxPkts * 13 + allRxBytes * 17 + rxCur.toUInt64 + txTail.toUInt64

/-! ### Unoptimized A/B Baseline (`compiler.scalarizeLoops := false`) -/

section Unopt
set_option compiler.scalarizeLoops false

@[noinline] def simRd32Base (addr : UInt64) : BaseIO UInt32 :=
  pure ((addr ^^^ (addr >>> 7)).toUInt32)

@[export lean_test_loops_probe_for_base]
def probeForBase (tblPa : UInt64) (baseIdx : UInt32) (proto : UInt8)
    (targetMeta : UInt32) (pktBytes : UInt64) : BaseIO (UInt16 × Bool) := do
  let mut firstIdx : UInt32 := baseIdx
  for i in [:8] do
    let idx := (baseIdx + i.toUInt32) &&& 1023
    if i == 0 then firstIdx := idx
    let ePa := tblPa + idx.toUInt64 * 32
    let metaW ← simRd32Base ePa
    if (metaW &&& 0xFF) == targetMeta then
      let natPort : UInt16 := 40000 + idx.toUInt16
      simWr32 (ePa + 0) ((natPort.toUInt32 <<< 16) ||| (proto.toUInt32 <<< 8) ||| 1)
      simWr64 (ePa + 16) pktBytes
      return (natPort, true)
    let eProto := ((metaW >>> 8) &&& 0xFF).toUInt8
    if eProto == proto then
      let p ← simRd64 (ePa + 16)
      simWr64 (ePa + 16) (p + pktBytes)
      return ((metaW >>> 16).toUInt16, false)
  let ePa := tblPa + firstIdx.toUInt64 * 32
  let natPort : UInt16 := 40000 + firstIdx.toUInt16
  simWr32 (ePa + 0) ((natPort.toUInt32 <<< 16) ||| (proto.toUInt32 <<< 8) ||| 1)
  return (natPort, true)

@[export lean_test_loops_spin_break_base]
def spinBreakBase (dTdhR : UInt64) (mask nextTail : UInt32) : BaseIO UInt32 := do
  let mut dTdh := (← simRd32Base dTdhR) &&& mask
  for i in [:200] do
    if nextTail != dTdh then break
    simPause
    dTdh := (← simRd32Base (dTdhR + i.toUInt64)) &&& mask
  return dTdh

@[export lean_test_loops_spin_multi_base]
def spinBreakMultiBase (dTdhR : UInt64) (mask nextTail : UInt32) : BaseIO UInt64 := do
  let mut dTdh := (← simRd32Base dTdhR) &&& mask
  let mut spins : UInt32 := 0
  for i in [:200] do
    if nextTail != dTdh then break
    simPause
    dTdh := (← simRd32Base (dTdhR + i.toUInt64)) &&& mask
    spins := spins + 1
  return (dTdh.toUInt64 <<< 32) ||| spins.toUInt64

@[export lean_test_loops_nested_while_base]
def nestedWhileBase (sRBase dTBase sRdtR dTdhR dTdtR : UInt64) (mask : UInt32)
    (endMs : UInt64) : BaseIO UInt64 := do
  let mut rxCur : UInt32 := 0
  let mut txTail : UInt32 := 0
  let mut dTdh : UInt32 := (← simRd32Base dTdhR) &&& mask
  let mut rxMatchPkts : UInt64 := 0
  let mut txFwdPkts : UInt64 := 0
  let mut wireBytes : UInt64 := 0
  let mut txDrops : UInt64 := 0
  let mut newFlows : UInt64 := 0
  let mut allRxPkts : UInt64 := 0
  let mut allRxBytes : UInt64 := 0
  let mut outer : UInt32 := 0
  let mut running : Bool := true
  while running do
    let mut batch : UInt32 := 0
    let mut batchTx : UInt32 := 0
    let mut lastRdt : UInt32 := 0
    while batch < 64 do
      let rdPa := sRBase + rxCur.toUInt64 * 16
      let status ← simRd32Base (rdPa + 8)
      if (status &&& 0x3F) == 0 && batch >= 12 then break
      let rawLen := ((← simRd32Base (rdPa + 12)) &&& 0x3FF) + 64
      let matched := rawLen >= 42 && rawLen <= 1536
      if matched then
        rxMatchPkts := rxMatchPkts + 1
        let nextTail := (txTail + 1) &&& mask
        if nextTail == dTdh then
          for k in [:200] do
            dTdh := (← simRd32Base (dTdhR + k.toUInt64)) &&& mask
            if nextTail != dTdh then break
            simPause
        if nextTail == dTdh then
          txDrops := txDrops + 1
        else
          let tdPa := dTBase + txTail.toUInt64 * 16
          simWr32 (tdPa + 8) rawLen
          txTail := nextTail
          batchTx := batchTx + 1
          txFwdPkts := txFwdPkts + 1
          wireBytes := wireBytes + rawLen.toUInt64
          if (rawLen &&& 1) == 1 then
            newFlows := newFlows + 1
      simWr64 (rdPa + 8) 0
      lastRdt := rxCur
      rxCur := (rxCur + 1) &&& mask
      batch := batch + 1
      allRxPkts := allRxPkts + 1
      allRxBytes := allRxBytes + rawLen.toUInt64
    if batch > 0 then
      simWr32 sRdtR lastRdt
      if batchTx > 0 then
        simWr32 dTdtR txTail
    outer := outer + 1
    if (outer &&& 0x3) == 0 then
      if (← simTimeMs outer) >= endMs then
        running := false
  return rxMatchPkts + txFwdPkts * 3 + wireBytes * 5 + txDrops * 7 +
    newFlows * 11 + allRxPkts * 13 + allRxBytes * 17 + rxCur.toUInt64 + txTail.toUInt64

end Unopt

/-!
Regression test for `SiloEl2/Dvfs.discoverFvmap`:
1. `discoverFvmapReg`: `let (mg, doms) ← probeFvmapAtReg candPa` returns an opaque
   `UInt32 × List UInt32` whose `Prod.mk mg doms` is CSE'd back to the call result `val`
   when updating `(bestPa, bestMagic, bestDoms)`.
2. `siblingOpaqueProdReg`: one branch destructures `val : UInt32 × List UInt32` while a
   sibling branch forwards `val` undestructured into `(candPa, val)`, verifying lexical
   scoping of `knownProd` across sibling `cases` branches.
-/

@[noinline]
def rawProbeReg (pa : UInt64) : BaseIO UInt64 := do
  let idx := ((pa >>> 2) &&& 0xFF).toUInt32
  if idx == 19 then
    return (1 : UInt64) <<< 33
  return (0x6000 + idx * 16).toUInt64

@[noinline]
def probeFvmapAtReg (pa : UInt64) : BaseIO (UInt32 × List UInt32) := do
  let k := ((pa >>> 4) &&& 3).toUInt32
  if k == 0 then
    return (0xCAFE0000, [10])
  else if k == 1 then
    return (0xCAFE0001, [10, 20, 30])
  else
    return (0xCAFE0002, [10, 20])

@[inline]
def probeRd32Reg? (pa : UInt64) : BaseIO (Option UInt32) := do
  let raw ← rawProbeReg pa
  return if (raw >>> 32) != 0 then none else some raw.toUInt32

@[noinline]
def discoverFvmapReg (valid : Bool) (numPlugins : UInt32) (pluginsOff : UInt32) :
    BaseIO (UInt64 × UInt32 × List UInt32) := do
  let mut bestPa : UInt64 := 0
  let mut bestMagic : UInt32 := 0
  let mut bestDoms : List UInt32 := []
  for i in [:24] do
    let pa := 0x1570A020 + i.toUInt64 * 4
    match ← probeRd32Reg? pa with
    | none => break
    | some off =>
      if off >= 0x5000 && off <= 0x54000 && (off &&& 3) == 0 then
        let candPa := 0x15700000 + off.toUInt64
        if candPa < 0x15758000 then
          let (mg, doms) ← probeFvmapAtReg candPa
          if doms.length > bestDoms.length then
            bestPa := candPa
            bestMagic := mg
            bestDoms := doms
          else if bestPa == 0 && mg != 0 && mg != 0xFFFFFFFF then
            bestPa := candPa
            bestMagic := mg
  if bestDoms.isEmpty && valid && numPlugins > 0 && numPlugins <= 32 then
    let plugBase := 0x15700000 + pluginsOff.toUInt64
    if plugBase < 0x15758000 then
      for i in [:64] do
        let wPa := plugBase + i.toUInt64 * 4
        if wPa >= 0x15758000 then break
        match ← probeRd32Reg? wPa with
        | none => break
        | some fOff =>
          if fOff >= 0x5000 && fOff <= 0x54000 && (fOff &&& 3) == 0 then
            let candPa := 0x15700000 + fOff.toUInt64
            let (mg, doms) ← probeFvmapAtReg candPa
            if doms.length > bestDoms.length then
              bestPa := candPa
              bestMagic := mg
              bestDoms := doms
  return (bestPa, bestMagic, bestDoms)

set_option compiler.scalarizeLoops false in
@[noinline]
def discoverFvmapRegBase (valid : Bool) (numPlugins : UInt32) (pluginsOff : UInt32) :
    BaseIO (UInt64 × UInt32 × List UInt32) := do
  let mut bestPa : UInt64 := 0
  let mut bestMagic : UInt32 := 0
  let mut bestDoms : List UInt32 := []
  for i in [:24] do
    let pa := 0x1570A020 + i.toUInt64 * 4
    match ← probeRd32Reg? pa with
    | none => break
    | some off =>
      if off >= 0x5000 && off <= 0x54000 && (off &&& 3) == 0 then
        let candPa := 0x15700000 + off.toUInt64
        if candPa < 0x15758000 then
          let (mg, doms) ← probeFvmapAtReg candPa
          if doms.length > bestDoms.length then
            bestPa := candPa
            bestMagic := mg
            bestDoms := doms
          else if bestPa == 0 && mg != 0 && mg != 0xFFFFFFFF then
            bestPa := candPa
            bestMagic := mg
  if bestDoms.isEmpty && valid && numPlugins > 0 && numPlugins <= 32 then
    let plugBase := 0x15700000 + pluginsOff.toUInt64
    if plugBase < 0x15758000 then
      for i in [:64] do
        let wPa := plugBase + i.toUInt64 * 4
        if wPa >= 0x15758000 then break
        match ← probeRd32Reg? wPa with
        | none => break
        | some fOff =>
          if fOff >= 0x5000 && fOff <= 0x54000 && (fOff &&& 3) == 0 then
            let candPa := 0x15700000 + fOff.toUInt64
            let (mg, doms) ← probeFvmapAtReg candPa
            if doms.length > bestDoms.length then
              bestPa := candPa
              bestMagic := mg
              bestDoms := doms
  return (bestPa, bestMagic, bestDoms)

@[noinline]
def siblingOpaqueProdReg (n : Nat) : BaseIO (UInt64 × (UInt32 × List UInt32)) := do
  let mut acc : UInt64 × (UInt32 × List UInt32) := (0, (0, []))
  for i in [:n] do
    let pa := 0x1000 + i.toUInt64 * 16
    let pair ← probeFvmapAtReg pa
    if (i &&& 1) == 0 then
      let (mg, doms) := pair
      if mg != 0 then
        acc := (pa, (mg + 1, doms))
    else
      acc := (pa, pair)
  return acc

/-!
Regression test for 0-parameter module constant returning a single-ctor struct of closures:
`StackAlloc.analyzeReturnSroa` and `EmitC.prepareReturnSroaPlans` must skip `decl.params.isEmpty`
so `EmitC` emits `_init_<c>` rather than colliding `lean_object* <c>;` with `<c>()`.
-/
structure ZeroParamOps where
  f : Nat → Nat
  g : Nat → Nat

@[noinline] def baseZeroParamOps : ZeroParamOps := { f := (· + 1), g := (· + 2) }

def myZeroParamOps : ZeroParamOps := { baseZeroParamOps with f := fun x => baseZeroParamOps.f x + 10 }

@[noinline] def useZeroParamOps (x : Nat) : Nat := myZeroParamOps.f x + myZeroParamOps.g x

/-!
Regression test for multi-callee `tailForwardCalls` return-SROA typedef sharing (`EmitC`):
two distinct `___sroa` callees with identical field layout forwarded by one caller must share
the same `_lean_sroa_t_<idx>` C typedef (`0` `-Wincompatible-pointer-types` warnings).
-/
@[noinline] def multiFwdCalleeA (x : String) : String × List String := (x, [x])
@[noinline] def multiFwdCalleeB (x : String) : String × List String := (x ++ "!", [])
@[noinline] def multiFwdCaller (b : Bool) (x : String) : String × List String :=
  if b then multiFwdCalleeA x else multiFwdCalleeB x
@[noinline] def useMultiFwd (x : String) : Nat :=
  let (s1, l1) := multiFwdCaller true x
  let (s2, l2) := multiFwdCaller false x
  s1.utf8ByteSize + s2.utf8ByteSize + l1.length + l2.length

def main : IO Unit := do
  -- Shape 1: early-return hit, early-return proto match, and full-8-probe fallback
  let p1o ← probeForOpt 0x10000 5 17 0xA0 128
  let p1b ← probeForBase 0x10000 5 17 0xA0 128
  if p1o != p1b then throw <| IO.userError s!"probe1 mismatch: {p1o} vs {p1b}"

  let p2o ← probeForOpt 0x20000 13 0 0xFF 256
  let p2b ← probeForBase 0x20000 13 0 0xFF 256
  if p2o != p2b then throw <| IO.userError s!"probe2 mismatch: {p2o} vs {p2b}"

  let p3o ← probeForOpt 0x30000 7 99 0xFE 512
  let p3b ← probeForBase 0x30000 7 99 0xFE 512
  if p3o != p3b then throw <| IO.userError s!"probe3 mismatch: {p3o} vs {p3b}"

  -- Shape 3: single and multi-mut spin loops with break
  let s1o ← spinBreakOpt 0x4000 255 0
  let s1b ← spinBreakBase 0x4000 255 0
  if s1o != s1b then throw <| IO.userError s!"spin1 mismatch: {s1o} vs {s1b}"

  let s2o ← spinBreakMultiOpt 0x4000 255 128
  let s2b ← spinBreakMultiBase 0x4000 255 128
  if s2o != s2b then throw <| IO.userError s!"spin2 mismatch: {s2o} vs {s2b}"

  -- Shape 2: nested while running / while batch < 64 with 12+ let mut scalars
  let w1o ← nestedWhileOpt 0x100000 0x200000 0x300000 0x400000 0x500000 255 12
  let w1b ← nestedWhileBase 0x100000 0x200000 0x300000 0x400000 0x500000 255 12
  if w1o != w1b then throw <| IO.userError s!"while mismatch: {w1o} vs {w1b}"

  let sj ← sliceJpLoopOpt 0x8000 16
  let hp ← heapProdWhileLoop 10
  let fv1 ← discoverFvmapReg true 4 0x6000
  let fv2 ← discoverFvmapRegBase true 4 0x6000
  if fv1 != fv2 then throw <| IO.userError s!"discoverFvmap mismatch: {fv1} vs {fv2}"
  let sb ← siblingOpaqueProdReg 8
  if sb.1 == 0 then throw <| IO.userError "siblingOpaqueProdReg unexpected 0"
  if useZeroParamOps 5 != 23 then
    throw <| IO.userError s!"useZeroParamOps mismatch: {useZeroParamOps 5}"
  if useMultiFwd "hi" != 6 then
    throw <| IO.userError s!"useMultiFwd mismatch: {useMultiFwd "hi"}"
  IO.println s!"probe1={p1o}"
  IO.println s!"probe2={p2o}"
  IO.println s!"probe3={p3o}"
  IO.println s!"spin1={s1o}"
  IO.println s!"spin2={s2o}"
  IO.println s!"while={w1o}"
  IO.println s!"sliceJp={sj}"
  IO.println s!"heapProd={hp}"
  IO.println "AB_MATCH=OK"
