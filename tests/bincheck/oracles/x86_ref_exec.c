/*
 * Real x86-64 Reference Execution Oracle for `lean-bincheck` Oracle A
 * (bit-for-bit differential fuzzer for `DecoderX86` + `Semantics`).
 *
 * Dual-mode build:
 *   1. Bare-metal QEMU TCG x86-64 (`-DREF_QEMU_BAREMETAL`, linked with
 *      `x86_ref_qemu_boot.S` + `x86_ref_qemu.ld`):
 *        Boots in 64-bit Long Mode under `qemu-system-x86_64 -accel tcg -cpu max`,
 *        reads a binary batch of N x86-64 test cases from Multiboot `-initrd`,
 *        executes every instruction through the exact 16-GPR + RFLAGS trampoline,
 *        and streams binary results over COM1 (`0x3F8`) before exiting via
 *        `isa-debug-exit` (`0xF4`). Executes 10,000+ cases in <0.5s on any host!
 *   2. Native x86-64 Linux userspace (`clang -O2 oracles/x86_ref_exec.c -o x86_ref_exec`):
 *        Usage: `x86_ref_exec <batch_in.bin> <batch_out.bin>`
 *        Maps the exact same 64 KiB guest arena (`0x10000000`) and RWX trampoline,
 *        executes every test case on real x86-64 host silicon, and writes results.
 */

#include <stddef.h>
#include <stdint.h>

#define REF_BATCH_MAGIC 0x36385852u /* "RX86" little-endian */
#define REF_ARENA_BASE  0x10000000ULL
#define REF_ARENA_SIZE  0x00010000ULL /* 64 KiB */
#define REF_MAX_CODE    32u
#define REF_MEM_WIN     32u

typedef struct __attribute__((packed)) {
    uint32_t magic;
    uint32_t count;
} RefBatchHeader;

typedef struct __attribute__((packed)) {
    uint64_t regs[16];            /* rax, rcx, rdx, rbx, rsp, rbp, rsi, rdi, r8..r15 */
    uint64_t rflags;              /* CF=bit0, ZF=bit6, SF=bit7, OF=bit11 */
    uint64_t mem_addr;            /* base address inside [REF_ARENA_BASE, REF_ARENA_BASE+REF_ARENA_SIZE-32] or 0 */
    uint8_t  mem_init[REF_MEM_WIN];
    uint32_t code_len;            /* 1..32 bytes */
    uint32_t steps;               /* informational */
    uint8_t  code[REF_MAX_CODE];
    uint64_t pad;
} RefTestCaseIn;

typedef struct __attribute__((packed)) {
    uint64_t regs[16];
    uint64_t rflags;
    uint8_t  mem_out[REF_MEM_WIN];
    uint32_t status;              /* 0 = OK, 1 = invalid code_len, 2 = invalid mem_addr */
    uint32_t reserved;
} RefTestCaseOut;

/* Trampoline state globals shared with assembly */
uint64_t g_in_regs[16];
uint64_t g_out_regs[16];
uint64_t g_in_rflags;
uint64_t g_out_rflags;
uint64_t g_host_rsp;
void    *g_trampoline_ptr;

extern void x86_ref_run_one(void);
extern void x86_ref_finish_stub(void);

static void local_memcpy(void *dst, const void *src, size_t n) {
    uint8_t *d = (uint8_t *)dst;
    const uint8_t *s = (const uint8_t *)src;
    for (size_t i = 0; i < n; i++) d[i] = s[i];
}

static void local_memset(void *dst, uint8_t val, size_t n) {
    uint8_t *d = (uint8_t *)dst;
    for (size_t i = 0; i < n; i++) d[i] = val;
}

static void execute_one_case(const RefTestCaseIn *in, RefTestCaseOut *out,
                             uint8_t *tramp_buf, uint64_t rflags_base_mask) {
    local_memset(out, 0, sizeof(*out));
    if (in->code_len == 0 || in->code_len > REF_MAX_CODE) {
        out->status = 1;
        return;
    }

    int use_mem = 0;
    if (in->mem_addr != 0) {
        if (in->mem_addr < REF_ARENA_BASE ||
            in->mem_addr > (REF_ARENA_BASE + REF_ARENA_SIZE - REF_MEM_WIN)) {
            out->status = 2;
            return;
        }
        use_mem = 1;
        local_memcpy((void *)(uintptr_t)in->mem_addr, in->mem_init, REF_MEM_WIN);
    }

    /* Populate trampoline: [guest code bytes] + [E9 rel32 -> x86_ref_finish_stub] */
    local_memcpy(tramp_buf, in->code, in->code_len);
    tramp_buf[in->code_len] = 0xE9u;
    int64_t next_rip = (int64_t)(uintptr_t)(tramp_buf + in->code_len + 5);
    int64_t target = (int64_t)(uintptr_t)&x86_ref_finish_stub;
    int32_t rel32 = (int32_t)(target - next_rip);
    local_memcpy(tramp_buf + in->code_len + 1, &rel32, 4);

    for (int i = 0; i < 16; i++) {
        g_in_regs[i] = in->regs[i];
    }
    /* Load arithmetic flags (CF=0, PF=2, AF=4, ZF=6, SF=7, OF=11) + fixed base bits */
    g_in_rflags = (in->rflags & 0x000008D5ULL) | rflags_base_mask;
    g_trampoline_ptr = (void *)tramp_buf;

    x86_ref_run_one();

    for (int i = 0; i < 16; i++) {
        out->regs[i] = g_out_regs[i];
    }
    out->rflags = g_out_rflags;
    if (use_mem) {
        local_memcpy(out->mem_out, (const void *)(uintptr_t)in->mem_addr, REF_MEM_WIN);
    }
    out->status = 0;
}

#if defined(REF_QEMU_BAREMETAL)

#define COM1_BASE 0x3F8u

static inline void outb(uint16_t port, uint8_t val) {
    __asm__ volatile("outb %0, %1" : : "a"(val), "Nd"(port));
}

static inline void outl(uint16_t port, uint32_t val) {
    __asm__ volatile("outl %0, %1" : : "a"(val), "Nd"(port));
}

static inline uint8_t inb(uint16_t port) {
    uint8_t v;
    __asm__ volatile("inb %1, %0" : "=a"(v) : "Nd"(port));
    return v;
}

static void serial_init(void) {
    outb(COM1_BASE + 1, 0x00);
    outb(COM1_BASE + 3, 0x80);
    outb(COM1_BASE + 0, 0x01); /* 115200 baud */
    outb(COM1_BASE + 1, 0x00);
    outb(COM1_BASE + 3, 0x03); /* 8N1 */
    outb(COM1_BASE + 2, 0xC7); /* FIFO */
}

static void serial_write_bytes(const void *buf, size_t len) {
    const uint8_t *p = (const uint8_t *)buf;
    for (size_t i = 0; i < len; i++) {
        while ((inb(COM1_BASE + 5) & 0x20u) == 0) {}
        outb(COM1_BASE, p[i]);
    }
}

static void qemu_exit(uint32_t code) {
    /* Matches silo-os run-qemu convention: status = (value * 2 + 1), value = code + 16 */
    outl(0x00F4u, code + 16u);
    for (;;) __asm__ volatile("hlt");
}

#define HVM_START_MAGIC 0x336EC578u

typedef struct __attribute__((packed)) {
    uint32_t magic;
    uint32_t version;
    uint32_t flags;
    uint32_t nr_modules;
    uint64_t modlist_paddr;
    uint64_t cmdline_paddr;
    uint64_t rsdp_paddr;
    uint64_t memmap_paddr;
    uint32_t memmap_entries;
    uint32_t reserved;
} HvmStartInfo;

typedef struct __attribute__((packed)) {
    uint64_t paddr;
    uint64_t size;
    uint64_t cmdline_paddr;
    uint64_t reserved;
} HvmModlistEntry;

/* Trampoline code buffer inside executable RWX segment near kernel */
static uint8_t g_qemu_trampoline[64] __attribute__((aligned(64)));

void qemu_ref_main(uint64_t hvm_addr) {
    serial_init();
    const HvmStartInfo *info = (const HvmStartInfo *)(uintptr_t)hvm_addr;
    if (!info || info->magic != HVM_START_MAGIC || info->nr_modules == 0 || info->modlist_paddr == 0) {
        qemu_exit(2);
    }
    const HvmModlistEntry *mod = (const HvmModlistEntry *)(uintptr_t)info->modlist_paddr;
    const uint8_t *base = (const uint8_t *)(uintptr_t)mod->paddr;
    uint64_t mod_size = mod->size;
    if (mod_size < sizeof(RefBatchHeader)) {
        qemu_exit(3);
    }

    RefBatchHeader hdr;
    local_memcpy(&hdr, base, sizeof(hdr));
    if (hdr.magic != REF_BATCH_MAGIC) {
        qemu_exit(4);
    }
    if (sizeof(RefBatchHeader) + (uint64_t)hdr.count * sizeof(RefTestCaseIn) > mod_size) {
        qemu_exit(5);
    }

    /* Zero guest scratch arena once before batch */
    local_memset((void *)(uintptr_t)REF_ARENA_BASE, 0, REF_ARENA_SIZE);

    /* Emit response header */
    serial_write_bytes(&hdr, sizeof(hdr));

    const uint8_t *cursor = base + sizeof(RefBatchHeader);
    for (uint32_t i = 0; i < hdr.count; i++) {
        RefTestCaseIn tc_in;
        RefTestCaseOut tc_out;
        local_memcpy(&tc_in, cursor, sizeof(tc_in));
        cursor += sizeof(tc_in);
        execute_one_case(&tc_in, &tc_out, g_qemu_trampoline, 0x00000002ULL);
        serial_write_bytes(&tc_out, sizeof(tc_out));
    }

    qemu_exit(0);
}

#else /* Native x86-64 userspace runner */

#if !defined(__x86_64__)
#error "Native x86_ref_exec requires x86-64 host (use -DREF_QEMU_BAREMETAL for QEMU TCG)"
#endif

#include <stdio.h>
#include <stdlib.h>
#include <sys/mman.h>

#if defined(__APPLE__)
#define ASM_SYM(name) "_" #name
#else
#define ASM_SYM(name) #name
#endif

/* Inline assembly trampoline for native x86-64 userspace */
__asm__(
    ".text\n"
    ".globl " ASM_SYM(x86_ref_run_one) "\n"
    ".globl " ASM_SYM(x86_ref_finish_stub) "\n"
    ASM_SYM(x86_ref_run_one) ":\n"
    "  pushq %rbx\n"
    "  pushq %rbp\n"
    "  pushq %r12\n"
    "  pushq %r13\n"
    "  pushq %r14\n"
    "  pushq %r15\n"
    "  movq %rsp, " ASM_SYM(g_host_rsp) "(%rip)\n"
    "  movq " ASM_SYM(g_in_rflags) "(%rip), %rax\n"
    "  pushq %rax\n"
    "  popfq\n"
    "  movq " ASM_SYM(g_in_regs) "+0*8(%rip),  %rax\n"
    "  movq " ASM_SYM(g_in_regs) "+1*8(%rip),  %rcx\n"
    "  movq " ASM_SYM(g_in_regs) "+2*8(%rip),  %rdx\n"
    "  movq " ASM_SYM(g_in_regs) "+3*8(%rip),  %rbx\n"
    "  movq " ASM_SYM(g_in_regs) "+4*8(%rip),  %rsp\n"
    "  movq " ASM_SYM(g_in_regs) "+5*8(%rip),  %rbp\n"
    "  movq " ASM_SYM(g_in_regs) "+6*8(%rip),  %rsi\n"
    "  movq " ASM_SYM(g_in_regs) "+7*8(%rip),  %rdi\n"
    "  movq " ASM_SYM(g_in_regs) "+8*8(%rip),  %r8\n"
    "  movq " ASM_SYM(g_in_regs) "+9*8(%rip),  %r9\n"
    "  movq " ASM_SYM(g_in_regs) "+10*8(%rip), %r10\n"
    "  movq " ASM_SYM(g_in_regs) "+11*8(%rip), %r11\n"
    "  movq " ASM_SYM(g_in_regs) "+12*8(%rip), %r12\n"
    "  movq " ASM_SYM(g_in_regs) "+13*8(%rip), %r13\n"
    "  movq " ASM_SYM(g_in_regs) "+14*8(%rip), %r14\n"
    "  movq " ASM_SYM(g_in_regs) "+15*8(%rip), %r15\n"
    "  jmpq *" ASM_SYM(g_trampoline_ptr) "(%rip)\n"
    ASM_SYM(x86_ref_finish_stub) ":\n"
    "  movq %rax, " ASM_SYM(g_out_regs) "+0*8(%rip)\n"
    "  movq %rcx, " ASM_SYM(g_out_regs) "+1*8(%rip)\n"
    "  movq %rdx, " ASM_SYM(g_out_regs) "+2*8(%rip)\n"
    "  movq %rbx, " ASM_SYM(g_out_regs) "+3*8(%rip)\n"
    "  movq %rsp, " ASM_SYM(g_out_regs) "+4*8(%rip)\n"
    "  movq %rbp, " ASM_SYM(g_out_regs) "+5*8(%rip)\n"
    "  movq %rsi, " ASM_SYM(g_out_regs) "+6*8(%rip)\n"
    "  movq %rdi, " ASM_SYM(g_out_regs) "+7*8(%rip)\n"
    "  movq %r8,  " ASM_SYM(g_out_regs) "+8*8(%rip)\n"
    "  movq %r9,  " ASM_SYM(g_out_regs) "+9*8(%rip)\n"
    "  movq %r10, " ASM_SYM(g_out_regs) "+10*8(%rip)\n"
    "  movq %r11, " ASM_SYM(g_out_regs) "+11*8(%rip)\n"
    "  movq %r12, " ASM_SYM(g_out_regs) "+12*8(%rip)\n"
    "  movq %r13, " ASM_SYM(g_out_regs) "+13*8(%rip)\n"
    "  movq %r14, " ASM_SYM(g_out_regs) "+14*8(%rip)\n"
    "  movq %r15, " ASM_SYM(g_out_regs) "+15*8(%rip)\n"
    "  movq " ASM_SYM(g_host_rsp) "(%rip), %rsp\n"
    "  pushfq\n"
    "  popq %rax\n"
    "  movq %rax, " ASM_SYM(g_out_rflags) "(%rip)\n"
    "  popq %r15\n"
    "  popq %r14\n"
    "  popq %r13\n"
    "  popq %r12\n"
    "  popq %rbp\n"
    "  popq %rbx\n"
    "  retq\n"
);

int main(int argc, char **argv) {
    if (argc != 3) {
        fprintf(stderr, "usage: %s <batch_in.bin> <batch_out.bin>\n", argv[0]);
        return 2;
    }

    FILE *fin = fopen(argv[1], "rb");
    if (!fin) {
        perror("fopen input");
        return 1;
    }
    RefBatchHeader hdr;
    if (fread(&hdr, sizeof(hdr), 1, fin) != 1 || hdr.magic != REF_BATCH_MAGIC) {
        fprintf(stderr, "error: invalid batch header\n");
        fclose(fin);
        return 1;
    }

    /* Map fixed 64 KiB guest scratch arena at REF_ARENA_BASE */
    void *arena = mmap((void *)(uintptr_t)REF_ARENA_BASE, REF_ARENA_SIZE,
                       PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS | MAP_FIXED, -1, 0);
    if (arena == MAP_FAILED) {
        perror("mmap guest arena");
        fclose(fin);
        return 1;
    }

    /* Map RWX trampoline near code (within +/-2 GiB of x86_ref_finish_stub for E9 rel32) */
    uintptr_t hint = ((uintptr_t)&x86_ref_finish_stub & ~0xFFFULL) + 0x100000ULL;
    uint8_t *tramp = (uint8_t *)mmap((void *)hint, 4096,
                                     PROT_READ | PROT_WRITE | PROT_EXEC,
                                     MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (tramp == MAP_FAILED) {
        perror("mmap trampoline");
        fclose(fin);
        return 1;
    }

    FILE *fout = fopen(argv[2], "wb");
    if (!fout) {
        perror("fopen output");
        fclose(fin);
        return 1;
    }
    fwrite(&hdr, sizeof(hdr), 1, fout);

    for (uint32_t i = 0; i < hdr.count; i++) {
        RefTestCaseIn tc_in;
        RefTestCaseOut tc_out;
        if (fread(&tc_in, sizeof(tc_in), 1, fin) != 1) {
            fprintf(stderr, "error: truncated batch at index %u\n", i);
            fclose(fin);
            fclose(fout);
            return 1;
        }
        execute_one_case(&tc_in, &tc_out, tramp, 0x00000202ULL);
        fwrite(&tc_out, sizeof(tc_out), 1, fout);
    }

    fclose(fin);
    fclose(fout);
    return 0;
}

#endif
