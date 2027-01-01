import Lean

/-!
A uniqueness mark is part of a declaration's signature only where the declaration wrote it, and it
is kept beside the declaration: the type the environment holds has no mark. So a type the
elaborator infers, from a call of a `@*` function or from a `@*` binder, carries none, and neither
does anything that is unified with one.
-/

open Lean

@[noinline] def put (b : @* ByteArray) (x : UInt8) : @* ByteArray :=
  b.push x

@[noinline] def mkRows (n : Nat) : @* Array (@* ByteArray) :=
  (Array.emptyWithCapacity n).push (ByteArray.emptyWithCapacity n)

/-! The result type is left out. -/
def omitted (b : @* ByteArray) := put b 1

def omittedOwn (b : @* ByteArray) := b

def omittedNested (n : Nat) := mkRows n

/-!
The binder's type is left out. The function then has no contract, so its body may not hand the
value to `put`.
-/
/--
error: `put` needs `b` unique (`@*`), but in `binder` the value passed may have another reference
-/
#guard_msgs in
def binder (b) := put b 1

/-! A `where` function is a declaration of its own: what it promises has to be written. -/
/--
error: the result of `whereClause` is declared unique (`@*`), but in `whereClause` it may have another reference
-/
#guard_msgs in
def whereClause (b : @* ByteArray) : @* ByteArray :=
  go b
where
  go (c : @* ByteArray) := put c 1

def whereWritten (b : @* ByteArray) : @* ByteArray :=
  go b
where
  go (c : @* ByteArray) : @* ByteArray := put c 1

theorem same (b : ByteArray) : put b 1 = put b 1 := rfl

/-! The type a call is expected to have is unified with the declared result of its function. -/
theorem sameElem (b : ByteArray) : (put b 1)[0]? = (put b 1)[0]? := rfl

theorem sameSome (b : ByteArray) : some (put b 1) = some (put b 1) := rfl

/-! A partial application and a function passed as a value have a function type. -/
theorem samePartial (b : ByteArray) : put b = fun x => put b x := rfl

theorem sameFn : put = fun b x => put b x := rfl

noncomputable def viaMap (b : ByteArray) (m : Option UInt8) : Option ByteArray := put b <$> m

noncomputable def viaFold (bs : Array UInt8) (init : ByteArray) : ByteArray := bs.foldl put init

/-! A function passed as a value: its type is unified with the type of `foldl`'s argument. -/
def viaValue (bs : Array UInt8) (init : @* ByteArray) := bs.foldl put init

def viaMatch (b : @* ByteArray) : Nat :=
  match put b 1 with
  | c => c.size

/-- The signature of a declaration as its contract reads it. -/
def sig (declName : Name) : CoreM Unit := do
  let env ← getEnv
  let some info := env.find? declName | throwError "unknown {declName}"
  withOptions (pp.mdata.set · true) do
    logInfo m!"{declName} : {markedType env info}"

/-- info: put : ([mdata unique:true] ByteArray) → UInt8 → [mdata unique:true] ByteArray -/
#guard_msgs in #eval sig ``put

/-- info: omitted : ([mdata unique:true] ByteArray) → ByteArray -/
#guard_msgs in #eval sig ``omitted

/-- info: omittedOwn : ([mdata unique:true] ByteArray) → ByteArray -/
#guard_msgs in #eval sig ``omittedOwn

/-- info: omittedNested : Nat → Array ByteArray -/
#guard_msgs in #eval sig ``omittedNested

/-- info: binder : ByteArray → ByteArray -/
#guard_msgs in #eval sig ``binder

/-- info: whereClause.go : ([mdata unique:true] ByteArray) → ByteArray -/
#guard_msgs in #eval sig ``whereClause.go

/-- info: viaValue : Array UInt8 → ([mdata unique:true] ByteArray) → ByteArray -/
#guard_msgs in #eval sig ``viaValue

/-! The type the environment holds has no mark. -/
set_option pp.mdata true in
/-- info: put : ByteArray → UInt8 → ByteArray -/
#guard_msgs in #check @put

def marked (e : Expr) : Bool :=
  (e.find? fun e => isMarkedUnique e || isMarkedUniqueIf e).isSome

/-!
Every declaration of this file with a contract. `binder`, `omittedNested` and the theorems, whose
statements mention calls of `put`, are not among them.
-/
/--
info: [mkRows, omitted, omittedOwn, put, viaMatch, viaValue, whereClause, whereWritten, whereClause.go, whereWritten.go]
-/
#guard_msgs in
#eval show CoreM Unit from do
  let env ← getEnv
  let names := env.constants.map₂.foldl (init := #[]) fun acc n _ =>
    if (uniqueSigExt.find? env n).isSome then acc.push n else acc
  logInfo m!"{names.qsort Name.lt}"

/-! No type or value of this file holds a mark, and no type of the library does. -/
/-- info: [] -/
#guard_msgs in
#eval show CoreM Unit from do
  let env ← getEnv
  let names := env.constants.map₂.foldl (init := #[]) fun acc n c =>
    if marked c.type || (c.value?.any marked) then acc.push n else acc
  logInfo m!"{names.qsort Name.lt}"

/-- info: [] -/
#guard_msgs in
#eval show CoreM Unit from do
  let names := (← getEnv).constants.map₁.fold (init := #[]) fun acc n c =>
    if marked c.type then acc.push n else acc
  logInfo m!"{names.qsort Name.lt}"

/-! The declarations of the library with a contract: the primitives annotated in `Init`. -/
/--
info: [Array.emptyWithCapacity,
 Array.markLinear,
 Array.mkEmpty,
 Array.pop,
 Array.propagateMark,
 Array.push,
 Array.replicate,
 Array.set,
 Array.set!,
 Array.swap,
 Array.swapIfInBounds,
 Array.uset,
 BaseIO.asTaskUnique,
 ByteArray.copySlice,
 ByteArray.emptyWithCapacity,
 ByteArray.markLinear,
 ByteArray.propagateMark,
 ByteArray.push,
 ByteArray.set,
 ByteArray.set!,
 ByteArray.uset,
 DmaBuf.fromPa,
 DmaBuf.intoPa,
 EIO.asTaskUnique,
 FixedArray.replicate,
 FixedArray.set,
 FixedArray.setU32,
 IO.asTaskUnique,
 SecretBuffer.alloc,
 SecretBuffer.uset,
 SecretBuffer.wipe,
 String.append,
 String.markLinear,
 String.propagateMark,
 String.push,
 Task.spawnUnique,
 UniqueTask.spawn,
 UniqueTask.take]
-/
#guard_msgs in
#eval show CoreM Unit from do
  let env ← getEnv
  let names := env.constants.map₁.fold (init := #[]) fun acc n _ =>
    if (uniqueSigExt.find? env n).isSome then acc.push n else acc
  logInfo m!"{names.qsort Name.lt}"

/-!
A mark on a structure field stays in the type of the constructor, and that type is recorded like
a signature.
-/
structure Holder where
  buf : @* ByteArray

/-- info: Holder.mk : ([mdata unique:true] ByteArray) → Holder -/
#guard_msgs in #eval sig ``Holder.mk

/-- info: true -/
#guard_msgs in
#eval show CoreM Bool from return (uniqueSigExt.find? (← getEnv) ``Holder.mk).isSome
