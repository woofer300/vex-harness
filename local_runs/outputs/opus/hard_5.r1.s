    .text

# merge(a0=arr, a1=tmp, a2=lo, a3=mid, a4=hi) -> a0
    .globl merge
merge:
    mv t0, a2              # i = lo
    addi t1, a3, 1         # j = mid + 1
    mv t2, a2              # k = lo
    li t3, 0               # inv = 0
.Lm_loop1:
    bgt t2, a4, .Lm_copy
    li t4, 1               # take_left = 1
    bgt t1, a4, .Lm_set0
    bgt t0, a3, .Lm_decide
    addi t5, t0, -1
    slli t5, t5, 3
    add t5, a0, t5
    ld t5, 0(t5)
    srai t5, t5, 2
    addi t6, t1, -1
    slli t6, t6, 3
    add t6, a0, t6
    ld t6, 0(t6)
    srai t6, t6, 2
    bgt t5, t6, .Lm_decide
.Lm_set0:
    li t4, 0
.Lm_decide:
    addi a5, t2, -1
    slli a5, a5, 3
    add a5, a1, a5         # &tmp[k]
    bnez t4, .Lm_right
    addi t5, t0, -1
    slli t5, t5, 3
    add t5, a0, t5
    ld t5, 0(t5)
    sd t5, 0(a5)
    addi t0, t0, 1
    j .Lm_next
.Lm_right:
    addi t6, t1, -1
    slli t6, t6, 3
    add t6, a0, t6
    ld t6, 0(t6)
    sd t6, 0(a5)
    # inv = inv + (mid - (i + 1))
    addi t5, t0, 1
    sub t5, a3, t5
    add t3, t3, t5
    addi t1, t1, 1
.Lm_next:
    addi t2, t2, 1
    j .Lm_loop1
.Lm_copy:
    mv t2, a2
.Lm_loop2:
    bgt t2, a4, .Lm_done
    addi t5, t2, -1
    slli t5, t5, 3
    add t6, a1, t5
    ld t6, 0(t6)
    add t5, a0, t5
    sd t6, 0(t5)
    addi t2, t2, 1
    j .Lm_loop2
.Lm_done:
    mv a0, t3
    ret

# sort(a0=arr, a1=tmp, a2=lo, a3=hi) -> a0
    .globl sort
sort:
    blt a2, a3, .Ls_work
    li a0, 0
    ret
.Ls_work:
    addi sp, sp, -64
    sd ra, 56(sp)
    sd s0, 48(sp)
    sd s1, 40(sp)
    sd s2, 32(sp)
    sd s3, 24(sp)
    sd s4, 16(sp)
    sd s5, 8(sp)
    mv s0, a0
    mv s1, a1
    mv s2, a2
    mv s3, a3
    add s4, a2, a3
    srai s4, s4, 1         # mid = floor((lo+hi)/2)
    mv a0, s0
    mv a1, s1
    mv a2, s2
    mv a3, s4
    call sort
    mv s5, a0
    mv a0, s0
    mv a1, s1
    addi a2, s4, 1
    mv a3, s3
    call sort
    add s5, s5, a0
    mv a0, s0
    mv a1, s1
    mv a2, s2
    mv a3, s4
    mv a4, s3
    call merge
    add a0, a0, s5
    ld ra, 56(sp)
    ld s0, 48(sp)
    ld s1, 40(sp)
    ld s2, 32(sp)
    ld s3, 24(sp)
    ld s4, 16(sp)
    ld s5, 8(sp)
    addi sp, sp, 64
    ret

# solve: arr=a7, tmp=a6, n=a5 ; result in a1
    .globl solve
solve:
    addi sp, sp, -32
    sd ra, 24(sp)
    sd s0, 16(sp)
    sd s1, 8(sp)
    sd s2, 0(sp)
    mv s0, a7
    mv s1, a6
    mv s2, a5
    mv a0, s0
    mv a1, s1
    li a2, 1
    mv a3, s2
    call sort
    # inv * (1000 + (arr[1] - floor(arr[n] / 2)))
    ld t0, 0(s0)
    addi t1, s2, -1
    slli t1, t1, 3
    add t1, s0, t1
    ld t1, 0(t1)
    srai t1, t1, 1
    sub t0, t0, t1
    addi t0, t0, 1000
    mul a1, a0, t0
    ld ra, 24(sp)
    ld s0, 16(sp)
    ld s1, 8(sp)
    ld s2, 0(sp)
    addi sp, sp, 32
    ret
