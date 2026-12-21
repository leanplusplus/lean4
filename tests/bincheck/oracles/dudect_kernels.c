/*
 * Additional 256-bit constant-time field kernels for Oracle 2 (`dudect`) and
 * `dudect_filter.py`, targeting the 2^-224 secp256k1 carry-edge blind spot
 * (P <= a + b < 2^256 where P = 2^256 - 2^32 - 977).
 *
 * Compiled at -O3 and linked into `dudect_oracle` alongside `oracles/corpus.c`.
 * Kept separate from `oracles/corpus.c` so existing CI / Sentinel / Valgrind
 * corpus manifests remain untouched.
 */

#include <stdint.h>

/* secp256k1 prime P = 2^256 - 2^32 - 977:
 *   P0 = 0xFFFFFFFEFFFFFC2F, P1 = P2 = P3 = 0xFFFFFFFFFFFFFFFF
 *   C  = 2^256 - P = 0x1000003D1 (4294968273) */
#define SECP256K1_P0 0xFFFFFFFEFFFFFC2FULL
#define SECP256K1_C  0x00000001000003D1ULL

/*
 * Clean constant-time 256-bit field addition modulo secp256k1 P.
 *
 * Computes (a + b) mod P for a, b in [0, P) using only branchless DOIT/DIT
 * scalar arithmetic (adds/adcs/and/orr/eor/neg). Handles BOTH the common
 * a + b >= 2^256 overflow (c1 = 1) AND the 2^-224 carry-edge window
 * P <= a + b < 2^256 (c1 = 0, c2 = 1) without any secret-dependent branch.
 */
__attribute__((noinline))
uint64_t bc_ct_fe_add256(uint64_t out[4], const uint64_t a[4], const uint64_t b[4]) {
    unsigned __int128 t;
    uint64_t s0, s1, s2, s3, c1;
    uint64_t r0, r1, r2, r3, c2;
    uint64_t c;

    /* Step 1: 257-bit sum (c1, s3..s0) = a + b */
    t = (unsigned __int128)a[0] + b[0];
    s0 = (uint64_t)t; c = (uint64_t)(t >> 64);
    t = (unsigned __int128)a[1] + b[1] + c;
    s1 = (uint64_t)t; c = (uint64_t)(t >> 64);
    t = (unsigned __int128)a[2] + b[2] + c;
    s2 = (uint64_t)t; c = (uint64_t)(t >> 64);
    t = (unsigned __int128)a[3] + b[3] + c;
    s3 = (uint64_t)t; c1 = (uint64_t)(t >> 64);

    /* Step 2: candidate reduced sum (c2, r3..r0) = s + C = s + (2^256 - P).
     * Notice c2 == 1 iff s >= P (exact condition for P <= a + b < 2^256 when c1 == 0). */
    t = (unsigned __int128)s0 + SECP256K1_C;
    r0 = (uint64_t)t; c = (uint64_t)(t >> 64);
    t = (unsigned __int128)s1 + c;
    r1 = (uint64_t)t; c = (uint64_t)(t >> 64);
    t = (unsigned __int128)s2 + c;
    r2 = (uint64_t)t; c = (uint64_t)(t >> 64);
    t = (unsigned __int128)s3 + c;
    r3 = (uint64_t)t; c2 = (uint64_t)(t >> 64);

    /* Step 3: branchless select of r when (c1 | c2) == 1, else s. */
    uint64_t reduce = (c1 | c2) & 1ULL;
    uint64_t mask = 0ULL - reduce;
    asm volatile("" : "+r"(mask));

    uint64_t o0 = (r0 & mask) | (s0 & ~mask);
    uint64_t o1 = (r1 & mask) | (s1 & ~mask);
    uint64_t o2 = (r2 & mask) | (s2 & ~mask);
    uint64_t o3 = (r3 & mask) | (s3 & ~mask);

    out[0] = o0;
    out[1] = o1;
    out[2] = o2;
    out[3] = o3;
    return o0;
}

/*
 * Deliberate leaky control: 256-bit field addition with a branch-on-carry-edge bug.
 *
 * Reduces the common a + b >= 2^256 overflow (Pr ~ 1/2) branchlessly, then uses
 * a secret-dependent conditional branch ONLY for the rare carry-edge window
 * P <= a + b < 2^256 (Pr ~ 2^-224 under uniform random inputs!).
 *
 * Uniform random `dudect` misses this leak completely (|t| < 4.5); the adversarial
 * carry-boundary Class-1 generator catches it loudly (|t| >> 4.5), and static
 * `lean-bincheck audit` flags `secret-branch`.
 */
__attribute__((noinline))
uint64_t bc_mut_fe_add256_carry_branch(uint64_t out[4], const uint64_t a[4], const uint64_t b[4]) {
    unsigned __int128 t;
    uint64_t s0, s1, s2, s3, c1;
    uint64_t c;

    /* Step 1: 257-bit sum (c1, s3..s0) = a + b */
    t = (unsigned __int128)a[0] + b[0];
    s0 = (uint64_t)t; c = (uint64_t)(t >> 64);
    t = (unsigned __int128)a[1] + b[1] + c;
    s1 = (uint64_t)t; c = (uint64_t)(t >> 64);
    t = (unsigned __int128)a[2] + b[2] + c;
    s2 = (uint64_t)t; c = (uint64_t)(t >> 64);
    t = (unsigned __int128)a[3] + b[3] + c;
    s3 = (uint64_t)t; c1 = (uint64_t)(t >> 64);

    /* Step 2: branchlessly reduce the common c1 == 1 case (a + b >= 2^256). */
    uint64_t m1 = 0ULL - (c1 & 1ULL);
    asm volatile("" : "+r"(m1));
    uint64_t add_c = SECP256K1_C & m1;
    t = (unsigned __int128)s0 + add_c;
    s0 = (uint64_t)t; c = (uint64_t)(t >> 64);
    t = (unsigned __int128)s1 + c;
    s1 = (uint64_t)t; c = (uint64_t)(t >> 64);
    t = (unsigned __int128)s2 + c;
    s2 = (uint64_t)t; c = (uint64_t)(t >> 64);
    s3 = s3 + c;

    /* Step 3 (BUG): secret branch on the rare P <= s < 2^256 carry-edge!
     * Under uniform random a, b in [0, P), edge == 1 with probability ~2^-224. */
    uint64_t hi_all_ones = s1 & s2 & s3;
    uint64_t edge = (uint64_t)(hi_all_ones == ~0ULL) & (uint64_t)(s0 >= SECP256K1_P0);
    asm volatile("" : "+r"(edge));

    if (edge) {
        /* Barrier prevents compiler if-conversion so the secret branch survives -O3. */
        asm volatile("" : "+r"(s0) :: "memory");
        t = (unsigned __int128)s0 + SECP256K1_C;
        s0 = (uint64_t)t; c = (uint64_t)(t >> 64);
        t = (unsigned __int128)s1 + c;
        s1 = (uint64_t)t; c = (uint64_t)(t >> 64);
        t = (unsigned __int128)s2 + c;
        s2 = (uint64_t)t; c = (uint64_t)(t >> 64);
        s3 = s3 + c;
    }

    out[0] = s0;
    out[1] = s1;
    out[2] = s2;
    out[3] = s3;
    return s0;
}
