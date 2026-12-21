# `@[secret]`: constant-time checks and zeroization

This note describes `@[secret]`, layered on top of `@*` uniqueness (`doc/dev/uniqueness.md`) and
stack-allocated constructors (`StackAlloc.lean`).

`@[secret]` marks types and functions that hold secret data. The compiler checks in LCNF that
secrets do not steer branches or memory indices, keeps secret heap values uniquely owned so they
can be wiped when dropped, zeroes stack-allocated secrets before leaving scope, and can emit a
`.secret.json` manifest for post-link binary auditing.

Marks live in compiler side-tables and are removed before the kernel sees a declaration. Modules
that do not mention `@[secret]` or `SecretBuffer` skip the pass and emit the same C as before.

## 1. Surface syntax

### `@[secret]` on types

```lean
@[secret]
structure Fe where
  a0 : UInt64
  a1 : UInt64
  a2 : UInt64
  a3 : UInt64
```

`@[secret]` applies to non-polymorphic, non-empty structures and inductives whose fields are
fixed-width scalars, nullary enums, `SecretBuffer`, or other `@[secret]` types (including recursive
references), and to `opaque` types. It rejects polymorphic types, `Nat` and `Int`, function fields,
type aliases, and variable-capacity containers (`ByteArray`, `Array`, `String`, `FloatArray`,
`List`, `Subarray`), because a growing container can copy bytes and free the old buffer without
wiping it.

Marking a type `@[secret]` records it in `secretTypeExt` (`Secret/Basic.lean`) and registers it in
`NonDowngradeable` (`NonDowngradeable.lean`). Every user declaration that takes a `@[secret]` heap
type must mark the parameter `@*` (unique owner) or `@&` (non-escaping borrow, checked with
`Uniqueness.lendsAt`), and every returned `@[secret]` heap value must carry `@*`. Shared
reference-counted values of a `@[secret]` heap type are rejected at compile time.

### `@[secret]` on functions, `@pub`, and `declassify%`

```lean
@[secret]
def Fe.choose (m : UInt64) (a b : @& Fe) : @* Fe :=
  ⟨CT.select64 m a.a0 b.a0, CT.select64 m a.a1 b.a1,
   CT.select64 m a.a2 b.a2, CT.select64 m a.a3 b.a3⟩

@[secret]
def Fe.ctEq (a b : @& Fe) : Bool :=
  let d := (a.a0 ^^^ b.a0) ||| (a.a1 ^^^ b.a1) ||| (a.a2 ^^^ b.a2) ||| (a.a3 ^^^ b.a3)
  let z := declassify% "field equality verdict" (CT.isZero64 d)
  z == 1
```

Inside a `@[secret]` function, every parameter defaults to secret, including plain scalars like
`UInt64`. Parameters and return values that are public by design are written `@pub T` (for example,
a loop bound `(n : @pub Nat)`). Like `@*`, `@pub` is stored in a side-table (`secretSigExt`) and
stripped from the type stored in the environment, so type checking, tactics, and `#check` see `T`.
Literals and `SecretBuffer.size` are public without annotation.

`declassify% "reason" e` marks a point where a secret value becomes public. In the kernel it is the
identity; after the mono check it lowers to `CT.barrier64` on fixed-width unsigned words (direct on
`UInt64`, cast around `CT.barrier64` on `USize`, `UInt8`, `UInt16`, and `UInt32`) and direct
substitution on other types.

A function may also be marked `@[secret scrub]` (256 bytes) or `@[secret N]` (any positive byte
count, capped at 1024 bytes in `lean_scrub_stack`) to zero its stack frame on return.

## 2. `Init.Data.CT` and `SecretBuffer`

`src/Init/Data/CT.lean` defines the constant-time helpers and a fixed-capacity byte buffer. Because
`Init` is compiled by `stage0` before `@[secret]` and `@pub` exist, their secrecy contracts are
built into `Secret/Contract.lean` (`builtinSecretSig?`).

- `CT.barrier64 (x : UInt64) : UInt64 := x` is the identity in the kernel (`rfl`) and carries
  `@[never_extract, extern "lean_ct_barrier_u64"]`. In `lean.h` it lowers to an empty inline-asm
  register barrier (`"" : "+r"(x)`), keeping both LCNF simplification and the C compiler from
  folding masks back into branches.
- `CT.mask64`, `CT.select64`, and `CT.isZero64` are `@[inline]` bitwise helpers built on
  `CT.barrier64`.
- `SecretBuffer` is an external object with a fixed byte capacity set at allocation: `alloc`,
  `size`, `uget`, `uset`, `ctEq`, and `wipe`. Nothing ever reallocates its backing array. `uget`
  and `uset` require a public index inside `@[secret]` (and return `0` or do nothing if out of
  range), `uset` and `wipe` take and return `@* SecretBuffer`, and the runtime finalizer calls
  `lean_memzero_explicit` before freeing the buffer.

## 3. Mono-phase check (`Secret/Check.lean`)

The check runs at the end of the `.mono` phase, right after `Uniqueness.checkAndStrip` and before
`extractClosed` and `toImpure`. Batches that do not mention a `@[secret]` function, a `@[secret]`
type, or `SecretBuffer` skip it.

In a batch that contains a `@[secret]` function:

- `Simp/JpCases.lean` skips join-point case splitting so secret scrutinees are not split into
  branches.
- `ExtractClosed.lean` and `SimpleGroundExpr.lean` do not hoist `@[secret]` constructors or
  functions into persistent static globals.

For each checked batch, `Secret.checkAndStrip` does four things:

1. Checks `@*`/`@&` signatures on user declarations that mention `@[secret]` heap types and rejects
   duplicating local `@[secret]` heap values into unmarked containers or closures.
2. Runs taint analysis over every `@[secret]` function and any compiler-generated helper (loops,
   lifted lambdas, `_redArg` wrappers) it calls. Taint is `pub`, `sec`, or `ctor tagSec fields`
   (depth-capped at 4). Recursive helpers iterate to a fixed point and are tagged in `secretFnExt`
   with their inferred `@pub` parameter flags (`secretHelperParamPubExt`).
3. Checks non-`@[secret]` user functions in the same batch that mention a `@[secret]` type. They
   may construct and pass `@[secret]` values as opaque handles, but anything they read out of one
   (a projected field, `SecretBuffer.uget`, or `SecretBuffer.ctEq`) is treated as secret and obeys
   the same restrictions, including not returning it without `declassify%`.
4. Strips `lcDeclassify` and stamps owned `@[secret]` heap parameters, results, join-point
   parameters, `cases` fields, and `let` bindings as `.unique` for later passes.

The taint check rejects these operations when a secret value reaches them:

- multi-arm `cases` on a secret scrutinee (single-constructor structure projections have one arm
  and propagate taint without branching);
- integer division and remainder (`div`, `mod`, `ediv`, `emod`, `tdiv`, `tmod`, `fdiv`, `fmod`,
  `udiv`, `umod`, `sdiv`, `smod`, `srem`);
- floating-point operations (`Float`, `Float32`);
- `Nat` and `Int` operations;
- shifts (`shiftLeft`, `shiftRight`) with a secret shift count;
- array or buffer indexing (`Array`, `ByteArray`, `SecretBuffer`) with a secret index;
- calls to non-`@[secret]` functions with a secret argument;
- returning a secret value from a `@pub` return type without `declassify%`.

## 4. C codegen and runtime (`EmitC.lean`, `lean.h`, `object.cpp`)

`EmitC` marks `@[secret]` functions and their synthesized helpers with `LEAN_SECRET_FN_ATTR`,
defined in `lean.h` as `zero_call_used_regs("used")` plus `target("no-sse,no-mmx")` on x86-64 and
`target("+nofp+nosimd")` on aarch64. Inline runtime helpers in `lean.h` carry `LEAN_NO_SIMD_ATTR`
so they stay in scalar integer registers when inlined into `@[secret]` functions.

Owned `@[secret]` heap constructors are wiped before freeing. `lean_memzero_explicit` runs
`__builtin_memset(ptr, 0, len)` followed by a compiler memory barrier so `-O3` dead-store
elimination does not drop the zeroing stores. On a drop (`dec` or `del`), `EmitC` emits
`lean_wipe_free_ctor(o, num_objs, scalar_sz)`, using the constructor layout known at compile time.
Multi-constructor `@[secret]` inductives switch on `lean_obj_tag(o)` (skipping scalar constructors).
When a `@[secret]` constructor holds nested `@[secret]` object fields, `EmitC` releases each child
through `lean_wipe_release_ctor` or a generated `_lean_wipe_release_<Type>` helper before clearing
the parent slot: if the parent held the last reference, the child is wiped and freed; if a live
projection still holds it, the child is only decremented and wiped when that reference drops.

When `StackAlloc` places a non-escaping `@[secret]` constructor on the C stack (`LEAN_STACK_CTOR`),
`EmitC` emits `lean_memzero_explicit` on that stack slot at drop and scope exit, with no heap
allocation or `lean_wipe_free_ctor`.

Inside `@[secret]` functions, `hoistScalarCtorAllocs` moves fresh heap allocations of scalar-only
constructors ahead of `sproj`/`uproj` field loads so loaded secret limbs are not live across
`lean_alloc_ctor`.

For `@[secret scrub]` and `@[secret N]`, `EmitC` emits the function body as a
`static __attribute__((noinline))` helper and wraps the exported symbol with a call to that helper
followed by `lean_scrub_stack(N)` before returning.

## 5. Manifests and Lake integration

Passing `-Dcompiler.secret.emitManifest=true` to `lean -c` writes a `.secret.json` manifest beside
the generated `.c` file without changing the C output. Under Lake (and `leanir`), `EmitC` emits
`<module>.c.secret.json` automatically whenever a module contains at least one `@[secret]` symbol.
Each manifest entry records the C symbol name, x86-64 System V ABI argument register roles
(`secretRegs`, `pubRegs`, `objShapes`), and expected wipe sizes (`expectWipeBytes`, and
`expectStackWipeBytes` when nonzero).

When Lake builds a module with a non-empty `.secret.json` manifest, it passes
`-DNDEBUG -fno-vectorize -fno-slp-vectorize` to `leanc`, plus `-mno-implicit-float` when targeting
x86-64. When linking an executable or shared library (and when archiving a static library), Lake
merges the transitive `.secret.json` manifests into `<target>.secret.json`.

For linked executables and shared libraries with a non-empty merged manifest, Lake runs
`lean-bincheck sail-audit --manifest <manifest> --binary <target> --strict` if the output is an
x86-64 ELF64 binary, removing the binary and clearing its file hash on failure. On other targets
(such as macOS arm64 Mach-O or Linux arm64 ELF), the default `secretAudit = "default"` policy logs
a warning and skips the binary check; setting `secretAudit = "strict"` in the Lake config or
`LAKE_SECRET_AUDIT=strict` in the environment fails the build and removes the binary instead.

## 6. Files and tests

| Area | Files |
|---|---|
| `Init` primitives | `src/Init/Data/CT.lean`, `src/Init/Util.lean` |
| Parser and side-tables | `src/Lean/Parser/Term.lean`, `src/Lean/Elab/BuiltinNotation.lean`, `src/Lean/Compiler/BorrowedAnnotation.lean`, `src/Lean/AddDecl.lean`, `src/Lean/Compiler/ImplementedByAttr.lean` |
| Mono check and pass hooks | `src/Lean/Compiler/LCNF/Secret/{Basic,Contract,Check}.lean`, `src/Lean/Compiler/LCNF/{Main,Passes,ExtractClosed,SimpleGroundExpr,ReduceArity}.lean`, `src/Lean/Compiler/LCNF/Simp/JpCases.lean`, `src/Lean/Compiler/LCNF/Uniqueness/{Check,Contract,Instrument}.lean` |
| C codegen, CLI, and runtime | `src/Lean/Compiler/LCNF/EmitC.lean`, `src/Lean/Compiler/Options.lean`, `src/Lean/Shell.lean`, `src/LeanIR.lean`, `src/include/lean/lean.h`, `src/runtime/object.cpp` |
| Lake flags and post-link audit | `src/lake/Lake/Build/{Common,Executable,ExternLib,Facets,Library,Module,ModuleArtifacts}.lean`, `src/lake/Lake/Config/{InstallPath,LeanConfig,LeanExe,LeanLib,Module,Package}.lean`, `src/lake/Lake/CLI/Translate/{Lean,Toml}.lean`, `src/lake/Lake/Load/Toml.lean` |

Tests covering this layer live in `tests/elab/secret_check.lean`, `tests/elab/secret_barrier.lean`,
`tests/elab/secret_manifest.lean`, `tests/elab/secret_stack_zeroize.lean`,
`tests/elab/lake_secret_audit.lean`, `tests/compile/secret_zeroize.lean`,
`tests/compile/secret_nested.lean`, `tests/compile/secret_deep_and_multi.lean`,
`tests/compile/secret_manifest.lean`, and `tests/compile/secret_stack_zeroize.lean`.
