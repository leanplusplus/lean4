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
partial def checkCandidateLifecycle (x : FVarId) (code : Code .impure) : Bool :=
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

  codeUsesVarFree (c : Code .impure) : Bool :=
    match c with
    | .let ld k =>
      letValueMentions ld.value || (ld.fvarId != x && codeUsesVarFree k)
    | .jp jpDecl k =>
      let shadowed := jpDecl.params.any (·.fvarId == x)
      (!shadowed && codeUsesVarFree jpDecl.value) || codeUsesVarFree k
    | .jmp _ args =>
      args.any fun | .fvar y => y == x | .erased => false
    | .cases cs =>
      cs.discr == x || cs.alts.any fun alt => codeUsesVarFree alt.getCode
    | .return retVar => retVar == x
    | .unreach _ => false
    | .oset target _ y k =>
      target == x || (match y with | .fvar z => z == x | .erased => false) || codeUsesVarFree k
    | .uset target _ y k | .sset target _ _ y _ k =>
      target == x || y == x || codeUsesVarFree k
    | .setTag target _ k | .inc target _ _ _ k | .dec target _ _ _ _ k | .del target k =>
      target == x || codeUsesVarFree k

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
        let entryLive := codeUsesVarFree jpDecl.value
        if isLoop && entryLive then
          false
        else
          let jpLiveBody := if isLoop then jpLive.insert jpDecl.fvarId entryLive else jpLive
          go jpLiveBody entryLive jpDecl.value &&
          go (jpLive.insert jpDecl.fvarId entryLive) live k
    | .jmp j args =>
      !args.any (fun | .fvar y => y == x | .erased => false) &&
      match jpLive[j]? with
      | some expected => live == expected
      | none => false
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
  let pruned ← pruneEscaping sccNames code candidateMap
  let mut promoted : Std.HashMap FVarId CtorInfo := {}
  let mut usedWords : Nat := 0
  for (x, info) in orderedCandidates do
    if pruned.contains x && checkCandidateLifecycle x code then
      let w := ctorStackWords info
      if usedWords + w <= maxStackFrameWords then
        promoted := promoted.insert x info
        usedWords := usedWords + w
      else
        break
  return promoted
where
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

  pruneEscaping (sccNames : NameSet) (c : Code .impure)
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
      pruneEscaping sccNames k cands
    | .jp jpDecl k =>
      let cands ← pruneEscaping sccNames jpDecl.value cands
      pruneEscaping sccNames k cands
    | .jmp _ args =>
      return eraseArgs cands args
    | .cases cs =>
      cs.alts.foldlM (init := cands) fun acc alt =>
        pruneEscaping sccNames alt.getCode acc
    | .return x =>
      return cands.erase x
    | .unreach _ =>
      return cands
    | .oset _ _ y k =>
      pruneEscaping sccNames k (eraseArg cands y)
    | .uset _ _ y k | .sset _ _ _ y _ k =>
      pruneEscaping sccNames k (cands.erase y)
    | .setTag _ _ k | .del _ k =>
      pruneEscaping sccNames k cands
    | .inc x _ _ _ k =>
      pruneEscaping sccNames k (cands.erase x)
    | .dec x n _ _ _ k =>
      let cands := if n == 1 then cands else cands.erase x
      pruneEscaping sccNames k cands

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
