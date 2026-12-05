    .text
    .globl solve
    .type solve, @function
solve:
    # a7 = arr, a6 = n, a5 = k
    # r = k % n (floor modulo)
    rem t0, a5, a6
    beqz t0, .Lr_done
    xor t1, t0, a6
    bgez t1, .Lr_done
    add t0, t0, a6
.Lr_done:
    li t1, 0                # t = 0
.Louter:
    bge t1, t0, .Lrot_done
    ld t2, 0(a7)            # first = arr[1]
    li t3, 1                # i = 1
    mv t4, a7
.Linner:
    bge t3, a6, .Linner_done
    ld t5, 8(t4)
    sd t5, 0(t4)
    addi t4, t4, 8
    addi t3, t3, 1
    j .Linner
.Linner_done:
    addi t5, a6, -1
    slli t5, t5, 3
    add t5, t5, a7
    sd t2, 0(t5)            # arr[n] = first
    addi t1, t1, 1
    j .Louter
.Lrot_done:
    li t6, 0                # check = 0
    li t3, 1                # i = 1
    mv t4, a7
.Lloop2:
    bgt t3, a6, .Lloop2_done
    ld t5, 0(t4)
    sub a0, t3, t0          # i - r
    mul t5, t5, a0          # arr[i] * (i - r)
    add t6, t6, t5
    addi t4, t4, 8
    addi t3, t3, 1
    j .Lloop2
.Lloop2_done:
    ld a0, 0(a7)            # arr[1]
    addi t5, a6, -1
    slli t5, t5, 3
    add t5, t5, a7
    ld a2, 0(t5)            # arr[n]
    slt a3, a2, a0          # 1 if arr[1] > arr[n]
    xori a3, a3, 1          # Vex compare: 0 if true, 1 if false
    addi a4, a3, 2          # 2 + cmp
    mul a1, t6, a4          # check * (2 + cmp)
    ret
    .size solve, .-solve
