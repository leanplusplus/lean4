/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
import Lean.Compiler.BinCheck.Sail.Types
import Lean.Compiler.BinCheck.Sail.DecoderX86

/-!
# Pure Raw-Byte ELF64 x86-64 Section, Symbol, and PLT Extractor

Extracts raw `.text` machine-code bytes and symbol/PLT address tables directly
from linked 64-bit x86-64 ELF binaries (`ET_EXEC` / `ET_DYN`) without invoking
`objdump` or `llvm-objdump`.

Refuses unlinked `ET_REL` object files, non-64-bit, big-endian, and non-x86-64
ELF binaries fail-closed.

TODO: Add Mach-O 64-bit ARM64 `__TEXT,__text` extraction once ARM64 Sail support is added.
-/

namespace Lean.Compiler.BinCheck.Sail

/-- Parsed ELF64 section header. -/
structure ElfSection where
  idx     : Nat
  name    : String
  shType  : Nat
  shFlags : Nat
  shAddr  : Nat
  shOff   : Nat
  shSize  : Nat
  shLink  : Nat
  shEntSz : Nat
  deriving Repr, BEq, Inhabited

/-- Parsed ELF64 symbol table entry. -/
structure ElfSymbol where
  name    : String
  value   : Nat
  size    : Nat
  shndx   : Nat
  symType : Nat
  deriving Repr, BEq, Inhabited

/-- Parsed linked ELF64 x86-64 image ready for zero-`objdump` raw-byte decoding. -/
structure ElfImage where
  bytes      : ByteArray
  sections   : List ElfSection
  symbols    : List ElfSymbol
  /-- Virtual address to symbol name map (static `.symtab` + resolved `.plt`/`.plt.sec` stubs). -/
  addrToName : List (Nat × String)
  deriving Inhabited

private def readU8? (bs : ByteArray) (off : Nat) : Option Nat :=
  if h : off < bs.size then some bs[off].toNat else none

private def readU16? (bs : ByteArray) (off : Nat) : Option Nat := do
  let b0 ← readU8? bs off
  let b1 ← readU8? bs (off + 1)
  pure (b0 + b1 * 256)

private def readU32? (bs : ByteArray) (off : Nat) : Option Nat := do
  let lo ← readU16? bs off
  let hi ← readU16? bs (off + 2)
  pure (lo + hi * 65536)

private def readU64? (bs : ByteArray) (off : Nat) : Option Nat := do
  let lo ← readU32? bs off
  let hi ← readU32? bs (off + 4)
  pure (lo + hi * 4294967296)

private def readCString (bs : ByteArray) (startOff endOff : Nat) : String :=
  if startOff >= endOff || endOff > bs.size then ""
  else
    let rec go : Nat → Nat → List Char → String
      | 0, _, acc => String.ofList acc.reverse
      | rem + 1, off, acc =>
        if h : off < bs.size then
          let b := bs[off].toNat
          if b == 0 then String.ofList acc.reverse
          else go rem (off + 1) (Char.ofNat b :: acc)
        else String.ofList acc.reverse
    go (endOff - startOff) startOff []

private def shtSymtab : Nat := 2
private def shtStrtab : Nat := 3
private def shtRela   : Nat := 4
private def shtDynsym : Nat := 11
private def shfExec   : Nat := 4

private def parseRawShdrs (bs : ByteArray) (shoff shentsize shnum : Nat) :
    Except String (List ElfSection) :=
  let rec go : Nat → Nat → List ElfSection → Except String (List ElfSection)
    | 0, _, acc => .ok acc.reverse
    | rem + 1, idx, acc => do
      let off := shoff + idx * shentsize
      if off + 64 > bs.size then
        .error s!"truncated ELF64 section header {idx}"
      let some shName  := readU32? bs off         | .error "truncated sh_name"
      let some shType  := readU32? bs (off + 4)   | .error "truncated sh_type"
      let some shFlags := readU64? bs (off + 8)   | .error "truncated sh_flags"
      let some shAddr  := readU64? bs (off + 16)  | .error "truncated sh_addr"
      let some shOff   := readU64? bs (off + 24)  | .error "truncated sh_offset"
      let some shSize  := readU64? bs (off + 32)  | .error "truncated sh_size"
      let some shLink  := readU32? bs (off + 40)  | .error "truncated sh_link"
      let some shEntSz := readU64? bs (off + 56)  | .error "truncated sh_entsize"
      let s : ElfSection := {
        idx, name := toString shName, shType, shFlags, shAddr, shOff, shSize, shLink, shEntSz
      }
      go rem (idx + 1) (s :: acc)
  go shnum 0 []

private def nameSections (bs : ByteArray) (rawSects : List ElfSection) (shstrndx : Nat) :
    List ElfSection :=
  match rawSects.find? (fun s => s.idx == shstrndx) with
  | none => rawSects
  | some shstr =>
    rawSects.map (fun s =>
      let nameOff := s.name.toNat?.getD 0
      let nm := readCString bs (shstr.shOff + nameOff) (shstr.shOff + shstr.shSize)
      { s with name := nm })

private def parseSymtabSection (bs : ByteArray) (sects : List ElfSection) (symSect : ElfSection) :
    List ElfSymbol :=
  let entSz := if symSect.shEntSz == 0 then 24 else symSect.shEntSz
  if entSz < 24 || symSect.shOff + symSect.shSize > bs.size then []
  else
    let strSect? := sects.find? (fun s => s.idx == symSect.shLink && s.shType == shtStrtab)
    let count := symSect.shSize / entSz
    let rec go : Nat → Nat → List ElfSymbol → List ElfSymbol
      | 0, _, acc => acc.reverse
      | rem + 1, idx, acc =>
        let off := symSect.shOff + idx * entSz
        match readU32? bs off, readU8? bs (off + 4), readU16? bs (off + 6),
              readU64? bs (off + 8), readU64? bs (off + 16) with
        | some stName, some stInfo, some stShndx, some stVal, some stSize =>
          let nm := match strSect? with
            | some ss => readCString bs (ss.shOff + stName) (ss.shOff + ss.shSize)
            | none    => ""
          let sym : ElfSymbol := {
            name := nm, value := stVal, size := stSize,
            shndx := stShndx, symType := stInfo % 16
          }
          go rem (idx + 1) (sym :: acc)
        | _, _, _, _, _ => acc.reverse
    go count 0 []

private def resolvePltStubs (bs : ByteArray) (sects : List ElfSection) : List (Nat × String) :=
  let relaPlt? := sects.find? (fun s => s.name == ".rela.plt" && s.shType == shtRela)
  let pltSec?  := sects.find? (fun s => s.name == ".plt.sec")
  let plt?     := sects.find? (fun s => s.name == ".plt")
  match relaPlt?, pltSec?.orElse (fun _ => plt?) with
  | some rela, some plt =>
    let dynsym? := sects.find? (fun s => s.idx == rela.shLink && s.shType == shtDynsym)
    match dynsym? with
    | none => []
    | some dynsym =>
      let dynSyms := (parseSymtabSection bs sects dynsym).toArray
      let entSz := if rela.shEntSz == 0 then 24 else rela.shEntSz
      if entSz < 24 || rela.shOff + rela.shSize > bs.size then []
      else
        let count := rela.shSize / entSz
        let baseOff : Nat := if plt.name == ".plt.sec" then 0 else 16
        let rec go : Nat → Nat → List (Nat × String) → List (Nat × String)
          | 0, _, acc => acc.reverse
          | rem + 1, idx, acc =>
            let off := rela.shOff + idx * entSz
            match readU64? bs (off + 8) with
            | some rInfo =>
              let symIdx := rInfo / 4294967296
              let stubAddr := plt.shAddr + baseOff + idx * 16
              let acc' :=
                match dynSyms[symIdx]? with
                | some sym =>
                  if !sym.name.isEmpty then (stubAddr, sym.name ++ "@plt") :: acc else acc
                | none => acc
              go rem (idx + 1) acc'
            | none => acc.reverse
        go count 0 []
  | _, _ => []

/-- Parse a linked 64-bit little-endian x86-64 ELF binary directly from raw bytes. -/
def parseElf64X86 (bs : ByteArray) : Except String ElfImage := do
  if bs.size < 64 then
    .error "truncated ELF64 header (< 64 bytes)"
  if readU8? bs 0 != some 0x7f || readU8? bs 1 != some 0x45 ||
     readU8? bs 2 != some 0x4c || readU8? bs 3 != some 0x46 then
    .error "not an ELF binary (bad magic)"
  if readU8? bs 4 != some 2 then
    .error "expected 64-bit ELF (EI_CLASS = 2)"
  if readU8? bs 5 != some 1 then
    .error "expected little-endian ELF (EI_DATA = 1)"
  let some eType := readU16? bs 16 | .error "truncated e_type"
  if eType == 1 then
    .error "refusing unlinked ELF relocatable object (ET_REL): link into an executable or shared library"
  if eType != 2 && eType != 3 then
    .error s!"refusing unsupported ELF type {eType} (expected ET_EXEC=2 or ET_DYN=3)"
  let some eMachine := readU16? bs 18 | .error "truncated e_machine"
  if eMachine != 62 then
    .error s!"expected x86-64 ELF (e_machine=62), got {eMachine}"
  let some eShoff     := readU64? bs 40 | .error "truncated e_shoff"
  let some eShentsize := readU16? bs 58 | .error "truncated e_shentsize"
  let some eShnum     := readU16? bs 60 | .error "truncated e_shnum"
  let some eShstrndx  := readU16? bs 62 | .error "truncated e_shstrndx"
  if eShnum == 0 || eShentsize < 64 then
    .error "ELF binary has no section header table (stripped or malformed)"
  let rawSects ← parseRawShdrs bs eShoff eShentsize eShnum
  let sects := nameSections bs rawSects eShstrndx
  let symtabSyms :=
    match sects.find? (fun s => s.shType == shtSymtab) with
    | some st => parseSymtabSection bs sects st
    | none    => []
  let dynsymSyms :=
    match sects.find? (fun s => s.shType == shtDynsym) with
    | some ds => parseSymtabSection bs sects ds
    | none    => []
  let allSyms := symtabSyms ++ dynsymSyms
  let pltMap := resolvePltStubs bs sects
  let symMap := allSyms.filterMap (fun s =>
    if s.shndx != 0 && s.value != 0 && !s.name.isEmpty then some (s.value, s.name) else none)
  return {
    bytes := bs
    sections := sects
    symbols := allSyms
    addrToName := pltMap ++ symMap
  }

/-- Look up the symbolic name of a call/branch target virtual address. -/
def ElfImage.lookupAddrName? (img : ElfImage) (addr : Nat) : Option String :=
  match img.addrToName.find? (fun p => p.1 == addr) with
  | some (_, nm) => some nm
  | none         => none

/-- Extract the raw machine-code bytes and base virtual address for `symName` from an `ElfImage`.
    If the ELF symbol has `st_size == 0` (common for hand-written assembly labels like `cx.s`),
    infers the end address from the next symbol in the same section. -/
def ElfImage.extractSymbolBytes (img : ElfImage) (symName : String) :
    Except String (BitVec 64 × ByteArray) := do
  let some sym := img.symbols.find? (fun s =>
    s.shndx != 0 && (s.name == symName || s.name == "_" ++ symName))
    | .error s!"symbol `{symName}` not found in ELF symbol table"
  let some sect := img.sections.find? (fun s => s.idx == sym.shndx)
    | .error s!"symbol `{symName}` references missing section {sym.shndx}"
  if (sect.shFlags &&& shfExec) == 0 then
    .error s!"symbol `{symName}` is in non-executable section `{sect.name}`"
  if sym.value < sect.shAddr || sym.value >= sect.shAddr + sect.shSize then
    .error s!"symbol `{symName}` address outside section `{sect.name}`"
  let relOff := sym.value - sect.shAddr
  let symSize :=
    if sym.size > 0 then sym.size
    else
      -- Infer end from the nearest subsequent symbol in the same section
      let sectEnd := sect.shAddr + sect.shSize
      let nextAddr := img.symbols.foldl (fun best s =>
        if s.shndx == sym.shndx && s.value > sym.value && s.value < best then s.value else best) sectEnd
      nextAddr - sym.value
  let fileStart := sect.shOff + relOff
  let fileEnd := fileStart + symSize
  if symSize == 0 || fileEnd > img.bytes.size then
    .error s!"symbol `{symName}` byte slice [{fileStart}, {fileEnd}) out of bounds"
  let slice := img.bytes.extract fileStart fileEnd
  .ok (BitVec.ofNat 64 sym.value, slice)

/-- Extract and decode a symbol directly from raw ELF64 x86-64 bytes — ZERO `objdump`. -/
def ElfImage.decodeSymbol (img : ElfImage) (symName : String) :
    Except String (BitVec 64 × List DecodedInsn) := do
  let (baseAddr, rawBytes) ← img.extractSymbolBytes symName
  let insns ← decodeBytesX86 rawBytes baseAddr
  .ok (baseAddr, insns)

end Lean.Compiler.BinCheck.Sail
