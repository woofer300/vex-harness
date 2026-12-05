.text
.globl best
.type best, @function
best:
    addi sp, sp, -80
    sd ra, 72(sp)
    sd s0, 64(sp)
    sd s1, 56(sp)
    sd s2, 48(sp)
    sd s3, 40(sp)
    sd s4, 32(sp)
    sd s5, 24(sp)
    sd s6, 16(sp)
    sd s7, 8(sp)

    mv s0, a0
    mv s1, a1
    mv s2, a2
    mv s3, a3
    mv s4, a4

    blt s3, s2, .Lbest_zero

    addi t0, s2, -1
    slli t0, t0, 3
    add s7, s1, t0
    ld t1, 0(s7)
    li t2, 1000003
    bne t1, t2, .Lbest_cached

    mv a0, s0
    mv a1, s1
    addi a2, s2, 1
    mv a3, s3
    mv a4, s4
    call best
    mv s5, a0

    mv a0, s0
    mv a1, s1
    addi a2, s2, 2
    mv a3, s3
    mv a4, s4
    call best
    srai t0, s4, 1
    add s6, a0, t0

    bge s6, s5, .Lbest_pick_ready
    mv s5, s6
.Lbest_pick_ready:
    addi t0, s5, 3
    rem t1, s2, t0
    beqz t1, .Lbest_mod_ready
    xor t2, t1, t0
    bgez t2, .Lbest_mod_ready
    add t1, t1, t0
.Lbest_mod_ready:
    addi t2, s2, -1
    slli t2, t2, 3
    add t2, s0, t2
    ld t3, 0(t2)
    sub t3, t3, t1
    sd t3, 0(s7)
    mv a0, t3
    j .Lbest_return

.Lbest_cached:
    mv a0, t1
    j .Lbest_return

.Lbest_zero:
    li a0, 0

.Lbest_return:
    ld ra, 72(sp)
    ld s0, 64(sp)
    ld s1, 56(sp)
    ld s2, 48(sp)
    ld s3, 40(sp)
    ld s4, 32(sp)
    ld s5, 24(sp)
    ld s6, 16(sp)
    ld s7, 8(sp)
    addi sp, sp, 80
    ret
.size best, .-best

.globl solve
.type solve, @function
solve:
    addi sp, sp, -48
    sd ra, 40(sp)
    sd s0, 32(sp)
    sd s1, 24(sp)
    sd s2, 16(sp)
    sd s3, 8(sp)
    sd s4, 0(sp)

    mv s0, a7
    mv s1, a6
    mv s2, a5
    mv s3, a4

    li t0, 1
    mv t1, s2
    li t2, 1000003
.Lsolve_init:
    blt s1, t0, .Lsolve_init_done
    sd t2, 0(t1)
    addi t1, t1, 8
    addi t0, t0, 1
    j .Lsolve_init

.Lsolve_init_done:
    mv a0, s0
    mv a1, s2
    li a2, 1
    mv a3, s1
    mv a4, s3
    call best
    mv s4, a0

    addi t0, s1, -1
    slli t0, t0, 3
    add t0, s2, t0
    ld t1, 0(t0)
    li t2, 6
    div t3, t1, t2
    rem t4, t1, t2
    beqz t4, .Lsolve_div_ready
    bgez t4, .Lsolve_div_ready
    addi t3, t3, -1
.Lsolve_div_ready:
    sub a1, s4, t3

    ld ra, 40(sp)
    ld s0, 32(sp)
    ld s1, 24(sp)
    ld s2, 16(sp)
    ld s3, 8(sp)
    ld s4, 0(sp)
    addi sp, sp, 48
    ret
.size solve, .-solve

.section .note.GNU-stack,"",@progbits