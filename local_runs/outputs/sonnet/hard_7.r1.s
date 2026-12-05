    .text
    .globl solve
    .globl ack

ack:
    addi sp, sp, -32
    sd ra, 24(sp)
    sd s0, 16(sp)
    sd s1, 8(sp)
    sd s2, 0(sp)
    mv s0, a0
    mv s1, a1
    mv s2, a2
    bnez s0, .Lm_nonzero
    andi t0, s2, 1
    addi t0, t0, 1
    add a0, s1, t0
    j .Lack_ret
.Lm_nonzero:
    bnez s1, .Ln_nonzero
    addi a0, s0, -1
    li a1, 1
    mv a2, s2
    call ack
    j .Lack_ret
.Ln_nonzero:
    mv a0, s0
    addi a1, s1, -1
    mv a2, s2
    call ack
    mv a1, a0
    addi a0, s0, -1
    addi a2, s2, -1
    call ack
.Lack_ret:
    ld ra, 24(sp)
    ld s0, 16(sp)
    ld s1, 8(sp)
    ld s2, 0(sp)
    addi sp, sp, 32
    ret

solve:
    addi sp, sp, -32
    sd ra, 24(sp)
    sd s0, 16(sp)
    sd s1, 8(sp)
    sd s2, 0(sp)
    mv s0, a7
    mv s1, a6
    mv s2, a5
    mv a0, s0
    mv a1, s1
    mv a2, s2
    call ack
    li t0, 1000
    div t1, s2, t0
    rem t2, s2, t0
    bgez t2, 1f
    addi t1, t1, -1
1:
    add t1, s1, t1
    sub t1, s0, t1
    li t3, 3
    sub t1, t3, t1
    mul a1, a0, t1
    ld ra, 24(sp)
    ld s0, 16(sp)
    ld s1, 8(sp)
    ld s2, 0(sp)
    addi sp, sp, 32
    ret
