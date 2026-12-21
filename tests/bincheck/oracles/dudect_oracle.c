/*
 * Oracle 2: Per-CPU-Stepping `dudect` Silicon Timing Meta-Oracle for `lean-bincheck`.
 *
 * Primary target: x86-64 Linux ELF server/enclave silicon (Intel Xeon / AWS Nitro /
 * Intel TDX) using `rdtscp` + `lfence` and Silo-aligned `DOITM` hardware status
 * verification (`CPUID(7,0).EDX[29]`, `MSR_ARCH_CAPABILITIES` 0x10a bit 12,
 * `MSR_UARCH_MISC_CTL` 0x1b01 bit 0 — matching `silo-os/boot/early.c`).
 *
 * TODO(arm64): Full ARM64 / Apple Silicon stepping-certificate policy and
 * PSTATE.DIT fleet qualification are deferred behind x86-64 server/enclave
 * certification; the ARM64 `cntvct_el0+isb` + `msr dit, #1` / `mrs dit`
 * readback path is kept working here for local host testing.
 *
 * Uses Welch's two-sample t-test (Reparaz et al.) with randomized interleaved
 * classes, warm-up, and 5th-90th percentile cropping across FOUR input regimes:
 *   1. `fixed_vs_random` / `uniform_random`: classic dudect baseline
 *   2. `carry_boundary`: 256-bit secp256k1 pairs with P <= a + b < 2^256
 *      (closes the 2^-224 carry-edge blind spot; proves uniform sampling misses
 *      `bc_mut_fe_add256_carry_branch` while boundary sampling catches it loudly)
 *   3. `pointer_shaped`: canonical mapped heap pointers vs non-pointer secrets
 *      (targets DMP / GoFetch data-memory-dependent prefetcher channels)
 *   4. `hamming_weight`: all-zero (HW=0) vs all-ones / P-1 (HW=max) classes
 *      (targets Hertzbleed DVFS and silent-store channels)
 */

#if defined(__APPLE__)
#define _DARWIN_C_SOURCE
#else
#define _POSIX_C_SOURCE 200809L
#endif

#include <errno.h>
#include <fcntl.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#if defined(__APPLE__)
#include <sys/sysctl.h>
#endif

extern uint64_t bc_ct_eq(const uint64_t a[4], const uint64_t b[4]);
extern uint64_t bc_ct_select(uint64_t mask, uint64_t a, uint64_t b);
extern uint64_t bc_mut_branch(const uint64_t a[4], const uint64_t b[4]);
extern uint64_t bc_mut_div(uint64_t a, uint64_t b);
extern uint64_t bc_ct_fe_add256(uint64_t out[4], const uint64_t a[4], const uint64_t b[4]);
extern uint64_t bc_mut_fe_add256_carry_branch(uint64_t out[4], const uint64_t a[4], const uint64_t b[4]);

#define NUM_SAMPLES 4000
#define WARMUP_SAMPLES 400
#define T_THRESHOLD 4.5

/* secp256k1 prime P = 2^256 - 2^32 - 977 */
#define SECP256K1_P0 0xFFFFFFFEFFFFFC2FULL
#define SECP256K1_C  0x00000001000003D1ULL

/* Intel DOITM MSRs (matching silo-os/boot/early.c) */
#define MSR_ARCH_CAPABILITIES    0x10Au
#define ARCH_CAPABILITIES_DOITM  (1ULL << 12)
#define MSR_UARCH_MISC_CTL       0x1B01u
#define UARCH_MISC_CTL_DOITM     1ULL

typedef struct {
    int dit_enabled;
    int dit_readback_verified;
    uint64_t dit_raw_before;
    uint64_t dit_raw_after;
    int cpuid_arch_caps;
    int doitm_offered;
    int tdx_guest;
    char hypervisor[32];
    char doitm_status[64];
    char dit_state[96];
} HardwareTimingState;

#if defined(__x86_64__)
#define BATCH_SIZE 128
static inline uint64_t read_timer(void) {
    uint32_t lo, hi, aux;
    asm volatile("lfence\n\trdtscp\n\tlfence"
                 : "=a"(lo), "=d"(hi), "=c"(aux) :: "memory");
    return ((uint64_t)hi << 32) | lo;
}

static inline void run_cpuid(uint32_t leaf, uint32_t subleaf, uint32_t out[4]) {
    asm volatile("cpuid"
                 : "=a"(out[0]), "=b"(out[1]), "=c"(out[2]), "=d"(out[3])
                 : "a"(leaf), "c"(subleaf));
}

static void probe_hardware_timing_state(HardwareTimingState *st) {
    memset(st, 0, sizeof(*st));
    snprintf(st->hypervisor, sizeof(st->hypervisor), "none");
    snprintf(st->doitm_status, sizeof(st->doitm_status), "not_offered");
    snprintf(st->dit_state, sizeof(st->dit_state), "x86_64:DOITM=not_offered");

    uint32_t r[4] = {0, 0, 0, 0};
    run_cpuid(0, 0, r);
    uint32_t max_leaf = r[0];

    /* Check hypervisor presence (CPUID(1,0).ECX[31]) and vendor leaf 0x40000000 */
    if (max_leaf >= 1) {
        run_cpuid(1, 0, r);
        if ((r[2] >> 31) & 1u) {
            uint32_t hv[4] = {0, 0, 0, 0};
            run_cpuid(0x40000000u, 0, hv);
            char sig[13];
            memcpy(sig + 0, &hv[1], 4);
            memcpy(sig + 4, &hv[2], 4);
            memcpy(sig + 8, &hv[3], 4);
            sig[12] = '\0';
            if (sig[0] >= 32 && sig[0] < 127) {
                snprintf(st->hypervisor, sizeof(st->hypervisor), "%s", sig);
            } else {
                snprintf(st->hypervisor, sizeof(st->hypervisor), "present");
            }
        }
    }

    /* Check Intel TDX guest signature (CPUID leaf 0x21 -> "IntelTDX    ") */
    if (max_leaf >= 0x21u) {
        uint32_t tdx[4] = {0, 0, 0, 0};
        run_cpuid(0x21u, 0, tdx);
        char sig[13];
        memcpy(sig + 0, &tdx[1], 4);
        memcpy(sig + 4, &tdx[3], 4);
        memcpy(sig + 8, &tdx[2], 4);
        sig[12] = '\0';
        if (memcmp(sig, "IntelTDX    ", 12) == 0) {
            st->tdx_guest = 1;
        }
    }

    /* Check CPUID(7,0).EDX[29] for IA32_ARCH_CAPABILITIES (same check as silo-os/boot/early.c) */
    if (max_leaf >= 7) {
        run_cpuid(7, 0, r);
        st->cpuid_arch_caps = (int)((r[3] >> 29) & 1u);
    }

    if (!st->cpuid_arch_caps) {
        /* Pre-Ice Lake (e.g. Skylake Xeon 8175M on Nitro m5), AMD, or hypervisor hiding MSR */
        snprintf(st->doitm_status, sizeof(st->doitm_status), "not_offered_cpuid");
        snprintf(st->dit_state, sizeof(st->dit_state), "x86_64:DOITM=not_offered");
        st->dit_enabled = 0;
        st->dit_readback_verified = 1;
        return;
    }

#if defined(__linux__) || defined(DUDECT_TEST_LINUX_DOITM)
    /* Attempt direct ring-3 read of /dev/cpu/0/msr (requires msr module + CAP_SYS_RAWIO) */
    int fd = open("/dev/cpu/0/msr", O_RDONLY);
    if (fd >= 0) {
        uint64_t arch_caps = 0;
        uint64_t uarch_ctl = 0;
        ssize_t n1 = pread(fd, &arch_caps, sizeof(arch_caps), (off_t)MSR_ARCH_CAPABILITIES);
        if (n1 == (ssize_t)sizeof(arch_caps)) {
            st->dit_raw_before = arch_caps;
            if ((arch_caps & ARCH_CAPABILITIES_DOITM) == 0) {
                close(fd);
                snprintf(st->doitm_status, sizeof(st->doitm_status), "not_offered_msr");
                snprintf(st->dit_state, sizeof(st->dit_state), "x86_64:DOITM=not_offered");
                st->doitm_offered = 0;
                st->dit_enabled = 0;
                st->dit_readback_verified = 1;
                return;
            }
            st->doitm_offered = 1;
            ssize_t n2 = pread(fd, &uarch_ctl, sizeof(uarch_ctl), (off_t)MSR_UARCH_MISC_CTL);
            close(fd);
            if (n2 == (ssize_t)sizeof(uarch_ctl)) {
                st->dit_raw_after = uarch_ctl;
                st->dit_readback_verified = 1;
                if ((uarch_ctl & UARCH_MISC_CTL_DOITM) != 0) {
                    st->dit_enabled = 1;
                    snprintf(st->doitm_status, sizeof(st->doitm_status), "enabled_msr_verified");
                    snprintf(st->dit_state, sizeof(st->dit_state), "x86_64:DOITM=on(msr_verified)");
                } else {
                    st->dit_enabled = 0;
                    snprintf(st->doitm_status, sizeof(st->doitm_status), "offered_disabled_msr");
                    snprintf(st->dit_state, sizeof(st->dit_state), "x86_64:DOITM=off(msr_verified)");
                }
                return;
            }
        } else {
            close(fd);
        }
    }
#endif

    /* Fallback in unprivileged userspace / Silo enclave boot-attested mode */
    const char *env_state = getenv("SILO_DOITM_STATE");
    if (env_state && strcmp(env_state, "on") == 0) {
        st->doitm_offered = 1;
        st->dit_enabled = 1;
        st->dit_readback_verified = 1;
        snprintf(st->doitm_status, sizeof(st->doitm_status), "enabled_silo_boot_attested");
        snprintf(st->dit_state, sizeof(st->dit_state), "x86_64:DOITM=on(silo_boot_attested)");
    } else if (env_state && strcmp(env_state, "off") == 0) {
        st->doitm_offered = 1;
        st->dit_enabled = 0;
        st->dit_readback_verified = 1;
        snprintf(st->doitm_status, sizeof(st->doitm_status), "offered_disabled_boot_attested");
        snprintf(st->dit_state, sizeof(st->dit_state), "x86_64:DOITM=off(silo_boot_attested)");
    } else {
        /* Honest ring-3 reporting: CPUID advertises IA32_ARCH_CAPABILITIES, MSR unreadable */
        st->doitm_offered = -1;
        st->dit_enabled = 0;
        st->dit_readback_verified = 0;
        snprintf(st->doitm_status, sizeof(st->doitm_status), "cpuid_arch_caps_msr_unprivileged");
        snprintf(st->dit_state, sizeof(st->dit_state), "x86_64:DOITM=unknown(msr_unprivileged)");
    }
}

static const char *TIMER_NAME = "rdtscp+lfence";
static const char *ISA_NAME = "x86_64";

#elif defined(__aarch64__)
/* TODO(arm64): Full ARM64/Apple Silicon PSTATE.DIT stepping certification is deferred
 * behind x86-64 Linux ELF server/enclave certification. Retained for local host testing. */
#define BATCH_SIZE 1024
static inline uint64_t read_timer(void) {
    uint64_t t;
    asm volatile("isb\n\tmrs %0, cntvct_el0\n\tisb" : "=r"(t) :: "memory");
    return t;
}

static void probe_hardware_timing_state(HardwareTimingState *st) {
    memset(st, 0, sizeof(*st));
    snprintf(st->hypervisor, sizeof(st->hypervisor), "none");
    uint64_t before = 0, after = 0;
    asm volatile("mrs %0, dit" : "=r"(before));
    asm volatile("msr dit, #1\n\tisb" ::: "memory");
    asm volatile("mrs %0, dit" : "=r"(after));
    st->dit_raw_before = before;
    st->dit_raw_after = after;
    st->dit_enabled = (((after >> 24) & 1ULL) == 1ULL) ? 1 : 0;
    st->dit_readback_verified = st->dit_enabled;
    snprintf(st->doitm_status, sizeof(st->doitm_status), "not_applicable_arm64_todo");
    snprintf(st->dit_state, sizeof(st->dit_state),
             st->dit_enabled ? "arm64:PSTATE.DIT=1(verified)" : "arm64:PSTATE.DIT=0(failed)");
}

static const char *TIMER_NAME = "cntvct_el0+isb";
static const char *ISA_NAME = "arm64";
#else
#error "Unsupported architecture for dudect_oracle"
#endif

static uint64_t g_rng_state = 0x9E3779B97F4A7C15ULL;
static inline uint64_t xorshift64(void) {
    uint64_t x = g_rng_state;
    x ^= x >> 12;
    x ^= x << 25;
    x ^= x >> 27;
    g_rng_state = x;
    return x * 0x2545F4914F6CDD1DULL;
}

static void get_cpu_stepping(char *buf, size_t len, char *brand_buf, size_t brand_len) {
    snprintf(buf, len, "unknown");
    snprintf(brand_buf, brand_len, "unknown");
#if defined(__x86_64__)
    uint32_t r[4] = {0, 0, 0, 0};
    run_cpuid(1, 0, r);
    unsigned stepping = r[0] & 0xFu;
    unsigned model = ((r[0] >> 4) & 0xFu) | (((r[0] >> 16) & 0xFu) << 4);
    unsigned family = ((r[0] >> 8) & 0xFu) + ((r[0] >> 20) & 0xFFu);
    snprintf(buf, len, "x86_64-fam%u-mod%u-step%u", family, model, stepping);

    run_cpuid(0x80000000u, 0, r);
    if (r[0] >= 0x80000004u && brand_len >= 49) {
        uint32_t b[12];
        run_cpuid(0x80000002u, 0, &b[0]);
        run_cpuid(0x80000003u, 0, &b[4]);
        run_cpuid(0x80000004u, 0, &b[8]);
        char raw[49];
        memcpy(raw, b, 48);
        raw[48] = '\0';
        const char *p = raw;
        while (*p == ' ') p++;
        snprintf(brand_buf, brand_len, "%s", p);
    }
#elif defined(__APPLE__)
    size_t sz = len - 1;
    if (sysctlbyname("machdep.cpu.brand_string", buf, &sz, NULL, 0) == 0 && sz > 0) {
        buf[sz] = '\0';
        snprintf(brand_buf, brand_len, "%s", buf);
    }
#else
    FILE *f = fopen("/proc/cpuinfo", "r");
    if (f) {
        char line[256];
        while (fgets(line, sizeof(line), f)) {
            if (strncmp(line, "model name", 10) == 0 || strncmp(line, "CPU part", 8) == 0) {
                char *colon = strchr(line, ':');
                if (colon) {
                    colon++;
                    while (*colon == ' ' || *colon == '\t') colon++;
                    size_t n = strcspn(colon, "\r\n");
                    if (n >= len) n = len - 1;
                    memcpy(buf, colon, n);
                    buf[n] = '\0';
                    snprintf(brand_buf, brand_len, "%s", buf);
                    break;
                }
            }
        }
        fclose(f);
    }
#endif
}

static int cmp_u64(const void *a, const void *b) {
    uint64_t va = *(const uint64_t *)a;
    uint64_t vb = *(const uint64_t *)b;
    return (va > vb) - (va < vb);
}

typedef struct {
    const char *symbol;
    const char *generator;
    double mean0;
    double mean1;
    double t_stat;
    double abs_t;
    int leak_detected;
} DudectResult;

static DudectResult compute_welch(const char *symbol, const char *generator,
                                  uint64_t *s0, int n0, uint64_t *s1, int n1) {
    qsort(s0, (size_t)n0, sizeof(uint64_t), cmp_u64);
    qsort(s1, (size_t)n1, sizeof(uint64_t), cmp_u64);
    int k0 = (n0 * 90) / 100;
    int k1 = (n1 * 90) / 100;
    int lo0 = (n0 * 5) / 100;
    int lo1 = (n1 * 5) / 100;

    double sum0 = 0.0, sum1 = 0.0;
    int c0 = k0 - lo0, c1 = k1 - lo1;
    for (int i = lo0; i < k0; i++) sum0 += (double)s0[i];
    for (int i = lo1; i < k1; i++) sum1 += (double)s1[i];
    double m0 = sum0 / (double)c0;
    double m1 = sum1 / (double)c1;

    double v0 = 0.0, v1 = 0.0;
    for (int i = lo0; i < k0; i++) {
        double d = (double)s0[i] - m0;
        v0 += d * d;
    }
    for (int i = lo1; i < k1; i++) {
        double d = (double)s1[i] - m1;
        v1 += d * d;
    }
    v0 /= (double)(c0 - 1);
    v1 /= (double)(c1 - 1);

    double denom = sqrt(v0 / (double)c0 + v1 / (double)c1);
    double t = (denom > 1e-12) ? ((m0 - m1) / denom) : 0.0;
    double at = fabs(t);

    DudectResult res;
    res.symbol = symbol;
    res.generator = generator;
    res.mean0 = m0;
    res.mean1 = m1;
    res.t_stat = t;
    res.abs_t = at;
    res.leak_detected = (at >= T_THRESHOLD) ? 1 : 0;
    return res;
}

static volatile uint64_t g_sink = 0;

/* Mapped target pages for pointer-shaped (DMP / GoFetch) Class-1 generator. */
#define DMP_PAGES 64
#define DMP_PAGE_U64 (4096 / sizeof(uint64_t))
static uint64_t *g_dmp_target = NULL;

static void init_dmp_target(void) {
    if (g_dmp_target) return;
    void *ptr = NULL;
    if (posix_memalign(&ptr, 4096, DMP_PAGES * 4096) != 0 || !ptr) {
        fprintf(stderr, "error: posix_memalign failed for DMP target\n");
        exit(2);
    }
    g_dmp_target = (uint64_t *)ptr;
    for (size_t i = 0; i < DMP_PAGES; i++) {
        g_dmp_target[i * DMP_PAGE_U64] = 0xCAFEBABE00000000ULL | (uint64_t)i;
    }
}

/* Helper: return 1 iff 256-bit little-endian x < secp256k1 P. */
static int fe_lt_p(const uint64_t x[4]) {
    if (x[3] != ~0ULL || x[2] != ~0ULL || x[1] != ~0ULL) return 1;
    return x[0] < SECP256K1_P0;
}

/* Helper: generate uniform random field element in [0, P). */
static void gen_uniform_fe(uint64_t x[4]) {
    do {
        x[0] = xorshift64();
        x[1] = xorshift64();
        x[2] = xorshift64();
        x[3] = xorshift64();
    } while (!fe_lt_p(x));
}

/* Helper: generate pair (a, b) with a < P, b < P, and a + b < P (no carry-edge). */
static void gen_non_edge_pair(uint64_t a[4], uint64_t b[4]) {
    a[0] = xorshift64();
    a[1] = xorshift64();
    a[2] = xorshift64();
    a[3] = xorshift64() & 0x3FFFFFFFFFFFFFFFULL; /* < 2^254 */
    b[0] = xorshift64();
    b[1] = xorshift64();
    b[2] = xorshift64();
    b[3] = xorshift64() & 0x3FFFFFFFFFFFFFFFULL; /* a + b < 2^255 < P */
}

/*
 * Adversarial Generator 1: 256-bit carry-boundary pair (P <= a + b < 2^256).
 *
 * Picks r in [0, 2^32 + 977), sets target S = P + r in [P, 2^256 - 1], picks
 * a with top limb in [0x4000..0, 0xBFFF..F] (so a < P), and computes b = S - a
 * (so b3 in [0x3FFF..F, 0xBFFF..F], guaranteeing b < P and a + b == P + r).
 */
static void gen_carry_boundary_pair(uint64_t a[4], uint64_t b[4], uint64_t *expected_r_out) {
    uint64_t r = xorshift64() % SECP256K1_C;
    uint64_t s[4] = { SECP256K1_P0 + r, ~0ULL, ~0ULL, ~0ULL };

    a[0] = xorshift64();
    a[1] = xorshift64();
    a[2] = xorshift64();
    a[3] = 0x4000000000000000ULL | (xorshift64() & 0x7FFFFFFFFFFFFFFFULL);

    unsigned __int128 borrow = 0;
    for (int i = 0; i < 4; i++) {
        unsigned __int128 sub = (unsigned __int128)a[i] + borrow;
        if ((unsigned __int128)s[i] >= sub) {
            b[i] = (uint64_t)((unsigned __int128)s[i] - sub);
            borrow = 0;
        } else {
            b[i] = (uint64_t)((((unsigned __int128)1 << 64) + s[i]) - sub);
            borrow = 1;
        }
    }

    if (expected_r_out) *expected_r_out = r;
}

/* Self-check that both 256-bit kernels compute exact (a + b) mod P on carry-boundary pairs. */
static void verify_fe_add256_correctness(void) {
    for (int i = 0; i < 64; i++) {
        uint64_t a[4], b[4], r = 0;
        uint64_t out_ct[4], out_mut[4];
        gen_carry_boundary_pair(a, b, &r);
        if (!fe_lt_p(a) || !fe_lt_p(b)) {
            fprintf(stderr, "internal error: carry-boundary generator produced element >= P\n");
            exit(3);
        }
        bc_ct_fe_add256(out_ct, a, b);
        bc_mut_fe_add256_carry_branch(out_mut, a, b);
        if (out_ct[0] != r || out_ct[1] != 0 || out_ct[2] != 0 || out_ct[3] != 0 ||
            memcmp(out_ct, out_mut, sizeof(out_ct)) != 0) {
            fprintf(stderr, "internal error: fe_add256 arithmetic mismatch on carry-boundary pair\n");
            exit(3);
        }
    }
}

typedef enum {
    EQ_GEN_FIXED_VS_RANDOM = 0,
    EQ_GEN_POINTER_SHAPED  = 1,
    EQ_GEN_HAMMING_WEIGHT  = 2
} EqGenMode;

static DudectResult measure_eq_kernel(const char *name,
                                      uint64_t (*fn)(const uint64_t[4], const uint64_t[4]),
                                      EqGenMode mode) {
    static uint64_t s0[NUM_SAMPLES], s1[NUM_SAMPLES];
    static uint64_t bank0_a[64][4] __attribute__((aligned(64)));
    static uint64_t bank0_b[64][4] __attribute__((aligned(64)));
    static uint64_t bank1_a[64][4] __attribute__((aligned(64)));
    static uint64_t bank1_b[64][4] __attribute__((aligned(64)));
    int n0 = 0, n1 = 0;
    const char *gen_name = "fixed_vs_random";

    const uint64_t seed_limbs[4] = {
        0x1122334455667788ULL, 0x99AABBCCDDEEFF00ULL,
        0x0123456789ABCDEFULL, 0xFEDCBA9876543210ULL
    };

    if (mode == EQ_GEN_FIXED_VS_RANDOM) {
        gen_name = "fixed_vs_random";
        for (int k = 0; k < 64; k++) {
            for (int j = 0; j < 4; j++) {
                uint64_t v = seed_limbs[j] ^ ((uint64_t)k * 0x9E3779B97F4A7C15ULL);
                bank0_a[k][j] = v;
                bank0_b[k][j] = v;
                bank1_a[k][j] = v;
                bank1_b[k][j] = v;
            }
            int diff_limb = (int)(xorshift64() % 5ULL);
            if (diff_limb < 4) {
                bank1_b[k][diff_limb] ^= 1ULL;
            }
        }
    } else if (mode == EQ_GEN_POINTER_SHAPED) {
        /* Adversarial Generator 2: valid canonical heap pointers (DMP/GoFetch target) vs non-pointers.
         * Both classes have equal pairs so only pointer-shaped data values differ. */
        gen_name = "pointer_shaped";
        for (int k = 0; k < 64; k++) {
            for (int j = 0; j < 4; j++) {
                uint64_t nonptr = 0xDEAD000000000000ULL |
                                  (((uint64_t)k * 0x9E3779B97F4A7C15ULL ^ seed_limbs[j]) & 0x0000FFFFFFFFFFFFULL);
                uint64_t valid_ptr = (uint64_t)(uintptr_t)&g_dmp_target[((k + j * 13) & 63) * DMP_PAGE_U64];
                bank0_a[k][j] = nonptr;
                bank0_b[k][j] = nonptr;
                bank1_a[k][j] = valid_ptr;
                bank1_b[k][j] = valid_ptr;
            }
        }
    } else {
        /* Adversarial Generator 3: all-zero (HW=0) vs all-ones (HW=256) Hertzbleed / silent-store classes. */
        gen_name = "hamming_weight";
        for (int k = 0; k < 64; k++) {
            for (int j = 0; j < 4; j++) {
                bank0_a[k][j] = 0ULL;
                bank0_b[k][j] = 0ULL;
                bank1_a[k][j] = ~0ULL;
                bank1_b[k][j] = ~0ULL;
            }
        }
    }

    for (int iter = -WARMUP_SAMPLES; iter < NUM_SAMPLES * 2; iter++) {
        int cls;
        if (iter < 0) cls = (int)(xorshift64() & 1ULL);
        else if (n0 >= NUM_SAMPLES) cls = 1;
        else if (n1 >= NUM_SAMPLES) cls = 0;
        else cls = (int)(xorshift64() & 1ULL);

        uint64_t acc = 0;
        uint64_t (*pa)[4] = cls ? bank1_a : bank0_a;
        uint64_t (*pb)[4] = cls ? bank1_b : bank0_b;
        uint64_t step = (xorshift64() | 1ULL) & 63ULL;
        uint64_t idx = xorshift64() & 63ULL;
        uint64_t t0 = read_timer();
        for (int b = 0; b < BATCH_SIZE; b++) {
            idx = (idx + step) & 63ULL;
            acc ^= fn(pa[idx], pb[idx]);
            asm volatile("" : "+r"(acc));
        }
        uint64_t t1 = read_timer();
        g_sink ^= acc;

        if (iter >= 0) {
            uint64_t dt = (t1 >= t0) ? (t1 - t0) : 0;
            if (cls == 0) s0[n0++] = dt; else s1[n1++] = dt;
        }
    }
    return compute_welch(name, gen_name, s0, n0, s1, n1);
}

typedef enum {
    SEL_GEN_FIXED_VS_RANDOM = 0,
    SEL_GEN_POINTER_SHAPED  = 1,
    SEL_GEN_HAMMING_WEIGHT  = 2
} SelGenMode;

static DudectResult measure_select_kernel(SelGenMode mode) {
    static uint64_t s0[NUM_SAMPLES], s1[NUM_SAMPLES];
    int n0 = 0, n1 = 0;
    const char *gen_name = (mode == SEL_GEN_FIXED_VS_RANDOM) ? "fixed_vs_random"
                         : (mode == SEL_GEN_POINTER_SHAPED)  ? "pointer_shaped"
                         : "hamming_weight";

    for (int iter = -WARMUP_SAMPLES; iter < NUM_SAMPLES * 2; iter++) {
        int cls;
        if (iter < 0) cls = (int)(xorshift64() & 1ULL);
        else if (n0 >= NUM_SAMPLES) cls = 1;
        else if (n1 >= NUM_SAMPLES) cls = 0;
        else cls = (int)(xorshift64() & 1ULL);

        uint64_t mask, a, b;
        if (mode == SEL_GEN_FIXED_VS_RANDOM) {
            mask = (uint64_t)cls;
            a = cls ? 0xA55A5AA5DEADBEEFULL : 0x0000000000000000ULL;
            b = cls ? 0x123456789ABCDEF0ULL : 0xFFFFFFFFFFFFFFFFULL;
        } else if (mode == SEL_GEN_POINTER_SHAPED) {
            size_t p1 = (size_t)(xorshift64() & 63ULL);
            size_t p2 = (size_t)((p1 + 17) & 63ULL);
            mask = (uint64_t)cls;
            a = cls ? (uint64_t)(uintptr_t)&g_dmp_target[p1 * DMP_PAGE_U64] : 0xDEAD000011223344ULL;
            b = cls ? (uint64_t)(uintptr_t)&g_dmp_target[p2 * DMP_PAGE_U64] : 0xBEEF000055667788ULL;
        } else {
            mask = (uint64_t)cls;
            a = cls ? ~0ULL : 0ULL;
            b = cls ? ~0ULL : 0ULL;
        }

        uint64_t acc = 0;
        uint64_t t0 = read_timer();
        for (int i = 0; i < BATCH_SIZE; i++) {
            acc ^= bc_ct_select(mask, a ^ (acc & 1ULL), b);
        }
        uint64_t t1 = read_timer();
        g_sink ^= acc;

        if (iter >= 0) {
            uint64_t dt = (t1 >= t0) ? (t1 - t0) : 0;
            if (cls == 0) s0[n0++] = dt; else s1[n1++] = dt;
        }
    }
    return compute_welch("bc_ct_select", gen_name, s0, n0, s1, n1);
}

typedef enum {
    FE_GEN_UNIFORM_RANDOM  = 0,
    FE_GEN_CARRY_BOUNDARY  = 1,
    FE_GEN_POINTER_SHAPED  = 2,
    FE_GEN_HAMMING_WEIGHT  = 3
} FeGenMode;

static DudectResult measure_fe_add256_kernel(
    const char *name,
    uint64_t (*fn)(uint64_t[4], const uint64_t[4], const uint64_t[4]),
    FeGenMode mode) {
    static uint64_t s0[NUM_SAMPLES], s1[NUM_SAMPLES];
    static uint64_t bank0_a[64][4] __attribute__((aligned(64)));
    static uint64_t bank0_b[64][4] __attribute__((aligned(64)));
    static uint64_t bank1_a[64][4] __attribute__((aligned(64)));
    static uint64_t bank1_b[64][4] __attribute__((aligned(64)));
    int n0 = 0, n1 = 0;
    const char *gen_name = "uniform_random";

    if (mode == FE_GEN_UNIFORM_RANDOM) {
        gen_name = "uniform_random";
        for (int k = 0; k < 64; k++) {
            gen_non_edge_pair(bank0_a[k], bank0_b[k]);
            gen_uniform_fe(bank1_a[k]);
            gen_uniform_fe(bank1_b[k]);
        }
    } else if (mode == FE_GEN_CARRY_BOUNDARY) {
        /* Adversarial Generator 1: 256-bit carry-boundary pairs P <= a + b < 2^256.
         * Class 0: a + b < P (never enters carry-edge).
         * Class 1: 50/50 randomized mix of P <= a + b < 2^256 and a + b < P, maximizing
         *          both branch mispredictions and carry-edge reduction work. */
        gen_name = "carry_boundary";
        for (int k = 0; k < 64; k++) {
            gen_non_edge_pair(bank0_a[k], bank0_b[k]);
            if (xorshift64() & 1ULL) {
                gen_carry_boundary_pair(bank1_a[k], bank1_b[k], NULL);
            } else {
                gen_non_edge_pair(bank1_a[k], bank1_b[k]);
            }
        }
    } else if (mode == FE_GEN_POINTER_SHAPED) {
        gen_name = "pointer_shaped";
        for (int k = 0; k < 64; k++) {
            for (int j = 0; j < 4; j++) {
                /* Class 0: non-pointer high-bit limbs (with top bit clear so a, b < P). */
                bank0_a[k][j] = 0x5EAD000000000000ULL | (xorshift64() & 0x0000FFFFFFFFFFFFULL);
                bank0_b[k][j] = 0x3EEF000000000000ULL | (xorshift64() & 0x0000FFFFFFFFFFFFULL);
                /* Class 1: canonical userspace heap pointers into mapped DMP target pages. */
                bank1_a[k][j] = (uint64_t)(uintptr_t)&g_dmp_target[((k + j * 7) & 63) * DMP_PAGE_U64];
                bank1_b[k][j] = (uint64_t)(uintptr_t)&g_dmp_target[((k + j * 19 + 3) & 63) * DMP_PAGE_U64];
            }
        }
    } else {
        /* Adversarial Generator 3: Hamming-weight extremes (all-0 HW=0 vs P-1 HW=252). */
        gen_name = "hamming_weight";
        for (int k = 0; k < 64; k++) {
            bank0_a[k][0] = 0ULL; bank0_a[k][1] = 0ULL; bank0_a[k][2] = 0ULL; bank0_a[k][3] = 0ULL;
            bank0_b[k][0] = 0ULL; bank0_b[k][1] = 0ULL; bank0_b[k][2] = 0ULL; bank0_b[k][3] = 0ULL;
            bank1_a[k][0] = SECP256K1_P0 - 1ULL; bank1_a[k][1] = ~0ULL; bank1_a[k][2] = ~0ULL; bank1_a[k][3] = ~0ULL;
            bank1_b[k][0] = SECP256K1_P0 - 1ULL; bank1_b[k][1] = ~0ULL; bank1_b[k][2] = ~0ULL; bank1_b[k][3] = ~0ULL;
        }
    }

    uint64_t out[4] __attribute__((aligned(64))) = {0, 0, 0, 0};

    for (int iter = -WARMUP_SAMPLES; iter < NUM_SAMPLES * 2; iter++) {
        int cls;
        if (iter < 0) cls = (int)(xorshift64() & 1ULL);
        else if (n0 >= NUM_SAMPLES) cls = 1;
        else if (n1 >= NUM_SAMPLES) cls = 0;
        else cls = (int)(xorshift64() & 1ULL);

        uint64_t acc = 0;
        uint64_t (*pa)[4] = cls ? bank1_a : bank0_a;
        uint64_t (*pb)[4] = cls ? bank1_b : bank0_b;
        uint64_t step = (xorshift64() | 1ULL) & 63ULL;
        uint64_t idx = xorshift64() & 63ULL;
        uint64_t t0 = read_timer();
        for (int b = 0; b < BATCH_SIZE; b++) {
            idx = (idx + step) & 63ULL;
            acc ^= fn(out, pa[idx], pb[idx]);
            acc ^= out[3];
            asm volatile("" : "+r"(acc));
        }
        uint64_t t1 = read_timer();
        g_sink ^= acc;

        if (iter >= 0) {
            uint64_t dt = (t1 >= t0) ? (t1 - t0) : 0;
            if (cls == 0) s0[n0++] = dt; else s1[n1++] = dt;
        }
    }
    return compute_welch(name, gen_name, s0, n0, s1, n1);
}

static DudectResult measure_div_kernel(void) {
    static uint64_t s0[NUM_SAMPLES], s1[NUM_SAMPLES];
    int n0 = 0, n1 = 0;

    for (int iter = -WARMUP_SAMPLES; iter < NUM_SAMPLES * 2; iter++) {
        int cls;
        if (iter < 0) cls = (int)(xorshift64() & 1ULL);
        else if (n0 >= NUM_SAMPLES) cls = 1;
        else if (n1 >= NUM_SAMPLES) cls = 0;
        else cls = (int)(xorshift64() & 1ULL);

        uint64_t a = cls ? 0xFFFFFFFFFFFFFFFAULL : 0x0000000000000006ULL;
        uint64_t d = 0x0000000000000003ULL;
        uint64_t acc = 0;
        uint64_t t0 = read_timer();
        for (int i = 0; i < BATCH_SIZE; i++) {
            acc ^= bc_mut_div(a | (acc & 1ULL), d);
        }
        uint64_t t1 = read_timer();
        g_sink ^= acc;

        if (iter >= 0) {
            uint64_t dt = (t1 >= t0) ? (t1 - t0) : 0;
            if (cls == 0) s0[n0++] = dt; else s1[n1++] = dt;
        }
    }
    return compute_welch("bc_mut_div", "fixed_vs_random", s0, n0, s1, n1);
}

int main(void) {
    HardwareTimingState hw;
    probe_hardware_timing_state(&hw);
    init_dmp_target();
    verify_fe_add256_correctness();

    char stepping[256];
    char brand[256];
    get_cpu_stepping(stepping, sizeof(stepping), brand, sizeof(brand));

    DudectResult res[14];
    int n = 0;
    /* Clean kernels across baseline + all adversarial Class-1 generators */
    res[n++] = measure_eq_kernel("bc_ct_eq", bc_ct_eq, EQ_GEN_FIXED_VS_RANDOM);
    res[n++] = measure_eq_kernel("bc_ct_eq", bc_ct_eq, EQ_GEN_POINTER_SHAPED);
    res[n++] = measure_eq_kernel("bc_ct_eq", bc_ct_eq, EQ_GEN_HAMMING_WEIGHT);

    res[n++] = measure_select_kernel(SEL_GEN_FIXED_VS_RANDOM);
    res[n++] = measure_select_kernel(SEL_GEN_POINTER_SHAPED);
    res[n++] = measure_select_kernel(SEL_GEN_HAMMING_WEIGHT);

    res[n++] = measure_fe_add256_kernel("bc_ct_fe_add256", bc_ct_fe_add256, FE_GEN_UNIFORM_RANDOM);
    res[n++] = measure_fe_add256_kernel("bc_ct_fe_add256", bc_ct_fe_add256, FE_GEN_CARRY_BOUNDARY);
    res[n++] = measure_fe_add256_kernel("bc_ct_fe_add256", bc_ct_fe_add256, FE_GEN_POINTER_SHAPED);
    res[n++] = measure_fe_add256_kernel("bc_ct_fe_add256", bc_ct_fe_add256, FE_GEN_HAMMING_WEIGHT);

    /* Deliberate leaky controls (including 2^-224 uniform blind-spot vs carry-boundary proof) */
    res[n++] = measure_eq_kernel("bc_mut_branch", bc_mut_branch, EQ_GEN_FIXED_VS_RANDOM);
    res[n++] = measure_div_kernel();
    res[n++] = measure_fe_add256_kernel("bc_mut_fe_add256_carry_branch", bc_mut_fe_add256_carry_branch, FE_GEN_UNIFORM_RANDOM);
    res[n++] = measure_fe_add256_kernel("bc_mut_fe_add256_carry_branch", bc_mut_fe_add256_carry_branch, FE_GEN_CARRY_BOUNDARY);

    printf("{\n");
    printf("  \"isa\": \"%s\",\n", ISA_NAME);
    printf("  \"cpu_stepping\": \"%s\",\n", stepping);
    printf("  \"cpu_brand\": \"%s\",\n", brand);
    printf("  \"hypervisor\": \"%s\",\n", hw.hypervisor);
    printf("  \"tdx_guest\": %s,\n", hw.tdx_guest ? "true" : "false");
    printf("  \"timer\": \"%s\",\n", TIMER_NAME);
    printf("  \"dit_enabled\": %s,\n", hw.dit_enabled ? "true" : "false");
    printf("  \"dit_readback_verified\": %s,\n", hw.dit_readback_verified ? "true" : "false");
    printf("  \"dit_raw_before\": \"0x%016llx\",\n", (unsigned long long)hw.dit_raw_before);
    printf("  \"dit_raw_after\": \"0x%016llx\",\n", (unsigned long long)hw.dit_raw_after);
    printf("  \"cpuid_arch_caps\": %s,\n", hw.cpuid_arch_caps ? "true" : "false");
    printf("  \"doitm_status\": \"%s\",\n", hw.doitm_status);
    printf("  \"dit_state\": \"%s\",\n", hw.dit_state);
    printf("  \"samples_per_class\": %d,\n", NUM_SAMPLES);
    printf("  \"batch_size\": %d,\n", BATCH_SIZE);
    printf("  \"threshold\": %.1f,\n", T_THRESHOLD);
    printf("  \"results\": [\n");
    for (int i = 0; i < n; i++) {
        printf("    {\"symbol\": \"%s\", \"generator\": \"%s\", \"mean0\": %.3f, \"mean1\": %.3f, \"t_stat\": %.3f, \"abs_t\": %.3f, \"leak_detected\": %s}%s\n",
               res[i].symbol, res[i].generator, res[i].mean0, res[i].mean1,
               res[i].t_stat, res[i].abs_t,
               res[i].leak_detected ? "true" : "false", (i < n - 1) ? "," : "");
    }
    printf("  ]\n");
    printf("}\n");

    free(g_dmp_target);
    return 0;
}
