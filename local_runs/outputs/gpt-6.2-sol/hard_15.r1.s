    .text
    .option norvc
    .p2align 2
    .globl solve
    .type solve, @function
solve:
    addi sp, sp, -48
    sd ra, 40(sp)
    sd a7, 0(sp)
    sd a6, 8(sp)
    sd a5, 16(sp)

    mv a0, a7
    mv a1, a6
    call f
    sd a0, 24(sp)

    ld a0, 8(sp)
    ld a1, 16(sp)
    neg a1, a1
    call f

    mv a1, a0
    ld a0, 24(sp)
    call f
    sd a0, 24(sp)

    ld a0, 16(sp)
    li a1, 70000
    call f

    ld t0, 24(sp)
    sub a0, t0, a0
    sd a0, 24(sp)

    neg a1, a0
    call f
    sd a0, 32(sp)

    ld a0, 0(sp)
    neg a0, a0
    ld t0, 8(sp)
    li a1, 4096
    sub a1, a1, t0
    call f

    addi a0, a0, 2
    ld t0, 32(sp)
    mul a0, t0, a0
    sd a0, 32(sp)

    ld a0, 24(sp)
    li a1, 3
    call .Lfloor_mod

    ld t0, 24(sp)
    ld t1, 32(sp)
    slt t2, t0, t1
    xori t2, t2, 1
    mul t2, t2, a0
    bnez t2, .Lsecond_return

    ld a0, 16(sp)
    li a1, 1001
    call .Lfloor_mod

    li t0, 1000
    mul a1, t0, a0
    ld a0, 16(sp)
    call .Lfloor_mod

    mv a1, a0
    li a0, 1099511628211
    call .Lfloor_div

    ld t0, 24(sp)
    ld t1, 32(sp)
    sub t1, t1, a0
    sub a1, t0, t1
    j .Lsolve_done

.Lsecond_return:
    ld a0, 24(sp)
    li a1, -65537
    call .Lfloor_div

    li a1, 9007199254740993
    sub a1, a1, a0
    ld a0, 32(sp)
    call .Lfloor_mod
    mv a1, a0

.Lsolve_done:
    ld ra, 40(sp)
    addi sp, sp, 48
    ret
    .size solve, .-solve

    .p2align 2
    .type f, @function
f:
    neg t0, a1
    li t1, 2049
    div t2, t0, t1
    rem t0, t0, t1
    bgez t0, .Lf_div_done
    addi t2, t2, -1
.Lf_div_done:
    li t0, 3
    sub t0, t0, t2
    li t1, 4093
    mul a1, t1, t0
    j .Lfloor_mod
    .size f, .-f

.Lfloor_div:
    div t0, a0, a1
    beqz a1, .Ldiv_done
    rem t1, a0, a1
    beqz t1, .Ldiv_done
    xor t1, t1, a1
    bgez t1, .Ldiv_done
    addi t0, t0, -1
.Ldiv_done:
    mv a0, t0
    ret

.Lfloor_mod:
    rem a0, a0, a1
    beqz a0, .Lmod_done
    xor t0, a0, a1
    bgez t0, .Lmod_done
    add a0, a0, a1
.Lmod_done:
    ret