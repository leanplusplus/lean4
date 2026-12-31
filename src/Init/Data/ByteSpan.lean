/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
module

prelude
public import Init.Data.ByteArray.Basic
public import Init.Data.String.Basic
public import Init.Data.UInt.Basic
public import Init.Data.UInt.Lemmas
public import Init.Data.Repr
public import Init.While
import Init.Omega

@[expose] public section

/--
A pure, zero-copy view `[off, off + len)` into an external borrowed `ByteArray`.

Because `ByteSpan` contains zero object pointers and only two `USize` scalar fields,
`compiler.unboxScalars` automatically unboxes `ByteSpan`, `Option ByteSpan`,
`Option (UInt64 × ByteSpan)`, `Option (ByteSpan × ByteSpan)`, and `ByteSpan × USize` across
call/return boundaries with zero heap allocation. Pass the backing `(b : @& ByteArray)` as a
borrowed argument to read or compare spans without copying or incrementing reference counts.
-/
structure ByteSpan where
  /-- Starting byte offset into the backing `ByteArray`. -/
  off : USize
  /-- Length of the span in bytes. -/
  len : USize
  deriving Inhabited, BEq, DecidableEq, Repr

namespace ByteSpan

theorem usize_toNat_le_size (b : ByteArray) : (b.usize).toNat ≤ b.size := by
  simp only [ByteArray.usize, Nat.toUSize_eq, USize.toNat_ofNat']
  exact Nat.mod_le b.size USize.size

theorem uget_base_add_lt
    {b : ByteArray} {off relOff k j : USize}
    (hk : k ≤ b.usize)
    (hoff : off ≤ b.usize - k)
    (hrel : relOff ≤ (b.usize - k) - off)
    (hj : j.toNat < k.toNat) :
    (off + relOff + j).toNat < b.size := by
  have hk' : k.toNat ≤ (b.usize).toNat := USize.le_iff_toNat_le.mp hk
  have hsub1 : (b.usize - k).toNat = (b.usize).toNat - k.toNat :=
    USize.toNat_sub_of_le b.usize k hk
  have hoff' : off.toNat ≤ (b.usize).toNat - k.toNat := by
    rw [← hsub1]; exact USize.le_iff_toNat_le.mp hoff
  have hsub2 : ((b.usize - k) - off).toNat = (b.usize).toNat - k.toNat - off.toNat := by
    rw [USize.toNat_sub_of_le (b.usize - k) off hoff, hsub1]
  have hrel' : relOff.toNat ≤ (b.usize).toNat - k.toNat - off.toNat := by
    rw [← hsub2]; exact USize.le_iff_toNat_le.mp hrel
  have hsz : (b.usize).toNat < USize.size := USize.toNat_lt_size b.usize
  have hsum_lt : off.toNat + relOff.toNat + j.toNat < USize.size := by omega
  have hadd1 : (off + relOff).toNat = off.toNat + relOff.toNat := by
    rw [USize.toNat_add, ← USize.size_eq_two_pow, Nat.mod_eq_of_lt (by omega)]
  have hadd2 : (off + relOff + j).toNat = off.toNat + relOff.toNat + j.toNat := by
    rw [USize.toNat_add, hadd1, ← USize.size_eq_two_pow, Nat.mod_eq_of_lt hsum_lt]
  have hlt_usize : (off + relOff + j).toNat < (b.usize).toNat := by omega
  exact Nat.lt_of_lt_of_le hlt_usize (usize_toNat_le_size b)

theorem uget_off_add_lt
    {b : ByteArray} {off k j : USize}
    (hk : k ≤ b.usize)
    (hoff : off ≤ b.usize - k)
    (hj : j.toNat < k.toNat) :
    (off + j).toNat < b.size := by
  have h0 : (0 : USize) ≤ (b.usize - k) - off := USize.zero_le
  have h := uget_base_add_lt hk hoff h0 hj
  simpa only [USize.add_zero] using h

/-- An empty `ByteSpan` at offset `0` of length `0`. -/
@[inline]
def empty : ByteSpan :=
  { off := 0, len := 0 }

/-- Returns a `ByteSpan` covering the entire borrowed `ByteArray` `[0, b.usize)`. -/
@[inline]
def whole (b : @& ByteArray) : ByteSpan :=
  { off := 0, len := b.usize }

/-- Returns the byte length of `s`. -/
@[inline]
def size (s : @& ByteSpan) : USize :=
  s.len

/-- Returns `true` when `s` contains zero bytes. -/
@[inline]
def isEmpty (s : @& ByteSpan) : Bool :=
  s.len == 0

/-- Returns `s.off + s.len`, saturating at `USize.max` on unsigned overflow. -/
@[inline]
def endOff (s : @& ByteSpan) : USize :=
  let e := s.off + s.len
  if e < s.off then (0 : USize) - 1 else e

/--
Returns a sub-span starting at relative offset `relOff` of length at most `subLen`,
clamped safely against `s.len` and unsigned `USize` overflow.
-/
@[inline]
def slice (s : @& ByteSpan) (relOff subLen : USize) : ByteSpan :=
  if relOff < s.len then
    let newOff := s.off + relOff
    if newOff < s.off then
      empty
    else
      let avail := s.len - relOff
      let n := if subLen < avail then subLen else avail
      let maxNoWrap := ((0 : USize) - 1) - newOff
      let n := if n ≤ maxNoWrap then n else maxNoWrap
      { off := newOff, len := n }
  else
    let e := s.off + s.len
    if e < s.off then empty else { off := e, len := 0 }

/-- Constructs a `ByteSpan` `[off, off + len)` clamped safely to `[0, b.usize]`. -/
@[inline]
def ofOffLen (b : @& ByteArray) (off len : USize) : ByteSpan :=
  slice (whole b) off len

/-- Drops the first `n` bytes of `s`, clamped safely to `s.len`. -/
@[inline]
def drop (s : @& ByteSpan) (n : USize) : ByteSpan :=
  if n < s.len then
    let newOff := s.off + n
    if newOff < s.off then
      empty
    else
      { off := newOff, len := s.len - n }
  else
    let e := s.off + s.len
    if e < s.off then empty else { off := e, len := 0 }

/-- Takes at most the first `n` bytes of `s`, clamped to `s.len`. -/
@[inline]
def take (s : @& ByteSpan) (n : USize) : ByteSpan :=
  { off := s.off, len := if n < s.len then n else s.len }

/--
Splits `s` into `(head, rest)` of exact byte length `n` and remaining `s.len - n`,
or returns `none` if `s` has fewer than `n` bytes (or `s.off + n` overflows `USize`).
Unboxes under `compiler.unboxScalars` (`5` scalar leaves, `0` heap allocations).
-/
@[inline]
def take? (s : @& ByteSpan) (n : USize) : Option (ByteSpan × ByteSpan) :=
  if n ≤ s.len then
    let newOff := s.off + n
    if newOff < s.off then
      none
    else
      some ({ off := s.off, len := n }, { off := newOff, len := s.len - n })
  else
    none

/-- Reads a `UInt8` at relative byte offset `relOff` within `s`, returning `0` if out of bounds. -/
@[inline]
def getU8 (b : @& ByteArray) (s : @& ByteSpan) (relOff : USize) : UInt8 :=
  if relOff < s.len then
    let sz := b.usize
    if h1 : (1 : USize) ≤ sz then
      let lim := sz - 1
      if h2 : s.off ≤ lim then
        if h3 : relOff ≤ lim - s.off then
          b.uget (s.off + relOff + 0) (uget_base_add_lt h1 h2 h3 (by simp))
        else 0
      else 0
    else 0
  else 0

/-- Reads a little-endian `UInt16` at relative byte offset `relOff` within `s`, returning `0` if out of bounds. -/
@[inline]
def getU16LE (b : @& ByteArray) (s : @& ByteSpan) (relOff : USize) : UInt16 :=
  if (2 : USize) ≤ s.len && relOff ≤ s.len - 2 then
    let sz := b.usize
    if h1 : (2 : USize) ≤ sz then
      let lim := sz - 2
      if h2 : s.off ≤ lim then
        if h3 : relOff ≤ lim - s.off then
          let base := s.off + relOff
          let b0 := (b.uget (base + 0) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt16
          let b1 := (b.uget (base + 1) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt16
          b0 ||| (b1 <<< 8)
        else 0
      else 0
    else 0
  else 0

/-- Reads a big-endian `UInt16` at relative byte offset `relOff` within `s`, returning `0` if out of bounds. -/
@[inline]
def getU16BE (b : @& ByteArray) (s : @& ByteSpan) (relOff : USize) : UInt16 :=
  if (2 : USize) ≤ s.len && relOff ≤ s.len - 2 then
    let sz := b.usize
    if h1 : (2 : USize) ≤ sz then
      let lim := sz - 2
      if h2 : s.off ≤ lim then
        if h3 : relOff ≤ lim - s.off then
          let base := s.off + relOff
          let b0 := (b.uget (base + 0) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt16
          let b1 := (b.uget (base + 1) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt16
          (b0 <<< 8) ||| b1
        else 0
      else 0
    else 0
  else 0

/-- Reads a little-endian `UInt32` at relative byte offset `relOff` within `s`, returning `0` if out of bounds. -/
@[inline]
def getU32LE (b : @& ByteArray) (s : @& ByteSpan) (relOff : USize) : UInt32 :=
  if (4 : USize) ≤ s.len && relOff ≤ s.len - 4 then
    let sz := b.usize
    if h1 : (4 : USize) ≤ sz then
      let lim := sz - 4
      if h2 : s.off ≤ lim then
        if h3 : relOff ≤ lim - s.off then
          let base := s.off + relOff
          let b0 := (b.uget (base + 0) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt32
          let b1 := (b.uget (base + 1) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt32
          let b2 := (b.uget (base + 2) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt32
          let b3 := (b.uget (base + 3) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt32
          b0 ||| (b1 <<< 8) ||| (b2 <<< 16) ||| (b3 <<< 24)
        else 0
      else 0
    else 0
  else 0

/-- Reads a big-endian `UInt32` at relative byte offset `relOff` within `s`, returning `0` if out of bounds. -/
@[inline]
def getU32BE (b : @& ByteArray) (s : @& ByteSpan) (relOff : USize) : UInt32 :=
  if (4 : USize) ≤ s.len && relOff ≤ s.len - 4 then
    let sz := b.usize
    if h1 : (4 : USize) ≤ sz then
      let lim := sz - 4
      if h2 : s.off ≤ lim then
        if h3 : relOff ≤ lim - s.off then
          let base := s.off + relOff
          let b0 := (b.uget (base + 0) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt32
          let b1 := (b.uget (base + 1) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt32
          let b2 := (b.uget (base + 2) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt32
          let b3 := (b.uget (base + 3) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt32
          (b0 <<< 24) ||| (b1 <<< 16) ||| (b2 <<< 8) ||| b3
        else 0
      else 0
    else 0
  else 0

/-- Reads a little-endian `UInt64` at relative byte offset `relOff` within `s`, returning `0` if out of bounds. -/
@[inline]
def getU64LE (b : @& ByteArray) (s : @& ByteSpan) (relOff : USize) : UInt64 :=
  if (8 : USize) ≤ s.len && relOff ≤ s.len - 8 then
    let sz := b.usize
    if h1 : (8 : USize) ≤ sz then
      let lim := sz - 8
      if h2 : s.off ≤ lim then
        if h3 : relOff ≤ lim - s.off then
          let base := s.off + relOff
          let b0 := (b.uget (base + 0) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b1 := (b.uget (base + 1) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b2 := (b.uget (base + 2) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b3 := (b.uget (base + 3) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b4 := (b.uget (base + 4) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b5 := (b.uget (base + 5) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b6 := (b.uget (base + 6) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b7 := (b.uget (base + 7) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          b0 ||| (b1 <<< 8) ||| (b2 <<< 16) ||| (b3 <<< 24) |||
          (b4 <<< 32) ||| (b5 <<< 40) ||| (b6 <<< 48) ||| (b7 <<< 56)
        else 0
      else 0
    else 0
  else 0

/-- Reads a big-endian `UInt64` at relative byte offset `relOff` within `s`, returning `0` if out of bounds. -/
@[inline]
def getU64BE (b : @& ByteArray) (s : @& ByteSpan) (relOff : USize) : UInt64 :=
  if (8 : USize) ≤ s.len && relOff ≤ s.len - 8 then
    let sz := b.usize
    if h1 : (8 : USize) ≤ sz then
      let lim := sz - 8
      if h2 : s.off ≤ lim then
        if h3 : relOff ≤ lim - s.off then
          let base := s.off + relOff
          let b0 := (b.uget (base + 0) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b1 := (b.uget (base + 1) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b2 := (b.uget (base + 2) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b3 := (b.uget (base + 3) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b4 := (b.uget (base + 4) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b5 := (b.uget (base + 5) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b6 := (b.uget (base + 6) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b7 := (b.uget (base + 7) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          (b0 <<< 56) ||| (b1 <<< 48) ||| (b2 <<< 40) ||| (b3 <<< 32) |||
          (b4 <<< 24) ||| (b5 <<< 16) ||| (b6 <<< 8) ||| b7
        else 0
      else 0
    else 0
  else 0

/--
Reads a `UInt8` from the front of `s` and returns `(val, rest)`, or `none` if out of bounds.
Unboxes under `compiler.unboxScalars` (`0` heap allocations).
-/
@[inline]
def readU8? (b : @& ByteArray) (s : @& ByteSpan) : Option (UInt8 × ByteSpan) :=
  if (1 : USize) ≤ s.len then
    let sz := b.usize
    if h1 : (1 : USize) ≤ sz then
      if h2 : s.off ≤ sz - 1 then
        let off := s.off
        let v := b.uget (off + 0) (uget_off_add_lt h1 h2 (by simp))
        some (v, { off := off + 1, len := s.len - 1 })
      else none
    else none
  else none

/--
Reads a little-endian `UInt16` from the front of `s` and returns `(val, rest)`, or `none` if out of bounds.
Unboxes under `compiler.unboxScalars` (`0` heap allocations).
-/
@[inline]
def readU16LE? (b : @& ByteArray) (s : @& ByteSpan) : Option (UInt16 × ByteSpan) :=
  if (2 : USize) ≤ s.len then
    let sz := b.usize
    if h1 : (2 : USize) ≤ sz then
      if h2 : s.off ≤ sz - 2 then
        let off := s.off
        let b0 := (b.uget (off + 0) (uget_off_add_lt h1 h2 (by simp))).toUInt16
        let b1 := (b.uget (off + 1) (uget_off_add_lt h1 h2 (by simp))).toUInt16
        some (b0 ||| (b1 <<< 8), { off := off + 2, len := s.len - 2 })
      else none
    else none
  else none

/--
Reads a big-endian `UInt16` from the front of `s` and returns `(val, rest)`, or `none` if out of bounds.
Unboxes under `compiler.unboxScalars` (`0` heap allocations).
-/
@[inline]
def readU16BE? (b : @& ByteArray) (s : @& ByteSpan) : Option (UInt16 × ByteSpan) :=
  if (2 : USize) ≤ s.len then
    let sz := b.usize
    if h1 : (2 : USize) ≤ sz then
      if h2 : s.off ≤ sz - 2 then
        let off := s.off
        let b0 := (b.uget (off + 0) (uget_off_add_lt h1 h2 (by simp))).toUInt16
        let b1 := (b.uget (off + 1) (uget_off_add_lt h1 h2 (by simp))).toUInt16
        some ((b0 <<< 8) ||| b1, { off := off + 2, len := s.len - 2 })
      else none
    else none
  else none

/--
Reads a little-endian `UInt32` from the front of `s` and returns `(val, rest)`, or `none` if out of bounds.
Unboxes under `compiler.unboxScalars` (`0` heap allocations).
-/
@[inline]
def readU32LE? (b : @& ByteArray) (s : @& ByteSpan) : Option (UInt32 × ByteSpan) :=
  if (4 : USize) ≤ s.len then
    let sz := b.usize
    if h1 : (4 : USize) ≤ sz then
      if h2 : s.off ≤ sz - 4 then
        let off := s.off
        let b0 := (b.uget (off + 0) (uget_off_add_lt h1 h2 (by simp))).toUInt32
        let b1 := (b.uget (off + 1) (uget_off_add_lt h1 h2 (by simp))).toUInt32
        let b2 := (b.uget (off + 2) (uget_off_add_lt h1 h2 (by simp))).toUInt32
        let b3 := (b.uget (off + 3) (uget_off_add_lt h1 h2 (by simp))).toUInt32
        let v := b0 ||| (b1 <<< 8) ||| (b2 <<< 16) ||| (b3 <<< 24)
        some (v, { off := off + 4, len := s.len - 4 })
      else none
    else none
  else none

/--
Reads a big-endian `UInt32` from the front of `s` and returns `(val, rest)`, or `none` if out of bounds.
Unboxes under `compiler.unboxScalars` (`0` heap allocations).
-/
@[inline]
def readU32BE? (b : @& ByteArray) (s : @& ByteSpan) : Option (UInt32 × ByteSpan) :=
  if (4 : USize) ≤ s.len then
    let sz := b.usize
    if h1 : (4 : USize) ≤ sz then
      if h2 : s.off ≤ sz - 4 then
        let off := s.off
        let b0 := (b.uget (off + 0) (uget_off_add_lt h1 h2 (by simp))).toUInt32
        let b1 := (b.uget (off + 1) (uget_off_add_lt h1 h2 (by simp))).toUInt32
        let b2 := (b.uget (off + 2) (uget_off_add_lt h1 h2 (by simp))).toUInt32
        let b3 := (b.uget (off + 3) (uget_off_add_lt h1 h2 (by simp))).toUInt32
        let v := (b0 <<< 24) ||| (b1 <<< 16) ||| (b2 <<< 8) ||| b3
        some (v, { off := off + 4, len := s.len - 4 })
      else none
    else none
  else none

/--
Reads a little-endian `UInt64` from the front of `s` and returns `(val, rest)`, or `none` if out of bounds.
Unboxes under `compiler.unboxScalars` (`0` heap allocations).
-/
@[inline]
def readU64LE? (b : @& ByteArray) (s : @& ByteSpan) : Option (UInt64 × ByteSpan) :=
  if (8 : USize) ≤ s.len then
    let sz := b.usize
    if h1 : (8 : USize) ≤ sz then
      if h2 : s.off ≤ sz - 8 then
        let off := s.off
        let b0 := (b.uget (off + 0) (uget_off_add_lt h1 h2 (by simp))).toUInt64
        let b1 := (b.uget (off + 1) (uget_off_add_lt h1 h2 (by simp))).toUInt64
        let b2 := (b.uget (off + 2) (uget_off_add_lt h1 h2 (by simp))).toUInt64
        let b3 := (b.uget (off + 3) (uget_off_add_lt h1 h2 (by simp))).toUInt64
        let b4 := (b.uget (off + 4) (uget_off_add_lt h1 h2 (by simp))).toUInt64
        let b5 := (b.uget (off + 5) (uget_off_add_lt h1 h2 (by simp))).toUInt64
        let b6 := (b.uget (off + 6) (uget_off_add_lt h1 h2 (by simp))).toUInt64
        let b7 := (b.uget (off + 7) (uget_off_add_lt h1 h2 (by simp))).toUInt64
        let v := b0 ||| (b1 <<< 8) ||| (b2 <<< 16) ||| (b3 <<< 24) |||
                 (b4 <<< 32) ||| (b5 <<< 40) ||| (b6 <<< 48) ||| (b7 <<< 56)
        some (v, { off := off + 8, len := s.len - 8 })
      else none
    else none
  else none

/--
Reads a big-endian `UInt64` from the front of `s` and returns `(val, rest)`, or `none` if out of bounds.
Unboxes under `compiler.unboxScalars` (`0` heap allocations).
-/
@[inline]
def readU64BE? (b : @& ByteArray) (s : @& ByteSpan) : Option (UInt64 × ByteSpan) :=
  if (8 : USize) ≤ s.len then
    let sz := b.usize
    if h1 : (8 : USize) ≤ sz then
      if h2 : s.off ≤ sz - 8 then
        let off := s.off
        let b0 := (b.uget (off + 0) (uget_off_add_lt h1 h2 (by simp))).toUInt64
        let b1 := (b.uget (off + 1) (uget_off_add_lt h1 h2 (by simp))).toUInt64
        let b2 := (b.uget (off + 2) (uget_off_add_lt h1 h2 (by simp))).toUInt64
        let b3 := (b.uget (off + 3) (uget_off_add_lt h1 h2 (by simp))).toUInt64
        let b4 := (b.uget (off + 4) (uget_off_add_lt h1 h2 (by simp))).toUInt64
        let b5 := (b.uget (off + 5) (uget_off_add_lt h1 h2 (by simp))).toUInt64
        let b6 := (b.uget (off + 6) (uget_off_add_lt h1 h2 (by simp))).toUInt64
        let b7 := (b.uget (off + 7) (uget_off_add_lt h1 h2 (by simp))).toUInt64
        let v := (b0 <<< 56) ||| (b1 <<< 48) ||| (b2 <<< 40) ||| (b3 <<< 32) |||
                 (b4 <<< 24) ||| (b5 <<< 16) ||| (b6 <<< 8) ||| b7
        some (v, { off := off + 8, len := s.len - 8 })
      else none
    else none
  else none

/--
Reads a `UInt8` at relative cursor `relOff` within `s` and returns `(val, relOff + 1)`,
or `none` if out of bounds. Designed for `0`-allocation `while` loops with `let mut pos : USize`.
-/
@[inline]
def readU8At? (b : @& ByteArray) (s : @& ByteSpan) (relOff : USize) : Option (UInt8 × USize) :=
  if relOff < s.len then
    let sz := b.usize
    if h1 : (1 : USize) ≤ sz then
      let lim := sz - 1
      if h2 : s.off ≤ lim then
        if h3 : relOff ≤ lim - s.off then
          let v := b.uget (s.off + relOff + 0) (uget_base_add_lt h1 h2 h3 (by simp))
          some (v, relOff + 1)
        else none
      else none
    else none
  else none

/--
Reads a little-endian `UInt16` at relative cursor `relOff` within `s` and returns `(val, relOff + 2)`,
or `none` if out of bounds. Designed for `0`-allocation `while` loops with `let mut pos : USize`.
-/
@[inline]
def readU16LEAt? (b : @& ByteArray) (s : @& ByteSpan) (relOff : USize) : Option (UInt16 × USize) :=
  if (2 : USize) ≤ s.len && relOff ≤ s.len - 2 then
    let sz := b.usize
    if h1 : (2 : USize) ≤ sz then
      let lim := sz - 2
      if h2 : s.off ≤ lim then
        if h3 : relOff ≤ lim - s.off then
          let base := s.off + relOff
          let b0 := (b.uget (base + 0) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt16
          let b1 := (b.uget (base + 1) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt16
          some (b0 ||| (b1 <<< 8), relOff + 2)
        else none
      else none
    else none
  else none

/--
Reads a big-endian `UInt16` at relative cursor `relOff` within `s` and returns `(val, relOff + 2)`,
or `none` if out of bounds. Designed for `0`-allocation `while` loops with `let mut pos : USize`.
-/
@[inline]
def readU16BEAt? (b : @& ByteArray) (s : @& ByteSpan) (relOff : USize) : Option (UInt16 × USize) :=
  if (2 : USize) ≤ s.len && relOff ≤ s.len - 2 then
    let sz := b.usize
    if h1 : (2 : USize) ≤ sz then
      let lim := sz - 2
      if h2 : s.off ≤ lim then
        if h3 : relOff ≤ lim - s.off then
          let base := s.off + relOff
          let b0 := (b.uget (base + 0) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt16
          let b1 := (b.uget (base + 1) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt16
          some ((b0 <<< 8) ||| b1, relOff + 2)
        else none
      else none
    else none
  else none

/--
Reads a little-endian `UInt32` at relative cursor `relOff` within `s` and returns `(val, relOff + 4)`,
or `none` if out of bounds. Designed for `0`-allocation `while` loops with `let mut pos : USize`.
-/
@[inline]
def readU32LEAt? (b : @& ByteArray) (s : @& ByteSpan) (relOff : USize) : Option (UInt32 × USize) :=
  if (4 : USize) ≤ s.len && relOff ≤ s.len - 4 then
    let sz := b.usize
    if h1 : (4 : USize) ≤ sz then
      let lim := sz - 4
      if h2 : s.off ≤ lim then
        if h3 : relOff ≤ lim - s.off then
          let base := s.off + relOff
          let b0 := (b.uget (base + 0) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt32
          let b1 := (b.uget (base + 1) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt32
          let b2 := (b.uget (base + 2) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt32
          let b3 := (b.uget (base + 3) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt32
          some (b0 ||| (b1 <<< 8) ||| (b2 <<< 16) ||| (b3 <<< 24), relOff + 4)
        else none
      else none
    else none
  else none

/--
Reads a big-endian `UInt32` at relative cursor `relOff` within `s` and returns `(val, relOff + 4)`,
or `none` if out of bounds. Designed for `0`-allocation `while` loops with `let mut pos : USize`.
-/
@[inline]
def readU32BEAt? (b : @& ByteArray) (s : @& ByteSpan) (relOff : USize) : Option (UInt32 × USize) :=
  if (4 : USize) ≤ s.len && relOff ≤ s.len - 4 then
    let sz := b.usize
    if h1 : (4 : USize) ≤ sz then
      let lim := sz - 4
      if h2 : s.off ≤ lim then
        if h3 : relOff ≤ lim - s.off then
          let base := s.off + relOff
          let b0 := (b.uget (base + 0) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt32
          let b1 := (b.uget (base + 1) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt32
          let b2 := (b.uget (base + 2) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt32
          let b3 := (b.uget (base + 3) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt32
          some ((b0 <<< 24) ||| (b1 <<< 16) ||| (b2 <<< 8) ||| b3, relOff + 4)
        else none
      else none
    else none
  else none

/--
Reads a little-endian `UInt64` at relative cursor `relOff` within `s` and returns `(val, relOff + 8)`,
or `none` if out of bounds. Designed for `0`-allocation `while` loops with `let mut pos : USize`.
-/
@[inline]
def readU64LEAt? (b : @& ByteArray) (s : @& ByteSpan) (relOff : USize) : Option (UInt64 × USize) :=
  if (8 : USize) ≤ s.len && relOff ≤ s.len - 8 then
    let sz := b.usize
    if h1 : (8 : USize) ≤ sz then
      let lim := sz - 8
      if h2 : s.off ≤ lim then
        if h3 : relOff ≤ lim - s.off then
          let base := s.off + relOff
          let b0 := (b.uget (base + 0) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b1 := (b.uget (base + 1) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b2 := (b.uget (base + 2) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b3 := (b.uget (base + 3) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b4 := (b.uget (base + 4) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b5 := (b.uget (base + 5) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b6 := (b.uget (base + 6) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b7 := (b.uget (base + 7) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let v := b0 ||| (b1 <<< 8) ||| (b2 <<< 16) ||| (b3 <<< 24) |||
                   (b4 <<< 32) ||| (b5 <<< 40) ||| (b6 <<< 48) ||| (b7 <<< 56)
          some (v, relOff + 8)
        else none
      else none
    else none
  else none

/--
Reads a big-endian `UInt64` at relative cursor `relOff` within `s` and returns `(val, relOff + 8)`,
or `none` if out of bounds. Designed for `0`-allocation `while` loops with `let mut pos : USize`.
-/
@[inline]
def readU64BEAt? (b : @& ByteArray) (s : @& ByteSpan) (relOff : USize) : Option (UInt64 × USize) :=
  if (8 : USize) ≤ s.len && relOff ≤ s.len - 8 then
    let sz := b.usize
    if h1 : (8 : USize) ≤ sz then
      let lim := sz - 8
      if h2 : s.off ≤ lim then
        if h3 : relOff ≤ lim - s.off then
          let base := s.off + relOff
          let b0 := (b.uget (base + 0) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b1 := (b.uget (base + 1) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b2 := (b.uget (base + 2) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b3 := (b.uget (base + 3) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b4 := (b.uget (base + 4) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b5 := (b.uget (base + 5) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b6 := (b.uget (base + 6) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let b7 := (b.uget (base + 7) (uget_base_add_lt h1 h2 h3 (by simp))).toUInt64
          let v := (b0 <<< 56) ||| (b1 <<< 48) ||| (b2 <<< 40) ||| (b3 <<< 32) |||
                   (b4 <<< 24) ||| (b5 <<< 16) ||| (b6 <<< 8) ||| b7
          some (v, relOff + 8)
        else none
      else none
    else none
  else none

/--
Compares the byte contents of `(a, sa)` and `(b, sb)` without copying or allocating.
Returns `false` if the lengths differ or either span exceeds its backing `ByteArray`.
The inner `while` loop is scalarized by `compiler.scalarizeLoops` (`0` heap allocations).
-/
@[inline]
def eqBytes (a : @& ByteArray) (sa : @& ByteSpan) (b : @& ByteArray) (sb : @& ByteSpan) : Bool :=
  let n := sa.len
  if n != sb.len then
    false
  else
    let aSz := a.usize
    let bSz := b.usize
    if ha1 : n ≤ aSz then
      if ha2 : sa.off ≤ aSz - n then
        if hb1 : n ≤ bSz then
          if hb2 : sb.off ≤ bSz - n then
            Id.run do
              let aOff := sa.off
              let bOff := sb.off
              let mut i : USize := 0
              let mut same : Bool := true
              while i < n && same do
                if hi : i < n then
                  let xa := a.uget (aOff + i) (uget_off_add_lt ha1 ha2 (USize.lt_iff_toNat_lt.mp hi))
                  let xb := b.uget (bOff + i) (uget_off_add_lt hb1 hb2 (USize.lt_iff_toNat_lt.mp hi))
                  if xa == xb then
                    i := i + 1
                  else
                    same := false
                else
                  same := false
              return same
          else false
        else false
      else false
    else false

/-- Copies the bytes in `s` (clamped to `b.usize`) into a newly allocated `ByteArray`. -/
@[inline]
def toByteArray (b : @& ByteArray) (s : @& ByteSpan) : ByteArray :=
  let sz := b.usize
  if s.off < sz && s.len > 0 then
    let avail := sz - s.off
    let n := if s.len < avail then s.len else avail
    b.copySlice s.off.toNat ByteArray.empty 0 n.toNat true
  else
    ByteArray.empty

/--
Decodes the bytes in `s` (clamped to `b.usize`) as a UTF-8 `String`,
or returns `none` if the span is not valid UTF-8.
-/
@[inline]
def fromUTF8? (b : @& ByteArray) (s : @& ByteSpan) : Option String :=
  let sz := b.usize
  if s.len == 0 || s.off ≥ sz then
    some ""
  else
    String.fromUTF8? (toByteArray b s)

end ByteSpan
