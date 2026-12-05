    .text
    .p2align 2
    .globl solve
    .type solve, @function
solve:
    li      t0, 7
    li      t1, 1
    li      t2, 0

.Lloop:
    blt     a6, t1, .Ldone

    sub     t3, a6, t1
    slli    t3, t3, 3
    add     t3, a7, t3
    ld      t3, 0(t3)
    addi    t3, t3, 31
    mul     t3, t0, t3
    rem     t0, t3, a5
    beqz    t0, .Ltest
    xor     t3, t0, a5
    bge     t3, zero, .Ltest
    add     t0, t0, a5

.Ltest:
    andi    t3, t0, 1
    bnez    t3, .Lodd

    neg     t3, t0
    slli    t4, t1, 1
    div     t5, t3, t4
    rem     t6, t3, t4
    beqz    t6, .Lsubtract
    xor     t6, t6, t4
    bge     t6, zero, .Lsubtract
    addi    t5, t5, -1

.Lsubtract:
    sub     t2, t2, t5
    j       .Ladvance

.Lodd:
    li      t3, -5
    rem     t4, t0, t3
    bge     zero, t4, .Laccumulate
    addi    t4, t4, -5

.Laccumulate:
    add     t2, t2, t4

.Ladvance:
    slli    t3, t1, 1
    add     t1, t3, t1
    j       .Lloop

.Ldone:
    neg     t3, a6
    andi    t3, t3, 3
    add     t3, t2, t3
    li      t4, 2
    sub     t3, t4, t3
    mul     a1, t0, t3
    ret
    .size solve, .-solve