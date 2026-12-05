    .text
    .p2align 2
    .type ping, @function
ping:
    addi    t0, a0, 1
    sltiu   t0, t0, 3
    beqz    t0, .Lping_step

    sub     t0, a0, a1
    addi    t0, t0, 4
    mul     a0, a2, t0
    ret

.Lping_step:
    li      t0, 3
    rem     t1, a0, t0
    bgez    t1, .Lping_mod_done
    add     t1, t1, t0
.Lping_mod_done:
    add     a2, a2, t1
    srai    a0, a0, 1
    addi    a1, a1, 1
    j       pong
    .size ping, .-ping

    .p2align 2
    .type pong, @function
pong:
    addi    t0, a0, 1
    sltiu   t0, t0, 3
    beqz    t0, .Lpong_step

    slli    t0, a1, 1
    sub     a0, a2, t0
    ret

.Lpong_step:
    slli    t0, a1, 2
    rem     t1, a0, t0
    beqz    t1, .Lpong_mod_done
    xor     t2, t1, t0
    bgez    t2, .Lpong_mod_done
    add     t1, t1, t0
.Lpong_mod_done:
    sub     a2, a2, t1
    addi    a1, a1, 1
    li      t0, -3
    rem     t1, a0, t0
    div     a0, a0, t0
    blez    t1, .Lpong_div_done
    addi    a0, a0, -1
.Lpong_div_done:
    j       ping
    .size pong, .-pong

    .p2align 2
    .globl solve
    .type solve, @function
solve:
    addi    sp, sp, -32
    sd      ra, 24(sp)
    sd      a7, 16(sp)
    sd      a6, 8(sp)

    mv      a0, a7
    li      a1, 0
    mv      a2, a6
    call    ping
    sd      a0, 0(sp)

    ld      t0, 16(sp)
    li      t1, 7
    rem     a2, t0, t1
    bgez    a2, .Lsolve_mod_done
    add     a2, a2, t1
.Lsolve_mod_done:
    ld      a0, 8(sp)
    li      a1, 0
    call    pong

    ld      t0, 16(sp)
    li      t1, 5
    rem     t2, t0, t1
    div     t0, t0, t1
    bgez    t2, .Lsolve_div_done
    addi    t0, t0, -1
.Lsolve_div_done:
    sub     t0, a0, t0
    ld      t1, 0(sp)
    sub     a1, t1, t0

    ld      ra, 24(sp)
    addi    sp, sp, 32
    ret
    .size solve, .-solve

    .section .note.GNU-stack,"",@progbits