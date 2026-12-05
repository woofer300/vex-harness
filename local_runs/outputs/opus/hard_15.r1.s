    .text

# floor division: a0 = floor(a0 / a1); clobbers t0-t2
vfdiv:
    div t0, a0, a1
    rem t1, a0, a1
    beqz t1, 1f
    xor t2, t1, a1
    bgez t2, 1f
    addi t0, t0, -1
1:
    mv a0, t0
    ret

# floor modulo: a0 = a0 mod a1 (sign of divisor); clobbers t0-t2
vfmod:
    rem t1, a0, a1
    beqz t1, 1f
    xor t2, t1, a1
    bgez t2, 1f
    add t1, t1, a1
1:
    mv a0, t1
    ret

# f(x, y) = x % (4093 * (3 - ((-y) / 2049)))   ; x in a0, y in a1, result a0
f:
    addi sp, sp, -16
    sd ra, 8(sp)
    sd s0, 0(sp)
    mv s0, a0
    neg a0, a1
    li a1, 2049
    call vfdiv
    li t0, 3
    sub a0, t0, a0
    li t0, 4093
    mul a1, t0, a0
    mv a0, s0
    call vfmod
    ld s0, 0(sp)
    ld ra, 8(sp)
    addi sp, sp, 16
    ret

    .globl solve
solve:
    addi sp, sp, -48
    sd ra, 40(sp)
    sd s0, 32(sp)
    sd s1, 24(sp)
    sd s2, 16(sp)
    sd s3, 8(sp)
    sd s4, 0(sp)
    mv s0, a7            # a
    mv s1, a6            # b
    mv s2, a5            # c

    # p = f(f(a,b), f(b,-c)) - f(c,70000)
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
    sub s3, s3, a0       # p

    # q = f(p,-p) * (2 + f(-a, 4096 - b))
    neg a0, s0
    li t0, 4096
    sub a1, t0, s1
    call f
    addi s4, a0, 2
    mv a0, s3
    neg a1, s3
    call f
    mul s4, a0, s4       # q

    # cond = (p < q) * (p % 3)
    mv a0, s3
    li a1, 3
    call vfmod
    slt t0, s3, s4
    xori t0, t0, 1
    mul t0, t0, a0
    bnez t0, .Lelse

    # return p - (q - (1099511628211 / (c % (1000 * (c % 1001)))))
    mv a0, s2
    li a1, 1001
    call vfmod
    li t0, 1000
    mul a1, t0, a0
    mv a0, s2
    call vfmod
    mv a1, a0
    li a0, 1099511628211
    call vfdiv
    sub t0, s4, a0
    sub a1, s3, t0
    j .Lret

.Lelse:
    # return q % (9007199254740993 - (p / -65537))
    mv a0, s3
    li a1, -65537
    call vfdiv
    li t0, 9007199254740993
    sub a1, t0, a0
    mv a0, s4
    call vfmod
    mv a1, a0

.Lret:
    ld s4, 0(sp)
    ld s3, 8(sp)
    ld s2, 16(sp)
    ld s1, 24(sp)
    ld s0, 32(sp)
    ld ra, 40(sp)
    addi sp, sp, 48
    ret
