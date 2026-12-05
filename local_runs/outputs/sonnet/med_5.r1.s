    .text
    .globl solve
solve:
    li t0, 1
.L1:
    bgt t0, a6, .L1end
    slli t1, t0, 3
    add t1, t1, a7
    ld t1, -8(t1)
    rem t2, t1, a4
    beqz t2, .Lm
    xor t3, t2, a4
    bgez t3, .Lm
    add t2, t2, a4
.Lm:
    addi t2, t2, 1
    slli t2, t2, 3
    add t2, t2, a5
    addi t2, t2, -8
    ld t4, 0(t2)
    slti t5, t1, 0
    xori t5, t5, 1
    addi t5, t5, 1
    mul t5, t5, t0
    add t4, t4, t5
    sd t4, 0(t2)
    addi t0, t0, 1
    j .L1
.L1end:
    li t0, 1
    li t1, 1
.L2:
    bgt t0, a4, .L2end
    slli t2, t0, 3
    add t2, t2, a5
    ld t2, -8(t2)
    slli t3, t1, 3
    add t3, t3, a5
    ld t3, -8(t3)
    ble t2, t3, .Lskip
    mv t1, t0
.Lskip:
    addi t0, t0, 1
    j .L2
.L2end:
    slli t2, t1, 3
    add t2, t2, a5
    ld t2, -8(t2)
    ld t3, 0(a5)
    slli t3, t3, 1
    sub t2, t2, t3
    addi t2, t2, 1000
    mul a1, t1, t2
    ret
