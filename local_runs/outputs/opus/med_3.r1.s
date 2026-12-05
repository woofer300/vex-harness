    .text
    .globl solve
    .align 2
solve:
    li t0, 0            # steps
    li t1, 0            # acc
.Lcond:
    slt t2, a6, a7      # 1 if x > k
    xori t2, t2, 1      # vex bool: 0 if x > k
    neg t3, a6          # 0 - k
    slt t4, a7, t3      # 1 if x < -k
    xori t4, t4, 1      # vex bool
    mul t2, t2, t4
    bnez t2, .Ldone
    # floor div / mod of x by k
    div t5, a7, a6
    rem t6, a7, a6
    beqz t6, .Lnoadj
    xor a0, t6, a6
    bgez a0, .Lnoadj
    addi t5, t5, -1
    add t6, t6, a6
.Lnoadj:
    add a0, t0, t6      # steps + x % k
    sub t1, t1, a0      # acc = acc - (steps + x%k)
    mv a7, t5           # x = x / k
    addi t0, t0, 1
    j .Lcond
.Ldone:
    sub a0, a7, t0      # x - steps
    addi a0, a0, 100    # 100 + (x - steps)
    mul a1, t1, a0      # acc * (...)
    ret
