    .text

    .equ O_K, 104
    .equ O_A, 112
    .equ O_B, 120
    .equ O_C, 128
    .equ O_D, 136
    .equ O_I1, 144
    .equ O_I2, 152
    .equ O_I3, 160
    .equ O_I4, 168
    .equ O_I5, 176
    .equ O_I6, 184
    .equ O_I7, 192
    .equ O_I8, 200
    .equ O_I9, 208
    .equ O_I10, 216
    .equ O_S, 224
    .equ O_Q, 232
    .equ O_BUD, 240
    .equ O_RES1, 248
    .equ O_RES2, 256
    .equ O_RES3, 264
    .equ O_DCNT, 272
    .equ O_DONE1, 280
    .equ O_DONE2, 288
    .equ O_DONE3, 296
    .equ O_TV1, 304
    .equ O_TI1, 312
    .equ O_TV2, 320
    .equ O_TI2, 328
    .equ O_TV3, 336
    .equ O_TI3, 344
    .equ FRAME, 352

# read arr[idx] (1-indexed) -> M[idx-1]
.macro V_ARD dst, idx
    addi \dst, \idx, -1
    slli \dst, \dst, 3
    add \dst, s0, \dst
    ld \dst, 0(\dst)
.endm

# M[idx] (0-based)
.macro V_AM dst, idx
    slli \dst, \idx, 3
    add \dst, s0, \dst
    ld \dst, 0(\dst)
.endm

# M[idx] = val
.macro V_AST val, idx, tmp
    slli \tmp, \idx, 3
    add \tmp, s0, \tmp
    sd \val, 0(\tmp)
.endm

.macro V_CEQ d, x, y
    sub \d, \x, \y
    snez \d, \d
.endm

.macro V_CNE d, x, y
    sub \d, \x, \y
    seqz \d, \d
.endm

.macro V_CLT d, x, y
    slt \d, \x, \y
    xori \d, \d, 1
.endm

.macro V_CLE d, x, y
    slt \d, \y, \x
.endm

.macro V_CGT d, x, y
    slt \d, \y, \x
    xori \d, \d, 1
.endm

.macro V_YIELD res, after
    ld t0, O_BUD(sp)
    addi t0, t0, -1
    sd t0, O_BUD(sp)
    bnez t0, .Lyl\@
    lla t0, .Lyl\@
    sd t0, \res(sp)
    j \after
.Lyl\@:
.endm

.macro V_WV tv, var, res, after
    V_YIELD \res, \after
    ld t0, \tv(sp)
    sd t0, \var(sp)
    V_YIELD \res, \after
.endm

.macro V_WA tv, ti, res, after
    V_YIELD \res, \after
    ld t0, \tv(sp)
    ld t1, \ti(sp)
    slli t1, t1, 3
    add t1, s0, t1
    sd t0, 0(t1)
    V_YIELD \res, \after
.endm

.macro V_FIN done, after
    li t0, 1
    sd t0, \done(sp)
    ld t0, O_DCNT(sp)
    addi t0, t0, 1
    sd t0, O_DCNT(sp)
    j \after
.endm

# reversed-order scheduler: branch3 (slice 3), branch2 (slice 2), branch1 (slice 1)
.macro V_PARREV st1, st2, st3, loopl, af1, af2, af3, endl
    lla t0, \st1
    sd t0, O_RES1(sp)
    lla t0, \st2
    sd t0, O_RES2(sp)
    lla t0, \st3
    sd t0, O_RES3(sp)
    sd zero, O_DONE1(sp)
    sd zero, O_DONE2(sp)
    sd zero, O_DONE3(sp)
    sd zero, O_DCNT(sp)
\loopl:
    ld t0, O_DONE3(sp)
    bnez t0, \af3
    li t0, 3
    sd t0, O_BUD(sp)
    ld t0, O_RES3(sp)
    jr t0
\af3:
    ld t0, O_DONE2(sp)
    bnez t0, \af2
    li t0, 2
    sd t0, O_BUD(sp)
    ld t0, O_RES2(sp)
    jr t0
\af2:
    ld t0, O_DONE1(sp)
    bnez t0, \af1
    li t0, 1
    sd t0, O_BUD(sp)
    ld t0, O_RES1(sp)
    jr t0
\af1:
    ld t0, O_DCNT(sp)
    li t1, 3
    blt t0, t1, \loopl
    j \endl
.endm

# ---------------- floor division / modulo helpers ----------------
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

vex_fmod:
    rem t0, a0, a1
    beqz t0, 1f
    xor t2, t0, a1
    bgez t2, 1f
    add t0, t0, a1
1:
    mv a0, t0
    ret

# ---------------- h1(x, y) ----------------
    .globl h1
h1:
    add t0, a1, a0
    sub t0, a1, t0
    add t1, a1, a1
    sub t1, a0, t1
    add t0, t1, t0
    sub t0, t0, a0
    sub t0, a0, t0
    seqz t0, t0
    add t0, a0, t0
    li t1, 2
    bne t0, t1, .Lh1_else
    addi t2, a1, -7
    addi t2, t2, 8
    sub t2, a1, t2
    sub t2, t2, a0
    sub t3, a0, t2
    add t0, a1, t3
    j .Lh1_ret
.Lh1_else:
    sub t2, t0, a1
    addi t2, t2, -5
    snez t2, t2
    slli t2, t2, 2
    mul t2, t2, a0
    addi t0, t2, 5
.Lh1_ret:
    sub t2, t0, t0
    mul t2, a0, t2
    sub a0, t0, t2
    ret

# ---------------- h2(x, y) ----------------
    .globl h2
h2:
    add a0, a0, a1
    ret

# ---------------- solve(arr, n, k) ----------------
    .globl solve
solve:
    addi sp, sp, -FRAME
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
    sd a2, O_K(sp)

    # a = arr[n] - k
    V_ARD t0, s1
    sub t0, t0, a2
    sd t0, O_A(sp)
    # b = k - 8
    addi t0, a2, -8
    sd t0, O_B(sp)
    # c = arr[2] / ((arr[1] + 5) * 2)
    ld a0, 8(s0)
    ld a1, 0(s0)
    addi a1, a1, 5
    slli a1, a1, 1
    call vex_fdiv
    sd a0, O_C(sp)
    # d = arr[n] + k
    V_ARD t0, s1
    ld t1, O_K(sp)
    add t0, t0, t1
    sd t0, O_D(sp)
    # d = ((k - c) > 4) % 17
    ld t0, O_K(sp)
    ld t1, O_C(sp)
    sub t0, t0, t1
    li t1, 4
    V_CGT a0, t0, t1
    li a1, 17
    call vex_fmod
    sd a0, O_D(sp)
    # if ((k > n) - (b + 6))
    ld t0, O_K(sp)
    V_CGT t2, t0, s1
    ld t1, O_B(sp)
    addi t1, t1, 6
    sub t2, t2, t1
    bnez t2, .Ltop_else

    li t0, 1
    sd t0, O_I1(sp)
.Lw1:
    ld t0, O_I1(sp)
    sub t0, s1, t0
    beqz t0, .Lw1_end
    # b = 7 * ((k > c) - ((arr[i1] + k) / 9))
    ld t0, O_I1(sp)
    V_ARD a0, t0
    ld t1, O_K(sp)
    add a0, a0, t1
    li a1, 9
    call vex_fdiv
    ld t0, O_K(sp)
    ld t1, O_C(sp)
    V_CGT t2, t0, t1
    sub t2, t2, a0
    li t1, 7
    mul t2, t1, t2
    sd t2, O_B(sp)
    # if (n + (b <= h2(d, a)))
    ld a0, O_D(sp)
    ld a1, O_A(sp)
    call h2
    ld t0, O_B(sp)
    V_CLE t1, t0, a0
    add t1, s1, t1
    bnez t1, .Lif120_else
    # if (c != i1 + h2(k, 1))
    ld a0, O_K(sp)
    li a1, 1
    call h2
    ld t0, O_I1(sp)
    add t0, t0, a0
    ld t1, O_C(sp)
    beq t1, t0, .Lif121_else
    # arr[n - i1] = (b > 1) % (d < c)
    ld t0, O_B(sp)
    li t1, 1
    V_CGT a0, t0, t1
    ld t0, O_D(sp)
    ld t1, O_C(sp)
    V_CLT a1, t0, t1
    call vex_fmod
    ld t0, O_I1(sp)
    sub t0, s1, t0
    V_AST a0, t0, t1
    j .Lif120_end
.Lif121_else:
    # arr[n - i1] = 1 + (d + (((arr[n] < b) - a) / a))
    V_ARD t0, s1
    ld t1, O_B(sp)
    V_CLT t2, t0, t1
    ld a1, O_A(sp)
    sub a0, t2, a1
    call vex_fdiv
    ld t0, O_D(sp)
    add a0, t0, a0
    addi a0, a0, 1
    ld t0, O_I1(sp)
    sub t0, s1, t0
    V_AST a0, t0, t1
    j .Lif120_end

.Lif120_else:
    V_PARREV .LA1_start, .LA2_start, .LA3_start, .LA_loop, .LA_after1, .LA_after2, .LA_after3, .Lif120_end

    # ---- par A, branch 1 ----
.LA1_start:
    ld t0, O_K(sp)
    sub t0, t0, s1
    ld t1, O_D(sp)
    add t0, t1, t0
    li t1, 2
    sub t0, t1, t0
    sd t0, O_TV1(sp)
    ld t0, O_I1(sp)
    sd t0, O_TI1(sp)
    V_WA O_TV1, O_TI1, O_RES1, .LA_after1
    li t0, 1
    sd t0, O_TV1(sp)
    V_WV O_TV1, O_I2, O_RES1, .LA_after1
.LA1_w:
    ld t0, O_I2(sp)
    sub t0, s1, t0
    beqz t0, .LA1_wend
    # arr[3] = h1(n, d) - ((8 - arr[n] * (n - d)) + b)
    mv a0, s1
    ld a1, O_D(sp)
    call h1
    mv s2, a0
    ld t0, O_D(sp)
    sub t0, s1, t0
    V_ARD t1, s1
    mul t1, t1, t0
    li t0, 8
    sub t0, t0, t1
    ld t1, O_B(sp)
    add t0, t0, t1
    sub t0, s2, t0
    sd t0, O_TV1(sp)
    li t0, 3
    sd t0, O_TI1(sp)
    V_WA O_TV1, O_TI1, O_RES1, .LA_after1
    # if (arr[2] != i1 - i2)
    ld t0, 8(s0)
    ld t1, O_I1(sp)
    ld t2, O_I2(sp)
    sub t1, t1, t2
    beq t0, t1, .LA1_132else
    # c = h2(d, n) * ((b * (arr[n] * 5)) / 4)
    ld a0, O_D(sp)
    mv a1, s1
    call h2
    mv s2, a0
    V_ARD t0, s1
    li t1, 5
    mul t0, t0, t1
    ld t1, O_B(sp)
    mul a0, t1, t0
    li a1, 4
    call vex_fdiv
    mul t0, s2, a0
    sd t0, O_TV1(sp)
    V_WV O_TV1, O_C, O_RES1, .LA_after1
    # arr[0] = 6 < ((c - arr[n]) - (c % 3))
    ld a0, O_C(sp)
    li a1, 3
    call vex_fmod
    mv s2, a0
    ld t0, O_C(sp)
    V_ARD t1, s1
    sub t0, t0, t1
    sub t0, t0, s2
    li t1, 6
    V_CLT t2, t1, t0
    sd t2, O_TV1(sp)
    sd zero, O_TI1(sp)
    V_WA O_TV1, O_TI1, O_RES1, .LA_after1
    j .LA1_132end
.LA1_132else:
    # d = i1 + (i1 + ((i1 * (((arr[1] <= d)) > b)) + i1))
    ld t0, 0(s0)
    ld t1, O_D(sp)
    V_CLE t2, t0, t1
    ld t0, O_B(sp)
    V_CGT t1, t2, t0
    ld t0, O_I1(sp)
    mul t1, t0, t1
    add t1, t1, t0
    add t1, t0, t1
    add t1, t0, t1
    sd t1, O_TV1(sp)
    V_WV O_TV1, O_D, O_RES1, .LA_after1
    # k = (d - i1) % 23
    ld a0, O_D(sp)
    ld t0, O_I1(sp)
    sub a0, a0, t0
    li a1, 23
    call vex_fmod
    sd a0, O_TV1(sp)
    V_WV O_TV1, O_K, O_RES1, .LA_after1
    # c = (i2 + c - 7) % 11
    ld t0, O_I2(sp)
    ld t1, O_C(sp)
    add a0, t0, t1
    addi a0, a0, -7
    li a1, 11
    call vex_fmod
    sd a0, O_TV1(sp)
    V_WV O_TV1, O_C, O_RES1, .LA_after1
.LA1_132end:
    # i2 = i2 + 1
    ld t0, O_I2(sp)
    addi t0, t0, 1
    sd t0, O_TV1(sp)
    V_WV O_TV1, O_I2, O_RES1, .LA_after1
    j .LA1_w
.LA1_wend:
    # if ((a - (6 - a)) % b)
    ld t0, O_A(sp)
    li t1, 6
    sub t1, t1, t0
    sub a0, t0, t1
    ld a1, O_B(sp)
    call vex_fmod
    bnez a0, .LA1_142else
    # arr[3] = i1 * (3 - ((5 + c) <= (arr[i1] + n)))
    ld t0, O_C(sp)
    addi t0, t0, 5
    ld t1, O_I1(sp)
    V_ARD t2, t1
    add t2, t2, s1
    V_CLE t3, t0, t2
    li t0, 3
    sub t0, t0, t3
    mul t0, t1, t0
    sd t0, O_TV1(sp)
    li t0, 3
    sd t0, O_TI1(sp)
    V_WA O_TV1, O_TI1, O_RES1, .LA_after1
    # a = X + ((X - arr[n]) + ((X + arr[n - i1]) - b))
    ld t0, O_I1(sp)
    V_ARD t1, t0
    V_ARD t2, s1
    sub t3, t1, t2
    sub t4, s1, t0
    V_ARD t5, t4
    add t5, t1, t5
    ld t6, O_B(sp)
    sub t5, t5, t6
    add t3, t3, t5
    add t3, t1, t3
    sd t3, O_TV1(sp)
    V_WV O_TV1, O_A, O_RES1, .LA_after1
    j .LA1_142end
.LA1_142else:
    # c = i1 * (c * k)
    ld t0, O_I1(sp)
    ld t1, O_C(sp)
    ld t2, O_K(sp)
    mul t1, t1, t2
    mul t0, t0, t1
    sd t0, O_TV1(sp)
    V_WV O_TV1, O_C, O_RES1, .LA_after1
    # c = 7 % c
    li a0, 7
    ld a1, O_C(sp)
    call vex_fmod
    sd a0, O_TV1(sp)
    V_WV O_TV1, O_C, O_RES1, .LA_after1
.LA1_142end:
    # if (n - b)
    ld t0, O_B(sp)
    sub t0, s1, t0
    bnez t0, .LA1_149else
    # arr[i1] = c == k * arr[i1 + 1]
    ld t0, O_I1(sp)
    V_AM t1, t0
    ld t2, O_K(sp)
    mul t1, t2, t1
    ld t2, O_C(sp)
    V_CEQ t3, t2, t1
    sd t3, O_TV1(sp)
    sd t0, O_TI1(sp)
    V_WA O_TV1, O_TI1, O_RES1, .LA_after1
    j .LA1_149end
.LA1_149else:
    # d = d + b / n
    ld a0, O_B(sp)
    mv a1, s1
    call vex_fdiv
    ld t0, O_D(sp)
    add a0, a0, t0
    sd a0, O_TV1(sp)
    V_WV O_TV1, O_D, O_RES1, .LA_after1
    # d = i1 == 25 - (((n*b - n) + d) + arr[n - i1])
    ld t0, O_B(sp)
    mul t0, s1, t0
    sub t0, t0, s1
    ld t1, O_D(sp)
    add t0, t0, t1
    ld t1, O_I1(sp)
    sub t2, s1, t1
    V_ARD t3, t2
    add t0, t0, t3
    li t2, 25
    sub t2, t2, t0
    V_CEQ t3, t1, t2
    sd t3, O_TV1(sp)
    V_WV O_TV1, O_D, O_RES1, .LA_after1
    # arr[0] = ((((arr[3]*c) <= c) - 6) + n) > (b / arr[n - i1] + 1)
    ld t0, O_I1(sp)
    sub t0, s1, t0
    V_ARD a1, t0
    ld a0, O_B(sp)
    call vex_fdiv
    addi s2, a0, 1
    ld t0, 16(s0)
    ld t1, O_C(sp)
    mul t0, t0, t1
    V_CLE t2, t0, t1
    addi t2, t2, -6
    add t2, t2, s1
    V_CGT t3, t2, s2
    sd t3, O_TV1(sp)
    sd zero, O_TI1(sp)
    V_WA O_TV1, O_TI1, O_RES1, .LA_after1
.LA1_149end:
    V_FIN O_DONE1, .LA_after1

    # ---- par A, branch 2 ----
.LA2_start:
    li t0, 1
    sd t0, O_TV2(sp)
    V_WV O_TV2, O_I3, O_RES2, .LA_after2
.LA2_w:
    ld t0, O_I3(sp)
    sub t0, s1, t0
    beqz t0, .LA2_wend
    # (1 != 35) always holds -> then branch
    # d = d % 7
    ld a0, O_D(sp)
    li a1, 7
    call vex_fmod
    sd a0, O_TV2(sp)
    V_WV O_TV2, O_D, O_RES2, .LA_after2
    # c = c % 23
    ld a0, O_C(sp)
    li a1, 23
    call vex_fmod
    sd a0, O_TV2(sp)
    V_WV O_TV2, O_C, O_RES2, .LA_after2
    # arr[i3] = 9 == arr[3]
    ld t0, 16(s0)
    li t1, 9
    V_CEQ t2, t1, t0
    sd t2, O_TV2(sp)
    ld t0, O_I3(sp)
    sd t0, O_TI2(sp)
    V_WA O_TV2, O_TI2, O_RES2, .LA_after2
    # i3 = i3 + 1
    ld t0, O_I3(sp)
    addi t0, t0, 1
    sd t0, O_TV2(sp)
    V_WV O_TV2, O_I3, O_RES2, .LA_after2
    j .LA2_w
.LA2_wend:
    # if (a <= h2(c, b))
    ld a0, O_C(sp)
    ld a1, O_B(sp)
    call h2
    ld t0, O_A(sp)
    V_CLE t1, t0, a0
    bnez t1, .LA2_170else
    # arr[i1] = G1 - G2
    li a0, 8
    ld a1, O_D(sp)
    call vex_fmod
    mv s2, a0
    ld t0, O_I1(sp)
    V_ARD t1, t0
    ld t2, O_A(sp)
    sub t3, t0, t2
    sub t1, t1, t3
    add s2, s2, t1
    ld t0, O_K(sp)
    ld t1, 24(s0)
    sub t0, t0, t1
    li t1, 1
    V_CNE t2, t1, t0
    ld t0, 8(s0)
    ld t1, O_B(sp)
    mul t0, t0, t1
    add t0, t0, t2
    sub t0, s2, t0
    sd t0, O_TV2(sp)
    ld t0, O_I1(sp)
    sd t0, O_TI2(sp)
    V_WA O_TV2, O_TI2, O_RES2, .LA_after2
    # k = n - (((k % 6) - ((i1 == 8 + k + a) - i1)) / c)
    ld a0, O_K(sp)
    li a1, 6
    call vex_fmod
    mv s2, a0
    ld t0, O_K(sp)
    ld t1, O_A(sp)
    add t0, t1, t0
    addi t0, t0, 8
    ld t1, O_I1(sp)
    V_CEQ t2, t1, t0
    sub t2, t2, t1
    sub a0, s2, t2
    ld a1, O_C(sp)
    call vex_fdiv
    sub t0, s1, a0
    sd t0, O_TV2(sp)
    V_WV O_TV2, O_K, O_RES2, .LA_after2
    j .LA2_170end
.LA2_170else:
    # b = (c + (d + 7)) < b
    ld t0, O_D(sp)
    addi t0, t0, 7
    ld t1, O_C(sp)
    add t0, t1, t0
    ld t1, O_B(sp)
    V_CLT t2, t0, t1
    sd t2, O_TV2(sp)
    V_WV O_TV2, O_B, O_RES2, .LA_after2
    # c = (d*c - d) - (c + (arr[n] + arr[4]))
    ld t0, O_D(sp)
    ld t1, O_C(sp)
    mul t2, t1, t0
    sub t2, t2, t0
    V_ARD t3, s1
    ld t4, 24(s0)
    add t3, t3, t4
    add t3, t1, t3
    sub t2, t2, t3
    sd t2, O_TV2(sp)
    V_WV O_TV2, O_C, O_RES2, .LA_after2
.LA2_170end:
    V_FIN O_DONE2, .LA_after2

    # ---- par A, branch 3 ----
.LA3_start:
    # k = ((n*a == c) + a) % 7
    ld t0, O_A(sp)
    mul t1, s1, t0
    ld t2, O_C(sp)
    V_CEQ t3, t1, t2
    add a0, t3, t0
    li a1, 7
    call vex_fmod
    sd a0, O_TV3(sp)
    V_WV O_TV3, O_K, O_RES3, .LA_after3
    li t0, 1
    sd t0, O_TV3(sp)
    V_WV O_TV3, O_I4, O_RES3, .LA_after3
.LA3_w:
    ld t0, O_I4(sp)
    sub t0, s1, t0
    beqz t0, .LA3_wend
    # b = n * a
    ld t0, O_A(sp)
    mul t0, s1, t0
    sd t0, O_TV3(sp)
    V_WV O_TV3, O_B, O_RES3, .LA_after3
    # i4 = i4 + 1
    ld t0, O_I4(sp)
    addi t0, t0, 1
    sd t0, O_TV3(sp)
    V_WV O_TV3, O_I4, O_RES3, .LA_after3
    j .LA3_w
.LA3_wend:
    # arr[3] = c * (arr[n - i1] - arr[i1])
    ld t0, O_I1(sp)
    sub t1, s1, t0
    V_ARD t2, t1
    V_ARD t3, t0
    sub t2, t2, t3
    ld t1, O_C(sp)
    mul t2, t1, t2
    sd t2, O_TV3(sp)
    li t0, 3
    sd t0, O_TI3(sp)
    V_WA O_TV3, O_TI3, O_RES3, .LA_after3
    # arr[i1] = arr[i1 - n] % (arr[i1 + 1] - a)
    ld t0, O_I1(sp)
    sub t1, t0, s1
    V_ARD a0, t1
    V_AM t2, t0
    ld t3, O_A(sp)
    sub a1, t2, t3
    call vex_fmod
    sd a0, O_TV3(sp)
    ld t0, O_I1(sp)
    sd t0, O_TI3(sp)
    V_WA O_TV3, O_TI3, O_RES3, .LA_after3
    V_FIN O_DONE3, .LA_after3

.Lif120_end:
    # if (((n <= arr[i1])) - arr[i1 + 1])
    ld t0, O_I1(sp)
    V_ARD t1, t0
    V_CLE t2, s1, t1
    V_AM t3, t0
    sub t2, t2, t3
    bnez t2, .Lif188_else
    # if (c + b)
    ld t0, O_C(sp)
    ld t1, O_B(sp)
    add t0, t0, t1
    bnez t0, .Lif189_else
    # d = 9 / (h1(c, b) + 1)
    ld a0, O_C(sp)
    ld a1, O_B(sp)
    call h1
    addi a1, a0, 1
    li a0, 9
    call vex_fdiv
    sd a0, O_D(sp)
    j .Lif188_end
.Lif189_else:
    # arr[i1] = (k < (c != b)) + b
    ld t0, O_C(sp)
    ld t1, O_B(sp)
    V_CNE t2, t0, t1
    ld t0, O_K(sp)
    V_CLT t3, t0, t2
    add t3, t3, t1
    ld t0, O_I1(sp)
    V_AST t3, t0, t4
    # arr[i1] = arr[i1] - a
    ld t0, O_I1(sp)
    V_ARD t1, t0
    ld t2, O_A(sp)
    sub t1, t1, t2
    V_AST t1, t0, t3
    j .Lif188_end
.Lif188_else:
    # arr[i1] = i1 - (d > i1)
    ld t0, O_I1(sp)
    ld t1, O_D(sp)
    V_CGT t2, t1, t0
    sub t2, t0, t2
    V_AST t2, t0, t3
    V_PARREV .LB1_start, .LB2_start, .LB3_start, .LB_loop, .LB_after1, .LB_after2, .LB_after3, .Lif188_end

    # ---- par B, branch 1 ----
.LB1_start:
    li t0, 1
    sd t0, O_TV1(sp)
    V_WV O_TV1, O_I5, O_RES1, .LB_after1
.LB1_w:
    ld t0, O_I5(sp)
    sub t0, s1, t0
    beqz t0, .LB1_wend
    # if (arr[1] / (a > 1))
    ld t0, O_A(sp)
    li t1, 1
    V_CGT a1, t0, t1
    ld a0, 0(s0)
    call vex_fdiv
    bnez a0, .LB1_200else
    # a = a == b
    ld t0, O_A(sp)
    ld t1, O_B(sp)
    V_CEQ t2, t0, t1
    sd t2, O_TV1(sp)
    V_WV O_TV1, O_A, O_RES1, .LB_after1
    j .LB1_200end
.LB1_200else:
    # d = h1(k, c) + arr[i5 + 1]
    ld a0, O_K(sp)
    ld a1, O_C(sp)
    call h1
    ld t0, O_I5(sp)
    V_AM t1, t0
    add t1, a0, t1
    sd t1, O_TV1(sp)
    V_WV O_TV1, O_D, O_RES1, .LB_after1
.LB1_200end:
    # if (c * arr[n])
    ld t0, O_C(sp)
    V_ARD t1, s1
    mul t0, t0, t1
    bnez t0, .LB1_205else
    # b = b % 7
    ld a0, O_B(sp)
    li a1, 7
    call vex_fmod
    sd a0, O_TV1(sp)
    V_WV O_TV1, O_B, O_RES1, .LB_after1
    j .LB1_205end
.LB1_205else:
    # b = 8 - (arr[i5 - n] + arr[n - i5])
    ld t0, O_I5(sp)
    sub t1, t0, s1
    V_ARD t2, t1
    sub t1, s1, t0
    V_ARD t3, t1
    add t2, t2, t3
    li t1, 8
    sub t1, t1, t2
    sd t1, O_TV1(sp)
    V_WV O_TV1, O_B, O_RES1, .LB_after1
    # b = h2(d, a) * (8 == (arr[i5] > 7))
    ld a0, O_D(sp)
    ld a1, O_A(sp)
    call h2
    ld t0, O_I5(sp)
    V_ARD t1, t0
    li t2, 7
    V_CGT t3, t1, t2
    li t2, 8
    V_CEQ t4, t2, t3
    mul t0, a0, t4
    sd t0, O_TV1(sp)
    V_WV O_TV1, O_B, O_RES1, .LB_after1
.LB1_205end:
    # i5 = i5 + 1
    ld t0, O_I5(sp)
    addi t0, t0, 1
    sd t0, O_TV1(sp)
    V_WV O_TV1, O_I5, O_RES1, .LB_after1
    j .LB1_w
.LB1_wend:
    # arr[i1] = i1 - (((b*i1) / ((c/9) + 6)) - n)
    ld a0, O_C(sp)
    li a1, 9
    call vex_fdiv
    addi a1, a0, 6
    ld t0, O_B(sp)
    ld t1, O_I1(sp)
    mul a0, t0, t1
    call vex_fdiv
    sub a0, a0, s1
    ld t0, O_I1(sp)
    sub a0, t0, a0
    sd a0, O_TV1(sp)
    sd t0, O_TI1(sp)
    V_WA O_TV1, O_TI1, O_RES1, .LB_after1
    # if ((a*d) + (c + b))
    ld t0, O_A(sp)
    ld t1, O_D(sp)
    mul t0, t0, t1
    ld t1, O_C(sp)
    ld t2, O_B(sp)
    add t1, t1, t2
    add t0, t0, t1
    bnez t0, .LB1_214else
    # a = d * (a * (arr[4] - b * (arr[i1] + k)))
    ld t0, O_I1(sp)
    V_ARD t1, t0
    ld t2, O_K(sp)
    add t1, t1, t2
    ld t2, O_B(sp)
    mul t1, t2, t1
    ld t2, 24(s0)
    sub t2, t2, t1
    ld t3, O_A(sp)
    mul t2, t3, t2
    ld t3, O_D(sp)
    mul t2, t3, t2
    sd t2, O_TV1(sp)
    V_WV O_TV1, O_A, O_RES1, .LB_after1
    # a = a % 7
    ld a0, O_A(sp)
    li a1, 7
    call vex_fmod
    sd a0, O_TV1(sp)
    V_WV O_TV1, O_A, O_RES1, .LB_after1
    j .LB1_214end
.LB1_214else:
    # c = c % 7
    ld a0, O_C(sp)
    li a1, 7
    call vex_fmod
    sd a0, O_TV1(sp)
    V_WV O_TV1, O_C, O_RES1, .LB_after1
    # b = arr[1] - b
    ld t0, 0(s0)
    ld t1, O_B(sp)
    sub t0, t0, t1
    sd t0, O_TV1(sp)
    V_WV O_TV1, O_B, O_RES1, .LB_after1
    # c = 11 % (5 / 9)
    li a0, 5
    li a1, 9
    call vex_fdiv
    mv a1, a0
    li a0, 11
    call vex_fmod
    sd a0, O_TV1(sp)
    V_WV O_TV1, O_C, O_RES1, .LB_after1
.LB1_214end:
    V_FIN O_DONE1, .LB_after1

    # ---- par B, branch 2 ----
.LB2_start:
    # a = a % 13
    ld a0, O_A(sp)
    li a1, 13
    call vex_fmod
    sd a0, O_TV2(sp)
    V_WV O_TV2, O_A, O_RES2, .LB_after2
    li t0, 1
    sd t0, O_TV2(sp)
    V_WV O_TV2, O_I6, O_RES2, .LB_after2
.LB2_w:
    ld t0, O_I6(sp)
    sub t0, s1, t0
    beqz t0, .LB2_wend
    # a = 23 % (6 < arr[n - i6])
    ld t0, O_I6(sp)
    sub t0, s1, t0
    V_ARD t1, t0
    li t2, 6
    V_CLT a1, t2, t1
    li a0, 23
    call vex_fmod
    sd a0, O_TV2(sp)
    V_WV O_TV2, O_A, O_RES2, .LB_after2
    # i6 = i6 + 1
    ld t0, O_I6(sp)
    addi t0, t0, 1
    sd t0, O_TV2(sp)
    V_WV O_TV2, O_I6, O_RES2, .LB_after2
    j .LB2_w
.LB2_wend:
    # arr[i1] = d - (h2(i1, b) > c)
    ld a0, O_I1(sp)
    ld a1, O_B(sp)
    call h2
    ld t0, O_C(sp)
    V_CGT t1, a0, t0
    ld t0, O_D(sp)
    sub t0, t0, t1
    sd t0, O_TV2(sp)
    ld t0, O_I1(sp)
    sd t0, O_TI2(sp)
    V_WA O_TV2, O_TI2, O_RES2, .LB_after2
    # arr[1] = d + ((((c == i1) * arr[i1]) / n) + n)
    ld t0, O_C(sp)
    ld t1, O_I1(sp)
    V_CEQ t2, t0, t1
    V_ARD t3, t1
    mul a0, t2, t3
    mv a1, s1
    call vex_fdiv
    add a0, a0, s1
    ld t0, O_D(sp)
    add a0, t0, a0
    sd a0, O_TV2(sp)
    li t0, 1
    sd t0, O_TI2(sp)
    V_WA O_TV2, O_TI2, O_RES2, .LB_after2
    V_FIN O_DONE2, .LB_after2

    # ---- par B, branch 3 ----
.LB3_start:
    # k = 7 % (i1 / a)
    ld a0, O_I1(sp)
    ld a1, O_A(sp)
    call vex_fdiv
    mv a1, a0
    li a0, 7
    call vex_fmod
    sd a0, O_TV3(sp)
    V_WV O_TV3, O_K, O_RES3, .LB_after3
    li t0, 1
    sd t0, O_TV3(sp)
    V_WV O_TV3, O_I7, O_RES3, .LB_after3
.LB3_w:
    ld t0, O_I7(sp)
    sub t0, s1, t0
    beqz t0, .LB3_wend
    # if (arr[i7 + 1] != d + (3 < c))
    ld t0, O_C(sp)
    li t1, 3
    V_CLT t2, t1, t0
    ld t0, O_D(sp)
    add t2, t0, t2
    ld t0, O_I7(sp)
    V_AM t1, t0
    beq t1, t2, .LB3_235else
    # k = k % 17
    ld a0, O_K(sp)
    li a1, 17
    call vex_fmod
    sd a0, O_TV3(sp)
    V_WV O_TV3, O_K, O_RES3, .LB_after3
    j .LB3_235end
.LB3_235else:
    # arr[3] = 5 + c
    ld t0, O_C(sp)
    addi t0, t0, 5
    sd t0, O_TV3(sp)
    li t0, 3
    sd t0, O_TI3(sp)
    V_WA O_TV3, O_TI3, O_RES3, .LB_after3
    # arr[i7] = 5 + arr[i7 + 1]
    ld t0, O_I7(sp)
    V_AM t1, t0
    addi t1, t1, 5
    sd t1, O_TV3(sp)
    sd t0, O_TI3(sp)
    V_WA O_TV3, O_TI3, O_RES3, .LB_after3
.LB3_235end:
    # arr[i7] = ((c - 2) + d) > (k <= a)
    ld t0, O_K(sp)
    ld t1, O_A(sp)
    V_CLE t2, t0, t1
    ld t0, O_C(sp)
    addi t0, t0, -2
    ld t1, O_D(sp)
    add t0, t0, t1
    V_CGT t3, t0, t2
    sd t3, O_TV3(sp)
    ld t0, O_I7(sp)
    sd t0, O_TI3(sp)
    V_WA O_TV3, O_TI3, O_RES3, .LB_after3
    # i7 = i7 + 1
    ld t0, O_I7(sp)
    addi t0, t0, 1
    sd t0, O_TV3(sp)
    V_WV O_TV3, O_I7, O_RES3, .LB_after3
    j .LB3_w
.LB3_wend:
    # b = (4 - (a == (7 > arr[n]))) == k
    V_ARD t0, s1
    li t1, 7
    V_CGT t2, t1, t0
    ld t0, O_A(sp)
    V_CEQ t3, t0, t2
    li t0, 4
    sub t0, t0, t3
    ld t1, O_K(sp)
    V_CEQ t2, t0, t1
    sd t2, O_TV3(sp)
    V_WV O_TV3, O_B, O_RES3, .LB_after3
    V_FIN O_DONE3, .LB_after3

.Lif188_end:
    ld t0, O_I1(sp)
    addi t0, t0, 1
    sd t0, O_I1(sp)
    j .Lw1
.Lw1_end:
    j .Ltop_end

.Ltop_else:
    V_PARREV .LC1_start, .LC2_start, .LC3_start, .LC_loop, .LC_after1, .LC_after2, .LC_after3, .Ltop_end

    # ---- par C, branch 1 ----
.LC1_start:
    li t0, 1
    sd t0, O_TV1(sp)
    V_WV O_TV1, O_I8, O_RES1, .LC_after1
.LC1_w:
    ld t0, O_I8(sp)
    sub t0, t0, s1
    beqz t0, .LC1_wend
    # k = arr[i8 + 1] * 3
    ld t0, O_I8(sp)
    V_AM t1, t0
    li t2, 3
    mul t1, t1, t2
    sd t1, O_TV1(sp)
    V_WV O_TV1, O_K, O_RES1, .LC_after1
    # i8 = i8 + 1
    ld t0, O_I8(sp)
    addi t0, t0, 1
    sd t0, O_TV1(sp)
    V_WV O_TV1, O_I8, O_RES1, .LC_after1
    j .LC1_w
.LC1_wend:
    # k = k % 23
    ld a0, O_K(sp)
    li a1, 23
    call vex_fmod
    sd a0, O_TV1(sp)
    V_WV O_TV1, O_K, O_RES1, .LC_after1
    V_FIN O_DONE1, .LC_after1

    # ---- par C, branch 2 ----
.LC2_start:
    # d = (arr[n] - (b - b)) > a
    ld t0, O_B(sp)
    sub t0, t0, t0
    V_ARD t1, s1
    sub t1, t1, t0
    ld t2, O_A(sp)
    V_CGT t3, t1, t2
    sd t3, O_TV2(sp)
    V_WV O_TV2, O_D, O_RES2, .LC_after2
    li t0, 1
    sd t0, O_TV2(sp)
    V_WV O_TV2, O_I9, O_RES2, .LC_after2
.LC2_w:
    ld t0, O_I9(sp)
    sub t0, s1, t0
    beqz t0, .LC2_wend
    # if (n + (i9 + 9))
    ld t0, O_I9(sp)
    addi t0, t0, 9
    add t0, s1, t0
    bnez t0, .LC2_261else
    # c = arr[n - i9] == c - (((arr[n] % (d % 4)) - (i9 - c)) * arr[i9 + 1])
    ld a0, O_D(sp)
    li a1, 4
    call vex_fmod
    mv a1, a0
    V_ARD a0, s1
    call vex_fmod
    mv s2, a0
    ld t0, O_I9(sp)
    ld t1, O_C(sp)
    sub t2, t0, t1
    sub t2, s2, t2
    V_AM t3, t0
    mul t2, t2, t3
    sub t2, t1, t2
    sub t4, s1, t0
    V_ARD t5, t4
    V_CEQ t6, t5, t2
    sd t6, O_TV2(sp)
    V_WV O_TV2, O_C, O_RES2, .LC_after2
    j .LC2_261end
.LC2_261else:
    # arr[i9] = b - h2(i9, 6)
    ld a0, O_I9(sp)
    li a1, 6
    call h2
    ld t0, O_B(sp)
    sub t0, t0, a0
    sd t0, O_TV2(sp)
    ld t0, O_I9(sp)
    sd t0, O_TI2(sp)
    V_WA O_TV2, O_TI2, O_RES2, .LC_after2
.LC2_261end:
    # i9 = i9 + 1
    ld t0, O_I9(sp)
    addi t0, t0, 1
    sd t0, O_TV2(sp)
    V_WV O_TV2, O_I9, O_RES2, .LC_after2
    j .LC2_w
.LC2_wend:
    # a = ((c == 2) - n) % 13
    ld t0, O_C(sp)
    li t1, 2
    V_CEQ t2, t0, t1
    sub a0, t2, s1
    li a1, 13
    call vex_fmod
    sd a0, O_TV2(sp)
    V_WV O_TV2, O_A, O_RES2, .LC_after2
    V_FIN O_DONE2, .LC_after2

    # ---- par C, branch 3 ----
.LC3_start:
    li t0, 1
    sd t0, O_TV3(sp)
    V_WV O_TV3, O_I10, O_RES3, .LC_after3
.LC3_w:
    ld t0, O_I10(sp)
    sub t0, t0, s1
    beqz t0, .LC3_wend
    # b = ((n - arr[4]) - k) % 13
    ld t0, 24(s0)
    sub t0, s1, t0
    ld t1, O_K(sp)
    sub a0, t0, t1
    li a1, 13
    call vex_fmod
    sd a0, O_TV3(sp)
    V_WV O_TV3, O_B, O_RES3, .LC_after3
    # i10 = i10 + 1
    ld t0, O_I10(sp)
    addi t0, t0, 1
    sd t0, O_TV3(sp)
    V_WV O_TV3, O_I10, O_RES3, .LC_after3
    j .LC3_w
.LC3_wend:
    # b = ((k - c) - n) % 17
    ld t0, O_K(sp)
    ld t1, O_C(sp)
    sub t0, t0, t1
    sub a0, t0, s1
    li a1, 17
    call vex_fmod
    sd a0, O_TV3(sp)
    V_WV O_TV3, O_B, O_RES3, .LC_after3
    # if (7 - 7*d)
    ld t0, O_D(sp)
    li t1, 7
    mul t0, t1, t0
    sub t0, t1, t0
    bnez t0, .LC3_276else
    # b = (G > (arr[1] % 8)) - 7
    ld a0, 0(s0)
    li a1, 8
    call vex_fmod
    mv s2, a0
    ld t0, O_D(sp)
    V_ARD t1, s1
    add t1, t1, t0
    add t1, t0, t1
    ld t2, O_K(sp)
    add t1, t1, t2
    li t2, 2
    V_CEQ t3, t2, t0
    addi t3, t3, 3
    V_CEQ t4, t1, t3
    V_CGT t5, t4, s2
    addi t5, t5, -7
    sd t5, O_TV3(sp)
    V_WV O_TV3, O_B, O_RES3, .LC_after3
    j .LC3_276end
.LC3_276else:
    # arr[1] = b + (2 - 8)
    ld t0, O_B(sp)
    addi t0, t0, -6
    sd t0, O_TV3(sp)
    li t0, 1
    sd t0, O_TI3(sp)
    V_WA O_TV3, O_TI3, O_RES3, .LC_after3
    # b = d + (b - 8)
    ld t0, O_B(sp)
    addi t0, t0, -8
    ld t1, O_D(sp)
    add t0, t1, t0
    sd t0, O_TV3(sp)
    V_WV O_TV3, O_B, O_RES3, .LC_after3
    # d = arr[n] != c - (d + k)
    ld t0, O_D(sp)
    ld t1, O_K(sp)
    add t0, t0, t1
    ld t1, O_C(sp)
    sub t1, t1, t0
    V_ARD t2, s1
    V_CNE t3, t2, t1
    sd t3, O_TV3(sp)
    V_WV O_TV3, O_D, O_RES3, .LC_after3
.LC3_276end:
    V_FIN O_DONE3, .LC_after3

.Ltop_end:
    sd zero, O_S(sp)
    li t0, 1
    sd t0, O_Q(sp)
.Lfw:
    ld t0, O_Q(sp)
    addi t1, s1, 1
    sub t1, t1, t0
    beqz t1, .Lfw_end
    ld t2, O_S(sp)
    li t3, 3
    mul t2, t2, t3
    V_ARD t4, t0
    add t2, t2, t4
    sd t2, O_S(sp)
    addi t0, t0, 1
    sd t0, O_Q(sp)
    j .Lfw
.Lfw_end:
    ld t0, O_A(sp)
    ld t1, O_D(sp)
    V_CGT t2, t0, t1
    ld t3, O_S(sp)
    add a0, t3, t2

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
    addi sp, sp, FRAME
    ret
