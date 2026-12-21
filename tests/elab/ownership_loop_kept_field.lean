/-!
A `for` loop whose state is `@*` and has three mutable variables: `(keys, (sum, seen))`. On the path that
skips an item the compiled code writes only `seen` back; `keys` and `sum` stay where they are. On the
path that takes the item both are overwritten.

The ownership check takes a field out of a container when some path overwrites its slot. It used to
do so for every path, so on the skipping path `keys` was a value nobody returned, passed on or freed
(`E0007`). It now puts the field back on a path that hands the container on without writing the slot.
With two variables the loop was always accepted; with three it was refused. Nothing is printed when
it is accepted.
-/

@[secret] structure K where
  a : UInt64
  b : UInt64

@[noinline] def K.zero (_ : Unit) : @* K := ⟨0, 0⟩

/-- Fails on 13, like a scalar addition that can fail. -/
@[noinline] def add (s : @* K) (x : UInt64) : Except Unit (@* K) :=
  if x == 13 then .error () else .ok s

def run (xs : List UInt64) : Except Unit (Array UInt64) := do
  let mut keys : Array UInt64 := #[]
  let mut sum := K.zero ()
  let mut seen := false
  for x in xs do
    seen := true
    if x == 0 then continue
    match add sum x with
    | .error _ => throw ()
    | .ok s => sum := s
    keys := keys.push x
  return keys
