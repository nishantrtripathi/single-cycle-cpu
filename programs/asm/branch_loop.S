    .option norvc
    .text
    .globl _start
_start:
    addi x1, x0, 5
    addi x2, x0, 0
loop:
    beq  x1, x0, done
    add  x2, x2, x1
    addi x1, x1, -1
    bne  x1, x0, loop
    beq  x2, x2, done
    addi x2, x0, -1
done:
    addi x3, x2, -15
halt:
    beq x0, x0, halt
