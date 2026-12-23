/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
import Lean.Compiler.BinCheck.Manifest
import Lean.Compiler.BinCheck.Binary
import Lean.Compiler.BinCheck.Audit

/-!
# Raw-Byte 64-Bit ARM64 Mach-O Parser & Pure Total AArch64 Decoder

Zero-`objdump`, `PATH=/nonexistent`-safe raw-byte decoding pipeline for linked 64-bit
little-endian ARM64 Mach-O executables and dynamic libraries (`MH_EXECUTE`, `MH_DYLIB`,
`MH_BUNDLE`, `MH_PRELOAD`, `MH_KEXT_BUNDLE`):

1. Validates the Mach-O 64-bit header (`MH_MAGIC_64` / `CPU_TYPE_ARM64`), rejecting
   unlinked object files (`MH_OBJECT`), fat/universal binaries, 32-bit binaries, ELF
   files, and static archives.
2. Parses `LC_SEGMENT_64` (code sections + `S_SYMBOL_STUBS`), `LC_SYMTAB` (preserving
   ALL defined symbols at identical addresses so Apple linker ICF-folded aliases are
   never dropped), `LC_DYSYMTAB` (resolving `__stubs` / `__auth_stubs` virtual addresses
   to exact callee names), and `LC_FUNCTION_STARTS` (ULEB128 exact function start table).
3. Decodes raw 32-bit little-endian AArch64 machine words directly into `Audit.Instr`
   values using a pure, total decoder (zero `partial`, zero `unsafe`, zero `@[extern]`).
-/

namespace Lean.Compiler.BinCheck.MachOArm64

open Lean.Compiler.BinCheck.Manifest
open Lean.Compiler.BinCheck.Binary
open Lean.Compiler.BinCheck.Audit

/-! ## Total Bounds-Checked Binary Readers -/

private def byteAt? (bs : ByteArray) (off : Nat) : Option Nat :=
  if h : off < bs.size then some bs[off].toNat else none

private def readU16LE? (bs : ByteArray) (off : Nat) : Option Nat := do
  let b0 ← byteAt? bs off
  let b1 ← byteAt? bs (off + 1)
  pure (b0 + b1 * 256)

private def readU32LE? (bs : ByteArray) (off : Nat) : Option Nat := do
  let b0 ← byteAt? bs off
  let b1 ← byteAt? bs (off + 1)
  let b2 ← byteAt? bs (off + 2)
  let b3 ← byteAt? bs (off + 3)
  pure (b0 + b1 * 256 + b2 * 65536 + b3 * 16777216)

private def readU64LE? (bs : ByteArray) (off : Nat) : Option Nat := do
  let lo ← readU32LE? bs off
  let hi ← readU32LE? bs (off + 4)
  pure (lo + hi * 4294967296)

private def readFixedString (bs : ByteArray) (off len : Nat) : String :=
  let rec go : Nat → Nat → List Char → String
    | 0, _, acc => String.ofList acc.reverse
    | rem + 1, pos, acc =>
      match byteAt? bs pos with
      | some b =>
        if b == 0 then String.ofList acc.reverse
        else go rem (pos + 1) (Char.ofNat b :: acc)
      | none => String.ofList acc.reverse
  go len off []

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

/-! ## Mach-O 64-bit Constants & Data Structures -/

private def mhMagic64LE   : Nat := 0xfeedfacf
private def cpuTypeArm64  : Nat := 0x0100000c
private def mhObject      : Nat := 0x1
private def mhExecute     : Nat := 0x2
private def mhCore        : Nat := 0x4
private def mhPreload     : Nat := 0x5
private def mhDylib       : Nat := 0x6
private def mhBundle      : Nat := 0x8
private def mhDsym        : Nat := 0xa
private def mhKextBundle  : Nat := 0xb

private def lcSymtab         : Nat := 0x02
private def lcDysymtab       : Nat := 0x0b
private def lcSegment64      : Nat := 0x19
private def lcFunctionStarts : Nat := 0x26

private def sSymbolStubs           : Nat := 0x08
private def sAttrPureInstructions  : Nat := 0x80000000
private def sAttrSomeInstructions  : Nat := 0x00000400
private def indirectSymbolLocal    : Nat := 0x80000000
private def indirectSymbolAbs      : Nat := 0x40000000

structure MachOSection where
  sectName      : String
  segName       : String
  addr          : Nat
  size          : Nat
  fileOff       : Nat
  flags         : Nat
  indirectStart : Nat
  stride        : Nat
  deriving Repr, BEq, Inhabited

structure MachOSymbol where
  name  : String
  addr  : Nat
  sect  : Nat
  isExt : Bool
  deriving Repr, BEq, Inhabited

structure MachOArm64Image where
  bytes          : ByteArray
  codeSections   : List MachOSection
  symbols        : List MachOSymbol
  functionStarts : List Nat
  stubs          : MachOStubTable
  addrToName     : List (Nat × String)
  deriving Inhabited

private structure SymtabCmd where
  symoff  : Nat
  nsyms   : Nat
  stroff  : Nat
  strsize : Nat

private structure DysymtabCmd where
  indirectsymoff : Nat
  nindirectsyms  : Nat

private structure LinkeditDataCmd where
  dataoff  : Nat
  datasize : Nat

private def parseSections64 (bs : ByteArray) :
    Nat → Nat → List MachOSection → Except String (List MachOSection)
  | 0, _, acc => .ok acc.reverse
  | rem + 1, off, acc => do
    if off + 80 > bs.size then
      .error "truncated Mach-O section_64 header"
    let sectName := readFixedString bs off 16
    let segName := readFixedString bs (off + 16) 16
    let some addr := readU64LE? bs (off + 32) | .error "truncated section_64.addr"
    let some size := readU64LE? bs (off + 40) | .error "truncated section_64.size"
    let some fileOff := readU32LE? bs (off + 48) | .error "truncated section_64.offset"
    let some flags := readU32LE? bs (off + 64) | .error "truncated section_64.flags"
    let some reserved1 := readU32LE? bs (off + 68) | .error "truncated section_64.reserved1"
    let some reserved2 := readU32LE? bs (off + 72) | .error "truncated section_64.reserved2"
    let s : MachOSection := {
      sectName, segName, addr, size, fileOff, flags,
      indirectStart := reserved1, stride := reserved2
    }
    parseSections64 bs rem (off + 80) (s :: acc)

private structure LoadCmdAcc where
  sections    : List MachOSection := []
  textVmAddr? : Option Nat := none
  symtab?     : Option SymtabCmd := none
  dysymtab?   : Option DysymtabCmd := none
  fnStarts?   : Option LinkeditDataCmd := none

private def parseLoadCmds (bs : ByteArray) (cmdEnd : Nat) :
    Nat → Nat → LoadCmdAcc → Except String LoadCmdAcc
  | 0, _, acc => .ok { acc with sections := acc.sections.reverse }
  | rem + 1, off, acc => do
    if off + 8 > cmdEnd then
      .error "truncated Mach-O load command header"
    let some cmd := readU32LE? bs off | .error "truncated Mach-O load command"
    let some cmdsize := readU32LE? bs (off + 4) | .error "truncated Mach-O load command"
    if cmdsize < 8 || off + cmdsize > cmdEnd then
      .error s!"invalid Mach-O load command size ({cmdsize}) at offset {off}"
    if cmd == lcSegment64 then
      if cmdsize < 72 then
        .error "truncated Mach-O LC_SEGMENT_64 command"
      let segName := readFixedString bs (off + 8) 16
      let some vmaddr := readU64LE? bs (off + 24) | .error "truncated LC_SEGMENT_64.vmaddr"
      let some nsects := readU32LE? bs (off + 64) | .error "truncated LC_SEGMENT_64.nsects"
      if 72 + nsects * 80 > cmdsize then
        .error "Mach-O LC_SEGMENT_64 section table exceeds command size"
      let segSects ← parseSections64 bs nsects (off + 72) []
      let textVmAddr? :=
        if segName == "__TEXT" then some vmaddr else acc.textVmAddr?
      parseLoadCmds bs cmdEnd rem (off + cmdsize) {
        acc with
        sections := segSects.reverse ++ acc.sections
        textVmAddr?
      }
    else if cmd == lcSymtab then
      if cmdsize < 24 then .error "truncated LC_SYMTAB"
      let some symoff := readU32LE? bs (off + 8) | .error "truncated LC_SYMTAB"
      let some nsyms := readU32LE? bs (off + 12) | .error "truncated LC_SYMTAB"
      let some stroff := readU32LE? bs (off + 16) | .error "truncated LC_SYMTAB"
      let some strsize := readU32LE? bs (off + 20) | .error "truncated LC_SYMTAB"
      parseLoadCmds bs cmdEnd rem (off + cmdsize) {
        acc with symtab? := some { symoff, nsyms, stroff, strsize }
      }
    else if cmd == lcDysymtab then
      if cmdsize < 80 then .error "truncated LC_DYSYMTAB"
      let some indirectsymoff := readU32LE? bs (off + 56) | .error "truncated LC_DYSYMTAB"
      let some nindirectsyms := readU32LE? bs (off + 60) | .error "truncated LC_DYSYMTAB"
      parseLoadCmds bs cmdEnd rem (off + cmdsize) {
        acc with dysymtab? := some { indirectsymoff, nindirectsyms }
      }
    else if cmd == lcFunctionStarts then
      if cmdsize < 16 then .error "truncated LC_FUNCTION_STARTS"
      let some dataoff := readU32LE? bs (off + 8) | .error "truncated LC_FUNCTION_STARTS"
      let some datasize := readU32LE? bs (off + 12) | .error "truncated LC_FUNCTION_STARTS"
      parseLoadCmds bs cmdEnd rem (off + cmdsize) {
        acc with fnStarts? := some { dataoff, datasize }
      }
    else
      parseLoadCmds bs cmdEnd rem (off + cmdsize) acc

private def parseSymtabEntries (bs : ByteArray) (st : SymtabCmd) :
    Except String (List MachOSymbol) := do
  if st.symoff + st.nsyms * 16 > bs.size then
    .error "Mach-O LC_SYMTAB symbol table exceeds file size"
  if st.stroff + st.strsize > bs.size then
    .error "Mach-O LC_SYMTAB string table exceeds file size"
  let strEnd := st.stroff + st.strsize
  let rec go : Nat → Nat → List MachOSymbol → Except String (List MachOSymbol)
    | 0, _, acc => .ok acc.reverse
    | rem + 1, idx, acc => do
      let nlistOff := st.symoff + idx * 16
      let some nStrx := readU32LE? bs nlistOff | .error "truncated nlist_64"
      let some nType := byteAt? bs (nlistOff + 4) | .error "truncated nlist_64.n_type"
      let some nSect := byteAt? bs (nlistOff + 5) | .error "truncated nlist_64.n_sect"
      let some nValue := readU64LE? bs (nlistOff + 8) | .error "truncated nlist_64.n_value"
      let isStab := (nType &&& 0xe0) != 0
      let typeBits := nType &&& 0x0e
      let isExt := (nType &&& 0x01) != 0
      if !isStab && typeBits == 0x0e && nSect > 0 && nValue != 0 && nStrx < st.strsize then
        match readCString? bs (st.stroff + nStrx) strEnd with
        | some nm =>
          let acc' := if nm.isEmpty then acc else { name := nm, addr := nValue, sect := nSect, isExt } :: acc
          go rem (idx + 1) acc'
        | none => go rem (idx + 1) acc
      else
        go rem (idx + 1) acc
  go st.nsyms 0 []

private def resolveStubSection (bs : ByteArray) (st : SymtabCmd) (ds : DysymtabCmd)
    (sect : MachOSection) : Except String (List (Nat × String)) := do
  if sect.size == 0 then return []
  if sect.stride == 0 then
    .error "Mach-O S_SYMBOL_STUBS section has zero stub stride"
  let count := sect.size / sect.stride
  if sect.indirectStart + count > ds.nindirectsyms then
    .error "Mach-O S_SYMBOL_STUBS indirect symbol indices exceed LC_DYSYMTAB table"
  let strEnd := st.stroff + st.strsize
  let rec go : Nat → Nat → List (Nat × String) → Except String (List (Nat × String))
    | 0, _, acc => .ok acc.reverse
    | rem + 1, idx, acc => do
      let stubAddr := sect.addr + idx * sect.stride
      let indOff := ds.indirectsymoff + (sect.indirectStart + idx) * 4
      let some symIdx := readU32LE? bs indOff | .error "truncated indirect symbol table entry"
      if (symIdx &&& (indirectSymbolLocal ||| indirectSymbolAbs)) != 0 then
        go rem (idx + 1) acc
      else
        if symIdx >= st.nsyms then
          .error s!"Mach-O indirect symbol index {symIdx} out of bounds"
        let nlistOff := st.symoff + symIdx * 16
        let some nStrx := readU32LE? bs nlistOff | .error "truncated nlist_64 entry"
        let some symName := readCString? bs (st.stroff + nStrx) strEnd
          | .error s!"invalid string table offset {nStrx} for stub {idx}"
        let acc' := if symName.isEmpty then acc else (stubAddr, symName) :: acc
        go rem (idx + 1) acc'
  go count 0 []

private def parseFunctionStarts (bs : ByteArray) (baseAddr : Nat) (cmd : LinkeditDataCmd) :
    Except String (List Nat) := do
  if cmd.dataoff + cmd.datasize > bs.size then
    .error "Mach-O LC_FUNCTION_STARTS exceeds file size"
  let endOff := cmd.dataoff + cmd.datasize
  let rec readUleb : Nat → Nat → Nat → Nat → Option (Nat × Nat)
    | 0, _, _, _ => none
    | rem + 1, pos, shift, acc =>
      if pos >= endOff then none
      else
        match byteAt? bs pos with
        | none => none
        | some b =>
          let val := acc + (b % 128) * Nat.pow 2 shift
          if b < 128 then some (val, pos + 1)
          else readUleb rem (pos + 1) (shift + 7) val
  let rec go : Nat → Nat → Nat → List Nat → List Nat
    | 0, _, _, acc => acc.reverse
    | rem + 1, pos, curAddr, acc =>
      if pos >= endOff then acc.reverse
      else
        match readUleb 10 pos 0 0 with
        | none => acc.reverse
        | some (delta, nextPos) =>
          if delta == 0 then acc.reverse
          else
            let nextAddr := curAddr + delta
            go rem nextPos nextAddr (nextAddr :: acc)
  .ok (go cmd.datasize cmd.dataoff baseAddr [])

private def isCodeSection (s : MachOSection) : Bool :=
  s.size > 0 && (
    s.sectName == "__text" ||
    (s.flags &&& sAttrPureInstructions) != 0 ||
    (s.flags &&& sAttrSomeInstructions) != 0
  ) && (s.flags % 256 != sSymbolStubs)

/-- Parse a linked 64-bit little-endian ARM64 Mach-O binary from raw bytes. -/
def parseMachO64Arm64 (bs : ByteArray) : Except String MachOArm64Image := do
  -- Reuse `inspectBinary` first for consistent format / MH_OBJECT / fat / archive rejection.
  let info ← inspectBinary bs
  if info.format != .machO64 then
    .error "expected a linked 64-bit Mach-O binary"
  if info.isa? != some .arm64 then
    .error "expected an ARM64 (CPU_TYPE_ARM64) Mach-O binary"
  let some magicLE := readU32LE? bs 0 | .error "truncated Mach-O header"
  if magicLE != mhMagic64LE then
    .error "expected little-endian 64-bit Mach-O (MH_MAGIC_64)"
  let some cputype := readU32LE? bs 4 | .error "truncated Mach-O header (cputype)"
  if cputype != cpuTypeArm64 then
    .error s!"expected CPU_TYPE_ARM64, got {cputype}"
  let some filetype := readU32LE? bs 12 | .error "truncated Mach-O header (filetype)"
  if !(filetype ∈ [mhExecute, mhDylib, mhBundle, mhPreload, mhKextBundle]) then
    .error s!"refusing unsupported Mach-O file type ({filetype})"
  let some ncmds := readU32LE? bs 16 | .error "truncated Mach-O header (ncmds)"
  let some sizeofcmds := readU32LE? bs 20 | .error "truncated Mach-O header (sizeofcmds)"
  let cmdEnd := 32 + sizeofcmds
  if cmdEnd > bs.size then
    .error "truncated Mach-O load commands"
  let acc ← parseLoadCmds bs cmdEnd ncmds 32 {}
  let codeSections := acc.sections.filter isCodeSection
  let stubSections := acc.sections.filter (fun s => s.size > 0 && s.flags % 256 == sSymbolStubs)
  let symbols ← match acc.symtab? with
    | some st => parseSymtabEntries bs st
    | none    => pure []
  let stubEntries ←
    if stubSections.isEmpty then pure []
    else
      let some st := acc.symtab? | .error "Mach-O S_SYMBOL_STUBS without LC_SYMTAB"
      let some ds := acc.dysymtab? | .error "Mach-O S_SYMBOL_STUBS without LC_DYSYMTAB"
      if ds.indirectsymoff + ds.nindirectsyms * 4 > bs.size then
        .error "Mach-O LC_DYSYMTAB indirect symbol table exceeds file size"
      stubSections.foldlM (fun entries sect => do
        let es ← resolveStubSection bs st ds sect
        pure (entries ++ es)) []
  let stubRanges := stubSections.map (fun s => (s.addr, s.addr + s.size))
  let stubs : MachOStubTable := { entries := stubEntries, ranges := stubRanges }
  let textBase := acc.textVmAddr?.getD (codeSections.head?.map (·.addr) |>.getD 0)
  let functionStarts ← match acc.fnStarts? with
    | some cmd => parseFunctionStarts bs textBase cmd
    | none     => pure []
  let symAddrPairs := symbols.map (fun s => (s.addr, s.name))
  let addrToName := stubEntries ++ symAddrPairs
  return {
    bytes := bs
    codeSections
    symbols
    functionStarts
    stubs
    addrToName
  }

/-! ## Symbol Resolution, ICF Alias Lookup & Function Byte Extraction -/

private def stripLeadingUnderscore (s : String) : String :=
  if s.startsWith "_" then (s.drop 1).toString else s

private def symNameMatches (target cand : String) : Bool :=
  cand == target ||
  cand == "_" ++ target ||
  stripLeadingUnderscore cand == stripLeadingUnderscore target

/-- Resolve a symbol name (with or without leading `_`) to its virtual address. -/
def MachOArm64Image.resolveSymbolAddr? (img : MachOArm64Image) (name : String) : Option Nat :=
  (img.symbols.find? (fun s => symNameMatches name s.name)).map (·.addr)

/-- Return all symbol names in `LC_SYMTAB` that share virtual address `addr` (ICF aliases). -/
def MachOArm64Image.aliasesAtAddr (img : MachOArm64Image) (addr : Nat) : List String :=
  (img.symbols.filter (fun s => s.addr == addr)).map (·.name)

/-- Look up the display name for a branch/call target address (stubs take precedence). -/
def MachOArm64Image.lookupTargetName (img : MachOArm64Image) (addr : Nat) : String :=
  match img.stubs.lookup? addr with
  | some nm => nm
  | none =>
    match img.addrToName.find? (fun p => p.1 == addr) with
    | some (_, nm) => nm
    | none => s!"0x{String.ofList (Nat.toDigits 16 addr)}"

private def isLocalTempLabel (nm : String) : Bool :=
  let s := stripLeadingUnderscore nm
  s.startsWith "ltmp" || s.startsWith "Ltmp" || s.startsWith "LBB"

private def smallestStrictlyGreater (lo hi : Nat) (xs : List Nat) : Nat :=
  xs.foldl (fun best a => if lo < a && a < best then a else best) hi

/-- Extract the raw machine-code bytes and starting virtual address for `symName`. -/
def MachOArm64Image.extractSymbolBytes (img : MachOArm64Image) (symName : String) :
    Except String (Nat × ByteArray) := do
  let some addr := img.resolveSymbolAddr? symName
    | .error s!"symbol `{symName}` not found in Mach-O LC_SYMTAB"
  let some sect := img.codeSections.find? (fun s => s.addr ≤ addr && addr < s.addr + s.size)
    | .error s!"symbol `{symName}` at address {addr} is not in an executable code section"
  let sectEnd := sect.addr + sect.size
  let endFromFnStarts := smallestStrictlyGreater addr sectEnd img.functionStarts
  let symCandidates :=
    img.symbols.filterMap (fun s =>
      if s.addr > addr && s.addr < sectEnd && !isLocalTempLabel s.name then
        some s.addr
      else none)
  let endAddr :=
    if img.functionStarts.contains addr then
      -- LC_FUNCTION_STARTS gives exact function boundaries (never split by internal labels).
      endFromFnStarts
    else
      smallestStrictlyGreater addr endFromFnStarts symCandidates
  if endAddr ≤ addr then
    .error s!"symbol `{symName}` has zero byte length"
  let byteLen := endAddr - addr
  if byteLen % 4 != 0 then
    .error s!"symbol `{symName}` has non-4-byte-aligned code size ({byteLen})"
  let fileStart := sect.fileOff + (addr - sect.addr)
  if fileStart + byteLen > img.bytes.size then
    .error s!"symbol `{symName}` code range exceeds Mach-O file size"
  return (addr, img.bytes.extract fileStart (fileStart + byteLen))

/-! ## Pure Total 32-Bit AArch64 Instruction Decoder -/

private def bits (w hi lo : Nat) : Nat :=
  (w / Nat.pow 2 lo) % Nat.pow 2 (hi - lo + 1)

private def bit (w idx : Nat) : Nat :=
  (w / Nat.pow 2 idx) % 2

private def signExt (v width : Nat) : Int :=
  let half := Nat.pow 2 (width - 1)
  if v >= half then Int.ofNat v - Int.ofNat (Nat.pow 2 width)
  else Int.ofNat v

private def gprName (sf : Bool) (r : Nat) (spAt31 : Bool) : String :=
  if r == 31 then
    if spAt31 then (if sf then "sp" else "wsp")
    else (if sf then "xzr" else "wzr")
  else
    (if sf then "x" else "w") ++ toString r

private def simdRegName (pfx : String) (r : Nat) : String :=
  pfx ++ toString r

private def condCodeName : Nat → String
  | 0  => "eq"
  | 1  => "ne"
  | 2  => "cs"
  | 3  => "cc"
  | 4  => "mi"
  | 5  => "pl"
  | 6  => "vs"
  | 7  => "vc"
  | 8  => "hi"
  | 9  => "ls"
  | 10 => "ge"
  | 11 => "lt"
  | 12 => "gt"
  | 13 => "le"
  | 14 => "al"
  | _  => "nv"

private def addSignedAddr (pc : Nat) (delta : Int) : Nat :=
  let res : Int := Int.ofNat pc + delta
  if res < 0 then 0 else res.toNat

private def mkInstr (pc : Nat) (mnem : String) (ops : List Operand)
    (width : Nat := 8) (raw : String := "") : Instr :=
  {
    addr := pc
    mnemonic := mnem
    operands := ops
    raw := if raw.isEmpty then mnem else raw
    width := width
    wrWidth := width
    dstNarrow := false
  }

/-- Decode one AArch64 Data-Processing (Immediate) instruction (`bits[28:26] = 0b100`). -/
private def decodeDpImm (pc w : Nat) : Instr :=
  let sf := bit w 31 == 1
  let op0 := bits w 25 23
  let rw := if sf then 8 else 4
  if op0 == 0 || op0 == 1 then
    -- PC-rel addressing: ADR / ADRP
    let op := bit w 31
    let immlo := bits w 30 29
    let immhi := bits w 23 5
    let rd := bits w 4 0
    let imm21 := immhi * 4 + immlo
    let rdName := gprName true rd false
    if op == 0 then
      let target := addSignedAddr pc (signExt imm21 21)
      mkInstr pc "adr" [.reg rdName, .imm (Int.ofNat target)] 8
    else
      let page := (pc / 4096) * 4096
      let target := addSignedAddr page (signExt imm21 21 * 4096)
      mkInstr pc "adrp" [.reg rdName, .imm (Int.ofNat target)] 8
  else if op0 == 2 || op0 == 3 then
    -- Add/Subtract (immediate)
    let isSub := bit w 30 == 1
    let isSetFlags := bit w 29 == 1
    let sh := bit w 22
    let imm12 := bits w 21 10
    let immVal : Int := Int.ofNat (if sh == 1 then imm12 * 4096 else imm12)
    let rn := bits w 9 5
    let rd := bits w 4 0
    let rnName := gprName sf rn true
    if isSetFlags && rd == 31 then
      let mnem := if isSub then "cmp" else "cmn"
      mkInstr pc mnem [.reg rnName, .imm immVal] rw
    else
      let rdName := gprName sf rd (!isSetFlags)
      let mnem :=
        if isSub then (if isSetFlags then "subs" else "sub")
        else (if isSetFlags then "adds" else "add")
      mkInstr pc mnem [.reg rdName, .reg rnName, .imm immVal] rw
  else if op0 == 4 then
    -- Logical (immediate): AND / ORR / EOR / ANDS
    let opc := bits w 30 29
    let rn := bits w 9 5
    let rd := bits w 4 0
    let rnName := gprName sf rn false
    if opc == 3 && rd == 31 then
      mkInstr pc "tst" [.reg rnName, .imm 1] rw
    else
      let rdName := gprName sf rd (opc != 3)
      let mnem :=
        match opc with
        | 0 => "and"
        | 1 => "orr"
        | 2 => "eor"
        | _ => "ands"
      -- Bitmask immediates are always non-zero valid bitmasks.
      mkInstr pc mnem [.reg rdName, .reg rnName, .imm 1] rw
  else if op0 == 5 then
    -- Move wide (immediate): MOVN / MOVZ / MOVK
    let opc := bits w 30 29
    let hw := bits w 22 21
    let imm16 := bits w 20 5
    let rd := bits w 4 0
    let rdName := gprName sf rd false
    let shifted := imm16 * Nat.pow 2 (hw * 16)
    match opc with
    | 0 =>
      -- MOVN: bitwise NOT of shifted imm16; only zero when all 1s (impossible for 16-bit mask in 32/64b)
      mkInstr pc "movn" [.reg rdName, .imm (Int.ofNat shifted + 1)] rw
    | 2 =>
      mkInstr pc "movz" [.reg rdName, .imm (Int.ofNat shifted)] rw
    | 3 =>
      mkInstr pc "movk" [.reg rdName, .imm (Int.ofNat imm16)] rw
    | _ =>
      mkInstr pc s!"arm64_raw_{w}" [] rw
  else if op0 == 6 then
    -- Bitfield: SBFM / BFM / UBFM
    let opc := bits w 30 29
    let immr := bits w 21 16
    let imms := bits w 15 10
    let rn := bits w 9 5
    let rd := bits w 4 0
    let rdName := gprName sf rd false
    let rnName := gprName sf rn false
    let mnem :=
      match opc with
      | 0 => "sbfm"
      | 1 => "bfm"
      | 2 => "ubfm"
      | _ => s!"arm64_raw_{w}"
    mkInstr pc mnem [.reg rdName, .reg rnName, .imm (Int.ofNat immr), .imm (Int.ofNat imms)] rw
  else
    -- Extract: EXTR (`sf 00 100111 N 0 Rm imms Rn Rd`, require op21=0, opc=0, N=sf, and imms<32 if !sf)
    let opc := bits w 30 29
    let nBit := bit w 22 == 1
    let o0 := bit w 21
    let rm := bits w 20 16
    let imms := bits w 15 10
    let rn := bits w 9 5
    let rd := bits w 4 0
    if opc == 0 && o0 == 0 && nBit == sf && (sf || imms < 32) then
      let rdName := gprName sf rd false
      let rnName := gprName sf rn false
      let rmName := gprName sf rm false
      mkInstr pc "extr" [.reg rdName, .reg rnName, .reg rmName, .imm (Int.ofNat imms)] rw
    else
      mkInstr pc s!"arm64_extr_{w}" [] rw

/-- Decode one AArch64 Branch / Exception / System instruction (`bits[28:26] = 0b101`). -/
private def decodeBranchSys (lookup : Nat → String) (pc w : Nat) : Instr :=
  let op0 := bits w 31 29
  if op0 == 0 || op0 == 4 then
    -- Unconditional branch (immediate): B / BL
    let imm26 := bits w 25 0
    let target := addSignedAddr pc (signExt imm26 26 * 4)
    let mnem := if op0 == 0 then "b" else "bl"
    mkInstr pc mnem [.label (lookup target) (some target)] 8
  else if op0 == 1 || op0 == 5 then
    let b25 := bit w 25
    let b24 := bit w 24
    if b25 == 0 then
      -- Compare & branch (immediate): CBZ / CBNZ
      let sf := bit w 31 == 1
      let imm19 := bits w 23 5
      let rt := bits w 4 0
      let target := addSignedAddr pc (signExt imm19 19 * 4)
      let mnem := if b24 == 0 then "cbz" else "cbnz"
      mkInstr pc mnem [.reg (gprName sf rt false), .label (lookup target) (some target)] (if sf then 8 else 4)
    else
      -- Test & branch (immediate): TBZ / TBNZ
      let b5 := bit w 31
      let b40 := bits w 23 19
      let bitNum := b5 * 32 + b40
      let imm14 := bits w 18 5
      let rt := bits w 4 0
      let target := addSignedAddr pc (signExt imm14 14 * 4)
      let mnem := if b24 == 0 then "tbz" else "tbnz"
      mkInstr pc mnem [.reg (gprName (b5 == 1) rt false), .imm (Int.ofNat bitNum), .label (lookup target) (some target)] 8
  else if op0 == 2 then
    -- Conditional branch (immediate): B.<cond>
    if bit w 25 == 0 && bit w 24 == 0 && bit w 4 == 0 then
      let imm19 := bits w 23 5
      let cond := bits w 3 0
      let target := addSignedAddr pc (signExt imm19 19 * 4)
      let mnem :=
        if cond == 14 || cond == 15 then "b"
        else "b." ++ condCodeName cond
      mkInstr pc mnem [.label (lookup target) (some target)] 8
    else
      mkInstr pc s!"arm64_raw_{w}" [] 8
  else if op0 == 6 then
    let b25 := bit w 25
    let b24 := bit w 24
    if b25 == 0 && b24 == 0 then
      -- Exception generation: BRK / SVC / HLT
      let opc := bits w 23 21
      let ll := bits w 1 0
      let imm16 := bits w 20 5
      if opc == 1 && ll == 0 then
        mkInstr pc "brk" [.imm (Int.ofNat imm16)] 8
      else
        mkInstr pc s!"arm64_exc_{opc}" [.imm (Int.ofNat imm16)] 8
    else if b25 == 0 && b24 == 1 then
      -- System instructions: NOP / HINT / BTI / PACIASP / AUTIASP / DMB / DSB / ISB / CFINV
      if w == 0xd503201f then mkInstr pc "nop" [] 8
      else if w == 0xd503233f then mkInstr pc "paciasp" [] 8
      else if w == 0xd503237f then mkInstr pc "pacibsp" [] 8
      else if w == 0xd50323bf then mkInstr pc "autiasp" [] 8
      else if w == 0xd50323ff then mkInstr pc "autibsp" [] 8
      else if w == 0xd50320ff then mkInstr pc "xpaclri" [] 8
      else if w == 0xd500401f then mkInstr pc "cfinv" [] 8
      else if bits w 31 12 == 0xd5032 && bits w 4 0 == 0x1f then
        let crm := bits w 11 8
        let op2 := bits w 7 5
        if crm == 4 && (op2 == 0 || op2 == 2 || op2 == 4 || op2 == 6) then
          mkInstr pc "bti" [] 8
        else
          mkInstr pc "hint" [] 8
      else if bits w 31 12 == 0xd5033 && bits w 4 0 == 0x1f then
        let op2 := bits w 7 5
        if op2 == 4 then mkInstr pc "dsb" [] 8
        else if op2 == 5 then mkInstr pc "dmb" [] 8
        else if op2 == 6 then mkInstr pc "isb" [] 8
        else mkInstr pc s!"arm64_sys_{w}" [] 8
      else
        mkInstr pc s!"arm64_sys_{w}" [] 8
    else if b25 == 1 then
      -- Unconditional branch (register): BR / BLR / RET / RETAA / RETAB
      -- Require exact op2=0x1f, op3=0, op4=0 on plain forms so reserved/PAC variants fail closed.
      let opc := bits w 24 21
      let op2 := bits w 20 16
      let op3 := bits w 15 10
      let rn := bits w 9 5
      let op4 := bits w 4 0
      if w == 0xd65f0bff then
        mkInstr pc "retaa" [] 8
      else if w == 0xd65f0fff then
        mkInstr pc "retab" [] 8
      else if op2 == 0x1f && op3 == 0 && op4 == 0 then
        if opc == 0 then
          mkInstr pc "br" [.reg (gprName true rn false)] 8
        else if opc == 1 then
          mkInstr pc "blr" [.reg (gprName true rn false)] 8
        else if opc == 2 then
          if rn == 30 then mkInstr pc "ret" [] 8
          else mkInstr pc "ret" [.reg (gprName true rn false)] 8
        else
          mkInstr pc s!"arm64_brreg_{w}" [] 8
      else
        mkInstr pc s!"arm64_brreg_{w}" [] 8
    else
      mkInstr pc s!"arm64_raw_{w}" [] 8
  else
    mkInstr pc s!"arm64_raw_{w}" [] 8

/-- Decode one AArch64 Data-Processing (Register) instruction (`bits[27:25] = 0b101`). -/
private def decodeDpReg (pc w : Nat) : Instr :=
  let sf := bit w 31 == 1
  let rw := if sf then 8 else 4
  let b28 := bit w 28
  let b24 := bit w 24
  if b28 == 0 && b24 == 0 then
    -- Logical (shifted register)
    let opc := bits w 30 29
    let shift := bits w 23 22
    let nBit := bit w 21
    let rm := bits w 20 16
    let imm6 := bits w 15 10
    let rn := bits w 9 5
    let rd := bits w 4 0
    let rdName := gprName sf rd false
    let rnName := gprName sf rn false
    let rmName := gprName sf rm false
    if opc == 1 && nBit == 0 && rn == 31 && shift == 0 && imm6 == 0 then
      -- Canonical register move: `orr rd, xzr, rm` -> `mov rd, rm` (preserves pointer provenance!)
      mkInstr pc "mov" [.reg rdName, .reg rmName] rw
    else if opc == 1 && nBit == 1 && rn == 31 then
      mkInstr pc "mvn" [.reg rdName, .reg rmName] rw
    else if opc == 3 && nBit == 0 && rd == 31 then
      mkInstr pc "tst" [.reg rnName, .reg rmName] rw
    else
      let mnem :=
        match opc, nBit with
        | 0, 0 => "and"
        | 0, 1 => "bic"
        | 1, 0 => "orr"
        | 1, 1 => "orn"
        | 2, 0 => "eor"
        | 2, 1 => "eon"
        | 3, 0 => "ands"
        | _, _ => "bics"
      mkInstr pc mnem [.reg rdName, .reg rnName, .reg rmName] rw
  else if b28 == 0 && b24 == 1 then
    -- Add/Subtract (shifted register if bit 21 = 0, extended register if bit 21 = 1)
    let isSub := bit w 30 == 1
    let isSetFlags := bit w 29 == 1
    let isExt := bit w 21 == 1
    let rm := bits w 20 16
    let rn := bits w 9 5
    let rd := bits w 4 0
    let rnName := gprName sf rn isExt
    let rmName := gprName sf rm false
    if isSetFlags && rd == 31 then
      let mnem := if isSub then "cmp" else "cmn"
      mkInstr pc mnem [.reg rnName, .reg rmName] rw
    else if isSub && !isExt && rn == 31 then
      let mnem := if isSetFlags then "negs" else "neg"
      mkInstr pc mnem [.reg (gprName sf rd false), .reg rmName] rw
    else
      let rdName := gprName sf rd (isExt && !isSetFlags)
      let mnem :=
        if isSub then (if isSetFlags then "subs" else "sub")
        else (if isSetFlags then "adds" else "add")
      mkInstr pc mnem [.reg rdName, .reg rnName, .reg rmName] rw
  else if b28 == 1 && b24 == 0 then
    let op2 := bits w 23 21
    let b30 := bit w 30
    let b29 := bit w 29
    let rm := bits w 20 16
    let rn := bits w 9 5
    let rd := bits w 4 0
    let rdName := gprName sf rd false
    let rnName := gprName sf rn false
    let rmName := gprName sf rm false
    if op2 == 0 then
      -- Add/Subtract with carry (ADC/ADCS/SBC/SBCS) or RMIF/SETF8/SETF16
      let o6 := bits w 15 10
      if o6 == 0 then
        let mnem :=
          if b30 == 0 then (if b29 == 0 then "adc" else "adcs")
          else (if b29 == 0 then "sbc" else "sbcs")
        mkInstr pc mnem [.reg rdName, .reg rnName, .reg rmName] rw
      else if b30 == 0 && b29 == 1 && bits w 14 10 == 0x10 && bit w 4 == 0 then
        mkInstr pc "rmif" [.reg rnName, .imm (Int.ofNat (bits w 20 15))] rw
      else if b30 == 0 && b29 == 1 && bits w 20 15 == 0 && bits w 13 10 == 2 then
        let mnem := if bit w 14 == 0 then "setf8" else "setf16"
        mkInstr pc mnem [.reg (gprName false rn false)] 4
      else
        mkInstr pc s!"arm64_dpreg0_{w}" [] rw
    else if op2 == 2 then
      -- Conditional compare (register / immediate): CCMP / CCMN
      let mnem := if b30 == 1 then "ccmp" else "ccmn"
      if bit w 11 == 0 then
        mkInstr pc mnem [.reg rnName, .reg rmName] rw
      else
        mkInstr pc mnem [.reg rnName, .imm (Int.ofNat rm)] rw
    else if op2 == 4 then
      -- Conditional select: CSEL / CSINC / CSINV / CSNEG
      let o2 := bit w 10
      let mnem :=
        match b30, o2 with
        | 0, 0 => "csel"
        | 0, 1 => "csinc"
        | 1, 0 => "csinv"
        | _, _ => "csneg"
      mkInstr pc mnem [.reg rdName, .reg rnName, .reg rmName] rw
    else if op2 == 6 && b30 == 0 then
      -- Data-processing (2 source): UDIV, SDIV, LSLV, LSRV, ASRV, RORV, CRC32*, CSSC
      let opcode := bits w 15 10
      let mnem :=
        match opcode with
        | 2  => "udiv"
        | 3  => "sdiv"
        | 8  => "lslv"
        | 9  => "lsrv"
        | 10 => "asrv"
        | 11 => "rorv"
        | 16 => "crc32b"
        | 17 => "crc32h"
        | 18 => "crc32w"
        | 19 => "crc32x"
        | 20 => "crc32cb"
        | 21 => "crc32ch"
        | 22 => "crc32cw"
        | 23 => "crc32cx"
        | 24 => "smax"
        | 25 => "umax"
        | 26 => "smin"
        | 27 => "umin"
        | _  => s!"arm64_dp2_{opcode}"
      mkInstr pc mnem [.reg rdName, .reg rnName, .reg rmName] rw
    else if op2 == 6 && b30 == 1 then
      -- Data-processing (1 source): RBIT, REV16, REV32, REV, CLZ, CLS, CTZ, CNT, ABS
      let opcode := bits w 15 10
      let mnem :=
        match opcode with
        | 0 => "rbit"
        | 1 => "rev16"
        | 2 => if sf then "rev32" else "rev"
        | 3 => "rev"
        | 4 => "clz"
        | 5 => "cls"
        | 6 => "ctz"
        | 7 => "cnt"
        | 8 => "abs"
        | _ => s!"arm64_dp1_{opcode}"
      mkInstr pc mnem [.reg rdName, .reg rnName] rw
    else
      mkInstr pc s!"arm64_dpreg_{w}" [] rw
  else
    -- Data-processing (3 source): MADD, MSUB, SMADDL, SMSUBL, SMULH, UMADDL, UMSUBL, UMULH
    let op31 := bits w 23 21
    let rm := bits w 20 16
    let o0 := bit w 15
    let ra := bits w 14 10
    let rn := bits w 9 5
    let rd := bits w 4 0
    let rdName := gprName sf rd false
    let rnName := gprName sf rn false
    let rmName := gprName sf rm false
    let raName := gprName sf ra false
    match op31, o0 with
    | 0, 0 =>
      if ra == 31 then mkInstr pc "mul" [.reg rdName, .reg rnName, .reg rmName] rw
      else mkInstr pc "madd" [.reg rdName, .reg rnName, .reg rmName, .reg raName] rw
    | 0, 1 =>
      if ra == 31 then mkInstr pc "mneg" [.reg rdName, .reg rnName, .reg rmName] rw
      else mkInstr pc "msub" [.reg rdName, .reg rnName, .reg rmName, .reg raName] rw
    | 1, 0 =>
      if ra == 31 then mkInstr pc "smull" [.reg (gprName true rd false), .reg (gprName false rn false), .reg (gprName false rm false)] 8
      else mkInstr pc "smaddl" [.reg (gprName true rd false), .reg (gprName false rn false), .reg (gprName false rm false), .reg (gprName true ra false)] 8
    | 1, 1 =>
      if ra == 31 then mkInstr pc "smnegl" [.reg (gprName true rd false), .reg (gprName false rn false), .reg (gprName false rm false)] 8
      else mkInstr pc "smsubl" [.reg (gprName true rd false), .reg (gprName false rn false), .reg (gprName false rm false), .reg (gprName true ra false)] 8
    | 2, 0 =>
      mkInstr pc "smulh" [.reg (gprName true rd false), .reg (gprName true rn false), .reg (gprName true rm false)] 8
    | 5, 0 =>
      if ra == 31 then mkInstr pc "umull" [.reg (gprName true rd false), .reg (gprName false rn false), .reg (gprName false rm false)] 8
      else mkInstr pc "umaddl" [.reg (gprName true rd false), .reg (gprName false rn false), .reg (gprName false rm false), .reg (gprName true ra false)] 8
    | 5, 1 =>
      if ra == 31 then mkInstr pc "umnegl" [.reg (gprName true rd false), .reg (gprName false rn false), .reg (gprName false rm false)] 8
      else mkInstr pc "umsubl" [.reg (gprName true rd false), .reg (gprName false rn false), .reg (gprName false rm false), .reg (gprName true ra false)] 8
    | 6, 0 =>
      mkInstr pc "umulh" [.reg (gprName true rd false), .reg (gprName true rn false), .reg (gprName true rm false)] 8
    | _, _ =>
      mkInstr pc s!"arm64_dp3_{w}" [] rw

/-- Decode one AArch64 Load/Store instruction (`bit 27 = 1, bit 25 = 0`). -/
private def decodeLoadStore (pc w : Nat) : Instr :=
  let op0 := bits w 29 28
  let vBit := bit w 26
  let b24 := bit w 24
  let size := bits w 31 30
  let opc := bits w 23 22
  let rn := bits w 9 5
  let rt := bits w 4 0
  let rnName := gprName true rn true
  if op0 == 0 && vBit == 0 && b24 == 0 then
    -- Load/Store Exclusive, Load-Acquire / Store-Release, Compare-and-Swap
    let o2 := bit w 23
    let lBit := bit w 22
    let o1 := bit w 21
    let o0 := bit w 15
    let rs := bits w 20 16
    let rt2 := bits w 14 10
    let sf := size == 3
    let wBytes := Nat.pow 2 size
    let rtName := gprName sf rt false
    let rsName := gprName false rs false
    if o2 == 1 && o1 == 0 && o0 == 1 then
      -- Ordered non-exclusive: LDAR / STLR (in Arm A64 DIT allowlist)
      let mnem :=
        match size, lBit with
        | 0, 1 => "ldarb"
        | 1, 1 => "ldarh"
        | _, 1 => "ldar"
        | 0, _ => "stlrb"
        | 1, _ => "stlrh"
        | _, _ => "stlr"
      mkInstr pc mnem [.reg rtName, .mem rnName none 0 1] wBytes
    else if o1 == 1 && o2 == 0 then
      -- Load/Store exclusive pair (non-DIT atomic!)
      let mnem := if lBit == 1 then (if o0 == 1 then "ldaxp" else "ldxp") else (if o0 == 1 then "stlxp" else "stxp")
      if lBit == 1 then
        mkInstr pc mnem [.reg rtName, .reg (gprName sf rt2 false), .mem rnName none 0 1] wBytes
      else
        mkInstr pc mnem [.reg rsName, .reg rtName, .reg (gprName sf rt2 false), .mem rnName none 0 1] wBytes
    else if o1 == 1 && o2 == 1 then
      -- Compare and swap: CAS* (non-DIT atomic!)
      mkInstr pc "cas" [.reg (gprName sf rs false), .reg rtName, .mem rnName none 0 1] wBytes
    else
      -- Load/Store exclusive single: LDXR / STXR / LDAXR / STLXR (non-DIT atomic!)
      let mnem := if lBit == 1 then (if o0 == 1 then "ldaxr" else "ldxr") else (if o0 == 1 then "stlxr" else "stxr")
      if lBit == 1 then
        mkInstr pc mnem [.reg rtName, .mem rnName none 0 1] wBytes
      else
        mkInstr pc mnem [.reg rsName, .reg rtName, .mem rnName none 0 1] wBytes
  else if op0 == 1 && b24 == 0 then
    -- Load register (literal)
    let imm19 := bits w 23 5
    let target := addSignedAddr pc (signExt imm19 19 * 4)
    if vBit == 0 then
      let (mnem, sf, wBytes) :=
        match size with
        | 0 => ("ldr", false, 4)
        | 1 => ("ldr", true, 8)
        | 2 => ("ldrsw", true, 4)
        | _ => ("prfm", true, 8)
      if mnem == "prfm" then
        mkInstr pc s!"arm64_prfm_{w}" [.label "lit" (some target)] 8
      else mkInstr pc mnem [.reg (gprName sf rt false), .label "lit" (some target)] wBytes
    else
      let (pfx, wBytes) := match size with | 0 => ("s", 4) | 1 => ("d", 8) | _ => ("q", 16)
      mkInstr pc "ldr" [.reg (simdRegName pfx rt), .label "lit" (some target)] wBytes
  else if op0 == 2 then
    -- Load/Store Register Pair (LDP / STP / LDNP / STNP / LDPSW)
    let mode := bits w 24 23
    let lBit := bit w 22
    let imm7 := bits w 21 15
    let rt2 := bits w 14 10
    if vBit == 0 then
      let (mnem, sf, wBytes) :=
        match size, lBit, mode with
        | 0, 0, 0 => ("stnp", false, 4)
        | 0, 1, 0 => ("ldnp", false, 4)
        | 2, 0, 0 => ("stnp", true, 8)
        | 2, 1, 0 => ("ldnp", true, 8)
        | 0, 0, _ => ("stp", false, 4)
        | 0, 1, _ => ("ldp", false, 4)
        | 1, 1, _ => ("ldpsw", true, 4)
        | 2, 0, _ => ("stp", true, 8)
        | 2, 1, _ => ("ldp", true, 8)
        | _, _, _ => (s!"arm64_pair_{w}", true, 8)
      let disp : Int := signExt imm7 7 * Int.ofNat wBytes
      let rt1Name := gprName sf rt false
      let rt2Name := gprName sf rt2 false
      if mode == 1 then
        -- Post-index: `ldp/stp rt1, rt2, [rn], #disp`
        mkInstr pc mnem [.reg rt1Name, .reg rt2Name, .mem rnName none 0 1, .imm disp] wBytes
      else if mode == 3 then
        -- Pre-index: `ldp/stp rt1, rt2, [rn, #disp]!` (`!` in `raw` signals pre-index to `Audit.stepArm64Abs`)
        mkInstr pc mnem [.reg rt1Name, .reg rt2Name, .mem rnName none disp 1] wBytes s!"{mnem} !"
      else
        mkInstr pc mnem [.reg rt1Name, .reg rt2Name, .mem rnName none disp 1] wBytes
    else
      let (pfx, wBytes) := match size with | 0 => ("s", 4) | 1 => ("d", 8) | _ => ("q", 16)
      let disp : Int := signExt imm7 7 * Int.ofNat wBytes
      let mnem := if lBit == 1 then (if mode == 0 then "ldnp" else "ldp") else (if mode == 0 then "stnp" else "stp")
      let r1 := simdRegName pfx rt
      let r2 := simdRegName pfx rt2
      if mode == 1 then
        mkInstr pc mnem [.reg r1, .reg r2, .mem rnName none 0 1, .imm disp] wBytes
      else if mode == 3 then
        mkInstr pc mnem [.reg r1, .reg r2, .mem rnName none disp 1] wBytes s!"{mnem} !"
      else
        mkInstr pc mnem [.reg r1, .reg r2, .mem rnName none disp 1] wBytes
  else if op0 == 3 then
    -- Load/Store Single Register (unsigned imm, unscaled imm, pre/post-index, reg offset, LSE atomic)
    if vBit == 0 then
      let decodeKind (unscaled : Bool) : Option (String × Bool × Nat) :=
        match size, opc with
        | 0, 0 => some (if unscaled then "sturb" else "strb", false, 1)
        | 0, 1 => some (if unscaled then "ldurb" else "ldrb", false, 1)
        | 0, 2 => some (if unscaled then "ldursb" else "ldrsb", true, 1)
        | 0, 3 => some (if unscaled then "ldursb" else "ldrsb", false, 1)
        | 1, 0 => some (if unscaled then "sturh" else "strh", false, 2)
        | 1, 1 => some (if unscaled then "ldurh" else "ldrh", false, 2)
        | 1, 2 => some (if unscaled then "ldursh" else "ldrsh", true, 2)
        | 1, 3 => some (if unscaled then "ldursh" else "ldrsh", false, 2)
        | 2, 0 => some (if unscaled then "stur" else "str", false, 4)
        | 2, 1 => some (if unscaled then "ldur" else "ldr", false, 4)
        | 2, 2 => some (if unscaled then "ldursw" else "ldrsw", true, 4)
        | 3, 0 => some (if unscaled then "stur" else "str", true, 8)
        | 3, 1 => some (if unscaled then "ldur" else "ldr", true, 8)
        | 3, 2 => some ("prfm", true, 8)
        | _, _ => none
      if b24 == 1 then
        -- Unsigned immediate offset
        let imm12 := bits w 21 10
        match decodeKind false with
        | some ("prfm", _, _) =>
          let disp : Int := Int.ofNat (imm12 * 8)
          mkInstr pc s!"arm64_prfm_{w}" [.mem rnName none disp 1] 8
        | some (mnem, sf, wBytes) =>
          let disp : Int := Int.ofNat (imm12 * Nat.pow 2 size)
          mkInstr pc mnem [.reg (gprName sf rt false), .mem rnName none disp 1] wBytes
        | none => mkInstr pc s!"arm64_ls_{w}" [] 8
      else
        let b21 := bit w 21
        let subOp := bits w 11 10
        if b21 == 0 then
          let simm9 := signExt (bits w 20 12) 9
          if subOp == 0 then
            -- Unscaled immediate: LDUR / STUR
            match decodeKind true with
            | some ("prfm", _, _) =>
              mkInstr pc s!"arm64_prfm_{w}" [.mem rnName none simm9 1] 8
            | some (mnem, sf, wBytes) =>
              mkInstr pc mnem [.reg (gprName sf rt false), .mem rnName none simm9 1] wBytes
            | none => mkInstr pc s!"arm64_ls_{w}" [] 8
          else if subOp == 1 then
            -- Post-index
            match decodeKind false with
            | some (mnem, sf, wBytes) =>
              mkInstr pc mnem [.reg (gprName sf rt false), .mem rnName none 0 1, .imm simm9] wBytes
            | none => mkInstr pc s!"arm64_ls_{w}" [] 8
          else if subOp == 3 then
            -- Pre-index
            match decodeKind false with
            | some (mnem, sf, wBytes) =>
              mkInstr pc mnem [.reg (gprName sf rt false), .mem rnName none simm9 1] wBytes s!"{mnem} !"
            | none => mkInstr pc s!"arm64_ls_{w}" [] 8
          else
            -- Unprivileged LDTR / STTR
            match decodeKind false with
            | some (mnem, sf, wBytes) =>
              let m' :=
                if mnem == "str" then "sttr" else if mnem == "ldr" then "ldtr"
                else if mnem == "strb" then "sttrb" else if mnem == "ldrb" then "ldtrb"
                else if mnem == "strh" then "sttrh" else if mnem == "ldrh" then "ldtrh"
                else mnem
              mkInstr pc m' [.reg (gprName sf rt false), .mem rnName none simm9 1] wBytes
            | none => mkInstr pc s!"arm64_ls_{w}" [] 8
        else
          if subOp == 2 then
            -- Register offset: `ldr/str rt, [rn, rm, extend #shift]`
            let rm := bits w 20 16
            let opt := bits w 15 13
            let sBit := bit w 12
            let rmSf := (opt &&& 1) == 1
            let sc := if sBit == 1 then Nat.pow 2 size else 1
            match decodeKind false with
            | some ("prfm", _, _) =>
              mkInstr pc s!"arm64_prfm_{w}" [.mem rnName (some (gprName rmSf rm false)) 0 sc] 8
            | some (mnem, sf, wBytes) =>
              mkInstr pc mnem [.reg (gprName sf rt false), .mem rnName (some (gprName rmSf rm false)) 0 sc] wBytes
            | none => mkInstr pc s!"arm64_ls_{w}" [] 8
          else if subOp == 0 && bit w 15 == 0 then
            -- LSE Atomic memory operations (LDADD/LDCLR/LDEOR/LDSET/LDSMAX/LDSMIN/LDUMAX/LDUMIN/SWP)
            -- Non-DIT atomic! Decoded with atomic mnemonic so `Doit.isAtomicOp` flags them as `non-doit`.
            let rs := bits w 20 16
            let aOp := bits w 14 12
            let sf := size == 3
            let wBytes := Nat.pow 2 size
            let mnem :=
              if opc == 0 && aOp == 0 then "ldadd"
              else if opc == 0 && aOp == 1 then "ldclr"
              else if opc == 0 && aOp == 2 then "ldeor"
              else if opc == 0 && aOp == 3 then "ldset"
              else if opc == 0 && aOp == 4 then "ldsmax"
              else if opc == 0 && aOp == 5 then "ldsmin"
              else if opc == 0 && aOp == 6 then "ldumax"
              else if opc == 0 && aOp == 7 then "ldumin"
              else "swp"
            mkInstr pc mnem [.reg (gprName sf rs false), .reg (gprName sf rt false), .mem rnName none 0 1] wBytes
          else if subOp == 0 && opc == 1 && bits w 20 12 == 0x1fc then
            -- LDAPR
            let sf := size == 3
            let wBytes := Nat.pow 2 size
            let mnem := match size with | 0 => "ldaprb" | 1 => "ldaprh" | _ => "ldapr"
            mkInstr pc mnem [.reg (gprName sf rt false), .mem rnName none 0 1] wBytes
          else
            mkInstr pc s!"arm64_ls_{w}" [] 8
    else
      -- SIMD/FP single load/store (`vBit == 1`): decode with `q`/`d`/`s`/`h`/`b` register so
      -- `hasSimdOperand` catches any SIMD touch of secrets as `non-doit`.
      let isQuad := size == 0 && (opc == 2 || opc == 3)
      let isLoad := (opc &&& 1) == 1
      let (pfx, wBytes, shift) :=
        if isQuad then ("q", 16, 4)
        else match size with
          | 0 => ("b", 1, 0)
          | 1 => ("h", 2, 1)
          | 2 => ("s", 4, 2)
          | _ => ("d", 8, 3)
      let rName := simdRegName pfx rt
      if b24 == 1 then
        let disp : Int := Int.ofNat (bits w 21 10 * Nat.pow 2 shift)
        mkInstr pc (if isLoad then "ldr" else "str") [.reg rName, .mem rnName none disp 1] wBytes
      else if bit w 21 == 0 then
        let simm9 := signExt (bits w 20 12) 9
        let subOp := bits w 11 10
        if subOp == 0 then
          mkInstr pc (if isLoad then "ldur" else "stur") [.reg rName, .mem rnName none simm9 1] wBytes
        else if subOp == 1 then
          mkInstr pc (if isLoad then "ldr" else "str") [.reg rName, .mem rnName none 0 1, .imm simm9] wBytes
        else if subOp == 3 then
          let mnem := if isLoad then "ldr" else "str"
          mkInstr pc mnem [.reg rName, .mem rnName none simm9 1] wBytes s!"{mnem} !"
        else
          mkInstr pc s!"arm64_fpls_{w}" [] wBytes
      else if bits w 11 10 == 2 then
        let rm := bits w 20 16
        let opt := bits w 15 13
        let sc := if bit w 12 == 1 then Nat.pow 2 shift else 1
        mkInstr pc (if isLoad then "ldr" else "str") [.reg rName, .mem rnName (some (gprName ((opt &&& 1) == 1) rm false)) 0 sc] wBytes
      else
        mkInstr pc s!"arm64_fpls_{w}" [] wBytes
  else
    mkInstr pc s!"arm64_ls_{w}" [] 8

/-- Decode one AArch64 Scalar FP / AdvSIMD instruction (`bits[27:25] ∈ {0b011, 0b111}`).
    Only decodes exact verified encodings with full opcode/rmode masks and fails closed
    (`arm64_simdfp_<word>` -> `unmodelled-instruction`) on all other FP/SIMD words so
    secret-dependent conversions/compares (e.g. `scvtf`, `fcmp`) can never bypass auditing. -/
private def decodeSimdFp (pc w : Nat) : Instr :=
  let rd := bits w 4 0
  let rn := bits w 9 5
  let rm := bits w 20 16
  -- Exact FMOV between GPR and scalar FP register: `sf 0 0 11110 ftype 1 00 110/111 000000 Rn Rd`
  if bits w 30 24 == 0x1e && bit w 21 == 1 && bits w 20 19 == 0 && bits w 15 10 == 0 then
    let sf := bit w 31 == 1
    let opcode := bits w 18 16
    let ftype := bits w 23 22
    if (ftype == 0 && !sf) || (ftype == 1 && sf) then
      let fPfx := if ftype == 1 then "d" else "s"
      if opcode == 6 then
        -- fmov Xd/Wd, Dn/Sn
        mkInstr pc "fmov" [.reg (gprName sf rd false), .reg (simdRegName fPfx rn)] (if sf then 8 else 4)
      else if opcode == 7 then
        -- fmov Dd/Sd, Xn/Wn
        mkInstr pc "fmov" [.reg (simdRegName fPfx rd), .reg (gprName sf rn false)] (if sf then 8 else 4)
      else
        mkInstr pc s!"arm64_simdfp_{w}" [] 16
    else
      mkInstr pc s!"arm64_simdfp_{w}" [] 16
  else if bits w 31 24 == 0x1e && bit w 21 == 1 && bits w 11 10 == 2 then
    -- Exact Scalar FP 2-source (fmul/fdiv/fadd/fsub): `0 0 0 11110 ftype 1 Rm opc 10 Rn Rd`
    let ftype := bits w 23 22
    let opc := bits w 15 12
    if (ftype == 0 || ftype == 1) && opc ≤ 3 then
      let fPfx := if ftype == 1 then "d" else "s"
      let mnem := match opc with | 0 => "fmul" | 1 => "fdiv" | 2 => "fadd" | _ => "fsub"
      mkInstr pc mnem [.reg (simdRegName fPfx rd), .reg (simdRegName fPfx rn), .reg (simdRegName fPfx rm)] 8
    else
      mkInstr pc s!"arm64_simdfp_{w}" [] 16
  else if bit w 31 == 0 && bits w 29 21 == 0x070 && bits w 15 10 == 0x03 && bits w 20 16 != 0 then
    -- Exact AdvSIMD DUP (general): `0 Q 0 01110000 imm5 0 00011 Rn Rd`
    let q := bit w 30
    mkInstr pc "dup" [.reg (simdRegName "v" rd), .reg (gprName (q == 1) rn false)] 16
  else if bit w 31 == 0 && bits w 29 21 == 0x070 && bits w 15 10 == 0x0f && bits w 20 16 != 0 then
    -- Exact AdvSIMD UMOV: `0 Q 0 01110000 imm5 0 01111 Rn Rd`
    let q := bit w 30
    mkInstr pc "umov" [.reg (gprName (q == 1) rd false), .reg (simdRegName "v" rn)] 8
  else if bit w 31 == 0 && bits w 29 21 == 0x171 && bits w 15 10 == 0x07 then
    -- Exact AdvSIMD EOR (vector): `0 Q 1 01110 00 1 Rm 000111 Rn Rd`
    mkInstr pc "eor.16b" [.reg (simdRegName "v" rd), .reg (simdRegName "v" rn), .reg (simdRegName "v" rm)] 16
  else
    -- Fail closed on all other FP/SIMD/SVE encodings (including `scvtf`, `fcmp`, etc.).
    mkInstr pc s!"arm64_simdfp_{w}" [] 16

/-- Pure total decoder for a single 32-bit little-endian AArch64 machine word. -/
def decodeOneArm64 (lookup : Nat → String) (pc w : Nat) : Instr :=
  let op0 := bits w 28 25
  if bits w 31 16 == 0 then
    mkInstr pc "udf" [.imm (Int.ofNat (bits w 15 0))] 4
  else if op0 == 0x8 || op0 == 0x9 then
    decodeDpImm pc w
  else if op0 == 0xa || op0 == 0xb then
    decodeBranchSys lookup pc w
  else if (op0 &&& 0x5) == 0x4 then
    decodeLoadStore pc w
  else if (op0 &&& 0x7) == 0x5 then
    decodeDpReg pc w
  else if (op0 &&& 0x7) == 0x7 then
    decodeSimdFp pc w
  else
    mkInstr pc s!"arm64_raw_{w}" [] 4

/-- Decode a 4-byte-aligned AArch64 byte buffer starting at virtual address `baseAddr`
    into an `Audit.FnIR`. -/
def decodeBytesArm64 (lookup : Nat → String) (symName : String) (baseAddr : Nat)
    (code : ByteArray) : Except String FnIR := do
  if code.size % 4 != 0 then
    .error s!"AArch64 code buffer for `{symName}` is not 4-byte aligned ({code.size} bytes)"
  let n := code.size / 4
  let rec go : Nat → Nat → List Instr → Except String (List Instr)
    | 0, _, acc => .ok acc.reverse
    | rem + 1, idx, acc => do
      let off := idx * 4
      let some w := readU32LE? code off | .error "truncated AArch64 instruction word"
      let ins := decodeOneArm64 lookup (baseAddr + off) w
      go rem (idx + 1) (ins :: acc)
  let instrs ← go n 0 []
  return { name := symName, isa := .arm64, instrs, unparsed := [] }

/-- Extract and decode `symName` from a parsed 64-bit ARM64 Mach-O image directly from raw bytes. -/
def MachOArm64Image.decodeSymbol (img : MachOArm64Image) (symName : String) :
    Except String (Nat × FnIR) := do
  let (addr, code) ← img.extractSymbolBytes symName
  let fn ← decodeBytesArm64 img.lookupTargetName symName addr code
  return (addr, fn)

end Lean.Compiler.BinCheck.MachOArm64
