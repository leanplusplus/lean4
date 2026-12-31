# Uniqueness annotations: a design sketch with a working checker

Status: experiment on a fork. Not proposed for merging as it is. The branch is `uniqueness-v2`.

This note describes one concrete design for the "uniqueness annotations" item of the compiler
roadmap, built far enough to run on the standard library, and what it says about the four items
next to it (performance, stack-allocated objects, recursive join points, array programs).

It replaces an earlier prototype that checked uniqueness *after* reference counting was inserted.
That prototype is kept as a test oracle (section 9). Its lessons are in section 10.

## 1. What the annotation means

`@* T` in a signature says: the value has exactly one reference when it crosses that boundary.

```lean
def Buf.put (b : @* ByteArray) (x : UInt8) : @* ByteArray := b.push x
```

- On a parameter it is an obligation of the caller.
- On a result it is an obligation of the function.
- On a structure field it says the field is unique whenever the structure is.
- On a type argument (`Array (@* Row)`, `Option (@* Buf)`) it says the same of what the container
  holds.

A mark on a part implies the mark on what holds it: `Except E (@* Buf)` in a result reads as
`@* Except E (@* Buf)`. A unique part of a shared holder would mean nothing.

`@*? T` is the conditional form: "unique if the caller's argument was". A function with `@*?`
parameters promises its `@*?` results only to callers that pass unique values to all of them. It
is what in-place library operations need, because they must keep accepting shared values:

```lean
def Array.push (xs : @*? Array α) (v : α) : @*? Array α
```

It is the static counterpart of `Array.propagateMark`.

A mark may be written inside a type definition, and a contract is read through definitions:

```lean
abbrev Buf := @* ByteArray
abbrev BufM := StateM Buf
def pushB (x : UInt8) : BufM Unit := modify (·.push x)
```

`pushB` is compiled as a function of two parameters returning a pair, and that is the contract it
gets: the state is a `@*` parameter and a `@*` part of the result. One mark on the state type
gives every function in the monad a checked contract. Only a type that mentions a mark, itself
or through the definitions it names, is opened this way. The body of the definition has to be
visible where the type is used.

`claim% "name" e` asserts that `e` is unique without proof. It is the only unchecked escape, and
it stays visible at run time (section 6).

Nothing is inferred across a declaration the user wrote. An unannotated function's result is not
known unique, and a body that needs a parameter unique must say so. The only inferred fact that
crosses declarations is one bit per parameter (section 4).

That includes the elaborator. A mark is part of a declaration's signature only where the
declaration writes it:

```lean
def f (b : @* ByteArray) := put b 1      -- contract: (@* ByteArray) → ByteArray
def g (b) := put b 1                     -- no contract, and its body is rejected
```

### Where the marks are kept

Not in the type. When a definition is added to the environment, its signature as written goes
into a table beside it (`uniqueSigExt`), and the type the environment holds has no mark. Only the
uniqueness check reads the table. Type checking, unification, tactics and `#check` see the plain
type, so `put b 1 = put b 1` is an equation at `ByteArray`, and a theorem about an annotated
function does not mention the annotation.

The first version of this design kept a mark as metadata in the type, as `@&` is kept. That is
not free, and the cost is not where one looks for it. A marked function used as a value is no
longer syntactically equal to the same function unmarked; the elaborator then takes a different
path through unification and draws a different number of fresh names; and the order in which the
compiler emits join points and reference-count decrements depends on those names. With marks on
the array primitives, 28 library modules that write no annotation compiled to C that differed
from the baseline in the order of their variables, and marks appeared in the statements of
library theorems about `push`, `set` and `replicate`. Removing the mark at each place where an
inferred type is made (an application, a partial application, an expected type, an argument)
reduced both and ended neither. Keeping the mark out of the type ends both: section 11 compares the C.

Within the declaration being elaborated the binders still carry their marks, so the type inferred
for an application or a partial application drops them, and a header erases the marks in whatever
was still a metavariable when it had been elaborated. A mark inside a type argument that a
signature writes, as in `StateM (@* σ) α`, is part of the recorded signature. A mark on a
structure field stays in the type of the constructor, and that type is recorded as well, so
that every declaration with a mark is found in the one table.

`implemented_by` asks that both functions have the same recorded signature, so that the code
which runs was judged against the contract its callers rely on.

## 2. Where the check runs

At the end of the mono phase, after `saveMono` and before `extractClosed` and `toImpure`.

At that point the code is still typed and pure: `let`, `cases`, join points, `return`. Structure
projections have become `cases` (`structProjCases`). Lambdas have been lifted. Loops exist as
specialised helper declarations. Everything that merges or moves pure values (`cse`, `simp`,
`floatLetIn`) has already run, so the check sees their result. Nothing after it duplicates a
value except `extractClosed`, which the check controls (section 5).

No reference-count instruction exists yet. The check does not read them. It relies on three
properties of the passes that follow, each read from `ExplicitRC.lean` and `InferBorrow.lean` and
each tested by running programs (section 9):

1. A value is released at the first point where it is dead. In particular, the holder of a field
   is released before any later use of that field if the holder itself is not used again.
2. An argument passed to a parameter the callee owns is not incremented when the argument is dead
   after the call.
3. A parameter the check takes to be released at its last use is owned. The compiler does not
   arrive at that by itself: it borrows a parameter that is only read from, also when a part read
   out of it is then consumed. The check says which parameters these are (section 5, "Owned").

Contracts are read from the signatures recorded beside the declarations (section 1, "Where the
marks are kept"). What the check concludes is written onto the code it read: `Param.own` and
`LetDecl.own` are set to `.unique` on the bindings it took to hold the only reference where they
are bound, to `.uniqueAtUse` on those it found unique only where they are used, and `resultOwn`
is set on a declaration whose result is `@*`. The passes after it read `.unique` (section 5). The
second check, which runs after reference counting, reads both.

### Which code is checked

Declarations are compiled in batches (a declaration or a mutual block, with the helpers made for
it). A batch is checked only if something in it *asks* for a unique value:

- a declaration of the batch has a mark in its own type;
- its code calls a function with `@*` in a parameter type, or holds a contract marker
  (section 5) or a `claim%`;
- its code calls a declaration recorded as asking. Every declaration whose compiled code asks
  is recorded, so the property follows calls and survives inlining across modules.

A function whose only marks are `@*` results or `@*?` does not make its callers ask: a promise
is not a demand. So annotating allocators and in-place operations in the library does not turn
every array program into checked code.

The question is put for every call in the source of every batch, so it has to be cheap. The
imported declarations that ask are collected into one set when the imports are loaded
(`importedAskExt`): those recorded as asking, and those whose recorded signature asks. For a
module without annotations the test is then one pass over each definition for a name in that
set.

A batch that asks for nothing is compiled exactly as it is without this feature, pass for pass,
down to the numbering of its variables. Section 11 compares the C produced for the standard
library.

For a checked batch the driver changes in one way. The per-group passes of the mono phase stop
before `extractClosed` for every group, the check runs over the whole batch, and then each group
continues. The check needs a declaration together with its helpers before constants are hoisted
out of any of them.

### Functions that are always inlined

A function that is `@[inline]`, `@[specialize]` or has an instance parameter is expanded where
it is used, and judged there. Its contract markers travel with its body and are checked where the
body ends up.

A contract written on such a function is also held against the code the compiler keeps for it,
where that code can be judged before any use. The kept code is not specialised, so a `map` or a
loop in it is a call of an unknown function. It is judged when the function is `@[inline]`, takes
no function and no instance, and calls nothing that is itself expanded where it is used. Then its
verdict is the one the same function would get without the attribute. Otherwise a wrong contract
shows only at the uses, and one that is never used is not reported.

An `@[export]` function is called by code that Lean did not compile, so its kept code is judged
like any function's, whatever its attributes.

Not every call of such a function is expanded. A recursive `@[inline]` function never is, and a
function with an instance parameter is not where the instance is itself a parameter. Wherever a
call of one stays a call, its saved body is followed like that of a helper, if its code asks for
a unique value. The part of such a function that is left when unused parameters are dropped
(`f._redArg`) is treated as the function is. If the body cannot be seen, a marked function is
taken at what it asks for and nothing it promises is relied on, and an unmarked one that asks for
a unique value inside is an error.

Nothing else is expanded on the way to the check. In a batch that asks for a unique value, the
compiler does not inline a declaration of the environment because it is small, and the settings
that steer inlining and specialisation (`compiler.small`, `compiler.maxRecInline`,
`compiler.maxRecInlineIfReduce`, `compiler.maxRecSpecialize`) are at their defaults. So an
unannotated function is opaque to its callers whatever its size, and no option of the optimiser
changes a verdict. One library constant mattered here: the placeholder that `Array.map` stores in
a slot while it works on the element. A constant whose saved code is a scalar is read as a scalar
whether or not it was expanded.

### Where an error is reported

LCNF has no source positions. The elaborator therefore records, for each declaration, where its
source names a function that has a contract (`uniqueCallSiteExt`, filled in `addTermInfo`; nothing
is recorded for other functions). An error about a call is reported at the place where the
declaration names the function called. Three limits:

- If the declaration names it more than once, the first place is shown, and the message says so
  and names the variable that was passed if it is one the author wrote. The compiled code does not
  say which call is which.
- If the declaration does not name it (the call came in with an inlined function), the error is
  at the declaration.
- If the function is named once and also reached through an inlined function, the place shown is
  the one that is written, which may be the wrong one of the two.

An error about the declaration's own result is at the declaration.

Under `compiler.postponeCompile` the check runs in `leanir`, and the message goes to its standard
error with no position at all. A design that wants editor diagnostics under separate compilation
has to decide the verdict before LCNF, or carry positions into it.

## 3. The rules: counting holders

The check runs the reference-counting discipline abstractly, on typed code.

Every tracked value has a *token*. A value is unique at a program point when its token is held in
exactly one place among the variables that are still live, and has not escaped.

A variable's state is a small tree that follows its type: one node for the value, one child for
each type argument (`Array α` has one, `Prod α β` has two), and one child for each field declared
`@*`. Other fields are not tracked: reading one gives a shared value. A child stands for
*everything* the container holds at that position, so "the rows of this array are unique" is one
token held once.

- **Fresh values.** A constructor application gets a new token. So does the result of a call
  whose declared result is `@*`.
- **Unknown values.** Parameters without `@*`, results of unannotated calls, string literals and
  constants are shared.
- **Storing.** `C a b` puts the trees of `a` and `b` under the new node. If `a` is still used
  afterwards, its tokens now have two holders. Nothing is recorded: holders are counted when a
  question is asked.
- **Matching.** `cases x | C a b` gives `a` and `b` the children of `x`. They hold the same
  tokens as `x` does. If `x` is dead in the branch, the fields are the only holders.
- **Dropping.** A dead variable holds nothing. No rule is needed.
- **Lending.** Passing a value to a parameter that keeps nothing (section 4) changes nothing.
- **Giving away.** Passing a value to any other unannotated parameter, capturing it in a closure,
  or storing it in an untracked field makes its tokens escape for good.
- **Demands.** Passing to a `@*` parameter, returning from a `@*` result, and the marker of an
  inlined contract each require the declared positions to be unique at that point, with the
  variable dead afterwards. Failure is an error. A `@*?` parameter asks the same question and
  records the answer instead of failing.
- **Two things in one place.** When two values that already share a token are put at the same
  position of one container (the same row pushed twice), the token escapes.
- **Branches.** At a join point the states of the incoming jumps are merged: two positions that
  share a token in either branch share one afterwards. Join points do not recurse, so one pass
  suffices.

There are no paths, no depth bound, no per-constructor verdicts and no work budget. Trees are
bounded by the nesting of the types.

### Loops and other compiler-made code

Specialised loop bodies, lifted lambdas and `_redArg` wrappers have no declared type. When a
checked declaration calls one, its body (as saved by `saveMono`) is analysed in the caller's
state, with the parameters bound to the caller's trees. Nothing is stored about them.

The compiler reuses such helpers: an identical lambda or loop specialisation made for an earlier
declaration is called by a later one. Two consequences were found by testing. The helper's body
has to be read where it is called, since nothing in the caller's own code shows the demand inside
it (hence the record of declarations that ask, section 2). And saved code has its variables
renumbered from 1, so a body from another batch is given fresh variables before it is read next
to other code. Closed terms inside such a body were hoisted when its own batch was compiled, so
they are shared.

A helper's parameter is a variable like any other: it holds the value until its last use. That
describes the compiled code only if the parameter is owned. A borrowed parameter is held by the
caller until the call returns, however early its last use inside is.

- A value that moves into a helper of the same batch (nothing in the caller uses it after the
  call) makes that parameter owned (section 5).
- A helper compiled earlier is taken as its signature says. For a borrowed parameter the caller's
  variable counts as a holder for the whole body, and likewise for a parameter written `@&`.

A value passed for two parameters is then held by both for as long as both are in use, by the
ordinary count.

A helper that calls itself in tail position is treated as a loop: the parameter state is the
merge over the entry and every back edge, iterated until it stops changing. The merge only ever
coarsens a finite partition, so this terminates without fuel.

A helper may also call itself and use the result, as the specialised `qsortAux` does. Two more
things are then needed.

- *The argument.* A value that nothing else holds at the call moves into the callee, which sees
  it as the caller did. Any other argument has a holder the callee cannot see, and escapes.
- *The result.* Each round records what the helper returns: per position of the result, whether
  the value there is held by nothing else when the helper returns. A call to itself yields a
  value of that description on tokens of its own. In the first round nothing is known yet, and a
  path through such a call is taken not to return. Rounds repeat until neither the parameter
  state nor the description changes; the description only ever loses unique positions.

A loop can nest a value deeper at every turn, as `go (x, x)` does, or a loop that conses onto a
chain with a `@*` tail. So that the states it can reach are finitely many, a helper's parameters
and result may not nest tracked values deeper than their types say or than what the helper was
first entered with; what lies below counts as escaped. The limit for a type is one for the value,
plus the deepest of its type arguments, plus the deepest of its `@*` fields, with a type inside
itself counted once, as where a contract is read. No constant is involved.

### `for` with an early return

`for x in xs do if c then return d; d := d.put x` builds `(some d, d)` on the early exit: the
loop state and the returned value are the same object, held twice inside one pair. The caller
matches the pair and uses one component. Counting holders accepts this with no special rule: once
the pair and the other component are dead, one holder remains.

### Taking an element out of an array

`Array.modify`, `Array.mapM` and `Array.swapAt` are not opaque at the check. They are already
inlined to

```
let v   := Array.getInternal xs i      -- or uget
let xs' := Array.set xs i placeholder  -- or uset
```

The check recognises exactly this: a bounds-proved read and a store on the same array variable
with the *same index variable*, where `v` is the only other holder of the element token. After
it, `v` holds a token of its own. Two different index variables are never assumed to differ, and
the panicking reads (`get!`) never qualify, because out of range they return a shared default.
Nor does an element a part of which is held elsewhere: the compiler merges an earlier read of
the same slot with this one, so a `@*` field matched out of the earlier read, and still used
after the store, is a field of `v`. Every tracked part of `v` must have the holders `v` has.

A plain `xs[i]` that is kept leaves the rows of `xs` with two holders, so they are no longer
unique. That is the cost of not telling slots apart.

## 4. The one inferred bit

For every parameter of every compiled function: *the function keeps no reference to this argument
or to any tracked part of it*. It is false if the parameter, or anything matched out of it at a
tracked position, is returned, stored, captured, jumped with, or passed on to a parameter that
does not have the bit.

It is stored next to the borrow flag and exported the same way. It is what makes a read such as
`buf.size` leave `buf` unique whether or not the parameter ended up borrowed.

It is also the escape fact a stack-allocation design needs for the top-level object (section 8).

Declared `@&` parameters of `extern` functions are taken to have the bit where the result is a
scalar, and for a primitive marked `@[unique_prim]` (section 7) always. No bit is stored for a
function without code. Reads that return a part of their argument (`Array.getInternal`, `uget`,
`get!Internal`) say so in their contract: the result is another holder of the element position.

## 5. What the compiler does so that the annotation holds

- **Not merged.** In a batch that asks for a unique value, `cse` and the `toLCNF` cache do not
  merge two calls of a function whose result is `@*`, which the array allocators are.
  Otherwise `let a := mkEmpty n; let b := mkEmpty n` is one array. Elsewhere merging is as before.
- **Not reordered.** `floatLetIn` does not move a read of a value that can hold a reference past
  a contract marker. Two cases were found by the random programs. With the marker of an inlined
  function in the way, the slot overwrite of `Array.map` was pushed below the use of the element,
  so the element had two holders at the marker. And the last read of an array (`xs.size`) was
  pushed below a marker, which kept the array, and with it a second reference to a row already
  read out of it, alive there. In both the contract held in source order and was broken by the
  move, and the marker fired at run time.
- **Not narrowed.** `reduceArity` leaves a declaration with marks in its type alone, so its
  parameters still line up with its contract.
- **Not hoisted, on demand.** The check records which `let`-bound values a successful demand
  relied on. `extractClosed` leaves those alone. Array literals that nobody needs unique stay
  constants, so code without annotations is compiled as before.
- **Two stamps.** A value a demand relied on may have been a second reference where it was
  bound: an element read out of an array that is still held, which is unique once the array is
  given up. Such a binding is stamped `uniqueAtUse`, and so is what is derived from it (a `@*`
  field matched out of it, a join point all of whose arguments are such). `unique` is kept for
  a binding that was the only reference where it was bound. `expandResetReuse` and the C
  emitter go by `unique` alone, so nothing is written in place on the strength of a
  `uniqueAtUse` stamp. The second check reads both as unique, as it did before the two were
  told apart: it takes the binding as the first check left it, and it needs the stamp on an
  element and on its `@*` fields to see that a field is still lent when the element is passed on.
- **The reference count is still tested before a write in place.** By default a write to an
  array or to a structure tests the reference count, whatever the check concluded. With
  `set_option compiler.unique.elideExclusive true` (default `false`) the test is dropped in a
  declaration where a stamp says the value is unique. With the option set, a wrong promise gives
  a wrong value instead of a copy: a wrong `@[extern]` or `@[export]` signature, or an error of
  the check. A false `claim%` on an array is copied where the claim is made; on a structure it
  stops the program. The option is read where the declaration is compiled, so `set_option … in`
  decides it for one declaration, and `compiler.unique.debug` overrides it. A module compiled
  with the option also drops the tests in the copies it compiles of imported code: the body of
  an `@[inline]` function and a specialisation of a `@[specialize]` one are compiled in the
  module that uses them, under its options, whatever the module that wrote them chose.
  - *Arrays.* With the option, `lean_array_push` and the other array primitives become their
    `_unique` variants. Without it they are the ordinary primitives, which test.
  - *Structures.* `expandResetReuse` expands an update of a stamped structure without the
    `isShared` branch and its second allocation path, with or without the option (not with
    `compiler.unique.debug`). The second check, after reference counting, does not accept that
    branch for a `@*` value, so the test is not written in the code it reads. Instead the
    expansion starts with a guard, `let exclusiveGuard.n := isShared x` with a result nothing
    reads, which every later pass takes for a read of the reference count. The C emitter
    turns it into `x = lean_ctor_ensure_exclusive(x);`: one load, one compare and a branch not
    taken when the promise holds, and a copy of the cell (`lean_ctor_copy_shared`) when another
    reference exists. For the interpreter the guard is a call of
    `Lean.Internal.ensureExclusiveCtor`, whose result the code after it uses in place of `x`.
    With the option there is no guard and the code is what it was. No guard is put in for a
    cell the function allocated itself and did not let escape, nor in constant-time code: the
    test is a branch `lean-bincheck` does not allow there, and the copy would be a second copy
    of a secret. Constant-time code is a function tagged `@[secret]` and the helpers the
    compiler makes from one (`f._redArg`, `f._lam_0`, `f._boxed`, a specialisation
    `g._at_.f.spec_0`), and nothing else: a function the user declares is judged by its own
    attribute, never by its name, so one declared as `f.helper` under a `@[secret]` `f`, or
    under `CT` or `SecretBuffer`, gets the test (`Secret.isSecretFnOrHelper`). A `@*` structure
    that reaches a `@[secret]` function through a wrong `@[extern]` or `@[export]` signature is
    therefore still written in place.
    The second check does not count the guard as a test: a guarded write demands a unique
    target exactly as an unguarded one does, so its verdicts are the same with and without the
    option. The guard is recognised by the name of its binder, so a pass placed after
    `expandResetReuse` that renamed binders or removed unread `isShared` lets would remove the
    test without an error; none of the builtin passes does, and
    `tests/compile/unique_struct_trust_points.lean` asserts the guard in the C of functions
    that also go through stack allocation, a self-calling loop and scalar replacement. The
    LLVM backend (`IR/EmitLLVM.lean`) has not been built or tested with the guard.
- **Contract markers.** At the first pass, a `@*` parameter is rebound through a marker and a
  `@*` result is returned through one. A marker is a demand, so a contract still binds after its
  function has been inlined into a caller. After the check, markers are removed. A result marker
  shared by several returns leaves behind a join point that only returns its argument; jumps to
  it are turned back into returns, so that a call in tail position before the annotation is in
  tail position after it. With this the specialised loops of an annotated `qsort` are the same C
  as those of the plain one.
- **Markers do not hide constructors.** A marker is an opaque call to every pass before the
  check, and an inlined function leaves its markers behind. Three things keep annotated code as
  fast as plain code (section 11, "Cost"):
  - A marker around a constructor application moves onto the fields that carry a mark, with the
    position added to its tag (`uniq:f/x#1`), and the constructor is rebuilt around them. The
    `cases` that follows sees the constructor again. The cell is new, so nothing is asked of it.
  - `elimDeadBranches` reads `dbgTraceIfShared tag x` as `x`, so a caller still learns which
    constructor a function with a `@*` result returns.
  - A marker and its tag do not count toward the size below which a join point is split by
    constructor (`isJpCases?`).

- **Not renumbered.** What the check reads off types (contracts, layouts) is computed with a
  name supply of its own. `explicitRc` orders the decrements it emits at a branch by an index
  that two variables can share (`withCtorAlt` gives the scrutinee the index the next variable
  gets), and then the order is that of a hash set keyed by their internal names. Taking fresh
  names for a telescope reordered lines in the C of 148 library modules.

- **Owned.** `inferBorrow` keeps owned every parameter the check took to be released at its last
  use (`Uniqueness/Owned.lean`): a parameter with a mark in the declaration being checked, and a
  helper's parameter that a tracked value moves into. Left to itself it borrows a parameter that
  is only read from. In

  ```lean
  def readAt (xs : @* Array (@* ByteArray)) (i : Nat) (h : i < xs.size) : @* ByteArray :=
    put xs[i] 7
  ```

  `xs` was borrowed, so the caller held the array for the whole call and `put` was handed an
  element with two references. The check had accepted it, counting `xs` as gone after the read.
  The debug build did not show it: a marker returns its argument, and that alone makes the
  parameter owned (section 6). A parameter written `@&` stays borrowed, and nothing is claimed of
  it or of its parts.

Not done: two *constructor* applications with equal arguments are still merged, so the merged
value has two holders and a demand on either fails. That is sound and loses precision. The check
could split such a value again when both uses demand it, since allocation is pure.

## 6. A run-time reading

With `set_option compiler.unique.debug true` the markers are kept (`dbgTraceIfShared`, so a
violated contract prints `shared RC uniq:<decl>/<binder>`). `claim%` keeps its marker in every
build: a claim is the one thing nothing checked, so it is tested when the program runs and a
false one prints `shared RC claim:<name>`.

This is how the design is tested: no accepted program may trip a marker.

A definition one of the checks rejects is given no code: it is marked `noncomputable`, so `#eval`
of it, or a definition that calls it, is an error. `set_option compiler.unique.keepRejected true`
(default `false`) is for the tests and the random programs, which run rejected definitions to
compare the verdict with what happens.

The debug build is not quite the code that ships. A marker is a call that returns its argument,
so it makes the parameter it sits on owned, and it stands in the optimiser's way. The first is
now true of the normal build as well (section 5, "Owned"). Because a difference of this kind hid
a hole, the random programs are also run as a normal build, with a `dbgTraceIfShared` written by
hand in the two prelude functions that write to an array (section 9).

`markLinear` is not applied automatically. Its mark stays on the object for good, and a value
that was `@*` for part of its life may later be shared legitimately (returned through an
unannotated result, stored in a table). Marking every `@*` binder would abort such programs under
`LEAN_ABORT_ON_NONLINEAR`. The two fit together by hand: `markLinear` on a value that is meant to
stay unique for its whole life, `@*` on the signatures it passes through.

## 7. Library contracts

The array, byte array and string primitives state their contracts in `Init`:

```lean
@[extern "lean_array_push", unique_prim]
def Array.push {α : Type u} (a : @*? Array α) (v : α) : @*? Array α

@[extern "lean_mk_empty_array_with_capacity", unique_prim]
def Array.emptyWithCapacity {α : Type u} (c : @& Nat) : @* Array α

@[extern "lean_array_fget", unique_prim]
def Array.getInternal {α : Type u} (a : @& Array α) (i : @& Nat) (h : i < a.size) : α
```

`@[unique_prim]` says that the signature is the whole contract and is taken on trust, as the code
of an `extern` is: an argument the primitive borrows it does not keep, and the values of its type
parameters in its result are the ones it was given, each in at most one place. That is what lets
`push` put `v` into the array, and `getInternal` return a part of it. 27 primitives carry it.
`Array.replicate` has `@*` on its result and no attribute, because it puts one value in many
places: read without trust, its elements are shared, which is right.

Two reads stay in a table inside the checker, `Array.get!Internal` and its borrowed twin: out of
range they return a default value held elsewhere, and no signature can say that yet. The names of
the reads and stores that make up "taking an element out" (section 3) are also still listed in
the checker.

A promise asks nothing of a caller. A function whose marks are only `@*` on its result or `@*?`
does not make the code that calls it checked code (section 2), so these annotations leave every
program that writes no annotation compiled as before (section 11).

`tests/compile/unique_prims.lean` uses each primitive on its in-range and its out-of-range path
(an index past the end, a `set!` that panics, an empty array, a copy with ranges outside both
arrays, growth past the capacity) in accepted functions, compiled as a normal build, with
consumers that report a shared value: none is reported.

Type variables of any other polymorphic function are instantiated without marks. A function such
as `fun x => (x, x)` is not parametric in uniqueness, and nothing here checks that one is.

## 8. The other four roadmap items

Numbers are in section 11.

- **Array programs.** The element idiom of section 3, the table of section 7, a unique state
  through a monad (section 1), and the two array benchmarks annotated. The primitives carry
  their contracts in `Init`.
- **Performance.** Code without annotations is compiled to the same C, at half a percent to one and
  a third percent more compile time (section 11). Annotated code runs at
  the speed of the plain code once markers stop hiding constructors (section 5); before that a
  monadic benchmark was 75% slower. Nothing is gained in speed by annotating: the gain is that
  an update in place cannot silently become a copy. The run-time uniqueness tests on arrays and
  structures proved unique are removed only with `compiler.unique.elideExclusive` (section 5);
  by default a wrong promise costs a copy.
- **Stack-allocated objects.** The bit of section 4 says which parameters keep nothing, which is
  what passing a stack-held value needs. With it, a count over the library of constructor
  allocations that never leave their function: 1.4%. Counted, not compiled.
- **Recursive join points.** The check already treats a helper that calls itself in tail
  position as a join point that jumps to itself (section 3). Counted over the library: 9,825
  such helpers, 8,996 of them with one caller and one call site. Not built; what building it
  would touch is listed in section 11.

## 9. How it is tested

Everything rests on one observable: `dbgTraceIfShared` prints `shared RC` when the value it is
given is not unique. With `compiler.unique.debug` on, every contract has such a marker. An
accepted program whose run prints it is a *hole*.

- `tests/elab/unique_check.lean`: each rule, accepted and rejected, with the run that shows the
  rejection was right.
- **The first prototype's suite** (`script/uniqueness/conformance`): 73 runs and about 250
  definitions with the first checker's verdict. Scored per run and not by message text: for every
  run in which a marker fires there must be a static error, either naming that marker or in a
  function the run reaches upstream of it.
- **Five random-program generators** (`script/uniqueness/fuzz*`, driven by
  `script/uniqueness/hunt`): arrays of rows under two index variables, structures and pairs, rows
  that are structures, closures and lending, and specialised functions that call themselves and
  use the result. Every file is compiled and run as three programs that differ in their
  attributes: as written, with every helper `@[inline]`, and with every function `@[noinline]`.
  The file as written is also compiled at `compiler.small` 0 and 50; a verdict that differs from
  the one at the default is a failure. The whole run is done twice: in the debug build, and as a
  normal build with hand-written markers (`HUNT_MARKERS=manual`). The generators compile with
  `compiler.unique.elideExclusive` by default, so that a write the check let through is not
  caught by a run-time test. `HUNT_ELIDE=0` compiles them with the default options instead,
  where the code the second check reads contains the exclusivity guards; both legs are to be
  run. `script/uniqueness/conformance` runs with the default options and takes `HUNT_ELIDE=1`.
- `tests/elab/unique_example.lean`: one program from a silent copy to a checked contract, as a
  reader would meet the feature.
- `tests/elab/unique_written.lean`: where marks are and are not, over the test file and over the
  whole library. `tests/elab/unique_boundaries.lean`: tasks, references, `unsafeCast`,
  `implemented_by`, `export`. `tests/elab/unique_positions.lean`: where an error is reported.
  `tests/compile/unique_prims.lean`: the primitives, compiled and run.
- **The standard library** is compiled by the fork's own compiler (stage 2), and its C output is
  compared with that of the unmodified compiler.
- **The proved checker of the first prototype** as a second opinion. It has a machine-checked
  soundness proof for a model of reference-counted code, and it reads the code after `explicitRc`,
  as a normal build produces it. It shares no code and no viewpoint with this check. It is run as
  a compiler pass from a package, over the test file and over generated programs (section 11).

## 10. What the first prototype taught

- Ten soundness holes, none found by the hand-written suite. Six were in rules that told array
  slots apart by index. This design has no such rule.
- Verdicts computed after reference counting depend on borrow inference, reset/reuse and
  constant hoisting. Roughly twenty suite examples had a verdict that was a property of the
  compiled code and not of the program.
- Inferred summaries had to be rich (paths into values, per constructor) and needed a depth bound
  and a work budget.
- Removing the run-time exclusivity checks for values proved unique is worth single-digit
  percent on loops written to show it. In this design that removal is opt-in
  (`compiler.unique.elideExclusive`, section 5): by default the tests stay.

## 11. Results

### The first prototype's suite

Of 73 runs, a contract marker fires in 57. All 57 have a static error: in 39 it names the marker
that fires, in 17 it is in a function upstream (for example `keepPart` passes an array it still
holds to `bumpAll`, and the marker that fires is the one inside `bumpAll`'s loop), and one is a
deliberately false `claim%`. No accepted run trips a marker.

Definitions, first checker against this one: 140 accepted by both, 84 rejected by both, 16
accepted before and rejected now, 18 the other way.

Accepted before, rejected now:

| definitions | why | with the signature written |
|---|---|---|
| `viaIdent`, `viaPlain` | the result of an unannotated function is not unique | accepted (`@*?`) |
| `mapPlain`, `runElements` | `mapPlain` has no contract | accepted |
| `usePlain`, `usePartition`, `useSplit`, `useNested` | a pair from an unannotated function | accepted |
| `deepStep` | unannotated state two constructors down | accepted (`@* CounterL` in the type) |
| `once`, `onceVia`, `passArg` | a closure called exactly once | still rejected: captured values escape |
| `runRecursive` | a list of unique arrays | still rejected: recursive types are not tracked |
| `runPrims` | not looked into; still rejected with the library compiled by this compiler | |
| `runPut` | its helper `put` is one line and has no contract; the first build of this design accepted it only because the compiler inlined a function that small (section 2) | not tried |

`script/uniqueness/conformance --annotate` rewrites the nine signatures involved. On the build
before size-based inlining was switched off for checked code, rejections of previously accepted
definitions fell from 15 to 5, and the quiet runs that are accepted rose from 7 to 11 of 16; it
was not run again. That is the measured price of inferring nothing across declarations: nine
signatures in a suite of about 250 definitions.

Rejected before, accepted now:

| definitions | why |
|---|---|
| `runLeak`, `runNeedsUnique`, `runStrippedBad`, `runStealShared`, `runTaggedSteal`, `runFromShared`, `runSwapFar`, `runByteSetFar`, `runCopyFar`, `runSameRows`, `runAddShared`, `runUnmarked`, `tableImported`, `deepHeld` | the first checker reported a broken contract at the caller; this one rejects the function whose contract is false, and a caller that only relies on contracts is fine. Each of these runs still has its error. |
| `literal`, `constOk` | an array literal that a contract relies on is no longer hoisted into a shared constant |
| `runSpare`, `twoFresh` | two identical allocations are no longer merged; the run that tripped a marker is quiet |

### Examples whose verdict came from compiled code

About twenty of the suite's examples were rejected or accepted by the first checker because of
something the compiler does and the source does not show. Each is decided here on purpose.

| what the compiler does | examples | now |
|---|---|---|
| merges two identical allocations into one value | `twoFresh`, `runSpare` | accepted: the compiler keeps them apart in code that asks (section 5), and the run is quiet |
| merges two reads of one field | `Counter.leak` | rejected: two holders in the source as well |
| hoists a literal or closed term into a shared constant | `literal`, `constOk` | accepted: a value a contract relies on is not hoisted |
| | `constant` (a definition with no parameters and a `@*` result) | rejected, with its own message: a constant is created once and shared |
| | `useFreshOrConst`, `useWhole` (a constant reached on one branch) | rejected |
| hoists a closure whose captures are constants | `tableHeld` | rejected: a function with a `@*` parameter is used as a value |
| | `tableImported` | the table is accepted; the function stored in it is rejected instead |
| returns a shared default after a panic | `bumpAtBang`, `firstRowBang` | rejected: the contracts of `swapAt!` and `xs[i]!` say so (section 7) |
| returns its argument untouched when out of range | `swapFar`, `byteSetFar`, `copyFar` | rejected: unique only if the argument was |
| copies into the shared empty array | `tailOf` (`ByteArray.extract`) | rejected |
| makes a `@*` parameter owned | `viaIdent` | rejected under rule 1; accepted once `ident` is annotated `@*?` |

### What a real program needed

The first prototype was used on a unikernel's decoder path. What that code needed, and where it
stands here:

| need | here |
|---|---|
| a structure with a `@* ByteArray` field, updated through `{ s with buf := … }` | accepted |
| a `for` loop with an early `return` over such a structure | accepted (`loopEarly`), also with the result in `Except String (@* W)` |
| results inside `Except`, `Option` and pairs, where the error branch is a shared constant | accepted: the mark is on the type argument, so only the constructor that holds the value is asked (`useExcept`, `checkedTwice`, `useOption`, `usePair`) |
| a unique state kept in a table next to a stored handler | `claim%`, tested at run time (`stepClaimed`); a false claim prints (`runFalseClaim`) |
| no shared constant as a starting buffer | `ByteArray.empty` and `extract` are rejected as `@*`; `emptyWithCapacity` is accepted |
| a program must not link the compiler at run time | nothing to do: the check is part of the compiler |
| forty branches in a row must not blow up | states merge at joins; a function of forty `unless … do` updates checks in well under a second |
| arrays of rows | the element idiom of section 3, the library contracts, and the generators |
| markers must be cheap | they exist only with `compiler.unique.debug` |

The decoder path itself (five files, 290 lines: fresh buffers, framing, the decoder, its
benchmark) was then compiled with this compiler. Three changes were needed:

- the import of the checker's package is gone;
- `u32be` built its four bytes on `ByteArray.empty`, a shared constant, so the first `push`
  copies: rejected, and fixed by starting from `ByteArray.emptyWithCapacity 4`;
- `Decoder.feed` returns a type whose field is declared `@*`, and the first checker inferred that
  the result was unique. Here it has to be declared: `: @* Fed`.

The benchmark's comment says its loop is a recursion because the first checker could not follow
a `for` loop that returns early. Written as that loop here,

```lean
for chunk in chunks do
  match decoder.feed chunk with
  | .fault _ => return 0
  | .frames next payloads => decoder := next; total := …
```

it is rejected at `decoder.feed`, and the compiled code shows why: `return 0` hands the loop's
state back, `decoder` included, so `decoder` is still held when `feed` is called. The code that
comes out is `inc decoder; let r := Decoder.feed decoder chunk`, and `feed` would copy the buffer
on every chunk. What looked like a limit of the checker was a copy.

With the primitives annotated in `Init` and the whole package built by this compiler (branch
`unique-v2` of silo-os): all 18 executables and the proofs build with no change beyond the three
above, and its tests pass. The package's benchmark of the buffer alone, 64 KiB appended in 17
pieces: 4.8 µs with the buffer held once, 16.1 µs with a second reference held, where each
append copies what came before.

The package found a fault no test had. Its service is a constant of type
`Service σ (Option Decoder)`, and `Decoder` has one field, `pending : @* ByteArray`. A structure
with one field is represented by that field, and its type was read as the field's type, mark
included, wherever it was written. So a declaration with no mark in it had a contract, and
failed it. A `@*` field counts when its structure is marked, whatever the structure's
representation.

### Two benchmarks, annotated

`tests/compile_bench/qsort_unique.lean` and `unionfind_unique.lean` are the two array benchmarks
with their arrays declared unique. Both are accepted, both run with every marker silent, and
both pass as tests.

| | what had to be written | what was found |
|---|---|---|
| `qsort` | `@*` in five signatures: the array parameter and result of `mkRandomArray`, `partitionAux`, `partition`, `qsortAux`, `qsort`. No change to a body. | `qsortAux` calls itself twice and uses the result, which the check did not follow: the self-call rule of section 3 comes from here. The result markers also turned its tail calls into calls; with the repair of section 5 the specialised loops are the same C as the plain benchmark's, apart from the numbers in variable names. |
| `unionfind` | One mark: `abbrev ufData := @* Array nodeData`, the state of its monad. `read`, which returns the state while the monad keeps it, became `inspect f`, which applies `f` to it; two functions that used `read` changed with it. `run` became `@[inline]`. | With the mark alone nothing was checked: the contract reader did not look through `M`, `ExceptT'` and `StateT'` to the function underneath. Reading contracts through definitions (section 1) comes from here. Then `read` was rejected, rightly, since it hands out a second reference, and so was `run`, which calls a function value it knows nothing about. All 18 functions of the benchmark now carry a contract on the state. |

Neither benchmark was shown to copy before: what the annotation adds is that it cannot start to.

### Cost

*Generated code without annotations.* All 36 files of `tests/compile_bench` compile to
byte-identical C with the unmodified compiler and with this one. So does the library, with the
primitives annotated (below).

*Compile time without annotations.* Instructions to elaborate and compile one library module,
this compiler on its own library against the unmodified one on its own, best of three:

| module | unmodified | this compiler | |
|---|---|---|---|
| `Init.Data.Array.Lemmas` | 38.76 G | 38.96 G | +0.5% |
| `Std.Data.HashMap.Lemmas` | 18.48 G | 18.58 G | +0.5% |
| `Std.Http.Protocol.H1.Encode` | 1.537 G | 1.551 G | +0.9% |
| `Lean.Elab.Do.Legacy` | 29.66 G | 29.98 G | +1.1% |
| `Lean.Meta.SynthInstance` | 12.78 G | 12.94 G | +1.3% |

Half a percent where a module is mostly proofs, about one where it is mostly code. This is the
one cost to code that does not use the feature. Sampling `SynthInstance` by instruction with
call graphs attributes most of its 1.3: the "keeps nothing" analysis of every function 0.3,
finding out whether a batch asks for a unique value 0.2, removing marks from the function types
the elaborator infers 0.1, looking for marks in each declared type 0.1, and the rest in pieces
under 0.1 (the simplifier's test for a marker at each `let`, the scan of compiled code for a
demand). The half percent on the proof modules was not broken down.

An earlier state of this branch cost 3.2% on `SynthInstance`, and most of that was work done
again for every batch. Each batch is compiled on an environment branch of its own, and the
check's caches were local to the branch: the contract of each array primitive was worked out
afresh, with a telescope over its type, in every batch whose code passed a parameter to one,
and so was the set of imported declarations that ask. The cache is now shared along the
branches (`cacheExt`, `sync`), the set is made once at import, the analysis stops where every
parameter is already kept and runs a second round only for a group that calls itself, and it no
longer computes a whole contract for a function implemented in C to read one borrow flag.

*Annotated code.* Instructions, mean of five runs at the benchmark sizes, with the benchmark
harness (`tests/compile_bench/run_bench.sh`):

| | plain | annotated | |
|---|---|---|---|
| `qsort 400` | 15,716,326,876 | 15,726,725,353 | +0.07% |
| `unionfind 3000000` | 24,788,196,284 | 24,788,197,156 | +0.000004% |

These two rows were measured when the tests on values proved unique were removed by default.
That is now what `compiler.unique.elideExclusive` gives. By default the array primitives test
the reference count and an update of a `@*` structure starts with the guard of section 5; the
table was not measured again in that state.

Before markers stopped hiding constructors (section 5), the annotated `unionfind` took 3.84 s
against 2.17 s. Every operation of the benchmark's monad is `@[inline]` and carries a marker on
its result; after inlining, the marker sat between the pair an action returns and the `cases`
that takes it apart, so the pair was allocated on every bind.

One difference remains in `qsort`: the empty array that `main` starts from is relied on as
unique, so it is allocated on each of the outer loop's iterations and not hoisted into a
constant (section 5, "Not hoisted").

*Keeping identical calls apart.* With `compiler.unique.unsafeMerge`, which lets two identical
calls with a `@*` result be merged again, the C of both annotated benchmarks is unchanged: no
merge is refused in them that would have happened. In code without annotations nothing is
refused, since such code is not checked.

*Size-based inlining off in checked code* (section 2) is part of the annotated numbers above.
On the two benchmarks it costs nothing. On a real program it does: the decoder benchmark of
silo-os (`bench 2000`), the package as annotated against the same source with every mark and
`claim%` removed, both built by this compiler, runs 758.2 M instructions against 742.8 M, 2.1%
more. The three cases with one large frame take the same time, and the two with 256 small frames
take 4 to 5% longer. Part of it was traced: `instDecidableEqUSize` is a call in the benchmark's
loop, where the build without marks inlined it for its size.

### Handing a buffer to a device

The claim behind "more direct memory": where a buffer can be handed over instead of copied, a
contract that nobody else holds it is what makes that safe, and the copy goes. silo-os is a place
to test it, because its device layer copies on purpose (its `Kernel/Hw.lean`: "bytes move in and
out of [device memory] only as copies"). Branch `direct-memory` of silo-os adds, beside the real
driver and without changing it, one step of a virtqueue driver written four ways, on a machine
made of ordinary memory whose device is a few lines of C:

| | what it is | needs `@*` |
|---|---|---|
| `today` | the driver's own `Queue.give`, `take?`, `read`, `offer` | no |
| `tidy` | the same copies, with the fields of the queue's tables read and written as numbers and one copy fewer in `give` | no |
| `direct-send` | `tidy`, and the packet is written once into a `@* ByteArray` that is lent to the device | yes |
| `direct` | `direct-send`, and what the device filled comes back as the buffer itself, `BaseIO (@* ByteArray)` | yes |

The contract is on two `@[extern]` declarations, `Hw.lend (buffer : @* ByteArray)` and
`Hw.reclaim … : BaseIO (@* ByteArray)`, and the check needed no change to follow them. Reading a
buffer after lending it, lending one the caller still holds, lending one twice, lending one that
is also kept in a table, and writing to one after lending it are each refused at compile time
(`DirectCheck.lean`). The C side stops the machine if a buffer reaches it held twice, which a
false `claim%` shows. A device that lies about which buffer it used and how much it wrote, over
20,000 steps, is never handed more than a buffer.

Cycles per packet in user mode (200,000 rounds, least of five runs, a second set within 1%);
`packet-only` is the packet written out or read back with no queue at all:

| send, payload in bytes | 0 | 48 | 1024 | 8148 |
|---|---|---|---|---|
| `today` | 4026 | 4049 | 4094 | 4562 |
| `tidy` | 2248 | 2227 | 2360 | 2656 |
| `direct-send` | 2080 | 2126 | 2108 | 2301 |
| `direct` | 2082 | 2070 | 2074 | 2268 |
| `packet-only` | 1729 | 1722 | 1816 | 1910 |

| receive, payload in bytes | 0 | 48 | 1024 | 8148 |
|---|---|---|---|---|
| `today` | 3959 | 3961 | 4055 | 4605 |
| `tidy` | 2152 | 2155 | 2264 | 2741 |
| `direct-send` | 2148 | 2168 | 2275 | 2741 |
| `direct` | 2205 | 2196 | 2300 | 2573 |
| `packet-only` | 1740 | 1755 | 1789 | 1944 |

- `today` to `tidy`, which needs no annotation, is 42 to 46% of the cycles in both directions.
- Lending the buffer on the way out is a further 5 to 13%, most at a full buffer. It saves an
  8 KiB buffer made and freed per packet as much as it saves the copy.
- Taking the buffer back on the way in is 2% dearer below a kilobyte, for the table of what is
  lent, and 6% cheaper at a full buffer.
- Three quarters of what is left in every row is `packet-only`: a 44-byte header written and read
  a byte at a time through a list. Against the queue's share alone (a row less `packet-only`),
  lending takes 20 to 48% off a send; a receive is between 13% dearer and 21% cheaper.

So the annotation does what was hoped for here, and what it buys is the smallest of the three
things this path could have: the tables first, then the header, then the buffers. What the
measurement does not cover: a real device is reached by leaving the machine, which may cost more
than all of it; the buffers are ordinary heap objects, where bare metal needs the bytes in memory
the device shares and the object's size and capacity out of it; and the copy on the way in is
also what stops a device changing a packet while it is parsed, so `direct` measures what that
protection costs and is not a proposal as it stands.

### Allocations that stay inside their function

A trace-only count (`trace.Compiler.unique.count`), at the end of the mono phase, over the 2,855
library modules. A site is a constructor application with at least one field that is not built
from literals alone. It stays inside when the function neither returns it, nor stores it in
another constructor or a closure, nor passes it or a part of it to a parameter that keeps
something (section 4), nor sends it through a join point.

- Sites: 296,500. Staying inside: 4,210, or 1.4%.

The count is conservative in two ways: a value stored in a cell that itself stays inside is
counted as leaving, and so is one passed to a join point. A likely reason for the low figure is
that a constructor only taken apart in its own function has been removed by the simplifier
before this point, so what is left is returned or stored; that was not checked. What it says for
stack allocation: an analysis that stops at the function boundary finds little, even knowing
which callees keep nothing. The sites that matter are those returned to a caller that takes them
apart, which needs the caller to provide the space.

### Helpers that are loops

Counted at the same point, before the batch is split into groups, over the same modules:

| | |
|---|---|
| helpers the compiler made that call themselves (all are specialisations) | 10,705 |
| every self-call a tail call | 9,825 |
| of those, one other declaration of the batch calls it | 9,350 |
| and from one call site | 8,996 |

A helper is shared between batches through the specialisation cache, so "one caller" is true of
the batch and can be false of the module.

What making such a helper a join point that jumps to itself would touch, from reading the
compiler at this commit (nothing was built):

- `LCNF/Check.lean` puts a join point's name in scope only for the code after it, and
  `Internalize.lean` gives it a new name after copying its body.
- Passes written for join points that cannot jump to themselves: `inlineJp?` and `JpCases` in
  the simplifier, `extendJoinPointContext`, `commonJoinPointArgs`, `ReduceJpArity`, `ExplicitRC`
  (liveness in one pass, where a loop needs a fixed point) and `ResetReuse`.
- `EmitC.emitJmp` assigns a join point's parameters one after another. A jump whose arguments
  mention the parameters needs temporaries, as `emitTailCall` already has for functions.
- The inliner refuses a recursive declaration, and after `lambdaLifting` the helper and its
  caller are compiled apart. The last point that sees both is the end of the mono passes.

### Random programs

10,000 generated programs (20 seeds of 100 for each of the five generators), each compiled and
run as three programs (as written, every helper `@[inline]`, every function `@[noinline]`):
30,000 compilations, done in the debug build and again as a normal build. The file as written
is compiled twice more, at `compiler.small` 0 and 50.

| | debug build | normal build |
|---|---|---|
| holes | 0 | 0 |
| verdicts that differ at another `compiler.small` | 0 | 0 |
| errors in a prelude function at another `compiler.small` | 0 | 0 |
| a marker fired (each with a static error) | 16,268 | 14,876 |
| accepted | 10,081 | 10,081 |
| accepted with `@[inline]` on every helper and not with `@[noinline]` | 521 | 521 |
| rejected with `@[inline]` on every helper and not with `@[noinline]` | 13 | 13 |

- **The threshold.** Before size-based inlining was switched off for checked code, 121 verdicts
  differed at `compiler.small = 50`, and at 0 the prelude's `xss.map (bump · 0)` was rejected in
  two generators: the placeholder `Array.map` stores was a constant the compiler no longer
  expanded (section 2).
- **Accepted only with `@[inline]`.** Two different programs: an `@[inline]` function is checked
  where it is used, and that is the rule (section 2). There were 665 before a contract written
  on an `@[inline]` function was also held against its kept code. In this mode each generated
  function is itself `@[inline]` and has a contract, and 144 of them break it on their own, as
  the mode without inlining always said.
- **Rejected only with `@[inline]`.** 13 programs, all from the generator that keeps aliases of
  rows. All were read and they are one pattern: `match cs[i]? with | some r => …` names an
  element, the array is then updated in place, and a field of `r` is read afterwards. With the
  helpers inlined the alias is still held where the inlined body demands the element unique.
  Without, the compiler moves the read of the field before the update, the alias is dead at the
  call, and the program is accepted. Both verdicts are sound (section 12).
  The 115 that came from the kept copy of an inlined function are gone (section 2).
- The normal build has fewer markers, so it sees fewer of the rejected programs fire.

Defects found while this was built, and by what:

- The random programs found the two `floatLetIn` moves of section 5, and saved helper bodies
  whose renumbered variables collided when two were read side by side.
- The fifth generator found one value passed for two parameters of a helper, accepted, with a
  marker firing. Its cause was the borrowed parameter below.
- The old suite found a closure reused by the compiler for a second function, whose demand the
  "is this batch checked" test did not see.
- Timing the annotated benchmark found the markers that hid constructors (section 5).
- The proved checker found the borrowed parameter (section 5, "Owned"), a hole in the normal
  build that no run of the debug build could show.
- Writing the test of the primitives found that claims were stripped with the contract markers,
  so a false `claim%` was silent in a normal build.
- Probing by hand, before changing the rule for kept copies, found a hole no generator reaches:
  an unmarked `@[inline]` function that is recursive is never expanded, and nothing judged its
  body (section 2). 60,000 generated compilations had passed with it present.
- Building silo-os whole found that a structure with one `@*` field was read as marked wherever
  its type was written (above, "What a real program needed").
- Annotating `Init` found three more. A declaration with any mark in its type was recorded as
  asking for a unique value, which made every caller of `Array.push` checked code. A function
  implemented in C was recorded as keeping all its arguments, which showed only once the library
  was compiled by this compiler. And marks kept in types changed the C of modules that write no
  annotation (section 1, "Where the marks are kept"); that one was found by comparing the C of
  the whole library with the baseline's.

### The proved checker as a second opinion

Both checks on the same declarations, compiled as a normal build. A group is a source
declaration with the helpers the compiler made for it; for generated programs, a program. The
test file is from the final build. The generated programs were run before the changes of
sections 1 and 2 and not again.

| | test file | 1,500 generated programs and their prelude |
|---|---|---|
| both accept | 36 | 530 |
| both reject | 23 | 921 |
| this check accepts, the proved one refuses | 12 | 70 |
| this check rejects, the proved one accepts | 7 | 19 |
| the proved one has no answer | 20 | 104 |

Only the third row can show a fault in this check, and on its first run it did: `readAt`
(section 5, "Owned"). After the fix, none of the programs in that row prints `shared RC` as a
normal build with hand-written markers in the functions that consume the value: the generated
ones are part of the normal-build hunt above, and the test file's are the ones its `#eval`s run
(`putAll` and `Row.take` are only ever used inlined). What is left there is what the model or
its reader cannot express:

- arrays whose elements are structures or arrays, passed through `set!`, `pop`,
  `swapIfInBounds` or a compiler-made `map` loop (36 of the 70);
- helpers that call themselves and use the result (31);
- a `for` loop with an early return that carries a structure (3);
- in the test file also: marks on the type arguments of a pair that has none, a contract written
  through a state monad, an element read after the array was lent, an element read out of an
  owned array that is released before the element is used, one value passed for two parameters
  of a specialised helper, the kept copy of an `@[inline]` function, and a type with a `@*` field
  of its own type (`Chain`, two declarations).

The classes of the 70 are read from the reason the proved side gives and from four programs read
in full, not from reading all 70.

The fourth row says nothing against this check. The proved side searches for a summary, where
this check infers nothing across a declaration; and where it cannot read a contract it takes
that callee on trust, so it accepts four functions of the test file whose run prints a marker.

To run on this compiler the proved checker's reader needed one change: it takes a declaration's
marked signature from the table of section 1.

### Standard library

With the primitives annotated in `Init`, the library compiled by this compiler was compared with
the library compiled by the unmodified one at the same commit, module by module:

- 2,838 of 2,864 modules give byte-identical C. Of the other 26, 21 are files this change
  edits; six more files it edits (the annotated `Init` modules among them) give identical C.
- The remaining five are modules of the compiler that this change does not edit and that read
  its configuration (`ConfigOptions`), which gains a field. Three read a flag one byte further
  on. In two, a join point has its parameters in another order: one more field bound renumbers
  the variables after it, and the compiler orders those parameters by their names.
- No type in the library holds a mark, and the declarations with a recorded contract are exactly
  the 24 whose signature writes one (`tests/elab/unique_written.lean`). That is a different count
  from the 27 primitives of section 7: a primitive that only reads, such as `Array.getInternal`,
  carries `@[unique_prim]` and writes no mark, and `Array.replicate` writes a mark and does not
  carry the attribute.
- Each library module was also compiled by this compiler against the unmodified library's
  imports: all modules the change does not edit give identical C there too.

Two defects were found by this comparison on the way: the reordered decrements of section 5
("Not renumbered"), in 148 modules; and, with the annotations, the 28 modules of section 1.

The library compared is the one a snapshot of the final compiler builds: stage 0 was updated
from the final source and everything rebuilt. A build by the second generation (stage 2) was not
repeated, since stage 2 keeps the modules it has already built when only the compiler changed
and the build system's way of clearing them was not available.

## 12. Open questions

- **Explicit `@[inline]` changes a verdict.** An unannotated function is opaque to its callers
  unless its declaration says it is expanded where it is used; then the caller is checked
  against the body. Size no longer plays a part (section 2). What remains is by attribute, in
  both directions: of 10,000 generated programs, 521 are accepted only with `@[inline]` on their
  helpers and 13 only without.
- **Where an alias is taken apart.** `match xs[j]? with | some r => f xs + r.other.size` keeps an
  alias `r` of an element. The compiler turns `r.other` into a `cases` on `r` and decides where
  to put it. If it lands before the call, `r` is dead there and the call is accepted; with `f`
  inlined it can land after `f`'s entry marker, and the same program is rejected. Both are sound.
  The source keeps `r` alive across the call, so a rule stated on source would reject both.
- **A shared cell is rebuilt, not reported.** When a marker meets a constructor application it
  moves to the marked fields and the cell is built again (section 5). If something else still
  held the old cell, the program is accepted with a second, new cell where the contract as
  written was broken. Fields are still reported. Without inlining the same program is rejected
  at the call. The alternative, leaving the marker on the cell, made annotated monadic code 75%
  slower.
- **Checked code does not share specialised helpers.** The compiler reuses a specialisation made
  for an earlier declaration. Whether that helper borrows a parameter was settled by the earlier
  declaration, so a verdict could depend on the order of two declarations (`keepFirst` and
  `moveSecond` in the tests). In a batch that is checked, a specialisation made for an earlier
  declaration is therefore not used, and a new one is made. That costs code size in annotated
  code only: the C of silo-os grew by 0.13%, and the two annotated benchmarks run the same
  number of instructions as before. Making ownership part of what identifies a specialisation
  would keep the sharing.
- **A `@*` parameter is owned, also where it is only read.** A function that only reads a unique
  value should take it `@&`; with `@*` the caller gives it up. That is what the annotation says,
  but it is a change from what the compiler would have inferred for the same function without it.
- **The code of an always-inlined function reached through `evalConst`.** It is judged where it
  is expanded, where a call of it stays a call, and on its own when it is `@[export]` or carries
  a contract that can be judged alone (section 2). An unmarked one that asks for a unique value
  inside and is run by name through `evalConst`, which is `unsafe`, has not been judged against
  that caller.
- **Run time in checked code.** Small functions are not inlined for their size there, so that
  no threshold decides a verdict, and that cost 2% on silo-os's decoder benchmark (section 11).
  A function that takes and returns only scalars is a candidate for inlining by size again.
- **Compile time for everyone.** Half a percent to one and a third on modules that write no
  annotation (section 11). The largest piece left is the "keeps nothing" analysis, which runs
  on every function because a caller in another module may need its answer.
- **A body that is not exported.** Whether the body of a small function is visible to other
  modules is decided where it is compiled, by `compiler.small` there. A scalar constant whose
  body is not visible is read as a shared value, and a function that is checked where it is used
  cannot be judged where its body cannot be seen.
- **A reference cannot hold a unique value and give it back.** `IO.Ref.swap` and `modify` have no
  contract; a value read or swapped out of a reference is shared. The same holds for a value
  that comes back from a task, which the runtime never updates in place anyway.
- **What a signature cannot say.** A read that may return a default held elsewhere
  (`Array.get!Internal`), and the two halves of taking an element out, are still named in the
  checker.
- **An early `return` in a `for` loop hands back every mutable variable.** When the `return`
  depends on the result of a call, a variable that call was given is among them, and so is still
  held at the call (section 11, the decoder's loop; `earlyGiven` in the tests). The check is
  right to reject it, but the message names the call and not the `return`, and the fix is to
  write the loop as a recursion. When the `return` does not depend on the call, the compiler
  moves the call into the other branch and the loop is accepted.
- **Reading a unique state.** `get` returns the state while the monad still holds it, so in a
  monad over a unique state it is rejected, and every use of it has to become a function applied
  to the state (`modifyGet`, or the `inspect` of the benchmark). That is the right verdict and a
  real cost: `let s ← get` is how such code is usually written. A borrowed result, "valid until
  the next action", would be needed to keep it.
- **Function values.** A function with a `@*` parameter can only be called with all its
  arguments. `run (x : M α) s := x s` calls a value it knows nothing about, so its result is not
  unique unless `run` is inlined into a caller that names the action. A unique state threaded
  through `bind` works only because `bind` is inlined. A mark inside the type of a function that
  is passed or stored (`(f : @* T → U)`, a field of function type, a `let` of function type)
  is read by nothing and is an error, and so is a mark on the binder of a `fun` or a function
  type inside it (`fun (x : @* T) => …`). Not an error, because nothing is promised about a
  function that runs: a mark on a type argument of a `fun` binder (`fun (xs : Array (@* T)) =>
  …`, which describes the elements); the binder of a `fun` whose body is a type or a proof,
  which is what `∃ x : @* T, p`, `{x : @* T // p}` and `(x : @* T) × β x` are; a `fun` that
  restates the binder of the signature it implements, or of the callback of a task primitive
  (`Task.spawnUnique b fun (c : @* T) => …`); and anything in a proposition, where marks are
  erased anyway: the statement and the proof of a theorem, a hypothesis, a field or a class law
  whose type is a proposition, a local `have`, and a proposition inside the type of a parameter
  or of the result (`instance : Decidable (∀ (xs : @* T), p xs)`). Two things in a proposition
  are still errors. A `where` or `let rec` helper of a theorem or of a proof is ordinary code
  unless its own type is a proposition, and a mark in it is judged as in any definition. A
  `fun` with a marked binder inside a proposition of a signature
  (`def p (n) : { k // k = (fun (xs : @* T) => xs.size) (mk n) }`) is an error because it can
  run: `⟨_, rfl⟩` fills the `_` with that term. A marked function type written in a type
  ascription or in `show … from` is an error too, unless it is a proposition or sits in a proof.
  Not caught: a marked function type behind an `abbrev`, in a `variable`, in an `axiom`, or
  given as an explicit type argument (`id (α := @* T → U) f`).
  Also not caught: a `fun` with a marked binder in a theorem statement can still run, when a
  definition takes the term from the theorem (`def p : { k // k = k } := ⟨_, th n⟩`). The check
  treats that binder as shared, so no write in place depends on it.
- **Code the compiler deletes is not checked.** A call whose result is never used disappears
  before the check, and so does the marker of a `@*` parameter that is only passed along to a
  self-call and never read. `f a a` with both parameters unused but one marked `@*` is accepted.
  No update in place can depend on such a value, so nothing goes wrong at run time, but the
  source breaks the contract as written.
- **Closures.** A captured unique value escapes. A closure that is called exactly once could keep
  it.
- **Recursive types.** `List (@* T)` and trees are not tracked.
- **Polymorphism.** Which library functions may be instantiated at a unique element type.
- **Closed terms in a body compiled earlier.** Where a call of an always-inlined function stays a
  call, its saved body is followed. That body was compiled with an earlier declaration and has
  had its closed terms hoisted, so the caller sees them as shared. Specialised helpers no longer
  meet this, because checked code makes its own.
- **Diagnostics.** Which of several calls of the same function an error is about, and where the
  error appears under separate compilation (section 2).
- **Wrong contracts on functions that are expanded where they are used** are reported at the
  definition only where the kept code can be judged alone (section 2). For one that takes a
  function or an instance, or contains a loop, the definition is silent.
