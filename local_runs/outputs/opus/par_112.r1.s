    .text

.macro STEP resoff, after
    ld t0, 112(sp)
    addi t0, t0, -1
    sd t0, 112(sp)
    bnez t0, .Lst\@
    lla t1, .Lst\@
    sd t1, \resoff(sp)
    j \after
.Lst\@:
.endm

# floor division a0 / a1 -> a0 (clobbers t0-t2)
vex_fdiv:
    div t0, a0, a1
    rem t1, a0, a1
    beqz t1, 1f
    xor t2, t1, a1
    bgez t2, 1f
    addi t0, t0, -1
1:
    mv a0, t0
    ret

# floor modulo a0 % a1 -> a0 (clobbers t0-t2)
vex_fmod:
    rem t1, a0, a1
    beqz t1, 1f
    xor t2, t1, a1
    bgez t2, 1f
    add t1, t1, a1
1:
    mv a0, t1
    ret

# h1(x=a0, y=a1)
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
    add t4, t3, a1
    slt t5, t3, t4
    xori t5, t5, 1
    add t6, a0, t5
    sub t6, t6, a1
    addi t6, t6, 7
    sub t0, a0, t6
    snez t0, t0
    neg a0, t0
    ret

# h2(x=a0, y=a1)
h2:
    mul t0, a0, a1
    sub t0, a1, t0
    snez a0, t0
    ret

    .globl solve
solve:
    addi sp, sp, -208
    sd ra, 0(sp)
    sd s1, 8(sp)
    mv s1, a0
    sd a1, 16(sp)
    sd a2, 24(sp)

    # a = 1
    li t0, 1
    sd t0, 32(sp)
    # b = n + (n+k)*R(4)
    ld t0, 16(sp)
    ld t1, 24(sp)
    add t2, t0, t1
    ld t3, 24(s1)
    mul t2, t2, t3
    add t2, t0, t2
    sd t2, 40(sp)
    # c
    ld t0, 32(sp)
    addi t1, t0, 5
    slt t1, t1, t0
    xori t1, t1, 1
    ld t2, 16(sp)
    slli t2, t2, 3
    add t2, s1, t2
    ld t2, -8(t2)
    slt t3, t2, t0
    xori t3, t3, 1
    ld t4, 24(sp)
    add t4, t4, t2
    slt t4, t4, t3
    xori t4, t4, 1
    add t1, t1, t4
    addi t1, t1, 6
    sd t1, 48(sp)
    # d = 0
    sd zero, 56(sp)
    # if (b + LE(d,8))
    ld t0, 56(sp)
    li t1, 8
    slt t1, t1, t0
    ld t2, 40(sp)
    add t0, t2, t1
    bnez t0, .LELSE_MAIN

    # ---------------- par 1 ----------------
    lla t0, .LP1_B1
    sd t0, 120(sp)
    lla t0, .LP1_B2
    sd t0, 128(sp)
    sd zero, 136(sp)
    sd zero, 144(sp)
.LP1_LOOP:
    ld t0, 136(sp)
    bnez t0, .LP1_A1
    li t0, 1
    sd t0, 112(sp)
    ld t0, 120(sp)
    jr t0
.LP1_A1:
    ld t0, 144(sp)
    bnez t0, .LP1_A2
    li t0, 2
    sd t0, 112(sp)
    ld t0, 128(sp)
    jr t0
.LP1_A2:
    ld t0, 136(sp)
    ld t1, 144(sp)
    and t0, t0, t1
    beqz t0, .LP1_LOOP
    j .LP1_END

    # ---- par1 branch 1 ----
.LP1_B1:
    # arr[3] = b*n
    ld t2, 40(sp)
    ld t3, 16(sp)
    mul t2, t2, t3
    sd t2, 152(sp)
    STEP 120, .LP1_A1
    ld t2, 152(sp)
    sd t2, 24(s1)
    STEP 120, .LP1_A1
    # let i1 = 1
    li t2, 1
    sd t2, 152(sp)
    STEP 120, .LP1_A1
    ld t2, 152(sp)
    sd t2, 64(sp)
    STEP 120, .LP1_A1
.LP1_B1_W:
    ld t2, 16(sp)
    ld t3, 64(sp)
    sub t2, t2, t3
    beqz t2, .LP1_B1_WE
    # a = k - (7a - 20)
    ld t2, 24(sp)
    ld t3, 32(sp)
    li t4, 7
    mul t3, t3, t4
    addi t3, t3, -20
    sub t2, t2, t3
    sd t2, 152(sp)
    STEP 120, .LP1_A1
    ld t2, 152(sp)
    sd t2, 32(sp)
    STEP 120, .LP1_A1
    # if (d - k)
    ld t2, 56(sp)
    ld t3, 24(sp)
    sub t2, t2, t3
    bnez t2, .LP1_B1_E1
    # a = 6 - EQ(k, R(i1)+i1)
    ld t3, 64(sp)
    slli t4, t3, 3
    add t4, s1, t4
    ld t4, -8(t4)
    add t4, t4, t3
    ld t5, 24(sp)
    sub t4, t5, t4
    snez t4, t4
    li t5, 6
    sub t4, t5, t4
    sd t4, 152(sp)
    STEP 120, .LP1_A1
    ld t2, 152(sp)
    sd t2, 32(sp)
    STEP 120, .LP1_A1
    # b = R(i1+1) + (h1(n,b) - c)
    ld a0, 16(sp)
    ld a1, 40(sp)
    call h1
    ld t3, 64(sp)
    slli t3, t3, 3
    add t3, s1, t3
    ld t3, 0(t3)
    ld t4, 48(sp)
    sub a0, a0, t4
    add a0, t3, a0
    sd a0, 152(sp)
    STEP 120, .LP1_A1
    ld t2, 152(sp)
    sd t2, 40(sp)
    STEP 120, .LP1_A1
    j .LP1_B1_IE1
.LP1_B1_E1:
    # a = LT(LT(c,R(i1)), (c - R(n)) - LT(k,d))
    ld t3, 48(sp)
    ld t4, 64(sp)
    slli t4, t4, 3
    add t4, s1, t4
    ld t4, -8(t4)
    slt t5, t3, t4
    xori t5, t5, 1
    ld t6, 16(sp)
    slli t6, t6, 3
    add t6, s1, t6
    ld t6, -8(t6)
    sub t6, t3, t6
    ld a2, 24(sp)
    ld a3, 56(sp)
    slt a2, a2, a3
    xori a2, a2, 1
    sub t6, t6, a2
    slt t5, t5, t6
    xori t5, t5, 1
    sd t5, 152(sp)
    STEP 120, .LP1_A1
    ld t2, 152(sp)
    sd t2, 32(sp)
    STEP 120, .LP1_A1
.LP1_B1_IE1:
    # i1 = i1 + 1
    ld t2, 64(sp)
    addi t2, t2, 1
    sd t2, 152(sp)
    STEP 120, .LP1_A1
    ld t2, 152(sp)
    sd t2, 64(sp)
    STEP 120, .LP1_A1
    j .LP1_B1_W
.LP1_B1_WE:
    # d = 1 - LT(n*a, a)
    ld t2, 16(sp)
    ld t3, 32(sp)
    mul t4, t2, t3
    slt t4, t4, t3
    xori t4, t4, 1
    li t5, 1
    sub t4, t5, t4
    sd t4, 152(sp)
    STEP 120, .LP1_A1
    ld t2, 152(sp)
    sd t2, 56(sp)
    STEP 120, .LP1_A1
    # if (3 * (R(n) * LT(a, c+8)))
    ld t2, 32(sp)
    ld t3, 48(sp)
    addi t3, t3, 8
    slt t2, t2, t3
    xori t2, t2, 1
    ld t3, 16(sp)
    slli t3, t3, 3
    add t3, s1, t3
    ld t3, -8(t3)
    mul t2, t2, t3
    li t3, 3
    mul t2, t2, t3
    bnez t2, .LP1_B1_E2
    # a = (n + h1(n,n)) / EQ(c, b - c)
    ld a0, 16(sp)
    mv a1, a0
    call h1
    ld t2, 16(sp)
    add a0, t2, a0
    ld t3, 48(sp)
    ld t4, 40(sp)
    sub t4, t4, t3
    sub t4, t3, t4
    snez a1, t4
    call vex_fdiv
    sd a0, 152(sp)
    STEP 120, .LP1_A1
    ld t2, 152(sp)
    sd t2, 32(sp)
    STEP 120, .LP1_A1
    # k = k % 11
    ld a0, 24(sp)
    li a1, 11
    call vex_fmod
    sd a0, 152(sp)
    STEP 120, .LP1_A1
    ld t2, 152(sp)
    sd t2, 24(sp)
    STEP 120, .LP1_A1
    j .LP1_B1_IE2
.LP1_B1_E2:
    # arr[2] = c - (n - EQ(a+n-c, a))
    ld t2, 48(sp)
    ld t3, 16(sp)
    ld t4, 32(sp)
    add t5, t4, t3
    sub t5, t5, t2
    sub t5, t5, t4
    snez t5, t5
    sub t5, t3, t5
    sub t5, t2, t5
    sd t5, 152(sp)
    STEP 120, .LP1_A1
    ld t2, 152(sp)
    sd t2, 16(s1)
    STEP 120, .LP1_A1
    # arr[3] = c / (LT(d, n - R1) - GT(k / (Rn % n), R3))
    ld t2, 16(sp)
    slli t2, t2, 3
    add t2, s1, t2
    ld a0, -8(t2)
    ld a1, 16(sp)
    call vex_fmod
    mv a1, a0
    ld a0, 24(sp)
    call vex_fdiv
    ld t2, 16(s1)
    slt t3, t2, a0
    xori t3, t3, 1
    ld t4, 0(s1)
    ld t5, 16(sp)
    sub t5, t5, t4
    ld t6, 56(sp)
    slt t6, t6, t5
    xori t6, t6, 1
    sub a1, t6, t3
    ld a0, 48(sp)
    call vex_fdiv
    sd a0, 152(sp)
    STEP 120, .LP1_A1
    ld t2, 152(sp)
    sd t2, 24(s1)
    STEP 120, .LP1_A1
.LP1_B1_IE2:
    li t0, 1
    sd t0, 136(sp)
    j .LP1_A1

    # ---- par1 branch 2 ----
.LP1_B2:
    # let i2 = 1
    li t2, 1
    sd t2, 168(sp)
    STEP 128, .LP1_A2
    ld t2, 168(sp)
    sd t2, 72(sp)
    STEP 128, .LP1_A2
.LP1_B2_W:
    ld t2, 72(sp)
    ld t3, 16(sp)
    sub t2, t2, t3
    beqz t2, .LP1_B2_WE
    # if (n != d)
    ld t2, 16(sp)
    ld t3, 56(sp)
    beq t2, t3, .LP1_B2_E
    # b = i2 - 7
    ld t2, 72(sp)
    addi t2, t2, -7
    sd t2, 168(sp)
    STEP 128, .LP1_A2
    ld t2, 168(sp)
    sd t2, 40(sp)
    STEP 128, .LP1_A2
    # d = (GT(k,8) - 8) * R(n - i2)
    ld t2, 24(sp)
    li t3, 8
    slt t2, t3, t2
    xori t2, t2, 1
    addi t2, t2, -8
    ld t3, 16(sp)
    ld t4, 72(sp)
    sub t3, t3, t4
    slli t3, t3, 3
    add t3, s1, t3
    ld t3, -8(t3)
    mul t2, t2, t3
    sd t2, 168(sp)
    STEP 128, .LP1_A2
    ld t2, 168(sp)
    sd t2, 56(sp)
    STEP 128, .LP1_A2
    j .LP1_B2_IE
.LP1_B2_E:
    # d = d % 23
    ld a0, 56(sp)
    li a1, 23
    call vex_fmod
    sd a0, 168(sp)
    STEP 128, .LP1_A2
    ld t2, 168(sp)
    sd t2, 56(sp)
    STEP 128, .LP1_A2
    # arr[i2] = k - 4 + n
    ld t2, 24(sp)
    addi t2, t2, -4
    ld t3, 16(sp)
    add t2, t2, t3
    sd t2, 168(sp)
    ld t3, 72(sp)
    sd t3, 176(sp)
    STEP 128, .LP1_A2
    ld t2, 168(sp)
    ld t3, 176(sp)
    slli t3, t3, 3
    add t3, s1, t3
    sd t2, 0(t3)
    STEP 128, .LP1_A2
    # arr[i2] = a / R(n)
    ld t2, 16(sp)
    slli t2, t2, 3
    add t2, s1, t2
    ld a1, -8(t2)
    ld a0, 32(sp)
    call vex_fdiv
    sd a0, 168(sp)
    ld t3, 72(sp)
    sd t3, 176(sp)
    STEP 128, .LP1_A2
    ld t2, 168(sp)
    ld t3, 176(sp)
    slli t3, t3, 3
    add t3, s1, t3
    sd t2, 0(t3)
    STEP 128, .LP1_A2
.LP1_B2_IE:
    # c = ((d - a) + R(i2+1)) % 7
    ld t2, 56(sp)
    ld t3, 32(sp)
    sub t2, t2, t3
    ld t3, 72(sp)
    slli t3, t3, 3
    add t3, s1, t3
    ld t3, 0(t3)
    add a0, t2, t3
    li a1, 7
    call vex_fmod
    sd a0, 168(sp)
    STEP 128, .LP1_A2
    ld t2, 168(sp)
    sd t2, 48(sp)
    STEP 128, .LP1_A2
    # i2 = i2 + 1
    ld t2, 72(sp)
    addi t2, t2, 1
    sd t2, 168(sp)
    STEP 128, .LP1_A2
    ld t2, 168(sp)
    sd t2, 72(sp)
    STEP 128, .LP1_A2
    j .LP1_B2_W
.LP1_B2_WE:
    # arr[2] = R(1) + b
    ld t2, 0(s1)
    ld t3, 40(sp)
    add t2, t2, t3
    sd t2, 168(sp)
    STEP 128, .LP1_A2
    ld t2, 168(sp)
    sd t2, 16(s1)
    STEP 128, .LP1_A2
    # b = EQ(R3, h2(d,k) + c)
    ld a0, 56(sp)
    ld a1, 24(sp)
    call h2
    ld t2, 48(sp)
    add a0, a0, t2
    ld t3, 16(s1)
    sub t3, t3, a0
    snez t3, t3
    sd t3, 168(sp)
    STEP 128, .LP1_A2
    ld t2, 168(sp)
    sd t2, 40(sp)
    STEP 128, .LP1_A2
    li t0, 1
    sd t0, 144(sp)
    j .LP1_A2

.LP1_END:
    # arr[2] = R4 % LT((R1 - 17) % d, d)
    ld a0, 0(s1)
    addi a0, a0, -17
    ld a1, 56(sp)
    call vex_fmod
    ld t3, 56(sp)
    slt a1, a0, t3
    xori a1, a1, 1
    ld a0, 24(s1)
    call vex_fmod
    sd a0, 16(s1)
    j .LAFTER_IF

.LELSE_MAIN:
    # if (n + d)
    ld t2, 16(sp)
    ld t3, 56(sp)
    add t2, t2, t3
    bnez t2, .LEM_E1
    # c = 7 * LE(d, Rn)
    ld t2, 16(sp)
    slli t2, t2, 3
    add t2, s1, t2
    ld t2, -8(t2)
    ld t3, 56(sp)
    slt t4, t2, t3
    li t5, 7
    mul t4, t4, t5
    sd t4, 48(sp)
    # k = NE(5, a*n - c)
    ld t2, 32(sp)
    ld t3, 16(sp)
    mul t2, t2, t3
    ld t3, 48(sp)
    sub t2, t2, t3
    addi t2, t2, -5
    seqz t2, t2
    sd t2, 24(sp)
    j .LEM_IE1
.LEM_E1:
    # if (c + LT(R1, c))
    ld t2, 0(s1)
    ld t3, 48(sp)
    slt t4, t2, t3
    xori t4, t4, 1
    add t4, t3, t4
    bnez t4, .LEM_E2
    # arr[1] = 6 - d
    ld t2, 56(sp)
    li t3, 6
    sub t3, t3, t2
    sd t3, 8(s1)
    # c = k % LT(1, Rn*a)
    ld t2, 16(sp)
    slli t2, t2, 3
    add t2, s1, t2
    ld t3, -8(t2)
    ld t4, 32(sp)
    mul t3, t3, t4
    li t4, 1
    slt a1, t4, t3
    xori a1, a1, 1
    ld a0, 24(sp)
    call vex_fmod
    sd a0, 48(sp)
    j .LEM_IE1
.LEM_E2:
    # d = (d + k) * c + a
    ld t2, 56(sp)
    ld t3, 24(sp)
    add t2, t2, t3
    ld t3, 48(sp)
    mul t2, t2, t3
    ld t3, 32(sp)
    add t2, t2, t3
    sd t2, 56(sp)
    # a = 2 + R4 + c * ((a + 13 - d) / a)
    ld t3, 32(sp)
    ld t4, 56(sp)
    addi a0, t3, 13
    sub a0, a0, t4
    mv a1, t3
    call vex_fdiv
    ld t3, 48(sp)
    mul a0, a0, t3
    ld t4, 24(s1)
    add a0, a0, t4
    addi a0, a0, 2
    sd a0, 32(sp)
.LEM_IE1:
    # b = b - EQ(n, k)
    ld t2, 16(sp)
    ld t3, 24(sp)
    sub t2, t2, t3
    snez t2, t2
    ld t3, 40(sp)
    sub t3, t3, t2
    sd t3, 40(sp)

    # ---------------- par 2 (reverse order) ----------------
    lla t0, .LP2_B1
    sd t0, 120(sp)
    lla t0, .LP2_B2
    sd t0, 128(sp)
    sd zero, 136(sp)
    sd zero, 144(sp)
.LP2_LOOP:
    ld t0, 144(sp)
    bnez t0, .LP2_A2
    li t0, 2
    sd t0, 112(sp)
    ld t0, 128(sp)
    jr t0
.LP2_A2:
    ld t0, 136(sp)
    bnez t0, .LP2_A1
    li t0, 1
    sd t0, 112(sp)
    ld t0, 120(sp)
    jr t0
.LP2_A1:
    ld t0, 136(sp)
    ld t1, 144(sp)
    and t0, t0, t1
    beqz t0, .LP2_LOOP
    j .LAFTER_IF

    # ---- par2 branch 1 ----
.LP2_B1:
    # arr[0] = d - GT(k, c)
    ld t2, 24(sp)
    ld t3, 48(sp)
    slt t4, t3, t2
    xori t4, t4, 1
    ld t2, 56(sp)
    sub t2, t2, t4
    sd t2, 152(sp)
    STEP 120, .LP2_A1
    ld t2, 152(sp)
    sd t2, 0(s1)
    STEP 120, .LP2_A1
    # let i3 = 1
    li t2, 1
    sd t2, 152(sp)
    STEP 120, .LP2_A1
    ld t2, 152(sp)
    sd t2, 80(sp)
    STEP 120, .LP2_A1
.LP2_B1_W:
    ld t2, 16(sp)
    ld t3, 80(sp)
    sub t2, t2, t3
    beqz t2, .LP2_B1_WE
    # b = R3 * (n - (NE(R1, i3) - c))
    ld t2, 0(s1)
    ld t3, 80(sp)
    sub t2, t2, t3
    seqz t2, t2
    ld t3, 48(sp)
    sub t2, t2, t3
    ld t3, 16(sp)
    sub t2, t3, t2
    ld t3, 16(s1)
    mul t2, t3, t2
    sd t2, 152(sp)
    STEP 120, .LP2_A1
    ld t2, 152(sp)
    sd t2, 40(sp)
    STEP 120, .LP2_A1
    # i3 = i3 + 1
    ld t2, 80(sp)
    addi t2, t2, 1
    sd t2, 152(sp)
    STEP 120, .LP2_A1
    ld t2, 152(sp)
    sd t2, 80(sp)
    STEP 120, .LP2_A1
    j .LP2_B1_W
.LP2_B1_WE:
    # c = 13 % c
    li a0, 13
    ld a1, 48(sp)
    call vex_fmod
    sd a0, 152(sp)
    STEP 120, .LP2_A1
    ld t2, 152(sp)
    sd t2, 48(sp)
    STEP 120, .LP2_A1
    li t0, 1
    sd t0, 136(sp)
    j .LP2_A1

    # ---- par2 branch 2 ----
.LP2_B2:
    # let i4 = 1
    li t2, 1
    sd t2, 168(sp)
    STEP 128, .LP2_A2
    ld t2, 168(sp)
    sd t2, 88(sp)
    STEP 128, .LP2_A2
.LP2_B2_W:
    ld t2, 16(sp)
    ld t3, 88(sp)
    sub t2, t2, t3
    beqz t2, .LP2_B2_WE
    # d = LT(R(n - i4), i4)
    ld t2, 16(sp)
    ld t3, 88(sp)
    sub t2, t2, t3
    slli t2, t2, 3
    add t2, s1, t2
    ld t2, -8(t2)
    slt t2, t2, t3
    xori t2, t2, 1
    sd t2, 168(sp)
    STEP 128, .LP2_A2
    ld t2, 168(sp)
    sd t2, 56(sp)
    STEP 128, .LP2_A2
    # if ((a / (9 - (c + n))) * (Rn - 1))
    ld t2, 48(sp)
    ld t3, 16(sp)
    add t2, t2, t3
    li t3, 9
    sub a1, t3, t2
    ld a0, 32(sp)
    call vex_fdiv
    ld t2, 16(sp)
    slli t2, t2, 3
    add t2, s1, t2
    ld t2, -8(t2)
    addi t2, t2, -1
    mul a0, a0, t2
    bnez a0, .LP2_B2_E
    # arr[i4] = d + c / (h1(a, n) + R(i4))
    ld a0, 32(sp)
    ld a1, 16(sp)
    call h1
    ld t3, 88(sp)
    slli t3, t3, 3
    add t3, s1, t3
    ld t3, -8(t3)
    add a1, a0, t3
    ld a0, 48(sp)
    call vex_fdiv
    ld t3, 56(sp)
    add a0, t3, a0
    sd a0, 168(sp)
    ld t3, 88(sp)
    sd t3, 176(sp)
    STEP 128, .LP2_A2
    ld t2, 168(sp)
    ld t3, 176(sp)
    slli t3, t3, 3
    add t3, s1, t3
    sd t2, 0(t3)
    STEP 128, .LP2_A2
    # d = i4 - (k + 6) * LE(G3, G2)
    ld t3, 48(sp)
    li t4, 3
    slt a0, t3, t4
    ld t3, 88(sp)
    slli t3, t3, 3
    add t3, s1, t3
    ld a1, 0(t3)
    call vex_fmod
    sd a0, 184(sp)
    ld t3, 88(sp)
    ld t4, 32(sp)
    mul t4, t4, t3
    ld t5, 16(sp)
    sub a1, t5, t4
    slli t3, t3, 3
    add t3, s1, t3
    ld a0, -8(t3)
    call vex_fmod
    ld a1, 88(sp)
    call vex_fmod
    ld t3, 184(sp)
    slt t4, t3, a0
    ld t5, 24(sp)
    addi t5, t5, 6
    mul t4, t4, t5
    ld t5, 88(sp)
    sub t4, t5, t4
    sd t4, 168(sp)
    STEP 128, .LP2_A2
    ld t2, 168(sp)
    sd t2, 56(sp)
    STEP 128, .LP2_A2
    j .LP2_B2_IE
.LP2_B2_E:
    # arr[i4] = (1 + c) + (Rn - 2c)
    ld t2, 48(sp)
    ld t3, 16(sp)
    slli t3, t3, 3
    add t3, s1, t3
    ld t3, -8(t3)
    slli t4, t2, 1
    sub t3, t3, t4
    addi t2, t2, 1
    add t2, t2, t3
    sd t2, 168(sp)
    ld t3, 88(sp)
    sd t3, 176(sp)
    STEP 128, .LP2_A2
    ld t2, 168(sp)
    ld t3, 176(sp)
    slli t3, t3, 3
    add t3, s1, t3
    sd t2, 0(t3)
    STEP 128, .LP2_A2
    # d = b * EQ(1, c)
    ld t2, 48(sp)
    addi t2, t2, -1
    snez t2, t2
    ld t3, 40(sp)
    mul t2, t3, t2
    sd t2, 168(sp)
    STEP 128, .LP2_A2
    ld t2, 168(sp)
    sd t2, 56(sp)
    STEP 128, .LP2_A2
    # c = c % 11
    ld a0, 48(sp)
    li a1, 11
    call vex_fmod
    sd a0, 168(sp)
    STEP 128, .LP2_A2
    ld t2, 168(sp)
    sd t2, 48(sp)
    STEP 128, .LP2_A2
.LP2_B2_IE:
    # i4 = i4 + 1
    ld t2, 88(sp)
    addi t2, t2, 1
    sd t2, 168(sp)
    STEP 128, .LP2_A2
    ld t2, 168(sp)
    sd t2, 88(sp)
    STEP 128, .LP2_A2
    j .LP2_B2_W
.LP2_B2_WE:
    # c = c + (a - 1)
    ld t2, 48(sp)
    ld t3, 32(sp)
    add t2, t2, t3
    addi t2, t2, -1
    sd t2, 168(sp)
    STEP 128, .LP2_A2
    ld t2, 168(sp)
    sd t2, 48(sp)
    STEP 128, .LP2_A2
    li t0, 1
    sd t0, 144(sp)
    j .LP2_A2

.LAFTER_IF:
    sd zero, 96(sp)
    li t0, 1
    sd t0, 104(sp)
.LFL:
    ld t2, 16(sp)
    addi t2, t2, 1
    ld t3, 104(sp)
    sub t2, t2, t3
    beqz t2, .LFLE
    ld t2, 96(sp)
    li t4, 3
    mul t2, t2, t4
    slli t3, t3, 3
    add t3, s1, t3
    ld t3, -8(t3)
    add t2, t2, t3
    sd t2, 96(sp)
    ld t3, 104(sp)
    addi t3, t3, 1
    sd t3, 104(sp)
    j .LFL
.LFLE:
    ld t2, 56(sp)
    ld t3, 24(sp)
    mul t2, t2, t3
    ld t3, 48(sp)
    add t2, t2, t3
    ld t3, 96(sp)
    add a0, t2, t3
    ld ra, 0(sp)
    ld s1, 8(sp)
    addi sp, sp, 208
    ret
