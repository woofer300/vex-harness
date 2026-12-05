    .text
    .p2align 2
    .globl solve
    .type solve, @function
solve:
    blez a1, .Lbase
    li t0, 3
    rem t1, a7, t0
    beqz t1, .Lbase

    addi sp, sp, -64
    sd ra, 56(sp)
    sd a7, 48(sp)
    sd a6, 40(sp)
    sd a5, 32(sp)
    sd a4, 24(sp)
    sd a1, 16(sp)

    mv a7, a6
    mv a6, a5
    mv a5, a4
    mv a4, a3
    mv a3, a2
    ld a2, 48(sp)
    addi a1, a1, -1
    call solve
    sd a1, 8(sp)

    li t0, 1009
    rem a6, a1, t0
    bgez a6, .Lsecond_call
    add a6, a6, t0
.Lsecond_call:
    ld a7, 16(sp)
    ld a5, 48(sp)
    ld a4, 40(sp)
    ld a3, 32(sp)
    ld a2, 24(sp)
    addi a1, a7, -2
    call solve

    ld t0, 48(sp)
    neg t0, t0
    li t1, 7
    rem t0, t0, t1
    bgez t0, .Lcombine
    add t0, t0, t1
.Lcombine:
    li t1, 3
    sub t0, t1, t0
    ld t1, 16(sp)
    mul t0, t1, t0
    add t0, a1, t0
    ld t1, 8(sp)
    sub a1, t1, t0
    ld ra, 56(sp)
    addi sp, sp, 64
    ret

.Lbase:
    sub t0, a3, a2
    addi t0, t0, 3
    div t1, a4, t0
    rem t2, a4, t0
    beqz t0, .Lquotient_ready
    beqz t2, .Lquotient_ready
    xor t2, t2, t0
    bgez t2, .Lquotient_ready
    addi t1, t1, -1
.Lquotient_ready:
    li t0, 2
    sub t1, t0, t1
    mul t1, a5, t1
    add t1, a6, t1
    li t0, 1009
    sub t1, t0, t1
    rem a1, a7, t1
    beqz a1, .Lbase_return
    xor t2, a1, t1
    bgez t2, .Lbase_return
    add a1, a1, t1
.Lbase_return:
    ret
    .size solve, .-solve