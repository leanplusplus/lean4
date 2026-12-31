/-
Copyright (c) 2026 Lean FRO, LLC. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
module

prelude
public import Lean.Compiler.LCNF.CompilerM
public import Lean.Compiler.LCNF.PassManager
public import Lean.EnvExtension
import Lean.Compiler.LCNF.PhaseExt
import Lean.Compiler.LCNF.ScalarizeLoops
import Lean.Compiler.LCNF.Uniqueness.Check
import Lean.Compiler.LCNF.Uniqueness.Instrument
import Lean.Compiler.LCNF.Uniqueness.Lend
import Lean.Runtime

public section

namespace Lean.Compiler.LCNF

register_builtin_option compiler.stackAlloc : Bool := {
  defValue := true
  descr := "(compiler) allocate proved non-escaping fixed-layout constructors on the C stack"
}

register_builtin_option compiler.stackAlloc.allowRecursive : Bool := {
  defValue := false
  descr := "(compiler) allow stack-allocating proved non-escaping constructors inside recursive SCCs"
}

/--
Persistent environment extension recording declaration names (and transitively their auxiliary
lambda-lifted children) opted into stack allocation even when belonging to a recursive SCC.
-/
builtin_initialize stackAllocRecursiveDeclExt : SimplePersistentEnvExtension Name NameSet ←
  registerSimplePersistentEnvExtension {
    addImportedFn := fun as => as.foldl (init := {}) fun acc a => a.foldl (init := acc) (·.insert ·)
    addEntryFn := (·.insert ·)
    asyncMode := .sync
  }

/-- Opt `declName` (and its child helper declarations) into stack allocation inside recursive SCCs. -/
def registerStackAllocRecursiveDecl (env : Environment) (declName : Name) : Environment :=
  stackAllocRecursiveDeclExt.addEntry env declName

private builtin_initialize stackAllocRecursivePredsRef :
    IO.Ref (Array (Environment → Name → Bool)) ←
  IO.mkRef #[]

/--
Register a declaration predicate opting matching functions into stack allocation inside recursive
SCCs (for example from a downstream compiler attribute's `builtin_initialize` block).
-/
def registerStackAllocRecursivePredicate (pred : Environment → Name → Bool) : IO Unit :=
  stackAllocRecursivePredsRef.modify (·.push pred)

private unsafe def evalStackAllocRecursivePredsUnsafe (env : Environment) (declName : Name) : Bool :=
  let preds := unsafeBaseIO stackAllocRecursivePredsRef.get
  preds.any (fun p => p env declName)

@[implemented_by evalStackAllocRecursivePredsUnsafe]
private opaque evalStackAllocRecursivePreds (env : Environment) (declName : Name) : Bool

private builtin_initialize stackAllocRecursiveCtorPredsRef :
    IO.Ref (Array (Environment → CtorInfo → Bool)) ←
  IO.mkRef #[]

/--
Register a constructor-site predicate opting matching non-escaping constructors into stack
allocation inside recursive SCCs.
-/
def registerStackAllocRecursiveCtorPredicate (pred : Environment → CtorInfo → Bool) : IO Unit :=
  stackAllocRecursiveCtorPredsRef.modify (·.push pred)

private unsafe def evalStackAllocRecursiveCtorPredsUnsafe (env : Environment) (info : CtorInfo) :
    Bool :=
  let preds := unsafeBaseIO stackAllocRecursiveCtorPredsRef.get
  preds.any (fun p => p env info)

@[implemented_by evalStackAllocRecursiveCtorPredsUnsafe]
private opaque evalStackAllocRecursiveCtorPreds (env : Environment) (info : CtorInfo) : Bool

namespace StackAlloc

open ImpureType

/--
Maximum payload word count (8-byte words beyond `lean_object` header) eligible for automatic
C stack allocation per constructor site (512 B payload).
-/
def maxStackCtorWords : Nat := 64

/--
Maximum cumulative C stack footprint in 8-byte words (including 1-word `lean_object` headers)
promoted across all `.stackLocal` constructors in a single function frame (`512` words = 4 KiB).
-/
def maxStackFrameWords : Nat := 512

/-- Payload word count (8-byte words beyond the 1-word `lean_object` header) for `info`. -/
def ctorPayloadWords (info : CtorInfo) : Nat :=
  info.size + info.usize + (info.ssize + 7) / 8

/-- Total C stack footprint in 8-byte words for `LEAN_STACK_CTOR` (1-word header + payload words). -/
def ctorStackWords (info : CtorInfo) : Nat :=
  1 + ctorPayloadWords info

/--
Return `true` iff `info` is a non-scalar constructor with compile-time fixed object and scalar
byte layout within the runtime, per-site, and per-frame bounds (excluding variable-size arrays,
closures, strings, tasks, refs, and external objects).
-/
def isFixedLayoutStackCtor (info : CtorInfo) : Bool :=
  info.isRef &&
  info.cidx <= maxCtorTag &&
  info.size <= maxCtorNumObjs &&
  info.ssize + info.usize * 8 <= maxCtorScalarsSize &&
  ctorPayloadWords info <= maxStackCtorWords &&
  ctorStackWords info <= maxStackFrameWords

/-- Return `true` iff `declName` or any of its ancestor `Name` prefixes is registered in `ext`. -/
def hasRegisteredRecursiveDecl (env : Environment) (declName : Name) : Bool :=
  go (stackAllocRecursiveDeclExt.getState env) declName
where
  go (reg : NameSet) : Name → Bool
    | .anonymous => false
    | n@(.str p _) | n@(.num p _) => reg.contains n || go reg p

/-- Return `true` iff `declName` is opted into stack allocation inside recursive SCCs. -/
def allowsRecursiveStackAllocDecl (env : Environment) (opts : Options) (declName : Name) : Bool :=
  compiler.stackAlloc.allowRecursive.get opts ||
  hasRegisteredRecursiveDecl env declName ||
  evalStackAllocRecursivePreds env declName

/-- Return `true` iff constructor `info` is opted into stack allocation inside recursive SCCs. -/
def allowsRecursiveStackAllocCtor (env : Environment) (info : CtorInfo) : Bool :=
  evalStackAllocRecursiveCtorPreds env info

/-- Collect all callees from `localNames` referenced via `.fap` or `.pap` in `code`. -/
partial def collectLocalCallees (localNames : NameSet) (code : Code .impure) : Array Name :=
  let (_, arr) := go code ({}, #[])
  arr
where
  addCallee (fn : Name) (st : NameSet × Array Name) : NameSet × Array Name :=
    let (seen, arr) := st
    if localNames.contains fn && !seen.contains fn then
      (seen.insert fn, arr.push fn)
    else
      st

  go (c : Code .impure) (st : NameSet × Array Name) : NameSet × Array Name :=
    match c with
    | .let ld k =>
      let st := match ld.value with
        | .fap fn _ | .pap fn _ => addCallee fn st
        | _ => st
      go k st
    | .jp jpDecl k =>
      let st := go jpDecl.value st
      go k st
    | .cases cs =>
      cs.alts.foldl (init := st) fun acc alt => go alt.getCode acc
    | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) .. | .setTag (k := k) ..
    | .inc (k := k) .. | .dec (k := k) .. | .del (k := k) .. =>
      go k st
    | .return .. | .jmp .. | .unreach .. => st

/--
Return `true` iff the declaration batch `decls` contains any directed call/closure cycle (direct or
mutual recursion). Acyclic auxiliary wrappers in the same pass batch (such as `foo._boxed` calling
`foo`, or `foo` reading `foo._closed_1`) do not form cycles and return `false`.
-/
partial def hasSccCallCycle (decls : Array (Decl .impure)) : Bool :=
  let localNames := decls.foldl (init := ({} : NameSet)) fun acc d => acc.insert d.name
  let edges := decls.foldl (init := ({} : Std.HashMap Name (Array Name))) fun acc d =>
    let cs := match d.value with
      | .code code => collectLocalCallees localNames code
      | .extern .. => #[]
    acc.insert d.name cs
  decls.any fun d => reaches edges d.name d.name {}
where
  reaches (edges : Std.HashMap Name (Array Name)) (target curr : Name) (visited : NameSet) : Bool :=
    match edges[curr]? with
    | none => false
    | some nexts =>
      nexts.any fun nxt =>
        nxt == target || (!visited.contains nxt && reaches edges target nxt (visited.insert nxt))

/-- Return `true` iff `c` contains a `jmp target` not shadowed by an inner `jp target`. -/
partial def codeJumpsTo (target : FVarId) (c : Code .impure) : Bool :=
  match c with
  | .let _ k | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) ..
  | .setTag (k := k) .. | .inc (k := k) .. | .dec (k := k) .. | .del (k := k) .. =>
    codeJumpsTo target k
  | .jp jpDecl k =>
    (jpDecl.fvarId != target && codeJumpsTo target jpDecl.value) || codeJumpsTo target k
  | .jmp j _ => j == target
  | .cases cs => cs.alts.any fun alt => codeJumpsTo target alt.getCode
  | .return .. | .unreach .. => false

/--
Return `true` iff `code` contains any join-point back-edge cycle (`jmp j` targeting an enclosing
active `jp j` body).
-/
partial def hasJpBackEdge (code : Code .impure) : Bool :=
  go {} code
where
  go (activeJps : FVarIdSet) (c : Code .impure) : Bool :=
    match c with
    | .let _ k => go activeJps k
    | .jp decl k =>
      go (activeJps.insert decl.fvarId) decl.value || go activeJps k
    | .jmp j _ => activeJps.contains j
    | .cases cs => cs.alts.any fun alt => go activeJps alt.getCode
    | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) .. | .setTag (k := k) ..
    | .inc (k := k) .. | .dec (k := k) .. | .del (k := k) .. =>
      go activeJps k
    | .return .. | .unreach .. => false

/--
Verify read-only `@&` borrow safety on a local impure declaration body, matching
`Verification.checkBorrowedCode` 1-to-1: no borrowed parameter in `borrowed` is rebound, returned,
stored into heap/closures, queried by `isShared`, reset/reused, mutated, RC-adjusted/freed, passed
to `jmp`, or forwarded along a recursive call cycle.
-/
partial def checkBorrowedImpureDecl (visited : NameSet) (fn : Name) (borrowedIdxs : Array Nat) :
    CompilerM Bool := do
  if visited.contains fn then
    return false
  let some callee ← getLocalImpureDecl? fn | return true
  let .code body := callee.value | return true
  let mut seenParams : FVarIdSet := {}
  for p in callee.params do
    if seenParams.contains p.fvarId then
      return false
    seenParams := seenParams.insert p.fvarId
  let mut borrowed : FVarIdSet := {}
  for idx in borrowedIdxs do
    let some p := callee.params[idx]? | return false
    unless p.borrow do
      return false
    borrowed := borrowed.insert p.fvarId
  checkCode (visited.insert fn) borrowed body
where
  argClean (borrowed : FVarIdSet) (a : Arg .impure) : Bool :=
    match a with
    | .fvar y => !borrowed.contains y
    | .erased => true

  argsClean (borrowed : FVarIdSet) (args : Array (Arg .impure)) : Bool :=
    args.all (argClean borrowed)

  checkCode (visited' : NameSet) (borrowed : FVarIdSet) (c : Code .impure) : CompilerM Bool := do
    match c with
    | .let ld k =>
      if borrowed.contains ld.fvarId then
        return false
      let rhsOk ← match ld.value with
        | .lit _ | .erased | .oproj _ _ | .uproj _ _ | .sproj _ _ _ => pure true
        | .reset _ y | .isShared y | .box _ y | .unbox y => pure (!borrowed.contains y)
        | .ctor _ args | .pap _ args => pure (argsClean borrowed args)
        | .reuse tok _ _ args | .fvar tok args =>
          pure (!borrowed.contains tok && argsClean borrowed args)
        | .fap subFn args =>
          if argsClean borrowed args then
            pure true
          else if isBoxedName subFn || visited'.contains subFn then
            pure false
          else
            match ← getImpureSignature? subFn with
            | none => pure false
            | some subSig =>
              if isExtern (← getEnv) subFn && subSig.type.isPossibleRef then
                pure false
              else if args.size != subSig.params.size then
                pure false
              else
                let mut ok := true
                let mut subIdxs : Array Nat := #[]
                for h : i in 0...args.size do
                  if let .fvar y := args[i] then
                    if borrowed.contains y then
                      let p := subSig.params[i]!
                      if !p.borrow || !(← Uniqueness.lendsAt {} subFn i) then
                        ok := false
                      else
                        subIdxs := subIdxs.push i
                if !ok then
                  pure false
                else
                  checkBorrowedImpureDecl visited' subFn subIdxs
      if !rhsOk then
        return false
      checkCode visited' borrowed k
    | .jp jpDecl k =>
      if jpDecl.params.any (borrowed.contains ·.fvarId) then
        return false
      let bOk ← checkCode visited' borrowed jpDecl.value
      if !bOk then
        return false
      checkCode visited' borrowed k
    | .jmp _ args =>
      return argsClean borrowed args
    | .cases cs =>
      cs.alts.allM fun alt => checkCode visited' borrowed alt.getCode
    | .return x =>
      return !borrowed.contains x
    | .unreach _ =>
      return true
    | .oset x _ y k =>
      if borrowed.contains x || !argClean borrowed y then
        return false
      checkCode visited' borrowed k
    | .uset x _ y k | .sset x _ _ y _ k =>
      if borrowed.contains x || borrowed.contains y then
        return false
      checkCode visited' borrowed k
    | .setTag x _ k | .inc x _ _ _ k | .dec x _ _ _ _ k | .del x k =>
      if borrowed.contains x then
        return false
      checkCode visited' borrowed k

/-- Collect all direct `.fap` and `.pap` callee names in `code`. -/
partial def collectAllCallees (code : Code .impure) : Array Name :=
  let (_, arr) := go code ({}, #[])
  arr
where
  addCallee (fn : Name) (st : NameSet × Array Name) : NameSet × Array Name :=
    let (seen, arr) := st
    if !seen.contains fn then (seen.insert fn, arr.push fn) else st

  go (c : Code .impure) (st : NameSet × Array Name) : NameSet × Array Name :=
    match c with
    | .let ld k =>
      let st := match ld.value with
        | .fap fn _ | .pap fn _ => addCallee fn st
        | _ => st
      go k st
    | .jp jpDecl k =>
      let st := go jpDecl.value st
      go k st
    | .cases cs =>
      cs.alts.foldl (init := st) fun acc alt => go alt.getCode acc
    | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) .. | .setTag (k := k) ..
    | .inc (k := k) .. | .dec (k := k) .. | .del (k := k) .. =>
      go k st
    | .return .. | .jmp .. | .unreach .. => st

/--
Return `true` iff `startFn` (or any local impure declaration reachable from `startFn` in `≥ 0`
steps) belongs to `targets`.
-/
partial def localCallReachesAny (targets : NameSet) (startFn : Name) : CoreM Bool := do
  go {} #[startFn]
where
  go (visited : NameSet) (frontier : Array Name) : CoreM Bool := do
    if frontier.isEmpty then
      return false
    if frontier.any (targets.contains ·) then
      return true
    let visited := frontier.foldl (·.insert ·) visited
    let mut next : Array Name := #[]
    for fn in frontier do
      if let some d ← getLocalImpureDecl? fn then
        if let .code c := d.value then
          for callee in collectAllCallees c do
            if targets.contains callee then
              return true
            if !visited.contains callee && !next.contains callee then
              next := next.push callee
    go visited next

/-- Return `true` iff `decl` can reach `decl.name` in `≥ 1` local call/closure steps. -/
def isLocalDeclRecursive (decl : Decl .impure) : CoreM Bool := do
  let .code c := decl.value | return false
  let targets : NameSet := ({} : NameSet).insert decl.name
  let initCallees := collectAllCallees c
  initCallees.anyM (localCallReachesAny targets)

/--
Return `true` iff passing a `.stackLocal` candidate as argument `argIdx` of `fap fn args` is
guaranteed neither to consume ownership nor to retain any reference after `fn` returns, and cannot
alias across a recursive/tail-call frame in `sccNames`.
-/
def canBorrowStackArg (sccNames : NameSet) (fn : Name) (argIdx : Nat)
    (numArgs? : Option Nat := none) : CompilerM Bool := do
  if isBoxedName fn || sccNames.contains fn then
    return false
  if ← localCallReachesAny sccNames fn then
    return false
  let some sig ← getImpureSignature? fn | return false
  if let some n := numArgs? then
    if n != sig.params.size then
      return false
  if isExtern (← getEnv) fn && sig.type.isPossibleRef then
    return false
  let some param := sig.params[argIdx]? | return false
  unless param.borrow do
    return false
  unless (← Uniqueness.lendsAt {} fn argIdx) do
    return false
  checkBorrowedImpureDecl sccNames fn #[argIdx]

/--
Pre-`ExpandResetReuse` analysis identifying fresh fixed-layout constructor allocations (and their
`reset`/`reuse` aliases) that never escape, never receive `inc`, obey the recursive-SCC and
per-site loop safety guards, and remain within the per-function stack frame budget.
`ExpandResetReuse` can safely expand `reset`/`reuse` on these allocations in place via
`expandUnique` without emitting a dynamic `isShared` check.
-/
partial def collectNonEscapingFreshCtors (decl : Decl .impure) (code : Code .impure)
    (sccNames : NameSet := ({} : NameSet).insert decl.name)
    (isRecScc : Bool := hasSccCallCycle #[decl]) : CompilerM FVarIdHashSet := do
  let opts ← getOptions
  let env ← getEnv
  if !compiler.stackAlloc.get opts then
    return {}
  if isBoxedName decl.name || Uniqueness.compiler.unique.debug.get opts ||
      Uniqueness.isFailedDecl env decl.name then
    return {}
  let isRec := isRecScc || (← isLocalDeclRecursive decl)
  let allowRecDecl := !isRec || allowsRecursiveStackAllocDecl env opts decl.name
  let (initSeen, initDup) := decl.params.foldl (init := (({} : FVarIdSet), false)) fun (s, d) p =>
    (s.insert p.fvarId, d || s.contains p.fvarId)
  let (_, roots, rootOf, _, dupError) :=
    seedRoots env allowRecDecl code #[] {} {} initSeen initDup
  if dupError || roots.isEmpty then
    return {}
  let alive ← prune sccNames rootOf {} code roots
  let mut result : FVarIdHashSet := {}
  for (v, root) in rootOf do
    if alive.contains root then
      result := result.insert v
  return result
where
  seedRoots (env : Environment) (allowRecDecl : Bool) (c : Code .impure)
      (ordered : Array (FVarId × CtorInfo)) (roots : FVarIdHashSet)
      (rootOf : Std.HashMap FVarId FVarId) (seen : FVarIdSet) (dup : Bool) :
      Array (FVarId × CtorInfo) × FVarIdHashSet × Std.HashMap FVarId FVarId × FVarIdSet × Bool :=
    match c with
    | .let ld k =>
      let dup := dup || seen.contains ld.fvarId
      let seen := seen.insert ld.fvarId
      let (ordered, roots, rootOf) :=
        match ld.value with
        | .ctor info _ =>
          if isFixedLayoutStackCtor info &&
              (allowRecDecl || allowsRecursiveStackAllocCtor env info) then
            (ordered.push (ld.fvarId, info),
             roots.insert ld.fvarId,
             rootOf.insert ld.fvarId ld.fvarId)
          else
            (ordered, roots, rootOf)
        | .reset _ orig =>
          match rootOf[orig]? with
          | some r => (ordered, roots, rootOf.insert ld.fvarId r)
          | none => (ordered, roots, rootOf)
        | .reuse tok info _ _ =>
          match rootOf[tok]? with
          | some r =>
            if isFixedLayoutStackCtor info &&
                (allowRecDecl || allowsRecursiveStackAllocCtor env info) then
              (ordered, roots, rootOf.insert ld.fvarId r)
            else
              (ordered, roots.erase r, rootOf)
          | none => (ordered, roots, rootOf)
        | _ => (ordered, roots, rootOf)
      seedRoots env allowRecDecl k ordered roots rootOf seen dup
    | .jp jpDecl k =>
      let (seen, dup) := jpDecl.params.foldl (init := (seen, dup)) fun (s, d) p =>
        (s.insert p.fvarId, d || s.contains p.fvarId)
      let (ordered, roots, rootOf, seen, dup) :=
        seedRoots env allowRecDecl jpDecl.value ordered roots rootOf seen dup
      seedRoots env allowRecDecl k ordered roots rootOf seen dup
    | .cases cs =>
      cs.alts.foldl (init := (ordered, roots, rootOf, seen, dup))
        fun (ord, rs, ro, s, d) alt =>
          seedRoots env allowRecDecl alt.getCode ord rs ro s d
    | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) .. | .setTag (k := k) ..
    | .inc (k := k) .. | .dec (k := k) .. | .del (k := k) .. =>
      seedRoots env allowRecDecl k ordered roots rootOf seen dup
    | .return .. | .jmp .. | .unreach .. => (ordered, roots, rootOf, seen, dup)

  killVar (rootOf : Std.HashMap FVarId FVarId) (alive : FVarIdHashSet) (x : FVarId) :
      FVarIdHashSet :=
    match rootOf[x]? with
    | some r => alive.erase r
    | none => alive

  killArg (rootOf : Std.HashMap FVarId FVarId) (alive : FVarIdHashSet) (a : Arg .impure) :
      FVarIdHashSet :=
    match a with
    | .fvar x => killVar rootOf alive x
    | .erased => alive

  killArgs (rootOf : Std.HashMap FVarId FVarId) (alive : FVarIdHashSet)
      (args : Array (Arg .impure)) : FVarIdHashSet :=
    args.foldl (killArg rootOf) alive

  killOuterUsedInLoop (rootOf : Std.HashMap FVarId FVarId) (outerRoots : FVarIdSet)
      (c : Code .impure) (alive : FVarIdHashSet) : FVarIdHashSet :=
    let killIfOuter (acc : FVarIdHashSet) (x : FVarId) : FVarIdHashSet :=
      match rootOf[x]? with
      | some r => if outerRoots.contains r then acc.erase r else acc
      | none => acc
    let killArgIfOuter (acc : FVarIdHashSet) (a : Arg .impure) : FVarIdHashSet :=
      match a with
      | .fvar x => killIfOuter acc x
      | .erased => acc
    match c with
    | .let ld k =>
      let alive := match ld.value with
        | .oproj _ y | .uproj _ y | .sproj _ _ y | .reset _ y | .box _ y
        | .unbox y | .isShared y => killIfOuter alive y
        | .ctor _ args | .fap _ args | .pap _ args => args.foldl killArgIfOuter alive
        | .fvar f args | .reuse f _ _ args => args.foldl killArgIfOuter (killIfOuter alive f)
        | .lit _ | .erased => alive
      killOuterUsedInLoop rootOf outerRoots k alive
    | .jp jpDecl k =>
      let alive := killOuterUsedInLoop rootOf outerRoots jpDecl.value alive
      killOuterUsedInLoop rootOf outerRoots k alive
    | .jmp _ args => args.foldl killArgIfOuter alive
    | .cases cs =>
      let alive := killIfOuter alive cs.discr
      cs.alts.foldl (init := alive) fun acc alt =>
        killOuterUsedInLoop rootOf outerRoots alt.getCode acc
    | .return x => killIfOuter alive x
    | .unreach _ => alive
    | .oset x _ y k =>
      killOuterUsedInLoop rootOf outerRoots k (killArgIfOuter (killIfOuter alive x) y)
    | .uset x _ y k | .sset x _ _ y _ k =>
      killOuterUsedInLoop rootOf outerRoots k (killIfOuter (killIfOuter alive x) y)
    | .setTag x _ k | .inc x _ _ _ k | .dec x _ _ _ _ k | .del x k =>
      killOuterUsedInLoop rootOf outerRoots k (killIfOuter alive x)

  prune (sccNames : NameSet) (rootOf : Std.HashMap FVarId FVarId) (boundRoots : FVarIdSet)
      (c : Code .impure) (alive : FVarIdHashSet) : CompilerM FVarIdHashSet := do
    if alive.isEmpty then
      return alive
    match c with
    | .let ld k =>
      let mut alive := alive
      let boundRoots :=
        if rootOf[ld.fvarId]? == some ld.fvarId then boundRoots.insert ld.fvarId else boundRoots
      match ld.value with
      | .ctor _ args =>
        alive := killArgs rootOf alive args
      | .reuse tok _ _ args =>
        alive := killArgs rootOf alive args
        if rootOf[tok]?.isSome && !rootOf.contains ld.fvarId then
          alive := killVar rootOf alive tok
      | .reset _ _ =>
        pure ()
      | .oproj _ _ | .uproj _ _ | .sproj _ _ _ | .lit _ | .erased =>
        pure ()
      | .fap fn args =>
        for h : i in 0...args.size do
          if let .fvar x := args[i] then
            if let some r := rootOf[x]? then
              if alive.contains r then
                unless (← canBorrowStackArg sccNames fn i (some args.size)) do
                  alive := alive.erase r
      | .pap _ args =>
        alive := killArgs rootOf alive args
      | .fvar f args =>
        alive := killArgs rootOf (killVar rootOf alive f) args
      | .box _ v | .unbox v | .isShared v =>
        alive := killVar rootOf alive v
      prune sccNames rootOf boundRoots k alive
    | .jp jpDecl k =>
      let alive :=
        if codeJumpsTo jpDecl.fvarId jpDecl.value then
          killOuterUsedInLoop rootOf boundRoots jpDecl.value alive
        else
          alive
      let alive ← prune sccNames rootOf boundRoots jpDecl.value alive
      prune sccNames rootOf boundRoots k alive
    | .jmp _ args =>
      return killArgs rootOf alive args
    | .cases cs =>
      cs.alts.foldlM (init := alive) fun acc alt =>
        prune sccNames rootOf boundRoots alt.getCode acc
    | .return x =>
      return killVar rootOf alive x
    | .unreach _ =>
      return alive
    | .oset _ _ y k =>
      prune sccNames rootOf boundRoots k (killArg rootOf alive y)
    | .uset _ _ y k | .sset _ _ _ y _ k =>
      prune sccNames rootOf boundRoots k (killVar rootOf alive y)
    | .setTag _ _ k | .del _ k =>
      prune sccNames rootOf boundRoots k alive
    | .inc x _ _ _ k =>
      prune sccNames rootOf boundRoots k (killVar rootOf alive x)
    | .dec x n _ _ _ k =>
      let alive := if n == 1 then alive else killVar rootOf alive x
      prune sccNames rootOf boundRoots k alive

/-- Return `true` iff `c` contains any `Code.dec` targeting `v`. -/
partial def codeHasDecOn (v : FVarId) (c : Code .impure) : Bool :=
  match c with
  | .dec target _ _ _ _ k => target == v || codeHasDecOn v k
  | .let _ k | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) ..
  | .setTag (k := k) .. | .inc (k := k) .. | .del (k := k) .. =>
    codeHasDecOn v k
  | .jp jpDecl k => codeHasDecOn v jpDecl.value || codeHasDecOn v k
  | .cases cs => cs.alts.any fun alt => codeHasDecOn v alt.getCode
  | .return .. | .jmp .. | .unreach .. => false

/-- Return `true` iff `x` occurs free (or before any binder of `x`) in `c`. -/
partial def codeUsesVarFree (x : FVarId) (c : Code .impure) : Bool :=
  match c with
  | .let ld k =>
    letMentions ld.value || (ld.fvarId != x && codeUsesVarFree x k)
  | .jp jpDecl k =>
    let shadowed := jpDecl.params.any (·.fvarId == x)
    (!shadowed && codeUsesVarFree x jpDecl.value) || codeUsesVarFree x k
  | .jmp _ args =>
    args.any fun | .fvar y => y == x | .erased => false
  | .cases cs =>
    cs.discr == x || cs.alts.any fun alt => codeUsesVarFree x alt.getCode
  | .return retVar => retVar == x
  | .unreach _ => false
  | .oset target _ y k =>
    target == x || (match y with | .fvar z => z == x | .erased => false) || codeUsesVarFree x k
  | .uset target _ y k | .sset target _ _ y _ k =>
    target == x || y == x || codeUsesVarFree x k
  | .setTag target _ k | .inc target _ _ _ k | .dec target _ _ _ _ k | .del target k =>
    target == x || codeUsesVarFree x k
where
  letMentions (v : LetValue .impure) : Bool :=
    match v with
    | .oproj _ y | .uproj _ y | .sproj _ _ y | .reset _ y | .box _ y | .unbox y | .isShared y =>
      y == x
    | .ctor _ args | .fap _ args | .pap _ args =>
      args.any fun | .fvar y => y == x | .erased => false
    | .fvar f args | .reuse f _ _ args =>
      f == x || args.any fun | .fvar y => y == x | .erased => false
    | .lit _ | .erased => false

/--
Verify exact single-allocation lexical lifecycle and per-site join-point loop safety for candidate
`x` across `code`, matching `Verification.checkPromotedCode` 1-to-1:
- `x` starts unallocated (`live = false`), transitions to `live = true` at its single `let x := ctor`,
- constructors with pointer fields (`info.size > 0` or `!args.isEmpty`) must be cleaned up via
  explicit child release + `del x` (`!codeHasDecOn x k`), while scalar-only constructors
  (`info.size == 0`) accept either `del x` or `dec x 1`,
- every local access or `@&` borrow of `x` occurs while `live = true`,
- for any looping join point `jp j` (`codeJumpsTo j j.value == true`), `x` must have `entryLive = false`
  on entry to `j` and at every back-edge `jmp j` (preventing outer candidates from crossing loop
  back-edges while allowing per-iteration temporaries allocated and dropped strictly inside one
  iteration),
- all jumps to any join point agree on `live`, and every `return` has `live = false`.
-/
partial def checkCandidateLifecycle (x : FVarId) (code : Code .impure)
    (roJpParams : Std.HashMap FVarId (Array Nat) := {}) (isPureScalar : Bool := false) : Bool :=
  go {} false code
where
  letValueMentions (v : LetValue .impure) : Bool :=
    match v with
    | .oproj _ y | .uproj _ y | .sproj _ _ y | .reset _ y | .box _ y | .unbox y | .isShared y =>
      y == x
    | .ctor _ args | .fap _ args | .pap _ args =>
      args.any fun | .fvar y => y == x | .erased => false
    | .fvar f args | .reuse f _ _ args =>
      f == x || args.any fun | .fvar y => y == x | .erased => false
    | .lit _ | .erased => false

  go (jpLive : Std.HashMap FVarId Bool) (live : Bool) (c : Code .impure) : Bool :=
    match c with
    | .let ld k =>
      if ld.fvarId == x then
        match ld.value with
        | .ctor info args =>
          if live || letValueMentions ld.value then
            false
          else if (!args.isEmpty || info.size > 0) &&
              (codeHasDecOn x k || jpLive.fold (init := false) fun acc _ exp => acc || exp) then
            false
          else
            go jpLive true k
        | _ => false
      else
        if letValueMentions ld.value && !live then
          false
        else
          go jpLive live k
    | .jp jpDecl k =>
      if jpDecl.params.any (·.fvarId == x) || jpLive.contains jpDecl.fvarId then
        false
      else
        let isLoop := codeJumpsTo jpDecl.fvarId jpDecl.value
        let entryLive := codeUsesVarFree x jpDecl.value
        if isLoop && entryLive then
          false
        else
          let jpLiveBody := if isLoop then jpLive.insert jpDecl.fvarId entryLive else jpLive
          go jpLiveBody entryLive jpDecl.value &&
          go (jpLive.insert jpDecl.fvarId entryLive) live k
    | .jmp j args =>
      let mentionsX := args.any (fun | .fvar y => y == x | .erased => false)
      if !mentionsX then
        match jpLive[j]? with
        | some expected => live == expected
        | none => false
      else if isPureScalar && live && jpLive[j]? == some false then
        let safeIdxs := roJpParams[j]?.getD #[]
        Id.run do
          for h : i in 0...args.size do
            if args[i] == .fvar x && !safeIdxs.contains i then
              return false
          return true
      else
        false
    | .cases cs =>
      (cs.discr != x || live) &&
      cs.alts.all fun alt => go jpLive live alt.getCode
    | .return retVar =>
      !live && retVar != x
    | .unreach _ =>
      true
    | .oset target _ y k =>
      if (target == x && !live) || (match y with | .fvar z => z == x | .erased => false) then
        false
      else
        go jpLive live k
    | .uset target _ y k | .sset target _ _ y _ k =>
      if (target == x && !live) || y == x then
        false
      else
        go jpLive live k
    | .setTag target _ k =>
      if target == x && !live then
        false
      else
        go jpLive live k
    | .inc target _ _ _ k =>
      if target == x then
        false
      else
        go jpLive live k
    | .dec target n _ _ _ k =>
      if target == x then
        if !live || n != 1 then
          false
        else
          go jpLive false k
      else
        go jpLive live k
    | .del target k =>
      if target == x then
        if !live then
          false
        else
          go jpLive false k
      else
        go jpLive live k

/--
Analyze a post-RC, post-`ExpandResetReuse` impure declaration and return all fixed-layout
constructor `LetDecl.fvarId`s proved non-escaping, loop-safe, and within the per-function
`maxStackFrameWords` budget across `decl`.
-/
partial def collectStackLocalCtors (sccNames : NameSet) (decl : Decl .impure)
    (isRecScc : Bool := hasSccCallCycle #[decl]) :
    CompilerM (Std.HashMap FVarId CtorInfo) := do
  let opts ← getOptions
  let env ← getEnv
  if !compiler.stackAlloc.get opts then
    return {}
  if isBoxedName decl.name || Uniqueness.compiler.unique.debug.get opts ||
      Uniqueness.isFailedDecl env decl.name then
    return {}
  if (← Core.getMessageLog).hasErrors then
    return {}
  let .code code := decl.value | return {}
  let isRec := isRecScc || (← isLocalDeclRecursive decl)
  let sccNames := sccNames.insert decl.name
  let allowRecDecl := !isRec || allowsRecursiveStackAllocDecl env opts decl.name
  let (initSeen, initDup) := decl.params.foldl (init := (({} : FVarIdSet), false)) fun (s, d) p =>
    (s.insert p.fvarId, d || s.contains p.fvarId)
  let (orderedCandidates, candidateMap, _, dupError) :=
    collectCandidates env allowRecDecl code #[] {} initSeen initDup
  if dupError || orderedCandidates.isEmpty then
    return {}
  let roJpParams ← collectSafeScalarJpParams sccNames code {}
  let pruned ← pruneEscaping sccNames roJpParams code candidateMap
  let mut promoted : Std.HashMap FVarId CtorInfo := {}
  let mut usedWords : Nat := 0
  for (x, info) in orderedCandidates do
    if pruned.contains x && checkCandidateLifecycle x code roJpParams (info.size == 0) then
      let w := ctorStackWords info
      if usedWords + w <= maxStackFrameWords then
        promoted := promoted.insert x info
        usedWords := usedWords + w
      else
        break
  return promoted
where
  /-- Return `true` iff `p` is strictly read-only (`sproj`/`uproj`, `@&` borrowed calls,
      or forwarding to a safe parameter of an already-verified non-looping `jp` in `roJpParams`;
      never escaped, never `inc`'d) inside `c`. -/
  isSafeScalarJpParam (sccNames : NameSet) (roJpParams : Std.HashMap FVarId (Array Nat))
      (p : FVarId) (c : Code .impure) : CompilerM Bool := do
    match c with
    | .let ld k =>
      let ok ← match ld.value with
        | .sproj _ _ _ | .uproj _ _ | .oproj _ _ | .lit _ | .erased => pure true
        | .fap fn args =>
          let mut allOk := true
          for h : i in 0...args.size do
            if args[i] == .fvar p then
              unless (← canBorrowStackArg sccNames fn i (some args.size)) do
                allOk := false
          pure allOk
        | .ctor _ args | .pap _ args => pure (!args.any (· == .fvar p))
        | .fvar f args | .reuse f _ _ args => pure (f != p && !args.any (· == .fvar p))
        | .reset _ y | .isShared y | .box _ y | .unbox y => pure (y != p)
      if !ok then return false
      isSafeScalarJpParam sccNames roJpParams p k
    | .jp jd k =>
      if jd.params.any (·.fvarId == p) then return false
      if !(← isSafeScalarJpParam sccNames roJpParams p jd.value) then return false
      isSafeScalarJpParam sccNames roJpParams p k
    | .jmp j args =>
      let safeIdxs := roJpParams[j]?.getD #[]
      return Id.run do
        for h : i in 0...args.size do
          if args[i] == .fvar p && !safeIdxs.contains i then
            return false
        return true
    | .cases cs =>
      if cs.discr == p then return false
      for alt in cs.alts do
        if !(← isSafeScalarJpParam sccNames roJpParams p alt.getCode) then return false
      return true
    | .oset x _ y k =>
      if x == p || y == .fvar p then return false
      isSafeScalarJpParam sccNames roJpParams p k
    | .uset x _ y k | .sset x _ _ y _ k =>
      if x == p || y == p then return false
      isSafeScalarJpParam sccNames roJpParams p k
    | .setTag x _ k | .inc x _ _ _ k =>
      if x == p then return false
      isSafeScalarJpParam sccNames roJpParams p k
    | .dec x n _ _ _ k =>
      if x == p && n != 1 then return false
      isSafeScalarJpParam sccNames roJpParams p k
    | .del _ k => isSafeScalarJpParam sccNames roJpParams p k
    | .return r => return r != p
    | .unreach _ => return true

  collectSafeScalarJpParams (sccNames : NameSet) (c : Code .impure)
      (acc : Std.HashMap FVarId (Array Nat)) :
      CompilerM (Std.HashMap FVarId (Array Nat)) := do
    match c with
    | .jp jd k =>
      let mut acc := acc
      if !codeJumpsTo jd.fvarId jd.value then
        let mut safeIdxs : Array Nat := #[]
        for h : i in 0...jd.params.size do
          let p := jd.params[i]
          if p.type.isObj then
            if ← isSafeScalarJpParam sccNames acc p.fvarId jd.value then
              safeIdxs := safeIdxs.push i
        if !safeIdxs.isEmpty then
          acc := acc.insert jd.fvarId safeIdxs
      acc ← collectSafeScalarJpParams sccNames jd.value acc
      collectSafeScalarJpParams sccNames k acc
    | .let _ k | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) .. | .setTag (k := k) ..
    | .inc (k := k) .. | .dec (k := k) .. | .del (k := k) .. =>
      collectSafeScalarJpParams sccNames k acc
    | .cases cs =>
      cs.alts.foldlM (init := acc) fun a alt => collectSafeScalarJpParams sccNames alt.getCode a
    | .return .. | .jmp .. | .unreach .. => return acc
  collectCandidates (env : Environment) (allowRecDecl : Bool) (c : Code .impure)
      (ordered : Array (FVarId × CtorInfo)) (acc : Std.HashMap FVarId CtorInfo)
      (seen : FVarIdSet) (dup : Bool) :
      Array (FVarId × CtorInfo) × Std.HashMap FVarId CtorInfo × FVarIdSet × Bool :=
    match c with
    | .let ld k =>
      let dup := dup || seen.contains ld.fvarId
      let seen := seen.insert ld.fvarId
      let (ordered, acc) :=
        match ld.value with
        | .ctor info _ =>
          if isFixedLayoutStackCtor info &&
              (allowRecDecl || allowsRecursiveStackAllocCtor env info) then
            (ordered.push (ld.fvarId, info), acc.insert ld.fvarId info)
          else
            (ordered, acc)
        | _ => (ordered, acc)
      collectCandidates env allowRecDecl k ordered acc seen dup
    | .jp jpDecl k =>
      let (seen, dup) := jpDecl.params.foldl (init := (seen, dup)) fun (s, d) p =>
        (s.insert p.fvarId, d || s.contains p.fvarId)
      let (ordered, acc, seen, dup) :=
        collectCandidates env allowRecDecl jpDecl.value ordered acc seen dup
      collectCandidates env allowRecDecl k ordered acc seen dup
    | .cases cs =>
      cs.alts.foldl (init := (ordered, acc, seen, dup)) fun (ord, a, s, d) alt =>
        collectCandidates env allowRecDecl alt.getCode ord a s d
    | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) .. | .setTag (k := k) ..
    | .inc (k := k) .. | .dec (k := k) .. | .del (k := k) .. =>
      collectCandidates env allowRecDecl k ordered acc seen dup
    | .return .. | .jmp .. | .unreach .. => (ordered, acc, seen, dup)

  eraseArg (m : Std.HashMap FVarId CtorInfo) (a : Arg .impure) : Std.HashMap FVarId CtorInfo :=
    match a with
    | .fvar x => m.erase x
    | .erased => m

  eraseArgs (m : Std.HashMap FVarId CtorInfo) (args : Array (Arg .impure)) :
      Std.HashMap FVarId CtorInfo :=
    args.foldl eraseArg m

  pruneEscaping (sccNames : NameSet) (roJpParams : Std.HashMap FVarId (Array Nat)) (c : Code .impure)
      (cands : Std.HashMap FVarId CtorInfo) : CompilerM (Std.HashMap FVarId CtorInfo) := do
    if cands.isEmpty then
      return cands
    match c with
    | .let ld k =>
      let mut cands := cands
      match ld.value with
      | .ctor _ args =>
        cands := eraseArgs cands args
      | .reuse var _ _ args =>
        cands := eraseArgs (cands.erase var) args
      | .reset _ var | .isShared var | .box _ var | .unbox var =>
        cands := cands.erase var
      | .oproj _ _ | .uproj _ _ | .sproj _ _ _ | .lit _ | .erased =>
        pure ()
      | .fap fn args =>
        for h : i in 0...args.size do
          if let .fvar x := args[i] then
            if cands.contains x then
              unless (← canBorrowStackArg sccNames fn i (some args.size)) do
                cands := cands.erase x
      | .pap _ args =>
        cands := eraseArgs cands args
      | .fvar f args =>
        cands := eraseArgs (cands.erase f) args
      pruneEscaping sccNames roJpParams k cands
    | .jp jpDecl k =>
      let cands ← pruneEscaping sccNames roJpParams jpDecl.value cands
      pruneEscaping sccNames roJpParams k cands
    | .jmp j args =>
      let safeIdxs := roJpParams[j]?.getD #[]
      let mut cands := cands
      for h : i in 0...args.size do
        if let .fvar x := args[i] then
          if let some info := cands[x]? then
            unless info.size == 0 && safeIdxs.contains i do
              cands := cands.erase x
      return cands
    | .cases cs =>
      cs.alts.foldlM (init := cands) fun acc alt =>
        pruneEscaping sccNames roJpParams alt.getCode acc
    | .return x =>
      return cands.erase x
    | .unreach _ =>
      return cands
    | .oset _ _ y k =>
      pruneEscaping sccNames roJpParams k (eraseArg cands y)
    | .uset _ _ y k | .sset _ _ _ y _ k =>
      pruneEscaping sccNames roJpParams k (cands.erase y)
    | .setTag _ _ k | .del _ k =>
      pruneEscaping sccNames roJpParams k cands
    | .inc x _ _ _ k =>
      pruneEscaping sccNames roJpParams k (cands.erase x)
    | .dec x n _ _ _ k =>
      let cands := if n == 1 then cands else cands.erase x
      pruneEscaping sccNames roJpParams k cands

/-- Stamp `.stackLocal` ownership onto every `LetDecl` in `code` contained in `promoted`. -/
partial def applyStackLocals (declName : Name) (promoted : Std.HashMap FVarId CtorInfo)
    (code : Code .impure) : CompilerM (Code .impure) := do
  match code with
  | .let ld k =>
    let ld ← match promoted[ld.fvarId]? with
      | some info =>
        trace[Compiler.stackAlloc] "{declName}: stack-allocating `{ld.binderName}` ({info.name}, objs={info.size}, usize={info.usize}, ssize={info.ssize})"
        ld.updateOwn .stackLocal
      | none => pure ld
    let k ← applyStackLocals declName promoted k
    return code.updateLet! ld k
  | .jp jpDecl k =>
    let val ← applyStackLocals declName promoted jpDecl.value
    let jpDecl ← jpDecl.updateValue val
    let k ← applyStackLocals declName promoted k
    return code.updateFun! jpDecl k
  | .cases cs =>
    let alts ← cs.alts.mapMonoM (·.mapCodeM (applyStackLocals declName promoted))
    return code.updateAlts! alts
  | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) .. | .setTag (k := k) ..
  | .inc (k := k) .. | .dec (k := k) .. | .del (k := k) .. =>
    return code.updateCont! (← applyStackLocals declName promoted k)
  | .return .. | .jmp .. | .unreach .. =>
    return code

def runOnDecl (sccNames : NameSet) (isRecScc : Bool) (decl : Decl .impure) :
    CompilerM (Decl .impure) := do
  let promoted ← collectStackLocalCtors sccNames decl isRecScc
  if promoted.isEmpty then
    return decl
  let value ← decl.value.mapCodeM (applyStackLocals decl.name promoted)
  return { decl with value }

/-! ## Generalized Loop-Carried Accumulator SROA Analysis (`#20`) -/

/-- Recursive layout tree for a loop-carried accumulator (struct or nested `Prod`/tuple). -/
inductive LoopAccShape where
  /-- Fixed-layout single-ctor pure-scalar struct (`info.size == 0`, `usize/ssize > 0`), e.g. `PackedPair`. -/
  | scalarCtor (info : CtorInfo)
  /-- Boxed scalar leaf (`box ty v` / `unbox`), e.g. boxed `UInt64` inside `Prod`. -/
  | boxedScalar (ty : Expr)
  /-- Single-ctor pure-object product/struct (`info.usize == 0 && info.ssize == 0`), e.g. `Prod.mk`. -/
  | objCtor (info : CtorInfo) (fields : Array LoopAccShape)
  /-- Opaque `lean_object*` leaf (`Nat`, `Array`, `ByteArray`, etc.). -/
  | obj
  deriving Inhabited, BEq

/-- Flattened C struct leaf corresponding to one leaf of a `LoopAccShape`. -/
inductive LoopAccLeaf where
  | scalar (ty : Expr)
  | sctor (info : CtorInfo)
  | obj
  deriving Inhabited

/-- Maximum flattened leaf count for a loop-carried SROA accumulator struct. -/
def maxLoopAccLeaves : Nat := 32

/-- Return `true` iff `ty` is a scalar type supported for unboxed `LoopAccShape.boxedScalar`. -/
def isSupportedBoxedScalarTy (ty : Expr) : Bool :=
  ty == uint64 || ty == uint32 || ty == uint16 || ty == uint8 ||
  ty == usize || ty == float || ty == float32

/-- Return `true` iff `info.name` belongs to a single-constructor inductive type in `env`. -/
def isSingleCtorInductive (env : Environment) (info : CtorInfo) : Bool :=
  match env.find? info.name with
  | some (.ctorInfo cv) =>
    match env.find? cv.induct with
    | some (.inductInfo iv) => iv.ctors.length == 1
    | _ => false
  | _ => false

/-- Flatten all leaves of `s` left-to-right into a deterministic leaf array. -/
partial def LoopAccShape.flatten (s : LoopAccShape) : Array LoopAccLeaf :=
  go s #[]
where
  go (cur : LoopAccShape) (acc : Array LoopAccLeaf) : Array LoopAccLeaf :=
    match cur with
    | .scalarCtor info => acc.push (.sctor info)
    | .boxedScalar ty => acc.push (.scalar ty)
    | .obj => acc.push .obj
    | .objCtor _ fields => fields.foldl (init := acc) fun a f => go f a

/-- Total 8-byte stack words required by a `LoopAccShape` C struct. -/
partial def LoopAccShape.stackWords (s : LoopAccShape) : Nat :=
  match s with
  | .scalarCtor info => ctorStackWords info
  | .boxedScalar _ | .obj => 1
  | .objCtor _ fields => fields.foldl (init := 0) fun acc f => acc + f.stackWords

/-- Return the sub-shape at `path` inside `s`, if valid. -/
partial def LoopAccShape.subShape? (s : LoopAccShape) (path : Array Nat) : Option LoopAccShape :=
  go s 0
where
  go (cur : LoopAccShape) (idx : Nat) : Option LoopAccShape :=
    if h : idx < path.size then
      match cur with
      | .objCtor _ fields =>
        match fields[path[idx]]? with
        | some child => go child (idx + 1)
        | none => none
      | _ => none
    else
      some cur

/-- Return the flattened leaf index of `path` inside `s` (when `path` designates a leaf). -/
partial def LoopAccShape.leafIndex? (s : LoopAccShape) (path : Array Nat) : Option Nat :=
  (go s 0 0).1
where
  countLeaves (cur : LoopAccShape) : Nat :=
    match cur with
    | .objCtor _ fields => fields.foldl (init := 0) fun acc f => acc + countLeaves f
    | _ => 1

  go (cur : LoopAccShape) (depth : Nat) (base : Nat) : Option Nat × Nat :=
    if h : depth < path.size then
      match cur with
      | .objCtor _ fields =>
        let target := path[depth]
        if target < fields.size then
          Id.run do
            let mut off := base
            for i in 0...target do
              off := off + countLeaves fields[i]!
            return go fields[target]! (depth + 1) off
        else
          (none, base)
      | _ => (none, base)
    else
      match cur with
      | .objCtor .. => (none, base)
      | _ => (some base, base + 1)

/-- Collect all flattened leaf indices of `.obj` leaves strictly inside subtree `path`. -/
partial def LoopAccShape.objLeafIndicesAt (s : LoopAccShape) (path : Array Nat) : Array Nat :=
  let (startIdx, sub?) := locate s 0 0
  match sub? with
  | none => #[]
  | some sub => (collectObj sub startIdx #[]).1
where
  countLeaves (cur : LoopAccShape) : Nat :=
    match cur with
    | .objCtor _ fields => fields.foldl (init := 0) fun acc f => acc + countLeaves f
    | _ => 1

  locate (cur : LoopAccShape) (depth : Nat) (base : Nat) : Nat × Option LoopAccShape :=
    if h : depth < path.size then
      match cur with
      | .objCtor _ fields =>
        let target := path[depth]
        if target < fields.size then
          Id.run do
            let mut off := base
            for i in 0...target do
              off := off + countLeaves fields[i]!
            return locate fields[target]! (depth + 1) off
        else
          (base, none)
      | _ => (base, none)
    else
      (base, some cur)

  collectObj (cur : LoopAccShape) (idx : Nat) (acc : Array Nat) : Array Nat × Nat :=
    match cur with
    | .obj => (acc.push idx, idx + 1)
    | .scalarCtor _ | .boxedScalar _ => (acc, idx + 1)
    | .objCtor _ fields =>
      fields.foldl (init := (acc, idx)) fun (a, i) f => collectObj f i a

/-- Verified plan to lower a self-tail-recursive function's loop-carried accumulator parameter
    (`accIdx`) to a flat stack-allocated SROA struct (`___sroa` helper + exported ABI wrapper). -/
structure LoopAccPlan where
  accIdx : Nat
  accParam : FVarId
  shape : LoopAccShape
  leaves : Array LoopAccLeaf
  returnsAcc : Bool
  /-- Maps every tracked node/leaf alias `FVarId` in `decl` to its path in `shape`. -/
  varPaths : Std.HashMap FVarId (Array Nat)
  /-- `isShared` `LetDecl.fvarId`s whose target is a tracked node (statically folded to `0`). -/
  knownUnshared : FVarIdSet
  /-- `resetjp` `isShared` parameter `FVarId`s statically folded to `0`. -/
  knownUnsharedParams : FVarIdSet
  /-- Maps `box ty val` `LetDecl.fvarId`s flowing exclusively into `.boxedScalar` leaf `oset`s
      to their unboxed scalar `FVarId`. -/
  unboxedBoxes : Std.HashMap FVarId FVarId
  /-- Borrowed `@&` parameter indices of `decl` strictly read-only across the self-tail loop. -/
  readOnlyBorrowParams : Array Nat
  /-- Internal `.objCtor` `inc` variables cancelled 1-to-1 with fast-reset `dec`s (elided in `___sroa`). -/
  elidedIncs : FVarIdSet := {}
  /-- Internal `.objCtor` `dec` variables cancelled 1-to-1 with pre-reset `inc`s (elided in `___sroa`). -/
  elidedDecs : FVarIdSet := {}
  deriving Inhabited

/-- Verified caller-side call site to a same-module `LoopAccPlan` `___sroa` helper. -/
structure CallerSroaCall where
  callLetId : FVarId
  calleeName : Name
  plan : LoopAccPlan
  initArg : Arg .impure
  /-- Fresh local `ctor` binders in the caller elided by writing directly into `_acc`. -/
  elidedInitNodes : Std.HashMap FVarId (Array Nat)
  /-- Fresh local `box ty val` binders in the caller elided into scalar stores (`bx ↦ val`). -/
  elidedInitBoxes : Std.HashMap FVarId FVarId
  /-- Maps `callLetId` and its derived `oproj` aliases in the caller to their path in `plan.shape`. -/
  resPaths : Std.HashMap FVarId (Array Nat)
  deriving Inhabited

/-- Verified plan to lower a looping join point (`jp j`) accumulator parameter to a stack SROA struct. -/
structure JpLoopAccPlan where
  jpId : FVarId
  accIdx : Nat
  accParam : FVarId
  shape : LoopAccShape
  leaves : Array LoopAccLeaf
  varPaths : Std.HashMap FVarId (Array Nat)
  knownUnshared : FVarIdSet
  knownUnsharedParams : FVarIdSet
  unboxedBoxes : Std.HashMap FVarId FVarId
  /-- Entry `ctor` binders elided directly into the `jp`'s stack SROA struct. -/
  elidedInitNodes : Std.HashMap FVarId (Array Nat)
  /-- Entry `box` binders elided directly into scalar fields (`bx ↦ val`). -/
  elidedInitBoxes : Std.HashMap FVarId FVarId
  /-- Internal `.objCtor` `inc` variables cancelled 1-to-1 with fast-reset `dec`s (elided in `_sroa_jp`). -/
  elidedIncs : FVarIdSet := {}
  /-- Internal `.objCtor` `dec` variables cancelled 1-to-1 with pre-reset `inc`s (elided in `_sroa_jp`). -/
  elidedDecs : FVarIdSet := {}
  deriving Inhabited

/-- Split a 2-alternative `Bool` `cases` into `(falseBranch, trueBranch)`. -/
def splitBoolCases (cs : Cases .impure) : Option (Code .impure × Code .impure) :=
  if h : cs.alts.size = 2 then
    match cs.alts[0], cs.alts[1] with
    | .ctorAlt info0 c0, .ctorAlt info1 c1 =>
      if info0.cidx == 0 && info1.cidx == 1 then some (c0, c1)
      else if info0.cidx == 1 && info1.cidx == 0 then some (c1, c0)
      else none
    | .ctorAlt info0 c0, .default c1 =>
      if info0.cidx == 0 then some (c0, c1)
      else if info0.cidx == 1 then some (c1, c0)
      else none
    | .default c0, .ctorAlt info1 c1 =>
      if info1.cidx == 0 then some (c1, c0)
      else if info1.cidx == 1 then some (c0, c1)
      else none
    | _, _ => none
  else
    none

/-- Return `true` iff `code` has `>= 1` self-tail-call to `selfName` with arity `arity`
    and `0` non-tail calls or `pap`s targeting `selfName`. -/
partial def hasStrictSelfTailCallsOnly (selfName : Name) (arity : Nat) (code : Code .impure) : Bool :=
  let (tails, bad) := go code (0, false)
  tails > 0 && !bad
where
  go (c : Code .impure) (st : Nat × Bool) : Nat × Bool :=
    match c with
    | .let ld k =>
      match ld.value with
      | .fap fn args =>
        if fn == selfName then
          match k with
          | .return r =>
            if r == ld.fvarId && args.size == arity then
              (st.1 + 1, st.2)
            else
              (st.1, true)
          | _ => (st.1, true)
        else
          go k st
      | .pap fn _ =>
        if fn == selfName then (st.1, true) else go k st
      | _ => go k st
    | .jp jd k => go k (go jd.value st)
    | .cases cs => cs.alts.foldl (init := st) fun acc alt => go alt.getCode acc
    | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) .. | .setTag (k := k) ..
    | .inc (k := k) .. | .dec (k := k) .. | .del (k := k) .. => go k st
    | .return .. | .jmp .. | .unreach .. => st

/-- Check that `c` is a pure `ExpandResetReuse` slow-reset arm: `inc* ; dec orig 1 ; jmp resetJp [◾, isShared]`. -/
private partial def isPureSlowResetArm (orig : FVarId) (isSharedVar : FVarId) (c : Code .impure) :
    Option FVarId :=
  go c false
where
  go (cur : Code .impure) (sawDec : Bool) : Option FVarId :=
    match cur with
    | .inc _ 1 _ _ k => go k sawDec
    | .dec x 1 _ _ _ k =>
      if x == orig && !sawDec then go k true else none
    | .jmp j args =>
      if sawDec && args.size == 2 then
        match args[0]!, args[1]! with
        | .erased, .fvar s => if s == isSharedVar then some j else none
        | _, _ => none
      else none
    | _ => none

/-- Check that `c` is a pure `ExpandResetReuse` fast-reset arm:
    `(let unused := oproj _ orig; dec unused 1)* ; jmp resetJp [orig, isShared]`. -/
private partial def isPureFastResetArm (resetJp : FVarId) (orig : FVarId) (isSharedVar : FVarId)
    (c : Code .impure) : Bool :=
  match c with
  | .let { fvarId := u, value := .oproj _ x, .. } (.dec y 1 _ _ _ k) =>
    x == orig && y == u && isPureFastResetArm resetJp orig isSharedVar k
  | .jmp j args =>
    j == resetJp && args.size == 2 &&
    args[0]! == .fvar orig && args[1]! == .fvar isSharedVar
  | _ => false

/-- Check that `c` is a pure `ExpandResetReuse` slow-reuse arm:
    `let rfa := ctor info args ; (oset/uset/sset rfa ...)* ; jmp reuseJp [rfa]`,
    returning `(reuseJp, info)`. -/
private partial def extractSlowReuseCtor? (c : Code .impure) : Option (FVarId × CtorInfo) :=
  match c with
  | .let { fvarId := rfa, value := .ctor info _, .. } k =>
    go rfa info k
  | _ => none
where
  go (rfa : FVarId) (info : CtorInfo) (cur : Code .impure) : Option (FVarId × CtorInfo) :=
    match cur with
    | .oset x _ _ k | .uset x _ _ k | .sset x _ _ _ _ k =>
      if x == rfa then go rfa info k else none
    | .jmp j args =>
      if args.size == 1 && args[0]! == .fvar rfa then some (j, info) else none
    | _ => none

/-- Check that `c` is a pure `ExpandResetReuse` fast-reuse arm:
    `(oset/uset/sset/setTag tok ...)* ; jmp reuseJp [tok]`. -/
private partial def isPureFastReuseArm (reuseJp : FVarId) (tok : FVarId) (c : Code .impure) : Bool :=
  match c with
  | .oset x _ _ k | .uset x _ _ k | .sset x _ _ _ _ k | .setTag x _ k =>
    x == tok && isPureFastReuseArm reuseJp tok k
  | .jmp j args =>
    j == reuseJp && args.size == 1 && args[0]! == .fvar tok
  | _ => false

private structure LoopDiscState where
  varPaths : Std.HashMap FVarId (Array Nat) := {}
  ambiguousParams : FVarIdSet := {}
  knownUnshared : FVarIdSet := {}
  knownUnsharedParams : FVarIdSet := {}
  isSharedPath : Std.HashMap FVarId (Array Nat) := {}
  jpParams : Std.HashMap FVarId (Array (Param .impure)) := {}
  pathCtor : Std.HashMap (Array Nat) CtorInfo := {}
  pathUnboxTy : Std.HashMap (Array Nat) Expr := {}
  boxDefs : Std.HashMap FVarId (Expr × FVarId) := {}
  badScalarPaths : Std.HashSet (Array Nat) := {}
  conflict : Bool := false

/-- Analyze a verified strict self-tail-recursive `___sroa` declaration for per-iteration
    non-escaping fixed-layout stack constructors (`allowRecDecl := true`, `sccNames := {decl.name}`).
    Because `___sroa` executes in a single flat C `goto _start;` loop frame and `sccNames` rejects
    any value passed across the self-tail-call, per-iteration temporaries never grow the stack. -/
partial def collectTailLoopStackLocalCtors (decl : Decl .impure) :
    CompilerM (Std.HashMap FVarId CtorInfo) := do
  withOptions (fun opts => compiler.stackAlloc.allowRecursive.set opts true) do
    collectStackLocalCtors (({} : NameSet).insert decl.name) decl (isRecScc := true)

/-- Analyze a self-tail-recursive declaration `decl` for loop-carried struct/tuple SROA (`#20`). -/
partial def analyzeLoopAcc (decl : Decl .impure) : CompilerM (Option LoopAccPlan) := do
  let opts ← getOptions
  let env ← getEnv
  if !compiler.stackAlloc.get opts then return none
  if isBoxedName decl.name || Uniqueness.compiler.unique.debug.get opts ||
      Uniqueness.isFailedDecl env decl.name then
    return none
  let .code code := decl.value | return none
  unless hasStrictSelfTailCallsOnly decl.name decl.params.size code do
    return none
  for h : accIdx in 0...decl.params.size do
    let p := decl.params[accIdx]
    if !p.borrow && p.type.isObj then
      if let some plan ← tryParam env decl code accIdx p.fvarId then
        return some plan
  return none
where
  mergeCtor (st : LoopDiscState) (path : Array Nat) (info : CtorInfo) : LoopDiscState :=
    match st.pathCtor[path]? with
    | none => { st with pathCtor := st.pathCtor.insert path info }
    | some prev => if prev == info then st else { st with conflict := true }

  mergeUnboxTy (st : LoopDiscState) (path : Array Nat) (ty : Expr) : LoopDiscState :=
    if !isSupportedBoxedScalarTy ty then
      { st with badScalarPaths := st.badScalarPaths.insert path }
    else
      match st.pathUnboxTy[path]? with
      | none => { st with pathUnboxTy := st.pathUnboxTy.insert path ty }
      | some prev =>
        if prev == ty then st else { st with badScalarPaths := st.badScalarPaths.insert path }

  discover (c : Code .impure) (st : LoopDiscState) : LoopDiscState :=
    if st.conflict then st else
    match c with
    | .let ld k =>
      let st := match ld.value with
        | .oproj i x =>
          match st.varPaths[x]? with
          | some π => { st with varPaths := st.varPaths.insert ld.fvarId (π.push i) }
          | none => st
        | .isShared x =>
          match st.varPaths[x]? with
          | some π =>
            { st with
              knownUnshared := st.knownUnshared.insert ld.fvarId
              isSharedPath := st.isSharedPath.insert ld.fvarId π }
          | none => st
        | .unbox x =>
          match st.varPaths[x]? with
          | some π => mergeUnboxTy st π ld.type
          | none => st
        | .box ty v =>
          { st with boxDefs := st.boxDefs.insert ld.fvarId (ty, v) }
        | _ => st
      discover k st
    | .jp jd k =>
      let st := { st with jpParams := st.jpParams.insert jd.fvarId jd.params }
      let st := discover k st
      discover jd.value st
    | .jmp j args =>
      match st.jpParams[j]? with
      | none => st
      | some ps =>
        Id.run do
          let mut st := st
          for h : i in 0...ps.size do
            if let some (.fvar x) := args[i]? then
              let p := ps[i]
              if let some π := st.varPaths[x]? then
                unless st.ambiguousParams.contains p.fvarId do
                  match st.varPaths[p.fvarId]? with
                  | none => st := { st with varPaths := st.varPaths.insert p.fvarId π }
                  | some prev =>
                    if prev != π then
                      st := { st with
                        ambiguousParams := st.ambiguousParams.insert p.fvarId
                        varPaths := st.varPaths.erase p.fvarId }
              if let some π := st.isSharedPath[x]? then
                st := { st with
                  knownUnsharedParams := st.knownUnsharedParams.insert p.fvarId
                  isSharedPath := st.isSharedPath.insert p.fvarId π }
          return st
    | .cases cs =>
      if let some π := st.isSharedPath[cs.discr]? then
        match splitBoolCases cs with
        | none => { st with conflict := true }
        | some (falseBr, trueBr) =>
          let st := match extractSlowReuseCtor? trueBr with
            | some (_, info) => mergeCtor st π info
            | none => st
          discover falseBr st
      else
        cs.alts.foldl (init := st) fun acc alt => discover alt.getCode acc
    | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k
    | .inc _ _ _ _ k | .dec _ _ _ _ _ k | .del _ k =>
      discover k st
    | .return .. | .unreach .. => st

  buildShape (env : Environment) (st : LoopDiscState) (badScalars : Std.HashSet (Array Nat))
      (path : Array Nat) : Option LoopAccShape :=
    match st.pathCtor[path]? with
    | some info =>
      if !isSingleCtorInductive env info then none
      else if info.size == 0 && (info.usize > 0 || info.ssize > 0) && isFixedLayoutStackCtor info then
        some (.scalarCtor info)
      else if info.usize == 0 && info.ssize == 0 && info.cidx == 0 && info.size > 0 && info.size <= 8 then
        Id.run do
          let mut fields : Array LoopAccShape := Array.emptyWithCapacity info.size
          for i in 0...info.size do
            let childPath := path.push i
            match buildShape env st badScalars childPath with
            | some ch => fields := fields.push ch
            | none => return none
          return some (.objCtor info fields)
      else
        none
    | none =>
      if path.isEmpty then
        none
      else if !badScalars.contains path then
        match st.pathUnboxTy[path]? with
        | some ty =>
          if isSupportedBoxedScalarTy ty then some (.boxedScalar ty) else some .obj
        | none => some .obj
      else
        some .obj

  /-- Collect all `box` variables that flow into `oset` of `.boxedScalar` leaves, plus check whether
      any `.boxedScalar` path is misused (so we can downgrade that path to `.obj`). -/
  collectBoxUses (shape : LoopAccShape) (st : LoopDiscState) (c : Code .impure)
      (targetBoxes : Std.HashMap FVarId (Array Nat × Expr)) (badPaths : Std.HashSet (Array Nat)) :
      Std.HashMap FVarId (Array Nat × Expr) × Std.HashSet (Array Nat) :=
    match c with
    | .let ld k =>
      let badPaths :=
        match ld.value with
        | .unbox x =>
          match st.varPaths[x]? with
          | some π =>
            match shape.subShape? π with
            | some (.boxedScalar ty) =>
              if ld.type == ty then badPaths else badPaths.insert π
            | _ => badPaths
          | none => badPaths
        | .oproj _ x | .uproj _ x | .sproj _ _ x | .reset _ x | .isShared x | .box _ x =>
          match st.varPaths[x]? with
          | some π =>
            if shape.subShape? π matches some (.boxedScalar _) then badPaths.insert π else badPaths
          | none => badPaths
        | .ctor _ args | .fap _ args | .pap _ args =>
          args.foldl (init := badPaths) fun bp a =>
            match a with
            | .fvar x =>
              match st.varPaths[x]? with
              | some π => if shape.subShape? π matches some (.boxedScalar _) then bp.insert π else bp
              | none => bp
            | .erased => bp
        | .fvar f args | .reuse f _ _ args =>
          let bp := match st.varPaths[f]? with
            | some π => if shape.subShape? π matches some (.boxedScalar _) then badPaths.insert π else badPaths
            | none => badPaths
          args.foldl (init := bp) fun bp a =>
            match a with
            | .fvar x =>
              match st.varPaths[x]? with
              | some π => if shape.subShape? π matches some (.boxedScalar _) then bp.insert π else bp
              | none => bp
            | .erased => bp
        | .lit _ | .erased => badPaths
      collectBoxUses shape st k targetBoxes badPaths
    | .jp jd k =>
      let (tb, bp) := collectBoxUses shape st k targetBoxes badPaths
      collectBoxUses shape st jd.value tb bp
    | .jmp _ args =>
      let bp := args.foldl (init := badPaths) fun bp a =>
        match a with
        | .fvar x =>
          match st.varPaths[x]? with
          | some π => if shape.subShape? π matches some (.boxedScalar _) then bp.insert π else bp
          | none => bp
        | .erased => bp
      (targetBoxes, bp)
    | .cases cs =>
      if st.isSharedPath.contains cs.discr then
        match splitBoolCases cs with
        | some (falseBr, _) => collectBoxUses shape st falseBr targetBoxes badPaths
        | none => (targetBoxes, badPaths)
      else
        let bp := match st.varPaths[cs.discr]? with
          | some π => if shape.subShape? π matches some (.boxedScalar _) then badPaths.insert π else badPaths
          | none => badPaths
        cs.alts.foldl (init := (targetBoxes, bp)) fun (tb, b) alt =>
          collectBoxUses shape st alt.getCode tb b
    | .oset x i y k =>
      let (tb, bp) :=
        match st.varPaths[x]? with
        | some π =>
          let childPath := π.push i
          match shape.subShape? childPath with
          | some (.boxedScalar ty) =>
            match y with
            | .fvar yv =>
              if let some (bty, _) := st.boxDefs[yv]? then
                if bty == ty then
                  (targetBoxes.insert yv (childPath, ty), badPaths)
                else
                  (targetBoxes, badPaths.insert childPath)
              else if let some yπ := st.varPaths[yv]? then
                match shape.subShape? yπ with
                | some (.boxedScalar yty) =>
                  if yty == ty then (targetBoxes, badPaths)
                  else (targetBoxes, badPaths.insert childPath)
                | _ => (targetBoxes, badPaths.insert childPath)
              else
                (targetBoxes, badPaths.insert childPath)
            | .erased => (targetBoxes, badPaths.insert childPath)
          | _ =>
            match y with
            | .fvar yv =>
              match st.varPaths[yv]? with
              | some yπ =>
                if shape.subShape? yπ matches some (.boxedScalar _) then
                  (targetBoxes, badPaths.insert yπ)
                else (targetBoxes, badPaths)
              | none => (targetBoxes, badPaths)
            | .erased => (targetBoxes, badPaths)
        | none =>
          match y with
          | .fvar yv =>
            match st.varPaths[yv]? with
            | some yπ =>
              if shape.subShape? yπ matches some (.boxedScalar _) then
                (targetBoxes, badPaths.insert yπ)
              else (targetBoxes, badPaths)
            | none => (targetBoxes, badPaths)
          | .erased => (targetBoxes, badPaths)
      collectBoxUses shape st k tb bp
    | .inc x _ _ _ k | .del x k | .setTag x _ k =>
      let bp := match st.varPaths[x]? with
        | some π => if shape.subShape? π matches some (.boxedScalar _) then badPaths.insert π else badPaths
        | none => badPaths
      collectBoxUses shape st k targetBoxes bp
    | .dec x n _ _ _ k =>
      let bp := match st.varPaths[x]? with
        | some π =>
          if n != 1 && (shape.subShape? π matches some (.boxedScalar _)) then badPaths.insert π else badPaths
        | none => badPaths
      collectBoxUses shape st k targetBoxes bp
    | .uset _ _ _ k | .sset _ _ _ _ _ k =>
      collectBoxUses shape st k targetBoxes badPaths
    | .return x =>
      let bp := match st.varPaths[x]? with
        | some π => if shape.subShape? π matches some (.boxedScalar _) then badPaths.insert π else badPaths
        | none => badPaths
      (targetBoxes, bp)
    | .unreach _ => (targetBoxes, badPaths)

  /-- Ensure no `box` variable in `targetBoxes` is used anywhere outside `oset` into its `.boxedScalar` leaf. -/
  pruneEscapingBoxes (shape : LoopAccShape) (st : LoopDiscState) (c : Code .impure)
      (targetBoxes : Std.HashMap FVarId (Array Nat × Expr)) (badPaths : Std.HashSet (Array Nat)) :
      Std.HashSet (Array Nat) :=
    let killIfBox (bp : Std.HashSet (Array Nat)) (x : FVarId) : Std.HashSet (Array Nat) :=
      match targetBoxes[x]? with
      | some (π, _) => bp.insert π
      | none => bp
    let killArgIfBox (bp : Std.HashSet (Array Nat)) (a : Arg .impure) : Std.HashSet (Array Nat) :=
      match a with | .fvar x => killIfBox bp x | .erased => bp
    match c with
    | .let ld k =>
      let bp := match ld.value with
        | .oproj _ y | .uproj _ y | .sproj _ _ y | .reset _ y | .isShared y | .box _ y | .unbox y =>
          killIfBox badPaths y
        | .ctor _ args | .fap _ args | .pap _ args => args.foldl killArgIfBox badPaths
        | .fvar f args | .reuse f _ _ args => args.foldl killArgIfBox (killIfBox badPaths f)
        | .lit _ | .erased => badPaths
      pruneEscapingBoxes shape st k targetBoxes bp
    | .jp jd k =>
      let bp := pruneEscapingBoxes shape st k targetBoxes badPaths
      pruneEscapingBoxes shape st jd.value targetBoxes bp
    | .jmp _ args => args.foldl killArgIfBox badPaths
    | .cases cs =>
      if st.isSharedPath.contains cs.discr then
        match splitBoolCases cs with
        | some (falseBr, _) => pruneEscapingBoxes shape st falseBr targetBoxes badPaths
        | none => badPaths
      else
        let bp := killIfBox badPaths cs.discr
        cs.alts.foldl (init := bp) fun acc alt => pruneEscapingBoxes shape st alt.getCode targetBoxes acc
    | .oset x i y k =>
      let bp := killIfBox badPaths x
      let bp := match y with
        | .fvar yv =>
          match targetBoxes[yv]?, st.varPaths[x]? with
          | some (tπ, _), some xπ =>
            if xπ.push i == tπ then bp else bp.insert tπ
          | some (tπ, _), none => bp.insert tπ
          | none, _ => bp
        | .erased => bp
      pruneEscapingBoxes shape st k targetBoxes bp
    | .uset x _ y k | .sset x _ _ y _ k =>
      pruneEscapingBoxes shape st k targetBoxes (killIfBox (killIfBox badPaths x) y)
    | .setTag x _ k | .inc x _ _ _ k | .dec x _ _ _ _ k | .del x k =>
      pruneEscapingBoxes shape st k targetBoxes (killIfBox badPaths x)
    | .return x => killIfBox badPaths x
    | .unreach _ => badPaths

  /-- Check if `x` is a virtual (non-`.obj`) tracked var or unboxed box that must not escape. -/
  isVirtualVar (shape : LoopAccShape) (st : LoopDiscState) (unboxedBoxes : Std.HashMap FVarId FVarId)
      (x : FVarId) : Bool :=
    unboxedBoxes.contains x ||
    match st.varPaths[x]? with
    | some π => !(shape.subShape? π matches some .obj)
    | none => false

  argNoVirtual (shape : LoopAccShape) (st : LoopDiscState) (unboxedBoxes : Std.HashMap FVarId FVarId)
      (a : Arg .impure) : Bool :=
    match a with
    | .fvar x => !isVirtualVar shape st unboxedBoxes x
    | .erased => true

  mergeRet (cur : Option Bool) (r : Bool) : Option (Option Bool) :=
    match cur with
    | none => some (some r)
    | some prev => if prev == r then some (some r) else none

  findFastReuseTok? (reuseJp : FVarId) (c : Code .impure) : Option FVarId :=
    match c with
    | .oset _ _ _ k | .uset _ _ _ k | .sset _ _ _ _ _ k | .setTag _ _ k =>
      findFastReuseTok? reuseJp k
    | .jmp j args =>
      if j == reuseJp && args.size == 1 then
        match args[0]! with | .fvar t => some t | .erased => none
      else none
    | _ => none

  isPathPrefix (pre path : Array Nat) : Bool :=
    if pre.size > path.size then false
    else Id.run do
      for h : i in 0...pre.size do
        if pre[i] != path[i]! then return false
      return true

  hasPendingAncestorInc (pendingIncs : Std.HashMap (Array Nat) Nat) (path : Array Nat) : Bool :=
    pendingIncs.fold (init := false) fun acc p n => acc || (n > 0 && isPathPrefix p path)

  samePendingIncs (a b : Std.HashMap (Array Nat) Nat) : Bool :=
    a.size == b.size && a.fold (init := true) fun acc k v => acc && b[k]? == some v

  verifyFastPathGo (decl : Decl .impure) (accIdx : Nat) (shape : LoopAccShape) (st : LoopDiscState)
      (unboxedBoxes : Std.HashMap FVarId FVarId) (sccNames : NameSet)
      (resetSrc : Std.HashMap FVarId FVarId)
      (jpState : Std.HashMap FVarId (Bool × Std.HashMap (Array Nat) Nat))
      (c : Code .impure) (rootDecd : Bool) (pendingIncs : Std.HashMap (Array Nat) Nat)
      (elidedIncs elidedDecs : FVarIdSet) (retKind? : Option Bool) :
      CompilerM (Bool × Option Bool × Std.HashMap FVarId (Bool × Std.HashMap (Array Nat) Nat) × FVarIdSet × FVarIdSet) := do
    let fail := pure (false, retKind?, jpState, elidedIncs, elidedDecs)
    match c with
    | .let ld k =>
      -- Check self-tail-call
      if let .fap fn args := ld.value then
        if fn == decl.name then
          match k with
          | .return r =>
            if r != ld.fvarId || args.size != decl.params.size || rootDecd || !pendingIncs.isEmpty then
              return (false, retKind?, jpState, elidedIncs, elidedDecs)
            let accArgOk := match args[accIdx]? with
              | some (.fvar v) => st.varPaths[v]? == some #[]
              | _ => false
            if !accArgOk then return (false, retKind?, jpState, elidedIncs, elidedDecs)
            for h : i in 0...args.size do
              if i != accIdx && !argNoVirtual shape st unboxedBoxes args[i] then
                return (false, retKind?, jpState, elidedIncs, elidedDecs)
            return (true, retKind?, jpState, elidedIncs, elidedDecs)
          | _ => return (false, retKind?, jpState, elidedIncs, elidedDecs)
      let mut resetSrc := resetSrc
      let ok ← match ld.value with
        | .oproj i x =>
          match st.varPaths[x]? with
          | some π =>
            match shape.subShape? π with
            | some (.objCtor info _) => pure (i < info.size && !rootDecd)
            | some .obj => pure true
            | _ => pure false
          | none => pure (!unboxedBoxes.contains x)
        | .uproj _ x | .sproj _ _ x =>
          match st.varPaths[x]? with
          | some π =>
            match shape.subShape? π with
            | some (.scalarCtor _) => pure (!rootDecd)
            | some .obj => pure true
            | _ => pure false
          | none => pure (!unboxedBoxes.contains x)
        | .isShared x =>
          if st.knownUnshared.contains ld.fvarId then
            resetSrc := resetSrc.insert ld.fvarId x
            pure (!rootDecd)
          else
            pure (!isVirtualVar shape st unboxedBoxes x)
        | .unbox x =>
          match st.varPaths[x]? with
          | some π =>
            match shape.subShape? π with
            | some (.boxedScalar ty) => pure (ld.type == ty)
            | some .obj => pure true
            | _ => pure false
          | none => pure (!unboxedBoxes.contains x)
        | .box _ v =>
          pure (!isVirtualVar shape st unboxedBoxes v)
        | .fap fn args =>
          let mut allOk := true
          for h : i in 0...args.size do
            if let .fvar x := args[i] then
              if unboxedBoxes.contains x then
                allOk := false
              else if let some π := st.varPaths[x]? then
                match shape.subShape? π with
                | some .obj => pure ()
                | some (.scalarCtor _) =>
                  if rootDecd || !(← canBorrowStackArg sccNames fn i (some args.size)) then
                    allOk := false
                | _ => allOk := false
          pure allOk
        | .ctor _ args | .pap _ args =>
          pure (args.all (argNoVirtual shape st unboxedBoxes))
        | .fvar f args | .reuse f _ _ args =>
          pure (!isVirtualVar shape st unboxedBoxes f && args.all (argNoVirtual shape st unboxedBoxes))
        | .reset _ x =>
          pure (!isVirtualVar shape st unboxedBoxes x)
        | .lit _ | .erased => pure true
      if !ok then return (false, retKind?, jpState, elidedIncs, elidedDecs)
      verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames resetSrc jpState k rootDecd pendingIncs elidedIncs elidedDecs retKind?
    | .jp jd k =>
      if codeJumpsTo jd.fvarId jd.value then
        return (false, retKind?, jpState, elidedIncs, elidedDecs)
      let (okK, retKind?, jpState, elidedIncs, elidedDecs) ←
        verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames resetSrc jpState k rootDecd pendingIncs elidedIncs elidedDecs retKind?
      if !okK then return (false, retKind?, jpState, elidedIncs, elidedDecs)
      match jpState[jd.fvarId]? with
      | some (jpRootDecd, jpPending) =>
        verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames resetSrc jpState jd.value jpRootDecd jpPending elidedIncs elidedDecs retKind?
      | none =>
        -- Unreachable on the fast path; still verify with current state to stay fail-closed.
        verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames resetSrc jpState jd.value rootDecd pendingIncs elidedIncs elidedDecs retKind?
    | .jmp j args =>
      let some ps := st.jpParams[j]? | return (false, retKind?, jpState, elidedIncs, elidedDecs)
      if hsz : args.size != ps.size then return (false, retKind?, jpState, elidedIncs, elidedDecs)
      for h : i in 0...args.size do
        let p := ps[i]!
        match args[i] with
        | .fvar x =>
          if st.isSharedPath.contains x then
            unless st.knownUnsharedParams.contains p.fvarId do return (false, retKind?, jpState, elidedIncs, elidedDecs)
          else if isVirtualVar shape st unboxedBoxes x then
            if unboxedBoxes.contains x then return (false, retKind?, jpState, elidedIncs, elidedDecs)
            unless st.varPaths[p.fvarId]? == st.varPaths[x]? do return (false, retKind?, jpState, elidedIncs, elidedDecs)
        | .erased => pure ()
      match jpState[j]? with
      | some (prevRd, prevPend) =>
        if prevRd != rootDecd || !samePendingIncs prevPend pendingIncs then
          return (false, retKind?, jpState, elidedIncs, elidedDecs)
        return (true, retKind?, jpState, elidedIncs, elidedDecs)
      | none =>
        return (true, retKind?, jpState.insert j (rootDecd, pendingIncs), elidedIncs, elidedDecs)
    | .cases cs =>
      if st.knownUnshared.contains cs.discr then
        match splitBoolCases cs, resetSrc[cs.discr]? with
        | some (falseBr, trueBr), some orig =>
          match isPureSlowResetArm orig cs.discr trueBr with
          | some resetJp =>
            if isPureFastResetArm resetJp orig cs.discr falseBr then
              verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames resetSrc jpState falseBr rootDecd pendingIncs elidedIncs elidedDecs retKind?
            else
              fail
          | none => fail
        | _, _ => fail
      else if st.knownUnsharedParams.contains cs.discr then
        match splitBoolCases cs with
        | some (falseBr, trueBr) =>
          match extractSlowReuseCtor? trueBr with
          | some (reuseJp, info) =>
            let pathOk := match st.isSharedPath[cs.discr]? with
              | some π => st.pathCtor[π]? == some info
              | none => false
            if !pathOk then return (false, retKind?, jpState, elidedIncs, elidedDecs)
            let fastOk := match findFastReuseTok? reuseJp falseBr with
              | some tok =>
                st.varPaths[tok]? == st.isSharedPath[cs.discr]? &&
                isPureFastReuseArm reuseJp tok falseBr
              | none => false
            if !fastOk then return (false, retKind?, jpState, elidedIncs, elidedDecs)
            verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames resetSrc jpState falseBr rootDecd pendingIncs elidedIncs elidedDecs retKind?
          | none => fail
        | none => fail
      else
        if isVirtualVar shape st unboxedBoxes cs.discr then
          return (false, retKind?, jpState, elidedIncs, elidedDecs)
        let mut rk := retKind?
        let mut jps := jpState
        let mut eInc := elidedIncs
        let mut eDec := elidedDecs
        for alt in cs.alts do
          let (okAlt, rk', jps', eInc', eDec') ←
            verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames resetSrc jps alt.getCode rootDecd pendingIncs eInc eDec rk
          if !okAlt then return (false, rk', jps', eInc', eDec')
          rk := rk'; jps := jps'; eInc := eInc'; eDec := eDec'
        return (true, rk, jps, eInc, eDec)
    | .oset x i y k =>
      if unboxedBoxes.contains x then return (false, retKind?, jpState, elidedIncs, elidedDecs)
      match st.varPaths[x]? with
      | some π =>
        if rootDecd || hasPendingAncestorInc pendingIncs π then
          return (false, retKind?, jpState, elidedIncs, elidedDecs)
        match shape.subShape? π with
        | some (.objCtor _ fields) =>
          let some childShape := fields[i]? | return (false, retKind?, jpState, elidedIncs, elidedDecs)
          let valOk := match childShape with
            | .objCtor .. | .scalarCtor _ =>
              match y with
              | .fvar yv => st.varPaths[yv]? == some (π.push i)
              | .erased => false
            | .boxedScalar ty =>
              match y with
              | .fvar yv =>
                unboxedBoxes.contains yv ||
                (match st.varPaths[yv]? >>= shape.subShape? with
                 | some (.boxedScalar yty) => yty == ty
                 | _ => false)
              | .erased => false
            | .obj => argNoVirtual shape st unboxedBoxes y
          if !valOk then return (false, retKind?, jpState, elidedIncs, elidedDecs)
          verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames resetSrc jpState k rootDecd pendingIncs elidedIncs elidedDecs retKind?
        | some .obj =>
          if !argNoVirtual shape st unboxedBoxes y then return (false, retKind?, jpState, elidedIncs, elidedDecs)
          verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames resetSrc jpState k rootDecd pendingIncs elidedIncs elidedDecs retKind?
        | _ => fail
      | none =>
        if !argNoVirtual shape st unboxedBoxes y then return (false, retKind?, jpState, elidedIncs, elidedDecs)
        verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames resetSrc jpState k rootDecd pendingIncs elidedIncs elidedDecs retKind?
    | .uset x _ y k | .sset x _ _ y _ k =>
      if isVirtualVar shape st unboxedBoxes y || unboxedBoxes.contains x then
        return (false, retKind?, jpState, elidedIncs, elidedDecs)
      match st.varPaths[x]? with
      | some π =>
        match shape.subShape? π with
        | some (.scalarCtor _) =>
          if rootDecd || hasPendingAncestorInc pendingIncs π then
            return (false, retKind?, jpState, elidedIncs, elidedDecs)
          verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames resetSrc jpState k rootDecd pendingIncs elidedIncs elidedDecs retKind?
        | some .obj => verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames resetSrc jpState k rootDecd pendingIncs elidedIncs elidedDecs retKind?
        | _ => fail
      | none => verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames resetSrc jpState k rootDecd pendingIncs elidedIncs elidedDecs retKind?
    | .setTag x _ k =>
      if isVirtualVar shape st unboxedBoxes x then return (false, retKind?, jpState, elidedIncs, elidedDecs)
      verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames resetSrc jpState k rootDecd pendingIncs elidedIncs elidedDecs retKind?
    | .inc x n _ _ k =>
      if unboxedBoxes.contains x then return (false, retKind?, jpState, elidedIncs, elidedDecs)
      match st.varPaths[x]? with
      | some π =>
        match shape.subShape? π with
        | some (.objCtor ..) =>
          if n != 1 || π.isEmpty || rootDecd then return (false, retKind?, jpState, elidedIncs, elidedDecs)
          let cur := pendingIncs.getD π 0
          let pendingIncs' := pendingIncs.insert π (cur + 1)
          verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames resetSrc jpState k rootDecd pendingIncs' (elidedIncs.insert x) elidedDecs retKind?
        | some .obj =>
          verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames resetSrc jpState k rootDecd pendingIncs elidedIncs elidedDecs retKind?
        | _ => fail
      | none =>
        verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames resetSrc jpState k rootDecd pendingIncs elidedIncs elidedDecs retKind?
    | .del x k =>
      if isVirtualVar shape st unboxedBoxes x then return (false, retKind?, jpState, elidedIncs, elidedDecs)
      verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames resetSrc jpState k rootDecd pendingIncs elidedIncs elidedDecs retKind?
    | .dec x n _ _ _ k =>
      if unboxedBoxes.contains x then return (false, retKind?, jpState, elidedIncs, elidedDecs)
      match st.varPaths[x]? with
      | some π =>
        match shape.subShape? π with
        | some (.boxedScalar _) =>
          if n != 1 then return (false, retKind?, jpState, elidedIncs, elidedDecs)
          verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames resetSrc jpState k rootDecd pendingIncs elidedIncs elidedDecs retKind?
        | some (.scalarCtor _) =>
          if n != 1 || π != #[] || rootDecd || !pendingIncs.isEmpty then
            return (false, retKind?, jpState, elidedIncs, elidedDecs)
          verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames resetSrc jpState k true pendingIncs elidedIncs elidedDecs retKind?
        | some (.objCtor ..) =>
          if n != 1 then return (false, retKind?, jpState, elidedIncs, elidedDecs)
          if π.isEmpty then
            if rootDecd || !pendingIncs.isEmpty then
              return (false, retKind?, jpState, elidedIncs, elidedDecs)
            verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames resetSrc jpState k true pendingIncs elidedIncs elidedDecs retKind?
          else
            let cur := pendingIncs.getD π 0
            if cur == 0 || rootDecd then return (false, retKind?, jpState, elidedIncs, elidedDecs)
            let pendingIncs' := if cur == 1 then pendingIncs.erase π else pendingIncs.insert π (cur - 1)
            verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames resetSrc jpState k rootDecd pendingIncs' elidedIncs (elidedDecs.insert x) retKind?
        | some .obj => verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames resetSrc jpState k rootDecd pendingIncs elidedIncs elidedDecs retKind?
        | none => fail
      | none => verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames resetSrc jpState k rootDecd pendingIncs elidedIncs elidedDecs retKind?
    | .return r =>
      if unboxedBoxes.contains r || !pendingIncs.isEmpty then
        return (false, retKind?, jpState, elidedIncs, elidedDecs)
      match st.varPaths[r]? with
      | some π =>
        if π == #[] && !rootDecd then
          match mergeRet retKind? true with
          | some rk => return (true, rk, jpState, elidedIncs, elidedDecs)
          | none => fail
        else
          match shape.subShape? π with
          | some .obj =>
            if !rootDecd then return (false, retKind?, jpState, elidedIncs, elidedDecs)
            match mergeRet retKind? false with
            | some rk => return (true, rk, jpState, elidedIncs, elidedDecs)
            | none => fail
          | _ => fail
      | none =>
        if !rootDecd then return (false, retKind?, jpState, elidedIncs, elidedDecs)
        match mergeRet retKind? false with
        | some rk => return (true, rk, jpState, elidedIncs, elidedDecs)
        | none => fail
    | .unreach _ => return (true, retKind?, jpState, elidedIncs, elidedDecs)

  /-- Strict fast-path soundness verification of `shape` on `code`.
      Returns `some (returnsAcc, elidedIncs, elidedDecs)` on success. -/
  verifyFastPath (decl : Decl .impure) (accIdx : Nat) (shape : LoopAccShape) (st : LoopDiscState)
      (unboxedBoxes : Std.HashMap FVarId FVarId) (code : Code .impure) :
      CompilerM (Option (Bool × FVarIdSet × FVarIdSet)) := do
    let sccNames : NameSet := ({} : NameSet).insert decl.name
    let (ok, retKind?, _, elidedIncs, elidedDecs) ←
      verifyFastPathGo decl accIdx shape st unboxedBoxes sccNames {} {} code false {} {} {} none
    if !ok then return none
    let some returnsAcc := retKind? | return none
    return some (returnsAcc, elidedIncs, elidedDecs)

  isReadOnlyBorrowInLoop (decl : Decl .impure) (st : LoopDiscState) (pIdx : Nat) (pFVar : FVarId)
      (c : Code .impure) : Bool :=
    match c with
    | .let ld k =>
      if let .fap fn args := ld.value then
        if fn == decl.name then
          match k with
          | .return r =>
            if r == ld.fvarId && args.size == decl.params.size then
              Id.run do
                let mut ok := true
                for h : i in 0...args.size do
                  if i == pIdx then
                    unless args[i] == .fvar pFVar do ok := false
                  else
                    if args[i] == .fvar pFVar then ok := false
                return ok
            else false
          | _ => false
        else
          !args.any (· == .fvar pFVar) && isReadOnlyBorrowInLoop decl st pIdx pFVar k
      else
        let rhsOk := match ld.value with
          | .oproj _ _ | .uproj _ _ | .sproj _ _ _ | .lit _ | .erased => true
          | .reset _ y | .isShared y | .box _ y | .unbox y => y != pFVar
          | .ctor _ args | .pap _ args => !args.any (· == .fvar pFVar)
          | .fvar f args | .reuse f _ _ args => f != pFVar && !args.any (· == .fvar pFVar)
          | .fap _ _ => true -- handled above
        rhsOk && isReadOnlyBorrowInLoop decl st pIdx pFVar k
    | .jp jd k =>
      !jd.params.any (·.fvarId == pFVar) &&
      isReadOnlyBorrowInLoop decl st pIdx pFVar jd.value &&
      isReadOnlyBorrowInLoop decl st pIdx pFVar k
    | .jmp _ args => !args.any (· == .fvar pFVar)
    | .cases cs =>
      if st.isSharedPath.contains cs.discr then
        match splitBoolCases cs with
        | some (falseBr, _) => isReadOnlyBorrowInLoop decl st pIdx pFVar falseBr
        | none => false
      else
        cs.alts.all fun alt => isReadOnlyBorrowInLoop decl st pIdx pFVar alt.getCode
    | .oset x _ y k => x != pFVar && y != .fvar pFVar && isReadOnlyBorrowInLoop decl st pIdx pFVar k
    | .uset x _ y k | .sset x _ _ y _ k =>
      x != pFVar && y != pFVar && isReadOnlyBorrowInLoop decl st pIdx pFVar k
    | .setTag x _ k | .inc x _ _ _ k | .dec x _ _ _ _ k | .del x k =>
      x != pFVar && isReadOnlyBorrowInLoop decl st pIdx pFVar k
    | .return r => r != pFVar
    | .unreach _ => true

  tryParam (env : Environment) (decl : Decl .impure) (code : Code .impure) (accIdx : Nat)
      (accParam : FVarId) : CompilerM (Option LoopAccPlan) := do
    let initSt : LoopDiscState := { varPaths := ({} : Std.HashMap FVarId (Array Nat)).insert accParam #[] }
    let st := discover code initSt
    if st.conflict || st.knownUnshared.isEmpty then
      return none
    let mut badScalars := st.badScalarPaths
    let mut finalShape? : Option LoopAccShape := none
    let mut finalBoxes : Std.HashMap FVarId FVarId := {}
    for _ in 0...8 do
      let some sh := buildShape env st badScalars #[] | return none
      let (tb, bp1) := collectBoxUses sh st code {} badScalars
      let bp2 := pruneEscapingBoxes sh st code tb bp1
      if bp2.size == badScalars.size then
        finalShape? := some sh
        let mut ub : Std.HashMap FVarId FVarId := {}
        for (bx, _) in tb do
          if let some (_, val) := st.boxDefs[bx]? then
            ub := ub.insert bx val
        finalBoxes := ub
        break
      else
        badScalars := bp2
    let some shape := finalShape? | return none
    let leaves := shape.flatten
    if leaves.size == 0 || leaves.size > maxLoopAccLeaves || shape.stackWords > maxStackCtorWords then
      return none
    -- Keep only virtual nodes (`.objCtor`, `.scalarCtor`, `.boxedScalar`) in `varPaths`;
    -- `.obj` leaves are ordinary `lean_object*` C variables once projected from their parent.
    let mut filtVarPaths : Std.HashMap FVarId (Array Nat) := {}
    for (fv, π) in st.varPaths do
      match shape.subShape? π with
      | some (.objCtor ..) | some (.scalarCtor _) | some (.boxedScalar _) =>
        filtVarPaths := filtVarPaths.insert fv π
      | _ => pure ()
    let st := { st with varPaths := filtVarPaths }
    let some (returnsAcc, elidedIncs, elidedDecs) ← verifyFastPath decl accIdx shape st finalBoxes code | return none
    let mut roBorrows : Array Nat := #[]
    for h : j in 0...decl.params.size do
      if j != accIdx then
        let q := decl.params[j]
        if q.borrow && q.type.isObj && isReadOnlyBorrowInLoop decl st j q.fvarId code then
          roBorrows := roBorrows.push j
    return some {
      accIdx
      accParam
      shape
      leaves
      returnsAcc
      varPaths := st.varPaths
      knownUnshared := st.knownUnshared
      knownUnsharedParams := st.knownUnsharedParams
      unboxedBoxes := finalBoxes
      readOnlyBorrowParams := roBorrows
      elidedIncs
      elidedDecs
    }

/-- Match a fresh local constructor/box tree at `v` against `shape` at `path` whose bindings are
    each used exactly once (`uses[v] == 1`) and unclaimed, returning elided `(nodePaths, boxVals)`. -/
partial def tryMatchFreshInit (shape : LoopAccShape) (defs : Std.HashMap FVarId (LetValue .impure))
    (uses : Std.HashMap FVarId Nat) (claimed : FVarIdSet) (path : Array Nat) (v : FVarId)
    (acc : Std.HashMap FVarId (Array Nat) × Std.HashMap FVarId FVarId) :
    Option (Std.HashMap FVarId (Array Nat) × Std.HashMap FVarId FVarId) := do
  if claimed.contains v || acc.1.contains v || acc.2.contains v then none
  if uses.getD v 0 != 1 then none
  let sub ← shape.subShape? path
  match sub with
  | .scalarCtor info =>
    match defs[v]? with
    | some (.ctor ci args) =>
      if ci == info && args.isEmpty then some (acc.1.insert v path, acc.2) else none
    | _ => none
  | .boxedScalar ty =>
    match defs[v]? with
    | some (.box bty val) =>
      if bty == ty then some (acc.1, acc.2.insert v val) else none
    | _ => none
  | .objCtor info fields =>
    match defs[v]? with
    | some (.ctor ci args) =>
      if ci == info && args.size == fields.size then
        let mut cur := (acc.1.insert v path, acc.2)
        for h : i in 0...args.size do
          match fields[i]! with
          | .obj => pure ()
          | _ =>
            match args[i] with
            | .fvar ch =>
              let next ← tryMatchFreshInit shape defs uses claimed (path.push i) ch cur
              cur := next
            | .erased => none
        some cur
      else none
    | _ => none
  | .obj => some acc

/-- Analyze a caller declaration `decl` for calls to same-module `LoopAccPlan` `___sroa` helpers
    whose result never escapes (when `plan.returnsAcc`) and whose initializer can optionally be
    elided directly into the caller's stack SROA struct. -/
partial def analyzeCallerSroaCalls (localPlans : Std.HashMap Name LoopAccPlan) (decl : Decl .impure) :
    CompilerM (Array CallerSroaCall) := do
  if localPlans.isEmpty || isBoxedName decl.name then return #[]
  let .code code := decl.value | return #[]
  -- Collect all local let definitions (ctor, box, sset/uset) and simple use counts.
  let (defs, uses) := scanDefsAndUses code ({}, {})
  let mut out : Array CallerSroaCall := #[]
  let mut claimedInit : FVarIdSet := {}
  let calls := collectCalls code #[]
  for (callId, calleeName, args) in calls do
    let some plan := localPlans[calleeName]? | continue
    let some initArg := args[plan.accIdx]? | continue
    -- Verify the call result `callId` never escapes when `plan.returnsAcc == true`.
    let resPaths? : Option (Std.HashMap FVarId (Array Nat)) :=
      if !plan.returnsAcc then
        some {}
      else
        verifyNonEscapingResult plan.shape callId code
    let some resPaths := resPaths? | continue
    -- Check if `initArg` is a fresh local ctor/box tree used ONLY by this call.
    let (elidedNodes, elidedBoxes) :=
      match initArg with
      | .fvar initVar =>
        match tryMatchFreshInit plan.shape defs uses claimedInit #[] initVar ({}, {}) with
        | some (nodes, boxes) => (nodes, boxes)
        | none => ({}, {})
      | .erased => ({}, {})
    for (v, _) in elidedNodes do
      claimedInit := claimedInit.insert v
    for (v, _) in elidedBoxes do
      claimedInit := claimedInit.insert v
    out := out.push {
      callLetId := callId
      calleeName
      plan
      initArg
      elidedInitNodes := elidedNodes
      elidedInitBoxes := elidedBoxes
      resPaths
    }
  return out
where
  collectCalls (c : Code .impure) (acc : Array (FVarId × Name × Array (Arg .impure))) :
      Array (FVarId × Name × Array (Arg .impure)) :=
    match c with
    | .let ld k =>
      let acc := match ld.value with
        | .fap fn args =>
          if fn != decl.name && localPlans.contains fn then acc.push (ld.fvarId, fn, args) else acc
        | _ => acc
      collectCalls k acc
    | .jp jd k => collectCalls k (collectCalls jd.value acc)
    | .cases cs => cs.alts.foldl (init := acc) fun a alt => collectCalls alt.getCode a
    | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) .. | .setTag (k := k) ..
    | .inc (k := k) .. | .dec (k := k) .. | .del (k := k) .. => collectCalls k acc
    | .return .. | .jmp .. | .unreach .. => acc

  bumpUse (m : Std.HashMap FVarId Nat) (x : FVarId) : Std.HashMap FVarId Nat :=
    m.insert x (m.getD x 0 + 1)

  bumpArgUse (m : Std.HashMap FVarId Nat) (a : Arg .impure) : Std.HashMap FVarId Nat :=
    match a with | .fvar x => bumpUse m x | .erased => m

  scanDefsAndUses (c : Code .impure)
      (st : Std.HashMap FVarId (LetValue .impure) × Std.HashMap FVarId Nat) :
      Std.HashMap FVarId (LetValue .impure) × Std.HashMap FVarId Nat :=
    match c with
    | .let ld k =>
      let defs := st.1.insert ld.fvarId ld.value
      let uses := match ld.value with
        | .oproj _ y | .uproj _ y | .sproj _ _ y | .reset _ y | .isShared y | .box _ y | .unbox y =>
          bumpUse st.2 y
        | .ctor _ args | .fap _ args | .pap _ args => args.foldl bumpArgUse st.2
        | .fvar f args | .reuse f _ _ args => args.foldl bumpArgUse (bumpUse st.2 f)
        | .lit _ | .erased => st.2
      scanDefsAndUses k (defs, uses)
    | .jp jd k => scanDefsAndUses k (scanDefsAndUses jd.value st)
    | .jmp _ args => (st.1, args.foldl bumpArgUse st.2)
    | .cases cs =>
      let uses := bumpUse st.2 cs.discr
      cs.alts.foldl (init := (st.1, uses)) fun acc alt => scanDefsAndUses alt.getCode acc
    | .oset x _ y k => scanDefsAndUses k (st.1, bumpArgUse (bumpUse st.2 x) y)
    | .uset _ _ y k | .sset _ _ _ y _ k =>
      -- Note: `sset`/`uset` on a `scalarCtor` target is initializing it, not an escaping use!
      scanDefsAndUses k (st.1, bumpUse st.2 y)
    | .setTag x _ k | .inc x _ _ _ k | .dec x _ _ _ _ k | .del x k =>
      scanDefsAndUses k (st.1, bumpUse st.2 x)
    | .return x => (st.1, bumpUse st.2 x)
    | .unreach _ => st

  isVirt (shape : LoopAccShape) (m : Std.HashMap FVarId (Array Nat)) (x : FVarId) : Bool :=
    match m[x]? with
    | some π => !(shape.subShape? π matches some .obj)
    | none => false

  argNoVirt (shape : LoopAccShape) (m : Std.HashMap FVarId (Array Nat)) (a : Arg .impure) : Bool :=
    match a with | .fvar x => !isVirt shape m x | .erased => true

  checkRes (resId : FVarId) (shape : LoopAccShape) (c : Code .impure) (m : Std.HashMap FVarId (Array Nat)) :
      Bool × Std.HashMap FVarId (Array Nat) :=
    match c with
    | .let ld k =>
      if ld.fvarId == resId then
        checkRes resId shape k m
      else
        let (ok, m') := match ld.value with
          | .oproj i x =>
            match m[x]? with
            | some π =>
              match shape.subShape? π with
              | some (.objCtor info _) =>
                if i < info.size then
                  let childPath := π.push i
                  let m' := match shape.subShape? childPath with
                    | some .obj => m
                    | _ => m.insert ld.fvarId childPath
                  (true, m')
                else (false, m)
              | some .obj => (true, m)
              | _ => (false, m)
            | none => (true, m)
          | .sproj _ _ x | .uproj _ x =>
            match m[x]? with
            | some π =>
              match shape.subShape? π with
              | some (.scalarCtor _) | some .obj => (true, m)
              | _ => (false, m)
            | none => (true, m)
          | .unbox x =>
            match m[x]? with
            | some π =>
              match shape.subShape? π with
              | some (.boxedScalar ty) => (ld.type == ty, m)
              | some .obj => (true, m)
              | _ => (false, m)
            | none => (true, m)
          | .reset _ x | .isShared x | .box _ x => (!isVirt shape m x, m)
          | .ctor _ args | .fap _ args | .pap _ args => (args.all (argNoVirt shape m), m)
          | .fvar f args | .reuse f _ _ args => (!isVirt shape m f && args.all (argNoVirt shape m), m)
          | .lit _ | .erased => (true, m)
        if !ok then (false, m') else checkRes resId shape k m'
    | .jp jd k =>
      if codeJumpsTo jd.fvarId jd.value then
        let (okK, m1) := checkRes resId shape k m
        if !okK then (false, m1)
        else
          let usedInLoop := m1.fold (init := false) fun acc v π =>
            acc || (!(shape.subShape? π matches some .obj) && codeUsesVarFree v jd.value)
          if usedInLoop then (false, m1) else checkRes resId shape jd.value m1
      else
        let (okK, m1) := checkRes resId shape k m
        if !okK then (false, m1) else checkRes resId shape jd.value m1
    | .jmp _ args => (args.all (argNoVirt shape m), m)
    | .cases cs =>
      if isVirt shape m cs.discr then (false, m)
      else
        cs.alts.foldl (init := (true, m)) fun (ok, accM) alt =>
          if !ok then (false, accM) else checkRes resId shape alt.getCode accM
    | .oset x _ y k =>
      if isVirt shape m x || !argNoVirt shape m y then (false, m)
      else checkRes resId shape k m
    | .uset x _ y k | .sset x _ _ y _ k =>
      if isVirt shape m x || isVirt shape m y then (false, m)
      else checkRes resId shape k m
    | .setTag x _ k | .del x k =>
      if isVirt shape m x then (false, m) else checkRes resId shape k m
    | .inc x n _ _ k =>
      if n != 1 && isVirt shape m x then (false, m)
      else checkRes resId shape k m
    | .dec x n _ _ _ k =>
      if n != 1 && isVirt shape m x then (false, m)
      else checkRes resId shape k m
    | .return r => (!isVirt shape m r, m)
    | .unreach _ => (true, m)

  verifyNonEscapingResult (shape : LoopAccShape) (resId : FVarId) (code : Code .impure) :
      Option (Std.HashMap FVarId (Array Nat)) :=
    let initMap : Std.HashMap FVarId (Array Nat) := ({} : Std.HashMap FVarId (Array Nat)).insert resId #[]
    let (ok, map) := checkRes resId shape code initMap
    if ok then some map else none

/-- Find fixed-layout `ctor` allocations in `decl` (including `objs > 0`, e.g. `Std.Legacy.Range`)
    that are passed exclusively to `readOnlyBorrowParams` of active `CallerSroaCall`s, never escape,
    and are dropped via `dec x 1` / `del x` before `return` (safe for `LEAN_STACK_CTOR`). -/
partial def collectReadOnlyLoopBorrowCtors (sroaCalls : Array CallerSroaCall)
    (existingStackLocals : FVarIdSet) (decl : Decl .impure)
    (retCalls : Array (FVarId × Array Nat) := #[]) :
    CompilerM (Std.HashMap FVarId CtorInfo) := do
  if (sroaCalls.isEmpty && retCalls.isEmpty) || isBoxedName decl.name then return {}
  let .code code := decl.value | return {}
  -- Collect `(callId -> readOnlyBorrowParams)` map
  let mut roCallMap : Std.HashMap FVarId (Array Nat) := {}
  for sc in sroaCalls do
    if !sc.plan.readOnlyBorrowParams.isEmpty then
      roCallMap := roCallMap.insert sc.callLetId sc.plan.readOnlyBorrowParams
  for (cid, roPs) in retCalls do
    if !roPs.isEmpty then
      roCallMap := roCallMap.insert cid roPs
  if roCallMap.isEmpty then return {}
  -- Candidate ctors: fresh fixed-layout ctors NOT already stack-local, used in at least one roBorrow arg.
  let mut cands : Std.HashMap FVarId CtorInfo := {}
  let mut ordered : Array (FVarId × CtorInfo) := #[]
  let rec collectCands (c : Code .impure) (acc : Array (FVarId × CtorInfo) × Std.HashMap FVarId CtorInfo) :
      Array (FVarId × CtorInfo) × Std.HashMap FVarId CtorInfo :=
    match c with
    | .let ld k =>
      let acc := match ld.value with
        | .ctor info _ =>
          if !existingStackLocals.contains ld.fvarId && isFixedLayoutStackCtor info then
            (acc.1.push (ld.fvarId, info), acc.2.insert ld.fvarId info)
          else acc
        | _ => acc
      collectCands k acc
    | .jp jd k => collectCands k (collectCands jd.value acc)
    | .cases cs => cs.alts.foldl (init := acc) fun a alt => collectCands alt.getCode a
    | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) .. | .setTag (k := k) ..
    | .inc (k := k) .. | .dec (k := k) .. | .del (k := k) .. => collectCands k acc
    | .return .. | .jmp .. | .unreach .. => acc
  let (ord, cmap) := collectCands code (#[], {})
  ordered := ord; cands := cmap
  if ordered.isEmpty then return {}
  let mut roUsed : FVarIdSet := {}
  let rec prune (c : Code .impure) (m : Std.HashMap FVarId CtorInfo) (used : FVarIdSet) :
      Std.HashMap FVarId CtorInfo × FVarIdSet :=
    let killArg (mm : Std.HashMap FVarId CtorInfo) (a : Arg .impure) :=
      match a with | .fvar x => mm.erase x | .erased => mm
    match c with
    | .let ld k =>
      let (m', used') := match ld.value with
        | .fap _ args =>
          match roCallMap[ld.fvarId]? with
          | some roIdxs =>
            Id.run do
              let mut mm := m
              let mut uu := used
              for h : i in 0...args.size do
                if let .fvar x := args[i] then
                  if mm.contains x then
                    if roIdxs.contains i then
                      uu := uu.insert x
                    else
                      mm := mm.erase x
              return (mm, uu)
          | none => (args.foldl killArg m, used)
        | .oproj _ _ | .uproj _ _ | .sproj _ _ _ | .lit _ | .erased => (m, used)
        | .ctor _ args | .pap _ args => (args.foldl killArg m, used)
        | .fvar f args | .reuse f _ _ args => (args.foldl killArg (m.erase f), used)
        | .reset _ v | .isShared v | .box _ v | .unbox v => (m.erase v, used)
      prune k m' used'
    | .jp jd k =>
      let (m1, u1) := prune jd.value m used
      prune k m1 u1
    | .jmp _ args => (args.foldl killArg m, used)
    | .cases cs =>
      cs.alts.foldl (init := (m, used)) fun (mm, uu) alt => prune alt.getCode mm uu
    | .oset _ _ y k => prune k (killArg m y) used
    | .uset _ _ y k | .sset _ _ _ y _ k => prune k (m.erase y) used
    | .setTag _ _ k | .del _ k => prune k m used
    | .inc x _ _ _ k => prune k (m.erase x) used
    | .dec x n _ _ _ k => prune k (if n == 1 then m else m.erase x) used
    | .return r => (m.erase r, used)
    | .unreach _ => (m, used)
  let (pruned, usedSet) := prune code cands {}
  roUsed := usedSet
  let mut out : Std.HashMap FVarId CtorInfo := {}
  let mut usedWords : Nat := 0
  for (x, info) in ordered do
    if pruned.contains x && roUsed.contains x && checkLifecycleAllowObjDec x code then
      let w := ctorStackWords info
      if usedWords + w <= maxStackFrameWords then
        out := out.insert x info
        usedWords := usedWords + w
  return out
where
  letMentionsVar (x : FVarId) (v : LetValue .impure) : Bool :=
    match v with
    | .oproj _ y | .uproj _ y | .sproj _ _ y | .reset _ y | .box _ y | .unbox y | .isShared y => y == x
    | .ctor _ args | .fap _ args | .pap _ args => args.any (· == .fvar x)
    | .fvar f args | .reuse f _ _ args => f == x || args.any (· == .fvar x)
    | .lit _ | .erased => false

  checkLifecycleAllowObjDecGo (x : FVarId) (jpLive : Std.HashMap FVarId Bool) (live : Bool)
      (cur : Code .impure) : Bool :=
    match cur with
    | .let ld k =>
      if ld.fvarId == x then
        match ld.value with
        | .ctor _ _ => !live && !letMentionsVar x ld.value && checkLifecycleAllowObjDecGo x jpLive true k
        | _ => false
      else
        (!letMentionsVar x ld.value || live) && checkLifecycleAllowObjDecGo x jpLive live k
    | .jp jd k =>
      if jd.params.any (·.fvarId == x) || jpLive.contains jd.fvarId then false
      else
        let isLoop := codeJumpsTo jd.fvarId jd.value
        let entryLive := codeUsesVarFree x jd.value
        if isLoop && entryLive then false
        else
          let jpLiveBody := if isLoop then jpLive.insert jd.fvarId entryLive else jpLive
          checkLifecycleAllowObjDecGo x jpLiveBody entryLive jd.value &&
          checkLifecycleAllowObjDecGo x (jpLive.insert jd.fvarId entryLive) live k
    | .jmp j args =>
      !args.any (· == .fvar x) && (jpLive[j]? == some live)
    | .cases cs =>
      (cs.discr != x || live) && cs.alts.all fun alt => checkLifecycleAllowObjDecGo x jpLive live alt.getCode
    | .return r => !live && r != x
    | .unreach _ => true
    | .oset t _ y k => (t != x || live) && y != .fvar x && checkLifecycleAllowObjDecGo x jpLive live k
    | .uset t _ y k | .sset t _ _ y _ k => (t != x || live) && y != x && checkLifecycleAllowObjDecGo x jpLive live k
    | .setTag t _ k => (t != x || live) && checkLifecycleAllowObjDecGo x jpLive live k
    | .inc t _ _ _ k => t != x && checkLifecycleAllowObjDecGo x jpLive live k
    | .dec t n _ _ _ k =>
      if t == x then live && n == 1 && checkLifecycleAllowObjDecGo x jpLive false k
      else checkLifecycleAllowObjDecGo x jpLive live k
    | .del t k =>
      if t == x then live && checkLifecycleAllowObjDecGo x jpLive false k
      else checkLifecycleAllowObjDecGo x jpLive live k

  /-- Same lexical lifecycle check as `checkCandidateLifecycle`, allowing `dec x 1` for `objs > 0`
      since `EmitC.emitDec` releases every child slot `0...info.size` cleanly via `lean_dec`. -/
  checkLifecycleAllowObjDec (x : FVarId) (c : Code .impure) : Bool :=
    checkLifecycleAllowObjDecGo x {} false c

/-- Analyze looping join points (`jp j` with back-edge `jmp j`) inside `decl` whose owned
    accumulator parameter `ps[accIdx]` is a non-escaping `LoopAccShape` (`scalarCtor` or `objCtor`
    of `boxedScalar`/`obj`), initialized from fresh local constructors at entry jumps. -/
partial def analyzeJpLoopAcc (decl : Decl .impure) : CompilerM (Option JpLoopAccPlan) := do
  let opts ← getOptions
  let env ← getEnv
  if !compiler.stackAlloc.get opts then return none
  if isBoxedName decl.name || Uniqueness.compiler.unique.debug.get opts ||
      Uniqueness.isFailedDecl env decl.name then
    return none
  let .code code := decl.value | return none
  -- Look for a top-level looping `jp jd k` where `jd` is not shadowed and has back-edges.
  let some (jd, entryCode) := findLoopJp? code | return none
  let entryJumps := collectJumpsTo jd.fvarId entryCode #[]
  if entryJumps.isEmpty then return none
  let (defs, uses) := scanEntryDefsAndUses jd.fvarId code ({}, {})
  for h : accIdx in 0...jd.params.size do
    let p := jd.params[accIdx]
    if !p.borrow && p.type.isObj then
      if let some plan ← tryJpParam env decl.name jd accIdx p.fvarId entryJumps defs uses then
        return some plan
  return none
where
  findLoopJp? (c : Code .impure) : Option (FunDecl .impure × Code .impure) :=
    match c with
    | .jp jd k =>
      if codeJumpsTo jd.fvarId jd.value then
        some (jd, k)
      else
        findLoopJp? k
    | .let _ k | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) .. | .setTag (k := k) ..
    | .inc (k := k) .. | .dec (k := k) .. | .del (k := k) .. =>
      findLoopJp? k
    | _ => none

  collectJumpsTo (target : FVarId) (c : Code .impure) (acc : Array (Array (Arg .impure))) :
      Array (Array (Arg .impure)) :=
    match c with
    | .jmp j args => if j == target then acc.push args else acc
    | .let _ k | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) .. | .setTag (k := k) ..
    | .inc (k := k) .. | .dec (k := k) .. | .del (k := k) .. => collectJumpsTo target k acc
    | .jp jd k =>
      if jd.fvarId == target then collectJumpsTo target k acc
      else collectJumpsTo target k (collectJumpsTo target jd.value acc)
    | .cases cs => cs.alts.foldl (init := acc) fun a alt => collectJumpsTo target alt.getCode a
    | .return .. | .unreach .. => acc

  bumpUse (m : Std.HashMap FVarId Nat) (x : FVarId) : Std.HashMap FVarId Nat :=
    m.insert x (m.getD x 0 + 1)

  bumpArgUse (m : Std.HashMap FVarId Nat) (a : Arg .impure) : Std.HashMap FVarId Nat :=
    match a with | .fvar x => bumpUse m x | .erased => m

  scanEntryDefsAndUses (skipJp : FVarId) (c : Code .impure)
      (st : Std.HashMap FVarId (LetValue .impure) × Std.HashMap FVarId Nat) :
      Std.HashMap FVarId (LetValue .impure) × Std.HashMap FVarId Nat :=
    match c with
    | .let ld k =>
      let defs := st.1.insert ld.fvarId ld.value
      let uses := match ld.value with
        | .oproj _ y | .uproj _ y | .sproj _ _ y | .reset _ y | .isShared y | .box _ y | .unbox y =>
          bumpUse st.2 y
        | .ctor _ args | .fap _ args | .pap _ args => args.foldl bumpArgUse st.2
        | .fvar f args | .reuse f _ _ args => args.foldl bumpArgUse (bumpUse st.2 f)
        | .lit _ | .erased => st.2
      scanEntryDefsAndUses skipJp k (defs, uses)
    | .jp jd k =>
      let st := if jd.fvarId == skipJp then st else scanEntryDefsAndUses skipJp jd.value st
      scanEntryDefsAndUses skipJp k st
    | .jmp _ args => (st.1, args.foldl bumpArgUse st.2)
    | .cases cs =>
      let uses := bumpUse st.2 cs.discr
      cs.alts.foldl (init := (st.1, uses)) fun acc alt => scanEntryDefsAndUses skipJp alt.getCode acc
    | .oset x _ y k => scanEntryDefsAndUses skipJp k (st.1, bumpArgUse (bumpUse st.2 x) y)
    | .uset _ _ y k | .sset _ _ _ y _ k => scanEntryDefsAndUses skipJp k (st.1, bumpUse st.2 y)
    | .setTag x _ k | .inc x _ _ _ k | .dec x _ _ _ _ k | .del x k =>
      scanEntryDefsAndUses skipJp k (st.1, bumpUse st.2 x)
    | .return x => (st.1, bumpUse st.2 x)
    | .unreach _ => st

  tryJpParam (env : Environment) (declName : Name) (jd : FunDecl .impure) (accIdx : Nat)
      (accParam : FVarId) (entryJumps : Array (Array (Arg .impure)))
      (defs : Std.HashMap FVarId (LetValue .impure)) (uses : Std.HashMap FVarId Nat) :
      CompilerM (Option JpLoopAccPlan) := do
    -- Synthesize a pseudo self-tail-recursive declaration from `jd` to reuse `analyzeLoopAcc`!
    let synthName := declName ++ `_jp_sroa_probe
    let synthBody := rewriteBackEdgeToTail synthName jd.fvarId jd.value
    let synthDecl : Decl .impure := {
      name := synthName
      levelParams := []
      type := jd.type
      params := jd.params
      value := .code synthBody
      inlineAttr? := none
    }
    let some plan ← analyzeLoopAcc synthDecl | return none
    if plan.accIdx != accIdx || plan.returnsAcc then return none
    -- Verify EVERY entry jump passes a fresh local ctor/box tree matching `plan.shape`.
    let mut elidedNodes : Std.HashMap FVarId (Array Nat) := {}
    let mut elidedBoxes : Std.HashMap FVarId FVarId := {}
    let mut claimed : FVarIdSet := {}
    for args in entryJumps do
      let some (.fvar initVar) := args[accIdx]? | return none
      let some (nodes, boxes) :=
        tryMatchFreshInit plan.shape defs uses claimed #[] initVar ({}, {})
        | return none
      for (v, π) in nodes do
        claimed := claimed.insert v
        elidedNodes := elidedNodes.insert v π
      for (v, val) in boxes do
        claimed := claimed.insert v
        elidedBoxes := elidedBoxes.insert v val
    return some {
      jpId := jd.fvarId
      accIdx
      accParam
      shape := plan.shape
      leaves := plan.leaves
      varPaths := plan.varPaths
      knownUnshared := plan.knownUnshared
      knownUnsharedParams := plan.knownUnsharedParams
      unboxedBoxes := plan.unboxedBoxes
      elidedInitNodes := elidedNodes
      elidedInitBoxes := elidedBoxes
      elidedIncs := plan.elidedIncs
      elidedDecs := plan.elidedDecs
    }

  rewriteBackEdgeToTail (synthName : Name) (targetJp : FVarId) (c : Code .impure) : Code .impure :=
    match c with
    | .jmp j args =>
      if j == targetJp then
        let callId := FVarId.mk (`_sroa_jp_tail)
        .let { fvarId := callId, binderName := `_sroa_jp_tail, type := ImpureType.object, value := .fap synthName args }
          (.return callId)
      else c
    | .let ld k => .let ld (rewriteBackEdgeToTail synthName targetJp k)
    | .jp jd k =>
      if jd.fvarId == targetJp then c
      else .jp (FunDecl.mk jd.fvarId jd.binderName jd.params jd.type (rewriteBackEdgeToTail synthName targetJp jd.value))
               (rewriteBackEdgeToTail synthName targetJp k)
    | .cases cs =>
      .cases (Cases.mk cs.typeName cs.resultType cs.discr (cs.alts.map fun alt => alt.updateCode (rewriteBackEdgeToTail synthName targetJp alt.getCode)))
    | .oset x i y k => .oset x i y (rewriteBackEdgeToTail synthName targetJp k)
    | .uset x i y k => .uset x i y (rewriteBackEdgeToTail synthName targetJp k)
    | .sset x i off y ty k => .sset x i off y ty (rewriteBackEdgeToTail synthName targetJp k)
    | .setTag x cidx k => .setTag x cidx (rewriteBackEdgeToTail synthName targetJp k)
    | .inc x n ch p k => .inc x n ch p (rewriteBackEdgeToTail synthName targetJp k)
    | .dec x n ch p o k => .dec x n ch p o (rewriteBackEdgeToTail synthName targetJp k)
    | .del x k => .del x (rewriteBackEdgeToTail synthName targetJp k)
    | .return _ | .unreach _ => c

/-! ## Loop-Exit Return-Value Stack SROA (`compiler.scalarizeLoops`) -/

/-- Verified plan to lower a same-module function (typically a scalarized `._scalar` loop or
    loop wrapper) whose every non-self-tail `return` constructs a fresh `LoopAccShape` tree (or
    tail-forwards to another same-shape `ReturnSroaPlan` callee) to
    `static void <fn>___ret_sroa(..., <Struct>* _sroa_acc)`. -/
structure ReturnSroaPlan where
  shape : LoopAccShape
  leaves : Array LoopAccLeaf
  /-- Fresh local `ctor` binders in `decl` elided into writes to `_sroa_acc`. -/
  elidedNodes : Std.HashMap FVarId (Array Nat)
  /-- Fresh local `box ty val` binders in `decl` elided into unboxed scalar writes to `_sroa_acc`. -/
  elidedBoxes : Std.HashMap FVarId FVarId
  /-- Tail-call `LetDecl.fvarId`s forwarding `_sroa_acc` to a same-shape `ReturnSroaPlan` callee. -/
  tailForwardCalls : Std.HashMap FVarId Name := {}
  /-- Borrowed `@&` parameter indices of `decl` strictly read-only across the loop/body. -/
  readOnlyBorrowParams : Array Nat := #[]
  deriving Inhabited

/-- Verified caller-side call site to a same-module `ReturnSroaPlan` `___ret_sroa` helper. -/
structure CallerReturnSroaCall where
  callLetId : FVarId
  calleeName : Name
  plan : ReturnSroaPlan
  /-- Maps `callLetId` and its derived `oproj` aliases in the caller to their path in `plan.shape`. -/
  resPaths : Std.HashMap FVarId (Array Nat)
  deriving Inhabited

/-- Collect indices of borrowed `@&` object parameters of `decl` that are strictly read-only
    (only read via `.oproj`/`.uproj`/`.sproj` or forwarded to the same parameter position in a
    self-tail call, never mutated, `inc`'d, `dec`'d, escaped, or passed to another callee). -/
partial def collectRoBorrowParams (decl : Decl .impure) : Array Nat := Id.run do
  let .code code := decl.value | return #[]
  let mut roBorrows : Array Nat := #[]
  for h : j in 0...decl.params.size do
    let q := decl.params[j]
    if q.borrow && q.type.isObj && isRoBorrowParam decl j q.fvarId code then
      roBorrows := roBorrows.push j
  return roBorrows
where
  isRoBorrowParam (decl : Decl .impure) (pIdx : Nat) (pFVar : FVarId) (c : Code .impure) : Bool :=
    match c with
    | .let ld k =>
      if let .fap fn args := ld.value then
        if fn == decl.name then
          match k with
          | .return r =>
            if r == ld.fvarId && args.size == decl.params.size then
              Id.run do
                let mut ok := true
                for h : i in 0...args.size do
                  if i == pIdx then
                    unless args[i] == .fvar pFVar do ok := false
                  else
                    if args[i] == .fvar pFVar then ok := false
                return ok
            else false
          | _ => false
        else
          !args.any (· == .fvar pFVar) && isRoBorrowParam decl pIdx pFVar k
      else
        let rhsOk := match ld.value with
          | .oproj _ _ | .uproj _ _ | .sproj _ _ _ | .lit _ | .erased => true
          | .reset _ y | .isShared y | .box _ y | .unbox y => y != pFVar
          | .ctor _ args | .pap _ args => !args.any (· == .fvar pFVar)
          | .fvar f args | .reuse f _ _ args => f != pFVar && !args.any (· == .fvar pFVar)
          | .fap _ _ => true
        rhsOk && isRoBorrowParam decl pIdx pFVar k
    | .jp jd k =>
      !jd.params.any (·.fvarId == pFVar) &&
      isRoBorrowParam decl pIdx pFVar jd.value &&
      isRoBorrowParam decl pIdx pFVar k
    | .jmp _ args => !args.any (· == .fvar pFVar)
    | .cases cs => cs.alts.all fun alt => isRoBorrowParam decl pIdx pFVar alt.getCode
    | .oset x _ y k => x != pFVar && y != .fvar pFVar && isRoBorrowParam decl pIdx pFVar k
    | .uset x _ y k | .sset x _ _ y _ k => x != pFVar && y != pFVar && isRoBorrowParam decl pIdx pFVar k
    | .setTag x _ k | .inc x _ _ _ k | .dec x _ _ _ _ k | .del x k =>
      x != pFVar && isRoBorrowParam decl pIdx pFVar k
    | .return r => r != pFVar
    | .unreach _ => true

/-- Analyze a declaration `decl` for return-value stack SROA (`___ret_sroa`).
    Matches when `compiler.scalarizeLoops` is enabled, `decl` returns an object (`Prod`/struct),
    has no non-tail self-calls, and every non-self-tail `return` either builds a fresh local
    `LoopAccShape` tree or tail-calls a previously analyzed `ReturnSroaPlan` callee of the same
    shape. -/
partial def analyzeReturnSroa (prevPlans : Std.HashMap Name ReturnSroaPlan) (decl : Decl .impure) :
    CompilerM (Option ReturnSroaPlan) := do
  let opts ← getOptions
  let env ← getEnv
  if !compiler.scalarizeLoops.get opts then return none
  if decl.params.isEmpty || decl.resultOwn == .unique || decl.name == `main then return none
  if !decl.type.isObj || isBoxedName decl.name || Uniqueness.compiler.unique.debug.get opts ||
      Uniqueness.isFailedDecl env decl.name then
    return none
  let .code code := decl.value | return none
  -- Ensure no non-tail calls or `pap`s to `decl.name` (so self-tail-calls lower cleanly to `goto _start;`).
  if hasBadSelfCall decl.name decl.params.size code then return none
  let (defs, uses) := scanDefsAndUses code ({}, {})
  let (freshRets, tailForwards, okRets) := collectReturns decl.name decl.params.size prevPlans code (#[], #[], true)
  if !okRets || (freshRets.isEmpty && tailForwards.isEmpty) then return none
  -- Infer and intersect `LoopAccShape` across all fresh returns and tail-forwarded callees.
  let mut shape? : Option LoopAccShape := none
  for (_, callee) in tailForwards do
    let some cp := prevPlans[callee]? | return none
    match shape? with
    | none => shape? := some cp.shape
    | some prev => if prev != cp.shape then return none
  for r in freshRets do
    let sh := inferShape env defs r
    match shape? with
    | none => shape? := some sh
    | some prev =>
      let some merged := mergeShapes prev sh | return none
      shape? := some merged
  let some shape := shape? | return none
  -- Must be a non-trivial `.objCtor` product/struct within leaf/word bounds.
  unless shape matches .objCtor .. do return none
  let leaves := shape.flatten
  if leaves.size < 2 || leaves.size > maxLoopAccLeaves || shape.stackWords > maxStackCtorWords then
    return none
  -- Re-check all tail-forwarded callees have the exact final `shape`.
  let mut tfMap : Std.HashMap FVarId Name := {}
  for (callId, callee) in tailForwards do
    let some cp := prevPlans[callee]? | return none
    if cp.shape != shape then return none
    tfMap := tfMap.insert callId callee
  -- Match every fresh return against `shape`, collecting elided ctor nodes and candidate boxes.
  let mut elidedNodes : Std.HashMap FVarId (Array Nat) := {}
  let mut candBoxes : Std.HashMap FVarId (FVarId × Expr) := {}
  let mut claimedCtors : FVarIdSet := {}
  for r in freshRets do
    let some (nodes, boxes) :=
      matchFreshRet shape defs uses claimedCtors #[] r ({}, {})
      | return none
    for (v, π) in nodes do
      claimedCtors := claimedCtors.insert v
      elidedNodes := elidedNodes.insert v π
    for (v, val, ty) in boxes do
      candBoxes := candBoxes.insert v (val, ty)
  -- Verify every candidate elided box is ONLY used as a field argument of an elided ctor node.
  let mut badBoxes : FVarIdSet := {}
  for (bx, _) in candBoxes do
    if boxEscapesOutsideElidedCtors bx elidedNodes code then
      badBoxes := badBoxes.insert bx
  if !badBoxes.isEmpty then
    -- Fail closed if any candidate box escapes (rare; avoids partial shape mismatch).
    return none
  let mut elidedBoxes : Std.HashMap FVarId FVarId := {}
  for (bx, (val, _)) in candBoxes do
    elidedBoxes := elidedBoxes.insert bx val
  return some {
    shape
    leaves
    elidedNodes
    elidedBoxes
    tailForwardCalls := tfMap
    readOnlyBorrowParams := collectRoBorrowParams decl
  }
where
  hasBadSelfCall (selfName : Name) (arity : Nat) (c : Code .impure) : Bool :=
    match c with
    | .let ld k =>
      match ld.value with
      | .fap fn args =>
        if fn == selfName then
          match k with
          | .return r => !(r == ld.fvarId && args.size == arity)
          | _ => true
        else
          hasBadSelfCall selfName arity k
      | .pap fn _ => fn == selfName || hasBadSelfCall selfName arity k
      | _ => hasBadSelfCall selfName arity k
    | .jp jd k => hasBadSelfCall selfName arity jd.value || hasBadSelfCall selfName arity k
    | .cases cs => cs.alts.any fun alt => hasBadSelfCall selfName arity alt.getCode
    | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) .. | .setTag (k := k) ..
    | .inc (k := k) .. | .dec (k := k) .. | .del (k := k) .. => hasBadSelfCall selfName arity k
    | .return .. | .jmp .. | .unreach .. => false

  bumpUse (m : Std.HashMap FVarId Nat) (x : FVarId) : Std.HashMap FVarId Nat :=
    m.insert x (m.getD x 0 + 1)

  bumpArgUse (m : Std.HashMap FVarId Nat) (a : Arg .impure) : Std.HashMap FVarId Nat :=
    match a with | .fvar x => bumpUse m x | .erased => m

  scanDefsAndUses (c : Code .impure)
      (st : Std.HashMap FVarId (LetValue .impure) × Std.HashMap FVarId Nat) :
      Std.HashMap FVarId (LetValue .impure) × Std.HashMap FVarId Nat :=
    match c with
    | .let ld k =>
      let defs := st.1.insert ld.fvarId ld.value
      let uses := match ld.value with
        | .oproj _ y | .uproj _ y | .sproj _ _ y | .reset _ y | .isShared y | .box _ y | .unbox y =>
          bumpUse st.2 y
        | .ctor _ args | .fap _ args | .pap _ args => args.foldl bumpArgUse st.2
        | .fvar f args | .reuse f _ _ args => args.foldl bumpArgUse (bumpUse st.2 f)
        | .lit _ | .erased => st.2
      scanDefsAndUses k (defs, uses)
    | .jp jd k => scanDefsAndUses k (scanDefsAndUses jd.value st)
    | .jmp _ args => (st.1, args.foldl bumpArgUse st.2)
    | .cases cs =>
      let uses := bumpUse st.2 cs.discr
      cs.alts.foldl (init := (st.1, uses)) fun acc alt => scanDefsAndUses alt.getCode acc
    | .oset x _ y k => scanDefsAndUses k (st.1, bumpArgUse (bumpUse st.2 x) y)
    | .uset _ _ y k | .sset _ _ _ y _ k => scanDefsAndUses k (st.1, bumpUse st.2 y)
    | .setTag x _ k | .inc x _ _ _ k | .dec x _ _ _ _ k | .del x k =>
      scanDefsAndUses k (st.1, bumpUse st.2 x)
    | .return x => (st.1, bumpUse st.2 x)
    | .unreach _ => st

  collectReturns (selfName : Name) (arity : Nat) (prevPlans : Std.HashMap Name ReturnSroaPlan)
      (c : Code .impure) (st : Array FVarId × Array (FVarId × Name) × Bool) :
      Array FVarId × Array (FVarId × Name) × Bool :=
    if !st.2.2 then st else
    match c with
    | .let ld (.return r) =>
      if r == ld.fvarId then
        match ld.value with
        | .fap fn args =>
          if fn == selfName && args.size == arity then
            st -- self-tail-call
          else if prevPlans.contains fn then
            (st.1, st.2.1.push (ld.fvarId, fn), true)
          else
            (st.1, st.2.1, false)
        | .ctor .. => (st.1.push r, st.2.1, true)
        | _ => (st.1, st.2.1, false)
      else
        (st.1.push r, st.2.1, true)
    | .let _ k => collectReturns selfName arity prevPlans k st
    | .jp jd k =>
      let st1 := collectReturns selfName arity prevPlans jd.value st
      collectReturns selfName arity prevPlans k st1
    | .cases cs =>
      cs.alts.foldl (init := st) fun acc alt => collectReturns selfName arity prevPlans alt.getCode acc
    | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) .. | .setTag (k := k) ..
    | .inc (k := k) .. | .dec (k := k) .. | .del (k := k) .. =>
      collectReturns selfName arity prevPlans k st
    | .return r => (st.1.push r, st.2.1, true)
    | .jmp .. | .unreach .. => st

  inferShape (env : Environment) (defs : Std.HashMap FVarId (LetValue .impure)) (v : FVarId) :
      LoopAccShape :=
    match defs[v]? with
    | some (.ctor ci args) =>
      if isSingleCtorInductive env ci && ci.usize == 0 && ci.ssize == 0 && ci.cidx == 0 &&
          ci.size > 0 && ci.size <= 8 && args.size == ci.size then
        let fields := args.map fun a =>
          match a with
          | .fvar ch => inferShape env defs ch
          | .erased => .obj
        .objCtor ci fields
      else
        .obj
    | some (.box ty _) =>
      if isSupportedBoxedScalarTy ty then .boxedScalar ty else .obj
    | _ => .obj

  mergeShapes (a b : LoopAccShape) : Option LoopAccShape :=
    match a, b with
    | .objCtor ci1 fs1, .objCtor ci2 fs2 =>
      if ci1 == ci2 && fs1.size == fs2.size then Id.run do
        let mut out := Array.emptyWithCapacity fs1.size
        for h : i in 0...fs1.size do
          match mergeShapes fs1[i] fs2[i]! with
          | some m => out := out.push m
          | none => return none
        return some (.objCtor ci1 out)
      else
        none
    | .boxedScalar t1, .boxedScalar t2 =>
      if t1 == t2 then some (.boxedScalar t1) else some .obj
    | .boxedScalar _, .obj | .obj, .boxedScalar _ | .obj, .obj => some .obj
    | _, _ => none

  matchFreshRet (shape : LoopAccShape) (defs : Std.HashMap FVarId (LetValue .impure))
      (uses : Std.HashMap FVarId Nat) (claimedCtors : FVarIdSet) (path : Array Nat) (v : FVarId)
      (acc : Std.HashMap FVarId (Array Nat) × Array (FVarId × FVarId × Expr)) :
      Option (Std.HashMap FVarId (Array Nat) × Array (FVarId × FVarId × Expr)) := do
    let sub ← shape.subShape? path
    match sub with
    | .boxedScalar ty =>
      match defs[v]? with
      | some (.box bty val) =>
        if bty == ty then some (acc.1, acc.2.push (v, val, ty)) else none
      | _ => none
    | .objCtor info fields =>
      if claimedCtors.contains v || acc.1.contains v then none
      if uses.getD v 0 != 1 then none
      match defs[v]? with
      | some (.ctor ci args) =>
        if ci == info && args.size == fields.size then
          let mut cur := (acc.1.insert v path, acc.2)
          for h : i in 0...args.size do
            match fields[i]! with
            | .obj => pure ()
            | _ =>
              match args[i] with
              | .fvar ch =>
                let next ← matchFreshRet shape defs uses claimedCtors (path.push i) ch cur
                cur := next
              | .erased => none
          some cur
        else none
      | _ => none
    | .obj => some acc
    | .scalarCtor _ => none

  boxEscapesOutsideElidedCtors (bx : FVarId) (elidedNodes : Std.HashMap FVarId (Array Nat))
      (c : Code .impure) : Bool :=
    match c with
    | .let ld k =>
      let bad := match ld.value with
        | .ctor _ args =>
          if elidedNodes.contains ld.fvarId then false
          else args.any (· == .fvar bx)
        | .oproj _ y | .uproj _ y | .sproj _ _ y | .reset _ y | .isShared y | .box _ y | .unbox y =>
          y == bx
        | .fap _ args | .pap _ args => args.any (· == .fvar bx)
        | .fvar f args | .reuse f _ _ args => f == bx || args.any (· == .fvar bx)
        | .lit _ | .erased => false
      bad || boxEscapesOutsideElidedCtors bx elidedNodes k
    | .jp jd k =>
      boxEscapesOutsideElidedCtors bx elidedNodes jd.value ||
      boxEscapesOutsideElidedCtors bx elidedNodes k
    | .cases cs =>
      cs.discr == bx || cs.alts.any fun alt => boxEscapesOutsideElidedCtors bx elidedNodes alt.getCode
    | .jmp _ args => args.any (· == .fvar bx)
    | .oset x _ y k => x == bx || y == .fvar bx || boxEscapesOutsideElidedCtors bx elidedNodes k
    | .uset x _ y k | .sset x _ _ y _ k => x == bx || y == bx || boxEscapesOutsideElidedCtors bx elidedNodes k
    | .setTag x _ k | .inc x _ _ _ k | .dec x _ _ _ _ k | .del x k =>
      x == bx || boxEscapesOutsideElidedCtors bx elidedNodes k
    | .return r => r == bx
    | .unreach _ => false

/-- Analyze a caller declaration `decl` for calls to same-module `ReturnSroaPlan` `___ret_sroa`
    helpers whose result never escapes (only `oproj`, `unbox`, `dec`). -/
partial def analyzeCallerReturnSroaCalls (localRetPlans : Std.HashMap Name ReturnSroaPlan)
    (skipCallIds : FVarIdSet) (decl : Decl .impure) : CompilerM (Array CallerReturnSroaCall) := do
  if localRetPlans.isEmpty || isBoxedName decl.name then return #[]
  let .code code := decl.value | return #[]
  let mut out : Array CallerReturnSroaCall := #[]
  let calls := collectCalls code #[]
  for (callId, calleeName) in calls do
    if skipCallIds.contains callId then continue
    let some plan := localRetPlans[calleeName]? | continue
    let some resPaths := verifyNonEscapingResult plan.shape callId code | continue
    out := out.push { callLetId := callId, calleeName, plan, resPaths }
  return out
where
  collectCalls (c : Code .impure) (acc : Array (FVarId × Name)) : Array (FVarId × Name) :=
    match c with
    | .let ld k =>
      let acc := match ld.value with
        | .fap fn _ =>
          if fn != decl.name && localRetPlans.contains fn then acc.push (ld.fvarId, fn) else acc
        | _ => acc
      collectCalls k acc
    | .jp jd k => collectCalls k (collectCalls jd.value acc)
    | .cases cs => cs.alts.foldl (init := acc) fun a alt => collectCalls alt.getCode a
    | .oset (k := k) .. | .uset (k := k) .. | .sset (k := k) .. | .setTag (k := k) ..
    | .inc (k := k) .. | .dec (k := k) .. | .del (k := k) .. => collectCalls k acc
    | .return .. | .jmp .. | .unreach .. => acc

  isVirt (shape : LoopAccShape) (m : Std.HashMap FVarId (Array Nat)) (x : FVarId) : Bool :=
    match m[x]? with
    | some π => !(shape.subShape? π matches some .obj)
    | none => false

  argNoVirt (shape : LoopAccShape) (m : Std.HashMap FVarId (Array Nat)) (a : Arg .impure) : Bool :=
    match a with | .fvar x => !isVirt shape m x | .erased => true

  checkRes (resId : FVarId) (shape : LoopAccShape) (c : Code .impure)
      (m : Std.HashMap FVarId (Array Nat)) : Bool × Std.HashMap FVarId (Array Nat) :=
    match c with
    | .let ld k =>
      if ld.fvarId == resId then
        checkRes resId shape k m
      else
        let (ok, m') := match ld.value with
          | .oproj i x =>
            match m[x]? with
            | some π =>
              match shape.subShape? π with
              | some (.objCtor info _) =>
                if i < info.size then
                  let childPath := π.push i
                  let m' := match shape.subShape? childPath with
                    | some .obj => m
                    | _ => m.insert ld.fvarId childPath
                  (true, m')
                else (false, m)
              | some .obj => (true, m)
              | _ => (false, m)
            | none => (true, m)
          | .sproj _ _ x | .uproj _ x =>
            match m[x]? with
            | some π =>
              match shape.subShape? π with
              | some (.scalarCtor _) | some .obj => (true, m)
              | _ => (false, m)
            | none => (true, m)
          | .unbox x =>
            match m[x]? with
            | some π =>
              match shape.subShape? π with
              | some (.boxedScalar ty) => (ld.type == ty, m)
              | some .obj => (true, m)
              | _ => (false, m)
            | none => (true, m)
          | .reset _ x | .isShared x | .box _ x => (!isVirt shape m x, m)
          | .ctor _ args | .fap _ args | .pap _ args => (args.all (argNoVirt shape m), m)
          | .fvar f args | .reuse f _ _ args => (!isVirt shape m f && args.all (argNoVirt shape m), m)
          | .lit _ | .erased => (true, m)
        if !ok then (false, m') else checkRes resId shape k m'
    | .jp jd k =>
      let (okK, m1) := checkRes resId shape k m
      if !okK then (false, m1) else checkRes resId shape jd.value m1
    | .jmp _ args => (args.all (argNoVirt shape m), m)
    | .cases cs =>
      if isVirt shape m cs.discr then (false, m)
      else cs.alts.foldl (init := (true, m)) fun (okAcc, mAcc) alt =>
        if !okAcc then (false, mAcc) else checkRes resId shape alt.getCode mAcc
    | .oset x _ y k =>
      if isVirt shape m x || !argNoVirt shape m y then (false, m) else checkRes resId shape k m
    | .uset x _ y k | .sset x _ _ y _ k =>
      if isVirt shape m x || isVirt shape m y then (false, m) else checkRes resId shape k m
    | .setTag x _ k | .del x k =>
      if isVirt shape m x then (false, m) else checkRes resId shape k m
    | .inc x n _ _ k =>
      if isVirt shape m x && n != 1 then (false, m) else checkRes resId shape k m
    | .dec x n _ _ _ k =>
      if isVirt shape m x && n != 1 then (false, m) else checkRes resId shape k m
    | .return r => (!isVirt shape m r, m)
    | .unreach _ => (true, m)

  verifyNonEscapingResult (shape : LoopAccShape) (callId : FVarId) (code : Code .impure) :
      Option (Std.HashMap FVarId (Array Nat)) :=
    let initMap := ({} : Std.HashMap FVarId (Array Nat)).insert callId #[]
    let (ok, m) := checkRes callId shape code initMap
    if ok then some m else none

end StackAlloc

def stackAlloc : Pass where
  phase := .impure
  name := `stackAlloc
  run := fun decls => do
    let sccNames := decls.foldl (init := ({} : NameSet)) fun acc d => acc.insert d.name
    let isRecScc := StackAlloc.hasSccCallCycle decls
    decls.mapM (StackAlloc.runOnDecl sccNames isRecScc)

builtin_initialize
  registerTraceClass `Compiler.stackAlloc (inherited := true)

end Lean.Compiler.LCNF
