/*
 * lean-bincheck 3-oracle test corpus (clean kernels + deliberate side-channel mutations).
 *
 * Compile standalone binary for `lean-bincheck audit`:
 *   clang -O3 oracles/corpus.c -o oracles/corpus
 *
 * Compile as library object for the 3 runtime meta-oracles (Sentinel, dudect, Valgrind):
 *   clang -O3 -DCORPUS_NO_MAIN -c oracles/corpus.c -o oracles/corpus.o
 */

#include <stdint.h>
#include <stdlib.h>
#include <string.h>

/* Disable macOS/glibc fortify macro wrapper so `memset` compiles to real ISO C
 * memset before free(), reproducing standard Clang -O3 Dead Store Elimination. */
#undef memset

/* 256-byte AES-style S-box used by bc_mut_table (secret-indexed memory access). */
const uint8_t bc_sbox[256] = {
    0x63,0x7c,0x77,0x7b,0xf2,0x6b,0x6f,0xc5,0x30,0x01,0x67,0x2b,0xfe,0xd7,0xab,0x76,
    0xca,0x82,0xc9,0x7d,0xfa,0x59,0x47,0xf0,0xad,0xd4,0xa2,0xaf,0x9c,0xa4,0x72,0xc0,
    0xb7,0xfd,0x93,0x26,0x36,0x3f,0xf7,0xcc,0x34,0xa5,0xe5,0xf1,0x71,0xd8,0x31,0x15,
    0x04,0xc7,0x23,0xc3,0x18,0x96,0x05,0x9a,0x07,0x12,0x80,0xe2,0xeb,0x27,0xb2,0x75,
    0x09,0x83,0x2c,0x1a,0x1b,0x6e,0x5a,0xa0,0x52,0x3b,0xd6,0xb3,0x29,0xe3,0x2f,0x84,
    0x53,0xd1,0x00,0xed,0x20,0xfc,0xb1,0x5b,0x6a,0xcb,0xbe,0x39,0x4a,0x4c,0x58,0xcf,
    0xd0,0xef,0xaa,0xfb,0x43,0x4d,0x33,0x85,0x45,0xf9,0x02,0x7f,0x50,0x3c,0x9f,0xa8,
    0x51,0xa3,0x40,0x8f,0x92,0x9d,0x38,0xf5,0xbc,0xb6,0xda,0x21,0x10,0xff,0xf3,0xd2,
    0xcd,0x0c,0x13,0xec,0x5f,0x97,0x44,0x17,0xc4,0xa7,0x7e,0x3d,0x64,0x5d,0x19,0x73,
    0x60,0x81,0x4f,0xdc,0x22,0x2a,0x90,0x88,0x46,0xee,0xb8,0x14,0xde,0x5e,0x0b,0xdb,
    0xe0,0x32,0x3a,0x0a,0x49,0x06,0x24,0x5c,0xc2,0xd3,0xac,0x62,0x91,0x95,0xe4,0x79,
    0xe7,0xc8,0x37,0x6d,0x8d,0xd5,0x4e,0xa9,0x6c,0x56,0xf4,0xea,0x65,0x7a,0xae,0x08,
    0xba,0x78,0x25,0x2e,0x1c,0xa6,0xb4,0xc6,0xe8,0xdd,0x74,0x1f,0x4b,0xbd,0x8b,0x8a,
    0x70,0x3e,0xb5,0x66,0x48,0x03,0xf6,0x0e,0x61,0x35,0x57,0xb9,0x86,0xc1,0x1d,0x9e,
    0xe1,0xf8,0x98,0x11,0x69,0xd9,0x8e,0x94,0x9b,0x1e,0x87,0xe9,0xce,0x55,0x28,0xdf,
    0x8c,0xa1,0x89,0x0d,0xbf,0xe6,0x42,0x68,0x41,0x99,0x2d,0x0f,0xb0,0x54,0xbb,0x16
};

/* =========================================================================
 * CLEAN KERNELS (expected verdict: CLEAN on both ARM64 DIT and x86-64 DOIT)
 * ========================================================================= */

/* 1. Branchless 4-limb XOR-OR equality (DOIT/DIT scalar instructions only). */
__attribute__((noinline))
uint64_t bc_ct_eq(const uint64_t a[4], const uint64_t b[4]) {
    uint64_t d = 0;
    for (int i = 0; i < 4; i++) {
        uint64_t x = a[i] ^ b[i];
        asm volatile("" : "+r"(x));
        d |= x;
    }
    uint64_t nz = (d | (0ULL - d)) >> 63;
    asm volatile("" : "+r"(nz));
    return nz ^ 1ULL;
}

/* 2. Branchless mask select with compiler barrier preventing cmov/branch split. */
__attribute__((noinline))
uint64_t bc_ct_select(uint64_t mask, uint64_t a, uint64_t b) {
    uint64_t m = 0ULL - (mask & 1ULL);
    asm volatile("" : "+r"(m));
    return (a & m) | (b & ~m);
}

/* 3. Explicit volatile + memory-barrier 32-byte zeroization before free(). */
__attribute__((noinline))
void bc_wipe_explicit(uint64_t *p) {
    volatile uint64_t *vp = (volatile uint64_t *)p;
    vp[0] = 0;
    vp[1] = 0;
    vp[2] = 0;
    vp[3] = 0;
    asm volatile("" : : "r"(vp) : "memory");
    free(p);
}

/* =========================================================================
 * DELIBERATE MUTATIONS (MUST be caught by lean-bincheck with exact reasons)
 * ========================================================================= */

/* 4. Short-circuit limb equality branch leak (analogous to Fe.same). */
__attribute__((noinline))
uint64_t bc_mut_branch(const uint64_t a[4], const uint64_t b[4]) {
    for (int i = 0; i < 4; i++) {
        uint64_t ai = a[i];
        uint64_t bi = b[i];
        asm volatile("" : "+r"(ai), "+r"(bi));
        if (ai != bi) {
            return 0;
        }
    }
    return 1;
}

/* 5. Secret-indexed table lookup (cache-timing address leak). */
__attribute__((noinline))
uint64_t bc_mut_table(uint64_t secret_idx) {
    uint64_t idx = secret_idx & 0xFFULL;
    asm volatile("" : "+r"(idx));
    return (uint64_t)bc_sbox[idx];
}

/* 6. Secret integer division (non-DOIT on x86-64 / non-DIT udiv on ARM64). */
__attribute__((noinline))
uint64_t bc_mut_div(uint64_t a, uint64_t b) {
    uint64_t d = b | 1ULL;
    asm volatile("" : "+r"(a), "+r"(d));
    return a / d;
}

/* 7. Naive non-volatile memset before ISO C free(): deleted by Clang -O3 DSE. */
__attribute__((noinline))
void bc_mut_dse_wipe(uint64_t *p) {
    memset(p, 0, 32);
    free(p);
}

/* Opaque helper forcing live secret register/stack preservation across call. */
__attribute__((noinline))
void bc_spill_sink(uint64_t x) {
    asm volatile("" : : "r"(x) : "memory");
}

/* 8. Spills 4 secret 64-bit limbs onto stack across a noinline call without scrubbing. */
__attribute__((noinline))
uint64_t bc_mut_spill(uint64_t a, uint64_t b, uint64_t c, uint64_t d) {
    volatile uint64_t slots[4];
    slots[0] = a;
    slots[1] = b;
    slots[2] = c;
    slots[3] = d;
    bc_spill_sink(a ^ b);
    return slots[0] ^ slots[1] ^ slots[2] ^ slots[3];
}

#ifndef CORPUS_NO_MAIN
int main(void) {
    uint64_t a[4] = {1, 2, 3, 4};
    uint64_t b[4] = {1, 2, 3, 4};
    volatile uint64_t acc = 0;
    acc ^= bc_ct_eq(a, b);
    acc ^= bc_ct_select(1, a[0], b[1]);
    acc ^= bc_mut_branch(a, b);
    acc ^= bc_mut_table(a[0]);
    acc ^= bc_mut_div(a[2], b[1]);
    acc ^= bc_mut_spill(a[0], a[1], a[2], a[3]);
    uint64_t *p1 = (uint64_t *)malloc(32);
    if (p1) {
        for (int i = 0; i < 4; i++) p1[i] = a[i];
        bc_wipe_explicit(p1);
    }
    uint64_t *p2 = (uint64_t *)malloc(32);
    if (p2) {
        for (int i = 0; i < 4; i++) p2[i] = a[i];
        bc_mut_dse_wipe(p2);
    }
    return (int)(acc & 1ULL);
}
#endif
