/-!
A definition that the uniqueness check rejects is not compiled. `#eval` of it, or of anything that
calls it, is an error; it does not run. Every error of the rejected definition is still reported.
-/

@[noinline] def put (b : @* ByteArray) (x : UInt8) : @* ByteArray :=
  b.push x

@[noinline] def put2 (c : @* ByteArray) (x : UInt8) : @* ByteArray :=
  c.push x

@[noinline] def mkB (n : Nat) : @* ByteArray :=
  (ByteArray.emptyWithCapacity 8).push n.toUInt8

/--
error: `put` needs `b` unique (`@*`), but in `keep` the value passed may have another reference
-/
#guard_msgs in
def keep (n : Nat) : Nat :=
  let b := mkB n
  (put b 1).size + b.size

/-! The rejected definition does not run. -/
/--
error: failed to compile definition, consider marking it as 'noncomputable' because it depends on 'keep', which is 'noncomputable'
-/
#guard_msgs in
#eval keep 2

/-! Nor does anything that calls it. -/
/--
error: failed to compile definition, consider marking it as 'noncomputable' because it depends on 'keep', which is 'noncomputable'
-/
#guard_msgs in
def callsKeep (n : Nat) : Nat :=
  keep n + 1

/--
error: failed to compile definition, consider marking it as 'noncomputable' because it depends on 'callsKeep', which is 'noncomputable'
-/
#guard_msgs in
#eval callsKeep 2

/-! Both errors of one definition are reported, not only the first. -/
/--
error: `put` needs `b` unique (`@*`), but in `keepTwo` the value passed may have another reference
---
error: `put2` needs `c` unique (`@*`), but in `keepTwo` the value passed may have another reference
-/
#guard_msgs in
def keepTwo (n : Nat) : Nat :=
  let b := mkB n
  let c := mkB n
  (put b 1).size + b.size + (put2 c 1).size + c.size

/-! A `@*` function passed as a function value: the caller is rejected and does not run. -/
def apply2 (f : ByteArray → UInt8 → ByteArray) (x : ByteArray) : ByteArray × ByteArray :=
  (f x 1, f x 2)

/--
error: `put` has a `@*` parameter and is used as a function value in `viaValue`; call it with all its arguments
-/
#guard_msgs in
def viaValue (n : Nat) : Nat :=
  let r := apply2 put (mkB n)
  r.1.size + r.2.size

/--
error: failed to compile definition, consider marking it as 'noncomputable' because it depends on 'viaValue', which is 'noncomputable'
-/
#guard_msgs in
#eval viaValue 7

/-! The rejected definition is still there for the kernel, and accepted code still runs. -/
example : keep 0 = keep 0 := rfl

/-- info: 2 -/
#guard_msgs in
#eval (put (mkB 1) 2).size

/-- info: 3 -/
#guard_msgs in
#eval mkB 3 |>.toList.head!
