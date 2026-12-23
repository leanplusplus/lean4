/-!
Tests for `compiler.ownership.checkBorrowEscape` and `compiler.ownership.borrowEscapeAsError`:
diagnosing when an explicit `@&` borrowed parameter escapes (inserts hidden `inc`/`dec`, is
promoted to owned, or triggers `lean_mark_mt` promotion).
-/

@[noinline] def mix (x : UInt64) : UInt64 :=
  let h := x * 0x9E3779B97F4A7C15
  h ^^^ (h >>> 29)

@[inline] def probe (t : @& ByteArray) (key : UInt64) : UInt64 :=
  let i := ((mix key).toUSize &&& ((t.usize >>> 3) - 1)) <<< 3
  if h : i.toNat < t.size then (t.uget i h).toUInt64 else 0

@[noinline, export borrow_escape_test_step_owned]
def stepOwned (t : ByteArray) (acc i : UInt64) : UInt64 :=
  acc ^^^ probe t (i + acc)

@[noinline] def stepBorrow (t : @& ByteArray) (acc i : UInt64) : UInt64 :=
  acc ^^^ probe t (i + acc)

@[noinline] def consumeOwned (b : ByteArray) : Nat :=
  (b.push 1).size

@[noinline] def applyUnitFn (f : Unit → Nat) : Nat :=
  f ()

structure PairBuf where
  buf : ByteArray
  tag : Nat

/-! ## Clean `@&` patterns (zero warnings under `compiler.ownership.checkBorrowEscape`) -/

set_option compiler.ownership.checkBorrowEscape true in
#guard_msgs in
partial def loopBorrowClean (t : @& ByteArray) (acc i n : UInt64) : UInt64 :=
  if i == n then acc else loopBorrowClean t (stepBorrow t acc i) (i + 1) n

set_option compiler.ownership.checkBorrowEscape true in
#guard_msgs in
@[noinline] def readOnlyBorrow (t : @& ByteArray) : Nat :=
  t.size + t.size

set_option compiler.ownership.checkBorrowEscape true in
#guard_msgs in
@[noinline] def readProjClean (p : @& PairBuf) : Nat :=
  p.buf.size + p.tag

/-! ## Escaping `@&` patterns (warn with `checkBorrowEscape`, error with `borrowEscapeAsError`) -/

/-! `SharedRead.lean` 30x MT atomic RC bounce pattern: `@&` loop accidentally calls owned callee. -/
set_option compiler.ownership.checkBorrowEscape true in
/--
warning: borrow escape: in `loopBorrowCallsOwned`, explicit `@&` parameter `t` escapes — passed to owned parameter of `stepOwned` (inserts hidden `inc`/`dec`)
-/
#guard_msgs in
partial def loopBorrowCallsOwned (t : @& ByteArray) (acc i n : UInt64) : UInt64 :=
  if i == n then acc else loopBorrowCallsOwned t (stepOwned t acc i) (i + 1) n

/-! Explicit `@&` parameter stored in a constructor/pair field. -/
set_option compiler.ownership.checkBorrowEscape true in
/--
warning: borrow escape: in `borrowIntoCtor`, explicit `@&` parameter `t` escapes — stored in constructor `Prod.mk` (inserts hidden `inc`/`dec`)
-/
#guard_msgs in
@[noinline] def borrowIntoCtor (t : @& ByteArray) : ByteArray × Nat :=
  (t, 1)

/-! Explicit `@&` parameter captured in a closure passed to a higher-order function. -/
set_option compiler.ownership.checkBorrowEscape true in
/--
warning: borrow escape: in `borrowIntoClosure`, explicit `@&` parameter `t` escapes — captured in closure `borrowIntoClosure._lam_0._boxed` (inserts hidden `inc`/`dec`)
-/
#guard_msgs in
@[noinline] def borrowIntoClosure (t : @& ByteArray) : Nat :=
  applyUnitFn fun _ => t.size

/-! Explicit `@&` parameter captured into `Task.spawn` (triggers `lean_mark_mt` + hidden `inc`/`dec`). -/
set_option compiler.ownership.checkBorrowEscape true in
/--
warning: borrow escape: in `borrowIntoTask`, explicit `@&` parameter `t` escapes — captured in closure passed to `Task.spawn` (triggers `lean_mark_mt` promotion and hidden `inc`/`dec`)
-/
#guard_msgs in
@[noinline] def borrowIntoTask (t : @& ByteArray) : Task Nat :=
  Task.spawn fun _ => t.size

/-! Explicit `@&` parameter passed to `Runtime.markMultiThreaded`. -/
set_option compiler.ownership.checkBorrowEscape true in
/--
warning: borrow escape: in `borrowMarkMt`, explicit `@&` parameter `t` escapes — passed to `Runtime.markMultiThreaded` (triggers `lean_mark_mt` promotion and hidden `inc`/`dec`)
-/
#guard_msgs in
@[noinline] def borrowMarkMt (t : @& ByteArray) : BaseIO ByteArray :=
  Runtime.markMultiThreaded t

/-! Explicit `@&` parameter returned directly from function. -/
set_option compiler.ownership.checkBorrowEscape true in
/--
warning: borrow escape: in `borrowReturned`, explicit `@&` parameter `t` escapes — returned from function (inserts hidden `inc`/`dec`)
-/
#guard_msgs in
@[noinline] def borrowReturned (t : @& ByteArray) : ByteArray :=
  t

/-! Explicit `@&` parameter promoted to owned by tail-call preservation (`inferBorrow`). -/
set_option compiler.ownership.checkBorrowEscape true in
/--
warning: borrow escape: in `borrowTailPromoted`, explicit `@&` parameter `t` was promoted to owned (triggers hidden `inc`/`dec`)
-/
#guard_msgs in
partial def borrowTailPromoted (t : @& ByteArray) (n : Nat) : Nat :=
  if n == 0 then t.size else borrowTailPromoted (t.push 1) (n - 1)

/-! Projected field derived from explicit `@&` parameter escaping into an owned callee. -/
set_option compiler.ownership.checkBorrowEscape true in
/--
warning: borrow escape: in `borrowProjEscape`, value `buf` derived from explicit `@&` parameter `p` escapes — passed to owned parameter of `consumeOwned` (inserts hidden `inc`/`dec`)
-/
#guard_msgs in
@[noinline] def borrowProjEscape (p : @& PairBuf) : Nat :=
  consumeOwned p.buf

/-! Strict error mode (`compiler.ownership.borrowEscapeAsError true`). -/
set_option compiler.ownership.borrowEscapeAsError true in
/--
error: borrow escape: in `borrowEscapeStrictError`, explicit `@&` parameter `t` escapes — passed to owned parameter of `stepOwned` (inserts hidden `inc`/`dec`)
-/
#guard_msgs in
partial def borrowEscapeStrictError (t : @& ByteArray) (acc i n : UInt64) : UInt64 :=
  if i == n then acc else borrowEscapeStrictError t (stepOwned t acc i) (i + 1) n

/-! Default mode (`checkBorrowEscape` is `false`): existing code compiles without diagnostics. -/
#guard_msgs in
@[noinline] def borrowEscapeDefaultOff (t : @& ByteArray) : ByteArray × Nat :=
  (t, 1)
