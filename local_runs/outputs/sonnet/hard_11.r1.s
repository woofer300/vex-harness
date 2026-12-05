    .text
    .globl solve
solve:
    addi sp, sp, -96
    sd ra, 88(sp)
    sd s1, 80(sp)
    sd s2, 72(sp)
    sd s3, 64(sp)
    sd s4, 56(sp)
    sd s5, 48(sp)
    sd s6, 40(sp)
    sd s7, 32(sp)
    sd s8, 24(sp)
    sd s9, 16(sp)
    mv s1, a7
    mv s2, a6
    mv s3, a5
    mv s4, a4
    mv s5, a3
    mv s6, a2
    mv s7, a1
    slti t0, s7, 1
    xori t0, t0, 1
    li t1, 3
    rem t1, s1, t1
    bge t1, zero, 1f
    addi t1, t1, 3
1:
    mul t0, t0, t1
    bnez t0, .Lrec
    # base case: a % (1009 - (b + (c * (2 - (d / (3 + (e - f)))))))
    sub a1, s5, s6
    addi a1, a1, 3
    mv a0, s4
    call fdiv
    li t0, 2
    sub t0, t0, a0
    mul t0, s3, t0
    add t0, s2, t0
    li t1, 1009
    sub a1, t1, t0
    mv a0, s1
    call fmod
    mv a1, a0
    j .Lret
.Lrec:
    mv a7, s2
    mv a6, s3
    mv a5, s4
    mv a4, s5
    mv a3, s6
    mv a2, s1
    addi a1, s7, -1
    call solve
    mv s8, a1
    mv a0, s8
    li a1, 1009
    call fmod
    mv a6, a0
    mv a7, s7
    mv a5, s1
    mv a4, s2
    mv a3, s3
    mv a2, s4
    addi a1, s7, -2
    call solve
    mv s9, a1
    neg a0, s1
    li a1, 7
    call fmod
    li t0, 3
    sub t0, t0, a0
    mul t0, s7, t0
    add t0, s9, t0
    sub a1, s8, t0
.Lret:
    ld ra, 88(sp)
    ld s1, 80(sp)
    ld s2, 72(sp)
    ld s3, 64(sp)
    ld s4, 56(sp)
    ld s5, 48(sp)
    ld s6, 40(sp)
    ld s7, 32(sp)
    ld s8, 24(sp)
    ld s9, 16(sp)
    addi sp, sp, 96
    ret

# floor division: a0 = a0 / a1
fdiv:
    div t0, a0, a1
    rem t1, a0, a1
    beqz t1, 1f
    xor t1, t1, a1
    bgez t1, 1f
    addi t0, t0, -1
1:
    mv a0, t0
    ret

# floor modulo: a0 = a0 % a1
fmod:
    rem t0, a0, a1
    beqz t0, 1f
    xor t1, t0, a1
    bgez t1, 1f
    add t0, t0, a1
1:
    mv a0, t0
    ret
