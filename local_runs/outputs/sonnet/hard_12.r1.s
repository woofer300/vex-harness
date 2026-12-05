    .text
    .globl solve
solve:
    li t0, 7
    li t1, 1
    li t3, 0
.Lloop:
    bgt t1, a6, .Lend
    sub t2, a6, t1
    slli t2, t2, 3
    add t2, a7, t2
    ld t2, 0(t2)
    addi t2, t2, 31
    mul t0, t0, t2
    rem t4, t0, a5
    beqz t4, 1f
    xor t5, t4, a5
    bgez t5, 1f
    add t4, t4, a5
1:
    mv t0, t4
    andi t4, t0, 1
    bnez t4, .Lelse
    neg t4, t0
    slli t5, t1, 1
    div t6, t4, t5
    rem t2, t4, t5
    beqz t2, 2f
    xor t2, t2, t5
    bgez t2, 2f
    addi t6, t6, -1
2:
    sub t3, t3, t6
    j .Lnext
.Lelse:
    li t4, -5
    rem t5, t0, t4
    beqz t5, 3f
    xor t6, t5, t4
    bgez t6, 3f
    add t5, t5, t4
3:
    add t3, t3, t5
.Lnext:
    slli t4, t1, 1
    add t1, t1, t4
    j .Lloop
.Lend:
    neg t4, a6
    li t5, 4
    rem t6, t4, t5
    beqz t6, 4f
    xor t2, t6, t5
    bgez t2, 4f
    add t6, t6, t5
4:
    add t3, t3, t6
    li t4, 2
    sub t4, t4, t3
    mul a1, t0, t4
    ret
