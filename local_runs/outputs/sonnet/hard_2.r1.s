    .text
    .globl solve

ping:
    addi sp, sp, -16
    sd ra, 8(sp)
    addi t0, a0, 1
    sltiu t0, t0, 3
    beqz t0, .Lping_rec
    slli t1, a2, 2
    sub t2, a0, a1
    add a0, t1, t2
    ld ra, 8(sp)
    addi sp, sp, 16
    ret
.Lping_rec:
    li t0, 3
    rem t1, a0, t0
    bgez t1, 1f
    addi t1, t1, 3
1:
    add a2, a2, t1
    srai a0, a0, 1
    addi a1, a1, 1
    call pong
    ld ra, 8(sp)
    addi sp, sp, 16
    ret

pong:
    addi sp, sp, -16
    sd ra, 8(sp)
    addi t0, a0, 1
    sltiu t0, t0, 3
    beqz t0, .Lpong_rec
    slli t1, a1, 1
    sub a0, a2, t1
    ld ra, 8(sp)
    addi sp, sp, 16
    ret
.Lpong_rec:
    li t0, 4
    rem t1, a0, t0
    bgez t1, 1f
    addi t1, t1, 4
1:
    mul t1, t1, a1
    sub a2, a2, t1
    li t0, -3
    div t2, a0, t0
    rem t3, a0, t0
    blez t3, 2f
    addi t2, t2, -1
2:
    mv a0, t2
    addi a1, a1, 1
    call ping
    ld ra, 8(sp)
    addi sp, sp, 16
    ret

solve:
    addi sp, sp, -32
    sd ra, 24(sp)
    sd s0, 16(sp)
    sd s1, 8(sp)
    sd s2, 0(sp)
    mv s0, a7
    mv s1, a6
    mv a0, s0
    li a1, 0
    mv a2, s1
    call ping
    mv s2, a0
    li t0, 7
    rem t1, s0, t0
    bgez t1, 1f
    addi t1, t1, 7
1:
    mv a2, t1
    mv a0, s1
    li a1, 0
    call pong
    li t0, 5
    div t1, s0, t0
    rem t2, s0, t0
    bgez t2, 2f
    addi t1, t1, -1
2:
    sub t3, a0, t1
    sub a1, s2, t3
    ld ra, 24(sp)
    ld s0, 16(sp)
    ld s1, 8(sp)
    ld s2, 0(sp)
    addi sp, sp, 32
    ret
