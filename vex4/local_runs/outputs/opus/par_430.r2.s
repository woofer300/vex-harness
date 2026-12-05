    .text
    .equ oARR, 0
    .equ oN, 8
    .equ oK, 16
    .equ oA, 24
    .equ oB, 32
    .equ oC, 40
    .equ oD, 48
    .equ oS, 56
    .equ oQ, 64
    .equ oI1, 72
    .equ oI2, 80
    .equ oI3, 88
    .equ oI4, 96
    .equ oI5, 104
    .equ oI6, 112
    .equ oI7, 120
    .equ oI8, 128
    .equ oI9, 136
    .equ oI10, 144
    .equ oI11, 152
    .equ oI12, 160
    .equ oI13, 168
    .equ oI14, 176
    .equ oI15, 184
    .equ oI16, 192
    .equ oI17, 200
    .equ oI18, 208
    .equ oI19, 216
    .equ oI20, 224
    .equ oI21, 232
    .equ oI22, 240
    .equ oI23, 248
    .equ oI24, 256
    .equ oR1, 264
    .equ oR2, 272
    .equ oR3, 280
    .equ oBUD, 288
    .equ oTV1, 296
    .equ oTI1, 304
    .equ oTV2, 312
    .equ oTI2, 320
    .equ oTV3, 328
    .equ oTI3, 336

    .macro AR rd, ri
    ld t6, oARR(sp)
    slli \rd, \ri, 3
    add \rd, \rd, t6
    ld \rd, -8(\rd)
    .endm

    .macro AW rv, ri
    ld t6, oARR(sp)
    slli t5, \ri, 3
    add t5, t5, t6
    sd \rv, 0(t5)
    .endm

    .macro CLT rd, x, y
    slt \rd, \x, \y
    xori \rd, \rd, 1
    .endm

    .macro CGT rd, x, y
    slt \rd, \y, \x
    xori \rd, \rd, 1
    .endm

    .macro CLE rd, x, y
    slt \rd, \y, \x
    .endm

    .macro CEQ rd, x, y
    sub \rd, \x, \y
    snez \rd, \rd
    .endm

    .macro CNE rd, x, y
    sub \rd, \x, \y
    seqz \rd, \rd
    .endm

    .macro FMOD rd, x, y
    rem t6, \x, \y
    beqz t6, .Lm\@
    xor t5, t6, \y
    bgez t5, .Lm\@
    add t6, t6, \y
.Lm\@:
    mv \rd, t6
    .endm

    .macro JZ r, lbl
    bnez \r, .Lj\@
    j \lbl
.Lj\@:
    .endm

    .macro JNZ r, lbl
    beqz \r, .Lj\@
    j \lbl
.Lj\@:
    .endm

    .macro STEP rs, aft
    ld t0, oBUD(sp)
    addi t0, t0, -1
    sd t0, oBUD(sp)
    bnez t0, .Ls\@
    lla t0, .Ls\@
    sd t0, \rs(sp)
    j \aft
.Ls\@:
    .endm

    .macro PSET var, tv, rs, aft
    sd t1, \tv(sp)
    STEP \rs, \aft
    ld t1, \tv(sp)
    sd t1, \var(sp)
    STEP \rs, \aft
    .endm

    .macro PAW tv, ti, rs, aft
    sd t1, \tv(sp)
    sd t2, \ti(sp)
    STEP \rs, \aft
    ld t1, \tv(sp)
    ld t2, \ti(sp)
    AW t1, t2
    STEP \rs, \aft
    .endm

    .macro PS1 var, aft
    PSET \var, oTV1, oR1, \aft
    .endm
    .macro PS2 var, aft
    PSET \var, oTV2, oR2, \aft
    .endm
    .macro PS3 var, aft
    PSET \var, oTV3, oR3, \aft
    .endm
    .macro PW1 aft
    PAW oTV1, oTI1, oR1, \aft
    .endm
    .macro PW2 aft
    PAW oTV2, oTI2, oR2, \aft
    .endm
    .macro PW3 aft
    PAW oTV3, oTI3, oR3, \aft
    .endm

    .macro FIN rs, aft
    sd zero, \rs(sp)
    j \aft
    .endm

    .macro TRY rs, n, aft
    ld t0, \rs(sp)
    beqz t0, \aft
    li t1, \n
    sd t1, oBUD(sp)
    jr t0
    .endm

    .macro DONE lp
    ld t0, oR1(sp)
    ld t1, oR2(sp)
    or t0, t0, t1
    ld t1, oR3(sp)
    or t0, t0, t1
    bnez t0, \lp
    .endm

    .align 2
h1:
    slti t1, a0, 1
    xori t1, t1, 1
    xor t2, a0, t1
    snez t2, t2
    add t3, a0, t2
    mul t4, a1, a0
    bnez t4, .Lh1_e
    slli t5, a1, 1
    addi t5, t5, 5
    mul a0, t3, t5
    addi a0, a0, -9
    ret
.Lh1_e:
    addi t5, a0, -5
    seqz t5, t5
    sub t6, a1, t5
    add a0, t6, a0
    addi a0, a0, -9
    ret

    .align 2
h2:
    neg a0, a1
    ret

    .align 2
    .globl solve
solve:
    addi sp, sp, -400
    sd ra, 392(sp)
    sd s1, 384(sp)
    sd s2, 376(sp)
    sd s3, 368(sp)
    sd s4, 360(sp)
    sd a0, oARR(sp)
    sd a1, oN(sp)
    sd a2, oK(sp)
    # a = n - n
    sd zero, oA(sp)
    # b
    ld a0, oN(sp)
    ld a1, oA(sp)
    call h1
    mv s1, a0
    ld t0, oN(sp)
    AR t1, t0
    addi t1, t1, 3
    ld t2, oA(sp)
    li t3, 1
    sub t2, t3, t2
    CNE t1, t1, t2
    mul t1, s1, t1
    sd t1, oB(sp)
    # c
    ld a0, oB(sp)
    ld a1, oA(sp)
    call h1
    ld t0, oB(sp)
    addi t0, t0, 3
    ld t1, oN(sp)
    sub t0, t0, t1
    ld t1, oK(sp)
    mul t0, t1, t0
    slli t0, t0, 1
    mul t0, a0, t0
    sd t0, oC(sp)
    # d
    ld t0, oA(sp)
    ld t1, oB(sp)
    sub t0, t0, t1
    ld t1, oC(sp)
    sub t0, t0, t1
    ld t1, oN(sp)
    AR t1, t1
    li t2, 1
    AR t2, t2
    ld t3, oB(sp)
    sub t3, t3, t2
    CNE t1, t1, t3
    add t0, t0, t1
    sd t0, oD(sp)
    # arr[1] = d - 3*d
    ld t0, oD(sp)
    li t1, 3
    mul t1, t1, t0
    sub t0, t0, t1
    li t2, 1
    AW t0, t2
    # if (a + d)
    ld t0, oA(sp)
    ld t1, oD(sp)
    add t0, t0, t1
    JNZ t0, .L_else116
    # if (7 - 9a)
    ld t0, oA(sp)
    li t1, 9
    mul t0, t1, t0
    li t1, 7
    sub t0, t1, t0
    JNZ t0, .L_else117
    ld t0, oD(sp)
    ld t1, oN(sp)
    add t0, t0, t1
    ld t1, oK(sp)
    mul t0, t1, t0
    sd t0, oD(sp)
    j .L_after117
.L_else117:
    # ---- par P1 (reversed) ----
    lla t0, .LP1_b1
    sd t0, oR1(sp)
    lla t0, .LP1_b2
    sd t0, oR2(sp)
    lla t0, .LP1_b3
    sd t0, oR3(sp)
.LP1_loop:
    TRY oR3, 3, .LP1_a3
.LP1_a3:
    TRY oR2, 2, .LP1_a2
.LP1_a2:
    TRY oR1, 1, .LP1_a1
.LP1_a1:
    DONE .LP1_loop
    j .LP1_end

.LP1_b1:
    li t1, 1
    PS1 oI1, .LP1_a1
.LP1_b1_w:
    ld t0, oN(sp)
    ld t1, oI1(sp)
    sub t0, t0, t1
    JZ t0, .LP1_b1_we
    li t0, 2
    AR t0, t0
    ld t1, oN(sp)
    add t0, t1, t0
    ld t2, oK(sp)
    sub t0, t2, t0
    li t2, 6
    mul t0, t0, t2
    add t0, t0, t1
    ld t2, oI1(sp)
    mul t2, t1, t2
    li t3, 3
    AR t3, t3
    CLT t3, t3, t2
    CLT t0, t0, t3
    JNZ t0, .LP1_b1_e1
    ld t0, oD(sp)
    li t4, 13
    FMOD t1, t0, t4
    PS1 oD, .LP1_a1
    j .LP1_b1_x1
.LP1_b1_e1:
    ld t0, oA(sp)
    addi t0, t0, 4
    ld t1, oB(sp)
    CGT t0, t0, t1
    li t2, 3
    AR t2, t2
    ld t3, oC(sp)
    CLT t2, t2, t3
    sub t2, t2, t0
    ld t1, oD(sp)
    sub t1, t1, t2
    PS1 oB, .LP1_a1
.LP1_b1_x1:
    ld t1, oI1(sp)
    addi t1, t1, 1
    PS1 oI1, .LP1_a1
    j .LP1_b1_w
.LP1_b1_we:
    ld t0, oC(sp)
    li t4, 11
    FMOD t1, t0, t4
    PS1 oC, .LP1_a1
    ld t0, oN(sp)
    ld t2, oB(sp)
    add t0, t0, t2
    li t2, 7
    sub t0, t2, t0
    li t4, 17
    FMOD t1, t0, t4
    PS1 oB, .LP1_a1
    FIN oR1, .LP1_a1

.LP1_b2:
    li t1, 1
    PS2 oI2, .LP1_a2
.LP1_b2_w:
    ld t0, oN(sp)
    ld t1, oI2(sp)
    sub t0, t0, t1
    JZ t0, .LP1_b2_we
    ld t0, oN(sp)
    ld t2, oK(sp)
    sub t0, t0, t2
    li t2, 1
    CGT t0, t0, t2
    li t3, 13
    FMOD t1, t3, t0
    PS2 oB, .LP1_a2
    ld t0, oD(sp)
    li t2, 9
    sub t0, t2, t0
    ld t2, oN(sp)
    add t0, t0, t2
    ld t2, oB(sp)
    li t3, 5
    CGT t2, t2, t3
    CGT t0, t0, t2
    JNZ t0, .LP1_b2_e1
    ld t0, oI2(sp)
    ld t2, oN(sp)
    sub t0, t0, t2
    ld t2, oK(sp)
    mul t0, t0, t2
    addi t0, t0, -6
    ld t3, oC(sp)
    add t2, t2, t3
    CLT t0, t0, t2
    li t3, 11
    FMOD t1, t3, t0
    PS2 oB, .LP1_a2
    j .LP1_b2_x1
.LP1_b2_e1:
    ld t1, oB(sp)
    addi t1, t1, 4
    ld t2, oI2(sp)
    PW2 .LP1_a2
.LP1_b2_x1:
    ld t1, oI2(sp)
    addi t1, t1, 1
    PS2 oI2, .LP1_a2
    j .LP1_b2_w
.LP1_b2_we:
    li t0, 4
    AR t0, t0
    ld t1, oB(sp)
    sub t1, t1, t0
    PS2 oC, .LP1_a2
    FIN oR2, .LP1_a2

.LP1_b3:
    li t1, 1
    PS3 oI3, .LP1_a3
.LP1_b3_w:
    ld t0, oN(sp)
    ld t1, oI3(sp)
    sub t0, t0, t1
    JZ t0, .LP1_b3_we
    ld t0, oN(sp)
    AR t0, t0
    li t2, 9
    CNE t0, t2, t0
    ld t2, oA(sp)
    addi t2, t2, 7
    ld t3, oI3(sp)
    add t2, t3, t2
    CGT t0, t0, t2
    ld t2, oA(sp)
    sub t0, t2, t0
    ld t3, oI3(sp)
    CGT t0, t0, t3
    JNZ t0, .LP1_b3_e1
    ld t0, oA(sp)
    li t4, 23
    FMOD t1, t0, t4
    PS3 oA, .LP1_a3
    li t0, 2
    AR t0, t0
    ld t2, oB(sp)
    CEQ t0, t0, t2
    li t4, 13
    FMOD t1, t0, t4
    PS3 oD, .LP1_a3
    j .LP1_b3_x1
.LP1_b3_e1:
    ld t0, oI3(sp)
    ld t2, oN(sp)
    sub t0, t0, t2
    AR t0, t0
    ld t1, oK(sp)
    add t1, t1, t0
    PS3 oK, .LP1_a3
    ld t0, oA(sp)
    li t4, 11
    FMOD t1, t0, t4
    PS3 oA, .LP1_a3
    ld t0, oN(sp)
    ld t2, oI3(sp)
    sub t0, t0, t2
    AR t0, t0
    ld t2, oC(sp)
    CGT t0, t0, t2
    ld t1, oN(sp)
    sub t1, t1, t0
    PS3 oK, .LP1_a3
.LP1_b3_x1:
    ld t1, oI3(sp)
    addi t1, t1, 1
    PS3 oI3, .LP1_a3
    j .LP1_b3_w
.LP1_b3_we:
    ld t0, oD(sp)
    li t4, 11
    FMOD t1, t0, t4
    PS3 oD, .LP1_a3
    ld t0, oN(sp)
    AR t0, t0
    addi t0, t0, -2
    li t4, 11
    FMOD t1, t0, t4
    PS3 oK, .LP1_a3
    FIN oR3, .LP1_a3
.LP1_end:
    # if (n - n) -> always then
    ld t0, oA(sp)
    ld t1, oD(sp)
    add t0, t0, t1
    li t1, 1
    AR t1, t1
    ld t2, oB(sp)
    CNE t1, t1, t2
    mul t0, t0, t1
    sd t0, oC(sp)
    li t0, 4
    AR t0, t0
    ld t1, oC(sp)
    ld t2, oD(sp)
    mul t1, t1, t2
    CGT t0, t0, t1
    li t2, 2
    AW t0, t2
    # i5 loop
    li t0, 1
    sd t0, oI5(sp)
.L_w189:
    ld t0, oN(sp)
    ld t1, oI5(sp)
    sub t0, t0, t1
    JZ t0, .L_w189e
    ld t0, oB(sp)
    ld t1, oA(sp)
    add t0, t0, t1
    ld t1, oK(sp)
    add t0, t0, t1
    ld t1, oN(sp)
    ld t2, oB(sp)
    CEQ t1, t1, t2
    ld t2, oI5(sp)
    ld t3, oN(sp)
    sub t2, t2, t3
    AR t2, t2
    sub t1, t1, t2
    ld t2, oB(sp)
    sub t1, t2, t1
    sub t0, t0, t1
    JNZ t0, .L_e190
    ld t0, oI5(sp)
    ld t1, oA(sp)
    add t1, t0, t1
    sub t1, t1, t0
    ld t2, oN(sp)
    sub t0, t2, t1
    JNZ t0, .L_e191
    ld t0, oN(sp)
    ld t1, oI5(sp)
    sub t2, t0, t1
    AR t3, t2
    ld t4, oD(sp)
    mul t3, t3, t4
    ld t4, oK(sp)
    add t4, t4, t2
    add t3, t3, t4
    CEQ t3, t1, t3
    sd t3, oB(sp)
    sd zero, oK(sp)
    j .L_x190
.L_e191:
    ld t0, oN(sp)
    addi t0, t0, 1
    ld t1, oI5(sp)
    add t0, t0, t1
    li t4, 17
    FMOD t0, t0, t4
    sd t0, oK(sp)
    ld t0, oI5(sp)
    AR t1, t0
    sub t1, t1, t1
    ld t2, oD(sp)
    add t1, t1, t2
    sd t1, oC(sp)
    ld t0, oI5(sp)
    li t1, 6
    sub t1, t1, t0
    sub t1, t0, t1
    ld t2, oC(sp)
    add t2, t2, t1
    sd t2, oC(sp)
    j .L_x190
.L_e190:
    # ---- par P2 (normal) ----
    lla t0, .LP2_b1
    sd t0, oR1(sp)
    lla t0, .LP2_b2
    sd t0, oR2(sp)
    sd zero, oR3(sp)
.LP2_loop:
    TRY oR1, 1, .LP2_a1
.LP2_a1:
    TRY oR2, 2, .LP2_a2
.LP2_a2:
    DONE .LP2_loop
    j .LP2_end

.LP2_b1:
    ld t0, oA(sp)
    li t4, 23
    FMOD t1, t0, t4
    PS1 oA, .LP2_a1
    li t1, 1
    PS1 oI6, .LP2_a1
.LP2_b1_w:
    ld t0, oN(sp)
    ld t1, oI6(sp)
    sub t0, t0, t1
    JZ t0, .LP2_b1_we
    ld t0, oI6(sp)
    AR t0, t0
    ld t1, oN(sp)
    AR t1, t1
    ld t2, oK(sp)
    sub t1, t1, t2
    add t0, t0, t1
    JNZ t0, .LP2_b1_e1
    ld t0, oC(sp)
    li t4, 7
    FMOD t1, t0, t4
    PS1 oC, .LP2_a1
    ld t0, oA(sp)
    li t2, 13
    FMOD t1, t2, t0
    PS1 oA, .LP2_a1
    j .LP2_b1_x1
.LP2_b1_e1:
    ld t0, oI6(sp)
    ld t2, oB(sp)
    sub t2, t0, t2
    add t1, t0, t2
    PS1 oK, .LP2_a1
    ld a0, oA(sp)
    ld a1, oI6(sp)
    call h1
    ld t0, oI6(sp)
    AR t0, t0
    mul t0, t0, a0
    ld t2, oN(sp)
    ld t3, oI6(sp)
    sub t2, t2, t3
    AR t2, t2
    mul t1, t2, t0
    PS1 oA, .LP2_a1
.LP2_b1_x1:
    ld t1, oI6(sp)
    addi t1, t1, 1
    PS1 oI6, .LP2_a1
    j .LP2_b1_w
.LP2_b1_we:
    ld t0, oI5(sp)
    AR t0, t0
    ld t2, oA(sp)
    add t0, t0, t2
    li t2, 8
    CEQ t1, t2, t0
    PS1 oB, .LP2_a1
    FIN oR1, .LP2_a1

.LP2_b2:
    ld t0, oK(sp)
    li t2, 3
    mul t0, t0, t2
    ld t2, oI5(sp)
    AR t2, t2
    CEQ t1, t2, t0
    PS2 oK, .LP2_a2
    li t1, 1
    PS2 oI7, .LP2_a2
.LP2_b2_w:
    ld t0, oN(sp)
    ld t1, oI7(sp)
    sub t0, t0, t1
    JZ t0, .LP2_b2_we
    ld t0, oI7(sp)
    AR t0, t0
    ld t2, oB(sp)
    sub t0, t0, t2
    add t0, t0, t2
    ld t2, oC(sp)
    sub t0, t0, t2
    addi t0, t0, 1
    li t2, 6
    sub t1, t2, t0
    PS2 oA, .LP2_a2
    ld t1, oI7(sp)
    addi t1, t1, 1
    PS2 oI7, .LP2_a2
    j .LP2_b2_w
.LP2_b2_we:
    ld t0, oC(sp)
    ld t2, oK(sp)
    CEQ t0, t2, t0
    sub t0, t2, t0
    JNZ t0, .LP2_b2_e1
    ld t0, oN(sp)
    ld t2, oI5(sp)
    sub t0, t0, t2
    AR t0, t0
    li t2, 4
    CEQ t0, t0, t2
    ld t2, oB(sp)
    sub t1, t2, t0
    PS2 oK, .LP2_a2
    ld t0, oI5(sp)
    AR t0, t0
    li t2, 1
    CGT t2, t2, t0
    CGT t1, t0, t2
    PS2 oA, .LP2_a2
    j .LP2_b2_x1
.LP2_b2_e1:
    ld t0, oA(sp)
    addi t0, t0, 9
    ld t2, oC(sp)
    sub t0, t2, t0
    ld t2, oK(sp)
    ld t3, oN(sp)
    add t3, t2, t3
    sub t0, t0, t3
    li t3, 1
    CNE t3, t3, t2
    ld t4, oC(sp)
    CGT t3, t3, t4
    sub t4, t2, t3
    sub t4, t2, t4
    add t1, t0, t4
    PS2 oD, .LP2_a2
.LP2_b2_x1:
    FIN oR2, .LP2_a2
.LP2_end:
.L_x190:
    # if (n > d)
    ld t0, oN(sp)
    ld t1, oD(sp)
    CGT t0, t0, t1
    JNZ t0, .L_e229
    ld t0, oN(sp)
    AR t1, t0
    sub t1, t0, t1
    li t2, 17
    FMOD t1, t2, t1
    sd t1, oA(sp)
    ld a0, oC(sp)
    ld a1, oB(sp)
    call h1
    ld t0, oN(sp)
    ld t1, oI5(sp)
    sub t2, t0, t1
    AR t2, t2
    sub t3, t1, t0
    AR t3, t3
    mul t2, t2, t3
    CLT t2, t2, t1
    ld t3, oK(sp)
    sub t3, t3, t2
    add t0, a0, t3
    JNZ t0, .L_e231
    ld t0, oA(sp)
    li t1, 10
    CNE t0, t0, t1
    ld t1, oI5(sp)
    AW t0, t1
    j .L_x229
.L_e231:
    ld t0, oI5(sp)
    addi t1, t0, 1
    AR t1, t1
    ld t2, oB(sp)
    CEQ t1, t2, t1
    AR t2, t0
    sub t1, t1, t2
    sd t1, oC(sp)
    ld t0, oK(sp)
    ld t1, oN(sp)
    sub t2, t0, t1
    addi t2, t2, 4
    addi t2, t2, 7
    sub t2, t2, t0
    li t4, 13
    FMOD t2, t2, t4
    sd t2, oC(sp)
    ld t0, oI5(sp)
    addi t1, t0, 1
    AR t1, t1
    CGT t1, t0, t1
    ld t2, oN(sp)
    add t1, t2, t1
    ld t2, oA(sp)
    CEQ t1, t1, t2
    sd t1, oC(sp)
    j .L_x229
.L_e229:
    ld t0, oC(sp)
    ld t1, oD(sp)
    CGT t0, t0, t1
    li t1, 8
    CLE t0, t0, t1
    ld t1, oK(sp)
    CLT t0, t0, t1
    li t1, 1
    AW t0, t1
    ld t0, oN(sp)
    ld t1, oI5(sp)
    sub t0, t0, t1
    AR t0, t0
    ld t1, oK(sp)
    addi t1, t1, -3
    sub t0, t0, t1
    li t1, 1
    AR t1, t1
    CNE t0, t0, t1
    ld t1, oI5(sp)
    AW t0, t1
.L_x229:
    # if (h1(n,b) * ...)
    ld a0, oN(sp)
    ld a1, oB(sp)
    call h1
    ld t0, oN(sp)
    li t1, 2
    sub t0, t1, t0
    ld t1, oI5(sp)
    addi t1, t1, 1
    AR t1, t1
    add t0, t0, t1
    li t1, 7
    CNE t0, t0, t1
    mul t0, a0, t0
    JNZ t0, .L_e242
    # ---- par P3 (reversed) ----
    lla t0, .LP3_b1
    sd t0, oR1(sp)
    lla t0, .LP3_b2
    sd t0, oR2(sp)
    lla t0, .LP3_b3
    sd t0, oR3(sp)
.LP3_loop:
    TRY oR3, 3, .LP3_a3
.LP3_a3:
    TRY oR2, 2, .LP3_a2
.LP3_a2:
    TRY oR1, 1, .LP3_a1
.LP3_a1:
    DONE .LP3_loop
    j .LP3_end

.LP3_b1:
    ld t0, oC(sp)
    ld t2, oI5(sp)
    sub t0, t0, t2
    ld t2, oK(sp)
    add t0, t2, t0
    ld t2, oN(sp)
    CGT t1, t2, t0
    PS1 oC, .LP3_a1
    li t1, 1
    PS1 oI8, .LP3_a1
.LP3_b1_w:
    ld t0, oN(sp)
    ld t1, oI8(sp)
    sub t0, t0, t1
    JZ t0, .LP3_b1_we
    ld t0, oI5(sp)
    ld t2, oI8(sp)
    sub t0, t0, t2
    JNZ t0, .LP3_b1_e1
    ld t0, oK(sp)
    li t4, 23
    FMOD t1, t0, t4
    PS1 oK, .LP3_a1
    j .LP3_b1_x1
.LP3_b1_e1:
    li t1, 0
    ld t2, oI8(sp)
    PW1 .LP3_a1
    li t0, 1
    AR t0, t0
    ld t2, oK(sp)
    CGT t0, t2, t0
    ld t2, oC(sp)
    CLT t1, t2, t0
    PS1 oK, .LP3_a1
    ld a0, oC(sp)
    ld a1, oN(sp)
    call h2
    li t0, 4
    AR t0, t0
    ld t2, oN(sp)
    sub t0, t2, t0
    add t1, a0, t0
    PS1 oK, .LP3_a1
.LP3_b1_x1:
    ld t1, oI8(sp)
    addi t1, t1, 1
    PS1 oI8, .LP3_a1
    j .LP3_b1_w
.LP3_b1_we:
    ld t0, oD(sp)
    li t2, 7
    mul t0, t0, t2
    ld t2, oK(sp)
    CEQ t0, t2, t0
    ld t2, oC(sp)
    add t0, t2, t0
    JNZ t0, .LP3_b1_e2
    ld t0, oN(sp)
    AR t0, t0
    ld t2, oC(sp)
    addi t2, t2, 3
    add t0, t0, t2
    ld t2, oB(sp)
    sub t1, t0, t2
    ld t2, oN(sp)
    ld t3, oI5(sp)
    sub t2, t2, t3
    PW1 .LP3_a1
    ld t0, oN(sp)
    ld t3, oI5(sp)
    CGT t0, t0, t3
    ld t1, oC(sp)
    add t1, t1, t0
    ld t2, oN(sp)
    sub t2, t2, t3
    PW1 .LP3_a1
    j .LP3_b1_x2
.LP3_b1_e2:
    ld t0, oI5(sp)
    addi t0, t0, 1
    AR t0, t0
    ld t2, oB(sp)
    add t0, t0, t2
    ld t2, oK(sp)
    CLE t0, t2, t0
    ld t2, oA(sp)
    mul t1, t2, t0
    ld t2, oI5(sp)
    PW1 .LP3_a1
    ld a0, oN(sp)
    ld a1, oI5(sp)
    call h2
    li t0, 4
    CEQ t0, t0, a0
    ld t2, oA(sp)
    sub t1, t0, t2
    li t2, 1
    PW1 .LP3_a1
    li t1, 1
    PS1 oD, .LP3_a1
.LP3_b1_x2:
    FIN oR1, .LP3_a1

.LP3_b2:
    ld t1, oN(sp)
    slli t1, t1, 3
    ld t2, oI5(sp)
    PW2 .LP3_a2
    li t1, 1
    PS2 oI9, .LP3_a2
.LP3_b2_w:
    ld t0, oI9(sp)
    ld t2, oN(sp)
    sub t0, t0, t2
    JZ t0, .LP3_b2_we
    ld a0, oB(sp)
    ld a1, oA(sp)
    call h2
    addi t1, a0, -1
    PS2 oD, .LP3_a2
    ld t1, oI9(sp)
    addi t1, t1, 1
    PS2 oI9, .LP3_a2
    j .LP3_b2_w
.LP3_b2_we:
    ld t0, oD(sp)
    li t4, 11
    FMOD t1, t0, t4
    PS2 oD, .LP3_a2
    FIN oR2, .LP3_a2

.LP3_b3:
    li t1, 1
    PS3 oI10, .LP3_a3
.LP3_b3_w:
    ld t0, oN(sp)
    ld t1, oI10(sp)
    sub t0, t0, t1
    JZ t0, .LP3_b3_we
    ld t0, oB(sp)
    mul t0, t0, t0
    li t4, 17
    FMOD t1, t0, t4
    PS3 oD, .LP3_a3
    ld t1, oB(sp)
    PS3 oD, .LP3_a3
    ld t1, oI10(sp)
    addi t1, t1, 1
    PS3 oI10, .LP3_a3
    j .LP3_b3_w
.LP3_b3_we:
    ld t0, oN(sp)
    AR t0, t0
    li t1, 1
    sub t1, t1, t0
    ld t2, oI5(sp)
    PW3 .LP3_a3
    FIN oR3, .LP3_a3
.LP3_end:
    ld t0, oI5(sp)
    li t1, 7
    CLE t0, t1, t0
    sd t0, oC(sp)
    j .L_x242
.L_e242:
    ld t0, oI5(sp)
    addi t1, t0, 1
    AR t1, t1
    ld t2, oC(sp)
    addi t2, t2, -3
    sub t2, t2, t1
    AW t2, t0
    ld t0, oK(sp)
    add t0, t0, t0
    li t4, 17
    FMOD t0, t0, t4
    sd t0, oD(sp)
    ld t0, oA(sp)
    li t4, 17
    FMOD t0, t0, t4
    sd t0, oA(sp)
.L_x242:
    ld t0, oI5(sp)
    addi t0, t0, 1
    sd t0, oI5(sp)
    j .L_w189
.L_w189e:
.L_after117:
    # if (b * 5)
    ld t0, oB(sp)
    li t1, 5
    mul t0, t0, t1
    JNZ t0, .L_e290
    li t0, 1
    sd t0, oI11(sp)
.L_w292:
    ld t0, oN(sp)
    ld t1, oI11(sp)
    sub t0, t0, t1
    JZ t0, .L_w292e
    ld t0, oI11(sp)
    AR t0, t0
    ld t1, oC(sp)
    li t2, 4
    sub t1, t2, t1
    sub t0, t0, t1
    JNZ t0, .L_e293
    # ---- par P4 (normal) ----
    lla t0, .LP4_b1
    sd t0, oR1(sp)
    lla t0, .LP4_b2
    sd t0, oR2(sp)
    lla t0, .LP4_b3
    sd t0, oR3(sp)
.LP4_loop:
    TRY oR1, 1, .LP4_a1
.LP4_a1:
    TRY oR2, 2, .LP4_a2
.LP4_a2:
    TRY oR3, 3, .LP4_a3
.LP4_a3:
    DONE .LP4_loop
    j .LP4_end

.LP4_b1:
    li t1, 1
    PS1 oI12, .LP4_a1
.LP4_b1_w:
    ld t0, oI12(sp)
    ld t2, oN(sp)
    sub t0, t0, t2
    JZ t0, .LP4_b1_we
    ld a0, oI11(sp)
    ld a1, oI12(sp)
    call h1
    ld t0, oN(sp)
    mul t0, t0, a0
    li t2, 3
    AR t2, t2
    addi t2, t2, 1
    li t3, 8
    CNE t2, t2, t3
    add t0, t2, t0
    addi t1, t0, 7
    li t2, 0
    PW1 .LP4_a1
    ld t1, oI12(sp)
    addi t1, t1, 1
    PS1 oI12, .LP4_a1
    j .LP4_b1_w
.LP4_b1_we:
    ld t0, oD(sp)
    ld t1, oA(sp)
    add t1, t0, t1
    PS1 oK, .LP4_a1
    ld t0, oA(sp)
    addi t0, t0, 1
    ld t2, oI11(sp)
    AR t2, t2
    ld t3, oN(sp)
    add t2, t2, t3
    add t0, t0, t2
    JNZ t0, .LP4_b1_e1
    ld t0, oI11(sp)
    ld t2, oN(sp)
    sub t0, t0, t2
    AR t0, t0
    addi t2, t2, -4
    add t0, t2, t0
    li t2, 4
    AR t2, t2
    CLT t1, t2, t0
    PS1 oD, .LP4_a1
    j .LP4_b1_x1
.LP4_b1_e1:
    ld a0, oB(sp)
    li a1, 8
    call h1
    li t0, 2
    sub t0, t0, a0
    ld t2, oK(sp)
    CLE t1, t2, t0
    ld t2, oN(sp)
    ld t3, oI11(sp)
    sub t2, t2, t3
    PW1 .LP4_a1
.LP4_b1_x1:
    FIN oR1, .LP4_a1

.LP4_b2:
    ld t0, oK(sp)
    add t0, t0, t0
    ld t2, oC(sp)
    add t0, t0, t2
    li t3, 5
    CGT t0, t3, t0
    sub t0, t0, t2
    ld t3, oA(sp)
    sub t1, t3, t0
    li t2, 0
    PW2 .LP4_a2
    li t1, 1
    PS2 oI13, .LP4_a2
.LP4_b2_w:
    ld t0, oN(sp)
    ld t1, oI13(sp)
    sub t0, t0, t1
    JZ t0, .LP4_b2_we
    ld a0, oI13(sp)
    ld a1, oI11(sp)
    call h2
    ld t0, oN(sp)
    ld t2, oI13(sp)
    sub t0, t0, t2
    AR t0, t0
    sub t0, a0, t0
    ld t2, oD(sp)
    sub t0, t0, t2
    JNZ t0, .LP4_b2_e1
    ld t0, oA(sp)
    addi t0, t0, -8
    ld t2, oC(sp)
    CGT t1, t0, t2
    PS2 oC, .LP4_a2
    ld t0, oB(sp)
    li t2, 2
    CNE t1, t2, t0
    li t2, 1
    PW2 .LP4_a2
    j .LP4_b2_x1
.LP4_b2_e1:
    ld t0, oI13(sp)
    addi t0, t0, 1
    AR t0, t0
    ld t2, oD(sp)
    add t1, t0, t2
    PS2 oA, .LP4_a2
.LP4_b2_x1:
    ld t1, oI13(sp)
    addi t1, t1, 1
    PS2 oI13, .LP4_a2
    j .LP4_b2_w
.LP4_b2_we:
    ld t1, oB(sp)
    addi t1, t1, 4
    ld t2, oN(sp)
    ld t3, oI11(sp)
    sub t2, t2, t3
    PW2 .LP4_a2
    ld t0, oI11(sp)
    li t2, 8
    sub t2, t2, t0
    li t3, 1
    sub t1, t3, t2
    PS2 oD, .LP4_a2
    FIN oR2, .LP4_a2

.LP4_b3:
    li t1, 1
    PS3 oI14, .LP4_a3
.LP4_b3_w:
    ld t0, oN(sp)
    ld t1, oI14(sp)
    sub t0, t0, t1
    JZ t0, .LP4_b3_we
    ld a0, oI11(sp)
    ld a1, oC(sp)
    call h1
    ld t0, oK(sp)
    addi t0, t0, 8
    add t1, a0, t0
    ld t2, oI14(sp)
    PW3 .LP4_a3
    ld t0, oN(sp)
    ld t2, oI14(sp)
    sub t0, t0, t2
    AR t0, t0
    addi t0, t0, 4
    ld t2, oI11(sp)
    CLT t0, t2, t0
    JNZ t0, .LP4_b3_e1
    ld t0, oI14(sp)
    AR t0, t0
    ld t2, oN(sp)
    mul t0, t2, t0
    li t2, 1
    AR t2, t2
    CLT t1, t2, t0
    PS3 oK, .LP4_a3
    ld t0, oI14(sp)
    AR t2, t0
    addi t2, t2, 6
    ld t3, oI11(sp)
    add t2, t2, t3
    add t1, t0, t2
    PS3 oC, .LP4_a3
    j .LP4_b3_x1
.LP4_b3_e1:
    li t0, 1
    AR t0, t0
    li t2, 8
    sub t0, t2, t0
    li t2, 2
    AR t2, t2
    CNE t0, t2, t0
    ld t2, oN(sp)
    sub t1, t2, t0
    ld t2, oI14(sp)
    PW3 .LP4_a3
.LP4_b3_x1:
    ld t1, oI14(sp)
    addi t1, t1, 1
    PS3 oI14, .LP4_a3
    j .LP4_b3_w
.LP4_b3_we:
    ld t0, oN(sp)
    ld t2, oI11(sp)
    sub t2, t0, t2
    AR t2, t2
    CLT t2, t2, t2
    AR t0, t0
    mul t0, t0, t2
    JNZ t0, .LP4_b3_e2
    ld t0, oK(sp)
    li t2, 13
    FMOD t1, t2, t0
    PS3 oK, .LP4_a3
    j .LP4_b3_x2
.LP4_b3_e2:
    ld t0, oI11(sp)
    addi t0, t0, 1
    AR t0, t0
    ld t2, oB(sp)
    sub t0, t0, t2
    ld t2, oC(sp)
    add t1, t2, t0
    PS3 oD, .LP4_a3
    ld t0, oI11(sp)
    AR t2, t0
    slli t2, t2, 1
    li t3, 5
    sub t2, t3, t2
    addi t0, t0, 1
    AR t0, t0
    sub t1, t2, t0
    PS3 oK, .LP4_a3
    ld t0, oA(sp)
    sub t0, t0, t0
    addi t0, t0, 7
    ld t2, oB(sp)
    CLT t1, t2, t0
    PS3 oB, .LP4_a3
.LP4_b3_x2:
    FIN oR3, .LP4_a3
.LP4_end:
    j .L_x293
.L_e293:
    li t0, 3
    AR t0, t0
    ld t1, oD(sp)
    sub t0, t0, t1
    ld t1, oN(sp)
    sub t0, t0, t1
    ld t1, oI11(sp)
    CLE t0, t0, t1
    ld t1, oK(sp)
    CEQ t0, t0, t1
    JNZ t0, .L_e346
    ld t0, oI11(sp)
    ld t1, oB(sp)
    CLT t0, t0, t1
    ld t1, oC(sp)
    sub t0, t0, t1
    ld t1, oD(sp)
    addi t1, t1, 9
    add t0, t0, t1
    sd t0, oA(sp)
    ld t0, oA(sp)
    li t1, 7
    CGT t0, t0, t1
    ld t1, oK(sp)
    add t0, t1, t0
    ld t1, oI11(sp)
    ld t2, oN(sp)
    sub t1, t1, t2
    AW t0, t1
    j .L_x346
.L_e346:
    ld t0, oI11(sp)
    AR t0, t0
    addi t0, t0, 2
    li t1, 5
    CEQ t0, t0, t1
    ld t1, oB(sp)
    add t0, t1, t0
    sd t0, oD(sp)
    ld t0, oN(sp)
    ld t1, oI11(sp)
    sub t0, t0, t1
    AR t0, t0
    ld t1, oD(sp)
    add t0, t0, t1
    addi t0, t0, 2
    sd t0, oK(sp)
.L_x346:
    ld t0, oI11(sp)
    ld t1, oA(sp)
    add t0, t0, t1
    JNZ t0, .L_e353
    ld t0, oA(sp)
    ld t1, oC(sp)
    add t0, t0, t1
    ld t2, oK(sp)
    add t0, t2, t0
    ld t2, oD(sp)
    CNE t0, t2, t0
    add t0, t1, t0
    li t2, 1
    AR t2, t2
    add t0, t2, t0
    sd t0, oK(sp)
    j .L_x353
.L_e353:
    ld t0, oK(sp)
    ld t1, oC(sp)
    CLE t0, t0, t1
    ld t2, oB(sp)
    mul t0, t2, t0
    ld t2, oI11(sp)
    CNE t0, t2, t0
    ld t2, oN(sp)
    add t0, t0, t2
    AR t3, t2
    sub t0, t3, t0
    CGT t0, t1, t0
    sd t0, oK(sp)
    ld t0, oD(sp)
    li t4, 13
    FMOD t0, t0, t4
    sd t0, oD(sp)
    ld a0, oB(sp)
    ld a1, oD(sp)
    call h2
    ld t0, oI11(sp)
    AR t0, t0
    ld t1, oD(sp)
    sub t2, t0, t1
    sub t3, t1, t0
    ld t4, oN(sp)
    addi t4, t4, 1
    sub t4, t4, t3
    li t3, 9
    CEQ t4, t3, t4
    add t4, t4, a0
    ld t3, oK(sp)
    add t4, t4, t3
    CGT t0, t2, t4
    sd t0, oK(sp)
.L_x353:
    ld t0, oK(sp)
    li t4, 7
    FMOD t0, t0, t4
    sd t0, oK(sp)
.L_x293:
    # if ((i11 + 1 - a) + (A[n-i11] - a*(a-1)))
    ld t0, oI11(sp)
    addi t0, t0, 1
    ld t1, oA(sp)
    sub t0, t0, t1
    addi t2, t1, -1
    mul t2, t1, t2
    ld t3, oN(sp)
    ld t4, oI11(sp)
    sub t3, t3, t4
    AR t3, t3
    sub t3, t3, t2
    add t0, t0, t3
    JNZ t0, .L_e362
    # ---- par P5 (normal) ----
    lla t0, .LP5_b1
    sd t0, oR1(sp)
    lla t0, .LP5_b2
    sd t0, oR2(sp)
    lla t0, .LP5_b3
    sd t0, oR3(sp)
.LP5_loop:
    TRY oR1, 1, .LP5_a1
.LP5_a1:
    TRY oR2, 2, .LP5_a2
.LP5_a2:
    TRY oR3, 3, .LP5_a3
.LP5_a3:
    DONE .LP5_loop
    j .LP5_end

.LP5_b1:
    ld t0, oC(sp)
    li t2, 4
    CGT t1, t2, t0
    PS1 oK, .LP5_a1
    li t1, 1
    PS1 oI15, .LP5_a1
.LP5_b1_w:
    ld t0, oN(sp)
    ld t1, oI15(sp)
    sub t0, t0, t1
    JZ t0, .LP5_b1_we
    ld t0, oD(sp)
    ld t2, oI15(sp)
    sub t1, t0, t2
    PS1 oA, .LP5_a1
    ld t0, oK(sp)
    mul t0, t0, t0
    ld t2, oI11(sp)
    add t1, t2, t0
    li t2, 3
    PW1 .LP5_a1
    ld t1, oI15(sp)
    addi t1, t1, 1
    PS1 oI15, .LP5_a1
    j .LP5_b1_w
.LP5_b1_we:
    ld t0, oN(sp)
    ld t2, oA(sp)
    CLT t0, t0, t2
    JNZ t0, .LP5_b1_e1
    ld t0, oI11(sp)
    ld t2, oN(sp)
    sub t0, t0, t2
    AR t0, t0
    ld t2, oA(sp)
    sub t0, t2, t0
    ld t2, oB(sp)
    sub t1, t2, t0
    ld t2, oI11(sp)
    PW1 .LP5_a1
    j .LP5_b1_x1
.LP5_b1_e1:
    ld t0, oI11(sp)
    ld t2, oB(sp)
    CGT t0, t0, t2
    ld t2, oA(sp)
    add t1, t2, t0
    ld t2, oI11(sp)
    PW1 .LP5_a1
    ld t0, oN(sp)
    ld t2, oI11(sp)
    sub t0, t0, t2
    AR t0, t0
    ld t3, oK(sp)
    add t0, t3, t0
    li t3, 2
    CGT t0, t0, t3
    li t3, 3
    AR t3, t3
    sub t0, t0, t3
    ld t3, oD(sp)
    ld t4, oA(sp)
    sub t3, t3, t4
    sub t3, t3, t2
    add t1, t3, t0
    PS1 oD, .LP5_a1
.LP5_b1_x1:
    ld t0, oC(sp)
    li t2, 4
    CLT t1, t2, t0
    ld t2, oI11(sp)
    PW1 .LP5_a1
    FIN oR1, .LP5_a1

.LP5_b2:
    ld t0, oD(sp)
    li t2, 4
    CLT t0, t2, t0
    ld t2, oB(sp)
    sub t0, t0, t2
    li t2, 17
    FMOD t1, t2, t0
    PS2 oA, .LP5_a2
    li t1, 1
    PS2 oI16, .LP5_a2
.LP5_b2_w:
    ld t0, oN(sp)
    ld t1, oI16(sp)
    sub t0, t0, t1
    JZ t0, .LP5_b2_we
    ld t0, oA(sp)
    li t4, 17
    FMOD t1, t0, t4
    PS2 oA, .LP5_a2
    ld t1, oI16(sp)
    addi t1, t1, 1
    PS2 oI16, .LP5_a2
    j .LP5_b2_w
.LP5_b2_we:
    ld t0, oI11(sp)
    addi t2, t0, 1
    AR t2, t2
    ld t3, oK(sp)
    add t2, t3, t2
    li t4, 3
    CEQ t2, t2, t4
    add t2, t2, t0
    add t1, t3, t2
    PS2 oD, .LP5_a2
    ld t0, oN(sp)
    AR t0, t0
    ld t2, oD(sp)
    li t3, 2
    sub t2, t3, t2
    addi t2, t2, -8
    sub t0, t0, t2
    JNZ t0, .LP5_b2_e1
    ld t0, oA(sp)
    li t2, 3
    CNE t0, t2, t0
    ld t2, oI11(sp)
    add t0, t2, t0
    ld t2, oC(sp)
    CLT t0, t2, t0
    add t1, t2, t0
    PS2 oA, .LP5_a2
    j .LP5_b2_x1
.LP5_b2_e1:
    ld t0, oN(sp)
    ld t2, oI11(sp)
    sub t3, t0, t2
    AR t3, t3
    sub t4, t2, t0
    AR t4, t4
    sub t3, t3, t4
    addi t3, t3, 5
    ld t2, oB(sp)
    sub t1, t2, t3
    PS2 oB, .LP5_a2
.LP5_b2_x1:
    FIN oR2, .LP5_a2

.LP5_b3:
    li t1, 1
    PS3 oI17, .LP5_a3
.LP5_b3_w:
    ld t0, oN(sp)
    ld t1, oI17(sp)
    sub t0, t0, t1
    JZ t0, .LP5_b3_we
    ld t0, oD(sp)
    addi t0, t0, 8
    ld t2, oI11(sp)
    mul t1, t2, t0
    ld t2, oN(sp)
    ld t3, oI17(sp)
    sub t2, t2, t3
    PW3 .LP5_a3
    ld t1, oI17(sp)
    addi t1, t1, 1
    PS3 oI17, .LP5_a3
    j .LP5_b3_w
.LP5_b3_we:
    ld t2, oN(sp)
    ld t3, oI11(sp)
    sub t2, t2, t3
    AR t0, t2
    addi t0, t0, 4
    ld t3, oA(sp)
    CNE t1, t3, t0
    PW3 .LP5_a3
    ld t0, oB(sp)
    ld t2, oC(sp)
    mul t3, t0, t2
    ld t4, oA(sp)
    sub t3, t4, t3
    sub t3, t0, t3
    ld t4, oK(sp)
    CGT t3, t3, t4
    sub t1, t2, t3
    PS3 oB, .LP5_a3
    FIN oR3, .LP5_a3
.LP5_end:
    # if (a - n)
    ld t0, oA(sp)
    ld t1, oN(sp)
    sub t0, t0, t1
    JNZ t0, .L_e400
    ld a0, oI11(sp)
    ld a1, oK(sp)
    call h2
    mv s1, a0
    ld a0, oN(sp)
    ld a1, oN(sp)
    call h2
    ld t0, oA(sp)
    CNE t0, a0, t0
    sub t0, s1, t0
    sd t0, oK(sp)
    ld t0, oI11(sp)
    AR t1, t0
    ld t2, oN(sp)
    mul t1, t1, t2
    li t2, 6
    CGT t1, t2, t1
    ld t2, oA(sp)
    CGT t1, t1, t2
    sub t1, t1, t0
    sd t1, oB(sp)
    j .L_x362
.L_e400:
    ld t0, oK(sp)
    li t1, 9
    CLT t0, t0, t1
    sd t0, oB(sp)
    ld t0, oN(sp)
    AR t1, t0
    add t1, t1, t0
    ld t2, oC(sp)
    add t1, t1, t2
    addi t1, t1, 1
    li t2, 3
    AR t2, t2
    sub t1, t2, t1
    sub t1, t1, t0
    ld t2, oI11(sp)
    AW t1, t2
    j .L_x362
.L_e362:
    ld t0, oD(sp)
    li t1, 23
    FMOD t0, t1, t0
    sd t0, oD(sp)
    ld t0, oA(sp)
    addi t0, t0, 4
    li t1, 3
    sub t0, t1, t0
    sd t0, oA(sp)
.L_x362:
    # ---- par P6 (normal) ----
    lla t0, .LP6_b1
    sd t0, oR1(sp)
    lla t0, .LP6_b2
    sd t0, oR2(sp)
    sd zero, oR3(sp)
.LP6_loop:
    TRY oR1, 1, .LP6_a1
.LP6_a1:
    TRY oR2, 2, .LP6_a2
.LP6_a2:
    DONE .LP6_loop
    j .LP6_end

.LP6_b1:
    li t1, 1
    PS1 oI18, .LP6_a1
.LP6_b1_w:
    ld t0, oN(sp)
    ld t1, oI18(sp)
    sub t0, t0, t1
    JZ t0, .LP6_b1_we
    ld t0, oD(sp)
    li t2, 32
    CEQ t0, t0, t2
    ld t2, oI18(sp)
    AR t2, t2
    CGT t0, t0, t2
    JNZ t0, .LP6_b1_e1
    ld t0, oN(sp)
    ld t2, oI18(sp)
    sub t0, t0, t2
    AR t0, t0
    li t3, 6
    sub t0, t3, t0
    ld t3, oD(sp)
    add t1, t3, t0
    PW1 .LP6_a1
    j .LP6_b1_x1
.LP6_b1_e1:
    ld t0, oN(sp)
    li t2, 9
    CEQ t2, t0, t2
    ld t3, oB(sp)
    ld t4, oD(sp)
    sub t3, t3, t4
    add t2, t2, t3
    li t3, 9
    sub t2, t3, t2
    ld t3, oK(sp)
    sub t3, t3, t0
    mul t1, t3, t2
    ld t2, oI18(sp)
    PW1 .LP6_a1
    ld t0, oD(sp)
    ld t2, oI11(sp)
    sub t0, t0, t2
    ld t2, oI18(sp)
    sub t0, t0, t2
    li t4, 17
    FMOD t1, t0, t4
    PS1 oA, .LP6_a1
.LP6_b1_x1:
    ld a0, oB(sp)
    ld a1, oB(sp)
    call h2
    ld t0, oN(sp)
    AR t0, t0
    ld t2, oC(sp)
    add t0, t0, t2
    add t1, a0, t0
    PS1 oA, .LP6_a1
    ld t1, oI18(sp)
    addi t1, t1, 1
    PS1 oI18, .LP6_a1
    j .LP6_b1_w
.LP6_b1_we:
    ld t0, oI11(sp)
    AR t0, t0
    li t2, 6
    mul t0, t2, t0
    ld t2, oB(sp)
    add t1, t0, t2
    PS1 oC, .LP6_a1
    ld t0, oK(sp)
    ld t2, oB(sp)
    CNE t2, t0, t2
    sub t2, t2, t0
    li t4, 11
    FMOD t1, t2, t4
    PS1 oC, .LP6_a1
    FIN oR1, .LP6_a1

.LP6_b2:
    ld t0, oN(sp)
    ld t2, oB(sp)
    sub t0, t0, t2
    ld t2, oD(sp)
    sub t1, t2, t0
    PS2 oA, .LP6_a2
    li t1, 1
    PS2 oI19, .LP6_a2
.LP6_b2_w:
    ld t0, oI19(sp)
    ld t2, oN(sp)
    sub t0, t0, t2
    JZ t0, .LP6_b2_we
    ld a0, oA(sp)
    ld a1, oC(sp)
    call h2
    ld t0, oN(sp)
    mul t0, a0, t0
    addi t0, t0, 9
    JNZ t0, .LP6_b2_e1
    ld t0, oI11(sp)
    li t2, 2
    CLE t2, t0, t2
    ld t3, oA(sp)
    addi t3, t3, -9
    ld t4, oD(sp)
    add t3, t3, t4
    mul t2, t2, t3
    add t1, t2, t0
    ld t2, oI19(sp)
    PW2 .LP6_a2
    j .LP6_b2_x1
.LP6_b2_e1:
    ld t0, oC(sp)
    addi t0, t0, 1
    li t2, 5
    mul t0, t2, t0
    addi t1, t0, 8
    PS2 oC, .LP6_a2
    li t0, 4
    AR t0, t0
    li t2, 7
    mul t1, t0, t2
    PS2 oC, .LP6_a2
.LP6_b2_x1:
    ld t0, oN(sp)
    ld t2, oI19(sp)
    sub t2, t0, t2
    AR t2, t2
    li t3, 5
    CGT t3, t0, t3
    sub t0, t2, t3
    JNZ t0, .LP6_b2_e2
    ld t0, oA(sp)
    li t4, 23
    FMOD t1, t0, t4
    PS2 oA, .LP6_a2
    ld t0, oD(sp)
    li t4, 17
    FMOD t1, t0, t4
    PS2 oD, .LP6_a2
    j .LP6_b2_x2
.LP6_b2_e2:
    ld t0, oN(sp)
    ld t2, oI19(sp)
    sub t0, t0, t2
    AR t0, t0
    li t2, 4
    AR t2, t2
    ld t3, oD(sp)
    add t2, t2, t3
    sub t1, t0, t2
    PS2 oB, .LP6_a2
.LP6_b2_x2:
    ld t1, oI19(sp)
    addi t1, t1, 1
    PS2 oI19, .LP6_a2
    j .LP6_b2_w
.LP6_b2_we:
    ld t0, oI11(sp)
    li t2, 9
    mul t0, t2, t0
    JNZ t0, .LP6_b2_e3
    ld t0, oD(sp)
    ld t2, oN(sp)
    sub t0, t0, t2
    ld t2, oI11(sp)
    CLT t1, t2, t0
    PW2 .LP6_a2
    ld t0, oN(sp)
    li t2, 7
    sub t0, t2, t0
    ld t2, oC(sp)
    add t1, t2, t0
    PS2 oK, .LP6_a2
    j .LP6_b2_x3
.LP6_b2_e3:
    ld t0, oI11(sp)
    add t0, t0, t0
    li t2, 6
    CEQ t0, t2, t0
    li t2, 4
    AR t2, t2
    sub t2, t2, t0
    addi t1, t2, 8
    PS2 oD, .LP6_a2
.LP6_b2_x3:
    FIN oR2, .LP6_a2
.LP6_end:
    ld t0, oI11(sp)
    addi t0, t0, 1
    sd t0, oI11(sp)
    j .L_w292
.L_w292e:
    j .L_tail
.L_e290:
    li t0, 1
    sd t0, oI20(sp)
.L_w454:
    ld t0, oN(sp)
    ld t1, oI20(sp)
    sub t0, t0, t1
    JZ t0, .L_w454e
    ld t0, oC(sp)
    addi t0, t0, -7
    ld t1, oA(sp)
    sub t0, t0, t1
    li t1, 11
    FMOD t0, t1, t0
    sd t0, oB(sp)
    ld t0, oN(sp)
    ld t1, oI20(sp)
    sub t2, t0, t1
    AR t2, t2
    AR t3, t1
    sub t4, t0, t2
    sub t3, t3, t4
    sub t2, t2, t3
    li t4, 13
    FMOD t2, t2, t4
    sd t2, oC(sp)
    ld t0, oD(sp)
    li t1, 8
    sub t0, t1, t0
    JNZ t0, .L_e457
    ld t0, oI20(sp)
    ld t1, oA(sp)
    CNE t1, t0, t1
    AW t1, t0
    j .L_x457
.L_e457:
    ld t0, oI20(sp)
    AR t1, t0
    ld t2, oD(sp)
    li t3, 3
    mul t2, t2, t3
    sub t2, t2, t1
    ld t3, oN(sp)
    sub t3, t3, t0
    AW t2, t3
    li t0, 3
    AR t0, t0
    ld t1, oK(sp)
    add t0, t1, t0
    addi t0, t0, 3
    ld t1, oI20(sp)
    addi t2, t1, 1
    AR t2, t2
    add t0, t0, t2
    li t2, 4
    AR t2, t2
    add t2, t2, t1
    slli t2, t2, 1
    ld t3, oA(sp)
    add t2, t3, t2
    ld t3, oN(sp)
    sub t3, t3, t1
    AR t3, t3
    sub t3, t3, t2
    add t0, t0, t3
    JNZ t0, .L_e461
    ld t0, oK(sp)
    ld t1, oA(sp)
    add t2, t1, t0
    mul t2, t2, t0
    ld t3, oN(sp)
    AR t3, t3
    add t2, t2, t3
    addi t2, t2, -7
    li t3, 2
    AR t3, t3
    sub t2, t3, t2
    ld t3, oI20(sp)
    CNE t4, t3, t1
    add t2, t4, t2
    AW t2, t3
    j .L_x461
.L_e461:
    ld t0, oC(sp)
    li t4, 17
    FMOD t0, t0, t4
    sd t0, oC(sp)
.L_x461:
    ld t0, oK(sp)
    ld t1, oC(sp)
    add t0, t0, t1
    ld t1, oI20(sp)
    addi t1, t1, 1
    AR t1, t1
    mul t0, t0, t1
    li t4, 17
    FMOD t0, t0, t4
    sd t0, oB(sp)
.L_x457:
    ld t0, oI20(sp)
    addi t0, t0, 1
    sd t0, oI20(sp)
    j .L_w454
.L_w454e:
    j .L_tail

.L_else116:
    li t0, 3
    AR t0, t0
    li t1, 6
    CLT t0, t1, t0
    li t1, 3
    sub t0, t1, t0
    li t1, 3
    CLE t0, t0, t1
    sd t0, oD(sp)
    li t0, 1
    sd t0, oI21(sp)
.L_w474:
    ld t0, oN(sp)
    ld t1, oI21(sp)
    sub t0, t0, t1
    JZ t0, .L_w474e
    # ---- par P7 (reversed) ----
    lla t0, .LP7_b1
    sd t0, oR1(sp)
    lla t0, .LP7_b2
    sd t0, oR2(sp)
    lla t0, .LP7_b3
    sd t0, oR3(sp)
.LP7_loop:
    TRY oR3, 3, .LP7_a3
.LP7_a3:
    TRY oR2, 2, .LP7_a2
.LP7_a2:
    TRY oR1, 1, .LP7_a1
.LP7_a1:
    DONE .LP7_loop
    j .LP7_end

.LP7_b1:
    li t1, 1
    PS1 oI22, .LP7_a1
.LP7_b1_w:
    ld t0, oN(sp)
    ld t1, oI22(sp)
    sub t0, t0, t1
    JZ t0, .LP7_b1_we
    ld t0, oN(sp)
    AR t0, t0
    ld t2, oA(sp)
    mul t0, t0, t2
    ld t2, oI22(sp)
    addi t2, t2, -6
    add t1, t2, t0
    PS1 oD, .LP7_a1
    ld a0, oI21(sp)
    ld a1, oB(sp)
    call h2
    ld t0, oA(sp)
    sub t0, t0, a0
    ld t2, oI22(sp)
    AR t3, t2
    CEQ t3, t3, t2
    ld t2, oB(sp)
    sub t3, t2, t3
    sub t3, t3, t0
    ld t2, oN(sp)
    sub t1, t2, t3
    li t2, 3
    PW1 .LP7_a1
    ld t1, oI22(sp)
    addi t1, t1, 1
    PS1 oI22, .LP7_a1
    j .LP7_b1_w
.LP7_b1_we:
    ld t0, oA(sp)
    li t4, 17
    FMOD t1, t0, t4
    PS1 oA, .LP7_a1
    FIN oR1, .LP7_a1

.LP7_b2:
    ld t1, oN(sp)
    addi t1, t1, -2
    PS2 oB, .LP7_a2
    li t1, 1
    PS2 oI23, .LP7_a2
.LP7_b2_w:
    ld t0, oN(sp)
    ld t1, oI23(sp)
    sub t0, t0, t1
    JZ t0, .LP7_b2_we
    ld t0, oN(sp)
    ld t2, oK(sp)
    sub t0, t0, t2
    li t4, 7
    FMOD t1, t0, t4
    PS2 oC, .LP7_a2
    ld t1, oI23(sp)
    addi t1, t1, 1
    PS2 oI23, .LP7_a2
    j .LP7_b2_w
.LP7_b2_we:
    ld t0, oB(sp)
    ld t2, oD(sp)
    add t2, t0, t2
    addi t2, t2, 3
    li t3, 6
    sub t2, t3, t2
    sub t1, t2, t0
    PS2 oC, .LP7_a2
    ld t0, oB(sp)
    li t2, 2
    sub t0, t2, t0
    li t2, 3
    mul t1, t2, t0
    PS2 oK, .LP7_a2
    FIN oR2, .LP7_a2

.LP7_b3:
    li t1, 1
    PS3 oI24, .LP7_a3
.LP7_b3_w:
    ld t0, oN(sp)
    ld t1, oI24(sp)
    sub t0, t0, t1
    JZ t0, .LP7_b3_we
    ld a0, oN(sp)
    ld a1, oC(sp)
    call h2
    addi t0, a0, 8
    JNZ t0, .LP7_b3_e1
    ld t0, oN(sp)
    AR t0, t0
    addi t0, t0, 9
    li t2, 5
    sub t1, t2, t0
    ld t2, oI24(sp)
    PW3 .LP7_a3
    j .LP7_b3_x1
.LP7_b3_e1:
    ld t0, oI24(sp)
    addi t0, t0, 1
    AR t0, t0
    ld t2, oC(sp)
    ld t3, oA(sp)
    sub t2, t2, t3
    sub t1, t0, t2
    PS3 oC, .LP7_a3
    ld t0, oA(sp)
    li t4, 7
    FMOD t1, t0, t4
    PS3 oA, .LP7_a3
.LP7_b3_x1:
    ld t0, oD(sp)
    addi t0, t0, -9
    ld t2, oI21(sp)
    add t0, t0, t2
    ld t2, oI24(sp)
    ld t3, oN(sp)
    add t2, t2, t3
    sub t0, t0, t2
    li t4, 17
    FMOD t1, t0, t4
    PS3 oB, .LP7_a3
    ld t1, oI24(sp)
    addi t1, t1, 1
    PS3 oI24, .LP7_a3
    j .LP7_b3_w
.LP7_b3_we:
    li t0, 2
    AR t0, t0
    ld t2, oD(sp)
    CEQ t2, t0, t2
    addi t2, t2, 9
    ld t3, oA(sp)
    mul t2, t3, t2
    CGT t2, t2, t0
    ld t4, oI21(sp)
    AR t0, t4
    ld t3, oC(sp)
    sub t0, t0, t3
    ld t3, oA(sp)
    add t0, t0, t3
    add t2, t2, t0
    li t0, 4
    AR t0, t0
    add t2, t0, t2
    add t1, t4, t2
    PS3 oD, .LP7_a3
    ld t4, oI21(sp)
    AR t0, t4
    addi t0, t0, 6
    ld t2, oD(sp)
    sub t0, t0, t2
    addi t2, t4, 2
    add t1, t0, t2
    PS3 oC, .LP7_a3
    FIN oR3, .LP7_a3
.LP7_end:
    ld t0, oB(sp)
    ld t1, oC(sp)
    add t0, t0, t1
    addi t0, t0, 6
    ld t1, oN(sp)
    ld t2, oI21(sp)
    sub t1, t1, t2
    AW t0, t1
    ld t0, oI21(sp)
    addi t0, t0, 1
    sd t0, oI21(sp)
    j .L_w474
.L_w474e:
    ld t0, oK(sp)
    ld t1, oA(sp)
    add t0, t0, t1
    sd t0, oB(sp)

.L_tail:
    sd zero, oS(sp)
    li t0, 1
    sd t0, oQ(sp)
.L_w514:
    ld t0, oN(sp)
    addi t0, t0, 1
    ld t1, oQ(sp)
    sub t0, t0, t1
    JZ t0, .L_w514e
    ld t1, oQ(sp)
    AR t1, t1
    ld t0, oS(sp)
    li t2, 3
    mul t0, t0, t2
    add t0, t0, t1
    sd t0, oS(sp)
    ld t0, oQ(sp)
    addi t0, t0, 1
    sd t0, oQ(sp)
    j .L_w514
.L_w514e:
    ld t0, oB(sp)
    ld t1, oC(sp)
    mul t2, t1, t0
    addi t2, t2, 6
    sub t2, t0, t2
    add t2, t2, t0
    li t3, 4
    CNE t3, t1, t3
    sub t3, t0, t3
    li t4, 5
    sub t3, t4, t3
    sub t2, t2, t3
    ld t3, oA(sp)
    li t4, 2
    sub t3, t4, t3
    sub t3, t3, t2
    ld t0, oS(sp)
    add a0, t0, t3
    ld ra, 392(sp)
    ld s1, 384(sp)
    ld s2, 376(sp)
    ld s3, 368(sp)
    ld s4, 360(sp)
    addi sp, sp, 400
    ret
