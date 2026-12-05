    .text
    .p2align 2
    .globl solve
    .type solve, @function
solve:
    addi sp, sp, -32
    sd   ra, 24(sp)
    sd   a7, 16(sp)
    sd   a6, 8(sp)
    sd   a5, 0(sp)

    li   t0, 3
    rem  t1, a5, t0
    bgez t1, .Lsolve_adjust_x
    add  t1, t1, t0
.Lsolve_adjust_x:
    sub  a7, a7, t1
    call half

    ld   t0, 16(sp)
    ld   t1, 8(sp)
    ld   t2, 0(sp)
    rem  t3, t0, t1
    beqz t3, .Lsolve_result
    xor  t4, t3, t1
    bgez t4, .Lsolve_result
    add  t3, t3, t1
.Lsolve_result:
    addi t3, t3, 2
    mul  t3, t2, t3
    sub  a1, a1, t3

    ld   ra, 24(sp)
    addi sp, sp, 32
    ret
    .size solve, .-solve

    .p2align 2
    .type half, @function
half:
    bge  a7, a6, .Lhalf_recurse
    neg  t0, a6
    bge  t0, a7, .Lhalf_recurse
    sub  a1, a5, a7
    ret

.Lhalf_recurse:
    addi sp, sp, -32
    sd   ra, 24(sp)
    sd   a7, 16(sp)
    sd   a5, 8(sp)

    rem  t0, a7, a6
    beqz t0, .Lhalf_adjust_acc
    xor  t1, t0, a6
    bgez t1, .Lhalf_adjust_acc
    add  t0, t0, a6
.Lhalf_adjust_acc:
    sub  a5, a5, t0

    li   t0, -3
    rem  t1, a7, t0
    div  a7, a7, t0
    blez t1, .Lhalf_call
    addi a7, a7, -1
.Lhalf_call:
    call solve

    ld   t0, 16(sp)
    ld   t1, 8(sp)
    sub  a1, a1, t0
    sub  a1, t1, a1

    ld   ra, 24(sp)
    addi sp, sp, 32
    ret
    .size half, .-half