ENTRY(_start)

PHDRS {
    text PT_LOAD FLAGS(7); /* PF_R | PF_W | PF_X (trampoline inside kernel image) */
    note PT_NOTE FLAGS(4);
}

SECTIONS {
    . = 0x00100000;

    .note.Xen : ALIGN(4) {
        KEEP(*(.note.Xen))
    } :text :note

    .text : ALIGN(4096) {
        *(.text.boot)
        *(.text .text.*)
    } :text

    .rodata : ALIGN(4096) {
        *(.rodata .rodata.*)
    } :text

    .data : ALIGN(4096) {
        *(.data .data.*)
    } :text

    .bss : ALIGN(4096) {
        *(.bss .bss.* COMMON)
    } :text
}
