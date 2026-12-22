/-!
Regression tests for passing the same value to one call as both an owned and a borrowed (`@&`)
argument (issue #14). The compiler emits `inc` before the call so the value remains live for the
borrowed parameter while the owned parameter consumes one reference; the ownership check must
accept valid calls while still rejecting missing `inc` (`E0001`), `@&` + `@*` aliasing, and
non-downgradeable (`@[secret]`) handles.
-/

@[noinline] def takeBorrowAndOwned (a : @& ByteArray) (b : ByteArray) : ByteArray :=
  b.push a.size.toUInt8

@[noinline] def takeOwnedAndBorrow (a : ByteArray) (b : @& ByteArray) : ByteArray :=
  a.push b.size.toUInt8

@[noinline] def takeBorrowAndUnique (a : @& ByteArray) (b : @* ByteArray) : @* ByteArray :=
  b.push a.size.toUInt8

def constBuf : ByteArray := ByteArray.mk #[1, 2, 3, 4]

#guard_msgs in
@[noinline] def ownedAndBorrowSameOwned (x : @* ByteArray) : ByteArray :=
  takeBorrowAndOwned x x

#guard_msgs in
@[noinline] def ownedAndBorrowSameOwnedRev (x : @* ByteArray) : ByteArray :=
  takeOwnedAndBorrow x x

#guard_msgs in
@[noinline] def ownedAndBorrowSameShared (x : @* ByteArray) (y : ByteArray) : ByteArray :=
  let z := takeBorrowAndOwned y y
  x.push z.size.toUInt8

#guard_msgs in
@[noinline] def ownedAndBorrowSameBorrowed (x : @* ByteArray) (y : @& ByteArray) : ByteArray :=
  let z := takeBorrowAndOwned y y
  x.push z.size.toUInt8

#guard_msgs in
@[noinline] def ownedAndBorrowConst (x : @* ByteArray) : ByteArray :=
  let z := takeBorrowAndOwned constBuf constBuf
  x.push z.size.toUInt8

/-! Missing `inc` before an owned+borrowed call must still be caught (`E0001`). -/
/--
error: ownership [E0001]: in `ownedAndBorrowDropInc`, `x` is used after it was moved
-/
#guard_msgs in
set_option compiler.ownership.testFault "dropinc" in
@[noinline] def ownedAndBorrowDropInc (x : @* ByteArray) : ByteArray :=
  takeBorrowAndOwned x x

/-! Passing the same value as `@&` and `@*` to one call must still be rejected. -/
/--
error: `takeBorrowAndUnique` needs `b` unique (`@*`), but in `borrowAndUniqueSame` the value passed may have another reference
-/
#guard_msgs in
@[noinline] def borrowAndUniqueSame (x : @* ByteArray) : @* ByteArray :=
  takeBorrowAndUnique x x

/-! Passing a `@[secret]` (non-downgradeable) value as both owned and borrowed must still be rejected. -/
@[secret] structure SecretPair where
  a : UInt64
  b : UInt64

@[noinline] def takeSecretBorrowAndOwned (x : @& SecretPair) (y : @* SecretPair) : @* SecretPair :=
  ⟨y.a ^^^ x.a, y.b ^^^ x.b⟩

/--
error: `takeSecretBorrowAndOwned` needs `y` unique (`@*`), but in `secretBorrowAndOwnedSame` the value passed may have another reference
---
error: in `secretBorrowAndOwnedSame`, `@[secret]` value cannot be simultaneously consumed and borrowed in `takeSecretBorrowAndOwned`
-/
#guard_msgs in
@[noinline] def secretBorrowAndOwnedSame (k : @* SecretPair) : @* SecretPair :=
  takeSecretBorrowAndOwned k k
