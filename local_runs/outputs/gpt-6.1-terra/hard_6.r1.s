.text
.align 2
.type walk, @function
walk:
    addi sp, sp, -64
    sd ra, 56(sp)
    sd s0, 48(sp)
    sd s1, 40(sp)
    sd s2, 32(sp)
    sd s3, 24(sp)
    sd s4, 16(sp)
    sd s5, 8(sp)

    blt a1, a2, .Lwalk_base
    mv s0, a0
    mv s1, a1
    mv s2, a2
    mv s3, a3

    addi t0, s2, -1
    slli t0, t0, 3
    add t0, s0, t0
    ld s4, 0(t0)
    slli t0, s3, 1
    sub s4, s4, t0

    mv a0, s0
    mv a1, s1
    slli a2, s2, 1
    addi a3, s3, 1
    call walk
    mv s5, a0

    mv a0, s0
    mv a1, s1
    slli a2, s2, 1
    add a2, a2, s2
    addi a3, s3, 1
    call walk

    bge s5, a0, .Lwalk_other
    andi t0, s4, 1
    bnez t0, .Lwalk_other
    add a0, s4, a0
    j .Lwalk_done

.Lwalk_other:
    srai t0, a0, 2
    sub t0, s5, t0
    add a0, s4, t0
    j .Lwalk_done

.Lwalk_base:
    li a0, 0

.Lwalk_done:
    ld s5, 8(sp)
    ld s4, 16(sp)
    ld s3, 24(sp)
    ld s2, 32(sp)
    ld s1, 40(sp)
    ld s0, 48(sp)
    ld ra, 56(sp)
    addi sp, sp, 64
    ret
.size walk, .-walk

.align 2
.globl solve
.type solve, @function
solve:
    addi sp, sp, -16
    sd ra, 8(sp)
    sd s0, 0(sp)

    mv s0, a7
    mv a0, a7
    mv a1, a6
    li a2, 1
    li a3, 0
    call walk

    ld t0, 0(s0)
    li t1, 10
    rem t0, t0, t1
    bgez t0, .Lsolve_mod_done
    addi t0, t0, 10
.Lsolve_mod_done:
    addi t0, t0, 10
    mul a1, a0, t0

    ld s0, 0(sp)
    ld ra, 8(sp)
    addi sp, sp, 16
    ret
.size solve, .-solve