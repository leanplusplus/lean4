/-!
Regression tests for `leanplusplus/lean4#25`:
`ExpandResetReuse.collectUniqueResets` must downgrade variables (and their projected `oproj`
children) passed to non-lending `.fap` borrows, `.pap` captures, indirect closure calls, or
aliasing/mixed join-point `.jmp`s, while preserving zero-check in-place `reset`/`reuse` on
genuinely unaliased `@*` struct updates (including after lending `@&` borrows, all-unique
join points, and single-owner `oproj` handoffs).
-/

structure PlainBox where
  x : UInt64
  y : UInt64

structure OuterBox where
  inner : @* PlainBox
  tag : UInt64

@[noinline] def mkUniqueBox (x y : UInt64) : @* PlainBox :=
  ⟨x, y⟩

@[noinline] def mkUniqueOuter (x y tag : UInt64) : @* OuterBox :=
  ⟨⟨x, y⟩, tag⟩

@[noinline] def retainBox (p : @& PlainBox) : PlainBox :=
  p

@[noinline] def retainOuter (o : @& OuterBox) : OuterBox :=
  o

@[noinline] def readBox (p : @& PlainBox) : UInt64 :=
  p.x + p.y

@[noinline] def useCapturedBox (p : PlainBox) (k : UInt64) : UInt64 :=
  p.x + k

/-! ## Negative / Soundness Controls (must keep `lean_is_exclusive` + copy fallback) -/

/-- Exact `#25` repro: non-lending `@&` borrow retains `p` before struct update. -/
@[export lean_test_u25_sneak_box_reset]
def sneakBoxReset (p : @* PlainBox) : PlainBox × PlainBox :=
  let a := retainBox p
  (a, { p with x := p.x + 10 })

/-- Nested `@*` field projected from parent retained by non-lending `@&` borrow. -/
@[export lean_test_u25_sneak_nested_reset]
def sneakNestedBoxReset (o : @* OuterBox) : OuterBox × PlainBox :=
  let a := retainOuter o
  if a.tag == 0 then
    (a, ⟨0, 0⟩)
  else
    let inner := o.inner
    (a, { inner with x := inner.x + 10 })

/-- Closure capture (`.pap`) retaining `p` before struct update. -/
@[export lean_test_u25_sneak_pap_reset]
def sneakPapBoxReset (p : @* PlainBox) : (UInt64 → UInt64) × PlainBox :=
  let f := useCapturedBox p
  (f, { p with x := p.x + 10 })

/-- Join point merging a shared branch with a `@*` branch. -/
@[export lean_test_u25_sneak_mixed_jp_reset]
def sneakMixedJpReset (flag : Bool) (shared : PlainBox) (uniq : @* PlainBox) : PlainBox :=
  let p := if flag then shared else uniq
  { p with x := p.x + 10 }

/-- Join point where one branch retains `p` via non-lending `@&` borrow before `p` is updated. -/
@[export lean_test_u25_sneak_branch_retain_jp]
def sneakBranchRetainJp (flag : Bool) (p : @* PlainBox) : Option PlainBox × PlainBox :=
  let retained := if flag then some (retainBox p) else none
  (retained, { p with x := p.x + 10 })

/-- Indirect closure call (`.fvar`) retaining `p` before struct update. -/
@[export lean_test_u25_sneak_closure_call_reset]
def sneakIndirectClosureReset (f : PlainBox → PlainBox) (p : @* PlainBox) : PlainBox × PlainBox :=
  let a := f p
  (a, { p with x := p.x + 10 })

/-! ## Positive Controls (must elide `lean_is_exclusive` and `lean_alloc_ctor`) -/

/-- Direct unaliased `@*` struct update: in-place mutation without exclusivity check. -/
@[export lean_test_u25_unique_box_update]
def uniqueBoxUpdate (p : @* PlainBox) (dx : UInt64) : @* PlainBox :=
  { p with x := p.x + dx }

/-- Read-only lending `@&` borrow before `@*` struct update still resets in place. -/
@[export lean_test_u25_unique_lending_then_update]
def uniqueBoxLendingBorrowThenUpdate (p : @* PlainBox) : @* PlainBox :=
  let s := readBox p
  { p with x := s + 10 }

/-- Join point where every incoming branch passes a distinct `@*` struct. -/
@[export lean_test_u25_unique_jp_update]
def uniqueBranchJpUpdate (flag : Bool) (a : @* PlainBox) (b : @* PlainBox) : @* PlainBox :=
  let p := if flag then a else b
  { p with x := p.x + 10 }

/-- Single-owner `oproj` handoff when outer `@*` struct is dropped cleanly. -/
@[export lean_test_u25_unique_nested_handoff]
def uniqueNestedHandoffUpdate (o : @* OuterBox) : @* PlainBox :=
  { o.inner with x := o.inner.x + o.tag }

def main : IO Unit := do
  -- Negative controls: retained aliases MUST stay 5 while updated boxes become 15.
  let (a1, b1) := sneakBoxReset (mkUniqueBox 5 6)
  IO.println s!"sneak_box=({a1.x},{b1.x})"

  let (o2, b2) := sneakNestedBoxReset (mkUniqueOuter 5 6 99)
  IO.println s!"sneak_nested=({o2.inner.x},{b2.x})"

  let (f3, b3) := sneakPapBoxReset (mkUniqueBox 5 6)
  IO.println s!"sneak_pap=({f3 0},{b3.x})"

  let shared4 : PlainBox := ⟨5, 6⟩
  let b4 := sneakMixedJpReset true shared4 (mkUniqueBox 20 30)
  let b4u := sneakMixedJpReset false shared4 (mkUniqueBox 5 6)
  IO.println s!"sneak_mixed_jp=({shared4.x},{b4.x})|uniq={b4u.x}"

  let (r5, b5) := sneakBranchRetainJp true (mkUniqueBox 5 6)
  let rx5 := match r5 with | some bx => bx.x | none => 0
  IO.println s!"sneak_branch_retain=({rx5},{b5.x})"

  let (a6, b6) := sneakIndirectClosureReset (fun x => x) (mkUniqueBox 5 6)
  IO.println s!"sneak_closure=({a6.x},{b6.x})"

  -- Positive controls: in-place updates produce exact results.
  let u1 := uniqueBoxUpdate (mkUniqueBox 5 6) 10
  IO.println s!"unique_box=({u1.x},{u1.y})"

  let u2 := uniqueBoxLendingBorrowThenUpdate (mkUniqueBox 5 6)
  IO.println s!"unique_lending=({u2.x},{u2.y})"

  let u3t := uniqueBranchJpUpdate true (mkUniqueBox 5 6) (mkUniqueBox 20 30)
  let u3f := uniqueBranchJpUpdate false (mkUniqueBox 5 6) (mkUniqueBox 20 30)
  IO.println s!"unique_jp=({u3t.x},{u3f.x})"

  let u4 := uniqueNestedHandoffUpdate (mkUniqueOuter 5 6 10)
  IO.println s!"unique_nested_handoff=({u4.x},{u4.y})"
