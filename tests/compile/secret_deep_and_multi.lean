/-!
Deep (3-level) nested `@[secret]` structures and multi-constructor `@[secret]` inductives:
- Dropping `Level3 → Level2 → Level1` recursively wipes `Level1`, `Level2`, and `Level3`.
- Projecting `Level1` (or `Level2`) while dropping `Level3` safely releases the held child without
  double-freeing or use-after-free, while wiping unheld enclosing layers.
- Multi-constructor `@[secret]` inductives (`SecretChoice`, `SecretOpt`) switch on `lean_obj_tag`
  (guarding scalar nullary variants with `lean_is_scalar`) and recursively wipe/release secret
  children per constructor layout, both at top level and when nested inside another `@[secret]`
  constructor (`HoldChoice`).
-/

@[secret] structure Level1 where
  a : UInt64
  b : UInt64

@[secret] structure Level2 where
  l1 : Level1
  c : UInt64

@[secret] structure Level3 where
  l2 : Level2
  d : UInt64

@[secret] inductive SecretChoice where
  | one (a : Level1) (k : UInt64)
  | two (a : Level1) (b : Level1)

@[secret] structure HoldChoice where
  ch : SecretChoice
  z : UInt64

@[secret] inductive SecretOpt where
  | empty
  | some (v : Level2)

@[secret, noinline] def dropLevel3 (x : @* Level3) : UInt64 :=
  x.d

@[secret, noinline] def readLevel1DropLevel3 (pubFlag : @pub Bool) (x : @* Level3) : UInt64 :=
  if pubFlag then 0 else x.l2.l1.a ^^^ x.l2.l1.b ^^^ x.d

@[secret, noinline] def readLevel2DropLevel3 (pubFlag : @pub Bool) (x : @* Level3) : UInt64 :=
  if pubFlag then 0 else x.l2.c ^^^ x.d

@[secret, noinline] def dropChoice (_c : @* SecretChoice) : UInt64 :=
  0

@[secret, noinline] def useChoice (pubFlag : @pub Bool) (c : @pub @* SecretChoice) : UInt64 :=
  if pubFlag then 0
  else match c with
    | .one a k => a.a ^^^ a.b ^^^ k
    | .two a _ => a.a ^^^ a.b

@[secret, noinline] def dropHoldChoice (h : @* HoldChoice) : UInt64 :=
  h.z

@[secret, noinline] def dropOpt (_o : @* SecretOpt) : UInt64 :=
  0

@[noinline] def mkLevel3 (n : UInt64) : @* Level3 :=
  { l2 := { l1 := { a := n, b := n + 1 }, c := n + 2 }, d := n + 3 }

@[noinline] def mkChoiceOne (n : UInt64) : @* SecretChoice :=
  .one { a := n, b := n + 1 } (n + 2)

@[noinline] def mkChoiceTwo (n : UInt64) : @* SecretChoice :=
  .two { a := n, b := n + 1 } { a := n + 2, b := n + 3 }

@[noinline] def mkHoldChoice (flag : Bool) (n : UInt64) : @* HoldChoice :=
  { ch := if flag then mkChoiceOne n else mkChoiceTwo n, z := n + 7 }

@[noinline] def mkOpt (flag : Bool) (n : UInt64) : @* SecretOpt :=
  if flag then .empty else .some { l1 := { a := n, b := n + 1 }, c := n + 2 }

def main : IO Unit := do
  let n := (← IO.monoNanosNow).toUInt64 % 7 + 3
  IO.println (declassify% "test" (dropLevel3 (mkLevel3 n) == n + 3))
  IO.println (declassify% "test" (readLevel1DropLevel3 false (mkLevel3 n) == (n ^^^ (n + 1) ^^^ (n + 3))))
  IO.println (declassify% "test" (readLevel1DropLevel3 true (mkLevel3 n) == 0))
  IO.println (declassify% "test" (readLevel2DropLevel3 false (mkLevel3 n) == ((n + 2) ^^^ (n + 3))))
  IO.println (declassify% "test" (dropChoice (mkChoiceOne n) == 0))
  IO.println (declassify% "test" (dropChoice (mkChoiceTwo n) == 0))
  IO.println (declassify% "test" (useChoice false (mkChoiceOne n) == (n ^^^ (n + 1) ^^^ (n + 2))))
  IO.println (declassify% "test" (useChoice false (mkChoiceTwo n) == (n ^^^ (n + 1))))
  IO.println (declassify% "test" (useChoice true (mkChoiceTwo n) == 0))
  IO.println (declassify% "test" (dropHoldChoice (mkHoldChoice true n) == n + 7))
  IO.println (declassify% "test" (dropHoldChoice (mkHoldChoice false n) == n + 7))
  IO.println (declassify% "test" (dropOpt (mkOpt true n) == 0))
  IO.println (declassify% "test" (dropOpt (mkOpt false n) == 0))
