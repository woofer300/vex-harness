.text
.align 2

.type ping, @function
ping:
    addi t0, a0, 1
    li t1, 3
    bltu t0, t1, .Lping_base

    li t0, 3
    rem t1, a0, t0
    bgez t1, .Lping_mod_done
    addi t1, t1, 3
.Lping_mod_done:
    add a2, a2, t1
    addi a1, a1, 1
    srai a0, a0, 1
    j pong

.Lping_base:
    addi t0, a0, 4
    sub t0, t0, a1
    mul a0, a2, t0
    ret
.size ping, .-ping

.type pong, @function
pong:
    addi t0, a0, 1
    li t1, 3
    bltu t0, t1, .Lpong_base

    andi t0, a0, 3
    mul t0, t0, a1
    sub a2, a2, t0
    addi a1, a1, 1
    li t0, -3
    div t1, a0, t0
    rem t2, a0, t0
    beqz t2, .Lpong_div_done
    bltz a0, .Lpong_div_done
    addi t1, t1, -1
.Lpong_div_done:
    mv a0, t1
    j ping

.Lpong_base:
    slli t0, a1, 1
    sub a0, a2, t0
    ret
.size pong, .-pong

.globl solve
.type solve, @function
solve:
    addi sp, sp, -32
    sd ra, 24(sp)
    sd s0, 16(sp)
    sd s1, 8(sp)
    sd s2, 0(sp)

    mv s0, a7
    mv s1, a6

    mv a0, s0
    li a1, 0
    mv a2, s1
    call ping
    mv s2, a0

    li t0, 7
    rem a2, s0, t0
    bgez a2, .Lsolve_mod_done
    addi a2, a2, 7
.Lsolve_mod_done:
    mv a0, s1
    li a1, 0
    call pong

    li t0, 5
    div t1, s0, t0
    rem t2, s0, t0
    bgez t2, .Lsolve_div_done
    addi t1, t1, -1
.Lsolve_div_done:
    sub t0, a0, t1
    sub a1, s2, t0

    ld s2, 0(sp)
    ld s1, 8(sp)
    ld s0, 16(sp)
    ld ra, 24(sp)
    addi sp, sp, 32
    ret
.size solve, .-solve

.section .note.GNU-stack,"",@progbits