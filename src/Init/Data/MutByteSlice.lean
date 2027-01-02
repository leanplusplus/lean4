/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
module

prelude
public import Init.Data.UInt.Basic
public import Init.System.IO
import Init.Omega

@[expose] public section

/--
A non-owning mutable view over a contiguous byte region at raw address `ptr` of length `len`.
Designed for zero-allocation in-place packet and DMA buffer manipulation on freestanding C99
targets (`-ffreestanding -nostdinc -mno-sse -mno-sse2`).
-/
structure MutByteSlice where
  /-- Base physical or virtual address of the byte region. -/
  ptr : UInt64
  /-- Length of the byte region in bytes. -/
  len : UInt32

instance : Inhabited MutByteSlice where
  default := { ptr := 0, len := 0 }

namespace MutByteSlice

/-- Low-level freestanding C99 raw memory loads and stores (no libc). -/
@[extern c inline "(*(const uint8_t *)(uintptr_t)(#1))"]
opaque rawLoadU8 (addr : UInt64) : BaseIO UInt8

@[extern c inline "((*(uint8_t *)(uintptr_t)(#1) = (#2)), lean_box(0))"]
opaque rawStoreU8 (addr : UInt64) (v : UInt8) : BaseIO Unit

@[extern c inline "(*(const uint16_t *)(uintptr_t)(#1))"]
opaque rawLoadU16LE (addr : UInt64) : BaseIO UInt16

@[extern c inline "((*(uint16_t *)(uintptr_t)(#1) = (#2)), lean_box(0))"]
opaque rawStoreU16LE (addr : UInt64) (v : UInt16) : BaseIO Unit

@[extern c inline "(*(const uint32_t *)(uintptr_t)(#1))"]
opaque rawLoadU32LE (addr : UInt64) : BaseIO UInt32

@[extern c inline "((*(uint32_t *)(uintptr_t)(#1) = (#2)), lean_box(0))"]
opaque rawStoreU32LE (addr : UInt64) (v : UInt32) : BaseIO Unit

@[extern c inline "(*(const uint64_t *)(uintptr_t)(#1))"]
opaque rawLoadU64LE (addr : UInt64) : BaseIO UInt64

@[extern c inline "((*(uint64_t *)(uintptr_t)(#1) = (#2)), lean_box(0))"]
opaque rawStoreU64LE (addr : UInt64) (v : UInt64) : BaseIO Unit

@[extern c inline "(__builtin_bswap16(*(const uint16_t *)(uintptr_t)(#1)))"]
opaque rawLoadU16BE (addr : UInt64) : BaseIO UInt16

@[extern c inline "((*(uint16_t *)(uintptr_t)(#1) = __builtin_bswap16(#2)), lean_box(0))"]
opaque rawStoreU16BE (addr : UInt64) (v : UInt16) : BaseIO Unit

@[extern c inline "(__builtin_bswap32(*(const uint32_t *)(uintptr_t)(#1)))"]
opaque rawLoadU32BE (addr : UInt64) : BaseIO UInt32

@[extern c inline "((*(uint32_t *)(uintptr_t)(#1) = __builtin_bswap32(#2)), lean_box(0))"]
opaque rawStoreU32BE (addr : UInt64) (v : UInt32) : BaseIO Unit

@[extern c inline "(__builtin_bswap64(*(const uint64_t *)(uintptr_t)(#1)))"]
opaque rawLoadU64BE (addr : UInt64) : BaseIO UInt64

@[extern c inline "((*(uint64_t *)(uintptr_t)(#1) = __builtin_bswap64(#2)), lean_box(0))"]
opaque rawStoreU64BE (addr : UInt64) (v : UInt64) : BaseIO Unit

/-- Constructs a `MutByteSlice` from a raw address `pa` and byte length `len`. -/
@[inline]
def fromRawAddr (pa : UInt64) (len : UInt32) : MutByteSlice :=
  { ptr := pa, len := len }

/-- Returns the byte length of `s`. -/
@[inline]
def size (s : @& MutByteSlice) : UInt32 :=
  s.len

/-- Reads an unsigned 8-bit integer at byte offset `off`, returning `0` if out of bounds. -/
@[inline]
def getU8 (s : @& MutByteSlice) (off : UInt32) : BaseIO UInt8 :=
  if off < s.len then
    rawLoadU8 (s.ptr + off.toUInt64)
  else
    pure 0

/-- Writes an unsigned 8-bit integer `v` at byte offset `off`; no-op if out of bounds. -/
@[inline]
def setU8 (s : @& MutByteSlice) (off : UInt32) (v : UInt8) : BaseIO Unit :=
  if off < s.len then
    rawStoreU8 (s.ptr + off.toUInt64) v
  else
    pure ()

/-- Reads a little-endian `UInt16` at byte offset `off`, returning `0` if out of bounds. -/
@[inline]
def getU16LE (s : @& MutByteSlice) (off : UInt32) : BaseIO UInt16 :=
  if off.toUInt64 + 2 ≤ s.len.toUInt64 then
    rawLoadU16LE (s.ptr + off.toUInt64)
  else
    pure 0

/-- Writes a little-endian `UInt16` `v` at byte offset `off`; no-op if out of bounds. -/
@[inline]
def setU16LE (s : @& MutByteSlice) (off : UInt32) (v : UInt16) : BaseIO Unit :=
  if off.toUInt64 + 2 ≤ s.len.toUInt64 then
    rawStoreU16LE (s.ptr + off.toUInt64) v
  else
    pure ()

/-- Reads a little-endian `UInt32` at byte offset `off`, returning `0` if out of bounds. -/
@[inline]
def getU32LE (s : @& MutByteSlice) (off : UInt32) : BaseIO UInt32 :=
  if off.toUInt64 + 4 ≤ s.len.toUInt64 then
    rawLoadU32LE (s.ptr + off.toUInt64)
  else
    pure 0

/-- Writes a little-endian `UInt32` `v` at byte offset `off`; no-op if out of bounds. -/
@[inline]
def setU32LE (s : @& MutByteSlice) (off : UInt32) (v : UInt32) : BaseIO Unit :=
  if off.toUInt64 + 4 ≤ s.len.toUInt64 then
    rawStoreU32LE (s.ptr + off.toUInt64) v
  else
    pure ()

/-- Reads a little-endian `UInt64` at byte offset `off`, returning `0` if out of bounds. -/
@[inline]
def getU64LE (s : @& MutByteSlice) (off : UInt32) : BaseIO UInt64 :=
  if off.toUInt64 + 8 ≤ s.len.toUInt64 then
    rawLoadU64LE (s.ptr + off.toUInt64)
  else
    pure 0

/-- Writes a little-endian `UInt64` `v` at byte offset `off`; no-op if out of bounds. -/
@[inline]
def setU64LE (s : @& MutByteSlice) (off : UInt32) (v : UInt64) : BaseIO Unit :=
  if off.toUInt64 + 8 ≤ s.len.toUInt64 then
    rawStoreU64LE (s.ptr + off.toUInt64) v
  else
    pure ()

/-- Reads a big-endian `UInt16` at byte offset `off`, returning `0` if out of bounds. -/
@[inline]
def getU16BE (s : @& MutByteSlice) (off : UInt32) : BaseIO UInt16 :=
  if off.toUInt64 + 2 ≤ s.len.toUInt64 then
    rawLoadU16BE (s.ptr + off.toUInt64)
  else
    pure 0

/-- Writes a big-endian `UInt16` `v` at byte offset `off`; no-op if out of bounds. -/
@[inline]
def setU16BE (s : @& MutByteSlice) (off : UInt32) (v : UInt16) : BaseIO Unit :=
  if off.toUInt64 + 2 ≤ s.len.toUInt64 then
    rawStoreU16BE (s.ptr + off.toUInt64) v
  else
    pure ()

/-- Reads a big-endian `UInt32` at byte offset `off`, returning `0` if out of bounds. -/
@[inline]
def getU32BE (s : @& MutByteSlice) (off : UInt32) : BaseIO UInt32 :=
  if off.toUInt64 + 4 ≤ s.len.toUInt64 then
    rawLoadU32BE (s.ptr + off.toUInt64)
  else
    pure 0

/-- Writes a big-endian `UInt32` `v` at byte offset `off`; no-op if out of bounds. -/
@[inline]
def setU32BE (s : @& MutByteSlice) (off : UInt32) (v : UInt32) : BaseIO Unit :=
  if off.toUInt64 + 4 ≤ s.len.toUInt64 then
    rawStoreU32BE (s.ptr + off.toUInt64) v
  else
    pure ()

/-- Reads a big-endian `UInt64` at byte offset `off`, returning `0` if out of bounds. -/
@[inline]
def getU64BE (s : @& MutByteSlice) (off : UInt32) : BaseIO UInt64 :=
  if off.toUInt64 + 8 ≤ s.len.toUInt64 then
    rawLoadU64BE (s.ptr + off.toUInt64)
  else
    pure 0

/-- Writes a big-endian `UInt64` `v` at byte offset `off`; no-op if out of bounds. -/
@[inline]
def setU64BE (s : @& MutByteSlice) (off : UInt32) (v : UInt64) : BaseIO Unit :=
  if off.toUInt64 + 8 ≤ s.len.toUInt64 then
    rawStoreU64BE (s.ptr + off.toUInt64) v
  else
    pure ()

/-- Freestanding inline byte zeroing loop (no libc `memset`, no external helper symbol). -/
@[extern c_inline inline "do { uint64_t _za = (#1); uint32_t _zr = (#2); while (_zr >= 8U) { *(uint64_t *)(uintptr_t)_za = 0ULL; _za += 8ULL; _zr -= 8U; } while (_zr > 0U) { *(uint8_t *)(uintptr_t)_za = 0U; _za += 1ULL; _zr -= 1U; } } while (0);" c inline "(__builtin_memset((void *)(uintptr_t)(#1), 0, (size_t)(#2)), lean_box(0))"]
opaque zeroLoop (addr : UInt64) (rem : UInt32) : BaseIO Unit

/--
Zeroes `len` bytes starting at byte offset `off`, clamped to the bounds of `s`.
Uses freestanding inline stores (no libc `memset`), suitable for `< 60 B` Ethernet padding.
-/
@[inline]
def zeroRange (s : @& MutByteSlice) (off len : UInt32) : BaseIO Unit :=
  if off < s.len then
    let avail := s.len - off
    let n := if len < avail then len else avail
    zeroLoop (s.ptr + off.toUInt64) n
  else
    pure ()

end MutByteSlice

/--
A proof-erased mutable byte slice guaranteed at compile time to have at least `minLen` valid bytes.
Because `ptr` is the only runtime field, `BoundedMutByteSlice minLen` compiles to a bare
`uint64_t` in registers with zero heap allocation and zero per-access runtime bounds checks.
-/
structure BoundedMutByteSlice (minLen : UInt32) where
  private mk ::
  /-- Base physical or virtual address of the byte region. -/
  ptr : UInt64

end

public section

/-- Upgrades `s` into a `BoundedMutByteSlice minLen` using a single dominating length proof. -/
@[inline]
def MutByteSlice.assumeAtLeast (s : @& MutByteSlice) (minLen : UInt32) (_h : minLen ≤ s.len) :
    BoundedMutByteSlice minLen :=
  ⟨s.ptr⟩

/-- Checked upgrade from `MutByteSlice` to `Option (BoundedMutByteSlice minLen)`. -/
@[inline]
def MutByteSlice.atLeast? (s : @& MutByteSlice) (minLen : UInt32) :
    Option (BoundedMutByteSlice minLen) :=
  if _h : minLen ≤ s.len then some ⟨s.ptr⟩ else none

/-- Weakens the proven minimum byte length from `m` to any `n ≤ m`. -/
@[inline]
def BoundedMutByteSlice.weaken {m n : UInt32} (b : BoundedMutByteSlice m) (_h : n ≤ m := by first | decide | omega) :
    BoundedMutByteSlice n :=
  ⟨b.ptr⟩

end

@[expose] public section

namespace BoundedMutByteSlice

/-- Returns the raw base address of `b`. -/
@[inline]
def ptrAddr {minLen : UInt32} (b : BoundedMutByteSlice minLen) : UInt64 :=
  b.ptr

/-- Unchecked-at-runtime 8-bit load justified by `_h : off.toNat + 1 ≤ minLen.toNat`. -/
@[inline]
def getU8 {minLen : UInt32} (b : BoundedMutByteSlice minLen) (off : UInt32)
    (_h : off.toNat + 1 ≤ minLen.toNat := by first | decide | omega) : BaseIO UInt8 :=
  MutByteSlice.rawLoadU8 (b.ptr + off.toUInt64)

/-- Unchecked-at-runtime 8-bit store justified by `_h : off.toNat + 1 ≤ minLen.toNat`. -/
@[inline]
def setU8 {minLen : UInt32} (b : BoundedMutByteSlice minLen) (off : UInt32) (v : UInt8)
    (_h : off.toNat + 1 ≤ minLen.toNat := by first | decide | omega) : BaseIO Unit :=
  MutByteSlice.rawStoreU8 (b.ptr + off.toUInt64) v

/-- Unchecked-at-runtime little-endian `UInt16` load. -/
@[inline]
def getU16LE {minLen : UInt32} (b : BoundedMutByteSlice minLen) (off : UInt32)
    (_h : off.toNat + 2 ≤ minLen.toNat := by first | decide | omega) : BaseIO UInt16 :=
  MutByteSlice.rawLoadU16LE (b.ptr + off.toUInt64)

/-- Unchecked-at-runtime little-endian `UInt16` store. -/
@[inline]
def setU16LE {minLen : UInt32} (b : BoundedMutByteSlice minLen) (off : UInt32) (v : UInt16)
    (_h : off.toNat + 2 ≤ minLen.toNat := by first | decide | omega) : BaseIO Unit :=
  MutByteSlice.rawStoreU16LE (b.ptr + off.toUInt64) v

/-- Unchecked-at-runtime little-endian `UInt32` load. -/
@[inline]
def getU32LE {minLen : UInt32} (b : BoundedMutByteSlice minLen) (off : UInt32)
    (_h : off.toNat + 4 ≤ minLen.toNat := by first | decide | omega) : BaseIO UInt32 :=
  MutByteSlice.rawLoadU32LE (b.ptr + off.toUInt64)

/-- Unchecked-at-runtime little-endian `UInt32` store. -/
@[inline]
def setU32LE {minLen : UInt32} (b : BoundedMutByteSlice minLen) (off : UInt32) (v : UInt32)
    (_h : off.toNat + 4 ≤ minLen.toNat := by first | decide | omega) : BaseIO Unit :=
  MutByteSlice.rawStoreU32LE (b.ptr + off.toUInt64) v

/-- Unchecked-at-runtime little-endian `UInt64` load. -/
@[inline]
def getU64LE {minLen : UInt32} (b : BoundedMutByteSlice minLen) (off : UInt32)
    (_h : off.toNat + 8 ≤ minLen.toNat := by first | decide | omega) : BaseIO UInt64 :=
  MutByteSlice.rawLoadU64LE (b.ptr + off.toUInt64)

/-- Unchecked-at-runtime little-endian `UInt64` store. -/
@[inline]
def setU64LE {minLen : UInt32} (b : BoundedMutByteSlice minLen) (off : UInt32) (v : UInt64)
    (_h : off.toNat + 8 ≤ minLen.toNat := by first | decide | omega) : BaseIO Unit :=
  MutByteSlice.rawStoreU64LE (b.ptr + off.toUInt64) v

/-- Unchecked-at-runtime big-endian `UInt16` load. -/
@[inline]
def getU16BE {minLen : UInt32} (b : BoundedMutByteSlice minLen) (off : UInt32)
    (_h : off.toNat + 2 ≤ minLen.toNat := by first | decide | omega) : BaseIO UInt16 :=
  MutByteSlice.rawLoadU16BE (b.ptr + off.toUInt64)

/-- Unchecked-at-runtime big-endian `UInt16` store. -/
@[inline]
def setU16BE {minLen : UInt32} (b : BoundedMutByteSlice minLen) (off : UInt32) (v : UInt16)
    (_h : off.toNat + 2 ≤ minLen.toNat := by first | decide | omega) : BaseIO Unit :=
  MutByteSlice.rawStoreU16BE (b.ptr + off.toUInt64) v

/-- Unchecked-at-runtime big-endian `UInt32` load. -/
@[inline]
def getU32BE {minLen : UInt32} (b : BoundedMutByteSlice minLen) (off : UInt32)
    (_h : off.toNat + 4 ≤ minLen.toNat := by first | decide | omega) : BaseIO UInt32 :=
  MutByteSlice.rawLoadU32BE (b.ptr + off.toUInt64)

/-- Unchecked-at-runtime big-endian `UInt32` store. -/
@[inline]
def setU32BE {minLen : UInt32} (b : BoundedMutByteSlice minLen) (off : UInt32) (v : UInt32)
    (_h : off.toNat + 4 ≤ minLen.toNat := by first | decide | omega) : BaseIO Unit :=
  MutByteSlice.rawStoreU32BE (b.ptr + off.toUInt64) v

/-- Unchecked-at-runtime big-endian `UInt64` load. -/
@[inline]
def getU64BE {minLen : UInt32} (b : BoundedMutByteSlice minLen) (off : UInt32)
    (_h : off.toNat + 8 ≤ minLen.toNat := by first | decide | omega) : BaseIO UInt64 :=
  MutByteSlice.rawLoadU64BE (b.ptr + off.toUInt64)

/-- Unchecked-at-runtime big-endian `UInt64` store. -/
@[inline]
def setU64BE {minLen : UInt32} (b : BoundedMutByteSlice minLen) (off : UInt32) (v : UInt64)
    (_h : off.toNat + 8 ≤ minLen.toNat := by first | decide | omega) : BaseIO Unit :=
  MutByteSlice.rawStoreU64BE (b.ptr + off.toUInt64) v

end BoundedMutByteSlice

/--
Unboxed single-field `UInt64` physical-address handle with linear/unique (`@*`) ownership.
At runtime `DmaBuf` compiles to a bare `uint64_t` (0 heap allocation), while Lean++'s
uniqueness checker rejects double-use, aliasing, or use-after-consume of `@* DmaBuf` at
compile time.
-/
structure DmaBuf where
  private mk ::
  /-- Raw physical address of the DMA buffer. -/
  rawPa : UInt64

private instance : Nonempty (BaseIO DmaBuf) :=
  ⟨fun s => .mk ⟨0⟩ s⟩

namespace DmaBuf

/-- Wraps a raw physical address into a uniquely owned `@* DmaBuf` handle (0 heap allocation). -/
@[extern c inline "(#1)", unique_prim]
opaque fromPa (pa : UInt64) : BaseIO (@* DmaBuf)

/-- Reads the raw physical address from a borrowed `@& DmaBuf` without consuming it. -/
@[extern c inline "(#1)", unique_prim]
opaque pa (b : @& DmaBuf) : UInt64

/-- Creates a borrowed `MutByteSlice` view of length `len` over `b` without consuming `b`. -/
@[inline]
def asSlice (b : @& DmaBuf) (len : UInt32) : MutByteSlice :=
  MutByteSlice.fromRawAddr (DmaBuf.pa b) len

/-- Consumes a uniquely owned `@* DmaBuf` and returns its raw physical address. -/
@[never_extract, extern c inline "(#1)", unique_prim]
opaque intoPa (b : @* DmaBuf) : UInt64

end DmaBuf
