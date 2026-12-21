import Lean.Compiler.LCNF.EmitC
import Lean.Compiler.LCNF.PhaseExt
import Lean.Compiler.LCNF.StackAlloc

/-!
Elaboration-time tests for `.stackLocal` LCNF ownership stamping (`@stack`), `EmitC` stack lowering,
scope-exit epilogue hooks (`emitCForDeclsWithScopeExit`), per-function stack frame budget
(`maxStackFrameWords := 512`), recursive-SCC default skip + extension/option opt-in, per-site
join-point loop safety, and fail-closed escape rejection.
-/

structure Pair64 where
  a : UInt64
  b : UInt64

@[inline] def mkPair64 (a b : UInt64) : @* Pair64 :=
  { a, b }

@[noinline] def sumPair64 (p : @& Pair64) : UInt64 :=
  p.a + p.b

/-! Non-escaping `@*` struct receives `.stackLocal` (`@stack`) ownership in final impure LCNF. -/
set_option trace.Compiler.stackAlloc true in
/--
trace: [Compiler.stackAlloc] usePairStack: stack-allocating `p` (Pair64.mk, objs=0, usize=0, ssize=16)
[Compiler.stackAlloc] size: 6
    def usePairStack x y : UInt64 :=
      let @stack p := ctor_0.0.16[Pair64.mk];
      sset p[0, 0] := x;
      sset p[0, 8] := y;
      let _x.1 := sumPair64 p;
      dec[ref][0 objs] p;
      let _x.2 := UInt64.add _x.1 x;
      return _x.2
[Compiler.stackAlloc] size: 6
    def usePairStack._boxed x y : obj :=
      let x.boxed := unbox x;
      dec[ref] x;
      let y.boxed := unbox y;
      dec[ref] y;
      let res := usePairStack x.boxed y.boxed;
      let r := box res;
      return r
-/
#guard_msgs in
@[noinline] def usePairStack (x y : UInt64) : UInt64 :=
  let p := mkPair64 x y
  sumPair64 p + p.a

/-! Returned `@*` struct escapes and stays `@*` (heap) rather than `@stack`. -/
set_option trace.Compiler.stackAlloc true in
/--
trace: [Compiler.stackAlloc] size: 3
    def returnPairHeap x y : @*obj :=
      let @*_r.1 := ctor_0.0.16[Pair64.mk];
      sset _r.1[0, 0] := x;
      sset _r.1[0, 8] := y;
      return _r.1
[Compiler.stackAlloc] size: 5
    def returnPairHeap._boxed x y : obj :=
      let x.boxed := unbox x;
      dec[ref] x;
      let y.boxed := unbox y;
      dec[ref] y;
      let res := returnPairHeap x.boxed y.boxed;
      return res
-/
#guard_msgs in
@[noinline] def returnPairHeap (x y : UInt64) : @* Pair64 :=
  mkPair64 x y

/-! Stored `@*` struct escapes into a pair and is NOT promoted to `@stack`. -/
set_option trace.Compiler.stackAlloc true in
/--
trace: [Compiler.stackAlloc] size: 2
    def storePairHeap._boxed_const_1 : tobj :=
      let _x.1 := 1;
      let _x.2 := box _x.1;
      return _x.2
[Compiler.stackAlloc] size: 6
    def storePairHeap x y : obj :=
      let p := ctor_0.0.16[Pair64.mk];
      sset p[0, 0] := x;
      sset p[0, 8] := y;
      let _x.1 := storePairHeap._boxed_const_1;
      inc[persistent] _x.1;
      let _x.2 := ctor_0[Prod.mk] p _x.1;
      return _x.2
[Compiler.stackAlloc] size: 5
    def storePairHeap._boxed x y : obj :=
      let x.boxed := unbox x;
      dec[ref] x;
      let y.boxed := unbox y;
      dec[ref] y;
      let res := storePairHeap x.boxed y.boxed;
      return res
-/
#guard_msgs in
@[noinline] def storePairHeap (x y : UInt64) : Pair64 × UInt64 :=
  let p := mkPair64 x y
  (p, 1)

@[noinline] def retainBorrow (p : @& Pair64) : Pair64 :=
  p

/-! Borrowed parameter that retains its argument (`lendsAt = false`) is NOT promoted to `@stack`. -/
set_option trace.Compiler.stackAlloc true in
/--
trace: [Compiler.stackAlloc] size: 5
    def callRetainBorrowHeap x y : obj :=
      let p := ctor_0.0.16[Pair64.mk];
      sset p[0, 0] := x;
      sset p[0, 8] := y;
      let _x.1 := retainBorrow p;
      dec[ref][0 objs] p;
      return _x.1
[Compiler.stackAlloc] size: 5
    def callRetainBorrowHeap._boxed x y : obj :=
      let x.boxed := unbox x;
      dec[ref] x;
      let y.boxed := unbox y;
      dec[ref] y;
      let res := callRetainBorrowHeap x.boxed y.boxed;
      return res
-/
#guard_msgs in
@[noinline] def callRetainBorrowHeap (x y : UInt64) : Pair64 :=
  let p := mkPair64 x y
  retainBorrow p

/-! Recursive SCC skips stack allocation by default (`allowRecursive = false`). -/
@[noinline] def recLoopDefaultHeap : Nat → UInt64 → UInt64
  | 0, acc => acc
  | n + 1, acc =>
    let p := mkPair64 acc 1
    recLoopDefaultHeap n (acc + sumPair64 p)

/-! Opting in via `compiler.stackAlloc.allowRecursive` promotes per-iteration non-escaping temporaries. -/
set_option compiler.stackAlloc.allowRecursive true in
@[noinline] def recLoopOptInStack : Nat → UInt64 → UInt64
  | 0, acc => acc
  | n + 1, acc =>
    let p := mkPair64 acc 1
    recLoopOptInStack n (acc + sumPair64 p)

/-! Opting in via `registerStackAllocRecursiveDecl` environment extension promotes per-iteration temporaries. -/
#eval show Lean.CoreM Unit from do
  Lean.modifyEnv (Lean.Compiler.LCNF.registerStackAllocRecursiveDecl · `recExtOptInLoop)

@[noinline] def recExtOptInLoop : Nat → UInt64 → UInt64
  | 0, acc => acc
  | n + 1, acc =>
    let p := mkPair64 acc 2
    recExtOptInLoop n (acc + sumPair64 p)

/-!
63-field `UInt64` chunk (`ctorPayloadWords = 63 <= 64`, `ctorStackWords = 1 + 63 = 64` words = 512 B).
In a single function with 10 chunks (640 words > `maxStackFrameWords = 512`), the first 8 chunks
(512 words = 4 KiB) promote to `@stack` while chunks 9 and 10 stay on the heap.
-/
structure Chunk63 where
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

@[inline] def mkChunk63 (x : UInt64) : @* Chunk63 :=
  { w00 := x, w62 := x + 1 }

@[noinline] def readChunk63 (c : @& Chunk63) : UInt64 :=
  c.w00 + c.w62

@[noinline] def tenChunksBudgetCap (x : UInt64) : UInt64 :=
  let c1 := mkChunk63 (x + 1)
  let c2 := mkChunk63 (x + 2)
  let c3 := mkChunk63 (x + 3)
  let c4 := mkChunk63 (x + 4)
  let c5 := mkChunk63 (x + 5)
  let c6 := mkChunk63 (x + 6)
  let c7 := mkChunk63 (x + 7)
  let c8 := mkChunk63 (x + 8)
  let c9 := mkChunk63 (x + 9)
  let c10 := mkChunk63 (x + 10)
  readChunk63 c1 + readChunk63 c2 + readChunk63 c3 + readChunk63 c4 + readChunk63 c5 +
    readChunk63 c6 + readChunk63 c7 + readChunk63 c8 + readChunk63 c9 + readChunk63 c10

/-!
Verify emitted C code, `emitCForDeclsWithScopeExit` epilogue hook, recursive-SCC default vs. opt-in,
`maxStackFrameWords` budget cap, and direct `Code.jp` back-edge loop per-site promotion vs. rejection.
-/
#eval open Lean Lean.Compiler.LCNF in show CoreM Unit from do
  let allDecls ← getLocalImpureDecls
  let rec countCodeStack (c : Code .impure) : Nat :=
    match c with
    | .let ld k => (if ld.isStackLocal then 1 else 0) + countCodeStack k
    | .jp jd k => countCodeStack jd.value + countCodeStack k
    | .cases cs => cs.alts.foldl (init := 0) fun acc alt => acc + countCodeStack alt.getCode
    | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) .. | .setTag (k := k) ..
    | .inc (k := k) .. | .dec (k := k) .. | .del (k := k) .. => countCodeStack k
    | .return .. | .jmp .. | .unreach .. => 0
  let countStackLocals (fnName : Name) : CoreM Nat := do
    let some d ← getLocalImpureDecl? fnName
      | throwError "missing impure decl {fnName}"
    let DeclValue.code code := d.value
      | throwError "expected code for {fnName}"
    return countCodeStack code

  assert! (← countStackLocals ``usePairStack) == 1
  assert! (← countStackLocals ``returnPairHeap) == 0
  assert! (← countStackLocals ``storePairHeap) == 0
  assert! (← countStackLocals ``callRetainBorrowHeap) == 0
  -- Recursive-SCC default skips stack allocation; option and env-extension opt-ins promote `p`.
  assert! (← countStackLocals ``recLoopDefaultHeap) == 0
  assert! (← countStackLocals ``recLoopOptInStack) == 1
  assert! (← countStackLocals ``recExtOptInLoop) == 1
  -- Budget cap: 10 * 64 = 640 > 512 -> exactly 8 chunks (512 words = 4 KiB) promoted!
  assert! (← countStackLocals ``tenChunksBudgetCap) == 8

  -- Scope-exit epilogue hook fires before `return` with outer-scope `&{storage}.m_header` pointer.
  let cHooked ← emitCForDeclsWithScopeExit `StackAllocElabTest allDecls
    fun _ fnName ctorInfo ptrExpr storageExpr =>
      some s!"/* epilogue:{fnName}:{ctorInfo.name}:{ptrExpr}:{storageExpr} */"
  assert! (cHooked.splitOn s!"/* epilogue:{``usePairStack}:Pair64.mk:((lean_object*)&_s_").length == 2
  assert! (cHooked.splitOn s!"/* epilogue:{``returnPairHeap}:").length == 1
  assert! (cHooked.splitOn s!"/* epilogue:{``recLoopDefaultHeap}:").length == 1
  assert! (cHooked.splitOn s!"/* epilogue:{``recLoopOptInStack}:Pair64.mk:").length == 2
  assert! (cHooked.splitOn s!"/* epilogue:{``tenChunksBudgetCap}:Chunk63.mk:").length == 9

  -- Direct `Code.jp` back-edge cycle unit test exercising per-site loop safety:
  -- 1. `preDropped`: allocated and dropped BEFORE entering looping `jp loop` -> PROMOTED
  -- 2. `outerAcross`: allocated BEFORE `jp loop` and kept live across `jp loop` -> REJECTED
  -- 3. `inLoopTemp`: allocated and dropped strictly INSIDE one `jp loop` iteration -> PROMOTED
  -- 4. `inLoopCarried`: allocated INSIDE `jp loop` and passed across `jmp loop` arg -> REJECTED
  let pairInfo : CtorInfo := { name := ``Pair64.mk, cidx := 0, size := 0, usize := 0, ssize := 16 }
  let (promotedSet, cJpLoop) ← CompilerM.run (phase := .impure) do
    let pFlag ← mkAuxParam ImpureType.uint8
    let preDropped ← mkLetDecl `preDropped ImpureType.object (.ctor pairInfo #[])
    let outerAcross ← mkLetDecl `outerAcross ImpureType.object (.ctor pairInfo #[])
    let jpCarryParam ← mkAuxParam ImpureType.object
    let inLoopTemp ← mkLetDecl `inLoopTemp ImpureType.object (.ctor pairInfo #[])
    let inLoopCarried ← mkLetDecl `inLoopCarried ImpureType.object (.ctor pairInfo #[])
    let retVal ← mkLetDecl `retVal ImpureType.uint64 (.lit (.uint64 0))
    let loopJpId ← mkFreshFVarId
    let exitBranch : Code .impure :=
      .dec jpCarryParam.fvarId 1 true false (some 0) <|
      .dec outerAcross.fvarId 1 true false (some 0) <|
      .let retVal (.return retVal.fvarId)
    let stepBranch : Code .impure :=
      .let inLoopTemp <|
      .dec inLoopTemp.fvarId 1 true false (some 0) <|
      .let inLoopCarried <|
      .dec jpCarryParam.fvarId 1 true false (some 0) <|
      .jmp loopJpId #[.fvar inLoopCarried.fvarId]
    let loopBody : Code .impure :=
      .cases (.mk ``Bool ImpureType.uint64 pFlag.fvarId #[
        .ctorAlt { name := ``Bool.false, cidx := 0, size := 0, usize := 0, ssize := 0 } exitBranch,
        .default stepBranch
      ])
    let loopJp : FunDecl .impure :=
      .mk loopJpId `loopJp #[jpCarryParam] ImpureType.uint64 loopBody
    let initCarry ← mkLetDecl `initCarry ImpureType.object (.erased)
    let body : Code .impure :=
      .let preDropped <|
      .dec preDropped.fvarId 1 true false (some 0) <|
      .let outerAcross <|
      .let initCarry <|
      .jp loopJp (.jmp loopJpId #[.fvar initCarry.fvarId])
    let synthDecl : Decl .impure := {
      name := `_synth_jp_loop_test
      levelParams := []
      type := ImpureType.uint64
      params := #[pFlag]
      value := .code body
      inlineAttr? := none
    }
    assert! StackAlloc.hasJpBackEdge body == true
    let promoted ← StackAlloc.collectStackLocalCtors ({} : NameSet) synthDecl false
    assert! promoted.contains preDropped.fvarId
    assert! !promoted.contains outerAcross.fvarId
    assert! promoted.contains inLoopTemp.fvarId
    assert! !promoted.contains inLoopCarried.fvarId
    let loweredDecl ← StackAlloc.runOnDecl ({} : NameSet) false synthDecl
    loweredDecl.saveImpure
    modifyEnv (recordFinalImpureDecl · loweredDecl.name)
    let cOut ← emitCForDecls `SynthJpLoopMod #[`_synth_jp_loop_test]
    return (promoted.size, cOut)
  assert! promotedSet == 2
  assert! (cJpLoop.splitOn "LEAN_STACK_CTOR(").length == 3
  assert! (cJpLoop.splitOn "lean_init_stack_ctor(").length == 3
  assert! (cJpLoop.splitOn "lean_alloc_ctor(").length == 3
