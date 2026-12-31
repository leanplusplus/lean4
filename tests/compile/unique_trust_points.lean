/-!
A wrong uniqueness promise about an array must cost a copy, never a wrong value.

`@*` is trusted without proof at `claim%` and at `@[export]`/`@[extern]` boundaries. By default the
generated code still tests the reference count before it writes to an array in place, so each of
the programs below, which breaks a promise, must print the same values as the interpreter.
-/

@[noinline] def mkBytes (n : Nat) : @* ByteArray := (ByteArray.emptyWithCapacity 8).push n.toUInt8

/-! A false `claim%` on a value that a reference still holds. -/

@[noinline] def put (out : @* ByteArray) (b : UInt8) : @* ByteArray := out.push b

@[noinline] def falseClaim (n : Nat) : IO (List UInt8 × List UInt8) := do
  let r ← IO.mkRef (mkBytes n)
  let buf ← r.get
  let a := put (claim% "read from ref" buf) 1
  return (a.toList, (← r.get).toList)

/-! A `@*` function exported to C and imported again without the mark. -/

@[export unique_trust_points_put]
def putExp (out : @* ByteArray) (b : UInt8) : @* ByteArray := out.push b
@[extern "unique_trust_points_put"]
opaque putExt (out : ByteArray) (b : UInt8) : ByteArray

@[noinline] def launderArray (n : Nat) : List UInt8 × List UInt8 × List UInt8 :=
  let x := mkBytes n
  ((putExt x 1).toList, (putExt x 2).toList, x.toList)

def main (args : List String) : IO Unit := do
  let n := 7 + args.length
  IO.println (repr (← falseClaim n))
  IO.println (repr (launderArray n))
