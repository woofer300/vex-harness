    .text

# probe(arr=a0, mid=a1, t=a2, s=a3) -> a0
    .globl probe
probe:
    slli t0, a1, 3
    addi t0, t0, -8
    add t0, a0, t0
    ld t1, 0(t0)
    div t2, t1, a3
    rem t3, t1, a3
    beqz t3, 1f
    xor t4, t3, a3
    bgez t4, 1f
    addi t2, t2, -1
1:
    sub a0, t2, a2
    ret

# bsearch(arr=a0, lo=a1, hi=a2, t=a3, s=a4) -> a0
# preserves a3, a4
    .globl bsearch
bsearch:
.Lbs_loop:
    ble a1, a2, .Lbs_cont
    neg a0, a1
    ret
.Lbs_cont:
    add t0, a1, a2
    srai t0, t0, 1
    slli t1, t0, 3
    addi t1, t1, -8
    add t1, a0, t1
    ld t2, 0(t1)
    div t3, t2, a4
    rem t5, t2, a4
    beqz t5, 2f
    xor t6, t5, a4
    bgez t6, 2f
    addi t3, t3, -1
2:
    sub t3, t3, a3
    bnez t3, .Lbs_nz
    addi t4, a1, 3
    mul a0, t0, t4
    ret
.Lbs_nz:
    bgez t3, .Lbs_left
    addi a1, t0, 1
    j .Lbs_loop
.Lbs_left:
    addi a2, t0, -1
    j .Lbs_loop

# solve: arr=a7, n=a6, t=a5, s=a4 ; result in a1
    .globl solve
solve:
    addi sp, sp, -16
    sd ra, 8(sp)
    mv a0, a7
    li a1, 1
    mv a2, a6
    mv a3, a5
    call bsearch
    rem t0, a3, a4
    beqz t0, 3f
    xor t1, t0, a4
    bgez t1, 3f
    add t0, t0, a4
3:
    sub a1, a0, t0
    ld ra, 8(sp)
    addi sp, sp, 16
    ret
