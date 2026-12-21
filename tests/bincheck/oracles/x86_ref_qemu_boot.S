/*
 * Minimal Multiboot 1 -> 64-bit Long Mode boot stub + exact 16-GPR/RFLAGS
 * x86-64 instruction trampoline for `oracles/x86_ref_exec.c` under QEMU TCG.
 *
 * Boots `qemu-system-x86_64 -machine q35 -accel tcg -cpu max -m 512M -kernel ...`
 * with 2 MiB identity pages covering physical RAM 0..512 MiB (so 0x00100000 kernel,
 * 0x00200000 trampoline, 0x10000000..0x10010000 guest arena, and -initrd module
 * are all directly mapped, writable, and executable).
 */

/* Xen PVH entry note (`XEN_ELFNOTE_PHYS32_ENTRY` = 18) for direct ELF64 QEMU boot */
.section .note.Xen, "a", @note
.balign 4
    .long 4
    .long 8
    .long 18
    .asciz "Xen"
.balign 4
    .quad _start
.balign 4

.section .text.boot, "ax"
.code32
.global _start
_start:
    cli
    /* Save Multiboot info pointer (ebx) in edi across mode switch */
    movl %ebx, %edi

    /* Zero PML4, PDPT, and PD tables (3 * 4096 bytes) */
    movl $boot_pml4, %esi
    movl %esi, %edx
    xorl %eax, %eax
    movl $(3 * 1024), %ecx
1:
    movl %eax, (%edx)
    addl $4, %edx
    decl %ecx
    jnz 1b

    /* PML4[0] -> boot_pdpt | Present | Write */
    movl $boot_pdpt, %eax
    orl $0x03, %eax
    movl %eax, boot_pml4

    /* PDPT[0] -> boot_pd | Present | Write */
    movl $boot_pd, %eax
    orl $0x03, %eax
    movl %eax, boot_pdpt

    /* PD[0..255]: 256 * 2 MiB = 512 MiB identity map (Present | Write | PS=2MiB) */
    movl $boot_pd, %edx
    xorl %eax, %eax
    movl $256, %ecx
2:
    movl %eax, %ebx
    orl $0x83, %ebx
    movl %ebx, (%edx)
    movl $0, 4(%edx)
    addl $0x00200000, %eax
    addl $8, %edx
    decl %ecx
    jnz 2b

    /* Load CR3 = boot_pml4 */
    movl $boot_pml4, %eax
    movl %eax, %cr3

    /* Enable PAE (CR4.PAE = bit 5) */
    movl %cr4, %eax
    orl $(1 << 5), %eax
    movl %eax, %cr4

    /* Enable Long Mode (IA32_EFER.LME = bit 8) */
    movl $0xC0000080, %ecx
    rdmsr
    orl $(1 << 8), %eax
    wrmsr

    /* Enable Paging (CR0.PG = bit 31) and Protection (CR0.PE = bit 0) */
    movl %cr0, %eax
    orl $0x80000001, %eax
    movl %eax, %cr0

    /* Load 64-bit GDT and far jump to 64-bit entry */
    lgdt gdt64_desc
    ljmp $0x08, $entry64

.align 16
gdt64:
    .quad 0x0000000000000000
    .quad 0x00AF9A000000FFFF   /* 0x08: 64-bit code segment */
    .quad 0x00AF92000000FFFF   /* 0x10: 64-bit data segment */
gdt64_desc:
    .word (gdt64_desc - gdt64 - 1)
    .long gdt64

.section .text, "ax"
.code64
entry64:
    movw $0x10, %ax
    movw %ax, %ds
    movw %ax, %es
    movw %ax, %ss
    movw %ax, %fs
    movw %ax, %gs

    /* Dedicated host stack inside boot BSS (far from guest 0x10000000 arena) */
    leaq boot_stack_top(%rip), %rsp
    /* Zero-extend saved Multiboot info pointer in edi -> rdi (arg0) */
    movl %edi, %edi
    call qemu_ref_main
3:
    hlt
    jmp 3b

/*
 * Exact 16-GPR + RFLAGS execution trampoline.
 *
 * Expects globals populated by C:
 *   g_in_regs[16], g_in_rflags, g_trampoline_ptr
 * Writes exact post-instruction state to:
 *   g_out_regs[16], g_out_rflags
 *
 * The C caller appends `jmp x86_ref_finish_stub` (E9 rel32) right after the
 * guest instruction bytes at `g_trampoline_ptr`. Neither `mov` nor `jmp`
 * modifies RFLAGS or any register.
 */
.global x86_ref_run_one
.global x86_ref_finish_stub
x86_ref_run_one:
    /* Save host callee-saved registers and host rsp */
    pushq %rbx
    pushq %rbp
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15
    movq %rsp, g_host_rsp(%rip)

    /* Load guest RFLAGS while rsp is still valid host stack */
    movq g_in_rflags(%rip), %rax
    pushq %rax
    popfq

    /* Load all 16 guest GPRs (movq never modifies RFLAGS) */
    movq g_in_regs+0*8(%rip),  %rax
    movq g_in_regs+1*8(%rip),  %rcx
    movq g_in_regs+2*8(%rip),  %rdx
    movq g_in_regs+3*8(%rip),  %rbx
    movq g_in_regs+4*8(%rip),  %rsp
    movq g_in_regs+5*8(%rip),  %rbp
    movq g_in_regs+6*8(%rip),  %rsi
    movq g_in_regs+7*8(%rip),  %rdi
    movq g_in_regs+8*8(%rip),  %r8
    movq g_in_regs+9*8(%rip),  %r9
    movq g_in_regs+10*8(%rip), %r10
    movq g_in_regs+11*8(%rip), %r11
    movq g_in_regs+12*8(%rip), %r12
    movq g_in_regs+13*8(%rip), %r13
    movq g_in_regs+14*8(%rip), %r14
    movq g_in_regs+15*8(%rip), %r15

    /* Jump into trampoline without modifying any register or RFLAGS */
    jmpq *g_trampoline_ptr(%rip)

x86_ref_finish_stub:
    /* Capture all 16 final guest GPRs first (movq never modifies RFLAGS) */
    movq %rax, g_out_regs+0*8(%rip)
    movq %rcx, g_out_regs+1*8(%rip)
    movq %rdx, g_out_regs+2*8(%rip)
    movq %rbx, g_out_regs+3*8(%rip)
    movq %rsp, g_out_regs+4*8(%rip)
    movq %rbp, g_out_regs+5*8(%rip)
    movq %rsi, g_out_regs+6*8(%rip)
    movq %rdi, g_out_regs+7*8(%rip)
    movq %r8,  g_out_regs+8*8(%rip)
    movq %r9,  g_out_regs+9*8(%rip)
    movq %r10, g_out_regs+10*8(%rip)
    movq %r11, g_out_regs+11*8(%rip)
    movq %r12, g_out_regs+12*8(%rip)
    movq %r13, g_out_regs+13*8(%rip)
    movq %r14, g_out_regs+14*8(%rip)
    movq %r15, g_out_regs+15*8(%rip)

    /* Restore host stack so pushfq is safe regardless of guest rsp */
    movq g_host_rsp(%rip), %rsp
    pushfq
    popq %rax
    movq %rax, g_out_rflags(%rip)

    /* Restore host callee-saved registers and return to C */
    popq %r15
    popq %r14
    popq %r13
    popq %r12
    popq %rbp
    popq %rbx
    retq

.section .bss, "aw", @nobits
.align 4096
boot_pml4:
    .skip 4096
boot_pdpt:
    .skip 4096
boot_pd:
    .skip 4096
.align 16
boot_stack:
    .skip 16384
boot_stack_top:
