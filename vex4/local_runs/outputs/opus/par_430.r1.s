    .text

    .macro FMOD
    rem t2, t0, t1
    beqz t2, 1f
    xor t0, t2, t1
    bgez t0, 1f
    add t2, t2, t1
1:
    mv t0, t2
    .endm

    .macro STEP res
    addi s8, s8, -1
    bnez s8, .Lst\@
    la t0, .Lst\@
    sd t0, \res(sp)
    jr s9
.Lst\@:
    .endm

    .macro SETR res, tv, reg
    sd t0, \tv(sp)
    STEP \res
    ld \reg, \tv(sp)
    STEP \res
    .endm

    .macro SETM res, tv, off
    sd t0, \tv(sp)
    STEP \res
    ld t0, \tv(sp)
    sd t0, \off(sp)
    STEP \res
    .endm

    .macro SETA res, tv, ta
    sd t0, \tv(sp)
    sd t1, \ta(sp)
    STEP \res
    ld t0, \tv(sp)
    ld t1, \ta(sp)
    sd t0, 0(t1)
    STEP \res
    .endm

# ---------------- h1 ----------------
    .globl h1
h1:
    slti t0, a0, 1
    xori t0, t0, 1
    sub t0, a0, t0
    snez t0, t0
    add t0, a0, t0
    mul t1, a1, a0
    bnez t1, .Lh1_else
    slli t1, a1, 1
    addi t1, t1, 5
    mul t0, t0, t1
    j .Lh1_end
.Lh1_else:
    addi t1, a0, -5
    seqz t1, t1
    sub t1, t1, a0
    sub t0, a1, t1
.Lh1_end:
    addi a0, t0, -9
    ret

# ---------------- h2 ----------------
    .globl h2
h2:
    neg a0, a1
    ret

# ---------------- solve ----------------
    .globl solve
solve:
    addi sp, sp, -384
    sd ra, 0(sp)
    sd s1, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    mv s1, a0
    mv s2, a1
    mv s3, a2
    # a = 0
    li s4, 0
    # b
    mv a0, s2
    mv a1, s4
    call h1
    slli t0, s2, 3
    add t0, s1, t0
    ld t0, -8(t0)
    addi t0, t0, 3
    li t1, 1
    sub t1, t1, s4
    sub t0, t0, t1
    seqz t0, t0
    mul s5, a0, t0
    # c
    mv a0, s5
    mv a1, s4
    call h1
    addi t0, s5, 3
    sub t0, t0, s2
    mul t0, t0, s3
    slli t0, t0, 1
    mul s6, a0, t0
    # d
    sub t3, s4, s5
    sub t3, t3, s6
    slli t0, s2, 3
    add t0, s1, t0
    ld t0, -8(t0)
    ld t1, 0(s1)
    sub t1, s5, t1
    sub t0, t0, t1
    seqz t0, t0
    add s7, t3, t0
    # arr[1] = -2d
    slli t0, s7, 1
    neg t0, t0
    sd t0, 8(s1)
    # if (a + d)
    add t0, s4, s7
    bnez t0, .I116_else
    # if (7 - 9a)
    li t1, 9
    mul t0, s4, t1
    li t1, 7
    sub t0, t1, t0
    bnez t0, .L117_else
    add t0, s7, s2
    mul s7, s3, t0
    j .L117_end
.L117_else:
    # ===== par 1 (reverse) =====
    la t0, .P1_b1
    sd t0, 304(sp)
    la t0, .P1_b2
    sd t0, 312(sp)
    la t0, .P1_b3
    sd t0, 320(sp)
.P1_loop:
    ld t0, 320(sp)
    beqz t0, .P1_t2
    li s8, 3
    la s9, .P1_t2
    jr t0
.P1_t2:
    ld t0, 312(sp)
    beqz t0, .P1_t3
    li s8, 2
    la s9, .P1_t3
    jr t0
.P1_t3:
    ld t0, 304(sp)
    beqz t0, .P1_chk
    li s8, 1
    la s9, .P1_chk
    jr t0
.P1_chk:
    ld t0, 304(sp)
    ld t1, 312(sp)
    or t0, t0, t1
    ld t1, 320(sp)
    or t0, t0, t1
    bnez t0, .P1_loop
    j .P1_end

.P1_b1:
    li t0, 1
    SETM 304, 328, 96
.P1_b1_w:
    ld t0, 96(sp)
    sub t0, s2, t0
    beqz t0, .P1_b1_wend
    ld t0, 8(s1)
    add t0, s2, t0
    sub t0, s3, t0
    li t1, 6
    mul t0, t0, t1
    add t0, t0, s2
    ld t1, 96(sp)
    mul t1, s2, t1
    ld t2, 16(s1)
    slt t1, t2, t1
    xori t1, t1, 1
    slt t0, t0, t1
    xori t0, t0, 1
    bnez t0, .P1_b1_else
    mv t0, s7
    li t1, 13
    FMOD
    SETR 304, 328, s7
    j .P1_b1_ifend
.P1_b1_else:
    ld t0, 16(s1)
    slt t0, t0, s6
    xori t0, t0, 1
    addi t1, s4, 4
    slt t1, s5, t1
    xori t1, t1, 1
    sub t0, t0, t1
    sub t0, s7, t0
    SETR 304, 328, s5
.P1_b1_ifend:
    ld t0, 96(sp)
    addi t0, t0, 1
    SETM 304, 328, 96
    j .P1_b1_w
.P1_b1_wend:
    mv t0, s6
    li t1, 11
    FMOD
    SETR 304, 328, s6
    add t0, s2, s5
    li t1, 7
    sub t0, t1, t0
    li t1, 17
    FMOD
    SETR 304, 328, s5
    sd zero, 304(sp)
    jr s9

.P1_b2:
    li t0, 1
    SETM 312, 344, 104
.P1_b2_w:
    ld t0, 104(sp)
    sub t0, s2, t0
    beqz t0, .P1_b2_wend
    sub t1, s2, s3
    li t0, 1
    slt t1, t0, t1
    xori t1, t1, 1
    li t0, 13
    FMOD
    SETR 312, 344, s5
    li t0, 9
    sub t0, t0, s7
    add t0, t0, s2
    li t1, 5
    slt t1, t1, s5
    xori t1, t1, 1
    slt t0, t1, t0
    xori t0, t0, 1
    bnez t0, .P1_b2_else
    ld t0, 104(sp)
    sub t0, t0, s2
    mul t0, s3, t0
    addi t0, t0, -6
    add t1, s3, s6
    slt t1, t0, t1
    xori t1, t1, 1
    li t0, 11
    FMOD
    SETR 312, 344, s5
    j .P1_b2_ifend
.P1_b2_else:
    addi t0, s5, 4
    ld t1, 104(sp)
    slli t1, t1, 3
    add t1, s1, t1
    SETA 312, 344, 352
.P1_b2_ifend:
    ld t0, 104(sp)
    addi t0, t0, 1
    SETM 312, 344, 104
    j .P1_b2_w
.P1_b2_wend:
    ld t0, 24(s1)
    sub t0, s5, t0
    SETR 312, 344, s6
    sd zero, 312(sp)
    jr s9

.P1_b3:
    li t0, 1
    SETM 320, 360, 112
.P1_b3_w:
    ld t0, 112(sp)
    sub t0, s2, t0
    beqz t0, .P1_b3_wend
    slli t0, s2, 3
    add t0, s1, t0
    ld t0, -8(t0)
    addi t0, t0, -9
    seqz t0, t0
    ld t1, 112(sp)
    add t1, t1, s4
    addi t1, t1, 7
    slt t0, t1, t0
    xori t0, t0, 1
    sub t0, s4, t0
    ld t1, 112(sp)
    slt t0, t1, t0
    xori t0, t0, 1
    bnez t0, .P1_b3_else
    mv t0, s4
    li t1, 23
    FMOD
    SETR 320, 360, s4
    ld t0, 8(s1)
    sub t0, t0, s5
    snez t0, t0
    SETR 320, 360, s7
    j .P1_b3_ifend
.P1_b3_else:
    ld t0, 112(sp)
    sub t0, t0, s2
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    add t0, s3, t0
    SETR 320, 360, s3
    mv t0, s4
    li t1, 11
    FMOD
    SETR 320, 360, s4
    ld t0, 112(sp)
    sub t0, s2, t0
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    slt t0, s6, t0
    xori t0, t0, 1
    sub t0, s2, t0
    SETR 320, 360, s3
.P1_b3_ifend:
    ld t0, 112(sp)
    addi t0, t0, 1
    SETM 320, 360, 112
    j .P1_b3_w
.P1_b3_wend:
    mv t0, s7
    li t1, 11
    FMOD
    SETR 320, 360, s7
    slli t0, s2, 3
    add t0, s1, t0
    ld t0, -8(t0)
    addi t0, t0, -2
    li t1, 11
    FMOD
    SETR 320, 360, s3
    sd zero, 320(sp)
    jr s9

.P1_end:
    # if (n - n) -> then always
    ld t0, 0(s1)
    sub t0, t0, s5
    seqz t0, t0
    add t1, s4, s7
    mul s6, t1, t0
    ld t0, 24(s1)
    mul t1, s6, s7
    slt t0, t1, t0
    xori t0, t0, 1
    sd t0, 16(s1)
    # i5 loop
    li t0, 1
    sd t0, 128(sp)
.W5:
    ld t0, 128(sp)
    sub t0, s2, t0
    beqz t0, .W5_end
    ld t0, 128(sp)
    sub t0, t0, s2
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    sub t1, s2, s5
    snez t1, t1
    sub t1, t1, t0
    sub t1, s5, t1
    add t0, s5, s3
    add t0, t0, s4
    sub t0, t0, t1
    bnez t0, .I190_else
    sub t0, s2, s4
    bnez t0, .I191_else
    ld t1, 128(sp)
    sub t1, s2, t1
    slli t0, t1, 3
    add t0, s1, t0
    ld t0, -8(t0)
    mul t0, s7, t0
    add t0, t0, s3
    add t0, t0, t1
    ld t1, 128(sp)
    sub t0, t1, t0
    snez s5, t0
    li s3, 0
    j .I190_end
.I191_else:
    ld t0, 128(sp)
    add t0, t0, s2
    addi t0, t0, 1
    li t1, 17
    FMOD
    mv s3, t0
    mv s6, s7
    ld t0, 128(sp)
    slli t0, t0, 1
    add s6, s6, t0
    addi s6, s6, -6
    j .I190_end
.I190_else:
    # ===== par 2 (normal) =====
    la t0, .P2_b1
    sd t0, 304(sp)
    la t0, .P2_b2
    sd t0, 312(sp)
.P2_loop:
    ld t0, 304(sp)
    beqz t0, .P2_t2
    li s8, 1
    la s9, .P2_t2
    jr t0
.P2_t2:
    ld t0, 312(sp)
    beqz t0, .P2_chk
    li s8, 2
    la s9, .P2_chk
    jr t0
.P2_chk:
    ld t0, 304(sp)
    ld t1, 312(sp)
    or t0, t0, t1
    bnez t0, .P2_loop
    j .I190_end

.P2_b1:
    li t0, 23
    mv t1, s4
    FMOD
    SETR 304, 328, s4
    li t0, 1
    SETM 304, 328, 136
.P2_b1_w:
    ld t0, 136(sp)
    sub t0, s2, t0
    beqz t0, .P2_b1_wend
    ld t0, 136(sp)
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    slli t1, s2, 3
    add t1, s1, t1
    ld t1, -8(t1)
    sub t1, t1, s3
    add t0, t0, t1
    bnez t0, .P2_b1_else
    mv t0, s6
    li t1, 7
    FMOD
    SETR 304, 328, s6
    li t0, 13
    mv t1, s4
    FMOD
    SETR 304, 328, s4
    j .P2_b1_ifend
.P2_b1_else:
    ld t0, 136(sp)
    slli t0, t0, 1
    sub t0, t0, s5
    SETR 304, 328, s3
    mv a0, s4
    ld a1, 136(sp)
    call h1
    ld t1, 136(sp)
    sub t0, s2, t1
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    mul a0, a0, t0
    slli t1, t1, 3
    add t1, s1, t1
    ld t1, -8(t1)
    mul t0, a0, t1
    SETR 304, 328, s4
.P2_b1_ifend:
    ld t0, 136(sp)
    addi t0, t0, 1
    SETM 304, 328, 136
    j .P2_b1_w
.P2_b1_wend:
    ld t0, 128(sp)
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    add t0, t0, s4
    addi t0, t0, -8
    snez t0, t0
    SETR 304, 328, s5
    sd zero, 304(sp)
    jr s9

.P2_b2:
    ld t0, 128(sp)
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    li t1, 3
    mul t1, s3, t1
    sub t0, t1, t0
    snez t0, t0
    SETR 312, 344, s3
    li t0, 1
    SETM 312, 344, 144
.P2_b2_w:
    ld t0, 144(sp)
    sub t0, s2, t0
    beqz t0, .P2_b2_wend
    ld t0, 144(sp)
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    li t1, 5
    sub t0, t1, t0
    add t0, t0, s6
    SETR 312, 344, s4
    ld t0, 144(sp)
    addi t0, t0, 1
    SETM 312, 344, 144
    j .P2_b2_w
.P2_b2_wend:
    sub t0, s6, s3
    snez t0, t0
    sub t0, s3, t0
    bnez t0, .P2_b2_else
    ld t0, 128(sp)
    sub t0, s2, t0
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    addi t0, t0, -4
    snez t0, t0
    sub t0, s5, t0
    SETR 312, 344, s3
    ld t1, 128(sp)
    slli t1, t1, 3
    add t1, s1, t1
    ld t1, -8(t1)
    li t0, 1
    slt t0, t1, t0
    xori t0, t0, 1
    slt t0, t0, t1
    xori t0, t0, 1
    SETR 312, 344, s4
    j .P2_b2_end
.P2_b2_else:
    addi t0, s6, -9
    sub t0, t0, s4
    sub t0, t0, s2
    sub t0, t0, s3
    addi t1, s3, -1
    seqz t1, t1
    slt t1, s6, t1
    xori t1, t1, 1
    add t0, t0, t1
    SETR 312, 344, s7
.P2_b2_end:
    sd zero, 312(sp)
    jr s9

.I190_end:
    # if (n > d)
    slt t0, s7, s2
    beqz t0, .I229_else
    slli t1, s2, 3
    add t1, s1, t1
    ld t1, -8(t1)
    sub t1, s2, t1
    li t0, 17
    FMOD
    mv s4, t0
    mv a0, s6
    mv a1, s5
    call h1
    ld t3, 128(sp)
    sub t0, s2, t3
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    sub t1, t3, s2
    slli t1, t1, 3
    add t1, s1, t1
    ld t1, -8(t1)
    mul t0, t0, t1
    slt t0, t0, t3
    xori t0, t0, 1
    sub t0, s3, t0
    add t0, a0, t0
    bnez t0, .I231_else
    addi t0, s4, -10
    seqz t0, t0
    ld t1, 128(sp)
    slli t1, t1, 3
    add t1, s1, t1
    sd t0, 0(t1)
    j .I229_end
.I231_else:
    ld t3, 128(sp)
    slli t3, t3, 3
    add t3, s1, t3
    ld t0, 0(t3)
    sub t0, s5, t0
    snez t0, t0
    ld t1, -8(t3)
    sub s6, t0, t1
    li t0, 11
    sub t0, t0, s2
    li t1, 13
    FMOD
    mv s6, t0
    ld t0, 0(t3)
    ld t1, 128(sp)
    slt t0, t0, t1
    xori t0, t0, 1
    add t0, s2, t0
    sub t0, t0, s4
    snez s6, t0
    j .I229_end
.I229_else:
    slt t0, zero, s3
    xori t0, t0, 1
    sd t0, 8(s1)
    ld t0, 128(sp)
    sub t0, s2, t0
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    sub t0, t0, s3
    addi t0, t0, 3
    ld t1, 0(s1)
    sub t0, t0, t1
    seqz t0, t0
    ld t1, 128(sp)
    slli t1, t1, 3
    add t1, s1, t1
    sd t0, 0(t1)
.I229_end:
    # if (h1(n,b) * ((P != 7)?0:1))
    mv a0, s2
    mv a1, s5
    call h1
    ld t0, 128(sp)
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, 0(t0)
    li t1, 2
    sub t1, t1, s2
    add t0, t1, t0
    addi t0, t0, -7
    seqz t0, t0
    mul t0, a0, t0
    bnez t0, .I242_else
    # ===== par 3 (reverse) =====
    la t0, .P3_b1
    sd t0, 304(sp)
    la t0, .P3_b2
    sd t0, 312(sp)
    la t0, .P3_b3
    sd t0, 320(sp)
.P3_loop:
    ld t0, 320(sp)
    beqz t0, .P3_t2
    li s8, 3
    la s9, .P3_t2
    jr t0
.P3_t2:
    ld t0, 312(sp)
    beqz t0, .P3_t3
    li s8, 2
    la s9, .P3_t3
    jr t0
.P3_t3:
    ld t0, 304(sp)
    beqz t0, .P3_chk
    li s8, 1
    la s9, .P3_chk
    jr t0
.P3_chk:
    ld t0, 304(sp)
    ld t1, 312(sp)
    or t0, t0, t1
    ld t1, 320(sp)
    or t0, t0, t1
    bnez t0, .P3_loop
    j .P3_end

.P3_b1:
    add t1, s3, s6
    ld t0, 128(sp)
    sub t1, t1, t0
    slt t0, t1, s2
    xori t0, t0, 1
    SETR 304, 328, s6
    li t0, 1
    SETM 304, 328, 152
.P3_b1_w:
    ld t0, 152(sp)
    sub t0, s2, t0
    beqz t0, .P3_b1_wend
    ld t0, 152(sp)
    ld t1, 128(sp)
    sub t0, t1, t0
    bnez t0, .P3_b1_else
    mv t0, s3
    li t1, 23
    FMOD
    SETR 304, 328, s3
    j .P3_b1_ifend
.P3_b1_else:
    li t0, 0
    ld t1, 152(sp)
    slli t1, t1, 3
    add t1, s1, t1
    SETA 304, 328, 336
    ld t0, 0(s1)
    slt t0, t0, s3
    xori t0, t0, 1
    slt t0, s6, t0
    xori t0, t0, 1
    SETR 304, 328, s3
    ld t0, 24(s1)
    neg t0, t0
    SETR 304, 328, s3
.P3_b1_ifend:
    ld t0, 152(sp)
    addi t0, t0, 1
    SETM 304, 328, 152
    j .P3_b1_w
.P3_b1_wend:
    li t1, 7
    mul t1, s7, t1
    sub t1, s3, t1
    snez t1, t1
    add t0, s6, t1
    bnez t0, .P3_b1_else2
    slli t0, s2, 3
    add t0, s1, t0
    ld t0, -8(t0)
    addi t0, t0, 3
    add t0, t0, s6
    sub t0, t0, s5
    ld t1, 128(sp)
    sub t1, s2, t1
    slli t1, t1, 3
    add t1, s1, t1
    SETA 304, 328, 336
    ld t1, 128(sp)
    slt t0, t1, s2
    xori t0, t0, 1
    add t0, s6, t0
    sub t1, s2, t1
    slli t1, t1, 3
    add t1, s1, t1
    SETA 304, 328, 336
    j .P3_b1_end
.P3_b1_else2:
    ld t1, 128(sp)
    slli t1, t1, 3
    add t1, s1, t1
    ld t0, 0(t1)
    add t0, t0, s5
    slt t0, t0, s3
    mul t0, s4, t0
    SETA 304, 328, 336
    ld t0, 128(sp)
    addi t0, t0, 4
    snez t0, t0
    sub t0, t0, s4
    addi t1, s1, 8
    SETA 304, 328, 336
    li t0, 1
    SETR 304, 328, s7
.P3_b1_end:
    sd zero, 304(sp)
    jr s9

.P3_b2:
    slli t0, s2, 3
    ld t1, 128(sp)
    slli t1, t1, 3
    add t1, s1, t1
    SETA 312, 344, 352
    li t0, 1
    SETM 312, 344, 160
.P3_b2_w:
    ld t0, 160(sp)
    sub t0, t0, s2
    beqz t0, .P3_b2_wend
    not t0, s4
    SETR 312, 344, s7
    ld t0, 160(sp)
    addi t0, t0, 1
    SETM 312, 344, 160
    j .P3_b2_w
.P3_b2_wend:
    mv t0, s7
    li t1, 11
    FMOD
    SETR 312, 344, s7
    sd zero, 312(sp)
    jr s9

.P3_b3:
    li t0, 1
    SETM 320, 360, 168
.P3_b3_w:
    ld t0, 168(sp)
    sub t0, s2, t0
    beqz t0, .P3_b3_wend
    mul t0, s5, s5
    li t1, 17
    FMOD
    SETR 320, 360, s7
    mv t0, s5
    SETR 320, 360, s7
    ld t0, 168(sp)
    addi t0, t0, 1
    SETM 320, 360, 168
    j .P3_b3_w
.P3_b3_wend:
    slli t0, s2, 3
    add t0, s1, t0
    ld t0, -8(t0)
    li t1, 1
    sub t0, t1, t0
    ld t1, 128(sp)
    slli t1, t1, 3
    add t1, s1, t1
    SETA 320, 360, 368
    sd zero, 320(sp)
    jr s9

.P3_end:
    ld t0, 128(sp)
    li t1, 7
    slt s6, t0, t1
    j .I242_end
.I242_else:
    ld t1, 128(sp)
    slli t1, t1, 3
    add t1, s1, t1
    ld t0, 0(t1)
    addi t2, s6, -3
    sub t0, t2, t0
    sd t0, 0(t1)
    slli t0, s3, 1
    li t1, 17
    FMOD
    mv s7, t0
    mv t0, s4
    li t1, 17
    FMOD
    mv s4, t0
.I242_end:
    ld t0, 128(sp)
    addi t0, t0, 1
    sd t0, 128(sp)
    j .W5
.W5_end:
.L117_end:
    # if (b * 5)
    bnez s5, .I290_else
    li t0, 1
    sd t0, 176(sp)
.W11:
    ld t0, 176(sp)
    sub t0, s2, t0
    beqz t0, .W11_end
    ld t0, 176(sp)
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    li t1, 4
    sub t1, t1, s6
    sub t0, t0, t1
    bnez t0, .I293_else
    # ===== par 4 (normal) =====
    la t0, .P4_b1
    sd t0, 304(sp)
    la t0, .P4_b2
    sd t0, 312(sp)
    la t0, .P4_b3
    sd t0, 320(sp)
.P4_loop:
    ld t0, 304(sp)
    beqz t0, .P4_t2
    li s8, 1
    la s9, .P4_t2
    jr t0
.P4_t2:
    ld t0, 312(sp)
    beqz t0, .P4_t3
    li s8, 2
    la s9, .P4_t3
    jr t0
.P4_t3:
    ld t0, 320(sp)
    beqz t0, .P4_chk
    li s8, 3
    la s9, .P4_chk
    jr t0
.P4_chk:
    ld t0, 304(sp)
    ld t1, 312(sp)
    or t0, t0, t1
    ld t1, 320(sp)
    or t0, t0, t1
    bnez t0, .P4_loop
    j .I293_end

.P4_b1:
    li t0, 1
    SETM 304, 328, 184
.P4_b1_w:
    ld t0, 184(sp)
    sub t0, t0, s2
    beqz t0, .P4_b1_wend
    ld a0, 176(sp)
    ld a1, 184(sp)
    call h1
    mul a0, a0, s2
    ld t0, 16(s1)
    addi t0, t0, -7
    seqz t0, t0
    add t0, t0, a0
    addi t0, t0, 7
    mv t1, s1
    SETA 304, 328, 336
    ld t0, 184(sp)
    addi t0, t0, 1
    SETM 304, 328, 184
    j .P4_b1_w
.P4_b1_wend:
    add t0, s7, s4
    SETR 304, 328, s3
    ld t0, 176(sp)
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    add t0, t0, s4
    add t0, t0, s2
    addi t0, t0, 1
    bnez t0, .P4_b1_else
    ld t0, 176(sp)
    sub t0, t0, s2
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    add t0, t0, s2
    addi t0, t0, -4
    ld t1, 24(s1)
    slt t0, t1, t0
    xori t0, t0, 1
    SETR 304, 328, s7
    j .P4_b1_end
.P4_b1_else:
    mv a0, s5
    li a1, 8
    call h1
    li t0, 2
    sub t0, t0, a0
    slt t0, t0, s3
    ld t1, 176(sp)
    sub t1, s2, t1
    slli t1, t1, 3
    add t1, s1, t1
    SETA 304, 328, 336
.P4_b1_end:
    sd zero, 304(sp)
    jr s9

.P4_b2:
    slli t0, s3, 1
    add t0, t0, s6
    li t1, 5
    slt t0, t0, t1
    xori t0, t0, 1
    sub t0, t0, s6
    sub t0, s4, t0
    mv t1, s1
    SETA 312, 344, 352
    li t0, 1
    SETM 312, 344, 192
.P4_b2_w:
    ld t0, 192(sp)
    sub t0, s2, t0
    beqz t0, .P4_b2_wend
    ld t0, 192(sp)
    sub t0, s2, t0
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    ld t1, 176(sp)
    add t0, t0, t1
    neg t0, t0
    sub t0, t0, s7
    bnez t0, .P4_b2_else
    addi t0, s4, -8
    slt t0, s6, t0
    xori t0, t0, 1
    SETR 312, 344, s6
    addi t0, s5, -2
    seqz t0, t0
    addi t1, s1, 8
    SETA 312, 344, 352
    j .P4_b2_ifend
.P4_b2_else:
    ld t0, 192(sp)
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, 0(t0)
    add t0, t0, s7
    SETR 312, 344, s4
.P4_b2_ifend:
    ld t0, 192(sp)
    addi t0, t0, 1
    SETM 312, 344, 192
    j .P4_b2_w
.P4_b2_wend:
    addi t0, s5, 4
    ld t1, 176(sp)
    sub t1, s2, t1
    slli t1, t1, 3
    add t1, s1, t1
    SETA 312, 344, 352
    ld t0, 176(sp)
    addi t0, t0, -7
    SETR 312, 344, s7
    sd zero, 312(sp)
    jr s9

.P4_b3:
    li t0, 1
    SETM 320, 360, 200
.P4_b3_w:
    ld t0, 200(sp)
    sub t0, s2, t0
    beqz t0, .P4_b3_wend
    ld a0, 176(sp)
    mv a1, s6
    call h1
    add t0, a0, s3
    addi t0, t0, 8
    ld t1, 200(sp)
    slli t1, t1, 3
    add t1, s1, t1
    SETA 320, 360, 368
    ld t0, 200(sp)
    sub t0, s2, t0
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    addi t0, t0, 4
    ld t1, 176(sp)
    slt t0, t1, t0
    beqz t0, .P4_b3_else
    ld t0, 200(sp)
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    mul t0, s2, t0
    ld t1, 0(s1)
    slt t0, t1, t0
    xori t0, t0, 1
    SETR 320, 360, s3
    ld t0, 200(sp)
    slli t1, t0, 3
    add t1, s1, t1
    ld t1, -8(t1)
    add t0, t0, t1
    ld t1, 176(sp)
    add t0, t0, t1
    addi t0, t0, 6
    SETR 320, 360, s6
    j .P4_b3_ifend
.P4_b3_else:
    ld t0, 8(s1)
    ld t1, 0(s1)
    li t2, 8
    sub t1, t2, t1
    sub t0, t0, t1
    seqz t0, t0
    sub t0, s2, t0
    ld t1, 200(sp)
    slli t1, t1, 3
    add t1, s1, t1
    SETA 320, 360, 368
.P4_b3_ifend:
    ld t0, 200(sp)
    addi t0, t0, 1
    SETM 320, 360, 200
    j .P4_b3_w
.P4_b3_wend:
    slli t0, s2, 3
    add t0, s1, t0
    ld t0, -8(t0)
    bnez t0, .P4_b3_else2
    li t0, 13
    mv t1, s3
    FMOD
    SETR 320, 360, s3
    j .P4_b3_end
.P4_b3_else2:
    ld t0, 176(sp)
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, 0(t0)
    add t0, t0, s6
    sub t0, t0, s5
    SETR 320, 360, s7
    ld t1, 176(sp)
    slli t1, t1, 3
    add t1, s1, t1
    ld t0, -8(t1)
    slli t0, t0, 1
    li t2, 5
    sub t0, t2, t0
    ld t2, 0(t1)
    sub t0, t0, t2
    SETR 320, 360, s3
    slti t0, s5, 7
    xori t0, t0, 1
    SETR 320, 360, s5
.P4_b3_end:
    sd zero, 320(sp)
    jr s9

.I293_else:
    ld t0, 16(s1)
    sub t0, t0, s7
    sub t0, t0, s2
    ld t1, 176(sp)
    slt t0, t1, t0
    sub t0, t0, s3
    bnez t0, .I346_else
    ld t1, 176(sp)
    slt t0, t1, s5
    xori t0, t0, 1
    sub t0, t0, s6
    addi t0, t0, 9
    add s4, t0, s7
    li t1, 7
    slt t0, t1, s4
    xori t0, t0, 1
    add t0, s3, t0
    ld t1, 176(sp)
    sub t1, t1, s2
    slli t1, t1, 3
    add t1, s1, t1
    sd t0, 0(t1)
    j .I346_end
.I346_else:
    ld t0, 176(sp)
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    addi t0, t0, -3
    snez t0, t0
    add s7, s5, t0
    ld t0, 176(sp)
    sub t0, s2, t0
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    addi t0, t0, 2
    add s3, t0, s7
.I346_end:
    ld t0, 176(sp)
    add t0, t0, s4
    bnez t0, .I353_else
    add t0, s3, s4
    add t0, t0, s6
    sub t0, s7, t0
    seqz t0, t0
    ld t1, 0(s1)
    add t0, t0, t1
    add s3, t0, s6
    j .I353_end
.I353_else:
    slt t0, s6, s3
    mul t0, s5, t0
    ld t1, 176(sp)
    sub t0, t1, t0
    seqz t0, t0
    add t0, t0, s2
    slli t1, s2, 3
    add t1, s1, t1
    ld t1, -8(t1)
    sub t0, t1, t0
    slt t0, t0, s6
    xori s3, t0, 1
    mv t0, s7
    li t1, 13
    FMOD
    mv s7, t0
    ld t1, 176(sp)
    slli t1, t1, 3
    add t1, s1, t1
    ld t1, -8(t1)
    sub t3, t1, s7
    sub t0, s7, t1
    sub t0, s2, t0
    addi t0, t0, 1
    addi t0, t0, -9
    snez t0, t0
    add t0, s3, t0
    sub t0, t0, s7
    slt t0, t0, t3
    xori s3, t0, 1
.I353_end:
    mv t0, s3
    li t1, 7
    FMOD
    mv s3, t0
.I293_end:
    # if L362
    ld t0, 176(sp)
    addi t0, t0, 1
    sub t0, t0, s4
    ld t1, 176(sp)
    sub t1, s2, t1
    slli t1, t1, 3
    add t1, s1, t1
    ld t1, -8(t1)
    addi t2, s4, -1
    mul t2, s4, t2
    sub t1, t1, t2
    add t0, t0, t1
    bnez t0, .I362_else
    # ===== par 5 (normal) =====
    la t0, .P5_b1
    sd t0, 304(sp)
    la t0, .P5_b2
    sd t0, 312(sp)
    la t0, .P5_b3
    sd t0, 320(sp)
.P5_loop:
    ld t0, 304(sp)
    beqz t0, .P5_t2
    li s8, 1
    la s9, .P5_t2
    jr t0
.P5_t2:
    ld t0, 312(sp)
    beqz t0, .P5_t3
    li s8, 2
    la s9, .P5_t3
    jr t0
.P5_t3:
    ld t0, 320(sp)
    beqz t0, .P5_chk
    li s8, 3
    la s9, .P5_chk
    jr t0
.P5_chk:
    ld t0, 304(sp)
    ld t1, 312(sp)
    or t0, t0, t1
    ld t1, 320(sp)
    or t0, t0, t1
    bnez t0, .P5_loop
    j .P5_end

.P5_b1:
    slti t0, s6, 4
    xori t0, t0, 1
    SETR 304, 328, s3
    li t0, 1
    SETM 304, 328, 208
.P5_b1_w:
    ld t0, 208(sp)
    sub t0, s2, t0
    beqz t0, .P5_b1_wend
    ld t1, 208(sp)
    sub t0, s7, t1
    SETR 304, 328, s4
    mul t0, s3, s3
    ld t1, 176(sp)
    add t0, t0, t1
    addi t1, s1, 24
    SETA 304, 328, 336
    ld t0, 208(sp)
    addi t0, t0, 1
    SETM 304, 328, 208
    j .P5_b1_w
.P5_b1_wend:
    slt t0, s2, s4
    beqz t0, .P5_b1_else
    ld t1, 176(sp)
    sub t0, t1, s2
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    sub t0, s4, t0
    sub t0, s5, t0
    slli t1, t1, 3
    add t1, s1, t1
    SETA 304, 328, 336
    j .P5_b1_ifend
.P5_b1_else:
    ld t1, 176(sp)
    slt t0, s5, t1
    xori t0, t0, 1
    add t0, s4, t0
    slli t1, t1, 3
    add t1, s1, t1
    SETA 304, 328, 336
    ld t1, 176(sp)
    sub t0, s2, t1
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    add t0, t0, s3
    li t2, 2
    slt t0, t2, t0
    xori t0, t0, 1
    ld t2, 16(s1)
    sub t0, t0, t2
    sub t2, s7, s4
    sub t2, t2, t1
    add t0, t0, t2
    SETR 304, 328, s7
.P5_b1_ifend:
    li t1, 4
    slt t0, t1, s6
    xori t0, t0, 1
    ld t1, 176(sp)
    slli t1, t1, 3
    add t1, s1, t1
    SETA 304, 328, 336
    sd zero, 304(sp)
    jr s9

.P5_b2:
    li t1, 4
    slt t1, t1, s7
    xori t1, t1, 1
    sub t1, t1, s5
    li t0, 17
    FMOD
    SETR 312, 344, s4
    li t0, 1
    SETM 312, 344, 216
.P5_b2_w:
    ld t0, 216(sp)
    sub t0, s2, t0
    beqz t0, .P5_b2_wend
    mv t0, s4
    li t1, 17
    FMOD
    SETR 312, 344, s4
    ld t0, 216(sp)
    addi t0, t0, 1
    SETM 312, 344, 216
    j .P5_b2_w
.P5_b2_wend:
    ld t1, 176(sp)
    slli t0, t1, 3
    add t0, s1, t0
    ld t0, 0(t0)
    add t0, t0, s3
    addi t0, t0, -3
    snez t0, t0
    add t0, t0, t1
    add t0, t0, s3
    SETR 312, 344, s7
    slli t0, s2, 3
    add t0, s1, t0
    ld t0, -8(t0)
    addi t0, t0, 6
    add t0, t0, s7
    bnez t0, .P5_b2_else
    addi t0, s4, -3
    seqz t0, t0
    ld t1, 176(sp)
    add t0, t0, t1
    slt t0, s6, t0
    xori t0, t0, 1
    add t0, s6, t0
    SETR 312, 344, s4
    j .P5_b2_end
.P5_b2_else:
    ld t1, 176(sp)
    sub t0, s2, t1
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    sub t2, t1, s2
    slli t2, t2, 3
    add t2, s1, t2
    ld t2, -8(t2)
    sub t0, t0, t2
    addi t0, t0, 5
    sub t0, s5, t0
    SETR 312, 344, s5
.P5_b2_end:
    sd zero, 312(sp)
    jr s9

.P5_b3:
    li t0, 1
    SETM 320, 360, 224
.P5_b3_w:
    ld t0, 224(sp)
    sub t0, s2, t0
    beqz t0, .P5_b3_wend
    addi t0, s7, 8
    ld t1, 176(sp)
    mul t0, t0, t1
    ld t1, 224(sp)
    sub t1, s2, t1
    slli t1, t1, 3
    add t1, s1, t1
    SETA 320, 360, 368
    ld t0, 224(sp)
    addi t0, t0, 1
    SETM 320, 360, 224
    j .P5_b3_w
.P5_b3_wend:
    ld t1, 176(sp)
    sub t1, s2, t1
    slli t1, t1, 3
    add t1, s1, t1
    ld t0, -8(t1)
    addi t0, t0, 4
    sub t0, s4, t0
    seqz t0, t0
    SETA 320, 360, 368
    mul t0, s5, s6
    sub t0, s4, t0
    sub t0, s5, t0
    slt t0, s3, t0
    xori t0, t0, 1
    sub t0, s6, t0
    SETR 320, 360, s5
    sd zero, 320(sp)
    jr s9

.P5_end:
    sub t0, s4, s2
    bnez t0, .I400_else
    add t0, s2, s4
    seqz t0, t0
    neg t1, s3
    sub s3, t1, t0
    ld t1, 176(sp)
    slli t0, t1, 3
    add t0, s1, t0
    ld t0, -8(t0)
    mul t0, t0, s2
    li t2, 6
    slt t0, t0, t2
    xori t0, t0, 1
    slt t0, s4, t0
    xori t0, t0, 1
    sub s5, t0, t1
    j .I362_end
.I400_else:
    slti t0, s3, 9
    xori s5, t0, 1
    slli t0, s2, 3
    add t0, s1, t0
    ld t0, -8(t0)
    add t0, t0, s2
    add t0, t0, s6
    addi t0, t0, 1
    ld t1, 16(s1)
    sub t0, t1, t0
    sub t0, t0, s2
    ld t1, 176(sp)
    slli t1, t1, 3
    add t1, s1, t1
    sd t0, 0(t1)
    j .I362_end
.I362_else:
    li t0, 23
    mv t1, s7
    FMOD
    mv s7, t0
    not s4, s4
.I362_end:
    # ===== par 6 (normal) =====
    la t0, .P6_b1
    sd t0, 304(sp)
    la t0, .P6_b2
    sd t0, 312(sp)
.P6_loop:
    ld t0, 304(sp)
    beqz t0, .P6_t2
    li s8, 1
    la s9, .P6_t2
    jr t0
.P6_t2:
    ld t0, 312(sp)
    beqz t0, .P6_chk
    li s8, 2
    la s9, .P6_chk
    jr t0
.P6_chk:
    ld t0, 304(sp)
    ld t1, 312(sp)
    or t0, t0, t1
    bnez t0, .P6_loop
    j .P6_end

.P6_b1:
    li t0, 1
    SETM 304, 328, 232
.P6_b1_w:
    ld t0, 232(sp)
    sub t0, s2, t0
    beqz t0, .P6_b1_wend
    addi t0, s7, -32
    snez t0, t0
    ld t1, 232(sp)
    slli t1, t1, 3
    add t1, s1, t1
    ld t1, -8(t1)
    slt t0, t1, t0
    xori t0, t0, 1
    bnez t0, .P6_b1_else
    ld t1, 232(sp)
    sub t0, s2, t1
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    addi t2, s7, 6
    sub t0, t2, t0
    slli t1, t1, 3
    add t1, s1, t1
    SETA 304, 328, 336
    j .P6_b1_ifend
.P6_b1_else:
    addi t0, s2, -9
    snez t0, t0
    sub t1, s5, s7
    add t0, t0, t1
    li t1, 9
    sub t0, t1, t0
    sub t1, s3, s2
    mul t0, t1, t0
    ld t1, 232(sp)
    slli t1, t1, 3
    add t1, s1, t1
    SETA 304, 328, 336
    ld t1, 176(sp)
    sub t0, s7, t1
    ld t1, 232(sp)
    sub t0, t0, t1
    li t1, 17
    FMOD
    SETR 304, 328, s4
.P6_b1_ifend:
    slli t0, s2, 3
    add t0, s1, t0
    ld t0, -8(t0)
    add t0, t0, s6
    sub t0, t0, s5
    SETR 304, 328, s4
    ld t0, 232(sp)
    addi t0, t0, 1
    SETM 304, 328, 232
    j .P6_b1_w
.P6_b1_wend:
    ld t0, 176(sp)
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    li t1, 6
    mul t0, t0, t1
    add t0, t0, s5
    SETR 304, 328, s6
    sub t0, s3, s5
    seqz t0, t0
    sub t0, t0, s3
    li t1, 11
    FMOD
    SETR 304, 328, s6
    sd zero, 304(sp)
    jr s9

.P6_b2:
    sub t0, s2, s5
    sub t0, s7, t0
    SETR 312, 344, s4
    li t0, 1
    SETM 312, 344, 240
.P6_b2_w:
    ld t0, 240(sp)
    sub t0, t0, s2
    beqz t0, .P6_b2_wend
    mul t0, s6, s2
    li t1, 9
    sub t0, t1, t0
    bnez t0, .P6_b2_else
    ld t1, 176(sp)
    li t2, 2
    slt t0, t2, t1
    add t2, s7, s4
    addi t2, t2, -9
    mul t0, t0, t2
    add t0, t0, t1
    ld t1, 240(sp)
    slli t1, t1, 3
    add t1, s1, t1
    SETA 312, 344, 352
    j .P6_b2_ifend
.P6_b2_else:
    addi t0, s6, 1
    li t1, 5
    mul t0, t0, t1
    addi t0, t0, 8
    SETR 312, 344, s6
    ld t0, 24(s1)
    li t1, 7
    mul t0, t0, t1
    SETR 312, 344, s6
.P6_b2_ifend:
    ld t0, 240(sp)
    sub t0, s2, t0
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    li t1, 5
    slt t1, t1, s2
    xori t1, t1, 1
    sub t0, t0, t1
    bnez t0, .P6_b2_else2
    mv t0, s4
    li t1, 23
    FMOD
    SETR 312, 344, s4
    mv t0, s7
    li t1, 17
    FMOD
    SETR 312, 344, s7
    j .P6_b2_ifend2
.P6_b2_else2:
    ld t0, 240(sp)
    sub t0, s2, t0
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, -8(t0)
    ld t1, 24(s1)
    add t1, t1, s7
    sub t0, t0, t1
    SETR 312, 344, s5
.P6_b2_ifend2:
    ld t0, 240(sp)
    addi t0, t0, 1
    SETM 312, 344, 240
    j .P6_b2_w
.P6_b2_wend:
    ld t0, 176(sp)
    li t1, 9
    mul t0, t0, t1
    bnez t0, .P6_b2_else3
    ld t1, 176(sp)
    sub t0, s7, s2
    slt t0, t1, t0
    xori t0, t0, 1
    slli t1, t1, 3
    add t1, s1, t1
    SETA 312, 344, 352
    addi t0, s6, 7
    sub t0, t0, s2
    SETR 312, 344, s3
    j .P6_b2_end
.P6_b2_else3:
    ld t1, 176(sp)
    addi t0, t1, -6
    snez t0, t0
    add t0, t0, t1
    ld t1, 24(s1)
    addi t1, t1, 8
    sub t0, t1, t0
    SETR 312, 344, s7
.P6_b2_end:
    sd zero, 312(sp)
    jr s9

.P6_end:
    ld t0, 176(sp)
    addi t0, t0, 1
    sd t0, 176(sp)
    j .W11
.W11_end:
    j .I116_end

.I290_else:
    li t0, 1
    sd t0, 248(sp)
.W20:
    ld t0, 248(sp)
    sub t0, s2, t0
    beqz t0, .W20_end
    addi t1, s6, -7
    sub t1, t1, s4
    li t0, 11
    FMOD
    mv s5, t0
    ld t1, 248(sp)
    sub t0, s2, t1
    slli t0, t0, 3
    add t0, s1, t0
    ld t3, -8(t0)
    slli t0, t1, 3
    add t0, s1, t0
    ld t0, -8(t0)
    sub t2, s2, t3
    sub t0, t0, t2
    sub t0, t3, t0
    li t1, 13
    FMOD
    mv s6, t0
    li t0, 8
    sub t0, t0, s7
    bnez t0, .I457_else
    ld t1, 248(sp)
    sub t0, t1, s4
    seqz t0, t0
    slli t1, t1, 3
    add t1, s1, t1
    sd t0, 0(t1)
    j .I457_end
.I457_else:
    ld t1, 248(sp)
    slli t0, t1, 3
    add t0, s1, t0
    ld t0, -8(t0)
    li t2, 3
    mul t2, s7, t2
    sub t0, t2, t0
    sub t1, s2, t1
    slli t1, t1, 3
    add t1, s1, t1
    sd t0, 0(t1)
    ld t1, 248(sp)
    slli t0, t1, 3
    add t0, s1, t0
    ld t0, 0(t0)
    ld t2, 16(s1)
    add t0, t0, t2
    add t0, t0, s3
    addi t0, t0, 3
    sub t2, s2, t1
    slli t2, t2, 3
    add t2, s1, t2
    ld t2, -8(t2)
    add t0, t0, t2
    ld t2, 24(s1)
    add t2, t2, t1
    slli t2, t2, 1
    add t2, t2, s4
    sub t0, t0, t2
    bnez t0, .I461_else
    add t0, s4, s3
    mul t0, s3, t0
    slli t2, s2, 3
    add t2, s1, t2
    ld t2, -8(t2)
    add t0, t0, t2
    addi t0, t0, -7
    ld t2, 8(s1)
    sub t0, t2, t0
    sub t2, t1, s4
    seqz t2, t2
    add t0, t0, t2
    slli t1, t1, 3
    add t1, s1, t1
    sd t0, 0(t1)
    j .I461_end
.I461_else:
    mv t0, s6
    li t1, 17
    FMOD
    mv s6, t0
.I461_end:
    ld t1, 248(sp)
    slli t1, t1, 3
    add t1, s1, t1
    ld t1, 0(t1)
    add t0, s6, s3
    mul t0, t0, t1
    li t1, 17
    FMOD
    mv s5, t0
.I457_end:
    ld t0, 248(sp)
    addi t0, t0, 1
    sd t0, 248(sp)
    j .W20
.W20_end:
    j .I116_end

.I116_else:
    li s7, 0
    li t0, 1
    sd t0, 256(sp)
.W21:
    ld t0, 256(sp)
    sub t0, s2, t0
    beqz t0, .W21_end
    # ===== par 7 (reverse) =====
    la t0, .P7_b1
    sd t0, 304(sp)
    la t0, .P7_b2
    sd t0, 312(sp)
    la t0, .P7_b3
    sd t0, 320(sp)
.P7_loop:
    ld t0, 320(sp)
    beqz t0, .P7_t2
    li s8, 3
    la s9, .P7_t2
    jr t0
.P7_t2:
    ld t0, 312(sp)
    beqz t0, .P7_t3
    li s8, 2
    la s9, .P7_t3
    jr t0
.P7_t3:
    ld t0, 304(sp)
    beqz t0, .P7_chk
    li s8, 1
    la s9, .P7_chk
    jr t0
.P7_chk:
    ld t0, 304(sp)
    ld t1, 312(sp)
    or t0, t0, t1
    ld t1, 320(sp)
    or t0, t0, t1
    bnez t0, .P7_loop
    j .P7_end

.P7_b1:
    li t0, 1
    SETM 304, 328, 264
.P7_b1_w:
    ld t0, 264(sp)
    sub t0, s2, t0
    beqz t0, .P7_b1_wend
    slli t0, s2, 3
    add t0, s1, t0
    ld t0, -8(t0)
    mul t0, t0, s4
    ld t1, 264(sp)
    add t0, t0, t1
    addi t0, t0, -6
    SETR 304, 328, s7
    ld t1, 264(sp)
    slli t0, t1, 3
    add t0, s1, t0
    ld t0, -8(t0)
    sub t0, t0, t1
    snez t0, t0
    add t0, t0, s2
    add t0, t0, s4
    addi t1, s1, 24
    SETA 304, 328, 336
    ld t0, 264(sp)
    addi t0, t0, 1
    SETM 304, 328, 264
    j .P7_b1_w
.P7_b1_wend:
    mv t0, s4
    li t1, 17
    FMOD
    SETR 304, 328, s4
    sd zero, 304(sp)
    jr s9

.P7_b2:
    addi t0, s2, -2
    SETR 312, 344, s5
    li t0, 1
    SETM 312, 344, 272
.P7_b2_w:
    ld t0, 272(sp)
    sub t0, s2, t0
    beqz t0, .P7_b2_wend
    sub t0, s2, s3
    li t1, 7
    FMOD
    SETR 312, 344, s6
    ld t0, 272(sp)
    addi t0, t0, 1
    SETM 312, 344, 272
    j .P7_b2_w
.P7_b2_wend:
    slli t0, s5, 1
    li t1, 3
    sub t0, t1, t0
    sub t0, t0, s7
    SETR 312, 344, s6
    li t0, 2
    sub t0, t0, s5
    li t1, 3
    mul t0, t0, t1
    SETR 312, 344, s3
    sd zero, 312(sp)
    jr s9

.P7_b3:
    li t0, 1
    SETM 320, 360, 280
.P7_b3_w:
    ld t0, 280(sp)
    sub t0, s2, t0
    beqz t0, .P7_b3_wend
    li t0, 8
    sub t0, t0, s6
    bnez t0, .P7_b3_else
    slli t0, s2, 3
    add t0, s1, t0
    ld t0, -8(t0)
    li t1, -4
    sub t0, t1, t0
    ld t1, 280(sp)
    slli t1, t1, 3
    add t1, s1, t1
    SETA 320, 360, 368
    j .P7_b3_ifend
.P7_b3_else:
    ld t0, 280(sp)
    slli t0, t0, 3
    add t0, s1, t0
    ld t0, 0(t0)
    sub t1, s6, s4
    sub t0, t0, t1
    SETR 320, 360, s6
    mv t0, s4
    li t1, 7
    FMOD
    SETR 320, 360, s4
.P7_b3_ifend:
    addi t0, s7, -9
    ld t1, 256(sp)
    add t0, t0, t1
    ld t1, 280(sp)
    sub t0, t0, t1
    sub t0, t0, s2
    li t1, 17
    FMOD
    SETR 320, 360, s5
    ld t0, 280(sp)
    addi t0, t0, 1
    SETM 320, 360, 280
    j .P7_b3_w
.P7_b3_wend:
    ld t1, 8(s1)
    sub t0, t1, s7
    snez t0, t0
    addi t0, t0, 9
    mul t0, t0, s4
    slt t0, t1, t0
    xori t0, t0, 1
    ld t1, 256(sp)
    add t0, t0, t1
    ld t2, 24(s1)
    add t0, t0, t2
    slli t1, t1, 3
    add t1, s1, t1
    ld t1, -8(t1)
    add t0, t0, t1
    sub t0, t0, s6
    add t0, t0, s4
    SETR 320, 360, s7
    ld t1, 256(sp)
    slli t0, t1, 3
    add t0, s1, t0
    ld t0, -8(t0)
    addi t0, t0, 8
    sub t0, t0, s7
    add t0, t0, t1
    SETR 320, 360, s6
    sd zero, 320(sp)
    jr s9

.P7_end:
    add t0, s5, s6
    addi t0, t0, 6
    ld t1, 256(sp)
    sub t1, s2, t1
    slli t1, t1, 3
    add t1, s1, t1
    sd t0, 0(t1)
    ld t0, 256(sp)
    addi t0, t0, 1
    sd t0, 256(sp)
    j .W21
.W21_end:
    add s5, s3, s4

.I116_end:
    li t3, 0
    li t4, 1
.Wq:
    addi t0, s2, 1
    sub t0, t0, t4
    beqz t0, .Wq_end
    slli t0, t4, 3
    add t0, s1, t0
    ld t0, -8(t0)
    li t1, 3
    mul t3, t3, t1
    add t3, t3, t0
    addi t4, t4, 1
    j .Wq
.Wq_end:
    mul t0, s6, s5
    slli t1, s5, 1
    addi t1, t1, -6
    sub t1, t1, t0
    addi t0, s6, -4
    seqz t0, t0
    sub t0, s5, t0
    li t2, 5
    sub t0, t2, t0
    sub t1, t1, t0
    li t0, 2
    sub t0, t0, s4
    sub t0, t0, t1
    add a0, t3, t0
    ld ra, 0(sp)
    ld s1, 8(sp)
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    addi sp, sp, 384
    ret
