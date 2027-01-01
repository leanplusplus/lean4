import Init.Data.FixedArray

/-!
Native compile+run tests for secret container wipe & `FixedArray` secret guards from REVIEW-ergonomics-v5:
- Blocker 4: dropping `Prod`, `Option`, and `Array` holding `@[secret]` wipes secret children before freeing
- Blocker 5: multi-field `@[secret]` in `FixedArray` is NOT lowered to an unwiped stack `_fa_0[8]`
- Blocker 6: single-field `@[secret]` in `FixedArray` is NOT lowered to an unwiped stack `uint64_t _fa_0[8]`
-/

@[secret] structure K where
  a : UInt64
  b : UInt64

@[secret] structure K1 where
  a : UInt64

@[noinline] def mkP (n : UInt64) : @* ((@* K) × UInt64) := (⟨n * 2, n + 1⟩, 3)
@[noinline] def dropPair (n : UInt64) : UInt64 := (mkP n).2

@[noinline] def mkOpt (n : UInt64) : @* Option (@* K) :=
  if n > 50 then none else some ⟨n, n + 1⟩
@[noinline] def dropOpt (n : UInt64) : UInt64 :=
  if (mkOpt n).isSome then 1 else 2

@[noinline] def mkArr (n : UInt64) : @* Array (@* K) :=
  #[⟨n, n + 7⟩, ⟨n * 3, n * 5⟩]
@[noinline] def dropArr (n : UInt64) : UInt64 :=
  (mkArr n).size.toUInt64

@[noinline] def dropLocal (n : UInt64) : UInt64 :=
  let k : @* K := ⟨n, n * 7⟩
  declassify% "x" (k.a ^^^ k.b)

@[noinline] def faMultiSecret (n : UInt64) : UInt64 :=
  let a := FixedArray.replicate 8 (⟨0, 0⟩ : K)
  let a := a.setU32 0 ⟨n, n + 1⟩
  declassify% "t" ((a.getU32 0).a)

@[noinline] def faSingleSecret (n : UInt64) : UInt64 :=
  let a := FixedArray.replicate 8 (⟨0⟩ : K1)
  let a := a.setU32 0 ⟨n⟩
  let a := a.setU32 3 ⟨n * 5⟩
  declassify% "t" ((a.getU32 0).a + (a.getU32 3).a)

def main (args : List String) : IO Unit := do
  let n := args.length.toUInt64 + 4
  IO.println s!"{dropPair n} {dropOpt n} {dropArr n} {dropLocal n} {faMultiSecret n} {faSingleSecret n}"
