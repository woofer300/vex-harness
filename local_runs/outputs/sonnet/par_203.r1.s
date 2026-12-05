    .text
    .globl solve

.macro PRO fs
    addi sp, sp, -\fs
    sd ra, 0(sp)
    sd s2, 8(sp)
    sd s3, 16(sp)
    sd s4, 24(sp)
    sd s5, 32(sp)
    sd s6, 40(sp)
    sd s7, 48(sp)
    sd s8, 56(sp)
    sd s9, 64(sp)
    sd s10, 72(sp)
    sd s11, 80(sp)
    sd s0, 88(sp)
.endm

.macro EPI fs
    ld ra, 0(sp)
    ld s2, 8(sp)
    ld s3, 16(sp)
    ld s4, 24(sp)
    ld s5, 32(sp)
    ld s6, 40(sp)
    ld s7, 48(sp)
    ld s8, 56(sp)
    ld s9, 64(sp)
    ld s10, 72(sp)
    ld s11, 80(sp)
    ld s0, 88(sp)
    addi sp, sp, \fs
    ret
.endm

.macro AR r
    slli \r, \r, 3
    add \r, \r, s0
    ld \r, -8(\r)
.endm

.macro AW i, v
    slli \i, \i, 3
    add \i, \i, s0
    sd \v, 0(\i)
.endm

.macro EQ rd, ra, rb
    sub \rd, \ra, \rb
    snez \rd, \rd
.endm

.macro NE rd, ra, rb
    sub \rd, \ra, \rb
    seqz \rd, \rd
.endm

.macro LT rd, ra, rb
    slt \rd, \ra, \rb
    xori \rd, \rd, 1
.endm

.macro LE rd, ra, rb
    slt \rd, \rb, \ra
.endm

.macro GT rd, ra, rb
    slt \rd, \rb, \ra
    xori \rd, \rd, 1
.endm

.macro FLRDIV rd, ra, rb
    div t0, \ra, \rb
    rem t1, \ra, \rb
    xor t2, t1, \rb
    srli t2, t2, 63
    snez t1, t1
    and t1, t1, t2
    sub \rd, t0, t1
.endm

.macro FLRMOD rd, ra, rb
    rem t0, \ra, \rb
    xor t1, t0, \rb
    srli t1, t1, 63
    snez t2, t0
    and t1, t1, t2
    neg t1, t1
    and t1, t1, \rb
    add \rd, t0, t1
.endm

.macro WV tv, var
    ld t0, \tv(sp)
    sd t0, \var(sp)
.endm

.macro WA tv, ti
    ld t0, \tv(sp)
    ld t1, \ti(sp)
    slli t1, t1, 3
    add t1, t1, s0
    sd t0, 0(t1)
.endm

.macro Y1 nxt
    la t0, \nxt
    sd t0, 240(sp)
    j .Ldone1
.endm

.macro Y2 nxt
    la t0, \nxt
    sd t0, 264(sp)
    j .Ldone2
.endm

.macro Y3 nxt
    la t0, \nxt
    sd t0, 288(sp)
    j .Ldone3
.endm

h1:
    PRO 128
    sd a0, 96(sp)
    sd a1, 104(sp)
    ld s2, 96(sp)
    ld s3, 96(sp)
    ld s4, 96(sp)
    ld s5, 104(sp)
    ld s6, 104(sp)
    add s5, s5, s6
    sub s4, s4, s5
    ld s5, 104(sp)
    ld s6, 104(sp)
    ld s7, 96(sp)
    add s6, s6, s7
    sub s5, s5, s6
    add s4, s4, s5
    ld s5, 96(sp)
    sub s4, s4, s5
    NE s3, s3, s4
    add s2, s2, s3
    sd s2, 112(sp)
    li s2, 2
    ld s3, 112(sp)
    sub s2, s2, s3
    bnez s2, .Lh1else
    ld s2, 104(sp)
    li s3, 2
    li s4, 2
    sub s3, s3, s4
    ld s4, 96(sp)
    add s3, s3, s4
    ld s4, 104(sp)
    li s5, 8
    ld s6, 104(sp)
    addi s6, s6, -7
    add s5, s5, s6
    sub s4, s4, s5
    ld s5, 96(sp)
    sub s4, s4, s5
    sub s3, s3, s4
    add s2, s2, s3
    sd s2, 112(sp)
    j .Lh1end
.Lh1else:
    li s2, 5
    li s3, 5
    ld s4, 112(sp)
    ld s5, 104(sp)
    sub s4, s4, s5
    EQ s3, s3, s4
    li s4, 4
    mul s3, s3, s4
    ld s4, 96(sp)
    mul s3, s3, s4
    add s2, s2, s3
    sd s2, 112(sp)
.Lh1end:
    ld s2, 112(sp)
    ld s3, 112(sp)
    ld s4, 96(sp)
    ld s5, 112(sp)
    mul s4, s4, s5
    sub s3, s3, s4
    sub s2, s2, s3
    mv a0, s2
    EPI 128

h2:
    add a0, a0, a1
    ret

solve:
    PRO 336
    mv s0, a0
    sd a1, 96(sp)
    sd a2, 104(sp)
    # a = arr[n] - k
    ld s2, 96(sp)
    AR s2
    ld s3, 104(sp)
    sub s2, s2, s3
    sd s2, 112(sp)
    # b = k - 8
    ld s2, 104(sp)
    addi s2, s2, -8
    sd s2, 120(sp)
    # c = arr[2] / ((arr[1] + 5) * 2)
    li s2, 2
    AR s2
    li s3, 1
    AR s3
    addi s3, s3, 5
    slli s3, s3, 1
    FLRDIV s2, s2, s3
    sd s2, 128(sp)
    # d = arr[n] + k
    ld s2, 96(sp)
    AR s2
    ld s3, 104(sp)
    add s2, s2, s3
    sd s2, 136(sp)
    # d = ((k - c) > 4) % 17
    ld s2, 104(sp)
    ld s3, 128(sp)
    sub s2, s2, s3
    li s3, 4
    GT s2, s2, s3
    li s3, 17
    FLRMOD s2, s2, s3
    sd s2, 136(sp)
    # if ((n > k) - b + 6)
    ld s2, 104(sp)
    ld s3, 96(sp)
    GT s2, s2, s3
    ld s3, 120(sp)
    addi s3, s3, 6
    sub s2, s2, s3
    beqz s2, 1f
    j .Lelse116
1:
    li s2, 1
    sd s2, 144(sp)
.Lw1:
    ld s2, 96(sp)
    ld s3, 144(sp)
    sub s2, s2, s3
    bnez s2, 2f
    j .Lw1end
2:
    # b = 7 * ((k > c) - ((arr[i1] + k) / 9))
    li s2, 7
    ld s3, 104(sp)
    ld s4, 128(sp)
    GT s3, s3, s4
    ld s4, 144(sp)
    AR s4
    ld s5, 104(sp)
    add s4, s4, s5
    li s5, 9
    FLRDIV s4, s4, s5
    sub s3, s3, s4
    mul s2, s2, s3
    sd s2, 120(sp)
    # if (n + (b <= h2(d,a)))
    ld s2, 96(sp)
    ld s3, 120(sp)
    ld s4, 136(sp)
    ld s5, 112(sp)
    add s4, s4, s5
    LE s3, s3, s4
    add s2, s2, s3
    bnez s2, .Lelse120
    # if (c != i1 + h2(k,1))
    ld s2, 128(sp)
    ld s3, 144(sp)
    ld s4, 104(sp)
    addi s4, s4, 1
    add s3, s3, s4
    NE s2, s2, s3
    bnez s2, .Lelse121
    ld s2, 96(sp)
    ld s3, 144(sp)
    sub s2, s2, s3
    ld s3, 120(sp)
    li s4, 1
    GT s3, s3, s4
    ld s4, 136(sp)
    ld s5, 128(sp)
    LT s4, s4, s5
    FLRMOD s3, s3, s4
    AW s2, s3
    j .Lend121
.Lelse121:
    ld s2, 96(sp)
    ld s3, 144(sp)
    sub s2, s2, s3
    li s3, 1
    ld s4, 136(sp)
    ld s5, 96(sp)
    AR s5
    ld s6, 120(sp)
    LT s5, s5, s6
    ld s6, 112(sp)
    sub s5, s5, s6
    FLRDIV s5, s5, s6
    add s4, s4, s5
    add s3, s3, s4
    AW s2, s3
.Lend121:
    j .Lend120
.Lelse120:
    la t0, .LP1B1_start
    sd t0, 240(sp)
    la t0, .LP1B2_start
    sd t0, 264(sp)
    la t0, .LP1B3_start
    sd t0, 288(sp)
    la t0, .LP1exit
    sd t0, 320(sp)
    j .Lsched

# ---------------- par #1 branch 1 ----------------
.LP1B1_start:
    ld s2, 144(sp)
    sd s2, 256(sp)
    li s2, 2
    ld s3, 136(sp)
    ld s4, 104(sp)
    ld s5, 96(sp)
    sub s4, s4, s5
    add s3, s3, s4
    sub s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP1B1_S1W
.LP1B1_S1W:
    WA 248, 256
    Y1 .LP1B1_S2
.LP1B1_S2:
    li s2, 1
    sd s2, 248(sp)
    Y1 .LP1B1_S2W
.LP1B1_S2W:
    WV 248, 152
    Y1 .LP1B1_W1
.LP1B1_W1:
    ld s2, 96(sp)
    ld s3, 152(sp)
    sub s2, s2, s3
    beqz s2, .LP1B1_W1end
.LP1B1_S3:
    li s2, 3
    sd s2, 256(sp)
    ld a0, 96(sp)
    ld a1, 136(sp)
    call h1
    mv s2, a0
    li s3, 8
    ld s4, 96(sp)
    AR s4
    ld s5, 96(sp)
    ld s6, 136(sp)
    sub s5, s5, s6
    mul s4, s4, s5
    sub s3, s3, s4
    ld s4, 120(sp)
    add s3, s3, s4
    sub s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP1B1_S3W
.LP1B1_S3W:
    WA 248, 256
    Y1 .LP1B1_I1
.LP1B1_I1:
    li s2, 2
    AR s2
    ld s3, 144(sp)
    ld s4, 152(sp)
    sub s3, s3, s4
    NE s2, s2, s3
    bnez s2, .LP1B1_I1else
.LP1B1_S4:
    ld s2, 136(sp)
    ld s3, 96(sp)
    add s2, s2, s3
    ld s3, 120(sp)
    ld s4, 96(sp)
    AR s4
    li s5, 5
    mul s4, s4, s5
    mul s3, s3, s4
    li s4, 4
    FLRDIV s3, s3, s4
    mul s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP1B1_S4W
.LP1B1_S4W:
    WV 248, 128
    Y1 .LP1B1_S5
.LP1B1_S5:
    sd zero, 256(sp)
    li s2, 6
    ld s3, 128(sp)
    ld s4, 96(sp)
    AR s4
    sub s3, s3, s4
    ld s4, 128(sp)
    li s5, 3
    FLRMOD s4, s4, s5
    sub s3, s3, s4
    LT s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP1B1_S5W
.LP1B1_S5W:
    WA 248, 256
    Y1 .LP1B1_I1end
.LP1B1_I1else:
.LP1B1_S6:
    ld s2, 144(sp)
    ld s3, 144(sp)
    ld s4, 144(sp)
    li s5, 1
    AR s5
    ld s6, 136(sp)
    LE s5, s5, s6
    ld s6, 120(sp)
    GT s5, s5, s6
    mul s4, s4, s5
    ld s5, 144(sp)
    add s4, s4, s5
    add s3, s3, s4
    add s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP1B1_S6W
.LP1B1_S6W:
    WV 248, 136
    Y1 .LP1B1_S7
.LP1B1_S7:
    ld s2, 136(sp)
    ld s3, 144(sp)
    sub s2, s2, s3
    li s3, 23
    FLRMOD s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP1B1_S7W
.LP1B1_S7W:
    WV 248, 104
    Y1 .LP1B1_S8
.LP1B1_S8:
    ld s2, 128(sp)
    ld s3, 152(sp)
    add s2, s2, s3
    addi s2, s2, -7
    li s3, 11
    FLRMOD s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP1B1_S8W
.LP1B1_S8W:
    WV 248, 128
    Y1 .LP1B1_I1end
.LP1B1_I1end:
    ld s2, 152(sp)
    addi s2, s2, 1
    sd s2, 248(sp)
    Y1 .LP1B1_S9W
.LP1B1_S9W:
    WV 248, 152
    Y1 .LP1B1_W1
.LP1B1_W1end:
    ld s2, 112(sp)
    li s3, 6
    ld s4, 112(sp)
    sub s3, s3, s4
    sub s2, s2, s3
    ld s3, 120(sp)
    FLRMOD s2, s2, s3
    bnez s2, .LP1B1_I2else
.LP1B1_S10:
    li s2, 3
    sd s2, 256(sp)
    ld s2, 144(sp)
    li s3, 3
    li s4, 5
    ld s5, 128(sp)
    add s4, s4, s5
    ld s5, 144(sp)
    AR s5
    ld s6, 96(sp)
    add s5, s5, s6
    LE s4, s4, s5
    sub s3, s3, s4
    mul s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP1B1_S10W
.LP1B1_S10W:
    WA 248, 256
    Y1 .LP1B1_S11
.LP1B1_S11:
    ld s2, 144(sp)
    AR s2
    ld s3, 144(sp)
    AR s3
    ld s4, 96(sp)
    AR s4
    sub s3, s3, s4
    ld s4, 144(sp)
    AR s4
    ld s5, 96(sp)
    ld s6, 144(sp)
    sub s5, s5, s6
    AR s5
    add s4, s4, s5
    ld s5, 120(sp)
    sub s4, s4, s5
    add s3, s3, s4
    add s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP1B1_S11W
.LP1B1_S11W:
    WV 248, 112
    Y1 .LP1B1_I2end
.LP1B1_I2else:
.LP1B1_S12:
    ld s2, 144(sp)
    ld s3, 128(sp)
    ld s4, 104(sp)
    mul s3, s3, s4
    mul s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP1B1_S12W
.LP1B1_S12W:
    WV 248, 128
    Y1 .LP1B1_S13
.LP1B1_S13:
    li s2, 7
    ld s3, 128(sp)
    FLRMOD s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP1B1_S13W
.LP1B1_S13W:
    WV 248, 128
    Y1 .LP1B1_I2end
.LP1B1_I2end:
    ld s2, 96(sp)
    ld s3, 120(sp)
    sub s2, s2, s3
    bnez s2, .LP1B1_I3else
.LP1B1_S14:
    ld s2, 144(sp)
    sd s2, 256(sp)
    ld s2, 128(sp)
    ld s3, 104(sp)
    ld s4, 144(sp)
    addi s4, s4, 1
    AR s4
    mul s3, s3, s4
    EQ s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP1B1_S14W
.LP1B1_S14W:
    WA 248, 256
    Y1 .LP1B1_I3end
.LP1B1_I3else:
.LP1B1_S15:
    ld s2, 136(sp)
    ld s3, 120(sp)
    ld s4, 96(sp)
    FLRDIV s3, s3, s4
    add s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP1B1_S15W
.LP1B1_S15W:
    WV 248, 136
    Y1 .LP1B1_S16
.LP1B1_S16:
    ld s2, 144(sp)
    li s3, 5
    li s4, 5
    mul s3, s3, s4
    ld s4, 96(sp)
    ld s5, 120(sp)
    mul s4, s4, s5
    ld s5, 96(sp)
    sub s4, s4, s5
    ld s5, 136(sp)
    add s4, s4, s5
    ld s5, 96(sp)
    ld s6, 144(sp)
    sub s5, s5, s6
    AR s5
    add s4, s4, s5
    sub s3, s3, s4
    EQ s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP1B1_S16W
.LP1B1_S16W:
    WV 248, 136
    Y1 .LP1B1_S17
.LP1B1_S17:
    sd zero, 256(sp)
    li s2, 3
    AR s2
    ld s3, 128(sp)
    mul s2, s2, s3
    LE s2, s2, s3
    addi s2, s2, -6
    ld s3, 96(sp)
    add s2, s2, s3
    ld s3, 120(sp)
    ld s4, 96(sp)
    ld s5, 144(sp)
    sub s4, s4, s5
    AR s4
    FLRDIV s3, s3, s4
    addi s3, s3, 1
    GT s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP1B1_S17W
.LP1B1_S17W:
    WA 248, 256
    Y1 .LP1B1_I3end
.LP1B1_I3end:
    Y1 .Lfin1

# ---------------- par #1 branch 2 ----------------
.LP1B2_start:
    li s2, 1
    sd s2, 272(sp)
    Y2 .LP1B2_S1W
.LP1B2_S1W:
    WV 272, 160
    Y2 .LP1B2_W1
.LP1B2_W1:
    ld s2, 96(sp)
    ld s3, 160(sp)
    sub s2, s2, s3
    beqz s2, .LP1B2_W1end
    li s2, 1
    li s3, 5
    li s4, 7
    mul s3, s3, s4
    NE s2, s2, s3
    bnez s2, .LP1B2_I1else
.LP1B2_S2:
    ld s2, 136(sp)
    li s3, 7
    FLRMOD s2, s2, s3
    sd s2, 272(sp)
    Y2 .LP1B2_S2W
.LP1B2_S2W:
    WV 272, 136
    Y2 .LP1B2_S3
.LP1B2_S3:
    ld s2, 128(sp)
    li s3, 23
    FLRMOD s2, s2, s3
    sd s2, 272(sp)
    Y2 .LP1B2_S3W
.LP1B2_S3W:
    WV 272, 128
    Y2 .LP1B2_I1end
.LP1B2_I1else:
.LP1B2_S4:
    ld s2, 160(sp)
    sd s2, 280(sp)
    ld s2, 120(sp)
    ld s3, 120(sp)
    ld s4, 136(sp)
    ld s5, 104(sp)
    sub s4, s4, s5
    LE s3, s3, s4
    sub s2, s2, s3
    sd s2, 272(sp)
    Y2 .LP1B2_S4W
.LP1B2_S4W:
    WA 272, 280
    Y2 .LP1B2_S5
.LP1B2_S5:
    ld s2, 160(sp)
    sd s2, 280(sp)
    ld a0, 120(sp)
    ld a1, 112(sp)
    call h1
    mv s2, a0
    ld s3, 120(sp)
    ld s4, 128(sp)
    ld s5, 144(sp)
    ld s6, 160(sp)
    EQ s5, s5, s6
    sub s4, s4, s5
    add s3, s3, s4
    ld s4, 120(sp)
    mul s3, s3, s4
    sub s2, s2, s3
    sd s2, 272(sp)
    Y2 .LP1B2_S5W
.LP1B2_S5W:
    WA 272, 280
    Y2 .LP1B2_S6
.LP1B2_S6:
    ld s2, 136(sp)
    ld s3, 160(sp)
    sub s2, s2, s3
    sd s2, 272(sp)
    Y2 .LP1B2_S6W
.LP1B2_S6W:
    WV 272, 112
    Y2 .LP1B2_I1end
.LP1B2_I1end:
    ld s2, 160(sp)
    sd s2, 280(sp)
    li s2, 9
    li s3, 3
    AR s3
    EQ s2, s2, s3
    sd s2, 272(sp)
    Y2 .LP1B2_S7W
.LP1B2_S7W:
    WA 272, 280
    Y2 .LP1B2_S8
.LP1B2_S8:
    ld s2, 160(sp)
    addi s2, s2, 1
    sd s2, 272(sp)
    Y2 .LP1B2_S8W
.LP1B2_S8W:
    WV 272, 160
    Y2 .LP1B2_W1
.LP1B2_W1end:
    ld s2, 112(sp)
    ld s3, 128(sp)
    ld s4, 120(sp)
    add s3, s3, s4
    LE s2, s2, s3
    bnez s2, .LP1B2_I2else
.LP1B2_S9:
    ld s2, 144(sp)
    sd s2, 280(sp)
    li s2, 8
    ld s3, 136(sp)
    FLRMOD s2, s2, s3
    ld s3, 144(sp)
    AR s3
    ld s4, 144(sp)
    ld s5, 112(sp)
    sub s4, s4, s5
    sub s3, s3, s4
    add s2, s2, s3
    li s3, 2
    AR s3
    ld s4, 120(sp)
    mul s3, s3, s4
    li s4, 1
    ld s5, 104(sp)
    li s6, 4
    AR s6
    sub s5, s5, s6
    NE s4, s4, s5
    add s3, s3, s4
    sub s2, s2, s3
    sd s2, 272(sp)
    Y2 .LP1B2_S9W
.LP1B2_S9W:
    WA 272, 280
    Y2 .LP1B2_S10
.LP1B2_S10:
    ld s2, 96(sp)
    ld s3, 128(sp)
    ld s4, 104(sp)
    li s5, 6
    FLRMOD s4, s4, s5
    ld s5, 144(sp)
    li s6, 8
    ld s7, 112(sp)
    ld s8, 104(sp)
    add s7, s7, s8
    add s6, s6, s7
    EQ s5, s5, s6
    ld s6, 144(sp)
    sub s5, s5, s6
    sub s4, s4, s5
    FLRDIV s3, s3, s4
    sub s2, s2, s3
    sd s2, 272(sp)
    Y2 .LP1B2_S10W
.LP1B2_S10W:
    WV 272, 104
    Y2 .LP1B2_I2end
.LP1B2_I2else:
.LP1B2_S11:
    ld s2, 128(sp)
    ld s3, 136(sp)
    addi s3, s3, 7
    add s2, s2, s3
    ld s3, 120(sp)
    LT s2, s2, s3
    sd s2, 272(sp)
    Y2 .LP1B2_S11W
.LP1B2_S11W:
    WV 272, 120
    Y2 .LP1B2_S12
.LP1B2_S12:
    ld s2, 136(sp)
    ld s3, 128(sp)
    mul s2, s2, s3
    ld s3, 136(sp)
    sub s2, s2, s3
    ld s3, 128(sp)
    ld s4, 96(sp)
    AR s4
    li s5, 4
    AR s5
    add s4, s4, s5
    add s3, s3, s4
    sub s2, s2, s3
    sd s2, 272(sp)
    Y2 .LP1B2_S12W
.LP1B2_S12W:
    WV 272, 128
    Y2 .LP1B2_I2end
.LP1B2_I2end:
    Y2 .Lfin2

# ---------------- par #1 branch 3 ----------------
.LP1B3_start:
    ld s2, 128(sp)
    ld s3, 96(sp)
    ld s4, 112(sp)
    mul s3, s3, s4
    EQ s2, s2, s3
    ld s3, 112(sp)
    add s2, s2, s3
    li s3, 7
    FLRMOD s2, s2, s3
    sd s2, 296(sp)
    Y3 .LP1B3_S1W
.LP1B3_S1W:
    WV 296, 104
    Y3 .LP1B3_S2
.LP1B3_S2:
    li s2, 1
    sd s2, 296(sp)
    Y3 .LP1B3_S2W
.LP1B3_S2W:
    WV 296, 168
    Y3 .LP1B3_W1
.LP1B3_W1:
    ld s2, 96(sp)
    ld s3, 168(sp)
    sub s2, s2, s3
    beqz s2, .LP1B3_W1end
.LP1B3_S3:
    ld s2, 96(sp)
    ld s3, 112(sp)
    mul s2, s2, s3
    sd s2, 296(sp)
    Y3 .LP1B3_S3W
.LP1B3_S3W:
    WV 296, 120
    Y3 .LP1B3_S4
.LP1B3_S4:
    ld s2, 168(sp)
    addi s2, s2, 1
    sd s2, 296(sp)
    Y3 .LP1B3_S4W
.LP1B3_S4W:
    WV 296, 168
    Y3 .LP1B3_W1
.LP1B3_W1end:
    li s2, 3
    sd s2, 304(sp)
    ld s2, 128(sp)
    ld s3, 96(sp)
    ld s4, 144(sp)
    sub s3, s3, s4
    AR s3
    ld s4, 144(sp)
    AR s4
    sub s3, s3, s4
    mul s2, s2, s3
    sd s2, 296(sp)
    Y3 .LP1B3_S5W
.LP1B3_S5W:
    WA 296, 304
    Y3 .LP1B3_S6
.LP1B3_S6:
    ld s2, 144(sp)
    sd s2, 304(sp)
    ld s2, 144(sp)
    ld s3, 96(sp)
    sub s2, s2, s3
    AR s2
    ld s3, 144(sp)
    addi s3, s3, 1
    AR s3
    ld s4, 112(sp)
    sub s3, s3, s4
    FLRMOD s2, s2, s3
    sd s2, 296(sp)
    Y3 .LP1B3_S6W
.LP1B3_S6W:
    WA 296, 304
    Y3 .Lfin3
.LP1exit:
.Lend120:
    # if (arr[i1+1] - n <= arr[i1]) reordered as (n <= arr[i1]) - arr[i1+1]
    ld s2, 96(sp)
    ld s3, 144(sp)
    AR s3
    LE s2, s2, s3
    ld s3, 144(sp)
    addi s3, s3, 1
    AR s3
    sub s2, s2, s3
    bnez s2, .Lelse188
    # if (c + b)
    ld s2, 128(sp)
    ld s3, 120(sp)
    add s2, s2, s3
    bnez s2, .Lelse189
    # d = 9 / (h1(c,b) + 1)
    ld a0, 128(sp)
    ld a1, 120(sp)
    call h1
    addi a0, a0, 1
    li s2, 9
    FLRDIV s2, s2, a0
    sd s2, 136(sp)
    j .Lend189
.Lelse189:
    ld s2, 144(sp)
    ld s3, 104(sp)
    ld s4, 128(sp)
    ld s5, 120(sp)
    NE s4, s4, s5
    LT s3, s3, s4
    add s3, s3, s5
    AW s2, s3
    ld s2, 144(sp)
    ld s3, 144(sp)
    AR s3
    ld s4, 112(sp)
    sub s3, s3, s4
    AW s2, s3
.Lend189:
    j .Lend188
.Lelse188:
    ld s2, 144(sp)
    ld s3, 144(sp)
    ld s4, 136(sp)
    ld s5, 144(sp)
    GT s4, s4, s5
    sub s3, s3, s4
    AW s2, s3
    la t0, .LP2B1_start
    sd t0, 240(sp)
    la t0, .LP2B2_start
    sd t0, 264(sp)
    la t0, .LP2B3_start
    sd t0, 288(sp)
    la t0, .LP2exit
    sd t0, 320(sp)
    j .Lsched

# ---------------- par #2 branch 1 ----------------
.LP2B1_start:
    li s2, 1
    sd s2, 248(sp)
    Y1 .LP2B1_S1W
.LP2B1_S1W:
    WV 248, 176
    Y1 .LP2B1_W1
.LP2B1_W1:
    ld s2, 96(sp)
    ld s3, 176(sp)
    sub s2, s2, s3
    beqz s2, .LP2B1_W1end
    li s2, 1
    AR s2
    ld s3, 112(sp)
    li s4, 1
    GT s3, s3, s4
    FLRDIV s2, s2, s3
    bnez s2, .LP2B1_I1else
.LP2B1_S2:
    ld s2, 112(sp)
    ld s3, 120(sp)
    EQ s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP2B1_S2W
.LP2B1_S2W:
    WV 248, 112
    Y1 .LP2B1_I1end
.LP2B1_I1else:
.LP2B1_S3:
    ld a0, 104(sp)
    ld a1, 128(sp)
    call h1
    mv s2, a0
    ld s3, 176(sp)
    addi s3, s3, 1
    AR s3
    add s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP2B1_S3W
.LP2B1_S3W:
    WV 248, 136
    Y1 .LP2B1_I1end
.LP2B1_I1end:
    ld s2, 128(sp)
    ld s3, 96(sp)
    AR s3
    mul s2, s2, s3
    bnez s2, .LP2B1_I2else
.LP2B1_S4:
    ld s2, 120(sp)
    li s3, 7
    FLRMOD s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP2B1_S4W
.LP2B1_S4W:
    WV 248, 120
    Y1 .LP2B1_I2end
.LP2B1_I2else:
.LP2B1_S5:
    li s2, 8
    ld s3, 176(sp)
    ld s4, 96(sp)
    sub s3, s3, s4
    AR s3
    ld s4, 96(sp)
    ld s5, 176(sp)
    sub s4, s4, s5
    AR s4
    add s3, s3, s4
    sub s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP2B1_S5W
.LP2B1_S5W:
    WV 248, 120
    Y1 .LP2B1_S6
.LP2B1_S6:
    ld s2, 136(sp)
    ld s3, 112(sp)
    add s2, s2, s3
    li s3, 8
    ld s4, 176(sp)
    AR s4
    li s5, 7
    GT s4, s4, s5
    EQ s3, s3, s4
    mul s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP2B1_S6W
.LP2B1_S6W:
    WV 248, 120
    Y1 .LP2B1_I2end
.LP2B1_I2end:
    ld s2, 176(sp)
    addi s2, s2, 1
    sd s2, 248(sp)
    Y1 .LP2B1_S7W
.LP2B1_S7W:
    WV 248, 176
    Y1 .LP2B1_W1
.LP2B1_W1end:
    ld s2, 144(sp)
    sd s2, 256(sp)
    ld s2, 144(sp)
    ld s3, 120(sp)
    ld s4, 144(sp)
    mul s3, s3, s4
    ld s4, 128(sp)
    li s5, 9
    FLRDIV s4, s4, s5
    addi s4, s4, 6
    FLRDIV s3, s3, s4
    ld s4, 96(sp)
    sub s3, s3, s4
    sub s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP2B1_S8W
.LP2B1_S8W:
    WA 248, 256
    Y1 .LP2B1_I3
.LP2B1_I3:
    ld s2, 112(sp)
    ld s3, 136(sp)
    mul s2, s2, s3
    ld s3, 128(sp)
    ld s4, 120(sp)
    add s3, s3, s4
    add s2, s2, s3
    bnez s2, .LP2B1_I3else
.LP2B1_S9:
    ld s2, 136(sp)
    ld s3, 112(sp)
    li s4, 4
    AR s4
    ld s5, 144(sp)
    AR s5
    ld s6, 104(sp)
    add s5, s5, s6
    ld s6, 120(sp)
    mul s5, s5, s6
    sub s4, s4, s5
    mul s3, s3, s4
    mul s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP2B1_S9W
.LP2B1_S9W:
    WV 248, 112
    Y1 .LP2B1_S10
.LP2B1_S10:
    ld s2, 112(sp)
    li s3, 7
    FLRMOD s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP2B1_S10W
.LP2B1_S10W:
    WV 248, 112
    Y1 .LP2B1_I3end
.LP2B1_I3else:
.LP2B1_S11:
    ld s2, 128(sp)
    li s3, 7
    FLRMOD s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP2B1_S11W
.LP2B1_S11W:
    WV 248, 128
    Y1 .LP2B1_S12
.LP2B1_S12:
    li s2, 1
    AR s2
    ld s3, 120(sp)
    sub s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP2B1_S12W
.LP2B1_S12W:
    WV 248, 120
    Y1 .LP2B1_S13
.LP2B1_S13:
    li s2, 11
    li s3, 5
    li s4, 9
    FLRDIV s3, s3, s4
    FLRMOD s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP2B1_S13W
.LP2B1_S13W:
    WV 248, 128
    Y1 .LP2B1_I3end
.LP2B1_I3end:
    Y1 .Lfin1

# ---------------- par #2 branch 2 ----------------
.LP2B2_start:
    ld s2, 112(sp)
    li s3, 13
    FLRMOD s2, s2, s3
    sd s2, 272(sp)
    Y2 .LP2B2_S1W
.LP2B2_S1W:
    WV 272, 112
    Y2 .LP2B2_S2
.LP2B2_S2:
    li s2, 1
    sd s2, 272(sp)
    Y2 .LP2B2_S2W
.LP2B2_S2W:
    WV 272, 184
    Y2 .LP2B2_W1
.LP2B2_W1:
    ld s2, 96(sp)
    ld s3, 184(sp)
    sub s2, s2, s3
    beqz s2, .LP2B2_W1end
.LP2B2_S3:
    li s2, 23
    li s3, 6
    ld s4, 96(sp)
    ld s5, 184(sp)
    sub s4, s4, s5
    AR s4
    LT s3, s3, s4
    FLRMOD s2, s2, s3
    sd s2, 272(sp)
    Y2 .LP2B2_S3W
.LP2B2_S3W:
    WV 272, 112
    Y2 .LP2B2_S4
.LP2B2_S4:
    ld s2, 184(sp)
    addi s2, s2, 1
    sd s2, 272(sp)
    Y2 .LP2B2_S4W
.LP2B2_S4W:
    WV 272, 184
    Y2 .LP2B2_W1
.LP2B2_W1end:
.LP2B2_S5:
    ld s2, 144(sp)
    sd s2, 280(sp)
    ld s2, 136(sp)
    ld s3, 144(sp)
    ld s4, 120(sp)
    add s3, s3, s4
    ld s4, 128(sp)
    GT s3, s3, s4
    sub s2, s2, s3
    sd s2, 272(sp)
    Y2 .LP2B2_S5W
.LP2B2_S5W:
    WA 272, 280
    Y2 .LP2B2_S6
.LP2B2_S6:
    li s2, 1
    sd s2, 280(sp)
    ld s2, 136(sp)
    ld s3, 128(sp)
    ld s4, 144(sp)
    EQ s3, s3, s4
    ld s4, 144(sp)
    AR s4
    mul s3, s3, s4
    ld s4, 96(sp)
    FLRDIV s3, s3, s4
    ld s4, 96(sp)
    add s3, s3, s4
    add s2, s2, s3
    sd s2, 272(sp)
    Y2 .LP2B2_S6W
.LP2B2_S6W:
    WA 272, 280
    Y2 .Lfin2

# ---------------- par #2 branch 3 ----------------
.LP2B3_start:
    li s2, 7
    ld s3, 144(sp)
    ld s4, 112(sp)
    FLRDIV s3, s3, s4
    FLRMOD s2, s2, s3
    sd s2, 296(sp)
    Y3 .LP2B3_S1W
.LP2B3_S1W:
    WV 296, 104
    Y3 .LP2B3_S2
.LP2B3_S2:
    li s2, 1
    sd s2, 296(sp)
    Y3 .LP2B3_S2W
.LP2B3_S2W:
    WV 296, 192
    Y3 .LP2B3_W1
.LP2B3_W1:
    ld s2, 96(sp)
    ld s3, 192(sp)
    sub s2, s2, s3
    beqz s2, .LP2B3_W1end
    ld s2, 192(sp)
    addi s2, s2, 1
    AR s2
    li s3, 3
    ld s4, 128(sp)
    LT s3, s3, s4
    ld s4, 136(sp)
    add s3, s3, s4
    NE s2, s2, s3
    bnez s2, .LP2B3_I1else
.LP2B3_S3:
    ld s2, 104(sp)
    li s3, 17
    FLRMOD s2, s2, s3
    sd s2, 296(sp)
    Y3 .LP2B3_S3W
.LP2B3_S3W:
    WV 296, 104
    Y3 .LP2B3_I1end
.LP2B3_I1else:
.LP2B3_S4:
    li s2, 3
    sd s2, 304(sp)
    li s2, 5
    ld s3, 128(sp)
    add s2, s2, s3
    sd s2, 296(sp)
    Y3 .LP2B3_S4W
.LP2B3_S4W:
    WA 296, 304
    Y3 .LP2B3_S5
.LP2B3_S5:
    ld s2, 192(sp)
    sd s2, 304(sp)
    li s2, 5
    ld s3, 192(sp)
    addi s3, s3, 1
    AR s3
    add s2, s2, s3
    sd s2, 296(sp)
    Y3 .LP2B3_S5W
.LP2B3_S5W:
    WA 296, 304
    Y3 .LP2B3_I1end
.LP2B3_I1end:
.LP2B3_S6:
    ld s2, 192(sp)
    sd s2, 304(sp)
    ld s2, 128(sp)
    addi s2, s2, -2
    ld s3, 136(sp)
    add s2, s2, s3
    ld s3, 104(sp)
    ld s4, 112(sp)
    LE s3, s3, s4
    GT s2, s2, s3
    sd s2, 296(sp)
    Y3 .LP2B3_S6W
.LP2B3_S6W:
    WA 296, 304
    Y3 .LP2B3_S7
.LP2B3_S7:
    ld s2, 192(sp)
    addi s2, s2, 1
    sd s2, 296(sp)
    Y3 .LP2B3_S7W
.LP2B3_S7W:
    WV 296, 192
    Y3 .LP2B3_W1
.LP2B3_W1end:
.LP2B3_S8:
    ld s2, 104(sp)
    li s3, 4
    ld s4, 112(sp)
    li s5, 7
    ld s6, 96(sp)
    AR s6
    GT s5, s5, s6
    EQ s4, s4, s5
    sub s3, s3, s4
    EQ s2, s2, s3
    sd s2, 296(sp)
    Y3 .LP2B3_S8W
.LP2B3_S8W:
    WV 296, 120
    Y3 .Lfin3
.LP2exit:
.Lend188:
    ld s2, 144(sp)
    addi s2, s2, 1
    sd s2, 144(sp)
    j .Lw1
.Lw1end:
    j .Lend116
.Lelse116:
    la t0, .LP3B1_start
    sd t0, 240(sp)
    la t0, .LP3B2_start
    sd t0, 264(sp)
    la t0, .LP3B3_start
    sd t0, 288(sp)
    la t0, .LP3exit
    sd t0, 320(sp)
    j .Lsched

# ---------------- par #3 branch 1 ----------------
.LP3B1_start:
    li s2, 1
    sd s2, 248(sp)
    Y1 .LP3B1_S1W
.LP3B1_S1W:
    WV 248, 200
    Y1 .LP3B1_W1
.LP3B1_W1:
    ld s2, 200(sp)
    ld s3, 96(sp)
    sub s2, s2, s3
    beqz s2, .LP3B1_W1end
.LP3B1_S2:
    ld s2, 200(sp)
    addi s2, s2, 1
    AR s2
    li s3, 3
    mul s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP3B1_S2W
.LP3B1_S2W:
    WV 248, 104
    Y1 .LP3B1_S3
.LP3B1_S3:
    ld s2, 200(sp)
    addi s2, s2, 1
    sd s2, 248(sp)
    Y1 .LP3B1_S3W
.LP3B1_S3W:
    WV 248, 200
    Y1 .LP3B1_W1
.LP3B1_W1end:
.LP3B1_S4:
    ld s2, 104(sp)
    li s3, 23
    FLRMOD s2, s2, s3
    sd s2, 248(sp)
    Y1 .LP3B1_S4W
.LP3B1_S4W:
    WV 248, 104
    Y1 .Lfin1

# ---------------- par #3 branch 2 ----------------
.LP3B2_start:
    ld s2, 96(sp)
    AR s2
    ld s3, 120(sp)
    ld s4, 120(sp)
    sub s3, s3, s4
    sub s2, s2, s3
    ld s3, 112(sp)
    GT s2, s2, s3
    sd s2, 272(sp)
    Y2 .LP3B2_S1W
.LP3B2_S1W:
    WV 272, 136
    Y2 .LP3B2_S2
.LP3B2_S2:
    li s2, 1
    sd s2, 272(sp)
    Y2 .LP3B2_S2W
.LP3B2_S2W:
    WV 272, 208
    Y2 .LP3B2_W1
.LP3B2_W1:
    ld s2, 96(sp)
    ld s3, 208(sp)
    sub s2, s2, s3
    beqz s2, .LP3B2_W1end
    ld s2, 96(sp)
    ld s3, 208(sp)
    addi s3, s3, 9
    add s2, s2, s3
    bnez s2, .LP3B2_I1else
.LP3B2_S3:
    ld s2, 96(sp)
    ld s3, 208(sp)
    sub s2, s2, s3
    AR s2
    ld s3, 128(sp)
    ld s4, 96(sp)
    AR s4
    ld s5, 136(sp)
    li s6, 4
    FLRMOD s5, s5, s6
    FLRMOD s4, s4, s5
    ld s5, 208(sp)
    ld s6, 128(sp)
    sub s5, s5, s6
    sub s4, s4, s5
    ld s5, 208(sp)
    addi s5, s5, 1
    AR s5
    mul s4, s4, s5
    sub s3, s3, s4
    EQ s2, s2, s3
    sd s2, 272(sp)
    Y2 .LP3B2_S3W
.LP3B2_S3W:
    WV 272, 128
    Y2 .LP3B2_I1end
.LP3B2_I1else:
.LP3B2_S4:
    ld s2, 208(sp)
    sd s2, 280(sp)
    ld s2, 120(sp)
    ld s3, 208(sp)
    addi s3, s3, 6
    sub s2, s2, s3
    sd s2, 272(sp)
    Y2 .LP3B2_S4W
.LP3B2_S4W:
    WA 272, 280
    Y2 .LP3B2_I1end
.LP3B2_I1end:
.LP3B2_S5:
    ld s2, 208(sp)
    addi s2, s2, 1
    sd s2, 272(sp)
    Y2 .LP3B2_S5W
.LP3B2_S5W:
    WV 272, 208
    Y2 .LP3B2_W1
.LP3B2_W1end:
.LP3B2_S6:
    ld s2, 128(sp)
    li s3, 2
    EQ s2, s2, s3
    ld s3, 96(sp)
    sub s2, s2, s3
    li s3, 13
    FLRMOD s2, s2, s3
    sd s2, 272(sp)
    Y2 .LP3B2_S6W
.LP3B2_S6W:
    WV 272, 112
    Y2 .Lfin2

# ---------------- par #3 branch 3 ----------------
.LP3B3_start:
    li s2, 1
    sd s2, 296(sp)
    Y3 .LP3B3_S1W
.LP3B3_S1W:
    WV 296, 216
    Y3 .LP3B3_W1
.LP3B3_W1:
    ld s2, 216(sp)
    ld s3, 96(sp)
    sub s2, s2, s3
    beqz s2, .LP3B3_W1end
.LP3B3_S2:
    ld s2, 96(sp)
    li s3, 4
    AR s3
    sub s2, s2, s3
    ld s3, 104(sp)
    sub s2, s2, s3
    li s3, 13
    FLRMOD s2, s2, s3
    sd s2, 296(sp)
    Y3 .LP3B3_S2W
.LP3B3_S2W:
    WV 296, 120
    Y3 .LP3B3_S3
.LP3B3_S3:
    ld s2, 216(sp)
    addi s2, s2, 1
    sd s2, 296(sp)
    Y3 .LP3B3_S3W
.LP3B3_S3W:
    WV 296, 216
    Y3 .LP3B3_W1
.LP3B3_W1end:
.LP3B3_S4:
    ld s2, 104(sp)
    ld s3, 128(sp)
    sub s2, s2, s3
    ld s3, 96(sp)
    sub s2, s2, s3
    li s3, 17
    FLRMOD s2, s2, s3
    sd s2, 296(sp)
    Y3 .LP3B3_S4W
.LP3B3_S4W:
    WV 296, 120
    Y3 .LP3B3_I1
.LP3B3_I1:
    li s2, 7
    li s3, 7
    ld s4, 136(sp)
    mul s3, s3, s4
    sub s2, s2, s3
    bnez s2, .LP3B3_I1else
.LP3B3_S5:
    ld s2, 136(sp)
    ld s3, 96(sp)
    AR s3
    ld s4, 136(sp)
    add s3, s3, s4
    add s2, s2, s3
    ld s3, 104(sp)
    add s2, s2, s3
    li s3, 2
    ld s4, 136(sp)
    EQ s3, s3, s4
    addi s3, s3, 3
    EQ s2, s2, s3
    li s3, 1
    AR s3
    li s4, 8
    FLRMOD s3, s3, s4
    GT s2, s2, s3
    addi s2, s2, -7
    sd s2, 296(sp)
    Y3 .LP3B3_S5W
.LP3B3_S5W:
    WV 296, 120
    Y3 .Lfin3
.LP3B3_I1else:
.LP3B3_S6:
    li s2, 1
    sd s2, 304(sp)
    ld s2, 120(sp)
    addi s2, s2, -6
    sd s2, 296(sp)
    Y3 .LP3B3_S6W
.LP3B3_S6W:
    WA 296, 304
    Y3 .LP3B3_S7
.LP3B3_S7:
    ld s2, 136(sp)
    ld s3, 120(sp)
    addi s3, s3, -8
    add s2, s2, s3
    sd s2, 296(sp)
    Y3 .LP3B3_S7W
.LP3B3_S7W:
    WV 296, 120
    Y3 .LP3B3_S8
.LP3B3_S8:
    ld s2, 96(sp)
    AR s2
    ld s3, 128(sp)
    ld s4, 136(sp)
    ld s5, 104(sp)
    add s4, s4, s5
    sub s3, s3, s4
    NE s2, s2, s3
    sd s2, 296(sp)
    Y3 .LP3B3_S8W
.LP3B3_S8W:
    WV 296, 136
    Y3 .Lfin3
.LP3exit:
.Lend116:
    sd zero, 224(sp)
    li s2, 1
    sd s2, 232(sp)
.Lw2:
    ld s2, 96(sp)
    addi s2, s2, 1
    ld s3, 232(sp)
    sub s2, s2, s3
    beqz s2, .Lw2end
    ld s2, 224(sp)
    li s3, 3
    mul s2, s2, s3
    ld s3, 232(sp)
    AR s3
    add s2, s2, s3
    sd s2, 224(sp)
    ld s2, 232(sp)
    addi s2, s2, 1
    sd s2, 232(sp)
    j .Lw2
.Lw2end:
    ld s2, 224(sp)
    ld s3, 112(sp)
    ld s4, 136(sp)
    GT s3, s3, s4
    add a0, s2, s3
    EPI 336

# ---------------- shared par scheduler ----------------
.Lsched:
.Lround:
    li t0, 3
    sd t0, 312(sp)
.Ldisp3:
    ld t0, 288(sp)
    jr t0
.Ldone3:
    ld t0, 312(sp)
    addi t0, t0, -1
    sd t0, 312(sp)
    bnez t0, .Ldisp3
.Lturnend3:
    li t0, 2
    sd t0, 312(sp)
.Ldisp2:
    ld t0, 264(sp)
    jr t0
.Ldone2:
    ld t0, 312(sp)
    addi t0, t0, -1
    sd t0, 312(sp)
    bnez t0, .Ldisp2
.Lturnend2:
    li t0, 1
    sd t0, 312(sp)
.Ldisp1:
    ld t0, 240(sp)
    jr t0
.Ldone1:
    ld t0, 312(sp)
    addi t0, t0, -1
    sd t0, 312(sp)
    bnez t0, .Ldisp1
.Lturnend1:
    ld t0, 240(sp)
    la t1, .Lfin1
    xor t0, t0, t1
    ld t2, 264(sp)
    la t1, .Lfin2
    xor t2, t2, t1
    or t0, t0, t2
    ld t2, 288(sp)
    la t1, .Lfin3
    xor t2, t2, t1
    or t0, t0, t2
    bnez t0, .Lround
    ld t0, 320(sp)
    jr t0
.Lfin3:
    la t0, .Lfin3
    sd t0, 288(sp)
    j .Lturnend3
.Lfin2:
    la t0, .Lfin2
    sd t0, 264(sp)
    j .Lturnend2
.Lfin1:
    la t0, .Lfin1
    sd t0, 240(sp)
    j .Lturnend1
