    .text

    .equ I1, 104
    .equ I2, 112
    .equ I3, 120
    .equ I4, 128
    .equ I5, 136
    .equ I6, 144
    .equ I7, 152
    .equ I8, 160
    .equ I9, 168
    .equ I10, 176
    .equ I11, 184
    .equ I12, 192
    .equ I13, 200
    .equ I14, 208
    .equ I15, 216
    .equ I16, 224
    .equ I17, 232
    .equ I18, 240
    .equ I19, 248
    .equ I20, 256
    .equ I21, 264
    .equ I22, 272
    .equ I23, 280
    .equ VS, 288
    .equ VQ, 296
    .equ RES1, 304
    .equ RES2, 312
    .equ RES3, 320
    .equ DONE1, 328
    .equ DONE2, 336
    .equ DONE3, 344
    .equ TV1, 352
    .equ TI1, 360
    .equ TV2, 368
    .equ TI2, 376
    .equ TV3, 384
    .equ TI3, 392

    .macro VSTEP res, back
    addi s8, s8, -1
    bnez s8, 1f
    lla t0, 1f
    sd t0, \res(sp)
    j \back
1:
    .endm

# ---------------------------------------------------------------
# floor modulo: a0 = a0 mod a1 (floor); clobbers t6, a0
    .align 2
vex_mod:
    rem t6, a0, a1
    beqz t6, .Lvm_done
    xor a0, t6, a1
    bgez a0, .Lvm_done
    add t6, t6, a1
.Lvm_done:
    mv a0, t6
    ret

# ---------------------------------------------------------------
    .align 2
    .globl h1
h1:
    li t0, 7
    sub t0, t0, a1
    mul t0, a0, t0
    add t0, a0, t0
    addi t1, a0, 8
    add t1, t1, t0
    li t2, 10
    mul t1, t1, t2
    bnez t1, .Lh1_else
    add t0, a0, a0
    j .Lh1_end
.Lh1_else:
    sub t1, a0, a1
    seqz t1, t1
    add t2, t0, a1
    slt t2, a0, t2
    xori t2, t2, 1
    slt t3, t2, t1
    xori t3, t3, 1
    addi t4, a1, 6
    add t4, a0, t4
    sub t5, a1, a0
    snez t5, t5
    add t5, t0, t5
    mul t4, t4, t5
    slt t4, t4, a0
    sub t4, a1, t4
    snez t4, t4
    slt t0, t4, t3
.Lh1_end:
    slt a0, t0, a0
    xori a0, a0, 1
    ret

# ---------------------------------------------------------------
    .align 2
    .globl h2
h2:
    sub t0, a0, a1
    addi t0, t0, 4
    bnez t0, .Lh2_else
    li t1, -5
    j .Lh2_end
.Lh2_else:
    snez t2, a0
    add t2, t2, a0
    li t1, 10
    sub t1, t1, t2
.Lh2_end:
    sub a0, a0, t1
    addi a0, a0, 7
    ret

# ---------------------------------------------------------------
    .align 2
    .globl solve
solve:
    addi sp, sp, -400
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
    mv s1, a0
    mv s2, a1
    mv s7, a2

    # a = n - (R2 - 7)
    ld t0, 8(s1)
    addi t0, t0, -7
    sub s3, s2, t0
    # b = k - 4
    addi s4, s7, -4
    # c
    slli t0, s2, 3
    add t0, s1, t0
    ld t0, -8(t0)
    slli t1, t0, 1
    add t1, t1, s7
    add t1, t1, s2
    add t2, s3, s4
    slt t1, t2, t1
    sub t1, t1, s2
    seqz t1, t1
    add s5, t0, t1
    # d = 6 + k
    addi s6, s7, 6
    # if (d - R(n))
    slli t0, s2, 3
    add t0, s1, t0
    ld t0, -8(t0)
    sub t0, s6, t0
    bnez t0, L_else1
    # arr[1] = GT(4, 7*R2) - (h2(a,b) + a)
    mv a0, s3
    mv a1, s4
    call h2
    add t1, a0, s3
    ld t0, 8(s1)
    li t2, 7
    mul t0, t0, t2
    li t2, 4
    slt t0, t0, t2
    xori t0, t0, 1
    sub t0, t0, t1
    sd t0, 8(s1)
    # c = b + ((R2 + d) * (n - R2) + k)
    ld t0, 8(s1)
    add t1, t0, s6
    sub t2, s2, t0
    mul t1, t1, t2
    add t1, t1, s7
    add s5, s4, t1
    j L_after1

L_else1:
    addi t0, s2, 9
    bnez t0, L_else2
    li t0, 1
    sd t0, I1(sp)
L_w1:
    ld t0, I1(sp)
    sub t0, t0, s2
    beqz t0, L_w1_end
    # cond b + (R3 - d)
    ld t0, 16(s1)
    sub t0, t0, s6
    add t0, s4, t0
    bnez t0, L_if122_else

    # ===== par A (reversed, 3 branches) =====
    lla t0, PA_b1
    sd t0, RES1(sp)
    lla t0, PA_b2
    sd t0, RES2(sp)
    lla t0, PA_b3
    sd t0, RES3(sp)
    sd zero, DONE1(sp)
    sd zero, DONE2(sp)
    sd zero, DONE3(sp)
PA_loop:
    ld t0, DONE3(sp)
    bnez t0, PA_back3
    li s8, 3
    ld t0, RES3(sp)
    jr t0
PA_back3:
    ld t0, DONE2(sp)
    bnez t0, PA_back2
    li s8, 2
    ld t0, RES2(sp)
    jr t0
PA_back2:
    ld t0, DONE1(sp)
    bnez t0, PA_back1
    li s8, 1
    ld t0, RES1(sp)
    jr t0
PA_back1:
    ld t0, DONE1(sp)
    ld t1, DONE2(sp)
    and t0, t0, t1
    ld t1, DONE3(sp)
    and t0, t0, t1
    beqz t0, PA_loop
    j PA_end

PA_b1:
    ld t1, I1(sp)
    slli t2, t1, 3
    add t2, s1, t2
    ld t3, -8(t2)
    ld t4, 0(t2)
    mul t4, s5, t4
    sub t4, s4, t4
    snez t4, t4
    add t4, t4, s5
    addi t4, t4, 4
    slli t4, t4, 2
    sub t3, t3, s4
    sub t3, t3, s7
    add t3, t3, t4
    sd t3, TV1(sp)
    VSTEP RES1, PA_back1
    ld t3, TV1(sp)
    sd t3, 0(s1)
    VSTEP RES1, PA_back1
    VSTEP RES1, PA_back1
    li t0, 1
    sd t0, I2(sp)
    VSTEP RES1, PA_back1
PA_b1_w:
    ld t0, I2(sp)
    sub t0, s2, t0
    beqz t0, PA_b1_wend
    addi t1, s3, 4
    ld t2, I2(sp)
    mul a1, t1, t2
    li a0, 11
    call vex_mod
    sd a0, TV1(sp)
    VSTEP RES1, PA_back1
    ld s5, TV1(sp)
    VSTEP RES1, PA_back1
    ld t1, I2(sp)
    addi t1, t1, 1
    sd t1, TV1(sp)
    VSTEP RES1, PA_back1
    ld t1, TV1(sp)
    sd t1, I2(sp)
    VSTEP RES1, PA_back1
    j PA_b1_w
PA_b1_wend:
    VSTEP RES1, PA_back1
    li s6, 2
    VSTEP RES1, PA_back1
    li t1, 1
    sub t1, t1, s2
    sub t1, s7, t1
    seqz t1, t1
    sd t1, TV1(sp)
    VSTEP RES1, PA_back1
    ld t1, TV1(sp)
    sd t1, 24(s1)
    VSTEP RES1, PA_back1
    li t0, 1
    sd t0, DONE1(sp)
    j PA_back1

PA_b2:
    addi a0, s5, 9
    add a0, a0, s3
    li a1, 11
    call vex_mod
    sd a0, TV2(sp)
    VSTEP RES2, PA_back2
    ld s5, TV2(sp)
    VSTEP RES2, PA_back2
    VSTEP RES2, PA_back2
    li t0, 1
    sd t0, I3(sp)
    VSTEP RES2, PA_back2
PA_b2_w:
    ld t0, I3(sp)
    sub t0, s2, t0
    beqz t0, PA_b2_wend
    ld t1, 16(s1)
    sub t1, s5, t1
    sd t1, TV2(sp)
    ld t2, I3(sp)
    sd t2, TI2(sp)
    VSTEP RES2, PA_back2
    ld t1, TV2(sp)
    ld t2, TI2(sp)
    slli t2, t2, 3
    add t2, s1, t2
    sd t1, 0(t2)
    VSTEP RES2, PA_back2
    ld t1, I3(sp)
    addi t1, t1, 1
    sd t1, TV2(sp)
    VSTEP RES2, PA_back2
    ld t1, TV2(sp)
    sd t1, I3(sp)
    VSTEP RES2, PA_back2
    j PA_b2_w
PA_b2_wend:
    ld t1, I1(sp)
    slti t1, t1, 5
    xori t1, t1, 1
    sd t1, TV2(sp)
    VSTEP RES2, PA_back2
    ld s4, TV2(sp)
    VSTEP RES2, PA_back2
    ld t1, I1(sp)
    add t2, t1, s3
    mul a0, t2, t1
    li a1, 13
    call vex_mod
    sd a0, TV2(sp)
    VSTEP RES2, PA_back2
    ld s5, TV2(sp)
    VSTEP RES2, PA_back2
    li t0, 1
    sd t0, DONE2(sp)
    j PA_back2

PA_b3:
    VSTEP RES3, PA_back3
    li t0, 1
    sd t0, I4(sp)
    VSTEP RES3, PA_back3
PA_b3_w:
    ld t0, I4(sp)
    sub t0, s2, t0
    beqz t0, PA_b3_wend
    ld t1, I4(sp)
    slli t1, t1, 3
    add t1, s1, t1
    ld t1, -8(t1)
    li t2, 8
    slt t1, t2, t1
    xori t1, t1, 1
    addi t1, t1, 4
    sd t1, TV3(sp)
    VSTEP RES3, PA_back3
    ld t1, TV3(sp)
    sd t1, 16(s1)
    VSTEP RES3, PA_back3
    ld t1, I4(sp)
    slli t1, t1, 3
    add t1, s1, t1
    ld a0, -8(t1)
    addi a0, a0, -2
    li a1, 17
    call vex_mod
    sd a0, TV3(sp)
    VSTEP RES3, PA_back3
    ld s4, TV3(sp)
    VSTEP RES3, PA_back3
    ld t1, I4(sp)
    addi t1, t1, 1
    sd t1, TV3(sp)
    VSTEP RES3, PA_back3
    ld t1, TV3(sp)
    sd t1, I4(sp)
    VSTEP RES3, PA_back3
    j PA_b3_w
PA_b3_wend:
    add t1, s6, s6
    mul t1, s7, t1
    addi t1, t1, 4
    sd t1, TV3(sp)
    VSTEP RES3, PA_back3
    ld s6, TV3(sp)
    VSTEP RES3, PA_back3
    li t0, 1
    sd t0, DONE3(sp)
    j PA_back3
PA_end:
    # a = GT(R(i1) - i1, k)
    ld t1, I1(sp)
    slli t0, t1, 3
    add t0, s1, t0
    ld t0, -8(t0)
    sub t0, t0, t1
    slt t0, s7, t0
    xori s3, t0, 1
    j L_if122_end

L_if122_else:
    mv a0, s5
    li a1, 23
    call vex_mod
    mv s5, a0
    ld t1, I1(sp)
    slli t0, t1, 3
    add t0, s1, t0
    ld t0, -8(t0)
    addi t2, s2, 3
    sub t0, t0, t2
    bnez t0, L_if158_else
    mul a0, s3, s2
    li a1, 17
    call vex_mod
    mv s5, a0
    j L_if122_end
L_if158_else:
    slli t0, s2, 3
    add t0, s1, t0
    ld t0, -8(t0)
    li t2, 3
    mul t0, t0, t2
    ld t1, I1(sp)
    sub t1, s2, t1
    slli t1, t1, 3
    add t1, s1, t1
    sd t0, 0(t1)
L_if122_end:
    # a = d + LE(d*d, 6)
    mul t0, s6, s6
    li t1, 6
    slt t0, t1, t0
    add s3, s6, t0

    # ===== par B (reversed, 2 branches) =====
    lla t0, PB_b1
    sd t0, RES1(sp)
    lla t0, PB_b2
    sd t0, RES2(sp)
    sd zero, DONE1(sp)
    sd zero, DONE2(sp)
PB_loop:
    ld t0, DONE2(sp)
    bnez t0, PB_back2
    li s8, 2
    ld t0, RES2(sp)
    jr t0
PB_back2:
    ld t0, DONE1(sp)
    bnez t0, PB_back1
    li s8, 1
    ld t0, RES1(sp)
    jr t0
PB_back1:
    ld t0, DONE1(sp)
    ld t1, DONE2(sp)
    and t0, t0, t1
    beqz t0, PB_loop
    j PB_end

PB_b1:
    VSTEP RES1, PB_back1
    li t0, 1
    sd t0, I5(sp)
    VSTEP RES1, PB_back1
PB_b1_w:
    ld t0, I5(sp)
    sub t0, s2, t0
    beqz t0, PB_b1_wend
    # b = d + (9 - b)
    li t1, 9
    sub t1, t1, s4
    add t1, s6, t1
    sd t1, TV1(sp)
    VSTEP RES1, PB_back1
    ld s4, TV1(sp)
    VSTEP RES1, PB_back1
    # b = R(n) + LT(6, h2(c,k) + i5)
    mv a0, s5
    mv a1, s7
    call h2
    ld t1, I5(sp)
    add t1, a0, t1
    li t2, 6
    slt t1, t2, t1
    xori t1, t1, 1
    slli t2, s2, 3
    add t2, s1, t2
    ld t2, -8(t2)
    add t1, t2, t1
    sd t1, TV1(sp)
    VSTEP RES1, PB_back1
    ld s4, TV1(sp)
    VSTEP RES1, PB_back1
    # k = i5 + h2(i5, 3) - 8
    ld a0, I5(sp)
    li a1, 3
    call h2
    ld t1, I5(sp)
    add t1, t1, a0
    addi t1, t1, -8
    sd t1, TV1(sp)
    VSTEP RES1, PB_back1
    ld s7, TV1(sp)
    VSTEP RES1, PB_back1
    # arr[i5] = GT(h2(n,d), n)
    mv a0, s2
    mv a1, s6
    call h2
    slt t1, s2, a0
    xori t1, t1, 1
    sd t1, TV1(sp)
    ld t2, I5(sp)
    sd t2, TI1(sp)
    VSTEP RES1, PB_back1
    ld t1, TV1(sp)
    ld t2, TI1(sp)
    slli t2, t2, 3
    add t2, s1, t2
    sd t1, 0(t2)
    VSTEP RES1, PB_back1
    ld t1, I5(sp)
    addi t1, t1, 1
    sd t1, TV1(sp)
    VSTEP RES1, PB_back1
    ld t1, TV1(sp)
    sd t1, I5(sp)
    VSTEP RES1, PB_back1
    j PB_b1_w
PB_b1_wend:
    # arr[i1] = i1 - EQ(NE(a,2) + k, d*h1(a,n))
    mv a0, s3
    mv a1, s2
    call h1
    mul t1, s6, a0
    addi t2, s3, -2
    seqz t2, t2
    add t2, t2, s7
    sub t1, t2, t1
    snez t1, t1
    ld t2, I1(sp)
    sub t1, t2, t1
    sd t1, TV1(sp)
    sd t2, TI1(sp)
    VSTEP RES1, PB_back1
    ld t1, TV1(sp)
    ld t2, TI1(sp)
    slli t2, t2, 3
    add t2, s1, t2
    sd t1, 0(t2)
    VSTEP RES1, PB_back1
    # k = (c + d) mod 17
    add a0, s5, s6
    li a1, 17
    call vex_mod
    sd a0, TV1(sp)
    VSTEP RES1, PB_back1
    ld s7, TV1(sp)
    VSTEP RES1, PB_back1
    # c = d + (EQ(k,b) + 6)
    sub t1, s7, s4
    snez t1, t1
    addi t1, t1, 6
    add t1, s6, t1
    sd t1, TV1(sp)
    VSTEP RES1, PB_back1
    ld s5, TV1(sp)
    VSTEP RES1, PB_back1
    li t0, 1
    sd t0, DONE1(sp)
    j PB_back1

PB_b2:
    VSTEP RES2, PB_back2
    li t0, 1
    sd t0, I6(sp)
    VSTEP RES2, PB_back2
PB_b2_w:
    ld t0, I6(sp)
    sub t0, s2, t0
    beqz t0, PB_b2_wend
    # cond d + k*R(i6)
    ld t1, I6(sp)
    slli t1, t1, 3
    add t1, s1, t1
    ld t1, -8(t1)
    mul t1, s7, t1
    add t1, s6, t1
    bnez t1, PB_b2_if1_else
    # arr[n - i6] = c - 3
    addi t1, s5, -3
    sd t1, TV2(sp)
    ld t2, I6(sp)
    sub t2, s2, t2
    sd t2, TI2(sp)
    VSTEP RES2, PB_back2
    ld t1, TV2(sp)
    ld t2, TI2(sp)
    slli t2, t2, 3
    add t2, s1, t2
    sd t1, 0(t2)
    VSTEP RES2, PB_back2
    j PB_b2_if1_end
PB_b2_if1_else:
    # c = (k - NE(a,4) - i6) mod 13
    addi t1, s3, -4
    seqz t1, t1
    sub a0, s7, t1
    ld t2, I6(sp)
    sub a0, a0, t2
    li a1, 13
    call vex_mod
    sd a0, TV2(sp)
    VSTEP RES2, PB_back2
    ld s5, TV2(sp)
    VSTEP RES2, PB_back2
PB_b2_if1_end:
    # cond b - (G + R(n - i6))
    slli t1, s2, 3
    add t1, s1, t1
    ld t1, -8(t1)
    add t1, s7, t1
    ld t2, I1(sp)
    sub t1, t2, t1
    add t1, t1, s3
    addi t1, t1, 7
    ld t2, I6(sp)
    slli t2, t2, 3
    add t2, s1, t2
    ld t3, 0(t2)
    slti t3, t3, 3
    xori t3, t3, 1
    mul t1, t1, t3
    ld t2, I6(sp)
    sub t2, s2, t2
    slli t2, t2, 3
    add t2, s1, t2
    ld t2, -8(t2)
    add t1, t1, t2
    sub t1, s4, t1
    bnez t1, PB_b2_if2_else
    # a = a mod 23
    mv a0, s3
    li a1, 23
    call vex_mod
    sd a0, TV2(sp)
    VSTEP RES2, PB_back2
    ld s3, TV2(sp)
    VSTEP RES2, PB_back2
    # b = 8
    VSTEP RES2, PB_back2
    li s4, 8
    VSTEP RES2, PB_back2
    j PB_b2_if2_end
PB_b2_if2_else:
    # c = EQ(GT(b,a), i1 + a)
    slt t1, s3, s4
    xori t1, t1, 1
    ld t2, I1(sp)
    add t2, t2, s3
    sub t1, t1, t2
    snez t1, t1
    sd t1, TV2(sp)
    VSTEP RES2, PB_back2
    ld s5, TV2(sp)
    VSTEP RES2, PB_back2
    # b = 6 - NE(LT(n - c, R(i6)), n)
    ld t1, I6(sp)
    slli t1, t1, 3
    add t1, s1, t1
    ld t1, -8(t1)
    sub t2, s2, s5
    slt t2, t2, t1
    xori t2, t2, 1
    sub t2, t2, s2
    seqz t2, t2
    li t1, 6
    sub t1, t1, t2
    sd t1, TV2(sp)
    VSTEP RES2, PB_back2
    ld s4, TV2(sp)
    VSTEP RES2, PB_back2
PB_b2_if2_end:
    ld t1, I6(sp)
    addi t1, t1, 1
    sd t1, TV2(sp)
    VSTEP RES2, PB_back2
    ld t1, TV2(sp)
    sd t1, I6(sp)
    VSTEP RES2, PB_back2
    j PB_b2_w
PB_b2_wend:
    # cond k - a*d
    mul t1, s3, s6
    sub t1, s7, t1
    bnez t1, PB_b2_if3_else
    # b = 1 - ((i1 - (8 - k)) + LE(R(n - i1), 8) + 6)
    ld t2, I1(sp)
    sub t3, s2, t2
    slli t3, t3, 3
    add t3, s1, t3
    ld t3, -8(t3)
    li t4, 8
    slt t3, t4, t3
    addi t3, t3, 6
    li t4, 8
    sub t4, t4, s7
    sub t4, t2, t4
    add t4, t4, t3
    li t1, 1
    sub t1, t1, t4
    sd t1, TV2(sp)
    VSTEP RES2, PB_back2
    ld s4, TV2(sp)
    VSTEP RES2, PB_back2
    # arr[i1] = LE(R(n - i1)*d + 4 + i1, i1 - R(i1))
    ld t2, I1(sp)
    sub t3, s2, t2
    slli t3, t3, 3
    add t3, s1, t3
    ld t3, -8(t3)
    mul t3, t3, s6
    addi t3, t3, 4
    add t3, t3, t2
    slli t4, t2, 3
    add t4, s1, t4
    ld t4, -8(t4)
    sub t4, t2, t4
    slt t3, t4, t3
    sd t3, TV2(sp)
    sd t2, TI2(sp)
    VSTEP RES2, PB_back2
    ld t1, TV2(sp)
    ld t2, TI2(sp)
    slli t2, t2, 3
    add t2, s1, t2
    sd t1, 0(t2)
    VSTEP RES2, PB_back2
    j PB_b2_if3_end
PB_b2_if3_else:
    # arr[2] = LE(2, d - 7)
    addi t1, s6, -7
    li t2, 2
    slt t1, t1, t2
    sd t1, TV2(sp)
    VSTEP RES2, PB_back2
    ld t1, TV2(sp)
    sd t1, 16(s1)
    VSTEP RES2, PB_back2
    # arr[2] = 2 * R(n)
    slli t1, s2, 3
    add t1, s1, t1
    ld t1, -8(t1)
    slli t1, t1, 1
    sd t1, TV2(sp)
    VSTEP RES2, PB_back2
    ld t1, TV2(sp)
    sd t1, 16(s1)
    VSTEP RES2, PB_back2
PB_b2_if3_end:
    # cond 5 - R(i1) - R(n)
    ld t2, I1(sp)
    slli t2, t2, 3
    add t2, s1, t2
    ld t2, -8(t2)
    slli t3, s2, 3
    add t3, s1, t3
    ld t3, -8(t3)
    li t1, 5
    sub t1, t1, t2
    sub t1, t1, t3
    bnez t1, PB_b2_if4_else
    addi t1, s6, 9
    sd t1, TV2(sp)
    VSTEP RES2, PB_back2
    ld s3, TV2(sp)
    VSTEP RES2, PB_back2
    j PB_b2_if4_end
PB_b2_if4_else:
    # d = h2(k, a) + EQ(i1, 0)
    mv a0, s7
    mv a1, s3
    call h2
    ld t1, I1(sp)
    snez t1, t1
    add t1, a0, t1
    sd t1, TV2(sp)
    VSTEP RES2, PB_back2
    ld s6, TV2(sp)
    VSTEP RES2, PB_back2
    # d = d mod 23
    mv a0, s6
    li a1, 23
    call vex_mod
    sd a0, TV2(sp)
    VSTEP RES2, PB_back2
    ld s6, TV2(sp)
    VSTEP RES2, PB_back2
    # arr[i1] = EQ(R(i1) + R(n), d)
    ld t2, I1(sp)
    slli t3, t2, 3
    add t3, s1, t3
    ld t3, -8(t3)
    slli t4, s2, 3
    add t4, s1, t4
    ld t4, -8(t4)
    add t3, t3, t4
    sub t3, t3, s6
    snez t3, t3
    sd t3, TV2(sp)
    sd t2, TI2(sp)
    VSTEP RES2, PB_back2
    ld t1, TV2(sp)
    ld t2, TI2(sp)
    slli t2, t2, 3
    add t2, s1, t2
    sd t1, 0(t2)
    VSTEP RES2, PB_back2
PB_b2_if4_end:
    li t0, 1
    sd t0, DONE2(sp)
    j PB_back2
PB_end:
    ld t0, I1(sp)
    addi t0, t0, 1
    sd t0, I1(sp)
    j L_w1
L_w1_end:
    j L_after1

L_else2:
    li t0, 10
    sub t0, t0, s2
    bnez t0, L_if220_else
    li t0, 1
    sd t0, I7(sp)
L_w7:
    ld t0, I7(sp)
    sub t0, t0, s2
    beqz t0, L_w7_end
    # a = 2 + (R(n-i7) - (R(n) - R(n-i7) + 1))
    ld t1, I7(sp)
    sub t1, s2, t1
    slli t1, t1, 3
    add t1, s1, t1
    ld t1, -8(t1)
    slli t2, s2, 3
    add t2, s1, t2
    ld t2, -8(t2)
    sub t2, t2, t1
    addi t2, t2, 1
    sub t2, t1, t2
    addi s3, t2, 2
    # cond GT(R(n-i7), (k - GT(R(i7),1)) * (k - c))
    ld t1, I7(sp)
    slli t1, t1, 3
    add t1, s1, t1
    ld t1, -8(t1)
    li t2, 1
    slt t1, t2, t1
    xori t1, t1, 1
    sub t1, s7, t1
    sub t2, s7, s5
    mul t1, t1, t2
    ld t2, I7(sp)
    sub t2, s2, t2
    slli t2, t2, 3
    add t2, s1, t2
    ld t2, -8(t2)
    slt t1, t1, t2
    xori t1, t1, 1
    bnez t1, L_if224_else

    # ===== par C (normal order, 2 branches) =====
    lla t0, PC_b1
    sd t0, RES1(sp)
    lla t0, PC_b2
    sd t0, RES2(sp)
    sd zero, DONE1(sp)
    sd zero, DONE2(sp)
PC_loop:
    ld t0, DONE1(sp)
    bnez t0, PC_back1
    li s8, 1
    ld t0, RES1(sp)
    jr t0
PC_back1:
    ld t0, DONE2(sp)
    bnez t0, PC_back2
    li s8, 2
    ld t0, RES2(sp)
    jr t0
PC_back2:
    ld t0, DONE1(sp)
    ld t1, DONE2(sp)
    and t0, t0, t1
    beqz t0, PC_loop
    j PC_end

PC_b1:
    VSTEP RES1, PC_back1
    li t0, 1
    sd t0, I8(sp)
    VSTEP RES1, PC_back1
PC_b1_w:
    ld t0, I8(sp)
    sub t0, s2, t0
    beqz t0, PC_b1_wend
    # k = (5k + R(i8)) - R(n - i8)
    ld t1, I8(sp)
    slli t2, t1, 3
    add t2, s1, t2
    ld t2, -8(t2)
    sub t3, s2, t1
    slli t3, t3, 3
    add t3, s1, t3
    ld t3, -8(t3)
    li t4, 5
    mul t4, s7, t4
    add t4, t4, t2
    sub t4, t4, t3
    sd t4, TV1(sp)
    VSTEP RES1, PC_back1
    ld s7, TV1(sp)
    VSTEP RES1, PC_back1
    # cond k + i7 - R(i8)
    ld t1, I8(sp)
    slli t2, t1, 3
    add t2, s1, t2
    ld t2, -8(t2)
    ld t3, I7(sp)
    sub t3, t3, t2
    add t3, s7, t3
    bnez t3, PC_b1_if_else
    # arr[i8] = 2 + LE(d + b - R(i8), c)
    ld t1, I8(sp)
    slli t2, t1, 3
    add t2, s1, t2
    ld t2, -8(t2)
    add t3, s6, s4
    sub t3, t3, t2
    slt t3, s5, t3
    addi t3, t3, 2
    sd t3, TV1(sp)
    sd t1, TI1(sp)
    VSTEP RES1, PC_back1
    ld t1, TV1(sp)
    ld t2, TI1(sp)
    slli t2, t2, 3
    add t2, s1, t2
    sd t1, 0(t2)
    VSTEP RES1, PC_back1
    # arr[i8] = b + G * (9 - (n*c + k))
    ld t1, I8(sp)
    sub t2, s2, t1
    slli t2, t2, 3
    add t2, s1, t2
    ld t2, -8(t2)
    slli t3, s2, 1
    add t3, t3, t2
    addi t3, t3, 2
    sub t3, s3, t3
    mul t4, s2, s5
    add t4, t4, s7
    li t5, 9
    sub t4, t5, t4
    mul t3, t3, t4
    add t3, s4, t3
    sd t3, TV1(sp)
    sd t1, TI1(sp)
    VSTEP RES1, PC_back1
    ld t1, TV1(sp)
    ld t2, TI1(sp)
    slli t2, t2, 3
    add t2, s1, t2
    sd t1, 0(t2)
    VSTEP RES1, PC_back1
    j PC_b1_if_end
PC_b1_if_else:
    mv a0, s7
    li a1, 23
    call vex_mod
    sd a0, TV1(sp)
    VSTEP RES1, PC_back1
    ld s7, TV1(sp)
    VSTEP RES1, PC_back1
PC_b1_if_end:
    ld t1, I8(sp)
    addi t1, t1, 1
    sd t1, TV1(sp)
    VSTEP RES1, PC_back1
    ld t1, TV1(sp)
    sd t1, I8(sp)
    VSTEP RES1, PC_back1
    j PC_b1_w
PC_b1_wend:
    # arr[2] = LT(n - a - 9, (R(n - i7) - n) - d)
    ld t1, I7(sp)
    sub t1, s2, t1
    slli t1, t1, 3
    add t1, s1, t1
    ld t1, -8(t1)
    sub t1, t1, s2
    sub t1, t1, s6
    sub t2, s2, s3
    addi t2, t2, -9
    slt t2, t2, t1
    xori t2, t2, 1
    sd t2, TV1(sp)
    VSTEP RES1, PC_back1
    ld t1, TV1(sp)
    sd t1, 16(s1)
    VSTEP RES1, PC_back1
    # c = c mod 17
    mv a0, s5
    li a1, 17
    call vex_mod
    sd a0, TV1(sp)
    VSTEP RES1, PC_back1
    ld s5, TV1(sp)
    VSTEP RES1, PC_back1
    li t0, 1
    sd t0, DONE1(sp)
    j PC_back1

PC_b2:
    # k = (b*c + k) - (R(i7) + i7)
    ld t1, I7(sp)
    slli t2, t1, 3
    add t2, s1, t2
    ld t2, -8(t2)
    add t2, t2, t1
    mul t3, s4, s5
    add t3, t3, s7
    sub t3, t3, t2
    sd t3, TV2(sp)
    VSTEP RES2, PC_back2
    ld s7, TV2(sp)
    VSTEP RES2, PC_back2
    VSTEP RES2, PC_back2
    li t0, 1
    sd t0, I9(sp)
    VSTEP RES2, PC_back2
PC_b2_w:
    ld t0, I9(sp)
    sub t0, s2, t0
    beqz t0, PC_b2_wend
    # arr[i9] = (R4*b + R(n-i9)) + EQ(6, b - R(n-i9))
    ld t1, I9(sp)
    sub t2, s2, t1
    slli t2, t2, 3
    add t2, s1, t2
    ld t2, -8(t2)
    ld t3, 24(s1)
    mul t3, t3, s4
    add t3, t3, t2
    sub t4, s4, t2
    addi t4, t4, -6
    snez t4, t4
    add t3, t3, t4
    sd t3, TV2(sp)
    sd t1, TI2(sp)
    VSTEP RES2, PC_back2
    ld t1, TV2(sp)
    ld t2, TI2(sp)
    slli t2, t2, 3
    add t2, s1, t2
    sd t1, 0(t2)
    VSTEP RES2, PC_back2
    ld t1, I9(sp)
    addi t1, t1, 1
    sd t1, TV2(sp)
    VSTEP RES2, PC_back2
    ld t1, TV2(sp)
    sd t1, I9(sp)
    VSTEP RES2, PC_back2
    j PC_b2_w
PC_b2_wend:
    # k = R4 + (R(n-i7) - 8)
    ld t1, I7(sp)
    sub t1, s2, t1
    slli t1, t1, 3
    add t1, s1, t1
    ld t1, -8(t1)
    addi t1, t1, -8
    ld t2, 24(s1)
    add t1, t2, t1
    sd t1, TV2(sp)
    VSTEP RES2, PC_back2
    ld s7, TV2(sp)
    VSTEP RES2, PC_back2
    # a = (LT(8,i7)*n + (3*(R(i7) + i7*R(n-i7)) - R1)) - c
    ld t1, I7(sp)
    li t2, 8
    slt t2, t2, t1
    xori t2, t2, 1
    mul t2, t2, s2
    slli t3, t1, 3
    add t3, s1, t3
    ld t3, -8(t3)
    sub t4, s2, t1
    slli t4, t4, 3
    add t4, s1, t4
    ld t4, -8(t4)
    mul t4, t1, t4
    add t3, t3, t4
    li t4, 3
    mul t3, t3, t4
    ld t4, 0(s1)
    sub t3, t3, t4
    add t2, t2, t3
    sub t2, t2, s5
    sd t2, TV2(sp)
    VSTEP RES2, PC_back2
    ld s3, TV2(sp)
    VSTEP RES2, PC_back2
    li t0, 1
    sd t0, DONE2(sp)
    j PC_back2
PC_end:
    # b = n * (7 - h2(i7, c))
    ld a0, I7(sp)
    mv a1, s5
    call h2
    li t1, 7
    sub t1, t1, a0
    mul s4, s2, t1
    j L_if224_end

L_if224_else:
    # cond 8 + (3 - (n - R(i7)))
    ld t1, I7(sp)
    slli t1, t1, 3
    add t1, s1, t1
    ld t1, -8(t1)
    sub t2, s2, t1
    li t3, 3
    sub t3, t3, t2
    addi t3, t3, 8
    bnez t3, L_if251_else
    # c = h2(k, 4) - i7
    mv a0, s7
    li a1, 4
    call h2
    ld t1, I7(sp)
    sub s5, a0, t1
    # arr[i7] = R(i7+1) - d
    ld t1, I7(sp)
    slli t1, t1, 3
    add t1, s1, t1
    ld t2, 0(t1)
    sub t2, t2, s6
    sd t2, 0(t1)
    j L_if251_end
L_if251_else:
    # c = k + GT(5, k + 3)
    addi t1, s7, 3
    li t2, 5
    slt t1, t1, t2
    xori t1, t1, 1
    add s5, s7, t1
    # arr[n - i7] = 8 - GT(k, c)
    slt t1, s5, s7
    xori t1, t1, 1
    li t2, 8
    sub t1, t2, t1
    ld t2, I7(sp)
    sub t2, s2, t2
    slli t2, t2, 3
    add t2, s1, t2
    sd t1, 0(t2)
L_if251_end:
    # arr[n - i7] = NE(k*i7, b)
    ld t2, I7(sp)
    mul t1, s7, t2
    sub t1, t1, s4
    seqz t1, t1
    sub t2, s2, t2
    slli t2, t2, 3
    add t2, s1, t2
    sd t1, 0(t2)
    # arr[0] = k + LT(n, 2)
    slti t1, s2, 2
    xori t1, t1, 1
    add t1, s7, t1
    sd t1, 0(s1)
L_if224_end:
    ld t0, I7(sp)
    addi t0, t0, 1
    sd t0, I7(sp)
    j L_w7
L_w7_end:
    slli t0, s4, 1
    sd t0, 8(s1)
    j L_if220_end
L_if220_else:
    mv a0, s2
    mv a1, s4
    call h1
    sub t1, s6, s7
    sub t1, a0, t1
    snez t1, t1
    sd t1, 8(s1)
L_if220_end:
    # a = NE(h2(k,a), c - (R(n) + b))
    mv a0, s7
    mv a1, s3
    call h2
    slli t1, s2, 3
    add t1, s1, t1
    ld t1, -8(t1)
    add t1, t1, s4
    sub t1, s5, t1
    sub t1, a0, t1
    seqz s3, t1
    # cond R(n) + (a + GT(5, R(n) - (k - a)))
    slli t1, s2, 3
    add t1, s1, t1
    ld t1, -8(t1)
    sub t2, s7, s3
    sub t2, t1, t2
    li t3, 5
    slt t2, t2, t3
    xori t2, t2, 1
    add t2, s3, t2
    add t2, t1, t2
    bnez t2, L_if268_else
    mv a0, s7
    li a1, 7
    call vex_mod
    mv s7, a0
    addi t1, s3, -9
    snez s4, t1
    j L_after1
L_if268_else:
    # arr[3] = h1(d, 7) - (k + R(n))
    mv a0, s6
    li a1, 7
    call h1
    slli t1, s2, 3
    add t1, s1, t1
    ld t1, -8(t1)
    add t1, s7, t1
    sub t1, a0, t1
    sd t1, 24(s1)
    li t0, 1
    sd t0, I10(sp)
L_w10:
    ld t0, I10(sp)
    sub t0, t0, s2
    beqz t0, L_w10_end

    # ===== par D (reversed, 3 branches) =====
    lla t0, PD_b1
    sd t0, RES1(sp)
    lla t0, PD_b2
    sd t0, RES2(sp)
    lla t0, PD_b3
    sd t0, RES3(sp)
    sd zero, DONE1(sp)
    sd zero, DONE2(sp)
    sd zero, DONE3(sp)
PD_loop:
    ld t0, DONE3(sp)
    bnez t0, PD_back3
    li s8, 3
    ld t0, RES3(sp)
    jr t0
PD_back3:
    ld t0, DONE2(sp)
    bnez t0, PD_back2
    li s8, 2
    ld t0, RES2(sp)
    jr t0
PD_back2:
    ld t0, DONE1(sp)
    bnez t0, PD_back1
    li s8, 1
    ld t0, RES1(sp)
    jr t0
PD_back1:
    ld t0, DONE1(sp)
    ld t1, DONE2(sp)
    and t0, t0, t1
    ld t1, DONE3(sp)
    and t0, t0, t1
    beqz t0, PD_loop
    j PD_end

PD_b1:
    mul t1, s2, s2
    sd t1, TV1(sp)
    VSTEP RES1, PD_back1
    ld t1, TV1(sp)
    sd t1, 8(s1)
    VSTEP RES1, PD_back1
    VSTEP RES1, PD_back1
    li t0, 1
    sd t0, I11(sp)
    VSTEP RES1, PD_back1
PD_b1_w:
    ld t0, I11(sp)
    sub t0, s2, t0
    beqz t0, PD_b1_wend
    # arr[n - i11] = 9 - ((c - i11) - n)
    ld t1, I11(sp)
    sub t2, s5, t1
    sub t2, t2, s2
    li t3, 9
    sub t2, t3, t2
    sub t1, s2, t1
    sd t2, TV1(sp)
    sd t1, TI1(sp)
    VSTEP RES1, PD_back1
    ld t1, TV1(sp)
    ld t2, TI1(sp)
    slli t2, t2, 3
    add t2, s1, t2
    sd t1, 0(t2)
    VSTEP RES1, PD_back1
    # b = b mod 11
    mv a0, s4
    li a1, 11
    call vex_mod
    sd a0, TV1(sp)
    VSTEP RES1, PD_back1
    ld s4, TV1(sp)
    VSTEP RES1, PD_back1
    ld t1, I11(sp)
    addi t1, t1, 1
    sd t1, TV1(sp)
    VSTEP RES1, PD_back1
    ld t1, TV1(sp)
    sd t1, I11(sp)
    VSTEP RES1, PD_back1
    j PD_b1_w
PD_b1_wend:
    # b = R(i10+1) * (c + R(n - i10))
    ld t1, I10(sp)
    slli t2, t1, 3
    add t2, s1, t2
    ld t2, 0(t2)
    sub t3, s2, t1
    slli t3, t3, 3
    add t3, s1, t3
    ld t3, -8(t3)
    add t3, s5, t3
    mul t2, t2, t3
    sd t2, TV1(sp)
    VSTEP RES1, PD_back1
    ld s4, TV1(sp)
    VSTEP RES1, PD_back1
    li t0, 1
    sd t0, DONE1(sp)
    j PD_back1

PD_b2:
    VSTEP RES2, PD_back2
    li t0, 1
    sd t0, I12(sp)
    VSTEP RES2, PD_back2
PD_b2_w:
    ld t0, I12(sp)
    sub t0, s2, t0
    beqz t0, PD_b2_wend
    addi t1, s2, 6
    bnez t1, PD_b2_else
    # c = NE(R(i12+1), (12 - k - GT(k*k, n)) - LE(R(i12) + d, i10))
    ld t1, I12(sp)
    slli t2, t1, 3
    add t2, s1, t2
    ld t3, 0(t2)
    ld t4, -8(t2)
    add t4, t4, s6
    ld t5, I10(sp)
    slt t4, t5, t4
    mul t5, s7, s7
    slt t5, s2, t5
    xori t5, t5, 1
    li t6, 12
    sub t6, t6, s7
    sub t6, t6, t5
    sub t6, t6, t4
    sub t3, t3, t6
    seqz t3, t3
    sd t3, TV2(sp)
    VSTEP RES2, PD_back2
    ld s5, TV2(sp)
    VSTEP RES2, PD_back2
    j PD_b2_endif
PD_b2_else:
    # k = 2 - n - k
    li t1, 2
    sub t1, t1, s2
    sub t1, t1, s7
    sd t1, TV2(sp)
    VSTEP RES2, PD_back2
    ld s7, TV2(sp)
    VSTEP RES2, PD_back2
PD_b2_endif:
    ld t1, I12(sp)
    addi t1, t1, 1
    sd t1, TV2(sp)
    VSTEP RES2, PD_back2
    ld t1, TV2(sp)
    sd t1, I12(sp)
    VSTEP RES2, PD_back2
    j PD_b2_w
PD_b2_wend:
    # c = c - (8 - (EQ(a,d) + i10))
    sub t1, s3, s6
    snez t1, t1
    ld t2, I10(sp)
    add t1, t1, t2
    li t2, 8
    sub t1, t2, t1
    sub t1, s5, t1
    sd t1, TV2(sp)
    VSTEP RES2, PD_back2
    ld s5, TV2(sp)
    VSTEP RES2, PD_back2
    li t0, 1
    sd t0, DONE2(sp)
    j PD_back2

PD_b3:
    # k = 11 mod (i10 + EQ(n, GT(k,3)))
    li t1, 3
    slt t1, t1, s7
    xori t1, t1, 1
    sub t1, s2, t1
    snez t1, t1
    ld t2, I10(sp)
    add a1, t2, t1
    li a0, 11
    call vex_mod
    sd a0, TV3(sp)
    VSTEP RES3, PD_back3
    ld s7, TV3(sp)
    VSTEP RES3, PD_back3
    VSTEP RES3, PD_back3
    li t0, 1
    sd t0, I13(sp)
    VSTEP RES3, PD_back3
PD_b3_w:
    ld t0, I13(sp)
    sub t0, s2, t0
    beqz t0, PD_b3_wend
    # c = h2(d, 2) - GT(i10, R(i13))
    mv a0, s6
    li a1, 2
    call h2
    ld t1, I13(sp)
    slli t1, t1, 3
    add t1, s1, t1
    ld t1, -8(t1)
    ld t2, I10(sp)
    slt t1, t1, t2
    xori t1, t1, 1
    sub t1, a0, t1
    sd t1, TV3(sp)
    VSTEP RES3, PD_back3
    ld s5, TV3(sp)
    VSTEP RES3, PD_back3
    # arr[2] = GT(n, EQ(GT(9, R(n - i13)), k))
    ld t1, I13(sp)
    sub t1, s2, t1
    slli t1, t1, 3
    add t1, s1, t1
    ld t1, -8(t1)
    li t2, 9
    slt t1, t1, t2
    xori t1, t1, 1
    sub t1, t1, s7
    snez t1, t1
    slt t1, t1, s2
    xori t1, t1, 1
    sd t1, TV3(sp)
    VSTEP RES3, PD_back3
    ld t1, TV3(sp)
    sd t1, 16(s1)
    VSTEP RES3, PD_back3
    ld t1, I13(sp)
    addi t1, t1, 1
    sd t1, TV3(sp)
    VSTEP RES3, PD_back3
    ld t1, TV3(sp)
    sd t1, I13(sp)
    VSTEP RES3, PD_back3
    j PD_b3_w
PD_b3_wend:
    ld t1, I10(sp)
    addi t2, s4, -6
    sub t2, t2, t1
    bnez t2, PD_b3_else
    # a = (2*i10 - R(i10+1)) mod 13
    ld t1, I10(sp)
    slli t2, t1, 3
    add t2, s1, t2
    ld t2, 0(t2)
    slli a0, t1, 1
    sub a0, a0, t2
    li a1, 13
    call vex_mod
    sd a0, TV3(sp)
    VSTEP RES3, PD_back3
    ld s3, TV3(sp)
    VSTEP RES3, PD_back3
    j PD_b3_end
PD_b3_else:
    # b = k + EQ(b,n) + 3
    sub t1, s4, s2
    snez t1, t1
    add t1, t1, s7
    addi t1, t1, 3
    sd t1, TV3(sp)
    VSTEP RES3, PD_back3
    ld s4, TV3(sp)
    VSTEP RES3, PD_back3
    # a = ((3 - c) + (R(n) - 1)) mod 23
    slli t1, s2, 3
    add t1, s1, t1
    ld t1, -8(t1)
    addi t1, t1, -1
    li t2, 3
    sub t2, t2, s5
    add a0, t2, t1
    li a1, 23
    call vex_mod
    sd a0, TV3(sp)
    VSTEP RES3, PD_back3
    ld s3, TV3(sp)
    VSTEP RES3, PD_back3
PD_b3_end:
    li t0, 1
    sd t0, DONE3(sp)
    j PD_back3
PD_end:

    # ===== par E (reversed, 2 branches) =====
    lla t0, PE_b1
    sd t0, RES1(sp)
    lla t0, PE_b2
    sd t0, RES2(sp)
    sd zero, DONE1(sp)
    sd zero, DONE2(sp)
PE_loop:
    ld t0, DONE2(sp)
    bnez t0, PE_back2
    li s8, 2
    ld t0, RES2(sp)
    jr t0
PE_back2:
    ld t0, DONE1(sp)
    bnez t0, PE_back1
    li s8, 1
    ld t0, RES1(sp)
    jr t0
PE_back1:
    ld t0, DONE1(sp)
    ld t1, DONE2(sp)
    and t0, t0, t1
    beqz t0, PE_loop
    j PE_end

PE_b1:
    # arr[3] = 9 + (6 - ((c + 3) - EQ(a, k + i10)))
    ld t1, I10(sp)
    add t1, t1, s7
    sub t1, s3, t1
    snez t1, t1
    addi t2, s5, 3
    sub t2, t2, t1
    li t3, 6
    sub t3, t3, t2
    addi t3, t3, 9
    sd t3, TV1(sp)
    VSTEP RES1, PE_back1
    ld t1, TV1(sp)
    sd t1, 24(s1)
    VSTEP RES1, PE_back1
    VSTEP RES1, PE_back1
    li t0, 1
    sd t0, I14(sp)
    VSTEP RES1, PE_back1
PE_b1_w:
    ld t0, I14(sp)
    sub t0, s2, t0
    beqz t0, PE_b1_wend
    # c = (9 + i10 + a) mod 13
    ld t1, I10(sp)
    addi a0, t1, 9
    add a0, a0, s3
    li a1, 13
    call vex_mod
    sd a0, TV1(sp)
    VSTEP RES1, PE_back1
    ld s5, TV1(sp)
    VSTEP RES1, PE_back1
    # cond R(i14) * (R(i14+1) + n + R3)
    ld t1, I14(sp)
    slli t1, t1, 3
    add t1, s1, t1
    ld t2, -8(t1)
    ld t3, 0(t1)
    add t3, t3, s2
    ld t4, 16(s1)
    add t3, t3, t4
    mul t2, t2, t3
    bnez t2, PE_b1_else
    # arr[i14] = d - (b + ((d - b + n) + R(i14)))
    ld t1, I14(sp)
    slli t2, t1, 3
    add t2, s1, t2
    ld t2, -8(t2)
    sub t3, s6, s4
    add t3, t3, s2
    add t3, t3, t2
    add t3, s4, t3
    sub t3, s6, t3
    sd t3, TV1(sp)
    sd t1, TI1(sp)
    VSTEP RES1, PE_back1
    ld t1, TV1(sp)
    ld t2, TI1(sp)
    slli t2, t2, 3
    add t2, s1, t2
    sd t1, 0(t2)
    VSTEP RES1, PE_back1
    j PE_b1_endif
PE_b1_else:
    # k = (-(9 + i10)) mod 17
    ld t1, I10(sp)
    addi t1, t1, 9
    sub a0, zero, t1
    li a1, 17
    call vex_mod
    sd a0, TV1(sp)
    VSTEP RES1, PE_back1
    ld s7, TV1(sp)
    VSTEP RES1, PE_back1
    # d = 17 mod ((a + d) * k)
    add t1, s3, s6
    mul a1, t1, s7
    li a0, 17
    call vex_mod
    sd a0, TV1(sp)
    VSTEP RES1, PE_back1
    ld s6, TV1(sp)
    VSTEP RES1, PE_back1
PE_b1_endif:
    ld t1, I14(sp)
    addi t1, t1, 1
    sd t1, TV1(sp)
    VSTEP RES1, PE_back1
    ld t1, TV1(sp)
    sd t1, I14(sp)
    VSTEP RES1, PE_back1
    j PE_b1_w
PE_b1_wend:
    mv a0, s3
    li a1, 11
    call vex_mod
    sd a0, TV1(sp)
    VSTEP RES1, PE_back1
    ld s3, TV1(sp)
    VSTEP RES1, PE_back1
    # a = h1(i10, d) - EQ(R(i10), d + 1)
    ld a0, I10(sp)
    mv a1, s6
    call h1
    ld t1, I10(sp)
    slli t1, t1, 3
    add t1, s1, t1
    ld t1, -8(t1)
    addi t2, s6, 1
    sub t1, t1, t2
    snez t1, t1
    sub t1, a0, t1
    sd t1, TV1(sp)
    VSTEP RES1, PE_back1
    ld s3, TV1(sp)
    VSTEP RES1, PE_back1
    li t0, 1
    sd t0, DONE1(sp)
    j PE_back1

PE_b2:
    VSTEP RES2, PE_back2
    li t0, 1
    sd t0, I15(sp)
    VSTEP RES2, PE_back2
PE_b2_w:
    ld t0, I15(sp)
    sub t0, s2, t0
    beqz t0, PE_b2_wend
    # d = (GT(R(i15),3) - 3) mod 7
    ld t1, I15(sp)
    slli t1, t1, 3
    add t1, s1, t1
    ld t1, -8(t1)
    li t2, 3
    slt t1, t2, t1
    xori t1, t1, 1
    addi a0, t1, -3
    li a1, 7
    call vex_mod
    sd a0, TV2(sp)
    VSTEP RES2, PE_back2
    ld s6, TV2(sp)
    VSTEP RES2, PE_back2
    # k = (EQ(c,d) - 9) mod 11
    sub t1, s5, s6
    snez t1, t1
    addi a0, t1, -9
    li a1, 11
    call vex_mod
    sd a0, TV2(sp)
    VSTEP RES2, PE_back2
    ld s7, TV2(sp)
    VSTEP RES2, PE_back2
    ld t1, I15(sp)
    addi t1, t1, 1
    sd t1, TV2(sp)
    VSTEP RES2, PE_back2
    ld t1, TV2(sp)
    sd t1, I15(sp)
    VSTEP RES2, PE_back2
    j PE_b2_w
PE_b2_wend:
    slti t1, s2, 8
    xori t1, t1, 1
    bnez t1, PE_b2_else
    # arr[i10] = EQ(a, b + R(n)) - R1
    slli t1, s2, 3
    add t1, s1, t1
    ld t1, -8(t1)
    add t1, s4, t1
    sub t1, s3, t1
    snez t1, t1
    ld t2, 0(s1)
    sub t1, t1, t2
    ld t3, I10(sp)
    sd t1, TV2(sp)
    sd t3, TI2(sp)
    VSTEP RES2, PE_back2
    ld t1, TV2(sp)
    ld t2, TI2(sp)
    slli t2, t2, 3
    add t2, s1, t2
    sd t1, 0(t2)
    VSTEP RES2, PE_back2
    j PE_b2_endif
PE_b2_else:
    # k = (b*b*a + R(n)) mod 11
    mul t1, s4, s3
    mul t1, s4, t1
    slli t2, s2, 3
    add t2, s1, t2
    ld t2, -8(t2)
    add a0, t1, t2
    li a1, 11
    call vex_mod
    sd a0, TV2(sp)
    VSTEP RES2, PE_back2
    ld s7, TV2(sp)
    VSTEP RES2, PE_back2
PE_b2_endif:
    li t0, 1
    sd t0, DONE2(sp)
    j PE_back2
PE_end:
    ld t0, I10(sp)
    addi t0, t0, 1
    sd t0, I10(sp)
    j L_w10
L_w10_end:
    addi a0, s6, -6
    li a1, 17
    call vex_mod
    mv s6, a0
    j L_after1

# ---------------------------------------------------------------
L_after1:
    # cond LT(k - b, a)
    sub t0, s7, s4
    slt t0, t0, s3
    xori t0, t0, 1
    bnez t0, L_if344_else
    # arr[3] = NE(8, 3 - d)
    li t1, 3
    sub t1, t1, s6
    addi t1, t1, -8
    seqz t1, t1
    sd t1, 24(s1)

    # ===== par F (normal order, 3 branches) =====
    lla t0, PF_b1
    sd t0, RES1(sp)
    lla t0, PF_b2
    sd t0, RES2(sp)
    lla t0, PF_b3
    sd t0, RES3(sp)
    sd zero, DONE1(sp)
    sd zero, DONE2(sp)
    sd zero, DONE3(sp)
PF_loop:
    ld t0, DONE1(sp)
    bnez t0, PF_back1
    li s8, 1
    ld t0, RES1(sp)
    jr t0
PF_back1:
    ld t0, DONE2(sp)
    bnez t0, PF_back2
    li s8, 2
    ld t0, RES2(sp)
    jr t0
PF_back2:
    ld t0, DONE3(sp)
    bnez t0, PF_back3
    li s8, 3
    ld t0, RES3(sp)
    jr t0
PF_back3:
    ld t0, DONE1(sp)
    ld t1, DONE2(sp)
    and t0, t0, t1
    ld t1, DONE3(sp)
    and t0, t0, t1
    beqz t0, PF_loop
    j L_final

PF_b1:
    VSTEP RES1, PF_back1
    li t0, 1
    sd t0, I16(sp)
    VSTEP RES1, PF_back1
PF_b1_w:
    ld t0, I16(sp)
    sub t0, s2, t0
    beqz t0, PF_b1_wend
    # c = NE(n, R(i16) + a)
    ld t1, I16(sp)
    slli t1, t1, 3
    add t1, s1, t1
    ld t1, -8(t1)
    add t1, t1, s3
    sub t1, s2, t1
    seqz t1, t1
    sd t1, TV1(sp)
    VSTEP RES1, PF_back1
    ld s5, TV1(sp)
    VSTEP RES1, PF_back1
    ld t1, I16(sp)
    addi t1, t1, 1
    sd t1, TV1(sp)
    VSTEP RES1, PF_back1
    ld t1, TV1(sp)
    sd t1, I16(sp)
    VSTEP RES1, PF_back1
    j PF_b1_w
PF_b1_wend:
    # cond h2(d,a) * (h1(a,5) + n)
    mv a0, s6
    mv a1, s3
    call h2
    mv s9, a0
    mv a0, s3
    li a1, 5
    call h1
    add t1, a0, s2
    mul t1, s9, t1
    bnez t1, PF_b1_else
    # a = 7 mod a
    li a0, 7
    mv a1, s3
    call vex_mod
    sd a0, TV1(sp)
    VSTEP RES1, PF_back1
    ld s3, TV1(sp)
    VSTEP RES1, PF_back1
    j PF_b1_endif
PF_b1_else:
    # arr[0] = 6 - (d + n)
    add t1, s6, s2
    li t2, 6
    sub t1, t2, t1
    sd t1, TV1(sp)
    VSTEP RES1, PF_back1
    ld t1, TV1(sp)
    sd t1, 0(s1)
    VSTEP RES1, PF_back1
    # arr[0] = EQ(9, R(n) + (c*a - 2)) - 3
    slli t1, s2, 3
    add t1, s1, t1
    ld t1, -8(t1)
    mul t2, s5, s3
    addi t2, t2, -2
    add t1, t1, t2
    addi t1, t1, -9
    snez t1, t1
    addi t1, t1, -3
    sd t1, TV1(sp)
    VSTEP RES1, PF_back1
    ld t1, TV1(sp)
    sd t1, 0(s1)
    VSTEP RES1, PF_back1
PF_b1_endif:
    li t0, 1
    sd t0, DONE1(sp)
    j PF_back1

PF_b2:
    # d = (1 - k - c) mod 23
    li t1, 1
    sub t1, t1, s7
    sub a0, t1, s5
    li a1, 23
    call vex_mod
    sd a0, TV2(sp)
    VSTEP RES2, PF_back2
    ld s6, TV2(sp)
    VSTEP RES2, PF_back2
    VSTEP RES2, PF_back2
    li t0, 1
    sd t0, I17(sp)
    VSTEP RES2, PF_back2
PF_b2_w:
    ld t0, I17(sp)
    sub t0, s2, t0
    beqz t0, PF_b2_wend
    # c = k - 8*R(n)
    slli t1, s2, 3
    add t1, s1, t1
    ld t1, -8(t1)
    slli t1, t1, 3
    sub t1, s7, t1
    sd t1, TV2(sp)
    VSTEP RES2, PF_back2
    ld s5, TV2(sp)
    VSTEP RES2, PF_back2
    ld t1, I17(sp)
    addi t1, t1, 1
    sd t1, TV2(sp)
    VSTEP RES2, PF_back2
    ld t1, TV2(sp)
    sd t1, I17(sp)
    VSTEP RES2, PF_back2
    j PF_b2_w
PF_b2_wend:
    # arr[1] = k + GT(3 - R4, b)
    ld t1, 24(s1)
    li t2, 3
    sub t1, t2, t1
    slt t1, s4, t1
    xori t1, t1, 1
    add t1, s7, t1
    sd t1, TV2(sp)
    VSTEP RES2, PF_back2
    ld t1, TV2(sp)
    sd t1, 8(s1)
    VSTEP RES2, PF_back2
    # arr[3] = k + 13
    addi t1, s7, 13
    sd t1, TV2(sp)
    VSTEP RES2, PF_back2
    ld t1, TV2(sp)
    sd t1, 24(s1)
    VSTEP RES2, PF_back2
    li t0, 1
    sd t0, DONE2(sp)
    j PF_back2

PF_b3:
    # arr[2] = 9 - (((9 - R(n)) - NE(R1, n)) + 7*c*(k*n))
    slli t1, s2, 3
    add t1, s1, t1
    ld t1, -8(t1)
    li t2, 9
    sub t2, t2, t1
    ld t3, 0(s1)
    sub t3, t3, s2
    seqz t3, t3
    sub t2, t2, t3
    li t4, 7
    mul t4, t4, s5
    mul t5, s7, s2
    mul t4, t4, t5
    add t2, t2, t4
    li t3, 9
    sub t2, t3, t2
    sd t2, TV3(sp)
    VSTEP RES3, PF_back3
    ld t1, TV3(sp)
    sd t1, 16(s1)
    VSTEP RES3, PF_back3
    VSTEP RES3, PF_back3
    li t0, 1
    sd t0, I18(sp)
    VSTEP RES3, PF_back3
PF_b3_w:
    ld t0, I18(sp)
    sub t0, s2, t0
    beqz t0, PF_b3_wend
    mv a0, s5
    li a1, 11
    call vex_mod
    sd a0, TV3(sp)
    VSTEP RES3, PF_back3
    ld s5, TV3(sp)
    VSTEP RES3, PF_back3
    ld t1, I18(sp)
    addi t1, t1, 1
    sd t1, TV3(sp)
    VSTEP RES3, PF_back3
    ld t1, TV3(sp)
    sd t1, I18(sp)
    VSTEP RES3, PF_back3
    j PF_b3_w
PF_b3_wend:
    # k = 7 mod k
    li a0, 7
    mv a1, s7
    call vex_mod
    sd a0, TV3(sp)
    VSTEP RES3, PF_back3
    ld s7, TV3(sp)
    VSTEP RES3, PF_back3
    # c = (R(n) - d) mod 7
    slli t1, s2, 3
    add t1, s1, t1
    ld a0, -8(t1)
    sub a0, a0, s6
    li a1, 7
    call vex_mod
    sd a0, TV3(sp)
    VSTEP RES3, PF_back3
    ld s5, TV3(sp)
    VSTEP RES3, PF_back3
    li t0, 1
    sd t0, DONE3(sp)
    j PF_back3

# ---------------------------------------------------------------
L_if344_else:
    mul t0, s4, s6
    mul t0, t0, s3
    bnez t0, L_if378_else
    # b = 11 mod b
    li a0, 11
    mv a1, s4
    call vex_mod
    mv s4, a0
    sub t0, s7, s2
    bnez t0, L_if380_else
    # c = (R(n) - 6) mod 17
    slli t1, s2, 3
    add t1, s1, t1
    ld a0, -8(t1)
    addi a0, a0, -6
    li a1, 17
    call vex_mod
    mv s5, a0
    # d = (n - (k + 9)) - (NE(LT(R1, k*R(n)), k) - (k - n))
    slli t1, s2, 3
    add t1, s1, t1
    ld t1, -8(t1)
    mul t1, s7, t1
    ld t2, 0(s1)
    slt t2, t2, t1
    xori t2, t2, 1
    sub t2, t2, s7
    seqz t2, t2
    sub t3, s7, s2
    sub t2, t2, t3
    addi t3, s7, 9
    sub t3, s2, t3
    sub s6, t3, t2
    j L_if378_end
L_if380_else:
    # b = GT(d, n) + (8 - c)
    slt t1, s2, s6
    xori t1, t1, 1
    li t2, 8
    sub t2, t2, s5
    add s4, t1, t2
    # c = 7 + (n - d)
    sub t1, s2, s6
    addi s5, t1, 7
    j L_if378_end
L_if378_else:
    # b = (n - b) + (7 - LE(7, c))
    li t1, 7
    slt t1, s5, t1
    li t2, 7
    sub t1, t2, t1
    sub t2, s2, s4
    add s4, t2, t1
    # k = -1 - a
    li t1, -1
    sub s7, t1, s3
L_if378_end:

    # ===== par G (reversed, 3 branches) =====
    lla t0, PG_b1
    sd t0, RES1(sp)
    lla t0, PG_b2
    sd t0, RES2(sp)
    lla t0, PG_b3
    sd t0, RES3(sp)
    sd zero, DONE1(sp)
    sd zero, DONE2(sp)
    sd zero, DONE3(sp)
PG_loop:
    ld t0, DONE3(sp)
    bnez t0, PG_back3
    li s8, 3
    ld t0, RES3(sp)
    jr t0
PG_back3:
    ld t0, DONE2(sp)
    bnez t0, PG_back2
    li s8, 2
    ld t0, RES2(sp)
    jr t0
PG_back2:
    ld t0, DONE1(sp)
    bnez t0, PG_back1
    li s8, 1
    ld t0, RES1(sp)
    jr t0
PG_back1:
    ld t0, DONE1(sp)
    ld t1, DONE2(sp)
    and t0, t0, t1
    ld t1, DONE3(sp)
    and t0, t0, t1
    beqz t0, PG_loop
    j PG_end

PG_b1:
    VSTEP RES1, PG_back1
    li t0, 1
    sd t0, I19(sp)
    VSTEP RES1, PG_back1
PG_b1_w:
    ld t0, I19(sp)
    sub t0, t0, s2
    beqz t0, PG_b1_wend
    # cond c - k - n - 3
    sub t1, s5, s7
    sub t1, t1, s2
    addi t1, t1, -3
    bnez t1, PG_b1_else
    # arr[i19] = 0
    ld t1, I19(sp)
    sd zero, TV1(sp)
    sd t1, TI1(sp)
    VSTEP RES1, PG_back1
    ld t1, TV1(sp)
    ld t2, TI1(sp)
    slli t2, t2, 3
    add t2, s1, t2
    sd t1, 0(t2)
    VSTEP RES1, PG_back1
    # b = d mod 13
    mv a0, s6
    li a1, 13
    call vex_mod
    sd a0, TV1(sp)
    VSTEP RES1, PG_back1
    ld s4, TV1(sp)
    VSTEP RES1, PG_back1
    j PG_b1_endif
PG_b1_else:
    # c = 3
    VSTEP RES1, PG_back1
    li s5, 3
    VSTEP RES1, PG_back1
    # d = i19 + LT(d, R1)
    ld t1, 0(s1)
    slt t1, s6, t1
    xori t1, t1, 1
    ld t2, I19(sp)
    add t1, t2, t1
    sd t1, TV1(sp)
    VSTEP RES1, PG_back1
    ld s6, TV1(sp)
    VSTEP RES1, PG_back1
PG_b1_endif:
    ld t1, I19(sp)
    addi t1, t1, 1
    sd t1, TV1(sp)
    VSTEP RES1, PG_back1
    ld t1, TV1(sp)
    sd t1, I19(sp)
    VSTEP RES1, PG_back1
    j PG_b1_w
PG_b1_wend:
    # a = 2 - GT(n, R(n))
    slli t1, s2, 3
    add t1, s1, t1
    ld t1, -8(t1)
    slt t1, t1, s2
    xori t1, t1, 1
    li t2, 2
    sub t1, t2, t1
    sd t1, TV1(sp)
    VSTEP RES1, PG_back1
    ld s3, TV1(sp)
    VSTEP RES1, PG_back1
    # a = LT(3 + k, h2(n, a))
    mv a0, s2
    mv a1, s3
    call h2
    addi t1, s7, 3
    slt t1, t1, a0
    xori t1, t1, 1
    sd t1, TV1(sp)
    VSTEP RES1, PG_back1
    ld s3, TV1(sp)
    VSTEP RES1, PG_back1
    li t0, 1
    sd t0, DONE1(sp)
    j PG_back1

PG_b2:
    VSTEP RES2, PG_back2
    li t0, 1
    sd t0, I20(sp)
    VSTEP RES2, PG_back2
PG_b2_w:
    ld t0, I20(sp)
    sub t0, s2, t0
    beqz t0, PG_b2_wend
    # arr[i20] = (R3 - i20) - (LT(R1, R(i20)) - c)
    ld t1, I20(sp)
    slli t2, t1, 3
    add t2, s1, t2
    ld t2, -8(t2)
    ld t3, 0(s1)
    slt t3, t3, t2
    xori t3, t3, 1
    sub t3, t3, s5
    ld t4, 16(s1)
    sub t4, t4, t1
    sub t4, t4, t3
    sd t4, TV2(sp)
    sd t1, TI2(sp)
    VSTEP RES2, PG_back2
    ld t1, TV2(sp)
    ld t2, TI2(sp)
    slli t2, t2, 3
    add t2, s1, t2
    sd t1, 0(t2)
    VSTEP RES2, PG_back2
    # c = (2a + 6 + n) mod 17
    slli t1, s3, 1
    addi t1, t1, 6
    add a0, t1, s2
    li a1, 17
    call vex_mod
    sd a0, TV2(sp)
    VSTEP RES2, PG_back2
    ld s5, TV2(sp)
    VSTEP RES2, PG_back2
    # arr[0] = EQ(5, d)
    addi t1, s6, -5
    snez t1, t1
    sd t1, TV2(sp)
    VSTEP RES2, PG_back2
    ld t1, TV2(sp)
    sd t1, 0(s1)
    VSTEP RES2, PG_back2
    # c = ((3 - d) - (a - i20)) mod 13
    ld t1, I20(sp)
    sub t1, s3, t1
    li t2, 3
    sub t2, t2, s6
    sub a0, t2, t1
    li a1, 13
    call vex_mod
    sd a0, TV2(sp)
    VSTEP RES2, PG_back2
    ld s5, TV2(sp)
    VSTEP RES2, PG_back2
    ld t1, I20(sp)
    addi t1, t1, 1
    sd t1, TV2(sp)
    VSTEP RES2, PG_back2
    ld t1, TV2(sp)
    sd t1, I20(sp)
    VSTEP RES2, PG_back2
    j PG_b2_w
PG_b2_wend:
    # c = (d + c) mod 11
    add a0, s6, s5
    li a1, 11
    call vex_mod
    sd a0, TV2(sp)
    VSTEP RES2, PG_back2
    ld s5, TV2(sp)
    VSTEP RES2, PG_back2
    li t0, 1
    sd t0, DONE2(sp)
    j PG_back2

PG_b3:
    # d = GT(b - a, k) - (NE(b + k, 6) + c)
    sub t1, s4, s3
    slt t1, s7, t1
    xori t1, t1, 1
    add t2, s4, s7
    addi t2, t2, -6
    seqz t2, t2
    add t2, t2, s5
    sub t1, t1, t2
    sd t1, TV3(sp)
    VSTEP RES3, PG_back3
    ld s6, TV3(sp)
    VSTEP RES3, PG_back3
    VSTEP RES3, PG_back3
    li t0, 1
    sd t0, I21(sp)
    VSTEP RES3, PG_back3
PG_b3_w:
    ld t0, I21(sp)
    sub t0, s2, t0
    beqz t0, PG_b3_wend
    # cond NE(d + n - k, 3 - 2b - i21)
    add t1, s6, s2
    sub t1, t1, s7
    slli t2, s4, 1
    li t3, 3
    sub t2, t3, t2
    ld t3, I21(sp)
    sub t2, t2, t3
    sub t1, t1, t2
    seqz t1, t1
    bnez t1, PG_b3_else
    # b = (c*R3 - LT(h1(i21,1), i21)) - (b + k + 4)
    ld a0, I21(sp)
    li a1, 1
    call h1
    ld t1, I21(sp)
    slt t1, a0, t1
    xori t1, t1, 1
    ld t2, 16(s1)
    mul t2, s5, t2
    sub t2, t2, t1
    add t3, s4, s7
    addi t3, t3, 4
    sub t2, t2, t3
    sd t2, TV3(sp)
    VSTEP RES3, PG_back3
    ld s4, TV3(sp)
    VSTEP RES3, PG_back3
    # arr[i21] = 6 - R1
    ld t1, 0(s1)
    li t2, 6
    sub t1, t2, t1
    ld t2, I21(sp)
    sd t1, TV3(sp)
    sd t2, TI3(sp)
    VSTEP RES3, PG_back3
    ld t1, TV3(sp)
    ld t2, TI3(sp)
    slli t2, t2, 3
    add t2, s1, t2
    sd t1, 0(t2)
    VSTEP RES3, PG_back3
    j PG_b3_endif
PG_b3_else:
    # k = EQ(R(i21), -8)
    ld t1, I21(sp)
    slli t1, t1, 3
    add t1, s1, t1
    ld t1, -8(t1)
    addi t1, t1, 8
    snez t1, t1
    sd t1, TV3(sp)
    VSTEP RES3, PG_back3
    ld s7, TV3(sp)
    VSTEP RES3, PG_back3
PG_b3_endif:
    ld t1, I21(sp)
    addi t1, t1, 1
    sd t1, TV3(sp)
    VSTEP RES3, PG_back3
    ld t1, TV3(sp)
    sd t1, I21(sp)
    VSTEP RES3, PG_back3
    j PG_b3_w
PG_b3_wend:
    # c = h2(n,b) + NE(LT(h1(d,k),3), n + a + d)
    mv a0, s2
    mv a1, s4
    call h2
    mv s9, a0
    mv a0, s6
    mv a1, s7
    call h1
    slti t1, a0, 3
    xori t1, t1, 1
    add t2, s2, s3
    add t2, t2, s6
    sub t1, t1, t2
    seqz t1, t1
    add t1, s9, t1
    sd t1, TV3(sp)
    VSTEP RES3, PG_back3
    ld s5, TV3(sp)
    VSTEP RES3, PG_back3
    li t0, 1
    sd t0, DONE3(sp)
    j PG_back3
PG_end:

    # ===== par H (reversed, 2 branches) =====
    lla t0, PH_b1
    sd t0, RES1(sp)
    lla t0, PH_b2
    sd t0, RES2(sp)
    sd zero, DONE1(sp)
    sd zero, DONE2(sp)
PH_loop:
    ld t0, DONE2(sp)
    bnez t0, PH_back2
    li s8, 2
    ld t0, RES2(sp)
    jr t0
PH_back2:
    ld t0, DONE1(sp)
    bnez t0, PH_back1
    li s8, 1
    ld t0, RES1(sp)
    jr t0
PH_back1:
    ld t0, DONE1(sp)
    ld t1, DONE2(sp)
    and t0, t0, t1
    beqz t0, PH_loop
    j L_final

PH_b1:
    VSTEP RES1, PH_back1
    li t0, 1
    sd t0, I22(sp)
    VSTEP RES1, PH_back1
PH_b1_w:
    ld t0, I22(sp)
    sub t0, s2, t0
    beqz t0, PH_b1_wend
    # cond 8 - ((LT(c, d*R(n)*c) - a) - LT(R(i22+1)*c, R3))
    slli t1, s2, 3
    add t1, s1, t1
    ld t1, -8(t1)
    mul t1, t1, s5
    mul t1, s6, t1
    slt t1, s5, t1
    xori t1, t1, 1
    sub t1, t1, s3
    ld t2, I22(sp)
    slli t2, t2, 3
    add t2, s1, t2
    ld t2, 0(t2)
    mul t2, t2, s5
    ld t3, 16(s1)
    slt t2, t2, t3
    xori t2, t2, 1
    sub t1, t1, t2
    li t3, 8
    sub t1, t3, t1
    bnez t1, PH_b1_else
    # b = 5 - k
    li t1, 5
    sub t1, t1, s7
    sd t1, TV1(sp)
    VSTEP RES1, PH_back1
    ld s4, TV1(sp)
    VSTEP RES1, PH_back1
    j PH_b1_endif
PH_b1_else:
    # a = GT(GT(R(i22+1)^2, 8), 8 + c)
    ld t1, I22(sp)
    slli t1, t1, 3
    add t1, s1, t1
    ld t1, 0(t1)
    mul t1, t1, t1
    li t2, 8
    slt t1, t2, t1
    xori t1, t1, 1
    addi t2, s5, 8
    slt t1, t2, t1
    xori t1, t1, 1
    sd t1, TV1(sp)
    VSTEP RES1, PH_back1
    ld s3, TV1(sp)
    VSTEP RES1, PH_back1
PH_b1_endif:
    ld t1, I22(sp)
    addi t1, t1, 1
    sd t1, TV1(sp)
    VSTEP RES1, PH_back1
    ld t1, TV1(sp)
    sd t1, I22(sp)
    VSTEP RES1, PH_back1
    j PH_b1_w
PH_b1_wend:
    # a = (R2 - n) + EQ(b, 6)
    ld t1, 8(s1)
    sub t1, t1, s2
    addi t2, s4, -6
    snez t2, t2
    add t1, t1, t2
    sd t1, TV1(sp)
    VSTEP RES1, PH_back1
    ld s3, TV1(sp)
    VSTEP RES1, PH_back1
    # d = b - LT(n, EQ(R(n), c))
    slli t1, s2, 3
    add t1, s1, t1
    ld t1, -8(t1)
    sub t1, t1, s5
    snez t1, t1
    slt t1, s2, t1
    xori t1, t1, 1
    sub t1, s4, t1
    sd t1, TV1(sp)
    VSTEP RES1, PH_back1
    ld s6, TV1(sp)
    VSTEP RES1, PH_back1
    li t0, 1
    sd t0, DONE1(sp)
    j PH_back1

PH_b2:
    # arr[3] = c + EQ(d, R(n) + k)
    slli t1, s2, 3
    add t1, s1, t1
    ld t1, -8(t1)
    add t1, t1, s7
    sub t1, s6, t1
    snez t1, t1
    add t1, s5, t1
    sd t1, TV2(sp)
    VSTEP RES2, PH_back2
    ld t1, TV2(sp)
    sd t1, 24(s1)
    VSTEP RES2, PH_back2
    VSTEP RES2, PH_back2
    li t0, 1
    sd t0, I23(sp)
    VSTEP RES2, PH_back2
PH_b2_w:
    ld t0, I23(sp)
    sub t0, s2, t0
    beqz t0, PH_b2_wend
    # a = i23 - n - k
    ld t1, I23(sp)
    sub t1, t1, s2
    sub t1, t1, s7
    sd t1, TV2(sp)
    VSTEP RES2, PH_back2
    ld s3, TV2(sp)
    VSTEP RES2, PH_back2
    ld t1, I23(sp)
    addi t1, t1, 1
    sd t1, TV2(sp)
    VSTEP RES2, PH_back2
    ld t1, TV2(sp)
    sd t1, I23(sp)
    VSTEP RES2, PH_back2
    j PH_b2_w
PH_b2_wend:
    # k = 8 * ((2 - (R(n) - n)) * (a - (R(n) - k)))
    slli t1, s2, 3
    add t1, s1, t1
    ld t1, -8(t1)
    sub t2, t1, s2
    li t3, 2
    sub t2, t3, t2
    sub t3, t1, s7
    sub t3, s3, t3
    mul t2, t2, t3
    slli t2, t2, 3
    sd t2, TV2(sp)
    VSTEP RES2, PH_back2
    ld s7, TV2(sp)
    VSTEP RES2, PH_back2
    # d = d mod 13
    mv a0, s6
    li a1, 13
    call vex_mod
    sd a0, TV2(sp)
    VSTEP RES2, PH_back2
    ld s6, TV2(sp)
    VSTEP RES2, PH_back2
    li t0, 1
    sd t0, DONE2(sp)
    j PH_back2

# ---------------------------------------------------------------
L_final:
    sd zero, VS(sp)
    li t0, 1
    sd t0, VQ(sp)
L_wq:
    ld t0, VQ(sp)
    addi t1, s2, 1
    sub t0, t0, t1
    beqz t0, L_wq_end
    ld t1, VQ(sp)
    slli t2, t1, 3
    add t2, s1, t2
    ld t2, -8(t2)
    ld t3, VS(sp)
    li t4, 3
    mul t3, t3, t4
    add t3, t3, t2
    sd t3, VS(sp)
    addi t1, t1, 1
    sd t1, VQ(sp)
    j L_wq
L_wq_end:
    # P = LT(b,k) - (b + k) - a
    slt t1, s4, s7
    xori t1, t1, 1
    add t2, s4, s7
    sub t1, t1, t2
    sub t1, t1, s3
    # Q = 4 + d * LE(b, k)
    slt t2, s7, s4
    mul t2, s6, t2
    addi t2, t2, 4
    # U = c - d - 6
    sub t3, s5, s6
    addi t3, t3, -6
    ld t4, VS(sp)
    add a0, t4, t1
    add a0, a0, t2
    add a0, a0, t3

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
    addi sp, sp, 400
    ret
