/-!
A `@*` that the uniqueness check does not read is an error. The check reads a mark on a parameter
and on the result of a definition, and on a type argument there. A function that is passed or
stored as a value takes shared arguments, so a mark inside its type would promise what nothing
checks.
-/

/--
error: `@*` inside a function type is not checked yet (in the type of `f`): a function that is passed or stored as a value takes shared arguments. Remove the mark, or put it on a parameter or on the result of a definition
-/
#guard_msgs in
def caseParam (f : @* ByteArray → ByteArray) (b : ByteArray) : ByteArray × ByteArray := (f b, f b)

/--
error: `@*` inside a function type is not checked yet (in the type of `f`): a function that is passed or stored as a value takes shared arguments. Remove the mark, or put it on a parameter or on the result of a definition
-/
#guard_msgs in
def caseHead (f : @* (ByteArray → ByteArray)) (b : ByteArray) : ByteArray × ByteArray := (f b, f b)

/--
error: `@*` inside a function type is not checked yet (in the type of `o`): a function that is passed or stored as a value takes shared arguments. Remove the mark, or put it on a parameter or on the result of a definition
-/
#guard_msgs in
def caseArg (o : Option (@* ByteArray → ByteArray)) (b : ByteArray) : ByteArray :=
  match o with
  | some f => f b
  | none => b

/--
error: `@*` inside a function type is not checked yet: a function that is passed or stored as a value takes shared arguments. Remove the mark, or put it on a parameter or on the result of a definition
-/
#guard_msgs in
def caseResult (n : Nat) : Option (@* ByteArray → ByteArray) := if n = 0 then none else some id

/--
error: `@*` inside a function type is not checked yet (in the type of `f`): a function that is passed or stored as a value takes shared arguments. Remove the mark, or put it on a parameter or on the result of a definition
-/
#guard_msgs in
structure Ops where
  f : @* ByteArray → UInt8 → @* ByteArray

/--
error: `@*` inside a function type is not checked yet (in the type of `eat`): a function that is passed or stored as a value takes shared arguments. Remove the mark, or put it on a parameter or on the result of a definition
-/
#guard_msgs in
class Sink (α : Type) where
  eat : @* α → Nat

/--
error: `@*` inside a function type is not checked yet (in the type of `run`): a function that is passed or stored as a value takes shared arguments. Remove the mark, or put it on a parameter or on the result of a definition
-/
#guard_msgs in
inductive K where
  | k (run : @* ByteArray → Nat)

class Plain (α : Type) where
  add : α → UInt8 → α

/--
error: `@*` on a `fun` binder is not checked: a function value takes shared arguments. Remove the mark (the callback of `Task.spawnUnique` owns its argument without it), or put it on a parameter of a definition
-/
#guard_msgs in
instance : Plain ByteArray where
  add (o : @* ByteArray) (b : UInt8) := o.push b

/--
error: `@*` on a `fun` binder is not checked: a function value takes shared arguments. Remove the mark (the callback of `Task.spawnUnique` owns its argument without it), or put it on a parameter of a definition
-/
#guard_msgs in
def caseFun (b : ByteArray) : Nat := (fun (x : @* ByteArray) => x.size) b

/--
error: `@*` inside a function type is not checked yet (in the type of `f`): a function that is passed or stored as a value takes shared arguments. Remove the mark, or put it on a parameter or on the result of a definition
-/
#guard_msgs in
def caseLet (b : ByteArray) : Nat :=
  let f : @* ByteArray → Nat := fun x => x.size
  f b + f b

/--
error: `@*` inside a function type is not checked yet (in the type of `f`): a function that is passed or stored as a value takes shared arguments. Remove the mark, or put it on a parameter or on the result of a definition
-/
#guard_msgs in
def caseLetBinder (b : ByteArray) : Nat :=
  let f (x : @* ByteArray) : Nat := x.size
  f b + f b

/--
error: `@*` inside a function type is not checked yet (in the type of `f`): a function that is passed or stored as a value takes shared arguments. Remove the mark, or put it on a parameter or on the result of a definition
-/
#guard_msgs in
def caseDo (b : ByteArray) : IO Nat := do
  let f : @* ByteArray → Nat := fun x => x.size
  return f b + f b

/-! Positions that are checked stay accepted. -/

#guard_msgs in
def getPut (k : UInt8) : @* ByteArray → UInt8 → @* ByteArray := fun o b => (o.push b).push k

#guard_msgs in
def lead : @* ByteArray → Nat := fun (b : @* ByteArray) => b.size

#guard_msgs in
def act : StateM (@* ByteArray) Unit := modify (·.push 1)

#guard_msgs in
def sp (b : @* ByteArray) : Task Nat := Task.spawnUnique b (fun c => c.size)

#guard_msgs in
def held (n : UInt8) : Nat :=
  let x : @* ByteArray := (ByteArray.emptyWithCapacity 8).push n
  x.size

#guard_msgs in
def outer (b : @* ByteArray) : @* ByteArray := go b
where go (c : @* ByteArray) : @* ByteArray := c.push 1

#guard_msgs in
def rows (xs : Array (@* ByteArray)) : Nat := xs.size

/-!
A mark that is no promise about a function value stays accepted: one inside the type of a binder
of a `fun` (`Array (@* ByteArray)` describes the elements), one on the binder of a `fun` whose
body is a type or a proposition (the binder notations), and one that repeats what the callback of
a task primitive is given.
-/

#guard_msgs in
def subtypeBinder (p : { xs : @* Array Nat // xs.size > 0 }) : Nat := p.1.size

#guard_msgs in
def sigmaBinder (p : (xs : @* Array Nat) × Fin (xs.size + 1)) : Nat := p.1.size

#guard_msgs in
def setBinder (s : { bs : Array (@* ByteArray) // bs.size > 0 }) : Nat := s.1.size

#guard_msgs in
def elems (xss : Array (Array (@* ByteArray))) : Nat :=
  xss.foldl (fun a (xs : Array (@* ByteArray)) => a + xs.size) 0

#guard_msgs in
def spMarked (b : @* ByteArray) : Task Nat := Task.spawnUnique b (fun (c : @* ByteArray) => c.size)

#guard_msgs in
def restated : @* ByteArray → UInt8 → @* ByteArray := fun (o : @* ByteArray) => fun (b : UInt8) => o.push b

#guard_msgs in
example : ∃ b : @* ByteArray, b.size = 0 := ⟨.empty, rfl⟩

/-- warning: declaration uses `sorry` -/
#guard_msgs in
example : ∀ n : Nat, ∃ b : @* ByteArray, b.size = n := sorry

/-! The callback of a task primitive is checked as before: it owns its argument. -/

@[noinline] def put1 (b : @* ByteArray) : @* ByteArray := b.push 1

#guard_msgs in
def spOwns (b : @* ByteArray) : Task Nat :=
  Task.spawnUnique b (fun (c : @* ByteArray) => (put1 c).size)

/--
error: `put1` needs `b` unique (`@*`), but in `spTwice` the value passed may have another reference
-/
#guard_msgs in
def spTwice (b : @* ByteArray) : Task Nat :=
  Task.spawnUnique b (fun (c : @* ByteArray) => (put1 c).size + c.size)

/-!
A proof is erased, so a mark in a proposition promises nothing and is no error: a field or a law
whose type is a proposition, a hypothesis, a local `have`.
-/

#guard_msgs in
structure WithLaw where
  f : ByteArray → ByteArray
  h : ∀ (c : @* ByteArray), put1 c = put1 c

#guard_msgs in
class Lawful (α : Type) where
  op : α → α
  law : ∀ (c : @* ByteArray), put1 c = put1 c

#guard_msgs in
def hyp (b : ByteArray) (_h : ∀ (c : @* ByteArray), put1 c = put1 c) : Nat := b.size

#guard_msgs in
def localHave (b : ByteArray) : Nat :=
  have _h : ∀ (c : @* ByteArray), put1 c = put1 c := fun _ => rfl
  b.size

#guard_msgs in
def localHaveBinder (b : ByteArray) : Nat :=
  have _h (c : @* ByteArray) : put1 c = put1 c := rfl
  b.size

#guard_msgs in
def localHaveDo (b : ByteArray) : IO Nat := do
  have _h : ∀ (c : @* ByteArray), put1 c = put1 c := fun _ => rfl
  return b.size

#guard_msgs in
example : ∀ (f : @* ByteArray → ByteArray) (b : ByteArray), f b = f b := fun _ _ => rfl

/-! A data field next to a law is still an error, and so is a function type as a type argument. -/

/--
error: `@*` inside a function type is not checked yet (in the type of `f`): a function that is passed or stored as a value takes shared arguments. Remove the mark, or put it on a parameter or on the result of a definition
-/
#guard_msgs in
structure OpsLaw where
  f : @* ByteArray → ByteArray
  h : ∀ (c : @* ByteArray), put1 c = put1 c

/--
error: `@*` inside a function type is not checked yet: a function that is passed or stored as a value takes shared arguments. Remove the mark, or put it on a parameter or on the result of a definition
-/
#guard_msgs in
instance : Inhabited (ByteArray → @* ByteArray) := ⟨fun x => x⟩

/-! The statement of a theorem keeps none of its marks, so none of them is an error there. -/

#guard_msgs in
theorem inTheorem (f : @* ByteArray → @* ByteArray) (b : ByteArray) : f b = f b := rfl

/-!
A `where` or `let rec` helper of a theorem, or of a definition whose type is a proposition, is
ordinary code that runs unless it is a proof itself: a mark in it is an error as anywhere else.
(`internal exception #3` is what an error in a helper of a theorem also prints without any mark.)
-/

/--
error: `@*` on a `fun` binder is not checked: a function value takes shared arguments. Remove the mark (the callback of `Task.spawnUnique` owns its argument without it), or put it on a parameter of a definition
---
error: internal exception #3
-/
#guard_msgs in
theorem thmHelper : True := trivial
where helper (x : ByteArray) := ((fun (y : @* ByteArray) => (y.push 1, y)) x, x)

/--
error: `@*` on a `fun` binder is not checked: a function value takes shared arguments. Remove the mark (the callback of `Task.spawnUnique` owns its argument without it), or put it on a parameter of a definition
-/
#guard_msgs in
set_option linter.defProp false in
def propDefHelper : 1 = 1 := rfl
where helper (x : ByteArray) := ((fun (y : @* ByteArray) => (y.push 1, y)) x, x)

/--
error: `@*` inside a function type is not checked yet (in the type of `k`): a function that is passed or stored as a value takes shared arguments. Remove the mark, or put it on a parameter or on the result of a definition
---
error: internal exception #3
-/
#guard_msgs in
theorem thmHelperLet : True := trivial
where helper (x : ByteArray) :=
  let k : @* ByteArray → ByteArray := fun y => y.push 1
  (k x, k x)

/--
error: `@*` on a `fun` binder is not checked: a function value takes shared arguments. Remove the mark (the callback of `Task.spawnUnique` owns its argument without it), or put it on a parameter of a definition
-/
#guard_msgs in
theorem thmLetRec : True :=
  let rec go (x : ByteArray) : ByteArray × ByteArray := (fun (y : @* ByteArray) => (y.push 1, y)) x
  trivial

/-! A helper that is a proof keeps the leave of the theorem it belongs to. -/

#guard_msgs in
theorem thmHelperProof : True := trivial
where helper : ∀ (c : @* ByteArray), put1 c = put1 c := fun (_c : @* ByteArray) => rfl

/-!
A proposition inside the type of a parameter or of the result is no function that runs either:
a marked `∀` there is no error. A marked function type next to it still is.
-/

#guard_msgs in
instance : Decidable (∀ (xs : @* ByteArray), xs = xs) := .isTrue (fun _ => rfl)

#guard_msgs in
def decParam (b : ByteArray) [Decidable (∀ (c : @* ByteArray), put1 c = b)] : Nat := b.size

#guard_msgs in
def subProp : { k : Nat // ∀ (c : @* ByteArray), (put1 c).size = k + (put1 c).size } := ⟨0, by simp⟩

/--
error: `@*` inside a function type is not checked yet: a function that is passed or stored as a value takes shared arguments. Remove the mark, or put it on a parameter or on the result of a definition
-/
#guard_msgs in
instance : Inhabited (Decidable (∀ (xs : @* ByteArray), xs = xs) → @* ByteArray → Nat) :=
  ⟨fun _ _ => 0⟩

/-!
A `fun` with a marked binder inside such a proposition stays an error, because it can run: the
`_` below is filled with the term of the signature, lambda included, and `(sigLam n).1` runs it.
-/

@[noinline] def mkB (n : Nat) : @* ByteArray := (ByteArray.emptyWithCapacity 8).push n.toUInt8

/--
error: `@*` on a `fun` binder is not checked: a function value takes shared arguments. Remove the mark (the callback of `Task.spawnUnique` owns its argument without it), or put it on a parameter of a definition
-/
#guard_msgs in
def sigLam (n : Nat) : { k : Nat // k = (fun (xs : @* ByteArray) => xs.size) (mkB n) } := ⟨_, rfl⟩

/-!
A marked function type written in a type ascription or in `show … from` is the type of a function
used as a value. A proposition, a mark that is not on a function type, and a proof are exempt.
-/

/--
error: `@*` inside a function type is not checked yet: a function that is passed or stored as a value takes shared arguments. Remove the mark, or put it on a parameter or on the result of a definition
-/
#guard_msgs in
def ascFun (x : ByteArray) :=
  ((fun (y : @* ByteArray) => (y.push 1, y) : @* ByteArray → ByteArray × ByteArray) x, x)

/--
error: `@*` inside a function type is not checked yet: a function that is passed or stored as a value takes shared arguments. Remove the mark, or put it on a parameter or on the result of a definition
-/
#guard_msgs in
def ascShow (x : ByteArray) :=
  ((show @* ByteArray → ByteArray × ByteArray from fun (y : @* ByteArray) => (y.push 1, y)) x, x)

/--
error: `@*` inside a function type is not checked yet: a function that is passed or stored as a value takes shared arguments. Remove the mark, or put it on a parameter or on the result of a definition
-/
#guard_msgs in
def ascNoBinderMark (x : ByteArray) :=
  ((fun y => (y.push 1, y) : @* ByteArray → ByteArray × ByteArray) x, x)

/--
error: `@*` inside a function type is not checked yet: a function that is passed or stored as a value takes shared arguments. Remove the mark, or put it on a parameter or on the result of a definition
-/
#guard_msgs in
def ascName (x : ByteArray) := ((put1 : @* ByteArray → @* ByteArray) x, x)

/--
error: `@*` inside a function type is not checked yet: a function that is passed or stored as a value takes shared arguments. Remove the mark, or put it on a parameter or on the result of a definition
-/
#guard_msgs in
def ascArg (xs : Array ByteArray) :=
  (xs.map (fun (y : @* ByteArray) => (y.push 1, y) : @* ByteArray → ByteArray × ByteArray), xs)

#guard_msgs in
def ascProp (b : ByteArray) : Nat :=
  have _h := (fun _ => rfl : ∀ (c : @* ByteArray), put1 c = put1 c)
  b.size

#guard_msgs in
def ascValue (n : Nat) : Nat := (mkB n : @* ByteArray).size

#guard_msgs in
theorem ascInProof : True :=
  have _h := (fun _ => rfl : ∀ (c : @* ByteArray), put1 c = put1 c)
  trivial
