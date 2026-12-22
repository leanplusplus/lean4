/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
/-!
# `.secret.json` Manifest Schema, Parser, and Serializer

Pure, total JSON parser and serializer for `.secret.json` manifests describing
target ISA (`x86_64` | `arm64`) and per-symbol secrecy/wipe specifications.
-/

namespace Lean.Compiler.BinCheck.Manifest

/-- Target binary instruction set architecture. -/
inductive Isa where
  | x86_64
  | arm64
  deriving Repr, BEq, DecidableEq, Inhabited

def Isa.toString : Isa → String
  | .x86_64 => "x86_64"
  | .arm64  => "arm64"

instance : ToString Isa := ⟨Isa.toString⟩

def Isa.ofString? (s : String) : Option Isa :=
  match s.toLower with
  | "x86_64" | "x86-64" | "amd64" => some .x86_64
  | "arm64"  | "aarch64"          => some .arm64
  | _                             => none

/-- Canonical ABI argument registers for each ISA. -/
def Isa.argRegs : Isa → List String
  | .x86_64 => ["rdi", "rsi", "rdx", "rcx", "r8", "r9"]
  | .arm64  => ["x0", "x1", "x2", "x3", "x4", "x5", "x6", "x7"]

/-- Canonical stack pointer register name. -/
def Isa.spReg : Isa → String
  | .x86_64 => "rsp"
  | .arm64  => "sp"

/-- Canonical frame pointer register name. -/
def Isa.fpReg : Isa → String
  | .x86_64 => "rbp"
  | .arm64  => "x29"

/-- Normalize a register name (including portable `arg0`..`arg7` aliases, sub-registers and
    vector-register aliases) to its canonical architectural register name for `isa`. -/
def Isa.normalizeReg (isa : Isa) (raw : String) : String :=
  let s0 := raw.trimAscii.toString.toLower
  let s := if s0.startsWith "%" then (s0.drop 1).toString else s0
  match s with
  | "arg0" => match isa with | .x86_64 => "rdi" | .arm64 => "x0"
  | "arg1" => match isa with | .x86_64 => "rsi" | .arm64 => "x1"
  | "arg2" => match isa with | .x86_64 => "rdx" | .arm64 => "x2"
  | "arg3" => match isa with | .x86_64 => "rcx" | .arm64 => "x3"
  | "arg4" => match isa with | .x86_64 => "r8"  | .arm64 => "x4"
  | "arg5" => match isa with | .x86_64 => "r9"  | .arm64 => "x5"
  | "arg6" => match isa with | .x86_64 => "r10" | .arm64 => "x6"
  | "arg7" => match isa with | .x86_64 => "r11" | .arm64 => "x7"
  | _ =>
    match isa with
    | .x86_64 =>
      match s with
      | "rax" | "eax" | "ax"  | "al"  | "ah"  => "rax"
      | "rbx" | "ebx" | "bx"  | "bl"  | "bh"  => "rbx"
      | "rcx" | "ecx" | "cx"  | "cl"  | "ch"  => "rcx"
      | "rdx" | "edx" | "dx"  | "dl"  | "dh"  => "rdx"
      | "rsi" | "esi" | "si"  | "sil"         => "rsi"
      | "rdi" | "edi" | "di"  | "dil"         => "rdi"
      | "rbp" | "ebp" | "bp"  | "bpl"         => "rbp"
      | "rsp" | "esp" | "sp"  | "spl"         => "rsp"
      | "r8"  | "r8d" | "r8w" | "r8b"         => "r8"
      | "r9"  | "r9d" | "r9w" | "r9b"         => "r9"
      | "r10" | "r10d" | "r10w" | "r10b"      => "r10"
      | "r11" | "r11d" | "r11w" | "r11b"      => "r11"
      | "r12" | "r12d" | "r12w" | "r12b"      => "r12"
      | "r13" | "r13d" | "r13w" | "r13b"      => "r13"
      | "r14" | "r14d" | "r14w" | "r14b"      => "r14"
      | "r15" | "r15d" | "r15w" | "r15b"      => "r15"
      | "rip" | "eip"                         => "rip"
      | _ =>
        -- %ymmN / %zmmN alias %xmmN
        if s.startsWith "ymm" || s.startsWith "zmm" then "xmm" ++ (s.drop 3).toString else s
    | .arm64 =>
      match s with
      | "wzr" | "xzr" => "xzr"
      | "wsp" | "sp"  => "sp"
      | "fp"  | "x29" | "w29" => "x29"
      | "lr"  | "x30" | "w30" => "x30"
      | _ =>
        -- drop a vector arrangement suffix (`v0.16b` → `v0`)
        let s := match s.splitOn "." with | h :: _ => h | [] => s
        let rest := (s.drop 1).toString
        let numbered := !rest.isEmpty && rest.toList.all Char.isDigit
        if numbered && s.startsWith "w" then "x" ++ rest
        -- bN / hN / sN / dN / qN alias vN
        else if numbered && (s.startsWith "q" || s.startsWith "d" || s.startsWith "s" ||
                             s.startsWith "h" || s.startsWith "b") then "v" ++ rest
        else s

/-- Verification tier in the two-tier app gate. -/
inductive Tier where
  | fast
  | equivalence
  deriving Repr, BEq, DecidableEq, Inhabited

def Tier.toString : Tier → String
  | .fast        => "fast"
  | .equivalence => "equivalence"

instance : ToString Tier := ⟨Tier.toString⟩

def Tier.ofString? (s : String) : Option Tier :=
  match s.toLower with
  | "fast"        => some .fast
  | "equivalence" => some .equivalence
  | _             => none

/-- Pointer-passed secret object/buffer argument. Every scalar byte reachable through `reg` is
    treated as secret; the first `ptrFields` 8-byte object-pointer slots at offsets `[8, 8 + 8*ptrFields)`
    hold public pointers to child secret heap objects (e.g., `lean_ctor_object` `m_objs[]`). -/
structure ObjShape where
  reg       : String
  ptrFields : Nat := 0
  deriving Repr, BEq, DecidableEq, Inhabited

/-- Per-symbol audit contract in `.secret.json`. -/
structure SymbolSpec where
  symbol               : String
  secretRegs           : List String := []
  pubRegs              : List String := []
  objShapes            : List ObjShape := []
  expectWipeBytes      : Nat := 0
  expectStackWipeBytes : Nat := 0
  /-- True when the function returns a public heap pointer to a secret object (e.g. `@* SecretFe`). -/
  retIsObjPtr          : Bool := false
  tier                 : Tier := .fast
  expectClean          : Bool := true
  expectedKinds        : List String := []
  deriving Repr, BEq, DecidableEq, Inhabited

/-- Top-level `.secret.json` manifest. -/
structure SecretManifest where
  isa     : Isa
  symbols : List SymbolSpec
  deriving Repr, BEq, DecidableEq, Inhabited

/-! ## Pure Total JSON AST, Parser, and Serializer -/

inductive JsonVal where
  | jNull
  | jBool (b : Bool)
  | jInt  (n : Int)
  | jStr  (s : String)
  | jArr  (xs : List JsonVal)
  | jObj  (fs : List (String × JsonVal))
  deriving Repr, BEq, Inhabited

private def escapeJsonChar (c : Char) : String :=
  match c with
  | '"'  => "\\\""
  | '\\' => "\\\\"
  | '\n' => "\\n"
  | '\r' => "\\r"
  | '\t' => "\\t"
  | _    => String.singleton c

def escapeJsonString (s : String) : String :=
  "\"" ++ String.join (s.toList.map escapeJsonChar) ++ "\""

mutual
  def JsonVal.render : JsonVal → String
    | .jNull   => "null"
    | .jBool b => if b then "true" else "false"
    | .jInt n  => toString n
    | .jStr s  => escapeJsonString s
    | .jArr xs => "[" ++ String.intercalate ", " (renderList xs) ++ "]"
    | .jObj fs => "{" ++ String.intercalate ", " (renderFields fs) ++ "}"

  private def renderList : List JsonVal → List String
    | []      => []
    | x :: xs => x.render :: renderList xs

  private def renderFields : List (String × JsonVal) → List String
    | []           => []
    | (k, v) :: fs => (escapeJsonString k ++ ": " ++ v.render) :: renderFields fs
end

private def skipWs : List Char → List Char
  | ' '  :: cs => skipWs cs
  | '\n' :: cs => skipWs cs
  | '\r' :: cs => skipWs cs
  | '\t' :: cs => skipWs cs
  | cs         => cs

private def parseJsonStringAux : List Char → List Char → Except String (String × List Char)
  | [], _ => .error "unterminated JSON string"
  | '"' :: rest, acc => .ok (String.ofList acc.reverse, rest)
  | '\\' :: c :: rest, acc =>
    let ch := match c with
      | '"'  => '"'
      | '\\' => '\\'
      | '/'  => '/'
      | 'n'  => '\n'
      | 'r'  => '\r'
      | 't'  => '\t'
      | _    => c
    parseJsonStringAux rest (ch :: acc)
  | c :: rest, acc => parseJsonStringAux rest (c :: acc)

private def takeDigits : List Char → List Char → (List Char × List Char)
  | c :: rest, acc =>
    if c.isDigit then takeDigits rest (c :: acc) else (acc.reverse, c :: rest)
  | [], acc => (acc.reverse, [])

private def digitsToNat (ds : List Char) : Nat :=
  ds.foldl (fun acc c => acc * 10 + (c.toNat - '0'.toNat)) 0

private def parseJsonInt (cs : List Char) : Except String (Int × List Char) :=
  let (neg, rest0) := match cs with
    | '-' :: r => (true, r)
    | r        => (false, r)
  let (ds, rest1) := takeDigits rest0 []
  if ds.isEmpty then
    .error "expected JSON integer"
  else
    let n : Int := Int.ofNat (digitsToNat ds)
    .ok (if neg then -n else n, rest1)

private def expectPrefix (pref : List Char) (cs : List Char) : Option (List Char) :=
  match pref, cs with
  | [], r => some r
  | p :: ps, c :: r => if p == c then expectPrefix ps r else none
  | _, [] => none

private def parseJsonFuel : Nat → List Char → Except String (JsonVal × List Char)
  | 0, _ => .error "JSON nesting or length exceeded parser fuel"
  | fuel + 1, cs0 =>
    let cs := skipWs cs0
    match cs with
    | [] => .error "unexpected end of JSON input"
    | '"' :: rest => do
      let (s, r) ← parseJsonStringAux rest []
      .ok (.jStr s, r)
    | 't' :: _ =>
      match expectPrefix ['t', 'r', 'u', 'e'] cs with
      | some r => .ok (.jBool true, r)
      | none   => .error "invalid literal starting with 't'"
    | 'f' :: _ =>
      match expectPrefix ['f', 'a', 'l', 's', 'e'] cs with
      | some r => .ok (.jBool false, r)
      | none   => .error "invalid literal starting with 'f'"
    | 'n' :: _ =>
      match expectPrefix ['n', 'u', 'l', 'l'] cs with
      | some r => .ok (.jNull, r)
      | none   => .error "invalid literal starting with 'n'"
    | '[' :: rest =>
      parseArrayItems fuel (skipWs rest) []
    | '{' :: rest =>
      parseObjFields fuel (skipWs rest) []
    | c :: _ =>
      if c == '-' || c.isDigit then do
        let (n, r) ← parseJsonInt cs
        .ok (.jInt n, r)
      else
        .error s!"unexpected character '{c}' in JSON"
where
  parseArrayItems : Nat → List Char → List JsonVal → Except String (JsonVal × List Char)
    | 0, _, _ => .error "JSON array exceeded parser fuel"
    | _, ']' :: rest, acc => .ok (.jArr acc.reverse, rest)
    | f + 1, cs, acc => do
      let (v, rest1) ← parseJsonFuel f cs
      match skipWs rest1 with
      | ',' :: rest2 => parseArrayItems f (skipWs rest2) (v :: acc)
      | ']' :: rest2 => .ok (.jArr (v :: acc).reverse, rest2)
      | _            => .error "expected ',' or ']' in JSON array"

  parseObjFields : Nat → List Char → List (String × JsonVal) → Except String (JsonVal × List Char)
    | 0, _, _ => .error "JSON object exceeded parser fuel"
    | _, '}' :: rest, acc => .ok (.jObj acc.reverse, rest)
    | f + 1, '"' :: rest, acc => do
      let (k, rest1) ← parseJsonStringAux rest []
      match skipWs rest1 with
      | ':' :: rest2 =>
        let (v, rest3) ← parseJsonFuel f (skipWs rest2)
        match skipWs rest3 with
        | ',' :: rest4 => parseObjFields f (skipWs rest4) ((k, v) :: acc)
        | '}' :: rest4 => .ok (.jObj ((k, v) :: acc).reverse, rest4)
        | _            => .error "expected ',' or '}' in JSON object"
      | _ => .error "expected ':' after JSON object key"
    | _, _, _ => .error "expected string key or '}' in JSON object"

def parseJson (s : String) : Except String JsonVal := do
  let cs := s.toList
  let fuel := cs.length + 64
  let (v, rest) ← parseJsonFuel fuel cs
  match skipWs rest with
  | [] => .ok v
  | _  => .error "trailing characters after JSON value"

/-! ## Manifest JSON Serialization & Deserialization -/

def ObjShape.toJson (o : ObjShape) : JsonVal :=
  let ptrFieldsEntry : List (String × JsonVal) :=
    if o.ptrFields > 0 then [("ptrFields", .jInt (Int.ofNat o.ptrFields))] else []
  .jObj ([("reg", .jStr o.reg)] ++ ptrFieldsEntry)

def SymbolSpec.toJson (s : SymbolSpec) : JsonVal :=
  let stackFields : List (String × JsonVal) :=
    if s.expectStackWipeBytes > 0 then
      [("expectStackWipeBytes", .jInt (Int.ofNat s.expectStackWipeBytes))]
    else []
  let retObjFields : List (String × JsonVal) :=
    if s.retIsObjPtr then [("retIsObjPtr", .jBool true)] else []
  .jObj ([
    ("symbol", .jStr s.symbol),
    ("secretRegs", .jArr (s.secretRegs.map .jStr)),
    ("pubRegs", .jArr (s.pubRegs.map .jStr)),
    ("objShapes", .jArr (s.objShapes.map ObjShape.toJson)),
    ("expectWipeBytes", .jInt (Int.ofNat s.expectWipeBytes))
  ] ++ stackFields ++ retObjFields ++ [
    ("tier", .jStr s.tier.toString),
    ("expectClean", .jBool s.expectClean),
    ("expectedKinds", .jArr (s.expectedKinds.map .jStr))
  ])

def SecretManifest.toJson (m : SecretManifest) : JsonVal :=
  .jObj [
    ("isa", .jStr m.isa.toString),
    ("symbols", .jArr (m.symbols.map SymbolSpec.toJson))
  ]

def SecretManifest.renderJson (m : SecretManifest) : String :=
  m.toJson.render

private def lookupField (fs : List (String × JsonVal)) (key : String) : Option JsonVal :=
  match fs.find? (fun p => p.1 == key) with
  | some (_, v) => some v
  | none        => none

private def asString : JsonVal → Except String String
  | .jStr s => .ok s
  | _       => .error "expected JSON string"

private def asNat : JsonVal → Except String Nat
  | .jInt n =>
    if n >= 0 then .ok n.toNat else .error "expected non-negative JSON integer"
  | _ => .error "expected JSON integer"

private def asBool : JsonVal → Except String Bool
  | .jBool b => .ok b
  | _        => .error "expected JSON boolean"

private def asStringList : JsonVal → Except String (List String)
  | .jArr xs => xs.mapM asString
  | _        => .error "expected JSON array of strings"

def ObjShape.fromJson : JsonVal → Except String ObjShape
  | .jObj fs => do
    for (k, _) in fs do
      if k != "reg" && k != "ptrFields" then
        throw s!"unsupported objShape field '{k}' (only 'reg' and optional 'ptrFields' are used by the analyzer)"
    let reg ← match lookupField fs "reg" with
      | some v => asString v
      | none   => .error "objShape missing 'reg'"
    let ptrFields ← match lookupField fs "ptrFields" with
      | some v => asNat v
      | none   => .ok 0
    .ok { reg, ptrFields }
  | _ => .error "expected JSON object for objShape"

def SymbolSpec.fromJson : JsonVal → Except String SymbolSpec
  | .jObj fs => do
    let symbol ← match lookupField fs "symbol" with
      | some v => asString v
      | none   => .error "symbol entry missing 'symbol'"
    let secretRegs ← match lookupField fs "secretRegs" with
      | some v => asStringList v
      | none   => .ok []
    let pubRegs ← match lookupField fs "pubRegs" with
      | some v => asStringList v
      | none   => .ok []
    let objShapes ← match lookupField fs "objShapes" with
      | some (.jArr xs) => xs.mapM ObjShape.fromJson
      | some _          => .error "expected JSON array for 'objShapes'"
      | none            => .ok []
    let expectWipeBytes ← match lookupField fs "expectWipeBytes" with
      | some v => asNat v
      | none   => .ok 0
    let expectStackWipeBytes ← match lookupField fs "expectStackWipeBytes" with
      | some v => asNat v
      | none   => .ok 0
    let retIsObjPtr ← match lookupField fs "retIsObjPtr" with
      | some v => asBool v
      | none   => .ok false
    let tier ← match lookupField fs "tier" with
      | some v => do
        let ts ← asString v
        match Tier.ofString? ts with
        | some t => .ok t
        | none   => .error s!"invalid tier '{ts}', expected 'fast' or 'equivalence'"
      | none => .ok .fast
    let expectClean ← match lookupField fs "expectClean" with
      | some v => asBool v
      | none   => .ok true
    let expectedKinds ← match lookupField fs "expectedKinds" with
      | some v => asStringList v
      | none   => .ok []
    .ok {
      symbol, secretRegs, pubRegs, objShapes,
      expectWipeBytes, expectStackWipeBytes, retIsObjPtr, tier, expectClean, expectedKinds
    }
  | _ => .error "expected JSON object for symbol entry"

/-- Soundly merge a non-empty list of ICF-folded `SymbolSpec` aliases that share the exact same
    compiled machine-code address:
    - `secretRegs`: union of all normalized secret scalar registers;
    - `objShapes`: union of all normalized object-pointer registers (taking the conservative minimum
      `ptrFields` when the same register appears in multiple aliases, and excluding registers that
      are scalar-secret in any alias);
    - `pubRegs`: intersection of normalized `pubRegs` minus all secret/object registers;
    - `expectWipeBytes` / `expectStackWipeBytes`: maximum across all aliases;
    - `retIsObjPtr`: conjunction across all aliases. -/
def mergeIcfSpecs (isa : Isa) (primarySymbol : String) (specs : List SymbolSpec) : SymbolSpec :=
  match specs with
  | [] => { symbol := primarySymbol }
  | [s] => { s with symbol := primarySymbol }
  | first :: rest =>
    let all := first :: rest
    let addUnique (acc : List String) (r : String) : List String :=
      if acc.contains r then acc else acc ++ [r]
    let secretRegs := all.foldl (fun acc s =>
      s.secretRegs.foldl (fun a r => addUnique a (isa.normalizeReg r)) acc) []
    let upsertShape (acc : List ObjShape) (sh : ObjShape) : List ObjShape :=
      let nr := isa.normalizeReg sh.reg
      if secretRegs.contains nr then acc
      else
        match acc.find? (fun x => x.reg == nr) with
        | none => acc ++ [{ reg := nr, ptrFields := sh.ptrFields }]
        | some _ =>
          acc.map (fun x =>
            if x.reg == nr then
              { x with ptrFields := if x.ptrFields ≤ sh.ptrFields then x.ptrFields else sh.ptrFields }
            else x)
    let objShapes := all.foldl (fun acc s =>
      s.objShapes.foldl upsertShape acc) []
    let objRegs := objShapes.map (·.reg)
    let firstPub := first.pubRegs.map isa.normalizeReg
    let pubRegs := firstPub.filter (fun r =>
      !secretRegs.contains r && !objRegs.contains r &&
      rest.all (fun s => (s.pubRegs.map isa.normalizeReg).contains r))
    let maxNat (a b : Nat) : Nat := if a >= b then a else b
    let expectWipeBytes := all.foldl (fun m s => maxNat m s.expectWipeBytes) 0
    let expectStackWipeBytes := all.foldl (fun m s => maxNat m s.expectStackWipeBytes) 0
    let retIsObjPtr := all.all (·.retIsObjPtr)
    {
      symbol := primarySymbol
      secretRegs
      pubRegs
      objShapes
      expectWipeBytes
      expectStackWipeBytes
      retIsObjPtr
      tier := first.tier
      expectClean := all.all (·.expectClean)
      expectedKinds := first.expectedKinds
    }

def SecretManifest.fromJson (defaultIsa : Isa := .arm64) : JsonVal → Except String SecretManifest
  | .jObj fs => do
    let isa ← match lookupField fs "isa" with
      | some v => do
        let s ← asString v
        if s.toLower == "auto" then .ok defaultIsa
        else
          match Isa.ofString? s with
          | some i => .ok i
          | none   => .error s!"invalid isa '{s}', expected 'x86_64', 'arm64', or 'auto'"
      | none => .ok defaultIsa
    let symbols ← match lookupField fs "symbols" with
      | some (.jArr xs) => xs.mapM SymbolSpec.fromJson
      | some _          => .error "expected JSON array for 'symbols'"
      | none            => .error "manifest missing 'symbols'"
    .ok { isa, symbols }
  | _ => .error "expected top-level JSON object for .secret.json manifest"

def parseManifest (raw : String) (defaultIsa : Isa := .arm64) : Except String SecretManifest := do
  let j ← parseJson raw
  SecretManifest.fromJson defaultIsa j

end Lean.Compiler.BinCheck.Manifest
