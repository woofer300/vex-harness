    .text
    .globl solve

# fmod: a0 = floor(a0 mod a1); clobbers t0, t1
fmod:
    rem t0, a0, a1
    beqz t0, 1f
    xor t1, t0, a1
    bgez t1, 1f
    add t0, t0, a1
1:
    mv a0, t0
    ret

# mixm(a0=a, a1=b, a2=m) -> a0 = (a * (31 + b)) % m
mixm:
    addi a1, a1, 31
    mul a0, a0, a1
    mv a1, a2
    j fmod

solve:
    addi sp, sp, -96
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s1, 16(sp)
    sd s2, 24(sp)
    sd s3, 32(sp)
    sd s4, 40(sp)
    sd s5, 48(sp)
    sd s6, 56(sp)
    sd s7, 64(sp)
    sd s8, 72(sp)
    sd s9, 80(sp)
    sd s10, 88(sp)
    addi sp, sp, -16
    sd s11, 0(sp)

    mv s0, a7
    mv s1, a6
    mv s2, a5
    mv a0, a4
    mv a1, s2
    call fmod
    mv s3, a0
    li a0, 7
    mv a1, s2
    call fmod
    mul a0, s3, a0
    mv a1, s2
    call fmod
    mv s4, a0
    li s5, 1
    li s6, 2
    li s7, 3
    li s8, 0
    li s9, 1
    li s10, 0
.Lloop:
    bgt s9, s1, .Ldone
    sub a0, s3, s6
    add a1, s4, s7
    mv a2, s2
    call mixm
    mv s8, a0
    mv s3, s4
    mv s4, s5
    mv s5, s6
    mv s6, s7
    mv s7, s8
    mv a0, s8
    li a1, 10
    call fmod
    slli t2, s9, 3
    add t2, t2, s0
    ld s11, -8(t2)
    sub s11, s11, a0
    sd s11, -8(t2)
    mv a0, s5
    li a1, 1000
    call fmod
    mul a0, s9, a0
    sub a0, s11, a0
    add s10, s10, a0
    slt t0, s8, s3
    mul t0, t0, s9
    sub s10, s10, t0
    addi s9, s9, 1
    j .Lloop
.Ldone:
    sub t0, s6, s7
    add t0, s5, t0
    sub t0, s4, t0
    add t0, s3, t0
    sub a1, s10, t0

    ld s11, 0(sp)
    addi sp, sp, 16
    ld ra, 0(sp)
    ld s0, 8(sp)
    ld s1, 16(sp)
    ld s2, 24(sp)
    ld s3, 32(sp)
    ld s4, 40(sp)
    ld s5, 48(sp)
    ld s6, 56(sp)
    ld s7, 64(sp)
    ld s8, 72(sp)
    ld s9, 80(sp)
    ld s10, 88(sp)
    addi sp, sp, 96
    ret
