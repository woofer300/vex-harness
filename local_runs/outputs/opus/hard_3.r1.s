    .text
    .globl solve

# egcd(a0=a, a1=b, a2=out) -> a0
egcd:
    bnez a1, .Legcd_rec
    li t0, 1
    sd t0, 0(a2)
    sd zero, 8(a2)
    ret
.Legcd_rec:
    addi sp, sp, -32
    sd ra, 24(sp)
    sd s0, 16(sp)
    sd s1, 8(sp)
    sd s2, 0(sp)
    mv s0, a0
    mv s1, a1
    mv s2, a2
    # t0 = floormod(a, b)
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
    # a0 = g
    ld t0, 0(s2)        # x = out[1]
    ld t1, 8(s2)        # y = out[2]
    sd t1, 0(s2)        # out[1] = y
    # t2 = floordiv(a, b)
    div t2, s0, s1
    rem t3, s0, s1
    beqz t3, 2f
    xor t4, t3, s1
    bgez t4, 2f
    addi t2, t2, -1
2:
    mul t1, t1, t2
    sub t0, t0, t1
    sd t0, 8(s2)        # out[2] = x - y * (a / b)
    ld ra, 24(sp)
    ld s0, 16(sp)
    ld s1, 8(sp)
    ld s2, 0(sp)
    addi sp, sp, 32
    ret

# solve: a7=a, a6=b, a5=out; result in a1
solve:
    addi sp, sp, -16
    sd ra, 8(sp)
    sd s0, 0(sp)
    mv s0, a5
    mv a0, a7
    mv a1, a6
    mv a2, a5
    call egcd
    # g * (1000 - (out[1] + floormod(out[2], 97)))
    ld t0, 8(s0)
    li t1, 97
    rem t2, t0, t1
    bgez t2, 1f
    add t2, t2, t1
1:
    ld t3, 0(s0)
    add t3, t3, t2
    li t4, 1000
    sub t4, t4, t3
    mul a1, a0, t4
    ld ra, 8(sp)
    ld s0, 0(sp)
    addi sp, sp, 16
    ret
