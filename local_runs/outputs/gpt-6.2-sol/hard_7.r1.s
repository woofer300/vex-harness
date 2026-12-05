    .text
    .p2align 2
    .type ack, @function
ack:
.Lack_loop:
    beqz    a0, .Lack_base
    bnez    a1, .Lack_nested
    addi    a0, a0, -1
    li      a1, 1
    j       .Lack_loop

.Lack_nested:
    addi    sp, sp, -32
    sd      ra, 24(sp)
    sd      a0, 16(sp)
    sd      a2, 8(sp)
    addi    a1, a1, -1
    call    ack
    mv      a1, a0
    ld      a0, 16(sp)
    ld      a2, 8(sp)
    ld      ra, 24(sp)
    addi    sp, sp, 32
    addi    a0, a0, -1
    addi    a2, a2, -1
    j       .Lack_loop

.Lack_base:
    andi    t0, a2, 1
    addi    t0, t0, 1
    add     a0, a1, t0
    ret
    .size ack, .-ack

    .p2align 2
    .globl solve
    .type solve, @function
solve:
    addi    sp, sp, -16
    sd      ra, 8(sp)

    li      t0, 1000
    div     t1, a5, t0
    rem     t2, a5, t0
    slt     t2, t2, zero
    sub     t1, t1, t2
    add     t1, a6, t1
    sub     t1, a7, t1
    li      t0, 3
    sub     t0, t0, t1
    sd      t0, 0(sp)

    mv      a0, a7
    mv      a1, a6
    mv      a2, a5
    call    ack

    ld      t0, 0(sp)
    mul     a1, a0, t0
    ld      ra, 8(sp)
    addi    sp, sp, 16
    ret
    .size solve, .-solve

    .section .note.GNU-stack,"",@progbits