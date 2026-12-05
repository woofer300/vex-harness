    .text
    .globl solve
    .type solve, @function
solve:
    addi sp, sp, -80
    sd ra, 72(sp)
    sd s0, 0(sp)
    sd s1, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)

    mv s0, a7          # a
    mv s1, a6          # b
    mv s2, a5          # c
    mv s3, a4          # d
    mv s4, a3          # e
    mv s5, a2          # f
    mv s6, a1          # g

    # cond = (g < 1) * (a % 3)
    slti t0, s6, 1
    xori t0, t0, 1     # vex bool: 0 if g<1
    li t1, 3
    rem t2, s0, t1
    beqz t2, .Lc1
    bgez t2, .Lc1
    add t2, t2, t1
.Lc1:
    mul t0, t0, t2
    bnez t0, .Lrec

    # base: a % (1009 - (b + (c * (2 - (d / (3 + (e - f)))))))
    sub t1, s4, s5
    addi t1, t1, 3
    div t2, s3, t1
    rem t3, s3, t1
    beqz t3, .Lb1
    xor t4, t3, t1
    bgez t4, .Lb1
    addi t2, t2, -1
.Lb1:
    li t4, 2
    sub t2, t4, t2
    mul t2, s2, t2
    add t2, s1, t2
    li t4, 1009
    sub t2, t4, t2
    rem t3, s0, t2
    beqz t3, .Lb2
    xor t4, t3, t2
    bgez t4, .Lb2
    add t3, t3, t2
.Lb2:
    mv a1, t3
    j .Lret

.Lrec:
    # x = solve(b, c, d, e, f, a, g - 1)
    mv a7, s1
    mv a6, s2
    mv a5, s3
    mv a4, s4
    mv a3, s5
    mv a2, s0
    addi a1, s6, -1
    call solve
    mv s7, a1

    # x % 1009
    li t1, 1009
    rem t2, s7, t1
    bgez t2, .Lr1
    add t2, t2, t1
.Lr1:
    # y = solve(g, x % 1009, a, b, c, d, g - 2)
    mv a7, s6
    mv a6, t2
    mv a5, s0
    mv a4, s1
    mv a3, s2
    mv a2, s3
    addi a1, s6, -2
    call solve

    # x - (y + (g * (3 - ((-a) % 7))))
    neg t0, s0
    li t1, 7
    rem t2, t0, t1
    bgez t2, .Lr2
    add t2, t2, t1
.Lr2:
    li t3, 3
    sub t2, t3, t2
    mul t2, s6, t2
    add t2, a1, t2
    sub a1, s7, t2

.Lret:
    ld ra, 72(sp)
    ld s0, 0(sp)
    ld s1, 8(sp)
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    addi sp, sp, 80
    ret
    .size solve, .-solve
