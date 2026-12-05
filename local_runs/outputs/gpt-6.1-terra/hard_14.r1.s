.text
.globl cmp
.type cmp, @function
cmp:
    slt t0, a0, a1
    slt t1, a1, a0
    sub a0, t0, t1
    ret
.size cmp, .-cmp

.globl solve
.type solve, @function
solve:
    slt t0, a7, a6
    slt t4, a6, a7
    sub t0, t0, t4

    slt t1, a5, a4
    slt t4, a4, a5
    sub t1, t1, t4

    li t6, 4
    rem t2, a7, t6
    bgez t2, .La_mod_done
    addi t2, t2, 4
.La_mod_done:
    neg t3, a5
    rem t3, t3, t6
    bgez t3, .Lc_mod_done
    addi t3, t3, 4
.Lc_mod_done:
    slt t4, t2, t3
    slt t5, t3, t2
    sub t4, t4, t5

    addi t4, t4, 3
    mul t1, t1, t4
    addi t1, t1, 9
    mul t0, t0, t1

    slt t1, a7, a6
    xori t1, t1, 1
    slt t4, a5, a4
    xori t4, t4, 1
    slt t1, t1, t4
    xori t1, t1, 1

    li t4, 5
    sub t4, t4, t1
    neg t2, t0
    rem t2, t2, t4
    bgez t2, .Lz_mod_done
    add t2, t2, t4
.Lz_mod_done:

    mul t4, t0, t1
    bnez t4, .Lelse
    slt t4, t2, t0
    slt t5, t0, t2
    sub t4, t4, t5
    li t5, -7
    mul t4, t4, t5
    sub t2, t2, t4
    j .Lend_if

.Lelse:
    neg t4, t2
    sub t5, t1, t0
    slt t6, t4, t5
    slt t5, t5, t4
    sub t6, t6, t5
    sub t2, t6, t2

.Lend_if:
    neg t4, a6
    slt t5, a4, t4
    slt t6, t4, a4
    sub t5, t5, t6
    sub t1, t1, t5
    addi t1, t1, 10
    mul t0, t0, t1
    addi t0, t0, 100
    mul a1, t2, t0
    ret
.size solve, .-solve