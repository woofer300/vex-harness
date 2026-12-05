.text
.globl solve
.type solve, @function
solve:
    addi sp, sp, -32
    sd ra, 24(sp)
    sd s0, 16(sp)
    sd s1, 8(sp)

    mv s0, a5
    mv s1, a4
    mv a0, a7
    li a1, 1
    mv a2, a6
    mv a3, s0
    mv a4, s1
    call bsearch

    rem t0, s0, s1
    beqz t0, .Lsolve_mod_done
    xor t1, s0, s1
    bgez t1, .Lsolve_mod_done
    add t0, t0, s1
.Lsolve_mod_done:
    sub a1, a0, t0

    ld s1, 8(sp)
    ld s0, 16(sp)
    ld ra, 24(sp)
    addi sp, sp, 32
    ret
.size solve, .-solve

.type probe, @function
probe:
    addi t0, a1, -1
    slli t0, t0, 3
    add t0, a0, t0
    ld t0, 0(t0)

    div t1, t0, a3
    rem t2, t0, a3
    beqz t2, .Lprobe_div_done
    xor t3, t0, a3
    bgez t3, .Lprobe_div_done
    addi t1, t1, -1
.Lprobe_div_done:
    sub a0, t1, a2
    ret
.size probe, .-probe

.type bsearch, @function
bsearch:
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
    mv s4, a4

.Lbsearch_loop:
    bgt s1, s2, .Lbsearch_missing
    add t0, s1, s2
    srai s5, t0, 1

    mv a0, s0
    mv a1, s5
    mv a2, s3
    mv a3, s4
    call probe

    beqz a0, .Lbsearch_found
    bltz a0, .Lbsearch_right
    addi s2, s5, -1
    j .Lbsearch_loop

.Lbsearch_right:
    addi s1, s5, 1
    j .Lbsearch_loop

.Lbsearch_found:
    addi t0, s1, 3
    mul a0, s5, t0
    j .Lbsearch_return

.Lbsearch_missing:
    neg a0, s1

.Lbsearch_return:
    ld s5, 8(sp)
    ld s4, 16(sp)
    ld s3, 24(sp)
    ld s2, 32(sp)
    ld s1, 40(sp)
    ld s0, 48(sp)
    ld ra, 56(sp)
    addi sp, sp, 64
    ret
.size bsearch, .-bsearch