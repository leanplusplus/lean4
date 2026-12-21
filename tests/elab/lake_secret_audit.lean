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
