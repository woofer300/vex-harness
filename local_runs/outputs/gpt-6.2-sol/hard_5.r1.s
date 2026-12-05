    .text
    .option norvc
    .p2align 2
    .globl solve
    .type solve, @function
solve:
    addi sp, sp, -32
    sd ra, 24(sp)
    sd a7, 0(sp)
    sd a5, 8(sp)

    mv a0, a7
    mv a1, a6
    li a2, 1
    mv a3, a5
    call sort

    ld t0, 0(sp)
    ld t1, 8(sp)
    ld t2, 0(t0)
    addi t1, t1, -1
    slli t1, t1, 3
    add t1, t0, t1
    ld t1, 0(t1)
    srai t1, t1, 1
    sub t2, t2, t1
    addi t2, t2, 1000
    mul a1, a0, t2

    ld ra, 24(sp)
    addi sp, sp, 32
    ret
    .size solve, .-solve

    .p2align 2
    .type sort, @function
sort:
    bge a2, a3, .Lsort_base

    addi sp, sp, -64
    sd ra, 56(sp)
    sd a0, 0(sp)
    sd a1, 8(sp)
    sd a2, 16(sp)
    sd a3, 24(sp)

    add t0, a2, a3
    srai t0, t0, 1
    sd t0, 32(sp)

    mv a3, t0
    call sort
    sd a0, 40(sp)

    ld a0, 0(sp)
    ld a1, 8(sp)
    ld a2, 32(sp)
    addi a2, a2, 1
    ld a3, 24(sp)
    call sort
    sd a0, 48(sp)

    ld a0, 0(sp)
    ld a1, 8(sp)
    ld a2, 16(sp)
    ld a3, 32(sp)
    ld a4, 24(sp)
    call merge

    ld t0, 48(sp)
    add a0, t0, a0
    ld t0, 40(sp)
    add a0, t0, a0

    ld ra, 56(sp)
    addi sp, sp, 64
    ret

.Lsort_base:
    li a0, 0
    ret
    .size sort, .-sort

    .p2align 2
    .type merge, @function
merge:
    mv t0, a2
    addi t1, a3, 1
    mv t2, a2
    li t3, 0

.Lmerge_loop:
    blt a4, t2, .Lcopy_start
    blt a4, t1, .Ltake_left

    addi t6, t1, -1
    slli t6, t6, 3
    add t6, a0, t6
    ld t5, 0(t6)
    blt a3, t0, .Ltake_right

    addi t6, t0, -1
    slli t6, t6, 3
    add t6, a0, t6
    ld t4, 0(t6)
    srai a5, t4, 2
    srai a6, t5, 2
    bge a6, a5, .Ladvance_left

.Ltake_right:
    mv t4, t5
    addi t6, t0, 1
    sub t6, a3, t6
    add t3, t3, t6
    addi t1, t1, 1
    j .Lmerge_store

.Ltake_left:
    addi t6, t0, -1
    slli t6, t6, 3
    add t6, a0, t6
    ld t4, 0(t6)

.Ladvance_left:
    addi t0, t0, 1

.Lmerge_store:
    addi t6, t2, -1
    slli t6, t6, 3
    add t6, a1, t6
    sd t4, 0(t6)
    addi t2, t2, 1
    j .Lmerge_loop

.Lcopy_start:
    mv t2, a2

.Lcopy_loop:
    blt a4, t2, .Lmerge_done
    addi t6, t2, -1
    slli t6, t6, 3
    add t5, a1, t6
    ld t4, 0(t5)
    add t5, a0, t6
    sd t4, 0(t5)
    addi t2, t2, 1
    j .Lcopy_loop

.Lmerge_done:
    mv a0, t3
    ret
    .size merge, .-merge