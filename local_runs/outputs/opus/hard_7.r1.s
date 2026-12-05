    .text
    .align 2

# ack(m=a0, n=a1, k=a2) -> a0 (internal LP64-like convention)
    .type ack, @function
ack:
    addi sp, sp, -32
    sd ra, 24(sp)
    sd s0, 16(sp)
    sd s1, 8(sp)
    mv s0, a0
    mv s1, a2
.Lack_loop:
    bnez s0, .Lack_m_nz
    # m == 0 (true): return n + (1 + floormod(k, 2))
    andi t0, s1, 1
    addi t0, t0, 1
    add a0, a1, t0
    ld ra, 24(sp)
    ld s0, 16(sp)
    ld s1, 8(sp)
    addi sp, sp, 32
    ret
.Lack_m_nz:
    bnez a1, .Lack_rec
    # n == 0 (true): return ack(m - 1, 1, k)
    addi s0, s0, -1
    li a1, 1
    j .Lack_loop
.Lack_rec:
    # inner = ack(m, n - 1, k)
    mv a0, s0
    addi a1, a1, -1
    mv a2, s1
    call ack
    # return ack(m - 1, inner, k - 1)
    mv a1, a0
    addi s0, s0, -1
    addi s1, s1, -1
    j .Lack_loop
    .size ack, .-ack

# solve: Vex-ABI, m=a7, n=a6, k=a5, result in a1
    .globl solve
    .type solve, @function
solve:
    addi sp, sp, -48
    sd ra, 40(sp)
    sd s0, 32(sp)
    sd s1, 24(sp)
    sd s2, 16(sp)
    mv s0, a7
    mv s1, a6
    mv s2, a5
    mv a0, s0
    mv a1, s1
    mv a2, s2
    call ack
    # floor(k / 1000)
    li t1, 1000
    div t2, s2, t1
    rem t3, s2, t1
    bgez t3, .Lsolve_nofix
    addi t2, t2, -1
.Lsolve_nofix:
    # n + q
    add t4, s1, t2
    # m - (n + q)
    sub t4, s0, t4
    # 3 - (...)
    li t5, 3
    sub t4, t5, t4
    # ack * (...)
    mul a1, a0, t4
    ld ra, 40(sp)
    ld s0, 32(sp)
    ld s1, 24(sp)
    ld s2, 16(sp)
    addi sp, sp, 48
    ret
    .size solve, .-solve
