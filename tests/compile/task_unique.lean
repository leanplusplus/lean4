/-!
Runtime verification of unique `@*` ownership transfer across `Task.spawnUnique`,
`UniqueTask.spawn` + `UniqueTask.take`, `BaseIO.asTaskUnique`, and `IO.asTaskUnique` on dedicated
worker threads:
- `markLinear` buffers (`ByteArray`, `Array`, `String`) stay exclusive (`m_rc == 1`, single-threaded
  RC, NOT MT atomic) across task boundaries, so in-place updates do NOT copy and do NOT panic.
- `dbgTraceIfShared` inside receiving tasks prints zero `shared RC` diagnostics.
- Mixed structures (one `@*` linear field + one shared field still read on the sender thread)
  keep the unique field exclusive while safely promoting only the shared field to MT.
-/

structure MixedPayload where
  priv : @* ByteArray
  shared : ByteArray

@[noinline] def mkFreshStr (n : Nat) : @* String :=
  claim% "fresh string" (String.ofList (List.replicate n 'a'))

def say (s : String) : IO Unit := do
  IO.println s
  (← IO.getStdout).flush

def main : IO Unit := do
  -- 1. Pure `Task.spawnUnique` on a dedicated OS thread with `ByteArray.markLinear`.
  let b1 : @* ByteArray := ((ByteArray.emptyWithCapacity 16).push 1).markLinear
  let t1 := Task.spawnUnique (prio := .dedicated) b1 fun b =>
    let b := dbgTraceIfShared "t1_entry" b
    let b := b.push 2
    let b := b.push 3
    let b := dbgTraceIfShared "t1_after_push" b
    b.size
  -- Repeated `Task.get` confirms the `Task` wrapper itself remains MT-safe.
  say s!"t1 {t1.get} {t1.get}"

  -- 2. Chained two-hop `Task.spawnUnique` (`main -> worker1 -> worker2`) with `Array.markLinear`.
  let a1 : @* Array Nat := ((Array.emptyWithCapacity 8).push 10).markLinear
  let t2 := Task.spawnUnique (prio := .dedicated) a1 fun xs =>
    let xs := dbgTraceIfShared "t2_hop1" xs
    let xs := xs.push 20
    let inner := Task.spawnUnique (prio := .dedicated) xs fun ys =>
      let ys := dbgTraceIfShared "t2_hop2" ys
      let ys := ys.push 30
      let ys := ys.set! 0 99
      let ys := dbgTraceIfShared "t2_hop2_end" ys
      ys.foldl (· + ·) 0
    inner.get
  say s!"t2 {t2.get}"

  -- 3. `BaseIO.asTaskUnique` on a dedicated thread with `String.markLinear`.
  let s1 : @* String := (mkFreshStr 3).markLinear
  let t3 ← BaseIO.asTaskUnique (prio := .dedicated) s1 fun s => do
    let s := dbgTraceIfShared "t3_entry" s
    let s := s.push 'd'
    let s := dbgTraceIfShared "t3_after_push" s
    return s.length
  say s!"t3 {t3.get}"

  -- 4. `IO.asTaskUnique` on a dedicated thread with `ByteArray.markLinear`.
  let b4 : @* ByteArray := ((ByteArray.emptyWithCapacity 8).push 7).markLinear
  let t4 ← IO.asTaskUnique (prio := .dedicated) b4 fun b => do
    let b := dbgTraceIfShared "t4_entry" b
    let b := b.push 8 |>.push 9
    return b.size
  match t4.get with
  | .ok n => say s!"t4 ok {n}"
  | .error e => say s!"t4 err {e}"

  -- 5. Mixed struct: unique linear field stays `m_rc == 1` while shared field is safely MT-promoted
  --    and read concurrently by both sender and receiver threads.
  let sharedBuf := (ByteArray.emptyWithCapacity 4).push 42 |>.push 43
  let privBuf : @* ByteArray := ((ByteArray.emptyWithCapacity 8).push 1).markLinear
  let payload : @* MixedPayload := { priv := privBuf, shared := sharedBuf }
  let t5 := Task.spawnUnique (prio := .dedicated) payload fun p =>
    let ⟨priv, sh⟩ := p
    let priv := dbgTraceIfShared "t5_priv" priv
    let priv := priv.push 2 |>.push 3
    priv.size + sh.size
  let senderRead := sharedBuf.size
  say s!"t5 {t5.get} {senderRead}"

  -- 6. Multi-round `UniqueTask.spawn` + `UniqueTask.take` round-trip (`main -> worker -> main -> worker -> main`)
  --    confirming `m_rc == 1` is preserved BOTH entering AND exiting tasks across 4 rounds!
  let mut rt : @* ByteArray := ((ByteArray.emptyWithCapacity 16).push 0).markLinear
  for i in 0...4 do
    let v : UInt8 := (i + 1).toUInt8
    let t := UniqueTask.spawn (prio := .dedicated) rt fun b =>
      let b := dbgTraceIfShared "t6_worker_in" b
      let b := b.push v
      dbgTraceIfShared "t6_worker_out" b
    rt := t.take
    rt := dbgTraceIfShared "t6_main_back" rt
  say s!"t6 {rt.size}"
