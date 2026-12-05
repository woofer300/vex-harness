    .option norvc
    .text
    .p2align 2
    .globl solve
    .type solve, @function
solve:
    addi    sp, sp, -16
    sd      ra, 8(sp)
    sd      a7, 0(sp)

    mv      a0, a7
    mv      a1, a6
    li      a2, 1
    li      a3, 0
    jal     ra, walk

    ld      t0, 0(sp)
    ld      t0, 0(t0)
    li      t1, 10
    rem     t0, t0, t1
    bgez    t0, .Lsolve_multiply
    add     t0, t0, t1
.Lsolve_multiply:
    add     t0, t0, t1
    mul     a1, a0, t0

    ld      ra, 8(sp)
    addi    sp, sp, 16
    ret
    .size solve, .-solve

    .p2align 2
    .type walk, @function
walk:
    bgt     a2, a1, .Lwalk_zero
    addi    sp, sp, -64
    sd      ra, 56(sp)
    sd      a0, 48(sp)
    sd      a1, 40(sp)
    sd      a2, 32(sp)
    sd      a3, 24(sp)

    addi    t0, a2, -1
    slli    t0, t0, 3
    add     t0, a0, t0
    ld      t0, 0(t0)
    slli    t1, a3, 1
    sub     t0, t0, t1
    sd      t0, 16(sp)

    slli    a2, a2, 1
    addi    a3, a3, 1
    jal     ra, walk
    sd      a0, 8(sp)

    ld      a0, 48(sp)
    ld      a1, 40(sp)
    ld      a2, 32(sp)
    ld      a3, 24(sp)
    li      t0, 3
    mul     a2, a2, t0
    addi    a3, a3, 1
    jal     ra, walk

    ld      t0, 16(sp)
    ld      t1, 8(sp)
    slt     t2, t1, a0
    xori    t2, t2, 1
    andi    t3, t0, 1
    add     t2, t2, t3
    beqz    t2, .Lwalk_add_right

    srai    t2, a0, 2
    sub     t1, t1, t2
    add     a0, t0, t1
    j       .Lwalk_return

.Lwalk_add_right:
    add     a0, t0, a0

.Lwalk_return:
    ld      ra, 56(sp)
    addi    sp, sp, 64
    ret

.Lwalk_zero:
    li      a0, 0
    ret
    .size walk, .-walk

    .section .note.GNU-stack,"",@progbits