/-!
A loop in `IO` that uses a unique value and carries an ordinary array. The loop's result is an
`ST.Out`, represented by its one field. The check asked whether the wrapper was unique, which it
always is, and stamped the array in it, so the correct loop was rejected with an ownership error.
-/

@[noinline] def eat (a : @* Array Nat) : BaseIO Nat :=
  return ((dbgTraceIfShared "eat" a).push 1).size

def carry (xs : Array Nat) (n : Nat) : BaseIO (Array Nat) := do
  let mut ps := xs
  for i in [:n] do
    let t ← eat (Array.replicate 3 i)
    if t == 1 then break
    if h : 0 < ps.size then ps := ps.set 0 (t + i) h
  return ps

def carryTwice (xs : Array Nat) (n : Nat) : BaseIO (Array Nat × Array Nat) := do
  let ys ← carry xs n
  return (xs, ys)

/-- info: (#[7, 8], #[6, 8]) -/
#guard_msgs in
#eval carryTwice #[7, 8] 3

/-! A loop result that is unique still counts as unique. -/
def fresh (n : Nat) : BaseIO Nat := do
  let mut ps := Array.replicate 2 0
  for i in [:n] do
    let t ← eat (Array.replicate 3 i)
    if h : 0 < ps.size then ps := ps.set 0 (t + i) h
  eat ps

/-- info: 3 -/
#guard_msgs in
#eval fresh 3

/-! One that is not is still refused. -/
/--
error: `eat` needs `a` unique (`@*`), but in `reuse` the value passed may have another reference

Note: `eat` is named 2 times in this declaration, and the compiled code does not say which of them this is. The first is shown.
-/
#guard_msgs in
def reuse (xs : Array Nat) (n : Nat) : BaseIO Nat := do
  let mut ps := xs
  for i in [:n] do
    let t ← eat (Array.replicate 3 i)
    if h : 0 < ps.size then ps := ps.set 0 (t + i) h
  return (← eat ps) + xs.size

/-!
The same holds of any structure with one field that exists at run time. It is that field, so a new
one around a shared array is not a unique value.
-/
structure Wrapped where
  a : Array Nat
  s : ST.Internal.Void Nat

@[noinline] def setWrapped (w : @* Wrapped) : Array Nat := w.a.set! 0 99

/--
error: `setWrapped` needs `w` unique (`@*`), but in `sharedWrapped` the value passed may have another reference
-/
#guard_msgs in
def sharedWrapped (xs : Array Nat) : Array Nat := setWrapped ⟨xs, ST.Internal.Void.mk 1⟩

def newWrapped (n : Nat) : Array Nat := setWrapped ⟨Array.replicate n 0, ST.Internal.Void.mk 1⟩

/-- info: #[99, 0] -/
#guard_msgs in
#eval newWrapped 2

@[noinline] def setOut (σ : Type) (r : @* ST.Out σ (Array Nat)) : ST.Out σ (Array Nat) :=
  match r with | .mk a s => .mk (a.set! 0 99) s

/--
error: `setOut` needs `r` unique (`@*`), but in `sharedOut` the value passed may have another reference
-/
#guard_msgs in
def sharedOut (xs : Array Nat) : BaseIO (Array Nat) := fun s => setOut _ (.mk xs s)

structure Holder where
  w : @* Wrapped
  k : Nat

@[noinline] def setHeld (x : @* Holder) : Array Nat := x.w.a.set! 0 (99 + x.k)

/--
error: `setHeld` needs `x` unique (`@*`), but in `sharedHeld` the value passed may have another reference
-/
#guard_msgs in
def sharedHeld (xs : Array Nat) : Array Nat := setHeld ⟨⟨xs, ST.Internal.Void.mk 1⟩, 0⟩

/-! Reading the field out of the structure hands back the value itself, so its holder is kept. -/
@[noinline] def getWrapped (w : Wrapped) : Array Nat := w.a
@[noinline] def put (a : @* Array Nat) : Array Nat := a.set! 0 99

/--
error: `put` needs `a` unique (`@*`), but in `gotShared` the value passed may have another reference
-/
#guard_msgs in
def gotShared (n : Nat) : Array Nat × Array Nat :=
  let xs := Array.replicate n 0
  let ys := getWrapped ⟨xs, ST.Internal.Void.mk 1⟩
  (put xs, ys)

/-! A mark in the argument for a type parameter is the user's, and is kept. -/
structure Marked (α : Type) where
  a : @* α
  s : ST.Internal.Void Nat

@[noinline] def mkMarked (n : Nat) : Marked (@* Array Nat) :=
  ⟨Array.replicate n 1, ST.Internal.Void.mk 1⟩

/-- info: #[99, 1] -/
#guard_msgs in
#eval put (mkMarked 2).a

/-! A mark on a type that depends on a value still asks for a unique one. -/
structure WrappedOf (α : Type) where
  a : α
  s : ST.Internal.Void Nat

@[reducible] def ArrayIf : Bool → Type
  | true => Array Nat
  | false => Nat

@[noinline] def setIf (b : Bool) (h : b = true) (w : @* WrappedOf (ArrayIf b)) : Array Nat :=
  let q : WrappedOf (Array Nat) := cast (by rw [h]) w
  q.a.set! 0 99

/--
error: `setIf` needs `w` unique (`@*`), but in `sharedIf` the value passed may have another reference
-/
#guard_msgs in
def sharedIf (xs : Array Nat) : Array Nat :=
  setIf true rfl (⟨xs, ST.Internal.Void.mk 1⟩ : WrappedOf (Array Nat))

/-- info: #[99, 0] -/
#guard_msgs in
#eval setIf true rfl (⟨Array.replicate 2 0, ST.Internal.Void.mk 1⟩ : WrappedOf (Array Nat))

/-! A trusted primitive says nothing about a type variable that its marked parameter hides. -/
@[noinline, unique_prim] def sameIf {α : Type} (r : @*? α) : α := r

/--
error: `put` needs `a` unique (`@*`), but in `trustedShared` the value passed may have another reference
-/
#guard_msgs in
def trustedShared (n : Nat) : Array Nat × Array Nat :=
  let xs := Array.replicate n 5
  let ys := sameIf xs
  (put ys, xs)

@[noinline, unique_prim] def callOnce {α : Type} (g : Nat → α) (n : Nat) : @* Array α :=
  (Array.mkEmpty 1).push (g n)

/--
error: `put` needs `a` unique (`@*`), but in `trustedClosure` the value passed may have another reference
-/
#guard_msgs in
def trustedClosure (n : Nat) : Array Nat × Array Nat :=
  let xs := Array.replicate n 0
  let ys := callOnce (fun _ => xs) 1
  if h : 0 < ys.size then
    let y := ys[0]
    let ys := ys.set 0 #[]
    (put y, if ys.size == 1 then xs else #[])
  else (#[], #[])
