.section .entry.literal, "a", @progbits
.align 4
.Lstack_top:
    .word _stack_top

.section .entry, "ax"
.align  4

.global _start
.type   _start, @function
_start:
  l32r  a1, .Lstack_top
  call8 zero_bss
  call8 firmware_main
1:
  j       1b
.size _start, . - _start