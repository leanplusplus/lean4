/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
module

prelude
public import Init.Data.UInt.Basic

@[expose] public section

namespace CT

/--
Identity in the kernel (`rfl`); lowers to a register value barrier in C so upstream bitwise masks
cannot be folded into secret-dependent branches.

Each application stays where it is written: two barriers on the same value are not merged, and a
barrier on a constant is not moved out of the function, so nothing built on one can be folded
through it.
-/
@[never_extract, extern "lean_ct_barrier_u64"]
def barrier64 (x : UInt64) : UInt64 := x

/--
Returns `0xffff_ffff_ffff_ffff` when `bit != 0` and `0` when `bit == 0`, protected by `barrier64`.
-/
@[inline]
def mask64 (bit : UInt64) : UInt64 :=
  (0 : UInt64) - barrier64 ((bit ||| ((0 : UInt64) - bit)) >>> 63)

/--
Constant-time bitwise mux returning `a` when `m = 0xffff_ffff_ffff_ffff` and `b` when `m = 0`.
-/
@[inline]
def select64 (m a b : UInt64) : UInt64 :=
  b ^^^ (barrier64 m &&& (a ^^^ b))

/--
Constant-time 64-bit zero test returning `1` when `x == 0` and `0` otherwise.
-/
@[inline]
def isZero64 (x : UInt64) : UInt64 :=
  let d := barrier64 x
  (((d ||| ((0 : UInt64) - d)) >>> 63) ^^^ 1)

end CT

/-- Backing pointed type for `SecretBuffer`. -/
opaque SecretBufferPointed : NonemptyType

/--
Fixed-capacity byte buffer for secret material. Capacity is fixed at allocation so operations never
reallocate behind the caller's back, and its runtime finalizer zeroizes the payload before free.
-/
def SecretBuffer : Type := SecretBufferPointed.type

instance : Nonempty SecretBuffer := SecretBufferPointed.property

namespace SecretBuffer

/-- Allocates a zero-initialized `SecretBuffer` of fixed capacity `cap` bytes. -/
@[extern "lean_secret_buf_alloc", unique_prim]
opaque alloc (cap : USize) : @* SecretBuffer

/-- Returns the public fixed byte capacity of `b`. -/
@[extern "lean_secret_buf_size", unique_prim]
opaque size (b : @& SecretBuffer) : USize

/-- Reads byte `i` of `b` (returns `0` if `i >= b.size`). `i` must be public inside `@[secret]`. -/
@[extern "lean_secret_buf_uget", unique_prim]
opaque uget (b : @& SecretBuffer) (i : USize) : UInt8

/-- Overwrites byte `i` of uniquely owned `b` in place. `i` must be public inside `@[secret]`. -/
@[extern "lean_secret_buf_uset", unique_prim]
opaque uset (b : @* SecretBuffer) (i : USize) (v : UInt8) : @* SecretBuffer

/--
Constant-time bytewise equality returning `1 : UInt64` when `a` and `b` have equal size and bytes,
and `0 : UInt64` otherwise.
-/
@[extern "lean_secret_buf_ct_eq", unique_prim]
opaque ctEq (a b : @& SecretBuffer) : UInt64

/--
Zeroizes uniquely owned `b` in place and returns it. A buffer is also zeroized when its last
reference is dropped, so a `wipe` whose result is not used changes nothing that can be observed.
-/
@[extern "lean_secret_buf_wipe", unique_prim]
opaque wipe (b : @* SecretBuffer) : @* SecretBuffer

end SecretBuffer
