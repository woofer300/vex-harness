    .text
    .globl solve

fdiv:
    div t0, a0, a1
    rem t1, a0, a1
    beqz t1, 1f
    xor t2, t1, a1
    bgez t2, 1f
    addi t0, t0, -1
1:
    mv a0, t0
    ret

fmod:
    rem t0, a0, a1
    beqz t0, 1f
    xor t2, t0, a1
    bgez t2, 1f
    add t0, t0, a1
1:
    mv a0, t0
    ret

# f(x,y) = x % (4093 * (3 - ((-y) / 2049)))
f:
    addi sp, sp, -16
    sd ra, 8(sp)
    sd s0, 0(sp)
    mv s0, a0
    neg a0, a1
    li a1, 2049
    call fdiv
    li t0, 3
    sub t0, t0, a0
    li t1, 4093
    mul a1, t0, t1
    mv a0, s0
    call fmod
    ld ra, 8(sp)
    ld s0, 0(sp)
    addi sp, sp, 16
    ret

solve:
    addi sp, sp, -64
    sd ra, 56(sp)
    sd s0, 48(sp)
    sd s1, 40(sp)
    sd s2, 32(sp)
    sd s3, 24(sp)
    sd s4, 16(sp)
    mv s0, a7
    mv s1, a6
    mv s2, a5
    mv a0, s0
    mv a1, s1
    call f
    mv s3, a0
    mv a0, s1
    neg a1, s2
    call f
    mv a1, a0
    mv a0, s3
    call f
    mv s3, a0
    mv a0, s2
    li a1, 70000
    call f
    sub s3, s3, a0
    mv a0, s3
    neg a1, s3
    call f
    mv s4, a0
    neg a0, s0
    li a1, 4096
    sub a1, a1, s1
    call f
    addi a0, a0, 2
    mul s4, s4, a0
    mv a0, s3
    li a1, 3
    call fmod
    slt t0, s3, s4
    xori t0, t0, 1
    mul t0, t0, a0
    bnez t0, .Lskip
    mv a0, s2
    li a1, 1001
    call fmod
    li t0, 1000
    mul a1, a0, t0
    mv a0, s2
    call fmod
    mv a1, a0
    li a0, 1099511628211
    call fdiv
    sub a0, s4, a0
    sub a1, s3, a0
    j .Lend
.Lskip:
    mv a0, s3
    li a1, -65537
    call fdiv
    li t0, 9007199254740993
    sub a1, t0, a0
    mv a0, s4
    call fmod
    mv a1, a0
.Lend:
    ld ra, 56(sp)
    ld s0, 48(sp)
    ld s1, 40(sp)
    ld s2, 32(sp)
    ld s3, 24(sp)
    ld s4, 16(sp)
    addi sp, sp, 64
    ret
