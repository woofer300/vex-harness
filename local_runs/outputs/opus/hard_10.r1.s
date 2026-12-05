    .text
    .globl run
    .type run, @function
# run(a0=code, a1=n, a2=st) -> a0
run:
    li t0, 1                # pc
    li t1, 0                # sp
.Lloop:
    bgt t0, a1, .Ldone
    slli t2, t0, 3
    add t2, a0, t2
    ld t3, -8(t2)           # code[pc]
    andi t4, t3, 7          # op = code[pc] % 8 (floor)
    bnez t4, .Lnotpush
    # push code[pc] / 8
    addi t1, t1, 1
    slli t6, t1, 3
    add t6, a2, t6
    srai t5, t3, 3
    sd t5, -8(t6)
    j .Lnext
.Lnotpush:
    li t5, 6
    bne t4, t5, .Lbinop
    # dup
    addi t1, t1, 1
    slli t6, t1, 3
    add t6, a2, t6
    ld t5, -16(t6)
    sd t5, -8(t6)
    j .Lnext
.Lbinop:
    slli t6, t1, 3
    add t6, a2, t6
    ld a4, -8(t6)           # b = st[sp]
    addi t1, t1, -1
    ld a3, -16(t6)          # a = st[sp-1]
    li t5, 1
    bne t4, t5, .Lnot1
    add a3, a3, a4
    j .Lstore
.Lnot1:
    li t5, 2
    bne t4, t5, .Lnot2
    sub a3, a3, a4
    j .Lstore
.Lnot2:
    li t5, 3
    bne t4, t5, .Lnot3
    mul a3, a3, a4
    j .Lstore
.Lnot3:
    li t5, 4
    bne t4, t5, .Lnot4
    div t2, a3, a4
    rem t3, a3, a4
    beqz t3, .Ldivok
    xor t5, t3, a4
    bgez t5, .Ldivok
    addi t2, t2, -1
.Ldivok:
    mv a3, t2
    j .Lstore
.Lnot4:
    li t5, 5
    bne t4, t5, .Lnot5
    rem t3, a3, a4
    beqz t3, .Lmodok
    xor t5, t3, a4
    bgez t5, .Lmodok
    add t3, t3, a4
.Lmodok:
    mv a3, t3
    j .Lstore
.Lnot5:
    li t5, 7
    bne t4, t5, .Lstore
    slt a3, a3, a4
    xori a3, a3, 1
.Lstore:
    sd a3, -16(t6)
.Lnext:
    addi t0, t0, 1
    j .Lloop
.Ldone:
    slli t6, t1, 3
    add t6, a2, t6
    ld t5, -8(t6)           # st[sp]
    addi a5, t1, 10         # 10 + sp
    mul a0, t5, a5
    ret
    .size run, .-run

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
    ld t0, 0(s0)            # st[1]
    srai t0, t0, 1          # floor(st[1] / 2)
    sub a1, a0, t0
    ld s0, 0(sp)
    ld ra, 8(sp)
    addi sp, sp, 16
    ret
    .size solve, .-solve
