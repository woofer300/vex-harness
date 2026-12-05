.text
.globl solve
.type solve, @function
solve:
    li t0, 1
.Lcount:
    blt a6, t0, .Lmode_init

    addi t1, t0, -1
    slli t1, t1, 3
    add t1, a7, t1
    ld t1, 0(t1)

    rem t2, t1, a4
    beqz t2, .Lremainder_done
    xor t3, t1, a4
    bgez t3, .Lremainder_done
    add t2, t2, a4
.Lremainder_done:
    slli t2, t2, 3
    add t2, a5, t2

    slt t3, t1, zero
    xori t3, t3, 1
    addi t3, t3, 1
    mul t3, t0, t3
    ld t4, 0(t2)
    add t4, t4, t3
    sd t4, 0(t2)

    addi t0, t0, 1
    j .Lcount

.Lmode_init:
    li t0, 1
    li t1, 1
.Lmode_loop:
    blt a4, t0, .Lreturn

    addi t2, t0, -1
    slli t2, t2, 3
    add t2, a5, t2
    ld t2, 0(t2)

    addi t3, t1, -1
    slli t3, t3, 3
    add t3, a5, t3
    ld t3, 0(t3)

    bge t3, t2, .Lmode_next
    mv t1, t0
.Lmode_next:
    addi t0, t0, 1
    j .Lmode_loop

.Lreturn:
    addi t2, t1, -1
    slli t2, t2, 3
    add t2, a5, t2
    ld t2, 0(t2)
    ld t3, 0(a5)
    slli t3, t3, 1
    sub t2, t2, t3
    addi t2, t2, 1000
    mul a1, t1, t2
    ret
.size solve, .-solve