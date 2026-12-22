/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
import Lean.Compiler.BinCheck.Manifest
import Lean.Compiler.BinCheck.Doit
import Lean.Compiler.BinCheck.Binary

/-!
# Multi-ISA Disassembly-Text Parser and Static Taint/Residue Linter

Implements:
1. Multi-ISA instruction IR (`Operand`, `Instr`, `FnIR`).
2. A parser for the TEXT printed by `objdump -d` / `llvm-objdump -d` (x86-64 AT&T syntax and
   ARM64). Nothing is decoded from bytes here; the disassembler is trusted. Lines inside a
   symbol that are not understood are recorded (`FnIR.unparsed`) and fail the symbol.
3. An all-path fixed-point abstract taint and stack/heap residue analyzer
   (`auditFn : Isa → SymbolSpec → FnIR → AuditReport`), reporting:
   - secret-dependent conditional branches and indirect jumps/calls (`secretBranches`)
   - secret-dependent memory addresses (`secretAddrs`)
   - secret-dependent variable shift/rotate counts (`secretShiftCounts`)
   - non-DOIT / non-DIT instructions on secret operands (`nonDoitOps`)
   - secrets stored where they cannot be tracked (`untracked-secret-store`)
   - stack spills (`secretSpillStores`, `liveSecretSlotsAtCall`, `unwipedSecretSlotsAtRet`)
   - explicit heap zero-stores before `free` (`zeroStoresBeforeFree` vs `expectWipeBytes`)
   - non-`NDEBUG` assert calls (`assertCalls`) and outlined functions (`outlinedCalls`)
   - anything it has no model for (`unparsed-line`, `unmodelled-instruction`, `no-fixpoint`)

There is no soundness theorem for any of this; see Section 4.
-/

namespace Lean.Compiler.BinCheck.Audit

open Lean.Compiler.BinCheck.Manifest
open Lean.Compiler.BinCheck.Doit
open Lean.Compiler.BinCheck.Binary

/-! ## Section 1: Multi-ISA Instruction IR -/

inductive Operand where
  | reg   (name : String)
  | imm   (val : Int)
  | mem   (base : String) (index : Option String) (disp : Int) (scale : Nat := 1)
  | label (target : String) (addr : Option Nat := none)
  deriving Repr, BEq, DecidableEq, Inhabited

structure Instr where
  addr     : Nat
  mnemonic : String
  operands : List Operand
  raw      : String := ""
  /-- Upper bound on the bytes a memory operand of this instruction touches (0 = unknown). -/
  width    : Nat := 0
  /-- Bytes a store by this instruction is known to overwrite (0 = unknown, clears nothing). -/
  wrWidth  : Nat := 0
  /-- x86-64: the last operand is an 8- or 16-bit register, so writing it keeps the other bits. -/
  dstNarrow : Bool := false
  deriving Repr, BEq, DecidableEq, Inhabited

structure FnIR where
  name   : String
  isa    : Isa
  instrs : List Instr
  /-- Lines inside the symbol that are neither an instruction nor a byte-continuation line.
      Any entry here makes `auditFn` fail the symbol. -/
  unparsed : List String := []
  deriving Repr, BEq, Inhabited

/-! ## Section 2: `objdump -d` / `llvm-objdump -d` Disassembly Parser -/

private def trimStr (s : String) : String :=
  s.trimAscii.toString

private def hexCharVal (c : Char) : Option Nat :=
  if '0' ≤ c && c ≤ '9' then some (c.toNat - '0'.toNat)
  else if 'a' ≤ c && c ≤ 'f' then some (c.toNat - 'a'.toNat + 10)
  else if 'A' ≤ c && c ≤ 'F' then some (c.toNat - 'A'.toNat + 10)
  else none

def parseHexNat? (s : String) : Option Nat :=
  let t := trimStr s
  let t := if strStartsWith t "0x" || strStartsWith t "0X" then (t.drop 2).toString else t
  let cs := t.toList
  if cs.isEmpty then none
  else
    cs.foldlM (fun acc c =>
      match hexCharVal c with
      | some d => some (acc * 16 + d)
      | none   => none) 0

def parseDecNat? (s : String) : Option Nat :=
  let cs := (trimStr s).toList
  if cs.isEmpty then none
  else
    cs.foldlM (fun acc c =>
      if c.isDigit then some (acc * 10 + (c.toNat - '0'.toNat)) else none) 0

def parseIntLit? (s : String) : Option Int :=
  let t := trimStr s
  let (neg, body) :=
    if strStartsWith t "-" then (true, (t.drop 1).toString)
    else if strStartsWith t "+" then (false, (t.drop 1).toString)
    else (false, t)
  let nOpt :=
    if strStartsWith body "0x" || strStartsWith body "0X" then parseHexNat? body
    else parseDecNat? body
  match nOpt with
  | some n => some (if neg then -(Int.ofNat n) else Int.ofNat n)
  | none   => none

/-- Detect target ISA from `objdump -d` header text. -/
def detectIsaFromObjdump (txt : String) : Option Isa :=
  let low := txt.toLower
  if (low.splitOn "arm64").length > 1 || (low.splitOn "aarch64").length > 1 then
    some .arm64
  else if (low.splitOn "x86-64").length > 1 || (low.splitOn "x86_64").length > 1 then
    some .x86_64
  else
    none

private def stripLineComment (isa : Isa) (s : String) : String :=
  let s1 := match s.splitOn "//" with | h :: _ => h | [] => s
  let s2 := match s1.splitOn ";" with | h :: _ => h | [] => s1
  let s3 := match isa with
    | .x86_64 => match s2.splitOn "#" with | h :: _ => h | [] => s2
    | .arm64  => s2
  trimStr s3

private def splitOperandsTop (s : String) : List String :=
  let rec go : List Char → Nat → List Char → List String → List String
    | [], _, cur, acc =>
      let tok := trimStr (String.ofList cur.reverse)
      let acc' := if tok.isEmpty then acc else tok :: acc
      acc'.reverse
    | c :: rest, depth, cur, acc =>
      if c == '(' || c == '[' then
        go rest (depth + 1) (c :: cur) acc
      else if c == ')' || c == ']' then
        go rest (depth - 1) (c :: cur) acc
      else if c == ',' && depth == 0 then
        let tok := trimStr (String.ofList cur.reverse)
        let acc' := if tok.isEmpty then acc else tok :: acc
        go rest 0 [] acc'
      else
        go rest depth (c :: cur) acc
  go s.toList 0 [] []

private def extractAngleLabel? (s : String) : Option String :=
  let cs := s.toList
  let rec findLt : List Char → Option (List Char)
    | [] => none
    | '<' :: rest => some rest
    | _ :: rest => findLt rest
  let rec takeUntilGt : List Char → List Char → Option String
    | [], _ => none
    | '>' :: _, acc => some (String.ofList acc.reverse)
    | c :: rest, acc => takeUntilGt rest (c :: acc)
  match findLt cs with
  | some rest => takeUntilGt rest []
  | none      => none

private def stripPercent (s : String) : String :=
  let t := trimStr s
  if strStartsWith t "%" then (t.drop 1).toString else t

/-- Parse an AT&T memory operand. A missing base (`disp(,%idx,s)`) or a bare
    segment/absolute address is given the pseudo-base `"abs"`; `"rip"` and `"abs"` both
    denote global data. An unparseable displacement makes the whole operand unparseable. -/
private def parseX86Mem (s : String) : Option Operand :=
  let s0 := trimStr s
  let s0 := if strStartsWith s0 "*" then (s0.drop 1).toString else s0
  let s' := match s0.splitOn ":" with
    | [_, rhs] => trimStr rhs
    | _        => s0
  match s'.splitOn "(" with
  | [dispStr, rest] =>
    let inside := match rest.splitOn ")" with | h :: _ => trimStr h | [] => ""
    if inside.isEmpty then none
    else
      let dispOpt : Option Int :=
        if (trimStr dispStr).isEmpty then some 0 else parseIntLit? dispStr
      match dispOpt with
      | none => none
      | some disp =>
        let parts := (inside.splitOn ",").map trimStr
        let baseOf (b : String) : String :=
          if b.isEmpty then "abs" else Isa.normalizeReg .x86_64 (stripPercent b)
        let idxOf (idx : String) : Option String :=
          if idx.isEmpty then none else some (Isa.normalizeReg .x86_64 (stripPercent idx))
        match parts with
        | [b] => if b.isEmpty then none else some (.mem (baseOf b) none disp 1)
        | [b, idx] => some (.mem (baseOf b) (idxOf idx) disp 1)
        | b :: idx :: sc :: _ => some (.mem (baseOf b) (idxOf idx) disp ((parseDecNat? sc).getD 1))
        | [] => none
  | _ => none

/-- Parse one AT&T operand. Anything that cannot be understood becomes `.label t none`,
    which the x86-64 transfer function rejects in non-branch instructions. -/
private def parseX86Operand (tok : String) : Operand :=
  let t := trimStr tok
  if strStartsWith t "$" then
    match parseIntLit? (t.drop 1).toString with
    | some n => .imm n
    | none   => .label t none
  else if strStartsWith t "*" then
    -- indirect branch/call target: `*%reg`, `*disp(base,idx,s)` or `*absaddr`
    let inner := trimStr (t.drop 1).toString
    if containsChar inner '(' then (parseX86Mem inner).getD (.label t none)
    else if strStartsWith inner "%" then .reg (Isa.normalizeReg .x86_64 (stripPercent inner))
    else
      match parseHexNat? inner with
      | some a => .mem "abs" none (Int.ofNat a) 1
      | none   => .label t none
  else if containsChar t '(' then
    match parseX86Mem t with
    | some op => op
    | none    => .label t none
  else if strStartsWith t "%" then
    if containsChar t ':' then
      -- segment-relative absolute address, e.g. `%fs:0x28`
      match t.splitOn ":" with
      | [_, rhs] =>
        match parseIntLit? rhs with
        | some d => .mem "abs" none d 1
        | none   => .label t none
      | _ => .label t none
    else .reg (Isa.normalizeReg .x86_64 (stripPercent t))
  else
    match extractAngleLabel? t with
    | some lbl =>
      let addrStr := match t.splitOn " " with | h :: _ => h | [] => ""
      .label lbl (parseHexNat? addrStr)
    | none =>
      match parseHexNat? t with
      | some a => .label t (some a)
      | none   => .label t none

private def isArm64RegTok (s : String) : Bool :=
  let t := normMnem s
  t == "sp" || t == "wsp" || t == "xzr" || t == "wzr" || t == "fp" || t == "lr" ||
  match t.toList with
  | 'x' :: d :: _ | 'w' :: d :: _ | 'v' :: d :: _ | 'q' :: d :: _ | 'd' :: d :: _ | 's' :: d :: _ | 'h' :: d :: _ | 'b' :: d :: _ =>
    d.isDigit
  | _ => false

private def parseArm64Mem (tok : String) : Option Operand :=
  let t := trimStr tok
  let t := if t.endsWith "!" then (t.dropEnd 1).toString else t
  if !strStartsWith t "[" then none
  else
    let inner := match (t.drop 1).toString.splitOn "]" with
      | h :: _ => trimStr h
      | []     => ""
    let parts := (inner.splitOn ",").map trimStr
    match parts with
    | [b] =>
      some (.mem (Isa.normalizeReg .arm64 b) none 0 1)
    | [b, second] =>
      let bn := Isa.normalizeReg .arm64 b
      if strStartsWith second "#" then
        match parseIntLit? (second.drop 1).toString with
        | some disp => some (.mem bn none disp 1)
        | none      => some (.mem "?" none 0 1)   -- unknown base: loads secret, secret stores reported
      else if isArm64RegTok second then
        some (.mem bn (some (Isa.normalizeReg .arm64 second)) 0 1)
      else
        some (.mem "?" none 0 1)
    | b :: second :: shiftPart :: _ =>
      let bn := Isa.normalizeReg .arm64 b
      let bn := if isArm64RegTok second then bn else "?"
      let idxOpt := if isArm64RegTok second then some (Isa.normalizeReg .arm64 second) else none
      let scale :=
        if strStartsWith (normMnem shiftPart) "lsl" then
          match shiftPart.splitOn "#" with
          | [_, sh] =>
            let shAmt := (parseDecNat? sh).getD 0
            Nat.pow 2 shAmt
          | _ => 1
        else 1
      some (.mem bn idxOpt 0 scale)
    | [] => none

private def parseArm64Operand (isCtrlFlow : Bool) (tok : String) : Operand :=
  let t := trimStr tok
  if strStartsWith t "#" then
    .imm ((parseIntLit? (t.drop 1).toString).getD 0)
  else if strStartsWith t "[" then
    (parseArm64Mem t).getD (.label t none)
  else if isArm64RegTok t then
    .reg (Isa.normalizeReg .arm64 t)
  else
    match extractAngleLabel? t with
    | some lbl =>
      let addrStr := match t.splitOn " " with | h :: _ => h | [] => ""
      .label lbl (parseHexNat? addrStr)
    | none =>
      if isCtrlFlow then
        match parseHexNat? t with
        | some a => .label t (some a)
        | none   => .label t none
      else
        match parseIntLit? t with
        | some n => .imm n
        | none   => .label t none

private def isHexByteToken (s : String) : Bool :=
  let cs := s.toList
  (cs.length == 2 || cs.length == 8) && cs.all (fun c => (hexCharVal c).isSome)

/-- x86-64 alignment padding such as `data16 data16 cs nopw 0x0(%rax,%rax,1)`: a nop behind
    redundant prefixes. Returns the nop and its operand text. Prefixes in front of anything
    other than a nop are left alone (and end up as an unmodelled instruction). -/
private def x86PrefixedNop? (b : String) : Option (String × String) :=
  let spaced := String.ofList (b.toList.map (fun c => if c == '\t' then ' ' else c))
  let words := (spaced.splitOn " ").filter (fun w => !w.isEmpty)
  let rec strip : List String → List String
    | w :: ws => if normMnem w ∈ ["data16", "addr32", "cs", "ds", "es", "ss"] then strip ws else w :: ws
    | []      => []
  match strip words with
  | w :: ws =>
    if (w :: ws).length < words.length && normMnem w ∈ ["nop", "nopw", "nopl"] then
      some (normMnem w, String.intercalate " " ws)
    else none
  | [] => none

private def splitMnemonicAndOps (isa : Isa) (body : String) : Option (String × String) :=
  let b := stripLineComment isa body
  if b.isEmpty then none
  else if isa == .x86_64 && (x86PrefixedNop? b).isSome then x86PrefixedNop? b
  else
    let rec takeTok : List Char → List Char → (String × String)
      | [], acc => (String.ofList acc.reverse, "")
      | c :: rest, acc =>
        if c == ' ' || c == '\t' then
          (String.ofList acc.reverse, trimStr (String.ofList rest))
        else
          takeTok rest (c :: acc)
    let (tok1, rest1) := takeTok b.toList []
    if tok1.isEmpty then none
    else if isa == .x86_64 && (normMnem tok1 == "notrack" || normMnem tok1 == "bnd") then
      -- CET / MPX branch prefixes do not change what the branch does
      let (tok2, rest2) := takeTok rest1.toList []
      if tok2.isEmpty then some (normMnem tok1, "")
      else some (normMnem tok2, rest2)
    else if isa == .x86_64 && (normMnem tok1 == "lock" || normMnem tok1 == "rep" || normMnem tok1 == "repz" || normMnem tok1 == "repnz") then
      let (tok2, rest2) := takeTok rest1.toList []
      if tok2.isEmpty then some (normMnem tok1, "")
      else if normMnem tok1 != "lock" && (normMnem tok2 == "ret" || normMnem tok2 == "retq") then
        some ("ret", rest2)   -- `rep ret` / `repz ret` is a plain return
      else some (normMnem tok1 ++ " " ++ normMnem tok2, rest2)
    else
      some (normMnem tok1, rest1)

/-! ### Operand widths -/

/-- Mnemonics that `objdump` may print with an AT&T size suffix (`b`/`w`/`l`/`q`). -/
def x86SuffixBases : List String := [
  "mov", "movabs", "movbe", "add", "adc", "sub", "sbb", "and", "or", "xor", "cmp", "test",
  "neg", "not", "inc", "dec", "shl", "sal", "shr", "sar", "rol", "ror", "rcl", "rcr",
  "imul", "mul", "div", "idiv", "lea", "push", "pop", "xchg", "cmpxchg", "xadd",
  "bt", "bts", "btr", "btc", "bswap", "shld", "shrd", "bsf", "bsr", "tzcnt", "lzcnt", "popcnt",
  "andn", "mulx", "adcx", "adox", "shlx", "shrx", "sarx", "rorx", "bextr", "bzhi", "pdep", "pext",
  "blsi", "blsr", "blsmsk", "crc32", "nop"
]

/-- Drop a `lock`/`rep*` prefix that the parser glued in front of the mnemonic. -/
def x86StripPrefix (m : String) : String :=
  match m.splitOn " " with
  | [_, x] => x
  | _      => m

/-- Split an x86-64 mnemonic into its base and the width its size suffix names (0 = no suffix). -/
def x86SplitSuffix (m : String) : String × Nat :=
  if m ∈ x86SuffixBases then (m, 0)
  else
    let cs := m.toList
    match cs.getLast? with
    | some c =>
      let b := String.ofList cs.dropLast
      let w := if c == 'b' then 1 else if c == 'w' then 2 else if c == 'l' then 4 else if c == 'q' then 8 else 0
      if w != 0 && b ∈ x86SuffixBases then (b, w) else (m, 0)
    | none => (m, 0)

/-- Width in bytes of a plain x86-64 register token (`%rax` → 8, `%al` → 1, `%xmm0` → 16); 0 otherwise. -/
private def x86RegTokWidth (tok : String) : Nat :=
  let t0 := trimStr tok
  let t1 := if strStartsWith t0 "*" then (t0.drop 1).toString else t0
  if !strStartsWith t1 "%" then 0
  else
    let r := normMnem (t1.drop 1).toString
    if strStartsWith r "xmm" then 16
    else if strStartsWith r "ymm" then 32
    else if strStartsWith r "zmm" then 64
    else if r ∈ ["rax", "rbx", "rcx", "rdx", "rsi", "rdi", "rbp", "rsp",
                 "r8", "r9", "r10", "r11", "r12", "r13", "r14", "r15"] then 8
    else if r ∈ ["eax", "ebx", "ecx", "edx", "esi", "edi", "ebp", "esp",
                 "r8d", "r9d", "r10d", "r11d", "r12d", "r13d", "r14d", "r15d"] then 4
    else if r ∈ ["ax", "bx", "cx", "dx", "si", "di", "bp", "sp",
                 "r8w", "r9w", "r10w", "r11w", "r12w", "r13w", "r14w", "r15w"] then 2
    else if r ∈ ["al", "ah", "bl", "bh", "cl", "ch", "dl", "dh", "sil", "dil", "bpl", "spl",
                 "r8b", "r9b", "r10b", "r11b", "r12b", "r13b", "r14b", "r15b"] then 1
    else 0

/-- SIMD moves that write the whole register width to memory. -/
private def x86SimdFullMoves : List String := [
  "movaps", "movups", "movapd", "movupd", "movdqa", "movdqu",
  "vmovaps", "vmovups", "vmovapd", "vmovupd", "vmovdqa", "vmovdqu",
  "vmovdqa32", "vmovdqa64", "vmovdqu8", "vmovdqu16", "vmovdqu32", "vmovdqu64"
]

/-- `(width, wrWidth, dstNarrow)` of an x86-64 instruction, from its mnemonic and raw operand tokens.
    `width` over-approximates and `wrWidth` under-approximates when the size is not certain. -/
private def x86InstrWidths (mnem : String) (rawOps : List String) : Nat × Nat × Bool :=
  let m := x86StripPrefix mnem
  let regWs := (rawOps.map x86RegTokWidth).filter (· != 0)
  let lastRegW := regWs.getLast?.getD 0
  let lastTokW := match rawOps.getLast? with | some t => x86RegTokWidth t | none => 0
  let dstNarrow := lastTokW == 1 || lastTokW == 2
  let (b, sfx) := x86SplitSuffix m
  if strStartsWith m "movzb" || strStartsWith m "movsb" then (1, 1, dstNarrow)
  else if strStartsWith m "movzw" || strStartsWith m "movsw" then (2, 2, dstNarrow)
  else if m == "movslq" || m == "movsxd" then (4, 4, dstNarrow)
  else if strStartsWith m "set" then (1, 1, dstNarrow)
  else if sfx != 0 then (sfx, sfx, dstNarrow)
  else if b ∈ ["shl", "sal", "shr", "sar", "rol", "ror", "rcl", "rcr"] && lastTokW == 0 then
    (0, 0, dstNarrow)   -- `%cl` is the count, not the operand size
  else if isSimdOp .x86_64 m then
    (lastRegW, if m ∈ x86SimdFullMoves then lastRegW else 0, dstNarrow)
  else (lastRegW, lastRegW, dstNarrow)

private def arm64RegTokWidth (tok : String) : Nat :=
  let t := normMnem tok
  if t == "xzr" || t == "sp" || t == "fp" || t == "lr" then 8
  else if t == "wzr" || t == "wsp" then 4
  else
    match t.toList with
    | c :: d :: _ =>
      if !d.isDigit then 0
      else if c == 'x' || c == 'd' then 8
      else if c == 'w' || c == 's' then 4
      else if c == 'q' then 16
      else if c == 'h' then 2
      else if c == 'b' then 1
      else 0
    | _ => 0

/-- Per-register access width of an ARM64 load/store, from its mnemonic and first register. -/
private def arm64InstrWidth (m : String) (rawOps : List String) : Nat :=
  if m ∈ [
      "ldrb", "strb", "ldurb", "sturb", "ldrsb", "ldursb",
      "ldarb", "ldaprb", "ldapurb", "ldapursb", "ldlarb", "ldtrb", "ldtrsb",
      "stlrb", "stllrb", "stlurb", "sttrb"
    ] then 1
  else if m ∈ [
      "ldrh", "strh", "ldurh", "sturh", "ldrsh", "ldursh",
      "ldarh", "ldaprh", "ldapurh", "ldapursh", "ldlarh", "ldtrh", "ldtrsh",
      "stlrh", "stllrh", "stlurh", "sttrh"
    ] then 2
  else if m ∈ ["ldrsw", "ldursw", "ldpsw", "ldapursw", "ldtrsw"] then 4
  else match rawOps with
    | t :: _ => arm64RegTokWidth t
    | []     => 0

/-! ### Lines -/

/-- What one line of disassembly inside a symbol is. -/
inductive LineParse where
  | instr (i : Instr)
  /-- Blank line, or an `addr: <hex bytes>` continuation of the previous instruction. -/
  | skip
  /-- Anything else. `parseObjdump` records it and `auditFn` fails the symbol. -/
  | bad
  deriving Repr, Inhabited

/-- Classify a single line of `objdump -d` / `llvm-objdump -d` output. -/
def classifyLine (isa : Isa) (line : String) : LineParse :=
  let trimmed := trimStr line
  if trimmed.isEmpty then .skip
  else
    match trimmed.splitOn ":" with
    | addrPart :: restParts =>
      if restParts.isEmpty then .bad
      else
        match parseHexNat? addrPart with
        | none => .bad
        | some addr =>
          let afterColon := String.intercalate ":" restParts
          let tabParts := afterColon.splitOn "\t"
          let rec dropHex : List String → List String
            | w :: ws => if isHexByteToken w then dropHex ws else w :: ws
            | []      => []
          let asmText :=
            match tabParts with
            | [] => ""
            | [single] =>
              let words := (single.splitOn " ").filter (fun w => !w.isEmpty)
              String.intercalate " " (dropHex words)
            | _ :: restTabs =>
              let nonEmpty := restTabs.filter (fun s => !(trimStr s).isEmpty)
              match nonEmpty with
              | [] => ""
              | first :: more =>
                let firstWords := (first.splitOn " ").filter (fun w => !w.isEmpty)
                if firstWords.all isHexByteToken then
                  -- the byte column; with nothing after it this is a continuation line
                  String.intercalate " " more
                else
                  String.intercalate " " (first :: more)
          if (trimStr asmText).isEmpty then .skip
          else
            match splitMnemonicAndOps isa asmText with
            | none => .bad
            | some (mnem, opsText) =>
              let rawOps := if opsText.isEmpty then [] else splitOperandsTop opsText
              match isa with
              | .x86_64 =>
                let (w, ww, narrow) := x86InstrWidths mnem rawOps
                .instr { addr, mnemonic := mnem, operands := rawOps.map parseX86Operand, raw := trimmed,
                         width := w, wrWidth := ww, dstNarrow := narrow }
              | .arm64 =>
                let w := arm64InstrWidth mnem rawOps
                let isCtrlFlow := isBranchOp .arm64 mnem || isCallOp .arm64 mnem
                .instr { addr, mnemonic := mnem, operands := rawOps.map (parseArm64Operand isCtrlFlow), raw := trimmed,
                         width := w, wrWidth := w }
    | [] => .bad

/-- Parse a single disassembly instruction line of `objdump -d` / `llvm-objdump -d`. -/
def parseInstrLine (isa : Isa) (line : String) : Option Instr :=
  match classifyLine isa line with
  | .instr i => some i
  | _        => none

private def parseFnHeader? (line : String) : Option String :=
  let t := trimStr line
  if t.endsWith ">:" then
    extractAngleLabel? t
  else none

/-- Parse complete `objdump -d` output into a list of `FnIR` functions. Lines inside a
    symbol that are not instructions are kept in `FnIR.unparsed`, never dropped. -/
def parseObjdump (isa : Isa) (text : String) : List FnIR :=
  let lines := text.splitOn "\n"
  let close (curName : Option String) (curIns : List Instr) (curBad : List String) (acc : List FnIR) : List FnIR :=
    match curName with
    | some nm => ({ name := nm, isa, instrs := curIns.reverse, unparsed := curBad.reverse } : FnIR) :: acc
    | none    => acc
  let rec go : List String → Option String → List Instr → List String → List FnIR → List FnIR
    | [], curName, curIns, curBad, acc => (close curName curIns curBad acc).reverse
    | ln :: rest, curName, curIns, curBad, acc =>
      match parseFnHeader? ln with
      | some newName => go rest (some newName) [] [] (close curName curIns curBad acc)
      | none =>
        match curName with
        | none => go rest none [] [] acc
        | some nm =>
          if strStartsWith (trimStr ln) "Disassembly of section" then
            go rest none [] [] (close curName curIns curBad acc)
          else
            match classifyLine isa ln with
            | .instr ins => go rest (some nm) (ins :: curIns) curBad acc
            | .skip      => go rest (some nm) curIns curBad acc
            | .bad       => go rest (some nm) curIns (trimStr ln :: curBad) acc
  go lines none [] [] []

/-- Replace branch/call target labels that point into Mach-O symbol stubs with
    their symbol-table names (or `"<unresolved-stub>"` when a stub address cannot
    be resolved), discarding `objdump`'s broken `<_sym+0x...>` annotations. -/
def resolveFnStubs (stubs : MachOStubTable) (fn : FnIR) : FnIR :=
  if stubs.entries.isEmpty && stubs.ranges.isEmpty then fn
  else
    let rewriteOp : Operand → Operand
      | .label oldName (some addr) =>
        match stubs.lookup? addr with
        | some sym => .label sym (some addr)
        | none =>
          if stubs.inStubSection addr then .label "<unresolved-stub>" (some addr)
          else .label oldName (some addr)
      | other => other
    let rewriteInstr (ins : Instr) : Instr :=
      if isBranchOp fn.isa ins.mnemonic || isCallOp fn.isa ins.mnemonic then
        { ins with operands := ins.operands.map rewriteOp }
      else ins
    { fn with instrs := fn.instrs.map rewriteInstr }

/-- Look up a manifest symbol name inside parsed `FnIR`s (matching Mach-O `_sym` or ELF `sym`). -/
def findSymbolFn (fns : List FnIR) (sym : String) : Option FnIR :=
  let matchesExact (fn : FnIR) : Bool :=
    fn.name == sym || fn.name == "_" ++ sym
  match fns.find? matchesExact with
  | some fn => some fn
  | none    =>
    let symNoUnderscore := if strStartsWith sym "_" then (sym.drop 1).toString else sym
    fns.find? (fun fn => fn.name == symNoUnderscore || fn.name == "_" ++ symNoUnderscore)

/-! ## Section 3: Abstract Domain & Static All-Path Taint / Residue Analyzer

Everything here is meant to fail closed: whenever the analyzer does not know what
an instruction, an operand or a memory location is, the value involved becomes
`.sec` or the symbol gets a finding. The assumptions that remain (and are NOT
checked) are listed in the README under "Assumptions". -/

/-- Abstract value tracked per architectural register.

Order (bottom to top): `pubZero < pub`, `objPtr i o < objAny i < pub`,
`spOff o < pub`, `glob < pub`, and everything `< sec`.

* `pub`: a public value about which nothing else is known. A load *through* it is secret.
* `objPtr i o`: pointer to manifest object `i` at byte offset `o`.
* `objAny i`: pointer into manifest object `i` at an unknown offset. Loads through it are
  secret, zero stores through it do not count as wiped bytes, the pointer itself is public.
* `spOff o`: the entry stack pointer plus `o`.
* `glob`: address of global data (rip-relative / absolute). Global data is assumed public. -/
inductive AbsVal where
  | pub
  | pubZero
  | sec
  | objPtr (objId : Nat) (off : Int)
  | objAny (objId : Nat)
  | spOff  (off : Int)
  | glob
  deriving Repr, BEq, DecidableEq, Inhabited

def AbsVal.isSecret : AbsVal → Bool
  | .sec => true
  | _    => false

def AbsVal.isZero : AbsVal → Bool
  | .pubZero => true
  | _        => false

def AbsVal.isStackPtr : AbsVal → Bool
  | .spOff _ => true
  | _        => false

def AbsVal.objId? : AbsVal → Option Nat
  | .objPtr i _ => some i
  | .objAny i   => some i
  | _           => none

/-- Least upper bound of two abstract values. -/
def joinVal : AbsVal → AbsVal → AbsVal
  | .sec, _ => .sec
  | _, .sec => .sec
  | .pubZero, .pubZero => .pubZero
  | .glob, .glob => .glob
  | .objPtr i1 o1, .objPtr i2 o2 =>
    if i1 == i2 then (if o1 == o2 then .objPtr i1 o1 else .objAny i1) else .pub
  | .objPtr i1 _, .objAny i2 => if i1 == i2 then .objAny i1 else .pub
  | .objAny i1, .objPtr i2 _ => if i1 == i2 then .objAny i1 else .pub
  | .objAny i1, .objAny i2 => if i1 == i2 then .objAny i1 else .pub
  | .spOff o1, .spOff o2 => if o1 == o2 then .spOff o1 else .pub
  | _, _ => .pub

/-- Result of an arbitrary arithmetic/logic operation on two values: secret if either
    input is; otherwise anything computed from a pointer into object `i` is treated as
    still pointing into object `i` at an unknown offset. -/
def arithVal (a b : AbsVal) : AbsVal :=
  if a.isSecret || b.isSecret then .sec
  else if a.isStackPtr || b.isStackPtr then .pub
  else
    match a.objId?, b.objId? with
    | some i, some j => if i == j then .objAny i else .pub
    | some i, none   => .objAny i
    | none, some j   => .objAny j
    | none, none     => if a == .glob || b == .glob then .glob else .pub

/-- Pointer plus a known constant. -/
def ptrAddImm (v : AbsVal) (k : Int) : AbsVal :=
  match v with
  | .spOff off    => .spOff (off + k)
  | .objPtr i off => .objPtr i (off + k)
  | .pubZero      => if k == 0 then .pubZero else .pub
  | other         => other

/-- Writing only the low 8/16 bits of a register keeps the rest of the old value. -/
def narrowMerge (old v : AbsVal) : AbsVal :=
  if old.isSecret || v.isSecret then .sec
  else
    match old, v with
    | .pubZero, .pubZero => .pubZero
    | _, _ =>
      match old.objId? with
      | some i => .objAny i
      | none   => .pub

/-- Abstract machine state at a program point. -/
structure AbsState where
  regs          : List (String × AbsVal)
  flagsTaint    : Bool
  /-- Stack byte ranges `(offset from entry sp, width)` that may hold a secret. -/
  stackSecret   : List (Int × Nat)
  wipedObjBytes : List (Nat × Int)
  /-- A stack address was stored to memory, so a later callee may reach the frame. -/
  frameAddrLeaked : Bool := false
  /-- An unknown callee was handed a pointer into this frame: it may have written
      secrets anywhere in it, so every later stack load is secret. -/
  frameEscaped  : Bool := false
  /-- Number of leading 8-byte Lean object pointer fields (at offsets `8, 16, ..., 8*n`)
      per input `objId` from `ObjShape.ptrFields` (public pointers to inner secret objects). -/
  objPtrFields  : List (Nat × Nat) := []
  /-- Public pointer values (`.objPtr`, `.objAny`, `.spOff`, `.glob`) spilled to exact
      8-byte stack slots `(offset, val)` so callee-saved pointer spills preserve provenance. -/
  stackPtrs     : List (Int × AbsVal) := []
  deriving Repr, BEq, Inhabited

def AbsState.getRegRaw (st : AbsState) (isa : Isa) (nr : String) : AbsVal :=
  if isa == .arm64 && nr == "xzr" then .pubZero
  else if isa == .x86_64 && (nr == "rip" || nr == "abs") then .glob
  else
    match st.regs.find? (fun p => p.1 == nr) with
    | some (_, v) => v
    | none        => .pub

def AbsState.getReg (st : AbsState) (isa : Isa) (r : String) : AbsVal :=
  st.getRegRaw isa (isa.normalizeReg r)

def AbsState.setRegRaw (st : AbsState) (isa : Isa) (nr : String) (v : AbsVal) : AbsState :=
  if isa == .arm64 && nr == "xzr" then st
  else if isa == .x86_64 && (nr == "rip" || nr == "abs") then st
  else
    let filtered := st.regs.filter (fun p => p.1 != nr)
    { st with regs := (nr, v) :: filtered }

def AbsState.setReg (st : AbsState) (isa : Isa) (r : String) (v : AbsVal) : AbsState :=
  st.setRegRaw isa (isa.normalizeReg r) v

/-- Width to assume for a load or a secret store whose size is unknown. -/
def accessWidth (w : Nat) : Nat := if w == 0 then 64 else w

private def slotOverlaps (off : Int) (w : Nat) (s : Int × Nat) : Bool :=
  s.1 < off + Int.ofNat w && off < s.1 + Int.ofNat s.2

private def slotCovered (off : Int) (w : Nat) (s : Int × Nat) : Bool :=
  off ≤ s.1 && s.1 + Int.ofNat s.2 ≤ off + Int.ofNat w

/-- May the `w` bytes at stack offset `off` hold a secret? Any overlap counts. -/
def AbsState.isStackSecret (st : AbsState) (off : Int) (w : Nat) : Bool :=
  st.frameEscaped || st.stackSecret.any (slotOverlaps off w)

def AbsState.markStackSecret (st : AbsState) (off : Int) (w : Nat) : AbsState :=
  if st.stackSecret.contains (off, w) then st
  else { st with stackSecret := (off, w) :: st.stackSecret.filter (fun s => !slotCovered off w s) }

/-- A public store of `w` bytes at `off` clears only the secret ranges it fully overwrites. -/
def AbsState.clearStackSecret (st : AbsState) (off : Int) (w : Nat) : AbsState :=
  { st with stackSecret := st.stackSecret.filter (fun s => !slotCovered off w s) }

def AbsState.addWipedBytes (st : AbsState) (objId : Nat) (baseOff : Int) (width : Nat) : AbsState :=
  let rec addRange : Nat → List (Nat × Int) → List (Nat × Int)
    | 0, acc => acc
    | k + 1, acc =>
      let entry := (objId, baseOff + Int.ofNat k)
      let acc' := if acc.contains entry then acc else entry :: acc
      addRange k acc'
  { st with wipedObjBytes := addRange width st.wipedObjBytes }

/-- A non-zero store into object `objId` at `[off, off+w)` un-wipes those bytes. -/
def AbsState.dropWipedRange (st : AbsState) (objId : Nat) (off : Int) (w : Nat) : AbsState :=
  { st with wipedObjBytes :=
      st.wipedObjBytes.filter (fun e => !(e.1 == objId && off ≤ e.2 && e.2 < off + Int.ofNat w)) }

def AbsState.dropWipedObj (st : AbsState) (objId : Nat) : AbsState :=
  { st with wipedObjBytes := st.wipedObjBytes.filter (fun e => e.1 != objId) }

private def unionSlotList (a b : List (Int × Nat)) : List (Int × Nat) :=
  b.foldl (fun acc x => if acc.contains x then acc else x :: acc) a

private def interPairList (a b : List (Nat × Int)) : List (Nat × Int) :=
  a.filter (fun x => b.contains x)

private def interStackPtrs (a b : List (Int × AbsVal)) : List (Int × AbsVal) :=
  a.filterMap fun (off, va) =>
    match b.find? (fun p => p.1 == off) with
    | some (_, vb) =>
      let j := joinVal va vb
      match j with
      | .objPtr _ _ | .objAny _ | .spOff _ | .glob => some (off, j)
      | _ => none
    | none => none

private def interObjPtrFields (a b : List (Nat × Nat)) : List (Nat × Nat) :=
  a.filter (fun x => b.contains x)

/-- Join two abstract states at a CFG merge point:
    - Register taint, `flagsTaint`, `stackSecret` and the frame flags use MAY-join (union).
    - `wipedObjBytes`, `stackPtrs`, and `objPtrFields` use MUST-join (intersection). -/
def joinAbsState (isa : Isa) (a b : AbsState) : AbsState :=
  let keys :=
    let ka := a.regs.map Prod.fst
    let kb := b.regs.map Prod.fst
    kb.foldl (fun acc k => if acc.contains k then acc else k :: acc) ka
  let mergedRegs := keys.map (fun k => (k, joinVal (a.getRegRaw isa k) (b.getRegRaw isa k)))
  {
    regs            := mergedRegs
    flagsTaint      := a.flagsTaint || b.flagsTaint
    stackSecret     := unionSlotList a.stackSecret b.stackSecret
    wipedObjBytes   := interPairList a.wipedObjBytes b.wipedObjBytes
    frameAddrLeaked := a.frameAddrLeaked || b.frameAddrLeaked
    frameEscaped    := a.frameEscaped || b.frameEscaped
    objPtrFields    := interObjPtrFields a.objPtrFields b.objPtrFields
    stackPtrs       := interStackPtrs a.stackPtrs b.stackPtrs
  }

/-- Build the initial abstract entry state for `spec` on `isa`.
    Manifest contract: a register that is not named in `secretRegs` or `objShapes`
    is PUBLIC at entry (and is not a pointer to anything secret). -/
def initAbsState (isa : Isa) (spec : SymbolSpec) : AbsState :=
  let st0 : AbsState := {
    regs := [(isa.spReg, .spOff 0)]
    flagsTaint := false
    stackSecret := []
    wipedObjBytes := []
  }
  let st1 := spec.pubRegs.foldl (fun st r => st.setReg isa r .pub) st0
  let rec addObjs : Nat → List ObjShape → AbsState → AbsState
    | _, [], st => st
    | idx, o :: rest, st =>
      let st' := st.setReg isa o.reg (.objPtr idx 0)
      let st'' := if o.ptrFields > 0 then { st' with objPtrFields := (idx, o.ptrFields) :: st'.objPtrFields } else st'
      addObjs (idx + 1) rest st''
  let st2 := addObjs 0 spec.objShapes st1
  spec.secretRegs.foldl (fun st r => st.setReg isa r .sec) st2

/-! ### Instruction Classification Helpers -/

def isNopMnem (mnem : String) : Bool :=
  let m := normMnem mnem
  m ∈ ["nop", "nopl", "nopw", "endbr64", "bti", "hint", "lfence", "mfence", "sfence", "dmb", "dsb", "isb",
       "pacibsp", "autibsp", "paciasp", "autiasp", "xpaclri", "pause", "vzeroupper", "clc", "stc", "cmc"]

def isLeaMnem (mnem : String) : Bool :=
  let m := normMnem mnem
  m ∈ ["lea", "leal", "leaq"]

def isX86MovMnem (m : String) : Bool :=
  m ∈ ["mov", "movb", "movw", "movl", "movq", "movabs", "movabsq",
       "movzx", "movzbl", "movzwl", "movzbq", "movzwq", "movzbw",
       "movsx", "movsbl", "movswl", "movsbq", "movswq", "movsbw", "movsxd", "movslq",
       "movbe", "movbel", "movbeq", "movbew"]

/-- ARM64 instructions that set NZCV from their result (x86-64 flags are handled by `x86Flags`). -/
def isArm64FlagSettingAlu (mnem : String) : Bool :=
  normMnem mnem ∈ ["adds", "adcs", "subs", "sbcs", "negs", "ngcs", "ands", "bics"]

def isCondSelectMnem (isa : Isa) (mnem : String) : Bool :=
  let m := normMnem mnem
  match isa with
  | .x86_64 => strStartsWith m "cmov" || strStartsWith m "set"
  | .arm64  => m ∈ ["csel", "csinc", "csinv", "csneg", "cset", "csetm", "cinc", "cinv", "cneg"]

/-- Instructions whose result depends on the carry flag. -/
def readsCarry (isa : Isa) (mnem : String) : Bool :=
  let m := normMnem mnem
  match isa with
  | .x86_64 => (x86SplitSuffix m).1 ∈ ["adc", "sbb", "rcl", "rcr", "adcx", "adox"]
  | .arm64  => m ∈ ["adc", "adcs", "sbc", "sbcs", "ngc", "ngcs", "cfinv"]

/-- x86-64 branches that test `%rcx` rather than (or as well as) the flags. -/
def isX86RcxBranch (mnem : String) : Bool :=
  normMnem mnem ∈ ["jcxz", "jecxz", "jrcxz", "loop", "loope", "loopne"]

private def isAssertTarget (target : String) : Bool :=
  let low := target.toLower
  (low.splitOn "assert").length > 1 ||
  (low.splitOn "abort").length > 1 ||
  (low.splitOn "panic").length > 1 ||
  (low.splitOn "chk_fail").length > 1

private def isOutlinedTarget (target : String) : Bool :=
  let low := target.toLower
  (low.splitOn "outlined_function").length > 1

/-- Callee name without `@plt`-style decoration and leading underscores, lowercased. -/
private def calleeBaseName (target : String) : String :=
  let low := target.toLower
  let noAt := match low.splitOn "@" with | h :: _ => h | [] => low
  String.ofList (noAt.toList.dropWhile (· == '_'))

/-- Deallocators. Calls to these are wipe check-points and do not return a value. -/
def isFreeTarget (target : String) : Bool :=
  calleeBaseName target ∈ [
    "free", "wrap_free", "bc_test_free", "mi_free",
    "lean_free_object", "lean_free_small", "lean_free_small_object", "lean_dealloc"
  ]

/-- Explicit allowlist of allocators: the ONLY callees whose return value is public.
    (The pointer is public; what it points to is untracked, so loads through it are secret.) -/
def isAllocTarget (target : String) : Bool :=
  let b := calleeBaseName target
  b ∈ [
    "malloc", "calloc", "realloc", "aligned_alloc", "memalign", "valloc", "pvalloc", "posix_memalign",
    "wrap_malloc", "wrap_calloc", "wrap_realloc",
    "mi_malloc", "mi_calloc", "mi_realloc", "mi_zalloc", "mi_malloc_small", "mi_zalloc_small",
    "mi_malloc_aligned", "mi_zalloc_aligned", "mi_heap_malloc", "mi_heap_malloc_small"
  ] || strStartsWith b "lean_alloc_"

private def isObjPtrFieldOffset (st : AbsState) (objId : Nat) (off : Int) : Option Nat :=
  match st.objPtrFields.find? (fun p => p.1 == objId) with
  | none => none
  | some (_, nPtrs) =>
    if 8 ≤ off && off < 8 + Int.ofNat (8 * nPtrs) && (off - 8) % 8 == 0 then
      some ((off - 8) / 8).toNat
    else none

private def isTrackableStackPtr : AbsVal → Bool
  | .objPtr _ _ | .objAny _ | .spOff _ | .glob => true
  | _ => false

/-- Evaluate the abstract value of a source operand; `width` is the instruction's access width.

Memory:
* secret base or index → secret (and reported separately as `secret-addr`);
* through a pointer into a manifest object → public `.objPtr` if loading a declared 8-byte
  pointer field (`ptrFields`), otherwise secret;
* exact stack slot → secret iff it overlaps a range that may hold a secret; if public and
  holding a tracked spilled 8-byte pointer, restores that pointer provenance;
* global data (`rip`-relative / absolute, or through a `glob` pointer) with a public index → public;
* through ANY other base (a public value that is not a tracked pointer) → secret. -/
def evalAbsOperand (isa : Isa) (st : AbsState) (width : Nat) : Operand → AbsVal
  | .reg r => st.getReg isa r
  | .imm n => if n == 0 then .pubZero else .pub
  | .label _ _ => .pub
  | .mem base idx disp _ =>
    let bv := st.getReg isa base
    let iv : Option AbsVal := idx.map (st.getReg isa)
    let ivSecret := match iv with | some v => v.isSecret | none => false
    if bv.isSecret || ivSecret then .sec
    else
      match bv with
      | .objPtr id objBase =>
        match iv with
        | none =>
          if width == 8 then
            match isObjPtrFieldOffset st id (objBase + disp) with
            | some fIdx => .objPtr (1000 + id * 32 + fIdx) 0
            | none      => .sec
          else .sec
        | some _ => .sec
      | .objAny _ => .sec
      | .spOff off =>
        match iv with
        | none =>
          if st.isStackSecret (off + disp) (accessWidth width) then .sec
          else if width == 8 then
            match st.stackPtrs.find? (fun p => p.1 == off + disp) with
            | some (_, pv) => pv
            | none         => .pub
          else .pub
        | some .pub | some .pubZero =>
          if st.frameEscaped || !st.stackSecret.isEmpty then .sec else .pub
        | some _ => .sec
      | .glob =>
        match iv with
        | none | some .pub | some .pubZero | some .glob => .pub
        | some _ => .sec
      | _ =>
        match iv with
        | some .glob => .pub
        | _          => .sec

def hasSimdOperand (isa : Isa) (ins : Instr) : Bool :=
  ins.operands.any fun
    | .reg r => isSimdReg isa r
    | .mem b idx _ _ => isSimdReg isa b || (match idx with | some i => isSimdReg isa i | none => false)
    | _ => false

def memOpHasSecretAddr (isa : Isa) (st : AbsState) : Operand → Bool
  | .mem base idx _ _ =>
    (st.getReg isa base).isSecret ||
    (match idx with | some ir => (st.getReg isa ir).isSecret | none => false)
  | _ => false

def instrHasSecretBranch (isa : Isa) (ins : Instr) (st : AbsState) : Bool :=
  if !isCondBranchOp isa ins.mnemonic then false
  else
    let m := normMnem ins.mnemonic
    if isa == .arm64 && m ∈ ["cbz", "cbnz", "tbz", "tbnz"] then
      match ins.operands with
      | .reg r :: _ => (st.getReg isa r).isSecret
      | _           => true
    else if isa == .x86_64 && isX86RcxBranch m then
      (st.getRegRaw .x86_64 "rcx").isSecret || st.flagsTaint
    else
      st.flagsTaint

/-- Indirect `jmp`/`call` whose target register or target memory cell is secret. -/
def instrHasSecretIndirectTarget (isa : Isa) (ins : Instr) (st : AbsState) : Bool :=
  (isUncondBranchOp isa ins.mnemonic || isCallOp isa ins.mnemonic) &&
  ins.operands.any fun
    | .reg r => (st.getReg isa r).isSecret
    | .mem b i d s => (evalAbsOperand isa st 8 (.mem b i d s)).isSecret
    | _ => false

def instrHasSecretAddr (isa : Isa) (ins : Instr) (st : AbsState) : Bool :=
  if isNopMnem ins.mnemonic || isLeaMnem ins.mnemonic then false
  else ins.operands.any (memOpHasSecretAddr isa st)

private def arm64LoadMnems : List String := [
  "ldr", "ldrb", "ldrh", "ldrsb", "ldrsh", "ldrsw",
  "ldur", "ldurb", "ldurh", "ldursb", "ldursh", "ldursw",
  "ldar", "ldarb", "ldarh",
  "ldlar", "ldlarb", "ldlarh",
  "ldapr", "ldaprb", "ldaprh",
  "ldapur", "ldapurb", "ldapurh", "ldapursb", "ldapursh", "ldapursw",
  "ldtr", "ldtrb", "ldtrh", "ldtrsb", "ldtrsh", "ldtrsw",
  "ldraa", "ldrab"
]

private def arm64PairLoadMnems : List String := [
  "ldp", "ldpsw", "ldnp", "ldap", "ldapp", "ldiapp", "ldtnp", "ldtp"
]

private def arm64PairStoreMnems : List String := [
  "stp", "stnp", "stlp", "stilp", "sttnp", "sttp"
]

/-- ARM64 scalar instructions of the shape `op dst, src...` with no implicit operands. -/
private def arm64AluMnems : List String := [
  "mov", "movz", "movn", "mvn",
  "add", "adds", "adc", "adcs", "sub", "subs", "sbc", "sbcs", "neg", "negs", "ngc", "ngcs",
  "abs", "smax", "smin", "umax", "umin",
  "mul", "madd", "msub", "mneg", "umull", "smull", "umulh", "smulh",
  "umaddl", "smaddl", "umsubl", "smsubl", "smnegl", "umnegl", "udiv", "sdiv",
  "and", "ands", "bic", "bics", "orr", "orn", "eor", "eon",
  "lsl", "lsr", "asr", "ror", "lslv", "lsrv", "asrv", "rorv",
  "extr", "sbfm", "ubfm", "sbfx", "ubfx", "sbfiz", "ubfiz",
  "sxtb", "sxth", "sxtw", "uxtb", "uxth",
  "rev", "rev16", "rev32", "rev64", "rbit", "clz", "cls", "ctz", "cnt",
  "crc32b", "crc32h", "crc32w", "crc32x", "crc32cb", "crc32ch", "crc32cw", "crc32cx"
]

/-- ARM64 instructions that also read their destination register. -/
private def arm64InsertMnems : List String := ["movk", "bfm", "bfi", "bfxil", "bfc"]

/-- x86-64 `op a, b, dst` with `dst := f(a, b)`. -/
private def x86ThreeOpBases : List String :=
  ["imul", "andn", "shlx", "shrx", "sarx", "rorx", "bextr", "bzhi", "pdep", "pext"]

/-- True if `ins` is a variable-count shift or rotate whose shift-count operand is secret.
    Covers x86-64 `shl`/`sal`/`shr`/`sar`/`rol`/`ror`/`rcl`/`rcr` (`%cl`), `shld`/`shrd`
    (explicit or implicit `%cl`), BMI2 `shlx`/`shrx`/`sarx` (AT&T first operand), and
    ARM64 `lslv`/`lsrv`/`asrv`/`rorv` plus their preferred register-count aliases
    `lsl`/`lsr`/`asr`/`ror dst, src, reg`. Immediate and public shift counts return `false`. -/
def instrHasSecretShiftCount (isa : Isa) (ins : Instr) (st : AbsState) : Bool :=
  match isa with
  | .x86_64 =>
    let m := x86StripPrefix (normMnem ins.mnemonic)
    let b := (x86SplitSuffix m).1
    if b ∈ ["shl", "sal", "shr", "sar", "rol", "ror", "rcl", "rcr"] then
      match ins.operands with
      | [.imm _, _] => false
      | [cnt, _]    => (evalAbsOperand .x86_64 st 1 cnt).isSecret
      | [_]         => false
      | _           => false
    else if b ∈ ["shld", "shrd"] then
      match ins.operands with
      | [.imm _, _, _] => false
      | [cnt, _, _]    => (evalAbsOperand .x86_64 st 1 cnt).isSecret
      | [_, _]         => (st.getRegRaw .x86_64 "rcx").isSecret
      | _              => false
    else if b ∈ ["shlx", "shrx", "sarx"] then
      match ins.operands with
      | [cnt, _, _] => (evalAbsOperand .x86_64 st ins.width cnt).isSecret
      | _           => true
    else false
  | .arm64 =>
    let m := normMnem ins.mnemonic
    if m ∈ ["lslv", "lsrv", "asrv", "rorv", "lsl", "lsr", "asr", "ror"] then
      match ins.operands with
      | [_, _, .imm _] => false
      | [_, _, cnt]    => (evalAbsOperand .arm64 st ins.width cnt).isSecret
      | _              => m ∈ ["lslv", "lsrv", "asrv", "rorv"]
    else false

def instrTouchesSecret (isa : Isa) (ins : Instr) (st : AbsState) : Bool :=
  if isNopMnem ins.mnemonic then false
  else
    let readOps : List Operand :=
      match isa with
      | .arm64 =>
        let m := normMnem ins.mnemonic
        if m ∈ arm64PairLoadMnems then ins.operands.drop 2
        else if m ∈ arm64LoadMnems || m ∈ arm64AluMnems || isCondSelectMnem .arm64 m ||
                m == "adr" || m == "adrp" then
          match ins.operands with
          | .reg _ :: srcs => srcs
          | ops            => ops
        else ins.operands
      | .x86_64 =>
        let m := x86StripPrefix (normMnem ins.mnemonic)
        let b := (x86SplitSuffix m).1
        let lastIsReg : Bool := match ins.operands.getLast? with | some (.reg _) => true | _ => false
        if !ins.dstNarrow && lastIsReg then
          if isX86MovMnem m || b == "mov" || b == "movabs" || b == "movbe" || b == "lea" then
            ins.operands.dropLast
          else if strStartsWith m "set" then
            []
          else if b ∈ x86ThreeOpBases && ins.operands.length == 3 then
            ins.operands.dropLast
          else if b ∈ ["bsf", "bsr", "tzcnt", "lzcnt", "popcnt", "blsi", "blsr", "blsmsk"] &&
                  ins.operands.length == 2 then
            ins.operands.dropLast
          else if b == "mulx" && ins.operands.length == 3 then
            ins.operands.take 1
          else ins.operands
        else ins.operands
    let opSec := readOps.any (fun op => (evalAbsOperand isa st ins.width op).isSecret)
    let flgSec := (isCondSelectMnem isa ins.mnemonic || readsCarry isa ins.mnemonic) && st.flagsTaint
    let implSec :=
      match isa with
      | .x86_64 =>
        let m := x86StripPrefix (normMnem ins.mnemonic)
        let b := (x86SplitSuffix m).1
        let raxSec := (st.getRegRaw .x86_64 "rax").isSecret
        let rdxSec := (st.getRegRaw .x86_64 "rdx").isSecret
        let rcxSec := (st.getRegRaw .x86_64 "rcx").isSecret
        (isDivOp .x86_64 m && (raxSec || rdxSec)) ||
        ((b == "mul" || b == "imul") && ins.operands.length == 1 && raxSec) ||
        (b == "mulx" && rdxSec) ||
        (b == "cmpxchg" && raxSec) ||
        (m ∈ ["cbw", "cbtw", "cwde", "cwtl", "cdqe", "cltq", "cwd", "cwtd", "cdq", "cltd", "cqo", "cqto"] && raxSec) ||
        (b ∈ ["shld", "shrd"] && ins.operands.length == 2 && rcxSec) ||
        ((m == "leave" || m == "leaveq") &&
          match st.getRegRaw .x86_64 "rbp" with
          | .spOff off => st.isStackSecret off 8
          | v          => v.isSecret)
      | .arm64 => false
    opSec || flgSec || implSec

def instrIsNonDoitViolation (isa : Isa) (ins : Instr) (st : AbsState) : Bool :=
  if isBranchOp isa ins.mnemonic || isCallOp isa ins.mnemonic || isRetOp isa ins.mnemonic then
    false
  else if !instrTouchesSecret isa ins st then
    false
  else
    !(isTimingSafeOp isa ins.mnemonic) || hasSimdOperand isa ins

/-! ### Abstract Transfer Functions -/

/-- Result of one abstract step: the new state, the number of secret stack stores it
    made, and any findings `(kind, detail)` that must fail the symbol. -/
structure StepOut where
  st     : AbsState
  spills : Nat := 0
  issues : List (String × String) := []
  deriving Repr, Inhabited

def StepOut.addIssue (o : StepOut) (kind detail : String) : StepOut :=
  { o with issues := o.issues ++ [(kind, detail)] }

private def untrackedStoreDetail : String :=
  "secret stored through a pointer that is neither a tracked stack slot nor a manifest object"

/-- Abstract store of `srcVal` to `memOp`. `zeroStore` is true only for an explicit
    scalar store of a known zero (the only stores that count toward `expectWipeBytes`). -/
def stepStoreAbs (isa : Isa) (width wrWidth : Nat) (zeroStore : Bool) (srcVal : AbsVal)
    (memOp : Operand) (o : StepOut) : StepOut :=
  let st := o.st
  match memOp with
  | .mem base idx disp _ =>
    let bv := st.getReg isa base
    let ivSecret := match idx with | some ir => (st.getReg isa ir).isSecret | none => false
    if bv.isSecret || ivSecret then o   -- reported as `secret-addr`
    else
      let leak (s : AbsState) : AbsState :=
        if srcVal.isStackPtr then { s with frameAddrLeaked := true } else s
      match bv, idx with
      | .spOff spBase, none =>
        let slot := spBase + disp
        let aw := accessWidth width
        let stackPtrs' := st.stackPtrs.filter (fun p => !(slotOverlaps slot aw (p.1, 8)))
        if srcVal.isSecret then
          let st1 := { st with stackPtrs := stackPtrs' }
          { o with st := st1.markStackSecret slot aw, spills := o.spills + 1 }
        else
          let stackPtrs'' :=
            if wrWidth == 8 && isTrackableStackPtr srcVal then (slot, srcVal) :: stackPtrs'
            else stackPtrs'
          let st1 := { st with stackPtrs := stackPtrs'' }
          { o with st := st1.clearStackSecret slot wrWidth }
      | .spOff _, some _ =>
        -- stack slot at an unknown offset: nothing can be cleared, a secret cannot be tracked
        let o1 := { o with st := { st with stackPtrs := [] } }
        if srcVal.isSecret then o1.addIssue "untracked-secret-store" untrackedStoreDetail else o1
      | .objPtr objId objBase, none =>
        if zeroStore then
          let st' := if objId < 900 then st.addWipedBytes objId (objBase + disp) wrWidth else st
          { o with st := st' }
        else { o with st := leak (st.dropWipedRange objId (objBase + disp) (accessWidth width)) }
      | .objPtr objId _, some _ | .objAny objId, _ =>
        -- somewhere in the object: a zero does not count as a wipe, a non-zero may undo one
        if zeroStore then o else { o with st := leak (st.dropWipedObj objId) }
      | _, _ =>
        -- global data or an untracked pointer; it may alias any object
        let st1 := if zeroStore then st else leak { st with wipedObjBytes := [] }
        let o1 := { o with st := st1 }
        if srcVal.isSecret then o1.addIssue "untracked-secret-store" untrackedStoreDetail else o1
  | .label _ (some _) =>
    if srcVal.isSecret then o.addIssue "untracked-secret-store" untrackedStoreDetail else o
  | _ => o.addIssue "unmodelled-instruction" "store to an operand that is not a memory location"

/-- Assign `v` to a destination operand (register or memory). -/
def assignAbs (isa : Isa) (ins : Instr) (zeroStoreOk : Bool) (dst : Operand) (v : AbsVal)
    (o : StepOut) : StepOut :=
  match dst with
  | .reg d =>
    let v' := if ins.dstNarrow then narrowMerge (o.st.getReg isa d) v else v
    { o with st := o.st.setReg isa d v' }
  | _ => stepStoreAbs isa ins.width ins.wrWidth (zeroStoreOk && v.isZero) v dst o

/-- Fallback for anything without a model: report it, and taint what it may have written. -/
private def unmodelledStep (isa : Isa) (ins : Instr) (st : AbsState) (why : String) : StepOut :=
  let taintReg (s : AbsState) : Operand → AbsState
    | .reg d => s.setReg isa d .sec
    | _      => s
  let st1 := ins.operands.foldl taintReg st
  let st2 := match isa with
    | .x86_64 => (st1.setRegRaw .x86_64 "rax" .sec).setRegRaw .x86_64 "rdx" .sec
    | .arm64  => st1
  { st := { st2 with flagsTaint := true },
    issues := [("unmodelled-instruction", s!"no model for `{ins.mnemonic}` ({why})")] }

/-! #### ARM64 -/

/-- Apply pre-index or post-index writeback to the base register of a load/store. -/
private def arm64Writeback (st : AbsState) (memOp : Operand) (pre : Bool) (post : Option Int) : AbsState :=
  match memOp with
  | .mem base _ disp _ =>
    if pre then st.setReg .arm64 base (ptrAddImm (st.getReg .arm64 base) disp)
    else
      match post with
      | some k => st.setReg .arm64 base (ptrAddImm (st.getReg .arm64 base) k)
      | none   => st
  | _ => st

def stepArm64Abs (ins : Instr) (st : AbsState) : StepOut :=
  let m := normMnem ins.mnemonic
  let ops := ins.operands
  let w := ins.width
  let ev := evalAbsOperand .arm64 st w
  let pre := containsChar ins.raw '!'
  let o : StepOut := { st }
  let bad (why : String) : StepOut := unmodelledStep .arm64 ins st why
  -- split a trailing post-index immediate off a load/store operand list
  let (memOps, post) : List Operand × Option Int :=
    match ops.reverse with
    | .imm k :: .mem b i d s :: restRev => ((.mem b i d s :: restRev).reverse, some k)
    | _ => (ops, none)
  let pairStep := if w == 0 then 8 else w
  if m ∈ arm64PairStoreMnems then
    match memOps with
    | [src1, src2, .mem base idx disp sc] =>
      let v1 := ev src1
      let v2 := ev src2
      let o1 := stepStoreAbs .arm64 w w v1.isZero v1 (.mem base idx disp sc) o
      let o2 := stepStoreAbs .arm64 w w v2.isZero v2 (.mem base idx (disp + Int.ofNat pairStep) sc) o1
      { o2 with st := arm64Writeback o2.st (.mem base idx disp sc) pre post }
    | _ => bad "operand shape"
  else if isStoreMnem .arm64 m then
    match memOps with
    | [src, .mem base idx disp sc] =>
      let v := ev src
      let o1 := stepStoreAbs .arm64 w w v.isZero v (.mem base idx disp sc) o
      { o1 with st := arm64Writeback o1.st (.mem base idx disp sc) pre post }
    | _ => bad "operand shape"
  else if m ∈ arm64PairLoadMnems then
    match memOps with
    | [.reg d1, .reg d2, .mem base idx disp sc] =>
      let v1 := ev (.mem base idx disp sc)
      let v2 := ev (.mem base idx (disp + Int.ofNat pairStep) sc)
      let st1 := arm64Writeback st (.mem base idx disp sc) pre post
      { st := (st1.setReg .arm64 d1 v1).setReg .arm64 d2 v2 }
    | _ => bad "operand shape"
  else if m ∈ arm64LoadMnems then
    match memOps with
    | [.reg d, .mem base idx disp sc] =>
      let v := ev (.mem base idx disp sc)
      let st1 := arm64Writeback st (.mem base idx disp sc) pre post
      { st := st1.setReg .arm64 d v }
    | [.reg d, .label _ _] => { st := st.setReg .arm64 d .pub }   -- pc-relative literal: global data
    | _ => bad "operand shape"
  else if m == "cmp" || m == "cmn" || m == "tst" || m == "rmif" || m == "setf8" || m == "setf16" then
    { st := { st with flagsTaint := ops.any (fun op => (ev op).isSecret) } }
  else if m == "cfinv" then
    { st }
  else if m == "ccmp" || m == "ccmn" then
    { st := { st with flagsTaint := st.flagsTaint || ops.any (fun op => (ev op).isSecret) } }
  else if isCondSelectMnem .arm64 m then
    match ops with
    | .reg d :: srcs =>
      let anySec := st.flagsTaint || srcs.any (fun op => (ev op).isSecret)
      let regVals := srcs.filterMap (fun | .reg r => some (st.getReg .arm64 r) | _ => none)
      let v :=
        if anySec then .sec
        else if m == "csel" then
          match regVals with
          | a :: rest => rest.foldl joinVal a
          | []        => .pub
        else regVals.foldl arithVal .pub
      { st := st.setReg .arm64 d v }
    | _ => bad "operand shape"
  else if m == "adr" || m == "adrp" then
    match ops with
    | .reg d :: _ => { st := st.setReg .arm64 d .glob }
    | _ => bad "operand shape"
  else if m ∈ arm64AluMnems || m ∈ arm64InsertMnems then
    match ops with
    | .reg d :: srcs =>
      let generic : AbsVal := srcs.foldl (fun acc op => arithVal acc (ev op)) .pub
      let v0 : AbsVal :=
        match m, srcs with
        | "mov", [s] => ev s
        | "movz", [.imm 0] => .pubZero
        | "add", [.reg s, .imm k] => ptrAddImm (st.getReg .arm64 s) k
        | "sub", [.reg s, .imm k] => ptrAddImm (st.getReg .arm64 s) (-k)
        | "eor", [.reg s1, .reg s2] =>
          if Isa.normalizeReg .arm64 s1 == Isa.normalizeReg .arm64 s2 then .pubZero else generic
        | _, _ => generic
      let v1 := if m ∈ arm64InsertMnems then arithVal v0 (st.getReg .arm64 d) else v0
      let v := if readsCarry .arm64 m && st.flagsTaint then .sec else v1
      let st' := st.setReg .arm64 d v
      { st := if isArm64FlagSettingAlu m then { st' with flagsTaint := v.isSecret } else st' }
    | _ => bad "operand shape"
  else if isSimdOp .arm64 m then
    let anySec := ops.any (fun op => (ev op).isSecret)
    let plain := ops.all (fun | .mem _ _ _ _ => false | _ => true)
    if !plain then bad "vector instruction with a memory operand"
    else if strStartsWith m "fcmp" || strStartsWith m "fccmp" then
      { st := { st with flagsTaint := st.flagsTaint || anySec } }
    else
      match ops with
      | .reg d :: _ =>
        { st := st.setReg .arm64 d (ops.foldl (fun acc op => arithVal acc (ev op)) .pub) }
      | _ => bad "operand shape"
  else if m == "brk" then o   -- reported as `assert-call`
  else bad "unknown mnemonic"

/-! #### x86-64 -/

private def x86FullFlagSetters : List String :=
  ["add", "adc", "sub", "sbb", "and", "or", "xor", "neg"]

private def x86FlagPreserving : List String :=
  ["mov", "movabs", "movbe", "lea", "not", "bswap", "xchg", "mulx", "rorx", "shlx", "shrx", "sarx", "pdep", "pext"]

/-- `op src, dst` with `dst := f(src, dst)` and no implicit operands. -/
private def x86TwoOpBases : List String := [
  "add", "adc", "sub", "sbb", "and", "or", "xor",
  "shl", "sal", "shr", "sar", "rol", "ror", "rcl", "rcr",
  "imul", "bts", "btr", "btc", "bsf", "bsr", "tzcnt", "lzcnt", "popcnt",
  "adcx", "adox", "crc32", "blsi", "blsr", "blsmsk"
]

/-- `op dst` with `dst := f(dst)`. -/
private def x86OneOpBases : List String :=
  ["neg", "not", "inc", "dec", "bswap", "shl", "sal", "shr", "sar", "rol", "ror", "rcl", "rcr"]

private def x86SimdPureMoves : List String :=
  x86SimdFullMoves ++ ["movd", "vmovd", "vmovq", "movntdq", "movntps", "movntpd", "lddqu", "vlddqu"]

private def x86SimdZeroIdioms : List String :=
  ["pxor", "xorps", "xorpd", "vpxor", "vxorps", "vxorpd", "vpxord", "vpxorq"]

/-- SIMD-classified mnemonics with implicit operands or other behaviour the generic
    "last operand := f(all operands)" rule does not cover. -/
private def x86SimdUnmodelled (m : String) : Bool :=
  strStartsWith m "f" || strStartsWith m "pcmpestr" || strStartsWith m "pcmpistr" ||
  strStartsWith m "vpcmpestr" || strStartsWith m "vpcmpistr" ||
  strStartsWith m "maskmov" || strStartsWith m "vmaskmov" ||
  strStartsWith m "vgather" || strStartsWith m "vpgather" ||
  strStartsWith m "vscatter" || strStartsWith m "vpscatter" ||
  m ∈ ["vzeroall", "emms", "pushf", "pushfq", "popf", "popfq", "verr", "verw", "vmcall", "vmlaunch",
       "vmresume", "vmxoff", "vmxon", "vmread", "vmwrite", "vmfunc", "pconfig", "ptwrite"]

private def x86Flags (b : String) (old : Bool) (v : AbsVal) : Bool :=
  if b ∈ x86FullFlagSetters then v.isSecret
  else if b ∈ x86FlagPreserving then old
  else old || v.isSecret

def stepX86Abs (ins : Instr) (st : AbsState) : StepOut :=
  let m := x86StripPrefix (normMnem ins.mnemonic)
  let b := (x86SplitSuffix m).1
  let ops := ins.operands
  let ev := evalAbsOperand .x86_64 st ins.width
  let o : StepOut := { st }
  let bad (why : String) : StepOut := unmodelledStep .x86_64 ins st why
  let withFlags (out : StepOut) (v : AbsVal) : StepOut :=
    { out with st := { out.st with flagsTaint := x86Flags b st.flagsTaint v } }
  let rax := st.getRegRaw .x86_64 "rax"
  let rdx := st.getRegRaw .x86_64 "rdx"
  if ops.any (fun | .label _ none => true | _ => false) then bad "unparsed operand"
  else if b == "push" then
    match st.getRegRaw .x86_64 "rsp", ops with
    | .spOff off, [src] =>
      let st1 := st.setRegRaw .x86_64 "rsp" (.spOff (off - 8))
      if (evalAbsOperand .x86_64 st 8 src).isSecret then
        { st := st1.markStackSecret (off - 8) 8, spills := 1 }
      else { st := st1.clearStackSecret (off - 8) 8 }
    | _, _ => bad "push with an untracked stack pointer or operand shape"
  else if b == "pop" then
    match st.getRegRaw .x86_64 "rsp", ops with
    | .spOff off, [.reg d] =>
      let v := if st.isStackSecret off 8 then AbsVal.sec else AbsVal.pub
      let st1 := st.setRegRaw .x86_64 "rsp" (.spOff (off + 8))
      { st := st1.setReg .x86_64 d v }
    | _, _ => bad "pop with an untracked stack pointer or operand shape"
  else if m == "leave" || m == "leaveq" then
    match st.getRegRaw .x86_64 "rbp" with
    | .spOff off =>
      let v := if st.isStackSecret off 8 then AbsVal.sec else AbsVal.pub
      { st := (st.setRegRaw .x86_64 "rsp" (.spOff (off + 8))).setRegRaw .x86_64 "rbp" v }
    | _ => bad "leave with an untracked frame pointer"
  else if b == "cmp" || b == "test" then
    { st := { st with flagsTaint := ops.any (fun op => (ev op).isSecret) } }
  else if b == "bt" then
    { st := { st with flagsTaint := st.flagsTaint || ops.any (fun op => (ev op).isSecret) } }
  else if strStartsWith m "set" then
    match ops with
    | [dst] => assignAbs .x86_64 ins false dst (if st.flagsTaint then .sec else .pub) o
    | _ => bad "operand shape"
  else if strStartsWith m "cmov" then
    match ops with
    | [src, .reg d] =>
      let v := if st.flagsTaint then AbsVal.sec else joinVal (ev src) (st.getReg .x86_64 d)
      { st := st.setReg .x86_64 d v }
    | _ => bad "operand shape"
  else if b == "lea" then
    match ops with
    | [.mem base idx disp _, .reg d] =>
      let bv := st.getReg .x86_64 base
      let v : AbsVal :=
        match idx with
        | none => ptrAddImm bv disp
        | some ir =>
          -- with no base register the result is just a scaled index, not a global address
          let bv' := if base == "abs" then AbsVal.pub else bv
          arithVal bv' (st.getReg .x86_64 ir)
      assignAbs .x86_64 ins false (.reg d) v o
    | _ => bad "operand shape"
  else if b == "div" || b == "idiv" then
    match ops with
    | [src] =>
      let anySec := rax.isSecret || rdx.isSecret || (ev src).isSecret
      let v := if anySec then AbsVal.sec else AbsVal.pub
      let st1 := (st.setRegRaw .x86_64 "rax" v).setRegRaw .x86_64 "rdx" v
      { st := { st1 with flagsTaint := st.flagsTaint || anySec } }
    | _ => bad "operand shape"
  else if (b == "mul" || b == "imul") && ops.length == 1 then
    match ops with
    | [src] =>
      let v := if rax.isSecret || (ev src).isSecret then AbsVal.sec else AbsVal.pub
      let st1 := (st.setRegRaw .x86_64 "rax" v).setRegRaw .x86_64 "rdx" v
      { st := { st1 with flagsTaint := st.flagsTaint || v.isSecret } }
    | _ => bad "operand shape"
  else if m ∈ ["cqto", "cqo", "cltd", "cdq", "cwtd", "cwd"] then
    { st := st.setRegRaw .x86_64 "rdx" (if rax.isSecret then .sec else .pub) }
  else if m ∈ ["cltq", "cdqe", "cwtl", "cwde", "cbtw", "cbw"] then
    { st := st.setRegRaw .x86_64 "rax" (arithVal rax .pub) }
  else if b == "xchg" then
    match ops with
    | [a, c] =>
      let va := ev a
      let vc := ev c
      let o1 := assignAbs .x86_64 ins false c va o
      match a with
      | .reg ra =>
        let va' := if ins.dstNarrow then narrowMerge (st.getReg .x86_64 ra) vc else vc
        { o1 with st := o1.st.setReg .x86_64 ra va' }
      | _ => stepStoreAbs .x86_64 ins.width ins.wrWidth false vc a o1
    | _ => bad "operand shape"
  else if b == "cmpxchg" then
    match ops with
    | [src, dst] =>
      let v := if rax.isSecret || (ev src).isSecret || (ev dst).isSecret then AbsVal.sec else AbsVal.pub
      let o1 := assignAbs .x86_64 ins false dst v o
      { o1 with st := { (o1.st.setRegRaw .x86_64 "rax" v) with flagsTaint := v.isSecret } }
    | _ => bad "operand shape"
  else if b == "xadd" then
    match ops with
    | [.reg s, dst] =>
      let v := arithVal (st.getReg .x86_64 s) (ev dst)
      let o1 := assignAbs .x86_64 ins false dst v o
      { o1 with st := { (o1.st.setReg .x86_64 s v) with flagsTaint := v.isSecret } }
    | _ => bad "operand shape"
  else if b == "mulx" then
    match ops with
    | [src, .reg lo, .reg hi] =>
      let v := arithVal (ev src) rdx
      { st := (st.setReg .x86_64 lo v).setReg .x86_64 hi v }
    | _ => bad "operand shape"
  else if strStartsWith m "prefetch" then o   -- address secrecy is checked separately
  else if isX86MovMnem m || b == "mov" || b == "movabs" || b == "movbe" then
    match ops with
    | [src, dst] => assignAbs .x86_64 ins (isStoreMnem .x86_64 m) dst (ev src) o
    | _ => bad "operand shape"
  else if isSimdOp .x86_64 m && !(b ∈ x86TwoOpBases || b ∈ x86ThreeOpBases) then
    if x86SimdUnmodelled m then bad "vector/x87 instruction with implicit operands"
    else
      match ops.getLast?, ops.dropLast with
      | some dst, src :: moreSrcs =>
        let sameRegs : Bool :=
          match src, (moreSrcs.head?.getD dst) with
          | .reg r1, .reg r2 => Isa.normalizeReg .x86_64 r1 == Isa.normalizeReg .x86_64 r2
          | _, _ => false
        let v : AbsVal :=
          if m ∈ x86SimdPureMoves && moreSrcs.isEmpty then ev src
          else if m ∈ x86SimdZeroIdioms && sameRegs then .pubZero
          else ops.foldl (fun acc op => arithVal acc (ev op)) .pub
        let o1 := assignAbs .x86_64 ins false dst v o
        { o1 with st := { o1.st with flagsTaint := st.flagsTaint || v.isSecret } }
      | _, _ => bad "operand shape"
  else if b ∈ ["shld", "shrd"] then
    match ops with
    | [a, c, dst] =>
      let v := arithVal (arithVal (ev a) (ev c)) (ev dst)
      withFlags (assignAbs .x86_64 ins false dst v o) v
    | [c, dst] =>
      let v := arithVal (arithVal (st.getRegRaw .x86_64 "rcx") (ev c)) (ev dst)
      withFlags (assignAbs .x86_64 ins false dst v o) v
    | _ => bad "operand shape"
  else if b ∈ x86ThreeOpBases && ops.length == 3 then
    match ops with
    | [a, c, dst] =>
      let v := arithVal (ev a) (ev c)
      withFlags (assignAbs .x86_64 ins false dst v o) v
    | _ => bad "operand shape"
  else if b ∈ x86TwoOpBases && ops.length == 2 then
    match ops with
    | [src, dst] =>
      let sameReg : Bool :=
        match src, dst with
        | .reg s, .reg d => Isa.normalizeReg .x86_64 s == Isa.normalizeReg .x86_64 d
        | _, _ => false
      let v0 : AbsVal :=
        if (b == "xor" || b == "sub") && sameReg then .pubZero
        else
          match b, src, dst with
          | "add", .imm k, .reg d => ptrAddImm (st.getReg .x86_64 d) k
          | "sub", .imm k, .reg d => ptrAddImm (st.getReg .x86_64 d) (-k)
          | _, _, _ => arithVal (ev src) (ev dst)
      let v := if readsCarry .x86_64 m && st.flagsTaint then .sec else v0
      withFlags (assignAbs .x86_64 ins false dst v o) v
    | _ => bad "operand shape"
  else if b ∈ x86OneOpBases && ops.length == 1 then
    match ops with
    | [dst] =>
      let v0 := arithVal (ev dst) .pub
      let v := if readsCarry .x86_64 m && st.flagsTaint then .sec else v0
      withFlags (assignAbs .x86_64 ins false dst v o) v
    | _ => bad "operand shape"
  else if m == "ud2" then o   -- reported as `assert-call`
  else bad "unknown mnemonic"

/-! #### Calls -/

/-- Registers a callee may clobber, other than the return register. -/
private def callerSavedRegs : Isa → List String
  | .x86_64 =>
    ["rcx", "rdx", "rsi", "rdi", "r8", "r9", "r10", "r11"] ++
    (List.range 16).map (fun i => s!"xmm{i}")
  | .arm64 =>
    ((List.range 18).map (fun i => s!"x{i + 1}")) ++ ((List.range 32).map (fun i => s!"v{i}"))

/-- General-purpose registers through which a callee can receive a pointer. -/
private def callVisibleGprs : Isa → List String
  | .x86_64 => ["rax", "rcx", "rdx", "rsi", "rdi", "r8", "r9", "r10", "r11"]
  | .arm64  => (List.range 19).map (fun i => s!"x{i}")

/-- Abstract effect of a call.

* The return register is `.sec` unless the callee is on the allocator/deallocator
  allowlist (`isAllocTarget` / `isFreeTarget`), in which case it is `.pub`.
* Every other caller-saved register (integer and vector) becomes `.sec`: the callee may
  leave anything there. The flags become tainted for the same reason.
* Callee-saved registers and the stack pointer are assumed preserved (ABI).
* If an unknown callee can see a pointer into this frame, every later stack load is secret.
* An unknown callee may rewrite any object, so bytes wiped so far no longer count. -/
private def matchesTargetName (target cand : String) : Bool :=
  calleeBaseName target == calleeBaseName cand

def stepCallAbs (isa : Isa) (ins : Instr) (st : AbsState)
    (secretObjRetTargets : List String := []) : AbsState :=
  let target := (ins.operands.findSome? fun | .label nm _ => some nm | _ => none).getD ""
  let isAlloc := isAllocTarget target
  let isFree := isFreeTarget target
  let isObjRet := secretObjRetTargets.any (matchesTargetName target)
  let known := isAlloc || isFree
  let retReg := match isa with | .x86_64 => "rax" | .arm64 => "x0"
  let sees := (callVisibleGprs isa).any (fun r => (st.getRegRaw isa r).isStackPtr)
  let escaped := st.frameEscaped || (!known && (st.frameAddrLeaked || sees))
  let st1 := (callerSavedRegs isa).foldl (fun s r => s.setRegRaw isa r .sec) st
  let retVal : AbsVal :=
    if isAlloc then .objPtr 999 0
    else if isFree then .pub
    else if isObjRet then .objPtr 998 0
    else .sec
  let st2 := st1.setRegRaw isa retReg retVal
  { st2 with
    flagsTaint := true
    frameEscaped := escaped
    stackPtrs := if escaped then [] else st.stackPtrs
    wipedObjBytes := if known then st.wipedObjBytes else [] }

def stepAbsFull (isa : Isa) (ins : Instr) (st : AbsState)
    (secretObjRetTargets : List String := []) : StepOut :=
  let m := normMnem ins.mnemonic
  if isNopMnem m || isBranchOp isa m || isRetOp isa m then
    { st }
  else if isCallOp isa m then
    { st := stepCallAbs isa ins st secretObjRetTargets }
  else
    match isa with
    | .arm64  => stepArm64Abs ins st
    | .x86_64 => stepX86Abs ins st

def stepAbs (isa : Isa) (ins : Instr) (st : AbsState)
    (secretObjRetTargets : List String := []) : AbsState :=
  (stepAbsFull isa ins st secretObjRetTargets).st

/-! ### CFG Successor Computation & All-Path Fixed-Point Iteration -/

def instrTargetAddr? (ins : Instr) : Option Nat :=
  ins.operands.findSome? fun
    | .label _ (some a) => some a
    | _                 => none

def instrTargetName? (ins : Instr) : Option String :=
  ins.operands.findSome? fun
    | .label nm _ => some nm
    | _           => none

private def findAddrIndex (addrs : Array Nat) (target : Nat) : Option Nat :=
  let rec go : Nat → Option Nat
    | 0 => none
    | k + 1 =>
      let idx := addrs.size - (k + 1)
      if h : idx < addrs.size then
        if addrs[idx] == target then some idx else go k
      else none
  go addrs.size

private def succIndices (isa : Isa) (addrs : Array Nat) (idx : Nat) (ins : Instr) : List Nat :=
  let nextIdx := if idx + 1 < addrs.size then [idx + 1] else []
  if isRetOp isa ins.mnemonic then
    []
  else if isUncondBranchOp isa ins.mnemonic then
    match instrTargetAddr? ins with
    | some a =>
      match findAddrIndex addrs a with
      | some ti => [ti]
      | none    => []
    | none => []
  else if isCondBranchOp isa ins.mnemonic then
    match instrTargetAddr? ins with
    | some a =>
      match findAddrIndex addrs a with
      | some ti => if ti == idx + 1 then nextIdx else nextIdx ++ [ti]
      | none    => nextIdx
    | none => nextIdx
  else
    nextIdx

/-- Run all-path fixed-point abstract interpretation over `fn.instrs`, returning the
    reachable entry `AbsState` for every instruction index and whether the iteration
    reached a fixed point within its round budget. A `false` there means the states
    are NOT an over-approximation and the caller must fail the symbol. -/
def computeFixedPoint (isa : Isa) (spec : SymbolSpec) (fn : FnIR)
    (secretObjRetTargets : List String := []) : Array (Option AbsState) × Bool :=
  let instrs := fn.instrs.toArray
  let n := instrs.size
  if n == 0 then (#[], true)
  else
    let addrs := instrs.map Instr.addr
    let initStates : Array (Option AbsState) :=
      (Array.replicate n none).set! 0 (some (initAbsState isa spec))
    let maxRounds := n * 8 + 16
    let rec propagateSuccs (outSt : AbsState) (succs : List Nat)
        (states : Array (Option AbsState)) (changed : Bool) : (Array (Option AbsState) × Bool) :=
      match succs with
      | [] => (states, changed)
      | si :: rest =>
        if h : si < states.size then
          match states[si] with
          | none =>
            propagateSuccs outSt rest (states.set si (some outSt)) true
          | some oldSt =>
            let merged := joinAbsState isa oldSt outSt
            if merged == oldSt then
              propagateSuccs outSt rest states changed
            else
              propagateSuccs outSt rest (states.set si (some merged)) true
        else
          propagateSuccs outSt rest states changed
    let rec sweep : Nat → Array (Option AbsState) → Bool → (Array (Option AbsState) × Bool)
      | 0, states, changed => (states, changed)
      | rem + 1, states, changed =>
        let idx := n - (rem + 1)
        let (states', changed') :=
          if h : idx < n then
            match states[idx]? with
            | some (some st) =>
              let ins := instrs[idx]
              let outSt := stepAbs isa ins st secretObjRetTargets
              let succs := succIndices isa addrs idx ins
              propagateSuccs outSt succs states changed
            | _ => (states, changed)
          else (states, changed)
        sweep rem states' changed'
    let rec iterate : Nat → Array (Option AbsState) → (Array (Option AbsState) × Bool)
      | 0, states => (states, false)
      | fuel + 1, states =>
        let (states', changed) := sweep n states false
        if changed then iterate fuel states' else (states', true)
    iterate maxRounds initStates

/-! ### Audit Report Structure & `auditFn` -/

structure Violation where
  kind     : String
  addr     : Nat
  mnemonic : String
  detail   : String
  deriving Repr, BEq, Inhabited

structure AuditReport where
  symbol                  : String
  isa                     : Isa
  tier                    : Tier
  instrCount              : Nat
  secretBranches          : Nat
  secretAddrs             : Nat
  secretShiftCounts       : Nat := 0
  nonDoitOps              : List String
  secretSpillStores       : Nat
  liveSecretSlotsAtCall   : Nat
  unwipedSecretSlotsAtRet : Nat
  zeroStoresBeforeFree    : Nat
  expectWipeBytes         : Nat
  assertCalls             : List String
  outlinedCalls           : List String
  violations              : List Violation
  deriving Repr, BEq, Inhabited

def AuditReport.isClean (r : AuditReport) : Bool :=
  r.violations.isEmpty

def AuditReport.findingKinds (r : AuditReport) : List String :=
  r.violations.foldl (fun acc v => if acc.contains v.kind then acc else acc ++ [v.kind]) []

private def maxNat (a b : Nat) : Nat := if a >= b then a else b
private def minNat (a b : Nat) : Nat := if a <= b then a else b

/-- An indirect jump whose target cell is global data with no index (a GOT-style tail call). -/
private def isGlobalSlotJump (ins : Instr) : Bool :=
  ins.operands.all fun
    | .mem base none _ _ => base == "rip" || base == "abs"
    | .label _ _         => true
    | _                  => false

/-- Audit a single disassembled function `fn` against its `.secret.json` `SymbolSpec`.

Finding kinds: `secret-branch`, `secret-indirect-branch`, `secret-addr`, `secret-shift-count`,
`non-doit`, `untracked-secret-store`, `unwiped-stack-spill`, `missing-wipe`, `assert-call`,
`outlined-call`, and the fail-closed kinds `unparsed-line`, `unmodelled-instruction`
and `no-fixpoint`. -/
def auditFn (isa : Isa) (spec : SymbolSpec) (fn : FnIR)
    (secretObjRetTargets : List String := []) : AuditReport := Id.run do
  let instrs := fn.instrs.toArray
  let n := instrs.size
  let addrs := instrs.map Instr.addr
  let (states, converged) := computeFixedPoint isa spec fn secretObjRetTargets
  let entryAddr := (fn.instrs.head?.map Instr.addr).getD 0
  let mut secBr : Nat := 0
  let mut secAddr : Nat := 0
  let mut secShift : Nat := 0
  let mut nonDoit : List String := []
  let mut spillStores : Nat := 0
  let mut liveCall : Nat := 0
  let mut unwipedRet : Nat := 0
  let mut minWipe : Option Nat := none
  let mut asserts : List String := []
  let mut outlined : List String := []
  let mut viols : Array Violation := #[]
  for line in fn.unparsed do
    viols := viols.push {
      kind := "unparsed-line", addr := entryAddr, mnemonic := "",
      detail := s!"line inside the symbol is not an instruction: `{line}`" }
  if n == 0 then
    viols := viols.push {
      kind := "unparsed-line", addr := entryAddr, mnemonic := "",
      detail := "symbol has no instructions" }
  if !converged then
    viols := viols.push {
      kind := "no-fixpoint", addr := entryAddr, mnemonic := "",
      detail := s!"abstract interpretation did not reach a fixed point in {n * 8 + 16} rounds" }
  for idx in [0:n] do
    let some ins := instrs[idx]? | continue
    let some (some st) := states[idx]? | continue
    let mk (kind detail : String) : Violation :=
      { kind, addr := ins.addr, mnemonic := ins.mnemonic, detail }
    let out := stepAbsFull isa ins st secretObjRetTargets
    let stAfter := out.st
    spillStores := spillStores + out.spills
    if instrHasSecretBranch isa ins st then
      secBr := secBr + 1
      viols := viols.push (mk "secret-branch" s!"secret-dependent branch `{ins.mnemonic}`")
    if instrHasSecretIndirectTarget isa ins st then
      secBr := secBr + 1
      viols := viols.push (mk "secret-indirect-branch" s!"indirect `{ins.mnemonic}` through a secret target")
    if instrHasSecretAddr isa ins st then
      secAddr := secAddr + 1
      viols := viols.push (mk "secret-addr" s!"secret-dependent memory address in `{ins.mnemonic}`")
    if instrHasSecretShiftCount isa ins st then
      secShift := secShift + 1
      viols := viols.push (mk "secret-shift-count" s!"secret-dependent shift count in `{ins.mnemonic}`")
    if instrIsNonDoitViolation isa ins st then
      let tag := match isa with | .x86_64 => "non-DOIT" | .arm64 => "non-DIT"
      nonDoit := nonDoit ++ [ins.mnemonic]
      viols := viols.push (mk "non-doit" s!"{tag} opcode `{ins.mnemonic}` on secret operand")
    for (kind, detail) in out.issues do
      viols := viols.push (mk kind detail)
    let isCall := isCallOp isa ins.mnemonic
    let isRet := isRetOp isa ins.mnemonic
    let isUncond := isUncondBranchOp isa ins.mnemonic
    let isCond := isCondBranchOp isa ins.mnemonic
    let targetInside :=
      match instrTargetAddr? ins with
      | some a => (findAddrIndex addrs a).isSome
      | none   => false
    -- a branch that leaves the symbol (tail call) is a check-point like `ret`
    let isExtTail := (isUncond || isCond) && !targetInside
    if (isUncond || isCond) && (instrTargetAddr? ins).isNone && !(isUncond && isGlobalSlotJump ins) then
      viols := viols.push (mk "unmodelled-instruction"
        s!"indirect `{ins.mnemonic}`: successors are unknown, code reached only through it is not analysed")
    if idx + 1 == n && !isRet && !isUncond && !isCall && !(ins.mnemonic ∈ ["ud2", "brk"]) then
      viols := viols.push (mk "unmodelled-instruction"
        s!"control falls off the end of the symbol after `{ins.mnemonic}`")
    let isCallOrTail := isCall || isExtTail
    let targetName := (instrTargetName? ins).getD ""
    if isCall then
      liveCall := maxNat liveCall st.stackSecret.length
    if isCallOrTail && isAssertTarget targetName then
      asserts := asserts ++ [targetName]
      viols := viols.push (mk "assert-call" s!"non-NDEBUG assert/panic target `{targetName}`")
    else if ins.mnemonic ∈ ["ud2", "brk"] then
      asserts := asserts ++ [ins.mnemonic]
      viols := viols.push (mk "assert-call" s!"trap/assert instruction `{ins.mnemonic}`")
    if isCallOrTail && isOutlinedTarget targetName then
      outlined := outlined ++ [targetName]
      viols := viols.push (mk "outlined-call" s!"compiler-outlined helper `{targetName}`")
    if (isRet || isExtTail) && !st.stackSecret.isEmpty then
      let cnt := st.stackSecret.length
      unwipedRet := maxNat unwipedRet cnt
      viols := viols.push (mk "unwiped-stack-spill" s!"{cnt} unwiped secret stack slot(s) live at `{ins.mnemonic}`")
    let isWipeCheckPoint := (isCall && isFreeTarget targetName) || isExtTail || isRet
    if isWipeCheckPoint then
      let wiped := stAfter.wipedObjBytes.length
      minWipe := match minWipe with
        | none   => some wiped
        | some w => some (minNat w wiped)
  let wipedBytes := minWipe.getD 0
  if spec.expectWipeBytes > 0 && wipedBytes < spec.expectWipeBytes then
    viols := viols.push {
      kind := "missing-wipe", addr := entryAddr, mnemonic := "free",
      detail := s!"explicit heap zero-stores before free: {wipedBytes} B < expected {spec.expectWipeBytes} B (possible -O3 DSE)" }
  return {
    symbol                  := spec.symbol
    isa                     := isa
    tier                    := spec.tier
    instrCount              := fn.instrs.length
    secretBranches          := secBr
    secretAddrs             := secAddr
    secretShiftCounts       := secShift
    nonDoitOps              := nonDoit
    secretSpillStores       := spillStores
    liveSecretSlotsAtCall   := liveCall
    unwipedSecretSlotsAtRet := unwipedRet
    zeroStoresBeforeFree    := wipedBytes
    expectWipeBytes         := spec.expectWipeBytes
    assertCalls             := asserts
    outlinedCalls           := outlined
    violations              := viols.toList
  }

/-! ## Section 4: No Soundness Theorem

This checker has NO soundness theorem.

Earlier revisions of this file defined a "concrete" semantics (`ConcState`,
`evalConcOperand`, `execTrace`, ...) and proved `step_noninterference`,
`ret_residue_independent` and `audit_clean_noninterference` against it. That
semantics was defined in terms of the analyzer's own abstract state (memory was
"secret" exactly where the abstract value said so, an instruction's result was the
sum of its operands plus the length of its mnemonic, calls returned a constant), so
the theorems held by construction and said nothing about real machine code. They
were also about straight-line instruction lists, not about `auditFn`. They have
been removed rather than re-proved against the same circular model.

A meaningful statement would need, at least:

1. an ISA semantics that is independent of this file (e.g. a Sail-derived x86-64 /
   AArch64 model) over decoded instruction bytes, not over `objdump` text;
2. a proof that the decoder/parser used here agrees with that model's decoder;
3. a leakage model (branch targets, memory addresses, operands of variable-time
   instructions) stated on that semantics;
4. a concretisation of `AbsState` (which machine states an abstract state describes,
   including the manifest's entry contract and the assumptions about callees and
   global data), and a proof that `stepAbs` over-approximates the real step for
   every instruction it accepts;
5. a proof that `computeFixedPoint` returns a post-fixed point over the real CFG
   (including indirect control flow), and that `auditFn` reporting no violation on
   it implies equal leakage traces for low-equivalent initial states.

None of that exists. Until it does, `auditFn` is a linter whose only evidence of
correctness is the self-test and the differential oracles under `oracles/`. -/

end Lean.Compiler.BinCheck.Audit
