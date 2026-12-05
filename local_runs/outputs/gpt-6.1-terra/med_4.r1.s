.text
.globl solve
.type solve, @function
solve:
    rem t0, a5, a6
    beqz t0, .Lrem_done
    xor t1, a5, a6
    bgez t1, .Lrem_done
    add t0, t0, a6
.Lrem_done:
    li t1, 0
.Lrotate:
    bge t1, t0, .Lcheck_init
    ld t3, 0(a7)
    li t2, 1
.Lshift:
    bge t2, a6, .Lshift_done
    slli t4, t2, 3
    add t4, a7, t4
    ld t5, 0(t4)
    sd t5, -8(t4)
    addi t2, t2, 1
    j .Lshift
.Lshift_done:
    addi t4, a6, -1
    slli t4, t4, 3
    add t4, a7, t4
    sd t3, 0(t4)
    addi t1, t1, 1
    j .Lrotate
.Lcheck_init:
    li t6, 0
    li t2, 1
.Lcheck:
    blt a6, t2, .Lreturn
    addi t4, t2, -1
    slli t4, t4, 3
    add t4, a7, t4
    ld t5, 0(t4)
    sub t4, t2, t0
    mul t5, t5, t4
    add t6, t6, t5
    addi t2, t2, 1
    j .Lcheck
.Lreturn:
    ld t4, 0(a7)
    addi t5, a6, -1
    slli t5, t5, 3
    add t5, a7, t5
    ld t5, 0(t5)
    slt t4, t5, t4
    xori t4, t4, 1
    addi t4, t4, 2
    mul a1, t6, t4
    ret
.size solve, .-solve