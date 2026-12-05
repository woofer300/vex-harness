    .text
    .p2align 2
    .type mixm, @function
mixm:
    addi    a1, a1, 31
    mul     a0, a0, a1
    mv      a1, a2
    j       .Lfloor_mod
    .size mixm, .-mixm

    .p2align 2
    .type .Lfloor_mod, @function
.Lfloor_mod:
    rem     a0, a0, a1
    beqz    a0, .Lfloor_mod_done
    xor     t0, a0, a1
    bgez    t0, .Lfloor_mod_done
    add     a0, a0, a1
.Lfloor_mod_done:
    ret
    .size .Lfloor_mod, .-.Lfloor_mod

    .p2align 2
    .globl solve
    .type solve, @function
solve:
    addi    sp, sp, -96
    sd      ra, 88(sp)
    sd      s0, 80(sp)
    sd      s1, 72(sp)
    sd      s2, 64(sp)
    sd      s3, 56(sp)
    sd      s4, 48(sp)
    sd      s5, 40(sp)
    sd      s6, 32(sp)
    sd      s7, 24(sp)
    sd      s8, 16(sp)
    sd      s9, 8(sp)

    mv      s0, a7
    mv      s1, a6
    mv      s2, a5

    mv      a0, a4
    mv      a1, s2
    call    .Lfloor_mod
    mv      s3, a0

    li      a0, 7
    mv      a1, s2
    call    .Lfloor_mod
    mul     s4, s3, a0

    li      s5, 1
    li      s6, 2
    li      s7, 3
    li      s8, 1
    li      s9, 0

.Lloop:
    blt     s1, s8, .Ldone

    sub     a0, s3, s6
    add     a1, s4, s7
    mv      a2, s2
    call    mixm

    mv      s3, s4
    mv      s4, s5
    mv      s5, s6
    mv      s6, s7
    mv      s7, a0

    li      a1, 10
    call    .Lfloor_mod
    ld      t1, 0(s0)
    sub     t1, t1, a0
    sd      t1, 0(s0)

    mv      a0, s5
    li      a1, 1000
    call    .Lfloor_mod
    mul     t2, s8, a0
    sub     t1, t1, t2
    add     s9, s9, t1

    slt     t0, s7, s3
    mul     t0, t0, s8
    sub     s9, s9, t0

    addi    s0, s0, 8
    addi    s8, s8, 1
    j       .Lloop

.Ldone:
    sub     t0, s6, s7
    add     t0, s5, t0
    sub     t0, s4, t0
    add     t0, s3, t0
    sub     a1, s9, t0

    ld      s9, 8(sp)
    ld      s8, 16(sp)
    ld      s7, 24(sp)
    ld      s6, 32(sp)
    ld      s5, 40(sp)
    ld      s4, 48(sp)
    ld      s3, 56(sp)
    ld      s2, 64(sp)
    ld      s1, 72(sp)
    ld      s0, 80(sp)
    ld      ra, 88(sp)
    addi    sp, sp, 96
    ret
    .size solve, .-solve