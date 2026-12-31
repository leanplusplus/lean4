/-!
Program 81 of `script/uniqueness/fuzz-rows 1004 100`, as generated. It was accepted and, run,
handed `bump` a buffer with two references.

`cs.modify i (·.bumpBuf)` takes row `i` out of its slot and hands it on as unique. `r2` was read
from the same slot before, and its `@*` field `buf` is used after the store, so the row that is
handed on has a part with another holder. The first check counted the holders of the row only,
not of its parts (`takeElement`). `unique_take_element_part.lean` has the reduced form.
-/

@[noinline] def mk (n : Nat) : @* Array Nat := Array.replicate n 7
@[inline] def bump (xs : @* Array Nat) (i : Nat) : @* Array Nat := (dbgTraceIfShared "manual" xs).set! i 0
@[inline] def bumpCall (xs : @* Array Nat) (i : Nat) : @* Array Nat := (dbgTraceIfShared "manual" xs).set! i 0
structure RowF where
  buf : @* Array Nat
  other : Array Nat
instance : Inhabited RowF := ⟨{ buf := #[], other := #[] }⟩
@[inline] def RowF.bumpBuf (c : @* RowF) : @* RowF := { c with buf := bump c.buf 0 }
@[inline] def RowF.steal (c : @* RowF) : @* Array Nat := c.buf
@[inline] def bumpRowsF (cs : @* Array (@* RowF)) : @* Array (@* RowF) := cs.map (·.bumpBuf)
@[inline] def mkRowF (n : Nat) : @* RowF := { buf := mk (n + 1), other := mk (n + 2) }
@[inline] def rowsF (n : Nat) : @* Array (@* RowF) := ((Array.mkEmpty 3).push (mkRowF n)).push (mkRowF (n + 1)) |>.push (mkRowF (n + 2))

/--
error: `RowF.bumpBuf` needs `c` unique (`@*`), but in `f81` the value passed may have another reference

Note: `RowF.bumpBuf` is named 2 times in this declaration, and the compiled code does not say which of them this is. The first is shown.
---
error: `bump` needs `xs` unique (`@*`), but in `f81` the value passed may have another reference
---
error: the result of `bump` is declared unique (`@*`), but in `f81` it may have another reference
---
error: the result of `RowF.bumpBuf` is declared unique (`@*`), but in `f81` it may have another reference

Note: `RowF.bumpBuf` is named 2 times in this declaration, and the compiled code does not say which of them this is. The first is shown.
-/
#guard_msgs in
@[inline] def f81 (cs : @* Array (@* RowF)) (s : Array Nat) (i j : Nat) : Nat :=
  let cs := cs.swapIfInBounds i j
  let r1 := cs[i]!
  let cs := cs.modify i (·.bumpBuf)
  match cs[i]? with
  | none => 0
  | some r2 =>
    let cs := cs.modify i (·.bumpBuf)
    let cs := cs.set! i (mkRowF (i + 4))
    s.size + cs.size + r2.buf.size

/--
error: failed to compile definition, consider marking it as 'noncomputable' because it depends on 'f81', which is 'noncomputable'
-/
#guard_msgs in
@[noinline] def g81 (n i j : Nat) : Nat :=
  let s := mk (n + 3)
  f81 (rowsF n) s i j + s.size
