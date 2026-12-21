/*
 * Real-binary shift-count & constant-materialization oracle (issue #5).
 *
 * Tests both clean (public / immediate shift counts + 64-bit constant materialization)
 * and secret-count variable shifts on x86-64 (`shl`/`shr`/`sar`/`ror` by `%cl`,
 * `shlx`/`shrx`) and ARM64 (`lsl`/`lsr`/`asr`/`ror` register-count forms):
 *   - bc_shift_pub_imm:     immediate shifts + 64-bit constant materialization (CLEAN)
 *   - bc_shift_pub_var:     variable shifts of secret by PUBLIC count register (CLEAN)
 *   - bc_mut_shift_sec_lsl: variable left shift by SECRET count (FAIL: secret-shift-count)
 *   - bc_mut_shift_sec_lsr: variable right shift of PUBLIC value by SECRET count (FAIL: secret-shift-count)
 *   - bc_mut_shift_sec_asr: variable arithmetic right shift by SECRET count (FAIL: secret-shift-count)
 *   - bc_mut_shift_sec_ror: variable rotate right by SECRET count (FAIL: secret-shift-count)
 */

#include <stdint.h>

__attribute__((noinline))
uint64_t bc_shift_pub_imm(uint64_t secret_x) {
    uint64_t x = secret_x;
    asm volatile("" : "+r"(x));
    uint64_t c = 0x123456789abcdef0ULL;
    uint64_t r = ((x << 7) ^ (x >> 13)) ^ c;
    asm volatile("" : "+r"(r));
    return r;
}

__attribute__((noinline))
uint64_t bc_shift_pub_var(uint64_t secret_x, uint64_t pub_cnt) {
    uint64_t x = secret_x;
    uint64_t c = pub_cnt & 63ULL;
    asm volatile("" : "+r"(x), "+r"(c));
    uint64_t r = (x << c) ^ (x >> c);
    asm volatile("" : "+r"(r));
    return r;
}

__attribute__((noinline))
uint64_t bc_mut_shift_sec_lsl(uint64_t secret_x, uint64_t secret_cnt) {
    uint64_t x = secret_x;
    uint64_t c = secret_cnt & 63ULL;
    asm volatile("" : "+r"(x), "+r"(c));
    return x << c;
}

__attribute__((noinline))
uint64_t bc_mut_shift_sec_lsr(uint64_t pub_x, uint64_t secret_cnt) {
    uint64_t x = pub_x;
    uint64_t c = secret_cnt & 63ULL;
    asm volatile("" : "+r"(x), "+r"(c));
    return x >> c;
}

__attribute__((noinline))
int64_t bc_mut_shift_sec_asr(int64_t secret_x, uint64_t secret_cnt) {
    int64_t x = secret_x;
    uint64_t c = secret_cnt & 63ULL;
    asm volatile("" : "+r"(x), "+r"(c));
    return x >> c;
}

__attribute__((noinline))
uint64_t bc_mut_shift_sec_ror(uint64_t secret_x, uint64_t secret_cnt) {
    uint64_t x = secret_x;
    uint64_t c = secret_cnt & 63ULL;
    asm volatile("" : "+r"(x), "+r"(c));
    return (x >> c) | (x << ((64ULL - c) & 63ULL));
}

int main(void) {
    volatile uint64_t acc = 0;
    acc ^= bc_shift_pub_imm(0xdeadbeefcafebabeULL);
    acc ^= bc_shift_pub_var(0xdeadbeefcafebabeULL, 5);
    acc ^= bc_mut_shift_sec_lsl(0xdeadbeefcafebabeULL, 3);
    acc ^= bc_mut_shift_sec_lsr(0x0123456789abcdefULL, 7);
    acc ^= (uint64_t)bc_mut_shift_sec_asr(-123456789LL, 4);
    acc ^= bc_mut_shift_sec_ror(0xdeadbeefcafebabeULL, 11);
    return (int)(acc & 1ULL);
}
