import Lean.Compiler.LCNF.EmitC
open Lean Lean.Compiler.LCNF

/-!
`compiler.unique.elideExclusive` is off by default: a write to a `@*` array tests the reference
count, and an update of a `@*` structure starts with a guard that copies a cell another reference
holds. The option is read where the declaration is compiled, so `set_option … in` decides it for
that declaration even though C is emitted for the whole module at once. `compiler.unique.debug`
wins over it: there the update of a structure is the ordinary tested one.
-/

structure P where
  a : Nat
  b : Nat

@[noinline] def setDefault (p : @* P) (v : Nat) : @* P := { p with a := v }

set_option compiler.unique.elideExclusive true in
@[noinline] def setElide (p : @* P) (v : Nat) : @* P := { p with a := v }

set_option compiler.unique.elideExclusive true in
set_option compiler.unique.debug true in
@[noinline] def setDebug (p : @* P) (v : Nat) : @* P := { p with a := v }

/-- A cell the function allocated itself needs no guard. -/
@[noinline] def setFresh (x v : Nat) : @* P :=
  let p : P := { a := x, b := x }
  { p with a := v }

@[noinline] def putDefault (out : @* ByteArray) (b : UInt8) : @* ByteArray := out.push b

set_option compiler.unique.elideExclusive true in
@[noinline] def putElide (out : @* ByteArray) (b : UInt8) : @* ByteArray := out.push b

set_option compiler.unique.elideExclusive true in
set_option compiler.unique.debug true in
@[noinline] def putDebug (out : @* ByteArray) (b : UInt8) : @* ByteArray := out.push b

/-- The C definition of `fn` (its prototype has no parameter names, so it does not match). -/
def cBody (c fn : String) : String :=
  ((c.splitOn s!" l_{fn}(lean_object* v_").getD 1 "").splitOn "\n}\n" |>.head!

def has (s pat : String) : Bool := (s.splitOn pat).length > 1

/--
info: putDefault: unchecked push=false checked push=true
putElide: unchecked push=true checked push=false
putDebug: unchecked push=false checked push=true
-/
#guard_msgs in
#eval show CoreM Unit from do
  let c ← emitCForDecls `UniqueElideOptIn (← getLocalImpureDecls)
  for fn in ["putDefault", "putElide", "putDebug"] do
    let b := cBody c fn
    IO.println s!"{fn}: unchecked push={has b "lean_byte_array_push_unique("} checked push={has b "lean_byte_array_push("}"

/--
info: setDefault: guard=true test=false
setElide: guard=false test=false
setDebug: guard=false test=true
setFresh: guard=false test=false
-/
#guard_msgs in
#eval show CoreM Unit from do
  let c ← emitCForDecls `UniqueElideOptIn (← getLocalImpureDecls)
  for fn in ["setDefault", "setElide", "setDebug", "setFresh"] do
    let b := cBody c fn
    IO.println s!"{fn}: guard={has b "lean_ctor_ensure_exclusive("} test={has b "lean_is_exclusive("}"
