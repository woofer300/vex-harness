.text
.globl solve
.type solve, @function
solve:
    li t0, 2
    addi t1, a7, 8
.Ltransform:
    blt a6, t0, .Ltransform_done
    ld t2, -8(t1)
    ld t3, 0(t1)
    addi t4, t0, 2
    mul t3, t3, t4
    sub t2, t2, t3
    sd t2, 0(t1)
    addi t0, t0, 1
    addi t1, t1, 8
    j .Ltransform

.Ltransform_done:
    ld t2, 0(a7)
    li t3, 1
    li t4, 0
    li t0, 2
    addi t1, a7, 8
.Lscan:
    blt a6, t0, .Lscan_done
    ld t5, 0(t1)
    bge t5, t2, .Lno_new_min
    mv t2, t5
    mv t3, t0
.Lno_new_min:
    ld t6, -8(t1)
    slt t6, t6, t5
    xori t6, t6, 1
    add t4, t4, t6
    addi t0, t0, 1
    addi t1, t1, 8
    j .Lscan

.Lscan_done:
    sub t0, a6, t4
    mul t0, t3, t0
    addi t0, t0, 1000
    rem a1, t2, t0
    beqz a1, .Lreturn
    xor t1, a1, t0
    bgez t1, .Lreturn
    add a1, a1, t0
.Lreturn:
    ret
.size solve, .-solve