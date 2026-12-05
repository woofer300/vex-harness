    .text
    .globl solve

small:
    slt t0, a0, a1
    xori t0, t0, 1
    neg t1, a1
    slt t1, t1, a0
    xori t1, t1, 1
    add a0, t0, t1
    ret

step:
    andi t0, a0, 1
    bnez t0, step_odd
    srai a0, a0, 1
    ret
step_odd:
    slli t1, a0, 1
    add t1, t1, a0
    addi a0, t1, 1
    ret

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
steps_loop:
    mv a0, s0
    mv a1, s1
    call small
    seqz t0, a0
    slt t1, s3, s2
    xori t1, t1, 1
    add t0, t0, t1
    bnez t0, steps_end
    mv a0, s0
    call step
    mv s0, a0
    addi s3, s3, 1
    j steps_loop
steps_end:
    li t0, 100
    mul t0, s3, t0
    add a0, t0, s0
    ld ra, 40(sp)
    ld s0, 32(sp)
    ld s1, 24(sp)
    ld s2, 16(sp)
    ld s3, 8(sp)
    addi sp, sp, 48
    ret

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
    mv s0, a7
    mv s1, a6
    mv s2, a5
    li s3, 1
    li s4, 0
    li s5, 0
solve_loop:
    bgt s3, s1, solve_done
    slli t0, s3, 3
    add t0, s0, t0
    addi s6, t0, -8
    ld a0, 0(s6)
    mv a1, s2
    li a2, 40
    call steps
    sd a0, 0(s6)
    li t1, 7
    rem t0, a0, t1
    bgez t0, solve_m
    addi t0, t0, 7
solve_m:
    mv a0, t0
    li a1, 3
    call small
    bnez a0, solve_else
    ld t0, 0(s6)
    add s4, s4, t0
    j solve_next
solve_else:
    ld t0, 0(s6)
    li t1, 3
    div t2, t0, t1
    rem t3, t0, t1
    bgez t3, solve_d
    addi t2, t2, -1
solve_d:
    sub s5, s5, t2
solve_next:
    addi s3, s3, 1
    j solve_loop
solve_done:
    ld t0, 0(s0)
    slli t1, s1, 3
    add t1, s0, t1
    ld t1, -8(t1)
    sub t2, t0, t1
    add t2, s5, t2
    sub a1, s4, t2
    ld ra, 72(sp)
    ld s0, 64(sp)
    ld s1, 56(sp)
    ld s2, 48(sp)
    ld s3, 40(sp)
    ld s4, 32(sp)
    ld s5, 24(sp)
    ld s6, 16(sp)
    addi sp, sp, 80
    ret
