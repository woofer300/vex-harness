.text
.globl solve
.type solve, @function
solve:
    addi sp, sp, -16
    sd ra, 8(sp)
    sd a5, 0(sp)

    mv a0, a7
    mv a1, a6
    mv a2, a5
    call egcd

    ld t0, 0(sp)
    ld t1, 0(t0)
    ld t2, 8(t0)
    li t3, 97
    rem t2, t2, t3
    bgez t2, .Lsolve_mod_done
    addi t2, t2, 97
.Lsolve_mod_done:
    add t1, t1, t2
    li t2, 1000
    sub t2, t2, t1
    mul a1, a0, t2

    ld ra, 8(sp)
    addi sp, sp, 16
    ret
.size solve, .-solve

.type egcd, @function
egcd:
    addi sp, sp, -48
    sd ra, 40(sp)
    sd a0, 32(sp)
    sd a1, 24(sp)
    sd a2, 16(sp)

    bnez a1, .Legcd_recurse
    li t0, 1
    sd t0, 0(a2)
    sd zero, 8(a2)
    j .Legcd_return

.Legcd_recurse:
    rem t0, a0, a1
    beqz t0, .Legcd_mod_done
    xor t1, a0, a1
    bgez t1, .Legcd_mod_done
    add t0, t0, a1
.Legcd_mod_done:
    mv a0, a1
    mv a1, t0
    call egcd

    ld t0, 32(sp)
    ld t1, 24(sp)
    ld t2, 16(sp)
    div t3, t0, t1
    rem t4, t0, t1
    beqz t4, .Legcd_div_done
    xor t4, t0, t1
    bgez t4, .Legcd_div_done
    addi t3, t3, -1
.Legcd_div_done:
    ld t4, 0(t2)
    ld t5, 8(t2)
    sd t5, 0(t2)
    mul t5, t5, t3
    sub t4, t4, t5
    sd t4, 8(t2)

.Legcd_return:
    ld ra, 40(sp)
    addi sp, sp, 48
    ret
.size egcd, .-egcd