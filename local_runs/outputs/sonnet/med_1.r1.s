    .text
    .globl solve
solve:
    li t0, 2
1:
    bgt t0, a6, 2f
    addi t4, t0, -1
    slli t4, t4, 3
    add t4, t4, a7
    ld t5, -8(t4)
    ld t6, 0(t4)
    addi a0, t0, 2
    mul t6, t6, a0
    sub t5, t5, t6
    sd t5, 0(t4)
    addi t0, t0, 1
    j 1b
2:
    ld t1, 0(a7)
    li t2, 1
    li t3, 0
    li t0, 2
3:
    bgt t0, a6, 5f
    addi t4, t0, -1
    slli t4, t4, 3
    add t4, t4, a7
    ld t5, 0(t4)
    ld t6, -8(t4)
    bge t5, t1, 4f
    mv t1, t5
    mv t2, t0
4:
    slt a0, t6, t5
    xori a0, a0, 1
    add t3, t3, a0
    addi t0, t0, 1
    j 3b
5:
    sub a0, a6, t3
    mul a0, a0, t2
    addi a0, a0, 1000
    rem a1, t1, a0
    beqz a1, 6f
    xor a2, a1, a0
    bgez a2, 6f
    add a1, a1, a0
6:
    ret
