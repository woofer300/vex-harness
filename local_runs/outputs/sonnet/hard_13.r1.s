    .text
    .globl solve
solve:
    addi sp, sp, -16
    sd ra, 8(sp)
    mv a0, a7
    mv a1, a6
    mv a2, a5
    call solve_impl
    mv a1, a0
    ld ra, 8(sp)
    addi sp, sp, 16
    ret

# solve_impl(a0=x, a1=k, a2=acc) -> a0
solve_impl:
    addi sp, sp, -48
    sd ra, 40(sp)
    sd s0, 32(sp)
    sd s1, 24(sp)
    sd s2, 16(sp)
    mv s0, a0
    mv s1, a1
    mv s2, a2
    li t1, 3
    rem t0, s2, t1
    bgez t0, 1f
    addi t0, t0, 3
1:
    sub a0, s0, t0
    mv a1, s1
    mv a2, s2
    call half
    rem t0, s0, s1
    beqz t0, 2f
    xor t1, t0, s1
    bgez t1, 2f
    add t0, t0, s1
2:
    addi t0, t0, 2
    mul t0, s2, t0
    sub a0, a0, t0
    ld ra, 40(sp)
    ld s0, 32(sp)
    ld s1, 24(sp)
    ld s2, 16(sp)
    addi sp, sp, 48
    ret

# half(a0=x, a1=k, a2=acc) -> a0
half:
    addi sp, sp, -48
    sd ra, 40(sp)
    sd s0, 32(sp)
    sd s1, 24(sp)
    sd s2, 16(sp)
    mv s0, a0
    mv s1, a1
    mv s2, a2
    slt t0, s0, s1
    xori t0, t0, 1
    neg t1, s1
    slt t2, t1, s0
    xori t2, t2, 1
    add t0, t0, t2
    bnez t0, 3f
    sub a0, s2, s0
    j 9f
3:
    rem t3, s0, s1
    beqz t3, 4f
    xor t4, t3, s1
    bgez t4, 4f
    add t3, t3, s1
4:
    sub a2, s2, t3
    li t4, -3
    div t5, s0, t4
    rem t6, s0, t4
    blez t6, 5f
    addi t5, t5, -1
5:
    mv a0, t5
    mv a1, s1
    call solve_impl
    sub a0, a0, s0
    sub a0, s2, a0
9:
    ld ra, 40(sp)
    ld s0, 32(sp)
    ld s1, 24(sp)
    ld s2, 16(sp)
    addi sp, sp, 48
    ret
