/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
module

prelude
public import Init.Data.UInt.Basic
public import Init.System.IO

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

/-- Freestanding tail-recursive byte zeroing loop (no libc `memset`). -/
partial def zeroLoop (addr : UInt64) (rem : UInt32) : BaseIO Unit := do
  if rem >= 8 then
    rawStoreU64LE addr 0
    zeroLoop (addr + 8) (rem - 8)
  else if rem > 0 then
    rawStoreU8 addr 0
    zeroLoop (addr + 1) (rem - 1)
  else
    pure ()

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
