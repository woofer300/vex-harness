.text
.globl solve
.type solve, @function
solve:
    li t0, 1
    li t1, 0
    li t2, 0

.Lloop:
    bgt t0, a5, .Ldone

    addi t3, t0, -1
    slli t3, t3, 3
    add t3, a7, t3
    ld t4, 0(t3)

    sub t5, a5, t0
    slli t5, t5, 3
    add t5, a6, t5
    ld t6, 0(t5)
    mul t4, t4, t6

    bgez t4, .Lno_flip
    addi t2, t2, 1
    li t6, 3
    div a0, t4, t6
    rem t6, t4, t6
    beqz t6, .Lquotient_ready
    addi a0, a0, -1
.Lquotient_ready:
    neg a0, a0
    sd a0, 0(t5)

.Lno_flip:
    ld t3, 0(t3)
    addi t5, t0, -1
    slli t5, t5, 3
    add t5, a6, t5
    ld t5, 0(t5)
    slt t3, t5, t3
    xori t3, t3, 1
    mul t3, t0, t3
    sub t4, t4, t3
    add t1, t1, t4

    addi t0, t0, 1
    j .Lloop

.Ldone:
    ld t3, 0(a6)
    addi t4, a5, -1
    slli t4, t4, 3
    add t4, a7, t4
    ld t4, 0(t4)
    sub t3, t3, t4
    add t3, t2, t3
    li t4, 2
    sub t3, t4, t3
    mul a1, t1, t3
    ret
.size solve, .-solve