    .text
    .globl solve

egcd:
    addi sp, sp, -64
    sd ra, 56(sp)
    sd s0, 48(sp)
    sd s1, 40(sp)
    sd s2, 32(sp)
    mv s0, a0
    mv s1, a1
    mv s2, a2
    bnez s1, .Lrec
    li t0, 1
    sd t0, 0(s2)
    sd zero, 8(s2)
    mv a0, s0
    j .Lret
.Lrec:
    rem t0, s0, s1
    beqz t0, 1f
    xor t1, t0, s1
    bgez t1, 1f
    add t0, t0, s1
1:
    mv a0, s1
    mv a1, t0
    mv a2, s2
    call egcd
    ld t0, 0(s2)
    ld t1, 8(s2)
    sd t1, 0(s2)
    div t2, s0, s1
    rem t3, s0, s1
    beqz t3, 2f
    xor t4, t3, s1
    bgez t4, 2f
    addi t2, t2, -1
2:
    mul t2, t1, t2
    sub t2, t0, t2
    sd t2, 8(s2)
.Lret:
    ld ra, 56(sp)
    ld s0, 48(sp)
    ld s1, 40(sp)
    ld s2, 32(sp)
    addi sp, sp, 64
    ret

solve:
    addi sp, sp, -32
    sd ra, 24(sp)
    sd s0, 16(sp)
    mv s0, a5
    mv a0, a7
    mv a1, a6
    mv a2, a5
    call egcd
    li t0, 1000
    mul t0, a0, t0
    ld t1, 0(s0)
    ld t2, 8(s0)
    li t3, 97
    rem t4, t2, t3
    beqz t4, 3f
    xor t5, t4, t3
    bgez t5, 3f
    add t4, t4, t3
3:
    add t1, t1, t4
    sub a1, t0, t1
    ld ra, 24(sp)
    ld s0, 16(sp)
    addi sp, sp, 32
    ret
