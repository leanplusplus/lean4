import Lean.Compiler.LCNF.NonDowngradeable
import Lean.Elab.Command

/-!
The CFG/NLL ownership verifier runs after reference counting on `@*` (`.unique`) and registered
non-downgradeable handles (plus `@&` borrowed parameters and derived `oproj` loans). On clean code
produced by the compiler it reports nothing; each rule `E0001`–`E0008` is exercised both on clean
positive patterns and by planting a deliberate fault in the checked copy via
`compiler.ownership.testFault` (never in the compiled code).
-/

structure Inner where
  a : UInt64
  b : UInt64

structure Outer where
  inner : @* Inner
  c : UInt64

structure Limb4 where
  a0 : UInt64
  a1 : UInt64
  a2 : UInt64
  a3 : UInt64

structure Box2 where
  a : UInt64
  b : UInt64

structure UniquePair where
  fst : @* ByteArray
  snd : @* ByteArray

@[noinline] def put (b : @* ByteArray) (x : UInt8) : @* ByteArray :=
  b.push x

@[noinline] def mkBox (x : UInt64) : @* Box2 :=
  { a := x, b := x + 1 }

/-! ## `useOuter` suite on nested `@*` structures -/

/-! As compiled: nothing to report. -/
#guard_msgs in
@[noinline] def useOuter (flag : Bool) (o : @* Outer) : UInt64 :=
  if flag then 0 else o.inner.a ^^^ o.inner.b ^^^ o.c

/-! Without the increment that keeps `inner` alive when `o` is dropped first (`E0006`). -/
set_option compiler.ownership.testFault "dropinc" in
/--
error: ownership [E0006]: in `useOuterNoInc`, cannot mutate, consume, or free handle while `inner` is still borrowed
-/
#guard_msgs in
@[noinline] def useOuterNoInc (flag : Bool) (o : @* Outer) : UInt64 :=
  if flag then 0 else o.inner.a ^^^ o.inner.b ^^^ o.c

/-! With `o` freed twice (`E0002`). -/
set_option compiler.ownership.testFault "dupdec" in
/--
error: ownership [E0002]: in `useOuterTwice`, `o` is used or freed after it was freed, or dropped without an owned reference
-/
#guard_msgs in
@[noinline] def useOuterTwice (flag : Bool) (o : @* Outer) : UInt64 :=
  if flag then 0 else o.inner.a ^^^ o.inner.b ^^^ o.c

/-! With `o` never freed on one path (`E0007`). -/
set_option compiler.ownership.testFault "dropdec" in
/--
error: ownership [E0007]: in `useOuterNever`, `o` is neither returned, passed on nor freed on some path
-/
#guard_msgs in
@[noinline] def useOuterNever (flag : Bool) (o : @* Outer) : UInt64 :=
  if flag then o.inner.a ^^^ o.inner.b ^^^ o.c else 0

/-! The check can be turned off. -/
set_option compiler.ownership.check false in
set_option compiler.ownership.testFault "dupdec" in
#guard_msgs in
@[noinline] def useOuterUnchecked (flag : Bool) (o : @* Outer) : UInt64 :=
  if flag then 0 else o.inner.a ^^^ o.inner.b ^^^ o.c

/-! ## Positive patterns (must pass with zero errors) -/

/-! Single-owner field extraction from a `@*` pair (`oproj; inc 1; dec parent`). -/
#guard_msgs in
@[noinline] def takeFstClean (p : @* UniquePair) : @* ByteArray :=
  put p.fst 1

/-! `@*` return hits `expandUnique` directly: no `reuseFailAlloc`, and the `isShared` is the
guard before the write in place, whose result nothing reads (`lean_ctor_ensure_exclusive` in C). -/
set_option trace.Compiler.result true in
/--
trace: [Compiler.result] size: 7
    def bumpFresh x : @*obj :=
      let @*b := mkBox x;
      let a := sproj[0, 0] b;
      let b := sproj[0, 8] b;
      let exclusiveGuard.1 := isShared b;
      let _x.2 := 1;
      let _x.3 := UInt64.add a _x.2;
      sset b[0, 0] := _x.3;
      return b
[Compiler.result] size: 3
    def bumpFresh._boxed x : obj :=
      let x.boxed := unbox x;
      dec[ref] x;
      let res := bumpFresh x.boxed;
      return res
-/
#guard_msgs in
@[noinline] def bumpFresh (x : UInt64) : @* Box2 :=
  let b := mkBox x
  { b with a := b.a + 1 }

/-! Downgradeable `@*` one-way downgrade to shared is legal when not used as `@*` afterward. -/
#guard_msgs in
@[noinline] def downgradeOk (b : @* ByteArray) : ByteArray × ByteArray :=
  (b, b)

#guard_msgs in
@[noinline] def downgradePushOk (b : @* ByteArray) : ByteArray × ByteArray :=
  let b1 := b.push 1
  (b, b1)

/-! Downgradeable `@*` downgraded before `reset`/`reuse` falls back safely to `isShared`. -/
#guard_msgs in
@[noinline] def downgradeThenResetOk (p : @* Box2) : (Box2 × Nat) × Box2 :=
  let pair := (p, 1)
  (pair, { p with a := p.a + 1 })

/-! Downgradeable `@*` moved into a closure (`pap`) is legal (per `doc/dev/uniqueness.md`). -/
@[noinline] def applyClosure (f : Unit → Nat) : Nat :=
  f ()

#guard_msgs in
@[noinline] def useUniqueClosure (b : @* ByteArray) : Nat :=
  let f : Unit → Nat := fun _ => b.size
  applyClosure f

/-! Downgradeable `@*` downgraded on one branch only (`maybeDowngraded`) then guarded by `isShared`. -/
#guard_msgs in
@[noinline] def downgradeOneBranchReset (flag : Bool) (b : @* Box2) : Option Box2 × Box2 :=
  let keep := if flag then some b else none
  (keep, { b with a := b.a + 1 })

/-! Downgradeable `@*` duplicated on one branch across a `jp` merge, then used as shared. -/
#guard_msgs in
@[noinline] def downgradeOneBranchShared (flag : Bool) (b : @* ByteArray) : Nat :=
  let pair := if flag then (b, b) else (b, ByteArray.empty)
  pair.1.size + pair.2.size

/-! NLL positive: borrow ends before owner is mutated in place. -/
@[noinline] def limbSqr (a : @& Limb4) : @* Limb4 :=
  ⟨a.a0 * a.a0, a.a1 * a.a1, a.a2 * a.a2, a.a3 * a.a3⟩

@[noinline] def limbAddInPlace (a : @& Limb4) (b : @* Limb4) : @* Limb4 :=
  ⟨a.a0 + b.a0, a.a1 + b.a1, a.a2 + b.a2, a.a3 + b.a3⟩

#guard_msgs in
@[noinline] def borrowEndsBeforeMutate (x : @* Limb4) : @* Limb4 :=
  let sq := limbSqr x
  limbAddInPlace sq x

/-! Polynomial-time CFG merge: 20 sequential diamonds (`2^20` paths) verify instantaneously. -/
#guard_msgs in
@[noinline] def diamond20 (b : @* ByteArray) (m : UInt32) : @* ByteArray :=
  let b := if m &&& 1 != 0 then put b 1 else b
  let b := if m &&& 2 != 0 then put b 2 else b
  let b := if m &&& 4 != 0 then put b 3 else b
  let b := if m &&& 8 != 0 then put b 4 else b
  let b := if m &&& 16 != 0 then put b 5 else b
  let b := if m &&& 32 != 0 then put b 6 else b
  let b := if m &&& 64 != 0 then put b 7 else b
  let b := if m &&& 128 != 0 then put b 8 else b
  let b := if m &&& 256 != 0 then put b 9 else b
  let b := if m &&& 512 != 0 then put b 10 else b
  let b := if m &&& 1024 != 0 then put b 11 else b
  let b := if m &&& 2048 != 0 then put b 12 else b
  let b := if m &&& 4096 != 0 then put b 13 else b
  let b := if m &&& 8192 != 0 then put b 14 else b
  let b := if m &&& 16384 != 0 then put b 15 else b
  let b := if m &&& 32768 != 0 then put b 16 else b
  let b := if m &&& 65536 != 0 then put b 17 else b
  let b := if m &&& 131072 != 0 then put b 18 else b
  let b := if m &&& 262144 != 0 then put b 19 else b
  let b := if m &&& 524288 != 0 then put b 20 else b
  b

/-! Loop threading `@*` state across iterations. -/
#guard_msgs in
@[noinline] def loopUnique (b : @* ByteArray) (xs : Array UInt8) : @* ByteArray := Id.run do
  let mut cur := b
  for x in xs do
    cur := put cur x
  return cur

/-! Scalar `ctorAlt` refinement (`Option.none` does not leak `x`). -/
#guard_msgs in
@[noinline] def optionScalarRefinement (x : @* Option ByteArray) : Nat :=
  match x with
  | none => 0
  | some b => b.size

/-! ## Rule-by-rule fault tests (`E0001`–`E0008`) -/

/-! `E0001`: use after move. -/
set_option compiler.ownership.testFault "useaftermove" in
/--
error: ownership [E0001]: in `faultE0001`, `b` is used after it was moved
-/
#guard_msgs in
@[noinline] def faultE0001 (b : @* ByteArray) : @* ByteArray :=
  put b 1

/-! `E0003`: downgradeable `@*` downgraded by `inc` cannot subsequently satisfy `@*` parameter. -/
set_option compiler.ownership.testFault "rootinc" in
/--
error: ownership [E0003]: in `faultE0003UniqueCall`, `b` violates uniqueness or aliasing exclusivity (`@*`)
-/
#guard_msgs in
@[noinline] def faultE0003UniqueCall (b : @* ByteArray) : @* ByteArray :=
  put b 1

/-! `E0003`: downgradeable `@*` downgraded by `inc` cannot undergo unguarded in-place mutation or `@*` return. -/
set_option compiler.ownership.testFault "rootinc" in
/--
error: ownership [E0003]: in `faultE0003UniqueMut`, `b` violates uniqueness or aliasing exclusivity (`@*`)
-/
#guard_msgs in
@[noinline] def faultE0003UniqueMut (b : @* Box2) : @* Box2 :=
  { b with a := b.a + 1 }

/-! `E0003`: projecting from a downgraded parent cannot fabricate a `.unique` child. -/
set_option compiler.ownership.testFault "rootinc" in
/--
error: ownership [E0003]: in `faultE0003DowngradedParentProj`, `fst` violates uniqueness or aliasing exclusivity (`@*`)
-/
#guard_msgs in
@[noinline] def faultE0003DowngradedParentProj (p : @* UniquePair) : @* ByteArray :=
  put p.fst 1

/-! `E0004`: write through borrowed parameter (`@&`). -/
set_option compiler.ownership.testFault "writeborrow" in
/--
error: ownership [E0004]: in `faultE0004`, cannot mutate, claim, or consume borrowed or persistent handle `a`
-/
#guard_msgs in
@[noinline] def faultE0004 (a : @& Limb4) : UInt64 :=
  a.a0

/-! `E0005`: returning an un-`inc`'d borrowed parameter. -/
set_option compiler.ownership.testFault "retborrow" in
/--
error: ownership [E0005]: in `faultE0005RetBorrow`, borrowed, reset-token, or non-downgradeable handle `b` escapes illegally
-/
#guard_msgs in
@[noinline] def faultE0005RetBorrow (b : @& ByteArray) : Nat :=
  b.size

/-! `E0006`: NLL `oset` overwriting slot `0` while un-`inc`'d `oproj[0]` borrow is still live. -/
set_option compiler.ownership.testFault "osetborrow" in
/--
error: ownership [E0006]: in `faultE0006Oset`, cannot mutate, consume, or free handle while `fst` is still borrowed
-/
#guard_msgs in
@[noinline] def faultE0006Oset (p : @* UniquePair) : @* ByteArray :=
  put p.fst 1

/-! `E0007`: `@*` handle leaked on one branch only. -/
set_option compiler.ownership.testFault "dropdec" in
/--
error: ownership [E0007]: in `faultE0007Leak`, `b` is neither returned, passed on nor freed on some path
-/
#guard_msgs in
@[noinline] def faultE0007Leak (flag : Bool) (b : @* ByteArray) : Nat :=
  if flag then (put b 1).size else 0

/-! `E0008`: CFG merge conflict across `jp` (`Live ⊔ Freed = MaybeFreed`). -/
set_option compiler.ownership.testFault "branchdec" in
/--
error: ownership [E0008]: in `faultE0008Merge`, `b` has conflicting ownership or lifecycle state across a control-flow merge
-/
#guard_msgs in
@[noinline] def faultE0008Merge (flag : Bool) (b : @* ByteArray) : Nat :=
  let n := if flag then 1 else 2
  n + b.size

/-! ## `claim%` / `dbgTraceIfShared` aliasing checks -/

structure P where
  a : Nat
  b : Nat

@[noinline] def mkP (n : Nat) : P := { a := n, b := n }
@[noinline] def bumpP (p : @* P) : @* P := { p with a := p.a + 1 }
@[noinline] def bothP (p q : P) : Nat := p.a * 100 + q.a
def globalP : P := { a := 1, b := 2 }

/-! False `claim%` while `p` is still held locally is rejected. -/
/--
error: ownership [E0003]: in `falseClaim`, `p` violates uniqueness or aliasing exclusivity (`@*`)
-/
#guard_msgs in
@[noinline] def falseClaim (n : Nat) : Nat :=
  let p := mkP n
  let q := bumpP (claim% "mine" p)
  bothP p q

/-! False `claim%` after escaping a second reference into a pair is rejected. -/
/--
error: ownership [E0003]: in `falseClaimEscaped`, `p` violates uniqueness or aliasing exclusivity (`@*`)
-/
#guard_msgs in
@[noinline] def falseClaimEscaped (n : Nat) : (P × Nat) × P :=
  let p := mkP n
  let pair := (p, 1)
  let q := bumpP (claim% "escaped" p)
  (pair, q)

/-! False `claim%` on a borrowed (`@&`) parameter is rejected. -/
/--
error: ownership [E0004]: in `falseClaimBorrowed`, cannot mutate, claim, or consume borrowed or persistent handle `p`
-/
#guard_msgs in
@[noinline] def falseClaimBorrowed (p : @& P) : @* P :=
  bumpP (claim% "borrowed" p)

/-! False `claim%` on a persistent zero-arity constant is rejected. -/
/--
error: ownership [E0004]: in `falseClaimPersistent`, cannot mutate, claim, or consume borrowed or persistent handle `p`
-/
#guard_msgs in
@[noinline] def falseClaimPersistent (_ : Nat) : @* P :=
  let p := globalP
  bumpP (claim% "const" p)

structure BoxP where
  p : P
  k : Nat

@[noinline] def useBoxP (b : BoxP) (q : P) : Nat := b.k + q.a

/-! False `claim%` on a projected field while the enclosing struct is still held is rejected. -/
/--
error: ownership [E0006]: in `falseClaimProjHeld`, cannot mutate, consume, or free handle while `p` is still borrowed
-/
#guard_msgs in
@[noinline] def falseClaimProjHeld (b : BoxP) : Nat :=
  let q := bumpP (claim% "still in box" b.p)
  useBoxP b q

/-! Valid `claim%` when `p` is genuinely dead afterward passes. -/
#guard_msgs in
@[noinline] def validClaimLocal (n : Nat) : @* P :=
  let p := mkP n
  bumpP (claim% "mine" p)

/-! Valid `claim%` on a projected field after the enclosing `Option` has been dropped passes. -/
#guard_msgs in
@[noinline] def validClaimFromOption (x : Option P) : @* P :=
  match x with
  | none => { a := 0, b := 0 }
  | some p => bumpP (claim% "from option" p)

/-! Under `compiler.unique.debug true`, `eraseProjIncFor` slot-ownership transfer into a `uniq:`
    `dbgTraceIfShared` marker on the `resetjp` fast path passes cleanly. -/
structure RowDbg where
  buf : @* Array Nat
  other : Array Nat

@[inline] def bumpArrDbg (xs : @* Array Nat) (i : Nat) : @* Array Nat := xs.set! i 0

set_option compiler.unique.debug true in
#guard_msgs in
@[inline] def RowDbg.bumpBuf (c : @* RowDbg) : @* RowDbg :=
  { c with buf := bumpArrDbg c.buf 0 }

/-! ## 3-level nested `@*` structures (`Level3 → Level2 → Inner`) and multi-constructor `@*` inductives -/

structure Level2 where
  l1 : @* Inner
  c : UInt64

structure Level3 where
  l2 : @* Level2
  d : UInt64

inductive UniqueChoice where
  | one (a : @* Inner) (k : UInt64)
  | two (a : @* Inner) (b : @* Inner)

inductive UniqueOpt where
  | empty
  | some (v : @* Level2)

/-! 3-level nested `@*` drops and projections pass cleanly. -/
#guard_msgs in
@[noinline] def dropLevel3 (x : @* Level3) : UInt64 :=
  x.d

#guard_msgs in
@[noinline] def readLevel1DropLevel3 (flag : Bool) (x : @* Level3) : UInt64 :=
  if flag then 0 else x.l2.l1.a ^^^ x.l2.l1.b ^^^ x.d

#guard_msgs in
@[noinline] def readLevel2DropLevel3 (flag : Bool) (x : @* Level3) : UInt64 :=
  if flag then 0 else x.l2.c ^^^ x.d

/-! 3-level `dropinc`: dropping `Level3` without `inc` on grandchild `l1` triggers transitive `E0006`. -/
set_option compiler.ownership.testFault "dropinc" in
/--
error: ownership [E0006]: in `readLevel1NoInc`, cannot mutate, consume, or free handle while `l1` is still borrowed
-/
#guard_msgs in
@[noinline] def readLevel1NoInc (flag : Bool) (x : @* Level3) : UInt64 :=
  if flag then 0 else x.l2.l1.a ^^^ x.l2.l1.b ^^^ x.d

/-! 2-constructor `@*` inductive drops and case-projections pass cleanly. -/
#guard_msgs in
@[noinline] def dropUniqueChoice (_c : @* UniqueChoice) : UInt64 :=
  0

#guard_msgs in
@[noinline] def useUniqueChoice (flag : Bool) (c : @* UniqueChoice) : UInt64 :=
  if flag then 0
  else match c with
    | .one a k => a.a ^^^ a.b ^^^ k
    | .two a _ => a.a ^^^ a.b

/-! Multi-constructor `@*` inductive with scalar nullary ctor refines scalar cleanly. -/
#guard_msgs in
@[noinline] def useUniqueOpt (o : @* UniqueOpt) : UInt64 :=
  match o with
  | .empty => 0
  | .some v => v.l1.a ^^^ v.c

/-! 2-constructor `dropinc`: dropping `c` without `inc` on projected `a` triggers `E0006`. -/
set_option compiler.ownership.testFault "dropinc" in
/--
error: ownership [E0006]: in `useUniqueChoiceNoInc`, cannot mutate, consume, or free handle while `a` is still borrowed
-/
#guard_msgs in
@[noinline] def useUniqueChoiceNoInc (flag : Bool) (c : @* UniqueChoice) : UInt64 :=
  if flag then 0
  else match c with
    | .one a k => a.a ^^^ a.b ^^^ k
    | .two a _ => a.a ^^^ a.b

/-! 2-constructor `dupdec`: double-freeing `UniqueChoice` triggers `E0002`. -/
set_option compiler.ownership.testFault "dupdec" in
/--
error: ownership [E0002]: in `dropUniqueChoiceTwice`, `_c` is used or freed after it was freed, or dropped without an owned reference
-/
#guard_msgs in
@[noinline] def dropUniqueChoiceTwice (_c : @* UniqueChoice) : UInt64 :=
  0

/-! ## Extensible non-downgradeable ownership hook (`registerNonDowngradeableType`) -/

#eval show Lean.CoreM Unit from do
  assert! !Lean.Compiler.LCNF.isNonDowngradeable (← Lean.getEnv) ``Box2

structure LockedInner where
  a : UInt64
  b : UInt64

structure LockedOuter where
  inner : @* LockedInner
  c : UInt64

open Lean Elab Command in
#eval show CommandElabM Unit from do
  modifyEnv (Lean.Compiler.LCNF.registerNonDowngradeableType · ``LockedInner)
  modifyEnv (Lean.Compiler.LCNF.registerNonDowngradeableType · ``LockedOuter)

#eval show Lean.CoreM Unit from do
  assert! Lean.Compiler.LCNF.isNonDowngradeable (← Lean.getEnv) ``LockedInner
  assert! Lean.Compiler.LCNF.isNonDowngradeable (← Lean.getEnv) ``LockedOuter

/-! Root `inc` on a non-downgradeable handle is rejected (`E0003`). -/
set_option compiler.ownership.testFault "rootinc" in
/--
error: ownership [E0003]: in `faultNonDownRootInc`, `x` violates uniqueness or aliasing exclusivity (`@*`)
-/
#guard_msgs in
@[noinline] def faultNonDownRootInc (x : @* LockedInner) : UInt64 :=
  x.a

/-! Capturing a non-downgradeable handle in a `pap` closure is rejected (`E0005`). -/
set_option compiler.ownership.testFault "papcapture" in
/--
error: ownership [E0005]: in `faultNonDownPap`, borrowed, reset-token, or non-downgradeable handle `x` escapes illegally
-/
#guard_msgs in
@[noinline] def faultNonDownPap (x : @* LockedInner) : @* LockedInner :=
  x

/-! Dropping a non-downgradeable child while its parent still holds it is rejected (`E0002`). -/
set_option compiler.ownership.testFault "dropdec" in
/--
error: ownership [E0002]: in `faultNonDownParentHeld`, `inner` is used or freed after it was freed, or dropped without an owned reference
-/
#guard_msgs in
@[noinline] def faultNonDownParentHeld (flag : Bool) (o : @* LockedOuter) : UInt64 :=
  if flag then 0 else o.inner.a ^^^ o.inner.b ^^^ o.c

/-! Reusing a persistent closed constant (`ByteArray.empty`) twice in consuming positions inside
    an `@*` function passes cleanly instead of reporting `E0001` on `_pconst`. -/
@[noinline] def takeOwnedShared (x : ByteArray) : ByteArray := x.push 1

#guard_msgs in
@[noinline] def reusePersistentConst (flag : Bool) (b : @* ByteArray) : @* ByteArray × ByteArray :=
  let e1 := if flag then ByteArray.empty else takeOwnedShared ByteArray.empty
  let e2 := takeOwnedShared ByteArray.empty
  let _ := e1.size
  (b, e2)
