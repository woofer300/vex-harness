    .text
    .globl solve

.equ V_ARR, 0
.equ V_N, 8
.equ V_K, 16
.equ V_A, 24
.equ V_B, 32
.equ V_C, 40
.equ V_D, 48
.equ V_I1, 56
.equ V_I2, 64
.equ V_I3, 72
.equ V_I4, 80
.equ V_S, 88
.equ V_Q, 96
.equ P1B1_PC, 104
.equ P1B1_FIN, 112
.equ P1B1_TI, 120
.equ P1B1_TV, 128
.equ P1B2_PC, 136
.equ P1B2_FIN, 144
.equ P1B2_TI, 152
.equ P1B2_TV, 160
.equ P2A_PC, 168
.equ P2A_FIN, 176
.equ P2A_TI, 184
.equ P2A_TV, 192
.equ P2B_PC, 200
.equ P2B_FIN, 208
.equ P2B_TI, 216
.equ P2B_TV, 224
.equ SAVE_RA, 232
.equ SAVE_S0, 240
.equ SAVE_S1, 248
.equ FRAME, 256

.macro PUSH r
    addi sp, sp, -16
    sd \r, 0(sp)
.endm

.macro POP r
    ld \r, 0(sp)
    addi sp, sp, 16
.endm

# rd = arr[ridx] (1-indexed read); clobbers t6
.macro LDARR rd, ridx
    addi \rd, \ridx, -1
    slli \rd, \rd, 3
    ld t6, V_ARR(s0)
    add \rd, \rd, t6
    ld \rd, 0(\rd)
.endm

# arr[ridx] = rval (0-indexed write); clobbers t5, t6
.macro STARR rval, ridx
    slli t5, \ridx, 3
    ld t6, V_ARR(s0)
    add t5, t5, t6
    sd \rval, 0(t5)
.endm

.macro SETPC slot, val
    li t0, \val
    sd t0, \slot(s0)
.endm

.macro D lbl
    beqz t0, \lbl
    addi t0, t0, -1
.endm

.macro WVAR tv, var, pcslot, nextpc, okl
    ld t1, \tv(s0)
    sd t1, \var(s0)
    li t0, \nextpc
    sd t0, \pcslot(s0)
    j \okl
.endm

.macro WARR tv, ti, pcslot, nextpc, okl
    ld t1, \tv(s0)
    ld t2, \ti(s0)
    STARR t1, t2
    li t0, \nextpc
    sd t0, \pcslot(s0)
    j \okl
.endm

# ---------------------------------------------------------------
fn_h1:
    li t0, 6
    sub t0, t0, a0
    slt t1, t0, a1
    xori t1, t1, 1
    slt t2, a0, t1
    xori t2, t2, 1
    addi t2, t2, 7
    li t3, 3
    sub t3, t3, t2
    sub t3, a1, t3
    add t4, a1, a1
    li t5, 5
    sub t4, t5, t4
    bnez t4, h1_else
    sub t3, t3, a1
    j h1_end
h1_else:
    add t4, t3, a1
    slt t4, t3, t4
    xori t4, t4, 1
    add t5, a0, t4
    sub t5, t5, a1
    addi t3, t5, 7
h1_end:
    xor t4, a0, t3
    snez t4, t4
    sub t5, t3, t4
    sub a0, t5, t3
    ret

fn_h2:
    mul t0, a0, a1
    xor t0, a1, t0
    snez a0, t0
    ret

vex_div:
    div t0, a0, a1
    rem t1, a0, a1
    beqz t1, vd_ok
    xor t2, t1, a1
    bgez t2, vd_ok
    addi t0, t0, -1
vd_ok:
    mv a0, t0
    ret

vex_mod:
    rem t1, a0, a1
    beqz t1, vm_ok
    xor t2, t1, a1
    bgez t2, vm_ok
    add t1, t1, a1
vm_ok:
    mv a0, t1
    ret

# ---------------------------------------------------------------
solve:
    addi sp, sp, -FRAME
    sd ra, SAVE_RA(sp)
    sd s0, SAVE_S0(sp)
    sd s1, SAVE_S1(sp)
    mv s0, sp
    sd a0, V_ARR(s0)
    sd a1, V_N(s0)
    sd a2, V_K(s0)

    # a = k + (1 - k)
    li t0, 1
    ld t1, V_K(s0)
    sub t0, t0, t1
    add t0, t1, t0
    sd t0, V_A(s0)

    # b = n + ((n + k) * arr[4])
    ld t0, V_N(s0)
    ld t1, V_K(s0)
    add t1, t0, t1
    ld t2, V_ARR(s0)
    ld t2, 24(t2)
    mul t1, t1, t2
    add t0, t0, t1
    sd t0, V_B(s0)

    # c = U + (5 + (V + 1))
    ld t0, V_A(s0)
    ld t1, V_N(s0)
    LDARR t2, t1
    ld t3, V_K(s0)
    slt t4, t2, t0
    xori t4, t4, 1
    add t5, t3, t2
    slt t5, t5, t4
    xori t5, t5, 1
    addi t5, t5, 1
    addi t5, t5, 5
    addi t4, t0, 5
    slt t4, t4, t0
    xori t4, t4, 1
    add t4, t4, t5
    sd t4, V_C(s0)

    # d = 0
    sd zero, V_D(s0)

    # if (b + (d <= 8))
    ld t0, V_D(s0)
    li t1, 8
    slt t1, t1, t0
    ld t2, V_B(s0)
    add t2, t2, t1
    bnez t2, outer_else

# ----------------- then branch: par #1 (normal order) -----------------
outer_then:
    sd zero, P1B1_PC(s0)
    sd zero, P1B1_FIN(s0)
    sd zero, P1B2_PC(s0)
    sd zero, P1B2_FIN(s0)
par1_loop:
    ld t0, P1B1_FIN(s0)
    bnez t0, par1_b2
    jal ra, p1b1_step
    bnez a0, par1_b2
    li t0, 1
    sd t0, P1B1_FIN(s0)
par1_b2:
    ld t0, P1B2_FIN(s0)
    bnez t0, par1_chk
    li s1, 2
par1_b2_loop:
    jal ra, p1b2_step
    beqz a0, par1_b2_fin
    addi s1, s1, -1
    bnez s1, par1_b2_loop
    j par1_chk
par1_b2_fin:
    li t0, 1
    sd t0, P1B2_FIN(s0)
par1_chk:
    ld t0, P1B1_FIN(s0)
    ld t1, P1B2_FIN(s0)
    and t0, t0, t1
    beqz t0, par1_loop

    # arr[2] = arr[4] % ((Q % d) < d ? 0 : 1)
    ld t0, V_ARR(s0)
    ld t0, 0(t0)
    addi t0, t0, -17
    ld t1, V_D(s0)
    mv a0, t0
    mv a1, t1
    jal ra, vex_mod
    ld t1, V_D(s0)
    slt a1, a0, t1
    xori a1, a1, 1
    ld t0, V_ARR(s0)
    ld a0, 24(t0)
    jal ra, vex_mod
    ld t0, V_ARR(s0)
    sd a0, 16(t0)
    j after_outer

# ----------------- else branch -----------------
outer_else:
    ld t0, V_N(s0)
    ld t1, V_D(s0)
    add t0, t0, t1
    bnez t0, oe_else2
    # c = 7 * (arr[n] < d)
    ld t0, V_N(s0)
    LDARR t2, t0
    ld t1, V_D(s0)
    slt t1, t2, t1
    li t3, 7
    mul t1, t3, t1
    sd t1, V_C(s0)
    # k = (5 == ((a*n) - c))
    ld t0, V_A(s0)
    ld t1, V_N(s0)
    mul t0, t0, t1
    ld t1, V_C(s0)
    sub t0, t0, t1
    li t1, 5
    xor t0, t0, t1
    seqz t0, t0
    sd t0, V_K(s0)
    j oe_after

oe_else2:
    ld t0, V_ARR(s0)
    ld t0, 0(t0)
    ld t1, V_C(s0)
    slt t2, t0, t1
    xori t2, t2, 1
    add t2, t1, t2
    bnez t2, oe_else3
    # arr[1] = 6 - d
    ld t0, V_D(s0)
    li t1, 6
    sub t1, t1, t0
    ld t2, V_ARR(s0)
    sd t1, 8(t2)
    # c = k % ((1 < arr[n]*a) ? 0 : 1)
    ld t0, V_N(s0)
    LDARR t2, t0
    ld t1, V_A(s0)
    mul t2, t2, t1
    li t3, 1
    slt t2, t3, t2
    xori a1, t2, 1
    ld a0, V_K(s0)
    jal ra, vex_mod
    sd a0, V_C(s0)
    j oe_after

oe_else3:
    # d = ((d + k) * c) + a
    ld t0, V_D(s0)
    ld t1, V_K(s0)
    add t0, t0, t1
    ld t1, V_C(s0)
    mul t0, t0, t1
    ld t1, V_A(s0)
    add t0, t0, t1
    sd t0, V_D(s0)
    # R = (a + (13 - d)) / a
    li t1, 13
    sub t1, t1, t0
    ld t2, V_A(s0)
    add a0, t2, t1
    mv a1, t2
    jal ra, vex_div
    # a = 2 + (arr[4] + (c * R))
    ld t1, V_C(s0)
    mul a0, t1, a0
    ld t2, V_ARR(s0)
    ld t2, 24(t2)
    add a0, t2, a0
    addi a0, a0, 2
    sd a0, V_A(s0)

oe_after:
    # b = b - ((n == k) ? 0 : 1)
    ld t0, V_N(s0)
    ld t1, V_K(s0)
    xor t0, t0, t1
    snez t0, t0
    ld t1, V_B(s0)
    sub t1, t1, t0
    sd t1, V_B(s0)

    # par #2 (reverse order: second branch first)
    sd zero, P2A_PC(s0)
    sd zero, P2A_FIN(s0)
    sd zero, P2B_PC(s0)
    sd zero, P2B_FIN(s0)
par2_loop:
    ld t0, P2B_FIN(s0)
    bnez t0, par2_a
    li s1, 2
par2_b_loop:
    jal ra, p2b_step
    beqz a0, par2_b_fin
    addi s1, s1, -1
    bnez s1, par2_b_loop
    j par2_a
par2_b_fin:
    li t0, 1
    sd t0, P2B_FIN(s0)
par2_a:
    ld t0, P2A_FIN(s0)
    bnez t0, par2_chk
    jal ra, p2a_step
    bnez a0, par2_chk
    li t0, 1
    sd t0, P2A_FIN(s0)
par2_chk:
    ld t0, P2A_FIN(s0)
    ld t1, P2B_FIN(s0)
    and t0, t0, t1
    beqz t0, par2_loop

after_outer:
    sd zero, V_S(s0)
    li t0, 1
    sd t0, V_Q(s0)
final_loop:
    ld t0, V_N(s0)
    addi t0, t0, 1
    ld t1, V_Q(s0)
    sub t0, t0, t1
    beqz t0, final_done
    LDARR t2, t1
    ld t3, V_S(s0)
    li t4, 3
    mul t3, t3, t4
    add t3, t3, t2
    sd t3, V_S(s0)
    addi t1, t1, 1
    sd t1, V_Q(s0)
    j final_loop
final_done:
    ld t0, V_S(s0)
    ld t1, V_C(s0)
    ld t2, V_D(s0)
    ld t3, V_K(s0)
    mul t2, t2, t3
    add t1, t1, t2
    add a0, t0, t1
    mv sp, s0
    ld ra, SAVE_RA(sp)
    ld s1, SAVE_S1(sp)
    ld s0, SAVE_S0(sp)
    addi sp, sp, FRAME
    ret

# ===============================================================
# par #1, branch 1
# ===============================================================
p1b1_step:
    addi sp, sp, -16
    sd ra, 8(sp)
    ld t0, P1B1_PC(s0)
    D p1b1_n0
    D p1b1_n1
    D p1b1_n2
    D p1b1_n3
    D p1b1_n4
    D p1b1_n5
    D p1b1_n6
    D p1b1_n7
    D p1b1_n8
    D p1b1_n9
    D p1b1_n10
    D p1b1_n11
    D p1b1_n12
    D p1b1_n13
    D p1b1_n14
    D p1b1_n15
    D p1b1_n16
    D p1b1_n17
    D p1b1_n18
    D p1b1_n19
    D p1b1_n20
    D p1b1_n21
    D p1b1_n22
    D p1b1_n23
    D p1b1_n24
    D p1b1_n25
    D p1b1_n26
    j p1b1_end
p1b1_ok:
    li a0, 1
p1b1_x:
    ld ra, 8(sp)
    addi sp, sp, 16
    ret
p1b1_end:
    li a0, 0
    j p1b1_x

p1b1_n0:
    ld t1, V_B(s0)
    ld t2, V_N(s0)
    mul t1, t1, t2
    sd t1, P1B1_TV(s0)
    li t1, 3
    sd t1, P1B1_TI(s0)
    SETPC P1B1_PC, 1
    j p1b1_ok
p1b1_n1:
    WARR P1B1_TV, P1B1_TI, P1B1_PC, 2, p1b1_ok
p1b1_n2:
    li t1, 1
    sd t1, P1B1_TV(s0)
    SETPC P1B1_PC, 3
    j p1b1_ok
p1b1_n3:
    WVAR P1B1_TV, V_I1, P1B1_PC, 4, p1b1_ok
p1b1_n4:
    ld t1, V_N(s0)
    ld t2, V_I1(s0)
    sub t1, t1, t2
    beqz t1, p1b1_n16
p1b1_n5:
    ld t1, V_A(s0)
    li t2, 7
    mul t1, t1, t2
    addi t1, t1, -20
    ld t2, V_K(s0)
    sub t1, t2, t1
    sd t1, P1B1_TV(s0)
    SETPC P1B1_PC, 6
    j p1b1_ok
p1b1_n6:
    WVAR P1B1_TV, V_A, P1B1_PC, 7, p1b1_ok
p1b1_n7:
    ld t1, V_D(s0)
    ld t2, V_K(s0)
    sub t1, t1, t2
    bnez t1, p1b1_n12
p1b1_n8:
    ld t1, V_I1(s0)
    LDARR t2, t1
    add t2, t2, t1
    ld t3, V_K(s0)
    xor t2, t2, t3
    snez t2, t2
    li t3, 6
    sub t3, t3, t2
    sd t3, P1B1_TV(s0)
    SETPC P1B1_PC, 9
    j p1b1_ok
p1b1_n9:
    WVAR P1B1_TV, V_A, P1B1_PC, 10, p1b1_ok
p1b1_n10:
    ld a0, V_N(s0)
    ld a1, V_B(s0)
    jal ra, fn_h1
    ld t1, V_C(s0)
    sub a0, a0, t1
    ld t1, V_I1(s0)
    slli t1, t1, 3
    ld t2, V_ARR(s0)
    add t1, t1, t2
    ld t1, 0(t1)
    add a0, t1, a0
    sd a0, P1B1_TV(s0)
    SETPC P1B1_PC, 11
    j p1b1_ok
p1b1_n11:
    WVAR P1B1_TV, V_B, P1B1_PC, 14, p1b1_ok
p1b1_n12:
    ld t0, V_I1(s0)
    LDARR t1, t0
    ld t2, V_C(s0)
    slt t3, t2, t1
    xori t3, t3, 1
    ld t0, V_N(s0)
    LDARR t1, t0
    sub t4, t2, t1
    ld t0, V_K(s0)
    ld t1, V_D(s0)
    slt t5, t0, t1
    xori t5, t5, 1
    sub t4, t4, t5
    slt t3, t3, t4
    xori t3, t3, 1
    sd t3, P1B1_TV(s0)
    SETPC P1B1_PC, 13
    j p1b1_ok
p1b1_n13:
    WVAR P1B1_TV, V_A, P1B1_PC, 14, p1b1_ok
p1b1_n14:
    ld t1, V_I1(s0)
    addi t1, t1, 1
    sd t1, P1B1_TV(s0)
    SETPC P1B1_PC, 15
    j p1b1_ok
p1b1_n15:
    WVAR P1B1_TV, V_I1, P1B1_PC, 4, p1b1_ok
p1b1_n16:
    ld t1, V_N(s0)
    ld t2, V_A(s0)
    mul t1, t1, t2
    slt t1, t1, t2
    xori t1, t1, 1
    li t3, 1
    sub t3, t3, t1
    sd t3, P1B1_TV(s0)
    SETPC P1B1_PC, 17
    j p1b1_ok
p1b1_n17:
    WVAR P1B1_TV, V_D, P1B1_PC, 18, p1b1_ok
p1b1_n18:
    ld t0, V_A(s0)
    ld t1, V_C(s0)
    addi t1, t1, 8
    slt t2, t0, t1
    xori t2, t2, 1
    ld t0, V_N(s0)
    LDARR t3, t0
    mul t2, t3, t2
    li t3, 3
    mul t2, t3, t2
    bnez t2, p1b1_n23
p1b1_n19:
    ld a0, V_N(s0)
    mv a1, a0
    jal ra, fn_h1
    ld t1, V_N(s0)
    add t1, t1, a0
    ld t2, V_B(s0)
    ld t3, V_C(s0)
    sub t2, t2, t3
    xor t2, t3, t2
    snez t2, t2
    mv a0, t1
    mv a1, t2
    jal ra, vex_div
    sd a0, P1B1_TV(s0)
    SETPC P1B1_PC, 20
    j p1b1_ok
p1b1_n20:
    WVAR P1B1_TV, V_A, P1B1_PC, 21, p1b1_ok
p1b1_n21:
    ld a0, V_K(s0)
    li a1, 11
    jal ra, vex_mod
    sd a0, P1B1_TV(s0)
    SETPC P1B1_PC, 22
    j p1b1_ok
p1b1_n22:
    WVAR P1B1_TV, V_K, P1B1_PC, 26, p1b1_ok
p1b1_n23:
    ld t0, V_A(s0)
    ld t1, V_N(s0)
    add t2, t0, t1
    ld t3, V_C(s0)
    sub t2, t2, t3
    xor t2, t2, t0
    snez t2, t2
    sub t2, t1, t2
    sub t2, t3, t2
    sd t2, P1B1_TV(s0)
    li t1, 2
    sd t1, P1B1_TI(s0)
    SETPC P1B1_PC, 24
    j p1b1_ok
p1b1_n24:
    WARR P1B1_TV, P1B1_TI, P1B1_PC, 25, p1b1_ok
p1b1_n25:
    ld t0, V_N(s0)
    LDARR a0, t0
    mv a1, t0
    jal ra, vex_mod
    mv a1, a0
    ld a0, V_K(s0)
    jal ra, vex_div
    ld t1, V_ARR(s0)
    ld t1, 16(t1)
    slt t2, t1, a0
    xori t2, t2, 1
    ld t0, V_ARR(s0)
    ld t0, 0(t0)
    ld t1, V_N(s0)
    sub t0, t1, t0
    ld t1, V_D(s0)
    slt t1, t1, t0
    xori t1, t1, 1
    sub a1, t1, t2
    ld a0, V_C(s0)
    jal ra, vex_div
    sd a0, P1B1_TV(s0)
    li t1, 3
    sd t1, P1B1_TI(s0)
    SETPC P1B1_PC, 26
    j p1b1_ok
p1b1_n26:
    ld t1, P1B1_TV(s0)
    ld t2, P1B1_TI(s0)
    STARR t1, t2
    SETPC P1B1_PC, 27
    j p1b1_ok

# ===============================================================
# par #1, branch 2
# ===============================================================
p1b2_step:
    addi sp, sp, -16
    sd ra, 8(sp)
    ld t0, P1B2_PC(s0)
    D p1b2_n0
    D p1b2_n1
    D p1b2_n2
    D p1b2_n3
    D p1b2_n4
    D p1b2_n5
    D p1b2_n6
    D p1b2_n7
    D p1b2_n8
    D p1b2_n9
    D p1b2_n10
    D p1b2_n11
    D p1b2_n12
    D p1b2_n13
    D p1b2_n14
    D p1b2_n15
    D p1b2_n16
    D p1b2_n17
    D p1b2_n18
    D p1b2_n19
    D p1b2_n20
    D p1b2_n21
    j p1b2_end
p1b2_ok:
    li a0, 1
p1b2_x:
    ld ra, 8(sp)
    addi sp, sp, 16
    ret
p1b2_end:
    li a0, 0
    j p1b2_x

p1b2_n0:
    li t1, 1
    sd t1, P1B2_TV(s0)
    SETPC P1B2_PC, 1
    j p1b2_ok
p1b2_n1:
    WVAR P1B2_TV, V_I2, P1B2_PC, 2, p1b2_ok
p1b2_n2:
    ld t1, V_I2(s0)
    ld t2, V_N(s0)
    sub t1, t1, t2
    beqz t1, p1b2_n18
p1b2_n3:
    ld t1, V_N(s0)
    ld t2, V_D(s0)
    xor t1, t1, t2
    seqz t1, t1
    bnez t1, p1b2_n8
p1b2_n4:
    ld t1, V_I2(s0)
    addi t1, t1, -7
    sd t1, P1B2_TV(s0)
    SETPC P1B2_PC, 5
    j p1b2_ok
p1b2_n5:
    WVAR P1B2_TV, V_B, P1B2_PC, 6, p1b2_ok
p1b2_n6:
    ld t0, V_K(s0)
    li t1, 8
    slt t1, t1, t0
    xori t1, t1, 1
    addi t1, t1, -8
    ld t2, V_N(s0)
    ld t3, V_I2(s0)
    sub t2, t2, t3
    LDARR t4, t2
    mul t1, t1, t4
    sd t1, P1B2_TV(s0)
    SETPC P1B2_PC, 7
    j p1b2_ok
p1b2_n7:
    WVAR P1B2_TV, V_D, P1B2_PC, 14, p1b2_ok
p1b2_n8:
    ld a0, V_D(s0)
    li a1, 23
    jal ra, vex_mod
    sd a0, P1B2_TV(s0)
    SETPC P1B2_PC, 9
    j p1b2_ok
p1b2_n9:
    WVAR P1B2_TV, V_D, P1B2_PC, 10, p1b2_ok
p1b2_n10:
    li t1, 4
    ld t2, V_N(s0)
    sub t1, t1, t2
    ld t2, V_K(s0)
    sub t1, t2, t1
    sd t1, P1B2_TV(s0)
    ld t1, V_I2(s0)
    sd t1, P1B2_TI(s0)
    SETPC P1B2_PC, 11
    j p1b2_ok
p1b2_n11:
    WARR P1B2_TV, P1B2_TI, P1B2_PC, 12, p1b2_ok
p1b2_n12:
    ld t0, V_N(s0)
    LDARR a1, t0
    ld a0, V_A(s0)
    jal ra, vex_div
    sd a0, P1B2_TV(s0)
    ld t1, V_I2(s0)
    sd t1, P1B2_TI(s0)
    SETPC P1B2_PC, 13
    j p1b2_ok
p1b2_n13:
    WARR P1B2_TV, P1B2_TI, P1B2_PC, 14, p1b2_ok
p1b2_n14:
    ld t0, V_I2(s0)
    slli t0, t0, 3
    ld t1, V_ARR(s0)
    add t0, t0, t1
    ld t0, 0(t0)
    ld t1, V_D(s0)
    ld t2, V_A(s0)
    sub t1, t1, t2
    add a0, t1, t0
    li a1, 7
    jal ra, vex_mod
    sd a0, P1B2_TV(s0)
    SETPC P1B2_PC, 15
    j p1b2_ok
p1b2_n15:
    WVAR P1B2_TV, V_C, P1B2_PC, 16, p1b2_ok
p1b2_n16:
    ld t1, V_I2(s0)
    addi t1, t1, 1
    sd t1, P1B2_TV(s0)
    SETPC P1B2_PC, 17
    j p1b2_ok
p1b2_n17:
    WVAR P1B2_TV, V_I2, P1B2_PC, 2, p1b2_ok
p1b2_n18:
    ld t1, V_ARR(s0)
    ld t1, 0(t1)
    ld t2, V_B(s0)
    add t1, t1, t2
    sd t1, P1B2_TV(s0)
    li t1, 2
    sd t1, P1B2_TI(s0)
    SETPC P1B2_PC, 19
    j p1b2_ok
p1b2_n19:
    WARR P1B2_TV, P1B2_TI, P1B2_PC, 20, p1b2_ok
p1b2_n20:
    ld a0, V_D(s0)
    ld a1, V_K(s0)
    jal ra, fn_h2
    ld t1, V_C(s0)
    add a0, a0, t1
    ld t1, V_ARR(s0)
    ld t1, 16(t1)
    xor t1, t1, a0
    snez t1, t1
    sd t1, P1B2_TV(s0)
    SETPC P1B2_PC, 21
    j p1b2_ok
p1b2_n21:
    WVAR P1B2_TV, V_B, P1B2_PC, 22, p1b2_ok

# ===============================================================
# par #2, branch A (first in source, slice 1)
# ===============================================================
p2a_step:
    addi sp, sp, -16
    sd ra, 8(sp)
    ld t0, P2A_PC(s0)
    D p2a_n0
    D p2a_n1
    D p2a_n2
    D p2a_n3
    D p2a_n4
    D p2a_n5
    D p2a_n6
    D p2a_n7
    D p2a_n8
    D p2a_n9
    D p2a_n10
    j p2a_end
p2a_ok:
    li a0, 1
p2a_x:
    ld ra, 8(sp)
    addi sp, sp, 16
    ret
p2a_end:
    li a0, 0
    j p2a_x

p2a_n0:
    ld t0, V_K(s0)
    ld t1, V_C(s0)
    slt t2, t1, t0
    xori t2, t2, 1
    ld t3, V_D(s0)
    sub t3, t3, t2
    sd t3, P2A_TV(s0)
    sd zero, P2A_TI(s0)
    SETPC P2A_PC, 1
    j p2a_ok
p2a_n1:
    WARR P2A_TV, P2A_TI, P2A_PC, 2, p2a_ok
p2a_n2:
    li t1, 1
    sd t1, P2A_TV(s0)
    SETPC P2A_PC, 3
    j p2a_ok
p2a_n3:
    WVAR P2A_TV, V_I3, P2A_PC, 4, p2a_ok
p2a_n4:
    ld t1, V_N(s0)
    ld t2, V_I3(s0)
    sub t1, t1, t2
    beqz t1, p2a_n9
p2a_n5:
    ld t0, V_ARR(s0)
    ld t1, 0(t0)
    ld t2, V_I3(s0)
    xor t1, t1, t2
    seqz t1, t1
    ld t3, V_C(s0)
    sub t1, t1, t3
    ld t4, V_N(s0)
    sub t4, t4, t1
    ld t5, 16(t0)
    mul t4, t5, t4
    sd t4, P2A_TV(s0)
    SETPC P2A_PC, 6
    j p2a_ok
p2a_n6:
    WVAR P2A_TV, V_B, P2A_PC, 7, p2a_ok
p2a_n7:
    ld t1, V_I3(s0)
    addi t1, t1, 1
    sd t1, P2A_TV(s0)
    SETPC P2A_PC, 8
    j p2a_ok
p2a_n8:
    WVAR P2A_TV, V_I3, P2A_PC, 4, p2a_ok
p2a_n9:
    li a0, 13
    ld a1, V_C(s0)
    jal ra, vex_mod
    sd a0, P2A_TV(s0)
    SETPC P2A_PC, 10
    j p2a_ok
p2a_n10:
    WVAR P2A_TV, V_C, P2A_PC, 11, p2a_ok

# ===============================================================
# par #2, branch B (second in source, slice 2)
# ===============================================================
p2b_step:
    addi sp, sp, -16
    sd ra, 8(sp)
    ld t0, P2B_PC(s0)
    D p2b_n0
    D p2b_n1
    D p2b_n2
    D p2b_n3
    D p2b_n4
    D p2b_n5
    D p2b_n6
    D p2b_n7
    D p2b_n8
    D p2b_n9
    D p2b_n10
    D p2b_n11
    D p2b_n12
    D p2b_n13
    D p2b_n14
    D p2b_n15
    D p2b_n16
    D p2b_n17
    D p2b_n18
    D p2b_n19
    j p2b_end
p2b_ok:
    li a0, 1
p2b_x:
    ld ra, 8(sp)
    addi sp, sp, 16
    ret
p2b_end:
    li a0, 0
    j p2b_x

p2b_n0:
    li t1, 1
    sd t1, P2B_TV(s0)
    SETPC P2B_PC, 1
    j p2b_ok
p2b_n1:
    WVAR P2B_TV, V_I4, P2B_PC, 2, p2b_ok
p2b_n2:
    ld t1, V_N(s0)
    ld t2, V_I4(s0)
    sub t1, t1, t2
    beqz t1, p2b_n18
p2b_n3:
    ld t0, V_N(s0)
    ld t1, V_I4(s0)
    sub t0, t0, t1
    LDARR t2, t0
    slt t2, t2, t1
    xori t2, t2, 1
    sd t2, P2B_TV(s0)
    SETPC P2B_PC, 4
    j p2b_ok
p2b_n4:
    WVAR P2B_TV, V_D, P2B_PC, 5, p2b_ok
p2b_n5:
    ld t0, V_C(s0)
    ld t1, V_N(s0)
    add t0, t0, t1
    li a1, 9
    sub a1, a1, t0
    ld a0, V_A(s0)
    jal ra, vex_div
    ld t1, V_N(s0)
    LDARR t2, t1
    addi t2, t2, -1
    mul t2, a0, t2
    bnez t2, p2b_n10
p2b_n6:
    ld a0, V_A(s0)
    ld a1, V_N(s0)
    jal ra, fn_h1
    ld t1, V_I4(s0)
    LDARR t2, t1
    add a1, a0, t2
    ld a0, V_C(s0)
    jal ra, vex_div
    ld t1, V_D(s0)
    add a0, t1, a0
    sd a0, P2B_TV(s0)
    ld t1, V_I4(s0)
    sd t1, P2B_TI(s0)
    SETPC P2B_PC, 7
    j p2b_ok
p2b_n7:
    WARR P2B_TV, P2B_TI, P2B_PC, 8, p2b_ok
p2b_n8:
    ld t0, V_I4(s0)
    LDARR a0, t0
    ld t1, V_A(s0)
    mul t1, t1, t0
    ld t2, V_N(s0)
    sub a1, t2, t1
    jal ra, vex_mod
    ld a1, V_I4(s0)
    jal ra, vex_mod
    PUSH a0
    ld t0, V_I4(s0)
    slli t0, t0, 3
    ld t1, V_ARR(s0)
    add t0, t0, t1
    ld a1, 0(t0)
    ld t2, V_C(s0)
    slti a0, t2, 3
    jal ra, vex_mod
    POP t1
    slt t2, a0, t1
    ld t3, V_K(s0)
    addi t3, t3, 6
    mul t2, t3, t2
    ld t1, V_I4(s0)
    sub t1, t1, t2
    sd t1, P2B_TV(s0)
    SETPC P2B_PC, 9
    j p2b_ok
p2b_n9:
    WVAR P2B_TV, V_D, P2B_PC, 16, p2b_ok
p2b_n10:
    ld t0, V_C(s0)
    ld t1, V_N(s0)
    LDARR t2, t1
    add t3, t0, t0
    sub t2, t2, t3
    addi t3, t0, 1
    add t2, t3, t2
    sd t2, P2B_TV(s0)
    ld t1, V_I4(s0)
    sd t1, P2B_TI(s0)
    SETPC P2B_PC, 11
    j p2b_ok
p2b_n11:
    WARR P2B_TV, P2B_TI, P2B_PC, 12, p2b_ok
p2b_n12:
    ld t0, V_C(s0)
    addi t0, t0, -1
    snez t0, t0
    ld t1, V_B(s0)
    mul t0, t1, t0
    sd t0, P2B_TV(s0)
    SETPC P2B_PC, 13
    j p2b_ok
p2b_n13:
    WVAR P2B_TV, V_D, P2B_PC, 14, p2b_ok
p2b_n14:
    ld a0, V_C(s0)
    li a1, 11
    jal ra, vex_mod
    sd a0, P2B_TV(s0)
    SETPC P2B_PC, 15
    j p2b_ok
p2b_n15:
    WVAR P2B_TV, V_C, P2B_PC, 16, p2b_ok
p2b_n16:
    ld t1, V_I4(s0)
    addi t1, t1, 1
    sd t1, P2B_TV(s0)
    SETPC P2B_PC, 17
    j p2b_ok
p2b_n17:
    WVAR P2B_TV, V_I4, P2B_PC, 2, p2b_ok
p2b_n18:
    ld t0, V_A(s0)
    addi t0, t0, -1
    ld t1, V_C(s0)
    add t0, t1, t0
    sd t0, P2B_TV(s0)
    SETPC P2B_PC, 19
    j p2b_ok
p2b_n19:
    WVAR P2B_TV, V_C, P2B_PC, 20, p2b_ok
