    .option norvc
    .text
    .globl _start
_start:
    addi x1, x0, 5
    addi x2, x0, 3
    add  x3, x1, x2
    sub  x4, x3, x1
    and  x5, x4, x1
    or   x6, x5, x3
    xor  x7, x6, x1
    sll  x8, x7, x2
    srl  x9, x8, x5
    andi x10, x9, 31
    ori  x11, x10, 3
    xori x12, x11, -1
    slt  x13, x12, x0
    addi x14, x13, 1024
    addi x0, x14, 1
halt:
    beq x0, x0, halt
