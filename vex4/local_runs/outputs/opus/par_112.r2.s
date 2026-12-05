    .text

    .macro FDIV rd, rs1, rs2
    div t5, \rs1, \rs2
    rem t6, \rs1, \rs2
    beqz t6, .Lfd\@
    xor t6, t6, \rs2
    bgez t6, .Lfd\@
    addi t5, t5, -1
.Lfd\@:
    mv \rd, t5
    .endm

    .macro FMOD rd, rs1, rs2
    rem t5, \rs1, \rs2
    beqz t5, .Lfm\@
    xor t6, t5, \rs2
    bgez t6, .Lfm\@
    add t5, t5, \rs2
.Lfm\@:
    mv \rd, t5
    .endm

    .macro ARRN rd
    addi \rd, s3, -1
    slli \rd, \rd, 3
    add \rd, s2, \rd
    ld \rd, 0(\rd)
    .endm

    .macro STEP pcoff, retlbl
    addi s1, s1, -1
    bnez s1, .Lst\@
    la t0, .Lst\@
    sd t0, \pcoff(sp)
    j \retlbl
.Lst\@:
    .endm

# ---------------------------------------------------------------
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
    add t0, a1, a1
    li t1, 5
    sub t0, t1, t0
    bnez t0, .Lh1_else
    sub t3, t3, a1
    j .Lh1_end
.Lh1_else:
    add t0, t3, a1
    slt t1, t3, t0
    xori t1, t1, 1
    add t1, a0, t1
    sub t1, t1, a1
    addi t3, t1, 7
.Lh1_end:
    sub t0, a0, t3
    snez t0, t0
    sub t1, t3, t0
    sub a0, t1, t3
    ret

# ---------------------------------------------------------------
    .globl h2
h2:
    mul t0, a0, a1
    sub t0, a1, t0
    snez a0, t0
    ret

# ---------------------------------------------------------------
# frame: 0 ra, 8 s0, 16 s1, 24 s2, 32 s3, 40 k, 48 a, 56 b, 64 c, 72 d,
# 80 i1, 88 i2, 96 i3, 104 i4, 112 s, 120 q, 128 pc1, 136 pc2,
# 144 done1, 152 done2, 160 t1, 168 x1, 176 t2, 184 x2
    .globl solve
solve:
    addi sp, sp, -208
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s1, 16(sp)
    sd s2, 24(sp)
    sd s3, 32(sp)
    mv s2, a0
    mv s3, a1
    sd a2, 40(sp)
    sd zero, 48(sp)
    sd zero, 56(sp)
    sd zero, 64(sp)
    sd zero, 72(sp)
    sd zero, 80(sp)
    sd zero, 88(sp)
    sd zero, 96(sp)
    sd zero, 104(sp)
    sd zero, 112(sp)
    sd zero, 120(sp)

    # let a = k + (1 - k)
    ld t0, 40(sp)
    li t1, 1
    sub t1, t1, t0
    add t1, t0, t1
    sd t1, 48(sp)
    # let b = n + (n + k) * arr[4]
    ld t0, 40(sp)
    add t1, s3, t0
    ld t2, 24(s2)
    mul t1, t1, t2
    add t1, s3, t1
    sd t1, 56(sp)
    # let c = A + (5 + (B + 1))
    ld t0, 48(sp)
    addi t1, t0, 5
    slt t1, t1, t0
    xori t1, t1, 1
    ARRN t2
    ld t3, 40(sp)
    add t3, t2, t3
    slt t4, t2, t0
    xori t4, t4, 1
    slt t3, t3, t4
    xori t3, t3, 1
    addi t3, t3, 1
    addi t3, t3, 5
    add t1, t1, t3
    sd t1, 64(sp)
    # let d = n - n
    sub t0, s3, s3
    sd t0, 72(sp)
    # if (le(d,8) + b)
    ld t0, 56(sp)
    ld t1, 72(sp)
    li t2, 8
    slt t2, t2, t1
    add t0, t2, t0
    bnez t0, .Lmain_else

    # ================= par 1 (normal order) =================
    la t0, .LP1B1
    sd t0, 128(sp)
    la t0, .LP1B2
    sd t0, 136(sp)
    sd zero, 144(sp)
    sd zero, 152(sp)
.LP1_loop:
    ld t0, 144(sp)
    bnez t0, .LP1_r1
    li s1, 1
    ld t0, 128(sp)
    jr t0
.LP1_r1:
    ld t0, 152(sp)
    bnez t0, .LP1_r2
    li s1, 2
    ld t0, 136(sp)
    jr t0
.LP1_r2:
    ld t0, 144(sp)
    ld t1, 152(sp)
    and t0, t0, t1
    beqz t0, .LP1_loop
    j .LP1_done

    # ---- par1 branch 1 ----
.LP1B1:
    # arr[3] = b * n
    ld t0, 56(sp)
    mul t0, t0, s3
    sd t0, 160(sp)
    STEP 128, .LP1_r1
    ld t0, 160(sp)
    sd t0, 24(s2)
    STEP 128, .LP1_r1
    # let i1 = 1
    li t0, 1
    sd t0, 160(sp)
    STEP 128, .LP1_r1
    ld t0, 160(sp)
    sd t0, 80(sp)
    STEP 128, .LP1_r1
.LP1B1_w:
    ld t0, 80(sp)
    sub t0, s3, t0
    beqz t0, .LP1B1_wend
    # a = k - (7*a - 20)
    ld t0, 48(sp)
    li t1, 7
    mul t0, t1, t0
    addi t0, t0, -20
    ld t1, 40(sp)
    sub t0, t1, t0
    sd t0, 160(sp)
    STEP 128, .LP1_r1
    ld t0, 160(sp)
    sd t0, 48(sp)
    STEP 128, .LP1_r1
    # if (d - k)
    ld t0, 72(sp)
    ld t1, 40(sp)
    sub t0, t0, t1
    bnez t0, .LP1B1_e1
    # a = 6 - eq(k, arr[i1] + i1)
    ld t1, 80(sp)
    addi t2, t1, -1
    slli t2, t2, 3
    add t2, s2, t2
    ld t2, 0(t2)
    add t2, t2, t1
    ld t3, 40(sp)
    sub t2, t3, t2
    snez t2, t2
    li t3, 6
    sub t2, t3, t2
    sd t2, 160(sp)
    STEP 128, .LP1_r1
    ld t0, 160(sp)
    sd t0, 48(sp)
    STEP 128, .LP1_r1
    # b = arr[i1+1] + (h1(n, b) - c)
    mv a0, s3
    ld a1, 56(sp)
    call h1
    ld t0, 64(sp)
    sub a0, a0, t0
    ld t1, 80(sp)
    slli t1, t1, 3
    add t1, s2, t1
    ld t1, 0(t1)
    add a0, t1, a0
    sd a0, 160(sp)
    STEP 128, .LP1_r1
    ld t0, 160(sp)
    sd t0, 56(sp)
    STEP 128, .LP1_r1
    j .LP1B1_ie1
.LP1B1_e1:
    # a = lt(lt(c, arr[i1]), (c - arr[n]) - lt(k, d))
    ld t0, 64(sp)
    ld t1, 80(sp)
    addi t1, t1, -1
    slli t1, t1, 3
    add t1, s2, t1
    ld t1, 0(t1)
    slt t2, t0, t1
    xori t2, t2, 1
    ARRN t3
    sub t3, t0, t3
    ld t4, 40(sp)
    ld a2, 72(sp)
    slt a3, t4, a2
    xori a3, a3, 1
    sub t3, t3, a3
    slt t2, t2, t3
    xori t2, t2, 1
    sd t2, 160(sp)
    STEP 128, .LP1_r1
    ld t0, 160(sp)
    sd t0, 48(sp)
    STEP 128, .LP1_r1
.LP1B1_ie1:
    # i1 = i1 + 1
    ld t0, 80(sp)
    addi t0, t0, 1
    sd t0, 160(sp)
    STEP 128, .LP1_r1
    ld t0, 160(sp)
    sd t0, 80(sp)
    STEP 128, .LP1_r1
    j .LP1B1_w
.LP1B1_wend:
    # d = 1 - lt(n*a, a)
    ld t0, 48(sp)
    mul t1, s3, t0
    slt t1, t1, t0
    xori t1, t1, 1
    li t2, 1
    sub t1, t2, t1
    sd t1, 160(sp)
    STEP 128, .LP1_r1
    ld t0, 160(sp)
    sd t0, 72(sp)
    STEP 128, .LP1_r1
    # if (3 * (arr[n] * lt(a, c + 8)))
    ld t0, 48(sp)
    ld t1, 64(sp)
    addi t1, t1, 8
    slt t2, t0, t1
    xori t2, t2, 1
    ARRN t3
    mul t2, t3, t2
    li t3, 3
    mul t2, t3, t2
    bnez t2, .LP1B1_e2
    # a = fdiv(n + h1(n, n), eq(c, b - c))
    mv a0, s3
    mv a1, s3
    call h1
    add a0, s3, a0
    ld t0, 64(sp)
    ld t1, 56(sp)
    sub t1, t1, t0
    sub t1, t0, t1
    snez t1, t1
    FDIV a0, a0, t1
    sd a0, 160(sp)
    STEP 128, .LP1_r1
    ld t0, 160(sp)
    sd t0, 48(sp)
    STEP 128, .LP1_r1
    # k = k % 11
    ld t0, 40(sp)
    li t1, 11
    FMOD t0, t0, t1
    sd t0, 160(sp)
    STEP 128, .LP1_r1
    ld t0, 160(sp)
    sd t0, 40(sp)
    STEP 128, .LP1_r1
    j .LP1B1_end
.LP1B1_e2:
    # arr[2] = c - (n - eq((a + n) - c, a))
    ld t0, 64(sp)
    ld t1, 48(sp)
    add t2, t1, s3
    sub t2, t2, t0
    sub t2, t2, t1
    snez t2, t2
    sub t2, s3, t2
    sub t2, t0, t2
    sd t2, 160(sp)
    STEP 128, .LP1_r1
    ld t0, 160(sp)
    sd t0, 16(s2)
    STEP 128, .LP1_r1
    # arr[3] = fdiv(c, lt(d, n - arr[1]) - gt(fdiv(k, fmod(arr[n], n)), arr[3]))
    ld t0, 0(s2)
    sub t0, s3, t0
    ld t1, 72(sp)
    slt t1, t1, t0
    xori t1, t1, 1
    ARRN t2
    FMOD t2, t2, s3
    ld t3, 40(sp)
    FDIV t3, t3, t2
    ld t4, 16(s2)
    slt t3, t4, t3
    xori t3, t3, 1
    sub t1, t1, t3
    ld t0, 64(sp)
    FDIV t0, t0, t1
    sd t0, 160(sp)
    STEP 128, .LP1_r1
    ld t0, 160(sp)
    sd t0, 24(s2)
    STEP 128, .LP1_r1
.LP1B1_end:
    li t0, 1
    sd t0, 144(sp)
    j .LP1_r1

    # ---- par1 branch 2 ----
.LP1B2:
    # let i2 = 1
    li t0, 1
    sd t0, 176(sp)
    STEP 136, .LP1_r2
    ld t0, 176(sp)
    sd t0, 88(sp)
    STEP 136, .LP1_r2
.LP1B2_w:
    ld t0, 88(sp)
    sub t0, t0, s3
    beqz t0, .LP1B2_wend
    # if (n != d)
    ld t0, 72(sp)
    beq t0, s3, .LP1B2_e
    # b = i2 - 7
    ld t0, 88(sp)
    addi t0, t0, -7
    sd t0, 176(sp)
    STEP 136, .LP1_r2
    ld t0, 176(sp)
    sd t0, 56(sp)
    STEP 136, .LP1_r2
    # d = (gt(k, 8) - 8) * arr[n - i2]
    ld t0, 40(sp)
    li t1, 8
    slt t0, t1, t0
    xori t0, t0, 1
    addi t0, t0, -8
    ld t1, 88(sp)
    sub t1, s3, t1
    addi t1, t1, -1
    slli t1, t1, 3
    add t1, s2, t1
    ld t1, 0(t1)
    mul t0, t0, t1
    sd t0, 176(sp)
    STEP 136, .LP1_r2
    ld t0, 176(sp)
    sd t0, 72(sp)
    STEP 136, .LP1_r2
    j .LP1B2_ie
.LP1B2_e:
    # d = d % 23
    ld t0, 72(sp)
    li t1, 23
    FMOD t0, t0, t1
    sd t0, 176(sp)
    STEP 136, .LP1_r2
    ld t0, 176(sp)
    sd t0, 72(sp)
    STEP 136, .LP1_r2
    # arr[i2] = k - (4 - n)
    ld t0, 40(sp)
    li t1, 4
    sub t1, t1, s3
    sub t0, t0, t1
    sd t0, 176(sp)
    ld t1, 88(sp)
    sd t1, 184(sp)
    STEP 136, .LP1_r2
    ld t0, 176(sp)
    ld t1, 184(sp)
    slli t1, t1, 3
    add t1, s2, t1
    sd t0, 0(t1)
    STEP 136, .LP1_r2
    # arr[i2] = fdiv(a, arr[n])
    ARRN t1
    ld t0, 48(sp)
    FDIV t0, t0, t1
    sd t0, 176(sp)
    ld t1, 88(sp)
    sd t1, 184(sp)
    STEP 136, .LP1_r2
    ld t0, 176(sp)
    ld t1, 184(sp)
    slli t1, t1, 3
    add t1, s2, t1
    sd t0, 0(t1)
    STEP 136, .LP1_r2
.LP1B2_ie:
    # c = fmod((d - a) + arr[i2 + 1], 7)
    ld t0, 72(sp)
    ld t1, 48(sp)
    sub t0, t0, t1
    ld t1, 88(sp)
    slli t1, t1, 3
    add t1, s2, t1
    ld t1, 0(t1)
    add t0, t0, t1
    li t1, 7
    FMOD t0, t0, t1
    sd t0, 176(sp)
    STEP 136, .LP1_r2
    ld t0, 176(sp)
    sd t0, 64(sp)
    STEP 136, .LP1_r2
    # i2 = i2 + 1
    ld t0, 88(sp)
    addi t0, t0, 1
    sd t0, 176(sp)
    STEP 136, .LP1_r2
    ld t0, 176(sp)
    sd t0, 88(sp)
    STEP 136, .LP1_r2
    j .LP1B2_w
.LP1B2_wend:
    # arr[2] = arr[1] + b
    ld t0, 0(s2)
    ld t1, 56(sp)
    add t0, t0, t1
    sd t0, 176(sp)
    STEP 136, .LP1_r2
    ld t0, 176(sp)
    sd t0, 16(s2)
    STEP 136, .LP1_r2
    # b = eq(arr[3], h2(d, k) + c)
    ld a0, 72(sp)
    ld a1, 40(sp)
    call h2
    ld t0, 64(sp)
    add a0, a0, t0
    ld t1, 16(s2)
    sub a0, t1, a0
    snez a0, a0
    sd a0, 176(sp)
    STEP 136, .LP1_r2
    ld t0, 176(sp)
    sd t0, 56(sp)
    STEP 136, .LP1_r2
    li t0, 1
    sd t0, 152(sp)
    j .LP1_r2

.LP1_done:
    # arr[2] = fmod(arr[4], lt(fmod(arr[1] - 17, d), d))
    ld t0, 0(s2)
    addi t0, t0, -17
    ld t1, 72(sp)
    FMOD t0, t0, t1
    slt t0, t0, t1
    xori t0, t0, 1
    ld t2, 24(s2)
    FMOD t2, t2, t0
    sd t2, 16(s2)
    j .Lafter

    # ================= else of main if =================
.Lmain_else:
    # if (n + d)
    ld t0, 72(sp)
    add t0, s3, t0
    bnez t0, .LEM_e1
    # c = 7 * le(d, arr[n])
    ARRN t1
    ld t0, 72(sp)
    slt t2, t1, t0
    li t3, 7
    mul t2, t3, t2
    sd t2, 64(sp)
    # k = ne(5, a*n - c)
    ld t0, 48(sp)
    mul t0, t0, s3
    ld t1, 64(sp)
    sub t0, t0, t1
    addi t0, t0, -5
    seqz t0, t0
    sd t0, 40(sp)
    j .LEM_ie1
.LEM_e1:
    # if (lt(arr[1], c) + c)
    ld t0, 0(s2)
    ld t1, 64(sp)
    slt t2, t0, t1
    xori t2, t2, 1
    add t2, t2, t1
    bnez t2, .LEM_e2
    # arr[1] = 6 - d
    ld t0, 72(sp)
    li t1, 6
    sub t1, t1, t0
    sd t1, 8(s2)
    # c = fmod(k, lt(1, arr[n] * a))
    ARRN t0
    ld t1, 48(sp)
    mul t0, t0, t1
    li t2, 1
    slt t2, t2, t0
    xori t2, t2, 1
    ld t3, 40(sp)
    FMOD t3, t3, t2
    sd t3, 64(sp)
    j .LEM_ie1
.LEM_e2:
    # d = (d + k) * c + a
    ld t0, 72(sp)
    ld t1, 40(sp)
    add t0, t0, t1
    ld t1, 64(sp)
    mul t0, t0, t1
    ld t1, 48(sp)
    add t0, t0, t1
    sd t0, 72(sp)
    # a = 2 + (arr[4] + c * fdiv(a + (13 - d), a))
    ld t0, 48(sp)
    ld t1, 72(sp)
    li t2, 13
    sub t2, t2, t1
    add t2, t0, t2
    FDIV t2, t2, t0
    ld t3, 64(sp)
    mul t2, t3, t2
    ld t4, 24(s2)
    add t2, t4, t2
    addi t2, t2, 2
    sd t2, 48(sp)
.LEM_ie1:
    # b = b - eq(n, k)
    ld t0, 40(sp)
    sub t0, s3, t0
    snez t0, t0
    ld t1, 56(sp)
    sub t1, t1, t0
    sd t1, 56(sp)

    # ================= par 2 (reverse order) =================
    la t0, .LP2B1
    sd t0, 128(sp)
    la t0, .LP2B2
    sd t0, 136(sp)
    sd zero, 144(sp)
    sd zero, 152(sp)
.LP2_loop:
    ld t0, 152(sp)
    bnez t0, .LP2_r2
    li s1, 2
    ld t0, 136(sp)
    jr t0
.LP2_r2:
    ld t0, 144(sp)
    bnez t0, .LP2_r1
    li s1, 1
    ld t0, 128(sp)
    jr t0
.LP2_r1:
    ld t0, 144(sp)
    ld t1, 152(sp)
    and t0, t0, t1
    beqz t0, .LP2_loop
    j .Lafter

    # ---- par2 branch 1 ----
.LP2B1:
    # arr[0] = d - gt(k, c)
    ld t0, 40(sp)
    ld t1, 64(sp)
    slt t2, t1, t0
    xori t2, t2, 1
    ld t0, 72(sp)
    sub t0, t0, t2
    sd t0, 160(sp)
    STEP 128, .LP2_r1
    ld t0, 160(sp)
    sd t0, 0(s2)
    STEP 128, .LP2_r1
    # let i3 = 1
    li t0, 1
    sd t0, 160(sp)
    STEP 128, .LP2_r1
    ld t0, 160(sp)
    sd t0, 96(sp)
    STEP 128, .LP2_r1
.LP2B1_w:
    ld t0, 96(sp)
    sub t0, s3, t0
    beqz t0, .LP2B1_wend
    # b = arr[3] * (n - (ne(arr[1], i3) - c))
    ld t0, 0(s2)
    ld t1, 96(sp)
    sub t0, t0, t1
    seqz t0, t0
    ld t1, 64(sp)
    sub t0, t0, t1
    sub t0, s3, t0
    ld t1, 16(s2)
    mul t0, t1, t0
    sd t0, 160(sp)
    STEP 128, .LP2_r1
    ld t0, 160(sp)
    sd t0, 56(sp)
    STEP 128, .LP2_r1
    # i3 = i3 + 1
    ld t0, 96(sp)
    addi t0, t0, 1
    sd t0, 160(sp)
    STEP 128, .LP2_r1
    ld t0, 160(sp)
    sd t0, 96(sp)
    STEP 128, .LP2_r1
    j .LP2B1_w
.LP2B1_wend:
    # c = fmod(13, c)
    ld t1, 64(sp)
    li t0, 13
    FMOD t0, t0, t1
    sd t0, 160(sp)
    STEP 128, .LP2_r1
    ld t0, 160(sp)
    sd t0, 64(sp)
    STEP 128, .LP2_r1
    li t0, 1
    sd t0, 144(sp)
    j .LP2_r1

    # ---- par2 branch 2 ----
.LP2B2:
    # let i4 = 1
    li t0, 1
    sd t0, 176(sp)
    STEP 136, .LP2_r2
    ld t0, 176(sp)
    sd t0, 104(sp)
    STEP 136, .LP2_r2
.LP2B2_w:
    ld t0, 104(sp)
    sub t0, s3, t0
    beqz t0, .LP2B2_wend
    # d = lt(arr[n - i4], i4)
    ld t1, 104(sp)
    sub t0, s3, t1
    addi t0, t0, -1
    slli t0, t0, 3
    add t0, s2, t0
    ld t0, 0(t0)
    slt t0, t0, t1
    xori t0, t0, 1
    sd t0, 176(sp)
    STEP 136, .LP2_r2
    ld t0, 176(sp)
    sd t0, 72(sp)
    STEP 136, .LP2_r2
    # if (fdiv(a - fmod(b, 1), 9 - (c + n)) * (arr[n] - 1))
    ld t0, 56(sp)
    li t1, 1
    FMOD t0, t0, t1
    ld t1, 48(sp)
    sub t0, t1, t0
    ld t2, 64(sp)
    add t2, t2, s3
    li t3, 9
    sub t2, t3, t2
    FDIV t0, t0, t2
    ARRN t1
    addi t1, t1, -1
    mul t0, t0, t1
    bnez t0, .LP2B2_e
    # arr[i4] = d + fdiv(c, h1(a, n) + arr[i4])
    ld a0, 48(sp)
    mv a1, s3
    call h1
    ld t1, 104(sp)
    addi t1, t1, -1
    slli t1, t1, 3
    add t1, s2, t1
    ld t1, 0(t1)
    add a0, a0, t1
    ld t0, 64(sp)
    FDIV t0, t0, a0
    ld t1, 72(sp)
    add t0, t1, t0
    sd t0, 176(sp)
    ld t1, 104(sp)
    sd t1, 184(sp)
    STEP 136, .LP2_r2
    ld t0, 176(sp)
    ld t1, 184(sp)
    slli t1, t1, 3
    add t1, s2, t1
    sd t0, 0(t1)
    STEP 136, .LP2_r2
    # d = i4 - ((k + 6) * le(C, B))
    ld t0, 64(sp)
    li t1, 3
    slt t0, t0, t1
    ld t1, 104(sp)
    slli t1, t1, 3
    add t1, s2, t1
    ld t1, 0(t1)
    FMOD t0, t0, t1
    ld t1, 104(sp)
    ld t2, 48(sp)
    mul t2, t2, t1
    sub t2, s3, t2
    addi t3, t1, -1
    slli t3, t3, 3
    add t3, s2, t3
    ld t3, 0(t3)
    FMOD t3, t3, t2
    FMOD t3, t3, t1
    slt t3, t0, t3
    ld t0, 40(sp)
    addi t0, t0, 6
    mul t0, t0, t3
    ld t1, 104(sp)
    sub t0, t1, t0
    sd t0, 176(sp)
    STEP 136, .LP2_r2
    ld t0, 176(sp)
    sd t0, 72(sp)
    STEP 136, .LP2_r2
    j .LP2B2_ie
.LP2B2_e:
    # arr[i4] = (1 + c) + (arr[n] - 2c)
    ld t0, 64(sp)
    ARRN t1
    add t2, t0, t0
    sub t1, t1, t2
    addi t0, t0, 1
    add t0, t0, t1
    sd t0, 176(sp)
    ld t1, 104(sp)
    sd t1, 184(sp)
    STEP 136, .LP2_r2
    ld t0, 176(sp)
    ld t1, 184(sp)
    slli t1, t1, 3
    add t1, s2, t1
    sd t0, 0(t1)
    STEP 136, .LP2_r2
    # d = b * eq(1, c)
    ld t0, 64(sp)
    addi t0, t0, -1
    snez t0, t0
    ld t1, 56(sp)
    mul t0, t1, t0
    sd t0, 176(sp)
    STEP 136, .LP2_r2
    ld t0, 176(sp)
    sd t0, 72(sp)
    STEP 136, .LP2_r2
    # c = c % 11
    ld t0, 64(sp)
    li t1, 11
    FMOD t0, t0, t1
    sd t0, 176(sp)
    STEP 136, .LP2_r2
    ld t0, 176(sp)
    sd t0, 64(sp)
    STEP 136, .LP2_r2
.LP2B2_ie:
    # i4 = i4 + 1
    ld t0, 104(sp)
    addi t0, t0, 1
    sd t0, 176(sp)
    STEP 136, .LP2_r2
    ld t0, 176(sp)
    sd t0, 104(sp)
    STEP 136, .LP2_r2
    j .LP2B2_w
.LP2B2_wend:
    # c = c + (a - 1)
    ld t0, 64(sp)
    ld t1, 48(sp)
    addi t1, t1, -1
    add t0, t0, t1
    sd t0, 176(sp)
    STEP 136, .LP2_r2
    ld t0, 176(sp)
    sd t0, 64(sp)
    STEP 136, .LP2_r2
    li t0, 1
    sd t0, 152(sp)
    j .LP2_r2

    # ================= tail =================
.Lafter:
    sd zero, 112(sp)
    li t0, 1
    sd t0, 120(sp)
.Lfl:
    ld t0, 120(sp)
    addi t1, s3, 1
    sub t1, t1, t0
    beqz t1, .Lfl_end
    ld t2, 112(sp)
    li t3, 3
    mul t2, t2, t3
    addi t4, t0, -1
    slli t4, t4, 3
    add t4, s2, t4
    ld t4, 0(t4)
    add t2, t2, t4
    sd t2, 112(sp)
    addi t0, t0, 1
    sd t0, 120(sp)
    j .Lfl
.Lfl_end:
    ld t0, 72(sp)
    ld t1, 40(sp)
    mul t0, t0, t1
    ld t1, 64(sp)
    add t0, t1, t0
    ld t1, 112(sp)
    add a0, t1, t0
    ld ra, 0(sp)
    ld s0, 8(sp)
    ld s1, 16(sp)
    ld s2, 24(sp)
    ld s3, 32(sp)
    addi sp, sp, 208
    ret
