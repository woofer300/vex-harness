.text
.globl solve
.type solve, @function
solve:
    li t0, 0
    li t1, 0

.Lcheck:
    blt a6, a7, .Lbody
    neg t2, a6
    blt a7, t2, .Lbody
    j .Ldone

.Lbody:
    div t3, a7, a6
    rem t4, a7, a6
    beqz t4, .Ldiv_done
    xor t5, a7, a6
    bgez t5, .Ldiv_done
    addi t3, t3, -1
    add t4, t4, a6

.Ldiv_done:
    add t4, t0, t4
    sub t1, t1, t4
    mv a7, t3
    addi t0, t0, 1
    j .Lcheck

.Ldone:
    sub t2, a7, t0
    addi t2, t2, 100
    mul a1, t1, t2
    ret
.size solve, .-solve