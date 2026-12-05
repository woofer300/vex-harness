    .text

# ping(x=a0, d=a1, acc=a2) -> a0
    .globl ping
ping:
    addi t0, a0, 1
    li t1, 3
    bltu t0, t1, .Lping_base
    # t2 = floor(x / 2)
    li t1, 2
    div t2, a0, t1
    rem t3, a0, t1
    beqz t3, .Lping_q
    xor t4, t3, t1
    bgez t4, .Lping_q
    addi t2, t2, -1
.Lping_q:
    # t3 = floor(x % 3)
    li t1, 3
    rem t3, a0, t1
    beqz t3, .Lping_m
    xor t4, t3, t1
    bgez t4, .Lping_m
    add t3, t3, t1
.Lping_m:
    add a2, a2, t3
    addi a1, a1, 1
    mv a0, t2
    j pong
.Lping_base:
    # acc * (4 + (x - d))
    sub t0, a0, a1
    addi t0, t0, 4
    mul a0, a2, t0
    ret

# pong(x=a0, d=a1, acc=a2) -> a0
    .globl pong
pong:
    addi t0, a0, 1
    li t1, 3
    bltu t0, t1, .Lpong_base
    # t2 = floor(x / -3)
    li t1, -3
    div t2, a0, t1
    rem t3, a0, t1
    beqz t3, .Lpong_q
    xor t4, t3, t1
    bgez t4, .Lpong_q
    addi t2, t2, -1
.Lpong_q:
    # t3 = floor(x % (4 * d))
    slli t1, a1, 2
    rem t3, a0, t1
    beqz t3, .Lpong_m
    xor t4, t3, t1
    bgez t4, .Lpong_m
    add t3, t3, t1
.Lpong_m:
    sub a2, a2, t3
    addi a1, a1, 1
    mv a0, t2
    j ping
.Lpong_base:
    # acc - (d * 2)
    slli t0, a1, 1
    sub a0, a2, t0
    ret

# solve(x=a7, y=a6) -> a1  (Vex-ABI)
    .globl solve
solve:
    addi sp, sp, -32
    sd ra, 24(sp)
    sd s0, 16(sp)
    sd s1, 8(sp)
    sd s2, 0(sp)
    mv s0, a7
    mv s1, a6
    # a = ping(x, 0, y)
    mv a0, s0
    li a1, 0
    mv a2, s1
    call ping
    mv s2, a0
    # x % 7 (floor)
    li t1, 7
    rem t3, s0, t1
    bgez t3, .Lsolve_m
    add t3, t3, t1
.Lsolve_m:
    # b = pong(y, 0, x % 7)
    mv a0, s1
    li a1, 0
    mv a2, t3
    call pong
    # q = floor(x / 5)
    li t1, 5
    div t2, s0, t1
    rem t3, s0, t1
    bgez t3, .Lsolve_q
    addi t2, t2, -1
.Lsolve_q:
    # a - (b - q)
    sub t0, a0, t2
    sub a1, s2, t0
    ld ra, 24(sp)
    ld s0, 16(sp)
    ld s1, 8(sp)
    ld s2, 0(sp)
    addi sp, sp, 32
    ret
