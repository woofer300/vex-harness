.text
.globl mixm
.type mixm, @function
mixm:
    addi t0, a1, 31
    mul t0, a0, t0
    rem a0, t0, a2
    beqz a0, .Lmixm_done
    xor t1, a0, a2
    bgez t1, .Lmixm_done
    add a0, a0, a2
.Lmixm_done:
    ret
.size mixm, .-mixm

.globl solve
.type solve, @function
solve:
    addi sp, sp, -96
    sd s0, 0(sp)
    sd s1, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    sd s10, 80(sp)

    mv s0, a7
    mv s1, a6
    mv s2, a5

    rem s3, a4, s2
    beqz s3, .Lseed_done
    xor t0, s3, s2
    bgez t0, .Lseed_done
    add s3, s3, s2
.Lseed_done:
    li t0, 7
    rem t0, t0, s2
    beqz t0, .Lseven_done
    xor t1, t0, s2
    bgez t1, .Lseven_done
    add t0, t0, s2
.Lseven_done:
    mul s4, s3, t0
    li s5, 1
    li s6, 2
    li s7, 3
    li s8, 1
    li s9, 0

.Lloop:
    blt s1, s8, .Lfinish

    sub t0, s3, s6
    add t1, s4, s7
    addi t1, t1, 31
    mul t0, t0, t1
    rem s10, t0, s2
    beqz s10, .Lmix_done
    xor t1, s10, s2
    bgez t1, .Lmix_done
    add s10, s10, s2
.Lmix_done:
    mv s3, s4
    mv s4, s5
    mv s5, s6
    mv s6, s7
    mv s7, s10

    li t0, 10
    rem t1, s10, t0
    bgez t1, .Lmod10_done
    add t1, t1, t0
.Lmod10_done:
    addi t2, s8, -1
    slli t2, t2, 3
    add t2, s0, t2
    ld t3, 0(t2)
    sub t3, t3, t1
    sd t3, 0(t2)

    li t0, 1000
    rem t1, s5, t0
    bgez t1, .Lmod1000_done
    add t1, t1, t0
.Lmod1000_done:
    mul t1, s8, t1
    sub t3, t3, t1
    add s9, s9, t3

    slt t0, s10, s3
    mul t0, t0, s8
    sub s9, s9, t0
    addi s8, s8, 1
    j .Lloop

.Lfinish:
    sub t0, s6, s7
    add t0, s5, t0
    sub t0, s4, t0
    add t0, s3, t0
    sub a1, s9, t0

    ld s0, 0(sp)
    ld s1, 8(sp)
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld s10, 80(sp)
    addi sp, sp, 96
    ret
.size solve, .-solve