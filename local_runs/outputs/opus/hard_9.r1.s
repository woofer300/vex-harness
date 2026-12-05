	.text
	.globl mixm
	.type mixm, @function
mixm:
	addi a3, a1, 31
	mul a3, a0, a3
	rem a0, a3, a2
	beqz a0, .Lmixm_done
	xor a4, a0, a2
	bgez a4, .Lmixm_done
	add a0, a0, a2
.Lmixm_done:
	ret
	.size mixm, .-mixm

	.globl solve
	.type solve, @function
solve:
	# s1 = seed % m
	rem t0, a4, a5
	beqz t0, .Ls1_ok
	xor a3, t0, a5
	bgez a3, .Ls1_ok
	add t0, t0, a5
.Ls1_ok:
	# s2 = s1 * (7 % m)
	li a1, 7
	rem a2, a1, a5
	beqz a2, .Ls2_ok
	xor a3, a2, a5
	bgez a3, .Ls2_ok
	add a2, a2, a5
.Ls2_ok:
	mul t1, t0, a2
	li t2, 1
	li t3, 2
	li t4, 3
	li t5, 0
	li t6, 1
	li a0, 0
.Lloop:
	bgt t6, a6, .Ldone
	# s6 = mixm(s1 - s4, s2 + s5, m)
	sub a1, t0, t3
	add a2, t1, t4
	addi a2, a2, 31
	mul a1, a1, a2
	rem t5, a1, a5
	beqz t5, .Lmix_ok
	xor a3, t5, a5
	bgez a3, .Lmix_ok
	add t5, t5, a5
.Lmix_ok:
	mv t0, t1
	mv t1, t2
	mv t2, t3
	mv t3, t4
	mv t4, t5
	# arr[i] = arr[i] - s6 % 10
	addi a1, t6, -1
	slli a1, a1, 3
	add a1, a7, a1
	ld a2, 0(a1)
	li a3, 10
	rem a4, t5, a3
	bgez a4, .Lm10_ok
	add a4, a4, a3
.Lm10_ok:
	sub a2, a2, a4
	sd a2, 0(a1)
	# acc = acc + (arr[i] - i * (s3 % 1000))
	li a3, 1000
	rem a4, t2, a3
	bgez a4, .Lm1000_ok
	add a4, a4, a3
.Lm1000_ok:
	mul a4, t6, a4
	sub a2, a2, a4
	add a0, a0, a2
	# acc = acc - (s6 >= s1) * i
	slt a3, t5, t0
	mul a3, a3, t6
	sub a0, a0, a3
	addi t6, t6, 1
	j .Lloop
.Ldone:
	# acc - (s1 + (s2 - (s3 + (s4 - s5))))
	sub a1, t3, t4
	add a1, t2, a1
	sub a1, t1, a1
	add a1, t0, a1
	sub a1, a0, a1
	ret
	.size solve, .-solve
