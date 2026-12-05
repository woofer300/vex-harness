    .text
    .globl solve
    .type solve, @function
solve:
    # arr=a7, n=a6, cnt=a5, m=a4
    li t0, 1
.L1:
    bgt t0, a6, .L1end
    addi t1, t0, -1
    slli t1, t1, 3
    add t1, a7, t1
    ld t2, 0(t1)            # arr[i]
    rem t3, t2, a4
    beqz t3, .Lmodok
    xor t4, t3, a4
    bgez t4, .Lmodok
    add t3, t3, a4
.Lmodok:
    addi t3, t3, 1          # b
    slti t4, t2, 0          # 1 if arr[i] < 0
    li t5, 2
    sub t5, t5, t4          # (arr[i] < 0) + 1  (vex boolean)
    mul t5, t0, t5
    addi t3, t3, -1
    slli t3, t3, 3
    add t3, a5, t3
    ld t6, 0(t3)
    add t6, t6, t5
    sd t6, 0(t3)
    addi t0, t0, 1
    j .L1
.L1end:
    li t0, 1                # j
    li t1, 1                # mode
.L2:
    bgt t0, a4, .L2end
    addi t2, t0, -1
    slli t2, t2, 3
    add t2, a5, t2
    ld t2, 0(t2)
    addi t3, t1, -1
    slli t3, t3, 3
    add t3, a5, t3
    ld t3, 0(t3)
    ble t2, t3, .Lnoupd
    mv t1, t0
.Lnoupd:
    addi t0, t0, 1
    j .L2
.L2end:
    addi t3, t1, -1
    slli t3, t3, 3
    add t3, a5, t3
    ld t3, 0(t3)            # cnt[mode]
    ld t4, 0(a5)            # cnt[1]
    slli t4, t4, 1
    sub t3, t3, t4
    addi t3, t3, 1000
    mul a1, t1, t3
    ret
    .size solve, .-solve
