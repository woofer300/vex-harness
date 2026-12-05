    .text
    .p2align 2
    .globl solve
    .type solve, @function
solve:
    addi sp, sp, -16
    sd ra, 8(sp)
    addi t0, a6, -1
    slli t0, t0, 3
    add t0, a5, t0
    sd t0, 0(sp)

    li t0, 1
    mv t1, a5
    li t2, 1000003
.Lsolve_init:
    blt a6, t0, .Lsolve_call
    sd t2, 0(t1)
    addi t0, t0, 1
    addi t1, t1, 8
    j .Lsolve_init

.Lsolve_call:
    mv a0, a7
    mv a1, a5
    li a2, 1
    mv a3, a6
    mv a4, a4
    call best

    ld t0, 0(sp)
    ld t0, 0(t0)
    li t1, 6
    div t2, t0, t1
    rem t3, t0, t1
    bgez t3, .Lsolve_return
    addi t2, t2, -1
.Lsolve_return:
    sub a1, a0, t2
    ld ra, 8(sp)
    addi sp, sp, 16
    ret
    .size solve, .-solve

    .p2align 2
    .type best, @function
best:
    blt a3, a2, .Lbest_zero
    addi t0, a2, -1
    slli t0, t0, 3
    add t1, a1, t0
    ld t2, 0(t1)
    li t3, 1000003
    beq t2, t3, .Lbest_compute
    mv a0, t2
    ret

.Lbest_zero:
    li a0, 0
    ret

.Lbest_compute:
    addi sp, sp, -64
    sd ra, 56(sp)
    sd a0, 0(sp)
    sd a1, 8(sp)
    sd a2, 16(sp)
    sd a3, 24(sp)
    sd a4, 32(sp)
    sd t1, 48(sp)

    addi a2, a2, 1
    call best
    sd a0, 40(sp)

    ld a0, 0(sp)
    ld a1, 8(sp)
    ld a2, 16(sp)
    ld a3, 24(sp)
    ld a4, 32(sp)
    addi a2, a2, 2
    call best

    ld t0, 32(sp)
    srai t0, t0, 1
    add t0, a0, t0
    ld t1, 40(sp)
    bge t0, t1, .Lbest_pick_ready
    mv t1, t0

.Lbest_pick_ready:
    ld t0, 16(sp)
    addi t1, t1, 3
    rem t2, t0, t1
    beqz t2, .Lbest_store
    beqz t1, .Lbest_store
    xor t3, t2, t1
    bgez t3, .Lbest_store
    add t2, t2, t1

.Lbest_store:
    addi t0, t0, -1
    slli t0, t0, 3
    ld t1, 0(sp)
    add t1, t1, t0
    ld t1, 0(t1)
    sub a0, t1, t2
    ld t0, 48(sp)
    sd a0, 0(t0)
    ld ra, 56(sp)
    addi sp, sp, 64
    ret
    .size best, .-best