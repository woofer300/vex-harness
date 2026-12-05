    .text
    .p2align 2
    .type small, @function
small:
    slt     t0, a0, a1
    xori    t0, t0, 1
    neg     t1, a1
    slt     t1, t1, a0
    xori    t1, t1, 1
    add     a0, t0, t1
    ret
    .size small, .-small

    .p2align 2
    .type step, @function
step:
    andi    t0, a0, 1
    bnez    t0, .Lstep_odd
    srai    a0, a0, 1
    ret
.Lstep_odd:
    slli    t0, a0, 1
    add     a0, a0, t0
    addi    a0, a0, 1
    ret
    .size step, .-step

    .p2align 2
    .type steps, @function
steps:
    addi    sp, sp, -48
    sd      ra, 40(sp)
    sd      s0, 32(sp)
    sd      s1, 24(sp)
    sd      s2, 16(sp)
    sd      s3, 8(sp)
    mv      s0, a0
    mv      s1, a1
    mv      s2, a2
    li      s3, 0
.Lsteps_test:
    mv      a0, s0
    mv      a1, s1
    call    small
    beqz    a0, .Lsteps_done
    bge     s3, s2, .Lsteps_done
    mv      a0, s0
    call    step
    mv      s0, a0
    addi    s3, s3, 1
    j       .Lsteps_test
.Lsteps_done:
    addi    a0, s0, 100
    mul     a0, s3, a0
    ld      s3, 8(sp)
    ld      s2, 16(sp)
    ld      s1, 24(sp)
    ld      s0, 32(sp)
    ld      ra, 40(sp)
    addi    sp, sp, 48
    ret
    .size steps, .-steps

    .p2align 2
    .globl solve
    .type solve, @function
solve:
    addi    sp, sp, -64
    sd      ra, 56(sp)
    sd      s0, 48(sp)
    sd      s1, 40(sp)
    sd      s2, 32(sp)
    sd      s3, 24(sp)
    sd      s4, 16(sp)
    sd      s5, 8(sp)
    sd      s6, 0(sp)
    mv      s0, a7
    mv      s1, a6
    mv      s2, a5
    li      s3, 1
    li      s4, 0
    li      s5, 0
.Lsolve_test:
    blt     s1, s3, .Lsolve_done
    addi    t0, s3, -1
    slli    t0, t0, 3
    add     s6, s0, t0
    ld      a0, 0(s6)
    mv      a1, s2
    li      a2, 40
    call    steps
    sd      a0, 0(s6)
    li      t0, 7
    rem     a0, a0, t0
    bgez    a0, .Lsolve_mod_done
    addi    a0, a0, 7
.Lsolve_mod_done:
    li      a1, 3
    call    small
    ld      t0, 0(s6)
    bnez    a0, .Lsolve_update_best
    add     s4, s4, t0
    j       .Lsolve_next
.Lsolve_update_best:
    li      t1, 3
    div     t2, t0, t1
    rem     t3, t0, t1
    bgez    t3, .Lsolve_div_done
    addi    t2, t2, -1
.Lsolve_div_done:
    sub     s5, s5, t2
.Lsolve_next:
    addi    s3, s3, 1
    j       .Lsolve_test
.Lsolve_done:
    ld      t0, 0(s0)
    addi    t1, s1, -1
    slli    t1, t1, 3
    add     t1, s0, t1
    ld      t1, 0(t1)
    sub     t0, t0, t1
    add     t0, s5, t0
    sub     a1, s4, t0
    ld      s6, 0(sp)
    ld      s5, 8(sp)
    ld      s4, 16(sp)
    ld      s3, 24(sp)
    ld      s2, 32(sp)
    ld      s1, 40(sp)
    ld      s0, 48(sp)
    ld      ra, 56(sp)
    addi    sp, sp, 64
    ret
    .size solve, .-solve