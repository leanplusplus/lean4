/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
module

prelude
public import Init.Data.Array.Basic
public import Init.Data.UInt.Basic
public import Init.Data.Array.Lemmas
import Init.Omega

@[expose] public section

/--
A fixed-length array of `n` elements of type `α`.

At the specification level, `FixedArray α n` wraps an `Array α` with a proof `data.size = n`,
so `#eval`, proofs, and escaping code work identically to `Array`.
When a local `FixedArray α N` (with compile-time constant `1 ≤ N ≤ 1024` and scalar or
`@[value_type]` element type) does not escape its defining function, `EmitC` lowers the linear
chain from `FixedArray.replicate` through `FixedArray.set`/`setU32` and loop join points directly
to a freestanding C99 stack array (`T _fa_0[N];`) with in-place updates and zero heap allocation.
-/
structure FixedArray (α : Type u) (n : Nat) where
  /-- Backing array holding exactly `n` elements. -/
  data : Array α
  /-- Compile-time length invariant. -/
  size_eq : data.size = n

namespace FixedArray

/-- Creates a `FixedArray α n` initialized with `n` copies of `init`. -/
@[never_extract, noinline, unique_prim]
def replicate {α : Type u} (n : Nat) (init : α) : @* FixedArray α n :=
  { data := Array.replicate n init, size_eq := Array.size_replicate }

/-- Reads element `i` using the compile-time proof `i < n`. -/
@[noinline, unique_prim]
def get {α : Type u} {n : Nat} (a : @& FixedArray α n) (i : Nat)
    (h : i < n := by first | decide | omega) : α :=
  a.data[i]'(a.size_eq.symm ▸ h)

/-- Reads element `i : UInt32` using the compile-time proof `i.toNat < n`. -/
@[noinline, unique_prim]
def getU32 {α : Type u} {n : Nat} (a : @& FixedArray α n) (i : UInt32)
    (h : i.toNat < n := by first | decide | omega) : α :=
  a.data[i.toNat]'(a.size_eq.symm ▸ h)

/-- Reads element `i`, returning `default` if out of bounds. -/
@[noinline, unique_prim]
def getD {α : Type u} {n : Nat} (a : @& FixedArray α n) (i : Nat) (default : α) : α :=
  if h : i < n then a.data[i]'(a.size_eq.symm ▸ h) else default

/-- Replaces element `i` with `v`, consuming and returning the unique `FixedArray`. -/
@[noinline, unique_prim]
def set {α : Type u} {n : Nat} (a : @* FixedArray α n) (i : Nat) (v : α)
    (h : i < n := by first | decide | omega) : @* FixedArray α n :=
  { data := a.data.set i v (a.size_eq.symm ▸ h), size_eq := by rw [Array.size_set]; exact a.size_eq }

/-- Replaces element `i : UInt32` with `v`, consuming and returning the unique `FixedArray`. -/
@[noinline, unique_prim]
def setU32 {α : Type u} {n : Nat} (a : @* FixedArray α n) (i : UInt32) (v : α)
    (h : i.toNat < n := by first | decide | omega) : @* FixedArray α n :=
  { data := a.data.set i.toNat v (a.size_eq.symm ▸ h), size_eq := by rw [Array.size_set]; exact a.size_eq }

end FixedArray
