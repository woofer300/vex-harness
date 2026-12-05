    .text
    .globl solve
    .type solve, @function
solve:
    # a7 = arr, a6 = n
    li      t0, 2
.L1:
    bgt     t0, a6, .L1end
    addi    t1, t0, -1
    slli    t1, t1, 3
    add     t1, a7, t1
    ld      t2, -8(t1)
    ld      t3, 0(t1)
    addi    t4, t0, 2
    mul     t3, t3, t4
    sub     t2, t2, t3
    sd      t2, 0(t1)
    addi    t0, t0, 1
    j       .L1
.L1end:
    ld      t5, 0(a7)          # lo
    li      t6, 1              # pos
    li      a0, 0              # above
    li      t0, 2
.L2:
    bgt     t0, a6, .L2end
    addi    t1, t0, -1
    slli    t1, t1, 3
    add     t1, a7, t1
    ld      t2, 0(t1)          # arr[i]
    ld      t3, -8(t1)         # arr[i-1]
    bge     t2, t5, .Lskip
    mv      t5, t2
    mv      t6, t0
.Lskip:
    slt     t4, t3, t2         # 1 if arr[i] > arr[i-1]
    xori    t4, t4, 1          # Vex bool: 0 if true
    add     a0, a0, t4
    addi    t0, t0, 1
    j       .L2
.L2end:
    sub     t1, a6, a0
    mul     t1, t6, t1
    addi    t1, t1, 1000
    rem     t2, t5, t1
    beqz    t2, .Ldone
    xor     t3, t2, t1
    bgez    t3, .Ldone
    add     t2, t2, t1
.Ldone:
    mv      a1, t2
    ret
    .size solve, .-solve
