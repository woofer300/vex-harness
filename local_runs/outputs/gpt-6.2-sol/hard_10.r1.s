    .option norvc
    .text
    .p2align 2
    .globl solve
    .type solve, @function
solve:
    addi sp, sp, -16
    sd   ra, 8(sp)
    sd   a5, 0(sp)
    call run
    ld   a5, 0(sp)
    ld   t0, 0(a5)
    srai t0, t0, 1
    sub  a1, a1, t0
    ld   ra, 8(sp)
    addi sp, sp, 16
    ret
    .size solve, .-solve

    .p2align 2
    .type run, @function
run:
    li   t0, 1
    li   t1, 0
.Lloop:
    blt  a6, t0, .Ldone
    addi t2, t0, -1
    slli t2, t2, 3
    add  t2, a7, t2
    ld   t2, 0(t2)
    andi t3, t2, 7

    slli t4, t1, 3
    add  t4, a5, t4
    beqz t3, .Lpush
    li   t2, 6
    beq  t3, t2, .Ldup

    ld   t5, -8(t4)
    addi t1, t1, -1
    addi t4, t4, -16
    ld   t6, 0(t4)

    li   t2, 1
    beq  t3, t2, .Ladd
    li   t2, 2
    beq  t3, t2, .Lsub
    li   t2, 3
    beq  t3, t2, .Lmul
    li   t2, 4
    beq  t3, t2, .Ldiv
    li   t2, 5
    beq  t3, t2, .Lmod

    slt  t6, t6, t5
    xori t6, t6, 1
    j    .Lstore

.Ladd:
    add  t6, t6, t5
    j    .Lstore
.Lsub:
    sub  t6, t6, t5
    j    .Lstore
.Lmul:
    mul  t6, t6, t5
    j    .Lstore
.Ldiv:
    div  a0, t6, t5
    rem  t2, t6, t5
    mv   t6, a0
    beqz t2, .Lstore
    beqz t5, .Lstore
    xor  t2, t2, t5
    bgez t2, .Lstore
    addi t6, t6, -1
    j    .Lstore
.Lmod:
    rem  t6, t6, t5
    beqz t6, .Lstore
    beqz t5, .Lstore
    xor  t2, t6, t5
    bgez t2, .Lstore
    add  t6, t6, t5
    j    .Lstore

.Lpush:
    srai t6, t2, 3
    j    .Lgrow
.Ldup:
    ld   t6, -8(t4)
.Lgrow:
    addi t1, t1, 1
.Lstore:
    sd   t6, 0(t4)
    addi t0, t0, 1
    j    .Lloop

.Ldone:
    addi t2, t1, -1
    slli t2, t2, 3
    add  t2, a5, t2
    ld   t3, 0(t2)
    addi t4, t1, 10
    mul  a1, t3, t4
    ret
    .size run, .-run