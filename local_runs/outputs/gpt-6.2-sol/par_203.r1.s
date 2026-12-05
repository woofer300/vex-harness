    .text
    .option norvc

    .macro array_addr dst, index
    slli \dst, \index, 3
    add \dst, s0, \dst
    .endm

    .macro array_load dst, index, offset
    array_addr \dst, \index
    ld \dst, \offset(\dst)
    .endm

    .macro floor_div dst, lhs, rhs
    rem t0, \lhs, \rhs
    xor t1, \lhs, \rhs
    snez t2, \rhs
    div \dst, \lhs, \rhs
    beqz t0, .Ldiv_done\@
    bgez t1, .Ldiv_done\@
    sub \dst, \dst, t2
.Ldiv_done\@:
    .endm

    .macro floor_mod dst, lhs, rhs
    rem t0, \lhs, \rhs
    xor t1, \lhs, \rhs
    beqz t0, .Lmod_done\@
    bgez t1, .Lmod_done\@
    add t0, t0, \rhs
.Lmod_done\@:
    mv \dst, t0
    .endm

    .macro init_branch offset, entry
    lla t0, \entry
    sd t0, \offset(sp)
    .endm

    .macro run_branch offset, quota
    addi t5, sp, \offset
    ld t0, 0(t5)
    beqz t0, .Lskip_branch\@
    li t4, \quota
    jalr t3, 0(t0)
.Lskip_branch\@:
    .endm

    .macro repeat_round entry
    ld t0, 144(sp)
    ld t1, 168(sp)
    ld t2, 192(sp)
    or t0, t0, t1
    or t0, t0, t2
    bnez t0, \entry
    .endm

    .macro put_reg dst, src
    sd \src, 8(t5)
    jal t6, .Lstep
    ld \dst, 8(t5)
    jal t6, .Lstep
    .endm

    .macro put_local dst, src
    sd \src, 8(t5)
    jal t6, .Lstep
    ld t0, 8(t5)
    sd t0, \dst
    jal t6, .Lstep
    .endm

    .macro put_reg_imm dst, value
    li t0, \value
    put_reg \dst, t0
    .endm

    .macro put_local_imm dst, value
    li t0, \value
    put_local \dst, t0
    .endm

    .macro put_address src
    sd \src, 8(t5)
    sd t0, 16(t5)
    jal t6, .Lstep
    ld t0, 8(t5)
    ld t1, 16(t5)
    sd t0, 0(t1)
    jal t6, .Lstep
    .endm

    .macro put_at src, offset
    addi t0, s0, \offset
    put_address \src
    .endm

    .macro put_index src, index
    array_addr t0, \index
    put_address \src
    .endm

    .p2align 2
    .type h1, @function
h1:
    add a2, a1, a1
    sub a2, a0, a2
    add a3, a1, a0
    sub a3, a1, a3
    add a2, a2, a3
    sub a2, a2, a0
    xor a2, a0, a2
    seqz a2, a2
    add a2, a0, a2
    li a3, 2
    beq a2, a3, .Lh1_then
    sub a2, a2, a1
    xori a2, a2, 5
    snez a2, a2
    slli a2, a2, 2
    mul a2, a2, a0
    addi a0, a2, 5
    ret
.Lh1_then:
    slli a0, a0, 1
    add a0, a0, a1
    addi a0, a0, 1
    ret
    .size h1, .-h1

    .p2align 2
    .type h2, @function
h2:
    add a0, a0, a1
    ret
    .size h2, .-h2

    .p2align 2
    .globl solve
    .type solve, @function
solve:
    addi sp, sp, -224
    sd s0, 72(sp)
    sd s1, 80(sp)
    sd s2, 88(sp)
    sd s3, 96(sp)
    sd s4, 104(sp)
    sd s5, 112(sp)
    sd s6, 120(sp)
    sd s7, 128(sp)
    sd ra, 136(sp)
    mv s0, a0
    mv s1, a1
    mv s2, a2

    array_load a2, s1, -8
    sub a2, a2, s2
    mv s3, a2
    addi s4, s2, -8
    ld a2, 0(s0)
    addi a2, a2, 5
    slli a2, a2, 1
    ld a3, 8(s0)
    floor_div a3, a3, a2
    mv s5, a3
    array_load a2, s1, -8
    add a2, a2, s2
    mv s6, a2
    sub a2, s2, s5
    li a3, 4
    slt a2, a3, a2
    xori a2, a2, 1
    li a3, 17
    floor_mod a2, a2, a3
    mv s6, a2
    slt a2, s1, s2
    xori a2, a2, 1
    addi a3, s4, 6
    beq a2, a3, .Louter_then
    j .Lelse_1
.Louter_then:
    li s7, 1
.Lwhile_3:
    bne s1, s7, .Louter_body
    j .Lendif_2
.Louter_body:
    array_load a2, s7, -8
    add a2, a2, s2
    li a3, 9
    floor_div a2, a2, a3
    slt a3, s5, s2
    xori a3, a3, 1
    sub a3, a3, a2
    li a2, 7
    mul s4, a3, a2
    mv a0, s6
    mv a1, s3
    jal ra, h2
    slt a2, a0, s4
    add a2, s1, a2
    bnez a2, .Lelse_5
    mv a0, s2
    li a1, 1
    jal ra, h2
    add a2, s7, a0
    beq s5, a2, .Lelse_7
    li a2, 1
    slt a2, a2, s4
    xori a2, a2, 1
    slt a3, s6, s5
    xori a3, a3, 1
    floor_mod a2, a2, a3
    sub a3, s1, s7
    array_addr t0, a3
    sd a2, 0(t0)
    j .Lendif_6
.Lelse_7:
    array_load a2, s1, -8
    slt a2, a2, s4
    xori a2, a2, 1
    sub a2, a2, s3
    floor_div a2, a2, s3
    add a2, s6, a2
    addi a2, a2, 1
    sub a3, s1, s7
    array_addr t0, a3
    sd a2, 0(t0)
    j .Lendif_6

.Lelse_5:
    init_branch 144, .Lbranch_9
    init_branch 168, .Lbranch_10
    init_branch 192, .Lbranch_11
.Lround_12:
    run_branch 192, 3
    run_branch 168, 2
    run_branch 144, 1
    repeat_round .Lround_12
    j .Lendif_6

.Lbranch_9:
    sub a2, s2, s1
    add a2, s6, a2
    li a3, 2
    sub a3, a3, a2
    put_index a3, s7
    put_local_imm 0(sp), 1
.Lwhile_14:
    ld a2, 0(sp)
    beq s1, a2, .Lwend_15
    mv a0, s1
    mv a1, s6
    jal ra, h1
    mv a2, a0
    array_load a3, s1, -8
    sub a4, s1, s6
    mul a3, a3, a4
    li a4, 8
    sub a4, a4, a3
    add a4, a4, s4
    sub a2, a2, a4
    put_at a2, 24
    ld a2, 8(s0)
    ld a3, 0(sp)
    sub a3, s7, a3
    beq a2, a3, .Lelse_16
    mv a0, s6
    mv a1, s1
    jal ra, h2
    mv a2, a0
    array_load a3, s1, -8
    li a4, 5
    mul a3, a3, a4
    mul a3, s4, a3
    srai a3, a3, 2
    mul a2, a2, a3
    put_reg s5, a2
    array_load a2, s1, -8
    sub a2, s5, a2
    li a3, 3
    floor_mod a3, s5, a3
    sub a2, a2, a3
    li a3, 6
    slt a3, a3, a2
    xori a3, a3, 1
    put_at a3, 0
    j .Lendif_17
.Lelse_16:
    ld a2, 0(s0)
    slt a2, s6, a2
    slt a2, s4, a2
    xori a2, a2, 1
    mul a2, s7, a2
    add a2, a2, s7
    add a2, s7, a2
    add a2, s7, a2
    put_reg s6, a2
    sub a2, s6, s7
    li a3, 23
    floor_mod a2, a2, a3
    put_reg s2, a2
    ld a2, 0(sp)
    add a2, s5, a2
    addi a2, a2, -7
    li a3, 11
    floor_mod a2, a2, a3
    put_reg s5, a2
.Lendif_17:
    ld a2, 0(sp)
    addi a2, a2, 1
    put_local 0(sp), a2
    j .Lwhile_14
.Lwend_15:
    li a2, 6
    sub a2, a2, s3
    sub a2, s3, a2
    floor_mod a2, a2, s4
    bnez a2, .Lelse_18
    array_load a2, s7, -8
    add a2, a2, s1
    addi a3, s5, 5
    slt a3, a2, a3
    li a2, 3
    sub a2, a2, a3
    mul a2, s7, a2
    put_at a2, 24
    sub a2, s1, s7
    array_load a2, a2, -8
    array_load a3, s7, -8
    add a3, a3, a2
    sub a3, a3, s4
    array_load a2, s7, -8
    array_load a4, s1, -8
    sub a2, a2, a4
    add a2, a2, a3
    array_load a3, s7, -8
    add a3, a3, a2
    put_reg s3, a3
    j .Lendif_19
.Lelse_18:
    mul a2, s5, s2
    mul a2, s7, a2
    put_reg s5, a2
    li a2, 7
    floor_mod a2, a2, s5
    put_reg s5, a2
.Lendif_19:
    bne s1, s4, .Lelse_20
    array_load a2, s7, 0
    mul a2, s2, a2
    xor a2, s5, a2
    snez a2, a2
    put_index a2, s7
    j .Lbranch_done
.Lelse_20:
    floor_div a2, s4, s1
    add a2, a2, s6
    put_reg s6, a2
    mul a2, s1, s4
    sub a2, a2, s1
    add a2, a2, s6
    sub a3, s1, s7
    array_load a3, a3, -8
    add a2, a2, a3
    li a3, 25
    sub a3, a3, a2
    xor a3, s7, a3
    snez a3, a3
    put_reg s6, a3
    ld a2, 16(s0)
    mul a2, a2, s5
    slt a2, s5, a2
    addi a2, a2, -6
    add a2, a2, s1
    sub a3, s1, s7
    array_load a3, a3, -8
    floor_div a3, s4, a3
    addi a3, a3, 1
    slt a2, a3, a2
    xori a2, a2, 1
    put_at a2, 0
    j .Lbranch_done

.Lbranch_10:
    put_local_imm 8(sp), 1
.Lwhile_22:
    ld a2, 8(sp)
    beq s1, a2, .Lwend_23
    li a2, 7
    floor_mod a2, s6, a2
    put_reg s6, a2
    li a2, 23
    floor_mod a2, s5, a2
    put_reg s5, a2
    ld a2, 16(s0)
    xori a2, a2, 9
    snez a2, a2
    ld a3, 8(sp)
    put_index a2, a3
    ld a2, 8(sp)
    addi a2, a2, 1
    put_local 8(sp), a2
    j .Lwhile_22
.Lwend_23:
    mv a0, s5
    mv a1, s4
    jal ra, h2
    blt a0, s3, .Lelse_24
    ld a2, 24(s0)
    sub a2, s2, a2
    xori a2, a2, 1
    seqz a2, a2
    ld a3, 8(s0)
    mul a3, s4, a3
    add a3, a3, a2
    array_load a2, s7, -8
    sub a4, s7, s3
    sub a2, a2, a4
    li a4, 8
    floor_mod a4, a4, s6
    add a4, a4, a2
    sub a4, a4, a3
    put_index a4, s7
    add a2, s3, s2
    addi a2, a2, 8
    xor a2, s7, a2
    snez a2, a2
    sub a2, a2, s7
    li a3, 6
    floor_mod a3, s2, a3
    sub a3, a3, a2
    floor_div a3, a3, s5
    sub a3, s1, a3
    put_reg s2, a3
    j .Lbranch_done
.Lelse_24:
    addi a2, s6, 7
    add a2, s5, a2
    slt a2, a2, s4
    xori a2, a2, 1
    put_reg s4, a2
    array_load a2, s1, -8
    ld a3, 24(s0)
    add a2, a2, a3
    add a2, s5, a2
    mul a3, s5, s6
    sub a3, a3, s6
    sub a3, a3, a2
    put_reg s5, a3
    j .Lbranch_done

.Lbranch_11:
    mul a2, s1, s3
    xor a2, a2, s5
    snez a2, a2
    add a2, a2, s3
    li a3, 7
    floor_mod a2, a2, a3
    put_reg s2, a2
    put_local_imm 16(sp), 1
.Lwhile_26:
    ld a2, 16(sp)
    beq s1, a2, .Lwend_27
    mul a2, s3, s1
    put_reg s4, a2
    ld a2, 16(sp)
    addi a2, a2, 1
    put_local 16(sp), a2
    j .Lwhile_26
.Lwend_27:
    sub a2, s1, s7
    array_load a2, a2, -8
    array_load a3, s7, -8
    sub a2, a2, a3
    mul a2, s5, a2
    put_at a2, 24
    array_load a2, s7, 0
    sub a2, a2, s3
    sub a3, s7, s1
    array_load a3, a3, -8
    floor_mod a3, a3, a2
    put_index a3, s7
    j .Lbranch_done

.Lendif_6:
    array_load a2, s7, -8
    slt a2, a2, s1
    array_load a3, s7, 0
    bne a2, a3, .Lelse_28
    add a2, s5, s4
    bnez a2, .Lelse_30
    mv a0, s5
    mv a1, s4
    jal ra, h1
    addi a2, a0, 1
    li a3, 9
    floor_div s6, a3, a2
    j .Lendif_29
.Lelse_30:
    xor a2, s5, s4
    seqz a2, a2
    slt a2, s2, a2
    xori a2, a2, 1
    add a2, a2, s4
    array_addr t0, s7
    sd a2, 0(t0)
    array_load a2, s7, -8
    sub a2, a2, s3
    array_addr t0, s7
    sd a2, 0(t0)
    j .Lendif_29

.Lelse_28:
    slt a2, s7, s6
    xori a2, a2, 1
    sub a2, s7, a2
    array_addr t0, s7
    sd a2, 0(t0)
    init_branch 144, .Lbranch_32
    init_branch 168, .Lbranch_33
    init_branch 192, .Lbranch_34
.Lround_35:
    run_branch 192, 3
    run_branch 168, 2
    run_branch 144, 1
    repeat_round .Lround_35
    j .Lendif_29

.Lbranch_32:
    put_local_imm 24(sp), 1
.Lwhile_37:
    ld a2, 24(sp)
    beq s1, a2, .Lwend_38
    ld a2, 0(s0)
    li a3, 1
    slt a3, a3, s3
    xori a3, a3, 1
    floor_div a2, a2, a3
    bnez a2, .Lelse_39
    xor a2, s3, s4
    snez a2, a2
    put_reg s3, a2
    j .Lendif_40
.Lelse_39:
    mv a0, s2
    mv a1, s5
    jal ra, h1
    ld a3, 24(sp)
    array_load a3, a3, 0
    add a3, a3, a0
    put_reg s6, a3
.Lendif_40:
    array_load a2, s1, -8
    mul a2, s5, a2
    bnez a2, .Lelse_41
    li a2, 7
    floor_mod a2, s4, a2
    put_reg s4, a2
    j .Lendif_42
.Lelse_41:
    ld a2, 24(sp)
    sub a2, a2, s1
    array_load a2, a2, -8
    ld a3, 24(sp)
    sub a3, s1, a3
    array_load a3, a3, -8
    add a2, a2, a3
    li a3, 8
    sub a3, a3, a2
    put_reg s4, a3
    mv a0, s6
    mv a1, s3
    jal ra, h2
    mv a2, a0
    ld a3, 24(sp)
    array_load a3, a3, -8
    li a4, 7
    slt a3, a4, a3
    xori a3, a3, 1
    xori a3, a3, 8
    snez a3, a3
    mul a2, a2, a3
    put_reg s4, a2
.Lendif_42:
    ld a2, 24(sp)
    addi a2, a2, 1
    put_local 24(sp), a2
    j .Lwhile_37
.Lwend_38:
    li a2, 9
    floor_div a2, s5, a2
    addi a2, a2, 6
    mul a3, s4, s7
    floor_div a3, a3, a2
    sub a3, a3, s1
    sub a3, s7, a3
    put_index a3, s7
    mul a2, s3, s6
    add a3, s5, s4
    add a2, a2, a3
    bnez a2, .Lelse_43
    array_load a2, s7, -8
    add a2, a2, s2
    mul a2, s4, a2
    ld a3, 24(s0)
    sub a3, a3, a2
    mul a3, s3, a3
    mul a3, s6, a3
    put_reg s3, a3
    li a2, 7
    floor_mod a2, s3, a2
    put_reg s3, a2
    j .Lbranch_done
.Lelse_43:
    li a2, 7
    floor_mod a2, s5, a2
    put_reg s5, a2
    ld a2, 0(s0)
    sub a2, a2, s4
    put_reg s4, a2
    put_reg_imm s5, 11
    j .Lbranch_done

.Lbranch_33:
    li a2, 13
    floor_mod a2, s3, a2
    put_reg s3, a2
    put_local_imm 32(sp), 1
.Lwhile_45:
    ld a2, 32(sp)
    beq s1, a2, .Lwend_46
    sub a2, s1, a2
    array_load a2, a2, -8
    li a3, 6
    slt a3, a3, a2
    xori a3, a3, 1
    li a2, 23
    floor_mod a2, a2, a3
    put_reg s3, a2
    ld a2, 32(sp)
    addi a2, a2, 1
    put_local 32(sp), a2
    j .Lwhile_45
.Lwend_46:
    mv a0, s7
    mv a1, s4
    jal ra, h2
    slt a2, s5, a0
    xori a2, a2, 1
    sub a2, s6, a2
    put_index a2, s7
    xor a2, s5, s7
    snez a2, a2
    array_load a3, s7, -8
    mul a2, a2, a3
    floor_div a2, a2, s1
    add a2, a2, s1
    add a2, s6, a2
    put_at a2, 8
    j .Lbranch_done

.Lbranch_34:
    floor_div a2, s7, s3
    li a3, 7
    floor_mod a3, a3, a2
    put_reg s2, a3
    put_local_imm 40(sp), 1
.Lwhile_47:
    ld a2, 40(sp)
    beq s1, a2, .Lwend_48
    array_load a2, a2, 0
    li a3, 3
    slt a3, a3, s5
    xori a3, a3, 1
    add a3, s6, a3
    beq a2, a3, .Lelse_49
    li a2, 17
    floor_mod a2, s2, a2
    put_reg s2, a2
    j .Lendif_50
.Lelse_49:
    addi a2, s5, 5
    put_at a2, 24
    ld a2, 40(sp)
    array_load a2, a2, 0
    addi a2, a2, 5
    ld a3, 40(sp)
    put_index a2, a3
.Lendif_50:
    addi a2, s5, -2
    add a2, a2, s6
    slt a3, s3, s2
    slt a2, a3, a2
    xori a2, a2, 1
    ld a3, 40(sp)
    put_index a2, a3
    ld a2, 40(sp)
    addi a2, a2, 1
    put_local 40(sp), a2
    j .Lwhile_47
.Lwend_48:
    array_load a2, s1, -8
    li a3, 7
    slt a3, a2, a3
    xori a3, a3, 1
    xor a3, s3, a3
    snez a3, a3
    li a2, 4
    sub a2, a2, a3
    xor a2, a2, s2
    snez a2, a2
    put_reg s4, a2
    j .Lbranch_done

.Lendif_29:
    addi s7, s7, 1
    j .Lwhile_3

.Lelse_1:
    init_branch 144, .Lbranch_51
    init_branch 168, .Lbranch_52
    init_branch 192, .Lbranch_53
.Lround_54:
    run_branch 192, 3
    run_branch 168, 2
    run_branch 144, 1
    repeat_round .Lround_54
    j .Lendif_2

.Lbranch_51:
    put_local_imm 48(sp), 1
.Lwhile_56:
    ld a2, 48(sp)
    beq a2, s1, .Lwend_57
    array_load a2, a2, 0
    li a3, 3
    mul a2, a2, a3
    put_reg s2, a2
    ld a2, 48(sp)
    addi a2, a2, 1
    put_local 48(sp), a2
    j .Lwhile_56
.Lwend_57:
    li a2, 23
    floor_mod a2, s2, a2
    put_reg s2, a2
    j .Lbranch_done

.Lbranch_52:
    array_load a2, s1, -8
    slt a2, s3, a2
    xori a2, a2, 1
    put_reg s6, a2
    put_local_imm 56(sp), 1
.Lwhile_58:
    ld a2, 56(sp)
    beq s1, a2, .Lwend_59
    addi a2, a2, 9
    add a2, s1, a2
    bnez a2, .Lelse_60
    array_load a2, s1, -8
    andi a3, s6, 3
    floor_mod a2, a2, a3
    ld a3, 56(sp)
    sub a3, a3, s5
    sub a2, a2, a3
    ld a3, 56(sp)
    array_load a3, a3, 0
    mul a2, a2, a3
    sub a2, s5, a2
    ld a3, 56(sp)
    sub a3, s1, a3
    array_load a3, a3, -8
    xor a3, a3, a2
    snez a3, a3
    put_reg s5, a3
    j .Lendif_61
.Lelse_60:
    ld a0, 56(sp)
    li a1, 6
    jal ra, h2
    sub a2, s4, a0
    ld a3, 56(sp)
    put_index a2, a3
.Lendif_61:
    ld a2, 56(sp)
    addi a2, a2, 1
    put_local 56(sp), a2
    j .Lwhile_58
.Lwend_59:
    xori a2, s5, 2
    snez a2, a2
    sub a2, a2, s1
    li a3, 13
    floor_mod a2, a2, a3
    put_reg s3, a2
    j .Lbranch_done

.Lbranch_53:
    put_local_imm 64(sp), 1
.Lwhile_62:
    ld a2, 64(sp)
    beq a2, s1, .Lwend_63
    ld a2, 24(s0)
    sub a2, s1, a2
    sub a2, a2, s2
    li a3, 13
    floor_mod a2, a2, a3
    put_reg s4, a2
    ld a2, 64(sp)
    addi a2, a2, 1
    put_local 64(sp), a2
    j .Lwhile_62
.Lwend_63:
    sub a2, s2, s5
    sub a2, a2, s1
    li a3, 17
    floor_mod a2, a2, a3
    put_reg s4, a2
    li a2, 7
    mul a3, s6, a2
    bne a2, a3, .Lelse_64
    array_load a2, s1, -8
    add a2, a2, s6
    add a2, s6, a2
    add a2, a2, s2
    xori a3, s6, 2
    snez a3, a3
    addi a3, a3, 3
    xor a2, a2, a3
    snez a2, a2
    ld a3, 0(s0)
    andi a3, a3, 7
    slt a2, a3, a2
    xori a2, a2, 1
    addi a2, a2, -7
    put_reg s4, a2
    j .Lbranch_done
.Lelse_64:
    addi a2, s4, -6
    put_at a2, 8
    addi a2, s4, -8
    add a2, s6, a2
    put_reg s4, a2
    add a2, s2, s6
    sub a2, s5, a2
    array_load a3, s1, -8
    xor a3, a3, a2
    seqz a3, a3
    put_reg s6, a3
    j .Lbranch_done

.Lendif_2:
    li s2, 0
    li s4, 1
    addi a2, s1, 1
    li a4, 3
.Lwhile_66:
    beq a2, s4, .Lwend_67
    mul s2, s2, a4
    array_load a3, s4, -8
    add s2, s2, a3
    addi s4, s4, 1
    j .Lwhile_66
.Lwend_67:
    slt a2, s6, s3
    xori a2, a2, 1
    add a0, s2, a2
    ld ra, 136(sp)
    ld s7, 128(sp)
    ld s6, 120(sp)
    ld s5, 112(sp)
    ld s4, 104(sp)
    ld s3, 96(sp)
    ld s2, 88(sp)
    ld s1, 80(sp)
    ld s0, 72(sp)
    addi sp, sp, 224
    ret

.Lstep:
    addi t4, t4, -1
    bnez t4, .Lstep_continue
    sd t6, 0(t5)
    jr t3
.Lstep_continue:
    jr t6

.Lbranch_done:
    sd zero, 0(t5)
    jr t3
    .size solve, .-solve

    .section .note.GNU-stack,"",@progbits