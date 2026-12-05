    .text
# best: internal convention
#   a0 = cost, a1 = memo, a2 = i, a3 = n, a4 = pen
#   returns in a5; preserves a0, a1, a3, a4, s0, s1, ra, sp
    .align 2
best:
    bgt a2, a3, .Lbest_zero
    slli t0, a2, 3
    add t0, a1, t0
    ld t1, -8(t0)
    li t2, 1000003
    bne t1, t2, .Lbest_ret_memo
    addi sp, sp, -32
    sd ra, 24(sp)
    sd s0, 16(sp)
    sd s1, 8(sp)
    mv s0, a2
    addi a2, s0, 1
    call best
    mv s1, a5
    addi a2, s0, 2
    call best
    srai t0, a4, 1
    add a5, a5, t0
    blt a5, s1, .Lbest_pick
    mv a5, s1
.Lbest_pick:
    li t1, 3
    rem t0, s0, t1
    bgez t0, .Lbest_modok
    add t0, t0, t1
.Lbest_modok:
    add t0, t0, a5
    slli t1, s0, 3
    add t2, a0, t1
    ld t2, -8(t2)
    sub t2, t2, t0
    add t1, a1, t1
    sd t2, -8(t1)
    mv a5, t2
    mv a2, s0
    ld s1, 8(sp)
    ld s0, 16(sp)
    ld ra, 24(sp)
    addi sp, sp, 32
    ret
.Lbest_ret_memo:
    mv a5, t1
    ret
.Lbest_zero:
    li a5, 0
    ret

    .globl solve
    .align 2
solve:
    addi sp, sp, -16
    sd ra, 8(sp)
    li t0, 1
    li t1, 1000003
    mv t2, a5
.Lsolve_loop:
    bgt t0, a6, .Lsolve_done
    sd t1, 0(t2)
    addi t2, t2, 8
    addi t0, t0, 1
    j .Lsolve_loop
.Lsolve_done:
    mv a0, a7
    mv a1, a5
    li a2, 1
    mv a3, a6
    call best
    slli t0, a3, 3
    add t0, a1, t0
    ld t1, -8(t0)
    li t2, 6
    div t3, t1, t2
    rem t4, t1, t2
    bgez t4, .Lsolve_divok
    addi t3, t3, -1
.Lsolve_divok:
    sub a1, a5, t3
    ld ra, 8(sp)
    addi sp, sp, 16
    ret
