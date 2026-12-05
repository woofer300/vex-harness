    .text
    .globl solve

probe:
    slli t0, a1, 3
    add t0, a0, t0
    ld t0, -8(t0)
    div t3, t0, a3
    rem t1, t0, a3
    beqz t1, 1f
    xor t2, t1, a3
    bgez t2, 1f
    addi t3, t3, -1
1:
    sub a0, t3, a2
    ret

bsearch:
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
    mv s4, a4
    bgt s1, s2, .Lbase
    add t0, s1, s2
    srai s5, t0, 1
    mv a0, s0
    mv a1, s5
    mv a2, s3
    mv a3, s4
    jal ra, probe
    beqz a0, .Lcase1
    bltz a0, .Lcase2
    mv a0, s0
    mv a1, s1
    addi a2, s5, -1
    mv a3, s3
    mv a4, s4
    jal ra, bsearch
    j .Lepi
.Lcase1:
    addi t0, s1, 3
    mul a0, s5, t0
    j .Lepi
.Lcase2:
    mv a0, s0
    addi a1, s5, 1
    mv a2, s2
    mv a3, s3
    mv a4, s4
    jal ra, bsearch
    j .Lepi
.Lbase:
    neg a0, s1
.Lepi:
    ld ra, 56(sp)
    ld s0, 48(sp)
    ld s1, 40(sp)
    ld s2, 32(sp)
    ld s3, 24(sp)
    ld s4, 16(sp)
    ld s5, 8(sp)
    addi sp, sp, 64
    ret

solve:
    addi sp, sp, -32
    sd ra, 24(sp)
    sd s0, 16(sp)
    sd s1, 8(sp)
    mv s0, a5
    mv s1, a4
    mv a0, a7
    li a1, 1
    mv a2, a6
    mv a3, a5
    mv a4, a4
    jal ra, bsearch
    rem t1, s0, s1
    beqz t1, 2f
    xor t2, t1, s1
    bgez t2, 2f
    add t1, t1, s1
2:
    sub a1, a0, t1
    ld ra, 24(sp)
    ld s0, 16(sp)
    ld s1, 8(sp)
    addi sp, sp, 32
    ret
