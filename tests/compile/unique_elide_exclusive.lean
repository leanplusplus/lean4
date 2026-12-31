/-!
End-to-end compile, C-emission, and runtime soundness tests for `#18`:
eliding `lean_is_exclusive` and copy/alloc fallbacks on `@*`-verified `ByteArray`, `Array`,
and `reset`/`reuse` paths, while preserving runtime `lean_is_exclusive` checks and copy-on-write
fallbacks on ALL non-`@*` and downgraded paths.
-/

set_option compiler.unique.elideExclusive true

/-! ## Positive `@*` Hot Paths (must emit `0` `lean_is_exclusive` and use `*_unique` helpers) -/

@[export lean_test_u18_ba_uset]
def uniqueByteArrayUset (b : @* ByteArray) (i : USize) (v : UInt8) (h : i.toNat < b.size) : @* ByteArray :=
  b.uset i v h

@[export lean_test_u18_ba_set_bang]
def uniqueByteArraySetBang (b : @* ByteArray) (i : Nat) (v : UInt8) : @* ByteArray :=
  b.set! i v

@[export lean_test_u18_ba_set]
def uniqueByteArraySet (b : @* ByteArray) (i : Nat) (v : UInt8) (h : i < b.size) : @* ByteArray :=
  b.set i v h

@[export lean_test_u18_ba_push_loop]
partial def uniqueByteArrayPushLoop (n : Nat) (b : @* ByteArray) : @* ByteArray :=
  if n == 0 then b
  else uniqueByteArrayPushLoop (n - 1) (b.push n.toUInt8)

@[export lean_test_u18_arr_uset]
def uniqueArrayUset (a : @* Array UInt64) (i : USize) (v : UInt64) (h : i.toNat < a.size) : @* Array UInt64 :=
  a.uset i v h

@[export lean_test_u18_arr_set_bang]
def uniqueArraySetBang (a : @* Array UInt64) (i : Nat) (v : UInt64) : @* Array UInt64 :=
  a.set! i v

@[export lean_test_u18_arr_push_swap_pop]
def uniqueArrayPushSwapPop (a : @* Array UInt64) (v : UInt64) : @* Array UInt64 :=
  let a := a.push v
  let a := a.swapIfInBounds 0 1
  a.pop

structure UniqueTbl where
  bytes : @* ByteArray
  mask : USize

@[export lean_test_u18_tbl_write]
def uniqueTblWrite (t : @* UniqueTbl) (i : USize) (v : UInt8) (h : (i &&& t.mask).toNat < t.bytes.size) :
    @* UniqueTbl :=
  let ⟨b, m⟩ := t
  ⟨b.uset (i &&& m) v h, m⟩

/-! ## Negative / Non-`@*` & Downgraded Paths (must retain `lean_is_exclusive` / copy-on-write) -/

@[export lean_test_u18_shared_ba_uset]
def sharedByteArrayUset (b : ByteArray) (i : USize) (v : UInt8) (h : i.toNat < b.size) : ByteArray :=
  b.uset i v h

@[export lean_test_u18_shared_ba_set_bang]
def sharedByteArraySetBang (b : ByteArray) (i : Nat) (v : UInt8) : ByteArray :=
  b.set! i v

@[export lean_test_u18_shared_arr_uset]
def sharedArrayUset (a : Array UInt64) (i : USize) (v : UInt64) (h : i.toNat < a.size) : Array UInt64 :=
  a.uset i v h

@[export lean_test_u18_shared_arr_push]
def sharedArrayPush (a : Array UInt64) (v : UInt64) : Array UInt64 :=
  a.push v

structure PlainBox where
  x : UInt64
  y : UInt64

@[export lean_test_u18_shared_struct_update]
def sharedStructUpdate (p : PlainBox) (dx : UInt64) : PlainBox :=
  { p with x := p.x + dx }

@[export lean_test_u18_downgraded_ba]
def downgradedUniqueBA (b : @* ByteArray) : ByteArray × ByteArray :=
  let b2 := b.set! 0 99
  (b, b2)

@[noinline] def retainBorrowBA (b : @& ByteArray) : ByteArray :=
  b

@[export lean_test_u18_sneak_share_ba]
def sneakShareUniqueBA (b : @* ByteArray) : ByteArray × ByteArray :=
  let alias := retainBorrowBA b
  let b2 := b.set! 0 77
  (alias, b2)

/-- Conditional `@*?` parameter may be shared at runtime: MUST NOT elide exclusivity check on input `b`. -/
@[export lean_test_u18_cond_ba_uset]
def condByteArrayUset (b : @*? ByteArray) (i : USize) (v : UInt8) (h : i.toNat < b.size) : @*? ByteArray :=
  b.uset i v h

/-- Conditional `@*?` with out-of-bounds `swapIfInBounds` returns shared input unchanged: MUST keep checks on BOTH calls. -/
@[export lean_test_u18_cond_arr_swap_oob]
def condArraySwapOob (a : @*? Array UInt64) : @*? Array UInt64 :=
  let a0 := a.swapIfInBounds 99 98
  a0.set! 0 88

/-- Fresh unique `ByteArray` aliased before `uset`: `Code.inc` kills exclusivity -> MUST keep runtime check. -/
@[export lean_test_u18_fresh_aliased_uset]
def freshAliasedUset (v : UInt8) : ByteArray × ByteArray :=
  let b := (ByteArray.emptyWithCapacity 4).push v
  if h : (0 : USize).toNat < b.size then
    (b, b.uset 0 99 h)
  else
    (b, b)

@[noinline] def mkUniqueBA (n : Nat) : @* ByteArray :=
  uniqueByteArrayPushLoop n (ByteArray.emptyWithCapacity n)

@[noinline] def mkUniqueArr (n : Nat) : @* Array UInt64 :=
  Array.replicate n 10

def main : IO Unit := do
  -- Positive `@*` ByteArray paths
  let b1 := mkUniqueBA 4
  let b1 := if h : (1 : USize).toNat < b1.size then uniqueByteArrayUset b1 1 55 h else b1
  let b1 := uniqueByteArraySetBang b1 2 66
  let b1 := if h : 3 < b1.size then uniqueByteArraySet b1 3 77 h else b1
  IO.println s!"u_ba={b1.get! 0},{b1.get! 1},{b1.get! 2},{b1.get! 3}"

  -- Positive `@*` Array paths
  let a1 := mkUniqueArr 3
  let a1 := if h : (1 : USize).toNat < a1.size then uniqueArrayUset a1 1 42 h else a1
  let a1 := uniqueArraySetBang a1 2 99
  let a1 := uniqueArrayPushSwapPop a1 123
  IO.println s!"u_arr={a1.size},{a1[0]!},{a1[1]!},{a1[2]!}"

  -- Positive `@*` UniqueTbl struct reset/reuse + ByteArray.uset
  let tbl : @* UniqueTbl := ⟨mkUniqueBA 4, 3⟩
  let tbl := if h : ((5 : USize) &&& tbl.mask).toNat < tbl.bytes.size then
    uniqueTblWrite tbl 5 88 h
  else tbl
  IO.println s!"u_tbl={tbl.bytes.get! 1},{tbl.mask}"

  -- Negative: shared ByteArray must copy-on-write without mutating original alias
  let sb : ByteArray := ByteArray.mk #[1, 2, 3, 4]
  let sb2 := if h : (0 : USize).toNat < sb.size then sharedByteArrayUset sb 0 44 h else sb
  let sb3 := sharedByteArraySetBang sb 1 55
  IO.println s!"s_ba={sb.get! 0},{sb.get! 1}|{sb2.get! 0},{sb2.get! 1}|{sb3.get! 0},{sb3.get! 1}"

  -- Negative: shared Array must copy-on-write without mutating original alias
  let sa : Array UInt64 := #[10, 20, 30]
  let sa2 := if h : (0 : USize).toNat < sa.size then sharedArrayUset sa 0 99 h else sa
  let sa3 := sharedArrayPush sa 40
  IO.println s!"s_arr={sa.size},{sa[0]!}|{sa2.size},{sa2[0]!}|{sa3.size},{sa3[3]!}"

  -- Negative: shared struct must copy-on-write without mutating original alias
  let sp : PlainBox := ⟨5, 6⟩
  let sp2 := sharedStructUpdate sp 10
  IO.println s!"s_struct={sp.x},{sp.y}|{sp2.x},{sp2.y}"

  -- Negative: downgraded `@*` ByteArray used twice must NOT mutate original
  let (d1, d2) := downgradedUniqueBA (mkUniqueBA 2)
  IO.println s!"downgraded={d1.get! 0},{d2.get! 0}"

  -- Negative: `@*` ByteArray aliased via non-lending `@&` borrow must NOT mutate alias
  let (s1, s2) := sneakShareUniqueBA (mkUniqueBA 2)
  IO.println s!"sneak={s1.get! 0},{s2.get! 0}"

  -- Negative: `@*?` conditional ByteArray / Array passed a shared value must copy-on-write
  let cb : ByteArray := ByteArray.mk #[11, 22, 33]
  let cb2 := if h : (0 : USize).toNat < cb.size then condByteArrayUset cb 0 77 h else cb
  let ca : Array UInt64 := #[11, 22, 33]
  let ca2 := condArraySwapOob ca
  IO.println s!"cond={cb.get! 0},{cb2.get! 0},{ca[0]!},{ca2[0]!}"

  -- Negative: fresh unique ByteArray aliased before `uset` must NOT corrupt original
  let (fa1, fa2) := freshAliasedUset 17
  IO.println s!"fresh_alias={fa1.get! 0},{fa2.get! 0}"
