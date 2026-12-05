	.text

.macro STEP pcs, ret, lbl
	addi s3, s3, -1
	bnez s3, \lbl
	la t0, \lbl
	sd t0, \pcs\()(sp)
	j \ret
\lbl:
.endm

.macro FMOD
	rem t2, t0, t1
	beqz t2, 1f
	xor t3, t2, t1
	bgez t3, 1f
	add t2, t2, t1
1:
.endm

	.globl h2
h2:
	sub t0, a0, a1
	addi t0, t0, 4
	bnez t0, 1f
	addi a0, a0, 12
	ret
1:
	snez t1, a0
	slli t0, a0, 1
	add t0, t0, t1
	addi a0, t0, -3
	ret

	.globl h1
h1:
	li t0, 7
	sub t0, t0, a1
	mul t0, a0, t0
	add t0, a0, t0
	addi t1, a0, 8
	add t1, t1, t0
	bnez t1, .Lh1_else
	slli t0, a0, 1
	j .Lh1_ret
.Lh1_else:
	sub t2, a0, a1
	seqz t2, t2
	add t3, t0, a1
	slt t3, a0, t3
	xori t3, t3, 1
	slt t4, t3, t2
	xori t4, t4, 1
	add t5, a0, a1
	addi t5, t5, 6
	sub t6, a1, a0
	snez t6, t6
	add t6, t0, t6
	mul t5, t5, t6
	slt t5, t5, a0
	sub t5, a1, t5
	snez t5, t5
	slt t0, t5, t4
.Lh1_ret:
	slt t0, t0, a0
	xori a0, t0, 1
	ret

	.globl solve
solve:
	addi sp, sp, -432
	sd ra, 384(sp)
	sd s1, 392(sp)
	sd s2, 400(sp)
	sd s3, 408(sp)
	sd s4, 416(sp)
	mv s1, a0
	mv s2, a1
	sd a2, 72(sp)
	slli s4, s2, 3
	add s4, s4, s1
	addi s4, s4, -8

	# a = n - (R2 - 7)
	ld t0, 8(s1)
	addi t0, t0, -7
	sub t0, s2, t0
	sd t0, 40(sp)
	# b = k - 4
	ld t1, 72(sp)
	addi t1, t1, -4
	sd t1, 48(sp)
	# c
	ld t2, 0(s4)
	slli t3, t2, 1
	ld t4, 72(sp)
	add t3, t3, t4
	add t3, t3, s2
	add t4, t0, t1
	slt t3, t4, t3
	sub t3, s2, t3
	seqz t3, t3
	add t2, t2, t3
	sd t2, 56(sp)
	# d = 6 + k
	ld t4, 72(sp)
	addi t4, t4, 6
	sd t4, 64(sp)
	# if (d - R(n))
	ld t0, 0(s4)
	sub t0, t4, t0
	bnez t0, .L_else115
	ld a0, 40(sp)
	ld a1, 48(sp)
	call h2
	ld t0, 40(sp)
	add t0, a0, t0
	ld t1, 8(s1)
	li t2, 7
	mul t1, t1, t2
	li t2, 4
	slt t1, t1, t2
	xori t1, t1, 1
	sub t1, t1, t0
	sd t1, 8(s1)
	ld t0, 8(s1)
	ld t1, 64(sp)
	add t1, t0, t1
	sub t2, s2, t0
	mul t1, t1, t2
	ld t2, 72(sp)
	add t1, t1, t2
	ld t2, 48(sp)
	add t1, t2, t1
	sd t1, 56(sp)
	j .L_end115

.L_else115:
	addi t0, s2, 9
	bnez t0, .L_else119
	li t0, 1
	sd t0, 96(sp)
.L_w121:
	ld t0, 96(sp)
	beq t0, s2, .L_end115
	ld t0, 48(sp)
	ld t1, 16(s1)
	add t0, t0, t1
	ld t1, 64(sp)
	sub t0, t0, t1
	bnez t0, .L_else122

	# ---- par A (reversed) ----
	la t0, .LA_b1
	sd t0, 280(sp)
	la t0, .LA_b2
	sd t0, 288(sp)
	la t0, .LA_b3
	sd t0, 296(sp)
.LA_loop:
	ld t0, 296(sp)
	beqz t0, .LA_r3
	li s3, 3
	jr t0
.LA_r3:
	ld t0, 288(sp)
	beqz t0, .LA_r2
	li s3, 2
	jr t0
.LA_r2:
	ld t0, 280(sp)
	beqz t0, .LA_r1
	li s3, 1
	jr t0
.LA_r1:
	ld t0, 280(sp)
	ld t1, 288(sp)
	or t0, t0, t1
	ld t1, 296(sp)
	or t0, t0, t1
	bnez t0, .LA_loop
	j .LA_done

.LA_b1:
	ld t0, 96(sp)
	slli t1, t0, 3
	add t1, s1, t1
	ld t2, -8(t1)
	ld t3, 0(t1)
	ld t4, 48(sp)
	ld t5, 72(sp)
	ld t6, 56(sp)
	sub t2, t2, t4
	sub t2, t2, t5
	mul t3, t6, t3
	sub t3, t4, t3
	snez t3, t3
	add t3, t3, t6
	addi t3, t3, 4
	slli t3, t3, 2
	add t2, t2, t3
	sd t2, 304(sp)
	STEP 280, .LA_r1, .LA1_1
	ld t0, 304(sp)
	sd t0, 0(s1)
	STEP 280, .LA_r1, .LA1_2
	li t0, 1
	sd t0, 304(sp)
	STEP 280, .LA_r1, .LA1_3
	ld t0, 304(sp)
	sd t0, 104(sp)
	STEP 280, .LA_r1, .LA1_4
.LA1_w:
	ld t0, 104(sp)
	beq t0, s2, .LA1_we
	ld t0, 40(sp)
	addi t0, t0, 4
	ld t1, 104(sp)
	mul t1, t0, t1
	li t0, 11
	FMOD
	sd t2, 304(sp)
	STEP 280, .LA_r1, .LA1_5
	ld t0, 304(sp)
	sd t0, 56(sp)
	STEP 280, .LA_r1, .LA1_6
	ld t0, 104(sp)
	addi t0, t0, 1
	sd t0, 304(sp)
	STEP 280, .LA_r1, .LA1_7
	ld t0, 304(sp)
	sd t0, 104(sp)
	STEP 280, .LA_r1, .LA1_8
	j .LA1_w
.LA1_we:
	li t0, 2
	sd t0, 304(sp)
	STEP 280, .LA_r1, .LA1_9
	ld t0, 304(sp)
	sd t0, 64(sp)
	STEP 280, .LA_r1, .LA1_10
	ld t0, 72(sp)
	li t1, 1
	sub t1, t1, s2
	sub t0, t0, t1
	seqz t0, t0
	sd t0, 304(sp)
	STEP 280, .LA_r1, .LA1_11
	ld t0, 304(sp)
	sd t0, 24(s1)
	STEP 280, .LA_r1, .LA1_12
	sd zero, 280(sp)
	j .LA_r1

.LA_b2:
	ld t0, 56(sp)
	ld t1, 40(sp)
	add t0, t0, t1
	addi t0, t0, 9
	li t1, 11
	FMOD
	sd t2, 312(sp)
	STEP 288, .LA_r2, .LA2_1
	ld t0, 312(sp)
	sd t0, 56(sp)
	STEP 288, .LA_r2, .LA2_2
	li t0, 1
	sd t0, 312(sp)
	STEP 288, .LA_r2, .LA2_3
	ld t0, 312(sp)
	sd t0, 112(sp)
	STEP 288, .LA_r2, .LA2_4
.LA2_w:
	ld t0, 112(sp)
	beq t0, s2, .LA2_we
	ld t1, 56(sp)
	ld t2, 16(s1)
	sub t1, t1, t2
	sd t1, 312(sp)
	sd t0, 336(sp)
	STEP 288, .LA_r2, .LA2_5
	ld t0, 336(sp)
	slli t0, t0, 3
	add t0, s1, t0
	ld t1, 312(sp)
	sd t1, 0(t0)
	STEP 288, .LA_r2, .LA2_6
	ld t0, 112(sp)
	addi t0, t0, 1
	sd t0, 312(sp)
	STEP 288, .LA_r2, .LA2_7
	ld t0, 312(sp)
	sd t0, 112(sp)
	STEP 288, .LA_r2, .LA2_8
	j .LA2_w
.LA2_we:
	ld t0, 96(sp)
	slti t0, t0, 5
	xori t0, t0, 1
	sd t0, 312(sp)
	STEP 288, .LA_r2, .LA2_9
	ld t0, 312(sp)
	sd t0, 48(sp)
	STEP 288, .LA_r2, .LA2_10
	ld t0, 96(sp)
	ld t1, 40(sp)
	add t1, t0, t1
	mul t0, t1, t0
	li t1, 13
	FMOD
	sd t2, 312(sp)
	STEP 288, .LA_r2, .LA2_11
	ld t0, 312(sp)
	sd t0, 56(sp)
	STEP 288, .LA_r2, .LA2_12
	sd zero, 288(sp)
	j .LA_r2

.LA_b3:
	li t0, 1
	sd t0, 320(sp)
	STEP 296, .LA_r3, .LA3_1
	ld t0, 320(sp)
	sd t0, 120(sp)
	STEP 296, .LA_r3, .LA3_2
.LA3_w:
	ld t0, 120(sp)
	beq t0, s2, .LA3_we
	slli t0, t0, 3
	add t0, s1, t0
	ld t1, -8(t0)
	li t2, 8
	slt t1, t2, t1
	xori t1, t1, 1
	addi t1, t1, 4
	sd t1, 320(sp)
	STEP 296, .LA_r3, .LA3_3
	ld t0, 320(sp)
	sd t0, 16(s1)
	STEP 296, .LA_r3, .LA3_4
	ld t0, 120(sp)
	slli t0, t0, 3
	add t0, s1, t0
	ld t0, -8(t0)
	addi t0, t0, -2
	li t1, 17
	FMOD
	sd t2, 320(sp)
	STEP 296, .LA_r3, .LA3_5
	ld t0, 320(sp)
	sd t0, 48(sp)
	STEP 296, .LA_r3, .LA3_6
	ld t0, 120(sp)
	addi t0, t0, 1
	sd t0, 320(sp)
	STEP 296, .LA_r3, .LA3_7
	ld t0, 320(sp)
	sd t0, 120(sp)
	STEP 296, .LA_r3, .LA3_8
	j .LA3_w
.LA3_we:
	ld t0, 72(sp)
	ld t1, 64(sp)
	mul t0, t0, t1
	slli t0, t0, 1
	addi t0, t0, 4
	sd t0, 320(sp)
	STEP 296, .LA_r3, .LA3_9
	ld t0, 320(sp)
	sd t0, 64(sp)
	STEP 296, .LA_r3, .LA3_10
	sd zero, 296(sp)
	j .LA_r3

.LA_done:
	ld t0, 96(sp)
	slli t1, t0, 3
	add t1, s1, t1
	ld t1, -8(t1)
	sub t1, t1, t0
	ld t2, 72(sp)
	slt t1, t2, t1
	xori t1, t1, 1
	sd t1, 40(sp)
	j .L_end122

.L_else122:
	ld t0, 56(sp)
	li t1, 23
	FMOD
	sd t2, 56(sp)
	ld t0, 96(sp)
	slli t1, t0, 3
	add t1, s1, t1
	ld t1, -8(t1)
	addi t2, s2, 3
	sub t1, t1, t2
	bnez t1, .L_else158
	ld t0, 40(sp)
	mul t0, t0, s2
	li t1, 17
	FMOD
	sd t2, 56(sp)
	j .L_end122
.L_else158:
	ld t0, 96(sp)
	sub t0, s2, t0
	slli t0, t0, 3
	add t0, s1, t0
	ld t1, 0(s4)
	li t2, 3
	mul t1, t1, t2
	sd t1, 0(t0)
.L_end122:
	ld t0, 64(sp)
	mul t1, t0, t0
	li t2, 6
	slt t1, t2, t1
	add t0, t0, t1
	sd t0, 40(sp)

	# ---- par B (reversed) ----
	la t0, .LB_b1
	sd t0, 280(sp)
	la t0, .LB_b2
	sd t0, 288(sp)
.LB_loop:
	ld t0, 288(sp)
	beqz t0, .LB_r2
	li s3, 2
	jr t0
.LB_r2:
	ld t0, 280(sp)
	beqz t0, .LB_r1
	li s3, 1
	jr t0
.LB_r1:
	ld t0, 280(sp)
	ld t1, 288(sp)
	or t0, t0, t1
	bnez t0, .LB_loop
	j .LB_done

.LB_b1:
	li t0, 1
	sd t0, 304(sp)
	STEP 280, .LB_r1, .LB1_1
	ld t0, 304(sp)
	sd t0, 128(sp)
	STEP 280, .LB_r1, .LB1_2
.LB1_w:
	ld t0, 128(sp)
	beq t0, s2, .LB1_we
	ld t0, 64(sp)
	ld t1, 48(sp)
	sub t0, t0, t1
	addi t0, t0, 9
	sd t0, 304(sp)
	STEP 280, .LB_r1, .LB1_3
	ld t0, 304(sp)
	sd t0, 48(sp)
	STEP 280, .LB_r1, .LB1_4
	ld a0, 56(sp)
	ld a1, 72(sp)
	call h2
	ld t0, 128(sp)
	add a0, a0, t0
	li t1, 6
	slt t1, t1, a0
	xori t1, t1, 1
	ld t0, 0(s4)
	add t0, t0, t1
	sd t0, 304(sp)
	STEP 280, .LB_r1, .LB1_5
	ld t0, 304(sp)
	sd t0, 48(sp)
	STEP 280, .LB_r1, .LB1_6
	ld a0, 128(sp)
	li a1, 3
	call h2
	ld t0, 128(sp)
	add t0, t0, a0
	addi t0, t0, -8
	sd t0, 304(sp)
	STEP 280, .LB_r1, .LB1_7
	ld t0, 304(sp)
	sd t0, 72(sp)
	STEP 280, .LB_r1, .LB1_8
	mv a0, s2
	ld a1, 64(sp)
	call h2
	slt t0, s2, a0
	xori t0, t0, 1
	sd t0, 304(sp)
	ld t1, 128(sp)
	sd t1, 328(sp)
	STEP 280, .LB_r1, .LB1_9
	ld t0, 328(sp)
	slli t0, t0, 3
	add t0, s1, t0
	ld t1, 304(sp)
	sd t1, 0(t0)
	STEP 280, .LB_r1, .LB1_10
	ld t0, 128(sp)
	addi t0, t0, 1
	sd t0, 304(sp)
	STEP 280, .LB_r1, .LB1_11
	ld t0, 304(sp)
	sd t0, 128(sp)
	STEP 280, .LB_r1, .LB1_12
	j .LB1_w
.LB1_we:
	ld a0, 40(sp)
	mv a1, s2
	call h1
	ld t0, 64(sp)
	mul t0, t0, a0
	ld t1, 40(sp)
	addi t1, t1, -2
	seqz t1, t1
	ld t2, 72(sp)
	add t1, t1, t2
	sub t1, t1, t0
	snez t1, t1
	ld t2, 96(sp)
	sub t1, t2, t1
	sd t1, 304(sp)
	sd t2, 328(sp)
	STEP 280, .LB_r1, .LB1_13
	ld t0, 328(sp)
	slli t0, t0, 3
	add t0, s1, t0
	ld t1, 304(sp)
	sd t1, 0(t0)
	STEP 280, .LB_r1, .LB1_14
	ld t0, 56(sp)
	ld t1, 64(sp)
	add t0, t0, t1
	li t1, 17
	FMOD
	sd t2, 304(sp)
	STEP 280, .LB_r1, .LB1_15
	ld t0, 304(sp)
	sd t0, 72(sp)
	STEP 280, .LB_r1, .LB1_16
	ld t0, 72(sp)
	ld t1, 48(sp)
	sub t0, t0, t1
	snez t0, t0
	ld t1, 64(sp)
	add t0, t0, t1
	addi t0, t0, 6
	sd t0, 304(sp)
	STEP 280, .LB_r1, .LB1_17
	ld t0, 304(sp)
	sd t0, 56(sp)
	STEP 280, .LB_r1, .LB1_18
	sd zero, 280(sp)
	j .LB_r1

.LB_b2:
	li t0, 1
	sd t0, 312(sp)
	STEP 288, .LB_r2, .LB2_1
	ld t0, 312(sp)
	sd t0, 136(sp)
	STEP 288, .LB_r2, .LB2_2
.LB2_w:
	ld t0, 136(sp)
	beq t0, s2, .LB2_we
	slli t0, t0, 3
	add t0, s1, t0
	ld t0, -8(t0)
	ld t1, 72(sp)
	mul t0, t0, t1
	ld t1, 64(sp)
	add t0, t0, t1
	bnez t0, .LB2_e1
	ld t0, 56(sp)
	addi t0, t0, -3
	sd t0, 312(sp)
	ld t1, 136(sp)
	sub t1, s2, t1
	sd t1, 336(sp)
	STEP 288, .LB_r2, .LB2_3
	ld t0, 336(sp)
	slli t0, t0, 3
	add t0, s1, t0
	ld t1, 312(sp)
	sd t1, 0(t0)
	STEP 288, .LB_r2, .LB2_4
	j .LB2_c2
.LB2_e1:
	ld t0, 40(sp)
	addi t0, t0, -4
	seqz t0, t0
	ld t1, 72(sp)
	sub t0, t1, t0
	ld t1, 136(sp)
	sub t0, t0, t1
	li t1, 13
	FMOD
	sd t2, 312(sp)
	STEP 288, .LB_r2, .LB2_5
	ld t0, 312(sp)
	sd t0, 56(sp)
	STEP 288, .LB_r2, .LB2_6
.LB2_c2:
	ld t0, 96(sp)
	ld t1, 72(sp)
	sub t0, t0, t1
	ld t1, 0(s4)
	sub t0, t0, t1
	ld t1, 40(sp)
	addi t1, t1, 7
	add t0, t0, t1
	ld t1, 136(sp)
	slli t1, t1, 3
	add t1, s1, t1
	ld t1, 0(t1)
	slti t1, t1, 3
	xori t1, t1, 1
	mul t0, t0, t1
	ld t1, 136(sp)
	sub t1, s2, t1
	slli t1, t1, 3
	add t1, s1, t1
	ld t1, -8(t1)
	add t0, t0, t1
	ld t1, 48(sp)
	sub t0, t1, t0
	bnez t0, .LB2_e2
	ld t0, 40(sp)
	li t1, 23
	FMOD
	sd t2, 312(sp)
	STEP 288, .LB_r2, .LB2_7
	ld t0, 312(sp)
	sd t0, 40(sp)
	STEP 288, .LB_r2, .LB2_8
	li t0, 8
	sd t0, 312(sp)
	STEP 288, .LB_r2, .LB2_9
	ld t0, 312(sp)
	sd t0, 48(sp)
	STEP 288, .LB_r2, .LB2_10
	j .LB2_c3
.LB2_e2:
	ld t0, 48(sp)
	ld t1, 40(sp)
	slt t2, t1, t0
	xori t2, t2, 1
	ld t3, 96(sp)
	add t3, t3, t1
	sub t2, t2, t3
	snez t2, t2
	sd t2, 312(sp)
	STEP 288, .LB_r2, .LB2_11
	ld t0, 312(sp)
	sd t0, 56(sp)
	STEP 288, .LB_r2, .LB2_12
	ld t0, 56(sp)
	sub t0, s2, t0
	ld t1, 136(sp)
	slli t1, t1, 3
	add t1, s1, t1
	ld t1, -8(t1)
	slt t0, t0, t1
	xori t0, t0, 1
	sub t0, t0, s2
	seqz t0, t0
	li t1, 6
	sub t0, t1, t0
	sd t0, 312(sp)
	STEP 288, .LB_r2, .LB2_13
	ld t0, 312(sp)
	sd t0, 48(sp)
	STEP 288, .LB_r2, .LB2_14
.LB2_c3:
	ld t0, 136(sp)
	addi t0, t0, 1
	sd t0, 312(sp)
	STEP 288, .LB_r2, .LB2_15
	ld t0, 312(sp)
	sd t0, 136(sp)
	STEP 288, .LB_r2, .LB2_16
	j .LB2_w
.LB2_we:
	ld t0, 40(sp)
	ld t1, 64(sp)
	mul t0, t0, t1
	ld t1, 72(sp)
	sub t0, t1, t0
	bnez t0, .LB2_e3
	ld t0, 96(sp)
	sub t0, s2, t0
	slli t0, t0, 3
	add t0, s1, t0
	ld t0, -8(t0)
	li t1, 8
	slt t0, t1, t0
	addi t0, t0, 6
	ld t1, 72(sp)
	addi t1, t1, -8
	ld t2, 96(sp)
	add t1, t2, t1
	add t0, t1, t0
	li t1, 1
	sub t0, t1, t0
	sd t0, 312(sp)
	STEP 288, .LB_r2, .LB2_17
	ld t0, 312(sp)
	sd t0, 48(sp)
	STEP 288, .LB_r2, .LB2_18
	ld t0, 96(sp)
	sub t1, s2, t0
	slli t1, t1, 3
	add t1, s1, t1
	ld t1, -8(t1)
	ld t2, 64(sp)
	mul t1, t1, t2
	addi t1, t1, 4
	add t1, t1, t0
	slli t2, t0, 3
	add t2, s1, t2
	ld t2, -8(t2)
	sub t2, t0, t2
	slt t1, t2, t1
	sd t1, 312(sp)
	sd t0, 336(sp)
	STEP 288, .LB_r2, .LB2_19
	ld t0, 336(sp)
	slli t0, t0, 3
	add t0, s1, t0
	ld t1, 312(sp)
	sd t1, 0(t0)
	STEP 288, .LB_r2, .LB2_20
	j .LB2_c4
.LB2_e3:
	ld t0, 64(sp)
	addi t0, t0, -7
	slti t0, t0, 2
	sd t0, 312(sp)
	STEP 288, .LB_r2, .LB2_21
	ld t0, 312(sp)
	sd t0, 16(s1)
	STEP 288, .LB_r2, .LB2_22
	ld t0, 0(s4)
	slli t0, t0, 1
	sd t0, 312(sp)
	STEP 288, .LB_r2, .LB2_23
	ld t0, 312(sp)
	sd t0, 16(s1)
	STEP 288, .LB_r2, .LB2_24
.LB2_c4:
	ld t0, 96(sp)
	slli t0, t0, 3
	add t0, s1, t0
	ld t0, -8(t0)
	ld t1, 0(s4)
	add t0, t0, t1
	li t1, 5
	sub t0, t1, t0
	bnez t0, .LB2_e4
	ld t0, 64(sp)
	addi t0, t0, 9
	sd t0, 312(sp)
	STEP 288, .LB_r2, .LB2_25
	ld t0, 312(sp)
	sd t0, 40(sp)
	STEP 288, .LB_r2, .LB2_26
	j .LB2_fin
.LB2_e4:
	ld a0, 72(sp)
	ld a1, 40(sp)
	call h2
	ld t0, 96(sp)
	snez t0, t0
	add t0, a0, t0
	sd t0, 312(sp)
	STEP 288, .LB_r2, .LB2_27
	ld t0, 312(sp)
	sd t0, 64(sp)
	STEP 288, .LB_r2, .LB2_28
	ld t0, 64(sp)
	li t1, 23
	FMOD
	sd t2, 312(sp)
	STEP 288, .LB_r2, .LB2_29
	ld t0, 312(sp)
	sd t0, 64(sp)
	STEP 288, .LB_r2, .LB2_30
	ld t0, 96(sp)
	slli t1, t0, 3
	add t1, s1, t1
	ld t1, -8(t1)
	ld t2, 0(s4)
	add t1, t1, t2
	ld t2, 64(sp)
	sub t1, t2, t1
	snez t1, t1
	sd t1, 312(sp)
	sd t0, 336(sp)
	STEP 288, .LB_r2, .LB2_31
	ld t0, 336(sp)
	slli t0, t0, 3
	add t0, s1, t0
	ld t1, 312(sp)
	sd t1, 0(t0)
	STEP 288, .LB_r2, .LB2_32
.LB2_fin:
	sd zero, 288(sp)
	j .LB_r2

.LB_done:
	ld t0, 96(sp)
	addi t0, t0, 1
	sd t0, 96(sp)
	j .L_w121

.L_else119:
	li t0, 10
	sub t0, t0, s2
	bnez t0, .L_else220
	li t0, 1
	sd t0, 144(sp)
.L_w222:
	ld t0, 144(sp)
	beq t0, s2, .L_w222e
	sub t1, s2, t0
	slli t1, t1, 3
	add t1, s1, t1
	ld t1, -8(t1)
	slli t1, t1, 1
	ld t2, 0(s4)
	sub t1, t1, t2
	addi t1, t1, 1
	sd t1, 40(sp)
	slli t2, t0, 3
	add t2, s1, t2
	ld t2, -8(t2)
	li t3, 1
	slt t2, t3, t2
	xori t2, t2, 1
	ld t3, 72(sp)
	sub t2, t3, t2
	ld t4, 56(sp)
	sub t4, t3, t4
	mul t2, t2, t4
	sub t1, s2, t0
	slli t1, t1, 3
	add t1, s1, t1
	ld t1, -8(t1)
	slt t1, t2, t1
	xori t1, t1, 1
	bnez t1, .L_else224

	# ---- par C (normal) ----
	la t0, .LC_b1
	sd t0, 280(sp)
	la t0, .LC_b2
	sd t0, 288(sp)
.LC_loop:
	ld t0, 280(sp)
	beqz t0, .LC_r1
	li s3, 1
	jr t0
.LC_r1:
	ld t0, 288(sp)
	beqz t0, .LC_r2
	li s3, 2
	jr t0
.LC_r2:
	ld t0, 280(sp)
	ld t1, 288(sp)
	or t0, t0, t1
	bnez t0, .LC_loop
	j .LC_done

.LC_b1:
	li t0, 1
	sd t0, 304(sp)
	STEP 280, .LC_r1, .LC1_1
	ld t0, 304(sp)
	sd t0, 152(sp)
	STEP 280, .LC_r1, .LC1_2
.LC1_w:
	ld t0, 152(sp)
	beq t0, s2, .LC1_we
	ld t1, 72(sp)
	slli t2, t1, 2
	add t1, t1, t2
	slli t2, t0, 3
	add t2, s1, t2
	ld t2, -8(t2)
	add t1, t1, t2
	sub t2, s2, t0
	slli t2, t2, 3
	add t2, s1, t2
	ld t2, -8(t2)
	sub t1, t1, t2
	sd t1, 304(sp)
	STEP 280, .LC_r1, .LC1_3
	ld t0, 304(sp)
	sd t0, 72(sp)
	STEP 280, .LC_r1, .LC1_4
	ld t0, 152(sp)
	slli t0, t0, 3
	add t0, s1, t0
	ld t0, -8(t0)
	ld t1, 72(sp)
	ld t2, 144(sp)
	add t1, t1, t2
	sub t1, t1, t0
	bnez t1, .LC1_e1
	ld t1, 64(sp)
	ld t2, 48(sp)
	add t1, t1, t2
	sub t1, t1, t0
	ld t2, 56(sp)
	slt t1, t2, t1
	addi t1, t1, 2
	sd t1, 304(sp)
	ld t0, 152(sp)
	sd t0, 328(sp)
	STEP 280, .LC_r1, .LC1_5
	ld t0, 328(sp)
	slli t0, t0, 3
	add t0, s1, t0
	ld t1, 304(sp)
	sd t1, 0(t0)
	STEP 280, .LC_r1, .LC1_6
	ld t0, 152(sp)
	sub t0, s2, t0
	slli t0, t0, 3
	add t0, s1, t0
	ld t0, -8(t0)
	slli t1, s2, 1
	add t0, t0, t1
	addi t0, t0, 2
	ld t1, 40(sp)
	sub t0, t1, t0
	ld t1, 56(sp)
	mul t1, s2, t1
	ld t2, 72(sp)
	add t1, t1, t2
	li t2, 9
	sub t1, t2, t1
	mul t0, t0, t1
	ld t1, 48(sp)
	add t0, t1, t0
	sd t0, 304(sp)
	ld t0, 152(sp)
	sd t0, 328(sp)
	STEP 280, .LC_r1, .LC1_7
	ld t0, 328(sp)
	slli t0, t0, 3
	add t0, s1, t0
	ld t1, 304(sp)
	sd t1, 0(t0)
	STEP 280, .LC_r1, .LC1_8
	j .LC1_c
.LC1_e1:
	li t0, 23
	ld t1, 72(sp)
	FMOD
	sd t2, 304(sp)
	STEP 280, .LC_r1, .LC1_9
	ld t0, 304(sp)
	sd t0, 72(sp)
	STEP 280, .LC_r1, .LC1_10
.LC1_c:
	ld t0, 152(sp)
	addi t0, t0, 1
	sd t0, 304(sp)
	STEP 280, .LC_r1, .LC1_11
	ld t0, 304(sp)
	sd t0, 152(sp)
	STEP 280, .LC_r1, .LC1_12
	j .LC1_w
.LC1_we:
	ld t0, 40(sp)
	addi t0, t0, 9
	sub t0, s2, t0
	ld t1, 144(sp)
	sub t1, s2, t1
	slli t1, t1, 3
	add t1, s1, t1
	ld t1, -8(t1)
	sub t1, t1, s2
	ld t2, 64(sp)
	sub t1, t1, t2
	slt t0, t0, t1
	xori t0, t0, 1
	sd t0, 304(sp)
	STEP 280, .LC_r1, .LC1_13
	ld t0, 304(sp)
	sd t0, 16(s1)
	STEP 280, .LC_r1, .LC1_14
	ld t0, 56(sp)
	li t1, 17
	FMOD
	sd t2, 304(sp)
	STEP 280, .LC_r1, .LC1_15
	ld t0, 304(sp)
	sd t0, 56(sp)
	STEP 280, .LC_r1, .LC1_16
	sd zero, 280(sp)
	j .LC_r1

.LC_b2:
	ld t0, 48(sp)
	ld t1, 56(sp)
	mul t0, t0, t1
	ld t1, 72(sp)
	add t0, t0, t1
	ld t1, 144(sp)
	slli t2, t1, 3
	add t2, s1, t2
	ld t2, -8(t2)
	add t2, t2, t1
	sub t0, t0, t2
	sd t0, 312(sp)
	STEP 288, .LC_r2, .LC2_1
	ld t0, 312(sp)
	sd t0, 72(sp)
	STEP 288, .LC_r2, .LC2_2
	li t0, 1
	sd t0, 312(sp)
	STEP 288, .LC_r2, .LC2_3
	ld t0, 312(sp)
	sd t0, 160(sp)
	STEP 288, .LC_r2, .LC2_4
.LC2_w:
	ld t0, 160(sp)
	beq t0, s2, .LC2_we
	sub t1, s2, t0
	slli t1, t1, 3
	add t1, s1, t1
	ld t1, -8(t1)
	ld t2, 24(s1)
	ld t3, 48(sp)
	mul t2, t2, t3
	add t2, t2, t1
	sub t3, t3, t1
	addi t3, t3, -6
	snez t3, t3
	add t2, t2, t3
	sd t2, 312(sp)
	sd t0, 336(sp)
	STEP 288, .LC_r2, .LC2_5
	ld t0, 336(sp)
	slli t0, t0, 3
	add t0, s1, t0
	ld t1, 312(sp)
	sd t1, 0(t0)
	STEP 288, .LC_r2, .LC2_6
	ld t0, 160(sp)
	addi t0, t0, 1
	sd t0, 312(sp)
	STEP 288, .LC_r2, .LC2_7
	ld t0, 312(sp)
	sd t0, 160(sp)
	STEP 288, .LC_r2, .LC2_8
	j .LC2_w
.LC2_we:
	ld t0, 144(sp)
	sub t0, s2, t0
	slli t0, t0, 3
	add t0, s1, t0
	ld t0, -8(t0)
	ld t1, 24(s1)
	add t0, t0, t1
	addi t0, t0, -8
	sd t0, 312(sp)
	STEP 288, .LC_r2, .LC2_9
	ld t0, 312(sp)
	sd t0, 72(sp)
	STEP 288, .LC_r2, .LC2_10
	ld t0, 144(sp)
	li t1, 8
	slt t1, t1, t0
	xori t1, t1, 1
	mul t1, t1, s2
	slli t2, t0, 3
	add t2, s1, t2
	ld t2, -8(t2)
	sub t3, s2, t0
	slli t3, t3, 3
	add t3, s1, t3
	ld t3, -8(t3)
	mul t3, t0, t3
	add t2, t2, t3
	li t3, 3
	mul t2, t2, t3
	add t1, t1, t2
	ld t2, 0(s1)
	sub t1, t1, t2
	ld t2, 56(sp)
	sub t1, t1, t2
	sd t1, 312(sp)
	STEP 288, .LC_r2, .LC2_11
	ld t0, 312(sp)
	sd t0, 40(sp)
	STEP 288, .LC_r2, .LC2_12
	sd zero, 288(sp)
	j .LC_r2

.LC_done:
	ld a0, 144(sp)
	ld a1, 56(sp)
	call h2
	li t0, 7
	sub t0, t0, a0
	mul t0, s2, t0
	sd t0, 48(sp)
	j .L_end224

.L_else224:
	ld t0, 144(sp)
	slli t0, t0, 3
	add t0, s1, t0
	ld t0, -8(t0)
	addi t0, t0, 11
	sub t0, t0, s2
	bnez t0, .L_else251
	ld a0, 72(sp)
	li a1, 4
	call h2
	ld t0, 144(sp)
	sub t1, a0, t0
	sd t1, 56(sp)
	slli t0, t0, 3
	add t0, s1, t0
	ld t1, 0(t0)
	ld t2, 64(sp)
	sub t1, t1, t2
	sd t1, 0(t0)
	j .L_end251
.L_else251:
	ld t0, 72(sp)
	addi t1, t0, 3
	li t2, 5
	slt t1, t1, t2
	xori t1, t1, 1
	add t1, t0, t1
	sd t1, 56(sp)
	slt t2, t1, t0
	xori t2, t2, 1
	li t3, 8
	sub t2, t3, t2
	ld t3, 144(sp)
	sub t3, s2, t3
	slli t3, t3, 3
	add t3, s1, t3
	sd t2, 0(t3)
.L_end251:
	ld t0, 72(sp)
	ld t1, 144(sp)
	mul t0, t0, t1
	ld t2, 48(sp)
	sub t0, t0, t2
	seqz t0, t0
	sub t1, s2, t1
	slli t1, t1, 3
	add t1, s1, t1
	sd t0, 0(t1)
	slti t0, s2, 2
	xori t0, t0, 1
	ld t1, 72(sp)
	add t0, t1, t0
	sd t0, 0(s1)
.L_end224:
	ld t0, 144(sp)
	addi t0, t0, 1
	sd t0, 144(sp)
	j .L_w222
.L_w222e:
	ld t0, 48(sp)
	slli t0, t0, 1
	sd t0, 8(s1)
	j .L_end220
.L_else220:
	mv a0, s2
	ld a1, 48(sp)
	call h1
	ld t0, 64(sp)
	ld t1, 72(sp)
	sub t0, t0, t1
	sub t0, a0, t0
	snez t0, t0
	sd t0, 8(s1)
.L_end220:
	ld a0, 72(sp)
	ld a1, 40(sp)
	call h2
	ld t0, 0(s4)
	ld t1, 48(sp)
	add t0, t0, t1
	ld t1, 56(sp)
	sub t0, t1, t0
	sub t0, a0, t0
	seqz t0, t0
	sd t0, 40(sp)
	ld t1, 0(s4)
	ld t2, 72(sp)
	sub t2, t1, t2
	add t2, t2, t0
	li t3, 5
	slt t2, t2, t3
	xori t2, t2, 1
	add t1, t1, t0
	add t1, t1, t2
	bnez t1, .L_else268
	ld t0, 72(sp)
	li t1, 7
	FMOD
	sd t2, 72(sp)
	ld t0, 40(sp)
	addi t0, t0, -9
	snez t0, t0
	sd t0, 48(sp)
	j .L_end115
.L_else268:
	ld a0, 64(sp)
	li a1, 7
	call h1
	ld t0, 72(sp)
	ld t1, 0(s4)
	add t0, t0, t1
	sub t0, a0, t0
	sd t0, 24(s1)
	li t0, 1
	sd t0, 168(sp)
.L_w274:
	ld t0, 168(sp)
	beq t0, s2, .L_w274e

	# ---- par D (reversed) ----
	la t0, .LD_b1
	sd t0, 280(sp)
	la t0, .LD_b2
	sd t0, 288(sp)
	la t0, .LD_b3
	sd t0, 296(sp)
.LD_loop:
	ld t0, 296(sp)
	beqz t0, .LD_r3
	li s3, 3
	jr t0
.LD_r3:
	ld t0, 288(sp)
	beqz t0, .LD_r2
	li s3, 2
	jr t0
.LD_r2:
	ld t0, 280(sp)
	beqz t0, .LD_r1
	li s3, 1
	jr t0
.LD_r1:
	ld t0, 280(sp)
	ld t1, 288(sp)
	or t0, t0, t1
	ld t1, 296(sp)
	or t0, t0, t1
	bnez t0, .LD_loop
	j .LD_done

.LD_b1:
	mul t0, s2, s2
	sd t0, 304(sp)
	STEP 280, .LD_r1, .LD1_1
	ld t0, 304(sp)
	sd t0, 8(s1)
	STEP 280, .LD_r1, .LD1_2
	li t0, 1
	sd t0, 304(sp)
	STEP 280, .LD_r1, .LD1_3
	ld t0, 304(sp)
	sd t0, 176(sp)
	STEP 280, .LD_r1, .LD1_4
.LD1_w:
	ld t0, 176(sp)
	beq t0, s2, .LD1_we
	add t1, s2, t0
	addi t1, t1, 9
	ld t2, 56(sp)
	sub t1, t1, t2
	sd t1, 304(sp)
	sub t2, s2, t0
	sd t2, 328(sp)
	STEP 280, .LD_r1, .LD1_5
	ld t0, 328(sp)
	slli t0, t0, 3
	add t0, s1, t0
	ld t1, 304(sp)
	sd t1, 0(t0)
	STEP 280, .LD_r1, .LD1_6
	ld t0, 48(sp)
	li t1, 11
	FMOD
	sd t2, 304(sp)
	STEP 280, .LD_r1, .LD1_7
	ld t0, 304(sp)
	sd t0, 48(sp)
	STEP 280, .LD_r1, .LD1_8
	ld t0, 176(sp)
	addi t0, t0, 1
	sd t0, 304(sp)
	STEP 280, .LD_r1, .LD1_9
	ld t0, 304(sp)
	sd t0, 176(sp)
	STEP 280, .LD_r1, .LD1_10
	j .LD1_w
.LD1_we:
	ld t0, 168(sp)
	slli t1, t0, 3
	add t1, s1, t1
	ld t1, 0(t1)
	sub t2, s2, t0
	slli t2, t2, 3
	add t2, s1, t2
	ld t2, -8(t2)
	ld t3, 56(sp)
	add t2, t3, t2
	mul t1, t1, t2
	sd t1, 304(sp)
	STEP 280, .LD_r1, .LD1_11
	ld t0, 304(sp)
	sd t0, 48(sp)
	STEP 280, .LD_r1, .LD1_12
	sd zero, 280(sp)
	j .LD_r1

.LD_b2:
	li t0, 1
	sd t0, 312(sp)
	STEP 288, .LD_r2, .LD2_1
	ld t0, 312(sp)
	sd t0, 184(sp)
	STEP 288, .LD_r2, .LD2_2
.LD2_w:
	ld t0, 184(sp)
	beq t0, s2, .LD2_we
	addi t1, s2, 6
	bnez t1, .LD2_e1
	ld t1, 72(sp)
	mul t2, t1, t1
	slt t2, s2, t2
	xori t2, t2, 1
	li t3, 12
	sub t3, t3, t1
	sub t3, t3, t2
	slli t4, t0, 3
	add t4, s1, t4
	ld t5, -8(t4)
	ld t6, 64(sp)
	add t5, t5, t6
	ld t6, 168(sp)
	slt t5, t6, t5
	sub t3, t3, t5
	ld t5, 0(t4)
	sub t5, t5, t3
	seqz t5, t5
	sd t5, 312(sp)
	STEP 288, .LD_r2, .LD2_3
	ld t0, 312(sp)
	sd t0, 56(sp)
	STEP 288, .LD_r2, .LD2_4
	j .LD2_c
.LD2_e1:
	ld t0, 72(sp)
	li t1, 2
	sub t1, t1, s2
	sub t1, t1, t0
	sd t1, 312(sp)
	STEP 288, .LD_r2, .LD2_5
	ld t0, 312(sp)
	sd t0, 72(sp)
	STEP 288, .LD_r2, .LD2_6
.LD2_c:
	ld t0, 184(sp)
	addi t0, t0, 1
	sd t0, 312(sp)
	STEP 288, .LD_r2, .LD2_7
	ld t0, 312(sp)
	sd t0, 184(sp)
	STEP 288, .LD_r2, .LD2_8
	j .LD2_w
.LD2_we:
	ld t0, 64(sp)
	ld t1, 40(sp)
	sub t0, t0, t1
	snez t0, t0
	ld t1, 168(sp)
	add t0, t0, t1
	ld t1, 56(sp)
	add t0, t1, t0
	addi t0, t0, -8
	sd t0, 312(sp)
	STEP 288, .LD_r2, .LD2_9
	ld t0, 312(sp)
	sd t0, 56(sp)
	STEP 288, .LD_r2, .LD2_10
	sd zero, 288(sp)
	j .LD_r2

.LD_b3:
	ld t0, 72(sp)
	li t1, 3
	slt t0, t1, t0
	xori t0, t0, 1
	sub t0, s2, t0
	snez t0, t0
	ld t1, 168(sp)
	add t1, t1, t0
	li t0, 11
	FMOD
	sd t2, 320(sp)
	STEP 296, .LD_r3, .LD3_1
	ld t0, 320(sp)
	sd t0, 72(sp)
	STEP 296, .LD_r3, .LD3_2
	li t0, 1
	sd t0, 320(sp)
	STEP 296, .LD_r3, .LD3_3
	ld t0, 320(sp)
	sd t0, 192(sp)
	STEP 296, .LD_r3, .LD3_4
.LD3_w:
	ld t0, 192(sp)
	beq t0, s2, .LD3_we
	ld a0, 64(sp)
	li a1, 2
	call h2
	ld t0, 192(sp)
	slli t0, t0, 3
	add t0, s1, t0
	ld t0, -8(t0)
	ld t1, 168(sp)
	slt t0, t0, t1
	xori t0, t0, 1
	sub t0, a0, t0
	sd t0, 320(sp)
	STEP 296, .LD_r3, .LD3_5
	ld t0, 320(sp)
	sd t0, 56(sp)
	STEP 296, .LD_r3, .LD3_6
	ld t0, 192(sp)
	sub t0, s2, t0
	slli t0, t0, 3
	add t0, s1, t0
	ld t0, -8(t0)
	li t1, 9
	slt t0, t0, t1
	xori t0, t0, 1
	ld t1, 72(sp)
	sub t0, t1, t0
	snez t0, t0
	slt t0, t0, s2
	xori t0, t0, 1
	sd t0, 320(sp)
	STEP 296, .LD_r3, .LD3_7
	ld t0, 320(sp)
	sd t0, 16(s1)
	STEP 296, .LD_r3, .LD3_8
	ld t0, 192(sp)
	addi t0, t0, 1
	sd t0, 320(sp)
	STEP 296, .LD_r3, .LD3_9
	ld t0, 320(sp)
	sd t0, 192(sp)
	STEP 296, .LD_r3, .LD3_10
	j .LD3_w
.LD3_we:
	ld t0, 48(sp)
	addi t0, t0, -6
	ld t1, 168(sp)
	sub t0, t0, t1
	bnez t0, .LD3_e1
	ld t0, 168(sp)
	slli t1, t0, 3
	add t1, s1, t1
	ld t1, 0(t1)
	slli t0, t0, 1
	sub t0, t0, t1
	li t1, 13
	FMOD
	sd t2, 320(sp)
	STEP 296, .LD_r3, .LD3_11
	ld t0, 320(sp)
	sd t0, 40(sp)
	STEP 296, .LD_r3, .LD3_12
	j .LD3_fin
.LD3_e1:
	ld t0, 48(sp)
	sub t0, t0, s2
	snez t0, t0
	ld t1, 72(sp)
	add t0, t0, t1
	addi t0, t0, 3
	sd t0, 320(sp)
	STEP 296, .LD_r3, .LD3_13
	ld t0, 320(sp)
	sd t0, 48(sp)
	STEP 296, .LD_r3, .LD3_14
	ld t0, 0(s4)
	ld t1, 56(sp)
	sub t0, t0, t1
	addi t0, t0, 2
	li t1, 23
	FMOD
	sd t2, 320(sp)
	STEP 296, .LD_r3, .LD3_15
	ld t0, 320(sp)
	sd t0, 40(sp)
	STEP 296, .LD_r3, .LD3_16
.LD3_fin:
	sd zero, 296(sp)
	j .LD_r3

.LD_done:
	# ---- par E (reversed) ----
	la t0, .LE_b1
	sd t0, 280(sp)
	la t0, .LE_b2
	sd t0, 288(sp)
.LE_loop:
	ld t0, 288(sp)
	beqz t0, .LE_r2
	li s3, 2
	jr t0
.LE_r2:
	ld t0, 280(sp)
	beqz t0, .LE_r1
	li s3, 1
	jr t0
.LE_r1:
	ld t0, 280(sp)
	ld t1, 288(sp)
	or t0, t0, t1
	bnez t0, .LE_loop
	j .LE_done

.LE_b1:
	ld t0, 168(sp)
	ld t1, 72(sp)
	add t0, t0, t1
	ld t1, 40(sp)
	sub t0, t1, t0
	snez t0, t0
	ld t1, 56(sp)
	sub t0, t0, t1
	addi t0, t0, 12
	sd t0, 304(sp)
	STEP 280, .LE_r1, .LE1_1
	ld t0, 304(sp)
	sd t0, 24(s1)
	STEP 280, .LE_r1, .LE1_2
	li t0, 1
	sd t0, 304(sp)
	STEP 280, .LE_r1, .LE1_3
	ld t0, 304(sp)
	sd t0, 200(sp)
	STEP 280, .LE_r1, .LE1_4
.LE1_w:
	ld t0, 200(sp)
	beq t0, s2, .LE1_we
	ld t0, 168(sp)
	ld t1, 40(sp)
	add t0, t0, t1
	addi t0, t0, 9
	li t1, 13
	FMOD
	sd t2, 304(sp)
	STEP 280, .LE_r1, .LE1_5
	ld t0, 304(sp)
	sd t0, 56(sp)
	STEP 280, .LE_r1, .LE1_6
	ld t0, 200(sp)
	slli t0, t0, 3
	add t0, s1, t0
	ld t1, -8(t0)
	ld t2, 0(t0)
	add t2, t2, s2
	ld t3, 16(s1)
	add t2, t2, t3
	mul t1, t1, t2
	bnez t1, .LE1_e1
	ld t0, 200(sp)
	slli t1, t0, 3
	add t1, s1, t1
	ld t1, -8(t1)
	add t1, t1, s2
	neg t1, t1
	sd t1, 304(sp)
	sd t0, 328(sp)
	STEP 280, .LE_r1, .LE1_7
	ld t0, 328(sp)
	slli t0, t0, 3
	add t0, s1, t0
	ld t1, 304(sp)
	sd t1, 0(t0)
	STEP 280, .LE_r1, .LE1_8
	j .LE1_c
.LE1_e1:
	ld t0, 168(sp)
	addi t0, t0, 9
	neg t0, t0
	li t1, 17
	FMOD
	sd t2, 304(sp)
	STEP 280, .LE_r1, .LE1_9
	ld t0, 304(sp)
	sd t0, 72(sp)
	STEP 280, .LE_r1, .LE1_10
	ld t0, 40(sp)
	ld t1, 64(sp)
	add t0, t0, t1
	ld t1, 72(sp)
	mul t1, t0, t1
	li t0, 17
	FMOD
	sd t2, 304(sp)
	STEP 280, .LE_r1, .LE1_11
	ld t0, 304(sp)
	sd t0, 64(sp)
	STEP 280, .LE_r1, .LE1_12
.LE1_c:
	ld t0, 200(sp)
	addi t0, t0, 1
	sd t0, 304(sp)
	STEP 280, .LE_r1, .LE1_13
	ld t0, 304(sp)
	sd t0, 200(sp)
	STEP 280, .LE_r1, .LE1_14
	j .LE1_w
.LE1_we:
	ld t0, 40(sp)
	li t1, 11
	FMOD
	sd t2, 304(sp)
	STEP 280, .LE_r1, .LE1_15
	ld t0, 304(sp)
	sd t0, 40(sp)
	STEP 280, .LE_r1, .LE1_16
	ld a0, 168(sp)
	ld a1, 64(sp)
	call h1
	ld t0, 168(sp)
	slli t0, t0, 3
	add t0, s1, t0
	ld t0, -8(t0)
	ld t1, 64(sp)
	addi t1, t1, 1
	sub t0, t0, t1
	snez t0, t0
	sub t0, a0, t0
	sd t0, 304(sp)
	STEP 280, .LE_r1, .LE1_17
	ld t0, 304(sp)
	sd t0, 40(sp)
	STEP 280, .LE_r1, .LE1_18
	sd zero, 280(sp)
	j .LE_r1

.LE_b2:
	li t0, 1
	sd t0, 312(sp)
	STEP 288, .LE_r2, .LE2_1
	ld t0, 312(sp)
	sd t0, 208(sp)
	STEP 288, .LE_r2, .LE2_2
.LE2_w:
	ld t0, 208(sp)
	beq t0, s2, .LE2_we
	slli t0, t0, 3
	add t0, s1, t0
	ld t0, -8(t0)
	li t1, 3
	slt t0, t1, t0
	xori t0, t0, 1
	addi t0, t0, -3
	li t1, 7
	FMOD
	sd t2, 312(sp)
	STEP 288, .LE_r2, .LE2_3
	ld t0, 312(sp)
	sd t0, 64(sp)
	STEP 288, .LE_r2, .LE2_4
	ld t0, 64(sp)
	ld t1, 56(sp)
	sub t0, t0, t1
	snez t0, t0
	addi t0, t0, -9
	li t1, 11
	FMOD
	sd t2, 312(sp)
	STEP 288, .LE_r2, .LE2_5
	ld t0, 312(sp)
	sd t0, 72(sp)
	STEP 288, .LE_r2, .LE2_6
	ld t0, 208(sp)
	addi t0, t0, 1
	sd t0, 312(sp)
	STEP 288, .LE_r2, .LE2_7
	ld t0, 312(sp)
	sd t0, 208(sp)
	STEP 288, .LE_r2, .LE2_8
	j .LE2_w
.LE2_we:
	slti t0, s2, 8
	beqz t0, .LE2_e1
	ld t0, 48(sp)
	ld t1, 0(s4)
	add t0, t0, t1
	ld t1, 40(sp)
	sub t0, t1, t0
	snez t0, t0
	ld t1, 0(s1)
	sub t0, t0, t1
	sd t0, 312(sp)
	ld t1, 168(sp)
	sd t1, 336(sp)
	STEP 288, .LE_r2, .LE2_9
	ld t0, 336(sp)
	slli t0, t0, 3
	add t0, s1, t0
	ld t1, 312(sp)
	sd t1, 0(t0)
	STEP 288, .LE_r2, .LE2_10
	j .LE2_fin
.LE2_e1:
	ld t0, 48(sp)
	mul t0, t0, t0
	ld t1, 40(sp)
	mul t0, t0, t1
	ld t1, 0(s4)
	add t0, t0, t1
	li t1, 11
	FMOD
	sd t2, 312(sp)
	STEP 288, .LE_r2, .LE2_11
	ld t0, 312(sp)
	sd t0, 72(sp)
	STEP 288, .LE_r2, .LE2_12
.LE2_fin:
	sd zero, 288(sp)
	j .LE_r2

.LE_done:
	ld t0, 168(sp)
	addi t0, t0, 1
	sd t0, 168(sp)
	j .L_w274
.L_w274e:
	ld t0, 64(sp)
	addi t0, t0, -6
	li t1, 17
	FMOD
	sd t2, 64(sp)

.L_end115:
	ld t0, 72(sp)
	ld t1, 48(sp)
	sub t0, t0, t1
	ld t1, 40(sp)
	slt t0, t0, t1
	beqz t0, .L_else344
	ld t0, 64(sp)
	li t1, 3
	sub t0, t1, t0
	addi t0, t0, -8
	seqz t0, t0
	sd t0, 24(s1)

	# ---- par F (normal) ----
	la t0, .LF_b1
	sd t0, 280(sp)
	la t0, .LF_b2
	sd t0, 288(sp)
	la t0, .LF_b3
	sd t0, 296(sp)
.LF_loop:
	ld t0, 280(sp)
	beqz t0, .LF_r1
	li s3, 1
	jr t0
.LF_r1:
	ld t0, 288(sp)
	beqz t0, .LF_r2
	li s3, 2
	jr t0
.LF_r2:
	ld t0, 296(sp)
	beqz t0, .LF_r3
	li s3, 3
	jr t0
.LF_r3:
	ld t0, 280(sp)
	ld t1, 288(sp)
	or t0, t0, t1
	ld t1, 296(sp)
	or t0, t0, t1
	bnez t0, .LF_loop
	j .L_end344

.LF_b1:
	li t0, 1
	sd t0, 304(sp)
	STEP 280, .LF_r1, .LF1_1
	ld t0, 304(sp)
	sd t0, 216(sp)
	STEP 280, .LF_r1, .LF1_2
.LF1_w:
	ld t0, 216(sp)
	beq t0, s2, .LF1_we
	slli t0, t0, 3
	add t0, s1, t0
	ld t0, -8(t0)
	ld t1, 40(sp)
	add t0, t0, t1
	sub t0, s2, t0
	seqz t0, t0
	sd t0, 304(sp)
	STEP 280, .LF_r1, .LF1_3
	ld t0, 304(sp)
	sd t0, 56(sp)
	STEP 280, .LF_r1, .LF1_4
	ld t0, 216(sp)
	addi t0, t0, 1
	sd t0, 304(sp)
	STEP 280, .LF_r1, .LF1_5
	ld t0, 304(sp)
	sd t0, 216(sp)
	STEP 280, .LF_r1, .LF1_6
	j .LF1_w
.LF1_we:
	ld a0, 64(sp)
	ld a1, 40(sp)
	call h2
	sd a0, 352(sp)
	ld a0, 40(sp)
	li a1, 5
	call h1
	add a0, a0, s2
	ld t0, 352(sp)
	mul t0, t0, a0
	bnez t0, .LF1_e1
	li t0, 7
	ld t1, 40(sp)
	FMOD
	sd t2, 304(sp)
	STEP 280, .LF_r1, .LF1_7
	ld t0, 304(sp)
	sd t0, 40(sp)
	STEP 280, .LF_r1, .LF1_8
	j .LF1_fin
.LF1_e1:
	ld t0, 64(sp)
	add t0, t0, s2
	li t1, 6
	sub t0, t1, t0
	sd t0, 304(sp)
	STEP 280, .LF_r1, .LF1_9
	ld t0, 304(sp)
	sd t0, 0(s1)
	STEP 280, .LF_r1, .LF1_10
	ld t0, 56(sp)
	ld t1, 40(sp)
	mul t0, t0, t1
	ld t1, 0(s4)
	add t0, t0, t1
	addi t0, t0, -11
	snez t0, t0
	addi t0, t0, -3
	sd t0, 304(sp)
	STEP 280, .LF_r1, .LF1_11
	ld t0, 304(sp)
	sd t0, 0(s1)
	STEP 280, .LF_r1, .LF1_12
.LF1_fin:
	sd zero, 280(sp)
	j .LF_r1

.LF_b2:
	ld t0, 72(sp)
	ld t1, 56(sp)
	add t0, t0, t1
	li t1, 1
	sub t0, t1, t0
	li t1, 23
	FMOD
	sd t2, 312(sp)
	STEP 288, .LF_r2, .LF2_1
	ld t0, 312(sp)
	sd t0, 64(sp)
	STEP 288, .LF_r2, .LF2_2
	li t0, 1
	sd t0, 312(sp)
	STEP 288, .LF_r2, .LF2_3
	ld t0, 312(sp)
	sd t0, 224(sp)
	STEP 288, .LF_r2, .LF2_4
.LF2_w:
	ld t0, 224(sp)
	beq t0, s2, .LF2_we
	ld t0, 0(s4)
	slli t0, t0, 3
	ld t1, 72(sp)
	sub t0, t1, t0
	sd t0, 312(sp)
	STEP 288, .LF_r2, .LF2_5
	ld t0, 312(sp)
	sd t0, 56(sp)
	STEP 288, .LF_r2, .LF2_6
	ld t0, 224(sp)
	addi t0, t0, 1
	sd t0, 312(sp)
	STEP 288, .LF_r2, .LF2_7
	ld t0, 312(sp)
	sd t0, 224(sp)
	STEP 288, .LF_r2, .LF2_8
	j .LF2_w
.LF2_we:
	ld t0, 24(s1)
	li t1, 3
	sub t0, t1, t0
	ld t1, 48(sp)
	slt t0, t1, t0
	xori t0, t0, 1
	ld t1, 72(sp)
	add t0, t1, t0
	sd t0, 312(sp)
	STEP 288, .LF_r2, .LF2_9
	ld t0, 312(sp)
	sd t0, 8(s1)
	STEP 288, .LF_r2, .LF2_10
	ld t0, 72(sp)
	addi t0, t0, 13
	sd t0, 312(sp)
	STEP 288, .LF_r2, .LF2_11
	ld t0, 312(sp)
	sd t0, 24(s1)
	STEP 288, .LF_r2, .LF2_12
	sd zero, 288(sp)
	j .LF_r2

.LF_b3:
	ld t0, 0(s1)
	sub t0, t0, s2
	seqz t0, t0
	ld t1, 0(s4)
	li t2, 9
	sub t2, t2, t1
	sub t2, t2, t0
	ld t0, 56(sp)
	ld t1, 72(sp)
	mul t0, t0, t1
	mul t0, t0, s2
	li t1, 7
	mul t0, t0, t1
	add t2, t2, t0
	li t0, 9
	sub t0, t0, t2
	sd t0, 320(sp)
	STEP 296, .LF_r3, .LF3_1
	ld t0, 320(sp)
	sd t0, 16(s1)
	STEP 296, .LF_r3, .LF3_2
	li t0, 1
	sd t0, 320(sp)
	STEP 296, .LF_r3, .LF3_3
	ld t0, 320(sp)
	sd t0, 232(sp)
	STEP 296, .LF_r3, .LF3_4
.LF3_w:
	ld t0, 232(sp)
	beq t0, s2, .LF3_we
	ld t0, 56(sp)
	li t1, 11
	FMOD
	sd t2, 320(sp)
	STEP 296, .LF_r3, .LF3_5
	ld t0, 320(sp)
	sd t0, 56(sp)
	STEP 296, .LF_r3, .LF3_6
	ld t0, 232(sp)
	addi t0, t0, 1
	sd t0, 320(sp)
	STEP 296, .LF_r3, .LF3_7
	ld t0, 320(sp)
	sd t0, 232(sp)
	STEP 296, .LF_r3, .LF3_8
	j .LF3_w
.LF3_we:
	li t0, 7
	ld t1, 72(sp)
	FMOD
	sd t2, 320(sp)
	STEP 296, .LF_r3, .LF3_9
	ld t0, 320(sp)
	sd t0, 72(sp)
	STEP 296, .LF_r3, .LF3_10
	ld t0, 0(s4)
	ld t1, 64(sp)
	sub t0, t0, t1
	li t1, 7
	FMOD
	sd t2, 320(sp)
	STEP 296, .LF_r3, .LF3_11
	ld t0, 320(sp)
	sd t0, 56(sp)
	STEP 296, .LF_r3, .LF3_12
	sd zero, 296(sp)
	j .LF_r3

.L_else344:
	ld t0, 48(sp)
	ld t1, 64(sp)
	mul t0, t0, t1
	ld t1, 40(sp)
	mul t0, t0, t1
	bnez t0, .L_else378
	li t0, 11
	ld t1, 48(sp)
	FMOD
	sd t2, 48(sp)
	ld t0, 72(sp)
	sub t0, t0, s2
	bnez t0, .L_else380
	ld t0, 0(s4)
	addi t0, t0, -6
	li t1, 17
	FMOD
	sd t2, 56(sp)
	ld t0, 72(sp)
	ld t1, 0(s4)
	mul t1, t0, t1
	ld t2, 0(s1)
	slt t2, t2, t1
	xori t2, t2, 1
	sub t2, t2, t0
	seqz t2, t2
	sub t3, t0, s2
	sub t2, t2, t3
	sub t3, s2, t0
	addi t3, t3, -9
	sub t3, t3, t2
	sd t3, 64(sp)
	j .L_end378
.L_else380:
	ld t0, 64(sp)
	slt t1, s2, t0
	xori t1, t1, 1
	addi t1, t1, 8
	ld t2, 56(sp)
	sub t1, t1, t2
	sd t1, 48(sp)
	addi t1, s2, 7
	sub t1, t1, t0
	sd t1, 56(sp)
	j .L_end378
.L_else378:
	ld t0, 48(sp)
	sub t0, s2, t0
	addi t0, t0, 7
	ld t1, 56(sp)
	slti t1, t1, 7
	sub t0, t0, t1
	sd t0, 48(sp)
	ld t0, 40(sp)
	li t1, -1
	sub t0, t1, t0
	sd t0, 72(sp)
.L_end378:

	# ---- par G (reversed) ----
	la t0, .LG_b1
	sd t0, 280(sp)
	la t0, .LG_b2
	sd t0, 288(sp)
	la t0, .LG_b3
	sd t0, 296(sp)
.LG_loop:
	ld t0, 296(sp)
	beqz t0, .LG_r3
	li s3, 3
	jr t0
.LG_r3:
	ld t0, 288(sp)
	beqz t0, .LG_r2
	li s3, 2
	jr t0
.LG_r2:
	ld t0, 280(sp)
	beqz t0, .LG_r1
	li s3, 1
	jr t0
.LG_r1:
	ld t0, 280(sp)
	ld t1, 288(sp)
	or t0, t0, t1
	ld t1, 296(sp)
	or t0, t0, t1
	bnez t0, .LG_loop
	j .LG_done

.LG_b1:
	li t0, 1
	sd t0, 304(sp)
	STEP 280, .LG_r1, .LG1_1
	ld t0, 304(sp)
	sd t0, 240(sp)
	STEP 280, .LG_r1, .LG1_2
.LG1_w:
	ld t0, 240(sp)
	beq t0, s2, .LG1_we
	ld t1, 56(sp)
	ld t2, 72(sp)
	sub t1, t1, t2
	add t1, t1, s2
	addi t1, t1, -3
	bnez t1, .LG1_e1
	sd zero, 304(sp)
	sd t0, 328(sp)
	STEP 280, .LG_r1, .LG1_3
	ld t0, 328(sp)
	slli t0, t0, 3
	add t0, s1, t0
	ld t1, 304(sp)
	sd t1, 0(t0)
	STEP 280, .LG_r1, .LG1_4
	ld t0, 64(sp)
	li t1, 13
	FMOD
	sd t2, 304(sp)
	STEP 280, .LG_r1, .LG1_5
	ld t0, 304(sp)
	sd t0, 48(sp)
	STEP 280, .LG_r1, .LG1_6
	j .LG1_c
.LG1_e1:
	li t0, 3
	sd t0, 304(sp)
	STEP 280, .LG_r1, .LG1_7
	ld t0, 304(sp)
	sd t0, 56(sp)
	STEP 280, .LG_r1, .LG1_8
	ld t0, 64(sp)
	ld t1, 0(s1)
	slt t0, t0, t1
	xori t0, t0, 1
	ld t1, 240(sp)
	add t0, t1, t0
	sd t0, 304(sp)
	STEP 280, .LG_r1, .LG1_9
	ld t0, 304(sp)
	sd t0, 64(sp)
	STEP 280, .LG_r1, .LG1_10
.LG1_c:
	ld t0, 240(sp)
	addi t0, t0, 1
	sd t0, 304(sp)
	STEP 280, .LG_r1, .LG1_11
	ld t0, 304(sp)
	sd t0, 240(sp)
	STEP 280, .LG_r1, .LG1_12
	j .LG1_w
.LG1_we:
	ld t0, 0(s4)
	slt t0, t0, s2
	xori t0, t0, 1
	li t1, 2
	sub t0, t1, t0
	sd t0, 304(sp)
	STEP 280, .LG_r1, .LG1_13
	ld t0, 304(sp)
	sd t0, 40(sp)
	STEP 280, .LG_r1, .LG1_14
	mv a0, s2
	ld a1, 40(sp)
	call h2
	ld t0, 72(sp)
	addi t0, t0, 3
	slt t0, t0, a0
	xori t0, t0, 1
	sd t0, 304(sp)
	STEP 280, .LG_r1, .LG1_15
	ld t0, 304(sp)
	sd t0, 40(sp)
	STEP 280, .LG_r1, .LG1_16
	sd zero, 280(sp)
	j .LG_r1

.LG_b2:
	li t0, 1
	sd t0, 312(sp)
	STEP 288, .LG_r2, .LG2_1
	ld t0, 312(sp)
	sd t0, 248(sp)
	STEP 288, .LG_r2, .LG2_2
.LG2_w:
	ld t0, 248(sp)
	beq t0, s2, .LG2_we
	slli t1, t0, 3
	add t1, s1, t1
	ld t1, -8(t1)
	ld t2, 0(s1)
	slt t1, t2, t1
	xori t1, t1, 1
	ld t2, 56(sp)
	sub t1, t1, t2
	ld t2, 16(s1)
	sub t2, t2, t0
	sub t2, t2, t1
	sd t2, 312(sp)
	sd t0, 336(sp)
	STEP 288, .LG_r2, .LG2_3
	ld t0, 336(sp)
	slli t0, t0, 3
	add t0, s1, t0
	ld t1, 312(sp)
	sd t1, 0(t0)
	STEP 288, .LG_r2, .LG2_4
	ld t0, 40(sp)
	slli t0, t0, 1
	addi t0, t0, 6
	add t0, t0, s2
	li t1, 17
	FMOD
	sd t2, 312(sp)
	STEP 288, .LG_r2, .LG2_5
	ld t0, 312(sp)
	sd t0, 56(sp)
	STEP 288, .LG_r2, .LG2_6
	ld t0, 64(sp)
	addi t0, t0, -5
	snez t0, t0
	sd t0, 312(sp)
	STEP 288, .LG_r2, .LG2_7
	ld t0, 312(sp)
	sd t0, 0(s1)
	STEP 288, .LG_r2, .LG2_8
	ld t0, 64(sp)
	ld t1, 40(sp)
	add t0, t0, t1
	li t1, 3
	sub t0, t1, t0
	ld t1, 248(sp)
	add t0, t0, t1
	li t1, 13
	FMOD
	sd t2, 312(sp)
	STEP 288, .LG_r2, .LG2_9
	ld t0, 312(sp)
	sd t0, 56(sp)
	STEP 288, .LG_r2, .LG2_10
	ld t0, 248(sp)
	addi t0, t0, 1
	sd t0, 312(sp)
	STEP 288, .LG_r2, .LG2_11
	ld t0, 312(sp)
	sd t0, 248(sp)
	STEP 288, .LG_r2, .LG2_12
	j .LG2_w
.LG2_we:
	ld t0, 64(sp)
	ld t1, 56(sp)
	add t0, t0, t1
	li t1, 11
	FMOD
	sd t2, 312(sp)
	STEP 288, .LG_r2, .LG2_13
	ld t0, 312(sp)
	sd t0, 56(sp)
	STEP 288, .LG_r2, .LG2_14
	sd zero, 288(sp)
	j .LG_r2

.LG_b3:
	ld t0, 48(sp)
	ld t1, 40(sp)
	sub t1, t0, t1
	ld t2, 72(sp)
	slt t1, t2, t1
	xori t1, t1, 1
	add t0, t0, t2
	addi t0, t0, -6
	seqz t0, t0
	ld t2, 56(sp)
	add t0, t0, t2
	sub t1, t1, t0
	sd t1, 320(sp)
	STEP 296, .LG_r3, .LG3_1
	ld t0, 320(sp)
	sd t0, 64(sp)
	STEP 296, .LG_r3, .LG3_2
	li t0, 1
	sd t0, 320(sp)
	STEP 296, .LG_r3, .LG3_3
	ld t0, 320(sp)
	sd t0, 256(sp)
	STEP 296, .LG_r3, .LG3_4
.LG3_w:
	ld t0, 256(sp)
	beq t0, s2, .LG3_we
	ld t1, 64(sp)
	add t1, t1, s2
	ld t2, 72(sp)
	sub t1, t1, t2
	ld t2, 48(sp)
	slli t2, t2, 1
	li t3, 3
	sub t2, t3, t2
	sub t2, t2, t0
	sub t1, t1, t2
	seqz t1, t1
	bnez t1, .LG3_e1
	ld a0, 256(sp)
	li a1, 1
	call h1
	ld t0, 256(sp)
	slt t0, a0, t0
	xori t0, t0, 1
	ld t1, 56(sp)
	ld t2, 16(s1)
	mul t1, t1, t2
	sub t1, t1, t0
	ld t0, 48(sp)
	ld t2, 72(sp)
	add t0, t0, t2
	addi t0, t0, 4
	sub t1, t1, t0
	sd t1, 320(sp)
	STEP 296, .LG_r3, .LG3_5
	ld t0, 320(sp)
	sd t0, 48(sp)
	STEP 296, .LG_r3, .LG3_6
	ld t0, 0(s1)
	li t1, 6
	sub t0, t1, t0
	sd t0, 320(sp)
	ld t1, 256(sp)
	sd t1, 344(sp)
	STEP 296, .LG_r3, .LG3_7
	ld t0, 344(sp)
	slli t0, t0, 3
	add t0, s1, t0
	ld t1, 320(sp)
	sd t1, 0(t0)
	STEP 296, .LG_r3, .LG3_8
	j .LG3_c
.LG3_e1:
	ld t0, 256(sp)
	slli t0, t0, 3
	add t0, s1, t0
	ld t0, -8(t0)
	addi t0, t0, 8
	snez t0, t0
	sd t0, 320(sp)
	STEP 296, .LG_r3, .LG3_9
	ld t0, 320(sp)
	sd t0, 72(sp)
	STEP 296, .LG_r3, .LG3_10
.LG3_c:
	ld t0, 256(sp)
	addi t0, t0, 1
	sd t0, 320(sp)
	STEP 296, .LG_r3, .LG3_11
	ld t0, 320(sp)
	sd t0, 256(sp)
	STEP 296, .LG_r3, .LG3_12
	j .LG3_w
.LG3_we:
	ld a0, 64(sp)
	ld a1, 72(sp)
	call h1
	slti t0, a0, 3
	xori t0, t0, 1
	sd t0, 352(sp)
	mv a0, s2
	ld a1, 48(sp)
	call h2
	ld t0, 352(sp)
	ld t1, 40(sp)
	add t1, t1, s2
	ld t2, 64(sp)
	add t1, t1, t2
	sub t1, t1, t0
	seqz t1, t1
	add t0, a0, t1
	sd t0, 320(sp)
	STEP 296, .LG_r3, .LG3_13
	ld t0, 320(sp)
	sd t0, 56(sp)
	STEP 296, .LG_r3, .LG3_14
	sd zero, 296(sp)
	j .LG_r3

.LG_done:
	# ---- par H (reversed) ----
	la t0, .LH_b1
	sd t0, 280(sp)
	la t0, .LH_b2
	sd t0, 288(sp)
.LH_loop:
	ld t0, 288(sp)
	beqz t0, .LH_r2
	li s3, 2
	jr t0
.LH_r2:
	ld t0, 280(sp)
	beqz t0, .LH_r1
	li s3, 1
	jr t0
.LH_r1:
	ld t0, 280(sp)
	ld t1, 288(sp)
	or t0, t0, t1
	bnez t0, .LH_loop
	j .L_end344

.LH_b1:
	li t0, 1
	sd t0, 304(sp)
	STEP 280, .LH_r1, .LH1_1
	ld t0, 304(sp)
	sd t0, 264(sp)
	STEP 280, .LH_r1, .LH1_2
.LH1_w:
	ld t0, 264(sp)
	beq t0, s2, .LH1_we
	ld t1, 56(sp)
	ld t2, 64(sp)
	ld t3, 0(s4)
	mul t2, t2, t3
	mul t2, t2, t1
	slt t2, t1, t2
	xori t2, t2, 1
	ld t3, 40(sp)
	sub t2, t2, t3
	slli t3, t0, 3
	add t3, s1, t3
	ld t3, 0(t3)
	mul t3, t3, t1
	ld t4, 16(s1)
	slt t3, t3, t4
	xori t3, t3, 1
	sub t2, t2, t3
	li t3, 8
	sub t2, t3, t2
	bnez t2, .LH1_e1
	ld t0, 72(sp)
	li t1, 5
	sub t0, t1, t0
	sd t0, 304(sp)
	STEP 280, .LH_r1, .LH1_3
	ld t0, 304(sp)
	sd t0, 48(sp)
	STEP 280, .LH_r1, .LH1_4
	j .LH1_c
.LH1_e1:
	slli t0, t0, 3
	add t0, s1, t0
	ld t0, 0(t0)
	mul t0, t0, t0
	li t1, 8
	slt t0, t1, t0
	xori t0, t0, 1
	ld t1, 56(sp)
	addi t1, t1, 8
	slt t0, t1, t0
	xori t0, t0, 1
	sd t0, 304(sp)
	STEP 280, .LH_r1, .LH1_5
	ld t0, 304(sp)
	sd t0, 40(sp)
	STEP 280, .LH_r1, .LH1_6
.LH1_c:
	ld t0, 264(sp)
	addi t0, t0, 1
	sd t0, 304(sp)
	STEP 280, .LH_r1, .LH1_7
	ld t0, 304(sp)
	sd t0, 264(sp)
	STEP 280, .LH_r1, .LH1_8
	j .LH1_w
.LH1_we:
	ld t0, 48(sp)
	addi t0, t0, -6
	snez t0, t0
	ld t1, 8(s1)
	sub t1, t1, s2
	add t0, t0, t1
	sd t0, 304(sp)
	STEP 280, .LH_r1, .LH1_9
	ld t0, 304(sp)
	sd t0, 40(sp)
	STEP 280, .LH_r1, .LH1_10
	ld t0, 0(s4)
	ld t1, 56(sp)
	sub t0, t0, t1
	snez t0, t0
	slt t0, s2, t0
	xori t0, t0, 1
	ld t1, 48(sp)
	sub t0, t1, t0
	sd t0, 304(sp)
	STEP 280, .LH_r1, .LH1_11
	ld t0, 304(sp)
	sd t0, 64(sp)
	STEP 280, .LH_r1, .LH1_12
	sd zero, 280(sp)
	j .LH_r1

.LH_b2:
	ld t0, 0(s4)
	ld t1, 72(sp)
	add t0, t0, t1
	ld t1, 64(sp)
	sub t0, t1, t0
	snez t0, t0
	ld t1, 56(sp)
	add t0, t1, t0
	sd t0, 312(sp)
	STEP 288, .LH_r2, .LH2_1
	ld t0, 312(sp)
	sd t0, 24(s1)
	STEP 288, .LH_r2, .LH2_2
	li t0, 1
	sd t0, 312(sp)
	STEP 288, .LH_r2, .LH2_3
	ld t0, 312(sp)
	sd t0, 272(sp)
	STEP 288, .LH_r2, .LH2_4
.LH2_w:
	ld t0, 272(sp)
	beq t0, s2, .LH2_we
	sub t0, t0, s2
	ld t1, 72(sp)
	sub t0, t0, t1
	sd t0, 312(sp)
	STEP 288, .LH_r2, .LH2_5
	ld t0, 312(sp)
	sd t0, 40(sp)
	STEP 288, .LH_r2, .LH2_6
	ld t0, 272(sp)
	addi t0, t0, 1
	sd t0, 312(sp)
	STEP 288, .LH_r2, .LH2_7
	ld t0, 312(sp)
	sd t0, 272(sp)
	STEP 288, .LH_r2, .LH2_8
	j .LH2_w
.LH2_we:
	ld t0, 0(s4)
	li t1, 2
	sub t1, t1, t0
	add t1, t1, s2
	ld t2, 40(sp)
	sub t2, t2, t0
	ld t3, 72(sp)
	add t2, t2, t3
	mul t1, t1, t2
	slli t1, t1, 3
	sd t1, 312(sp)
	STEP 288, .LH_r2, .LH2_9
	ld t0, 312(sp)
	sd t0, 72(sp)
	STEP 288, .LH_r2, .LH2_10
	ld t0, 64(sp)
	li t1, 13
	FMOD
	sd t2, 312(sp)
	STEP 288, .LH_r2, .LH2_11
	ld t0, 312(sp)
	sd t0, 64(sp)
	STEP 288, .LH_r2, .LH2_12
	sd zero, 288(sp)
	j .LH_r2

.L_end344:
	sd zero, 80(sp)
	li t0, 1
	sd t0, 88(sp)
.L_w459:
	ld t0, 88(sp)
	addi t1, s2, 1
	beq t0, t1, .L_w459e
	slli t1, t0, 3
	add t1, s1, t1
	ld t1, -8(t1)
	ld t2, 80(sp)
	li t3, 3
	mul t2, t2, t3
	add t2, t2, t1
	sd t2, 80(sp)
	addi t0, t0, 1
	sd t0, 88(sp)
	j .L_w459
.L_w459e:
	ld t0, 48(sp)
	ld t1, 72(sp)
	ld t2, 40(sp)
	ld t3, 56(sp)
	ld t4, 64(sp)
	slt t5, t0, t1
	xori t5, t5, 1
	sub t5, t5, t0
	sub t5, t5, t1
	sub t5, t5, t2
	slt t6, t1, t0
	mul t6, t4, t6
	add t5, t5, t6
	addi t5, t5, -2
	add t5, t5, t3
	sub t5, t5, t4
	ld t6, 80(sp)
	add a0, t6, t5
	ld ra, 384(sp)
	ld s1, 392(sp)
	ld s2, 400(sp)
	ld s3, 408(sp)
	ld s4, 416(sp)
	addi sp, sp, 432
	ret
