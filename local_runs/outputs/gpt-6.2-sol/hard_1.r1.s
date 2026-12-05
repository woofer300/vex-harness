    .text
    .p2align 2
    .type probe, @function
probe:
    addi t0, a5, -1
    slli t0, t0, 3
    add  t0, a0, t0
    ld   t0, 0(t0)
    div  a6, t0, a4
    rem  t1, t0, a4
    beqz t1, .Lprobe_subtract
    xor  t1, t1, a4
    bgez t1, .Lprobe_subtract
    addi a6, a6, -1
.Lprobe_subtract:
    sub  a6, a6, a3
    ret
    .size probe, .-probe

    .p2align 2
    .type bsearch, @function
bsearch:
    addi sp, sp, -16
    sd   ra, 8(sp)
.Lsearch_loop:
    blt  a2, a1, .Lsearch_empty
    add  a5, a1, a2
    srai a5, a5, 1
    call probe
    beqz a6, .Lsearch_found
    bltz a6, .Lsearch_right
    addi a2, a5, -1
    j    .Lsearch_loop
.Lsearch_right:
    addi a1, a5, 1
    j    .Lsearch_loop
.Lsearch_found:
    addi t0, a1, 3
    mul  a0, a5, t0
    j    .Lsearch_return
.Lsearch_empty:
    neg  a0, a1
.Lsearch_return:
    ld   ra, 8(sp)
    addi sp, sp, 16
    ret
    .size bsearch, .-bsearch

    .p2align 2
    .globl solve
    .type solve, @function
solve:
    addi sp, sp, -16
    sd   ra, 8(sp)

    rem  t0, a5, a4
    beqz t0, .Lsolve_save_mod
    xor  t1, t0, a4
    bgez t1, .Lsolve_save_mod
    add  t0, t0, a4
.Lsolve_save_mod:
    sd   t0, 0(sp)

    mv   a0, a7
    li   a1, 1
    mv   a2, a6
    mv   a3, a5
    call bsearch

    ld   t0, 0(sp)
    sub  a1, a0, t0
    ld   ra, 8(sp)
    addi sp, sp, 16
    ret
    .size solve, .-solve