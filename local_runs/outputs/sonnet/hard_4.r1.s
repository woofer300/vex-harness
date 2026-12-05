    .text
    .globl solve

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
    mv s0, a0
    mv s1, a1
    mv s2, a2
    mv s3, a3
    mv s4, a4
    bgt s2, s3, .Lret0
    slli t0, s2, 3
    add t0, s1, t0
    ld t1, -8(t0)
    li t2, 1000003
    bne t1, t2, .Lretmemo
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
    mv t3, s5
    bge s6, s5, .Lpicked
    mv t3, s6
.Lpicked:
    addi t4, t3, 3
    rem t5, s2, t4
    beqz t5, .Lmoddone
    xor t6, t5, t4
    bgez t6, .Lmoddone
    add t5, t5, t4
.Lmoddone:
    slli t0, s2, 3
    add t1, s0, t0
    ld t1, -8(t1)
    sub t1, t1, t5
    add t1, t1, t3
    add t0, s1, t0
    sd t1, -8(t0)
.Lretmemo:
    slli t0, s2, 3
    add t0, s1, t0
    ld a0, -8(t0)
    j .Lend
.Lret0:
    li a0, 0
.Lend:
    ld ra, 72(sp)
    ld s0, 64(sp)
    ld s1, 56(sp)
    ld s2, 48(sp)
    ld s3, 40(sp)
    ld s4, 32(sp)
    ld s5, 24(sp)
    ld s6, 16(sp)
    addi sp, sp, 80
    ret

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
    mv s3, a4
    li t0, 1
.Lloop:
    bgt t0, s1, .Lloopdone
    slli t1, t0, 3
    add t1, s2, t1
    li t2, 1000003
    sd t2, -8(t1)
    addi t0, t0, 1
    j .Lloop
.Lloopdone:
    mv a0, s0
    mv a1, s2
    li a2, 1
    mv a3, s1
    mv a4, s3
    call best
    slli t1, s1, 3
    add t1, s2, t1
    ld t0, -8(t1)
    li t1, 6
    div t2, t0, t1
    rem t3, t0, t1
    beqz t3, .Lfdone
    xor t4, t3, t1
    bgez t4, .Lfdone
    addi t2, t2, -1
.Lfdone:
    sub a1, a0, t2
    ld ra, 40(sp)
    ld s0, 32(sp)
    ld s1, 24(sp)
    ld s2, 16(sp)
    ld s3, 8(sp)
    addi sp, sp, 48
    ret
