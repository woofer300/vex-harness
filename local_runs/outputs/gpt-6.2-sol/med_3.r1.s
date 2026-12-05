    .text
    .p2align 2
    .globl solve
    .type solve, @function
solve:
    li      t0, 0
    li      t1, 0
    neg     t2, a6

.Ltest:
    blt     a6, a7, .Lbody
    bge     a7, t2, .Ldone

.Lbody:
    div     t3, a7, a6
    rem     t4, a7, a6
    beqz    t4, .Lupdate
    xor     t5, t4, a6
    bgez    t5, .Lupdate
    addi    t3, t3, -1
    add     t4, t4, a6

.Lupdate:
    add     t4, t0, t4
    sub     t1, t1, t4
    mv      a7, t3
    addi    t0, t0, 1
    j       .Ltest

.Ldone:
    sub     t3, a7, t0
    addi    t3, t3, 100
    mul     a1, t1, t3
    ret
    .size solve, .-solve