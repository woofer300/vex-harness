	.text
	.equ v_arr,0
	.equ v_n,8
	.equ v_k,16
	.equ v_a,24
	.equ v_b,32
	.equ v_c,40
	.equ v_d,48
	.equ v_s,56
	.equ v_q,64
	.equ v_i1,72
	.equ v_i2,80
	.equ v_i3,88
	.equ v_i4,96
	.equ v_i5,104
	.equ v_i6,112
	.equ v_i7,120
	.equ v_i8,128
	.equ v_i9,136
	.equ v_i10,144
	.equ v_i11,152
	.equ v_i12,160
	.equ v_i13,168
	.equ v_i14,176
	.equ v_i15,184
	.equ v_i16,192
	.equ v_i17,200
	.equ v_i18,208
	.equ v_i19,216
	.equ v_i20,224
	.equ v_i21,232
	.equ v_i22,240
	.equ v_i23,248
	.equ v_i24,256
	.equ v_x,16
	.equ v_y,24
	.equ v_t,32
	.equ TV0,264
	.equ TI0,272
	.equ TV1,280
	.equ TI1,288
	.equ TV2,296
	.equ TI2,304
	.equ PC0,312
	.equ PC1,320
	.equ PC2,328
	.equ CUR,336
	.equ NB,344
	.equ REV,352
	.equ DONE,360

	.macro kC n
	li t1,\n
	sd t1,0(s11)
	addi s11,s11,8
	.endm
	.macro kV x
	ld t1,v_\x(s0)
	sd t1,0(s11)
	addi s11,s11,8
	.endm
	.macro kSV x
	addi s11,s11,-8
	ld t1,0(s11)
	sd t1,v_\x(s0)
	.endm
	.macro kAR
	ld t1,-8(s11)
	ld t2,v_arr(s0)
	slli t1,t1,3
	add t1,t1,t2
	ld t1,-8(t1)
	sd t1,-8(s11)
	.endm
	.macro kSA
	addi s11,s11,-16
	ld t1,0(s11)
	ld t2,8(s11)
	ld t3,v_arr(s0)
	slli t1,t1,3
	add t1,t1,t3
	sd t2,0(t1)
	.endm
	.macro kP r
	addi s11,s11,-8
	.if \r
	ld t2,-8(s11)
	ld t1,0(s11)
	.else
	ld t1,-8(s11)
	ld t2,0(s11)
	.endif
	.endm
	.macro kQ
	sd t1,-8(s11)
	.endm
	.macro oADD r
	kP \r
	add t1,t1,t2
	kQ
	.endm
	.macro oSUB r
	kP \r
	sub t1,t1,t2
	kQ
	.endm
	.macro oMUL r
	kP \r
	mul t1,t1,t2
	kQ
	.endm
	.macro oMOD r
	kP \r
	rem t3,t1,t2
	beqz t3,1f
	xor t4,t3,t2
	bgez t4,1f
	add t3,t3,t2
1:
	mv t1,t3
	kQ
	.endm
	.macro oEQ r
	kP \r
	xor t1,t1,t2
	snez t1,t1
	kQ
	.endm
	.macro oNE r
	kP \r
	xor t1,t1,t2
	seqz t1,t1
	kQ
	.endm
	.macro oLT r
	kP \r
	slt t1,t1,t2
	xori t1,t1,1
	kQ
	.endm
	.macro oLE r
	kP \r
	slt t1,t2,t1
	kQ
	.endm
	.macro oGT r
	kP \r
	slt t1,t2,t1
	xori t1,t1,1
	kQ
	.endm
	.macro kJNZ l
	addi s11,s11,-8
	ld t1,0(s11)
	bnez t1,\l
	.endm
	.macro kJZ l
	addi s11,s11,-8
	ld t1,0(s11)
	beqz t1,\l
	.endm
	.macro kRET l
	addi s11,s11,-8
	ld a0,0(s11)
	j \l
	.endm
	.macro kCALL f
	addi s11,s11,-16
	ld a0,0(s11)
	ld a1,8(s11)
	call \f
	sd a0,0(s11)
	addi s11,s11,8
	.endm
	.macro kSTEP j
	addi s1,s1,-1
	bnez s1,2f
	lla t0,1f
	sd t0,PC\j(s0)
	j sched
1:
2:
	.endm
	.macro kPV j
	addi s11,s11,-8
	ld t1,0(s11)
	sd t1,TV\j(s0)
	.endm
	.macro kPA j
	addi s11,s11,-16
	ld t1,0(s11)
	ld t2,8(s11)
	sd t1,TI\j(s0)
	sd t2,TV\j(s0)
	.endm
	.macro kWV j,x
	ld t1,TV\j(s0)
	sd t1,v_\x(s0)
	.endm
	.macro kWA j
	ld t1,TI\j(s0)
	ld t2,TV\j(s0)
	ld t3,v_arr(s0)
	slli t1,t1,3
	add t1,t1,t3
	sd t2,0(t1)
	.endm
	.macro kPSV j,x
	kPV \j
	kSTEP \j
	kWV \j,\x
	kSTEP \j
	.endm
	.macro kPSA j
	kPA \j
	kSTEP \j
	kWA \j
	kSTEP \j
	.endm
	.macro kFIN j
	sd zero,PC\j(s0)
	j sched
	.endm
	.macro kPAR3 rev,done,b0,b1,b2
	lla t0,\b0
	sd t0,PC0(s0)
	lla t0,\b1
	sd t0,PC1(s0)
	lla t0,\b2
	sd t0,PC2(s0)
	lla t0,\done
	sd t0,DONE(s0)
	li t0,3
	sd t0,NB(s0)
	li t0,\rev
	sd t0,REV(s0)
	li t0,2
	sd t0,CUR(s0)
	j sched
	.endm
	.macro kPAR2 rev,done,b0,b1
	lla t0,\b0
	sd t0,PC0(s0)
	lla t0,\b1
	sd t0,PC1(s0)
	sd zero,PC2(s0)
	lla t0,\done
	sd t0,DONE(s0)
	li t0,2
	sd t0,NB(s0)
	li t0,\rev
	sd t0,REV(s0)
	li t0,1
	sd t0,CUR(s0)
	j sched
	.endm

h1:
	addi sp,sp,-256
	sd s0,0(sp)
	sd s11,8(sp)
	mv s0,sp
	addi s11,sp,64
	sd a0,v_x(s0)
	sd a1,v_y(s0)
	kV x; kV x; kC 1; kC 4; kC 3; kC 6; oSUB 1; oGT 0; kV x; oADD 0; oGT 0; oEQ 0; oADD 0; kSV t
	kV y; kV x; oMUL 0; kJNZ h1e
	kV t; kC 5; kV y; oADD 0; kV y; oADD 1; kV x; kV x; oSUB 0; kV t; kV y; kV t; oGT 1; oSUB 0; oMUL 0; oADD 0; oMUL 0; kSV t
	j h1x
h1e:
	kV y; kC 5; kV x; oNE 0; kV x; oSUB 0; oSUB 0; kSV t
h1x:
	kV t; kC 9; oSUB 0; kRET h1r
h1r:
	ld s11,8(sp)
	ld s0,0(sp)
	addi sp,sp,256
	ret

h2:
	addi sp,sp,-256
	sd s0,0(sp)
	sd s11,8(sp)
	mv s0,sp
	addi s11,sp,64
	sd a0,v_x(s0)
	sd a1,v_y(s0)
	kC 5; kV x; kC 1; oSUB 0; kV x; kV x; oLT 0; oADD 0; oSUB 0; kSV t
	kV x; kV y; oLE 1; kV x; kV t; kV x; oEQ 0; oNE 0; oSUB 0; kV x; oSUB 0; kJNZ h2e
	kV x; kC 2; kC 1; oMUL 0; kV x; oADD 0; kV x; oADD 0; kV x; oADD 0; oSUB 1; kSV t
	j h2x
h2e:
	kC 8; kV t; oADD 1; kV y; kC 1; oADD 0; oMUL 0; kV x; kV y; oSUB 0; oGT 0; kSV t
h2x:
	kV y; kV x; oSUB 1; kV x; oSUB 0; kRET h2r
h2r:
	ld s11,8(sp)
	ld s0,0(sp)
	addi sp,sp,256
	ret

	.globl solve
solve:
	addi sp,sp,-1024
	sd ra,368(sp)
	sd s0,376(sp)
	sd s1,384(sp)
	sd s11,392(sp)
	mv s0,sp
	addi s11,sp,400
	sd a0,v_arr(s0)
	sd a1,v_n(s0)
	sd a2,v_k(s0)
	kV n; kV n; oSUB 0; kSV a
	kV n; kV a; kCALL h1; kC 3; kV n; kAR; oADD 0; kV a; kC 1; oSUB 1; oNE 0; oMUL 0; kSV b
	kV b; kV a; kCALL h1; kC 2; kV b; kC 3; oADD 0; kV n; oSUB 0; kV k; oMUL 1; oMUL 0; oMUL 0; kSV c
	kV a; kV b; oSUB 0; kV c; oSUB 0; kV n; kAR; kC 1; kAR; kV b; oSUB 1; oNE 0; oADD 0; kSV d
	kC 1; kV d; kC 3; kV d; oMUL 0; oSUB 0; kSA
	kV a; kV d; oADD 0; kJNZ e116
	kC 7; kV a; kC 9; oMUL 1; oSUB 0; kJNZ e117
	kV k; kV d; kV n; oADD 0; oMUL 0; kSV d
	j x117
e117:
	kPAR3 1,Pad,Pa0,Pa1,Pa2
Pa0:
	kC 1; kPSV 0,i1
w122:
	kV n; kV i1; oSUB 0; kJZ y122
	kV k; kC 2; kAR; kV n; oADD 1; oSUB 0; kC 6; oMUL 0; kV n; oADD 0; kV n; kV i1; oMUL 0; kC 3; kAR; oLT 1; oLT 0; kJNZ e123
	kV d; kC 13; oMOD 0; kPSV 0,d
	j x123
e123:
	kV d; kV a; kC 4; oADD 0; kV b; oGT 0; kC 3; kAR; kV c; oLT 0; oSUB 1; oSUB 0; kPSV 0,b
x123:
	kV i1; kC 1; oADD 0; kPSV 0,i1
	j w122
y122:
	kV c; kC 11; oMOD 0; kPSV 0,c
	kV n; kV b; oADD 0; kC 7; oSUB 1; kC 17; oMOD 0; kPSV 0,b
	kFIN 0
Pa1:
	kC 1; kPSV 1,i2
w134:
	kV n; kV i2; oSUB 0; kJZ y134
	kV n; kV k; oSUB 0; kC 1; oGT 0; kC 13; oMOD 1; kPSV 1,b
	kC 9; kV d; oSUB 0; kV n; oADD 0; kV b; kC 5; oGT 0; oGT 0; kJNZ e136
	kV k; kV i2; kV n; oSUB 0; oMUL 1; kC 6; oSUB 0; kV k; kV c; oADD 0; oLT 0; kC 11; oMOD 1; kPSV 1,b
	j x136
e136:
	kV i2; kV b; kC 4; oADD 0; kPSA 1
x136:
	kV i2; kC 1; oADD 0; kPSV 1,i2
	j w134
y134:
	kV b; kC 4; kAR; oSUB 0; kPSV 1,c
	kFIN 1
Pa2:
	kC 1; kPSV 2,i3
w146:
	kV n; kV i3; oSUB 0; kJZ y146
	kV i3; kC 9; kV n; kAR; oNE 0; kV i3; kV a; kC 7; oADD 0; oADD 0; oGT 0; kV a; oSUB 1; oGT 1; kJNZ e147
	kV a; kC 23; oMOD 0; kPSV 2,a
	kC 2; kAR; kV b; oEQ 0; kC 13; oMOD 0; kPSV 2,d
	j x147
e147:
	kV k; kV n; kV i3; oSUB 1; kAR; oADD 0; kPSV 2,k
	kV a; kC 11; oMOD 0; kPSV 2,a
	kV n; kV n; kV i3; oSUB 0; kAR; kV c; oGT 0; oSUB 0; kPSV 2,k
x147:
	kV i3; kC 1; oADD 1; kPSV 2,i3
	j w146
y146:
	kV d; kC 11; oMOD 0; kPSV 2,d
	kV n; kAR; kC 2; oSUB 0; kC 11; oMOD 0; kPSV 2,k
	kFIN 2
Pad:
	kV n; kV n; oSUB 0; kJNZ e160
	kV d; kV a; oADD 1; kC 1; kAR; kV b; oNE 0; oMUL 0; kSV c
	kC 2; kC 4; kAR; kV c; kV d; oMUL 0; oGT 0; kSA
	j x160
e160:
	kV b; kC 23; oMOD 1; kSV b
	kV c; kV d; kV d; oADD 0; oADD 0; kSV a
	kC 1; kSV i4
w167:
	kV n; kV i4; oSUB 0; kJZ y167
	kV n; kV b; kCALL h2; kC 3; oADD 0; kJNZ e176
	kV d; kV n; kAR; oSUB 1; kJNZ e169
	kV i4; kV i4; kV b; kCALL h1; kV c; kV d; oMUL 0; kV i4; kC 1; oADD 1; kAR; oADD 0; oADD 0; oNE 0; kSV b
	j x169
e169:
	kC 7; kV i4; kC 1; oADD 0; kAR; kV k; kV b; oSUB 0; oSUB 0; oADD 0; kC 23; oMOD 1; kSV d
	kV n; kC 3; kAR; kV d; kC 3; kAR; oSUB 0; kV c; kV d; oADD 1; oSUB 0; kV n; kV n; kV i4; oSUB 0; kAR; oMUL 0; oMUL 0; oNE 0; kSV d
	kV i4; kAR; kV i4; kAR; kV i4; kAR; kC 3; kV i4; kV i4; kAR; oSUB 0; oSUB 0; oADD 1; oSUB 0; oADD 0; kSV c
x169:
	j x176
e176:
	kV k; kC 1; kC 3; oADD 0; oGT 0; kV i4; kC 1; oADD 0; kAR; oADD 1; kC 11; oMOD 0; kSV c
	kV b; kV c; oADD 0; kV a; kV c; kC 2; kV i4; kAR; oADD 0; oADD 0; oMUL 1; kC 1; oLT 0; oADD 0; kJNZ e178
	kC 0; kC 2; kV i4; kV b; kV k; oADD 0; oEQ 1; oSUB 0; kSA
	j x178
e178:
	kV n; kV i4; oSUB 0; kV d; kV i4; kV d; kCALL h1; oADD 0; kSA
x178:
x176:
	kC 2; kC 5; kV i4; kAR; oSUB 1; oSUB 0; kC 11; oMOD 0; kSV b
	kV i4; kC 1; oADD 0; kSV i4
	j w167
y167:
x160:
	kC 1; kSV i5
w189:
	kV n; kV i5; oSUB 0; kJZ y189
	kV b; kV a; kV k; oADD 1; oADD 0; kV b; kV n; kV b; oEQ 0; kV n; kV i5; oSUB 1; kAR; oSUB 0; oSUB 0; oSUB 0; kJNZ e190
	kV n; kV i5; kV a; oADD 0; kV i5; oSUB 0; oSUB 0; kJNZ e191
	kV i5; kV d; kV n; kV i5; oSUB 0; kAR; oMUL 1; kV k; kV n; kV i5; oSUB 0; oADD 0; oADD 0; oEQ 0; kSV b
	kC 3; kV n; kV n; oGT 0; oNE 1; kSV k
	j x191
e191:
	kC 1; kV n; oADD 0; kV i5; oADD 0; kC 17; oMOD 0; kSV k
	kV d; kV i5; kAR; kV i5; kAR; oSUB 0; oADD 1; kSV c
	kV c; kV i5; kC 6; kV i5; oSUB 0; oSUB 0; oADD 0; kSV c
x191:
	j x190
e190:
	kPAR2 0,Pbd,Pb0,Pb1
Pb0:
	kV a; kC 23; oMOD 1; kPSV 0,a
	kC 1; kPSV 0,i6
w203:
	kV n; kV i6; oSUB 0; kJZ y203
	kV i6; kAR; kV n; kAR; kV k; oSUB 0; oADD 0; kJNZ e204
	kV c; kC 7; oMOD 0; kPSV 0,c
	kV a; kC 13; oMOD 1; kPSV 0,a
	j x204
e204:
	kV i6; kV i6; kV b; oSUB 0; oADD 0; kPSV 0,k
	kV n; kV i6; oSUB 0; kAR; kV a; kV i6; kCALL h1; kV i6; kAR; oMUL 1; oMUL 0; kPSV 0,a
x204:
	kV i6; kC 1; oADD 0; kPSV 0,i6
	j w203
y203:
	kC 8; kV i5; kAR; kV a; oADD 0; oEQ 0; kPSV 0,b
	kFIN 0
Pb1:
	kV k; kC 3; oMUL 0; kV i5; kAR; oEQ 1; kC 17; oMOD 0; kPSV 1,k
	kC 1; kPSV 1,i7
w217:
	kV n; kV i7; oSUB 0; kJZ y217
	kC 6; kC 1; kV c; kV i7; kAR; kV b; oSUB 0; kV b; oADD 0; oSUB 1; oADD 0; oSUB 0; kPSV 1,a
	kV i7; kC 1; oADD 0; kPSV 1,i7
	j w217
y217:
	kV k; kV c; kV k; oEQ 1; oSUB 0; kJNZ e221
	kV b; kV n; kV i5; oSUB 0; kAR; kC 4; oEQ 0; oSUB 0; kPSV 1,k
	kC 1; kV i5; kAR; oGT 0; kV i5; kAR; oGT 1; kC 11; oMOD 0; kPSV 1,a
	j x221
e221:
	kV c; kC 9; kV a; oADD 0; oSUB 0; kV n; kV k; kC 1; oMUL 0; oADD 1; oSUB 0; kV k; kV k; kC 8; kC 2; oEQ 0; oNE 0; kV c; oGT 0; oSUB 0; oSUB 0; oADD 0; kPSV 1,d
x221:
	kFIN 1
Pbd:
x190:
	kV n; kV d; oGT 0; kJNZ e229
	kV n; kV n; kAR; oSUB 0; kC 17; oMOD 1; kSV a
	kV c; kV b; kCALL h1; kV k; kV n; kV i5; oSUB 0; kAR; kV n; kV i5; oSUB 1; kAR; oMUL 0; kV i5; oLT 0; oSUB 0; oADD 0; kJNZ e231
	kV i5; kV a; kC 4; kC 3; kC 9; oSUB 0; oSUB 0; oNE 0; kSA
	j x231
e231:
	kV i5; kAR; kV b; kV i5; kC 1; oADD 0; kAR; oEQ 0; oSUB 1; kSV c
	kC 7; kC 4; kV n; kV k; oSUB 1; oADD 0; oADD 0; kV k; oSUB 0; kC 13; oMOD 0; kSV c
	kV n; kV i5; kV i5; kC 1; oADD 1; kAR; oGT 0; oADD 0; kV a; oEQ 0; kSV c
x231:
	j x229
e229:
	kC 1; kV c; kV d; oGT 0; kC 8; oLE 0; kV k; oLT 0; kSA
	kV i5; kC 1; kAR; kV n; kV i5; oSUB 0; kAR; kV k; kC 3; oSUB 0; oSUB 0; oNE 0; kSA
x229:
	kV n; kV b; kCALL h1; kV n; kC 2; oSUB 0; kV i5; kC 1; oADD 0; kAR; oADD 0; kC 7; oNE 0; oMUL 0; kJNZ e242
	kPAR3 1,Pcd,Pc0,Pc1,Pc2
Pc0:
	kV n; kV k; kV c; kV i5; oSUB 0; oADD 1; oGT 0; kPSV 0,c
	kC 1; kPSV 0,i8
w246:
	kV n; kV i8; oSUB 0; kJZ y246
	kV i5; kV i8; oSUB 0; kJNZ e247
	kV k; kC 23; oMOD 0; kPSV 0,k
	j x247
e247:
	kV i8; kC 6; kC 1; oNE 1; kPSA 0
	kV c; kV k; kC 1; kAR; oGT 0; oLT 0; kPSV 0,k
	kV c; kV n; kCALL h2; kV n; kC 4; kAR; oSUB 0; oADD 0; kPSV 0,k
x247:
	kV i8; kC 1; oADD 1; kPSV 0,i8
	j w246
y246:
	kV c; kV k; kV d; kC 7; oMUL 0; oEQ 0; oADD 0; kJNZ e256
	kV n; kV i5; oSUB 0; kV b; kV n; kAR; kC 3; kV c; oADD 0; oADD 0; oSUB 1; kPSA 0
	kV n; kV i5; oSUB 0; kV c; kV i5; kV n; oGT 1; oADD 0; kPSA 0
	j x256
e256:
	kV i5; kV a; kV k; kV i5; kC 1; oADD 0; kAR; kV b; oADD 0; oLE 0; oMUL 0; kPSA 0
	kC 1; kV a; kC 4; kV n; kV i5; kCALL h2; oEQ 0; oSUB 1; kPSA 0
	kC 9; kC 3; oMUL 0; kC 13; oMOD 0; kPSV 0,d
x256:
	kFIN 0
Pc1:
	kV i5; kC 8; kV n; oMUL 0; kPSA 1
	kC 1; kPSV 1,i9
w267:
	kV n; kV i9; oSUB 1; kJZ y267
	kV b; kV a; kCALL h2; kC 1; oSUB 0; kPSV 1,d
	kV i9; kC 1; oADD 0; kPSV 1,i9
	j w267
y267:
	kV d; kC 11; oMOD 0; kPSV 1,d
	kFIN 1
Pc2:
	kC 1; kPSV 2,i10
w274:
	kV n; kV i10; oSUB 0; kJZ y274
	kV b; kV b; oMUL 1; kC 17; oMOD 0; kPSV 2,d
	kV b; kC 6; kC 6; oEQ 0; oSUB 0; kPSV 2,d
	kV i10; kC 1; oADD 0; kPSV 2,i10
	j w274
y274:
	kV i5; kV n; kAR; kC 1; kC 2; oEQ 0; oSUB 0; kPSA 2
	kFIN 2
Pcd:
	kC 7; kV i5; oLE 0; kC 13; oMOD 0; kSV c
	j x242
e242:
	kV i5; kV i5; kC 1; oADD 0; kAR; kV c; kC 3; oSUB 0; oSUB 1; kSA
	kV k; kV k; oADD 0; kC 17; oMOD 0; kSV d
	kV a; kC 17; oMOD 0; kSV a
x242:
	kV i5; kC 1; oADD 1; kSV i5
	j w189
y189:
x117:
	kV b; kC 5; oMUL 0; kJNZ e290
	kC 1; kSV i11
w292:
	kV n; kV i11; oSUB 0; kJZ y292
	kV i11; kAR; kC 4; kV c; oSUB 0; oSUB 0; kJNZ e293
	kPAR3 0,Pdd,Pd0,Pd1,Pd2
Pd0:
	kC 1; kPSV 0,i12
w296:
	kV n; kV i12; oSUB 1; kJZ y296
	kC 0; kC 7; kC 1; kC 3; kAR; oADD 0; kC 8; oNE 0; kV i11; kV i12; kCALL h1; kV n; oMUL 1; oADD 0; oADD 0; kPSA 0
	kV i12; kC 1; oADD 0; kPSV 0,i12
	j w296
y296:
	kV d; kV a; oADD 0; kPSV 0,k
	kC 1; kC 6; oEQ 0; kV a; oADD 0; kV i11; kAR; kV n; oADD 0; oADD 1; kJNZ e301
	kC 4; kAR; kV n; kC 4; oSUB 0; kV n; kV i11; oSUB 1; kAR; oADD 0; oLT 0; kPSV 0,d
	j x301
e301:
	kV n; kV i11; oSUB 0; kV k; kC 2; kV b; kC 8; kCALL h1; oSUB 0; oLE 0; kPSA 0
x301:
	kFIN 0
Pd1:
	kC 0; kV a; kV c; kC 5; kV k; kV k; oADD 0; kV c; oADD 0; oGT 0; oSUB 1; oSUB 0; kPSA 1
	kC 1; kPSV 1,i13
w309:
	kV n; kV i13; oSUB 0; kJZ y309
	kV d; kV i13; kV i11; kCALL h2; kV n; kV i13; oSUB 0; kAR; oSUB 0; oSUB 1; kJNZ e310
	kV a; kC 8; oSUB 0; kV c; oGT 0; kPSV 1,c
	kC 1; kV b; kC 2; oNE 1; kPSA 1
	j x310
e310:
	kV i13; kC 1; oADD 0; kAR; kV d; oADD 0; kPSV 1,a
x310:
	kV i13; kC 1; oADD 0; kPSV 1,i13
	j w309
y309:
	kV n; kV i11; oSUB 0; kC 4; kV b; oADD 1; kPSA 1
	kV i11; kV i11; oSUB 0; kJNZ e319
	kC 1; kC 8; kV i11; oSUB 0; oSUB 0; kPSV 1,d
	j x319
e319:
	kV d; kV d; kV n; oSUB 0; oEQ 0; kPSV 1,d
	kV n; kV i11; oSUB 0; kV b; kV k; kV a; kV n; oADD 0; oLE 0; kV i11; kAR; oMUL 1; oLT 0; kPSA 1
x319:
	kFIN 1
Pd2:
	kC 1; kPSV 2,i14
w327:
	kV n; kV i14; oSUB 0; kJZ y327
	kV i14; kV i11; kV c; kCALL h1; kV k; kC 8; oADD 0; oADD 0; kPSA 2
	kV i11; kC 4; kV n; kV i14; oSUB 0; kAR; oADD 1; oLT 0; kJNZ e329
	kC 1; kAR; kV n; kV i14; kAR; oMUL 0; oLT 0; kPSV 2,k
	kV i14; kV i11; kV i14; kAR; kC 6; oADD 0; oADD 1; oADD 0; kPSV 2,c
	j x329
e329:
	kV i14; kV n; kC 2; kAR; kC 8; kC 1; kAR; oSUB 0; oNE 0; oSUB 0; kPSA 2
x329:
	kV i14; kC 1; oADD 1; kPSV 2,i14
	j w327
y327:
	kV n; kAR; kV n; kV i11; oSUB 0; kAR; kV n; kV i11; oSUB 0; kAR; oLT 0; oMUL 0; kJNZ e337
	kV k; kC 13; oMOD 1; kPSV 2,k
	j x337
e337:
	kV c; kV i11; kC 1; oADD 0; kAR; kV b; oSUB 0; oADD 0; kPSV 2,d
	kV i11; kC 1; oADD 0; kAR; kC 5; kC 2; kV i11; kAR; oMUL 0; oSUB 0; oSUB 1; kPSV 2,k
	kV b; kC 7; kV a; kV a; oSUB 1; oADD 0; oLT 0; kPSV 2,b
x337:
	kFIN 2
Pdd:
	j x293
e293:
	kC 3; kAR; kV d; oSUB 0; kV n; oSUB 0; kV i11; oLE 0; kV k; oEQ 0; kJNZ e346
	kV b; kV i11; oLT 1; kV c; oSUB 0; kC 1; kC 9; kV d; oADD 1; oMUL 0; oADD 0; kSV a
	kV n; kV i11; oSUB 1; kV k; kV a; kC 7; oGT 0; oADD 0; kSA
	j x346
e346:
	kV b; kV i11; kAR; kC 6; oSUB 0; kC 8; oADD 0; kC 5; oEQ 0; oADD 0; kSV d
	kC 2; kV n; kV i11; oSUB 0; kAR; kV d; oADD 0; oADD 0; kSV k
x346:
	kV a; kV i11; oADD 1; kJNZ e353
	kC 1; kAR; kV d; kV k; kV a; kV c; oADD 0; oADD 0; oNE 0; kV c; oADD 1; oADD 0; kSV k
	j x353
e353:
	kV c; kV n; kAR; kV i11; kV b; kV c; kV k; oLE 1; oMUL 0; oNE 0; kV n; oADD 0; oSUB 0; oGT 0; kSV k
	kV d; kC 13; oMOD 0; kSV d
	kV i11; kAR; kV d; oSUB 0; kV k; kV n; kV d; kV d; oGT 0; oADD 0; kV d; kV i11; kAR; oSUB 0; oSUB 0; kC 9; oEQ 1; kV b; kV d; kCALL h2; oADD 0; oADD 1; oGT 0; kSV k
x353:
	kV k; kC 7; oMOD 0; kSV k
x293:
	kV i11; kC 1; oADD 0; kV a; oSUB 0; kV n; kV i11; oSUB 0; kAR; kV a; kV a; kC 1; oSUB 0; oMUL 0; oSUB 0; oADD 1; kJNZ e362
	kPAR3 0,Ped,Pe0,Pe1,Pe2
Pe0:
	kV c; kC 4; oGT 0; kC 23; oMOD 0; kPSV 0,k
	kC 1; kPSV 0,i15
w366:
	kV n; kV i15; oSUB 0; kJZ y366
	kV d; kV i15; oSUB 0; kPSV 0,a
	kC 3; kV i11; kV k; kV k; oMUL 1; oADD 0; kPSA 0
	kV i15; kC 1; oADD 0; kPSV 0,i15
	j w366
y366:
	kV n; kV a; oLT 0; kJNZ e371
	kV i11; kV b; kV a; kV n; kV i11; oSUB 1; kAR; oSUB 0; oSUB 0; kPSA 0
	j x371
e371:
	kV i11; kV a; kV i11; kV b; oGT 0; oADD 0; kPSA 0
	kV d; kV a; oSUB 0; kV i11; oSUB 0; kV k; kV n; kV i11; oSUB 0; kAR; oADD 0; kC 2; kV k; kV k; oSUB 1; oSUB 0; oGT 0; kC 3; kAR; oSUB 0; oADD 1; kPSV 0,d
x371:
	kV i11; kC 4; kV c; oLT 0; kPSA 0
	kFIN 0
Pe1:
	kC 4; kV d; oLT 0; kV b; oSUB 0; kC 17; oMOD 1; kPSV 1,a
	kC 1; kPSV 1,i16
w381:
	kV n; kV i16; oSUB 0; kJZ y381
	kV a; kC 17; oMOD 0; kPSV 1,a
	kV i16; kC 1; oADD 0; kPSV 1,i16
	j w381
y381:
	kV k; kV i11; kV k; kV i11; kC 1; oADD 0; kAR; oADD 0; kC 3; oEQ 0; oADD 1; oADD 0; kPSV 1,d
	kV n; kAR; kC 8; kC 2; kV d; oSUB 0; oSUB 1; oSUB 0; kJNZ e386
	kV c; kV c; kC 3; kV a; oNE 0; kV i11; oADD 1; oLT 0; oADD 0; kPSV 1,a
	j x386
e386:
	kV b; kC 5; kV n; kV i11; oSUB 0; kAR; kV n; kV i11; oSUB 1; kAR; oSUB 0; oADD 0; oSUB 0; kPSV 1,b
x386:
	kFIN 1
Pe2:
	kC 1; kPSV 2,i17
w393:
	kV n; kV i17; oSUB 0; kJZ y393
	kV n; kV i17; oSUB 0; kV i11; kC 5; kV d; kC 3; oADD 1; oADD 0; oMUL 0; kPSA 2
	kV i17; kC 1; oADD 0; kPSV 2,i17
	j w393
y393:
	kV n; kV i11; oSUB 0; kV a; kC 3; kC 1; kV n; kV i11; oSUB 0; kAR; oADD 1; oADD 0; oNE 0; kPSA 2
	kV c; kV a; kV b; kV c; oMUL 0; oSUB 0; kV b; oSUB 1; kV k; oGT 0; oSUB 0; kPSV 2,b
	kFIN 2
Ped:
	kV a; kV n; oSUB 0; kJNZ e400
	kV i11; kV k; kCALL h2; kV n; kV n; kCALL h2; kV a; oNE 0; oSUB 0; kSV k
	kV i11; kC 6; kV i11; kAR; kV n; oMUL 0; oGT 0; kV a; oGT 0; oSUB 1; kSV b
	j x400
e400:
	kV k; kC 9; oLT 0; kSV b
	kV i11; kV n; kC 3; kAR; kV n; kAR; kV n; oADD 0; kV c; oADD 0; kC 1; oADD 0; oSUB 0; oSUB 1; kSA
x400:
	j x362
e362:
	kV d; kC 23; oMOD 1; kSV d
	kC 3; kC 4; kV a; oADD 0; oSUB 0; kSV a
x362:
	kPAR2 0,Pfd,Pf0,Pf1
Pf0:
	kC 1; kPSV 0,i18
w413:
	kV n; kV i18; oSUB 0; kJZ y413
	kC 4; kC 8; oMUL 0; kV d; oEQ 1; kV i18; kAR; oGT 0; kJNZ e414
	kV i18; kV d; kC 6; kV n; kV i18; oSUB 0; kAR; oSUB 0; oADD 0; kPSA 0
	j x414
e414:
	kV i18; kV n; kV k; oSUB 1; kC 9; kV n; kC 9; oEQ 0; kV d; kV b; oSUB 1; oADD 0; oSUB 0; oMUL 0; kPSA 0
	kV d; kV i11; oSUB 0; kV i18; oSUB 0; kC 17; oMOD 0; kPSV 0,a
x414:
	kV n; kAR; kV c; oADD 0; kV b; kV b; kCALL h2; oADD 1; kPSV 0,a
	kV i18; kC 1; oADD 0; kPSV 0,i18
	j w413
y413:
	kC 6; kV i11; kAR; oMUL 0; kV b; oADD 0; kPSV 0,c
	kC 1; kV k; kV k; kV b; oNE 0; oSUB 1; oMUL 0; kC 11; oMOD 0; kPSV 0,c
	kFIN 0
Pf1:
	kV d; kV n; kV b; oSUB 0; oSUB 0; kPSV 1,a
	kC 1; kPSV 1,i19
w428:
	kV n; kV i19; oSUB 1; kJZ y428
	kC 9; kV a; kV c; kCALL h2; kV n; oMUL 0; oADD 0; kJNZ e429
	kV i19; kV i11; kC 2; oLE 0; kV d; kV a; kC 9; oSUB 0; oADD 1; oMUL 0; kV i11; oADD 0; kPSA 1
	j x429
e429:
	kC 5; kV c; kC 3; kC 5; oLE 1; oADD 0; oMUL 0; kC 8; oADD 0; kPSV 1,c
	kC 4; kAR; kC 7; oMUL 0; kPSV 1,c
x429:
	kV n; kV i19; oSUB 0; kAR; kC 5; kV n; oGT 1; oSUB 0; kJNZ e435
	kV a; kC 23; oMOD 0; kPSV 1,a
	kV d; kC 17; oMOD 0; kPSV 1,d
	j x435
e435:
	kV n; kV i19; oSUB 0; kAR; kV d; kC 4; kAR; oADD 1; oSUB 0; kPSV 1,b
x435:
	kV i19; kC 1; oADD 0; kPSV 1,i19
	j w428
y428:
	kC 9; kV i11; oMUL 0; kJNZ e443
	kV i11; kV i11; kV d; kV n; oSUB 0; oLT 0; kPSA 1
	kV c; kC 7; kV n; oSUB 0; oADD 1; kPSV 1,k
	j x443
e443:
	kC 8; kC 4; kAR; kC 6; kV i11; oEQ 0; kV i11; oADD 1; oSUB 0; oADD 0; kPSV 1,d
x443:
	kFIN 1
Pfd:
	kV i11; kC 1; oADD 0; kSV i11
	j w292
y292:
	j x290
e290:
	kC 1; kSV i20
w454:
	kV n; kV i20; oSUB 0; kJZ y454
	kV c; kC 7; oSUB 0; kV a; oSUB 0; kC 11; oMOD 1; kSV b
	kV n; kV i20; oSUB 0; kAR; kV i20; kAR; kV n; kV i20; oSUB 0; kAR; kV n; oSUB 1; oSUB 0; oSUB 0; kC 13; oMOD 0; kSV c
	kC 8; kV d; oSUB 0; kJNZ e457
	kV i20; kV i20; kV a; oNE 0; kSA
	j x457
e457:
	kV n; kV i20; oSUB 0; kV i20; kAR; kV d; kC 3; oMUL 0; oSUB 0; kSA
	kC 3; kV k; kC 3; kAR; oADD 0; oADD 0; kV i20; kC 1; oADD 1; kAR; oADD 0; kV n; kV i20; oSUB 0; kAR; kV a; kC 2; kC 4; kAR; kV i20; oADD 0; oMUL 1; oADD 0; oSUB 0; oADD 0; kJNZ e461
	kV i20; kV i20; kV a; oNE 0; kC 2; kAR; kV k; kV a; kV k; oADD 0; oMUL 1; kV n; kAR; oADD 0; kC 7; oSUB 0; oSUB 0; oADD 0; kSA
	j x461
e461:
	kV c; kC 17; oMOD 0; kSV c
x461:
	kV c; kV k; oADD 0; kV i20; kC 1; oADD 0; kAR; oMUL 0; kC 17; oMOD 0; kSV b
x457:
	kV i20; kC 1; oADD 0; kSV i20
	j w454
y454:
x290:
	j x116
e116:
	kC 3; kC 3; kC 6; kC 3; kAR; oLT 0; oSUB 0; oLE 0; kSV d
	kC 1; kSV i21
w474:
	kV n; kV i21; oSUB 0; kJZ y474
	kPAR3 1,Pgd,Pg0,Pg1,Pg2
Pg0:
	kC 1; kPSV 0,i22
w477:
	kV n; kV i22; oSUB 0; kJZ y477
	kC 6; kV i22; oSUB 1; kV n; kAR; kV a; oMUL 0; oADD 0; kPSV 0,d
	kC 3; kV n; kV i22; kAR; kV i22; oEQ 0; kV b; oSUB 1; kV a; kV i21; kV b; kCALL h2; oSUB 0; oSUB 0; oSUB 0; kPSA 0
	kV i22; kC 1; oADD 0; kPSV 0,i22
	j w477
y477:
	kV a; kC 17; oMOD 0; kPSV 0,a
	kFIN 0
Pg1:
	kC 2; kV n; oSUB 1; kPSV 1,b
	kC 1; kPSV 1,i23
w486:
	kV n; kV i23; oSUB 0; kJZ y486
	kV n; kV k; oSUB 0; kC 7; oMOD 0; kPSV 1,c
	kV i23; kC 1; oADD 0; kPSV 1,i23
	j w486
y486:
	kV b; kC 6; kC 3; kV b; oADD 0; kV d; oADD 0; oSUB 0; oSUB 1; kPSV 1,c
	kC 3; kV b; kC 2; oSUB 1; oMUL 0; kPSV 1,k
	kFIN 1
Pg2:
	kC 1; kPSV 2,i24
w494:
	kV n; kV i24; oSUB 0; kJZ y494
	kC 8; kV n; kV c; kCALL h2; oADD 0; kJNZ e495
	kV i24; kC 5; kC 7; kV n; kAR; kC 2; oADD 1; oADD 0; oSUB 0; kPSA 2
	j x495
e495:
	kV i24; kC 1; oADD 0; kAR; kV c; kV a; oSUB 0; oSUB 0; kPSV 2,c
	kV a; kC 7; oMOD 0; kPSV 2,a
x495:
	kV i21; kV d; kC 9; oSUB 0; oADD 1; kV i24; kV n; oADD 0; oSUB 0; kC 17; oMOD 0; kPSV 2,b
	kV i24; kC 1; oADD 1; kPSV 2,i24
	j w494
y494:
	kV i21; kC 4; kAR; kC 9; kC 2; kAR; kV d; oEQ 0; oADD 0; kV a; oMUL 1; kC 2; kAR; oGT 0; kV i21; kAR; kV c; oSUB 0; kV a; oADD 0; oADD 0; oADD 0; oADD 0; kPSV 2,d
	kV i21; kAR; kC 6; oADD 1; kV d; oSUB 0; kC 2; kV i21; oADD 0; oADD 0; kPSV 2,c
	kFIN 2
Pgd:
	kV n; kV i21; oSUB 0; kC 3; kV b; oADD 1; kV c; oADD 0; kC 3; oADD 0; kSA
	kV i21; kC 1; oADD 0; kSV i21
	j w474
y474:
	kV k; kV a; oADD 0; kSV b
x116:
	kC 0; kSV s
	kC 1; kSV q
w514:
	kV n; kC 1; oADD 0; kV q; oSUB 0; kJZ y514
	kV s; kC 3; oMUL 0; kV q; kAR; oADD 0; kSV s
	kV q; kC 1; oADD 0; kSV q
	j w514
y514:
	kV s; kC 2; kV a; oSUB 0; kC 6; kV c; kV b; oMUL 0; oADD 0; kV b; oSUB 1; kV b; oADD 0; kV b; kV c; kC 4; oNE 0; oSUB 0; kC 5; oSUB 1; oSUB 0; oSUB 0; oADD 0; kRET Lret
Lret:
	ld s1,384(sp)
	ld s11,392(sp)
	ld ra,368(sp)
	ld s0,376(sp)
	addi sp,sp,1024
	ret

sched:
	ld t1,PC0(s0)
	ld t2,PC1(s0)
	or t1,t1,t2
	ld t2,PC2(s0)
	or t1,t1,t2
	beqz t1,sched_done
	ld t0,CUR(s0)
	ld t5,NB(s0)
	ld t6,REV(s0)
1:
	addi t0,t0,1
	blt t0,t5,2f
	li t0,0
2:
	mv t2,t0
	beqz t6,3f
	sub t2,t5,t0
	addi t2,t2,-1
3:
	slli t3,t2,3
	add t3,t3,s0
	ld t4,PC0(t3)
	beqz t4,1b
	sd t0,CUR(s0)
	addi s1,t2,1
	jr t4
sched_done:
	ld t0,DONE(s0)
	jr t0
