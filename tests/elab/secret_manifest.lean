import Lean

/-!
Tests compiler-emitted `.secret.json` manifest generation (`Lean.Compiler.LCNF.emitSecretManifest`
and `emitCWithManifest`) against the `lean-bincheck` `SecretManifest` schema (`isa`, `symbols`,
x86-64 System V ABI `arg0..arg5` register assignment, `secretRegs`/`pubRegs`/`objShapes`,
`expectWipeBytes`, `@[export]`, `@[secret scrub]`, synthesized loop helpers, and gating).
-/

namespace SecretManifestTest

@[secret]
structure Fe where
  a0 : UInt64
  a1 : UInt64
  a2 : UInt64
  a3 : UInt64

def feC : UInt64 := 0x1000003D1

@[inline, secret]
def carryOf (a b s : UInt64) : UInt64 :=
  ((a &&& b) ||| ((a ||| b) &&& ~~~s)) >>> 63

@[noinline, secret]
def feAddInPlace (a : @& Fe) (b : @* Fe) : @* Fe :=
  let s0 := a.a0 + b.a0
  let k0 := carryOf a.a0 b.a0 s0
  let s1 := a.a1 + b.a1 + k0
  let k1 := carryOf a.a1 b.a1 s1
  let s2 := a.a2 + b.a2 + k1
  let k2 := carryOf a.a2 b.a2 s2
  let s3 := a.a3 + b.a3 + k2
  let k3 := carryOf a.a3 b.a3 s3
  let m1 := CT.mask64 k3
  let r0 := s0 + (feC &&& m1)
  let c0 := carryOf s0 (feC &&& m1) r0
  let r1 := s1 + c0
  let c1 := carryOf s1 0 r1
  let r2 := s2 + c1
  let c2 := carryOf s2 0 r2
  let r3 := s3 + c2
  ⟨r0, r1, r2, r3⟩

@[noinline, secret]
def feSelectInPlace (bit : UInt64) (a : @& Fe) (b : @* Fe) : @* Fe :=
  let m := CT.mask64 bit
  ⟨CT.select64 m a.a0 b.a0,
   CT.select64 m a.a1 b.a1,
   CT.select64 m a.a2 b.a2,
   CT.select64 m a.a3 b.a3⟩

@[noinline, secret]
def feCtEq (a b : @& Fe) : Bool :=
  let d := (a.a0 ^^^ b.a0) ||| (a.a1 ^^^ b.a1) ||| (a.a2 ^^^ b.a2) ||| (a.a3 ^^^ b.a3)
  let z := declassify% "eq" (CT.isZero64 d)
  z == 1

@[export silo_fe_consume_wipe, noinline, secret]
def feConsumeWipe (x : @* Fe) : UInt64 :=
  declassify% "sum" (x.a0 + x.a1 + x.a2 + x.a3)

@[export silo_pub_mix_wipe, noinline, secret]
def pubMixWipe (pubFlag : @pub Bool) (pubMask : @pub UInt64) (x : @* Fe) : UInt64 :=
  let v := if pubFlag then x.a0 ^^^ pubMask else x.a1 ^^^ pubMask
  declassify% "res" v

@[export silo_consume_two, noinline, secret]
def consumeTwo (a b : @* Fe) : UInt64 :=
  declassify% "xor" ((a.a0 ^^^ b.a0) + (a.a1 ^^^ b.a1) + (a.a2 ^^^ b.a2) + (a.a3 ^^^ b.a3))

@[export silo_add_consume_first, noinline, secret]
def addConsumeFirst (a : @* Fe) (b : @* Fe) : @* Fe :=
  ⟨a.a0 ^^^ b.a0, a.a1 ^^^ b.a1, a.a2 ^^^ b.a2, a.a3 ^^^ b.a3⟩

@[noinline, secret scrub]
def feScrubWipe (x : @* Fe) : UInt64 :=
  declassify% "scrub" (x.a0 ^^^ x.a1 ^^^ x.a2 ^^^ x.a3)

@[noinline, secret]
def feIterMix (a : @& Fe) (x : @* Fe) (n : @pub Nat) : @* Fe := Id.run do
  let mut acc := x
  for _ in [:n] do
    acc := feAddInPlace a acc
  return acc

@[noinline]
def publicNotSecret (x : UInt64) : UInt64 :=
  if x == 0 then 1 else x + 7

/-- info: secret manifest ok (12 symbols) -/
#guard_msgs in
open Lean Compiler.LCNF in
#eval show CoreM Unit from do
  let modName := (← getEnv).mainModule
  let (cOff, mOff) ← emitCWithManifest modName (emitManifest := false)
  let (cOn, mOn) ← emitCWithManifest modName (emitManifest := true)
  unless mOff.isNone do
    throwError "expected no manifest when emitManifest := false"
  unless cOff == cOn do
    throwError "expected C output to be byte-identical regardless of emitManifest"
  let some manifestStr := mOn
    | throwError "expected manifest when emitManifest := true"
  let standaloneStr ← emitSecretManifest modName
  unless manifestStr == standaloneStr do
    throwError "emitSecretManifest diverged from emitCWithManifest"
  let j ← IO.ofExcept (Json.parse manifestStr)
  let isa ← IO.ofExcept (j.getObjValAs? String "isa")
  unless isa == "auto" do
    throwError s!"expected isa=auto, got {isa}"
  let syms ← IO.ofExcept (j.getObjValAs? (Array Json) "symbols")
  -- Every objShape entry must contain ONLY the `reg` key (`lean-bincheck` fail-closed parser).
  for sym in syms do
    let shapes ← IO.ofExcept (sym.getObjValAs? (Array Json) "objShapes")
    for sh in shapes do
      let .obj kvs := sh | throwError "expected objShape JSON object"
      unless kvs.size == 1 && kvs.contains "reg" do
        throwError s!"objShape must only contain 'reg', got {sh.compress}"
  let findSym (name : String) : CoreM Json := do
    match syms.find? (fun s => (s.getObjValAs? String "symbol").toOption == some name) with
    | some s => return s
    | none => throwError s!"missing expected symbol '{name}' in manifest"
  let assertAbsent (substr : String) : CoreM Unit := do
    for s in syms do
      let nm ← IO.ofExcept (s.getObjValAs? String "symbol")
      if (nm.splitOn substr).length > 1 then
        throwError s!"unexpected symbol '{nm}' (matched '{substr}') in manifest"
  assertAbsent "publicNotSecret"
  assertAbsent "_boxed"
  let checkEntry (sym : String) (secRegs pubRegs objRegs : Array String) (wipe : Nat) : CoreM Unit := do
    let s ← findSym sym
    let gotSec ← IO.ofExcept (s.getObjValAs? (Array String) "secretRegs")
    let gotPub ← IO.ofExcept (s.getObjValAs? (Array String) "pubRegs")
    let gotShapes ← IO.ofExcept (s.getObjValAs? (Array Json) "objShapes")
    let gotObj ← gotShapes.mapM fun o => IO.ofExcept (o.getObjValAs? String "reg")
    let gotWipe ← IO.ofExcept (s.getObjValAs? Nat "expectWipeBytes")
    let gotTier ← IO.ofExcept (s.getObjValAs? String "tier")
    let gotClean ← IO.ofExcept (s.getObjValAs? Bool "expectClean")
    unless gotSec == secRegs && gotPub == pubRegs && gotObj == objRegs &&
           gotWipe == wipe && gotTier == "fast" && gotClean == true do
      throwError s!"mismatch for {sym}: got sec={gotSec} pub={gotPub} obj={gotObj} wipe={gotWipe} tier={gotTier} clean={gotClean}"
  checkEntry "l_SecretManifestTest_carryOf" #["arg0", "arg1", "arg2"] #[] #[] 0
  checkEntry "l_SecretManifestTest_feAddInPlace" #[] #[] #["arg0", "arg1"] 0
  checkEntry "l_SecretManifestTest_feSelectInPlace" #["arg0"] #[] #["arg1", "arg2"] 0
  checkEntry "l_SecretManifestTest_feCtEq" #[] #[] #["arg0", "arg1"] 0
  checkEntry "silo_fe_consume_wipe" #[] #[] #["arg0"] 32
  checkEntry "silo_pub_mix_wipe" #[] #["arg0", "arg1"] #["arg2"] 32
  checkEntry "silo_consume_two" #[] #[] #["arg0", "arg1"] 32
  checkEntry "silo_add_consume_first" #[] #[] #["arg0", "arg1"] 32
  checkEntry "l_SecretManifestTest_feScrubWipe___secret_body" #[] #[] #["arg0"] 32
  checkEntry "l_SecretManifestTest_feScrubWipe" #[] #[] #["arg0"] 0
  checkEntry "l_SecretManifestTest_feIterMix" #[] #["arg2"] #["arg0", "arg1"] 0
  -- Synthesized loop helper tagged by `Secret.checkAndStrip` must have inferred pub loop params.
  let loopSyms := syms.filter fun s =>
    match (s.getObjValAs? String "symbol").toOption with
    | some nm => (nm.splitOn "feIterMix_spec__0___redArg").length > 1
    | none => false
  unless loopSyms.size == 1 do
    throwError s!"expected 1 synthesized loop helper entry, got {loopSyms.size}"
  let loopPub ← IO.ofExcept (loopSyms[0]!.getObjValAs? (Array String) "pubRegs")
  let loopShapes ← IO.ofExcept (loopSyms[0]!.getObjValAs? (Array Json) "objShapes")
  let loopObj ← loopShapes.mapM fun o => IO.ofExcept (o.getObjValAs? String "reg")
  unless loopPub == #["arg1", "arg3"] && loopObj == #["arg0", "arg2"] do
    throwError s!"unexpected loop helper contract: pub={loopPub} obj={loopObj}"
  IO.println s!"secret manifest ok ({syms.size} symbols)"

end SecretManifestTest
