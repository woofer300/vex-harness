    .text
    .p2align 2
    .globl solve
    .type solve, @function
solve:
    li      t0, 1
    li      t1, 0
    li      t2, 0
    li      a4, 3

.Lloop:
    blt     a5, t0, .Ldone

    addi    t3, t0, -1
    slli    t3, t3, 3
    add     t3, a7, t3
    sub     t4, a5, t0
    slli    t4, t4, 3
    add     t4, a6, t4
    ld      t5, 0(t3)
    ld      t6, 0(t4)
    mul     t5, t5, t6

    bge     t5, zero, .Laccumulate
    addi    t2, t2, 1
    div     t6, t5, a4
    rem     a2, t5, a4
    snez    a2, a2
    sub     t6, a2, t6
    sd      t6, 0(t4)

.Laccumulate:
    ld      t6, 0(t3)
    addi    a2, t0, -1
    slli    a2, a2, 3
    add     a2, a6, a2
    ld      a2, 0(a2)
    slt     a2, a2, t6
    xori    a2, a2, 1
    mul     a2, t0, a2
    sub     t5, t5, a2
    add     t1, t1, t5
    addi    t0, t0, 1
    j       .Lloop

.Ldone:
    ld      t3, 0(a6)
    addi    t4, a5, -1
    slli    t4, t4, 3
    add     t4, a7, t4
    ld      t4, 0(t4)
    sub     t3, t3, t4
    add     t3, t2, t3
    li      t4, 2
    sub     t3, t4, t3
    mul     a1, t1, t3
    ret
    .size solve, .-solve