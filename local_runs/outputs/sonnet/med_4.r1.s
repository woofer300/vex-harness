    .text
    .globl solve
solve:
    rem t0, a5, a6
    beqz t0, 1f
    xor t1, t0, a6
    bgez t1, 1f
    add t0, t0, a6
1:
    li t1, 0
2:
    bge t1, t0, 5f
    ld t2, 0(a7)
    li t3, 1
3:
    bge t3, a6, 4f
    slli t4, t3, 3
    add t4, a7, t4
    ld t5, 0(t4)
    sd t5, -8(t4)
    addi t3, t3, 1
    j 3b
4:
    slli t4, a6, 3
    add t4, a7, t4
    sd t2, -8(t4)
    addi t1, t1, 1
    j 2b
5:
    li t2, 0
    li t3, 1
6:
    bgt t3, a6, 7f
    slli t4, t3, 3
    add t4, a7, t4
    ld t5, -8(t4)
    sub t6, t3, t0
    mul t5, t5, t6
    add t2, t2, t5
    addi t3, t3, 1
    j 6b
7:
    ld t3, 0(a7)
    slli t4, a6, 3
    add t4, a7, t4
    ld t4, -8(t4)
    slt t5, t4, t3
    xori t5, t5, 1
    addi t5, t5, 2
    mul a1, t2, t5
    ret
