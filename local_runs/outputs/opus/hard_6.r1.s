    .text
    .globl walk
walk:
    bgt a2, a1, .Lwalk_ret0
    addi sp, sp, -64
    sd ra, 56(sp)
    sd s0, 48(sp)
    sd s1, 40(sp)
    sd s2, 32(sp)
    sd s3, 24(sp)
    sd s4, 16(sp)
    sd s5, 8(sp)
    mv s0, a0
    mv s1, a1
    mv s2, a2
    mv s3, a3
    addi t0, a2, -1
    slli t0, t0, 3
    add t0, a0, t0
    ld t0, 0(t0)
    slli t1, a3, 1
    sub s4, t0, t1
    mv a0, s0
    mv a1, s1
    slli a2, s2, 1
    addi a3, s3, 1
    call walk
    mv s5, a0
    mv a0, s0
    mv a1, s1
    li t0, 3
    mul a2, s2, t0
    addi a3, s3, 1
    call walk
    slt t0, s5, a0
    xori t0, t0, 1
    li t2, 2
    rem t1, s4, t2
    bgez t1, .Lwalk_modok
    addi t1, t1, 2
.Lwalk_modok:
    add t0, t0, t1
    bnez t0, .Lwalk_else
    add a0, s4, a0
    j .Lwalk_epi
.Lwalk_else:
    srai t1, a0, 2
    sub t1, s5, t1
    add a0, s4, t1
.Lwalk_epi:
    ld ra, 56(sp)
    ld s0, 48(sp)
    ld s1, 40(sp)
    ld s2, 32(sp)
    ld s3, 24(sp)
    ld s4, 16(sp)
    ld s5, 8(sp)
    addi sp, sp, 64
    ret
.Lwalk_ret0:
    li a0, 0
    ret

    .globl solve
solve:
    addi sp, sp, -16
    sd ra, 8(sp)
    sd s0, 0(sp)
    mv s0, a7
    mv a0, a7
    mv a1, a6
    li a2, 1
    li a3, 0
    call walk
    ld t0, 0(s0)
    li t1, 10
    rem t2, t0, t1
    bgez t2, .Lsolve_modok
    addi t2, t2, 10
.Lsolve_modok:
    addi t2, t2, 10
    mul a1, a0, t2
    ld ra, 8(sp)
    ld s0, 0(sp)
    addi sp, sp, 16
    ret
