.text
.globl solve
.type solve, @function
solve:
    addi sp, sp, -32
    sd ra, 24(sp)
    sd s0, 16(sp)
    sd s1, 8(sp)
    sd s2, 0(sp)

    mv s0, a7
    mv s1, a6
    mv s2, a5

    li t0, 3
    rem t1, s2, t0
    bgez t1, .Lsolve_rem3_done
    add t1, t1, t0
.Lsolve_rem3_done:
    sub a0, s0, t1
    mv a1, s1
    mv a2, s2
    call half

    rem t0, s0, s1
    beqz t0, .Lsolve_rem_done
    xor t1, t0, s1
    bgez t1, .Lsolve_rem_done
    add t0, t0, s1
.Lsolve_rem_done:
    addi t0, t0, 2
    mul t0, s2, t0
    sub a1, a0, t0

    ld s2, 0(sp)
    ld s1, 8(sp)
    ld s0, 16(sp)
    ld ra, 24(sp)
    addi sp, sp, 32
    ret
.size solve, .-solve

.type half, @function
half:
    addi sp, sp, -32
    sd ra, 24(sp)
    sd s0, 16(sp)
    sd s1, 8(sp)
    sd s2, 0(sp)

    mv s0, a0
    mv s1, a1
    mv s2, a2

    bge s0, s1, .Lhalf_recurse
    neg t0, s1
    bge t0, s0, .Lhalf_recurse
    sub a0, s2, s0
    j .Lhalf_done

.Lhalf_recurse:
    li t0, -3
    div a7, s0, t0
    rem t1, s0, t0
    beqz t1, .Lhalf_div_done
    xor t2, t1, t0
    bgez t2, .Lhalf_div_done
    addi a7, a7, -1
.Lhalf_div_done:
    rem t0, s0, s1
    beqz t0, .Lhalf_rem_done
    xor t1, t0, s1
    bgez t1, .Lhalf_rem_done
    add t0, t0, s1
.Lhalf_rem_done:
    mv a6, s1
    sub a5, s2, t0
    call solve
    sub t0, a1, s0
    sub a0, s2, t0

.Lhalf_done:
    ld s2, 0(sp)
    ld s1, 8(sp)
    ld s0, 16(sp)
    ld ra, 24(sp)
    addi sp, sp, 32
    ret
.size half, .-half