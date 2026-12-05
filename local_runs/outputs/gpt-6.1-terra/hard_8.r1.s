.text
.align 2

.globl small
small:
    slt t0, a0, a1
    xori t0, t0, 1
    neg t1, a1
    slt t1, t1, a0
    xori t1, t1, 1
    add a0, t0, t1
    ret

.globl step
step:
    andi t0, a0, 1
    bnez t0, .Lstep_odd
    li t0, 2
    div a0, a0, t0
    ret
.Lstep_odd:
    li t0, 3
    mul a0, a0, t0
    addi a0, a0, 1
    ret

.globl steps
steps:
    addi sp, sp, -48
    sd ra, 40(sp)
    sd s0, 32(sp)
    sd s1, 24(sp)
    sd s2, 16(sp)
    sd s3, 8(sp)
    mv s0, a0
    mv s1, a1
    mv s2, a2
    li s3, 0
.Lsteps_loop:
    mv a0, s0
    mv a1, s1
    call small
    beqz a0, .Lsteps_done
    bge s3, s2, .Lsteps_done
    mv a0, s0
    call step
    mv s0, a0
    addi s3, s3, 1
    j .Lsteps_loop
.Lsteps_done:
    addi t0, s0, 100
    mul a0, s3, t0
    ld s3, 8(sp)
    ld s2, 16(sp)
    ld s1, 24(sp)
    ld s0, 32(sp)
    ld ra, 40(sp)
    addi sp, sp, 48
    ret

.globl solve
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
    li s3, 1
    li s4, 0
    li s5, 0
.Lsolve_loop:
    blt s1, s3, .Lsolve_done
    addi t0, s3, -1
    slli t0, t0, 3
    add s6, s0, t0
    ld a0, 0(s6)
    mv a1, s2
    li a2, 40
    call steps
    mv s7, a0
    sd s7, 0(s6)
    li t0, 7
    rem a0, s7, t0
    bgez a0, .Lmod_done
    addi a0, a0, 7
.Lmod_done:
    li a1, 3
    call small
    bnez a0, .Lsolve_else
    add s4, s4, s7
    j .Lsolve_next
.Lsolve_else:
    li t0, 3
    div t1, s7, t0
    rem t2, s7, t0
    bgez t2, .Ldiv_done
    addi t1, t1, -1
.Ldiv_done:
    sub s5, s5, t1
.Lsolve_next:
    addi s3, s3, 1
    j .Lsolve_loop
.Lsolve_done:
    ld t0, 0(s0)
    addi t1, s1, -1
    slli t1, t1, 3
    add t1, s0, t1
    ld t1, 0(t1)
    sub t0, t0, t1
    add t0, s5, t0
    sub a1, s4, t0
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