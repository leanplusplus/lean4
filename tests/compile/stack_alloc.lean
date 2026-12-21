/-!
End-to-end runtime, C-emission, and `-O3` disassembly test suite for non-escaping `.stackLocal`
constructor lowering, per-function stack frame word budget (`maxStackFrameWords := 512`),
recursive-SCC default skip + opt-in, per-iteration loop temporaries vs. loop-carried escapes,
and fail-closed escape analysis.
-/

structure Vec4 where
  x : UInt64
  y : UInt64
  z : UInt64
  w : UInt64
  deriving Inhabited

@[inline] def mkVec4 (x y z w : UInt64) : @* Vec4 :=
  { x, y, z, w }

@[inline] def bumpVec4 (v : @* Vec4) (dx dz : UInt64) : @* Vec4 :=
  { v with x := v.x + dx, z := v.z + dz }

@[noinline] def dotSelf (v : @& Vec4) : UInt64 :=
  v.x * v.x + v.y * v.y + v.z * v.z + v.w * v.w

@[noinline] def sumVec4 (v : @& Vec4) : UInt64 :=
  v.x + v.y + v.z + v.w

/-- Non-escaping `@*` struct borrowed by `@&` callees and projected locally: `0` heap alloc/free. -/
@[export lean_test_stack_ok_borrowed_scalar]
def stackOkBorrowedScalar (a b : UInt64) : UInt64 :=
  let v := mkVec4 a b (a + b) (b - a)
  dotSelf v + sumVec4 v + v.z

/-- Non-escaping `@*` struct mutated in place across chained updates (`expandUnique` + `.stackLocal`). -/
@[export lean_test_stack_ok_inplace_update]
def stackOkInplaceUpdate (a b : UInt64) : UInt64 :=
  let v := mkVec4 a b 10 20
  let v := bumpVec4 v 3 4
  let v := bumpVec4 v 1 6
  sumVec4 v + v.x

structure MixedScalar where
  u32 : UInt32
  u16 : UInt16
  u8  : UInt8
  usz : USize

@[inline] def mkMixed (a : UInt32) (b : UInt16) (c : UInt8) (d : USize) : @* MixedScalar :=
  { u32 := a, u16 := b, u8 := c, usz := d }

@[noinline] def readMixed (m : @& MixedScalar) : UInt64 :=
  m.u32.toUInt64 + m.u16.toUInt64 + m.u8.toUInt64 + m.usz.toUInt64

/-- Non-escaping struct with `USize` + non-8-byte-aligned scalar tail (`ssize % 8 != 0`). -/
@[export lean_test_stack_ok_odd_scalar_padding]
def stackOkOddScalarPadding (a : UInt32) (b : UInt16) (c : UInt8) (d : USize) : UInt64 :=
  let m := mkMixed a b c d
  readMixed m

structure TaggedArr where
  tag : UInt64
  arr : Array UInt64

@[noinline] def scoreTaggedArr (t : @& TaggedArr) : UInt64 :=
  t.tag + t.arr.size.toUInt64

/-- Non-escaping struct holding a heap object field (`objs = 1`): stack parent, child RC released cleanly. -/
@[export lean_test_stack_ok_with_heap_child]
def stackOkWithHeapChild (arr : Array UInt64) (k : UInt64) : UInt64 :=
  let t : TaggedArr := { tag := k, arr := arr }
  scoreTaggedArr t + t.tag

/-- Non-escaping `@*` struct live across `cases` branches and a join point (`jp`). -/
@[export lean_test_stack_ok_branch_and_jp]
def stackOkBranchAndJp (flag : Bool) (a b : UInt64) : UInt64 :=
  let v := mkVec4 a b (a + 10) (b + 20)
  let part := if flag then dotSelf v else sumVec4 v
  part + v.w

/-! ## Recursive-SCC Guard, Opt-In Per-Iteration Loop Temporaries, and Frame Budget Cap -/

/-- Recursive SCC without opt-in skips stack allocation (`0` `LEAN_STACK_CTOR`, uses `lean_alloc_ctor`). -/
@[export lean_test_rec_default_heap]
partial def recDefaultHeap (steps : UInt64) (acc : UInt64) : UInt64 :=
  if steps == 0 then
    acc
  else
    let tmp := mkVec4 steps acc 1 2
    recDefaultHeap (steps - 1) (acc + sumVec4 tmp)

set_option compiler.stackAlloc.allowRecursive true in
/--
Opted-in tail-recursive loop (`allowRecursive = true`): per-iteration non-escaping `tmp` is
stack-allocated in a fixed-size C frame (`0` `lean_alloc_ctor`, `0` `mi_free` across all iterations!).
-/
@[export lean_test_rec_optin_stack_temp]
partial def recOptInStackTemp (steps : UInt64) (acc : UInt64) : UInt64 :=
  if steps == 0 then
    acc
  else
    let tmp := mkVec4 steps acc 1 2
    let tmp := bumpVec4 tmp 3 4
    recOptInStackTemp (steps - 1) (acc + sumVec4 tmp)

set_option compiler.stackAlloc.allowRecursive true in
/--
Mixed opted-in recursive `@&` loop (`allowRecursive = true`):
- `tmp` is strictly per-iteration and dead before recursion -> stack-allocated (`1` `LEAN_STACK_CTOR`)!
- `cur` is passed across the recursive call (`!sccNames.contains fn`) -> MUST stay on the heap (`1` `lean_alloc_ctor`)!
-/
@[noinline] partial def recOptInMixedLoop (steps : UInt64) (prev : @& Vec4) : UInt64 :=
  if steps == 0 then
    prev.x * 1000 + prev.y * 100 + prev.z * 10 + prev.w
  else
    let tmp := mkVec4 prev.x 1 0 0
    let delta := sumVec4 tmp - prev.x
    let cur : Vec4 := { x := prev.y + delta, y := prev.x, z := prev.w, w := prev.z }
    recOptInMixedLoop (steps - 1) cur

@[export lean_test_rec_optin_mixed_caller]
def recOptInMixedCaller (steps : UInt64) (x : UInt64) : UInt64 :=
  let initVec := mkVec4 x (x + 1) (x + 2) (x + 3)
  recOptInMixedLoop steps initVec

/-- 63-payload-word struct (`ctorStackWords = 1 + 63 = 64` words = 512 B). -/
structure Block64Words where
  w00 : UInt64 := 0
  w01 : UInt64 := 0
  w02 : UInt64 := 0
  w03 : UInt64 := 0
  w04 : UInt64 := 0
  w05 : UInt64 := 0
  w06 : UInt64 := 0
  w07 : UInt64 := 0
  w08 : UInt64 := 0
  w09 : UInt64 := 0
  w10 : UInt64 := 0
  w11 : UInt64 := 0
  w12 : UInt64 := 0
  w13 : UInt64 := 0
  w14 : UInt64 := 0
  w15 : UInt64 := 0
  w16 : UInt64 := 0
  w17 : UInt64 := 0
  w18 : UInt64 := 0
  w19 : UInt64 := 0
  w20 : UInt64 := 0
  w21 : UInt64 := 0
  w22 : UInt64 := 0
  w23 : UInt64 := 0
  w24 : UInt64 := 0
  w25 : UInt64 := 0
  w26 : UInt64 := 0
  w27 : UInt64 := 0
  w28 : UInt64 := 0
  w29 : UInt64 := 0
  w30 : UInt64 := 0
  w31 : UInt64 := 0
  w32 : UInt64 := 0
  w33 : UInt64 := 0
  w34 : UInt64 := 0
  w35 : UInt64 := 0
  w36 : UInt64 := 0
  w37 : UInt64 := 0
  w38 : UInt64 := 0
  w39 : UInt64 := 0
  w40 : UInt64 := 0
  w41 : UInt64 := 0
  w42 : UInt64 := 0
  w43 : UInt64 := 0
  w44 : UInt64 := 0
  w45 : UInt64 := 0
  w46 : UInt64 := 0
  w47 : UInt64 := 0
  w48 : UInt64 := 0
  w49 : UInt64 := 0
  w50 : UInt64 := 0
  w51 : UInt64 := 0
  w52 : UInt64 := 0
  w53 : UInt64 := 0
  w54 : UInt64 := 0
  w55 : UInt64 := 0
  w56 : UInt64 := 0
  w57 : UInt64 := 0
  w58 : UInt64 := 0
  w59 : UInt64 := 0
  w60 : UInt64 := 0
  w61 : UInt64 := 0
  w62 : UInt64 := 0

@[inline] def mkBlock64 (x : UInt64) : @* Block64Words :=
  { w00 := x, w31 := x * 2, w62 := x + 10 }

@[noinline] def sumBlock64 (b : @& Block64Words) : UInt64 :=
  b.w00 + b.w31 + b.w62

/--
10 non-escaping 64-word blocks (640 words total > `maxStackFrameWords = 512`):
first 8 blocks (512 words = 4 KiB) promote to `LEAN_STACK_CTOR`, remaining 2 fall back to `lean_alloc_ctor`.
-/
@[export lean_test_frame_budget_cap]
def frameBudgetCap (x : UInt64) : UInt64 :=
  let b1 := mkBlock64 (x + 1)
  let b2 := mkBlock64 (x + 2)
  let b3 := mkBlock64 (x + 3)
  let b4 := mkBlock64 (x + 4)
  let b5 := mkBlock64 (x + 5)
  let b6 := mkBlock64 (x + 6)
  let b7 := mkBlock64 (x + 7)
  let b8 := mkBlock64 (x + 8)
  let b9 := mkBlock64 (x + 9)
  let b10 := mkBlock64 (x + 10)
  sumBlock64 b1 + sumBlock64 b2 + sumBlock64 b3 + sumBlock64 b4 + sumBlock64 b5 +
    sumBlock64 b6 + sumBlock64 b7 + sumBlock64 b8 + sumBlock64 b9 + sumBlock64 b10

/-! ## Adversarial Escape Controls (must remain heap-allocated) -/

/-- Escape via `return`: must allocate on the heap. -/
@[export lean_test_escape_returned]
def escapeReturned (x : UInt64) : @* Vec4 :=
  mkVec4 x (x + 1) (x + 2) (x + 3)

/-- Escape by storing as an object field inside a returned heap pair (`ctor` / `oset` arg). -/
@[export lean_test_escape_stored_pair]
def escapeStoredPair (x : UInt64) : Vec4 × UInt64 :=
  let v := mkVec4 x (x + 1) (x + 2) (x + 3)
  (v, 99)

/-- Escape by storing into a dynamic `Array`. -/
@[export lean_test_escape_stored_array]
def escapeStoredArray (x : UInt64) : Array Vec4 :=
  let v := mkVec4 x (x + 1) (x + 2) (x + 3)
  let arr : Array Vec4 := Array.mkEmpty 2
  arr.push v

@[noinline] def addWithVec (v : Vec4) (k : UInt64) : UInt64 :=
  sumVec4 v + k

/-- Escape by capture in a partial application closure (`pap`) returned inside a pair. -/
@[export lean_test_escape_captured_closure]
def escapeCapturedClosure (x : UInt64) : (UInt64 → UInt64) × UInt64 :=
  let v := mkVec4 x (x + 1) (x + 2) (x + 3)
  (addWithVec v, 0)

@[noinline] def consumeOwnedVec (v : @* Vec4) : UInt64 :=
  v.x + v.w

/-- Escape by passing to an owned `@*` (`.unique`) callee parameter. -/
@[export lean_test_escape_passed_owned_unique]
def escapePassedOwnedUnique (x : UInt64) : UInt64 :=
  let v := mkVec4 x (x + 1) (x + 2) (x + 3)
  consumeOwnedVec v

@[noinline] def idBorrowVec (v : @& Vec4) : Vec4 :=
  v

/-- Escape through a `@&` parameter whose callee retains/returns the borrowed value (`lendsAt = false`). -/
@[export lean_test_escape_borrow_retains]
def escapeBorrowRetains (x : UInt64) : Vec4 :=
  let v : Vec4 := { x := x, y := x + 1, z := x + 2, w := x + 3 }
  idBorrowVec v

def loopMutVec : Nat → @* Vec4 → @* Vec4
  | 0, v => v
  | n + 1, v => loopMutVec n { v with x := v.x + 1, y := v.y + 2 }

/-- Escape into a loop accumulator mutated across iterations. -/
@[export lean_test_escape_loop_accumulator]
def escapeLoopAccumulator (steps : Nat) : @* Vec4 :=
  let v := mkVec4 0 0 10 20
  loopMutVec steps v

/--
Adversarial self-recursive `@&` loop swapping fields each iteration: `cur` must NOT share a stack
slot with `prev` across iterations (`sccNames` fail-closed check keeps `cur` on the heap).
-/
@[noinline] def swapBorrowLoop : Nat → @& Vec4 → UInt64
  | 0, prev => prev.x * 1000 + prev.y * 100 + prev.z * 10 + prev.w
  | n + 1, prev =>
    let cur : Vec4 := { x := prev.y, y := prev.x, z := prev.w, w := prev.z }
    swapBorrowLoop n cur

@[export lean_test_escape_self_tail_borrow_loop]
def escapeSelfTailBorrowLoop (steps : Nat) (x : UInt64) : UInt64 :=
  let initVec := mkVec4 x (x + 1) (x + 2) (x + 3)
  swapBorrowLoop steps initVec

@[noinline] def mkVec4Plain (x : UInt64) : Vec4 :=
  { x := x, y := x + 1, z := x + 2, w := x + 3 }

/-- Runtime `claim%` keeps heap `m_rc == 1` so `lean_dbg_trace_if_shared` succeeds without panic. -/
@[noinline] def claimRuntimeOk (x : UInt64) : UInt64 :=
  let v := mkVec4Plain x
  let u := claim% "local_vec" v
  sumVec4 u

def main : IO Unit := do
  IO.println s!"borrowed_scalar={stackOkBorrowedScalar 3 4}"
  IO.println s!"inplace_update={stackOkInplaceUpdate 2 5}"
  IO.println s!"odd_scalar_padding={stackOkOddScalarPadding 100 20 3 1000}"
  IO.println s!"with_heap_child={stackOkWithHeapChild #[10, 20, 30] 40}"
  IO.println s!"branch_jp_true={stackOkBranchAndJp true 1 2}"
  IO.println s!"branch_jp_false={stackOkBranchAndJp false 1 2}"
  IO.println s!"rec_default_heap={recDefaultHeap 5 0}"
  IO.println s!"rec_optin_stack_temp={recOptInStackTemp 5 0}"
  IO.println s!"rec_optin_mixed_caller={recOptInMixedCaller 3 1}"
  IO.println s!"frame_budget_cap={frameBudgetCap 2}"

  let r1 := escapeReturned 5
  IO.println s!"escape_returned={sumVec4 r1}"
  let (r2, tag2) := escapeStoredPair 9
  IO.println s!"escape_stored_pair={sumVec4 r2 + tag2}"
  let arr3 := escapeStoredArray 4
  IO.println s!"escape_stored_array={sumVec4 arr3[0]!}"
  let (fn4, extra4) := escapeCapturedClosure 3
  IO.println s!"escape_captured_closure={fn4 100 + extra4}"
  IO.println s!"escape_passed_owned_unique={escapePassedOwnedUnique 7}"
  let r6 := escapeBorrowRetains 11
  IO.println s!"escape_borrow_retains={sumVec4 r6}"
  let r7 := escapeLoopAccumulator 5
  IO.println s!"escape_loop_accumulator={sumVec4 r7}"
  IO.println s!"escape_self_tail_borrow_loop={escapeSelfTailBorrowLoop 3 1}"
  IO.println s!"claim_runtime_ok={claimRuntimeOk 8}"
