# Partial implementation: solve and h2 are not implemented.

.text
.type h1, @function
h1:
    slti t0, a0, 1
    xori t0, t0, 1
    xor t0, a0, t0
    snez t0, t0
    add t0, a0, t0

    mul t1, a1, a0
    bnez t1, .Lh1_else

    slli t1, a1, 1
    addi t1, t1, 5
    mul t0, t0, t1
    j .Lh1_return

.Lh1_else:
    li t1, 5
    xor t1, t1, a0
    seqz t1, t1
    sub t0, a1, t1
    add t0, t0, a0

.Lh1_return:
    addi a0, t0, -9
    ret
.size h1, .-h1