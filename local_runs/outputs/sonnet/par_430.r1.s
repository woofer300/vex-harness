	.option norvc
	.text
	.globl solve
	.equ ARR,0
	.equ N,8
	.equ K,16
	.equ A,24
	.equ B,32
	.equ C,40
	.equ D,48
	.equ I1,56
	.equ I2,64
	.equ I3,72
	.equ I4,80
	.equ I5,88
	.equ I6,96
	.equ I7,104
	.equ I8,112
	.equ I9,120
	.equ I10,128
	.equ I11,136
	.equ I12,144
	.equ I13,152
	.equ I14,160
	.equ I15,168
	.equ I16,176
	.equ I17,184
	.equ I18,192
	.equ I19,200
	.equ I20,208
	.equ I21,216
	.equ I22,224
	.equ I23,232
	.equ I24,240
	.equ S,248
	.equ Q,256
	.equ BR0,264
	.equ BR1,288
	.equ BR2,312
	.equ HX,0
	.equ HY,8
	.equ HT,16

	.macro pshx
	addi sp,sp,-16
	sd t0,0(sp)
	.endm
	.macro pv o
	ld t0,\o(s0)
	pshx
	.endm
	.macro pi v
	li t0,\v
	pshx
	.endm
	.macro sv o
	ld t0,0(sp)
	addi sp,sp,16
	sd t0,\o(s0)
	.endm
	.macro pop2
	ld t0,0(sp)
	ld t1,16(sp)
	addi sp,sp,16
	.endm
	.macro oadd
	pop2
	add t0,t1,t0
	sd t0,0(sp)
	.endm
	.macro osub
	pop2
	sub t0,t1,t0
	sd t0,0(sp)
	.endm
	.macro omul
	pop2
	mul t0,t1,t0
	sd t0,0(sp)
	.endm
	.macro olt
	pop2
	slt t0,t1,t0
	xori t0,t0,1
	sd t0,0(sp)
	.endm
	.macro ole
	pop2
	slt t0,t0,t1
	sd t0,0(sp)
	.endm
	.macro ogt
	pop2
	slt t0,t0,t1
	xori t0,t0,1
	sd t0,0(sp)
	.endm
	.macro oeq
	pop2
	sub t0,t1,t0
	snez t0,t0
	sd t0,0(sp)
	.endm
	.macro one
	pop2
	sub t0,t1,t0
	seqz t0,t0
	sd t0,0(sp)
	.endm
	.macro omod
	pop2
	rem t2,t1,t0
	beqz t2,1f
	xor t3,t2,t0
	bgez t3,1f
	add t2,t2,t0
1:
	sd t2,0(sp)
	.endm
	.macro rd
	ld t0,0(sp)
	ld t1,ARR(s0)
	slli t0,t0,3
	add t0,t0,t1
	ld t0,-8(t0)
	sd t0,0(sp)
	.endm
	.macro wr
	ld t0,0(sp)
	ld t1,16(sp)
	addi sp,sp,32
	ld t2,ARR(s0)
	slli t1,t1,3
	add t1,t1,t2
	sd t0,0(t1)
	.endm
	.macro jz l
	ld t0,0(sp)
	addi sp,sp,16
	beqz t0,\l
	.endm
	.macro jnz l
	ld t0,0(sp)
	addi sp,sp,16
	bnez t0,\l
	.endm
	.macro call2 f
	ld a1,0(sp)
	ld a0,16(sp)
	addi sp,sp,32
	call \f
	addi sp,sp,-16
	sd a0,0(sp)
	.endm
	.macro yld
	addi s11,s11,-1
	bnez s11,9f
	la t0,8f
	sd t0,0(s9)
	jr s10
8:
9:
	.endm
	.macro ps v
	ld t0,0(sp)
	addi sp,sp,16
	sd t0,8(s9)
	yld
	ld t0,8(s9)
	sd t0,\v(s0)
	yld
	.endm
	.macro pa
	ld t0,0(sp)
	ld t1,16(sp)
	addi sp,sp,32
	sd t0,8(s9)
	sd t1,16(s9)
	yld
	ld t0,8(s9)
	ld t1,16(s9)
	ld t2,ARR(s0)
	slli t1,t1,3
	add t1,t1,t2
	sd t0,0(t1)
	yld
	.endm
	.macro fin
	sd zero,0(s9)
	jr s10
	.endm
	.macro dsp off,sl,nx
	ld t0,\off(s0)
	beqz t0,\nx
	li s11,\sl
	addi s9,s0,\off
	la s10,\nx
	jr t0
	.endm
	.macro pst3 a,b,c
	la t0,\a
	sd t0,BR0(s0)
	la t0,\b
	sd t0,BR1(s0)
	la t0,\c
	sd t0,BR2(s0)
	.endm
	.macro pst2 a,b
	la t0,\a
	sd t0,BR0(s0)
	la t0,\b
	sd t0,BR1(s0)
	.endm
	.macro dchk3 l
	ld t0,BR0(s0)
	ld t1,BR1(s0)
	ld t2,BR2(s0)
	or t0,t0,t1
	or t0,t0,t2
	bnez t0,\l
	.endm
	.macro dchk2 l
	ld t0,BR0(s0)
	ld t1,BR1(s0)
	or t0,t0,t1
	bnez t0,\l
	.endm

h2:
	neg a0,a1
	ret

h1:
	addi sp,sp,-48
	sd ra,24(sp)
	sd s0,32(sp)
	mv s0,sp
	sd a0,0(s0)
	sd a1,8(s0)
	pv HX; pv HX; pi 1; pi 4; pi 6; pi 3; osub; ogt; pv HX; oadd; ogt; oeq; oadd; sv HT
	pv HY; pv HX; omul; jnz .H1E
	pv HT; pi 5; pv HY; oadd; pv HY; oadd; pv HX; pv HX; osub; pv HT; pv HT; pv HY; ogt; osub; omul; oadd; omul; sv HT
	j .H1F
.H1E:
	pv HY; pi 5; pv HX; one; pv HX; osub; osub; sv HT
.H1F:
	pv HT; pi 9; osub
	ld a0,0(sp)
	mv sp,s0
	ld ra,24(sp)
	ld s0,32(sp)
	addi sp,sp,48
	ret

solve:
	addi sp,sp,-384
	sd ra,336(sp)
	sd s0,344(sp)
	sd s9,352(sp)
	sd s10,360(sp)
	sd s11,368(sp)
	mv s0,sp
	sd a0,ARR(s0)
	sd a1,N(s0)
	sd a2,K(s0)
	pv N; pv N; osub; sv A
	pv N; pv A; call2 h1; pi 3; pv N; rd; oadd; pi 1; pv A; osub; one; omul; sv B
	pv B; pv A; call2 h1; pi 2; pv B; pi 3; oadd; pv N; osub; pv K; omul; omul; omul; sv C
	pv A; pv B; osub; pv C; osub; pv N; rd; pv B; pi 1; rd; osub; one; oadd; sv D
	pi 1; pv D; pi 3; pv D; omul; osub; wr
	pv A; pv D; oadd; jnz .LBIG
	pi 7; pv A; pi 9; omul; osub; jnz .L2E
	pv K; pv D; pv N; oadd; omul; sv D
	j .L2END
.L2E:
	pst3 .P1b0,.P1b1,.P1b2
.P1a:	dsp BR2,3,.P1b
.P1b:	dsp BR1,2,.P1c
.P1c:	dsp BR0,1,.P1d
.P1d:	dchk3 .P1a
	j .P1e
.P1b0:
	pi 1; ps I1
.W1:	pv N; pv I1; osub; jz .W1x
	pv K; pv N; pi 2; rd; oadd; osub; pi 6; omul; pv N; oadd; pi 3; rd; pv N; pv I1; omul; olt; olt; jnz .E1
	pv D; pi 13; omod; ps D
	j .F1
.E1:
	pv D; pi 3; rd; pv C; olt; pv A; pi 4; oadd; pv B; ogt; osub; osub; ps B
.F1:
	pv I1; pi 1; oadd; ps I1
	j .W1
.W1x:
	pv C; pi 11; omod; ps C
	pi 7; pv N; pv B; oadd; osub; pi 17; omod; ps B
	fin
.P1b1:
	pi 1; ps I2
.W2:	pv N; pv I2; osub; jz .W2x
	pi 13; pv N; pv K; osub; pi 1; ogt; omod; ps B
	pi 9; pv D; osub; pv N; oadd; pv B; pi 5; ogt; ogt; jnz .E2
	pi 11; pv K; pv I2; pv N; osub; omul; pi 6; osub; pv K; pv C; oadd; olt; omod; ps B
	j .F2
.E2:
	pv I2; pv B; pi 4; osub; pa
.F2:
	pv I2; pi 1; oadd; ps I2
	j .W2
.W2x:
	pv B; pi 4; rd; osub; ps C
	fin
.P1b2:
	pi 1; ps I3
.W3:	pv N; pv I3; osub; jz .W3x
	pv A; pi 9; pv N; rd; one; pv I3; pv A; pi 7; oadd; oadd; ogt; osub; pv I3; ogt; jnz .E3
	pv A; pi 23; omod; ps A
	pi 2; rd; pv B; oeq; pi 13; omod; ps D
	j .F3
.E3:
	pv K; pv I3; pv N; osub; rd; oadd; ps K
	pv A; pi 11; omod; ps A
	pv N; pv N; pv I3; osub; rd; pv C; ogt; osub; ps K
.F3:
	pv I3; pi 1; oadd; ps I3
	j .W3
.W3x:
	pv D; pi 11; omod; ps D
	pv N; rd; pi 2; osub; pi 11; omod; ps K
	fin
.P1e:
	pv D; pv A; oadd; pi 1; rd; pv B; one; omul; sv C
	pi 2; pi 4; rd; pv C; pv D; omul; ogt; wr
	pi 1; sv I5
.W5:	pv N; pv I5; osub; jz .W5x
	pv B; pv A; pv K; oadd; oadd; pv B; pv N; pv B; oeq; pv I5; pv N; osub; rd; osub; osub; osub; jnz .E5
	pv N; pv I5; pv A; oadd; pv I5; osub; osub; jnz .E5b
	pv I5; pv D; pv N; pv I5; osub; rd; omul; pv K; pv N; pv I5; osub; oadd; oadd; oeq; sv B
	pi 3; pv N; pv N; ogt; one; sv K
	j .F5
.E5b:
	pi 1; pv N; oadd; pv I5; oadd; pi 17; omod; sv K
	pv D; pv I5; rd; pv I5; rd; osub; oadd; sv C
	pv C; pv I5; pi 6; pv I5; osub; osub; oadd; sv C
	j .F5
.E5:
	pst2 .P2b0,.P2b1
.P2a:	dsp BR0,1,.P2b
.P2b:	dsp BR1,2,.P2c
.P2c:	dchk2 .P2a
	j .P2e
.P2b0:
	pi 23; pv A; omod; ps A
	pi 1; ps I6
.W6:	pv N; pv I6; osub; jz .W6x
	pv I6; rd; pv N; rd; pv K; osub; oadd; jnz .E6
	pv C; pi 7; omod; ps C
	pi 13; pv A; omod; ps A
	j .F6
.E6:
	pv I6; pv I6; pv B; osub; oadd; ps K
	pv N; pv I6; osub; rd; pv A; pv I6; call2 h1; pv I6; rd; omul; omul; ps A
.F6:
	pv I6; pi 1; oadd; ps I6
	j .W6
.W6x:
	pi 8; pv I5; rd; pv A; oadd; oeq; ps B
	fin
.P2b1:
	pv K; pi 3; omul; pv I5; rd; oeq; pi 17; omod; ps K
	pi 1; ps I7
.W7:	pv N; pv I7; osub; jz .W7x
	pi 6; pi 1; pv I7; rd; pv B; osub; pv B; oadd; pv C; osub; oadd; osub; ps A
	pv I7; pi 1; oadd; ps I7
	j .W7
.W7x:
	pv K; pv C; pv K; oeq; osub; jnz .E7
	pv B; pv N; pv I5; osub; rd; pi 4; oeq; osub; ps K
	pv I5; rd; pi 1; pv I5; rd; ogt; ogt; pi 11; omod; ps A
	j .F7
.E7:
	pv C; pi 9; pv A; oadd; osub; pv N; pv K; pi 1; omul; oadd; osub; pv K; pv K; pv K; pi 8; pi 2; oeq; one; pv C; ogt; osub; osub; oadd; ps D
.F7:
	fin
.P2e:
.F5:
	pv N; pv D; ogt; jnz .E8
	pi 17; pv N; pv N; rd; osub; omod; sv A
	pv C; pv B; call2 h1; pv K; pv N; pv I5; osub; rd; pv I5; pv N; osub; rd; omul; pv I5; olt; osub; oadd; jnz .E9
	pv I5; pv A; pi 4; pi 3; pi 9; osub; osub; one; wr
	j .F9
.E9:
	pv B; pv I5; pi 1; oadd; rd; oeq; pv I5; rd; osub; sv C
	pi 7; pi 4; pv K; pv N; osub; oadd; oadd; pv K; osub; pi 13; omod; sv C
	pv N; pv I5; pi 1; pv I5; oadd; rd; ogt; oadd; pv A; oeq; sv C
.F9:
	j .F8
.E8:
	pi 1; pv C; pv D; ogt; pi 8; ole; pv K; olt; wr
	pv I5; pi 1; rd; pv N; pv I5; osub; rd; pv K; pi 3; osub; osub; one; wr
.F8:
	pv N; pv B; call2 h1; pi 2; pv N; osub; pv I5; pi 1; oadd; rd; oadd; pi 7; one; omul; jnz .E10
	pst3 .P3b0,.P3b1,.P3b2
.P3a:	dsp BR2,3,.P3b
.P3b:	dsp BR1,2,.P3c
.P3c:	dsp BR0,1,.P3d
.P3d:	dchk3 .P3a
	j .P3e
.P3b0:
	pv N; pv K; pv C; pv I5; osub; oadd; ogt; ps C
	pi 1; ps I8
.W8:	pv N; pv I8; osub; jz .W8x
	pv I5; pv I8; osub; jnz .E11
	pv K; pi 23; omod; ps K
	j .F11
.E11:
	pv I8; pi 6; pi 1; one; pa
	pv C; pv K; pi 1; rd; ogt; olt; ps K
	pv C; pv N; call2 h2; pv N; pi 4; rd; osub; oadd; ps K
.F11:
	pv I8; pi 1; oadd; ps I8
	j .W8
.W8x:
	pv C; pv K; pv D; pi 7; omul; oeq; oadd; jnz .E12
	pv N; pv I5; osub; pv N; rd; pi 3; pv C; oadd; oadd; pv B; osub; pa
	pv N; pv I5; osub; pv C; pv N; pv I5; ogt; oadd; pa
	j .F12
.E12:
	pv I5; pv A; pv K; pv I5; pi 1; oadd; rd; pv B; oadd; ole; omul; pa
	pi 1; pi 4; pv N; pv I5; call2 h2; oeq; pv A; osub; pa
	pi 9; pi 3; omul; pi 13; omod; ps D
.F12:
	fin
.P3b1:
	pv I5; pi 8; pv N; omul; pa
	pi 1; ps I9
.W9:	pv I9; pv N; osub; jz .W9x
	pv B; pv A; call2 h2; pi 1; osub; ps D
	pv I9; pi 1; oadd; ps I9
	j .W9
.W9x:
	pv D; pi 11; omod; ps D
	fin
.P3b2:
	pi 1; ps I10
.W10:	pv N; pv I10; osub; jz .W10x
	pv B; pv B; omul; pi 17; omod; ps D
	pv B; pi 6; pi 6; oeq; osub; ps D
	pv I10; pi 1; oadd; ps I10
	j .W10
.W10x:
	pv I5; pi 1; pi 2; oeq; pv N; rd; osub; pa
	fin
.P3e:
	pi 7; pv I5; ole; pi 13; omod; sv C
	j .F10
.E10:
	pv I5; pv C; pi 3; osub; pv I5; pi 1; oadd; rd; osub; wr
	pv K; pv K; oadd; pi 17; omod; sv D
	pv A; pi 17; omod; sv A
.F10:
	pv I5; pi 1; oadd; sv I5
	j .W5
.W5x:
.L2END:
	pv B; pi 5; omul; jnz .E13
	pi 1; sv I11
.W11:	pv N; pv I11; osub; jz .W11x
	pv I11; rd; pi 4; pv C; osub; osub; jnz .E14
	pst3 .P4b0,.P4b1,.P4b2
.P4a:	dsp BR0,1,.P4b
.P4b:	dsp BR1,2,.P4c
.P4c:	dsp BR2,3,.P4d
.P4d:	dchk3 .P4a
	j .P4e
.P4b0:
	pi 1; ps I12
.W12:	pv I12; pv N; osub; jz .W12x
	pi 0; pi 7; pi 1; pi 3; rd; oadd; pi 8; one; pv I11; pv I12; call2 h1; pv N; omul; oadd; oadd; pa
	pv I12; pi 1; oadd; ps I12
	j .W12
.W12x:
	pv D; pv A; oadd; ps K
	pi 1; pi 6; oeq; pv A; oadd; pv I11; rd; pv N; oadd; oadd; jnz .E15
	pi 4; rd; pv N; pi 4; osub; pv I11; pv N; osub; rd; oadd; olt; ps D
	j .F15
.E15:
	pv N; pv I11; osub; pv K; pi 2; pv B; pi 8; call2 h1; osub; ole; pa
.F15:
	fin
.P4b1:
	pi 0; pv A; pi 5; pv K; pv K; oadd; pv C; oadd; ogt; pv C; osub; osub; pa
	pi 1; ps I13
.W13:	pv N; pv I13; osub; jz .W13x
	pv I13; pv I11; call2 h2; pv N; pv I13; osub; rd; osub; pv D; osub; jnz .E16
	pv A; pi 8; osub; pv C; ogt; ps C
	pi 1; pv B; pi 2; one; pa
	j .F16
.E16:
	pv I13; pi 1; oadd; rd; pv D; oadd; ps A
.F16:
	pv I13; pi 1; oadd; ps I13
	j .W13
.W13x:
	pv N; pv I11; osub; pi 4; pv B; oadd; pa
	pi 1; pi 8; pv I11; osub; osub; ps D
	fin
.P4b2:
	pi 1; ps I14
.W14:	pv N; pv I14; osub; jz .W14x
	pv I14; pv I11; pv C; call2 h1; pv K; pi 8; oadd; oadd; pa
	pv I11; pi 4; pv N; pv I14; osub; rd; oadd; olt; jnz .E17
	pi 1; rd; pv N; pv I14; rd; omul; olt; ps K
	pv I14; pv I11; pv I14; rd; pi 6; oadd; oadd; oadd; ps C
	j .F17
.E17:
	pv I14; pv N; pi 2; rd; pi 8; pi 1; rd; osub; one; osub; pa
.F17:
	pv I14; pi 1; oadd; ps I14
	j .W14
.W14x:
	pv N; rd; pv N; pv I11; osub; rd; pv N; pv I11; osub; rd; olt; omul; jnz .E18
	pi 13; pv K; omod; ps K
	j .F18
.E18:
	pv C; pv I11; pi 1; oadd; rd; pv B; osub; oadd; ps D
	pi 5; pi 2; pv I11; rd; omul; osub; pv I11; pi 1; oadd; rd; osub; ps K
	pv B; pi 7; pv A; pv A; osub; oadd; olt; ps B
.F18:
	fin
.P4e:
	j .F14
.E14:
	pi 3; rd; pv D; osub; pv N; osub; pv I11; ole; pv K; oeq; jnz .E19
	pv I11; pv B; olt; pv C; osub; pi 1; pi 9; pv D; oadd; omul; oadd; sv A
	pv I11; pv N; osub; pv K; pv A; pi 7; ogt; oadd; wr
	j .F19
.E19:
	pv B; pv I11; rd; pi 6; osub; pi 8; oadd; pi 5; oeq; oadd; sv D
	pi 2; pv N; pv I11; osub; rd; pv D; oadd; oadd; sv K
.F19:
	pv A; pv I11; oadd; jnz .E20
	pi 1; rd; pv D; pv K; pv A; pv C; oadd; oadd; one; pv C; oadd; oadd; sv K
	j .F20
.E20:
	pv C; pv N; rd; pv I11; pv B; pv K; pv C; ole; omul; one; pv N; oadd; osub; ogt; sv K
	pv D; pi 13; omod; sv D
	pv I11; rd; pv D; osub; pv K; pv N; pv D; pv D; ogt; oadd; pv D; pv I11; rd; osub; osub; pi 9; oeq; pv B; pv D; call2 h2; oadd; oadd; ogt; sv K
.F20:
	pv K; pi 7; omod; sv K
.F14:
	pv I11; pi 1; oadd; pv A; osub; pv N; pv I11; osub; rd; pv A; pv A; pi 1; osub; omul; osub; oadd; jnz .E21
	pst3 .P5b0,.P5b1,.P5b2
.P5a:	dsp BR0,1,.P5b
.P5b:	dsp BR1,2,.P5c
.P5c:	dsp BR2,3,.P5d
.P5d:	dchk3 .P5a
	j .P5e
.P5b0:
	pi 4; pv C; ogt; pi 23; omod; ps K
	pi 1; ps I15
.W15:	pv N; pv I15; osub; jz .W15x
	pv D; pv I15; osub; ps A
	pi 3; pv I11; pv K; pv K; omul; oadd; pa
	pv I15; pi 1; oadd; ps I15
	j .W15
.W15x:
	pv N; pv A; olt; jnz .E22
	pv I11; pv B; pv A; pv I11; pv N; osub; rd; osub; osub; pa
	j .F22
.E22:
	pv I11; pv A; pv I11; pv B; ogt; oadd; pa
	pv D; pv A; osub; pv I11; osub; pv K; pv N; pv I11; osub; rd; oadd; pi 2; pv K; pv K; osub; osub; ogt; pi 3; rd; osub; oadd; ps D
.F22:
	pv I11; pi 4; pv C; olt; pa
	fin
.P5b1:
	pi 17; pi 4; pv D; pv B; osub; olt; omod; ps A
	pi 1; ps I16
.W16:	pv N; pv I16; osub; jz .W16x
	pv A; pi 17; omod; ps A
	pv I16; pi 1; oadd; ps I16
	j .W16
.W16x:
	pv K; pv I11; pv K; pv I11; pi 1; oadd; rd; oadd; pi 3; oeq; oadd; oadd; ps D
	pv N; rd; pi 2; pv D; osub; pi 8; osub; osub; jnz .E23
	pv C; pv C; pi 3; pv A; one; pv I11; oadd; olt; oadd; ps A
	j .F23
.E23:
	pv B; pi 5; pv N; pv I11; osub; rd; pv I11; pv N; osub; rd; osub; oadd; osub; ps B
.F23:
	fin
.P5b2:
	pi 1; ps I17
.W17:	pv N; pv I17; osub; jz .W17x
	pv N; pv I17; osub; pv I11; pi 5; pv D; pi 3; oadd; oadd; omul; pa
	pv I17; pi 1; oadd; ps I17
	j .W17
.W17x:
	pv N; pv I11; osub; pv A; pi 3; pi 1; pv N; pv I11; osub; rd; oadd; oadd; one; pa
	pv C; pv B; pv A; pv B; pv C; omul; osub; osub; pv K; ogt; osub; ps B
	fin
.P5e:
	pv A; pv N; osub; jnz .E24
	pv I11; pv K; call2 h2; pv N; pv N; call2 h2; pv A; one; osub; sv K
	pi 6; pv I11; rd; pv N; omul; ogt; pv A; ogt; pv I11; osub; sv B
	j .F24
.E24:
	pv K; pi 9; olt; sv B
	pv I11; pi 3; rd; pv N; rd; pv N; oadd; pv C; oadd; pi 1; oadd; osub; pv N; osub; pa_dummy_skip
.F24:
	j .F21
.E21:
	pi 23; pv D; omod; sv D
	pi 3; pi 4; pv A; oadd; osub; sv A
.F21:
	pst2 .P6b0,.P6b1
.P6a:	dsp BR0,1,.P6b
.P6b:	dsp BR1,2,.P6c
.P6c:	dchk2 .P6a
	j .P6e
.P6b0:
	pi 1; ps I18
.W18:	pv N; pv I18; osub; jz .W18x
	pi 4; pi 8; omul; pv D; oeq; pv I18; rd; ogt; jnz .E28
	pv I18; pv D; pi 6; pv N; pv I18; osub; rd; osub; oadd; pa
	j .F28
.E28:
	pv I18; pv K; pv N; osub; pi 9; pv N; pi 9; oeq; pv B; pv D; osub; oadd; osub; omul; pa
	pv D; pv I11; osub; pv I18; osub; pi 17; omod; ps A
.F28:
	pv N; rd; pv C; oadd; pv B; pv B; call2 h2; oadd; ps A
	pv I18; pi 1; oadd; ps I18
	j .W18
.W18x:
	pi 6; pv I11; rd; omul; pv B; oadd; ps C
	pi 1; pv K; pv B; one; pv K; osub; omul; pi 11; omod; ps C
	fin
.P6b1:
	pv D; pv N; pv B; osub; osub; ps A
	pi 1; ps I19
.W19:	pv I19; pv N; osub; jz .W19x
	pi 9; pv A; pv C; call2 h2; pv N; omul; oadd; jnz .E29
	pv I19; pv I11; pi 2; ole; pv D; pv A; pi 9; osub; oadd; omul; pv I11; oadd; pa
	j .F29
.E29:
	pi 5; pv C; pi 5; pi 3; ole; oadd; omul; pi 8; oadd; ps C
	pi 4; rd; pi 7; omul; ps C
.F29:
	pv N; pv I19; osub; rd; pv N; pi 5; ogt; osub; jnz .E30
	pv A; pi 23; omod; ps A
	pv D; pi 17; omod; ps D
	j .F30
.E30:
	pv N; pv I19; osub; rd; pv D; pi 4; rd; oadd; osub; ps B
.F30:
	pv I19; pi 1; oadd; ps I19
	j .W19
.W19x:
	pi 9; pv I11; omul; jnz .E31
	pv I11; pv I11; pv D; pv N; osub; olt; pa
	pv C; pi 7; pv N; osub; oadd; ps K
	j .F31
.E31:
	pi 8; pi 4; rd; pi 6; pv I11; oeq; pv I11; oadd; osub; oadd; ps D
.F31:
	fin
.P6e:
	pv I11; pi 1; oadd; sv I11
	j .W11
.W11x:
	j .LFINAL
.E13:
	pi 1; sv I20
.W20:	pv N; pv I20; osub; jz .W20x
	pi 11; pv C; pi 7; osub; pv A; osub; omod; sv B
	pv N; pv I20; osub; rd; pv I20; rd; pv N; pv N; pv I20; osub; rd; osub; osub; osub; pi 13; omod; sv C
	pi 8; pv D; osub; jnz .E25
	pv I20; pv I20; pv A; one; wr
	j .F25
.E25:
	pv N; pv I20; osub; pv D; pi 3; omul; pv I20; rd; osub; wr
	pi 3; pv K; pi 3; rd; oadd; oadd; pi 1; pv I20; oadd; rd; oadd; pv N; pv I20; osub; rd; pv A; pi 2; pi 4; rd; pv I20; oadd; omul; oadd; osub; oadd; jnz .E26
	pv I20; pv I20; pv A; one; pi 2; rd; pv K; pv A; pv K; oadd; omul; pv N; rd; oadd; pi 7; osub; osub; oadd; wr
	j .F26
.E26:
	pv C; pi 17; omod; sv C
.F26:
	pv C; pv K; oadd; pv I20; pi 1; oadd; rd; omul; pi 17; omod; sv B
.F25:
	pv I20; pi 1; oadd; sv I20
	j .W20
.W20x:
	j .LFINAL
.LBIG:
	pi 3; pi 6; pi 3; rd; olt; osub; pi 3; ole; sv D
	pi 1; sv I21
.W21:	pv N; pv I21; osub; jz .W21x
	pst3 .P7b0,.P7b1,.P7b2
.P7a:	dsp BR2,3,.P7b
.P7b:	dsp BR1,2,.P7c
.P7c:	dsp BR0,1,.P7d
.P7d:	dchk3 .P7a
	j .P7e
.P7b0:
	pi 1; ps I22
.W22:	pv N; pv I22; osub; jz .W22x
	pv I22; pi 6; osub; pv N; rd; pv A; omul; oadd; ps D
	pi 3; pv N; pv B; pv I22; rd; pv I22; oeq; osub; pv A; pv I21; pv B; call2 h2; osub; osub; osub; pa
	pv I22; pi 1; oadd; ps I22
	j .W22
.W22x:
	pv A; pi 17; omod; ps A
	fin
.P7b1:
	pv N; pi 2; osub; ps B
	pi 1; ps I23
.W23:	pv N; pv I23; osub; jz .W23x
	pv N; pv K; osub; pi 7; omod; ps C
	pv I23; pi 1; oadd; ps I23
	j .W23
.W23x:
	pi 6; pi 3; pv B; oadd; pv D; oadd; osub; pv B; osub; ps C
	pi 3; pi 2; pv B; osub; omul; ps K
	fin
.P7b2:
	pi 1; ps I24
.W24:	pv N; pv I24; osub; jz .W24x
	pi 8; pv N; pv C; call2 h2; oadd; jnz .E27
	pv I24; pi 5; pi 7; pv N; rd; pi 2; oadd; oadd; osub; pa
	j .F27
.E27:
	pv I24; pi 1; oadd; rd; pv C; pv A; osub; osub; ps C
	pv A; pi 7; omod; ps A
.F27:
	pv I21; pv D; pi 9; osub; oadd; pv I24; pv N; oadd; osub; pi 17; omod; ps B
	pv I24; pi 1; oadd; ps I24
	j .W24
.W24x:
	pv I21; pi 4; rd; pi 9; pi 2; rd; pv D; oeq; oadd; pv A; omul; pi 2; rd; ogt; pv I21; rd; pv C; osub; pv A; oadd; oadd; oadd; oadd; ps D
	pv I21; rd; pi 6; oadd; pv D; osub; pi 2; pv I21; oadd; oadd; ps C
	fin
.P7e:
	pv N; pv I21; osub; pi 3; pv B; oadd; pv C; oadd; pi 3; oadd; wr
	pv I21; pi 1; oadd; sv I21
	j .W21
.W21x:
	pv K; pv A; oadd; sv B
.LFINAL:
	pi 0; sv S
	pi 1; sv Q
.WF:	pv N; pi 1; oadd; pv Q; osub; jz .WFX
	pv S; pi 3; omul; pv Q; rd; oadd; sv S
	pv Q; pi 1; oadd; sv Q
	j .WF
.WFX:
	pv S; pi 2; pv A; osub; pv B; pi 6; pv C; pv B; omul; oadd; osub; pv B; oadd; pi 5; pv B; pv C; pi 4; one; osub; osub; osub; osub; oadd
	ld a0,0(sp)
	mv sp,s0
	ld ra,336(sp)
	ld s0,344(sp)
	ld s9,352(sp)
	ld s10,360(sp)
	ld s11,368(sp)
	addi sp,sp,384
	ret
