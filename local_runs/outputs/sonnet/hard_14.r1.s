    .text
    .globl solve
cmp:
    slt t0, a1, a0
    xori t0, t0, 1
    slt t1, a0, a1
    xori t1, t1, 1
    sub a0, t0, t1
    ret

solve:
    addi sp, sp, -80
    sd ra, 72(sp)
    sd s1, 16(sp)
    sd s2, 24(sp)
    sd s3, 32(sp)
    sd s4, 40(sp)
    sd s5, 48(sp)
    sd s6, 56(sp)
    sd s7, 64(sp)
    mv s1, a7
    mv s2, a6
    mv s3, a5
    mv s4, a4
    mv a0, s3
    mv a1, s4
    call cmp
    mv s5, a0
    andi a0, s1, 3
    neg t0, s3
    andi a1, t0, 3
    call cmp
    addi a0, a0, 3
    mul s5, s5, a0
    addi s5, s5, 9
    mv a0, s1
    mv a1, s2
    call cmp
    mul s5, a0, s5
    slt t0, s1, s2
    xori t0, t0, 1
    slt t1, s3, s4
    xori t1, t1, 1
    slt t2, t0, t1
    xori s6, t2, 1
    neg t0, s5
    li t1, 5
    sub t1, t1, s6
    rem t2, t0, t1
    xor t3, t2, t1
    bgez t3, 1f
    add t2, t2, t1
1:
    sub s7, t2, s6
    mul t0, s5, s6
    bnez t0, 2f
    mv a0, s7
    mv a1, s5
    call cmp
    li t0, -7
    mul a0, a0, t0
    sub s7, s7, a0
    j 3f
2:
    neg a0, s7
    sub a1, s6, s5
    call cmp
    sub s7, a0, s7
3:
    mv a0, s4
    neg a1, s2
    call cmp
    sub t0, s6, a0
    addi t0, t0, 10
    mul t0, s5, t0
    addi t0, t0, 100
    mul a1, s7, t0
    ld ra, 72(sp)
    ld s1, 16(sp)
    ld s2, 24(sp)
    ld s3, 32(sp)
    ld s4, 40(sp)
    ld s5, 48(sp)
    ld s6, 56(sp)
    ld s7, 64(sp)
    addi sp, sp, 80
    ret
