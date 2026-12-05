    .text
    .globl solve
solve:
    li a5, 0
    li a4, 0
loop:
    neg t1, a6
    slt t0, a6, a7
    bnez t0, body
    slt t0, a7, t1
    beqz t0, done
body:
    rem t2, a7, a6
    div t3, a7, a6
    beqz t2, nofix
    xor t4, t2, a6
    bgez t4, nofix
    addi t3, t3, -1
    add t2, t2, a6
nofix:
    add t5, a5, t2
    sub a4, a4, t5
    mv a7, t3
    addi a5, a5, 1
    j loop
done:
    sub t0, a7, a5
    addi t0, t0, 100
    mul a1, a4, t0
    ret
