/-!
Regression tests for post-RC ownership-check false positives on ordinary non-secret loops,
arrays, constants, struct projections across branches, and scalar `Option.none` arms (issue #11).
-/

@[secret] structure SecretScalar where
  w0 : UInt64
  w1 : UInt64

@[noinline] def mkSecretScalar (n : UInt64) : @* SecretScalar := ⟨n, n ^^^ 0xff⟩
@[noinline] def consumeSecretScalar (k : @* SecretScalar) : UInt64 :=
  declassify% "test" (k.w0 + k.w1)

@[noinline] def trySecretScalar (n : Nat) : Except String (@* SecretScalar) :=
  if n == 0 then throw "zero" else pure (mkSecretScalar n.toUInt64)

def derivePub (sk : ByteArray) : Except String ByteArray := do
  let s ← trySecretScalar sk.size
  let w := consumeSecretScalar s
  return sk.push w.toUInt8

/-! Ordinary `for` loop and nested `for` loops calling a function that internally uses a secret. -/
#guard_msgs in
def loopCallingDerivePub (xs : Array ByteArray) : Except String (Array ByteArray) := do
  let mut out : Array ByteArray := #[]
  for x in xs do
    let pk ← derivePub x
    out := out.push pk
  return out

#guard_msgs in
def nestedLoopCallingDerivePub (xss : Array (Array ByteArray)) : Except String (Array ByteArray) := do
  let mut out : Array ByteArray := #[]
  for xs in xss do
    for x in xs do
      let pk ← derivePub x
      out := out.push pk
  return out

/-! `for` loops with `continue`, early `return`, `throw`, and mutable `Array` + `Nat` state. -/
#guard_msgs in
def loopEarlyReturn (xs : Array ByteArray) (limit : Nat) : Except String (Array ByteArray × Nat) := do
  let mut acc : Array ByteArray := #[]
  let mut total : Nat := 0
  for x in xs do
    if x.isEmpty then continue
    let pk ← derivePub x
    total := total + pk.size
    acc := acc.push pk
    if total > limit then
      return (acc, total)
  return (acc, total)

#guard_msgs in
def nestedLoopEarlyReturn (xss : Array (Array ByteArray)) (limit : Nat) :
    Except String (Array ByteArray × Nat) := do
  let mut acc : Array ByteArray := #[]
  let mut total : Nat := 0
  for xs in xss do
    for x in xs do
      if x.isEmpty then continue
      let pk ← derivePub x
      total := total + pk.size
      acc := acc.push pk
      if total > limit then
        return (acc, total)
  return (acc, total)

/-! Persistent closed constants used across multiple owned, borrowed, and loop sites. -/
def globalConstA : ByteArray := ByteArray.mk #[1, 2, 3, 4]
def globalConstB : ByteArray := ByteArray.mk #[0xff, 0xfe]

@[noinline] def takeOwnedBA (b : ByteArray) (n : Nat) : ByteArray := b.push n.toUInt8
@[noinline] def takeBorrowedBA (b : @& ByteArray) (n : Nat) : Nat := b.size + n
@[noinline] def takeTwoOwnedBA (a b : ByteArray) (n : Nat) : ByteArray := (a.push n.toUInt8) ++ b

#guard_msgs in
def constUsesWithSecret (n : Nat) : Except String Nat := do
  let s ← trySecretScalar n
  let w := consumeSecretScalar s
  let c := globalConstA
  let a := takeOwnedBA c n
  let b := takeBorrowedBA c n
  let d := takeTwoOwnedBA c c n
  let e := takeOwnedBA c (n + 1)
  return w.toNat + a.size + b + d.size + e.size

#guard_msgs in
def constLoopWithSecret (xs : Array Nat) : Except String Nat := do
  let mut total := 0
  for i in xs do
    let s ← trySecretScalar (i + 1)
    let w := consumeSecretScalar s
    let a := globalConstA ++ ByteArray.mk #[w.toUInt8]
    let b := a ++ globalConstB
    total := total + b.size + globalConstA.size + globalConstB.size
  return total

/-! Negative control: claiming a persistent constant as `@*` must still be rejected (`E0004`). -/
@[noinline] def takeUniqBA (b : @* ByteArray) : @* ByteArray := b.push 1

/--
error: ownership [E0004]: in `falseClaimGlobalConst`, cannot mutate, claim, or consume borrowed or persistent handle `c`
-/
#guard_msgs in
@[noinline] def falseClaimGlobalConst (_ : Nat) : @* ByteArray :=
  let c := globalConstA
  takeUniqBA (claim% "const" c)

/-! Owned struct projection `inc`'d on one branch and read after control-flow merge (`E0008` fix),
    and scalar `Option.none` arm reusing `k.privateKey` directly (`E0005` fix). -/
structure HDKeyLike where
  depth : UInt8
  chainCode : ByteArray
  publicKey : ByteArray
  privateKey : Option ByteArray

@[noinline] def consumeHDKey (k : HDKeyLike) : ByteArray := k.chainCode.push k.depth
@[noinline] def readPubKey (p : @& ByteArray) : Nat := p.size

#guard_msgs in
def childProjAcrossMerge (k : HDKeyLike) (hardened : Bool) : Except String Nat := do
  let data : ByteArray ←
    if hardened then
      match k.privateKey with
      | some sk => pure (ByteArray.mk #[0] ++ sk)
      | none => throw "no sk"
    else
      pure k.publicKey
  let s ← trySecretScalar data.size
  let w := consumeSecretScalar s
  let n := readPubKey k.publicKey
  let r := consumeHDKey k
  return w.toNat + n + r.size

#guard_msgs in
def childScalarNoneReuse (k : @& HDKeyLike) : Except String HDKeyLike := do
  let s ← trySecretScalar k.publicKey.size
  let w := consumeSecretScalar s
  let pk := k.publicKey.push w.toUInt8
  match k.privateKey with
  | none =>
    return { depth := k.depth + 1, chainCode := k.chainCode, publicKey := pk, privateKey := k.privateKey }
  | some sk =>
    return { depth := k.depth + 1, chainCode := k.chainCode, publicKey := pk, privateKey := some (sk.push 1) }

/-! Function holding a `@[secret]` value alongside ordinary loops, arrays, and constants. -/
#guard_msgs in
def secretWithOrdinaryLoop (xs : Array ByteArray) (n : Nat) : Except String (Array ByteArray) := do
  let s ← trySecretScalar n
  let w := consumeSecretScalar s
  let mut out : Array ByteArray := #[ByteArray.mk #[w.toUInt8]]
  for x in xs do
    out := out.push (takeOwnedBA x n)
  let c := globalConstA
  let a := takeOwnedBA c n
  let b := takeBorrowedBA c n
  return out.push (a.push b.toUInt8)

#guard_msgs in
def loopWithSecretInside (xs : Array ByteArray) : Except String (Array ByteArray) := do
  let mut out : Array ByteArray := #[]
  for x in xs do
    let s ← trySecretScalar x.size
    let w := consumeSecretScalar s
    out := out.push (x.push w.toUInt8)
  return out
