/-!
`Array.modify` takes an element out of its slot, and the check then lets the element be unique
(`takeElement`). That holds only if nothing else holds a part of the element. A `@*` field read
out of the element before the store is such a holder: the compiler merges an earlier read of the
same slot with the one `modify` makes, so the field of the earlier read is a field of the element
that is handed on.

`fieldKept` used to pass the first check: only the element itself was counted, not its parts.
Run, `bump` was handed a buffer with two references (`fuzz-rows`, seed 1004, program 81).
-/

@[noinline] def mk (n : Nat) : @* Array Nat := Array.replicate n 7
@[noinline] def bump (xs : @* Array Nat) (i : Nat) : @* Array Nat :=
  (dbgTraceIfShared "manual" xs).set! i 0
structure RowF where
  buf : @* Array Nat
  other : Array Nat
instance : Inhabited RowF := ⟨{ buf := #[], other := #[] }⟩
@[noinline] def RowF.bumpBuf (c : @* RowF) : @* RowF := { c with buf := bump c.buf 0 }
@[noinline] def mkRowF (n : Nat) : @* RowF := { buf := mk (n + 1), other := mk (n + 2) }
@[noinline] def rowsF (n : Nat) : @* Array (@* RowF) :=
  ((Array.mkEmpty 3).push (mkRowF n)).push (mkRowF (n + 1)) |>.push (mkRowF (n + 2))

/--
error: `RowF.bumpBuf` needs `c` unique (`@*`), but in `fieldKept` the value passed may have another reference
-/
#guard_msgs in
@[noinline] def fieldKept (cs : @* Array (@* RowF)) (i : Nat) : Nat :=
  match cs[i]? with
  | none => 0
  | some r =>
    let cs := cs.modify i RowF.bumpBuf
    cs.size + r.buf.size

/-! The `@*` field read before the element is taken, and dead by then. -/
@[noinline] def fieldReadBefore (cs : @* Array (@* RowF)) (i : Nat) : Nat :=
  match cs[i]? with
  | none => 0
  | some r =>
    let n := r.buf.size
    let cs := cs.modify i RowF.bumpBuf
    cs.size + n

/-- info: 6 -/
#guard_msgs in
#eval fieldReadBefore (rowsF 2) 0

/-! `modify` alone. -/
@[noinline] def modifyOnly (cs : @* Array (@* RowF)) (i : Nat) : Nat :=
  (cs.modify i RowF.bumpBuf).size

/-- info: 3 -/
#guard_msgs in
#eval modifyOnly (rowsF 2) 0
