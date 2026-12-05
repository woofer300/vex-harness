    .option norvc
    .text
    .globl solve

    .equ v_arr, 0
    .equ v_n, 8
    .equ v_k, 16
    .equ v_a, 24
    .equ v_b, 32
    .equ v_c, 40
    .equ v_d, 48
    .equ v_i1, 56
    .equ v_i2, 64
    .equ v_i3, 72
    .equ v_i4, 80
    .equ v_i5, 88
    .equ v_i6, 96
    .equ v_i7, 104
    .equ v_i8, 112
    .equ v_i9, 120
    .equ v_i10, 128
    .equ v_s, 136
    .equ v_q, 144
    .equ v_pc0, 152
    .equ v_fin0, 160
    .equ v_tv0, 168
    .equ v_ti0, 176
    .equ v_pc1, 184
    .equ v_fin1, 192
    .equ v_tv1, 200
    .equ v_ti1, 208
    .equ v_pc2, 216
    .equ v_fin2, 224
    .equ v_tv2, 232
    .equ v_ti2, 240
    .equ v_cnt, 248

.macro m_push
    addi sp, sp, -16
    sd a0, 0(sp)
.endm
.macro m_pop1
    mv a1, a0
    ld a0, 0(sp)
    addi sp, sp, 16
.endm
.macro m_pop0
    ld a0, 0(sp)
    addi sp, sp, 16
.endm
.macro m_popa1
    ld a1, 0(sp)
    addi sp, sp, 16
.endm
.macro m_aget
    addi a0, a0, -1
    slli a0, a0, 3
    ld t0, 0(s0)
    add a0, a0, t0
    ld a0, 0(a0)
.endm
.macro m_ageto off
    ld t0, 0(s0)
    ld a0, \off(t0)
.endm
.macro m_astore
    slli a0, a0, 3
    ld t0, 0(s0)
    add t0, t0, a0
    ld a0, 0(sp)
    addi sp, sp, 16
    sd a0, 0(t0)
.endm
.macro m_clt
    slt a0, a0, a1
    xori a0, a0, 1
.endm
.macro m_cgt
    slt a0, a1, a0
    xori a0, a0, 1
.endm
.macro m_cle
    slt a0, a1, a0
.endm
.macro m_ceq
    sub a0, a0, a1
    snez a0, a0
.endm
.macro m_cne
    sub a0, a0, a1
    seqz a0, a0
.endm
.macro m_fdiv
    div t0, a0, a1
    rem t1, a0, a1
    beqz t1, 1f
    xor t1, t1, a1
    bgez t1, 1f
    addi t0, t0, -1
1:
    mv a0, t0
.endm
.macro m_fmod
    rem t1, a0, a1
    beqz t1, 1f
    xor t2, t1, a1
    bgez t2, 1f
    add t1, t1, a1
1:
    mv a0, t1
.endm
.macro m_ti_var ti, var
    ld t0, \var(s0)
    slli t0, t0, 3
    sd t0, \ti(s0)
.endm
.macro m_ti_k ti, off
    li t0, \off
    sd t0, \ti(s0)
.endm
.macro m_setv tv, pc, r, w, var, nxt
    sd a0, \tv(s0)
    la t0, \w
    sd t0, \pc(s0)
    j \r
\w:
    ld t0, \tv(s0)
    sd t0, \var(s0)
    la t0, \nxt
    sd t0, \pc(s0)
    j \r
.endm
.macro m_seta tv, ti, pc, r, w, nxt
    sd a0, \tv(s0)
    la t0, \w
    sd t0, \pc(s0)
    j \r
\w:
    ld t0, 0(s0)
    ld t1, \ti(s0)
    add t0, t0, t1
    ld t1, \tv(s0)
    sd t1, 0(t0)
    la t0, \nxt
    sd t0, \pc(s0)
    j \r
.endm
.macro m_turn fin, slice, pc, s, r, e
    ld t0, \fin(s0)
    bnez t0, \e
    li t0, \slice
    sd t0, v_cnt(s0)
\s:
    ld t0, \pc(s0)
    jr t0
\r:
    ld t0, v_cnt(s0)
    addi t0, t0, -1
    sd t0, v_cnt(s0)
    bnez t0, \s
\e:
.endm
.macro m_chk lp
    ld t0, v_fin0(s0)
    ld t1, v_fin1(s0)
    and t0, t0, t1
    ld t1, v_fin2(s0)
    and t0, t0, t1
    beqz t0, \lp
.endm

# ---------------------------------------------------------------
h1:
    addi sp, sp, -48
    sd ra, 40(sp)
    sd s0, 32(sp)
    mv s0, sp
    sd a0, 0(s0)
    sd a1, 8(s0)
    ld a0, 8(s0)
    ld a1, 8(s0)
    add a0, a0, a1
    mv a1, a0
    ld a0, 0(s0)
    sub a0, a0, a1
    m_push
    ld a0, 8(s0)
    ld a1, 0(s0)
    add a0, a0, a1
    mv a1, a0
    ld a0, 8(s0)
    sub a0, a0, a1
    m_pop1
    add a0, a0, a1
    ld a1, 0(s0)
    sub a0, a0, a1
    mv a1, a0
    ld a0, 0(s0)
    sub a0, a0, a1
    seqz a0, a0
    mv a1, a0
    ld a0, 0(s0)
    add a0, a0, a1
    sd a0, 16(s0)
    li a0, 2
    ld a1, 16(s0)
    sub a0, a0, a1
    bnez a0, h1_else
    ld a0, 0(s0)
    add a0, a0, a0
    addi a0, a0, 1
    ld a1, 8(s0)
    add a0, a0, a1
    sd a0, 16(s0)
    j h1_end
h1_else:
    ld a0, 16(s0)
    ld a1, 8(s0)
    sub a0, a0, a1
    addi a0, a0, -5
    snez a0, a0
    slli a0, a0, 2
    ld a1, 0(s0)
    mul a0, a0, a1
    addi a0, a0, 5
    sd a0, 16(s0)
h1_end:
    ld a0, 16(s0)
    mv sp, s0
    ld ra, 40(sp)
    ld s0, 32(sp)
    addi sp, sp, 48
    ret

h2:
    add a0, a0, a1
    ret

# ---------------------------------------------------------------
solve:
    addi sp, sp, -272
    sd ra, 264(sp)
    sd s0, 256(sp)
    mv s0, sp
    sd a0, v_arr(s0)
    sd a1, v_n(s0)
    sd a2, v_k(s0)
    # a = arr[n] - k
    ld a0, v_n(s0)
    m_aget
    ld a1, v_k(s0)
    sub a0, a0, a1
    sd a0, v_a(s0)
    # b = k - 8
    ld a0, v_k(s0)
    addi a0, a0, -8
    sd a0, v_b(s0)
    # c = arr[2] / ((arr[1] + 5) * 2)
    m_ageto 0
    addi a0, a0, 5
    slli a0, a0, 1
    mv a1, a0
    m_ageto 8
    m_fdiv
    sd a0, v_c(s0)
    # d = arr[n] + k
    ld a0, v_n(s0)
    m_aget
    ld a1, v_k(s0)
    add a0, a0, a1
    sd a0, v_d(s0)
    # d = ((k - c) > 4) % 17
    ld a0, v_k(s0)
    ld a1, v_c(s0)
    sub a0, a0, a1
    li a1, 4
    m_cgt
    li a1, 17
    m_fmod
    sd a0, v_d(s0)
    # if ((k > n) - (b + 6))
    ld a0, v_k(s0)
    ld a1, v_n(s0)
    m_cgt
    ld a1, v_b(s0)
    addi a1, a1, 6
    sub a0, a0, a1
    bnez a0, main_else

    li t0, 1
    sd t0, v_i1(s0)
w1_head:
    ld a0, v_n(s0)
    ld a1, v_i1(s0)
    sub a0, a0, a1
    beqz a0, w1_exit
    # b = 7 * (GT(k,c) - ((arr[i1] + k) / 9))
    ld a0, v_k(s0)
    ld a1, v_c(s0)
    m_cgt
    m_push
    ld a0, v_i1(s0)
    m_aget
    ld a1, v_k(s0)
    add a0, a0, a1
    li a1, 9
    m_fdiv
    m_pop1
    sub a0, a0, a1
    li t0, 7
    mul a0, a0, t0
    sd a0, v_b(s0)
    # if (n + LE(b, d + a))
    ld a0, v_d(s0)
    ld a1, v_a(s0)
    add a1, a0, a1
    ld a0, v_b(s0)
    m_cle
    ld a1, v_n(s0)
    add a0, a0, a1
    bnez a0, l120_else
    # if (c != i1 + (k + 1))
    ld a1, v_i1(s0)
    ld a0, v_k(s0)
    addi a0, a0, 1
    add a1, a1, a0
    ld a0, v_c(s0)
    m_cne
    bnez a0, l121_else
    ld a0, v_d(s0)
    ld a1, v_c(s0)
    m_clt
    m_push
    ld a0, v_b(s0)
    li a1, 1
    m_cgt
    m_popa1
    m_fmod
    m_push
    ld a0, v_n(s0)
    ld a1, v_i1(s0)
    sub a0, a0, a1
    m_astore
    j l120_join
l121_else:
    ld a0, v_n(s0)
    m_aget
    ld a1, v_b(s0)
    m_clt
    ld a1, v_a(s0)
    sub a0, a0, a1
    ld a1, v_a(s0)
    m_fdiv
    ld a1, v_d(s0)
    add a0, a0, a1
    addi a0, a0, 1
    m_push
    ld a0, v_n(s0)
    ld a1, v_i1(s0)
    sub a0, a0, a1
    m_astore
    j l120_join

l120_else:
    # ---------------- par 1 ----------------
    la t0, p1a_1
    sd t0, v_pc0(s0)
    la t0, p1b_1
    sd t0, v_pc1(s0)
    la t0, p1c_1
    sd t0, v_pc2(s0)
    sd zero, v_fin0(s0)
    sd zero, v_fin1(s0)
    sd zero, v_fin2(s0)
    j p1_loop

    # ----- branch a -----
p1a_1:
    m_ti_var v_ti0, v_i1
    ld a0, v_k(s0)
    ld a1, v_n(s0)
    sub a0, a0, a1
    ld a1, v_d(s0)
    add a0, a0, a1
    mv a1, a0
    li a0, 2
    sub a0, a0, a1
    m_seta v_tv0, v_ti0, v_pc0, p1Ra, p1a_1w, p1a_2
p1a_2:
    li a0, 1
    m_setv v_tv0, v_pc0, p1Ra, p1a_2w, v_i2, p1a_3
p1a_3:
    ld a0, v_n(s0)
    ld a1, v_i2(s0)
    sub a0, a0, a1
    beqz a0, p1a_4
p1a_3a:
    m_ti_k v_ti0, 24
    ld a0, v_n(s0)
    ld a1, v_d(s0)
    call h1
    m_push
    ld a0, v_n(s0)
    ld a1, v_d(s0)
    sub a0, a0, a1
    mv a1, a0
    ld a0, v_n(s0)
    m_aget
    mul a0, a0, a1
    mv a1, a0
    li a0, 8
    sub a0, a0, a1
    ld a1, v_b(s0)
    add a0, a0, a1
    m_pop1
    sub a0, a0, a1
    m_seta v_tv0, v_ti0, v_pc0, p1Ra, p1a_3aw, p1a_3b
p1a_3b:
    ld a0, v_i1(s0)
    ld a1, v_i2(s0)
    sub a1, a0, a1
    m_ageto 8
    m_cne
    bnez a0, p1a_3e
p1a_3c:
    ld a0, v_n(s0)
    m_aget
    li a1, 5
    mul a0, a0, a1
    ld a1, v_b(s0)
    mul a0, a0, a1
    li a1, 4
    m_fdiv
    ld a1, v_d(s0)
    ld t2, v_n(s0)
    add a1, a1, t2
    mul a0, a0, a1
    m_setv v_tv0, v_pc0, p1Ra, p1a_3cw, v_c, p1a_3d
p1a_3d:
    m_ti_k v_ti0, 0
    ld a0, v_c(s0)
    li a1, 3
    m_fmod
    m_push
    ld a0, v_n(s0)
    m_aget
    mv a1, a0
    ld a0, v_c(s0)
    sub a0, a0, a1
    m_popa1
    sub a0, a0, a1
    mv a1, a0
    li a0, 6
    m_clt
    m_seta v_tv0, v_ti0, v_pc0, p1Ra, p1a_3dw, p1a_3k
p1a_3e:
    m_ageto 0
    ld a1, v_d(s0)
    m_cle
    ld a1, v_b(s0)
    m_cgt
    ld a1, v_i1(s0)
    mul a0, a0, a1
    add a0, a0, a1
    add a0, a0, a1
    add a0, a0, a1
    m_setv v_tv0, v_pc0, p1Ra, p1a_3ew, v_d, p1a_3f
p1a_3f:
    ld a0, v_d(s0)
    ld a1, v_i1(s0)
    sub a0, a0, a1
    li a1, 23
    m_fmod
    m_setv v_tv0, v_pc0, p1Ra, p1a_3fw, v_k, p1a_3g
p1a_3g:
    ld a0, v_i2(s0)
    ld a1, v_c(s0)
    add a0, a0, a1
    addi a0, a0, -7
    li a1, 11
    m_fmod
    m_setv v_tv0, v_pc0, p1Ra, p1a_3gw, v_c, p1a_3k
p1a_3k:
    ld a0, v_i2(s0)
    addi a0, a0, 1
    m_setv v_tv0, v_pc0, p1Ra, p1a_3kw, v_i2, p1a_3
p1a_4:
    li a0, 6
    ld a1, v_a(s0)
    sub a0, a0, a1
    mv a1, a0
    ld a0, v_a(s0)
    sub a0, a0, a1
    ld a1, v_b(s0)
    m_fmod
    bnez a0, p1a_4e
p1a_4a:
    m_ti_k v_ti0, 24
    ld a0, v_i1(s0)
    m_aget
    ld a1, v_n(s0)
    add a1, a0, a1
    ld a0, v_c(s0)
    addi a0, a0, 5
    m_cle
    mv a1, a0
    li a0, 3
    sub a0, a0, a1
    ld a1, v_i1(s0)
    mul a0, a0, a1
    m_seta v_tv0, v_ti0, v_pc0, p1Ra, p1a_4aw, p1a_4b
p1a_4b:
    ld a0, v_n(s0)
    ld a1, v_i1(s0)
    sub a0, a0, a1
    m_aget
    m_push
    ld a0, v_i1(s0)
    m_aget
    m_pop1
    add a0, a0, a1
    ld a1, v_b(s0)
    sub a0, a0, a1
    m_push
    ld a0, v_n(s0)
    m_aget
    mv a1, a0
    ld a0, v_i1(s0)
    m_aget
    sub a0, a0, a1
    m_popa1
    add a0, a0, a1
    mv a1, a0
    ld a0, v_i1(s0)
    m_aget
    add a0, a0, a1
    m_setv v_tv0, v_pc0, p1Ra, p1a_4bw, v_a, p1a_5
p1a_4e:
    ld a0, v_c(s0)
    ld a1, v_k(s0)
    mul a0, a0, a1
    ld a1, v_i1(s0)
    mul a0, a0, a1
    m_setv v_tv0, v_pc0, p1Ra, p1a_4ew, v_c, p1a_4f
p1a_4f:
    li a0, 7
    ld a1, v_c(s0)
    m_fmod
    m_setv v_tv0, v_pc0, p1Ra, p1a_4fw, v_c, p1a_5
p1a_5:
    ld a0, v_n(s0)
    ld a1, v_b(s0)
    sub a0, a0, a1
    bnez a0, p1a_5e
p1a_5a:
    m_ti_var v_ti0, v_i1
    ld a0, v_i1(s0)
    addi a0, a0, 1
    m_aget
    ld a1, v_k(s0)
    mul a1, a0, a1
    ld a0, v_c(s0)
    m_ceq
    m_seta v_tv0, v_ti0, v_pc0, p1Ra, p1a_5aw, p1a_end
p1a_5e:
    ld a0, v_b(s0)
    ld a1, v_n(s0)
    m_fdiv
    ld a1, v_d(s0)
    add a0, a0, a1
    m_setv v_tv0, v_pc0, p1Ra, p1a_5ew, v_d, p1a_5f
p1a_5f:
    ld a0, v_n(s0)
    ld a1, v_b(s0)
    mul a0, a0, a1
    ld a1, v_n(s0)
    sub a0, a0, a1
    ld a1, v_d(s0)
    add a0, a0, a1
    m_push
    ld a0, v_n(s0)
    ld a1, v_i1(s0)
    sub a0, a0, a1
    m_aget
    m_pop1
    add a0, a0, a1
    li t2, 25
    sub a1, t2, a0
    ld a0, v_i1(s0)
    m_ceq
    m_setv v_tv0, v_pc0, p1Ra, p1a_5fw, v_d, p1a_5g
p1a_5g:
    m_ti_k v_ti0, 0
    ld a0, v_n(s0)
    ld a1, v_i1(s0)
    sub a0, a0, a1
    m_aget
    mv a1, a0
    ld a0, v_b(s0)
    m_fdiv
    addi a0, a0, 1
    m_push
    m_ageto 16
    ld a1, v_c(s0)
    mul a0, a0, a1
    ld a1, v_c(s0)
    m_cle
    addi a0, a0, -6
    ld a1, v_n(s0)
    add a0, a0, a1
    m_popa1
    m_cgt
    m_seta v_tv0, v_ti0, v_pc0, p1Ra, p1a_5gw, p1a_end
p1a_end:
    li t0, 1
    sd t0, v_fin0(s0)
    j p1Ea

    # ----- branch b -----
p1b_1:
    li a0, 1
    m_setv v_tv1, v_pc1, p1Rb, p1b_1w, v_i3, p1b_2
p1b_2:
    ld a0, v_n(s0)
    ld a1, v_i3(s0)
    sub a0, a0, a1
    beqz a0, p1b_3
p1b_2a:
    ld a0, v_d(s0)
    li a1, 7
    m_fmod
    m_setv v_tv1, v_pc1, p1Rb, p1b_2aw, v_d, p1b_2b
p1b_2b:
    ld a0, v_c(s0)
    li a1, 23
    m_fmod
    m_setv v_tv1, v_pc1, p1Rb, p1b_2bw, v_c, p1b_2c
p1b_2c:
    m_ti_var v_ti1, v_i3
    m_ageto 16
    mv a1, a0
    li a0, 9
    m_ceq
    m_seta v_tv1, v_ti1, v_pc1, p1Rb, p1b_2cw, p1b_2d
p1b_2d:
    ld a0, v_i3(s0)
    addi a0, a0, 1
    m_setv v_tv1, v_pc1, p1Rb, p1b_2dw, v_i3, p1b_2
p1b_3:
    ld a0, v_c(s0)
    ld a1, v_b(s0)
    add a1, a0, a1
    ld a0, v_a(s0)
    m_cle
    bnez a0, p1b_3e
p1b_3a:
    m_ti_var v_ti1, v_i1
    m_ageto 24
    mv a1, a0
    ld a0, v_k(s0)
    sub a0, a0, a1
    mv a1, a0
    li a0, 1
    m_cne
    m_push
    m_ageto 8
    ld a1, v_b(s0)
    mul a0, a0, a1
    m_pop1
    add a0, a0, a1
    m_push
    ld a0, v_i1(s0)
    ld a1, v_a(s0)
    sub a0, a0, a1
    mv a1, a0
    ld a0, v_i1(s0)
    m_aget
    sub a0, a0, a1
    m_push
    li a0, 8
    ld a1, v_d(s0)
    m_fmod
    m_pop1
    add a0, a0, a1
    m_popa1
    sub a0, a0, a1
    m_seta v_tv1, v_ti1, v_pc1, p1Rb, p1b_3aw, p1b_3b
p1b_3b:
    ld a0, v_k(s0)
    ld a1, v_a(s0)
    add a0, a0, a1
    addi a0, a0, 8
    mv a1, a0
    ld a0, v_i1(s0)
    m_ceq
    ld a1, v_i1(s0)
    sub a0, a0, a1
    m_push
    ld a0, v_k(s0)
    li a1, 6
    m_fmod
    m_popa1
    sub a0, a0, a1
    ld a1, v_c(s0)
    m_fdiv
    mv a1, a0
    ld a0, v_n(s0)
    sub a0, a0, a1
    m_setv v_tv1, v_pc1, p1Rb, p1b_3bw, v_k, p1b_end
p1b_3e:
    ld a0, v_d(s0)
    addi a0, a0, 7
    ld a1, v_c(s0)
    add a0, a0, a1
    ld a1, v_b(s0)
    m_clt
    m_setv v_tv1, v_pc1, p1Rb, p1b_3ew, v_b, p1b_3f
p1b_3f:
    ld a0, v_c(s0)
    ld a1, v_d(s0)
    mul a0, a0, a1
    sub a0, a0, a1
    m_push
    ld a0, v_n(s0)
    m_aget
    mv a1, a0
    m_ageto 24
    add a0, a0, a1
    ld a1, v_c(s0)
    add a0, a0, a1
    m_pop1
    sub a0, a0, a1
    m_setv v_tv1, v_pc1, p1Rb, p1b_3fw, v_c, p1b_end
p1b_end:
    li t0, 1
    sd t0, v_fin1(s0)
    j p1Eb

    # ----- branch c -----
p1c_1:
    ld a0, v_n(s0)
    ld a1, v_a(s0)
    mul a1, a0, a1
    ld a0, v_c(s0)
    m_ceq
    ld a1, v_a(s0)
    add a0, a0, a1
    li a1, 7
    m_fmod
    m_setv v_tv2, v_pc2, p1Rc, p1c_1w, v_k, p1c_2
p1c_2:
    li a0, 1
    m_setv v_tv2, v_pc2, p1Rc, p1c_2w, v_i4, p1c_3
p1c_3:
    ld a0, v_n(s0)
    ld a1, v_i4(s0)
    sub a0, a0, a1
    beqz a0, p1c_4
p1c_3a:
    ld a0, v_n(s0)
    ld a1, v_a(s0)
    mul a0, a0, a1
    m_setv v_tv2, v_pc2, p1Rc, p1c_3aw, v_b, p1c_3b
p1c_3b:
    ld a0, v_i4(s0)
    addi a0, a0, 1
    m_setv v_tv2, v_pc2, p1Rc, p1c_3bw, v_i4, p1c_3
p1c_4:
    m_ti_k v_ti2, 24
    ld a0, v_n(s0)
    ld a1, v_i1(s0)
    sub a0, a0, a1
    m_aget
    m_push
    ld a0, v_i1(s0)
    m_aget
    m_pop1
    sub a0, a0, a1
    ld a1, v_c(s0)
    mul a0, a0, a1
    m_seta v_tv2, v_ti2, v_pc2, p1Rc, p1c_4w, p1c_5
p1c_5:
    m_ti_var v_ti2, v_i1
    ld a0, v_i1(s0)
    addi a0, a0, 1
    m_aget
    ld a1, v_a(s0)
    sub a0, a0, a1
    m_push
    ld a0, v_i1(s0)
    ld a1, v_n(s0)
    sub a0, a0, a1
    m_aget
    m_popa1
    m_fmod
    m_seta v_tv2, v_ti2, v_pc2, p1Rc, p1c_5w, p1c_end
p1c_end:
    li t0, 1
    sd t0, v_fin2(s0)
    j p1Ec

p1_loop:
    m_turn v_fin2, 3, v_pc2, p1Sc, p1Rc, p1Ec
    m_turn v_fin1, 2, v_pc1, p1Sb, p1Rb, p1Eb
    m_turn v_fin0, 1, v_pc0, p1Sa, p1Ra, p1Ea
    m_chk p1_loop

l120_join:
    # if (LE(n, arr[i1]) - arr[i1+1])
    ld a0, v_i1(s0)
    m_aget
    mv a1, a0
    ld a0, v_n(s0)
    m_cle
    m_push
    ld a0, v_i1(s0)
    addi a0, a0, 1
    m_aget
    mv a1, a0
    m_pop0
    sub a0, a0, a1
    bnez a0, l188_else
    ld a0, v_c(s0)
    ld a1, v_b(s0)
    add a0, a0, a1
    bnez a0, l189_else
    ld a0, v_c(s0)
    ld a1, v_b(s0)
    call h1
    addi a0, a0, 1
    mv a1, a0
    li a0, 9
    m_fdiv
    sd a0, v_d(s0)
    j l188_join
l189_else:
    ld a0, v_c(s0)
    ld a1, v_b(s0)
    m_cne
    mv a1, a0
    ld a0, v_k(s0)
    m_clt
    ld a1, v_b(s0)
    add a0, a0, a1
    m_push
    ld a0, v_i1(s0)
    m_astore
    ld a0, v_i1(s0)
    m_aget
    ld a1, v_a(s0)
    sub a0, a0, a1
    m_push
    ld a0, v_i1(s0)
    m_astore
    j l188_join
l188_else:
    ld a0, v_d(s0)
    ld a1, v_i1(s0)
    m_cgt
    mv a1, a0
    ld a0, v_i1(s0)
    sub a0, a0, a1
    m_push
    ld a0, v_i1(s0)
    m_astore
    # ---------------- par 2 ----------------
    la t0, p2a_1
    sd t0, v_pc0(s0)
    la t0, p2b_1
    sd t0, v_pc1(s0)
    la t0, p2c_1
    sd t0, v_pc2(s0)
    sd zero, v_fin0(s0)
    sd zero, v_fin1(s0)
    sd zero, v_fin2(s0)
    j p2_loop

    # ----- branch a -----
p2a_1:
    li a0, 1
    m_setv v_tv0, v_pc0, p2Ra, p2a_1w, v_i5, p2a_2
p2a_2:
    ld a0, v_n(s0)
    ld a1, v_i5(s0)
    sub a0, a0, a1
    beqz a0, p2a_3
p2a_2a:
    ld a0, v_a(s0)
    li a1, 1
    m_cgt
    mv a1, a0
    m_ageto 0
    m_fdiv
    bnez a0, p2a_2e
p2a_2b:
    ld a0, v_a(s0)
    ld a1, v_b(s0)
    m_ceq
    m_setv v_tv0, v_pc0, p2Ra, p2a_2bw, v_a, p2a_2f
p2a_2e:
    ld a0, v_k(s0)
    ld a1, v_c(s0)
    call h1
    m_push
    ld a0, v_i5(s0)
    addi a0, a0, 1
    m_aget
    m_pop1
    add a0, a0, a1
    m_setv v_tv0, v_pc0, p2Ra, p2a_2ew, v_d, p2a_2f
p2a_2f:
    ld a0, v_n(s0)
    m_aget
    ld a1, v_c(s0)
    mul a0, a0, a1
    bnez a0, p2a_2h
p2a_2g:
    ld a0, v_b(s0)
    li a1, 7
    m_fmod
    m_setv v_tv0, v_pc0, p2Ra, p2a_2gw, v_b, p2a_2k
p2a_2h:
    ld a0, v_i5(s0)
    ld a1, v_n(s0)
    sub a0, a0, a1
    m_aget
    m_push
    ld a0, v_n(s0)
    ld a1, v_i5(s0)
    sub a0, a0, a1
    m_aget
    m_pop1
    add a0, a0, a1
    mv a1, a0
    li a0, 8
    sub a0, a0, a1
    m_setv v_tv0, v_pc0, p2Ra, p2a_2hw, v_b, p2a_2i
p2a_2i:
    ld a0, v_i5(s0)
    m_aget
    li a1, 7
    m_cgt
    mv a1, a0
    li a0, 8
    m_ceq
    ld a1, v_d(s0)
    ld t2, v_a(s0)
    add a1, a1, t2
    mul a0, a0, a1
    m_setv v_tv0, v_pc0, p2Ra, p2a_2iw, v_b, p2a_2k
p2a_2k:
    ld a0, v_i5(s0)
    addi a0, a0, 1
    m_setv v_tv0, v_pc0, p2Ra, p2a_2kw, v_i5, p2a_2
p2a_3:
    m_ti_var v_ti0, v_i1
    ld a0, v_c(s0)
    li a1, 9
    m_fdiv
    addi a0, a0, 6
    mv a1, a0
    ld a0, v_b(s0)
    ld t2, v_i1(s0)
    mul a0, a0, t2
    m_fdiv
    ld a1, v_n(s0)
    sub a0, a0, a1
    mv a1, a0
    ld a0, v_i1(s0)
    sub a0, a0, a1
    m_seta v_tv0, v_ti0, v_pc0, p2Ra, p2a_3w, p2a_4
p2a_4:
    ld a0, v_a(s0)
    ld a1, v_d(s0)
    mul a0, a0, a1
    ld a1, v_b(s0)
    ld t2, v_c(s0)
    add a1, a1, t2
    add a0, a0, a1
    bnez a0, p2a_4e
p2a_4a:
    ld a0, v_i1(s0)
    m_aget
    ld a1, v_k(s0)
    add a0, a0, a1
    ld a1, v_b(s0)
    mul a0, a0, a1
    mv a1, a0
    m_ageto 24
    sub a0, a0, a1
    ld a1, v_a(s0)
    mul a0, a0, a1
    ld a1, v_d(s0)
    mul a0, a0, a1
    m_setv v_tv0, v_pc0, p2Ra, p2a_4aw, v_a, p2a_4b
p2a_4b:
    ld a0, v_a(s0)
    li a1, 7
    m_fmod
    m_setv v_tv0, v_pc0, p2Ra, p2a_4bw, v_a, p2a_end
p2a_4e:
    ld a0, v_c(s0)
    li a1, 7
    m_fmod
    m_setv v_tv0, v_pc0, p2Ra, p2a_4ew, v_c, p2a_4f
p2a_4f:
    m_ageto 0
    ld a1, v_b(s0)
    sub a0, a0, a1
    m_setv v_tv0, v_pc0, p2Ra, p2a_4fw, v_b, p2a_4g
p2a_4g:
    li a0, 5
    li a1, 9
    m_fdiv
    mv a1, a0
    li a0, 11
    m_fmod
    m_setv v_tv0, v_pc0, p2Ra, p2a_4gw, v_c, p2a_end
p2a_end:
    li t0, 1
    sd t0, v_fin0(s0)
    j p2Ea

    # ----- branch b -----
p2b_1:
    ld a0, v_a(s0)
    li a1, 13
    m_fmod
    m_setv v_tv1, v_pc1, p2Rb, p2b_1w, v_a, p2b_2
p2b_2:
    li a0, 1
    m_setv v_tv1, v_pc1, p2Rb, p2b_2w, v_i6, p2b_3
p2b_3:
    ld a0, v_n(s0)
    ld a1, v_i6(s0)
    sub a0, a0, a1
    beqz a0, p2b_4
p2b_3a:
    ld a0, v_n(s0)
    ld a1, v_i6(s0)
    sub a0, a0, a1
    m_aget
    mv a1, a0
    li a0, 6
    m_clt
    mv a1, a0
    li a0, 23
    m_fmod
    m_setv v_tv1, v_pc1, p2Rb, p2b_3aw, v_a, p2b_3b
p2b_3b:
    ld a0, v_i6(s0)
    addi a0, a0, 1
    m_setv v_tv1, v_pc1, p2Rb, p2b_3bw, v_i6, p2b_3
p2b_4:
    m_ti_var v_ti1, v_i1
    ld a0, v_i1(s0)
    ld a1, v_b(s0)
    add a0, a0, a1
    ld a1, v_c(s0)
    m_cgt
    mv a1, a0
    ld a0, v_d(s0)
    sub a0, a0, a1
    m_seta v_tv1, v_ti1, v_pc1, p2Rb, p2b_4w, p2b_5
p2b_5:
    m_ti_k v_ti1, 8
    ld a0, v_c(s0)
    ld a1, v_i1(s0)
    m_ceq
    mv a1, a0
    ld a0, v_i1(s0)
    m_aget
    mul a0, a0, a1
    ld a1, v_n(s0)
    m_fdiv
    ld a1, v_n(s0)
    add a0, a0, a1
    ld a1, v_d(s0)
    add a0, a0, a1
    m_seta v_tv1, v_ti1, v_pc1, p2Rb, p2b_5w, p2b_end
p2b_end:
    li t0, 1
    sd t0, v_fin1(s0)
    j p2Eb

    # ----- branch c -----
p2c_1:
    ld a0, v_i1(s0)
    ld a1, v_a(s0)
    m_fdiv
    mv a1, a0
    li a0, 7
    m_fmod
    m_setv v_tv2, v_pc2, p2Rc, p2c_1w, v_k, p2c_2
p2c_2:
    li a0, 1
    m_setv v_tv2, v_pc2, p2Rc, p2c_2w, v_i7, p2c_3
p2c_3:
    ld a0, v_n(s0)
    ld a1, v_i7(s0)
    sub a0, a0, a1
    beqz a0, p2c_4
p2c_3a:
    li a0, 3
    ld a1, v_c(s0)
    m_clt
    ld a1, v_d(s0)
    add a1, a0, a1
    ld a0, v_i7(s0)
    addi a0, a0, 1
    m_aget
    m_cne
    bnez a0, p2c_3e
p2c_3b:
    ld a0, v_k(s0)
    li a1, 17
    m_fmod
    m_setv v_tv2, v_pc2, p2Rc, p2c_3bw, v_k, p2c_3f
p2c_3e:
    m_ti_k v_ti2, 24
    ld a0, v_c(s0)
    addi a0, a0, 5
    m_seta v_tv2, v_ti2, v_pc2, p2Rc, p2c_3ew, p2c_3g
p2c_3g:
    m_ti_var v_ti2, v_i7
    ld a0, v_i7(s0)
    addi a0, a0, 1
    m_aget
    addi a0, a0, 5
    m_seta v_tv2, v_ti2, v_pc2, p2Rc, p2c_3gw, p2c_3f
p2c_3f:
    m_ti_var v_ti2, v_i7
    ld a0, v_k(s0)
    ld a1, v_a(s0)
    m_cle
    m_push
    ld a0, v_c(s0)
    addi a0, a0, -2
    ld a1, v_d(s0)
    add a0, a0, a1
    m_popa1
    m_cgt
    m_seta v_tv2, v_ti2, v_pc2, p2Rc, p2c_3fw, p2c_3k
p2c_3k:
    ld a0, v_i7(s0)
    addi a0, a0, 1
    m_setv v_tv2, v_pc2, p2Rc, p2c_3kw, v_i7, p2c_3
p2c_4:
    ld a0, v_n(s0)
    m_aget
    mv a1, a0
    li a0, 7
    m_cgt
    mv a1, a0
    ld a0, v_a(s0)
    m_ceq
    li t2, 4
    sub a1, t2, a0
    ld a0, v_k(s0)
    m_ceq
    m_setv v_tv2, v_pc2, p2Rc, p2c_4w, v_b, p2c_end
p2c_end:
    li t0, 1
    sd t0, v_fin2(s0)
    j p2Ec

p2_loop:
    m_turn v_fin2, 3, v_pc2, p2Sc, p2Rc, p2Ec
    m_turn v_fin1, 2, v_pc1, p2Sb, p2Rb, p2Eb
    m_turn v_fin0, 1, v_pc0, p2Sa, p2Ra, p2Ea
    m_chk p2_loop

l188_join:
    ld a0, v_i1(s0)
    addi a0, a0, 1
    sd a0, v_i1(s0)
    j w1_head
w1_exit:
    j main_join

main_else:
    # ---------------- par 3 ----------------
    la t0, p3a_1
    sd t0, v_pc0(s0)
    la t0, p3b_1
    sd t0, v_pc1(s0)
    la t0, p3c_1
    sd t0, v_pc2(s0)
    sd zero, v_fin0(s0)
    sd zero, v_fin1(s0)
    sd zero, v_fin2(s0)
    j p3_loop

    # ----- branch a -----
p3a_1:
    li a0, 1
    m_setv v_tv0, v_pc0, p3Ra, p3a_1w, v_i8, p3a_2
p3a_2:
    ld a0, v_i8(s0)
    ld a1, v_n(s0)
    sub a0, a0, a1
    beqz a0, p3a_3
p3a_2a:
    ld a0, v_i8(s0)
    addi a0, a0, 1
    m_aget
    li a1, 3
    mul a0, a0, a1
    m_setv v_tv0, v_pc0, p3Ra, p3a_2aw, v_k, p3a_2b
p3a_2b:
    ld a0, v_i8(s0)
    addi a0, a0, 1
    m_setv v_tv0, v_pc0, p3Ra, p3a_2bw, v_i8, p3a_2
p3a_3:
    ld a0, v_k(s0)
    li a1, 23
    m_fmod
    m_setv v_tv0, v_pc0, p3Ra, p3a_3w, v_k, p3a_end
p3a_end:
    li t0, 1
    sd t0, v_fin0(s0)
    j p3Ea

    # ----- branch b -----
p3b_1:
    ld a0, v_n(s0)
    m_aget
    ld a1, v_a(s0)
    m_cgt
    m_setv v_tv1, v_pc1, p3Rb, p3b_1w, v_d, p3b_2
p3b_2:
    li a0, 1
    m_setv v_tv1, v_pc1, p3Rb, p3b_2w, v_i9, p3b_3
p3b_3:
    ld a0, v_n(s0)
    ld a1, v_i9(s0)
    sub a0, a0, a1
    beqz a0, p3b_4
p3b_3a:
    ld a0, v_i9(s0)
    addi a0, a0, 9
    ld a1, v_n(s0)
    add a0, a0, a1
    bnez a0, p3b_3e
p3b_3b:
    ld a0, v_d(s0)
    li a1, 4
    m_fmod
    mv a1, a0
    ld a0, v_n(s0)
    m_aget
    m_fmod
    m_push
    ld a0, v_i9(s0)
    ld a1, v_c(s0)
    sub a0, a0, a1
    mv a1, a0
    m_pop0
    sub a0, a0, a1
    m_push
    ld a0, v_i9(s0)
    addi a0, a0, 1
    m_aget
    mv a1, a0
    m_pop0
    mul a0, a0, a1
    ld t2, v_c(s0)
    sub a1, t2, a0
    ld a0, v_n(s0)
    ld t2, v_i9(s0)
    sub a0, a0, t2
    m_aget
    m_ceq
    m_setv v_tv1, v_pc1, p3Rb, p3b_3bw, v_c, p3b_3k
p3b_3e:
    m_ti_var v_ti1, v_i9
    ld a0, v_i9(s0)
    addi a0, a0, 6
    mv a1, a0
    ld a0, v_b(s0)
    sub a0, a0, a1
    m_seta v_tv1, v_ti1, v_pc1, p3Rb, p3b_3ew, p3b_3k
p3b_3k:
    ld a0, v_i9(s0)
    addi a0, a0, 1
    m_setv v_tv1, v_pc1, p3Rb, p3b_3kw, v_i9, p3b_3
p3b_4:
    ld a0, v_c(s0)
    li a1, 2
    m_ceq
    ld a1, v_n(s0)
    sub a0, a0, a1
    li a1, 13
    m_fmod
    m_setv v_tv1, v_pc1, p3Rb, p3b_4w, v_a, p3b_end
p3b_end:
    li t0, 1
    sd t0, v_fin1(s0)
    j p3Eb

    # ----- branch c -----
p3c_1:
    li a0, 1
    m_setv v_tv2, v_pc2, p3Rc, p3c_1w, v_i10, p3c_2
p3c_2:
    ld a0, v_i10(s0)
    ld a1, v_n(s0)
    sub a0, a0, a1
    beqz a0, p3c_3
p3c_2a:
    m_ageto 24
    mv a1, a0
    ld a0, v_n(s0)
    sub a0, a0, a1
    ld a1, v_k(s0)
    sub a0, a0, a1
    li a1, 13
    m_fmod
    m_setv v_tv2, v_pc2, p3Rc, p3c_2aw, v_b, p3c_2b
p3c_2b:
    ld a0, v_i10(s0)
    addi a0, a0, 1
    m_setv v_tv2, v_pc2, p3Rc, p3c_2bw, v_i10, p3c_2
p3c_3:
    ld a0, v_k(s0)
    ld a1, v_c(s0)
    sub a0, a0, a1
    ld a1, v_n(s0)
    sub a0, a0, a1
    li a1, 17
    m_fmod
    m_setv v_tv2, v_pc2, p3Rc, p3c_3w, v_b, p3c_4
p3c_4:
    ld a0, v_d(s0)
    li a1, 7
    mul a0, a0, a1
    mv a1, a0
    li a0, 7
    sub a0, a0, a1
    bnez a0, p3c_4e
p3c_4a:
    ld a0, v_n(s0)
    m_aget
    ld a1, v_d(s0)
    add a0, a0, a1
    add a0, a0, a1
    ld a1, v_k(s0)
    add a0, a0, a1
    m_push
    li a0, 2
    ld a1, v_d(s0)
    m_ceq
    addi a0, a0, 3
    mv a1, a0
    m_pop0
    m_ceq
    m_push
    m_ageto 0
    li a1, 8
    m_fmod
    m_pop1
    m_cgt
    addi a0, a0, -7
    m_setv v_tv2, v_pc2, p3Rc, p3c_4aw, v_b, p3c_end
p3c_4e:
    m_ti_k v_ti2, 8
    ld a0, v_b(s0)
    addi a0, a0, -6
    m_seta v_tv2, v_ti2, v_pc2, p3Rc, p3c_4ew, p3c_4f
p3c_4f:
    ld a0, v_b(s0)
    addi a0, a0, -8
    ld a1, v_d(s0)
    add a0, a0, a1
    m_setv v_tv2, v_pc2, p3Rc, p3c_4fw, v_d, p3c_4g
p3c_4g:
    ld a0, v_k(s0)
    ld a1, v_d(s0)
    add a0, a0, a1
    ld t2, v_c(s0)
    sub a1, t2, a0
    ld a0, v_n(s0)
    m_aget
    m_cne
    m_setv v_tv2, v_pc2, p3Rc, p3c_4gw, v_d, p3c_end
p3c_end:
    li t0, 1
    sd t0, v_fin2(s0)
    j p3Ec

p3_loop:
    m_turn v_fin2, 3, v_pc2, p3Sc, p3Rc, p3Ec
    m_turn v_fin1, 2, v_pc1, p3Sb, p3Rb, p3Eb
    m_turn v_fin0, 1, v_pc0, p3Sa, p3Ra, p3Ea
    m_chk p3_loop

main_join:
    sd zero, v_s(s0)
    li t0, 1
    sd t0, v_q(s0)
tail_head:
    ld a0, v_n(s0)
    addi a0, a0, 1
    ld a1, v_q(s0)
    sub a0, a0, a1
    beqz a0, tail_exit
    ld a0, v_q(s0)
    m_aget
    mv a1, a0
    ld a0, v_s(s0)
    li t2, 3
    mul a0, a0, t2
    add a0, a0, a1
    sd a0, v_s(s0)
    ld a0, v_q(s0)
    addi a0, a0, 1
    sd a0, v_q(s0)
    j tail_head
tail_exit:
    ld a0, v_a(s0)
    ld a1, v_d(s0)
    m_cgt
    ld a1, v_s(s0)
    add a0, a0, a1
    mv sp, s0
    ld ra, 264(sp)
    ld s0, 256(sp)
    addi sp, sp, 272
    ret
