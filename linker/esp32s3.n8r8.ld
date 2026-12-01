ENTRY(_start)
STACK_SIZE = 0x1000;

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

    /* Use whatever is left after static + stack allocations for the heap */
    __heap_start = ALIGN(__bss_end, 16);
    _stack_bottom = ORIGIN(DRAM) + LENGTH(DRAM) - STACK_SIZE;
    __heap_end = _stack_bottom;

    /* Expose symbols for sbrk */
    end = __heap_start;
    _end = __heap_start;

    .stack (NOLOAD) :
    {
        . = ALIGN(16);
        _stack_bottom = .;
        . += STACK_SIZE;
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

ASSERT(__heap_start <= __heap_end, "Not enough space for DRAM");