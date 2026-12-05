    .text
    .option push
    .option norvc
    .p2align 2
    .globl solve
    .type solve, @function
solve:
    li      t0, 2
    addi    t1, a7, 8

.Lupdate:
    blt     a6, t0, .Lscan_init
    ld      t2, 0(t1)
    ld      t3, -8(t1)
    addi    t4, t0, 2
    mul     t2, t2, t4
    sub     t2, t3, t2
    sd      t2, 0(t1)
    addi    t0, t0, 1
    addi    t1, t1, 8
    j       .Lupdate

.Lscan_init:
    ld      a2, 0(a7)
    li      a3, 1
    li      a4, 0
    li      t0, 2
    addi    t1, a7, 8

.Lscan:
    blt     a6, t0, .Lresult
    ld      t2, 0(t1)
    bge     t2, a2, .Lcount
    mv      a2, t2
    mv      a3, t0

.Lcount:
    ld      t3, -8(t1)
    slt     t4, t3, t2
    xori    t4, t4, 1
    add     a4, a4, t4
    addi    t0, t0, 1
    addi    t1, t1, 8
    j       .Lscan

.Lresult:
    li      t0, 1000
    rem     a1, a2, t0
    bge     a1, zero, .Lcombine
    add     a1, a1, t0

.Lcombine:
    sub     t0, a6, a4
    mul     t0, a3, t0
    add     a1, a1, t0
    ret

    .size solve, .-solve
    .option pop