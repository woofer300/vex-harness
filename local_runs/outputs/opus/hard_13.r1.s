    .text
    .globl solve

# half: internal convention a0=x, a1=k, a2=acc, result in a0
    .type half, @function
half:
    addi sp, sp, -48
    sd ra, 40(sp)
    sd s0, 32(sp)
    sd s1, 24(sp)
    sd s2, 16(sp)
    mv s0, a0
    mv s1, a1
    mv s2, a2
    # lt = (x < k) ? 0 : 1
    slt t0, s0, s1
    xori t0, t0, 1
    # gt = (x > -k) ? 0 : 1
    neg t1, s1
    slt t2, t1, s0
    xori t2, t2, 1
    add t0, t0, t2
    bnez t0, .Lhalf_rec
    sub a0, s2, s0
    j .Lhalf_ret
.Lhalf_rec:
    # t1 = floor(x / -3)
    li t0, -3
    div t1, s0, t0
    rem t2, s0, t0
    beqz t2, .Lhalf_d1
    xor t3, t2, t0
    bgez t3, .Lhalf_d1
    addi t1, t1, -1
.Lhalf_d1:
    # t2 = floor(x mod k)
    rem t2, s0, s1
    beqz t2, .Lhalf_m1
    xor t3, t2, s1
    bgez t3, .Lhalf_m1
    add t2, t2, s1
.Lhalf_m1:
    sub t4, s2, t2
    mv a7, t1
    mv a6, s1
    mv a5, t4
    call solve
    sub t0, a1, s0
    sub a0, s2, t0
.Lhalf_ret:
    ld ra, 40(sp)
    ld s0, 32(sp)
    ld s1, 24(sp)
    ld s2, 16(sp)
    addi sp, sp, 48
    ret
    .size half, .-half

# solve: Vex-ABI a7=x, a6=k, a5=acc, result in a1
    .type solve, @function
solve:
    addi sp, sp, -48
    sd ra, 40(sp)
    sd s0, 32(sp)
    sd s1, 24(sp)
    sd s2, 16(sp)
    sd s3, 8(sp)
    mv s0, a7
    mv s1, a6
    mv s2, a5
    # t1 = floor(acc mod 3)
    li t0, 3
    rem t1, s2, t0
    bgez t1, .Lsolve_m1
    addi t1, t1, 3
.Lsolve_m1:
    sub a0, s0, t1
    mv a1, s1
    mv a2, s2
    call half
    mv s3, a0
    # t1 = floor(x mod k)
    rem t1, s0, s1
    beqz t1, .Lsolve_m2
    xor t2, t1, s1
    bgez t2, .Lsolve_m2
    add t1, t1, s1
.Lsolve_m2:
    addi t1, t1, 2
    mul t1, s2, t1
    sub a1, s3, t1
    ld ra, 40(sp)
    ld s0, 32(sp)
    ld s1, 24(sp)
    ld s2, 16(sp)
    ld s3, 8(sp)
    addi sp, sp, 48
    ret
    .size solve, .-solve
