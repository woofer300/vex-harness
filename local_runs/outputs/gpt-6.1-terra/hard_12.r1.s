.text
.globl solve
.type solve, @function
solve:
    li t0, 7
    li t1, 1
    li t2, 0

.Lloop:
    bgt t1, a6, .Ldone

    addi t3, t1, -1
    sub t3, a6, t3
    addi t3, t3, -1
    slli t3, t3, 3
    add t3, a7, t3
    ld t3, 0(t3)
    addi t3, t3, 31
    mul t3, t0, t3

    rem t5, t3, a5
    beqz t5, .Lh_ready
    xor t6, t3, a5
    bgez t6, .Lh_ready
    add t5, t5, a5
.Lh_ready:
    mv t0, t5

    andi t3, t0, 1
    bnez t3, .Lelse

    neg t3, t0
    slli t4, t1, 1
    div t5, t3, t4
    rem t6, t3, t4
    beqz t6, .Ldiv_ready
    xor t3, t3, t4
    bgez t3, .Ldiv_ready
    addi t5, t5, -1
.Ldiv_ready:
    sub t2, t2, t5
    j .Lnext

.Lelse:
    li t4, -5
    rem t5, t0, t4
    beqz t5, .Lmod_ready
    xor t6, t0, t4
    bgez t6, .Lmod_ready
    add t5, t5, t4
.Lmod_ready:
    add t2, t2, t5

.Lnext:
    li t3, 3
    mul t1, t1, t3
    j .Lloop

.Ldone:
    neg t3, a6
    li t4, 4
    rem t5, t3, t4
    bgez t5, .Lreturn
    addi t5, t5, 4
.Lreturn:
    add t5, t2, t5
    li t3, 2
    sub t3, t3, t5
    mul a1, t0, t3
    ret
.size solve, .-solve