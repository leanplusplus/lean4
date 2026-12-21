/*
 * Minimal freestanding x86-64 Linux ELF runtime shim for linking Lean-generated
 * `silo_lake_e2e` and `silo_lake_leak` modules into real `ELF 64-bit LSB executable, x86-64`
 * binaries via Lake (`LEAN_CC=.../x86_64_elf_cc.py lake build`).
 *
 * Keeps `mi_free`, `lean_dec_ref_cold`, and `lean_alloc_small_object_core` as distinct
 * resolved symbols so Lake's built-in post-link `lean-bincheck sail-audit --strict`
 * observes the real `call mi_free` wipe checkpoint after `lean_memzero_explicit`.
 */
#include <stddef.h>
#include <stdint.h>

typedef struct {
    int32_t  m_rc;
    uint16_t m_cs_sz;
    uint8_t  m_other;
    uint8_t  m_tag;
} lean_object;

__attribute__((noinline, visibility("default")))
void mi_free(void *p) {
    __asm__ __volatile__("" : : "r"(p) : "memory");
}

__attribute__((noinline, visibility("default")))
void free_sized(void *p, size_t sz) {
    __asm__ __volatile__("" : : "r"(p), "r"(sz) : "memory");
}

__attribute__((noinline, visibility("default")))
void free(void *p) {
    __asm__ __volatile__("" : : "r"(p) : "memory");
}

__attribute__((noinline, visibility("default")))
void lean_dec_ref_cold(lean_object *o) {
    __asm__ __volatile__("" : : "r"(o) : "memory");
}

__attribute__((noinline, visibility("default")))
void *lean_alloc_small_object_core(unsigned sz) {
    __asm__ __volatile__("" : : "r"(sz) : "memory");
    return (void *)0;
}

__attribute__((noinline, visibility("default")))
void *mi_malloc(size_t sz) {
    __asm__ __volatile__("" : : "r"(sz) : "memory");
    return (void *)0;
}

__attribute__((noinline, visibility("default")))
void *malloc(size_t sz) {
    __asm__ __volatile__("" : : "r"(sz) : "memory");
    return (void *)0;
}

__attribute__((noinline, visibility("default")))
void lean_inc_heartbeat(void) {}

__attribute__((noinline, visibility("default")))
void lean_notify_assert(const char *fileName, int line, const char *condition) {
    (void)fileName;
    (void)line;
    (void)condition;
}

__attribute__((noinline, noreturn, visibility("default")))
void lean_internal_panic_out_of_memory(void) {
    __builtin_trap();
}

__attribute__((noinline, visibility("default")))
void lean_mark_persistent(lean_object *o) {
    __asm__ __volatile__("" : : "r"(o) : "memory");
}

__attribute__((noinline, visibility("default")))
void lean_initialize_runtime_module(void) {}

__attribute__((noinline, visibility("default")))
void lean_initialize(void) {}

__attribute__((noinline, visibility("default")))
char **lean_setup_args(int argc, char **argv) {
    (void)argc;
    return argv;
}

__attribute__((noinline, visibility("default")))
void lean_io_mark_end_initialization(void) {}

__attribute__((noinline, visibility("default")))
void lean_init_task_manager(void) {}

__attribute__((noinline, visibility("default")))
void lean_finalize_task_manager(void) {}

__attribute__((noinline, visibility("default")))
lean_object *lean_run_main(lean_object *(*main_fn)(int, char **), int argc, char **argv) {
    return main_fn(argc, argv);
}

__attribute__((noinline, visibility("default")))
void lean_io_result_show_error(lean_object *r) {
    __asm__ __volatile__("" : : "r"(r) : "memory");
}

__attribute__((noinline, visibility("default")))
lean_object *initialize_Init(uint8_t builtin) {
    (void)builtin;
    return (lean_object *)1;
}

__attribute__((noinline, visibility("default")))
lean_object *runtime_initialize_Init(uint8_t builtin) {
    (void)builtin;
    return (lean_object *)1;
}

__attribute__((noinline, visibility("default")))
lean_object *meta_initialize_Init(uint8_t builtin) {
    (void)builtin;
    return (lean_object *)1;
}

__attribute__((noinline, visibility("default")))
lean_object *initialize_Init_Init(uint8_t builtin) {
    (void)builtin;
    return (lean_object *)1;
}

__attribute__((noinline, visibility("default")))
lean_object *runtime_initialize_Init_Init(uint8_t builtin) {
    (void)builtin;
    return (lean_object *)1;
}

__attribute__((noinline, visibility("default")))
lean_object *meta_initialize_Init_Init(uint8_t builtin) {
    (void)builtin;
    return (lean_object *)1;
}

__attribute__((noinline, visibility("default")))
uint8_t l_instDecidableEqUInt64(uint64_t a, uint64_t b) {
    return a == b ? 1 : 0;
}

__attribute__((noinline, visibility("default")))
void *memcpy(void *dst, const void *src, size_t n) {
    unsigned char *d = (unsigned char *)dst;
    const unsigned char *s = (const unsigned char *)src;
    for (size_t i = 0; i < n; ++i) d[i] = s[i];
    return dst;
}

__attribute__((noinline, visibility("default")))
void *memset(void *dst, int c, size_t n) {
    unsigned char *d = (unsigned char *)dst;
    for (size_t i = 0; i < n; ++i) d[i] = (unsigned char)c;
    return dst;
}

__attribute__((noinline, visibility("default")))
void _start(void) {
    __asm__ __volatile__(
        "mov $60, %%rax\n\t"
        "xor %%rdi, %%rdi\n\t"
        "syscall\n\t"
        : : : "rax", "rdi"
    );
    __builtin_unreachable();
}
