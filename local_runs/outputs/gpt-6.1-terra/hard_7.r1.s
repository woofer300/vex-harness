.text
.align 2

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
    mv s2, a5
    mv a0, s0
    mv a1, s1
    mv a2, s2
    call ack

    li t0, 1000
    div t1, s2, t0
    rem t2, s2, t0
    bgez t2, .Lsolve_div_done
    addi t1, t1, -1
.Lsolve_div_done:
    add t1, s1, t1
    sub t1, s0, t1
    li t0, 3
    sub t1, t0, t1
    mul a1, a0, t1

    ld s2, 0(sp)
    ld s1, 8(sp)
    ld s0, 16(sp)
    ld ra, 24(sp)
    addi sp, sp, 32
    ret
.size solve, .-solve

.type ack, @function
ack:
    addi sp, sp, -32
    sd ra, 24(sp)
    sd s0, 16(sp)
    sd s1, 8(sp)
    sd s2, 0(sp)

    mv s0, a0
    mv s1, a1
    mv s2, a2

    bnez s0, .Lack_m_nonzero
    li t0, 2
    rem t1, s2, t0
    bgez t1, .Lack_mod_done
    addi t1, t1, 2
.Lack_mod_done:
    addi t1, t1, 1
    add a0, s1, t1
    j .Lack_return

.Lack_m_nonzero:
    bnez s1, .Lack_recursive
    addi a0, s0, -1
    li a1, 1
    mv a2, s2
    call ack
    j .Lack_return

.Lack_recursive:
    mv a0, s0
    addi a1, s1, -1
    mv a2, s2
    call ack
    mv a1, a0
    addi a0, s0, -1
    addi a2, s2, -1
    call ack

.Lack_return:
    ld s2, 0(sp)
    ld s1, 8(sp)
    ld s0, 16(sp)
    ld ra, 24(sp)
    addi sp, sp, 32
    ret
.size ack, .-ack

.section .note.GNU-stack,"",@progbits