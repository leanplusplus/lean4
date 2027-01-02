/-!
Regression test for `@pub` tokenization:
`@pub` must NOT hijack explicit `@<ident>` terms whose identifier starts with `pub`
(such as `@publicKeyOf`, `@pubFoo`, `@pub'`, `@pub.bar`, or bare `@pub`), while continuing
to parse and enforce `@pub T` annotations in `@[secret]` declarations.
-/

def publicKeyOf {α : Type} (x : α) : α := x
def pubFoo {α : Type} (x : α) : α := x
def pub' {α : Type} (x : α) : α := x
def pub {α : Type} (x : α) : α := x

namespace pub
def bar {α : Type} (x : α) : α := x
end pub

example : Nat := @publicKeyOf Nat 1
example : Nat := @pubFoo Nat 2
example : Nat := @pub' Nat 3
example : Nat := @pub.bar Nat 4
example : Nat := @ pub Nat 6

private def takesExplicit (f : (α : Type) → α → α) : Nat := f Nat 7
example : Nat := takesExplicit @publicKeyOf
example : Nat := takesExplicit @pubFoo
example : Nat := takesExplicit @pub'
example : Nat := takesExplicit @pub.bar
example : Nat := takesExplicit @pub

-- Valid `@pub` annotations in `@[secret]` declarations still parse and enforce taint rules.
@[secret]
structure KeyPair where
  k0 : UInt64
  k1 : UInt64

@[secret]
def pubBranchOk (flag : @pub Bool) (xs : @pub (Array UInt64)) (k : @& KeyPair) : @pub Bool :=
  if flag then
    let _ := xs.size
    let _ := k.k0
    true
  else
    false

/--
error: `@[secret]` function `badPubReturn` returns a secret value as its `@pub` result; use explicit `declassify%` if the release is intended
-/
#guard_msgs in
@[secret]
def badPubReturn (k : @& KeyPair) : @pub UInt64 :=
  k.k0
