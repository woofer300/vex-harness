    .text
    .option push
    .option norvc
    .globl solve
    .type solve, @function
    .p2align 2
solve:
    li      t0, 1
.Lcount_loop:
    blt     a6, t0, .Lmode_init
    addi    t1, t0, -1
    slli    t1, t1, 3
    add     t1, a7, t1
    ld      t2, 0(t1)

    rem     t3, t2, a4
    beqz    t3, .Lbucket
    xor     t4, t3, a4
    bgez    t4, .Lbucket
    add     t3, t3, a4
.Lbucket:
    slli    t3, t3, 3
    add     t3, a5, t3
    ld      t4, 0(t3)
    slt     t5, t2, zero
    xori    t5, t5, 1
    addi    t5, t5, 1
    mul     t5, t0, t5
    add     t4, t4, t5
    sd      t4, 0(t3)
    addi    t0, t0, 1
    j       .Lcount_loop

.Lmode_init:
    li      t0, 1
    li      t1, 1
    ld      t2, 0(a5)
    mv      t3, t2
.Lmode_loop:
    blt     a4, t0, .Lresult
    addi    t4, t0, -1
    slli    t4, t4, 3
    add     t4, a5, t4
    ld      t5, 0(t4)
    bge     t3, t5, .Lnext
    mv      t1, t0
    mv      t3, t5
.Lnext:
    addi    t0, t0, 1
    j       .Lmode_loop

.Lresult:
    slli    t2, t2, 1
    sub     t3, t3, t2
    addi    t3, t3, 1000
    mul     a1, t1, t3
    ret
    .size solve, .-solve
    .option pop