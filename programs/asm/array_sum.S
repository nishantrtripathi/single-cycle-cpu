    .option norvc
    .text
    .globl _start
_start:
    addi x1, x0, 16
    addi x2, x0, 4
fill:
    sw   x2, -4(x1)
    addi x1, x1, -4
    addi x2, x2, -1
    bne  x2, x0, fill
    addi x3, x0, 16
sum:
    lw   x4, 0(x1)
    add  x2, x2, x4
    addi x1, x1, 4
    bne  x1, x3, sum
    sw   x2, 4(x1)
    lw   x5, 4(x1)
halt:
    beq x0, x0, halt
