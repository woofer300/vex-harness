.text
.globl solve
.type solve, @function
solve:
    addi sp, sp, -32
    sd ra, 24(sp)
    sd s0, 16(sp)
    sd s1, 8(sp)

    mv s0, a7
    mv s1, a5
    mv a0, a7
    mv a1, a6
    li a2, 1
    mv a3, a5
    call sort

    ld t0, 0(s0)
    addi t1, s1, -1
    slli t1, t1, 3
    add t1, s0, t1
    ld t1, 0(t1)
    srai t1, t1, 1
    sub t0, t0, t1
    addi t0, t0, 1000
    mul a1, a0, t0

    ld s1, 8(sp)
    ld s0, 16(sp)
    ld ra, 24(sp)
    addi sp, sp, 32
    ret
.size solve, .-solve

.type sort, @function
sort:
    addi sp, sp, -64
    sd ra, 56(sp)
    sd s0, 48(sp)
    sd s1, 40(sp)
    sd s2, 32(sp)
    sd s3, 24(sp)
    sd s4, 16(sp)
    sd s5, 8(sp)
    sd s6, 0(sp)

    mv s0, a0
    mv s1, a1
    mv s2, a2
    mv s3, a3
    bge s2, s3, .Lsort_base

    add s4, s2, s3
    srai s4, s4, 1

    mv a0, s0
    mv a1, s1
    mv a2, s2
    mv a3, s4
    call sort
    mv s5, a0

    mv a0, s0
    mv a1, s1
    addi a2, s4, 1
    mv a3, s3
    call sort
    mv s6, a0

    mv a0, s0
    mv a1, s1
    mv a2, s2
    mv a3, s4
    mv a4, s3
    call merge
    add a0, s6, a0
    add a0, s5, a0
    j .Lsort_done

.Lsort_base:
    li a0, 0
.Lsort_done:
    ld s6, 0(sp)
    ld s5, 8(sp)
    ld s4, 16(sp)
    ld s3, 24(sp)
    ld s2, 32(sp)
    ld s1, 40(sp)
    ld s0, 48(sp)
    ld ra, 56(sp)
    addi sp, sp, 64
    ret
.size sort, .-sort

.type merge, @function
merge:
    mv t0, a2
    addi t1, a3, 1
    mv t2, a2
    li t3, 0

.Lmerge_loop:
    blt a4, t2, .Lmerge_copy_start
    blt a4, t1, .Lmerge_left
    blt a3, t0, .Lmerge_right

    addi t4, t0, -1
    slli t4, t4, 3
    add t4, a0, t4
    ld t5, 0(t4)
    srai t5, t5, 2

    addi t4, t1, -1
    slli t4, t4, 3
    add t4, a0, t4
    ld t6, 0(t4)
    srai t6, t6, 2
    bge t6, t5, .Lmerge_left

.Lmerge_right:
    addi t4, t1, -1
    slli t4, t4, 3
    add t4, a0, t4
    ld t5, 0(t4)
    addi t4, t2, -1
    slli t4, t4, 3
    add t4, a1, t4
    sd t5, 0(t4)
    sub t4, a3, t0
    addi t4, t4, -1
    add t3, t3, t4
    addi t1, t1, 1
    j .Lmerge_next

.Lmerge_left:
    addi t4, t0, -1
    slli t4, t4, 3
    add t4, a0, t4
    ld t5, 0(t4)
    addi t4, t2, -1
    slli t4, t4, 3
    add t4, a1, t4
    sd t5, 0(t4)
    addi t0, t0, 1

.Lmerge_next:
    addi t2, t2, 1
    j .Lmerge_loop

.Lmerge_copy_start:
    mv t2, a2
.Lmerge_copy:
    blt a4, t2, .Lmerge_done
    addi t4, t2, -1
    slli t4, t4, 3
    add t5, a1, t4
    ld t6, 0(t5)
    add t5, a0, t4
    sd t6, 0(t5)
    addi t2, t2, 1
    j .Lmerge_copy

.Lmerge_done:
    mv a0, t3
    ret
.size merge, .-merge
