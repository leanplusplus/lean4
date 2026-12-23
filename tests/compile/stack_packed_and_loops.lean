/-!
End-to-end compile, C-emission, `-O3` SROA assembly, and runtime soundness tests for `#20`:
generalizing `.stackLocal` & loop-carried SROA lowering beyond `@*`/`@[secret]` to:
1. Non-escaping 2-field `UInt64` structs (`PackedPair`),
2. Tail-recursive and `for`-loop-carried `PackedPair` accumulators,
3. `for` / `let mut` loop-carried nested tuples (`tuple_loop_boxes` pattern: 2-var `*...n`,
   3-var `[0:n]`, runtime-initialized `let mut`, and mixed `Nat` + `UInt64` `let mut`),
4. Soundness controls (0-iteration loops, shared caller alias not mutated, escaping struct on heap).
-/

structure PackedPair where
  bits : UInt64
  victims : UInt64

@[inline] def PackedPair.setPc (s : PackedPair) (i v : UInt64) : PackedPair :=
  { s with bits := (s.bits &&& ~~~(3 <<< (5 * i))) ||| (v <<< (5 * i)) }

@[inline] def PackedPair.setVictim (s : PackedPair) (i v : UInt64) : PackedPair :=
  { s with victims := (s.victims &&& ~~~(7 <<< (3 * i))) ||| (v <<< (3 * i)) }

@[noinline] def sumPackedPair (p : @& PackedPair) : UInt64 :=
  p.bits + p.victims

/-- Non-`@*`, non-`@[secret]` non-escaping `PackedPair` borrowed by `@&`: `0` heap allocs. -/
@[export lean_test_s20_packed_borrow]
def packedPairBorrow (a b : UInt64) : UInt64 :=
  let p : PackedPair := ⟨a, b⟩
  let p := p.setPc 0 2
  sumPackedPair p + p.victims

/-- Self-tail-recursive loop carrying a non-`@*` `PackedPair`: SROA'd with `0` `lean_is_exclusive` / `lean_alloc_ctor`. -/
@[export lean_test_s20_packed_tail_loop]
partial def packedPairTailLoop (n : UInt64) (s : PackedPair) : UInt64 :=
  if n == 0 then
    s.bits + s.victims
  else
    let s' := (s.setPc (n &&& 3) (n &&& 3)).setVictim (n &&& 3) (n &&& 7)
    packedPairTailLoop (n - 1) s'

/-- Same-module caller of `packedPairTailLoop` with fresh `PackedPair`: `0` `lean_alloc_ctor` in caller & loop! -/
@[export lean_test_s20_packed_tail_caller]
def packedPairTailCaller (n a b : UInt64) : UInt64 :=
  packedPairTailLoop n ⟨a, b⟩

/-- `for i in *...n` with `let mut s : PackedPair`: `0` `lean_alloc_ctor` / `lean_is_exclusive`! -/
@[export lean_test_s20_packed_for_loop]
def packedPairForLoop (n : Nat) (a b : UInt64) : UInt64 := Id.run do
  let mut s : PackedPair := ⟨a, b⟩
  for i in *...n do
    let k := i.toUInt64
    s := (s.setPc (k &&& 3) ((k + 1) &&& 3)).setVictim (k &&& 3) ((k + 2) &&& 7)
  return s.bits + s.victims

/-- `for i in *...n` with 2 `let mut` `UInt64` counters (`Prod UInt64 UInt64`): `0` heap allocs, `0` `lean_is_exclusive`! -/
@[export lean_test_s20_for_two_mut]
def forRangeTwoMut (x : UInt64) (n : Nat) : UInt64 := Id.run do
  let mut acc1 : UInt64 := 0
  let mut acc2 : UInt64 := 0
  for i in *...n do
    let v := (x >>> i.toUInt64) &&& 7
    acc1 := acc1 + v
    acc2 := acc2 ^^^ v
  return acc1 * 100 + acc2

/-- `for _ in [0:n]` with 3 `let mut` `UInt64` counters (`tuple_loop_boxes.txt` pattern): `0` heap allocs, `0` `lean_is_exclusive`! -/
@[export lean_test_s20_for_three_mut]
def forLegacyThreeMut (x : UInt64) (n : Nat) : UInt64 := Id.run do
  let mut maxLevel : UInt64 := 0
  let mut maxCount : UInt64 := 0
  let mut shift : UInt64 := 0
  for _ in [0:n] do
    let v := (x >>> shift) &&& 7
    if maxLevel < v then
      maxLevel := v
      maxCount := 1
    else if v == maxLevel then
      maxCount := maxCount + 1
    shift := shift + 3
  return maxLevel * 100 + maxCount

/-- Runtime-initialized `let mut` tuple (`a := x0`, `b := y0`): `0` heap allocs in caller & loop! -/
@[export lean_test_s20_for_runtime_init]
def forRuntimeInitMut (n : Nat) (x0 y0 : UInt64) : UInt64 := Id.run do
  let mut a : UInt64 := x0
  let mut b : UInt64 := y0
  for i in *...n do
    let k := i.toUInt64
    a := a + k + 1
    b := b + (k &&& 3)
  return a * 1000 + b

/-- Mixed `let mut` (`UInt64` unboxed + `Nat` object leaf): `0` `Prod` allocs or `lean_box_uint64` in loop! -/
@[export lean_test_s20_for_mixed_mut]
def forMixedNatUInt64Mut (n : Nat) : UInt64 := Id.run do
  let mut sum : UInt64 := 0
  let mut cnt : Nat := 0
  for i in *...n do
    sum := sum + i.toUInt64
    cnt := cnt + 1
  return sum + cnt.toUInt64

/-- Escaping `PackedPair` returned to caller: must stay heap-allocated (`lean_alloc_ctor`). -/
@[export lean_test_s20_escape_packed]
def escapePackedPair (a b : UInt64) : PackedPair :=
  ⟨a, b⟩

def main : IO Unit := do
  IO.println s!"packed_borrow={packedPairBorrow 12 30}"
  IO.println s!"packed_tail_caller={packedPairTailCaller 10 0 0}"
  IO.println s!"packed_for_loop={packedPairForLoop 8 0 0}"
  IO.println s!"packed_for_loop_zero={packedPairForLoop 0 11 22}"
  IO.println s!"for_two_mut={forRangeTwoMut 0x123456789ABCDEF0 16}"
  IO.println s!"for_two_mut_zero={forRangeTwoMut 0xFF 0}"
  IO.println s!"for_three_mut={forLegacyThreeMut 0x737373 8}"
  IO.println s!"for_three_mut_zero={forLegacyThreeMut 0x737373 0}"
  IO.println s!"for_runtime_init={forRuntimeInitMut 6 5 7}"
  IO.println s!"for_runtime_init_zero={forRuntimeInitMut 0 5 7}"
  IO.println s!"for_mixed_mut={forMixedNatUInt64Mut 10}"
  -- Soundness check: passing a SHARED `PackedPair` to `packedPairTailLoop` must NOT mutate caller's copy!
  let sharedP := escapePackedPair 100 200
  let loopRes := packedPairTailLoop 5 sharedP
  IO.println s!"shared_preserved={sharedP.bits},{sharedP.victims}|loop={loopRes}"
