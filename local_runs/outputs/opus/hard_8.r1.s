    .text

    .globl small
small:
    slt t0, a0, a1
    xori t0, t0, 1
    neg t1, a1
    slt t1, t1, a0
    xori t1, t1, 1
    add a0, t0, t1
    ret

    .globl step
step:
    andi t0, a0, 1
    bnez t0, .Lstep_odd
    srai a0, a0, 1
    ret
.Lstep_odd:
    slli t0, a0, 1
    add a0, a0, t0
    addi a0, a0, 1
    ret

    .globl steps
steps:
    neg a4, a1
    li a3, 0
.Lsteps_loop:
    slt t0, a0, a1
    xori t0, t0, 1
    slt t1, a4, a0
    xori t1, t1, 1
    add t0, t0, t1
    beqz t0, .Lsteps_end
    bge a3, a2, .Lsteps_end
    andi t0, a0, 1
    bnez t0, .Lsteps_odd
    srai a0, a0, 1
    j .Lsteps_cont
.Lsteps_odd:
    slli t0, a0, 1
    add a0, a0, t0
    addi a0, a0, 1
.Lsteps_cont:
    addi a3, a3, 1
    j .Lsteps_loop
.Lsteps_end:
    addi t0, a0, 100
    mul a0, a3, t0
    ret

    .globl solve
solve:
    li t0, 1
    li t1, 0
    li t2, 0
    neg a4, a5
.Lloop:
    blt a6, t0, .Ldone
    slli t3, t0, 3
    add t3, a7, t3
    addi t3, t3, -8
    ld a0, 0(t3)
    li a1, 0
    li a2, 40
.Lsloop:
    slt a3, a0, a5
    xori a3, a3, 1
    slt t4, a4, a0
    xori t4, t4, 1
    add a3, a3, t4
    beqz a3, .Lsend
    bge a1, a2, .Lsend
    andi t4, a0, 1
    bnez t4, .Lodd
    srai a0, a0, 1
    j .Lcont
.Lodd:
    slli t4, a0, 1
    add a0, a0, t4
    addi a0, a0, 1
.Lcont:
    addi a1, a1, 1
    j .Lsloop
.Lsend:
    addi t4, a0, 100
    mul a0, a1, t4
    sd a0, 0(t3)
    li t5, 7
    rem t4, a0, t5
    bgez t4, .Lmodok
    add t4, t4, t5
.Lmodok:
    slti t5, t4, 3
    xori t5, t5, 1
    li t6, -3
    slt t6, t6, t4
    xori t6, t6, 1
    add t5, t5, t6
    bnez t5, .Lelse
    add t1, t1, a0
    j .Lnext
.Lelse:
    li t5, 3
    div t6, a0, t5
    rem t4, a0, t5
    bgez t4, .Ldivok
    addi t6, t6, -1
.Ldivok:
    sub t2, t2, t6
.Lnext:
    addi t0, t0, 1
    j .Lloop
.Ldone:
    ld t4, 0(a7)
    slli t5, a6, 3
    add t5, a7, t5
    ld t5, -8(t5)
    sub t4, t4, t5
    add t4, t2, t4
    sub a1, t1, t4
    ret
