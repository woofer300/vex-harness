.text
.globl solve
.type solve, @function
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
    ld s0, 0(sp)
    ld ra, 8(sp)
    addi sp, sp, 16
    ret
.size solve, .-solve

.type run, @function
run:
    li t0, 1
    li t1, 0
.Lloop:
    blt a1, t0, .Ldone
    addi t3, t0, -1
    slli t3, t3, 3
    add t3, a0, t3
    ld t3, 0(t3)
    andi t2, t3, 7
    beqz t2, .Lpush
    li t6, 6
    beq t2, t6, .Ldup

    addi t6, t1, -1
    slli t6, t6, 3
    add t6, a2, t6
    ld t5, 0(t6)
    addi t1, t1, -1
    addi t6, t6, -8
    ld t4, 0(t6)

    li a3, 1
    beq t2, a3, .Ladd
    li a3, 2
    beq t2, a3, .Lsub
    li a3, 3
    beq t2, a3, .Lmul
    li a3, 4
    beq t2, a3, .Ldiv
    li a3, 5
    beq t2, a3, .Lmod
    slt t4, t4, t5
    xori t4, t4, 1
    j .Lstore

.Ladd:
    add t4, t4, t5
    j .Lstore
.Lsub:
    sub t4, t4, t5
    j .Lstore
.Lmul:
    mul t4, t4, t5
    j .Lstore
.Ldiv:
    div a3, t4, t5
    rem a4, t4, t5
    beqz a4, .Ldiv_done
    xor t4, t4, t5
    bgez t4, .Ldiv_done
    addi a3, a3, -1
.Ldiv_done:
    mv t4, a3
    j .Lstore
.Lmod:
    rem a3, t4, t5
    beqz a3, .Lmod_done
    xor t4, t4, t5
    bgez t4, .Lmod_done
    add a3, a3, t5
.Lmod_done:
    mv t4, a3
.Lstore:
    sd t4, 0(t6)
    j .Lnext

.Lpush:
    addi t1, t1, 1
    srai t3, t3, 3
    addi t6, t1, -1
    slli t6, t6, 3
    add t6, a2, t6
    sd t3, 0(t6)
    j .Lnext

.Ldup:
    addi t1, t1, 1
    addi t6, t1, -1
    slli t6, t6, 3
    add t6, a2, t6
    ld t3, -8(t6)
    sd t3, 0(t6)

.Lnext:
    addi t0, t0, 1
    j .Lloop

.Ldone:
    addi t6, t1, -1
    slli t6, t6, 3
    add t6, a2, t6
    ld t3, 0(t6)
    addi t1, t1, 10
    mul a0, t3, t1
    ret
.size run, .-run