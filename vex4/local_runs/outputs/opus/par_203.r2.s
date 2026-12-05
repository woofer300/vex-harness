    .text

    .equ O_RA, 0
    .equ O_S1, 8
    .equ O_N, 16
    .equ O_K, 24
    .equ O_A, 32
    .equ O_B, 40
    .equ O_C, 48
    .equ O_D, 56
    .equ O_I1, 64
    .equ O_I2, 72
    .equ O_I3, 80
    .equ O_I4, 88
    .equ O_I5, 96
    .equ O_I6, 104
    .equ O_I7, 112
    .equ O_I8, 120
    .equ O_I9, 128
    .equ O_I10, 136
    .equ O_S, 144
    .equ O_Q, 152
    .equ O_BUD, 160
    .equ O_R1, 168
    .equ O_R2, 176
    .equ O_R3, 184
    .equ O_F1, 192
    .equ O_F2, 200
    .equ O_F3, 208
    .equ O_TV1, 216
    .equ O_TI1, 224
    .equ O_TV2, 232
    .equ O_TI2, 240
    .equ O_TV3, 248
    .equ O_TI3, 256
    .equ FRAME, 288

    .macro bz_far reg, target
    bnez \reg, .Lbz\@
    j \target
.Lbz\@:
    .endm

    .macro bnz_far reg, target
    beqz \reg, .Lbnz\@
    j \target
.Lbnz\@:
    .endm

    # dst = arr[idx] (1-indexed read)
    .macro rdarr dst, idx
    slli \dst, \idx, 3
    add \dst, \dst, s1
    ld \dst, -8(\dst)
    .endm

    # arr[idx] = val (0-indexed write), clobbers idx
    .macro wrarr val, idx
    slli \idx, \idx, 3
    add \idx, \idx, s1
    sd \val, 0(\idx)
    .endm

    .macro STEP res, after
    ld t0, O_BUD(sp)
    addi t0, t0, -1
    sd t0, O_BUD(sp)
    bnez t0, .Lstep\@
    lla t0, .Lstep\@
    sd t0, \res(sp)
    j \after
.Lstep\@:
    .endm

    .macro SETV val, var, tv, res, after
    sd \val, \tv(sp)
    STEP \res, \after
    ld t0, \tv(sp)
    sd t0, \var(sp)
    STEP \res, \after
    .endm

    .macro SETA val, idx, tv, ti, res, after
    sd \val, \tv(sp)
    sd \idx, \ti(sp)
    STEP \res, \after
    ld t0, \tv(sp)
    ld t1, \ti(sp)
    slli t1, t1, 3
    add t1, t1, s1
    sd t0, 0(t1)
    STEP \res, \after
    .endm

# floor division a0 / a1 -> a0 (clobbers t5, t6)
vex_fdiv:
    div t5, a0, a1
    rem t6, a0, a1
    beqz t6, 1f
    xor t6, t6, a1
    bgez t6, 1f
    addi t5, t5, -1
1:
    mv a0, t5
    ret

# floor modulo a0 % a1 -> a0 (clobbers t5, t6)
vex_fmod:
    rem t5, a0, a1
    beqz t5, 1f
    xor t6, t5, a1
    bgez t6, 1f
    add t5, t5, a1
1:
    mv a0, t5
    ret

    .globl h1
h1:
    add t0, a0, a1
    slli t0, t0, 1
    seqz t0, t0
    add t0, t0, a0
    li t1, 2
    sub t1, t1, t0
    bnez t1, .Lh1_else
    slli t0, a0, 1
    add t0, t0, a1
    addi t0, t0, 1
    j .Lh1_ret
.Lh1_else:
    sub t1, t0, a1
    li t2, 5
    sub t1, t2, t1
    snez t1, t1
    slli t1, t1, 2
    mul t1, t1, a0
    addi t0, t1, 5
.Lh1_ret:
    mv a0, t0
    ret

    .globl h2
h2:
    add a0, a0, a1
    ret

    .globl solve
solve:
    addi sp, sp, -FRAME
    sd ra, O_RA(sp)
    sd s1, O_S1(sp)
    mv s1, a0
    sd a1, O_N(sp)
    sd a2, O_K(sp)

    # a = R(n) - k
    ld t0, O_N(sp)
    rdarr t1, t0
    ld t2, O_K(sp)
    sub t1, t1, t2
    sd t1, O_A(sp)
    # b = k - 8
    addi t2, t2, -8
    sd t2, O_B(sp)
    # c = R(2) / ((R(1)+5)*2)
    ld a0, 8(s1)
    ld a1, 0(s1)
    addi a1, a1, 5
    slli a1, a1, 1
    call vex_fdiv
    sd a0, O_C(sp)
    # d = (k - c > 4)
    ld t0, O_K(sp)
    ld t1, O_C(sp)
    sub t0, t0, t1
    li t1, 4
    slt t0, t1, t0
    xori t0, t0, 1
    sd t0, O_D(sp)

    # if (GT(k,n) - (b + 6))
    ld t0, O_N(sp)
    ld t1, O_K(sp)
    slt t2, t0, t1
    xori t2, t2, 1
    ld t3, O_B(sp)
    addi t3, t3, 6
    sub t2, t2, t3
    bnz_far t2, .Louter_else

    li t0, 1
    sd t0, O_I1(sp)
.Lw1:
    ld t0, O_N(sp)
    ld t1, O_I1(sp)
    sub t0, t0, t1
    bz_far t0, .Lw1_end
    # b = 7 * (GT(k,c) - fdiv(R(i1)+k, 9))
    ld t0, O_I1(sp)
    rdarr a0, t0
    ld t1, O_K(sp)
    add a0, a0, t1
    li a1, 9
    call vex_fdiv
    ld t0, O_K(sp)
    ld t1, O_C(sp)
    slt t2, t1, t0
    xori t2, t2, 1
    sub t2, t2, a0
    li t3, 7
    mul t2, t2, t3
    sd t2, O_B(sp)
    # cond = n + slt(d+a, b)
    ld t0, O_D(sp)
    ld t1, O_A(sp)
    add t0, t0, t1
    ld t1, O_B(sp)
    slt t0, t0, t1
    ld t1, O_N(sp)
    add t0, t0, t1
    bnz_far t0, .L120_else
    # cond = seqz(c - (i1 + k + 1))
    ld t0, O_I1(sp)
    ld t1, O_K(sp)
    add t0, t0, t1
    addi t0, t0, 1
    ld t1, O_C(sp)
    sub t0, t1, t0
    seqz t0, t0
    bnz_far t0, .L121_else
    # arr[n - i1] = fmod(GT(b,1), LT(d,c))
    ld t0, O_B(sp)
    li t1, 1
    slt a0, t1, t0
    xori a0, a0, 1
    ld t0, O_D(sp)
    ld t1, O_C(sp)
    slt a1, t0, t1
    xori a1, a1, 1
    call vex_fmod
    ld t0, O_N(sp)
    ld t1, O_I1(sp)
    sub t0, t0, t1
    wrarr a0, t0
    j .L121_end
.L121_else:
    # arr[n - i1] = 1 + d + fdiv(LT(R(n),b) - a, a)
    ld t0, O_N(sp)
    rdarr t1, t0
    ld t2, O_B(sp)
    slt t1, t1, t2
    xori t1, t1, 1
    ld a1, O_A(sp)
    sub a0, t1, a1
    call vex_fdiv
    ld t0, O_D(sp)
    add a0, a0, t0
    addi a0, a0, 1
    ld t0, O_N(sp)
    ld t1, O_I1(sp)
    sub t0, t0, t1
    wrarr a0, t0
.L121_end:
    j .L120_end

.L120_else:
    # ---------------- PAR 1 (reverse order) ----------------
    sd zero, O_F1(sp)
    sd zero, O_F2(sp)
    sd zero, O_F3(sp)
    lla t0, .LP1_B1
    sd t0, O_R1(sp)
    lla t0, .LP1_B2
    sd t0, O_R2(sp)
    lla t0, .LP1_B3
    sd t0, O_R3(sp)
.LP1_loop:
    ld t0, O_F3(sp)
    bnz_far t0, .LP1_A3
    li t0, 3
    sd t0, O_BUD(sp)
    ld t0, O_R3(sp)
    jr t0
.LP1_A3:
    ld t0, O_F2(sp)
    bnz_far t0, .LP1_A2
    li t0, 2
    sd t0, O_BUD(sp)
    ld t0, O_R2(sp)
    jr t0
.LP1_A2:
    ld t0, O_F1(sp)
    bnz_far t0, .LP1_A1
    li t0, 1
    sd t0, O_BUD(sp)
    ld t0, O_R1(sp)
    jr t0
.LP1_A1:
    ld t0, O_F1(sp)
    ld t1, O_F2(sp)
    and t0, t0, t1
    ld t1, O_F3(sp)
    and t0, t0, t1
    bz_far t0, .LP1_loop
    j .L120_end

    # ---- PAR1 branch 1 ----
.LP1_B1:
    ld t2, O_K(sp)
    ld t3, O_N(sp)
    sub t2, t2, t3
    ld t3, O_D(sp)
    add t2, t3, t2
    li t3, 2
    sub t2, t3, t2
    ld t3, O_I1(sp)
    SETA t2, t3, O_TV1, O_TI1, O_R1, .LP1_A1
    li t2, 1
    SETV t2, O_I2, O_TV1, O_R1, .LP1_A1
.LP1_B1_w:
    ld t2, O_N(sp)
    ld t3, O_I2(sp)
    sub t2, t2, t3
    bz_far t2, .LP1_B1_wend
    # arr[3] = h1(n,d) - ((8 - R(n)*(n-d)) + b)
    ld a0, O_N(sp)
    ld a1, O_D(sp)
    call h1
    ld t2, O_N(sp)
    rdarr t3, t2
    ld t4, O_D(sp)
    sub t4, t2, t4
    mul t3, t3, t4
    li t4, 8
    sub t3, t4, t3
    ld t4, O_B(sp)
    add t3, t3, t4
    sub a0, a0, t3
    li t3, 3
    SETA a0, t3, O_TV1, O_TI1, O_R1, .LP1_A1
    # if (seqz(R(2) - (i1 - i2)))
    ld t2, O_I1(sp)
    ld t3, O_I2(sp)
    sub t2, t2, t3
    ld t3, 8(s1)
    sub t2, t3, t2
    seqz t2, t2
    bnz_far t2, .LP1_B1_132e
    # c = (d+n) * fdiv(b*R(n)*5, 4)
    ld t2, O_N(sp)
    rdarr a0, t2
    li t3, 5
    mul a0, a0, t3
    ld t3, O_B(sp)
    mul a0, t3, a0
    li a1, 4
    call vex_fdiv
    ld t2, O_D(sp)
    ld t3, O_N(sp)
    add t2, t2, t3
    mul a0, t2, a0
    SETV a0, O_C, O_TV1, O_R1, .LP1_A1
    # arr[0] = LT(6, (c - R(n)) - fmod(c,3))
    ld a0, O_C(sp)
    li a1, 3
    call vex_fmod
    ld t2, O_N(sp)
    rdarr t3, t2
    ld t2, O_C(sp)
    sub t3, t2, t3
    sub t3, t3, a0
    li t2, 6
    slt t3, t2, t3
    xori t3, t3, 1
    li t2, 0
    SETA t3, t2, O_TV1, O_TI1, O_R1, .LP1_A1
    j .LP1_B1_132x
.LP1_B1_132e:
    # d = i1 + i1 + i1*GT(LE(R(1),d), b) + i1
    ld t2, 0(s1)
    ld t3, O_D(sp)
    slt t4, t3, t2
    ld t3, O_B(sp)
    slt t4, t3, t4
    xori t4, t4, 1
    ld t2, O_I1(sp)
    mul t4, t2, t4
    add t4, t4, t2
    add t4, t4, t2
    add t4, t4, t2
    SETV t4, O_D, O_TV1, O_R1, .LP1_A1
    # k = fmod(d - i1, 23)
    ld a0, O_D(sp)
    ld t2, O_I1(sp)
    sub a0, a0, t2
    li a1, 23
    call vex_fmod
    SETV a0, O_K, O_TV1, O_R1, .LP1_A1
    # c = fmod(i2 + c - 7, 11)
    ld a0, O_I2(sp)
    ld t2, O_C(sp)
    add a0, a0, t2
    addi a0, a0, -7
    li a1, 11
    call vex_fmod
    SETV a0, O_C, O_TV1, O_R1, .LP1_A1
.LP1_B1_132x:
    ld t2, O_I2(sp)
    addi t2, t2, 1
    SETV t2, O_I2, O_TV1, O_R1, .LP1_A1
    j .LP1_B1_w
.LP1_B1_wend:
    # if (fmod(2a - 6, b))
    ld a0, O_A(sp)
    slli a0, a0, 1
    addi a0, a0, -6
    ld a1, O_B(sp)
    call vex_fmod
    bnz_far a0, .LP1_B1_142e
    # arr[3] = i1 * (3 - slt(R(i1)+n, 5+c))
    ld t2, O_I1(sp)
    rdarr t3, t2
    ld t4, O_N(sp)
    add t3, t3, t4
    ld t4, O_C(sp)
    addi t4, t4, 5
    slt t3, t3, t4
    li t4, 3
    sub t3, t4, t3
    mul t3, t2, t3
    li t4, 3
    SETA t3, t4, O_TV1, O_TI1, O_R1, .LP1_A1
    # a = R(i1) + (R(i1) - R(n)) + (R(i1) + R(n-i1)) - b
    ld t2, O_I1(sp)
    rdarr t3, t2
    ld t4, O_N(sp)
    rdarr a2, t4
    sub a2, t3, a2
    sub a3, t4, t2
    rdarr a3, a3
    add a3, t3, a3
    add t3, t3, a2
    add t3, t3, a3
    ld t4, O_B(sp)
    sub t3, t3, t4
    SETV t3, O_A, O_TV1, O_R1, .LP1_A1
    j .LP1_B1_142x
.LP1_B1_142e:
    ld t2, O_I1(sp)
    ld t3, O_C(sp)
    mul t2, t2, t3
    ld t3, O_K(sp)
    mul t2, t2, t3
    SETV t2, O_C, O_TV1, O_R1, .LP1_A1
    li a0, 7
    ld a1, O_C(sp)
    call vex_fmod
    SETV a0, O_C, O_TV1, O_R1, .LP1_A1
.LP1_B1_142x:
    # if (n - b)
    ld t2, O_N(sp)
    ld t3, O_B(sp)
    sub t2, t2, t3
    bnz_far t2, .LP1_B1_149e
    # arr[i1] = snez(c - k*R(i1+1))
    ld t2, O_I1(sp)
    slli t3, t2, 3
    add t3, t3, s1
    ld t3, 0(t3)
    ld t4, O_K(sp)
    mul t3, t4, t3
    ld t4, O_C(sp)
    sub t3, t4, t3
    snez t3, t3
    SETA t3, t2, O_TV1, O_TI1, O_R1, .LP1_A1
    j .LP1_B1_149x
.LP1_B1_149e:
    # d = d + fdiv(b, n)
    ld a0, O_B(sp)
    ld a1, O_N(sp)
    call vex_fdiv
    ld t2, O_D(sp)
    add a0, a0, t2
    SETV a0, O_D, O_TV1, O_R1, .LP1_A1
    # d = EQ(i1, 25 - ((n*b - n) + d + R(n - i1)))
    ld t2, O_N(sp)
    ld t3, O_B(sp)
    mul t3, t2, t3
    sub t3, t3, t2
    ld t4, O_D(sp)
    add t3, t3, t4
    ld t4, O_I1(sp)
    sub a2, t2, t4
    rdarr a2, a2
    add t3, t3, a2
    li a2, 25
    sub t3, a2, t3
    sub t3, t4, t3
    snez t3, t3
    SETV t3, O_D, O_TV1, O_R1, .LP1_A1
    # arr[0] = GT(slt(c, R(3)*c) - 6 + n, 1 + fdiv(b, R(n-i1)))
    ld t2, O_N(sp)
    ld t3, O_I1(sp)
    sub t2, t2, t3
    rdarr a1, t2
    ld a0, O_B(sp)
    call vex_fdiv
    addi a0, a0, 1
    ld t2, 16(s1)
    ld t3, O_C(sp)
    mul t2, t2, t3
    slt t2, t3, t2
    addi t2, t2, -6
    ld t3, O_N(sp)
    add t2, t2, t3
    slt t2, a0, t2
    xori t2, t2, 1
    li t3, 0
    SETA t2, t3, O_TV1, O_TI1, O_R1, .LP1_A1
.LP1_B1_149x:
    li t0, 1
    sd t0, O_F1(sp)
    j .LP1_A1

    # ---- PAR1 branch 2 ----
.LP1_B2:
    li t2, 1
    SETV t2, O_I3, O_TV2, O_R2, .LP1_A2
.LP1_B2_w:
    ld t2, O_N(sp)
    ld t3, O_I3(sp)
    sub t2, t2, t3
    bz_far t2, .LP1_B2_wend
    ld a0, O_D(sp)
    li a1, 7
    call vex_fmod
    SETV a0, O_D, O_TV2, O_R2, .LP1_A2
    ld a0, O_C(sp)
    li a1, 23
    call vex_fmod
    SETV a0, O_C, O_TV2, O_R2, .LP1_A2
    # arr[i3] = snez(9 - R(3))
    ld t2, 16(s1)
    li t3, 9
    sub t2, t3, t2
    snez t2, t2
    ld t3, O_I3(sp)
    SETA t2, t3, O_TV2, O_TI2, O_R2, .LP1_A2
    ld t2, O_I3(sp)
    addi t2, t2, 1
    SETV t2, O_I3, O_TV2, O_R2, .LP1_A2
    j .LP1_B2_w
.LP1_B2_wend:
    # if (slt(c+b, a))
    ld t2, O_C(sp)
    ld t3, O_B(sp)
    add t2, t2, t3
    ld t3, O_A(sp)
    slt t2, t2, t3
    bnz_far t2, .LP1_B2_170e
    # arr[i1] = (fmod(8,d) + (R(i1) - (i1 - a))) - (R(2)*b + seqz(1 - (k - R(4))))
    li a0, 8
    ld a1, O_D(sp)
    call vex_fmod
    ld t2, O_I1(sp)
    rdarr t3, t2
    ld t4, O_A(sp)
    sub t4, t2, t4
    sub t3, t3, t4
    add a0, a0, t3
    ld t3, 8(s1)
    ld t4, O_B(sp)
    mul t3, t3, t4
    ld t4, 24(s1)
    ld a2, O_K(sp)
    sub a2, a2, t4
    li t4, 1
    sub a2, t4, a2
    seqz a2, a2
    add t3, t3, a2
    sub a0, a0, t3
    SETA a0, t2, O_TV2, O_TI2, O_R2, .LP1_A2
    # k = n - fdiv(fmod(k,6) - (EQ(i1, 8+k+a) - i1), c)
    ld a0, O_K(sp)
    li a1, 6
    call vex_fmod
    ld t2, O_K(sp)
    ld t3, O_A(sp)
    add t2, t2, t3
    addi t2, t2, 8
    ld t3, O_I1(sp)
    sub t2, t3, t2
    snez t2, t2
    sub t2, t2, t3
    sub a0, a0, t2
    ld a1, O_C(sp)
    call vex_fdiv
    ld t2, O_N(sp)
    sub a0, t2, a0
    SETV a0, O_K, O_TV2, O_R2, .LP1_A2
    j .LP1_B2_170x
.LP1_B2_170e:
    # b = LT(c + d + 7, b)
    ld t2, O_C(sp)
    ld t3, O_D(sp)
    add t2, t2, t3
    addi t2, t2, 7
    ld t3, O_B(sp)
    slt t2, t2, t3
    xori t2, t2, 1
    SETV t2, O_B, O_TV2, O_R2, .LP1_A2
    # c = d*c - d - (c + R(n) + R(4))
    ld t2, O_D(sp)
    ld t3, O_C(sp)
    mul t4, t2, t3
    sub t4, t4, t2
    ld a2, O_N(sp)
    rdarr a2, a2
    add t3, t3, a2
    ld a2, 24(s1)
    add t3, t3, a2
    sub t4, t4, t3
    SETV t4, O_C, O_TV2, O_R2, .LP1_A2
.LP1_B2_170x:
    li t0, 1
    sd t0, O_F2(sp)
    j .LP1_A2

    # ---- PAR1 branch 3 ----
.LP1_B3:
    # k = fmod(EQ(c, n*a) + a, 7)
    ld t2, O_N(sp)
    ld t3, O_A(sp)
    mul t2, t2, t3
    ld t4, O_C(sp)
    sub t2, t4, t2
    snez t2, t2
    add a0, t2, t3
    li a1, 7
    call vex_fmod
    SETV a0, O_K, O_TV3, O_R3, .LP1_A3
    li t2, 1
    SETV t2, O_I4, O_TV3, O_R3, .LP1_A3
.LP1_B3_w:
    ld t2, O_N(sp)
    ld t3, O_I4(sp)
    sub t2, t2, t3
    bz_far t2, .LP1_B3_wend
    ld t2, O_N(sp)
    ld t3, O_A(sp)
    mul t2, t2, t3
    SETV t2, O_B, O_TV3, O_R3, .LP1_A3
    ld t2, O_I4(sp)
    addi t2, t2, 1
    SETV t2, O_I4, O_TV3, O_R3, .LP1_A3
    j .LP1_B3_w
.LP1_B3_wend:
    # arr[3] = c * (R(n - i1) - R(i1))
    ld t2, O_N(sp)
    ld t3, O_I1(sp)
    sub t2, t2, t3
    rdarr t2, t2
    rdarr t4, t3
    sub t2, t2, t4
    ld t4, O_C(sp)
    mul t2, t4, t2
    li t3, 3
    SETA t2, t3, O_TV3, O_TI3, O_R3, .LP1_A3
    # arr[i1] = fmod(R(i1 - n), R(i1+1) - a)
    ld t2, O_I1(sp)
    ld t3, O_N(sp)
    sub t3, t2, t3
    rdarr a0, t3
    slli t3, t2, 3
    add t3, t3, s1
    ld a1, 0(t3)
    ld t3, O_A(sp)
    sub a1, a1, t3
    call vex_fmod
    ld t2, O_I1(sp)
    SETA a0, t2, O_TV3, O_TI3, O_R3, .LP1_A3
    li t0, 1
    sd t0, O_F3(sp)
    j .LP1_A3

.L120_end:
    # if (slt(R(i1), n) - R(i1+1))
    ld t2, O_I1(sp)
    rdarr t3, t2
    ld t4, O_N(sp)
    slt t3, t3, t4
    slli t4, t2, 3
    add t4, t4, s1
    ld t4, 0(t4)
    sub t3, t3, t4
    bnz_far t3, .L188_else
    ld t2, O_C(sp)
    ld t3, O_B(sp)
    add t2, t2, t3
    bnz_far t2, .L189_else
    # d = fdiv(9, h1(c,b) + 1)
    ld a0, O_C(sp)
    ld a1, O_B(sp)
    call h1
    addi a1, a0, 1
    li a0, 9
    call vex_fdiv
    sd a0, O_D(sp)
    j .L188_end
.L189_else:
    # arr[i1] = LT(k, NE(c,b)) + b
    ld t2, O_C(sp)
    ld t3, O_B(sp)
    sub t2, t2, t3
    seqz t2, t2
    ld t4, O_K(sp)
    slt t2, t4, t2
    xori t2, t2, 1
    add t2, t2, t3
    ld t4, O_I1(sp)
    wrarr t2, t4
    # arr[i1] = R(i1) - a
    ld t2, O_I1(sp)
    rdarr t3, t2
    ld t4, O_A(sp)
    sub t3, t3, t4
    wrarr t3, t2
    j .L188_end
.L188_else:
    # arr[i1] = i1 - GT(d, i1)
    ld t2, O_I1(sp)
    ld t3, O_D(sp)
    slt t4, t2, t3
    xori t4, t4, 1
    sub t4, t2, t4
    wrarr t4, t2

    # ---------------- PAR 2 (reverse order) ----------------
    sd zero, O_F1(sp)
    sd zero, O_F2(sp)
    sd zero, O_F3(sp)
    lla t0, .LP2_B1
    sd t0, O_R1(sp)
    lla t0, .LP2_B2
    sd t0, O_R2(sp)
    lla t0, .LP2_B3
    sd t0, O_R3(sp)
.LP2_loop:
    ld t0, O_F3(sp)
    bnz_far t0, .LP2_A3
    li t0, 3
    sd t0, O_BUD(sp)
    ld t0, O_R3(sp)
    jr t0
.LP2_A3:
    ld t0, O_F2(sp)
    bnz_far t0, .LP2_A2
    li t0, 2
    sd t0, O_BUD(sp)
    ld t0, O_R2(sp)
    jr t0
.LP2_A2:
    ld t0, O_F1(sp)
    bnz_far t0, .LP2_A1
    li t0, 1
    sd t0, O_BUD(sp)
    ld t0, O_R1(sp)
    jr t0
.LP2_A1:
    ld t0, O_F1(sp)
    ld t1, O_F2(sp)
    and t0, t0, t1
    ld t1, O_F3(sp)
    and t0, t0, t1
    bz_far t0, .LP2_loop
    j .L188_end

    # ---- PAR2 branch 1 ----
.LP2_B1:
    li t2, 1
    SETV t2, O_I5, O_TV1, O_R1, .LP2_A1
.LP2_B1_w:
    ld t2, O_N(sp)
    ld t3, O_I5(sp)
    sub t2, t2, t3
    bz_far t2, .LP2_B1_wend
    # if (fdiv(R(1), GT(a,1)))
    ld t2, O_A(sp)
    li t3, 1
    slt a1, t3, t2
    xori a1, a1, 1
    ld a0, 0(s1)
    call vex_fdiv
    bnz_far a0, .LP2_B1_200e
    ld t2, O_A(sp)
    ld t3, O_B(sp)
    sub t2, t2, t3
    snez t2, t2
    SETV t2, O_A, O_TV1, O_R1, .LP2_A1
    j .LP2_B1_200x
.LP2_B1_200e:
    # d = h1(k,c) + R(i5+1)
    ld a0, O_K(sp)
    ld a1, O_C(sp)
    call h1
    ld t2, O_I5(sp)
    slli t2, t2, 3
    add t2, t2, s1
    ld t2, 0(t2)
    add a0, a0, t2
    SETV a0, O_D, O_TV1, O_R1, .LP2_A1
.LP2_B1_200x:
    # if (c * R(n))
    ld t2, O_N(sp)
    rdarr t2, t2
    ld t3, O_C(sp)
    mul t2, t2, t3
    bnz_far t2, .LP2_B1_205e
    ld a0, O_B(sp)
    li a1, 7
    call vex_fmod
    SETV a0, O_B, O_TV1, O_R1, .LP2_A1
    j .LP2_B1_205x
.LP2_B1_205e:
    # b = 8 - (R(i5 - n) + R(n - i5))
    ld t2, O_I5(sp)
    ld t3, O_N(sp)
    sub t4, t2, t3
    rdarr t4, t4
    sub a2, t3, t2
    rdarr a2, a2
    add t4, t4, a2
    li a2, 8
    sub t4, a2, t4
    SETV t4, O_B, O_TV1, O_R1, .LP2_A1
    # b = (d + a) * EQ(8, GT(R(i5), 7))
    ld t2, O_I5(sp)
    rdarr t3, t2
    li t4, 7
    slt t3, t4, t3
    xori t3, t3, 1
    li t4, 8
    sub t3, t4, t3
    snez t3, t3
    ld t2, O_D(sp)
    ld t4, O_A(sp)
    add t2, t2, t4
    mul t2, t2, t3
    SETV t2, O_B, O_TV1, O_R1, .LP2_A1
.LP2_B1_205x:
    ld t2, O_I5(sp)
    addi t2, t2, 1
    SETV t2, O_I5, O_TV1, O_R1, .LP2_A1
    j .LP2_B1_w
.LP2_B1_wend:
    # arr[i1] = i1 - (fdiv(b*i1, fdiv(c,9) + 6) - n)
    ld a0, O_C(sp)
    li a1, 9
    call vex_fdiv
    addi a1, a0, 6
    ld t2, O_B(sp)
    ld t3, O_I1(sp)
    mul a0, t2, t3
    call vex_fdiv
    ld t2, O_N(sp)
    sub a0, a0, t2
    ld t3, O_I1(sp)
    sub a0, t3, a0
    SETA a0, t3, O_TV1, O_TI1, O_R1, .LP2_A1
    # if (a*d + b + c)
    ld t2, O_A(sp)
    ld t3, O_D(sp)
    mul t2, t2, t3
    ld t3, O_B(sp)
    add t2, t2, t3
    ld t3, O_C(sp)
    add t2, t2, t3
    bnz_far t2, .LP2_B1_214e
    # a = d * (a * (R(4) - (R(i1)+k)*b))
    ld t2, O_I1(sp)
    rdarr t2, t2
    ld t3, O_K(sp)
    add t2, t2, t3
    ld t3, O_B(sp)
    mul t2, t2, t3
    ld t3, 24(s1)
    sub t2, t3, t2
    ld t3, O_A(sp)
    mul t2, t3, t2
    ld t3, O_D(sp)
    mul t2, t3, t2
    SETV t2, O_A, O_TV1, O_R1, .LP2_A1
    ld a0, O_A(sp)
    li a1, 7
    call vex_fmod
    SETV a0, O_A, O_TV1, O_R1, .LP2_A1
    j .LP2_B1_214x
.LP2_B1_214e:
    ld a0, O_C(sp)
    li a1, 7
    call vex_fmod
    SETV a0, O_C, O_TV1, O_R1, .LP2_A1
    ld t2, 0(s1)
    ld t3, O_B(sp)
    sub t2, t2, t3
    SETV t2, O_B, O_TV1, O_R1, .LP2_A1
    li a0, 5
    li a1, 9
    call vex_fdiv
    mv a1, a0
    li a0, 11
    call vex_fmod
    SETV a0, O_C, O_TV1, O_R1, .LP2_A1
.LP2_B1_214x:
    li t0, 1
    sd t0, O_F1(sp)
    j .LP2_A1

    # ---- PAR2 branch 2 ----
.LP2_B2:
    ld a0, O_A(sp)
    li a1, 13
    call vex_fmod
    SETV a0, O_A, O_TV2, O_R2, .LP2_A2
    li t2, 1
    SETV t2, O_I6, O_TV2, O_R2, .LP2_A2
.LP2_B2_w:
    ld t2, O_N(sp)
    ld t3, O_I6(sp)
    sub t2, t2, t3
    bz_far t2, .LP2_B2_wend
    # a = fmod(23, LT(6, R(n - i6)))
    ld t2, O_N(sp)
    ld t3, O_I6(sp)
    sub t2, t2, t3
    rdarr t2, t2
    li t3, 6
    slt a1, t3, t2
    xori a1, a1, 1
    li a0, 23
    call vex_fmod
    SETV a0, O_A, O_TV2, O_R2, .LP2_A2
    ld t2, O_I6(sp)
    addi t2, t2, 1
    SETV t2, O_I6, O_TV2, O_R2, .LP2_A2
    j .LP2_B2_w
.LP2_B2_wend:
    # arr[i1] = d - GT(i1 + b, c)
    ld t2, O_I1(sp)
    ld t3, O_B(sp)
    add t3, t2, t3
    ld t4, O_C(sp)
    slt t3, t4, t3
    xori t3, t3, 1
    ld t4, O_D(sp)
    sub t3, t4, t3
    SETA t3, t2, O_TV2, O_TI2, O_R2, .LP2_A2
    # arr[1] = d + fdiv(EQ(c,i1)*R(i1), n) + n
    ld t2, O_I1(sp)
    ld t3, O_C(sp)
    sub t3, t3, t2
    snez t3, t3
    rdarr t2, t2
    mul a0, t3, t2
    ld a1, O_N(sp)
    call vex_fdiv
    ld t2, O_D(sp)
    add a0, a0, t2
    ld t2, O_N(sp)
    add a0, a0, t2
    li t3, 1
    SETA a0, t3, O_TV2, O_TI2, O_R2, .LP2_A2
    li t0, 1
    sd t0, O_F2(sp)
    j .LP2_A2

    # ---- PAR2 branch 3 ----
.LP2_B3:
    # k = fmod(7, fdiv(i1, a))
    ld a0, O_I1(sp)
    ld a1, O_A(sp)
    call vex_fdiv
    mv a1, a0
    li a0, 7
    call vex_fmod
    SETV a0, O_K, O_TV3, O_R3, .LP2_A3
    li t2, 1
    SETV t2, O_I7, O_TV3, O_R3, .LP2_A3
.LP2_B3_w:
    ld t2, O_N(sp)
    ld t3, O_I7(sp)
    sub t2, t2, t3
    bz_far t2, .LP2_B3_wend
    # if (NE(R(i7+1), d + LT(3,c)))
    ld t2, O_C(sp)
    li t3, 3
    slt t2, t3, t2
    xori t2, t2, 1
    ld t3, O_D(sp)
    add t2, t3, t2
    ld t3, O_I7(sp)
    slli t3, t3, 3
    add t3, t3, s1
    ld t3, 0(t3)
    sub t2, t3, t2
    seqz t2, t2
    bnz_far t2, .LP2_B3_235e
    ld a0, O_K(sp)
    li a1, 17
    call vex_fmod
    SETV a0, O_K, O_TV3, O_R3, .LP2_A3
    j .LP2_B3_235x
.LP2_B3_235e:
    ld t2, O_C(sp)
    addi t2, t2, 5
    li t3, 3
    SETA t2, t3, O_TV3, O_TI3, O_R3, .LP2_A3
    ld t3, O_I7(sp)
    slli t2, t3, 3
    add t2, t2, s1
    ld t2, 0(t2)
    addi t2, t2, 5
    SETA t2, t3, O_TV3, O_TI3, O_R3, .LP2_A3
.LP2_B3_235x:
    # arr[i7] = GT(c - 2 + d, LE(k,a))
    ld t2, O_A(sp)
    ld t3, O_K(sp)
    slt t2, t2, t3
    ld t3, O_C(sp)
    addi t3, t3, -2
    ld t4, O_D(sp)
    add t3, t3, t4
    slt t2, t2, t3
    xori t2, t2, 1
    ld t3, O_I7(sp)
    SETA t2, t3, O_TV3, O_TI3, O_R3, .LP2_A3
    ld t2, O_I7(sp)
    addi t2, t2, 1
    SETV t2, O_I7, O_TV3, O_R3, .LP2_A3
    j .LP2_B3_w
.LP2_B3_wend:
    # b = EQ(k, 4 - EQ(a, GT(7, R(n))))
    ld t2, O_N(sp)
    rdarr t2, t2
    li t3, 7
    slt t2, t2, t3
    xori t2, t2, 1
    ld t3, O_A(sp)
    sub t2, t3, t2
    snez t2, t2
    li t3, 4
    sub t2, t3, t2
    ld t3, O_K(sp)
    sub t2, t3, t2
    snez t2, t2
    SETV t2, O_B, O_TV3, O_R3, .LP2_A3
    li t0, 1
    sd t0, O_F3(sp)
    j .LP2_A3

.L188_end:
    ld t2, O_I1(sp)
    addi t2, t2, 1
    sd t2, O_I1(sp)
    j .Lw1
.Lw1_end:
    j .Lafter_outer

.Louter_else:
    # ---------------- PAR 3 (reverse order) ----------------
    sd zero, O_F1(sp)
    sd zero, O_F2(sp)
    sd zero, O_F3(sp)
    lla t0, .LP3_B1
    sd t0, O_R1(sp)
    lla t0, .LP3_B2
    sd t0, O_R2(sp)
    lla t0, .LP3_B3
    sd t0, O_R3(sp)
.LP3_loop:
    ld t0, O_F3(sp)
    bnz_far t0, .LP3_A3
    li t0, 3
    sd t0, O_BUD(sp)
    ld t0, O_R3(sp)
    jr t0
.LP3_A3:
    ld t0, O_F2(sp)
    bnz_far t0, .LP3_A2
    li t0, 2
    sd t0, O_BUD(sp)
    ld t0, O_R2(sp)
    jr t0
.LP3_A2:
    ld t0, O_F1(sp)
    bnz_far t0, .LP3_A1
    li t0, 1
    sd t0, O_BUD(sp)
    ld t0, O_R1(sp)
    jr t0
.LP3_A1:
    ld t0, O_F1(sp)
    ld t1, O_F2(sp)
    and t0, t0, t1
    ld t1, O_F3(sp)
    and t0, t0, t1
    bz_far t0, .LP3_loop
    j .Lafter_outer

    # ---- PAR3 branch 1 ----
.LP3_B1:
    li t2, 1
    SETV t2, O_I8, O_TV1, O_R1, .LP3_A1
.LP3_B1_w:
    ld t2, O_I8(sp)
    ld t3, O_N(sp)
    sub t2, t2, t3
    bz_far t2, .LP3_B1_wend
    ld t2, O_I8(sp)
    slli t2, t2, 3
    add t2, t2, s1
    ld t2, 0(t2)
    li t3, 3
    mul t2, t2, t3
    SETV t2, O_K, O_TV1, O_R1, .LP3_A1
    ld t2, O_I8(sp)
    addi t2, t2, 1
    SETV t2, O_I8, O_TV1, O_R1, .LP3_A1
    j .LP3_B1_w
.LP3_B1_wend:
    ld a0, O_K(sp)
    li a1, 23
    call vex_fmod
    SETV a0, O_K, O_TV1, O_R1, .LP3_A1
    li t0, 1
    sd t0, O_F1(sp)
    j .LP3_A1

    # ---- PAR3 branch 2 ----
.LP3_B2:
    # d = GT(R(n), a)
    ld t2, O_N(sp)
    rdarr t2, t2
    ld t3, O_A(sp)
    slt t2, t3, t2
    xori t2, t2, 1
    SETV t2, O_D, O_TV2, O_R2, .LP3_A2
    li t2, 1
    SETV t2, O_I9, O_TV2, O_R2, .LP3_A2
.LP3_B2_w:
    ld t2, O_N(sp)
    ld t3, O_I9(sp)
    sub t2, t2, t3
    bz_far t2, .LP3_B2_wend
    # if (n + i9 + 9)
    ld t2, O_N(sp)
    ld t3, O_I9(sp)
    add t2, t2, t3
    addi t2, t2, 9
    bnz_far t2, .LP3_B2_261e
    # c = EQ(R(n - i9), c - (K - (i9 - c)) * R(i9+1))
    ld a0, O_D(sp)
    li a1, 4
    call vex_fmod
    mv a1, a0
    ld a0, O_N(sp)
    rdarr a0, a0
    call vex_fmod
    ld t2, O_I9(sp)
    ld t3, O_C(sp)
    sub t4, t2, t3
    sub a0, a0, t4
    slli t4, t2, 3
    add t4, t4, s1
    ld t4, 0(t4)
    mul a0, a0, t4
    sub a0, t3, a0
    ld t4, O_N(sp)
    sub t4, t4, t2
    rdarr t4, t4
    sub a0, t4, a0
    snez a0, a0
    SETV a0, O_C, O_TV2, O_R2, .LP3_A2
    j .LP3_B2_261x
.LP3_B2_261e:
    # arr[i9] = b - (i9 + 6)
    ld t2, O_I9(sp)
    ld t3, O_B(sp)
    addi t4, t2, 6
    sub t3, t3, t4
    SETA t3, t2, O_TV2, O_TI2, O_R2, .LP3_A2
.LP3_B2_261x:
    ld t2, O_I9(sp)
    addi t2, t2, 1
    SETV t2, O_I9, O_TV2, O_R2, .LP3_A2
    j .LP3_B2_w
.LP3_B2_wend:
    # a = fmod(EQ(c,2) - n, 13)
    ld t2, O_C(sp)
    addi t2, t2, -2
    snez t2, t2
    ld t3, O_N(sp)
    sub a0, t2, t3
    li a1, 13
    call vex_fmod
    SETV a0, O_A, O_TV2, O_R2, .LP3_A2
    li t0, 1
    sd t0, O_F2(sp)
    j .LP3_A2

    # ---- PAR3 branch 3 ----
.LP3_B3:
    li t2, 1
    SETV t2, O_I10, O_TV3, O_R3, .LP3_A3
.LP3_B3_w:
    ld t2, O_I10(sp)
    ld t3, O_N(sp)
    sub t2, t2, t3
    bz_far t2, .LP3_B3_wend
    # b = fmod(n - R(4) - k, 13)
    ld t2, O_N(sp)
    ld t3, 24(s1)
    sub t2, t2, t3
    ld t3, O_K(sp)
    sub a0, t2, t3
    li a1, 13
    call vex_fmod
    SETV a0, O_B, O_TV3, O_R3, .LP3_A3
    ld t2, O_I10(sp)
    addi t2, t2, 1
    SETV t2, O_I10, O_TV3, O_R3, .LP3_A3
    j .LP3_B3_w
.LP3_B3_wend:
    # b = fmod(k - c - n, 17)
    ld t2, O_K(sp)
    ld t3, O_C(sp)
    sub t2, t2, t3
    ld t3, O_N(sp)
    sub a0, t2, t3
    li a1, 17
    call vex_fmod
    SETV a0, O_B, O_TV3, O_R3, .LP3_A3
    # if (7 - 7d)
    ld t2, O_D(sp)
    li t3, 7
    mul t2, t2, t3
    sub t2, t3, t2
    bnz_far t2, .LP3_B3_276e
    # b = GT(X, fmod(R(1),8)) - 7
    ld a0, 0(s1)
    li a1, 8
    call vex_fmod
    ld t2, O_D(sp)
    li t3, 2
    sub t3, t3, t2
    snez t3, t3
    addi t3, t3, 3
    slli t4, t2, 1
    ld a2, O_N(sp)
    rdarr a2, a2
    add t4, t4, a2
    ld a2, O_K(sp)
    add t4, t4, a2
    sub t4, t4, t3
    snez t4, t4
    slt t4, a0, t4
    xori t4, t4, 1
    addi t4, t4, -7
    SETV t4, O_B, O_TV3, O_R3, .LP3_A3
    j .LP3_B3_276x
.LP3_B3_276e:
    # arr[1] = b - 6
    ld t2, O_B(sp)
    addi t2, t2, -6
    li t3, 1
    SETA t2, t3, O_TV3, O_TI3, O_R3, .LP3_A3
    # b = d + b - 8
    ld t2, O_D(sp)
    ld t3, O_B(sp)
    add t2, t2, t3
    addi t2, t2, -8
    SETV t2, O_B, O_TV3, O_R3, .LP3_A3
    # d = NE(R(n), c - d - k)
    ld t2, O_C(sp)
    ld t3, O_D(sp)
    sub t2, t2, t3
    ld t3, O_K(sp)
    sub t2, t2, t3
    ld t3, O_N(sp)
    rdarr t3, t3
    sub t2, t3, t2
    seqz t2, t2
    SETV t2, O_D, O_TV3, O_R3, .LP3_A3
.LP3_B3_276x:
    li t0, 1
    sd t0, O_F3(sp)
    j .LP3_A3

.Lafter_outer:
    sd zero, O_S(sp)
    li t0, 1
    sd t0, O_Q(sp)
.Lw9:
    ld t0, O_N(sp)
    addi t0, t0, 1
    ld t1, O_Q(sp)
    sub t0, t0, t1
    bz_far t0, .Lw9_end
    ld t0, O_S(sp)
    li t1, 3
    mul t0, t0, t1
    ld t1, O_Q(sp)
    rdarr t2, t1
    add t0, t0, t2
    sd t0, O_S(sp)
    ld t1, O_Q(sp)
    addi t1, t1, 1
    sd t1, O_Q(sp)
    j .Lw9
.Lw9_end:
    ld t0, O_D(sp)
    ld t1, O_A(sp)
    slt t2, t0, t1
    xori t2, t2, 1
    ld t0, O_S(sp)
    add a0, t0, t2
    ld ra, O_RA(sp)
    ld s1, O_S1(sp)
    addi sp, sp, FRAME
    ret
