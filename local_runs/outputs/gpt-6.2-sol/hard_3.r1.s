    .text
    .p2align 2
    .globl solve
    .type solve, @function
solve:
    addi    sp, sp, -16
    sd      ra, 8(sp)
    sd      a5, 0(sp)

    mv      a0, a7
    mv      a1, a6
    mv      a2, a5
    call    egcd

    ld      t0, 0(sp)
    ld      t1, 0(t0)
    ld      t2, 8(t0)
    li      t3, 97
    rem     t2, t2, t3
    bge     t2, zero, .Lsolve_mod_done
    addi    t2, t2, 97
.Lsolve_mod_done:
    add     t1, t1, t2
    li      t2, 1000
    sub     t2, t2, t1
    mul     a1, a0, t2

    ld      ra, 8(sp)
    addi    sp, sp, 16
    ret
    .size solve, .-solve

    .p2align 2
    .type egcd, @function
egcd:
    bnez    a1, .Legcd_recurse
    li      t0, 1
    sd      t0, 0(a2)
    sd      zero, 8(a2)
    ret

.Legcd_recurse:
    addi    sp, sp, -32
    sd      ra, 24(sp)
    sd      a2, 16(sp)

    div     t0, a0, a1
    rem     t1, a0, a1
    beqz    t1, .Legcd_div_done
    xor     t2, t1, a1
    bge     t2, zero, .Legcd_div_done
    addi    t0, t0, -1
    add     t1, t1, a1
.Legcd_div_done:
    sd      t0, 8(sp)
    mv      a0, a1
    mv      a1, t1
    call    egcd

    ld      a2, 16(sp)
    ld      t0, 8(sp)
    ld      t1, 0(a2)
    ld      t2, 8(a2)
    sd      t2, 0(a2)
    mul     t2, t2, t0
    sub     t1, t1, t2
    sd      t1, 8(a2)

    ld      ra, 24(sp)
    addi    sp, sp, 32
    ret
    .size egcd, .-egcd