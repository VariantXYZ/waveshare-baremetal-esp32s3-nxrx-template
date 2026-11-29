ENTRY(_start)

MEMORY
{
    IRAM (rx)  : ORIGIN = 0x40378000, LENGTH = 0x20000
    DRAM (rw)  : ORIGIN = 0x3FC90000, LENGTH = 0x20000
}

SECTIONS
{
    .iram :
    {
        . = ALIGN(16);

        KEEP(*(.entry.literal))
        KEEP(*(.entry))

        *(.literal .literal.*)
        *(.text .text.*)

        . = ALIGN(16);
    } > IRAM

    .rodata :
    {
        . = ALIGN(16);
        *(.rodata .rodata.*)
        . = ALIGN(16);
    } > DRAM

    .data :
    {
        . = ALIGN(16);
        *(.data .data.*)
        . = ALIGN(16);
    } > DRAM

    .bss (NOLOAD) :
    {
        . = ALIGN(16);
        __bss_start = .;
        *(.bss .bss.*)
        *(COMMON)
        . = ALIGN(16);
        __bss_end = .;
    } > DRAM

    .stack (NOLOAD) :
    {
        . = ALIGN(16);
        _stack_bottom = .;
        . += 0x1000;
        _stack_top = .;
    } > DRAM

    /DISCARD/ :
    {
        *(.comment)
        *(.note*)
        *(.eh_frame*)
        *(.xtensa.info)
    }
}