.text
    .globl solve
solve:
    mv t0, a7
    mv t1, a6
    mv t2, a5

    div t3, t0, t1
    rem t4, t0, t1
    beqz t4, .Lqr_done
    xor t5, t4, t1
    bgez t5, .Lqr_done
    addi t3, t3, -1
    add t4, t4, t1
.Lqr_done:
    sub t5, t4, t2
    addi t5, t5, 2
    mul t5, t3, t5

    bnez t4, .Lelse
    slli t6, t1, 1
    sub t5, t5, t6
    j .Lafter_if
.Lelse:
    li t0, 2
    div t6, t2, t0
    rem t1, t2, t0
    beqz t1, .Lc2_done
    bgez t1, .Lc2_done
    addi t6, t6, -1
.Lc2_done:
    add t5, t5, t6
.Lafter_if:
    li t0, 3
    rem t6, t5, t0
    bnez t6, .Lskip_if2
    li t0, 3
    mul t5, t5, t0
.Lskip_if2:
    slt t6, t3, t2
    xori t6, t6, 1
    li t0, 100
    mul t6, t6, t0
    add a1, t5, t6
    ret
