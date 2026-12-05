	.text
	.globl solve

run:
	li t0, 1
	li t1, 0
loop:
	bgt t0, a1, done
	slli t3, t0, 3
	add t3, a0, t3
	ld t3, -8(t3)
	andi t2, t3, 7
	bnez t2, notpush
	srai t3, t3, 3
	addi t1, t1, 1
	slli t4, t1, 3
	add t4, a2, t4
	sd t3, -8(t4)
	j next
notpush:
	li t4, 6
	bne t2, t4, binop
	slli t4, t1, 3
	add t4, a2, t4
	ld t5, -16(t4)
	addi t1, t1, 1
	sd t5, 0(t4)
	j next
binop:
	slli t4, t1, 3
	add t4, a2, t4
	ld t5, -8(t4)
	addi t1, t1, -1
	ld t6, -16(t4)
	li t3, 1
	beq t2, t3, o_add
	li t3, 2
	beq t2, t3, o_sub
	li t3, 3
	beq t2, t3, o_mul
	li t3, 4
	beq t2, t3, o_div
	li t3, 5
	beq t2, t3, o_mod
	slt t3, t6, t5
	xori t6, t3, 1
	j store
o_add:
	add t6, t6, t5
	j store
o_sub:
	sub t6, t6, t5
	j store
o_mul:
	mul t6, t6, t5
	j store
o_div:
	div t3, t6, t5
	rem a3, t6, t5
	beqz a3, o_div_end
	xor a3, a3, t5
	bgez a3, o_div_end
	addi t3, t3, -1
o_div_end:
	mv t6, t3
	j store
o_mod:
	rem t3, t6, t5
	beqz t3, o_mod_end
	xor a3, t3, t5
	bgez a3, o_mod_end
	add t3, t3, t5
o_mod_end:
	mv t6, t3
store:
	sd t6, -16(t4)
next:
	addi t0, t0, 1
	j loop
done:
	slli t4, t1, 3
	add t4, a2, t4
	ld t3, -8(t4)
	li t5, 10
	mul t3, t3, t5
	add a0, t3, t1
	ret

solve:
	addi sp, sp, -16
	sd ra, 8(sp)
	sd s0, 0(sp)
	mv s0, a5
	mv a0, a7
	mv a1, a6
	mv a2, a5
	call run
	ld t0, 0(s0)
	srai t0, t0, 1
	sub a1, a0, t0
	ld ra, 8(sp)
	ld s0, 0(sp)
	addi sp, sp, 16
	ret
