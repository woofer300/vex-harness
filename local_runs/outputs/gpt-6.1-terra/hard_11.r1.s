.text
.globl solve
.type solve, @function
solve:
    addi sp, sp, -80
    sd ra, 72(sp)
    sd s0, 64(sp)
    sd s1, 56(sp)
    sd s2, 48(sp)
    sd s3, 40(sp)
    sd s4, 32(sp)
    sd s5, 24(sp)
    sd s6, 16(sp)
    sd s7, 8(sp)

    mv s0, a7
    mv s1, a6
    mv s2, a5
    mv s3, a4
    mv s4, a3
    mv s5, a2
    mv s6, a1

    li t0, 1
    blt s6, t0, .Lbase
    li t0, 3
    rem t1, s0, t0
    beqz t1, .Lbase

    mv a7, s1
    mv a6, s2
    mv a5, s3
    mv a4, s4
    mv a3, s5
    mv a2, s0
    addi a1, s6, -1
    call solve
    mv s7, a1

    li t0, 1009
    rem t1, s7, t0
    bgez t1, .Lx_mod_done
    add t1, t1, t0
.Lx_mod_done:
    mv a7, s6
    mv a6, t1
    mv a5, s0
    mv a4, s1
    mv a3, s2
    mv a2, s3
    addi a1, s6, -2
    call solve

    neg t0, s0
    li t1, 7
    rem t0, t0, t1
    bgez t0, .Lneg_mod_done
    add t0, t0, t1
.Lneg_mod_done:
    li t1, 3
    sub t1, t1, t0
    mul t1, s6, t1
    add t1, a1, t1
    sub a1, s7, t1
    j .Lreturn

.Lbase:
    sub t0, s4, s5
    addi t0, t0, 3
    div t1, s3, t0
    rem t2, s3, t0
    beqz t0, .Ldiv_done
    beqz t2, .Ldiv_done
    xor t3, s3, t0
    bgez t3, .Ldiv_done
    addi t1, t1, -1
.Ldiv_done:
    li t2, 2
    sub t2, t2, t1
    mul t2, s2, t2
    add t2, s1, t2
    li t0, 1009
    sub t0, t0, t2
    rem a1, s0, t0
    beqz t0, .Lreturn
    beqz a1, .Lreturn
    xor t1, s0, t0
    bgez t1, .Lreturn
    add a1, a1, t0

.Lreturn:
    ld s7, 8(sp)
    ld s6, 16(sp)
    ld s5, 24(sp)
    ld s4, 32(sp)
    ld s3, 40(sp)
    ld s2, 48(sp)
    ld s1, 56(sp)
    ld s0, 64(sp)
    ld ra, 72(sp)
    addi sp, sp, 80
    ret
.size solve, .-solve