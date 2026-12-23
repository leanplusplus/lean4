/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
import Lean.Compiler.BinCheck.Manifest
import Lean.Compiler.BinCheck.Doit
import Lean.Compiler.BinCheck.Binary
import Lean.Compiler.BinCheck.Audit
import Lean.Compiler.BinCheck.MachOArm64
import Lean.Compiler.BinCheck.Sail.Types
import Lean.Compiler.BinCheck.Sail.DecoderX86
import Lean.Compiler.BinCheck.Sail.ElfExtract
import Lean.Compiler.BinCheck.Sail.Semantics
import Lean.Compiler.BinCheck.Sail.Analyze
import Lean.Compiler.BinCheck.Sail.Soundness

/-!
# `lean-bincheck` CLI Entry Point

Commands:
- `lean-bincheck self-test`
- `lean-bincheck audit --manifest <path> --binary <path> [--isa auto|x86_64|arm64] [--sail] [--json <out>] [--strict]`
- `lean-bincheck sail-audit --manifest <path> --binary <path> [--json <out>] [--strict]`
- `lean-bincheck sail-exec [--input <file>] [--output <file>] [--jsonl]`
-/

open Lean.Compiler.BinCheck.Manifest
open Lean.Compiler.BinCheck.Doit
open Lean.Compiler.BinCheck.Binary
open Lean.Compiler.BinCheck.Audit
open Lean.Compiler.BinCheck.MachOArm64
open Lean.Compiler.BinCheck.Sail

namespace Lean.Compiler.BinCheck

private def padRight (s : String) (w : Nat) : String :=
  if s.length >= w then s
  else s ++ String.ofList (List.replicate (w - s.length) ' ')

private def formatHex (n : Nat) : String :=
  let digits := "0123456789abcdef".toList.toArray
  let rec go : Nat → Nat → List Char → List Char
    | 0, _, acc => acc
    | _, 0, acc => if acc.isEmpty then ['0'] else acc
    | fuel + 1, v, acc =>
      let d := v % 16
      let ch := digits[d]?.getD '0'
      go fuel (v / 16) (ch :: acc)
  "0x" ++ String.ofList (go 20 n [])

private def violationToJson (v : Violation) : JsonVal :=
  .jObj [
    ("kind", .jStr v.kind),
    ("addr", .jStr (formatHex v.addr)),
    ("mnemonic", .jStr v.mnemonic),
    ("detail", .jStr v.detail)
  ]

private def reportToJson (spec : SymbolSpec) (r : AuditReport) : JsonVal :=
  .jObj [
    ("symbol", .jStr r.symbol),
    ("isa", .jStr r.isa.toString),
    ("tier", .jStr r.tier.toString),
    ("clean", .jBool r.isClean),
    ("expectClean", .jBool spec.expectClean),
    ("instrCount", .jInt (Int.ofNat r.instrCount)),
    ("secretBranches", .jInt (Int.ofNat r.secretBranches)),
    ("secretAddrs", .jInt (Int.ofNat r.secretAddrs)),
    ("secretShiftCounts", .jInt (Int.ofNat r.secretShiftCounts)),
    ("nonDoitOps", .jArr (r.nonDoitOps.map .jStr)),
    ("secretSpillStores", .jInt (Int.ofNat r.secretSpillStores)),
    ("liveSecretSlotsAtCall", .jInt (Int.ofNat r.liveSecretSlotsAtCall)),
    ("unwipedSecretSlotsAtRet", .jInt (Int.ofNat r.unwipedSecretSlotsAtRet)),
    ("zeroStoresBeforeFree", .jInt (Int.ofNat r.zeroStoresBeforeFree)),
    ("expectWipeBytes", .jInt (Int.ofNat r.expectWipeBytes)),
    ("expectStackWipeBytes", .jInt (Int.ofNat spec.expectStackWipeBytes)),
    ("assertCalls", .jArr (r.assertCalls.map .jStr)),
    ("outlinedCalls", .jArr (r.outlinedCalls.map .jStr)),
    ("findingKinds", .jArr (r.findingKinds.map .jStr)),
    ("violations", .jArr (r.violations.map violationToJson))
  ]

private def sailReportToJson (spec : SymbolSpec) (r : AuditReport)
    (pfp : Bool) (opcodes : List String) (opcodeMemPatterns : List String) : JsonVal :=
  .jObj [
    ("symbol", .jStr r.symbol),
    ("isa", .jStr r.isa.toString),
    ("tier", .jStr r.tier.toString),
    ("clean", .jBool r.isClean),
    ("postFixpointVerified", .jBool pfp),
    ("expectClean", .jBool spec.expectClean),
    ("instrCount", .jInt (Int.ofNat r.instrCount)),
    ("opcodes", .jArr (opcodes.map .jStr)),
    ("opcodeMemPatterns", .jArr (opcodeMemPatterns.map .jStr)),
    ("secretBranches", .jInt (Int.ofNat r.secretBranches)),
    ("secretAddrs", .jInt (Int.ofNat r.secretAddrs)),
    ("secretShiftCounts", .jInt (Int.ofNat r.secretShiftCounts)),
    ("nonDoitOps", .jArr (r.nonDoitOps.map .jStr)),
    ("secretSpillStores", .jInt (Int.ofNat r.secretSpillStores)),
    ("liveSecretSlotsAtCall", .jInt (Int.ofNat r.liveSecretSlotsAtCall)),
    ("unwipedSecretSlotsAtRet", .jInt (Int.ofNat r.unwipedSecretSlotsAtRet)),
    ("zeroStoresBeforeFree", .jInt (Int.ofNat r.zeroStoresBeforeFree)),
    ("expectWipeBytes", .jInt (Int.ofNat r.expectWipeBytes)),
    ("expectStackWipeBytes", .jInt (Int.ofNat spec.expectStackWipeBytes)),
    ("assertCalls", .jArr (r.assertCalls.map .jStr)),
    ("outlinedCalls", .jArr (r.outlinedCalls.map .jStr)),
    ("findingKinds", .jArr (r.findingKinds.map .jStr)),
    ("violations", .jArr (r.violations.map violationToJson))
  ]

private def summarizeReport (spec : SymbolSpec) (r : AuditReport) : String :=
  if r.isClean then
    if r.expectWipeBytes > 0 && spec.expectStackWipeBytes > 0 then
      s!"ok (heap wiped {r.zeroStoresBeforeFree}/{r.expectWipeBytes} B, stack wiped {spec.expectStackWipeBytes} B)"
    else if r.expectWipeBytes > 0 then
      s!"ok (wiped {r.zeroStoresBeforeFree}/{r.expectWipeBytes} B)"
    else if spec.expectStackWipeBytes > 0 then
      s!"ok (stack wiped {spec.expectStackWipeBytes}/{spec.expectStackWipeBytes} B)"
    else
      "ok"
  else
    let parts := r.violations.map (fun v => s!"{v.kind}: {v.detail}")
    String.intercalate "; " parts

private def checkExpectation (strict : Bool) (spec : SymbolSpec) (r : AuditReport) : (Bool × String) :=
  if strict then
    if r.isClean then (true, "PASS") else (false, "FAIL")
  else if spec.expectClean then
    if r.isClean then (true, "PASS") else (false, "UNEXPECTED FAIL")
  else
    if r.isClean then
      (false, "FALSE CLEAN (missed mutation!)")
    else
      let kinds := r.findingKinds
      let missing := spec.expectedKinds.filter (fun k => !kinds.contains k)
      if missing.isEmpty then
        (true, "CAUGHT (expected)")
      else
        (false, s!"WRONG DIAGNOSIS (missing: {String.intercalate "," missing})")

/-! ## Built-in `self-test` Suite (x86-64 + ARM64 Positive & Negative Controls) -/

private structure SelfTestCase where
  name          : String
  isa           : Isa
  spec          : SymbolSpec
  disasm        : String
  stubs         : MachOStubTable := {}
  expectClean   : Bool
  expectedKinds : List String := []

private def selfTestCases : List SelfTestCase := [
  -- ==================== x86-64 POSITIVE CONTROLS ====================
  {
    name := "x86_64/clean_ct_eq"
    isa := .x86_64
    spec := {
      symbol := "bc_ct_eq",
      objShapes := [
        { reg := "rdi" },
        { reg := "rsi" }
      ]
    }
    disasm :=
      "0000000000001000 <bc_ct_eq>:\n" ++
      "    1000:\t55                   \tpushq  %rbp\n" ++
      "    1001:\t48 89 e5             \tmovq   %rsp,%rbp\n" ++
      "    1004:\t48 8b 06             \tmovq   (%rsi),%rax\n" ++
      "    1007:\t48 33 07             \txorq   (%rdi),%rax\n" ++
      "    100a:\t48 8b 4e 08          \tmovq   0x8(%rsi),%rcx\n" ++
      "    100e:\t48 33 4f 08          \txorq   0x8(%rdi),%rcx\n" ++
      "    1012:\t48 09 c1             \torq    %rax,%rcx\n" ++
      "    1015:\t31 c0                \txorl   %eax,%eax\n" ++
      "    1017:\t48 85 c9             \ttestq  %rcx,%rcx\n" ++
      "    101a:\t0f 94 c0             \tsete   %al\n" ++
      "    101d:\t5d                   \tpopq   %rbp\n" ++
      "    101e:\tc3                   \tretq\n"
    expectClean := true
  },
  {
    name := "x86_64/clean_ct_select"
    isa := .x86_64
    spec := { symbol := "bc_ct_select", secretRegs := ["rdi", "rsi", "rdx"] }
    disasm :=
      "0000000000001040 <bc_ct_select>:\n" ++
      "    1040:\t48 89 f0             \tmovq   %rsi,%rax\n" ++
      "    1043:\t83 e7 01             \tandl   $0x1,%edi\n" ++
      "    1046:\t48 f7 df             \tnegq   %rdi\n" ++
      "    1049:\t48 31 d0             \txorq   %rdx,%rax\n" ++
      "    104c:\t48 21 f8             \tandq   %rdi,%rax\n" ++
      "    104f:\t48 31 d0             \txorq   %rdx,%rax\n" ++
      "    1052:\tc3                   \tretq\n"
    expectClean := true
  },
  {
    name := "x86_64/clean_wipe_explicit"
    isa := .x86_64
    spec := {
      symbol := "bc_wipe_explicit",
      objShapes := [{ reg := "rdi" }],
      expectWipeBytes := 32
    }
    disasm :=
      "0000000000001060 <bc_wipe_explicit>:\n" ++
      "    1060:\t48 c7 07 00 00 00 00 \tmovq   $0x0,(%rdi)\n" ++
      "    1067:\t48 c7 47 08 00 00 00 00 \tmovq   $0x0,0x8(%rdi)\n" ++
      "    106f:\t48 c7 47 10 00 00 00 00 \tmovq   $0x0,0x10(%rdi)\n" ++
      "    1077:\t48 c7 47 18 00 00 00 00 \tmovq   $0x0,0x18(%rdi)\n" ++
      "    107f:\te9 00 10 00 00       \tjmp    2084 <free@plt>\n"
    expectClean := true
  },
  -- ==================== x86-64 NEGATIVE CONTROLS ====================
  {
    name := "x86_64/mut_secret_branch"
    isa := .x86_64
    spec := {
      symbol := "bc_mut_branch",
      objShapes := [
        { reg := "rdi" },
        { reg := "rsi" }
      ]
    }
    disasm :=
      "0000000000001100 <bc_mut_branch>:\n" ++
      "    1100:\t48 8b 07             \tmovq   (%rdi),%rax\n" ++
      "    1103:\t48 39 06             \tcmpq   %rax,(%rsi)\n" ++
      "    1106:\t75 06                \tjne    110e <bc_mut_branch+0xe>\n" ++
      "    1108:\tb8 01 00 00 00       \tmovl   $0x1,%eax\n" ++
      "    110d:\tc3                   \tretq\n" ++
      "    110e:\t31 c0                \txorl   %eax,%eax\n" ++
      "    1110:\tc3                   \tretq\n"
    expectClean := false
    expectedKinds := ["secret-branch"]
  },
  {
    name := "x86_64/mut_secret_table_addr"
    isa := .x86_64
    spec := { symbol := "bc_mut_table", secretRegs := ["rdi"] }
    disasm :=
      "0000000000001120 <bc_mut_table>:\n" ++
      "    1120:\t40 0f b6 c7          \tmovzbl %dil,%eax\n" ++
      "    1124:\t48 8d 0d 10 01 00 00 \tleaq   0x110(%rip),%rcx # 123b <bc_sbox>\n" ++
      "    112b:\t0f b6 04 08          \tmovzbl (%rax,%rcx),%eax\n" ++
      "    112f:\tc3                   \tretq\n"
    expectClean := false
    expectedKinds := ["secret-addr"]
  },
  {
    name := "x86_64/mut_non_doit_div"
    isa := .x86_64
    spec := { symbol := "bc_mut_div", secretRegs := ["rdi", "rsi"] }
    disasm :=
      "0000000000001140 <bc_mut_div>:\n" ++
      "    1140:\t48 89 f8             \tmovq   %rdi,%rax\n" ++
      "    1143:\t31 d2                \txorl   %edx,%edx\n" ++
      "    1145:\t48 83 ce 01          \torq    $0x1,%rsi\n" ++
      "    1149:\t48 f7 f6             \tdivq   %rsi\n" ++
      "    114c:\tc3                   \tretq\n"
    expectClean := false
    expectedKinds := ["non-doit"]
  },
  {
    name := "x86_64/mut_non_doit_lock"
    isa := .x86_64
    spec := { symbol := "bc_mut_lock", objShapes := [{ reg := "rdi" }] }
    disasm :=
      "0000000000001160 <bc_mut_lock>:\n" ++
      "    1160:\tf0 48 83 07 01       \tlock addq $0x1,(%rdi)\n" ++
      "    1165:\tc3                   \tretq\n"
    expectClean := false
    expectedKinds := ["non-doit"]
  },
  {
    name := "x86_64/mut_non_doit_simd"
    isa := .x86_64
    spec := { symbol := "bc_mut_simd", secretRegs := ["xmm0", "xmm1"] }
    disasm :=
      "0000000000001170 <bc_mut_simd>:\n" ++
      "    1170:\t66 0f ef c1          \tpxor   %xmm1,%xmm0\n" ++
      "    1174:\tc3                   \tretq\n"
    expectClean := false
    expectedKinds := ["non-doit"]
  },
  {
    name := "x86_64/mut_dse_wipe"
    isa := .x86_64
    spec := {
      symbol := "bc_mut_dse_wipe",
      objShapes := [{ reg := "rdi" }],
      expectWipeBytes := 32
    }
    disasm :=
      "0000000000001180 <bc_mut_dse_wipe>:\n" ++
      "    1180:\te9 00 10 00 00       \tjmp    2185 <free@plt>\n"
    expectClean := false
    expectedKinds := ["missing-wipe"]
  },
  {
    name := "x86_64/mut_unwiped_spill"
    isa := .x86_64
    spec := { symbol := "bc_mut_spill", secretRegs := ["rdi", "rsi"] }
    disasm :=
      "0000000000001190 <bc_mut_spill>:\n" ++
      "    1190:\t55                   \tpushq  %rbp\n" ++
      "    1191:\t48 89 e5             \tmovq   %rsp,%rbp\n" ++
      "    1194:\t48 83 ec 20          \tsubq   $0x20,%rsp\n" ++
      "    1198:\t48 89 7d f8          \tmovq   %rdi,-0x8(%rbp)\n" ++
      "    119c:\t48 89 75 f0          \tmovq   %rsi,-0x10(%rbp)\n" ++
      "    11a0:\te8 5b 00 00 00       \tcallq  1200 <bc_spill_sink>\n" ++
      "    11a5:\t48 8b 45 f8          \tmovq   -0x8(%rbp),%rax\n" ++
      "    11a9:\t48 33 45 f0          \txorq   -0x10(%rbp),%rax\n" ++
      "    11ad:\t48 83 c4 20          \taddq   $0x20,%rsp\n" ++
      "    11b1:\t5d                   \tpopq   %rbp\n" ++
      "    11b2:\tc3                   \tretq\n"
    expectClean := false
    expectedKinds := ["unwiped-stack-spill"]
  },
  {
    name := "x86_64/mut_assert_and_outlined"
    isa := .x86_64
    spec := { symbol := "bc_mut_assert", secretRegs := ["rdi"] }
    disasm :=
      "00000000000011c0 <bc_mut_assert>:\n" ++
      "    11c0:\te8 3b 01 00 00       \tcallq  1300 <__assert_fail@plt>\n" ++
      "    11c5:\te8 46 01 00 00       \tcallq  1310 <OUTLINED_FUNCTION_0>\n" ++
      "    11ca:\tc3                   \tretq\n"
    expectClean := false
    expectedKinds := ["assert-call", "outlined-call"]
  },
  -- ==================== ARM64 POSITIVE CONTROLS ====================
  {
    name := "arm64/clean_ct_eq"
    isa := .arm64
    spec := {
      symbol := "bc_ct_eq",
      objShapes := [
        { reg := "x0" },
        { reg := "x1" }
      ]
    }
    disasm :=
      "0000000100000460 <_bc_ct_eq>:\n" ++
      "100000460: f9400008    \tldr\tx8, [x0]\n" ++
      "100000464: a9402829    \tldp\tx9, x10, [x1]\n" ++
      "100000468: ca080128    \teor\tx8, x9, x8\n" ++
      "10000046c: f9400409    \tldr\tx9, [x0, #0x8]\n" ++
      "100000470: ca090149    \teor\tx9, x10, x9\n" ++
      "100000474: aa080128    \torr\tx8, x9, x8\n" ++
      "100000478: f100011f    \tcmp\tx8, #0x0\n" ++
      "10000047c: 1a9f07e8    \tcset\tw8, ne\n" ++
      "100000480: d2400100    \teor\tx0, x8, #0x1\n" ++
      "100000484: d65f03c0    \tret\n"
    expectClean := true
  },
  {
    name := "arm64/clean_ct_select"
    isa := .arm64
    spec := { symbol := "bc_ct_select", secretRegs := ["x0", "x1", "x2"] }
    disasm :=
      "00000001000004a4 <_bc_ct_select>:\n" ++
      "1000004a4: 93400008    \tsbfx\tx8, x0, #0, #1\n" ++
      "1000004a8: 8a010109    \tand\tx9, x8, x1\n" ++
      "1000004ac: 8a280048    \tbic\tx8, x2, x8\n" ++
      "1000004b0: aa080120    \torr\tx0, x9, x8\n" ++
      "1000004b4: d65f03c0    \tret\n"
    expectClean := true
  },
  {
    name := "arm64/clean_wipe_explicit"
    isa := .arm64
    spec := {
      symbol := "bc_wipe_explicit",
      objShapes := [{ reg := "x0" }],
      expectWipeBytes := 32
    }
    disasm :=
      "00000001000004b8 <_bc_wipe_explicit>:\n" ++
      "1000004b8: f900001f    \tstr\txzr, [x0]\n" ++
      "1000004bc: f900041f    \tstr\txzr, [x0, #0x8]\n" ++
      "1000004c0: f900081f    \tstr\txzr, [x0, #0x10]\n" ++
      "1000004c4: f9000c1f    \tstr\txzr, [x0, #0x18]\n" ++
      "1000004c8: 14000070    \tb\t0x100000688 <_free>\n"
    expectClean := true
  },
  -- ==================== ARM64 NEGATIVE CONTROLS ====================
  {
    name := "arm64/mut_secret_branch"
    isa := .arm64
    spec := {
      symbol := "bc_mut_branch",
      objShapes := [{ reg := "x0" }, { reg := "x1" }]
    }
    disasm :=
      "00000001000004cc <_bc_mut_branch>:\n" ++
      "1000004cc: f9400008    \tldr\tx8, [x0]\n" ++
      "1000004d0: f9400029    \tldr\tx9, [x1]\n" ++
      "1000004d4: eb09011f    \tcmp\tx8, x9\n" ++
      "1000004d8: 54000061    \tb.ne\t0x1000004e4 <_bc_mut_branch+0x18>\n" ++
      "1000004dc: d2800020    \tmov\tx0, #0x1\n" ++
      "1000004e0: d65f03c0    \tret\n" ++
      "1000004e4: d2800000    \tmov\tx0, #0x0 ; =0\n" ++
      "1000004e8: d65f03c0    \tret\n"
    expectClean := false
    expectedKinds := ["secret-branch"]
  },
  {
    name := "arm64/mut_secret_table_addr"
    isa := .arm64
    spec := { symbol := "bc_mut_table", secretRegs := ["x0"] }
    disasm :=
      "0000000100000518 <_bc_mut_table>:\n" ++
      "100000518: 92401c08    \tand\tx8, x0, #0xff\n" ++
      "10000051c: 90000009    \tadrp\tx9, 0x100000000\n" ++
      "100000520: 911a8129    \tadd\tx9, x9, #0x6a0\n" ++
      "100000524: 38686920    \tldrb\tw0, [x9, x8]\n" ++
      "100000528: d65f03c0    \tret\n"
    expectClean := false
    expectedKinds := ["secret-addr"]
  },
  {
    name := "arm64/mut_non_dit_udiv"
    isa := .arm64
    spec := { symbol := "bc_mut_div", secretRegs := ["x0", "x1"] }
    disasm :=
      "000000010000052c <_bc_mut_div>:\n" ++
      "10000052c: b2400028    \torr\tx8, x1, #0x1\n" ++
      "100000530: 9ac80800    \tudiv\tx0, x0, x8\n" ++
      "100000534: d65f03c0    \tret\n"
    expectClean := false
    expectedKinds := ["non-doit"]
  },
  {
    name := "arm64/mut_non_dit_atomic"
    isa := .arm64
    spec := { symbol := "bc_mut_atomic", objShapes := [{ reg := "x0" }] }
    disasm :=
      "0000000100000538 <_bc_mut_atomic>:\n" ++
      "100000538: c85f7c08    \tldxr\tx8, [x0]\n" ++
      "10000053c: d65f03c0    \tret\n"
    expectClean := false
    expectedKinds := ["non-doit"]
  },
  {
    name := "arm64/mut_non_dit_neon"
    isa := .arm64
    spec := { symbol := "bc_mut_neon", secretRegs := ["v0", "v1"] }
    disasm :=
      "0000000100000540 <_bc_mut_neon>:\n" ++
      "100000540: 6e211c00    \teor.16b\tv0, v0, v1\n" ++
      "100000544: d65f03c0    \tret\n"
    expectClean := false
    expectedKinds := ["non-doit"]
  },
  {
    name := "arm64/mut_dse_wipe"
    isa := .arm64
    spec := {
      symbol := "bc_mut_dse_wipe",
      objShapes := [{ reg := "x0" }],
      expectWipeBytes := 32
    }
    disasm :=
      "0000000100000548 <_bc_mut_dse_wipe>:\n" ++
      "100000548: 14000054    \tb\t0x100000698 <_free>\n"
    expectClean := false
    expectedKinds := ["missing-wipe"]
  },
  {
    name := "arm64/mut_unwiped_spill"
    isa := .arm64
    spec := { symbol := "bc_mut_spill", secretRegs := ["x0", "x1", "x2", "x3"] }
    disasm :=
      "0000000100000550 <_bc_mut_spill>:\n" ++
      "100000550: d100c3ff    \tsub\tsp, sp, #0x30\n" ++
      "100000554: a9027bfd    \tstp\tx29, x30, [sp, #0x20]\n" ++
      "100000558: 910083fd    \tadd\tx29, sp, #0x20\n" ++
      "10000055c: f81f83a0    \tstur\tx0, [x29, #-0x8]\n" ++
      "100000560: f9000be1    \tstr\tx1, [sp, #0x10]\n" ++
      "100000564: 97fffff7    \tbl\t0x10000053c <_bc_spill_sink>\n" ++
      "100000568: f85f83a8    \tldur\tx8, [x29, #-0x8]\n" ++
      "10000056c: a9427bfd    \tldp\tx29, x30, [sp, #0x20]\n" ++
      "100000570: 9100c3ff    \tadd\tsp, sp, #0x30\n" ++
      "100000574: d65f03c0    \tret\n"
    expectClean := false
    expectedKinds := ["unwiped-stack-spill"]
  },
  {
    name := "arm64/mut_assert_and_outlined"
    isa := .arm64
    spec := { symbol := "bc_mut_assert", secretRegs := ["x0"] }
    disasm :=
      "0000000100000580 <_bc_mut_assert>:\n" ++
      "100000580: 97ffff00    \tbl\t0x100000180 <___assert_rtn>\n" ++
      "100000584: 97ffff01    \tbl\t0x100000188 <_OUTLINED_FUNCTION_0>\n" ++
      "100000588: d65f03c0    \tret\n"
    expectClean := false
    expectedKinds := ["assert-call", "outlined-call"]
  },
  -- ==================== FAIL-CLOSED REGRESSIONS (issue #1) ====================
  -- B: a 1-byte public store must not clear an 8-byte secret stack slot.
  {
    name := "x86_64/fc_narrow_store"
    isa := .x86_64
    spec := { symbol := "fc_narrow_store", objShapes := [{ reg := "rdi" }] }
    disasm :=
      "0000000000002000 <fc_narrow_store>:\n" ++
      "    2000:\t48 83 ec 18          \tsub    $0x18,%rsp\n" ++
      "    2004:\t48 8b 07             \tmov    (%rdi),%rax\n" ++
      "    2007:\t48 89 44 24 08       \tmov    %rax,0x8(%rsp)\n" ++
      "    200c:\tc6 44 24 08 00       \tmovb   $0x0,0x8(%rsp)\n" ++
      "    2011:\t48 8b 44 24 08       \tmov    0x8(%rsp),%rax\n" ++
      "    2016:\t48 c7 44 24 08 00 00 \tmovq   $0x0,0x8(%rsp)\n" ++
      "    201d:\t00 00 \n" ++
      "    201f:\t48 83 c4 18          \tadd    $0x18,%rsp\n" ++
      "    2023:\t48 85 c0             \ttest   %rax,%rax\n" ++
      "    2026:\t74 06                \tje     202e <fc_narrow_store+0x2e>\n" ++
      "    2028:\tb8 01 00 00 00       \tmov    $0x1,%eax\n" ++
      "    202d:\tc3                   \tret\n" ++
      "    202e:\tb8 02 00 00 00       \tmov    $0x2,%eax\n" ++
      "    2033:\tc3                   \tret\n"
    expectClean := false
    expectedKinds := ["secret-branch"]
  },
  -- B: a load that overlaps a secret slot at a different offset is secret.
  {
    name := "x86_64/fc_overlap_load"
    isa := .x86_64
    spec := { symbol := "fc_overlap_load", objShapes := [{ reg := "rdi" }] }
    disasm :=
      "0000000000002040 <fc_overlap_load>:\n" ++
      "    2040:\t48 83 ec 18          \tsub    $0x18,%rsp\n" ++
      "    2044:\t48 8b 07             \tmov    (%rdi),%rax\n" ++
      "    2047:\t48 89 44 24 08       \tmov    %rax,0x8(%rsp)\n" ++
      "    204c:\t8b 44 24 0c          \tmov    0xc(%rsp),%eax\n" ++
      "    2050:\t48 c7 44 24 08 00 00 \tmovq   $0x0,0x8(%rsp)\n" ++
      "    2057:\t00 00 \n" ++
      "    2059:\t48 83 c4 18          \tadd    $0x18,%rsp\n" ++
      "    205d:\t85 c0                \ttest   %eax,%eax\n" ++
      "    205f:\t74 01                \tje     2062 <fc_overlap_load+0x22>\n" ++
      "    2061:\tc3                   \tret\n" ++
      "    2062:\tc3                   \tret\n"
    expectClean := false
    expectedKinds := ["secret-branch"]
  },
  -- B (registers): an 8-bit write must not clear the rest of a secret register.
  {
    name := "x86_64/fc_narrow_reg_write"
    isa := .x86_64
    spec := { symbol := "fc_narrow_reg_write", objShapes := [{ reg := "rdi" }] }
    disasm :=
      "0000000000002070 <fc_narrow_reg_write>:\n" ++
      "    2070:\t48 8b 07             \tmov    (%rdi),%rax\n" ++
      "    2073:\tb0 00                \tmov    $0x0,%al\n" ++
      "    2075:\t48 85 c0             \ttest   %rax,%rax\n" ++
      "    2078:\t74 01                \tje     207b <fc_narrow_reg_write+0xb>\n" ++
      "    207a:\tc3                   \tret\n" ++
      "    207b:\tc3                   \tret\n"
    expectClean := false
    expectedKinds := ["secret-branch"]
  },
  -- C: the result of an unknown callee is secret.
  {
    name := "x86_64/fc_call_result"
    isa := .x86_64
    spec := { symbol := "fc_call_result", objShapes := [{ reg := "rdi" }] }
    disasm :=
      "0000000000002080 <fc_call_result>:\n" ++
      "    2080:\t48 83 ec 08          \tsub    $0x8,%rsp\n" ++
      "    2084:\te8 77 0f 00 00       \tcall   3000 <fc_ext>\n" ++
      "    2089:\t48 83 c4 08          \tadd    $0x8,%rsp\n" ++
      "    208d:\t48 85 c0             \ttest   %rax,%rax\n" ++
      "    2090:\t74 01                \tje     2093 <fc_call_result+0x13>\n" ++
      "    2092:\tc3                   \tret\n" ++
      "    2093:\tc3                   \tret\n"
    expectClean := false
    expectedKinds := ["secret-branch"]
  },
  -- C: an unknown callee may fill a stack slot whose address it was given.
  {
    name := "x86_64/fc_call_out_param"
    isa := .x86_64
    spec := { symbol := "fc_call_out_param", objShapes := [{ reg := "rdi" }] }
    disasm :=
      "00000000000020a0 <fc_call_out_param>:\n" ++
      "    20a0:\t48 83 ec 18          \tsub    $0x18,%rsp\n" ++
      "    20a4:\t48 8d 74 24 08       \tlea    0x8(%rsp),%rsi\n" ++
      "    20a9:\te8 52 0f 00 00       \tcall   3000 <fc_ext>\n" ++
      "    20ae:\t48 8b 4c 24 08       \tmov    0x8(%rsp),%rcx\n" ++
      "    20b3:\t48 83 c4 18          \tadd    $0x18,%rsp\n" ++
      "    20b7:\t48 85 c9             \ttest   %rcx,%rcx\n" ++
      "    20ba:\t74 01                \tje     20bd <fc_call_out_param+0x1d>\n" ++
      "    20bc:\tc3                   \tret\n" ++
      "    20bd:\tc3                   \tret\n"
    expectClean := false
    expectedKinds := ["secret-branch"]
  },
  -- C: allowlisted allocators return a public pointer (NULL check is fine).
  {
    name := "x86_64/fc_alloc_result_public"
    isa := .x86_64
    spec := { symbol := "fc_alloc_result_public", pubRegs := ["rdi"] }
    disasm :=
      "00000000000020c0 <fc_alloc_result_public>:\n" ++
      "    20c0:\t48 83 ec 08          \tsub    $0x8,%rsp\n" ++
      "    20c4:\te8 67 ef ff ff       \tcall   1030 <malloc@plt>\n" ++
      "    20c9:\t48 83 c4 08          \tadd    $0x8,%rsp\n" ++
      "    20cd:\t48 85 c0             \ttest   %rax,%rax\n" ++
      "    20d0:\t74 01                \tje     20d3 <fc_alloc_result_public+0x13>\n" ++
      "    20d2:\tc3                   \tret\n" ++
      "    20d3:\tc3                   \tret\n"
    expectClean := true
  },
  -- D: pointer + public register still points into the secret object.
  {
    name := "x86_64/fc_ptr_add_reg"
    isa := .x86_64
    spec := { symbol := "fc_ptr_add_reg", pubRegs := ["rsi"], objShapes := [{ reg := "rdi" }] }
    disasm :=
      "00000000000020e0 <fc_ptr_add_reg>:\n" ++
      "    20e0:\t48 89 f8             \tmov    %rdi,%rax\n" ++
      "    20e3:\t48 01 f0             \tadd    %rsi,%rax\n" ++
      "    20e6:\t48 8b 00             \tmov    (%rax),%rax\n" ++
      "    20e9:\t48 85 c0             \ttest   %rax,%rax\n" ++
      "    20ec:\t74 01                \tje     20ef <fc_ptr_add_reg+0xf>\n" ++
      "    20ee:\tc3                   \tret\n" ++
      "    20ef:\tc3                   \tret\n"
    expectClean := false
    expectedKinds := ["secret-branch"]
  },
  -- D: lea with an index.
  {
    name := "x86_64/fc_lea_index"
    isa := .x86_64
    spec := { symbol := "fc_lea_index", pubRegs := ["rsi"], objShapes := [{ reg := "rdi" }] }
    disasm :=
      "0000000000002100 <fc_lea_index>:\n" ++
      "    2100:\t48 8d 04 f7          \tlea    (%rdi,%rsi,8),%rax\n" ++
      "    2104:\t48 8b 00             \tmov    (%rax),%rax\n" ++
      "    2107:\t48 85 c0             \ttest   %rax,%rax\n" ++
      "    210a:\t74 01                \tje     210d <fc_lea_index+0xd>\n" ++
      "    210c:\tc3                   \tret\n" ++
      "    210d:\tc3                   \tret\n"
    expectClean := false
    expectedKinds := ["secret-branch"]
  },
  -- D: two paths reach a load with the same pointer at different offsets.
  {
    name := "x86_64/fc_ptr_join"
    isa := .x86_64
    spec := { symbol := "fc_ptr_join", pubRegs := ["rsi"], objShapes := [{ reg := "rdi" }] }
    disasm :=
      "0000000000002120 <fc_ptr_join>:\n" ++
      "    2120:\t48 89 f8             \tmov    %rdi,%rax\n" ++
      "    2123:\teb 0b                \tjmp    2130 <fc_ptr_join+0x10>\n" ++
      "    2125:\t48 8b 10             \tmov    (%rax),%rdx\n" ++
      "    2128:\t48 85 d2             \ttest   %rdx,%rdx\n" ++
      "    212b:\t74 01                \tje     212e <fc_ptr_join+0xe>\n" ++
      "    212d:\tc3                   \tret\n" ++
      "    212e:\tc3                   \tret\n" ++
      "    212f:\t90                   \tnop\n" ++
      "    2130:\t48 85 f6             \ttest   %rsi,%rsi\n" ++
      "    2133:\t74 f0                \tje     2125 <fc_ptr_join+0x5>\n" ++
      "    2135:\t48 83 c0 08          \tadd    $0x8,%rax\n" ++
      "    2139:\teb ea                \tjmp    2125 <fc_ptr_join+0x5>\n"
    expectClean := false
    expectedKinds := ["secret-branch"]
  },
  -- D: zero stores through a pointer at an unknown offset do not count as a wipe.
  {
    name := "x86_64/fc_wipe_unknown_offset"
    isa := .x86_64
    spec := {
      symbol := "fc_wipe_unknown_offset", pubRegs := ["rsi"],
      objShapes := [{ reg := "rdi" }], expectWipeBytes := 32
    }
    disasm :=
      "0000000000002140 <fc_wipe_unknown_offset>:\n" ++
      "    2140:\t48 8d 04 f7          \tlea    (%rdi,%rsi,8),%rax\n" ++
      "    2144:\t48 c7 00 00 00 00 00 \tmovq   $0x0,(%rax)\n" ++
      "    214b:\t48 c7 40 08 00 00 00 \tmovq   $0x0,0x8(%rax)\n" ++
      "    2152:\t00 \n" ++
      "    2153:\t48 c7 40 10 00 00 00 \tmovq   $0x0,0x10(%rax)\n" ++
      "    215a:\t00 \n" ++
      "    215b:\t48 c7 40 18 00 00 00 \tmovq   $0x0,0x18(%rax)\n" ++
      "    2162:\t00 \n" ++
      "    2163:\te9 c8 ee ff ff       \tjmp    1030 <free@plt>\n"
    expectClean := false
    expectedKinds := ["missing-wipe"]
  },
  -- E: a load through a pointer the manifest does not describe is secret.
  {
    name := "x86_64/fc_untracked_load"
    isa := .x86_64
    spec := { symbol := "fc_untracked_load", pubRegs := ["rsi"], objShapes := [{ reg := "rdi" }] }
    disasm :=
      "0000000000002170 <fc_untracked_load>:\n" ++
      "    2170:\t48 8b 0e             \tmov    (%rsi),%rcx\n" ++
      "    2173:\t48 85 c9             \ttest   %rcx,%rcx\n" ++
      "    2176:\t74 01                \tje     2179 <fc_untracked_load+0x9>\n" ++
      "    2178:\tc3                   \tret\n" ++
      "    2179:\tc3                   \tret\n"
    expectClean := false
    expectedKinds := ["secret-branch"]
  },
  -- E: a secret stored through an untracked pointer is reported even without a reload.
  {
    name := "x86_64/fc_untracked_store"
    isa := .x86_64
    spec := { symbol := "fc_untracked_store", pubRegs := ["rsi"], objShapes := [{ reg := "rdi" }] }
    disasm :=
      "0000000000002180 <fc_untracked_store>:\n" ++
      "    2180:\t48 8b 07             \tmov    (%rdi),%rax\n" ++
      "    2183:\t48 89 06             \tmov    %rax,(%rsi)\n" ++
      "    2186:\t31 c0                \txor    %eax,%eax\n" ++
      "    2188:\tc3                   \tret\n"
    expectClean := false
    expectedKinds := ["untracked-secret-store"]
  },
  -- E: rip-relative global data stays public.
  {
    name := "x86_64/fc_global_load_public"
    isa := .x86_64
    spec := { symbol := "fc_global_load_public", objShapes := [{ reg := "rdi" }] }
    disasm :=
      "0000000000002190 <fc_global_load_public>:\n" ++
      "    2190:\t48 8b 05 69 1e 00 00 \tmov    0x1e69(%rip),%rax        # 4000 <fc_flag>\n" ++
      "    2197:\t48 85 c0             \ttest   %rax,%rax\n" ++
      "    219a:\t74 01                \tje     219d <fc_global_load_public+0xd>\n" ++
      "    219c:\tc3                   \tret\n" ++
      "    219d:\tc3                   \tret\n"
    expectClean := true
  },
  -- Fail closed: a line inside the symbol that is not an instruction.
  {
    name := "x86_64/fc_unparsed_line"
    isa := .x86_64
    spec := { symbol := "fc_unparsed_line", secretRegs := ["rdi"] }
    disasm :=
      "00000000000021a0 <fc_unparsed_line>:\n" ++
      "    21a0:\t48 89 f8             \tmov    %rdi,%rax\n" ++
      "\t(disassembler gave up here)\n" ++
      "    21a6:\tc3                   \tret\n"
    expectClean := false
    expectedKinds := ["unparsed-line"]
  },
  -- Fail closed: an instruction the transfer function has no model for.
  {
    name := "x86_64/fc_unmodelled_insn"
    isa := .x86_64
    spec := { symbol := "fc_unmodelled_insn", secretRegs := ["rdi"] }
    disasm :=
      "00000000000021b0 <fc_unmodelled_insn>:\n" ++
      "    21b0:\t0f 31                \trdtsc\n" ++
      "    21b2:\tc3                   \tret\n"
    expectClean := false
    expectedKinds := ["unmodelled-instruction"]
  },
  -- Fail closed: indirect jump through a secret register.
  {
    name := "x86_64/fc_secret_indirect_jmp"
    isa := .x86_64
    spec := { symbol := "fc_secret_indirect_jmp", objShapes := [{ reg := "rdi" }] }
    disasm :=
      "00000000000021c0 <fc_secret_indirect_jmp>:\n" ++
      "    21c0:\t48 8b 07             \tmov    (%rdi),%rax\n" ++
      "    21c3:\tff e0                \tjmp    *%rax\n"
    expectClean := false
    expectedKinds := ["secret-indirect-branch"]
  },
  -- Fail closed: sbb reads the (secret) carry flag.
  {
    name := "x86_64/fc_sbb_secret_carry"
    isa := .x86_64
    spec := { symbol := "fc_sbb_secret_carry", pubRegs := ["rsi"], objShapes := [{ reg := "rdi" }] }
    disasm :=
      "00000000000021d0 <fc_sbb_secret_carry>:\n" ++
      "    21d0:\t48 3b 37             \tcmp    (%rdi),%rsi\n" ++
      "    21d3:\t19 c0                \tsbb    %eax,%eax\n" ++
      "    21d5:\t85 c0                \ttest   %eax,%eax\n" ++
      "    21d7:\t74 01                \tje     21da <fc_sbb_secret_carry+0xa>\n" ++
      "    21d9:\tc3                   \tret\n" ++
      "    21da:\tc3                   \tret\n"
    expectClean := false
    expectedKinds := ["secret-branch"]
  },
  -- ARM64 equivalents of C, D, E.
  {
    name := "arm64/fc_call_result"
    isa := .arm64
    spec := { symbol := "fc_call_result", objShapes := [{ reg := "x0" }] }
    disasm :=
      "0000000100002000 <_fc_call_result>:\n" ++
      "100002000: a9bf7bfd    \tstp\tx29, x30, [sp, #-0x10]!\n" ++
      "100002004: 94000400    \tbl\t0x100003004 <_fc_ext>\n" ++
      "100002008: a8c17bfd    \tldp\tx29, x30, [sp], #0x10\n" ++
      "10000200c: b4000040    \tcbz\tx0, 0x100002014 <_fc_call_result+0x14>\n" ++
      "100002010: d65f03c0    \tret\n" ++
      "100002014: d65f03c0    \tret\n"
    expectClean := false
    expectedKinds := ["secret-branch"]
  },
  {
    name := "arm64/fc_ptr_add_reg"
    isa := .arm64
    spec := { symbol := "fc_ptr_add_reg", pubRegs := ["x1"], objShapes := [{ reg := "x0" }] }
    disasm :=
      "0000000100002020 <_fc_ptr_add_reg>:\n" ++
      "100002020: 8b010008    \tadd\tx8, x0, x1\n" ++
      "100002024: f9400109    \tldr\tx9, [x8]\n" ++
      "100002028: b4000049    \tcbz\tx9, 0x100002030 <_fc_ptr_add_reg+0x10>\n" ++
      "10000202c: d65f03c0    \tret\n" ++
      "100002030: d65f03c0    \tret\n"
    expectClean := false
    expectedKinds := ["secret-branch"]
  },
  {
    name := "arm64/fc_untracked_load"
    isa := .arm64
    spec := { symbol := "fc_untracked_load", pubRegs := ["x1"], objShapes := [{ reg := "x0" }] }
    disasm :=
      "0000000100002040 <_fc_untracked_load>:\n" ++
      "100002040: f9400029    \tldr\tx9, [x1]\n" ++
      "100002044: b4000049    \tcbz\tx9, 0x10000204c <_fc_untracked_load+0xc>\n" ++
      "100002048: d65f03c0    \tret\n" ++
      "10000204c: d65f03c0    \tret\n"
    expectClean := false
    expectedKinds := ["secret-branch"]
  },
  -- ==================== ARM64 MACH-O STUB RESOLUTION (issue #4) ====================
  -- Non-tail `bl` to `_free` mis-labelled `<_malloc+0x...>` by objdump, resolved via stub table.
  {
    name := "arm64/macho_nontail_bl_free"
    isa := .arm64
    spec := {
      symbol := "bc_wipe_nontail_free",
      objShapes := [{ reg := "x0" }],
      expectWipeBytes := 32
    }
    disasm :=
      "0000000100000410 <_bc_wipe_nontail_free>:\n" ++
      "100000410: a9bf7bfd    \tstp\tx29, x30, [sp, #-0x10]!\n" ++
      "100000414: 910003fd    \tmov\tx29, sp\n" ++
      "100000418: f900001f    \tstr\txzr, [x0]\n" ++
      "10000041c: f900041f    \tstr\txzr, [x0, #0x8]\n" ++
      "100000420: f900081f    \tstr\txzr, [x0, #0x10]\n" ++
      "100000424: f9000c1f    \tstr\txzr, [x0, #0x18]\n" ++
      "100000428: 94000030    \tbl\t0x1000004e8 <_malloc+0x1000004e8>\n" ++
      "10000042c: 52800020    \tmov\tw0, #0x1\n" ++
      "100000430: a8c17bfd    \tldp\tx29, x30, [sp], #0x10\n" ++
      "100000434: d65f03c0    \tret\n"
    stubs := {
      entries := [(0x1000004dc, "_abort"), (0x1000004e8, "_free"), (0x1000004f4, "_malloc")]
      ranges  := [(0x1000004dc, 0x100000500)]
    }
    expectClean := true
  },
  -- Non-tail `bl` to `_free` BEFORE wipe (use-after-free): must catch `missing-wipe` at `bl`.
  {
    name := "arm64/macho_uaf_wipe_after_free"
    isa := .arm64
    spec := {
      symbol := "bc_uaf_wipe_after_free",
      objShapes := [{ reg := "x0" }],
      expectWipeBytes := 32
    }
    disasm :=
      "0000000100000438 <_bc_uaf_wipe_after_free>:\n" ++
      "100000438: a9be4ff4    \tstp\tx20, x19, [sp, #-0x20]!\n" ++
      "10000043c: a9017bfd    \tstp\tx29, x30, [sp, #0x10]\n" ++
      "100000440: 910043fd    \tadd\tx29, sp, #0x10\n" ++
      "100000444: aa0003f3    \tmov\tx19, x0\n" ++
      "100000448: 94000028    \tbl\t0x1000004e8 <_malloc+0x1000004e8>\n" ++
      "10000044c: f900027f    \tstr\txzr, [x19]\n" ++
      "100000450: f900067f    \tstr\txzr, [x19, #0x8]\n" ++
      "100000454: f9000a7f    \tstr\txzr, [x19, #0x10]\n" ++
      "100000458: f9000e7f    \tstr\txzr, [x19, #0x18]\n" ++
      "10000045c: 52800020    \tmov\tw0, #0x1\n" ++
      "100000460: a9417bfd    \tldp\tx29, x30, [sp, #0x10]\n" ++
      "100000464: a8c24ff4    \tldp\tx20, x19, [sp], #0x20\n" ++
      "100000468: d65f03c0    \tret\n"
    stubs := {
      entries := [(0x1000004dc, "_abort"), (0x1000004e8, "_free"), (0x1000004f4, "_malloc")]
      ranges  := [(0x1000004dc, 0x100000500)]
    }
    expectClean := false
    expectedKinds := ["missing-wipe"]
  },
  -- Non-tail `bl` to `_malloc` mis-labelled `<_malloc+0x...>` resolves to `_malloc` (public return).
  {
    name := "arm64/macho_nontail_bl_malloc"
    isa := .arm64
    spec := { symbol := "bc_alloc_null_check", pubRegs := ["x0"] }
    disasm :=
      "0000000100000470 <_bc_alloc_null_check>:\n" ++
      "100000470: a9bf7bfd    \tstp\tx29, x30, [sp, #-0x10]!\n" ++
      "100000474: 910003fd    \tmov\tx29, sp\n" ++
      "100000478: 9400001f    \tbl\t0x1000004f4 <_malloc+0x1000004f4>\n" ++
      "10000047c: b4000040    \tcbz\tx0, 0x100000484 <_bc_alloc_null_check+0x14>\n" ++
      "100000480: 9400001a    \tbl\t0x1000004e8 <_malloc+0x1000004e8>\n" ++
      "100000484: a8c17bfd    \tldp\tx29, x30, [sp], #0x10\n" ++
      "100000488: d65f03c0    \tret\n"
    stubs := {
      entries := [(0x1000004dc, "_abort"), (0x1000004e8, "_free"), (0x1000004f4, "_malloc")]
      ranges  := [(0x1000004dc, 0x100000500)]
    }
    expectClean := true
  },
  -- Non-tail `bl` to `_abort` mis-labelled `<_malloc+0x...>` resolves to `_abort` (`assert-call`).
  {
    name := "arm64/macho_nontail_bl_abort"
    isa := .arm64
    spec := { symbol := "bc_call_abort_stub", pubRegs := ["x0"] }
    disasm :=
      "0000000100000490 <_bc_call_abort_stub>:\n" ++
      "100000490: a9bf7bfd    \tstp\tx29, x30, [sp, #-0x10]!\n" ++
      "100000494: 910003fd    \tmov\tx29, sp\n" ++
      "100000498: 94000011    \tbl\t0x1000004dc <_malloc+0x1000004dc>\n"
    stubs := {
      entries := [(0x1000004dc, "_abort"), (0x1000004e8, "_free"), (0x1000004f4, "_malloc")]
      ranges  := [(0x1000004dc, 0x100000500)]
    }
    expectClean := false
    expectedKinds := ["assert-call"]
  },
  -- Unlabelled bare-address `bl 0x1000004e8` resolves via stub table.
  {
    name := "arm64/macho_bare_addr_stub"
    isa := .arm64
    spec := {
      symbol := "bc_wipe_bare_stub",
      objShapes := [{ reg := "x0" }],
      expectWipeBytes := 32
    }
    disasm :=
      "00000001000004a0 <_bc_wipe_bare_stub>:\n" ++
      "1000004a0: a9bf7bfd    \tstp\tx29, x30, [sp, #-0x10]!\n" ++
      "1000004a4: f900001f    \tstr\txzr, [x0]\n" ++
      "1000004a8: f900041f    \tstr\txzr, [x0, #0x8]\n" ++
      "1000004ac: f900081f    \tstr\txzr, [x0, #0x10]\n" ++
      "1000004b0: f9000c1f    \tstr\txzr, [x0, #0x18]\n" ++
      "1000004b4: 9400000d    \tbl\t0x1000004e8\n" ++
      "1000004b8: a8c17bfd    \tldp\tx29, x30, [sp], #0x10\n" ++
      "1000004bc: d65f03c0    \tret\n"
    stubs := {
      entries := [(0x1000004e8, "_free")]
      ranges  := [(0x1000004dc, 0x100000500)]
    }
    expectClean := true
  },
  -- Fail closed: an unresolved stub address inside `__stubs` must NOT keep objdump's `<_malloc>` label.
  {
    name := "arm64/macho_unresolved_stub_fc"
    isa := .arm64
    spec := { symbol := "bc_unresolved_stub", pubRegs := ["x0"] }
    disasm :=
      "00000001000004c0 <_bc_unresolved_stub>:\n" ++
      "1000004c0: a9bf7bfd    \tstp\tx29, x30, [sp, #-0x10]!\n" ++
      "1000004c4: 94000009    \tbl\t0x1000004f4 <_malloc>\n" ++
      "1000004c8: b4000040    \tcbz\tx0, 0x1000004d0 <_bc_unresolved_stub+0x10>\n" ++
      "1000004cc: a8c17bfd    \tldp\tx29, x30, [sp], #0x10\n" ++
      "1000004d0: d65f03c0    \tret\n"
    stubs := {
      entries := []
      ranges  := [(0x1000004dc, 0x100000500)]
    }
    expectClean := false
    expectedKinds := ["secret-branch"]
  },
  -- ==================== DOIT/DIT VENDOR ALIGNMENT & SHIFT COUNTS (issue #5) ====================
  -- x86-64: public shift counts (%cl, immediate, shlx/shrx, shld) on secret values are CLEAN.
  {
    name := "x86_64/clean_public_shifts"
    isa := .x86_64
    spec := { symbol := "bc_clean_pub_shifts", secretRegs := ["rdi"], pubRegs := ["rsi", "rdx"] }
    disasm :=
      "0000000000003000 <bc_clean_pub_shifts>:\n" ++
      "    3000:\t89 f1                \tmovl   %esi,%ecx\n" ++
      "    3002:\t48 d3 e7             \tshlq   %cl,%rdi\n" ++
      "    3005:\t48 d3 ef             \tshrq   %cl,%rdi\n" ++
      "    3008:\t48 d3 ff             \tsarq   %cl,%rdi\n" ++
      "    300b:\t48 d3 c7             \trolq   %cl,%rdi\n" ++
      "    300e:\t48 d3 cf             \trorq   %cl,%rdi\n" ++
      "    3011:\t48 0f a5 d7          \tshldq  %cl,%rdx,%rdi\n" ++
      "    3015:\t48 c1 e7 07          \tshlq   $0x7,%rdi\n" ++
      "    3019:\t48 d1 ef             \tshrq   %rdi\n" ++
      "    301c:\tc4 e2 c9 f7 c7       \tshlxq  %rsi,%rdi,%rax\n" ++
      "    3021:\tc4 e2 cb f7 c0       \tshrxq  %rsi,%rax,%rax\n" ++
      "    3026:\tc3                   \tretq\n"
    expectClean := true
  },
  -- x86-64: newly added Intel DOIT CMOV{O,NO,P,NP} + CQO + audited structural ops are CLEAN.
  {
    name := "x86_64/clean_doit_cmov_cqo_struct"
    isa := .x86_64
    spec := { symbol := "bc_clean_doit_cmov", secretRegs := ["rdi", "rsi"] }
    disasm :=
      "0000000000003030 <bc_clean_doit_cmov>:\n" ++
      "    3030:\tf3 0f 1e fa          \tendbr64\n" ++
      "    3034:\t48 89 f8             \tmovq   %rdi,%rax\n" ++
      "    3037:\t48 99                \tcqto\n" ++
      "    3039:\t48 01 f0             \taddq   %rsi,%rax\n" ++
      "    303c:\t48 0f 40 c6          \tcmovoq %rsi,%rax\n" ++
      "    3040:\t48 0f 41 c7          \tcmovnoq %rdi,%rax\n" ++
      "    3044:\t48 0f 4a c2          \tcmovpq %rdx,%rax\n" ++
      "    3048:\t48 0f 4b c6          \tcmovnpq %rsi,%rax\n" ++
      "    304c:\t66 0f 1f 44 00 00    \tnopw   0x0(%rax,%rax,1)\n" ++
      "    3052:\t0f ae e8             \tlfence\n" ++
      "    3055:\tf8                   \tclc\n" ++
      "    3056:\tc3                   \tretq\n"
    expectClean := true
  },
  -- x86-64: secret shift count in %cl (`shl`/`shr`/`sar`/`sal`/`rol`/`ror`) MUST FAIL.
  {
    name := "x86_64/mut_secret_shift_cl"
    isa := .x86_64
    spec := { symbol := "bc_mut_shift_cl", secretRegs := ["rdi", "rsi"] }
    disasm :=
      "0000000000003060 <bc_mut_shift_cl>:\n" ++
      "    3060:\t48 89 f1             \tmovq   %rsi,%rcx\n" ++
      "    3063:\t48 d3 e7             \tshlq   %cl,%rdi\n" ++
      "    3066:\t48 89 f8             \tmovq   %rdi,%rax\n" ++
      "    3069:\tc3                   \tretq\n"
    expectClean := false
    expectedKinds := ["secret-shift-count"]
  },
  -- x86-64: secret shift count on a PUBLIC value MUST STILL FAIL.
  {
    name := "x86_64/mut_secret_shift_pub_val"
    isa := .x86_64
    spec := { symbol := "bc_mut_shift_pub_val", secretRegs := ["rsi"], pubRegs := ["rdi"] }
    disasm :=
      "0000000000003070 <bc_mut_shift_pub_val>:\n" ++
      "    3070:\t48 89 f1             \tmovq   %rsi,%rcx\n" ++
      "    3073:\t48 d3 ef             \tshrq   %cl,%rdi\n" ++
      "    3076:\t48 89 f8             \tmovq   %rdi,%rax\n" ++
      "    3079:\tc3                   \tretq\n"
    expectClean := false
    expectedKinds := ["secret-shift-count"]
  },
  -- x86-64: secret rotate count (`rolq %cl`) and 2-op implicit-%cl `shldq` MUST FAIL.
  {
    name := "x86_64/mut_secret_rol_and_shld"
    isa := .x86_64
    spec := { symbol := "bc_mut_rol_shld", secretRegs := ["rdi", "rsi"], pubRegs := ["rdx"] }
    disasm :=
      "0000000000003080 <bc_mut_rol_shld>:\n" ++
      "    3080:\t48 89 f1             \tmovq   %rsi,%rcx\n" ++
      "    3083:\t48 d3 c7             \trolq   %cl,%rdi\n" ++
      "    3086:\t48 0f a5 d7          \tshldq  %rdx,%rdi\n" ++
      "    308a:\t48 89 f8             \tmovq   %rdi,%rax\n" ++
      "    308d:\tc3                   \tretq\n"
    expectClean := false
    expectedKinds := ["secret-shift-count"]
  },
  -- x86-64: BMI2 `shlxq`/`shrxq` with secret count register MUST FAIL.
  {
    name := "x86_64/mut_secret_shlx_shrx"
    isa := .x86_64
    spec := { symbol := "bc_mut_shlx_cnt", secretRegs := ["rsi"], pubRegs := ["rdi"] }
    disasm :=
      "0000000000003090 <bc_mut_shlx_cnt>:\n" ++
      "    3090:\tc4 e2 c9 f7 c7       \tshlxq  %rsi,%rdi,%rax\n" ++
      "    3095:\tc4 e2 cb f7 c0       \tshrxq  %rsi,%rax,%rax\n" ++
      "    309a:\tc3                   \tretq\n"
    expectClean := false
    expectedKinds := ["secret-shift-count"]
  },
  -- x86-64: removed non-DOIT scalar ops (`sarx`, `bextr`, `blsi`, `cdqe`) on secrets MUST FAIL `non-doit`.
  {
    name := "x86_64/mut_removed_non_doit_sarx"
    isa := .x86_64
    spec := { symbol := "bc_mut_sarx", secretRegs := ["rdi"], pubRegs := ["rsi"] }
    disasm :=
      "00000000000030a0 <bc_mut_sarx>:\n" ++
      "    30a0:\tc4 e2 ca f7 c7       \tsarxq  %rsi,%rdi,%rax\n" ++
      "    30a5:\tc3                   \tretq\n"
    expectClean := false
    expectedKinds := ["non-doit"]
  },
  {
    name := "x86_64/mut_removed_non_doit_bextr"
    isa := .x86_64
    spec := { symbol := "bc_mut_bextr", secretRegs := ["rdi"], pubRegs := ["rsi"] }
    disasm :=
      "00000000000030b0 <bc_mut_bextr>:\n" ++
      "    30b0:\tc4 e2 c8 f7 c7       \tbextrq %rsi,%rdi,%rax\n" ++
      "    30b5:\tc3                   \tretq\n"
    expectClean := false
    expectedKinds := ["non-doit"]
  },
  {
    name := "x86_64/mut_removed_non_doit_cdqe"
    isa := .x86_64
    spec := { symbol := "bc_mut_cdqe", secretRegs := ["rdi"] }
    disasm :=
      "00000000000030c0 <bc_mut_cdqe>:\n" ++
      "    30c0:\t48 89 f8             \tmovq   %rdi,%rax\n" ++
      "    30c3:\t48 98                \tcltq\n" ++
      "    30c5:\tc3                   \tretq\n"
    expectClean := false
    expectedKinds := ["non-doit"]
  },
  -- ARM64: public shift counts (immediate + register `lsl`/`lsrv`/`asrv`/`rorv`) on secrets are CLEAN.
  {
    name := "arm64/clean_public_shifts"
    isa := .arm64
    spec := { symbol := "bc_clean_pub_shifts", secretRegs := ["x0"], pubRegs := ["x1"] }
    disasm :=
      "0000000100003000 <_bc_clean_pub_shifts>:\n" ++
      "100003000: 9ac12008    \tlsl\tx8, x0, x1\n" ++
      "100003004: 9ac12509    \tlsrv\tx9, x8, x1\n" ++
      "100003008: 9ac1292a    \tasrv\tx10, x9, x1\n" ++
      "10000300c: 9ac12d4b    \trorv\tx11, x10, x1\n" ++
      "100003010: ca401d60    \teor\tx0, x11, x0, lsr #7\n" ++
      "100003014: d65f03c0    \tret\n"
    expectClean := true
  },
  -- ARM64: Arm A64 2026-09 DIT additions (`clz`/`cls`/`ctz`/`cnt`/`abs`/`smax`/`crc32x`) +
  -- non-DIT constant materialization (`movz`/`movn`/`adrp`/literal `ldr`) overwriting a secret reg are CLEAN.
  {
    name := "arm64/clean_dit_2026_09_and_const"
    isa := .arm64
    spec := { symbol := "bc_clean_dit_2026_09", secretRegs := ["x0", "x1"] }
    disasm :=
      "0000000100003020 <_bc_clean_dit_2026_09>:\n" ++
      "100003020: d503233f    \tpaciasp\n" ++
      "100003024: d503245f    \tbti\tc\n" ++
      "100003028: dac01008    \tclz\tx8, x0\n" ++
      "10000302c: dac01409    \tcls\tx9, x0\n" ++
      "100003030: dac0180a    \tctz\tx10, x0\n" ++
      "100003034: dac01c0b    \tcnt\tx11, x0\n" ++
      "100003038: dac0200c    \tabs\tx12, x0\n" ++
      "10000303c: 9ac1600d    \tsmax\tx13, x0, x1\n" ++
      "100003040: 9ac14c0e    \tcrc32x\tw14, w0, x1\n" ++
      "100003044: d2824680    \tmovz\tx0, #0x1234\n" ++
      "100003048: 92800001    \tmovn\tx1, #0x0\n" ++
      "10000304c: 90000002    \tadrp\tx2, 0x100004000\n" ++
      "100003050: 58000100    \tldr\tx0, 0x100003070 <const_pool>\n" ++
      "100003054: ca080000    \teor\tx0, x0, x8\n" ++
      "100003058: ca090000    \teor\tx0, x0, x9\n" ++
      "10000305c: ca0a0000    \teor\tx0, x0, x10\n" ++
      "100003060: ca0b0000    \teor\tx0, x0, x11\n" ++
      "100003064: ca0c0000    \teor\tx0, x0, x12\n" ++
      "100003068: ca0d0000    \teor\tx0, x0, x13\n" ++
      "10000306c: ca0e0000    \teor\tx0, x0, x14\n" ++
      "100003070: d5033fbf    \tdmb\tish\n" ++
      "100003074: d50323bf    \tautiasp\n" ++
      "100003078: d65f03c0    \tret\n"
    expectClean := true
  },
  -- ARM64: secret shift count in `lsl`/`lsrv`/`asrv`/`rorv` (even on PUBLIC value) MUST FAIL.
  {
    name := "arm64/mut_secret_lsl_reg"
    isa := .arm64
    spec := { symbol := "bc_mut_lsl_reg", secretRegs := ["x0", "x1"] }
    disasm :=
      "0000000100003080 <_bc_mut_lsl_reg>:\n" ++
      "100003080: 9ac12000    \tlsl\tx0, x0, x1\n" ++
      "100003084: d65f03c0    \tret\n"
    expectClean := false
    expectedKinds := ["secret-shift-count"]
  },
  {
    name := "arm64/mut_secret_lsrv_asrv_rorv"
    isa := .arm64
    spec := { symbol := "bc_mut_var_shifts", secretRegs := ["x1"], pubRegs := ["x0"] }
    disasm :=
      "0000000100003090 <_bc_mut_var_shifts>:\n" ++
      "100003090: 9ac12408    \tlsrv\tx8, x0, x1\n" ++
      "100003094: 9ac12809    \tasrv\tx9, x0, x1\n" ++
      "100003098: 9ac12c0a    \trorv\tx10, x0, x1\n" ++
      "10000309c: ca090100    \teor\tx0, x8, x9\n" ++
      "1000030a0: ca0a0000    \teor\tx0, x0, x10\n" ++
      "1000030a4: d65f03c0    \tret\n"
    expectClean := false
    expectedKinds := ["secret-shift-count"]
  }
]

private def pushU16LE (bs : ByteArray) (v : Nat) : ByteArray :=
  (bs.push (UInt8.ofNat (v % 256))).push (UInt8.ofNat ((v / 256) % 256))

private def pushU32LE (bs : ByteArray) (v : Nat) : ByteArray :=
  pushU16LE (pushU16LE bs (v % 65536)) (v / 65536)

private def pushU64LE (bs : ByteArray) (v : Nat) : ByteArray :=
  pushU32LE (pushU32LE bs (v % 4294967296)) (v / 4294967296)

private def pushZeros (bs : ByteArray) (n : Nat) : ByteArray :=
  (List.replicate n (0 : UInt8)).foldl ByteArray.push bs

private def pushAscii (bs : ByteArray) (s : String) : ByteArray :=
  s.toList.foldl (fun acc c => acc.push (UInt8.ofNat c.toNat)) bs

private def mkSyntheticElf (eType eMachine : Nat) : ByteArray :=
  let b0 := ByteArray.mk #[0x7f, 0x45, 0x4c, 0x46, 2, 1, 1, 0]
  let b1 := pushZeros b0 8
  pushU16LE (pushU16LE b1 eType) eMachine

private def mkSyntheticMachO64Header (cputype filetype ncmds sizeofcmds : Nat) : ByteArray :=
  let b := pushU32LE ByteArray.empty 0xfeedfacf
  let b := pushU32LE b cputype
  let b := pushU32LE b 0
  let b := pushU32LE b filetype
  let b := pushU32LE b ncmds
  let b := pushU32LE b sizeofcmds
  let b := pushU32LE b 0
  pushU32LE b 0

/-- Minimal valid 64-bit arm64 Mach-O executable containing `LC_SEGMENT_64` with one
    `S_SYMBOL_STUBS` section (4 entries of stride 12 at `0x1000004dc`), `LC_SYMTAB`
    (`_abort`, `_free`, `_malloc`), and `LC_DYSYMTAB` (indices `0, 1, 2, INDIRECT_SYMBOL_LOCAL`). -/
private def mkSyntheticMachO64WithStubs : ByteArray :=
  -- Layout:
  --   0..32     : mach_header_64 (ncmds=3, sizeofcmds=152+24+80=256)
  --   32..184   : LC_SEGMENT_64 (cmdsize=152, 1 section_64 of 80 bytes)
  --   184..208  : LC_SYMTAB     (cmdsize=24, symoff=288, nsyms=3, stroff=352, strsize=24)
  --   208..288  : LC_DYSYMTAB   (cmdsize=80, indirectsymoff=336, nindirectsyms=4)
  --   288..336  : 3 x nlist_64  (48 bytes)
  --   336..352  : 4 x uint32_t indirect symbols (16 bytes)
  --   352..376  : string table  ("\0_abort\0_free\0_malloc\0\0", 24 bytes)
  let segCmdSize := 72 + 80
  let symtabCmdSize := 24
  let dysymtabCmdSize := 80
  let sizeofcmds := segCmdSize + symtabCmdSize + dysymtabCmdSize
  let symoff := 32 + sizeofcmds
  let indoff := symoff + 3 * 16
  let stroff := indoff + 4 * 4
  let strBytes :=
    let s := pushAscii (ByteArray.mk #[0]) "_abort"
    let s := s.push 0
    let s := pushAscii s "_free"
    let s := s.push 0
    let s := pushAscii s "_malloc"
    let s := s.push 0
    s.push 0
  -- mach_header_64 (cputype=CPU_TYPE_ARM64=0x0100000c, filetype=MH_EXECUTE=2)
  let b := mkSyntheticMachO64Header 0x0100000c 2 3 sizeofcmds
  -- LC_SEGMENT_64 (cmd=0x19, cmdsize=152, segname[16], vmaddr..initprot=40B, nsects=1, flags=0)
  let b := pushU32LE b 0x19
  let b := pushU32LE b segCmdSize
  let b := pushZeros b 56
  let b := pushU32LE b 1
  let b := pushU32LE b 0
  -- section_64 (80 bytes): sectname[16], segname[16], addr, size, offset, align, reloff, nreloc, flags, r1, r2, r3
  let b := pushZeros b 32
  let b := pushU64LE b 0x1000004dc   -- addr
  let b := pushU64LE b 48            -- size (4 stubs * 12 bytes)
  let b := pushU32LE b 0             -- offset
  let b := pushU32LE b 2             -- align
  let b := pushU32LE b 0             -- reloff
  let b := pushU32LE b 0             -- nreloc
  let b := pushU32LE b 0x80000408    -- flags (S_SYMBOL_STUBS = 0x8)
  let b := pushU32LE b 0             -- reserved1 (indirectStart)
  let b := pushU32LE b 12            -- reserved2 (stride)
  let b := pushU32LE b 0             -- reserved3
  -- LC_SYMTAB (cmd=0x2, cmdsize=24)
  let b := pushU32LE b 0x02
  let b := pushU32LE b symtabCmdSize
  let b := pushU32LE b symoff
  let b := pushU32LE b 3
  let b := pushU32LE b stroff
  let b := pushU32LE b strBytes.size
  -- LC_DYSYMTAB (cmd=0xb, cmdsize=80; indirectsymoff at +56, nindirectsyms at +60)
  let b := pushU32LE b 0x0b
  let b := pushU32LE b dysymtabCmdSize
  let b := pushZeros b 48
  let b := pushU32LE b indoff
  let b := pushU32LE b 4
  let b := pushZeros b 16
  -- 3 x nlist_64: n_strx=1 ("_abort"), 8 ("_free"), 14 ("_malloc")
  let b := pushZeros (pushU32LE b 1) 12
  let b := pushZeros (pushU32LE b 8) 12
  let b := pushZeros (pushU32LE b 14) 12
  -- 4 x indirect sym indices: 0, 1, 2, INDIRECT_SYMBOL_LOCAL (0x80000000)
  let b := pushU32LE b 0
  let b := pushU32LE b 1
  let b := pushU32LE b 2
  let b := pushU32LE b 0x80000000
  b ++ strBytes

private def runBinaryInspectorSelfTests : IO (Nat × Nat) := do
  let mut passed : Nat := 0
  let mut failed : Nat := 0
  let checkExpectErr (name : String) (bs : ByteArray) (substr : String) : IO Bool := do
    match inspectBinary bs with
    | .error e =>
      if (e.splitOn substr).length > 1 then
        IO.println s!"  [PASS] {padRight name 34} REFUSED — {e}"
        return true
      else
        IO.println s!"  [FAIL] {padRight name 34} unexpected error `{e}` (expected `{substr}`)"
        return false
    | .ok info =>
      IO.println s!"  [FAIL] {padRight name 34} unexpectedly accepted ({repr info})"
      return false
  let cases : List (String × ByteArray × String) := [
    ("binary/refuse_macho64_object", mkSyntheticMachO64Header 0x0100000c 1 0 0, "MH_OBJECT"),
    ("binary/refuse_macho32_object", pushZeros (pushU32LE (pushZeros (pushU32LE ByteArray.empty 0xfeedface) 8) 1) 12, "MH_OBJECT"),
    ("binary/refuse_macho_universal", pushZeros (ByteArray.mk #[0xca, 0xfe, 0xba, 0xbe]) 16, "universal"),
    ("binary/refuse_elf_relocatable", mkSyntheticElf 1 62, "ET_REL"),
    ("binary/refuse_ar_archive", pushAscii ByteArray.empty "!<arch>\n", "archive")
  ]
  for (name, bs, sub) in cases do
    if ← checkExpectErr name bs sub then passed := passed + 1 else failed := failed + 1
  -- Accepted ELF ET_EXEC
  match inspectBinary (mkSyntheticElf 2 62) with
  | .ok info =>
    if info.format == .elf && info.isa? == some .x86_64 then
      IO.println s!"  [PASS] {padRight "binary/accept_elf_exec" 34} ACCEPTED (elf, x86_64)"
      passed := passed + 1
    else
      IO.println s!"  [FAIL] {padRight "binary/accept_elf_exec" 34} unexpected info {repr info}"
      failed := failed + 1
  | .error e =>
    IO.println s!"  [FAIL] {padRight "binary/accept_elf_exec" 34} rejected: {e}"
    failed := failed + 1
  -- Accepted 64-bit Mach-O MH_EXECUTE with stub resolution
  match inspectBinary mkSyntheticMachO64WithStubs with
  | .ok info =>
    let ok :=
      info.format == .machO64 &&
      info.isa? == some .arm64 &&
      info.stubs.lookup? 0x1000004dc == some "_abort" &&
      info.stubs.lookup? 0x1000004e8 == some "_free" &&
      info.stubs.lookup? 0x1000004f4 == some "_malloc" &&
      info.stubs.lookup? 0x100000500 == none &&
      info.stubs.inStubSection 0x100000500 &&
      !info.stubs.inStubSection 0x10000050c
    if ok then
      IO.println s!"  [PASS] {padRight "binary/macho64_stub_table" 34} RESOLVED 3 stubs + 1 local unresolved"
      passed := passed + 1
    else
      IO.println s!"  [FAIL] {padRight "binary/macho64_stub_table" 34} unexpected stubs {repr info}"
      failed := failed + 1
  | .error e =>
    IO.println s!"  [FAIL] {padRight "binary/macho64_stub_table" 34} error: {e}"
    failed := failed + 1
  return (passed, failed)

private def readRepoDataFile (relPath : String) : IO (Except String String) := do
  let subCandidates : List String := [
    relPath,
    "tests/bincheck/" ++ relPath,
    "share/lean/bincheck/" ++ relPath
  ]
  for sub in subCandidates do
    if ← System.FilePath.pathExists sub then
      return .ok (← IO.FS.readFile sub)
  try
    let appPath ← IO.appPath
    let mut cur := appPath
    for _ in [0:7] do
      match cur.parent with
      | some p =>
        for sub in subCandidates do
          let cand := p / sub
          if ← cand.pathExists then
            return .ok (← IO.FS.readFile cand)
        cur := p
      | none => pure ()
    return .error s!"saved vendor list `{relPath}` not found (checked cwd and ancestors of `{appPath}`)"
  catch e =>
    return .error s!"failed to locate `{relPath}`: {e}"

private def runVendorListSelfTests : IO (Nat × Nat) := do
  let mut passed : Nat := 0
  let mut failed : Nat := 0
  match ← readRepoDataFile "data/intel-doit-2026-02-23.txt" with
  | .error e =>
    IO.println s!"  [FAIL] {padRight "vendor/intel_doit_2026_02_23" 34} {e}"
    failed := failed + 1
  | .ok txt =>
    match verifyIntelVendorList txt with
    | .ok (tot, cov, strEx, simdEx) =>
      IO.println s!"  [PASS] {padRight "vendor/intel_doit_2026_02_23" 34} SYNCED ({tot} = {cov} scalar + {strEx} string + {simdEx} simd)"
      passed := passed + 1
    | .error e =>
      IO.println s!"  [FAIL] {padRight "vendor/intel_doit_2026_02_23" 34} DRIFT — {e}"
      failed := failed + 1
  match ← readRepoDataFile "data/arm-a64-dit-2026-09.txt" with
  | .error e =>
    IO.println s!"  [FAIL] {padRight "vendor/arm_a64_dit_2026_09" 34} {e}"
    failed := failed + 1
  | .ok txt =>
    match verifyArmVendorList txt with
    | .ok (tot, cov, atomEx, vecEx) =>
      IO.println s!"  [PASS] {padRight "vendor/arm_a64_dit_2026_09" 34} SYNCED ({tot} = {cov} scalar + {atomEx} atomic + {vecEx} vector)"
      passed := passed + 1
    | .error e =>
      IO.println s!"  [FAIL] {padRight "vendor/arm_a64_dit_2026_09" 34} DRIFT — {e}"
      failed := failed + 1
  return (passed, failed)

/-! ## Zero-`objdump` Sail x86-64 Raw-Byte & ELF64 Self-Tests -/

private def normalizeCalleeBase (nm : String) : String :=
  let s0 := (nm.splitOn "@").headD nm
  let s1 := if s0.startsWith "_" then (s0.drop 1).toString else s0
  s1.toLower

private def isSailRawFreeName (nm : String) : Bool :=
  let b := normalizeCalleeBase nm
  b == "free" || b == "cfree"

private def isSailLeanObjFreeName (nm : String) : Bool :=
  let b := normalizeCalleeBase nm
  b == "mi_free" || b == "free_sized" || b == "lean_free_small_object" || b == "lean_free_object"

private def isSailAllocName (nm : String) : Bool :=
  let b := normalizeCalleeBase nm
  b == "malloc" || b == "calloc" || b == "realloc" || b == "mi_malloc" ||
  b == "lean_alloc_small_object" || b == "lean_alloc_small_object_core" ||
  b == "lean_alloc_ctor" || b == "lean_alloc_ctor_memory"

private def isSailAssertName (nm : String) : Bool :=
  let b := normalizeCalleeBase nm
  b == "__assert_fail" || b == "__assert_rtn" || b == "abort" || b == "lean_internal_panic" ||
  b == "lean_internal_panic_out_of_memory" || (b.splitOn "assert").length > 1 ||
  (b.splitOn "panic").length > 1

private def isSailOutlinedName (nm : String) : Bool :=
  (nm.splitOn "OUTLINED_FUNCTION").length > 1 || (nm.splitOn ".cold").length > 1

private def matchesManifestSymbol (manifestSyms : List String) (nm : String) : Bool :=
  let s0 := (nm.splitOn "@").headD nm
  let s1 := if s0.startsWith "_" then (s0.drop 1).toString else s0
  manifestSyms.contains s0 || manifestSyms.contains s1

private def buildSailConfigFromSpec (img : ElfImage) (manifestCleanSyms : List String)
    (manifestObjRetSyms : List String) (spec : SymbolSpec) (entryPc : BitVec 64) :
    Except String SailAuditConfig := do
  let parseRegList (label : String) (rs : List String) : Except String (List X86Reg) :=
    rs.mapM (fun r =>
      match X86Reg.ofString? r with
      | some reg => .ok reg
      | none     => .error s!"unknown x86-64 register `{r}` in {label} for `{spec.symbol}`")
  let secRegs ← parseRegList "secretRegs" spec.secretRegs
  let pubRegs ← parseRegList "pubRegs" spec.pubRegs
  let objRegs ← parseRegList "objShapes" (spec.objShapes.map (·.reg))
  let objPtrFields : List Nat := spec.objShapes.map (·.ptrFields)
  let targetNames := img.addrToName.map (fun (a, nm) => (BitVec.ofNat 64 a, nm))
  let freeTargets := targetNames.filterMap (fun (a, nm) => if isSailRawFreeName nm then some a else none)
  let leanObjFreeTargets := targetNames.filterMap (fun (a, nm) => if isSailLeanObjFreeName nm then some a else none)
  let allocTargets := targetNames.filterMap (fun (a, nm) => if isSailAllocName nm then some a else none)
  let secretCalleeTargets := targetNames.filterMap (fun (a, nm) =>
    if matchesManifestSymbol manifestCleanSyms nm then some a else none)
  let secretObjRetTargets := targetNames.filterMap (fun (a, nm) =>
    if matchesManifestSymbol manifestObjRetSyms nm then some a else none)
  let assertTargets := targetNames.filterMap (fun (a, nm) => if isSailAssertName nm then some a else none)
  let outlinedTargets := targetNames.filterMap (fun (a, nm) => if isSailOutlinedName nm then some a else none)
  return {
    symbol := spec.symbol
    entryPc
    secretRegs := secRegs
    pubRegs := pubRegs
    secretObjRegs := objRegs
    secretObjPtrFields := objPtrFields
    expectWipeBytes := spec.expectWipeBytes
    expectStackWipeBytes := spec.expectStackWipeBytes
    freeTargets
    leanObjFreeTargets
    allocTargets
    secretCalleeTargets
    secretObjRetTargets
    assertTargets
    outlinedTargets
    targetNames
  }

private def sailReportToAuditReport (spec : SymbolSpec) (r : SailAuditReport) : AuditReport :=
  let viols : List Violation := r.violations.map (fun v => {
    kind := v.kind
    addr := v.addr.toNat
    mnemonic := v.mnemonic
    detail := v.detail
  })
  let countKind (k : String) : Nat := (viols.filter (fun v => v.kind == k)).length
  {
    symbol := r.symbol
    isa := .x86_64
    tier := spec.tier
    instrCount := r.instrCount
    secretBranches := countKind "secret-branch"
    secretAddrs := countKind "secret-addr"
    secretShiftCounts := countKind "secret-shift-count"
    nonDoitOps := (viols.filter (fun v => v.kind == "non-doit")).map (·.mnemonic)
    secretSpillStores := countKind "unwiped-stack-spill"
    liveSecretSlotsAtCall := countKind "unwiped-stack-call"
    unwipedSecretSlotsAtRet := countKind "unwiped-stack-spill"
    zeroStoresBeforeFree := if r.isClean then spec.expectWipeBytes else 0
    expectWipeBytes := spec.expectWipeBytes
    assertCalls := (viols.filter (fun v => v.kind == "assert-call")).map (·.mnemonic)
    outlinedCalls := (viols.filter (fun v => v.kind == "outlined-call")).map (·.mnemonic)
    violations := viols
  }

/-- Build a minimal valid linked ELF64 x86-64 (`ET_EXEC`) executable containing `.text`,
    `.symtab`, `.strtab`, and `.shstrtab` with two real x86-64 functions (`bc_ct_select`
    and `bc_mut_branch`) for zero-`objdump` end-to-end self-testing. -/
private def mkSyntheticElf64X86Exec : ByteArray :=
  let fnClean : ByteArray := ByteArray.mk #[
    0x48, 0x89, 0xf0,
    0x83, 0xe7, 0x01,
    0x48, 0xf7, 0xdf,
    0x48, 0x31, 0xd0,
    0x48, 0x21, 0xf8,
    0x48, 0x31, 0xd0,
    0xc3
  ]
  let fnLeaky : ByteArray := ByteArray.mk #[
    0x48, 0x8b, 0x07,
    0x48, 0x39, 0x06,
    0x75, 0x06,
    0xb8, 0x01, 0x00, 0x00, 0x00,
    0xc3,
    0x31, 0xc0,
    0xc3
  ]
  let textBytes := fnClean ++ fnLeaky
  let textVaddr : Nat := 0x401000
  let textOff : Nat := 64
  -- .strtab: "\0bc_ct_select\0bc_mut_branch\0"
  let strtab :=
    let s := pushAscii (ByteArray.mk #[0]) "bc_ct_select"
    let s := s.push 0
    let s := pushAscii s "bc_mut_branch"
    s.push 0
  -- .shstrtab: "\0.text\0.symtab\0.strtab\0.shstrtab\0"
  let shstrtab :=
    let s := pushAscii (ByteArray.mk #[0]) ".text"
    let s := s.push 0
    let s := pushAscii s ".symtab"
    let s := s.push 0
    let s := pushAscii s ".strtab"
    let s := s.push 0
    let s := pushAscii s ".shstrtab"
    s.push 0
  -- .symtab: 3 x Elf64_Sym (24 bytes each = 72 bytes)
  let mkSym (stName stInfo stShndx stValue stSize : Nat) : ByteArray :=
    let b := pushU32LE ByteArray.empty stName
    let b := b.push (UInt8.ofNat stInfo)
    let b := b.push 0
    let b := pushU16LE b stShndx
    let b := pushU64LE b stValue
    pushU64LE b stSize
  let symtab :=
    mkSym 0 0 0 0 0 ++
    mkSym 1 0x12 1 textVaddr fnClean.size ++
    mkSym 14 0x12 1 (textVaddr + fnClean.size) fnLeaky.size
  let symtabOff := textOff + textBytes.size
  let strtabOff := symtabOff + symtab.size
  let shstrtabOff := strtabOff + strtab.size
  let shdrOff := shstrtabOff + shstrtab.size
  let mkShdr (shName shType shFlags shAddr shOff shSize shLink shEntsz : Nat) : ByteArray :=
    let b := pushU32LE ByteArray.empty shName
    let b := pushU32LE b shType
    let b := pushU64LE b shFlags
    let b := pushU64LE b shAddr
    let b := pushU64LE b shOff
    let b := pushU64LE b shSize
    let b := pushU32LE b shLink
    let b := pushU32LE b 0      -- sh_info
    let b := pushU64LE b 1      -- sh_addralign
    pushU64LE b shEntsz
  -- ELF64 header (64 bytes)
  let hdr := ByteArray.mk #[0x7f, 0x45, 0x4c, 0x46, 2, 1, 1, 0]
  let hdr := pushZeros hdr 8
  let hdr := pushU16LE hdr 2            -- ET_EXEC
  let hdr := pushU16LE hdr 62           -- EM_X86_64
  let hdr := pushU32LE hdr 1            -- EV_CURRENT
  let hdr := pushU64LE hdr textVaddr    -- e_entry
  let hdr := pushU64LE hdr 0            -- e_phoff
  let hdr := pushU64LE hdr shdrOff      -- e_shoff
  let hdr := pushU32LE hdr 0            -- e_flags
  let hdr := pushU16LE hdr 64           -- e_ehsize
  let hdr := pushU16LE hdr 0            -- e_phentsize
  let hdr := pushU16LE hdr 0            -- e_phnum
  let hdr := pushU16LE hdr 64           -- e_shentsize
  let hdr := pushU16LE hdr 5            -- e_shnum
  let hdr := pushU16LE hdr 4            -- e_shstrndx (.shstrtab)
  -- Section headers: 0=NULL, 1=.text, 2=.symtab, 3=.strtab, 4=.shstrtab
  let shdrs :=
    mkShdr 0 0 0 0 0 0 0 0 ++
    mkShdr 1 1 6 textVaddr textOff textBytes.size 0 0 ++
    mkShdr 7 2 0 0 symtabOff symtab.size 3 24 ++
    mkShdr 15 3 0 0 strtabOff strtab.size 0 0 ++
    mkShdr 23 3 0 0 shstrtabOff shstrtab.size 0 0
  hdr ++ textBytes ++ symtab ++ strtab ++ shstrtab ++ shdrs

private structure SailSelfTestCase where
  name          : String
  cfg           : SailAuditConfig
  raw           : ByteArray
  expectClean   : Bool
  expectedKinds : List String := []

private def sailSelfTestCases : List SailSelfTestCase := [
  -- Clean raw-byte kernels (must pass CLEAN + postFixpointVerified=true)
  {
    name := "sail/clean_bc_ct_select"
    cfg := { symbol := "bc_ct_select", entryPc := 0x1040#64, secretRegs := [.rdi, .rsi, .rdx] }
    raw := ByteArray.mk #[0x48, 0x89, 0xf0, 0x83, 0xe7, 0x01, 0x48, 0xf7, 0xdf,
                          0x48, 0x31, 0xd0, 0x48, 0x21, 0xf8, 0x48, 0x31, 0xd0, 0xc3]
    expectClean := true
  },
  {
    name := "sail/clean_bc_ct_eq"
    cfg := { symbol := "bc_ct_eq", entryPc := 0x1000#64, secretObjRegs := [.rdi, .rsi] }
    raw := ByteArray.mk #[
      0x55, 0x48, 0x89, 0xe5,
      0x48, 0x8b, 0x06, 0x48, 0x33, 0x07,
      0x48, 0x8b, 0x4e, 0x08, 0x48, 0x33, 0x4f, 0x08,
      0x48, 0x09, 0xc1,
      0x48, 0x8b, 0x56, 0x10, 0x48, 0x33, 0x57, 0x10,
      0x48, 0x8b, 0x76, 0x18, 0x48, 0x33, 0x77, 0x18,
      0x48, 0x09, 0xca, 0x31, 0xc0, 0x48, 0x09, 0xd6,
      0x0f, 0x95, 0xc0, 0x48, 0x83, 0xf0, 0x01, 0x5d, 0xc3
    ]
    expectClean := true
  },
  {
    name := "sail/clean_bc_wipe_explicit"
    cfg := { symbol := "bc_wipe_explicit", entryPc := 0x1060#64,
             secretObjRegs := [.rdi], expectWipeBytes := 32, freeTargets := [0x2084#64] }
    raw := ByteArray.mk #[
      0x48, 0xc7, 0x07, 0x00, 0x00, 0x00, 0x00,
      0x48, 0xc7, 0x47, 0x08, 0x00, 0x00, 0x00, 0x00,
      0x48, 0xc7, 0x47, 0x10, 0x00, 0x00, 0x00, 0x00,
      0x48, 0xc7, 0x47, 0x18, 0x00, 0x00, 0x00, 0x00,
      0xe9, 0x00, 0x10, 0x00, 0x00
    ]
    expectClean := true
  },
  {
    name := "sail/clean_silo_fe_isOdd"
    cfg := { symbol := "lp_winnow_SecpCt_Fe_isOdd", entryPc := 0x1014d08#64, secretObjRegs := [.rdi] }
    raw := ByteArray.mk #[0x48, 0x8b, 0x47, 0x08, 0x83, 0xe0, 0x01, 0xc3]
    expectClean := true
  },
  -- Leaky counterexamples (corpus.c mutations + all 6 cx.s leaks + Silo Fe_same)
  {
    name := "sail/mut_branch"
    cfg := { symbol := "bc_mut_branch", entryPc := 0x1100#64, secretObjRegs := [.rdi, .rsi] }
    raw := ByteArray.mk #[0x48, 0x8b, 0x07, 0x48, 0x39, 0x06, 0x75, 0x06,
                          0xb8, 0x01, 0x00, 0x00, 0x00, 0xc3, 0x31, 0xc0, 0xc3]
    expectClean := false, expectedKinds := ["secret-branch"]
  },
  {
    name := "sail/mut_table"
    cfg := { symbol := "bc_mut_table", entryPc := 0x1120#64, secretRegs := [.rdi] }
    raw := ByteArray.mk #[0x40, 0x0f, 0xb6, 0xc7, 0x48, 0x8d, 0x0d, 0x10, 0x01, 0x00, 0x00,
                          0x0f, 0xb6, 0x04, 0x08, 0xc3]
    expectClean := false, expectedKinds := ["secret-addr"]
  },
  {
    name := "sail/mut_div"
    cfg := { symbol := "bc_mut_div", entryPc := 0x1140#64, secretRegs := [.rdi, .rsi] }
    raw := ByteArray.mk #[0x48, 0x89, 0xf8, 0x31, 0xd2, 0x48, 0x83, 0xce, 0x01, 0x48, 0xf7, 0xf6, 0xc3]
    expectClean := false, expectedKinds := ["non-doit"]
  },
  {
    name := "sail/mut_lock"
    cfg := { symbol := "bc_mut_lock", entryPc := 0x1160#64, secretObjRegs := [.rdi] }
    raw := ByteArray.mk #[0xf0, 0x48, 0x83, 0x07, 0x01, 0xc3]
    expectClean := false, expectedKinds := ["non-doit"]
  },
  {
    name := "sail/mut_simd"
    cfg := { symbol := "bc_mut_simd", entryPc := 0x1170#64, secretRegs := [.rdi] }
    raw := ByteArray.mk #[0x66, 0x0f, 0xef, 0xc1, 0xc3]
    expectClean := false, expectedKinds := ["non-doit"]
  },
  {
    name := "sail/mut_cdqe"
    cfg := { symbol := "bc_mut_cdqe", entryPc := 0x1178#64, secretRegs := [.rax] }
    raw := ByteArray.mk #[0x48, 0x98, 0xc3]
    expectClean := false, expectedKinds := ["non-doit"]
  },
  {
    name := "sail/mut_shift_cl"
    cfg := { symbol := "bc_mut_shift_cl", entryPc := 0x117c#64, secretRegs := [.rdi, .rcx] }
    raw := ByteArray.mk #[0x48, 0xd3, 0xe7, 0xc3]
    expectClean := false, expectedKinds := ["secret-shift-count"]
  },
  {
    name := "sail/mut_dse_wipe"
    cfg := { symbol := "bc_mut_dse_wipe", entryPc := 0x1180#64,
             secretObjRegs := [.rdi], expectWipeBytes := 32, freeTargets := [0x2185#64] }
    raw := ByteArray.mk #[0xe9, 0x00, 0x10, 0x00, 0x00]
    expectClean := false, expectedKinds := ["missing-wipe"]
  },
  {
    name := "sail/mut_spill"
    cfg := { symbol := "bc_mut_spill", entryPc := 0x1190#64, secretRegs := [.rdi, .rsi] }
    raw := ByteArray.mk #[
      0x55, 0x48, 0x89, 0xe5, 0x48, 0x83, 0xec, 0x20,
      0x48, 0x89, 0x7d, 0xf8, 0x48, 0x89, 0x75, 0xf0,
      0xe8, 0x5b, 0x00, 0x00, 0x00,
      0x48, 0x8b, 0x45, 0xf8, 0x48, 0x33, 0x45, 0xf0,
      0x48, 0x83, 0xc4, 0x20, 0x5d, 0xc3
    ]
    expectClean := false, expectedKinds := ["unwiped-stack-spill"]
  },
  {
    name := "sail/mut_assert_outlined"
    cfg := { symbol := "bc_mut_assert", entryPc := 0x11c0#64, secretRegs := [.rdi],
             assertTargets := [0x1300#64], outlinedTargets := [0x1310#64] }
    raw := ByteArray.mk #[0xe8, 0x3b, 0x01, 0x00, 0x00, 0xe8, 0x46, 0x01, 0x00, 0x00, 0xc3]
    expectClean := false, expectedKinds := ["assert-call", "outlined-call"]
  },
  {
    name := "sail/cx_base"
    cfg := { symbol := "cx_base", entryPc := 0x2000#64, secretObjRegs := [.rdi], pubRegs := [.rsi] }
    raw := ByteArray.mk #[0x48, 0x8b, 0x07, 0x48, 0x85, 0xc0, 0x74, 0x06,
                          0xb8, 0x01, 0x00, 0x00, 0x00, 0xc3, 0xb8, 0x02, 0x00, 0x00, 0x00, 0xc3]
    expectClean := false, expectedKinds := ["secret-branch"]
  },
  {
    name := "sail/cx_a_index"
    cfg := { symbol := "cx_a_index", entryPc := 0x2000#64, secretObjRegs := [.rdi], pubRegs := [.rsi] }
    raw := ByteArray.mk #[0x48, 0x8b, 0x04, 0xf7, 0x48, 0x85, 0xc0, 0x74, 0x06,
                          0xb8, 0x01, 0x00, 0x00, 0x00, 0xc3, 0xb8, 0x02, 0x00, 0x00, 0x00, 0xc3]
    expectClean := false, expectedKinds := ["secret-branch"]
  },
  {
    name := "sail/cx_b_narrow"
    cfg := { symbol := "cx_b_narrow", entryPc := 0x2000#64, secretObjRegs := [.rdi], pubRegs := [.rsi] }
    raw := ByteArray.mk #[
      0x48, 0x83, 0xec, 0x18, 0x48, 0x8b, 0x07,
      0x48, 0x89, 0x44, 0x24, 0x08,
      0xc6, 0x44, 0x24, 0x08, 0x00,
      0x48, 0x8b, 0x44, 0x24, 0x08,
      0x48, 0xc7, 0x44, 0x24, 0x08, 0x00, 0x00, 0x00, 0x00,
      0x48, 0x83, 0xc4, 0x18, 0x48, 0x85, 0xc0, 0x74, 0x06,
      0xb8, 0x01, 0x00, 0x00, 0x00, 0xc3, 0xb8, 0x02, 0x00, 0x00, 0x00, 0xc3
    ]
    expectClean := false, expectedKinds := ["secret-branch"]
  },
  {
    name := "sail/cx_c_call"
    cfg := { symbol := "cx_c_call", entryPc := 0x2000#64, secretObjRegs := [.rdi], pubRegs := [.rsi] }
    raw := ByteArray.mk #[0x48, 0x83, 0xec, 0x08, 0xe8, 0x00, 0x01, 0x00, 0x00,
                          0x48, 0x83, 0xc4, 0x08, 0x48, 0x85, 0xc0, 0x74, 0x06,
                          0xb8, 0x01, 0x00, 0x00, 0x00, 0xc3, 0xb8, 0x02, 0x00, 0x00, 0x00, 0xc3]
    expectClean := false, expectedKinds := ["secret-branch"]
  },
  {
    name := "sail/cx_d_ptr"
    cfg := { symbol := "cx_d_ptr", entryPc := 0x2000#64, secretObjRegs := [.rdi], pubRegs := [.rsi] }
    raw := ByteArray.mk #[0x48, 0x89, 0xf8, 0x48, 0x01, 0xf0, 0x48, 0x8b, 0x00,
                          0x48, 0x85, 0xc0, 0x74, 0x06,
                          0xb8, 0x01, 0x00, 0x00, 0x00, 0xc3, 0xb8, 0x02, 0x00, 0x00, 0x00, 0xc3]
    expectClean := false, expectedKinds := ["secret-branch"]
  },
  {
    name := "sail/cx_e_untracked"
    cfg := { symbol := "cx_e_untracked", entryPc := 0x2000#64, secretObjRegs := [.rdi], pubRegs := [.rsi] }
    raw := ByteArray.mk #[0x48, 0x8b, 0x07, 0x48, 0x89, 0x06, 0x48, 0x8b, 0x0e,
                          0x48, 0xc7, 0x06, 0x00, 0x00, 0x00, 0x00, 0x48, 0x85, 0xc9, 0x74, 0x06,
                          0xb8, 0x01, 0x00, 0x00, 0x00, 0xc3, 0xb8, 0x02, 0x00, 0x00, 0x00, 0xc3]
    expectClean := false, expectedKinds := ["secret-branch"]
  },
  {
    name := "sail/silo_fe_same"
    cfg := { symbol := "lp_winnow_SecpCt_Fe_same", entryPc := 0x1015f10#64, secretObjRegs := [.rdi, .rsi] }
    raw := ByteArray.mk #[
      0x48, 0x8b, 0x47, 0x08, 0x48, 0x3b, 0x46, 0x08, 0x75, 0x22,
      0x48, 0x8b, 0x4f, 0x10, 0x31, 0xc0, 0x48, 0x3b, 0x4e, 0x10, 0x75, 0x15,
      0x48, 0x8b, 0x4e, 0x18, 0x48, 0x39, 0x4f, 0x18, 0x75, 0x0b,
      0x48, 0x8b, 0x46, 0x20, 0x48, 0x39, 0x47, 0x20, 0x0f, 0x94, 0xc0, 0xc3,
      0x31, 0xc0, 0xc3
    ]
    expectClean := false, expectedKinds := ["secret-branch"]
  },
  {
    name := "sail/clean_lean_mi_free_wipe"
    cfg := { symbol := "silo_fe_consume_wipe", entryPc := 0x3000#64,
             secretObjRegs := [.rdi], expectWipeBytes := 32, leanObjFreeTargets := [0x4000#64] }
    raw := ByteArray.mk #[
      0x50,                                           -- push %rax (3000)
      0x48, 0xc7, 0x47, 0x08, 0x00, 0x00, 0x00, 0x00, -- movq $0, 8(%rdi) (3001)
      0x48, 0xc7, 0x47, 0x10, 0x00, 0x00, 0x00, 0x00, -- movq $0, 16(%rdi) (3009)
      0x48, 0xc7, 0x47, 0x18, 0x00, 0x00, 0x00, 0x00, -- movq $0, 24(%rdi) (3011)
      0x48, 0xc7, 0x47, 0x20, 0x00, 0x00, 0x00, 0x00, -- movq $0, 32(%rdi) (3019)
      0xe8, 0xda, 0x0f, 0x00, 0x00,                   -- callq 0x4000 <mi_free>
      0x31, 0xc0,                                     -- xorl %eax, %eax
      0x59,                                           -- pop %rcx
      0xc3                                            -- retq
    ]
    expectClean := true
  },
  {
    name := "sail/mut_lean_mi_free_no_wipe"
    cfg := { symbol := "silo_fe_no_wipe", entryPc := 0x3000#64,
             secretObjRegs := [.rdi], expectWipeBytes := 32, leanObjFreeTargets := [0x4000#64] }
    raw := ByteArray.mk #[
      0x50,
      0xe8, 0xfa, 0x0f, 0x00, 0x00,                   -- callq 0x4000 (3001, next=3006, 3006+0xffa=4000)
      0x59,
      0xc3
    ]
    expectClean := false, expectedKinds := ["missing-wipe"]
  },
  {
    name := "sail/mut_expect_wipe_no_free"
    cfg := { symbol := "silo_fe_leak_nofree", entryPc := 0x3000#64,
             secretObjRegs := [.rdi], expectWipeBytes := 32, leanObjFreeTargets := [0x4000#64] }
    raw := ByteArray.mk #[0x31, 0xc0, 0xc3]
    expectClean := false, expectedKinds := ["missing-wipe"]
  },
  {
    name := "sail/clean_stack_secret_wipe"
    cfg := { symbol := "silo_stack_fe_wipe", entryPc := 0x3100#64,
             secretRegs := [.rdi], expectStackWipeBytes := 16, secretCalleeTargets := [0x4100#64] }
    raw := ByteArray.mk #[
      0x48, 0x83, 0xec, 0x18,                         -- subq $24, %rsp (3100)
      0x48, 0x89, 0x7c, 0x24, 0x08,                   -- movq %rdi, 8(%rsp) (3104)
      0x48, 0x89, 0x7c, 0x24, 0x10,                   -- movq %rdi, 16(%rsp) (3109)
      0xe8, 0xed, 0x0f, 0x00, 0x00,                   -- callq 0x4100
      0x48, 0xc7, 0x44, 0x24, 0x08, 0x00, 0x00, 0x00, 0x00, -- movq $0, 8(%rsp)
      0x48, 0xc7, 0x44, 0x24, 0x10, 0x00, 0x00, 0x00, 0x00, -- movq $0, 16(%rsp)
      0x48, 0x83, 0xc4, 0x18,                         -- addq $24, %rsp
      0xc3                                            -- retq
    ]
    expectClean := true
  },
  {
    name := "sail/mut_stack_secret_dse"
    cfg := { symbol := "silo_stack_fe_dse", entryPc := 0x3100#64,
             secretRegs := [.rdi], expectStackWipeBytes := 16 }
    raw := ByteArray.mk #[
      0x48, 0x83, 0xec, 0x18,
      0x48, 0xc7, 0x44, 0x24, 0x08, 0x00, 0x00, 0x00, 0x00, -- only 8 B wiped (< 16 B!)
      0x48, 0x83, 0xc4, 0x18,
      0xc3
    ]
    expectClean := false, expectedKinds := ["missing-stack-wipe"]
  },
  {
    name := "sail/clean_shld_shrd_imm"
    cfg := { symbol := "silo_shld_shrd_ok", entryPc := 0x3200#64,
             secretRegs := [.rdi, .rsi] }
    raw := ByteArray.mk #[
      0x48, 0x0f, 0xa4, 0xf7, 0x13,                   -- shldq $19, %rsi, %rdi
      0x48, 0x0f, 0xac, 0xfe, 0x07,                   -- shrdq $7, %rdi, %rsi
      0x48, 0x89, 0xf8,                               -- movq %rdi, %rax
      0xc3                                            -- retq
    ]
    expectClean := true
  },
  {
    name := "sail/mut_shld_secret_cl"
    cfg := { symbol := "silo_shld_cl_leak", entryPc := 0x3200#64,
             secretRegs := [.rdi, .rsi, .rcx] }
    raw := ByteArray.mk #[
      0x48, 0x0f, 0xa5, 0xf7,                         -- shldq %cl, %rsi, %rdi
      0xc3                                            -- retq
    ]
    expectClean := false, expectedKinds := ["secret-shift-count"]
  },
  {
    name := "sail/clean_push_mem_and_pop"
    cfg := { symbol := "silo_push_mem_ok", entryPc := 0x3300#64,
             secretRegs := [.rdi] }
    raw := ByteArray.mk #[
      0x48, 0x83, 0xec, 0x10,                         -- subq $16, %rsp
      0x48, 0x89, 0x3c, 0x24,                         -- movq %rdi, (%rsp)
      0xff, 0x34, 0x24,                               -- pushq (%rsp)
      0x58,                                           -- popq %rax
      0x48, 0xc7, 0x04, 0x24, 0x00, 0x00, 0x00, 0x00, -- movq $0, (%rsp)
      0x48, 0xc7, 0x44, 0x24, 0xf8, 0x00, 0x00, 0x00, 0x00, -- movq $0, -8(%rsp)
      0x48, 0x83, 0xc4, 0x10,                         -- addq $16, %rsp
      0xc3                                            -- retq
    ]
    expectClean := true
  },
  {
    name := "sail/clean_tail_secret_callee"
    cfg := { symbol := "silo_fe_square", entryPc := 0x3400#64,
             secretRegs := [.rdi], secretCalleeTargets := [0x3400#64, 0x4400#64] }
    raw := ByteArray.mk #[
      0x48, 0x89, 0xfe,                               -- movq %rdi, %rsi
      0xe9, 0xf8, 0x0f, 0x00, 0x00                    -- jmp 0x4400 (3403, next=3408, 3408+0xff8=4400)
    ]
    expectClean := true
  },
  {
    name := "sail/clean_spilled_heap_ptr"
    cfg := { symbol := "silo_spill_heap_ptr", entryPc := 0x3500#64,
             secretRegs := [.rsi], allocTargets := [0x4500#64] }
    raw := ByteArray.mk #[
      0x48, 0x83, 0xec, 0x10,                         -- subq $16, %rsp
      0xbf, 0x10, 0x00, 0x00, 0x00,                   -- movl $16, %edi
      0xe8, 0xf2, 0x0f, 0x00, 0x00,                   -- callq 0x4500 (3509, next=350e, 350e+0xff2=4500)
      0x48, 0x89, 0x04, 0x24,                         -- movq %rax, (%rsp) (spill .heapObj ptr)
      0x31, 0xc0,                                     -- xorl %eax, %eax (clobber %rax)
      0x48, 0x8b, 0x04, 0x24,                         -- movq (%rsp), %rax (reload .heapObj ptr)
      0x48, 0x89, 0x30,                               -- movq %rsi, (%rax) (secret store into heapObj!)
      0x48, 0x83, 0xc4, 0x10,                         -- addq $16, %rsp
      0xc3                                            -- retq
    ]
    expectClean := true
  }
]

private def runSailSelfTests : IO (Nat × Nat) := do
  let mut passed : Nat := 0
  let mut failed : Nat := 0
  -- A. Raw-byte decode + Sail abstract analysis cases (zero objdump)
  for tc in sailSelfTestCases do
    match decodeBytesX86 tc.raw tc.cfg.entryPc with
    | .error e =>
      IO.println s!"  [FAIL] {padRight tc.name 34} decode failed: {e}"
      failed := failed + 1
    | .ok insns =>
      let rep := analyzeSailFn tc.cfg insns
      let ok :=
        if tc.expectClean then
          rep.isClean && rep.postFixpointVerified
        else
          (!rep.isClean) && tc.expectedKinds.all (fun k => rep.findingKinds.contains k)
      let verdict := if rep.isClean then "CLEAN" else "FAIL "
      if ok then
        let detail := if rep.isClean then s!"ok (pfp=true, {rep.instrCount} insns)"
                      else String.intercalate "," rep.findingKinds
        IO.println s!"  [PASS] {padRight tc.name 34} {verdict} — {detail}"
        passed := passed + 1
      else
        IO.println s!"  [FAIL] {padRight tc.name 34} {verdict} (kinds={rep.findingKinds}, pfp={rep.postFixpointVerified})"
        failed := failed + 1
  -- B. Fail-closed unknown opcode & truncated instruction checks
  match decodeBytesX86 (ByteArray.mk #[0x0f, 0x31, 0xc3]) 0x3000#64 with
  | .error e =>
    IO.println s!"  [PASS] {padRight "sail/fail_closed_rdtsc" 34} REFUSED — {e}"
    passed := passed + 1
  | .ok _ =>
    IO.println s!"  [FAIL] {padRight "sail/fail_closed_rdtsc" 34} unexpectedly decoded rdtsc"
    failed := failed + 1
  match decodeBytesX86 (ByteArray.mk #[0x48, 0x8b]) 0x3000#64 with
  | .error e =>
    IO.println s!"  [PASS] {padRight "sail/fail_closed_truncated" 34} REFUSED — {e}"
    passed := passed + 1
  | .ok _ =>
    IO.println s!"  [FAIL] {padRight "sail/fail_closed_truncated" 34} unexpectedly decoded truncated bytes"
    failed := failed + 1
  -- Legacy non-REX 8-bit high-byte regs (%ah/%ch/%dh/%bh) fail closed on writes/ALU/movsx,
  -- while bit-exact `movzbl %bh, %esi` (0f b6 f7), REX %spl, and Group 1 /4 succeed.
  let hbReject1 := decodeBytesX86 (ByteArray.mk #[0xb4, 0x01, 0xc3]) 0x3000#64        -- movb $1, %ah
  let hbReject2 := decodeBytesX86 (ByteArray.mk #[0x88, 0xc7, 0xc3]) 0x3000#64        -- movb %al, %bh
  let hbReject3 := decodeBytesX86 (ByteArray.mk #[0x00, 0xe8, 0xc3]) 0x3000#64        -- addb %ch, %al
  let hbReject4 := decodeBytesX86 (ByteArray.mk #[0x0f, 0xbe, 0xc5, 0xc3]) 0x3000#64  -- movsbl %ch, %eax
  let rexSplOk  := decodeBytesX86 (ByteArray.mk #[0x40, 0xb4, 0x01, 0xc3]) 0x3000#64  -- movb $1, %spl; ret
  let grp1ExtOk := decodeBytesX86 (ByteArray.mk #[0x80, 0xe0, 0x01, 0xc3]) 0x3000#64  -- andb $1, %al; ret (/4 ext)
  match hbReject1, hbReject2, hbReject3, hbReject4, rexSplOk, grp1ExtOk with
  | .error _, .error _, .error _, .error _, .ok _, .ok _ =>
    IO.println s!"  [PASS] {padRight "sail/fail_closed_high_byte_8" 34} REFUSED(%ah/%bh/%ch ALU/mov/movsx) + ACCEPTED(REX %spl, andb /4)"
    passed := passed + 1
  | _, _, _, _, _, _ =>
    IO.println s!"  [FAIL] {padRight "sail/fail_closed_high_byte_8" 34} unexpected 8-bit register decode result"
    failed := failed + 1
  -- Bit-exact `movzbl %bh, %esi` (0f b6 f7 c3) + `bswapq %rax` (48 0f c8 c3) + `mulq %rsi` (48 f7 e6 c3)
  let nopExt : ExtCallModel := { onAlloc := fun _ s => s, onCall := fun _ s => s }
  match decodeBytesX86 (ByteArray.mk #[0x0f, 0xb6, 0xf7, 0x48, 0x0f, 0xc8, 0x48, 0xf7, 0xe6, 0xc3]) 0x3000#64 with
  | .ok insns =>
    let prog : Program := { fetch := fun pc => insns.find? (fun d => d.addr == pc) }
    let st0 : ConcState := {
      pc := 0x3000#64
      regs := fun r => match r with
        | .rbx => 0x000000000000ab34#64
        | .rax => 0x0102030405060708#64
        | .rsi => 0xffffffffffffffff#64
        | _ => 0#64
      flags := {}
      mem := fun _ => 0#8
    }
    let (_, st1) := execConc prog nopExt 10 st0
    let bswapped : BitVec 64 := 0x0807060504030201#64
    let prod : BitVec 128 := bswapped.zeroExtend 128 * (0xab#64 : BitVec 64).zeroExtend 128
    if st1.halted && st1.regs .rsi == 0xab#64 &&
       st1.regs .rax == prod.truncate 64 && st1.regs .rdx == (prod >>> 64).truncate 64 then
      IO.println s!"  [PASS] {padRight "sail/movzx_hi8_bswap_mul" 34} BIT-EXACT (movzbl %bh, bswapq, mulq)"
      passed := passed + 1
    else
      IO.println s!"  [FAIL] {padRight "sail/movzx_hi8_bswap_mul" 34} mismatch rsi={st1.regs .rsi} rax={st1.regs .rax} rdx={st1.regs .rdx}"
      failed := failed + 1
  | .error e =>
    IO.println s!"  [FAIL] {padRight "sail/movzx_hi8_bswap_mul" 34} decode failed: {e}"
    failed := failed + 1
  -- Non-DOIT `lock decl (%rdi)` (f0 ff 0f c3) must decode and fail as `non-doit`
  match decodeBytesX86 (ByteArray.mk #[0xf0, 0xff, 0x0f, 0xc3]) 0x3080#64 with
  | .ok insns =>
    let rep := analyzeSailFn { symbol := "lock_dec", entryPc := 0x3080#64, secretObjRegs := [.rdi] } insns
    if !rep.isClean && rep.findingKinds.contains "non-doit" then
      IO.println s!"  [PASS] {padRight "sail/mut_lock_dec_ff" 34} FAIL  — {String.intercalate "," rep.findingKinds}"
      passed := passed + 1
    else
      IO.println s!"  [FAIL] {padRight "sail/mut_lock_dec_ff" 34} unexpected verdict {rep.findingKinds}"
      failed := failed + 1
  | .error e =>
    IO.println s!"  [FAIL] {padRight "sail/mut_lock_dec_ff" 34} decode failed: {e}"
    failed := failed + 1
  -- Parity-flag condition codes (jp/jnp/setp/setnp/cmovp/cmovnp) must fail closed
  let pfRej1 := decodeBytesX86 (ByteArray.mk #[0x0f, 0x9a, 0xc0]) 0x3000#64          -- setp %al
  let pfRej2 := decodeBytesX86 (ByteArray.mk #[0x0f, 0x9b, 0xc0]) 0x3000#64          -- setnp %al
  let pfRej3 := decodeBytesX86 (ByteArray.mk #[0x48, 0x0f, 0x4a, 0xc3]) 0x3000#64    -- cmovp %rbx, %rax
  let pfRej4 := decodeBytesX86 (ByteArray.mk #[0x7a, 0x02]) 0x3000#64                -- jp +2
  let pfRej5 := decodeBytesX86 (ByteArray.mk #[0x0f, 0x8b, 0x00, 0x00, 0x00, 0x00]) 0x3000#64 -- jnp rel32
  match pfRej1, pfRej2, pfRej3, pfRej4, pfRej5 with
  | .error _, .error _, .error _, .error _, .error _ =>
    IO.println s!"  [PASS] {padRight "sail/fail_closed_parity_cc" 34} REFUSED(setp/setnp/cmovp/jp/jnp)"
    passed := passed + 1
  | _, _, _, _, _ =>
    IO.println s!"  [FAIL] {padRight "sail/fail_closed_parity_cc" 34} unexpectedly decoded parity-flag CC"
    failed := failed + 1
  -- Zero-objdump ISA fingerprint extraction check
  match decodeBytesX86 (ByteArray.mk #[
      0x55, 0x48, 0x89, 0xe5, 0x48, 0x8b, 0x06, 0x48, 0x33, 0x07, 0x5d, 0xc3]) 0x3100#64 with
  | .ok insns =>
    let (ops, pats) := extractSailFingerprint insns
    if ops.contains "movq" && ops.contains "xorq" && ops.contains "retq" &&
       pats.contains "movq:mem-base:load" && pats.contains "xorq:mem-base:load" &&
       pats.contains "pushq:stack-push" && pats.contains "retq:ret" then
      IO.println s!"  [PASS] {padRight "sail/isa_fingerprint_raw" 34} {ops.length} opcodes, {pats.length} mem patterns"
      passed := passed + 1
    else
      IO.println s!"  [FAIL] {padRight "sail/isa_fingerprint_raw" 34} unexpected ops={ops} pats={pats}"
      failed := failed + 1
  | .error e =>
    IO.println s!"  [FAIL] {padRight "sail/isa_fingerprint_raw" 34} decode failed: {e}"
    failed := failed + 1
  -- C. Pure raw-byte ELF64 x86-64 extractor (ET_REL refusal + ET_EXEC end-to-end zero-objdump audit)
  match parseElf64X86 (pushZeros (mkSyntheticElf 1 62) 44) with
  | .error e =>
    if (e.splitOn "ET_REL").length > 1 then
      IO.println s!"  [PASS] {padRight "sail/elf64_refuse_et_rel" 34} REFUSED — {e}"
      passed := passed + 1
    else
      IO.println s!"  [FAIL] {padRight "sail/elf64_refuse_et_rel" 34} unexpected error: {e}"
      failed := failed + 1
  | .ok _ =>
    IO.println s!"  [FAIL] {padRight "sail/elf64_refuse_et_rel" 34} unexpectedly accepted ET_REL"
    failed := failed + 1
  match parseElf64X86 mkSyntheticElf64X86Exec with
  | .error e =>
    IO.println s!"  [FAIL] {padRight "sail/elf64_e2e_no_objdump" 34} parseElf64X86 failed: {e}"
    failed := failed + 1
  | .ok img =>
    match img.decodeSymbol "bc_ct_select", img.decodeSymbol "bc_mut_branch" with
    | .ok (pc1, insns1), .ok (pc2, insns2) =>
      let r1 := analyzeSailFn { symbol := "bc_ct_select", entryPc := pc1, secretRegs := [.rdi, .rsi, .rdx] } insns1
      let r2 := analyzeSailFn { symbol := "bc_mut_branch", entryPc := pc2, secretObjRegs := [.rdi, .rsi] } insns2
      if r1.isClean && r1.postFixpointVerified && !r2.isClean && r2.findingKinds.contains "secret-branch" then
        IO.println s!"  [PASS] {padRight "sail/elf64_e2e_no_objdump" 34} CLEAN(bc_ct_select, pfp=true) + CAUGHT(bc_mut_branch)"
        passed := passed + 1
      else
        IO.println s!"  [FAIL] {padRight "sail/elf64_e2e_no_objdump" 34} unexpected verdicts"
        failed := failed + 1
    | .error e, _ =>
      IO.println s!"  [FAIL] {padRight "sail/elf64_e2e_no_objdump" 34} decode bc_ct_select failed: {e}"
      failed := failed + 1
    | _, .error e =>
      IO.println s!"  [FAIL] {padRight "sail/elf64_e2e_no_objdump" 34} decode bc_mut_branch failed: {e}"
      failed := failed + 1
  -- D. Issue #9 controls: per-function x86-64 epilogue frame-wipe loop, ptrFields/retIsObjPtr, btq CF after call
  let runSailCtrl (name : String) (cfg : SailAuditConfig) (bytes : ByteArray)
      (expectClean : Bool) (expectedKinds : List String := []) : IO Bool := do
    match decodeBytesX86 bytes cfg.entryPc with
    | .error e =>
      IO.println s!"  [FAIL] {padRight name 34} decode failed: {e}"
      return false
    | .ok insns =>
      let rep := analyzeSailFn cfg insns
      let ok :=
        if expectClean then rep.isClean && rep.postFixpointVerified
        else !rep.isClean && expectedKinds.all (fun k => rep.findingKinds.contains k)
      if ok then
        let tag := if rep.isClean then s!"CLEAN (pfp={rep.postFixpointVerified})" else s!"CAUGHT {rep.findingKinds}"
        IO.println s!"  [PASS] {padRight name 34} {tag}"
        return true
      else
        IO.println s!"  [FAIL] {padRight name 34} clean={rep.isClean} pfp={rep.postFixpointVerified} kinds={rep.findingKinds}"
        return false
  -- D1. Positive: secret spilled to -0x10(%rbp) and -0x18(%rbp), wiped by scalar DOIT loop before ret.
  -- 1000: 55                      push %rbp
  -- 1001: 48 89 e5                mov %rsp, %rbp
  -- 1004: 48 83 ec 20             sub $0x20, %rsp
  -- 1008: 48 89 7d f0             mov %rdi, -0x10(%rbp)
  -- 100c: 48 89 75 e8             mov %rsi, -0x18(%rbp)
  -- 1010: 48 8b 45 f0             mov -0x10(%rbp), %rax
  -- 1014: 48 33 45 e8             xor -0x18(%rbp), %rax
  -- 1018: 48 81 ec 80 00 00 00    sub $0x80, %rsp
  -- 101f: 48 89 e7                mov %rsp, %rdi
  -- 1022: 48 8d 4d 00             lea 0x0(%rbp), %rcx
  -- 1026: 31 d2                   xor %edx, %edx
  -- 1028: 48 89 17                mov %rdx, (%rdi)
  -- 102b: 48 83 c7 08             add $0x8, %rdi
  -- 102f: 48 39 cf                cmp %rcx, %rdi
  -- 1032: 75 f4                   jne 1028
  -- 1034: 48 81 c4 80 00 00 00    add $0x80, %rsp
  -- 103b: 48 83 c4 20             add $0x20, %rsp
  -- 103f: 5d                      pop %rbp
  -- 1040: c3                      ret
  let perFnWipeCleanBytes := ByteArray.mk #[
    0x55,
    0x48, 0x89, 0xe5,
    0x48, 0x83, 0xec, 0x20,
    0x48, 0x89, 0x7d, 0xf0,
    0x48, 0x89, 0x75, 0xe8,
    0x48, 0x8b, 0x45, 0xf0,
    0x48, 0x33, 0x45, 0xe8,
    0x48, 0x81, 0xec, 0x80, 0x00, 0x00, 0x00,
    0x48, 0x89, 0xe7,
    0x48, 0x8d, 0x4d, 0x00,
    0x31, 0xd2,
    0x48, 0x89, 0x17,
    0x48, 0x83, 0xc7, 0x08,
    0x48, 0x39, 0xcf,
    0x75, 0xf4,
    0x48, 0x81, 0xc4, 0x80, 0x00, 0x00, 0x00,
    0x48, 0x83, 0xc4, 0x20,
    0x5d,
    0xc3
  ]
  if ← runSailCtrl "sail/x86_perfn_frame_wipe_clean"
      { symbol := "perfn_wipe_clean", entryPc := 0x1000#64, secretRegs := [.rdi, .rsi] }
      perFnWipeCleanBytes true then passed := passed + 1 else failed := failed + 1
  -- D2. Negative control: partial frame wipe stopping at -0x10(%rbp) leaves -0x10(%rbp) unwiped!
  let perFnWipePartialBytes := ByteArray.mk #[
    0x55,
    0x48, 0x89, 0xe5,
    0x48, 0x83, 0xec, 0x20,
    0x48, 0x89, 0x7d, 0xf0,
    0x48, 0x89, 0x75, 0xe8,
    0x48, 0x8b, 0x45, 0xf0,
    0x48, 0x33, 0x45, 0xe8,
    0x48, 0x81, 0xec, 0x80, 0x00, 0x00, 0x00,
    0x48, 0x89, 0xe7,
    0x48, 0x8d, 0x4d, 0xf0, -- stops BEFORE -0x10(%rbp)!
    0x31, 0xd2,
    0x48, 0x89, 0x17,
    0x48, 0x83, 0xc7, 0x08,
    0x48, 0x39, 0xcf,
    0x75, 0xf4,
    0x48, 0x81, 0xc4, 0x80, 0x00, 0x00, 0x00,
    0x48, 0x83, 0xc4, 0x20,
    0x5d,
    0xc3
  ]
  if ← runSailCtrl "sail/x86_perfn_wipe_partial_fail"
      { symbol := "perfn_wipe_partial", entryPc := 0x1000#64, secretRegs := [.rdi, .rsi] }
      perFnWipePartialBytes false ["unwiped-stack-spill"] then passed := passed + 1 else failed := failed + 1
  -- D3. Positive: ptrFields=2 container struct — loads public child ptr at +8 into %rbx, dereferences (%rbx)
  let ptrFieldsCleanBytes := ByteArray.mk #[
    0x53,                   -- push %rbx
    0x48, 0x8b, 0x5f, 0x08, -- mov 0x8(%rdi), %rbx (child secret obj ptr -> public)
    0x48, 0x8b, 0x03,       -- mov (%rbx), %rax    (deref -> secret scalar)
    0x48, 0x33, 0x43, 0x08, -- xor 0x8(%rbx), %rax
    0x5b,                   -- pop %rbx
    0xc3                    -- ret
  ]
  if ← runSailCtrl "sail/x86_ptr_fields_clean"
      { symbol := "ptr_fields_clean", entryPc := 0x1000#64,
        secretObjRegs := [.rdi], secretObjPtrFields := [2] }
      ptrFieldsCleanBytes true then passed := passed + 1 else failed := failed + 1
  -- D4. Negative control: ptrFields=2 — loading at +0x18 (beyond 2 ptr fields) is SECRET scalar; deref MUST FAIL!
  let ptrFieldsLeakBytes := ByteArray.mk #[
    0x48, 0x8b, 0x47, 0x18, -- mov 0x18(%rdi), %rax (beyond ptrFields=2 -> secret!)
    0x48, 0x8b, 0x00,       -- mov (%rax), %rax     (secret-addr!)
    0xc3
  ]
  if ← runSailCtrl "sail/x86_ptr_fields_leak_fail"
      { symbol := "ptr_fields_leak", entryPc := 0x1000#64,
        secretObjRegs := [.rdi], secretObjPtrFields := [2] }
      ptrFieldsLeakBytes false ["secret-addr"] then passed := passed + 1 else failed := failed + 1
  -- D5. Positive: btq on public callee-saved regs sets CF afresh after a call, so jae is CLEAN!
  let btqCleanBytes := ByteArray.mk #[
    0xe8, 0xfb, 0x0f, 0x00, 0x00, -- call 0x2000 (taints flagsTaint & cfTaint, preserves %rbx/%r12)
    0x49, 0x0f, 0xa3, 0xdc,       -- btq %rbx, %r12 (both public -> cfTaint := pub)
    0x73, 0x01,                   -- jae +1 (checks CF only -> clean!)
    0x90,                         -- nop
    0xc3                          -- ret
  ]
  if ← runSailCtrl "sail/x86_btq_cf_after_call_clean"
      { symbol := "btq_clean", entryPc := 0x1000#64, pubRegs := [.rbx, .r12], secretRegs := [.rdi] }
      btqCleanBytes true then passed := passed + 1 else failed := failed + 1
  -- D6. Negative control: btq on secret operand -> jae MUST FAIL with secret-branch!
  let btqSecretBytes := ByteArray.mk #[
    0x48, 0x0f, 0xa3, 0xfa, -- btq %rdi, %rdx (%rdi secret -> cfTaint := sec)
    0x73, 0x01,             -- jae +1
    0x90,
    0xc3
  ]
  if ← runSailCtrl "sail/x86_btq_secret_cf_fail"
      { symbol := "btq_sec", entryPc := 0x1000#64, pubRegs := [.rdx], secretRegs := [.rdi] }
      btqSecretBytes false ["secret-branch"] then passed := passed + 1 else failed := failed + 1
  -- D7. Negative control: public btq after call does NOT clear ZF, so je MUST STILL FAIL!
  let btqStaleZfBytes := ByteArray.mk #[
    0xe8, 0xfb, 0x0f, 0x00, 0x00, -- call 0x2000 (taints flagsTaint & cfTaint, preserves %rbx/%r12)
    0x49, 0x0f, 0xa3, 0xdc,       -- btq %rbx, %r12 (clears cfTaint only; flagsTaint stays sec!)
    0x74, 0x01,                   -- je +1 (checks ZF -> secret-branch!)
    0x90,
    0xc3
  ]
  if ← runSailCtrl "sail/x86_btq_stale_zf_fail"
      { symbol := "btq_stale_zf", entryPc := 0x1000#64, pubRegs := [.rbx, .r12], secretRegs := [.rdi] }
      btqStaleZfBytes false ["secret-branch"] then passed := passed + 1 else failed := failed + 1
  return (passed, failed)

/-! ## Raw-Byte ARM64 Mach-O & ICF Folding Self-Tests (Issue #10) -/

private def pushFixed16 (bs : ByteArray) (s : String) : ByteArray :=
  let raw := s.toList.take 16
  let b1 := raw.foldl (fun acc c => acc.push (UInt8.ofNat c.toNat)) bs
  pushZeros b1 (16 - raw.length)

private def pushWordsLE (bs : ByteArray) (ws : List Nat) : ByteArray :=
  ws.foldl pushU32LE bs

/-- Build a minimal linked 64-bit ARM64 Mach-O executable (`MH_EXECUTE`) containing
    `__TEXT,__text`, `__TEXT,__stubs` (`_free`), `LC_SYMTAB` (including ICF-folded
    alias pairs at identical addresses), and `LC_DYSYMTAB`, with real AArch64 machine words. -/
private def mkSyntheticMachO64Arm64Exec : ByteArray :=
  let textAddr : Nat := 0x100004000
  -- fn0 (+0x00, 20 B): _bc_arm64_ct_select (sbfx, and, bic, orr, ret)
  let w0 : List Nat := [0x93400008, 0x8a010109, 0x8a280048, 0xaa080120, 0xd65f03c0]
  -- fn1 (+0x14, 20 B): _bc_arm64_wipe_free (4x str xzr, [x0, #0..24]; b stub_free at +0x100)
  -- At pc = textAddr + 0x24, stub_free = textAddr + 0x100 => delta = +0xdc = 55 * 4 => b = 0x14000037
  let w1 : List Nat := [0xf900001f, 0xf900041f, 0xf900081f, 0xf9000c1f, 0x14000037]
  -- fn2 (+0x28, 32 B): _bc_arm64_mut_branch (ldr x8,[x0]; ldr x9,[x1]; cmp x8,x9; b.ne +12; movz x0,#1; ret; movz x0,#0; ret)
  let w2 : List Nat := [0xf9400008, 0xf9400029, 0xeb09011f, 0x54000061, 0xd2800020, 0xd65f03c0, 0xd2800000, 0xd65f03c0]
  -- fn3 (+0x48, 8 B): _bc_arm64_mut_udiv (udiv x0, x0, x1; ret)
  let w3 : List Nat := [0x9ac10800, 0xd65f03c0]
  -- fn4 (+0x50, 8 B): _bc_arm64_mut_ldadd (ldadd x1, x2, [x0]; ret)
  let w4 : List Nat := [0xf8210002, 0xd65f03c0]
  -- fn5 (+0x58, 16 B): _bc_arm64_mut_spill (sub sp, sp, #16; str x0, [sp]; add sp, sp, #16; ret)
  let w5 : List Nat := [0xd10043ff, 0xf90003e0, 0x910043ff, 0xd65f03c0]
  -- fn6 (+0x68, 8 B): ICF-folded CLEAN pair (_bc_icf_clean_a & _bc_icf_clean_b at same addr): eor x0, x0, x1; ret
  let w6 : List Nat := [0xca010000, 0xd65f03c0]
  -- fn7 (+0x70, 12 B): ICF-folded LEAKY pair (_bc_icf_leak_a & _bc_icf_leak_b at same addr): cbz x1, +8; eor x0, x0, x0; ret
  let w7 : List Nat := [0xb4000041, 0xca000000, 0xd65f03c0]
  -- fn8 (+0x7c, 16 B): _bc_arm64_mut_scvtf_fcmp (scvtf d0, x0; fcmp d0, #0.0; b.eq +8; ret) — MUST FAIL CLOSED!
  let w8 : List Nat := [0x9e620000, 0x1e602008, 0x54000040, 0xd65f03c0]
  -- fn9 (+0x8c, 8 B): _bc_arm64_mut_prfm_sec (prfm pldl1keep, [x0, x1]; ret) — MUST FAIL (secret-addr + unmodelled)!
  let w9 : List Nat := [0xf8a16800, 0xd65f03c0]
  let codeBytes0 := pushWordsLE ByteArray.empty (w0 ++ w1 ++ w2 ++ w3 ++ w4 ++ w5 ++ w6 ++ w7 ++ w8 ++ w9)
  -- Pad __text to 0x100 bytes so __stubs starts cleanly at textAddr + 0x100
  let textPad := 0x100 - codeBytes0.size
  let textBytes := pushZeros codeBytes0 textPad
  let stubAddr := textAddr + 0x100
  let stubBytes := pushWordsLE ByteArray.empty [0xd503201f, 0xd503201f, 0xd65f03c0] -- 12 B stub
  -- Layout:
  --   0..32     : mach_header_64 (ncmds=3)
  --   32..264   : LC_SEGMENT_64 (72 + 2*80 = 232 B)
  --   264..288  : LC_SYMTAB (24 B)
  --   288..368  : LC_DYSYMTAB (80 B)
  --   368..624  : __text (256 B)
  --   624..636  : __stubs (12 B)
  --   636..640  : pad (4 B)
  --   640..     : nlist_64 table (11 symbols * 16 = 176 B)
  --   816..820  : indirect sym table (1 * 4 = 4 B)
  --   820..     : string table
  let segCmdSize := 72 + 2 * 80
  let sizeofcmds := segCmdSize + 24 + 80
  let textOff := 32 + sizeofcmds
  let stubOff := textOff + textBytes.size
  let symOff := stubOff + stubBytes.size + 4
  let syms : List (String × Nat × Nat × Nat) := [
    -- (name, n_type, n_sect, n_value)
    ("_free",               0x01, 0, 0), -- idx 0: undefined external for __stubs
    ("_bc_arm64_ct_select", 0x0f, 1, textAddr + 0x00),
    ("_bc_arm64_wipe_free", 0x0f, 1, textAddr + 0x14),
    ("_bc_arm64_mut_branch",0x0f, 1, textAddr + 0x28),
    ("_bc_arm64_mut_udiv",  0x0f, 1, textAddr + 0x48),
    ("_bc_arm64_mut_ldadd", 0x0f, 1, textAddr + 0x50),
    ("_bc_arm64_mut_spill", 0x0f, 1, textAddr + 0x58),
    ("_bc_icf_clean_a",     0x0f, 1, textAddr + 0x68),
    ("_bc_icf_clean_b",     0x0f, 1, textAddr + 0x68), -- ICF alias at EXACT same address!
    ("_bc_icf_leak_a",           0x0f, 1, textAddr + 0x70),
    ("_bc_icf_leak_b",           0x0f, 1, textAddr + 0x70), -- ICF alias at EXACT same address!
    ("_bc_arm64_mut_scvtf_fcmp", 0x0f, 1, textAddr + 0x7c),
    ("_bc_arm64_mut_prfm_sec",   0x0f, 1, textAddr + 0x8c)
  ]
  let (strtab, strOffsets) := syms.foldl (fun (acc : ByteArray × List Nat) entry =>
    let off := acc.1.size
    let next := (pushAscii acc.1 entry.1).push 0
    (next, acc.2 ++ [off])) (ByteArray.mk #[0], [])
  let indOff := symOff + syms.length * 16
  let strOff := indOff + 4
  let b := mkSyntheticMachO64Header 0x0100000c 2 3 sizeofcmds
  -- LC_SEGMENT_64 (__TEXT)
  let b := pushU32LE b 0x19
  let b := pushU32LE b segCmdSize
  let b := pushFixed16 b "__TEXT"
  let b := pushU64LE b textAddr -- vmaddr
  let b := pushU64LE b 0x4000   -- vmsize
  let b := pushU64LE b 0        -- fileoff
  let b := pushU64LE b 0x1000   -- filesize
  let b := pushU32LE b 7        -- maxprot
  let b := pushU32LE b 5        -- initprot
  let b := pushU32LE b 2        -- nsects
  let b := pushU32LE b 0        -- flags
  -- Section 1: __text
  let b := pushFixed16 b "__text"
  let b := pushFixed16 b "__TEXT"
  let b := pushU64LE b textAddr
  let b := pushU64LE b textBytes.size
  let b := pushU32LE b textOff
  let b := pushU32LE b 2
  let b := pushU32LE b 0
  let b := pushU32LE b 0
  let b := pushU32LE b 0x80000400 -- S_ATTR_PURE_INSTRUCTIONS | S_ATTR_SOME_INSTRUCTIONS
  let b := pushU32LE b 0
  let b := pushU32LE b 0
  let b := pushU32LE b 0
  -- Section 2: __stubs
  let b := pushFixed16 b "__stubs"
  let b := pushFixed16 b "__TEXT"
  let b := pushU64LE b stubAddr
  let b := pushU64LE b stubBytes.size
  let b := pushU32LE b stubOff
  let b := pushU32LE b 2
  let b := pushU32LE b 0
  let b := pushU32LE b 0
  let b := pushU32LE b 0x80000408 -- S_SYMBOL_STUBS
  let b := pushU32LE b 0          -- indirectStart
  let b := pushU32LE b 12         -- stride
  let b := pushU32LE b 0
  -- LC_SYMTAB
  let b := pushU32LE b 0x02
  let b := pushU32LE b 24
  let b := pushU32LE b symOff
  let b := pushU32LE b syms.length
  let b := pushU32LE b strOff
  let b := pushU32LE b strtab.size
  -- LC_DYSYMTAB
  let b := pushU32LE b 0x0b
  let b := pushU32LE b 80
  let b := pushZeros b 48
  let b := pushU32LE b indOff
  let b := pushU32LE b 1
  let b := pushZeros b 16
  -- Section payloads + padding
  let b := b ++ textBytes ++ stubBytes ++ pushZeros ByteArray.empty 4
  -- nlist_64 entries
  let b := (syms.zip strOffsets).foldl (fun acc ((_, nType, nSect, nVal), sOff) =>
    let a := pushU32LE acc sOff
    let a := a.push (UInt8.ofNat nType)
    let a := a.push (UInt8.ofNat nSect)
    let a := pushU16LE a 0
    pushU64LE a nVal) b
  -- Indirect symbol table: stub 0 -> symIdx 0 ("_free")
  let b := pushU32LE b 0
  b ++ strtab

private def hasIcfRegRoleConflict (isa : Isa) (aliases : List SymbolSpec) : Bool :=
  aliases.any fun s1 =>
    s1.objShapes.any fun o =>
      let no := isa.normalizeReg o.reg
      aliases.any fun s2 => s2.secretRegs.any (fun r => isa.normalizeReg r == no)

private def mergeAuditReports (primary : SymbolSpec) (reps : List AuditReport) : AuditReport :=
  match reps with
  | [] => {
      symbol := primary.symbol, isa := .arm64, tier := primary.tier, instrCount := 0,
      secretBranches := 0, secretAddrs := 0, secretShiftCounts := 0, nonDoitOps := [],
      secretSpillStores := 0, liveSecretSlotsAtCall := 0, unwipedSecretSlotsAtRet := 0,
      zeroStoresBeforeFree := 0, expectWipeBytes := primary.expectWipeBytes,
      assertCalls := [], outlinedCalls := [], violations := []
    }
  | r0 :: rest =>
    rest.foldl (fun acc r =>
      let newViols := r.violations.filter (fun v => !acc.violations.contains v)
      {
        acc with
        secretBranches := acc.secretBranches + r.secretBranches
        secretAddrs := acc.secretAddrs + r.secretAddrs
        secretShiftCounts := acc.secretShiftCounts + r.secretShiftCounts
        nonDoitOps := acc.nonDoitOps ++ r.nonDoitOps
        secretSpillStores := acc.secretSpillStores + r.secretSpillStores
        liveSecretSlotsAtCall := max acc.liveSecretSlotsAtCall r.liveSecretSlotsAtCall
        unwipedSecretSlotsAtRet := max acc.unwipedSecretSlotsAtRet r.unwipedSecretSlotsAtRet
        zeroStoresBeforeFree := min acc.zeroStoresBeforeFree r.zeroStoresBeforeFree
        assertCalls := acc.assertCalls ++ r.assertCalls
        outlinedCalls := acc.outlinedCalls ++ r.outlinedCalls
        violations := acc.violations ++ newViols
      }) r0

/-- Audit one ARM64 `FnIR` under ICF-folded alias specs soundly: always audits under the
    union of all aliased specs (`mergeIcfSpecs`), and when two aliases assign conflicting
    scalar-vs-object roles to the same register, also audits under each alias individually
    and requires ALL to pass. -/
private def auditArm64WithIcf (spec : SymbolSpec) (aliases : List SymbolSpec)
    (fn : FnIR) (secretObjRetTargets : List String := []) : AuditReport :=
  let effective := mergeIcfSpecs .arm64 spec.symbol aliases
  let rMerged := auditFn .arm64 effective fn secretObjRetTargets
  if aliases.length > 1 && hasIcfRegRoleConflict .arm64 aliases then
    let extra := aliases.map (fun a => auditFn .arm64 { a with symbol := spec.symbol } fn secretObjRetTargets)
    mergeAuditReports spec (rMerged :: extra)
  else
    rMerged

private def runMachOArm64SelfTests : IO (Nat × Nat) := do
  let mut passed : Nat := 0
  let mut failed : Nat := 0
  match parseMachO64Arm64 (mkSyntheticMachO64Header 0x0100000c 1 0 0) with
  | .error e =>
    if (e.splitOn "MH_OBJECT").length > 1 then
      IO.println s!"  [PASS] {padRight "arm64_raw/refuse_mh_object" 34} REFUSED — {e}"
      passed := passed + 1
    else
      IO.println s!"  [FAIL] {padRight "arm64_raw/refuse_mh_object" 34} unexpected error: {e}"
      failed := failed + 1
  | .ok _ =>
    IO.println s!"  [FAIL] {padRight "arm64_raw/refuse_mh_object" 34} unexpectedly accepted MH_OBJECT"
    failed := failed + 1
  match parseMachO64Arm64 mkSyntheticMachO64Arm64Exec with
  | .error e =>
    IO.println s!"  [FAIL] {padRight "arm64_raw/parse_macho64" 34} parseMachO64Arm64 failed: {e}"
    failed := failed + 1
  | .ok img =>
    let runCase (name : String) (spec : SymbolSpec) (aliases : List SymbolSpec)
        (expectClean : Bool) (expectedKinds : List String := []) : IO Bool := do
      match img.decodeSymbol spec.symbol with
      | .error e =>
        IO.println s!"  [FAIL] {padRight name 34} decode failed: {e}"
        return false
      | .ok (_, fn) =>
        let rep := auditArm64WithIcf spec aliases fn
        let ok :=
          if expectClean then rep.isClean
          else !rep.isClean && expectedKinds.all (fun k => rep.findingKinds.contains k)
        if ok then
          let tag := if rep.isClean then s!"CLEAN ({rep.instrCount} insns)" else s!"CAUGHT {rep.findingKinds}"
          IO.println s!"  [PASS] {padRight name 34} {tag}"
          return true
        else
          IO.println s!"  [FAIL] {padRight name 34} clean={rep.isClean} kinds={rep.findingKinds} viols={repr rep.violations}"
          return false
    let sCtSelect : SymbolSpec := { symbol := "bc_arm64_ct_select", secretRegs := ["x0", "x1", "x2"] }
    let sWipeFree : SymbolSpec := { symbol := "bc_arm64_wipe_free", objShapes := [{ reg := "x0" }], expectWipeBytes := 32 }
    let sMutBranch : SymbolSpec := { symbol := "bc_arm64_mut_branch", objShapes := [{ reg := "x0" }, { reg := "x1" }] }
    let sMutUdiv : SymbolSpec := { symbol := "bc_arm64_mut_udiv", secretRegs := ["x0", "x1"] }
    let sMutLdadd : SymbolSpec := { symbol := "bc_arm64_mut_ldadd", objShapes := [{ reg := "x0" }], pubRegs := ["x1"] }
    let sMutSpill : SymbolSpec := { symbol := "bc_arm64_mut_spill", secretRegs := ["x0"] }
    let sIcfCleanA : SymbolSpec := { symbol := "bc_icf_clean_a", secretRegs := ["x0"], pubRegs := ["x1"] }
    let sIcfCleanB : SymbolSpec := { symbol := "bc_icf_clean_b", pubRegs := ["x0"], secretRegs := ["x1"] }
    let sIcfLeakA : SymbolSpec := { symbol := "bc_icf_leak_a", secretRegs := ["x0"], pubRegs := ["x1"] }
    let sIcfLeakB : SymbolSpec := { symbol := "bc_icf_leak_b", pubRegs := ["x0"], secretRegs := ["x1"] }
    let sMutScvtfFcmp : SymbolSpec := { symbol := "bc_arm64_mut_scvtf_fcmp", secretRegs := ["x0"] }
    let sMutPrfmSec : SymbolSpec := { symbol := "bc_arm64_mut_prfm_sec", objShapes := [{ reg := "x0" }], secretRegs := ["x1"] }
    let cases : List (String × SymbolSpec × List SymbolSpec × Bool × List String) := [
      ("arm64_raw/clean_ct_select",      sCtSelect,     [sCtSelect],              true,  []),
      ("arm64_raw/clean_wipe_free",      sWipeFree,     [sWipeFree],              true,  []),
      ("arm64_raw/mut_secret_branch",    sMutBranch,    [sMutBranch],             false, ["secret-branch"]),
      ("arm64_raw/mut_non_dit_udiv",     sMutUdiv,      [sMutUdiv],               false, ["non-doit"]),
      ("arm64_raw/mut_non_dit_ldadd",    sMutLdadd,     [sMutLdadd],              false, ["non-doit"]),
      ("arm64_raw/mut_unwiped_spill",    sMutSpill,     [sMutSpill],              false, ["unwiped-stack-spill"]),
      ("arm64_raw/icf_folded_clean",     sIcfCleanA,    [sIcfCleanA, sIcfCleanB], true,  []),
      ("arm64_raw/icf_folded_leak",      sIcfLeakA,     [sIcfLeakA, sIcfLeakB],   false, ["secret-branch"]),
      ("arm64_raw/mut_scvtf_fcmp_fail",  sMutScvtfFcmp, [sMutScvtfFcmp],          false, ["unmodelled-instruction"]),
      ("arm64_raw/mut_secret_prfm_fail", sMutPrfmSec,   [sMutPrfmSec],            false, ["secret-addr", "unmodelled-instruction"])
    ]
    for (nm, sp, als, expClean, expKinds) in cases do
      if ← runCase nm sp als expClean expKinds then passed := passed + 1 else failed := failed + 1
  return (passed, failed)

private def runSelfTest : IO UInt32 := do
  IO.println "lean-bincheck self-test (x86-64 DOIT + ARM64 DIT + vendor lists + shifts + residue + Mach-O)"
  IO.println "--------------------------------------------------------------------------------"
  let mut passed : Nat := 0
  let mut failed : Nat := 0
  -- 1. Manifest JSON round-trip test
  let sampleManifest : SecretManifest := {
    isa := .arm64
    symbols := [
      {
        symbol := "bc_wipe_explicit",
        secretRegs := ["arg0"],
        pubRegs := ["arg1"],
        objShapes := [{ reg := "arg0" }],
        expectWipeBytes := 32,
        tier := .fast,
        expectClean := true
      }
    ]
  }
  match parseManifest sampleManifest.renderJson with
  | .ok parsed =>
    if parsed == sampleManifest then
      IO.println s!"  [PASS] {padRight "manifest/json_roundtrip" 34} CLEAN"
      passed := passed + 1
    else
      IO.println s!"  [FAIL] {padRight "manifest/json_roundtrip" 34} round-trip mismatch"
      failed := failed + 1
  | .error e =>
    IO.println s!"  [FAIL] {padRight "manifest/json_roundtrip" 34} parse error: {e}"
    failed := failed + 1
  let legacyObjShapeJson :=
    "{\"isa\":\"arm64\",\"symbols\":[{\"symbol\":\"f\",\"objShapes\":[{\"reg\":\"arg0\",\"sizeBytes\":32,\"secretOffsets\":[0]}]}]}"
  match parseManifest legacyObjShapeJson with
  | .error _ =>
    IO.println s!"  [PASS] {padRight "manifest/reject_unused_objshape" 34} FAIL (rejected)"
    passed := passed + 1
  | .ok _ =>
    IO.println s!"  [FAIL] {padRight "manifest/reject_unused_objshape" 34} accepted unused sizeBytes/secretOffsets"
    failed := failed + 1

  -- 2. Saved vendor DOIT/DIT allowlist sync verification
  let (vp, vf) ← runVendorListSelfTests
  passed := passed + vp
  failed := failed + vf

  -- 3. Binary container validation & Mach-O symbol-stub table parsing
  let (bp, bf) ← runBinaryInspectorSelfTests
  passed := passed + bp
  failed := failed + bf

  -- 4. Static ISA positive & negative controls (including Mach-O stub resolution)
  for tc in selfTestCases do
    let fns := (parseObjdump tc.isa tc.disasm).map (resolveFnStubs tc.stubs)
    match findSymbolFn fns tc.spec.symbol with
    | none =>
      IO.println s!"  [FAIL] {padRight tc.name 34} symbol `{tc.spec.symbol}` not parsed"
      failed := failed + 1
    | some fn =>
      let spec' := { tc.spec with expectClean := tc.expectClean, expectedKinds := tc.expectedKinds }
      let rep := auditFn tc.isa spec' fn
      let (ok, status) := checkExpectation false spec' rep
      let verdict := if rep.isClean then "CLEAN" else "FAIL "
      if ok then
        IO.println s!"  [PASS] {padRight tc.name 34} {verdict} ({status}) — {summarizeReport spec' rep}"
        passed := passed + 1
      else
        IO.println s!"  [FAIL] {padRight tc.name 34} {verdict} ({status}) — {summarizeReport spec' rep}"
        failed := failed + 1

  -- 5. Sail raw-byte x86-64 decoder + ELF64 extractor + sound abstract analyzer (zero objdump)
  let (sp, sf) ← runSailSelfTests
  passed := passed + sp
  failed := failed + sf

  -- 6. Raw-byte ARM64 Mach-O decoder + ICF folding union (zero objdump)
  let (mp, mf) ← runMachOArm64SelfTests
  passed := passed + mp
  failed := failed + mf

  IO.println "--------------------------------------------------------------------------------"
  IO.println s!"Summary: {passed} passed, {failed} failed (total {passed + failed})"
  return if failed == 0 then 0 else 1

/-! ## Real Binary `audit` and Zero-`objdump` `sail-audit` Subcommands -/

private structure AuditCliOpts where
  manifestPath : Option String := none
  binaryPath   : Option String := none
  isaOverride  : Option Isa := none
  jsonOut      : Option String := none
  strict       : Bool := false
  useSail      : Bool := false

private def parseAuditArgs : List String → Except String AuditCliOpts
  | args => go args {}
where
  go : List String → AuditCliOpts → Except String AuditCliOpts
    | [], opts => .ok opts
    | "--manifest" :: p :: rest, opts => go rest { opts with manifestPath := some p }
    | "--binary" :: p :: rest, opts => go rest { opts with binaryPath := some p }
    | "--json" :: p :: rest, opts => go rest { opts with jsonOut := some p }
    | "--strict" :: rest, opts => go rest { opts with strict := true }
    | "--sail" :: rest, opts => go rest { opts with useSail := true }
    | "--isa" :: v :: rest, opts =>
      if v.toLower == "auto" then go rest { opts with isaOverride := none }
      else
        match Isa.ofString? v with
        | some isa => go rest { opts with isaOverride := some isa }
        | none     => .error s!"invalid --isa value '{v}' (expected auto|x86_64|arm64)"
    | flag :: _, _ => .error s!"unknown or incomplete argument '{flag}'"

private def runObjdump (binaryPath : String) : IO (Except String String) := do
  let tryCmd (cmd : String) (args : Array String) : IO (Option (UInt32 × String × String)) := do
    try
      let out ← IO.Process.output { cmd, args }
      return some (out.exitCode, out.stdout, out.stderr)
    catch _ =>
      return none
  match ← tryCmd "objdump" #["-d", binaryPath] with
  | some (0, stdout, _) => return .ok stdout
  | some (code, _, stderr) =>
    match ← tryCmd "llvm-objdump" #["-d", binaryPath] with
    | some (0, stdout, _) => return .ok stdout
    | _ => return .error s!"objdump -d failed (exit {code}): {stderr}"
  | none =>
    match ← tryCmd "llvm-objdump" #["-d", binaryPath] with
    | some (0, stdout, _) => return .ok stdout
    | some (code, _, stderr) => return .error s!"llvm-objdump -d failed (exit {code}): {stderr}"
    | none => return .error "neither `objdump` nor `llvm-objdump` was found on PATH"

private def runSailAuditMachOArm64 (opts : AuditCliOpts) (manifestPath binaryPath : String)
    (manifestText : String) (binaryBytes : ByteArray) : IO UInt32 := do
  let img ← match parseMachO64Arm64 binaryBytes with
    | .ok i    => pure i
    | .error e =>
      IO.eprintln s!"error: {binaryPath}: {e}"
      return 1
  let manifest ← match parseManifest manifestText .arm64 with
    | .ok m    => pure m
    | .error e =>
      IO.eprintln s!"error: failed to parse manifest '{manifestPath}': {e}"
      return 1

  IO.println s!"lean-bincheck sail-audit (raw Mach-O ARM64, zero objdump) | binary={binaryPath} | manifest={manifestPath}"
  IO.println "------------------------------------------------------------------------------------------------------------"
  IO.println s!"{padRight "SYMBOL" 28} {padRight "TIER" 11} {padRight "INSN" 6} {padRight "VERDICT" 8} {padRight "STATUS" 18} DETAILS"
  IO.println "------------------------------------------------------------------------------------------------------------"

  let mut anyFailure := false
  let mut cleanCount : Nat := 0
  let mut failCount : Nat := 0
  let mut jsonReports : List JsonVal := []
  let manifestObjRetSyms := (manifest.symbols.filter (fun s => s.expectClean && s.retIsObjPtr)).map (·.symbol)
  let resolvedSyms : List (SymbolSpec × Option Nat) :=
    manifest.symbols.map (fun s => (s, img.resolveSymbolAddr? s.symbol))

  for spec in manifest.symbols do
    let (rep, icfNames) : AuditReport × List String :=
      match img.decodeSymbol spec.symbol with
      | .error e =>
        let kind := if (e.splitOn "not found").length > 1 then "symbol-not-found" else "decode-error"
        ({
          symbol := spec.symbol, isa := .arm64, tier := spec.tier, instrCount := 0,
          secretBranches := 0, secretAddrs := 0, secretShiftCounts := 0, nonDoitOps := [],
          secretSpillStores := 0, liveSecretSlotsAtCall := 0, unwipedSecretSlotsAtRet := 0,
          zeroStoresBeforeFree := 0, expectWipeBytes := spec.expectWipeBytes,
          assertCalls := [], outlinedCalls := [],
          violations := [{ kind, addr := 0, mnemonic := "", detail := e }]
        }, [])
      | .ok (addr, fn) =>
        let aliases := resolvedSyms.filterMap (fun (s, a?) => if a? == some addr then some s else none)
        let icfOthers := (aliases.map (·.symbol)).filter (· != spec.symbol)
        (auditArm64WithIcf spec aliases fn manifestObjRetSyms, icfOthers)
    if rep.isClean then cleanCount := cleanCount + 1 else failCount := failCount + 1
    let (ok, status) := checkExpectation opts.strict spec rep
    if !ok then anyFailure := true
    let verdict := if rep.isClean then "CLEAN" else "FAIL"
    let icfTag := if icfNames.isEmpty then "" else s!" [ICF-union: {String.intercalate ", " icfNames}]"
    IO.println s!"{padRight spec.symbol 28} {padRight spec.tier.toString 11} {padRight (toString rep.instrCount) 6} {padRight verdict 8} {padRight status 18} {summarizeReport spec rep}{icfTag}"
    jsonReports := jsonReports ++ [reportToJson spec rep]

  IO.println "------------------------------------------------------------------------------------------------------------"
  IO.println s!"Audited {manifest.symbols.length} symbol(s) [raw-macho-arm64, zero objdump]: {cleanCount} CLEAN, {failCount} FAIL | overall: {if anyFailure then "FAILED" else "PASSED"}"

  if let some outPath := opts.jsonOut then
    let doc : JsonVal := .jObj [
      ("engine", .jStr "raw-macho-arm64"),
      ("isa", .jStr "arm64"),
      ("binary", .jStr binaryPath),
      ("manifest", .jStr manifestPath),
      ("passed", .jBool (!anyFailure)),
      ("results", .jArr jsonReports)
    ]
    IO.FS.writeFile outPath (doc.render ++ "\n")

  return if anyFailure then 1 else 0

private def runSailAuditOpts (opts : AuditCliOpts) : IO UInt32 := do
  let some manifestPath := opts.manifestPath
    | IO.eprintln "error: missing required --manifest <path>"
      return 1
  let some binaryPath := opts.binaryPath
    | IO.eprintln "error: missing required --binary <path>"
      return 1
  let manifestText ← IO.FS.readFile manifestPath
  let binaryBytes ←
    try
      IO.FS.readBinFile binaryPath
    catch e =>
      IO.eprintln s!"error: failed to read binary '{binaryPath}': {e}"
      return 1
  let binInfo ← match inspectBinary binaryBytes with
    | .ok info => pure info
    | .error e =>
      IO.eprintln s!"error: {binaryPath}: {e}"
      return 1
  if binInfo.format == .machO64 && binInfo.isa? == some .arm64 then
    if opts.isaOverride == some .x86_64 then
      IO.eprintln s!"error: --isa x86_64 does not match ARM64 Mach-O binary '{binaryPath}'"
      return 1
    return ← runSailAuditMachOArm64 opts manifestPath binaryPath manifestText binaryBytes
  if opts.isaOverride == some .arm64 then
    IO.eprintln s!"error: --isa arm64 does not match binary '{binaryPath}' (expected 64-bit ARM64 Mach-O)"
    return 1
  let img ← match parseElf64X86 binaryBytes with
    | .ok i    => pure i
    | .error e =>
      IO.eprintln s!"error: {binaryPath}: {e}"
      return 1
  let manifest ← match parseManifest manifestText .x86_64 with
    | .ok m    => pure m
    | .error e =>
      IO.eprintln s!"error: failed to parse manifest '{manifestPath}': {e}"
      return 1

  IO.println s!"lean-bincheck sail-audit (raw ELF64 x86-64, zero objdump) | binary={binaryPath} | manifest={manifestPath}"
  IO.println "------------------------------------------------------------------------------------------------------------"
  IO.println s!"{padRight "SYMBOL" 28} {padRight "TIER" 11} {padRight "INSN" 6} {padRight "VERDICT" 8} {padRight "STATUS" 18} DETAILS"
  IO.println "------------------------------------------------------------------------------------------------------------"

  let mut anyFailure := false
  let mut cleanCount : Nat := 0
  let mut failCount : Nat := 0
  let mut jsonReports : List JsonVal := []
  let manifestCleanSyms := (manifest.symbols.filter (·.expectClean)).map (·.symbol)
  let manifestObjRetSyms := (manifest.symbols.filter (fun s => s.expectClean && s.retIsObjPtr)).map (·.symbol)
  let resolvedElfSyms : List (SymbolSpec × Option Nat) :=
    manifest.symbols.map (fun s =>
      let a? := match img.decodeSymbol s.symbol with | .ok (pc, _) => some pc.toNat | .error _ => none
      (s, a?))

  for spec in manifest.symbols do
    let (rep, pfp, ops, pats) : (AuditReport × Bool × List String × List String) :=
      match img.decodeSymbol spec.symbol with
      | .error e =>
        let kind := if (e.splitOn "not found").length > 1 then "symbol-not-found" else "decode-error"
        ({
          symbol := spec.symbol, isa := .x86_64, tier := spec.tier, instrCount := 0,
          secretBranches := 0, secretAddrs := 0, secretShiftCounts := 0, nonDoitOps := [],
          secretSpillStores := 0, liveSecretSlotsAtCall := 0, unwipedSecretSlotsAtRet := 0,
          zeroStoresBeforeFree := 0, expectWipeBytes := spec.expectWipeBytes,
          assertCalls := [], outlinedCalls := [],
          violations := [{ kind, addr := 0, mnemonic := "", detail := e }]
        }, false, [], [])
      | .ok (entryPc, insns) =>
        let (ops, pats) := extractSailFingerprint insns
        let aliases := resolvedElfSyms.filterMap (fun (s, a?) => if a? == some entryPc.toNat then some s else none)
        let effectiveSpec := mergeIcfSpecs .x86_64 spec.symbol aliases
        match buildSailConfigFromSpec img manifestCleanSyms manifestObjRetSyms effectiveSpec entryPc with
        | .error e => ({
            symbol := spec.symbol, isa := .x86_64, tier := spec.tier, instrCount := insns.length,
            secretBranches := 0, secretAddrs := 0, secretShiftCounts := 0, nonDoitOps := [],
            secretSpillStores := 0, liveSecretSlotsAtCall := 0, unwipedSecretSlotsAtRet := 0,
            zeroStoresBeforeFree := 0, expectWipeBytes := spec.expectWipeBytes,
            assertCalls := [], outlinedCalls := [],
            violations := [{ kind := "config-error", addr := entryPc.toNat, mnemonic := "", detail := e }]
          }, false, ops, pats)
        | .ok cfg =>
          let srep := analyzeSailFn cfg insns
          let baseRep := sailReportToAuditReport effectiveSpec srep
          if aliases.length > 1 && hasIcfRegRoleConflict .x86_64 aliases then
            let (extraReps, allPfp) := aliases.foldl (fun (accReps, accPfp) a =>
              let aSpec := { a with symbol := spec.symbol }
              match buildSailConfigFromSpec img manifestCleanSyms manifestObjRetSyms aSpec entryPc with
              | .ok c =>
                let sr := analyzeSailFn c insns
                (accReps ++ [sailReportToAuditReport aSpec sr], accPfp && sr.postFixpointVerified)
              | .error e =>
                let errRep : AuditReport := {
                  symbol := spec.symbol, isa := .x86_64, tier := spec.tier, instrCount := insns.length,
                  secretBranches := 0, secretAddrs := 0, secretShiftCounts := 0, nonDoitOps := [],
                  secretSpillStores := 0, liveSecretSlotsAtCall := 0, unwipedSecretSlotsAtRet := 0,
                  zeroStoresBeforeFree := 0, expectWipeBytes := spec.expectWipeBytes,
                  assertCalls := [], outlinedCalls := [],
                  violations := [{ kind := "config-error", addr := entryPc.toNat, mnemonic := "", detail := e }]
                }
                (accReps ++ [errRep], false)) ([baseRep], srep.postFixpointVerified)
            (mergeAuditReports spec extraReps, allPfp, ops, pats)
          else
            (baseRep, srep.postFixpointVerified, ops, pats)
    if rep.isClean then cleanCount := cleanCount + 1 else failCount := failCount + 1
    let (ok, status) := checkExpectation opts.strict spec rep
    if !ok then anyFailure := true
    let verdict := if rep.isClean then "CLEAN" else "FAIL"
    IO.println s!"{padRight spec.symbol 28} {padRight spec.tier.toString 11} {padRight (toString rep.instrCount) 6} {padRight verdict 8} {padRight status 18} {summarizeReport spec rep}"
    jsonReports := jsonReports ++ [sailReportToJson spec rep pfp ops pats]

  IO.println "------------------------------------------------------------------------------------------------------------"
  IO.println s!"Audited {manifest.symbols.length} symbol(s) [sail-raw-x86_64, zero objdump]: {cleanCount} CLEAN, {failCount} FAIL | overall: {if anyFailure then "FAILED" else "PASSED"}"

  if let some outPath := opts.jsonOut then
    let doc : JsonVal := .jObj [
      ("engine", .jStr "sail-raw-x86_64"),
      ("isa", .jStr "x86_64"),
      ("binary", .jStr binaryPath),
      ("manifest", .jStr manifestPath),
      ("passed", .jBool (!anyFailure)),
      ("results", .jArr jsonReports)
    ]
    IO.FS.writeFile outPath (doc.render ++ "\n")

  return if anyFailure then 1 else 0

private def runAudit (args : List String) : IO UInt32 := do
  let opts ← match parseAuditArgs args with
    | .ok o    => pure o
    | .error e =>
      IO.eprintln s!"error: {e}"
      return 1
  if opts.useSail then
    return ← runSailAuditOpts opts
  let some manifestPath := opts.manifestPath
    | IO.eprintln "error: missing required --manifest <path>"
      return 1
  let some binaryPath := opts.binaryPath
    | IO.eprintln "error: missing required --binary <path>"
      return 1
  let manifestText ← IO.FS.readFile manifestPath
  let binaryBytes ←
    try
      IO.FS.readBinFile binaryPath
    catch e =>
      IO.eprintln s!"error: failed to read binary '{binaryPath}': {e}"
      return 1
  let binInfo ← match inspectBinary binaryBytes with
    | .ok info => pure info
    | .error e =>
      IO.eprintln s!"error: {binaryPath}: {e}"
      return 1
  let disasmText ← match ← runObjdump binaryPath with
    | .ok txt  => pure txt
    | .error e =>
      IO.eprintln s!"error: {e}"
      return 1
  let detectedIsa := binInfo.isa?.orElse (fun _ => detectIsaFromObjdump disasmText)
  let manifest ← match parseManifest manifestText (detectedIsa.getD .arm64) with
    | .ok m    => pure m
    | .error e =>
      IO.eprintln s!"error: failed to parse manifest '{manifestPath}': {e}"
      return 1
  let isa := opts.isaOverride.getD (detectedIsa.getD manifest.isa)
  let fns := (parseObjdump isa disasmText).map (resolveFnStubs binInfo.stubs)

  IO.println s!"lean-bincheck audit | isa={isa} | binary={binaryPath} | manifest={manifestPath}"
  IO.println "------------------------------------------------------------------------------------------------------------"
  IO.println s!"{padRight "SYMBOL" 22} {padRight "TIER" 11} {padRight "INSN" 6} {padRight "VERDICT" 8} {padRight "STATUS" 18} DETAILS"
  IO.println "------------------------------------------------------------------------------------------------------------"

  let mut anyFailure := false
  let mut cleanCount : Nat := 0
  let mut failCount : Nat := 0
  let mut jsonReports : List JsonVal := []

  let manifestObjRetSyms := (manifest.symbols.filter (fun s => s.expectClean && s.retIsObjPtr)).map (·.symbol)
  let resolveSymAddr (nm : String) : Option Nat :=
    let stripU (s : String) : String := if s.startsWith "_" then (s.drop 1).toString else s
    match binInfo.symAddrs.find? (fun p => p.1 == nm || p.1 == "_" ++ nm || stripU p.1 == stripU nm) with
    | some (_, a) => some a
    | none => (findSymbolFn fns nm).bind (fun fn => fn.instrs.head?.map Instr.addr)
  let resolvedAuditSyms := manifest.symbols.map (fun s => (s, resolveSymAddr s.symbol))
  let findFnWithIcf (nm : String) : Option FnIR :=
    match findSymbolFn fns nm with
    | some fn => some fn
    | none =>
      match resolveSymAddr nm with
      | some addr => fns.find? (fun fn => fn.instrs.head?.map Instr.addr == some addr)
      | none      => none

  for spec in manifest.symbols do
    let rep : AuditReport :=
      match findFnWithIcf spec.symbol with
      | some fn =>
        let fnAddr? := fn.instrs.head?.map Instr.addr
        let aliases : List SymbolSpec := match fnAddr? with
          | some addr => resolvedAuditSyms.filterMap (fun (s, a?) => if a? == some addr then some s else none)
          | none      => [spec]
        let effective := mergeIcfSpecs isa spec.symbol aliases
        let rMerged := auditFn isa effective fn manifestObjRetSyms
        if aliases.length > 1 && hasIcfRegRoleConflict isa aliases then
          let extra := aliases.map (fun a => auditFn isa { a with symbol := spec.symbol } fn manifestObjRetSyms)
          mergeAuditReports spec (rMerged :: extra)
        else
          rMerged
      | none => {
          symbol := spec.symbol, isa, tier := spec.tier, instrCount := 0,
          secretBranches := 0, secretAddrs := 0, secretShiftCounts := 0, nonDoitOps := [],
          secretSpillStores := 0, liveSecretSlotsAtCall := 0, unwipedSecretSlotsAtRet := 0,
          zeroStoresBeforeFree := 0, expectWipeBytes := spec.expectWipeBytes,
          assertCalls := [], outlinedCalls := [],
          violations := [{
            kind := "symbol-not-found", addr := 0, mnemonic := "",
            detail := s!"symbol `{spec.symbol}` not found in disassembly"
          }]
        }
    if rep.isClean then cleanCount := cleanCount + 1 else failCount := failCount + 1
    let (ok, status) := checkExpectation opts.strict spec rep
    if !ok then anyFailure := true
    let verdict := if rep.isClean then "CLEAN" else "FAIL"
    IO.println s!"{padRight spec.symbol 22} {padRight spec.tier.toString 11} {padRight (toString rep.instrCount) 6} {padRight verdict 8} {padRight status 18} {summarizeReport spec rep}"
    jsonReports := jsonReports ++ [reportToJson spec rep]

  IO.println "------------------------------------------------------------------------------------------------------------"
  IO.println s!"Audited {manifest.symbols.length} symbol(s): {cleanCount} CLEAN, {failCount} FAIL | overall: {if anyFailure then "FAILED" else "PASSED"}"

  if let some outPath := opts.jsonOut then
    let doc : JsonVal := .jObj [
      ("isa", .jStr isa.toString),
      ("binary", .jStr binaryPath),
      ("manifest", .jStr manifestPath),
      ("passed", .jBool (!anyFailure)),
      ("results", .jArr jsonReports)
    ]
    IO.FS.writeFile outPath (doc.render ++ "\n")

  return if anyFailure then 1 else 0

/-! ## Differential Fuzzing Concrete Execution CLI (`sail-exec`) -/

private def formatHexPad (n : Nat) (width : Nat) : String :=
  let digits := "0123456789abcdef".toList.toArray
  let rec go : Nat → Nat → List Char → List Char
    | 0, _, acc => acc
    | rem + 1, v, acc =>
      let d := v % 16
      go rem (v / 16) (digits[d]?.getD '0' :: acc)
  "0x" ++ String.ofList (go width n [])

private def formatByteHexNoPrefix (b : BitVec 8) : String :=
  let digits := "0123456789abcdef".toList.toArray
  let v := b.toNat
  String.ofList [digits[(v / 16) % 16]?.getD '0', digits[v % 16]?.getD '0']

private def hexDigitVal? (c : Char) : Option Nat :=
  if '0' ≤ c && c ≤ '9' then some (c.toNat - '0'.toNat)
  else if 'a' ≤ c && c ≤ 'f' then some (10 + c.toNat - 'a'.toNat)
  else if 'A' ≤ c && c ≤ 'F' then some (10 + c.toNat - 'A'.toNat)
  else none

private def parseHexBytes (s : String) : Except String ByteArray := do
  let s0 := s.trimAscii.toString
  let s1 := if s0.startsWith "0x" || s0.startsWith "0X" then (s0.drop 2).toString else s0
  let nibbles ← s1.toList.filter (fun c => c != ' ' && c != '\t' && c != '\n' && c != '\r' && c != '_')
    |>.mapM (fun c =>
      match hexDigitVal? c with
      | some v => .ok v
      | none   => .error s!"invalid hex character '{c}' in `{s}`")
  if nibbles.length % 2 != 0 then
    .error s!"odd number of hex digits ({nibbles.length}) in `{s}`"
  let rec pairUp : List Nat → Array UInt8 → Array UInt8
    | a :: b :: rest, acc => pairUp rest (acc.push (UInt8.ofNat (a * 16 + b)))
    | _, acc => acc
  .ok (ByteArray.mk (pairUp nibbles #[]))

private def parseU64Str (s : String) : Except String (BitVec 64) := do
  let t := s.trimAscii.toString
  if t.startsWith "0x" || t.startsWith "0X" then
    let digits := (t.drop 2).toString.toList.filter (fun c => c != '_')
    if digits.isEmpty then .error s!"empty hex literal `{s}`"
    let mut acc : Nat := 0
    for c in digits do
      match hexDigitVal? c with
      | some v => acc := acc * 16 + v
      | none   => throw s!"invalid hex digit '{c}' in `{s}`"
    .ok (BitVec.ofNat 64 acc)
  else
    match t.toNat? with
    | some n => .ok (BitVec.ofNat 64 n)
    | none   => .error s!"invalid u64 string `{s}`"

private def parseU64Json : JsonVal → Except String (BitVec 64)
  | .jStr s => parseU64Str s
  | .jInt i => .ok (BitVec.ofInt 64 i)
  | v       => .error s!"expected hex/dec string or int for u64, got {v.render}"

private def jsonField? (fs : List (String × JsonVal)) (k : String) : Option JsonVal :=
  (fs.find? (fun p => p.1 == k)).map (·.2)

private def parseBoolField (fs : List (String × JsonVal)) (k : String) (dflt : Bool := false) :
    Except String Bool :=
  match jsonField? fs k with
  | none           => .ok dflt
  | some (.jBool b) => .ok b
  | some v         => .error s!"expected boolean for `{k}`, got {v.render}"

private def execSailCaseJson (v : JsonVal) : Except String JsonVal := do
  let fs ← match v with
    | .jObj fs => .ok fs
    | _        => .error "sail-exec case must be a JSON object"
  let caseId : Option String :=
    match jsonField? fs "id" with
    | some (.jStr s) => some s
    | some (.jInt n) => some (toString n)
    | _              => none
  let bytesHex ← match jsonField? fs "bytesHex" with
    | some (.jStr s) => .ok s
    | _              => .error "missing required string field `bytesHex`"
  let rawBytes ← parseHexBytes bytesHex
  let basePc ← match jsonField? fs "basePc" with
    | some jv => parseU64Json jv
    | none    => .ok 0x1000#64
  let stepsOpt : Option Nat ← match jsonField? fs "steps" with
    | none           => .ok none
    | some (.jInt n) =>
      if n < 0 then .error s!"negative `steps` ({n})" else .ok (some n.toNat)
    | some v         => .error s!"expected integer for `steps`, got {v.render}"
  let mut regMap : X86Reg → BitVec 64 := fun _ => 0#64
  match jsonField? fs "regs" with
  | none => pure ()
  | some (.jObj rfs) =>
    for (rk, rv) in rfs do
      let some reg := X86Reg.ofString? rk
        | throw s!"unknown x86-64 register `{rk}` in `regs`"
      let val ← parseU64Json rv
      regMap := writeRegW regMap .w64 reg val
  | some other => throw s!"expected object for `regs`, got {other.render}"
  let flags : RFlags ← match jsonField? fs "flags" with
    | none => .ok {}
    | some (.jObj ffs) => do
      let cf  ← parseBoolField ffs "cf" false
      let zf  ← parseBoolField ffs "zf" false
      let sf  ← parseBoolField ffs "sf" false
      let of_ ← parseBoolField ffs "of" false
      .ok { cf, zf, sf, of_ }
    | some other => .error s!"expected object for `flags`, got {other.render}"
  let mut memFn : BitVec 64 → BitVec 8 := fun _ => 0#8
  let mut initMemRegions : List (BitVec 64 × Nat) := []
  match jsonField? fs "mem" with
  | none => pure ()
  | some (.jArr items) =>
    for item in items do
      let mfs ← match item with
        | .jObj mfs => .ok mfs
        | _         => throw "each `mem` entry must be a JSON object"
      let mAddr ← match jsonField? mfs "addr" with
        | some jv => parseU64Json jv
        | none    => throw "missing `addr` in `mem` entry"
      let mHex ← match jsonField? mfs "bytesHex" with
        | some (.jStr s) => .ok s
        | _              => throw "missing `bytesHex` in `mem` entry"
      let mBytes ← parseHexBytes mHex
      initMemRegions := initMemRegions ++ [(mAddr, mBytes.size)]
      for i in [0:mBytes.size] do
        if h : i < mBytes.size then
          let b := BitVec.ofNat 8 mBytes[i].toNat
          memFn := writeByte memFn (mAddr + BitVec.ofNat 64 i) b
  | some other => throw s!"expected array for `mem`, got {other.render}"
  let idFields : List (String × JsonVal) :=
    match caseId with | some s => [("id", .jStr s)] | none => []
  match decodeBytesX86 rawBytes basePc with
  | .error e =>
    return .jObj (idFields ++ [("ok", .jBool false), ("error", .jStr e)])
  | .ok insns =>
    let prog : Program := { fetch := fun pc => insns.find? (fun d => d.addr == pc) }
    let ext : ExtCallModel := { onAlloc := fun _ s => s, onCall := fun _ s => s }
    let st0 : ConcState := { pc := basePc, regs := regMap, flags, mem := memFn, halted := false }
    let fuel := stepsOpt.getD insns.length
    let (trace, stEnd) := execConc prog ext fuel st0
    let decodedJson := insns.map (fun di =>
      .jObj [
        ("addr", .jStr (formatHex di.addr.toNat)),
        ("len", .jInt (Int.ofNat di.len)),
        ("mnemonic", .jStr di.insn.mnemonic),
        ("opcodeTag", .jStr di.insn.opcodeTag),
        ("isDoit", .jBool di.insn.isDoit)
      ])
    let regsJson := .jObj (X86Reg.all.map (fun r =>
      (r.toString, .jStr (formatHexPad (stEnd.regs r).toNat 16))))
    let flagsJson := .jObj [
      ("cf", .jBool stEnd.flags.cf),
      ("zf", .jBool stEnd.flags.zf),
      ("sf", .jBool stEnd.flags.sf),
      ("of", .jBool stEnd.flags.of_)
    ]
    -- Collect all touched byte addresses (from trace memAddrs + initMemRegions) whose final byte changed
    let mut touchedAddrs : List (BitVec 64) := []
    for ev in trace do
      for (ea, sz) in ev.memAddrs do
        for i in [0:sz] do
          let a := ea + BitVec.ofNat 64 i
          if !touchedAddrs.contains a then
            touchedAddrs := touchedAddrs ++ [a]
    for (ma, sz) in initMemRegions do
      for i in [0:sz] do
        let a := ma + BitVec.ofNat 64 i
        if !touchedAddrs.contains a then
          touchedAddrs := touchedAddrs ++ [a]
    let memWritesJson := touchedAddrs.filterMap (fun a =>
      let finalB := stEnd.mem a
      if finalB != memFn a then
        some (.jObj [
          ("addr", .jStr (formatHexPad a.toNat 16)),
          ("byte", .jStr (formatHexPad finalB.toNat 2))
        ])
      else none)
    let memRegionsJson := initMemRegions.map (fun (ma, sz) =>
      let bs := readBytes stEnd.mem ma sz
      let hex := String.join (bs.map formatByteHexNoPrefix)
      .jObj [
        ("addr", .jStr (formatHexPad ma.toNat 16)),
        ("bytesHex", .jStr hex)
      ])
    return .jObj (idFields ++ [
      ("ok", .jBool true),
      ("decoded", .jArr decodedJson),
      ("stepsExecuted", .jInt (Int.ofNat trace.length)),
      ("pc", .jStr (formatHexPad stEnd.pc.toNat 16)),
      ("halted", .jBool stEnd.halted),
      ("regs", regsJson),
      ("flags", flagsJson),
      ("memWrites", .jArr memWritesJson),
      ("memRegions", .jArr memRegionsJson)
    ])

private structure SailExecCliOpts where
  inputPath  : Option String := none
  outputPath : Option String := none
  jsonl      : Bool := false

private def parseSailExecArgs : List String → Except String SailExecCliOpts
  | args => go args {}
where
  go : List String → SailExecCliOpts → Except String SailExecCliOpts
    | [], opts => .ok opts
    | "--input" :: p :: rest, opts  => go rest { opts with inputPath := some p }
    | "--output" :: p :: rest, opts => go rest { opts with outputPath := some p }
    | "--jsonl" :: rest, opts       => go rest { opts with jsonl := true }
    | flag :: _, _ => .error s!"unknown or incomplete argument '{flag}' for sail-exec"

private def runSailExec (args : List String) : IO UInt32 := do
  let opts ← match parseSailExecArgs args with
    | .ok o    => pure o
    | .error e =>
      IO.eprintln s!"error: {e}"
      return 1
  let inputText ← match opts.inputPath with
    | some p => IO.FS.readFile p
    | none   => do
      let stdin ← IO.getStdin
      stdin.readToEnd
  let outStr ←
    if opts.jsonl then
      let lines := (inputText.splitOn "\n").filter (fun l => !l.trimAscii.toString.isEmpty)
      let mut outLines : Array String := #[]
      for line in lines do
        match parseJson line with
        | .error e =>
          IO.eprintln s!"error: invalid JSONL line: {e}"
          return 1
        | .ok jv =>
          match execSailCaseJson jv with
          | .error e =>
            IO.eprintln s!"error: {e}"
            return 1
          | .ok res =>
            outLines := outLines.push res.render
      pure (String.intercalate "\n" outLines.toList ++ "\n")
    else
      match parseJson inputText with
      | .error e =>
        IO.eprintln s!"error: failed to parse JSON input: {e}"
        return 1
      | .ok (.jArr items) =>
        let mut results : Array JsonVal := #[]
        for item in items do
          match execSailCaseJson item with
          | .error e =>
            IO.eprintln s!"error: {e}"
            return 1
          | .ok res => results := results.push res
        pure ((JsonVal.jObj [("results", .jArr results.toList)]).render ++ "\n")
      | .ok (.jObj fs) =>
        match jsonField? fs "cases" with
        | some (.jArr items) =>
          let mut results : Array JsonVal := #[]
          for item in items do
            match execSailCaseJson item with
            | .error e =>
              IO.eprintln s!"error: {e}"
              return 1
            | .ok res => results := results.push res
          pure ((JsonVal.jObj [("results", .jArr results.toList)]).render ++ "\n")
        | some _ =>
          IO.eprintln "error: `cases` field must be a JSON array"
          return 1
        | none =>
          match execSailCaseJson (.jObj fs) with
          | .error e =>
            IO.eprintln s!"error: {e}"
            return 1
          | .ok res => pure (res.render ++ "\n")
      | .ok other =>
        IO.eprintln s!"error: expected JSON object or array, got {other.render}"
        return 1
  match opts.outputPath with
  | some p => IO.FS.writeFile p outStr
  | none   => IO.print outStr
  return 0

private def usage : String :=
  "Usage:\n" ++
  "  lean-bincheck self-test\n" ++
  "  lean-bincheck audit --manifest <path> --binary <path> [--isa auto|x86_64|arm64] [--sail] [--json <out>] [--strict]\n" ++
  "  lean-bincheck sail-audit --manifest <path> --binary <path> [--json <out>] [--strict]\n" ++
  "  lean-bincheck sail-exec [--input <file>] [--output <file>] [--jsonl]\n"

def binCheckMain (args : List String) : IO UInt32 := do
  match args with
  | ["self-test"] => runSelfTest
  | "audit" :: rest => runAudit rest
  | "sail-audit" :: rest =>
    match parseAuditArgs rest with
    | .ok o    => runSailAuditOpts { o with useSail := true }
    | .error e =>
      IO.eprintln s!"error: {e}"
      return 1
  | "sail-exec" :: rest => runSailExec rest
  | ["-h"] | ["--help"] | ["help"] =>
    IO.println usage
    return 0
  | _ =>
    IO.eprintln usage
    return 1

end Lean.Compiler.BinCheck
