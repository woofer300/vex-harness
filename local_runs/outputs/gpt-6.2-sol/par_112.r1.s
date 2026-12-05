    .text
    .p2align 2
    .type h1, @function
h1:
    addi a0, a1, -7
    snez a0, a0
    neg a0, a0
    ret
    .size h1, .-h1

    .p2align 2
    .type h2, @function
h2:
    mul a0, a0, a1
    xor a0, a0, a1
    snez a0, a0
    ret
    .size h2, .-h2

    .p2align 2
.Lfloor_div:
    rem a2, a0, a1
    div a0, a0, a1
    beqz a1, .Ldiv_return
    beqz a2, .Ldiv_return
    xor a3, a2, a1
    bgez a3, .Ldiv_return
    addi a0, a0, -1
.Ldiv_return:
    ret

    .p2align 2
.Lfloor_mod:
    rem a0, a0, a1
    beqz a1, .Lmod_return
    beqz a0, .Lmod_return
    xor a2, a0, a1
    bgez a2, .Lmod_return
    add a0, a0, a1
.Lmod_return:
    ret

    .p2align 2
    .globl solve
    .type solve, @function
solve:
    addi sp, sp, -112
    sd ra, 104(sp)
    sd s0, 96(sp)
    sd s1, 88(sp)
    sd s2, 80(sp)
    sd s3, 72(sp)
    sd s4, 64(sp)
    sd s5, 56(sp)
    sd s6, 48(sp)
    sd s7, 40(sp)
    sd s8, 32(sp)
    sd s9, 24(sp)
    sd s10, 16(sp)
    sd s11, 8(sp)

    mv s0, a0
    mv s1, a1
    mv s2, a2
    li s3, 1
    ld t0, 24(s0)
    add t1, s1, s2
    mul t0, t1, t0
    add s4, s1, t0
    slli t0, s1, 3
    add t0, s0, t0
    ld t0, -8(t0)
    slt t1, t0, s3
    xori t1, t1, 1
    add t2, t0, s2
    slt t2, t2, t1
    xori t2, t2, 1
    addi s5, t2, 7
    li s6, 0
    bnez s4, .Lsolve_else

    la s8, .Lfirst_a_read_initial
    la s9, .Lfirst_b_init
.Lfirst_schedule:
    beqz s8, .Lfirst_schedule_b
    jalr t6, 0(s8)
.Lfirst_schedule_b:
    beqz s9, .Lfirst_schedule_check
    jalr t6, 0(s9)
.Lfirst_schedule_check:
    or t0, s8, s9
    bnez t0, .Lfirst_schedule

    ld a0, 0(s0)
    addi a0, a0, -17
    mv a1, s6
    call .Lfloor_mod
    slt a1, a0, s6
    xori a1, a1, 1
    ld a0, 24(s0)
    call .Lfloor_mod
    sd a0, 16(s0)
    j .Lsum_init

.Lfirst_a_read_initial:
    mul s10, s4, s1
    la s8, .Lfirst_a_write_initial
    jr t6
.Lfirst_a_write_initial:
    sd s10, 24(s0)
    la s8, .Lfirst_a_read_init_i
    jr t6
.Lfirst_a_read_init_i:
    li s10, 1
    la s8, .Lfirst_a_write_init_i
    jr t6
.Lfirst_a_write_init_i:
    mv s7, s10
    la s8, .Lfirst_a_loop
    jr t6
.Lfirst_a_loop:
    beq s1, s7, .Lfirst_a_read_d
    li t0, 7
    mul t0, t0, s3
    addi t1, s2, 20
    sub s10, t1, t0
    la s8, .Lfirst_a_write_loop_a
    jr t6
.Lfirst_a_write_loop_a:
    mv s3, s10
    la s8, .Lfirst_a_test_loop_if
    jr t6
.Lfirst_a_test_loop_if:
    bne s6, s2, .Lfirst_a_read_else_a
    slli t0, s7, 3
    add t0, s0, t0
    ld t0, -8(t0)
    add t0, t0, s7
    xor t0, t0, s2
    snez t0, t0
    li t1, 6
    sub s10, t1, t0
    la s8, .Lfirst_a_write_then_a
    jr t6
.Lfirst_a_write_then_a:
    mv s3, s10
    la s8, .Lfirst_a_read_then_b
    jr t6
.Lfirst_a_read_then_b:
    mv a0, s1
    mv a1, s4
    call h1
    slli t0, s7, 3
    add t0, s0, t0
    ld t0, 0(t0)
    sub t1, a0, s5
    add s10, t0, t1
    la s8, .Lfirst_a_write_then_b
    jr t6
.Lfirst_a_write_then_b:
    mv s4, s10
    la s8, .Lfirst_a_read_inc
    jr t6
.Lfirst_a_read_else_a:
    slli t0, s7, 3
    add t0, s0, t0
    ld t0, -8(t0)
    slt t0, s5, t0
    xori t0, t0, 1
    slli t1, s1, 3
    add t1, s0, t1
    ld t1, -8(t1)
    sub t1, s5, t1
    slt t2, s2, s6
    xori t2, t2, 1
    sub t1, t1, t2
    slt s10, t0, t1
    xori s10, s10, 1
    la s8, .Lfirst_a_write_else_a
    jr t6
.Lfirst_a_write_else_a:
    mv s3, s10
    la s8, .Lfirst_a_read_inc
    jr t6
.Lfirst_a_read_inc:
    addi s10, s7, 1
    la s8, .Lfirst_a_write_inc
    jr t6
.Lfirst_a_write_inc:
    mv s7, s10
    la s8, .Lfirst_a_loop
    jr t6
.Lfirst_a_read_d:
    mul t0, s1, s3
    slt s10, t0, s3
    la s8, .Lfirst_a_write_d
    jr t6
.Lfirst_a_write_d:
    mv s6, s10
    la s8, .Lfirst_a_test_final_if
    jr t6
.Lfirst_a_test_final_if:
    slli t0, s1, 3
    add t0, s0, t0
    ld t0, -8(t0)
    addi t1, s5, 8
    slt t1, s3, t1
    bnez t1, .Lfirst_a_read_final_a
    bnez t0, .Lfirst_a_read_arr2
.Lfirst_a_read_final_a:
    mv a0, s1
    mv a1, s1
    call h1
    add a0, s1, a0
    sub a1, s4, s5
    xor a1, s5, a1
    snez a1, a1
    call .Lfloor_div
    mv s10, a0
    la s8, .Lfirst_a_write_final_a
    jr t6
.Lfirst_a_write_final_a:
    mv s3, s10
    la s8, .Lfirst_a_read_k
    jr t6
.Lfirst_a_read_k:
    mv a0, s2
    li a1, 11
    call .Lfloor_mod
    mv s10, a0
    la s8, .Lfirst_a_write_k
    jr t6
.Lfirst_a_write_k:
    mv s2, s10
    la s8, .Lfirst_a_done
    jr t6
.Lfirst_a_read_arr2:
    xor t0, s1, s5
    snez t0, t0
    sub s10, s5, s1
    add s10, s10, t0
    la s8, .Lfirst_a_write_arr2
    jr t6
.Lfirst_a_write_arr2:
    sd s10, 16(s0)
    la s8, .Lfirst_a_read_arr3
    jr t6
.Lfirst_a_read_arr3:
    ld t0, 0(s0)
    sub t0, s1, t0
    slt t0, s6, t0
    xori t0, t0, 1
    slli t1, s1, 3
    add t1, s0, t1
    ld a0, -8(t1)
    mv a1, s1
    call .Lfloor_mod
    mv a1, a0
    mv a0, s2
    call .Lfloor_div
    ld t1, 16(s0)
    slt t1, t1, a0
    xori t1, t1, 1
    sub a1, t0, t1
    mv a0, s5
    call .Lfloor_div
    mv s10, a0
    la s8, .Lfirst_a_write_arr3
    jr t6
.Lfirst_a_write_arr3:
    sd s10, 24(s0)
    la s8, .Lfirst_a_done
    jr t6
.Lfirst_a_done:
    li s8, 0
    jr t6

.Lfirst_b_init:
    li s11, 1
    la s9, .Lfirst_b_loop
    jr t6
.Lfirst_b_loop:
    beq s1, s11, .Lfirst_b_arr2
    beq s1, s6, .Lfirst_b_else_d
    addi s4, s11, -7
    la s9, .Lfirst_b_then_d
    jr t6
.Lfirst_b_then_d:
    slti t0, s2, 9
    addi t0, t0, -8
    sub t1, s1, s11
    slli t1, t1, 3
    add t1, s0, t1
    ld t1, -8(t1)
    mul s6, t0, t1
    la s9, .Lfirst_b_c
    jr t6
.Lfirst_b_else_d:
    mv a0, s6
    li a1, 23
    call .Lfloor_mod
    mv s6, a0
    la s9, .Lfirst_b_else_arr_first
    jr t6
.Lfirst_b_else_arr_first:
    add t0, s2, s1
    addi t0, t0, -4
    slli t1, s11, 3
    add t1, s0, t1
    sd t0, 0(t1)
    la s9, .Lfirst_b_else_arr_second
    jr t6
.Lfirst_b_else_arr_second:
    slli t0, s1, 3
    add t0, s0, t0
    ld a1, -8(t0)
    mv a0, s3
    call .Lfloor_div
    slli t0, s11, 3
    add t0, s0, t0
    sd a0, 0(t0)
    la s9, .Lfirst_b_c
    jr t6
.Lfirst_b_c:
    slli t0, s11, 3
    add t0, s0, t0
    ld t0, 0(t0)
    sub a0, s6, s3
    add a0, a0, t0
    li a1, 7
    call .Lfloor_mod
    mv s5, a0
    la s9, .Lfirst_b_inc
    jr t6
.Lfirst_b_inc:
    addi s11, s11, 1
    la s9, .Lfirst_b_loop
    jr t6
.Lfirst_b_arr2:
    ld t0, 0(s0)
    add t0, t0, s4
    sd t0, 16(s0)
    la s9, .Lfirst_b_final_b
    jr t6
.Lfirst_b_final_b:
    mv a0, s6
    mv a1, s2
    call h2
    add a0, a0, s5
    ld t0, 16(s0)
    xor t0, t0, a0
    snez s4, t0
    la s9, .Lfirst_b_done
    jr t6
.Lfirst_b_done:
    li s9, 0
    jr t6

.Lsolve_else:
    add t0, s1, s6
    bnez t0, .Lelse_inner_else
    slli t0, s1, 3
    add t0, s0, t0
    ld t0, -8(t0)
    slt t0, t0, s6
    li t1, 7
    mul s5, t0, t1
    mul t0, s3, s1
    sub t0, t0, s5
    addi t0, t0, -5
    seqz s2, t0
    j .Lsecond_par_init
.Lelse_inner_else:
    ld t0, 0(s0)
    slt t0, t0, s5
    xori t0, t0, 1
    add t0, s5, t0
    bnez t0, .Lelse_deep_else
    li t0, 6
    sub t0, t0, s6
    sd t0, 8(s0)
    slli t0, s1, 3
    add t0, s0, t0
    ld t0, -8(t0)
    mul t0, t0, s3
    slti a1, t0, 2
    mv a0, s2
    call .Lfloor_mod
    mv s5, a0
    j .Lsecond_par_init
.Lelse_deep_else:
    add t0, s6, s2
    mul t0, t0, s5
    add s6, t0, s3
    li a0, 13
    sub a0, a0, s6
    add a0, s3, a0
    mv a1, s3
    call .Lfloor_div
    mul a0, s5, a0
    ld t0, 24(s0)
    add a0, a0, t0
    addi s3, a0, 2

.Lsecond_par_init:
    xor t0, s1, s2
    snez t0, t0
    sub s4, s4, t0
    la s8, .Lsecond_a_read_arr0
    la s9, .Lsecond_b_init
.Lsecond_schedule:
    beqz s9, .Lsecond_schedule_a
    jalr t6, 0(s9)
.Lsecond_schedule_a:
    beqz s8, .Lsecond_schedule_check
    jalr t6, 0(s8)
.Lsecond_schedule_check:
    or t0, s8, s9
    bnez t0, .Lsecond_schedule
    j .Lsum_init

.Lsecond_a_read_arr0:
    slt t0, s5, s2
    xori t0, t0, 1
    sub s10, s6, t0
    la s8, .Lsecond_a_write_arr0
    jr t6
.Lsecond_a_write_arr0:
    sd s10, 0(s0)
    la s8, .Lsecond_a_read_init_i
    jr t6
.Lsecond_a_read_init_i:
    li s10, 1
    la s8, .Lsecond_a_write_init_i
    jr t6
.Lsecond_a_write_init_i:
    mv s7, s10
    la s8, .Lsecond_a_loop
    jr t6
.Lsecond_a_loop:
    beq s1, s7, .Lsecond_a_read_c
    ld t0, 0(s0)
    xor t0, t0, s7
    seqz t0, t0
    sub t0, t0, s5
    sub t0, s1, t0
    ld t1, 16(s0)
    mul s10, t1, t0
    la s8, .Lsecond_a_write_b
    jr t6
.Lsecond_a_write_b:
    mv s4, s10
    la s8, .Lsecond_a_read_inc
    jr t6
.Lsecond_a_read_inc:
    addi s10, s7, 1
    la s8, .Lsecond_a_write_inc
    jr t6
.Lsecond_a_write_inc:
    mv s7, s10
    la s8, .Lsecond_a_loop
    jr t6
.Lsecond_a_read_c:
    li a0, 13
    mv a1, s5
    call .Lfloor_mod
    mv s10, a0
    la s8, .Lsecond_a_write_c
    jr t6
.Lsecond_a_write_c:
    mv s5, s10
    la s8, .Lsecond_a_done
    jr t6
.Lsecond_a_done:
    li s8, 0
    jr t6

.Lsecond_b_init:
    li s11, 1
    la s9, .Lsecond_b_loop
    jr t6
.Lsecond_b_loop:
    beq s1, s11, .Lsecond_b_final_c
    sub t0, s1, s11
    slli t0, t0, 3
    add t0, s0, t0
    ld t0, -8(t0)
    slt s6, t0, s11
    xori s6, s6, 1
    la s9, .Lsecond_b_test_if
    jr t6
.Lsecond_b_test_if:
    add t0, s5, s1
    li a1, 9
    sub a1, a1, t0
    mv a0, s3
    call .Lfloor_div
    slli t0, s1, 3
    add t0, s0, t0
    ld t0, -8(t0)
    addi t0, t0, -1
    mul t0, t0, a0
    bnez t0, .Lsecond_b_else_arr
    mv a0, s3
    mv a1, s1
    call h1
    slli t0, s11, 3
    add t0, s0, t0
    ld t1, -8(t0)
    add a1, a0, t1
    mv a0, s5
    call .Lfloor_div
    add a0, s6, a0
    sd a0, 0(t0)
    la s9, .Lsecond_b_then_d
    jr t6
.Lsecond_b_then_d:
    slli t0, s11, 3
    add t0, s0, t0
    slti a0, s5, 3
    ld a1, 0(t0)
    call .Lfloor_mod
    mv t1, a0
    ld a0, -8(t0)
    mul a1, s3, s11
    sub a1, s1, a1
    call .Lfloor_mod
    mv a1, s11
    call .Lfloor_mod
    slt t1, t1, a0
    addi t0, s2, 6
    mul t0, t0, t1
    sub s6, s11, t0
    la s9, .Lsecond_b_inc
    jr t6
.Lsecond_b_else_arr:
    slli t0, s1, 3
    add t0, s0, t0
    ld t0, -8(t0)
    sub t0, t0, s5
    addi t0, t0, 1
    slli t1, s11, 3
    add t1, s0, t1
    sd t0, 0(t1)
    la s9, .Lsecond_b_else_d
    jr t6
.Lsecond_b_else_d:
    addi t0, s5, -1
    snez t0, t0
    mul s6, s4, t0
    la s9, .Lsecond_b_else_c
    jr t6
.Lsecond_b_else_c:
    mv a0, s5
    li a1, 11
    call .Lfloor_mod
    mv s5, a0
    la s9, .Lsecond_b_inc
    jr t6
.Lsecond_b_inc:
    addi s11, s11, 1
    la s9, .Lsecond_b_loop
    jr t6
.Lsecond_b_final_c:
    addi t0, s3, -1
    add s5, s5, t0
    la s9, .Lsecond_b_done
    jr t6
.Lsecond_b_done:
    li s9, 0
    jr t6

.Lsum_init:
    li a0, 0
    li t0, 1
    addi t1, s1, 1
    li t2, 3
.Lsum_loop:
    beq t0, t1, .Lsum_done
    slli t3, t0, 3
    add t3, s0, t3
    ld t3, -8(t3)
    mul a0, a0, t2
    add a0, a0, t3
    addi t0, t0, 1
    j .Lsum_loop
.Lsum_done:
    mul t0, s6, s2
    add a0, a0, s5
    add a0, a0, t0

    ld s11, 8(sp)
    ld s10, 16(sp)
    ld s9, 24(sp)
    ld s8, 32(sp)
    ld s7, 40(sp)
    ld s6, 48(sp)
    ld s5, 56(sp)
    ld s4, 64(sp)
    ld s3, 72(sp)
    ld s2, 80(sp)
    ld s1, 88(sp)
    ld s0, 96(sp)
    ld ra, 104(sp)
    addi sp, sp, 112
    ret
    .size solve, .-solve

    .section .note.GNU-stack,"",@progbits