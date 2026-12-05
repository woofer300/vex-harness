    .text
    .globl solve
    .type solve, @function
solve:
    li t0, 1
    li t1, 0
    li t2, 0
.Lloop:
    bgt t0, a5, .Lend
    slli t4, t0, 3
    add t4, a7, t4
    ld t5, -8(t4)
    sub t6, a5, t0
    slli t6, t6, 3
    add t6, a6, t6
    ld a0, 0(t6)
    mul t3, t5, a0
    bgez t3, .Lskip
    addi t2, t2, 1
    li a1, 3
    div a2, t3, a1
    rem a3, t3, a1
    bgez a3, .Lok
    addi a2, a2, -1
.Lok:
    sub a2, zero, a2
    sd a2, 0(t6)
.Lskip:
    slli a0, t0, 3
    add a0, a6, a0
    ld a0, -8(a0)
    slt a1, a0, t5
    xori a1, a1, 1
    mul a1, t0, a1
    sub a1, t3, a1
    add t1, t1, a1
    addi t0, t0, 1
    j .Lloop
.Lend:
    ld a0, 0(a6)
    slli a2, a5, 3
    add a2, a7, a2
    ld a2, -8(a2)
    sub a0, a0, a2
    add a0, t2, a0
    li a3, 2
    sub a0, a3, a0
    mul a1, t1, a0
    ret
    .size solve, .-solve
