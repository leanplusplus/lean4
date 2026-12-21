#!/usr/bin/env python3
"""
Verify `LeanBinCheck/Doit.lean` allowlists against saved official vendor snapshots:
  - `data/intel-doit-2026-02-23.txt` (Intel DOIT Table 1, Document ID 768547, 2026-02-23)
  - `data/arm-a64-dit-2026-09.txt`   (Arm A64 ISA XML 2026-09, PSTATE.DIT)

Checks BOTH directions (zero unapproved drift):
  1. Every entry in `doitX86Allowlist` / `ditArm64Allowlist` is backed by the vendor snapshot.
  2. Every vendor mnemonic is accounted for cleanly:
     - Intel (594): 74 scalar covered + 10 string/REP_* excluded + 510 SIMD/opmask/crypto excluded.
     - Arm   (792): 168 non-atomic general/system covered + 194 exclusive/LSE atomic excluded
                    + 430 vector/FP-only excluded.
  3. Structural / non-data-operand allowlists (`structuralX86Allowlist`, `structuralArm64Allowlist`)
     are disjoint from both the vendor DOIT/DIT allowlists and the vendor data-instruction sets.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DOIT_LEAN = ROOT / "LeanBinCheck" / "Doit.lean"
INTEL_DATA = ROOT / "data" / "intel-doit-2026-02-23.txt"
ARM_DATA = ROOT / "data" / "arm-a64-dit-2026-09.txt"

INTEL_EXCLUDED_STRING = {
    "MOVSB", "MOVSD", "MOVSQ", "MOVSW",
    "REP_MOVSB", "REP_MOVSD", "REP_MOVSW",
    "REP_STOSB", "REP_STOSD", "REP_STOSW",
}

INTEL_SIMD_RE = re.compile(
    r"^(V|K|P(?!USH$|OP$)|AES|SHA|GF2P8|LDDQU$|MPSADBW$|XORPS$|"
    r"MOV(APS|UPS|APD|UPD|DQA|DQU|DQ2Q|D|Q|SS|NTDQ|NTDQA|SHDUP|SLDUP|DDUP)$)"
)

ARM_ATOMIC_PREFIXES = (
    "ldxr", "ldaxr", "stxr", "stlxr",
    "ldxp", "ldaxp", "stxp", "stlxp",
    "ldtxr", "ldatxr", "sttxr", "stltxr",
    "cas", "swp",
    "ldadd", "ldclr", "ldeor", "ldset",
    "ldsmax", "ldsmin", "ldumax", "ldumin",
    "stadd", "stclr", "steor", "stset",
    "stsmax", "stsmin", "stumax", "stumin",
    "ldtadd", "ldtclr", "ldtset",
    "sttadd", "sttclr", "sttset",
)


def extract_lean_string_list(src: str, def_name: str) -> list[str]:
    m = re.search(
        rf"^def\s+{re.escape(def_name)}\s*:\s*List\s+String\s*:=\s*\[(.*?)^\s*\]",
        src,
        re.M | re.S,
    )
    if not m:
        raise RuntimeError(f"could not locate `def {def_name} : List String := [...]` in {DOIT_LEAN}")
    body = re.sub(r"--[^\n]*", "", m.group(1))
    return re.findall(r'"([^"]+)"', body)


def x86_att_to_intel_canonical(att: str) -> str | None:
    m = att.strip().lower()
    cond_map = {
        "o": "O", "no": "NO",
        "b": "B", "c": "B", "nae": "B",
        "nb": "NB", "ae": "NB", "nc": "NB",
        "z": "Z", "e": "Z",
        "nz": "NZ", "ne": "NZ",
        "be": "BE", "na": "BE",
        "nbe": "NBE", "a": "NBE",
        "s": "S", "ns": "NS",
        "p": "P", "pe": "P",
        "np": "NP", "po": "NP",
        "l": "L", "nge": "L",
        "nl": "NL", "ge": "NL",
        "le": "LE", "ng": "LE",
        "nle": "NLE", "g": "NLE",
    }
    if m.startswith("cmov"):
        rest = m[4:]
        if rest in cond_map:
            return "CMOV" + cond_map[rest]
        if rest and rest[-1] in ("w", "l", "q") and rest[:-1] in cond_map:
            return "CMOV" + cond_map[rest[:-1]]
        return None
    if m.startswith("set"):
        rest = m[3:]
        return ("SET" + cond_map[rest]) if rest in cond_map else None
    fixed = {
        "mov": "MOV", "movb": "MOV", "movw": "MOV", "movl": "MOV", "movq": "MOV",
        "movabs": "MOV", "movabsb": "MOV", "movabsw": "MOV", "movabsl": "MOV", "movabsq": "MOV",
        "movzx": "MOVZX", "movzbw": "MOVZX", "movzbl": "MOVZX", "movzbq": "MOVZX", "movzwl": "MOVZX", "movzwq": "MOVZX",
        "movsx": "MOVSX", "movsbw": "MOVSX", "movsbl": "MOVSX", "movsbq": "MOVSX", "movswl": "MOVSX", "movswq": "MOVSX",
        "movsxd": "MOVSXD", "movslq": "MOVSXD",
        "lea": "LEA", "leaw": "LEA", "leal": "LEA", "leaq": "LEA",
        "push": "PUSH", "pushw": "PUSH", "pushq": "PUSH",
        "pop": "POP", "popw": "POP", "popq": "POP",
        "bswap": "BSWAP", "bswapl": "BSWAP", "bswapq": "BSWAP",
        "cqo": "CQO", "cqto": "CQO",
        "sal": "SHL", "salb": "SHL", "salw": "SHL", "sall": "SHL", "salq": "SHL",
    }
    if m in fixed:
        return fixed[m]
    sfx4 = {"add", "adc", "sub", "sbb", "neg", "inc", "dec", "mul", "imul",
            "and", "or", "xor", "not", "shl", "shr", "sar", "rol", "ror", "cmp", "test"}
    sfx3 = {"shld", "shrd", "bt", "btc", "btr", "bts"}
    sfx2 = {"adcx", "adox", "mulx", "andn", "rorx", "shlx", "shrx"}
    if m in sfx4 or m in sfx3 or m in sfx2:
        return m.upper()
    if len(m) >= 2:
        base, sfx = m[:-1], m[-1]
        if base in sfx4 and sfx in ("b", "w", "l", "q"):
            return base.upper()
        if base in sfx3 and sfx in ("w", "l", "q"):
            return base.upper()
        if base in sfx2 and sfx in ("l", "q"):
            return base.upper()
    return None


def main() -> int:
    src = DOIT_LEAN.read_text()
    errors: list[str] = []

    # Provenance metadata presence check
    for needle in [
        "768547",
        "2026-02-23",
        "data-operand-independent-timing-instructions.html",
        "2026-09",
        "2026-09-30",
        "ISA_A64_xml_A_profile-2026-09.tar.gz",
    ]:
        if needle not in src:
            errors.append(f"Doit.lean missing vendor provenance token: {needle!r}")

    doit_x86 = extract_lean_string_list(src, "doitX86Allowlist")
    struct_x86 = extract_lean_string_list(src, "structuralX86Allowlist")
    dit_arm = extract_lean_string_list(src, "ditArm64Allowlist")
    struct_arm = extract_lean_string_list(src, "structuralArm64Allowlist")

    # Duplicate checks
    for name, lst in [
        ("doitX86Allowlist", doit_x86),
        ("structuralX86Allowlist", struct_x86),
        ("ditArm64Allowlist", dit_arm),
        ("structuralArm64Allowlist", struct_arm),
    ]:
        if len(lst) != len(set(lst)):
            seen, dups = set(), []
            for x in lst:
                if x in seen:
                    dups.append(x)
                seen.add(x)
            errors.append(f"duplicate entries in {name}: {dups}")

    # --- Intel DOIT check ---
    intel_vendor = [
        ln.strip()
        for ln in INTEL_DATA.read_text().splitlines()
        if ln.strip() and not ln.strip().startswith("#")
    ]
    intel_set = set(intel_vendor)
    if len(intel_set) != len(intel_vendor):
        errors.append("duplicate mnemonics in intel-doit-2026-02-23.txt")

    covered_intel: set[str] = set()
    for att in doit_x86:
        canon = x86_att_to_intel_canonical(att)
        if canon is None or canon not in intel_set:
            errors.append(f"doitX86Allowlist entry {att!r} (canon={canon!r}) is NOT in Intel DOIT 2026-02-23")
        else:
            covered_intel.add(canon)

    for m in struct_x86:
        if m in set(doit_x86) or m.upper() in intel_set:
            errors.append(f"structuralX86Allowlist entry {m!r} overlaps Intel DOIT list")

    intel_uncat = []
    intel_overlap = []
    intel_str_n = 0
    intel_simd_n = 0
    for v in intel_vendor:
        is_cov = v in covered_intel
        is_str = v in INTEL_EXCLUDED_STRING
        is_simd = bool(INTEL_SIMD_RE.match(v))
        hits = int(is_cov) + int(is_str) + int(is_simd)
        if hits == 0:
            intel_uncat.append(v)
        elif hits > 1:
            intel_overlap.append(v)
        elif is_str:
            intel_str_n += 1
        elif is_simd:
            intel_simd_n += 1
    if intel_uncat:
        errors.append(f"uncategorized Intel DOIT vendor mnemonics (drift): {intel_uncat}")
    if intel_overlap:
        errors.append(f"overlapping Intel DOIT vendor categories: {intel_overlap}")

    # Regression checks for Intel issue #5 removals/additions
    for removed in ["bextr", "blsi", "blsmsk", "blsr", "bzhi", "sarx", "cbw", "cwde", "cdqe", "cdq", "cwd"]:
        if removed in set(doit_x86) or removed in set(struct_x86):
            errors.append(f"removed non-DOIT Intel mnemonic {removed!r} still allowed!")
    for added in ["cmovo", "cmovno", "cmovp", "cmovnp", "cqo", "cqto"]:
        if added not in set(doit_x86):
            errors.append(f"Intel DOIT mnemonic {added!r} missing from doitX86Allowlist!")

    # --- Arm A64 DIT check ---
    arm_rows = [
        ln.strip().split("\t")
        for ln in ARM_DATA.read_text().splitlines()
        if ln.strip() and not ln.strip().startswith("#")
    ]
    arm_gen_sys = set()
    arm_map: dict[str, set[str]] = {}
    for row in arm_rows:
        if len(row) < 2:
            errors.append(f"malformed Arm vendor row: {row!r}")
            continue
        m = row[0].lower()
        classes = {c.strip().lower() for c in row[1].split(",")}
        arm_map[m] = classes
        if "general" in classes or "system" in classes:
            arm_gen_sys.add(m)

    dit_arm_set = set(dit_arm)
    for m in dit_arm:
        if m not in arm_gen_sys:
            errors.append(f"ditArm64Allowlist entry {m!r} is NOT a general/system DIT instruction in Arm A64 2026-09")

    for m in struct_arm:
        if m in dit_arm_set or m in arm_gen_sys:
            errors.append(f"structuralArm64Allowlist entry {m!r} overlaps Arm A64 general/system DIT list")

    arm_uncat = []
    arm_overlap = []
    arm_atom_n = 0
    arm_vec_n = 0
    for m, classes in sorted(arm_map.items()):
        gs = ("general" in classes) or ("system" in classes)
        is_cov = gs and (m in dit_arm_set)
        is_atom = gs and m.startswith(ARM_ATOMIC_PREFIXES)
        is_vec = not gs
        hits = int(is_cov) + int(is_atom) + int(is_vec)
        if hits == 0:
            arm_uncat.append(m)
        elif hits > 1:
            arm_overlap.append(m)
        elif is_atom:
            arm_atom_n += 1
        elif is_vec:
            arm_vec_n += 1
    if arm_uncat:
        errors.append(f"uncategorized Arm A64 DIT vendor mnemonics (drift): {arm_uncat}")
    if arm_overlap:
        errors.append(f"overlapping Arm A64 DIT vendor categories: {arm_overlap}")

    # Regression checks for Arm issue #5 removals/additions
    for removed in ["movz", "movn", "adr", "adrp", "nop", "bti", "paciasp", "dmb", "uxtw", "udiv", "sdiv"]:
        if removed in dit_arm_set:
            errors.append(f"non-DIT Arm mnemonic {removed!r} still in ditArm64Allowlist!")
    for added in ["clz", "cls", "ctz", "cnt", "abs", "smax", "smin", "umax", "umin", "crc32b", "crc32x", "crc32cb", "crc32cx"]:
        if added not in dit_arm_set:
            errors.append(f"Arm A64 2026-09 DIT mnemonic {added!r} missing from ditArm64Allowlist!")

    if errors:
        print("FAIL: vendor DOIT/DIT allowlist verification failed:", file=sys.stderr)
        for e in errors:
            print(f"  - {e}", file=sys.stderr)
        return 1

    print(
        f"PASS: Intel DOIT 2026-02-23 ({len(intel_vendor)} total = {len(covered_intel)} scalar covered "
        f"[{len(doit_x86)} AT&T forms] + {intel_str_n} string/rep excluded + {intel_simd_n} SIMD/opmask/crypto excluded; "
        f"{len(struct_x86)} structural disjoint)"
    )
    print(
        f"PASS: Arm A64 DIT 2026-09  ({len(arm_map)} total = {len(dit_arm)} non-atomic general/system covered "
        f"+ {arm_atom_n} exclusive/LSE atomic excluded + {arm_vec_n} vector/FP-only excluded; "
        f"{len(struct_arm)} structural disjoint)"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
