/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
import Lean.Compiler.BinCheck.Manifest

/-!
# Linked-Binary Header Validation & Mach-O Symbol Stub Resolution

Pure, total binary inspection over raw executable bytes (`ByteArray`):
1. Rejects unlinked relocatable object files (Mach-O `MH_OBJECT`, ELF `ET_REL`),
   static archives (`!<arch>\n`), universal/fat Mach-O binaries, core/dSYM files,
   and truncated/unknown binary formats before disassembly runs.
2. For linked 64-bit Mach-O binaries (`MH_EXECUTE`, `MH_DYLIB`, `MH_BUNDLE`,
   `MH_PRELOAD`, `MH_KEXT_BUNDLE`), parses `LC_SEGMENT_64` (`S_SYMBOL_STUBS`
   sections such as `__TEXT,__stubs` / `__TEXT,__auth_stubs`), `LC_SYMTAB`, and
   `LC_DYSYMTAB` directly from the binary to map every stub virtual address to its
   symbol-table name instead of trusting `objdump`'s broken `<_sym+0x...>` labels.
-/

namespace Lean.Compiler.BinCheck.Binary

open Lean.Compiler.BinCheck.Manifest

/-- Supported linked binary container formats. -/
inductive BinaryFormat where
  | elf
  | machO64
  deriving Repr, BEq, DecidableEq, Inhabited

/-- Resolved Mach-O symbol stub table extracted from `LC_SEGMENT_64` (`S_SYMBOL_STUBS`),
    `LC_SYMTAB`, and `LC_DYSYMTAB`. -/
structure MachOStubTable where
  /-- Exact stub entry virtual addresses mapped to their symbol-table name (e.g. `"_free"`). -/
  entries : List (Nat × String) := []
  /-- Half-open virtual address ranges `[addr, addr + size)` of all `S_SYMBOL_STUBS` sections. -/
  ranges  : List (Nat × Nat) := []
  deriving Repr, BEq, Inhabited

def MachOStubTable.lookup? (t : MachOStubTable) (addr : Nat) : Option String :=
  match t.entries.find? (fun p => p.1 == addr) with
  | some (_, nm) => some nm
  | none         => none

def MachOStubTable.inStubSection (t : MachOStubTable) (addr : Nat) : Bool :=
  t.ranges.any (fun r => r.1 ≤ addr && addr < r.2)

/-- Result of validating a linked binary and extracting any Mach-O stub symbol mapping. -/
structure BinaryInfo where
  format   : BinaryFormat
  isa?     : Option Isa := none
  stubs    : MachOStubTable := {}
  /-- Defined non-debug symbol `(name, virtualAddr)` pairs extracted from `LC_SYMTAB`
      (preserving ICF-folded aliases at identical addresses). -/
  symAddrs : List (String × Nat) := []
  deriving Repr, BEq, Inhabited

/-! ## Total Bounds-Checked Binary Readers -/

private def byteAt? (bs : ByteArray) (off : Nat) : Option Nat :=
  if h : off < bs.size then some bs[off].toNat else none

private def readU16? (bs : ByteArray) (off : Nat) (littleEndian : Bool) : Option Nat := do
  let b0 ← byteAt? bs off
  let b1 ← byteAt? bs (off + 1)
  if littleEndian then pure (b0 + b1 * 256)
  else pure (b0 * 256 + b1)

private def readU32? (bs : ByteArray) (off : Nat) (littleEndian : Bool) : Option Nat := do
  let b0 ← byteAt? bs off
  let b1 ← byteAt? bs (off + 1)
  let b2 ← byteAt? bs (off + 2)
  let b3 ← byteAt? bs (off + 3)
  if littleEndian then
    pure (b0 + b1 * 256 + b2 * 65536 + b3 * 16777216)
  else
    pure (b0 * 16777216 + b1 * 65536 + b2 * 256 + b3)

private def readU64? (bs : ByteArray) (off : Nat) (littleEndian : Bool) : Option Nat := do
  let lo ← readU32? bs off littleEndian
  let hi ← readU32? bs (off + 4) littleEndian
  if littleEndian then
    pure (lo + hi * 4294967296)
  else
    pure (lo * 4294967296 + hi)

private def readCString? (bs : ByteArray) (startOff endOff : Nat) : Option String :=
  if startOff >= endOff || endOff > bs.size then none
  else
    let rec go : Nat → Nat → List Char → Option String
      | 0, _, _ => none
      | rem + 1, off, acc =>
        if h : off < bs.size then
          let b := bs[off].toNat
          if b == 0 then some (String.ofList acc.reverse)
          else go rem (off + 1) (Char.ofNat b :: acc)
        else none
    go (endOff - startOff) startOff []

private def hasPrefixBytes (bs : ByteArray) (pat : List Nat) : Bool :=
  let rec go : Nat → List Nat → Bool
    | _, [] => true
    | off, p :: ps =>
      match byteAt? bs off with
      | some b => b == p && go (off + 1) ps
      | none   => false
  go 0 pat

/-! ## Binary Format Constants -/

-- ELF constants
private def elfMagicBytes : List Nat := [0x7f, 0x45, 0x4c, 0x46]
private def etRel  : Nat := 1
private def etExec : Nat := 2
private def etDyn  : Nat := 3
private def etCore : Nat := 4
private def emX8664   : Nat := 62
private def emAarch64 : Nat := 183

-- ar static archive magic: "!<arch>\n"
private def arMagicBytes : List Nat := [0x21, 0x3c, 0x61, 0x72, 0x63, 0x68, 0x3e, 0x0a]

-- Mach-O magic values (read big-endian from bytes 0..3)
private def mhMagic32BE  : Nat := 0xfeedface
private def mhCigam32BE  : Nat := 0xcefaedfe
private def mhMagic64BE  : Nat := 0xfeedfacf
private def mhCigam64BE  : Nat := 0xcffaedfe
private def fatMagicBE   : Nat := 0xcafebabe
private def fatCigamBE   : Nat := 0xbebafeca
private def fatMagic64BE : Nat := 0xcafebabf
private def fatCigam64BE : Nat := 0xbfbafeca

-- Mach-O file types
private def mhObject     : Nat := 0x1
private def mhExecute    : Nat := 0x2
private def mhCore       : Nat := 0x4
private def mhPreload    : Nat := 0x5
private def mhDylib      : Nat := 0x6
private def mhBundle     : Nat := 0x8
private def mhDsym       : Nat := 0xa
private def mhKextBundle : Nat := 0xb

-- Mach-O CPU types
private def cpuTypeX8664 : Nat := 0x01000007
private def cpuTypeArm64 : Nat := 0x0100000c

-- Mach-O load commands & section types
private def lcSymtab    : Nat := 0x02
private def lcDysymtab  : Nat := 0x0b
private def lcSegment64 : Nat := 0x19
private def sSymbolStubs : Nat := 0x08
private def indirectSymbolLocal : Nat := 0x80000000
private def indirectSymbolAbs   : Nat := 0x40000000

/-! ## Mach-O 64-bit Header & Symbol Stub Parser -/

private structure StubSectionInfo where
  addr          : Nat
  size          : Nat
  indirectStart : Nat
  stride        : Nat

private structure SymtabInfo where
  symoff  : Nat
  nsyms   : Nat
  stroff  : Nat
  strsize : Nat

private structure DysymtabInfo where
  indirectsymoff : Nat
  nindirectsyms  : Nat

private def parseSections64 (bs : ByteArray) (le : Bool) :
    Nat → Nat → List StubSectionInfo → Except String (List StubSectionInfo)
  | 0, _, acc => .ok acc.reverse
  | rem + 1, off, acc => do
    let some addr := readU64? bs (off + 32) le
      | .error "truncated Mach-O section_64 header (addr)"
    let some size := readU64? bs (off + 40) le
      | .error "truncated Mach-O section_64 header (size)"
    let some flags := readU32? bs (off + 64) le
      | .error "truncated Mach-O section_64 header (flags)"
    let some reserved1 := readU32? bs (off + 68) le
      | .error "truncated Mach-O section_64 header (reserved1)"
    let some reserved2 := readU32? bs (off + 72) le
      | .error "truncated Mach-O section_64 header (reserved2)"
    let acc' :=
      if flags % 256 == sSymbolStubs then
        { addr, size, indirectStart := reserved1, stride := reserved2 } :: acc
      else acc
    parseSections64 bs le rem (off + 80) acc'

private def parseLoadCmds64 (bs : ByteArray) (le : Bool) (cmdEnd : Nat) :
    Nat → Nat → List StubSectionInfo → Option SymtabInfo → Option DysymtabInfo →
    Except String (List StubSectionInfo × Option SymtabInfo × Option DysymtabInfo)
  | 0, _, stubs, symtab, dysymtab => .ok (stubs.reverse, symtab, dysymtab)
  | rem + 1, off, stubs, symtab, dysymtab => do
    if off + 8 > cmdEnd then
      .error "truncated Mach-O load command header"
    let some cmd := readU32? bs off le
      | .error "truncated Mach-O load command"
    let some cmdsize := readU32? bs (off + 4) le
      | .error "truncated Mach-O load command"
    if cmdsize < 8 || off + cmdsize > cmdEnd then
      .error s!"invalid Mach-O load command size ({cmdsize}) at offset {off}"
    if cmd == lcSegment64 then
      if cmdsize < 72 then
        .error "truncated Mach-O LC_SEGMENT_64 command"
      let some nsects := readU32? bs (off + 64) le
        | .error "truncated Mach-O LC_SEGMENT_64 nsects"
      if 72 + nsects * 80 > cmdsize then
        .error "Mach-O LC_SEGMENT_64 section table exceeds command size"
      let segStubs ← parseSections64 bs le nsects (off + 72) []
      parseLoadCmds64 bs le cmdEnd rem (off + cmdsize) (segStubs.reverse ++ stubs) symtab dysymtab
    else if cmd == lcSymtab then
      if cmdsize < 24 then
        .error "truncated Mach-O LC_SYMTAB command"
      let some symoff := readU32? bs (off + 8) le
        | .error "truncated Mach-O LC_SYMTAB"
      let some nsyms := readU32? bs (off + 12) le
        | .error "truncated Mach-O LC_SYMTAB"
      let some stroff := readU32? bs (off + 16) le
        | .error "truncated Mach-O LC_SYMTAB"
      let some strsize := readU32? bs (off + 20) le
        | .error "truncated Mach-O LC_SYMTAB"
      parseLoadCmds64 bs le cmdEnd rem (off + cmdsize) stubs (some { symoff, nsyms, stroff, strsize }) dysymtab
    else if cmd == lcDysymtab then
      if cmdsize < 80 then
        .error "truncated Mach-O LC_DYSYMTAB command"
      let some indirectsymoff := readU32? bs (off + 56) le
        | .error "truncated Mach-O LC_DYSYMTAB"
      let some nindirectsyms := readU32? bs (off + 60) le
        | .error "truncated Mach-O LC_DYSYMTAB"
      parseLoadCmds64 bs le cmdEnd rem (off + cmdsize) stubs symtab (some { indirectsymoff, nindirectsyms })
    else
      parseLoadCmds64 bs le cmdEnd rem (off + cmdsize) stubs symtab dysymtab

private def resolveStubSectionEntries (bs : ByteArray) (le : Bool)
    (symtab : SymtabInfo) (dysymtab : DysymtabInfo) (sect : StubSectionInfo) :
    Except String (List (Nat × String)) := do
  if sect.size == 0 then
    return []
  if sect.stride == 0 then
    .error "Mach-O S_SYMBOL_STUBS section has zero stub stride (reserved2 = 0)"
  let count := sect.size / sect.stride
  if sect.indirectStart + count > dysymtab.nindirectsyms then
    .error "Mach-O S_SYMBOL_STUBS indirect symbol indices exceed LC_DYSYMTAB table"
  let rec go : Nat → Nat → List (Nat × String) → Except String (List (Nat × String))
    | 0, _, acc => .ok acc.reverse
    | rem + 1, idx, acc => do
      let stubAddr := sect.addr + idx * sect.stride
      let indOff := dysymtab.indirectsymoff + (sect.indirectStart + idx) * 4
      let some symIdx := readU32? bs indOff le
        | .error "truncated Mach-O indirect symbol table entry"
      if (symIdx &&& (indirectSymbolLocal ||| indirectSymbolAbs)) != 0 then
        -- Local/absolute indirect symbol: omit from `entries` so `inStubSection` marks it unresolved.
        go rem (idx + 1) acc
      else
        if symIdx >= symtab.nsyms then
          .error s!"Mach-O indirect symbol index {symIdx} out of bounds (nsyms={symtab.nsyms})"
        let nlistOff := symtab.symoff + symIdx * 16
        let some nStrx := readU32? bs nlistOff le
          | .error "truncated Mach-O nlist_64 entry"
        let some symName := readCString? bs (symtab.stroff + nStrx) (symtab.stroff + symtab.strsize)
          | .error s!"invalid Mach-O string table offset {nStrx} for stub entry {idx}"
        let acc' := if symName.isEmpty then acc else (stubAddr, symName) :: acc
        go rem (idx + 1) acc'
  go count 0 []

private def parseMachOSymAddrs (bs : ByteArray) (le : Bool) (symtab : SymtabInfo) :
    List (String × Nat) :=
  if symtab.symoff + symtab.nsyms * 16 > bs.size || symtab.stroff + symtab.strsize > bs.size then []
  else
    let strEnd := symtab.stroff + symtab.strsize
    let rec go : Nat → Nat → List (String × Nat) → List (String × Nat)
      | 0, _, acc => acc.reverse
      | rem + 1, idx, acc =>
        let off := symtab.symoff + idx * 16
        match readU32? bs off le, byteAt? bs (off + 4), byteAt? bs (off + 5), readU64? bs (off + 8) le with
        | some nStrx, some nType, some nSect, some nVal =>
          if (nType &&& 0xe0) == 0 && (nType &&& 0x0e) == 0x0e && nSect > 0 && nVal != 0 && nStrx < symtab.strsize then
            match readCString? bs (symtab.stroff + nStrx) strEnd with
            | some nm => go rem (idx + 1) (if nm.isEmpty then acc else (nm, nVal) :: acc)
            | none    => go rem (idx + 1) acc
          else go rem (idx + 1) acc
        | _, _, _, _ => go rem (idx + 1) acc
    go symtab.nsyms 0 []

private def inspectMachO64 (bs : ByteArray) (le : Bool) : Except String BinaryInfo := do
  if bs.size < 32 then
    .error "truncated 64-bit Mach-O header"
  let some cputype := readU32? bs 4 le
    | .error "truncated 64-bit Mach-O header (cputype)"
  let some filetype := readU32? bs 12 le
    | .error "truncated 64-bit Mach-O header (filetype)"
  if filetype == mhObject then
    .error "refusing unlinked Mach-O object file (MH_OBJECT): unrelocated branches and local labels (e.g. <ltmp0>) produce invalid disassembly; link into an executable or dylib before auditing"
  else if filetype == mhCore then
    .error "refusing Mach-O core file (MH_CORE): pass a linked executable or dylib"
  else if filetype == mhDsym then
    .error "refusing Mach-O dSYM companion file (MH_DSYM): pass the linked executable or dylib"
  else if !(filetype ∈ [mhExecute, mhDylib, mhBundle, mhPreload, mhKextBundle]) then
    .error s!"refusing unsupported Mach-O file type ({filetype}): pass a linked executable or dylib"
  let some ncmds := readU32? bs 16 le
    | .error "truncated 64-bit Mach-O header (ncmds)"
  let some sizeofcmds := readU32? bs 20 le
    | .error "truncated 64-bit Mach-O header (sizeofcmds)"
  let cmdEnd := 32 + sizeofcmds
  if cmdEnd > bs.size then
    .error "truncated Mach-O load commands (sizeofcmds exceeds file size)"
  let (stubSects, symtab?, dysymtab?) ← parseLoadCmds64 bs le cmdEnd ncmds 32 [] none none
  let nonEmptySects := stubSects.filter (fun s => s.size > 0)
  let ranges := nonEmptySects.map (fun s => (s.addr, s.addr + s.size))
  let isa? : Option Isa :=
    if cputype == cpuTypeArm64 then some .arm64
    else if cputype == cpuTypeX8664 then some .x86_64
    else none
  let symAddrs := match symtab? with
    | some st => parseMachOSymAddrs bs le st
    | none    => []
  if nonEmptySects.isEmpty then
    return { format := .machO64, isa?, stubs := {}, symAddrs }
  let some symtab := symtab?
    | .error "Mach-O binary has S_SYMBOL_STUBS section(s) but is missing LC_SYMTAB"
  let some dysymtab := dysymtab?
    | .error "Mach-O binary has S_SYMBOL_STUBS section(s) but is missing LC_DYSYMTAB"
  if symtab.symoff + symtab.nsyms * 16 > bs.size then
    .error "Mach-O LC_SYMTAB symbol table exceeds file size"
  if symtab.stroff + symtab.strsize > bs.size then
    .error "Mach-O LC_SYMTAB string table exceeds file size"
  if dysymtab.indirectsymoff + dysymtab.nindirectsyms * 4 > bs.size then
    .error "Mach-O LC_DYSYMTAB indirect symbol table exceeds file size"
  let entries ← nonEmptySects.foldlM (fun acc sect => do
    let es ← resolveStubSectionEntries bs le symtab dysymtab sect
    pure (acc ++ es)) []
  return { format := .machO64, isa?, stubs := { entries, ranges }, symAddrs }

private def inspectElf (bs : ByteArray) : Except String BinaryInfo := do
  if bs.size < 20 then
    .error "truncated ELF header"
  let some eiData := byteAt? bs 5
    | .error "truncated ELF header (EI_DATA)"
  let le ←
    if eiData == 1 then pure true
    else if eiData == 2 then pure false
    else .error s!"invalid ELF endianness marker EI_DATA={eiData}"
  let some eType := readU16? bs 16 le
    | .error "truncated ELF header (e_type)"
  let some eMachine := readU16? bs 18 le
    | .error "truncated ELF header (e_machine)"
  if eType == etRel then
    .error "refusing unlinked ELF relocatable object file (ET_REL): unrelocated calls and branches produce invalid disassembly; link into an executable or shared library before auditing"
  else if eType == etCore then
    .error "refusing ELF core dump (ET_CORE): pass a linked executable or shared library"
  else if eType != etExec && eType != etDyn then
    .error s!"refusing unsupported ELF file type ({eType}): pass a linked executable or shared library"
  let isa? : Option Isa :=
    if eMachine == emX8664 then some .x86_64
    else if eMachine == emAarch64 then some .arm64
    else none
  return { format := .elf, isa?, stubs := {} }

/-- Inspect raw binary bytes to ensure the input is a linked executable/shared library
    (refusing unlinked `.o` objects, static archives, and fat/universal binaries) and,
    for 64-bit Mach-O binaries, extract the `__stubs` address-to-symbol table. -/
def inspectBinary (bs : ByteArray) : Except String BinaryInfo := do
  if hasPrefixBytes bs arMagicBytes then
    .error "refusing unlinked static archive (.a): extract and link into an executable or shared library before auditing"
  else if hasPrefixBytes bs elfMagicBytes then
    inspectElf bs
  else
    let some magicBE := readU32? bs 0 false
      | .error "empty or truncated binary file (expected a linked ELF or 64-bit Mach-O binary)"
    if magicBE == mhCigam64BE then
      inspectMachO64 bs true
    else if magicBE == mhMagic64BE then
      inspectMachO64 bs false
    else if magicBE == mhCigam32BE || magicBE == mhMagic32BE then
      let le := magicBE == mhCigam32BE
      let some filetype := readU32? bs 12 le
        | .error "truncated 32-bit Mach-O header"
      if filetype == mhObject then
        .error "refusing unlinked Mach-O object file (MH_OBJECT): unrelocated branches and local labels produce invalid disassembly; link into a 64-bit executable or dylib before auditing"
      else
        .error s!"refusing unsupported 32-bit Mach-O binary (filetype={filetype}): pass a 64-bit linked executable or dylib"
    else if magicBE == fatMagicBE || magicBE == fatCigamBE ||
            magicBE == fatMagic64BE || magicBE == fatCigam64BE then
      .error "refusing universal (fat) Mach-O binary: extract a single architecture slice with `lipo -thin <arch>` before auditing"
    else
      .error "unrecognized binary format (expected a linked ELF or 64-bit Mach-O binary)"

end Lean.Compiler.BinCheck.Binary
