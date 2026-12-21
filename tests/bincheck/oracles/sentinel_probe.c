/*
 * Oracle 1: Runtime Stack & Heap Sentinel Canary Probe (meta-oracle testing lean-bincheck).
 *
 * Links directly against the `-O3` compiled `corpus.o` (the exact same code audited
 * by `lean-bincheck`) and verifies whether 64-bit secret sentinel bytes
 * (`0xA55A5AA5DEADBEEF`) survive on the heap at `free()` time or on the popped
 * stack frame after `ret`.
 *
 * Build on macOS (ARM64):
 *   clang -O3 -DCORPUS_NO_MAIN -c oracles/corpus.c -o oracles/build/corpus.o
 *   clang -O2 oracles/sentinel_probe.c oracles/build/corpus.o -o oracles/build/sentinel_probe
 *
 * Build on Linux (x86-64):
 *   clang -O3 -DCORPUS_NO_MAIN -c oracles/corpus.c -o oracles/build/corpus.o
 *   clang -O2 -DUSE_WRAP_FREE -Wl,--wrap=free oracles/sentinel_probe.c oracles/build/corpus.o -o oracles/build/sentinel_probe
 */

#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#if !defined(USE_WRAP_FREE)
#include <dlfcn.h>
#endif

#define SENTINEL_WORD 0xA55A5AA5DEADBEEFULL
#define STACK_SCAN_WORDS 64

extern uint64_t bc_ct_eq(const uint64_t a[4], const uint64_t b[4]);
extern uint64_t bc_ct_select(uint64_t mask, uint64_t a, uint64_t b);
extern void     bc_wipe_explicit(uint64_t *p);
extern void     bc_mut_dse_wipe(uint64_t *p);
extern uint64_t bc_mut_spill(uint64_t a, uint64_t b, uint64_t c, uint64_t d);

static void *g_watch_ptr = NULL;
static uint64_t g_captured[4] = {0, 0, 0, 0};
static int g_captured_valid = 0;

static void record_if_watched(void *p) {
    if (p != NULL && p == g_watch_ptr) {
        const volatile uint64_t *vp = (const volatile uint64_t *)p;
        for (int i = 0; i < 4; i++) {
            g_captured[i] = vp[i];
        }
        g_captured_valid = 1;
        g_watch_ptr = NULL;
    }
}

#if defined(USE_WRAP_FREE)
extern void __real_free(void *p);
void __wrap_free(void *p) {
    record_if_watched(p);
    __real_free(p);
}
#else
void free(void *p) {
    static void (*real_free)(void *) = NULL;
    if (!real_free) {
        real_free = (void (*)(void *))dlsym(RTLD_NEXT, "free");
    }
    record_if_watched(p);
    if (real_free) {
        real_free(p);
    }
}
#endif

/* Scrub caller's child stack area before each stack probe to prevent cross-test bleed. */
__attribute__((noinline))
static void scrub_child_stack(void) {
    volatile uint64_t zeroes[STACK_SCAN_WORDS];
    for (int i = 0; i < STACK_SCAN_WORDS; i++) {
        zeroes[i] = 0;
    }
    asm volatile("" : : "r"(zeroes) : "memory");
}

/* Inspect popped callee stack frame immediately after a target function returns. */
__attribute__((noinline))
static int scan_popped_stack(void) {
    uint64_t probe[STACK_SCAN_WORDS];
    const volatile uint64_t *vp = probe;
    asm volatile("" : "+r"(vp) : : "memory");
    int count = 0;
    for (int i = 0; i < STACK_SCAN_WORDS; i++) {
        if (vp[i] == SENTINEL_WORD) {
            count++;
        }
    }
    return count;
}

__attribute__((noinline))
static int probe_heap_wipe(void (*fn)(uint64_t *)) {
    uint64_t *p = (uint64_t *)malloc(32);
    if (!p) return -1;
    volatile uint64_t *vp = (volatile uint64_t *)p;
    for (int i = 0; i < 4; i++) vp[i] = SENTINEL_WORD;
    asm volatile("" : : "r"(vp) : "memory");

    g_captured_valid = 0;
    memset(g_captured, 0, sizeof(g_captured));
    g_watch_ptr = p;
    fn(p);

    if (!g_captured_valid) return -1;
    int surviving = 0;
    for (int i = 0; i < 4; i++) {
        if (g_captured[i] == SENTINEL_WORD) surviving++;
    }
    return surviving;
}

__attribute__((noinline))
static int probe_stack_ct_eq(const uint64_t *a, const uint64_t *b) {
    scrub_child_stack();
    volatile uint64_t r = bc_ct_eq(a, b);
    (void)r;
    return scan_popped_stack();
}

__attribute__((noinline))
static int probe_stack_ct_select(void) {
    scrub_child_stack();
    volatile uint64_t r = bc_ct_select(1ULL, SENTINEL_WORD, SENTINEL_WORD);
    (void)r;
    return scan_popped_stack();
}

__attribute__((noinline))
static int probe_stack_mut_spill(void) {
    scrub_child_stack();
    volatile uint64_t r = bc_mut_spill(SENTINEL_WORD, SENTINEL_WORD, SENTINEL_WORD, SENTINEL_WORD);
    (void)r;
    return scan_popped_stack();
}

int main(void) {
    int heap_explicit = probe_heap_wipe(bc_wipe_explicit);
    int heap_dse      = probe_heap_wipe(bc_mut_dse_wipe);

    uint64_t *sa = (uint64_t *)malloc(32);
    uint64_t *sb = (uint64_t *)malloc(32);
    for (int i = 0; i < 4; i++) {
        sa[i] = SENTINEL_WORD;
        sb[i] = SENTINEL_WORD;
    }
    int stack_ct_eq     = probe_stack_ct_eq(sa, sb);
    int stack_ct_select = probe_stack_ct_select();
    int stack_mut_spill = probe_stack_mut_spill();
    free(sa);
    free(sb);

    printf("{\n");
    printf("  \"sentinel\": \"0x%016llx\",\n", (unsigned long long)SENTINEL_WORD);
    printf("  \"results\": [\n");
    printf("    {\"symbol\": \"bc_wipe_explicit\", \"probe\": \"heap\",  \"surviving_words\": %d, \"surviving_bytes\": %d, \"residue_detected\": %s},\n",
           heap_explicit, heap_explicit > 0 ? heap_explicit * 8 : 0, heap_explicit > 0 ? "true" : "false");
    printf("    {\"symbol\": \"bc_mut_dse_wipe\",  \"probe\": \"heap\",  \"surviving_words\": %d, \"surviving_bytes\": %d, \"residue_detected\": %s},\n",
           heap_dse, heap_dse > 0 ? heap_dse * 8 : 0, heap_dse > 0 ? "true" : "false");
    printf("    {\"symbol\": \"bc_ct_eq\",         \"probe\": \"stack\", \"surviving_words\": %d, \"surviving_bytes\": %d, \"residue_detected\": %s},\n",
           stack_ct_eq, stack_ct_eq > 0 ? stack_ct_eq * 8 : 0, stack_ct_eq > 0 ? "true" : "false");
    printf("    {\"symbol\": \"bc_ct_select\",     \"probe\": \"stack\", \"surviving_words\": %d, \"surviving_bytes\": %d, \"residue_detected\": %s},\n",
           stack_ct_select, stack_ct_select > 0 ? stack_ct_select * 8 : 0, stack_ct_select > 0 ? "true" : "false");
    printf("    {\"symbol\": \"bc_mut_spill\",     \"probe\": \"stack\", \"surviving_words\": %d, \"surviving_bytes\": %d, \"residue_detected\": %s}\n",
           stack_mut_spill, stack_mut_spill > 0 ? stack_mut_spill * 8 : 0, stack_mut_spill > 0 ? "true" : "false");
    printf("  ]\n");
    printf("}\n");
    return (heap_explicit < 0 || heap_dse < 0) ? 2 : 0;
}
