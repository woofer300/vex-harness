    .option norelax
    .text

    .macro YIELD pcoff, next
    la t0, \next
    sd t0, \pcoff(sp)
    li a0, 0
    jr s11
    .endm

    .macro WARR pcoff, tmpoff, idxoff, next
    ld t0, \tmpoff(sp)
    ld t1, \idxoff(sp)
    sd t0, 0(t1)
    YIELD \pcoff, \next
    .endm

    .globl h1
h1:
    li t0, 6
    sub t0, t0, a0
    slt t1, t0, a1
    xori t1, t1, 1
    slt t2, a0, t1
    xori t2, t2, 1
    addi t2, t2, 7
    addi t2, t2, -3
    sub t3, a1, t2
    add t4, a1, a1
    li t5, 5
    sub t4, t5, t4
    bnez t4, .Lh1_else
    sub t3, t3, a1
    j .Lh1_ret
.Lh1_else:
    add t4, t3, a1
    slt t5, t3, t4
    xori t5, t5, 1
    add t5, a0, t5
    sub t5, t5, a1
    addi t3, t5, 7
.Lh1_ret:
    xor t4, a0, t3
    snez t4, t4
    neg a0, t4
    ret

    .globl h2
h2:
    mul t0, a0, a1
    xor t0, a1, t0
    snez a0, t0
    ret

vex_fdiv:
    div a2, a0, a1
    rem a3, a0, a1
    beqz a3, .Lfd_done
    xor a3, a3, a1
    bgez a3, .Lfd_done
    addi a2, a2, -1
.Lfd_done:
    mv a0, a2
    ret

vex_fmod:
    rem a2, a0, a1
    beqz a2, .Lfm_done
    xor a3, a2, a1
    bgez a3, .Lfm_done
    add a2, a2, a1
.Lfm_done:
    mv a0, a2
    ret

    .globl solve
solve:
    addi sp, sp, -176
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s1, 16(sp)
    sd s2, 24(sp)
    sd s3, 32(sp)
    sd s4, 40(sp)
    sd s5, 48(sp)
    sd s6, 56(sp)
    sd s7, 64(sp)
    sd s8, 72(sp)
    sd s9, 80(sp)
    sd s10, 88(sp)
    sd s11, 96(sp)
    mv s0, a0
    mv s1, a1
    mv s2, a2
    li s3, 1
    ld t0, 24(s0)
    add t1, s1, s2
    mul t1, t1, t0
    add s4, s1, t1
    addi t0, s1, -1
    slli t0, t0, 3
    add t0, s0, t0
    ld t1, 0(t0)
    addi t2, s3, 5
    slt t2, t2, s3
    xori t2, t2, 1
    slt t3, t1, s3
    xori t3, t3, 1
    add t4, s2, t1
    slt t4, t4, t3
    xori t4, t4, 1
    addi t4, t4, 1
    addi t4, t4, 5
    add s5, t2, t4
    li s6, 0
    slti t0, s6, 9
    xori t0, t0, 1
    add t0, s4, t0
    bnez t0, .Lelse1

    la t0, tb1_n1
    sd t0, 104(sp)
    la t0, tb2_n1
    sd t0, 128(sp)
    sd zero, 152(sp)
    sd zero, 160(sp)
.Lthen_sched:
    ld t0, 152(sp)
    bnez t0, .Lthen_skip1
    jal s11, thenB1
    beqz a0, .Lthen_skip1
    li t0, 1
    sd t0, 152(sp)
.Lthen_skip1:
    ld t0, 160(sp)
    bnez t0, .Lthen_skip2
    jal s11, thenB2
    bnez a0, .Lthen_fin2
    jal s11, thenB2
    beqz a0, .Lthen_skip2
.Lthen_fin2:
    li t0, 1
    sd t0, 160(sp)
.Lthen_skip2:
    ld t0, 152(sp)
    ld t1, 160(sp)
    and t0, t0, t1
    beqz t0, .Lthen_sched
    ld a0, 0(s0)
    addi a0, a0, -17
    mv a1, s6
    jal ra, vex_fmod
    slt t0, a0, s6
    xori a1, t0, 1
    ld a0, 24(s0)
    jal ra, vex_fmod
    sd a0, 16(s0)
    j .Lafter_ifs

.Lelse1:
    add t0, s1, s6
    bnez t0, .Lelse2
    addi t0, s1, -1
    slli t0, t0, 3
    add t0, s0, t0
    ld t0, 0(t0)
    slt t0, t0, s6
    li t1, 7
    mul s5, t1, t0
    mul t0, s3, s1
    sub t0, t0, s5
    xori t0, t0, 5
    seqz s2, t0
    j .Lafter_inner
.Lelse2:
    ld t0, 0(s0)
    slt t0, t0, s5
    xori t0, t0, 1
    add t0, s5, t0
    bnez t0, .Lelse3
    li t0, 6
    sub t0, t0, s6
    sd t0, 8(s0)
    addi t0, s1, -1
    slli t0, t0, 3
    add t0, s0, t0
    ld t0, 0(t0)
    mul t0, t0, s3
    li t1, 1
    slt t1, t1, t0
    xori t1, t1, 1
    mv a0, s2
    mv a1, t1
    jal ra, vex_fmod
    mv s5, a0
    j .Lafter_inner
.Lelse3:
    add t0, s6, s2
    mul t0, t0, s5
    add s6, t0, s3
    li t0, 13
    sub t0, t0, s6
    add a0, s3, t0
    mv a1, s3
    jal ra, vex_fdiv
    mul t0, s5, a0
    ld t1, 24(s0)
    add t0, t1, t0
    addi s3, t0, 2
.Lafter_inner:
    xor t0, s1, s2
    snez t0, t0
    sub s4, s4, t0

    la t0, eb1_n1
    sd t0, 104(sp)
    la t0, eb2_n1
    sd t0, 128(sp)
    sd zero, 152(sp)
    sd zero, 160(sp)
.Lelse_sched:
    ld t0, 160(sp)
    bnez t0, .Lelse_skip2
    jal s11, elseB2
    bnez a0, .Lelse_fin2
    jal s11, elseB2
    beqz a0, .Lelse_skip2
.Lelse_fin2:
    li t0, 1
    sd t0, 160(sp)
.Lelse_skip2:
    ld t0, 152(sp)
    bnez t0, .Lelse_skip1
    jal s11, elseB1
    beqz a0, .Lelse_skip1
    li t0, 1
    sd t0, 152(sp)
.Lelse_skip1:
    ld t0, 152(sp)
    ld t1, 160(sp)
    and t0, t0, t1
    beqz t0, .Lelse_sched

.Lafter_ifs:
    li s9, 0
    li s10, 1
.Lfloop:
    addi t0, s1, 1
    sub t0, t0, s10
    beqz t0, .Lfdone
    li t1, 3
    mul t1, s9, t1
    addi t2, s10, -1
    slli t2, t2, 3
    add t2, s0, t2
    ld t2, 0(t2)
    add s9, t1, t2
    addi s10, s10, 1
    j .Lfloop
.Lfdone:
    mul t0, s6, s2
    add t0, s5, t0
    add a0, s9, t0
    ld ra, 0(sp)
    ld s0, 8(sp)
    ld s1, 16(sp)
    ld s2, 24(sp)
    ld s3, 32(sp)
    ld s4, 40(sp)
    ld s5, 48(sp)
    ld s6, 56(sp)
    ld s7, 64(sp)
    ld s8, 72(sp)
    ld s9, 80(sp)
    ld s10, 88(sp)
    ld s11, 96(sp)
    addi sp, sp, 176
    ret

# ---------------- then-par branch 1 ----------------
thenB1:
    ld t0, 104(sp)
    jr t0
tb1_n1:
    mul t0, s4, s1
    sd t0, 112(sp)
    addi t0, s0, 24
    sd t0, 120(sp)
    YIELD 104, tb1_n1w
tb1_n1w:
    WARR 104, 112, 120, tb1_n2
tb1_n2:
    li t0, 1
    sd t0, 112(sp)
    YIELD 104, tb1_n2w
tb1_n2w:
    ld s7, 112(sp)
    YIELD 104, tb1_loop
tb1_loop:
    sub t0, s1, s7
    beqz t0, tb1_n8
tb1_n3:
    li t0, 7
    mul t0, t0, s3
    addi t0, t0, -20
    sub t0, s2, t0
    sd t0, 112(sp)
    YIELD 104, tb1_n3w
tb1_n3w:
    ld s3, 112(sp)
    YIELD 104, tb1_if1
tb1_if1:
    sub t0, s6, s2
    bnez t0, tb1_n6
tb1_n4:
    addi t0, s7, -1
    slli t0, t0, 3
    add t0, s0, t0
    ld t0, 0(t0)
    add t0, t0, s7
    xor t0, t0, s2
    snez t0, t0
    li t1, 6
    sub t0, t1, t0
    sd t0, 112(sp)
    YIELD 104, tb1_n4w
tb1_n4w:
    ld s3, 112(sp)
    YIELD 104, tb1_n5
tb1_n5:
    mv a0, s1
    mv a1, s4
    jal ra, h1
    sub a0, a0, s5
    slli t0, s7, 3
    add t0, s0, t0
    ld t0, 0(t0)
    add t0, t0, a0
    sd t0, 112(sp)
    YIELD 104, tb1_n5w
tb1_n5w:
    ld s4, 112(sp)
    YIELD 104, tb1_n7
tb1_n6:
    addi t0, s7, -1
    slli t0, t0, 3
    add t0, s0, t0
    ld t0, 0(t0)
    slt t1, s5, t0
    xori t1, t1, 1
    addi t2, s1, -1
    slli t2, t2, 3
    add t2, s0, t2
    ld t2, 0(t2)
    sub t2, s5, t2
    slt t3, s2, s6
    xori t3, t3, 1
    sub t2, t2, t3
    slt t1, t1, t2
    xori t1, t1, 1
    sd t1, 112(sp)
    YIELD 104, tb1_n6w
tb1_n6w:
    ld s3, 112(sp)
    YIELD 104, tb1_n7
tb1_n7:
    addi t0, s7, 1
    sd t0, 112(sp)
    YIELD 104, tb1_n7w
tb1_n7w:
    ld s7, 112(sp)
    YIELD 104, tb1_loop
tb1_n8:
    mul t0, s1, s3
    slt t0, t0, s3
    xori t0, t0, 1
    li t1, 1
    sub t0, t1, t0
    sd t0, 112(sp)
    YIELD 104, tb1_n8w
tb1_n8w:
    ld s6, 112(sp)
    YIELD 104, tb1_if2
tb1_if2:
    addi t0, s1, -1
    slli t0, t0, 3
    add t0, s0, t0
    ld t0, 0(t0)
    addi t1, s5, 8
    slt t1, s3, t1
    xori t1, t1, 1
    mul t0, t0, t1
    li t1, 3
    mul t0, t1, t0
    bnez t0, tb1_n11
tb1_n9:
    mv a0, s1
    mv a1, s1
    jal ra, h1
    add a4, a0, s1
    sub t0, s4, s5
    xor t0, t0, s5
    snez a1, t0
    mv a0, a4
    jal ra, vex_fdiv
    sd a0, 112(sp)
    YIELD 104, tb1_n9w
tb1_n9w:
    ld s3, 112(sp)
    YIELD 104, tb1_n10
tb1_n10:
    mv a0, s2
    li a1, 11
    jal ra, vex_fmod
    sd a0, 112(sp)
    YIELD 104, tb1_n10w
tb1_n10w:
    ld s2, 112(sp)
    YIELD 104, tb1_end
tb1_n11:
    add t0, s3, s1
    sub t0, t0, s5
    xor t0, t0, s3
    snez t0, t0
    sub t0, s1, t0
    sub t0, s5, t0
    sd t0, 112(sp)
    addi t0, s0, 16
    sd t0, 120(sp)
    YIELD 104, tb1_n11w
tb1_n11w:
    WARR 104, 112, 120, tb1_n12
tb1_n12:
    addi t0, s1, -1
    slli t0, t0, 3
    add t0, s0, t0
    ld a0, 0(t0)
    mv a1, s1
    jal ra, vex_fmod
    mv a1, a0
    mv a0, s2
    jal ra, vex_fdiv
    ld t0, 16(s0)
    slt t0, t0, a0
    xori a4, t0, 1
    ld t0, 0(s0)
    sub t0, s1, t0
    slt t0, s6, t0
    xori t0, t0, 1
    sub a1, t0, a4
    mv a0, s5
    jal ra, vex_fdiv
    sd a0, 112(sp)
    addi t0, s0, 24
    sd t0, 120(sp)
    YIELD 104, tb1_n12w
tb1_n12w:
    WARR 104, 112, 120, tb1_end
tb1_end:
    li a0, 1
    jr s11

# ---------------- then-par branch 2 ----------------
thenB2:
    ld t0, 128(sp)
    jr t0
tb2_n1:
    li t0, 1
    sd t0, 136(sp)
    YIELD 128, tb2_n1w
tb2_n1w:
    ld s8, 136(sp)
    YIELD 128, tb2_loop
tb2_loop:
    sub t0, s8, s1
    beqz t0, tb2_n9
    beq s1, s6, tb2_n4
tb2_n2:
    addi t0, s8, -7
    sd t0, 136(sp)
    YIELD 128, tb2_n2w
tb2_n2w:
    ld s4, 136(sp)
    YIELD 128, tb2_n3
tb2_n3:
    slti t0, s2, 9
    addi t0, t0, -8
    sub t1, s1, s8
    addi t1, t1, -1
    slli t1, t1, 3
    add t1, s0, t1
    ld t1, 0(t1)
    mul t0, t0, t1
    sd t0, 136(sp)
    YIELD 128, tb2_n3w
tb2_n3w:
    ld s6, 136(sp)
    YIELD 128, tb2_n7
tb2_n4:
    mv a0, s6
    li a1, 23
    jal ra, vex_fmod
    sd a0, 136(sp)
    YIELD 128, tb2_n4w
tb2_n4w:
    ld s6, 136(sp)
    YIELD 128, tb2_n5
tb2_n5:
    li t0, 4
    sub t0, t0, s1
    sub t0, s2, t0
    sd t0, 136(sp)
    slli t0, s8, 3
    add t0, s0, t0
    sd t0, 144(sp)
    YIELD 128, tb2_n5w
tb2_n5w:
    WARR 128, 136, 144, tb2_n6
tb2_n6:
    mv a0, s3
    addi t0, s1, -1
    slli t0, t0, 3
    add t0, s0, t0
    ld a1, 0(t0)
    jal ra, vex_fdiv
    sd a0, 136(sp)
    slli t0, s8, 3
    add t0, s0, t0
    sd t0, 144(sp)
    YIELD 128, tb2_n6w
tb2_n6w:
    WARR 128, 136, 144, tb2_n7
tb2_n7:
    sub t0, s6, s3
    slli t1, s8, 3
    add t1, s0, t1
    ld t1, 0(t1)
    add a0, t0, t1
    li a1, 7
    jal ra, vex_fmod
    sd a0, 136(sp)
    YIELD 128, tb2_n7w
tb2_n7w:
    ld s5, 136(sp)
    YIELD 128, tb2_n8
tb2_n8:
    addi t0, s8, 1
    sd t0, 136(sp)
    YIELD 128, tb2_n8w
tb2_n8w:
    ld s8, 136(sp)
    YIELD 128, tb2_loop
tb2_n9:
    ld t0, 0(s0)
    add t0, t0, s4
    sd t0, 136(sp)
    addi t0, s0, 16
    sd t0, 144(sp)
    YIELD 128, tb2_n9w
tb2_n9w:
    WARR 128, 136, 144, tb2_n10
tb2_n10:
    mv a0, s6
    mv a1, s2
    jal ra, h2
    add a0, a0, s5
    ld t0, 16(s0)
    xor t0, t0, a0
    snez t0, t0
    sd t0, 136(sp)
    YIELD 128, tb2_n10w
tb2_n10w:
    ld s4, 136(sp)
    YIELD 128, tb2_end
tb2_end:
    li a0, 1
    jr s11

# ---------------- else-par branch 1 ----------------
elseB1:
    ld t0, 104(sp)
    jr t0
eb1_n1:
    slt t0, s5, s2
    xori t0, t0, 1
    sub t0, s6, t0
    sd t0, 112(sp)
    sd s0, 120(sp)
    YIELD 104, eb1_n1w
eb1_n1w:
    WARR 104, 112, 120, eb1_n2
eb1_n2:
    li t0, 1
    sd t0, 112(sp)
    YIELD 104, eb1_n2w
eb1_n2w:
    ld s7, 112(sp)
    YIELD 104, eb1_loop
eb1_loop:
    sub t0, s1, s7
    beqz t0, eb1_n5
eb1_n3:
    ld t0, 0(s0)
    xor t0, t0, s7
    seqz t0, t0
    sub t0, t0, s5
    sub t0, s1, t0
    ld t1, 16(s0)
    mul t0, t1, t0
    sd t0, 112(sp)
    YIELD 104, eb1_n3w
eb1_n3w:
    ld s4, 112(sp)
    YIELD 104, eb1_n4
eb1_n4:
    addi t0, s7, 1
    sd t0, 112(sp)
    YIELD 104, eb1_n4w
eb1_n4w:
    ld s7, 112(sp)
    YIELD 104, eb1_loop
eb1_n5:
    li a0, 13
    mv a1, s5
    jal ra, vex_fmod
    sd a0, 112(sp)
    YIELD 104, eb1_n5w
eb1_n5w:
    ld s5, 112(sp)
    YIELD 104, eb1_end
eb1_end:
    li a0, 1
    jr s11

# ---------------- else-par branch 2 ----------------
elseB2:
    ld t0, 128(sp)
    jr t0
eb2_n1:
    li t0, 1
    sd t0, 136(sp)
    YIELD 128, eb2_n1w
eb2_n1w:
    ld s8, 136(sp)
    YIELD 128, eb2_loop
eb2_loop:
    sub t0, s1, s8
    beqz t0, eb2_n9
eb2_n2:
    sub t0, s1, s8
    addi t0, t0, -1
    slli t0, t0, 3
    add t0, s0, t0
    ld t0, 0(t0)
    slt t0, t0, s8
    xori t0, t0, 1
    sd t0, 136(sp)
    YIELD 128, eb2_n2w
eb2_n2w:
    ld s6, 136(sp)
    YIELD 128, eb2_if1
eb2_if1:
    add t0, s5, s1
    li a1, 9
    sub a1, a1, t0
    mv a0, s3
    jal ra, vex_fdiv
    addi t0, s1, -1
    slli t0, t0, 3
    add t0, s0, t0
    ld t0, 0(t0)
    addi t0, t0, -1
    mul t0, a0, t0
    bnez t0, eb2_n5
eb2_n3:
    mv a0, s3
    mv a1, s1
    jal ra, h1
    addi t0, s8, -1
    slli t0, t0, 3
    add t0, s0, t0
    ld t0, 0(t0)
    add a1, a0, t0
    mv a0, s5
    jal ra, vex_fdiv
    add t0, s6, a0
    sd t0, 136(sp)
    slli t0, s8, 3
    add t0, s0, t0
    sd t0, 144(sp)
    YIELD 128, eb2_n3w
eb2_n3w:
    WARR 128, 136, 144, eb2_n4
eb2_n4:
    slti a0, s5, 3
    slli t0, s8, 3
    add t0, s0, t0
    ld a1, 0(t0)
    jal ra, vex_fmod
    mv a4, a0
    mul t0, s3, s8
    sub a1, s1, t0
    addi t0, s8, -1
    slli t0, t0, 3
    add t0, s0, t0
    ld a0, 0(t0)
    jal ra, vex_fmod
    mv a1, s8
    jal ra, vex_fmod
    slt t0, a4, a0
    addi t1, s2, 6
    mul t0, t1, t0
    sub t0, s8, t0
    sd t0, 136(sp)
    YIELD 128, eb2_n4w
eb2_n4w:
    ld s6, 136(sp)
    YIELD 128, eb2_n8
eb2_n5:
    addi t0, s1, -1
    slli t0, t0, 3
    add t0, s0, t0
    ld t0, 0(t0)
    add t1, s5, s5
    sub t0, t0, t1
    addi t1, s5, 1
    add t0, t1, t0
    sd t0, 136(sp)
    slli t0, s8, 3
    add t0, s0, t0
    sd t0, 144(sp)
    YIELD 128, eb2_n5w
eb2_n5w:
    WARR 128, 136, 144, eb2_n6
eb2_n6:
    addi t0, s5, -1
    snez t0, t0
    mul t0, s4, t0
    sd t0, 136(sp)
    YIELD 128, eb2_n6w
eb2_n6w:
    ld s6, 136(sp)
    YIELD 128, eb2_n7
eb2_n7:
    mv a0, s5
    li a1, 11
    jal ra, vex_fmod
    sd a0, 136(sp)
    YIELD 128, eb2_n7w
eb2_n7w:
    ld s5, 136(sp)
    YIELD 128, eb2_n8
eb2_n8:
    addi t0, s8, 1
    sd t0, 136(sp)
    YIELD 128, eb2_n8w
eb2_n8w:
    ld s8, 136(sp)
    YIELD 128, eb2_loop
eb2_n9:
    addi t0, s3, -1
    add t0, s5, t0
    sd t0, 136(sp)
    YIELD 128, eb2_n9w
eb2_n9w:
    ld s5, 136(sp)
    YIELD 128, eb2_end
eb2_end:
    li a0, 1
    jr s11
