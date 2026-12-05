    .text
    .globl solve
    .type solve, @function
solve:
    li      t0, 7               # h
    li      t1, 1               # i
    li      t2, 0               # lo
.Lloop:
    bgt     t1, a6, .Lend
    # arr[j], j = n - (i - 1); offset = (n - i) * 8
    sub     t3, a6, t1
    slli    t3, t3, 3
    add     t3, a7, t3
    ld      t3, 0(t3)
    addi    t3, t3, 31
    mul     t0, t0, t3
    # h = floormod(h, m)
    rem     t4, t0, a5
    beqz    t4, .Lm1
    xor     t5, t4, a5
    bgez    t5, .Lm1
    add     t4, t4, a5
.Lm1:
    mv      t0, t4
    # cond = floormod(h, 2)
    andi    t4, t0, 1
    bnez    t4, .Lelse
    # lo = lo - floordiv(-h, 2*i)
    neg     t4, t0
    slli    t5, t1, 1
    div     t6, t4, t5
    rem     a0, t4, t5
    beqz    a0, .Ld1
    xor     a0, a0, t5
    bgez    a0, .Ld1
    addi    t6, t6, -1
.Ld1:
    sub     t2, t2, t6
    j       .Lnext
.Lelse:
    # lo = lo + floormod(h, -5)
    li      t5, -5
    rem     t4, t0, t5
    beqz    t4, .Lm2
    xor     t6, t4, t5
    bgez    t6, .Lm2
    add     t4, t4, t5
.Lm2:
    add     t2, t2, t4
.Lnext:
    li      t5, 3
    mul     t1, t1, t5
    j       .Lloop
.Lend:
    # h * (2 - (lo + floormod(-n, 4)))
    neg     t4, a6
    li      t6, 4
    rem     t5, t4, t6
    bgez    t5, .Lm3
    addi    t5, t5, 4
.Lm3:
    add     t5, t2, t5
    li      t6, 2
    sub     t5, t6, t5
    mul     a1, t0, t5
    ret
    .size solve, .-solve
