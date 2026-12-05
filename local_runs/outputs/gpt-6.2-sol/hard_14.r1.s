    .text
    .p2align 2
    .type cmp, @function
cmp:
    slt     t0, a0, a1
    slt     t1, a1, a0
    sub     a0, t0, t1
    ret
    .size cmp, .-cmp

    .p2align 2
    .globl solve
    .type solve, @function
solve:
    addi    sp, sp, -16
    sd      ra, 8(sp)

    mv      a0, a7
    mv      a1, a6
    jal     ra, cmp
    mv      t2, a0

    mv      a0, a5
    mv      a1, a4
    jal     ra, cmp
    mv      t3, a0

    andi    a0, a7, 3
    neg     a1, a5
    andi    a1, a1, 3
    jal     ra, cmp

    addi    t0, a0, 3
    mul     t0, t3, t0
    addi    t0, t0, 9
    mul     t2, t2, t0

    slt     t0, a7, a6
    slt     t1, a5, a4
    slt     t4, t1, t0
    xori    t4, t4, 1

    li      t0, 5
    sub     t0, t0, t4
    neg     t5, t2
    rem     t5, t5, t0
    bge     t5, zero, .Lmod_done
    add     t5, t5, t0
.Lmod_done:
    mul     t0, t2, t4
    bnez    t0, .Lelse

    mv      a0, t5
    mv      a1, t2
    jal     ra, cmp
    li      t0, -7
    mul     t0, a0, t0
    sub     t5, t5, t0
    j       .Lreturn

.Lelse:
    neg     a0, t5
    sub     a1, t4, t2
    jal     ra, cmp
    sub     t5, a0, t5

.Lreturn:
    mv      a0, a4
    neg     a1, a6
    jal     ra, cmp
    sub     t0, t4, a0
    addi    t0, t0, 10
    mul     t0, t2, t0
    addi    t0, t0, 100
    mul     a1, t5, t0

    ld      ra, 8(sp)
    addi    sp, sp, 16
    ret
    .size solve, .-solve