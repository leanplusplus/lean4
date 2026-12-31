import Lake.Build.Common
import Lake.Config.LeanConfig

/-!
Unit tests for Lake's `@[secret]` C compiler flag target gating (`isX86_64CcTarget`,
`secretHardenedLeancArgs`) and post-link verification policy (`SecretAudit`).
-/

open Lake

-- `SecretAudit` parsing and precedence (`orPreferLeft` prefers target over package default).
#guard SecretAudit.ofString? "default" == some .default
#guard SecretAudit.ofString? "auto" == some .default
#guard SecretAudit.ofString? "warn" == some .default
#guard SecretAudit.ofString? "strict" == some .strict
#guard SecretAudit.ofString? "STRICT" == some .strict
#guard SecretAudit.ofString? "bogus" == none
#guard SecretAudit.orPreferLeft .default .strict == .strict
#guard SecretAudit.orPreferLeft .strict .default == .strict
#guard SecretAudit.orPreferLeft .default .default == .default

-- `-mno-implicit-float` is included on x86-64 and omitted on non-x86-64 (e.g. arm64).
#guard secretHardenedLeancArgs true ==
  #["-DNDEBUG", "-mno-implicit-float", "-fno-vectorize", "-fno-slp-vectorize"]
#guard secretHardenedLeancArgs false ==
  #["-DNDEBUG", "-fno-vectorize", "-fno-slp-vectorize"]
#guard !(secretHardenedLeancArgs false).contains "-mno-implicit-float"

-- Explicit `--target=` / `-target` / `-arch` flags override compiler name and host platform.
#guard isX86_64CcTarget "clang" #["--target=x86_64-unknown-linux-gnu"] == true
#guard isX86_64CcTarget "clang" #["--target=aarch64-apple-darwin"] == false
#guard isX86_64CcTarget "clang" #["-target", "x86_64-apple-darwin"] == true
#guard isX86_64CcTarget "clang" #["-target", "arm64-apple-macos14"] == false
#guard isX86_64CcTarget "clang" #["-arch", "x86_64"] == true
#guard isX86_64CcTarget "clang" #["-arch", "arm64"] == false
-- Last explicit target flag wins (matching Clang/GCC CLI semantics).
#guard isX86_64CcTarget "clang" #["--target=x86_64-unknown-linux-gnu", "--target=aarch64-linux-gnu"] == false
#guard isX86_64CcTarget "clang" #["-arch", "arm64", "-arch", "x86_64"] == true

-- Cross-compiler executable names are detected when no explicit target flag is present.
#guard isX86_64CcTarget "/opt/cross/bin/x86_64_elf_cc.py" #["-O3"] == true
#guard isX86_64CcTarget "/usr/bin/x86_64-linux-gnu-gcc" #["-O3"] == true
#guard isX86_64CcTarget "/usr/bin/aarch64-linux-gnu-gcc" #["-O3"] == false
-- Directory names containing `x86_64` must not fool `isX86_64CcTarget` when the compiler is `aarch64`.
#guard isX86_64CcTarget "/tmp/x86_64_host/bin/aarch64-linux-gnu-gcc" #["-O3"] == false

-- `isMachO64Arm64Binary` and `isElf64X86Binary` header classification (issue #10).
private def mkMachO64Hdr (cputype filetype : Nat) : ByteArray :=
  let pushU32 (b : ByteArray) (v : Nat) : ByteArray :=
    let b := b.push (UInt8.ofNat (v % 256))
    let b := b.push (UInt8.ofNat ((v / 256) % 256))
    let b := b.push (UInt8.ofNat ((v / 65536) % 256))
    b.push (UInt8.ofNat ((v / 16777216) % 256))
  let b := pushU32 ByteArray.empty 0xfeedfacf
  let b := pushU32 b cputype
  let b := pushU32 b 0
  pushU32 b filetype

#eval show IO Unit from do
  IO.FS.withTempDir fun dir => do
    let pExec := dir / "arm64_exec"
    let pDylib := dir / "arm64_dylib"
    let pObj := dir / "arm64_obj"
    let pX86Mach := dir / "x86_macho"
    let pTrunc := dir / "trunc"
    IO.FS.writeBinFile pExec (mkMachO64Hdr 0x0100000c 2)
    IO.FS.writeBinFile pDylib (mkMachO64Hdr 0x0100000c 6)
    IO.FS.writeBinFile pObj (mkMachO64Hdr 0x0100000c 1)
    IO.FS.writeBinFile pX86Mach (mkMachO64Hdr 0x01000007 2)
    IO.FS.writeBinFile pTrunc (ByteArray.mk #[0xcf, 0xfa, 0xed, 0xfe])
    assert! (← isMachO64Arm64Binary pExec)
    assert! (← isMachO64Arm64Binary pDylib)
    assert! !(← isMachO64Arm64Binary pObj)
    assert! !(← isMachO64Arm64Binary pX86Mach)
    assert! !(← isMachO64Arm64Binary pTrunc)
    assert! !(← isElf64X86Binary pExec)

-- `secretKeepSymbolLinkArgs`: every manifest `@[secret]` symbol is pinned with `-Wl,-u` (Mach-O adds
-- the leading `_`) so `-Wl,-dead_strip` cannot drop unreferenced secret symbols before `sail-audit`.
#eval show IO Unit from do
  let dir ← IO.FS.createTempDir
  let m1 := dir / "A.secret.json"
  let m2 := dir / "B.secret.json"
  IO.FS.writeFile m1 "{\"isa\":\"auto\",\"symbols\":[{\"symbol\":\"lp_pkg_Secret_selectBit\"},{\"symbol\":\"lp_pkg_Secret_ctEq4\"}]}"
  IO.FS.writeFile m2 "{\"isa\":\"auto\",\"symbols\":[{\"symbol\":\"lp_pkg_Secret_selectBit\"}]}"
  let res ← (secretKeepSymbolLinkArgs #[m1, m2, dir / "missing.secret.json"]).toBaseIO
  let some args := res | throw <| IO.userError "secretKeepSymbolLinkArgs failed"
  let pre := if System.Platform.isWindows then none
    else some (if System.Platform.isOSX then "_" else "")
  match pre with
  | none => unless args.isEmpty do throw <| IO.userError s!"expected no args on Windows, got {args}"
  | some p =>
    let expected := #[s!"-Wl,-u,{p}lp_pkg_Secret_selectBit", s!"-Wl,-u,{p}lp_pkg_Secret_ctEq4"]
    unless args == expected do throw <| IO.userError s!"unexpected keep args {args}"
  IO.FS.removeDirAll dir
