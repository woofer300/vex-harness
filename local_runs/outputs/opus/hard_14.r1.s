    .text
    .globl cmp
    .type cmp, @function
# cmp(a, b) standard LP64: a0, a1 -> a0
cmp:
    slt t0, a0, a1
    slt t1, a1, a0
    sub a0, t0, t1
    ret

    .globl solve
    .type solve, @function
# Vex-ABI: a -> a7, b -> a6, c -> a5, d -> a4, result in a1
solve:
    # t1 = a % 4 (floor)
    li t0, 4
    rem t1, a7, t0
    beqz t1, .Lm1
    xor t2, t1, t0
    bgez t2, .Lm1
    add t1, t1, t0
.Lm1:
    # t4 = (-c) % 4 (floor)
    neg t3, a5
    rem t4, t3, t0
    beqz t4, .Lm2
    xor t2, t4, t0
    bgez t2, .Lm2
    add t4, t4, t0
.Lm2:
    # p = cmp(t1, t4)
    slt t2, t1, t4
    slt t3, t4, t1
    sub t2, t2, t3
    addi t2, t2, 3          # 3 + p
    slt t3, a5, a4
    slt t5, a4, a5
    sub t3, t3, t5          # cmp(c, d)
    mul t2, t3, t2
    addi t2, t2, 9
    slt t3, a7, a6
    slt t5, a6, a7
    sub t3, t3, t5          # cmp(a, b)
    mul t0, t3, t2          # x

    # y = (a < b) < (c < d)
    slt t1, a7, a6
    xori t1, t1, 1
    slt t2, a5, a4
    xori t2, t2, 1
    slt t3, t1, t2
    xori t3, t3, 1          # y

    # z = (-x) % (5 - y) floor
    li t4, 5
    sub t4, t4, t3
    neg t5, t0
    rem t6, t5, t4
    beqz t6, .Lm3
    xor t1, t6, t4
    bgez t1, .Lm3
    add t6, t6, t4
.Lm3:
    mul t1, t0, t3
    bnez t1, .Lelse
    # z = z - (cmp(z, x) * -7)
    slt t1, t6, t0
    slt t2, t0, t6
    sub t1, t1, t2
    li t2, 7
    mul t1, t1, t2
    add t6, t6, t1
    j .Lend
.Lelse:
    # z = cmp(-z, y - x) - z
    neg t1, t6
    sub t2, t3, t0
    slt t4, t1, t2
    slt t5, t2, t1
    sub t4, t4, t5
    sub t6, t4, t6
.Lend:
    # cmp(d, -b)
    neg t1, a6
    slt t2, a4, t1
    slt t4, t1, a4
    sub t2, t2, t4
    sub t2, t3, t2          # y - cmp
    addi t2, t2, 10
    mul t2, t0, t2
    addi t2, t2, 100
    mul a1, t6, t2
    ret
