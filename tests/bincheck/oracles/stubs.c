/*
 * Real-binary Mach-O __stubs / ELF @plt resolution corpus (non-tail calls & stubs).
 *
 * Exercises non-tail `bl` / `call` through symbol stubs (`_free`, `_malloc`, `_abort`):
 *   - bc_wipe_nontail_free:   explicit 32B zeroize, non-tail `free(p)`, return 1 (CLEAN)
 *   - bc_mut_wipe_after_free: non-tail `free(p)` BEFORE zeroize (FAIL: missing-wipe)
 *   - bc_alloc_null_check:    non-tail `malloc(n)` + NULL check + `free(p)` (CLEAN)
 *   - bc_mut_abort_stub:      non-tail `abort()` via stub (FAIL: assert-call)
 */

#include <stdint.h>
#include <stdlib.h>

__attribute__((noinline))
uint64_t bc_wipe_nontail_free(uint64_t *p) {
    volatile uint64_t *vp = (volatile uint64_t *)p;
    vp[0] = 0;
    vp[1] = 0;
    vp[2] = 0;
    vp[3] = 0;
    asm volatile("" : : "r"(vp) : "memory");
    free(p);
    return 1;
}

__attribute__((noinline))
uint64_t bc_mut_wipe_after_free(uint64_t *p) {
    free(p);
    volatile uint64_t *vp = (volatile uint64_t *)p;
    vp[0] = 0;
    vp[1] = 0;
    vp[2] = 0;
    vp[3] = 0;
    asm volatile("" : : "r"(vp) : "memory");
    return 1;
}

__attribute__((noinline))
uint64_t bc_alloc_null_check(uint64_t n) {
    void *p = malloc((size_t)n);
    asm volatile("" : "+r"(p) : : "memory");
    if (!p) {
        return 0;
    }
    free(p);
    return 1;
}

__attribute__((noinline))
void bc_mut_abort_stub(uint64_t x) {
    if (x == 0x12345678ULL) {
        abort();
    }
}

int main(void) {
    uint64_t acc = 0;
    uint64_t *p = (uint64_t *)malloc(32);
    if (p) {
        for (int i = 0; i < 4; i++) p[i] = (uint64_t)(i + 1);
        acc ^= bc_wipe_nontail_free(p);
    }
    acc ^= bc_alloc_null_check(32);
    bc_mut_abort_stub(acc);
    return (int)(acc & 1ULL);
}
