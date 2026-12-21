# Lean++: this fork of Lean 4

`leanplusplus/lean4` is Lean 4 with the compiler additions LeanNative and lean-silicon use: `Lean.effectThen` and
`keepEffect` ([doc/dev/effect_then.md](doc/dev/effect_then.md)), `@[secret]` and the secret manifest
([doc/dev/secret.md](doc/dev/secret.md)), the ownership check on `@*` values ([doc/dev/uniqueness.md](doc/dev/uniqueness.md)),
and the `LeanBinCheck` library behind `lean-bincheck` (`src/Lean/Compiler/BinCheck`, its own library: `Lean` does not
import it).

## Upstream base

The first snapshot (259d89b53e) is upstream `leanprover/lean4` at
[1798f21af46b9a87eebd232bb797095b9bfdfa9e](https://github.com/leanprover/lean4/commit/1798f21af46b9a87eebd232bb797095b9bfdfa9e)
(2026-12-04, `src/CMakeLists.txt` version 4.38.0) plus the additions above: against that commit the snapshot
changes 626 files, 83,583 lines added and 725 removed. Update this section with each merge from upstream.

## Releases

A tag `v4.38.0-lnpp.<n>` on `main` makes a GitHub release with `lean 4.38.0-lnpp.<n>` for Linux x86_64, macOS
x86_64 and macOS aarch64, built the way upstream builds its releases (stage 2, githash stamped). The tag's
`<major>.<minor>.<patch>` must match `src/CMakeLists.txt`. elan installs one as `leanplusplus/lean4:v4.38.0-lnpp.<n>`,
which is what a `lean-toolchain` file names.

Any other tag still makes an unversioned build (`4.38.0-pre`), as upstream does for forks.

## CI

`ci.yml` is upstream's, with these differences for any repository other than `leanprover/lean4`:

| Build | Pull request | Push to `main` | Release tag |
|---|---|---|---|
| Linux x86_64 (`Linux release`) | build and test | build, test, rebootstrap | build, test, release |
| macOS aarch64 | build | build and test | build, test, release |
| macOS x86_64 | | build | build, release |

No Lake cache upload (the fork has no cache service), no Windows, Linux aarch64 or sanitizer builds (the
`fsanitize-ci` label still turns the sanitizers on), and no nightlies. The workflows that only work in
`leanprover/lean4` itself (stage0 and tool updates, nightly and PR releases, backports, triage, issue and PR
bots) are removed.
