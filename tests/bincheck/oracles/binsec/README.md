# Oracle B — `BINSEC/Rel` All-Path SMT Constant-Time Meta-Oracle

`oracles/run_binsec_oracle.py` cross-checks `lean-bincheck sail-audit --json` (zero-`objdump` raw-byte Sail-subset abstract interpreter) against [`BINSEC/Rel`](https://binsec.github.io/) (`binsec -sse -checkct`, all-path relational symbolic execution with SMT solving) on linked x86-64 ELF64 binaries.

## Why Oracle B Complements Valgrind & `dudect`

| Property | Valgrind `ctgrind` (Oracle 3) | `dudect` (Oracle 2) | `BINSEC/Rel` (Oracle B) | `lean-bincheck sail-audit` |
| --- | --- | --- | --- | --- |
| Coverage | Single dynamic execution path | Statistical timing samples | **All symbolic paths** (bounded depth, SMT) | All reachable basic blocks (sound over-approx.) |
| Secret-dependent branches & addresses | Dynamic (can miss rare path) | Silicon timing | **Exact SMT counterexample** | Sound abstract taint + kernel proof |
| Non-DOIT ops (`div`), DSE wipes, stack spills | Blind spot | Partial (DSE blind) | Outside CT model | **Caught** (`BINCHECK STRICTER`) |

## Differential Soundness Contract

For every symbol in a `.secret.json` manifest:

1. **`sail-audit = CLEAN` ∧ `BINSEC/Rel = INSECURE`** → **HARD SOUNDNESS FAILURE** (`exit 1`). Indicates a false-clean bug in `lean-bincheck`'s x86-64 decoder, semantics, or taint analyzer.
2. **`sail-audit = CLEAN` ∧ `BINSEC/Rel = SECURE`** → `AGREE (CLEAN)`.
3. **`sail-audit = FAIL` ∧ `BINSEC/Rel = INSECURE`** → `AGREE (LEAK)` (required for every `secret-branch` / `secret-addr` negative control: `bc_mut_branch`, `bc_mut_table`, all 6 `oracles/cx.s` counterexamples, and Lean-compiled `l_feSameLeak`).
4. **`sail-audit = FAIL` ∧ `BINSEC/Rel = SECURE`** → `BINCHECK STRICTER` **only** when every finding is in `{non-doit, missing-wipe, unwiped-stack-spill}`; otherwise fails closed as an oracle liveness failure.
5. **`BINSEC/Rel = UNKNOWN` or `ERROR`** → fails closed (`exit 1`) unless `--allow-unknown` is explicitly passed.

## Generated BINSEC/Rel `.ini` Model

For each manifest symbol, `generate_binsec_ini` resolves the exact virtual entry address from the ELF64 `.symtab`/`.dynsym` (refusing unlinked `ET_REL` `.o` files fail-closed) and emits:

- `load sections .rodata, .data, .bss ... from file` (only sections present in the ELF)
- `starting from 0x<entry_vaddr>`
- Concrete stack pointer `rsp<64> := 0x00007fffffffe000` with sentinel return address `@[rsp, 8] := 0x00000000deadbeef` and `halt at 0x00000000deadbeef`
- `secretRegs` (`arg0..arg5` → System V AMD64 `rdi..r9`) initialized to `secret`
- `objShapes` initialized to concrete disjoint heap regions (`0x0000600000001000`, `0x0000600000002000`, ...):
  - Lean 4 symbols (`l_*`, `lp_*`, `silo_*`): 8-byte concrete `lean_object` header (`m_rc=1`, `m_cs_sz=40`) followed by 32 `secret` payload bytes (`+8..+39`)
  - Raw C / assembly symbols (`bc_*`, `cx_*`): 32 `secret` payload bytes (`+0..+31`)
- `pubRegs` initialized to concrete public values (and concrete writable scratch pointer `0x0000600000010000` for `cx_e_untracked`'s `%rsi`)
- `replace 0x<addr> by ...` stubs for external runtime/allocator calls (`free`, `mi_free`, `bc_spill_sink`, `lean_dec_ref_cold`)

## Running Locally vs. CI

- **Local macOS / no `binsec` installed (CI-only live SMT):**
  ```bash
  python3 oracles/run_binsec_oracle.py --generate-only
  python3 scripts/test_binsec_oracle.py
  ```
- **Live BINSEC/Rel on Linux x86-64 (native `opam install binsec`):**
  ```bash
  python3 oracles/run_binsec_oracle.py --require-binsec
  ```
- **Live BINSEC/Rel via official container image (used in GitHub Actions `verify-binsec-rel-x86-64`):**
  ```bash
  python3 oracles/run_binsec_oracle.py --binsec-docker binsec/binsec:latest --require-binsec
  ```
