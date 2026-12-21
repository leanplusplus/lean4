/-!
End-to-end runtime, C-emission, and `-O3` x86-64 disassembly test suite for stack-allocated
`@[secret]` zeroization (`LEAN_STACK_CTOR` + `lean_memzero_explicit` surviving Clang `-O3` DSE).
-/

@[secret]
structure SecFe where
  a0 : UInt64
  a1 : UInt64
  a2 : UInt64
  a3 : UInt64

@[noinline, secret]
def secFeCtEq (a b : @& SecFe) : UInt64 :=
  let d := (a.a0 ^^^ b.a0) ||| (a.a1 ^^^ b.a1) ||| (a.a2 ^^^ b.a2) ||| (a.a3 ^^^ b.a3)
  declassify% "eq" (CT.isZero64 d)

/-- Non-escaping `@[secret] SecFe` allocated on the C stack (`0` `lean_alloc_ctor`, `0` `mi_free`)
and explicitly zeroized (`4 × movq $0` + `#APP` memory barrier) before `retq`. -/
@[export lean_test_secret_stack_temp_eq, noinline, secret]
def secretStackTempEq (x0 x1 x2 x3 y0 y1 y2 y3 mask : UInt64) : UInt64 :=
  let tmpA : @* SecFe := ⟨x0 ^^^ mask, x1 ^^^ mask, x2 ^^^ mask, x3 ^^^ mask⟩
  let tmpB : @* SecFe := ⟨y0, y1, y2, y3⟩
  secFeCtEq tmpA tmpB

/-- Escaping `@* SecFe` must remain heap-allocated (`lean_alloc_ctor`). -/
@[export lean_test_secret_escape_heap, noinline, secret]
def secretEscapeHeap (x0 x1 x2 x3 : UInt64) : @* SecFe :=
  ⟨x0, x1, x2, x3⟩

/-- Owned `@* SecFe` parameter continues to wipe via `lean_wipe_free_ctor` before `mi_free`. -/
@[export lean_test_secret_consume_heap, noinline, secret]
def secretConsumeHeap (x : @* SecFe) : UInt64 :=
  declassify% "sum" (x.a0 + x.a1 + x.a2 + x.a3)

def main : IO Unit := do
  let eq1 := secretStackTempEq 10 20 30 40 (10 ^^^ 0xaa) (20 ^^^ 0xaa) (30 ^^^ 0xaa) (40 ^^^ 0xaa) 0xaa
  let eq0 := secretStackTempEq 10 20 30 40 10 20 30 41 0
  let h := secretEscapeHeap 1 2 3 4
  let s := secretConsumeHeap h
  IO.println s!"stack_eq_hit={eq1}"
  IO.println s!"stack_eq_miss={eq0}"
  IO.println s!"heap_consume_sum={s}"
