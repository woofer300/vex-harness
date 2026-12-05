    .text
    .p2align 2
    .globl solve
    .type solve, @function
solve:
    rem     t0, a5, a6
    beqz    t0, .Lmod_done
    xor     t1, t0, a6
    bgez    t1, .Lmod_done
    add     t0, t0, a6
.Lmod_done:
    addi    t6, a6, -1
    slli    t6, t6, 3
    add     t6, a7, t6

    li      t1, 0
.Lrotate:
    bge     t1, t0, .Lcheck_init
    ld      t3, 0(a7)
    li      t2, 1
    mv      t4, a7
.Lshift:
    bge     t2, a6, .Lshift_done
    ld      t5, 8(t4)
    sd      t5, 0(t4)
    addi    t2, t2, 1
    addi    t4, t4, 8
    j       .Lshift
.Lshift_done:
    sd      t3, 0(t6)
    addi    t1, t1, 1
    j       .Lrotate

.Lcheck_init:
    li      a0, 0
    li      t2, 1
    mv      t4, a7
.Lcheck:
    blt     a6, t2, .Lreturn
    ld      t5, 0(t4)
    sub     t3, t2, t0
    mul     t5, t5, t3
    add     a0, a0, t5
    addi    t2, t2, 1
    addi    t4, t4, 8
    j       .Lcheck

.Lreturn:
    ld      t3, 0(a7)
    ld      t5, 0(t6)
    slt     a1, t5, t3
    xori    a1, a1, 1
    addi    a1, a1, 2
    mul     a1, a0, a1
    ret
    .size solve, .-solve