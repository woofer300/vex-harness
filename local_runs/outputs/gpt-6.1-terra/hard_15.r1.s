	.text
	.globl solve
	.type solve, @function
solve:
	addi sp, sp, -64
	sd ra, 56(sp)
	sd s0, 48(sp)
	sd s1, 40(sp)
	sd s2, 32(sp)
	sd s3, 24(sp)
	sd s4, 16(sp)
	sd s5, 8(sp)

	mv s0, a7
	mv s1, a6
	mv s2, a5

	mv a0, s0
	mv a1, s1
	call f
	mv s3, a0

	mv a0, s1
	neg a1, s2
	call f
	mv a1, a0
	mv a0, s3
	call f
	mv s3, a0

	mv a0, s2
	li a1, 70000
	call f
	sub s3, s3, a0

	mv a0, s3
	neg a1, s3
	call f
	mv s4, a0

	neg a0, s0
	li a1, 4096
	sub a1, a1, s1
	call f
	addi a0, a0, 2
	mul s4, s4, a0

	slt s5, s3, s4
	xori s5, s5, 1
	mv a0, s3
	li a1, 3
	call .Lfloor_divmod
	mul t0, s5, a1
	bnez t0, .Lelse

	mv a0, s2
	li a1, 1001
	call .Lfloor_divmod
	li t0, 1000
	mul a1, a1, t0
	mv a0, s2
	call .Lfloor_divmod
	mv a0, a1
	mv a1, a0
	li a0, 1099511628211
	call .Lfloor_divmod
	sub t0, s4, a0
	sub a1, s3, t0
	j .Lreturn

.Lelse:
	mv a0, s3
	li a1, -65537
	call .Lfloor_divmod
	li t0, 9007199254740993
	sub a1, t0, a0
	mv a0, s4
	call .Lfloor_divmod

.Lreturn:
	ld ra, 56(sp)
	ld s0, 48(sp)
	ld s1, 40(sp)
	ld s2, 32(sp)
	ld s3, 24(sp)
	ld s4, 16(sp)
	ld s5, 8(sp)
	addi sp, sp, 64
	ret
	.size solve, .-solve

	.type f, @function
f:
	addi sp, sp, -16
	sd ra, 8(sp)
	sd a0, 0(sp)

	neg a0, a1
	li a1, 2049
	call .Lfloor_divmod
	li t0, 3
	sub t0, t0, a0
	li t1, 4093
	mul a1, t1, t0
	ld a0, 0(sp)
	call .Lfloor_divmod
	mv a0, a1

	ld ra, 8(sp)
	addi sp, sp, 16
	ret
	.size f, .-f

.Lfloor_divmod:
	div t0, a0, a1
	rem t1, a0, a1
	beqz a1, .Ldiv_done
	beqz t1, .Ldiv_done
	xor t2, a0, a1
	bgez t2, .Ldiv_done
	addi t0, t0, -1
	add t1, t1, a1
.Ldiv_done:
	mv a0, t0
	mv a1, t1
	ret

	.section .note.GNU-stack,"",@progbits
