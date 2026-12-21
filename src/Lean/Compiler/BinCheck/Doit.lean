/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
import Lean.Compiler.BinCheck.Manifest

/-!
# Intel DOIT (x86-64) & Arm A64 DIT (ARM64) Opcode Allowlists

Audited opcode allowlists and hazard classifiers for constant-time binary auditing:
- Intel x86-64 Data Operand Independent Timing (DOIT) scalar allowlist (`isDoitSafeX86`),
  strictly matching Intel's published Table 1 (`2026-02-23`, Document ID `768547`).
- Arm A64 `PSTATE.DIT` scalar allowlist (`isDitSafeArm64`), strictly matching Arm's
  A64 ISA Data release (`2026-09`, `ISA_A64_xml_A_profile-2026-09.tar.gz`).
- Explicitly separated structural / non-data-operand allowlists (`isStructuralOp`) for
  instructions that are NOT on Intel's DOIT or Arm's `PSTATE.DIT` tables because they
  carry no secret data operands (alignment `nop`s, CET/BTI landing pads, barriers/fences,
  PAC prologue/epilogue hints, carry-flag constants, PC-relative address and immediate-only
  constant materialization).
- Pure vendor-list drift verifiers (`verifyIntelVendorList`, `verifyArmVendorList`)
  checked against `data/intel-doit-2026-02-23.txt` and `data/arm-a64-dit-2026-09.txt`.
- Kernel-checked classification theorems proving that division, atomics/`lock`, SIMD/NEON,
  removed non-DOIT/non-DIT instructions, and structural instructions are cleanly separated.

## Vendor Provenance

- **Intel x86-64 DOIT**:
  - Title: *Data Operand Independent Timing Instructions* (Document ID `768547`)
  - URL: `https://www.intel.com/content/www/us/en/developer/articles/technical/software-security-guidance/resources/data-operand-independent-timing-instructions.html`
  - Vendor Updated Date: `2026-02-23`
  - Saved snapshot: `data/intel-doit-2026-02-23.txt` (`594` unique canonical mnemonics:
    `74` scalar covered here, `10` string/`REP_*` excluded per Intel footnote 1,
    `510` SIMD/AVX/AVX-512/opmask/crypto excluded by scalar-only policy)
- **Arm A64 `PSTATE.DIT`**:
  - Title: *A64 ISA Data release for A-profile Architecture (`2026-09`)*
  - URL: see `armDitSourceUrl` below (`developer.arm.com` Exploration Tools A64 ISA `2026-09` tarball)
  - Vendor Release Date: `2026-09-30` (`2026-09`)
  - Saved snapshot: `data/arm-a64-dit-2026-09.txt` (`792` unique DIT mnemonics:
    `168` non-atomic `general`/`system` covered here, `194` exclusive/LSE atomic excluded
    by `isAtomicOp`, `430` vector/FP-only excluded by scalar-only policy)
-/

namespace Lean.Compiler.BinCheck.Doit

open Lean.Compiler.BinCheck.Manifest

/-- Provenance metadata for the Intel DOIT allowlist. -/
def intelDoitDocId : String := "768547"
def intelDoitSourceDate : String := "2026-02-23"
def intelDoitSourceUrl : String :=
  "https://www.intel.com/content/www/us/en/developer/articles/technical/software-security-guidance/resources/data-operand-independent-timing-instructions.html"

/-- Provenance metadata for the Arm A64 DIT allowlist. -/
def armDitRelease : String := "2026-09"
def armDitSourceDate : String := "2026-09-30"
def armDitSourceUrl : String :=
  "https://developer.arm.com/-/cdn-downloads/permalink/Exploration-Tools-A64-ISA/ISA_A64/ISA_A64_xml_A_profile-2026-09.tar.gz"

private def asciiLowerChar (c : Char) : Char :=
  if 'A'.toNat ≤ c.toNat && c.toNat ≤ 'Z'.toNat then Char.ofNat (c.toNat + 32) else c

private def asciiUpperChar (c : Char) : Char :=
  if 'a'.toNat ≤ c.toNat && c.toNat ≤ 'z'.toNat then Char.ofNat (c.toNat - 32) else c

private def dropLeadingWs : List Char → List Char
  | ' ' :: r | '\t' :: r | '\n' :: r | '\r' :: r => dropLeadingWs r
  | r => r

/-- Pure kernel-reducible mnemonic normalizer: trims ASCII whitespace and lowercases ASCII. -/
def normMnem (m : String) : String :=
  let trimmed := (dropLeadingWs (dropLeadingWs m.toList).reverse).reverse
  String.ofList (trimmed.map asciiLowerChar)

private def asciiUpper (s : String) : String :=
  String.ofList (s.toList.map asciiUpperChar)

private def listStartsWith : List Char → List Char → Bool
  | _, [] => true
  | [], _ :: _ => false
  | c :: cs, p :: ps => (c == p) && listStartsWith cs ps

/-- Pure kernel-reducible prefix check on strings. -/
def strStartsWith (s pref : String) : Bool :=
  listStartsWith s.toList pref.toList

/-- Check whether `s` starts with any prefix in `prefs`. -/
def startsWithAny (s : String) (prefs : List String) : Bool :=
  prefs.any (fun p => strStartsWith s p)

/-- Check whether `s` contains character `c`. -/
def containsChar (s : String) (c : Char) : Bool :=
  s.toList.any (· == c)

/-- True if `reg` is a SIMD, FP, SVE vector/predicate, or opmask register on `isa`. -/
def isSimdReg (isa : Isa) (reg : String) : Bool :=
  let r0 := normMnem reg
  let r := match r0.toList with
    | '%' :: rest => String.ofList rest
    | _           => r0
  match isa with
  | .x86_64 =>
    startsWithAny r ["xmm", "ymm", "zmm", "mm", "st(", "k0", "k1", "k2", "k3", "k4", "k5", "k6", "k7"]
  | .arm64 =>
    match r.toList with
    | h :: d :: _ =>
      (h == 'v' || h == 'q' || h == 'd' || h == 's' || h == 'h' || h == 'b' || h == 'z' || h == 'p') &&
      d.isDigit
    | _ => false

/-- Classify variable-latency integer and floating-point division instructions. -/
def isDivOp (isa : Isa) (mnem : String) : Bool :=
  let m := normMnem mnem
  match isa with
  | .x86_64 =>
    m ∈ [
      "div", "divb", "divw", "divl", "divq",
      "idiv", "idivb", "idivw", "idivl", "idivq",
      "divss", "divsd", "divps", "divpd",
      "vdivss", "vdivsd", "vdivps", "vdivpd",
      "fdiv", "fdivp", "fdivr", "fdivrp", "fidiv", "fidivr"
    ]
  | .arm64 =>
    m ∈ ["udiv", "sdiv", "fdiv"] || strStartsWith m "fdiv."

/-- Classify atomic, `lock`-prefixed, and load-exclusive/store-exclusive/LSE atomic instructions. -/
def isAtomicOp (isa : Isa) (mnem : String) : Bool :=
  let m := normMnem mnem
  match isa with
  | .x86_64 =>
    m == "lock" || strStartsWith m "lock " ||
    startsWithAny m ["xchg", "cmpxchg", "xadd"]
  | .arm64 =>
    startsWithAny m [
      "ldxr", "ldaxr", "stxr", "stlxr",
      "ldxp", "ldaxp", "stxp", "stlxp",
      "ldtxr", "ldatxr", "sttxr", "stltxr",
      "cas", "swp",
      "ldadd", "ldclr", "ldeor", "ldset",
      "ldsmax", "ldsmin", "ldumax", "ldumin",
      "stadd", "stclr", "steor", "stset",
      "stsmax", "stsmin", "stumax", "stumin",
      "ldtadd", "ldtclr", "ldtset",
      "sttadd", "sttclr", "sttset"
    ]

/-- Classify SSE/AVX/x87 (x86-64) and NEON/AdvSIMD/FP/SVE (ARM64) instructions. -/
def isSimdOp (isa : Isa) (mnem : String) : Bool :=
  let m := normMnem mnem
  match isa with
  | .x86_64 =>
    strStartsWith m "v" ||
    (strStartsWith m "p" && !strStartsWith m "push" && !strStartsWith m "pop") ||
    startsWithAny m [
      "movaps", "movups", "movapd", "movupd", "movdqa", "movdqu",
      "movss", "movsd", "movd", "movhps", "movlps", "movhlps", "movlhps",
      "addps", "addpd", "addss", "addsd",
      "subps", "subpd", "subss", "subsd",
      "mulps", "mulpd", "mulss", "mulsd",
      "divps", "divpd", "divss", "divsd",
      "xorps", "xorpd", "andps", "andpd", "andnps", "andnpd", "orps", "orpd",
      "sqrt", "rsqrt", "rcp", "shufp", "unpck", "comis", "ucomis", "cvt",
      "aes", "sha", "fadd", "fsub", "fmul", "fdiv", "fld", "fst", "fxch"
    ]
  | .arm64 =>
    -- ARM64 vector arrangement suffixes (e.g. `movi.2d`, `eor.16b`, `add.4s`)
    -- Conditional branches like `b.eq` start with `"b."`, not vector ops.
    (containsChar m '.' && !strStartsWith m "b.") ||
    startsWithAny m [
      "movi", "mvni", "fmov", "fadd", "fsub", "fmul", "fdiv", "fsqrt",
      "fcmp", "fcmpe", "fcsel", "fcvt", "fneg", "fabs", "fmadd", "fmsub",
      "dup", "ins", "umov", "smov", "ld1", "ld2", "ld3", "ld4",
      "st1", "st2", "st3", "st4", "tbl", "tbx", "uzp", "zip", "trn",
      "pmul", "aese", "aesd", "aesmc", "aesimc", "sha"
    ]

/-- Classify conditional branch instructions. -/
def isCondBranchOp (isa : Isa) (mnem : String) : Bool :=
  let m := normMnem mnem
  match isa with
  | .x86_64 =>
    m ∈ [
      "je", "jne", "jz", "jnz", "ja", "jae", "jb", "jbe",
      "jg", "jge", "jl", "jle", "jc", "jnc", "jo", "jno",
      "js", "jns", "jp", "jnp", "jpe", "jpo",
      "jcxz", "jecxz", "jrcxz", "loop", "loope", "loopne"
    ]
  | .arm64 =>
    m ∈ [
      "b.eq", "b.ne", "b.cs", "b.hs", "b.cc", "b.lo",
      "b.mi", "b.pl", "b.vs", "b.vc", "b.hi", "b.ls",
      "b.ge", "b.lt", "b.gt", "b.le",
      "cbz", "cbnz", "tbz", "tbnz"
    ]

/-- Classify unconditional branch/jump instructions. -/
def isUncondBranchOp (isa : Isa) (mnem : String) : Bool :=
  let m := normMnem mnem
  match isa with
  | .x86_64 => m ∈ ["jmp", "jmpq"]
  | .arm64  => m ∈ ["b", "br"]

/-- Classify any branch (conditional or unconditional). -/
def isBranchOp (isa : Isa) (mnem : String) : Bool :=
  isCondBranchOp isa mnem || isUncondBranchOp isa mnem

/-- Classify function call instructions. -/
def isCallOp (isa : Isa) (mnem : String) : Bool :=
  let m := normMnem mnem
  match isa with
  | .x86_64 => m ∈ ["call", "callq"]
  | .arm64  => m ∈ ["bl", "blr"]

/-- Classify function return instructions. -/
def isRetOp (isa : Isa) (mnem : String) : Bool :=
  let m := normMnem mnem
  match isa with
  | .x86_64 => m ∈ ["ret", "retq"]
  | .arm64  => m ∈ ["ret", "retaa", "retab"]

/-- Classify scalar memory store instructions (used for spill and zero-wipe tracking). -/
def isStoreMnem (isa : Isa) (mnem : String) : Bool :=
  let m := normMnem mnem
  match isa with
  | .x86_64 => m ∈ ["mov", "movb", "movw", "movl", "movq"]
  | .arm64  =>
    m ∈ [
      "str", "strb", "strh", "stur", "sturb", "sturh",
      "stlr", "stlrb", "stlrh", "stllr", "stllrb", "stllrh",
      "stlur", "stlurb", "stlurh", "sttr", "sttrb", "sttrh",
      "stp", "stnp", "stlp", "stilp", "sttnp", "sttp"
    ]

/-- Classify explicit scalar zero-store instructions (`srcIsZero = true`). -/
def isZeroStore (isa : Isa) (mnem : String) (srcIsZero : Bool) : Bool :=
  srcIsZero && isStoreMnem isa mnem

/-! ## Strict Vendor DOIT / DIT Allowlists -/

/-- Strictly verified Intel x86-64 scalar DOIT allowlist (`2026-02-23`, Document ID `768547`).

    Covers all `74` scalar general-purpose Intel DOIT instructions in AT&T syntax.
    Excludes:
    - Non-DOIT scalar instructions previously mis-listed (`BEXTR`, `BLSI`, `BLSMSK`, `BLSR`,
      `BZHI`, `SARX`, `CBW`/`CWDE`/`CDQE`/`CWD`/`CDQ`).
    - Intel DOIT string/`REP_*` ops (`MOVSB/W/D/Q`, `REP_MOVSB/W/D`, `REP_STOSB/W/D`),
      whose latency depends on `*CX` (Intel footnote 1).
    - Intel DOIT SIMD/AVX/AVX-512/opmask/crypto ops (`510` mnemonics; excluded by scalar policy).
    - Structural / non-data-operand instructions (`nop`, `endbr64`, fences, `clc`/`stc`/`cmc`),
      which live in `structuralX86Allowlist` rather than here.

    AT&T aliases backed by identical Intel DOIT opcodes:
    - `movabs{,b,w,l,q}` = Intel `MOV` (`0xa0..0xa3`, `0xb8..0xbf`)
    - `movslq` = Intel `MOVSXD` (`0x63`)
    - `cqto` = Intel `CQO` (`0x99`)
    - `sal{,b,w,l,q}` = Intel `SHL` (`0xc0`/`0xc1`/`0xd0`..`0xd3` `/4`)
    - Condition aliases (`e`/`z`, `ne`/`nz`, `a`/`nbe`, `ae`/`nc`/`nb`, `b`/`c`/`nae`,
      `be`/`na`, `g`/`nle`, `ge`/`nl`, `l`/`nge`, `le`/`ng`, `p`/`pe`, `np`/`po`). -/
def doitX86Allowlist : List String := [
  -- Scalar data movement & sign/zero extension (9 canonical: MOV, MOVZX, MOVSX, MOVSXD, LEA, PUSH, POP, BSWAP, CQO)
  "mov", "movb", "movw", "movl", "movq", "movabs", "movabsb", "movabsw", "movabsl", "movabsq",
  "movzx", "movzbw", "movzbl", "movzbq", "movzwl", "movzwq",
  "movsx", "movsbw", "movsbl", "movsbq", "movswl", "movswq",
  "movsxd", "movslq",
  "lea", "leaw", "leal", "leaq",
  "push", "pushw", "pushq",
  "pop", "popw", "popq",
  "bswap", "bswapl", "bswapq",
  "cqo", "cqto",
  -- Branchless conditional move: all 16 Intel DOIT CMOVcc opcodes (16 canonical)
  "cmovo", "cmovow", "cmovol", "cmovoq",
  "cmovno", "cmovnow", "cmovnol", "cmovnoq",
  "cmovb", "cmovbw", "cmovbl", "cmovbq",
  "cmovc", "cmovcw", "cmovcl", "cmovcq",
  "cmovnae", "cmovnaew", "cmovnael", "cmovnaeq",
  "cmovnb", "cmovnbw", "cmovnbl", "cmovnbq",
  "cmovae", "cmovaew", "cmovael", "cmovaeq",
  "cmovnc", "cmovncw", "cmovncl", "cmovncq",
  "cmovz", "cmovzw", "cmovzl", "cmovzq",
  "cmove", "cmovew", "cmovel", "cmoveq",
  "cmovnz", "cmovnzw", "cmovnzl", "cmovnzq",
  "cmovne", "cmovnew", "cmovnel", "cmovneq",
  "cmovbe", "cmovbew", "cmovbel", "cmovbeq",
  "cmovna", "cmovnaw", "cmovnal", "cmovnaq",
  "cmovnbe", "cmovnbew", "cmovnbel", "cmovnbeq",
  "cmova", "cmovaw", "cmoval", "cmovaq",
  "cmovs", "cmovsw", "cmovsl", "cmovsq",
  "cmovns", "cmovnsw", "cmovnsl", "cmovnsq",
  "cmovp", "cmovpw", "cmovpl", "cmovpq",
  "cmovpe", "cmovpew", "cmovpel", "cmovpeq",
  "cmovnp", "cmovnpw", "cmovnpl", "cmovnpq",
  "cmovpo", "cmovpow", "cmovpol", "cmovpoq",
  "cmovl", "cmovlw", "cmovll", "cmovlq",
  "cmovnge", "cmovngew", "cmovngel", "cmovngeq",
  "cmovnl", "cmovnlw", "cmovnll", "cmovnlq",
  "cmovge", "cmovgew", "cmovgel", "cmovgeq",
  "cmovle", "cmovlew", "cmovlel", "cmovleq",
  "cmovng", "cmovngw", "cmovngl", "cmovngq",
  "cmovnle", "cmovnlew", "cmovnlel", "cmovnleq",
  "cmovg", "cmovgw", "cmovgl", "cmovgq",
  -- Branchless SETcc: all 16 Intel DOIT SETcc opcodes (16 canonical)
  "seto", "setno",
  "setb", "setc", "setnae",
  "setnb", "setae", "setnc",
  "setz", "sete",
  "setnz", "setne",
  "setbe", "setna",
  "setnbe", "seta",
  "sets", "setns",
  "setp", "setpe",
  "setnp", "setpo",
  "setl", "setnge",
  "setnl", "setge",
  "setle", "setng",
  "setnle", "setg",
  -- Scalar integer arithmetic (12 canonical)
  "add", "addb", "addw", "addl", "addq",
  "adc", "adcb", "adcw", "adcl", "adcq",
  "adcx", "adcxl", "adcxq",
  "adox", "adoxl", "adoxq",
  "sub", "subb", "subw", "subl", "subq",
  "sbb", "sbbb", "sbbw", "sbbl", "sbbq",
  "neg", "negb", "negw", "negl", "negq",
  "inc", "incb", "incw", "incl", "incq",
  "dec", "decb", "decw", "decl", "decq",
  "mul", "mulb", "mulw", "mull", "mulq",
  "imul", "imulb", "imulw", "imull", "imulq",
  "mulx", "mulxl", "mulxq",
  -- Scalar bitwise, shifts, rotates, bit-test (19 canonical; secret shift counts checked separately)
  "and", "andb", "andw", "andl", "andq",
  "or", "orb", "orw", "orl", "orq",
  "xor", "xorb", "xorw", "xorl", "xorq",
  "not", "notb", "notw", "notl", "notq",
  "andn", "andnl", "andnq",
  "shl", "shlb", "shlw", "shll", "shlq",
  "sal", "salb", "salw", "sall", "salq",
  "shr", "shrb", "shrw", "shrl", "shrq",
  "sar", "sarb", "sarw", "sarl", "sarq",
  "shld", "shldw", "shldl", "shldq",
  "shrd", "shrdw", "shrdl", "shrdq",
  "rol", "rolb", "rolw", "roll", "rolq",
  "ror", "rorb", "rorw", "rorl", "rorq",
  "rorx", "rorxl", "rorxq",
  "shlx", "shlxl", "shlxq",
  "shrx", "shrxl", "shrxq",
  "bt", "btw", "btl", "btq",
  "btc", "btcw", "btcl", "btcq",
  "btr", "btrw", "btrl", "btrq",
  "bts", "btsw", "btsl", "btsq",
  -- Scalar flag-setting comparisons (2 canonical; branching on tainted flags caught separately)
  "cmp", "cmpb", "cmpw", "cmpl", "cmpq",
  "test", "testb", "testw", "testl", "testq"
]

/-- Map an x86-64 AT&T mnemonic in `doitX86Allowlist` to its exact canonical uppercase
    Intel DOIT Table 1 mnemonic. Returns `none` for anything outside the mapped AT&T forms. -/
def x86AttToIntelCanonical (att : String) : Option String :=
  let m := normMnem att
  let condCanon (cc : String) : Option String :=
    match cc with
    | "o" => some "O"
    | "no" => some "NO"
    | "b" | "c" | "nae" => some "B"
    | "nb" | "ae" | "nc" => some "NB"
    | "z" | "e" => some "Z"
    | "nz" | "ne" => some "NZ"
    | "be" | "na" => some "BE"
    | "nbe" | "a" => some "NBE"
    | "s" => some "S"
    | "ns" => some "NS"
    | "p" | "pe" => some "P"
    | "np" | "po" => some "NP"
    | "l" | "nge" => some "L"
    | "nl" | "ge" => some "NL"
    | "le" | "ng" => some "LE"
    | "nle" | "g" => some "NLE"
    | _ => none
  if strStartsWith m "cmov" then
    let rest := (m.drop 4).toString
    match condCanon rest with
    | some c => some ("CMOV" ++ c)
    | none =>
      let cs := rest.toList
      match cs.getLast? with
      | some sfx =>
        if sfx == 'w' || sfx == 'l' || sfx == 'q' then
          match condCanon (String.ofList cs.dropLast) with
          | some c => some ("CMOV" ++ c)
          | none => none
        else none
      | none => none
  else if strStartsWith m "set" then
    match condCanon (m.drop 3).toString with
    | some c => some ("SET" ++ c)
    | none => none
  else if m ∈ ["mov", "movb", "movw", "movl", "movq", "movabs", "movabsb", "movabsw", "movabsl", "movabsq"] then some "MOV"
  else if m ∈ ["movzx", "movzbw", "movzbl", "movzbq", "movzwl", "movzwq"] then some "MOVZX"
  else if m ∈ ["movsx", "movsbw", "movsbl", "movsbq", "movswl", "movswq"] then some "MOVSX"
  else if m ∈ ["movsxd", "movslq"] then some "MOVSXD"
  else if m ∈ ["lea", "leaw", "leal", "leaq"] then some "LEA"
  else if m ∈ ["push", "pushw", "pushq"] then some "PUSH"
  else if m ∈ ["pop", "popw", "popq"] then some "POP"
  else if m ∈ ["bswap", "bswapl", "bswapq"] then some "BSWAP"
  else if m ∈ ["cqo", "cqto"] then some "CQO"
  else if m ∈ ["sal", "salb", "salw", "sall", "salq"] then some "SHL"
  else
    let sfx4 := ["add", "adc", "sub", "sbb", "neg", "inc", "dec", "mul", "imul",
                 "and", "or", "xor", "not", "shl", "shr", "sar", "rol", "ror", "cmp", "test"]
    let sfx3 := ["shld", "shrd", "bt", "btc", "btr", "bts"]
    let sfx2 := ["adcx", "adox", "mulx", "andn", "rorx", "shlx", "shrx"]
    if m ∈ sfx4 || m ∈ sfx3 || m ∈ sfx2 then some (asciiUpper m)
    else
      let cs := m.toList
      match cs.getLast? with
      | some c =>
        let base := String.ofList cs.dropLast
        if base ∈ sfx4 && (c == 'b' || c == 'w' || c == 'l' || c == 'q') then some (asciiUpper base)
        else if base ∈ sfx3 && (c == 'w' || c == 'l' || c == 'q') then some (asciiUpper base)
        else if base ∈ sfx2 && (c == 'l' || c == 'q') then some (asciiUpper base)
        else none
      | none => none

/-- Strictly verified Arm A64 `PSTATE.DIT` non-atomic `general`/`system` allowlist
    (`ISA_A64_xml_A_profile-2026-09`, `2026-09-30`).

    Covers all `168` non-atomic `general`/`system` DIT mnemonics (`101` scalar ALU/bit/cond/flag/CRC
    + `43` loads + `24` stores).
    Excludes:
    - `udiv`/`sdiv` (NOT DIT in Arm XML).
    - `194` exclusive / LSE atomic DIT mnemonics (`isAtomicOp`, rejected on secrets by policy).
    - `430` vector / FP-only DIT mnemonics (`isSimdOp`, excluded by scalar-only policy; note `uxtw`
      is SVE-only in Arm XML, not a scalar instruction).
    - Non-DIT structural / constant-materialization instructions (`nop`, `hint`, `bti`, `dmb`,
      `dsb`, `isb`, `pac*`/`aut*`/`xpaclri`, `adr`, `adrp`, `movz`, `movn`), which live in
      `structuralArm64Allowlist` rather than here.

    Mixed-encoding note (verified against Arm A64 `2026-09` XML):
    - `mov`: register (`orr`/`add`) and bitmask-immediate (`orr`) forms are DIT; wide-immediate
      `movz`/`movn` aliases are NOT DIT and have zero secret read operands.
    - `ldr`, `ldrsw`: register and immediate-offset forms are DIT; PC-relative literal forms
      (`ldr_lit_gen.xml`, `ldrsw_lit.xml`) are NOT DIT and load only public constant-pool data
      with zero secret read operands.
    - `rev`: scalar `rev.xml` is DIT; SVE predicate `rev_p_p.xml` is rejected by `isSimdReg`/`isSimdOp`. -/
def ditArm64Allowlist : List String := [
  -- Scalar moves & inserts (DIT; `movz`/`movn` are NOT DIT and live in `structuralArm64Allowlist`)
  "mov", "movk", "mvn",
  -- Scalar integer arithmetic & CSSC min/max/abs (DIT)
  "add", "adds", "adc", "adcs",
  "sub", "subs", "sbc", "sbcs",
  "neg", "negs", "ngc", "ngcs",
  "abs", "smax", "smin", "umax", "umin",
  "mul", "madd", "msub", "mneg",
  "umull", "smull", "umulh", "smulh",
  "umaddl", "smaddl", "umsubl", "smsubl", "smnegl", "umnegl",
  -- Scalar bitwise, comparisons & FlagM ops (DIT)
  "and", "ands", "bic", "bics",
  "orr", "orn", "eor", "eon",
  "tst", "cmp", "cmn",
  "rmif", "setf8", "setf16", "cfinv",
  -- Shifts, rotates, bitfields & extensions (DIT; secret shift counts checked separately)
  "lsl", "lsr", "asr", "ror",
  "lslv", "lsrv", "asrv", "rorv",
  "extr", "bfm", "sbfm", "ubfm", "bfxil",
  "sbfx", "ubfx", "sbfiz", "ubfiz", "bfi", "bfc",
  "sxtb", "sxth", "sxtw", "uxtb", "uxth",
  -- Branchless conditional select & comparison (DIT)
  "csel", "csinc", "csinv", "csneg",
  "cset", "csetm", "cinc", "cinv", "cneg",
  "ccmp", "ccmn",
  -- Bit/byte reversal, leading/trailing zeros & popcount (DIT in Arm A64 2026-09)
  "rev", "rev16", "rev32", "rev64", "rbit",
  "clz", "cls", "ctz", "cnt",
  -- Scalar CRC32 instructions (DIT in Arm A64 2026-09)
  "crc32b", "crc32h", "crc32w", "crc32x",
  "crc32cb", "crc32ch", "crc32cw", "crc32cx",
  -- Scalar non-atomic loads (DIT; address secrecy checked separately)
  "ldr", "ldrb", "ldrh", "ldrsb", "ldrsh", "ldrsw",
  "ldur", "ldurb", "ldurh", "ldursb", "ldursh", "ldursw",
  "ldp", "ldpsw", "ldnp",
  "ldar", "ldarb", "ldarh",
  "ldlar", "ldlarb", "ldlarh",
  "ldapr", "ldaprb", "ldaprh",
  "ldapur", "ldapurb", "ldapurh", "ldapursb", "ldapursh", "ldapursw",
  "ldap", "ldapp", "ldiapp",
  "ldtr", "ldtrb", "ldtrh", "ldtrsb", "ldtrsh", "ldtrsw",
  "ldtnp", "ldtp",
  "ldraa", "ldrab",
  -- Scalar non-atomic stores (DIT; address secrecy checked separately)
  "str", "strb", "strh",
  "stur", "sturb", "sturh",
  "stp", "stnp",
  "stlr", "stlrb", "stlrh",
  "stllr", "stllrb", "stllrh",
  "stlur", "stlurb", "stlurh",
  "stlp", "stilp",
  "sttr", "sttrb", "sttrh",
  "sttnp", "sttp"
]

/-! ## Audited Structural / Non-Data-Operand Allowlists

These instructions are **NOT** on Intel's DOIT list or Arm's `PSTATE.DIT` list and must
never be claimed to be vendor DOIT/DIT data instructions. They are separated here with an
explicit rationale:
- Alignment `nop`s, CET/BTI landing pads, memory/speculation barriers, spin-wait hints,
  and carry-flag constant ops have no secret data operands.
- Arm PAC prologue/epilogue hints (`paciasp`, `pacibsp`, `autiasp`, `autibsp`, `xpaclri`)
  operate on `LR`/`SP` under Arm's separate PAC timing guidance rather than `PSTATE.DIT`.
- Arm `adr`, `adrp`, `movz`, `movn` materialize compile-time PC-relative addresses or
  immediate constants into a write-only destination register with zero data input operands.
  (`Audit.lean` still inspects their source operands so no secret register can ever pass
  through them.) -/

/-- Audited x86-64 structural / non-data-operand instructions (NOT on Intel DOIT Table 1). -/
def structuralX86Allowlist : List String := [
  "nop", "nopl", "nopw",
  "endbr64",
  "lfence", "mfence", "sfence",
  "clc", "stc", "cmc",
  "pause"
]

/-- Audited ARM64 structural / non-data-operand / immediate-materialization instructions
    (NOT marked `PSTATE.DIT` in Arm A64 `2026-09`). -/
def structuralArm64Allowlist : List String := [
  "nop", "hint", "bti",
  "dmb", "dsb", "isb",
  "paciasp", "pacibsp", "autiasp", "autibsp", "xpaclri",
  "adr", "adrp",
  "movz", "movn"
]

/-- True if `mnem` is on the explicitly audited structural / non-data-operand allowlist. -/
def isStructuralOp (isa : Isa) (mnem : String) : Bool :=
  let m := normMnem mnem
  match isa with
  | .x86_64 => m ∈ structuralX86Allowlist
  | .arm64  => m ∈ structuralArm64Allowlist

/-- Intel x86-64 DOIT opcode allowlist predicate (strictly Intel Table 1, `2026-02-23`). -/
def isDoitSafeX86 (mnem : String) : Bool :=
  !(isDivOp .x86_64 mnem) &&
  !(isAtomicOp .x86_64 mnem) &&
  !(isSimdOp .x86_64 mnem) &&
  (normMnem mnem ∈ doitX86Allowlist)

/-- Arm A64 `PSTATE.DIT` opcode allowlist predicate (strictly Arm A64 `2026-09` XML). -/
def isDitSafeArm64 (mnem : String) : Bool :=
  !(isDivOp .arm64 mnem) &&
  !(isAtomicOp .arm64 mnem) &&
  !(isSimdOp .arm64 mnem) &&
  (normMnem mnem ∈ ditArm64Allowlist)

/-- ISA-dispatched vendor DOIT/DIT timing-safe opcode predicate. -/
def isTimingSafeOp (isa : Isa) (mnem : String) : Bool :=
  match isa with
  | .x86_64 => isDoitSafeX86 mnem
  | .arm64  => isDitSafeArm64 mnem

/-! ## Pure Vendor-List Drift Verification -/

/-- Intel DOIT string/`REP_*` mnemonics intentionally excluded (Intel footnote 1:
    latency varies with `*CX`; `rep stos` wipes are rejected by policy). -/
def intelExcludedStringOps : List String := [
  "MOVSB", "MOVSD", "MOVSQ", "MOVSW",
  "REP_MOVSB", "REP_MOVSD", "REP_MOVSW",
  "REP_STOSB", "REP_STOSD", "REP_STOSW"
]

/-- Classify canonical uppercase Intel DOIT mnemonics excluded by scalar-only SIMD/opmask/crypto policy. -/
def isIntelVendorSimdCanonical (m : String) : Bool :=
  let u := asciiUpper m
  strStartsWith u "V" ||
  strStartsWith u "K" ||
  (strStartsWith u "P" && u != "PUSH" && u != "POP") ||
  startsWithAny u [
    "AES", "SHA", "GF2P8",
    "LDDQU", "MPSADBW", "XORPS",
    "MOVAPS", "MOVUPS", "MOVAPD", "MOVUPD", "MOVDQA", "MOVDQU", "MOVDQ2Q",
    "MOVSS", "MOVNTDQ", "MOVSHDUP", "MOVSLDUP", "MOVDDUP"
  ] ||
  u == "MOVD" || u == "MOVQ"

private def findDuplicates (xs : List String) : List String :=
  let rec go : List String → List String → List String → List String
    | [], _, dups => dups.reverse
    | x :: rest, seen, dups =>
      if seen.contains x then
        let dups' := if dups.contains x then dups else x :: dups
        go rest seen dups'
      else
        go rest (x :: seen) dups
  go xs [] []

private def parseVendorDataLines (txt : String) : List String :=
  (txt.splitOn "\n").filterMap fun raw =>
    let t := raw.trimAscii.toString
    if t.isEmpty || strStartsWith t "#" then none else some t

private structure PartitionAcc where
  cov     : Nat := 0
  excl1   : Nat := 0
  excl2   : Nat := 0
  uncat   : List String := []
  overlap : List String := []

/-- Verify `doitX86Allowlist` and `structuralX86Allowlist` against the saved
    `data/intel-doit-2026-02-23.txt` snapshot with zero unapproved drift in either direction.
    Returns `(totalVendor, scalarCovered, stringExcluded, simdExcluded)`. -/
def verifyIntelVendorList (vendorText : String) : Except String (Nat × Nat × Nat × Nat) :=
  let vendorMnems := parseVendorDataLines vendorText
  if vendorMnems.isEmpty then
    .error "Intel vendor list is empty"
  else
    let dups := findDuplicates doitX86Allowlist
    if !dups.isEmpty then
      .error s!"duplicate entries in doitX86Allowlist: {dups}"
    else
      let badAtt := doitX86Allowlist.filter fun att =>
        match x86AttToIntelCanonical att with
        | none => true
        | some canon => !(vendorMnems.contains canon) || !(isDoitSafeX86 att) || (att ∈ structuralX86Allowlist)
      if !badAtt.isEmpty then
        .error s!"doitX86Allowlist entries not in Intel DOIT snapshot or blocked by classifier: {badAtt}"
      else
        let badStruct := structuralX86Allowlist.filter (fun m =>
          (m ∈ doitX86Allowlist) || vendorMnems.contains (asciiUpper m))
        if !badStruct.isEmpty then
          .error s!"structuralX86Allowlist overlaps Intel DOIT snapshot: {badStruct}"
        else
          let coveredCanon := doitX86Allowlist.foldl (fun acc att =>
            match x86AttToIntelCanonical att with
            | some c => if acc.contains c then acc else c :: acc
            | none   => acc) []
          let acc := vendorMnems.foldl (fun (a : PartitionAcc) v =>
            let isCov := coveredCanon.contains v
            let isStr := intelExcludedStringOps.contains v
            let isSimd := isIntelVendorSimdCanonical v
            let hits : Nat := (if isCov then 1 else 0) + (if isStr then 1 else 0) + (if isSimd then 1 else 0)
            if hits == 0 then { a with uncat := v :: a.uncat }
            else if hits > 1 then { a with overlap := v :: a.overlap }
            else if isCov then { a with cov := a.cov + 1 }
            else if isStr then { a with excl1 := a.excl1 + 1 }
            else { a with excl2 := a.excl2 + 1 }) {}
          if !acc.uncat.isEmpty then
            .error s!"uncategorized Intel DOIT vendor mnemonics (drift!): {acc.uncat.reverse}"
          else if !acc.overlap.isEmpty then
            .error s!"Intel DOIT mnemonics categorized more than once: {acc.overlap.reverse}"
          else
            .ok (vendorMnems.length, acc.cov, acc.excl1, acc.excl2)

/-- Verify `ditArm64Allowlist` and `structuralArm64Allowlist` against the saved
    `data/arm-a64-dit-2026-09.txt` snapshot with zero unapproved drift in either direction.
    Returns `(totalVendor, scalarCovered, atomicExcluded, vectorExcluded)`. -/
def verifyArmVendorList (vendorText : String) : Except String (Nat × Nat × Nat × Nat) :=
  let rawLines := parseVendorDataLines vendorText
  if rawLines.isEmpty then
    .error "Arm vendor list is empty"
  else
    let parsed : List (String × List String) := rawLines.filterMap fun ln =>
      match ln.splitOn "\t" with
      | m :: clsStr :: _ => some (normMnem m, (clsStr.splitOn ",").map normMnem)
      | _ => none
    if parsed.length != rawLines.length then
      .error "malformed line in Arm vendor list (expected `<mnem>\\t<classes>`)"
    else
      let dups := findDuplicates ditArm64Allowlist
      if !dups.isEmpty then
        .error s!"duplicate entries in ditArm64Allowlist: {dups}"
      else
        let isGenOrSys (cs : List String) : Bool := cs.contains "general" || cs.contains "system"
        let genSysVendor := parsed.filterMap fun (m, cs) => if isGenOrSys cs then some m else none
        let badDit := ditArm64Allowlist.filter (fun m =>
          !(genSysVendor.contains m) || !(isDitSafeArm64 m) || (m ∈ structuralArm64Allowlist))
        if !badDit.isEmpty then
          .error s!"ditArm64Allowlist entries not general/system DIT in Arm snapshot or blocked: {badDit}"
        else
          let badStruct := structuralArm64Allowlist.filter (fun m =>
            (m ∈ ditArm64Allowlist) || genSysVendor.contains m)
          if !badStruct.isEmpty then
            .error s!"structuralArm64Allowlist overlaps Arm general/system DIT snapshot: {badStruct}"
          else
            let acc := parsed.foldl (fun (a : PartitionAcc) (entry : String × List String) =>
              let (m, cs) := entry
              let gs := isGenOrSys cs
              let isCov := gs && ditArm64Allowlist.contains m
              let isAtom := gs && isAtomicOp .arm64 m
              let isVec := !gs
              let hits : Nat := (if isCov then 1 else 0) + (if isAtom then 1 else 0) + (if isVec then 1 else 0)
              if hits == 0 then { a with uncat := m :: a.uncat }
              else if hits > 1 then { a with overlap := m :: a.overlap }
              else if isCov then { a with cov := a.cov + 1 }
              else if isAtom then { a with excl1 := a.excl1 + 1 }
              else { a with excl2 := a.excl2 + 1 }) {}
            if !acc.uncat.isEmpty then
              .error s!"uncategorized Arm A64 DIT vendor mnemonics (drift!): {acc.uncat.reverse}"
            else if !acc.overlap.isEmpty then
              .error s!"Arm A64 DIT mnemonics categorized more than once: {acc.overlap.reverse}"
            else
              .ok (parsed.length, acc.cov, acc.excl1, acc.excl2)

/-! ## Proved Classification Theorems -/

/-- Intel DOIT allowlist unconditionally rejects integer/FP division, `lock`/atomics, and SIMD/AVX. -/
theorem doitX86_rejects_div_lock_simd :
    isDoitSafeX86 "div" = false ∧
    isDoitSafeX86 "divq" = false ∧
    isDoitSafeX86 "idiv" = false ∧
    isDoitSafeX86 "idivq" = false ∧
    isDoitSafeX86 "lock addq" = false ∧
    isDoitSafeX86 "lock xadd" = false ∧
    isDoitSafeX86 "xchg" = false ∧
    isDoitSafeX86 "cmpxchg" = false ∧
    isDoitSafeX86 "pxor" = false ∧
    isDoitSafeX86 "xorps" = false ∧
    isDoitSafeX86 "movups" = false ∧
    isDoitSafeX86 "vpxor" = false := by
  decide

/-- Intel DOIT allowlist strictly rejects scalar BMI/sign-extend and structural instructions not on Intel Table 1. -/
theorem doitX86_rejects_non_doit_scalar :
    isDoitSafeX86 "bextr" = false ∧
    isDoitSafeX86 "bextrq" = false ∧
    isDoitSafeX86 "blsi" = false ∧
    isDoitSafeX86 "blsmsk" = false ∧
    isDoitSafeX86 "blsr" = false ∧
    isDoitSafeX86 "bzhi" = false ∧
    isDoitSafeX86 "sarx" = false ∧
    isDoitSafeX86 "sarxq" = false ∧
    isDoitSafeX86 "cbw" = false ∧
    isDoitSafeX86 "cwde" = false ∧
    isDoitSafeX86 "cdqe" = false ∧
    isDoitSafeX86 "cltq" = false ∧
    isDoitSafeX86 "cdq" = false ∧
    isDoitSafeX86 "cltd" = false ∧
    isDoitSafeX86 "nop" = false ∧
    isDoitSafeX86 "endbr64" = false ∧
    isDoitSafeX86 "lfence" = false ∧
    isDoitSafeX86 "clc" = false := by
  decide

/-- Intel DOIT allowlist accepts all 16 `CMOVcc` codes (including O/NO/P/NP), `CQO`, `SHLX`, `SHRX`. -/
theorem doitX86_accepts_2026_02_23_additions :
    isDoitSafeX86 "cmovo" = true ∧
    isDoitSafeX86 "cmovoq" = true ∧
    isDoitSafeX86 "cmovno" = true ∧
    isDoitSafeX86 "cmovnoq" = true ∧
    isDoitSafeX86 "cmovp" = true ∧
    isDoitSafeX86 "cmovpq" = true ∧
    isDoitSafeX86 "cmovnp" = true ∧
    isDoitSafeX86 "cmovnpq" = true ∧
    isDoitSafeX86 "cqo" = true ∧
    isDoitSafeX86 "cqto" = true ∧
    isDoitSafeX86 "shlxq" = true ∧
    isDoitSafeX86 "shrxq" = true := by
  decide

/-- Arm A64 DIT allowlist unconditionally rejects `udiv`/`sdiv`, exclusives/LSE atomics, and NEON/FP. -/
theorem ditArm64_rejects_udiv_atomic_neon :
    isDitSafeArm64 "udiv" = false ∧
    isDitSafeArm64 "sdiv" = false ∧
    isDitSafeArm64 "ldxr" = false ∧
    isDitSafeArm64 "stxr" = false ∧
    isDitSafeArm64 "cas" = false ∧
    isDitSafeArm64 "ldadd" = false ∧
    isDitSafeArm64 "movi.2d" = false ∧
    isDitSafeArm64 "eor.16b" = false ∧
    isDitSafeArm64 "fadd" = false ∧
    isDitSafeArm64 "fdiv" = false := by
  decide

/-- Arm A64 DIT allowlist strictly rejects non-DIT structural/immediate/SVE-only mnemonics. -/
theorem ditArm64_rejects_non_dit_structural :
    isDitSafeArm64 "movz" = false ∧
    isDitSafeArm64 "movn" = false ∧
    isDitSafeArm64 "adr" = false ∧
    isDitSafeArm64 "adrp" = false ∧
    isDitSafeArm64 "nop" = false ∧
    isDitSafeArm64 "bti" = false ∧
    isDitSafeArm64 "paciasp" = false ∧
    isDitSafeArm64 "pacibsp" = false ∧
    isDitSafeArm64 "autiasp" = false ∧
    isDitSafeArm64 "autibsp" = false ∧
    isDitSafeArm64 "xpaclri" = false ∧
    isDitSafeArm64 "dmb" = false ∧
    isDitSafeArm64 "dsb" = false ∧
    isDitSafeArm64 "isb" = false ∧
    isDitSafeArm64 "hint" = false ∧
    isDitSafeArm64 "uxtw" = false := by
  decide

/-- Arm A64 DIT allowlist includes the verified Arm A64 `2026-09` scalar DIT additions. -/
theorem ditArm64_accepts_2026_09_additions :
    isDitSafeArm64 "clz" = true ∧
    isDitSafeArm64 "cls" = true ∧
    isDitSafeArm64 "ctz" = true ∧
    isDitSafeArm64 "cnt" = true ∧
    isDitSafeArm64 "abs" = true ∧
    isDitSafeArm64 "smax" = true ∧
    isDitSafeArm64 "smin" = true ∧
    isDitSafeArm64 "umax" = true ∧
    isDitSafeArm64 "umin" = true ∧
    isDitSafeArm64 "crc32b" = true ∧
    isDitSafeArm64 "crc32x" = true ∧
    isDitSafeArm64 "crc32cb" = true ∧
    isDitSafeArm64 "crc32cx" = true ∧
    isDitSafeArm64 "bfc" = true ∧
    isDitSafeArm64 "rev64" = true ∧
    isDitSafeArm64 "cfinv" = true ∧
    isDitSafeArm64 "ldnp" = true ∧
    isDitSafeArm64 "stnp" = true := by
  decide

/-- Structural allowlists are disjoint from vendor DOIT/DIT allowlists on both ISAs. -/
theorem structural_disjoint_vendor_lists :
    structuralX86Allowlist.all (fun m => !(m ∈ doitX86Allowlist)) = true ∧
    structuralArm64Allowlist.all (fun m => !(m ∈ ditArm64Allowlist)) = true := by
  decide

/-- Any mnemonic accepted by `isDoitSafeX86` is provably neither division, atomic, nor SIMD. -/
theorem doitX86_implies_not_div_atomic_simd (m : String) (h : isDoitSafeX86 m = true) :
    isDivOp .x86_64 m = false ∧
    isAtomicOp .x86_64 m = false ∧
    isSimdOp .x86_64 m = false := by
  unfold isDoitSafeX86 at h
  simp only [Bool.and_eq_true, Bool.not_eq_true'] at h
  exact ⟨h.1.1.1, h.1.1.2, h.1.2⟩

/-- Any mnemonic accepted by `isDitSafeArm64` is provably neither division, atomic, nor NEON/FP. -/
theorem ditArm64_implies_not_div_atomic_simd (m : String) (h : isDitSafeArm64 m = true) :
    isDivOp .arm64 m = false ∧
    isAtomicOp .arm64 m = false ∧
    isSimdOp .arm64 m = false := by
  unfold isDitSafeArm64 at h
  simp only [Bool.and_eq_true, Bool.not_eq_true'] at h
  exact ⟨h.1.1.1, h.1.1.2, h.1.2⟩

end Lean.Compiler.BinCheck.Doit
