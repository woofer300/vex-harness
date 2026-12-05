    .text
    .globl solve
solve:
    li t0, 1
    li t1, 0
    li t2, 0
    li t3, 0
.Lloop:
    bgt t0, a5, .Ldone
    sub t4, a5, t0
    addi t4, t4, 1
    slli t4, t4, 3
    add t4, a6, t4
    addi t4, t4, -8
    slli t5, t0, 3
    add t5, a7, t5
    ld t5, -8(t5)
    ld t6, 0(t4)
    mul t3, t5, t6
    bgez t3, .Lskip
    addi t2, t2, 1
    li a0, 3
    div a1, t3, a0
    rem a2, t3, a0
    bgez a2, .Lnofix
    addi a1, a1, -1
.Lnofix:
    neg a1, a1
    sd a1, 0(t4)
.Lskip:
    slli a3, t0, 3
    add a3, a6, a3
    ld a3, -8(a3)
    slt a4, a3, t5
    xori a4, a4, 1
    mul a4, t0, a4
    sub a4, t3, a4
    add t1, t1, a4
    addi t0, t0, 1
    j .Lloop
.Ldone:
    ld a0, 0(a6)
    slli t4, a5, 3
    add t4, a7, t4
    ld t4, -8(t4)
    sub a0, a0, t4
    add a0, t2, a0
    li t4, 2
    sub a0, t4, a0
    mul a1, t1, a0
    ret
