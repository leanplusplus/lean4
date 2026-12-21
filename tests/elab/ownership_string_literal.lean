/-!
With `compiler.extract_closed false` a string literal stays in the body: the compiled code allocates it
(`lean_mk_string_unchecked`), owns it, and frees it with a `dec` once it is done. The ownership check
modelled every literal as a persistent constant that the code borrows, so that `dec` was a free of a
reference the code did not own (`E0002`) whenever the check tracked the body, as it does for
`dbgTraceIfShared`. Nothing is printed when it is accepted.
-/
set_option compiler.extract_closed false

@[noinline] def traced (x : Array Nat) : Array Nat :=
  dbgTraceIfShared "shared" x

@[noinline] def tracedRows (m : Array (Array Nat)) : Array (Array Nat) :=
  m.map (fun row => (dbgTraceIfShared "row shared" row).modify 0 (· + 1))

@[noinline] def twoLiterals (x : Array Nat) : Array Nat :=
  dbgTraceIfShared "first" (dbgTraceIfShared "second" x)

/-- The literal handed on, not freed. -/
@[noinline] def handedOn (x : Array Nat) : String × Array Nat :=
  ("kept", dbgTraceIfShared "shared" x)

/-! A `Nat` literal too big for a scalar is an object the code owns in the same way. -/

@[noinline] def bigNat (x : Array Nat) : Nat × Array Nat :=
  (18446744073709551617, dbgTraceIfShared "shared" x)

@[noinline] def bigNatFreed (x : Array Nat) : Array Nat :=
  dbgTraceIfShared (toString 18446744073709551617) x
