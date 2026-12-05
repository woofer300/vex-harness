    .option norvc
    .text
    .p2align 2
    .globl solve
    .type solve, @function
solve:
    lla a3,.Lbc_solve
    j .Lvm
    .size solve, .-solve

    .type h1, @function
h1:
    mv a2,a1
    mv a1,a0
    li a0,0
    lla a3,.Lbc_h1
    j .Lvm
    .size h1, .-h1

    .type h2, @function
h2:
    mv a2,a1
    mv a1,a0
    li a0,0
    lla a3,.Lbc_h2
    j .Lvm
    .size h2, .-h2

    # Frame slots hold variables, suspended PCs, pending writes, and operands.
    # s0 is the PC. s1 points to the next free operand slot.
    # s2 is the slice budget. s3 is the source branch number, or zero.
    # s4 and s5 are the branch count and direction. s6 is the join PC.
    # s7 is the number of unfinished branches.
.Lvm:
    addi sp,sp,-640
    sd ra,632(sp)
    sd s0,624(sp)
    sd s1,616(sp)
    sd s2,608(sp)
    sd s3,600(sp)
    sd s4,592(sp)
    sd s5,584(sp)
    sd s6,576(sp)
    sd s7,568(sp)
    sd a0,0(sp)
    sd a1,8(sp)
    sd a2,16(sp)
    mv s0,a3
    addi s1,sp,352
    li s3,0

.Ldispatch:
    lbu t0,0(s0)
    addi s0,s0,1
    beqz t0,.Lreturn
    li t1,32
    bltu t0,t1,.Lvariable
    li t1,56
    bltu t0,t1,.Lliteral
    li t1,128
    bgeu t0,t1,.Lvariable_address
    li t1,67
    bgeu t0,t1,.Llookup
    addi s1,s1,-8
    ld t2,-8(s1)
    ld t3,0(s1)
.Llookup:
    addi t0,t0,-56
    slli t0,t0,2
    lla t1,.Lops
    add t0,t0,t1
    lw t0,0(t0)
    add t0,t0,t1
    jr t0

.Lvariable:
    slli t0,t0,3
    add t0,sp,t0
    ld t2,0(t0)
    j .Lpush
.Lliteral:
    addi t2,t0,-32
.Lpush:
    sd t2,0(s1)
    addi s1,s1,8
    j .Ldispatch

.Ladd:
    add t2,t2,t3
    j .Lresult
.Lsub:
    sub t2,t2,t3
    j .Lresult
.Lmul:
    mul t2,t2,t3
    j .Lresult
.Ldiv:
    div t4,t2,t3
    rem t5,t2,t3
    beqz t5,.Ldiv_done
    xor t5,t5,t3
    srli t5,t5,63
    sub t4,t4,t5
.Ldiv_done:
    mv t2,t4
    j .Lresult
.Lrem:
    rem t2,t2,t3
    beqz t2,.Lresult
    xor t4,t2,t3
    bgez t4,.Lresult
    add t2,t2,t3
    j .Lresult
.Leq:
    xor t2,t2,t3
    snez t2,t2
    j .Lresult
.Lne:
    xor t2,t2,t3
    seqz t2,t2
    j .Lresult
.Llt:
    slt t2,t2,t3
    xori t2,t2,1
    j .Lresult
.Lle:
    slt t2,t3,t2
    j .Lresult
.Lgt:
    slt t2,t3,t2
    xori t2,t2,1
    j .Lresult
.Lge:
    slt t2,t2,t3
    j .Lresult

.Larray_read:
    ld t2,-8(s1)
    ld t3,0(sp)
    addi t2,t2,-1
    slli t2,t2,3
    add t2,t3,t2
    ld t2,0(t2)
.Lresult:
    sd t2,-8(s1)
    j .Ldispatch

.Lcall_h1:
    addi s1,s1,-8
    ld a0,-8(s1)
    ld a1,0(s1)
    jal ra,h1
    mv t2,a0
    j .Lresult
.Lcall_h2:
    addi s1,s1,-8
    ld a0,-8(s1)
    ld a1,0(s1)
    jal ra,h2
    mv t2,a0
    j .Lresult

.Ljump_nonzero:
    addi s1,s1,-8
    ld t2,0(s1)
    bnez t2,.Ljump
    j .Lskip_offset
.Ljump_zero:
    addi s1,s1,-8
    ld t2,0(s1)
    beqz t2,.Ljump
.Lskip_offset:
    addi s0,s0,2
    j .Ldispatch
.Ljump:
    lbu t0,0(s0)
    lb t1,1(s0)
    slli t1,t1,8
    or t0,t0,t1
    add s0,s0,t0
    j .Ldispatch

.Lvariable_address:
    addi t0,t0,-128
    slli t0,t0,3
    add t3,sp,t0
    j .Lcapture
.Larray_address:
    addi s1,s1,-8
    ld t2,0(s1)
    ld t3,0(sp)
    slli t2,t2,3
    add t3,t3,t2
.Lcapture:
    addi s1,s1,-8
    ld t2,0(s1)
    slli t0,s3,4
    add t0,sp,t0
    sd t2,288(t0)
    sd t3,296(t0)
    j .Lstep
.Lcommit:
    slli t0,s3,4
    add t0,sp,t0
    ld t2,288(t0)
    ld t3,296(t0)
    sd t2,0(t3)
.Lstep:
    beqz s3,.Ldispatch
    addi s2,s2,-1
    bnez s2,.Ldispatch
    slli t0,s3,3
    add t0,sp,t0
    sd s0,248(t0)
    j .Lnext_branch

.Lpar:
    lb s4,0(s0)
    addi s0,s0,1
    li s5,1
    bgtz s4,.Lpar_setup
    neg s4,s4
    li s5,-1
.Lpar_setup:
    mv s7,s4
    lbu t1,0(s0)
    lbu t2,1(s0)
    slli t2,t2,8
    or t1,t1,t2
    add s6,s0,t1
    addi t0,s0,2
    addi t3,sp,256
    mv t4,s4
.Lpar_load:
    lbu t1,0(t0)
    lbu t2,1(t0)
    slli t2,t2,8
    or t1,t1,t2
    add t1,s0,t1
    sd t1,0(t3)
    addi t0,t0,2
    addi t3,t3,8
    addi t4,t4,-1
    bnez t4,.Lpar_load
    li s3,1
    bgtz s5,.Lselect_branch
    mv s3,s4
    j .Lselect_branch

.Lbranch_done:
    slli t0,s3,3
    add t0,sp,t0
    sd zero,248(t0)
    addi s7,s7,-1
    bnez s7,.Lnext_branch
    mv s0,s6
    li s3,0
    j .Ldispatch
.Lnext_branch:
    add s3,s3,s5
    bnez s3,.Lwrap_forward
    mv s3,s4
.Lwrap_forward:
    ble s3,s4,.Lselect_branch
    li s3,1
.Lselect_branch:
    slli t0,s3,3
    add t0,sp,t0
    ld s0,248(t0)
    beqz s0,.Lnext_branch
    mv s2,s3
    j .Ldispatch

.Lreturn:
    ld a0,-8(s1)
    ld s7,568(sp)
    ld s6,576(sp)
    ld s5,584(sp)
    ld s4,592(sp)
    ld s3,600(sp)
    ld s2,608(sp)
    ld s1,616(sp)
    ld s0,624(sp)
    ld ra,632(sp)
    addi sp,sp,640
    ret

    .p2align 2
.Lops:
    .4byte .Ladd-.Lops, .Lsub-.Lops, .Lmul-.Lops, .Ldiv-.Lops, .Lrem-.Lops
    .4byte .Leq-.Lops, .Lne-.Lops, .Llt-.Lops, .Lle-.Lops, .Lgt-.Lops, .Lge-.Lops
    .4byte .Larray_read-.Lops, .Lcall_h1-.Lops, .Lcall_h2-.Lops
    .4byte .Ljump-.Lops, .Ljump_nonzero-.Lops, .Ljump_zero-.Lops
    .4byte .Lpar-.Lops, .Lbranch_done-.Lops, .Larray_address-.Lops, .Lcommit-.Lops

    .section .rodata
.Lbc_h1:
    .byte 1,1,39,2,57,58,56,131,76
    .byte 3,40,1,56,56,33,41,56,58,71
    .2byte .Lb3-.
    .byte 1,1,56,131,76
    .byte 70
    .2byte .Lb2-.
.Lb3:
    .byte 1,3,2,56,63,1,2,62,63,2,1,38,2,56,1,56,3,2,1,61,56,58,64,61,64,131,76
.Lb2:
    .byte 3,1,63,0
.Lbc_h2:
    .byte 1,2,56,2,57,131,76
    .byte 36,3,2,2,56,57,56,2,56,71
    .2byte .Lb6-.
    .byte 2,2,37,56,57,131,76
    .byte 70
    .2byte .Lb5-.
.Lb6:
    .byte 40,3,3,3,56,61,1,56,34,57,57,131,76
.Lb5:
    .byte 1,3,39,57,57,0
.Lbc_solve:
    .byte 1,34,67,39,57,57,131,76
    .byte 2,36,57,132,76
    .byte 1,67,1,67,2,1,67,56,56,1,56,4,3,56,64,1,62,56,133,76
    .byte 38,2,33,58,56,134,76
    .byte 6,1,67,57,71
    .2byte .Lb9-.
    .byte 36,34,67,39,58,65,3,4,69,3,56,57,33,75,76
    .byte 4,1,34,67,57,34,67,6,56,58,2,56,56,133,76
    .byte 70
    .2byte .Lb8-.
.Lb9:
    .byte 1,38,35,56,56,71
    .2byte .Lb12-.
    .byte 33,135,76
.Lb13:
    .byte 7,1,57,72
    .2byte .Lb14-.
    .byte 4,35,67,6,57,56,71
    .2byte .Lb17-.
    .byte 73,-3
.Lb19:
    .2byte .Lb18-.Lb19,.Lb20-.Lb19,.Lb23-.Lb19,.Lb26-.Lb19
.Lb20:
    .byte 36,5,4,5,7,33,56,67,58,61,56,56,36,58,7,67,4,57,2,57,56,32,75,76
    .byte 33,136,76
.Lb21:
    .byte 1,8,57,72
    .2byte .Lb22-.
    .byte 43,36,3,56,8,58,60,133,76
    .byte 8,33,56,136,76
    .byte 70
    .2byte .Lb21-.
.Lb22:
    .byte 36,41,56,43,60,134,76
    .byte 2,33,1,57,62,35,75,76
    .byte 74
.Lb23:
    .byte 41,5,3,56,56,43,60,133,76
    .byte 33,137,76
.Lb24:
    .byte 1,9,57,72
    .2byte .Lb25-.
    .byte 5,35,67,57,9,75,76
    .byte 9,33,56,137,76
    .byte 70
    .2byte .Lb24-.
.Lb25:
    .byte 7,37,63,45,60,132,76
    .byte 7,7,3,56,58,45,60,133,76
    .byte 74
.Lb26:
    .byte 33,138,76
.Lb27:
    .byte 1,10,57,72
    .2byte .Lb28-.
    .byte 36,10,67,34,38,56,65,56,34,75,76
    .byte 10,67,34,57,49,60,132,76
    .byte 10,33,56,138,76
    .byte 70
    .2byte .Lb27-.
.Lb28:
    .byte 37,38,57,71
    .2byte .Lb31-.
    .byte 4,7,33,56,67,57,7,33,56,67,1,7,57,67,58,7,33,56,67,56,2,58,57,7,67,64,7,75,76
    .byte 3,6,38,63,56,7,61,1,7,57,67,5,58,56,34,57,132,76
    .byte 70
    .2byte .Lb30-.
.Lb31:
    .byte 36,2,6,6,56,58,56,134,76
.Lb30:
    .byte 74
.Lb18:
    .byte 7,67,7,57,2,65,131,76
    .byte 70
    .2byte .Lb16-.
.Lb17:
    .byte 5,55,60,133,76
    .byte 7,67,35,1,56,57,71
    .2byte .Lb34-.
    .byte 1,3,58,49,60,133,76
    .byte 70
    .2byte .Lb33-.
.Lb34:
    .byte 35,1,67,58,1,7,57,75,76
.Lb33:
.Lb16:
    .byte 6,6,6,58,38,64,56,131,76
    .byte 73,-2
.Lb36:
    .2byte .Lb35-.Lb36,.Lb37-.Lb36,.Lb46-.Lb36
.Lb37:
    .byte 33,139,76
.Lb38:
    .byte 1,11,57,72
    .2byte .Lb39-.
    .byte 38,36,56,71
    .2byte .Lb42-.
    .byte 39,6,2,56,56,11,75,76
    .byte 70
    .2byte .Lb41-.
.Lb42:
    .byte 6,41,4,57,56,132,76
    .byte 1,67,38,11,5,2,69,56,63,56,132,76
    .byte 11,35,11,35,69,37,57,57,57,130,76
.Lb41:
    .byte 1,6,69,1,65,11,75,76
    .byte 33,11,56,139,76
    .byte 70
    .2byte .Lb38-.
.Lb39:
    .byte 39,40,57,71
    .2byte .Lb45-.
    .byte 36,34,67,57,134,76
    .byte 70
    .2byte .Lb44-.
.Lb45:
    .byte 7,2,3,34,62,56,6,3,1,68,58,61,57,7,75,76
    .byte 5,6,56,49,60,130,76
    .byte 2,4,61,38,56,6,56,133,76
.Lb44:
    .byte 74
.Lb46:
    .byte 33,140,76
.Lb47:
    .byte 1,12,57,72
    .2byte .Lb48-.
    .byte 6,12,67,2,58,56,71
    .2byte .Lb51-.
    .byte 33,36,5,57,57,1,12,57,75,76
    .byte 70
    .2byte .Lb50-.
.Lb51:
    .byte 2,3,36,62,57,12,57,45,60,133,76
.Lb50:
    .byte 4,12,33,56,67,35,63,7,2,1,67,56,57,3,39,56,56,58,1,12,57,67,56,57,71
    .2byte .Lb54-.
    .byte 3,55,60,131,76
    .byte 40,41,40,63,58,132,76
    .byte 70
    .2byte .Lb53-.
.Lb54:
    .byte 4,3,65,7,3,56,61,133,76
    .byte 38,1,5,57,12,67,63,1,62,57,132,76
.Lb53:
    .byte 12,33,56,140,76
    .byte 70
    .2byte .Lb47-.
.Lb48:
    .byte 2,6,3,58,57,71
    .2byte .Lb57-.
    .byte 33,7,40,2,57,57,1,7,57,67,40,64,38,56,56,57,132,76
    .byte 36,1,7,57,67,6,58,56,7,56,7,7,67,57,64,7,75,76
    .byte 70
    .2byte .Lb56-.
.Lb57:
    .byte 34,6,39,57,64,34,75,76
    .byte 34,1,67,58,34,75,76
.Lb56:
    .byte 37,40,56,7,67,57,1,1,57,40,57,1,67,57,56,71
    .2byte .Lb60-.
    .byte 41,6,56,131,76
    .byte 70
    .2byte .Lb59-.
.Lb60:
    .byte 2,3,69,7,7,3,3,57,57,57,7,61,56,134,76
    .byte 6,55,60,134,76
    .byte 7,67,1,67,56,6,61,7,75,76
.Lb59:
    .byte 74
.Lb35:
    .byte 7,33,56,135,76
    .byte 70
    .2byte .Lb13-.
.Lb14:
    .byte 70
    .2byte .Lb11-.
.Lb12:
    .byte 39,35,1,57,56,71
    .2byte .Lb63-.
    .byte 33,141,76
.Lb64:
    .byte 13,1,57,72
    .2byte .Lb65-.
    .byte 34,1,13,57,67,1,67,1,13,57,67,57,33,56,57,56,131,76
    .byte 1,13,57,67,2,13,67,33,65,57,2,5,57,58,65,71
    .2byte .Lb68-.
    .byte 73,2
.Lb70:
    .2byte .Lb69-.Lb70,.Lb71-.Lb70,.Lb77-.Lb70
.Lb71:
    .byte 33,142,76
.Lb72:
    .byte 1,14,57,72
    .2byte .Lb73-.
    .byte 2,38,58,2,57,14,67,56,1,14,57,67,57,130,76
    .byte 2,13,14,67,57,56,71
    .2byte .Lb76-.
    .byte 34,6,4,56,14,67,57,5,64,56,14,75,76
    .byte 3,1,1,1,14,57,67,56,56,34,56,57,41,1,5,58,2,56,57,58,4,56,14,75,76
    .byte 70
    .2byte .Lb75-.
.Lb76:
    .byte 55,2,60,130,76
.Lb75:
    .byte 14,33,56,142,76
    .byte 70
    .2byte .Lb72-.
.Lb73:
    .byte 1,3,41,56,57,1,13,57,67,1,57,6,57,63,34,75,76
    .byte 5,49,60,133,76
    .byte 74
.Lb77:
    .byte 2,4,5,58,56,13,67,13,56,57,130,76
    .byte 33,143,76
.Lb78:
    .byte 1,15,57,72
    .2byte .Lb79-.
    .byte 1,15,57,67,36,67,4,58,56,38,4,1,15,57,67,57,61,56,15,75,76
    .byte 15,33,56,143,76
    .byte 70
    .2byte .Lb78-.
.Lb79:
    .byte 36,67,1,13,57,67,40,57,56,130,76
    .byte 40,13,63,1,58,13,67,1,13,57,67,13,58,56,35,58,33,67,57,56,5,57,131,76
    .byte 74
.Lb69:
    .byte 1,39,13,5,69,57,58,132,76
    .byte 70
    .2byte .Lb67-.
.Lb68:
    .byte 40,35,1,13,67,33,58,57,57,56,71
    .2byte .Lb82-.
    .byte 2,36,69,13,57,133,76
    .byte 13,33,56,67,6,57,13,75,76
    .byte 70
    .2byte .Lb81-.
.Lb82:
    .byte 2,37,2,35,56,65,56,133,76
    .byte 40,2,5,65,57,1,13,57,75,76
.Lb81:
    .byte 13,2,58,4,62,1,13,57,75,76
    .byte 2,1,34,63,56,32,75,76
.Lb67:
    .byte 13,33,56,141,76
    .byte 70
    .2byte .Lb64-.
.Lb65:
    .byte 34,4,58,33,75,76
    .byte 70
    .2byte .Lb62-.
.Lb63:
    .byte 1,4,68,6,2,57,61,33,75,76
.Lb62:
    .byte 2,3,69,5,4,1,67,56,57,62,131,76
    .byte 1,67,3,37,1,67,2,3,57,57,65,56,56,71
    .2byte .Lb85-.
    .byte 2,39,60,130,76
    .byte 41,3,61,132,76
    .byte 70
    .2byte .Lb84-.
.Lb85:
    .byte 6,39,68,2,1,67,56,57,35,75,76
    .byte 33,144,76
.Lb86:
    .byte 16,1,57,72
    .2byte .Lb87-.
    .byte 73,-3
.Lb89:
    .2byte .Lb88-.Lb89,.Lb90-.Lb89,.Lb93-.Lb89,.Lb99-.Lb89
.Lb90:
    .byte 1,1,58,33,75,76
    .byte 33,145,76
.Lb91:
    .byte 1,17,57,72
    .2byte .Lb92-.
    .byte 41,5,17,57,1,57,57,1,17,57,75,76
    .byte 4,43,60,132,76
    .byte 17,33,56,145,76
    .byte 70
    .2byte .Lb91-.
.Lb92:
    .byte 5,1,16,57,67,56,16,33,56,67,58,132,76
    .byte 74
.Lb93:
    .byte 33,146,76
.Lb94:
    .byte 1,18,57,72
    .2byte .Lb95-.
    .byte 38,1,56,71
    .2byte .Lb98-.
    .byte 33,18,56,67,36,40,2,57,56,2,2,58,1,65,57,18,67,6,56,16,64,57,62,133,76
    .byte 70
    .2byte .Lb97-.
.Lb98:
    .byte 34,1,57,2,57,130,76
.Lb97:
    .byte 18,33,56,146,76
    .byte 70
    .2byte .Lb94-.
.Lb95:
    .byte 5,40,3,6,61,16,56,57,57,133,76
    .byte 74
.Lb99:
    .byte 43,16,1,2,35,65,61,56,60,130,76
    .byte 33,147,76
.Lb100:
    .byte 1,19,57,72
    .2byte .Lb101-.
    .byte 6,34,69,16,19,67,65,57,133,76
    .byte 1,41,1,19,57,67,65,2,61,65,34,75,76
    .byte 19,33,56,147,76
    .byte 70
    .2byte .Lb100-.
.Lb101:
    .byte 4,16,38,56,57,71
    .2byte .Lb104-.
    .byte 16,16,33,56,67,57,16,56,45,60,131,76
    .byte 70
    .2byte .Lb103-.
.Lb104:
    .byte 4,1,61,16,57,16,35,56,56,2,56,132,76
    .byte 35,5,57,1,67,33,34,65,57,56,55,60,131,76
.Lb103:
    .byte 74
.Lb88:
    .byte 73,-2
.Lb106:
    .2byte .Lb105-.Lb106,.Lb107-.Lb106,.Lb113-.Lb106
.Lb107:
    .byte 38,5,35,56,3,2,16,56,61,57,57,41,56,35,75,76
    .byte 33,148,76
.Lb108:
    .byte 1,20,57,72
    .2byte .Lb109-.
    .byte 41,16,56,3,56,45,60,133,76
    .byte 20,33,56,67,1,56,35,67,56,20,67,58,71
    .2byte .Lb112-.
    .byte 6,6,4,57,1,56,20,67,56,4,56,57,20,75,76
    .byte 70
    .2byte .Lb111-.
.Lb112:
    .byte 20,20,57,41,16,56,57,49,60,130,76
    .byte 49,3,6,56,2,58,60,134,76
.Lb111:
    .byte 20,33,56,148,76
    .byte 70
    .2byte .Lb108-.
.Lb109:
    .byte 3,43,60,131,76
    .byte 16,6,68,16,67,6,33,56,61,57,131,76
    .byte 74
.Lb113:
    .byte 33,149,76
.Lb114:
    .byte 1,21,57,72
    .2byte .Lb115-.
    .byte 21,67,35,65,35,57,39,60,134,76
    .byte 5,6,61,41,57,43,60,130,76
    .byte 21,33,56,149,76
    .byte 70
    .2byte .Lb114-.
.Lb115:
    .byte 1,40,63,71
    .2byte .Lb118-.
    .byte 3,4,1,67,56,61,33,67,57,16,75,76
    .byte 70
    .2byte .Lb117-.
.Lb118:
    .byte 1,67,4,4,3,58,58,56,43,60,130,76
.Lb117:
    .byte 74
.Lb105:
    .byte 16,33,56,144,76
    .byte 70
    .2byte .Lb86-.
.Lb87:
    .byte 6,38,57,49,60,134,76
.Lb84:
.Lb11:
.Lb8:
    .byte 2,4,57,3,63,71
    .2byte .Lb121-.
    .byte 40,35,6,57,62,35,75,76
    .byte 73,3
.Lb123:
    .2byte .Lb122-.Lb123,.Lb124-.Lb123,.Lb130-.Lb123,.Lb133-.Lb123
.Lb124:
    .byte 33,150,76
.Lb125:
    .byte 1,22,57,72
    .2byte .Lb126-.
    .byte 22,67,3,56,1,62,133,76
    .byte 22,33,56,150,76
    .byte 70
    .2byte .Lb125-.
.Lb126:
    .byte 6,3,69,3,37,68,1,56,58,71
    .2byte .Lb129-.
    .byte 39,3,60,131,76
    .byte 70
    .2byte .Lb128-.
.Lb129:
    .byte 38,6,1,56,57,32,75,76
    .byte 41,1,67,5,3,58,34,57,56,61,1,67,35,56,1,67,57,57,32,75,76
.Lb128:
    .byte 74
.Lb130:
    .byte 33,2,57,5,57,55,60,134,76
    .byte 33,151,76
.Lb131:
    .byte 1,23,57,72
    .2byte .Lb132-.
    .byte 2,4,1,67,40,58,57,4,57,56,133,76
    .byte 23,33,56,151,76
    .byte 70
    .2byte .Lb131-.
.Lb132:
    .byte 2,35,36,67,57,4,65,56,33,75,76
    .byte 38,2,39,56,56,35,75,76
    .byte 74
.Lb133:
    .byte 41,41,1,67,57,33,67,1,62,57,2,1,58,39,5,58,58,56,57,34,75,76
    .byte 33,152,76
.Lb134:
    .byte 1,24,57,72
    .2byte .Lb135-.
    .byte 5,43,60,133,76
    .byte 24,33,56,152,76
    .byte 70
    .2byte .Lb134-.
.Lb135:
    .byte 39,2,60,130,76
    .byte 1,67,6,57,39,60,133,76
    .byte 74
.Lb122:
    .byte 70
    .2byte .Lb120-.
.Lb121:
    .byte 4,6,3,58,58,71
    .2byte .Lb138-.
    .byte 43,4,60,132,76
    .byte 2,1,57,71
    .2byte .Lb141-.
    .byte 1,67,38,57,49,60,133,76
    .byte 1,2,41,56,57,1,67,1,67,33,67,1,67,2,58,63,2,62,2,1,57,57,57,57,57,134,76
    .byte 70
    .2byte .Lb140-.
.Lb141:
    .byte 40,5,57,6,1,65,56,132,76
    .byte 39,1,6,57,56,133,76
.Lb140:
    .byte 70
    .2byte .Lb137-.
.Lb138:
    .byte 39,39,5,64,57,1,4,57,56,132,76
    .byte 38,39,3,56,57,130,76
.Lb137:
    .byte 73,-3
.Lb143:
    .2byte .Lb142-.Lb143,.Lb144-.Lb143,.Lb150-.Lb143,.Lb156-.Lb143
.Lb144:
    .byte 33,153,76
.Lb145:
    .byte 25,1,57,72
    .2byte .Lb146-.
    .byte 5,2,57,1,57,35,57,71
    .2byte .Lb149-.
    .byte 25,25,61,25,75,76
    .byte 6,1,56,1,57,45,60,132,76
    .byte 70
    .2byte .Lb148-.
.Lb149:
    .byte 41,33,56,39,60,133,76
    .byte 6,33,67,63,25,56,134,76
.Lb148:
    .byte 25,33,56,153,76
    .byte 70
    .2byte .Lb145-.
.Lb146:
    .byte 34,1,1,67,65,57,131,76
    .byte 35,2,56,1,3,69,63,131,76
    .byte 74
.Lb150:
    .byte 33,154,76
.Lb151:
    .byte 1,26,57,72
    .2byte .Lb152-.
    .byte 35,67,26,57,33,67,26,67,63,5,57,57,26,75,76
    .byte 38,34,57,71
    .2byte .Lb155-.
    .byte 6,5,4,2,58,58,64,34,67,57,39,60,133,76
    .byte 4,2,4,6,56,57,56,40,57,39,60,130,76
    .byte 70
    .2byte .Lb154-.
.Lb155:
    .byte 1,3,38,3,56,56,56,49,60,133,76
    .byte 37,6,61,32,75,76
    .byte 35,6,57,3,26,57,57,45,60,133,76
.Lb154:
    .byte 26,33,56,154,76
    .byte 70
    .2byte .Lb151-.
.Lb152:
    .byte 6,5,56,43,60,133,76
    .byte 74
.Lb156:
    .byte 4,3,57,2,65,5,4,2,56,38,62,56,57,134,76
    .byte 33,155,76
.Lb157:
    .byte 1,27,57,72
    .2byte .Lb158-.
    .byte 6,1,2,57,56,35,4,4,56,57,27,57,62,71
    .2byte .Lb161-.
    .byte 5,35,67,58,27,33,68,27,63,57,4,2,56,36,56,57,132,76
    .byte 38,33,67,57,27,75,76
    .byte 70
    .2byte .Lb160-.
.Lb161:
    .byte 27,67,27,33,56,67,27,41,57,61,36,64,40,57,61,130,76
.Lb160:
    .byte 27,33,56,155,76
    .byte 70
    .2byte .Lb157-.
.Lb158:
    .byte 1,4,69,6,2,68,35,63,1,3,56,6,56,62,56,133,76
    .byte 74
.Lb142:
    .byte 73,-2
.Lb163:
    .2byte .Lb162-.Lb163,.Lb164-.Lb163,.Lb170-.Lb163
.Lb164:
    .byte 33,156,76
.Lb165:
    .byte 1,28,57,72
    .2byte .Lb166-.
    .byte 40,5,1,67,5,58,6,58,63,3,57,5,28,33,56,67,58,35,67,63,57,57,71
    .2byte .Lb169-.
    .byte 37,2,57,132,76
    .byte 70
    .2byte .Lb168-.
.Lb169:
    .byte 28,33,56,67,33,28,56,67,58,40,65,40,5,56,65,131,76
.Lb168:
    .byte 28,33,56,156,76
    .byte 70
    .2byte .Lb165-.
.Lb166:
    .byte 34,67,1,57,4,38,61,56,131,76
    .byte 4,1,1,67,5,61,63,57,134,76
    .byte 74
.Lb170:
    .byte 5,6,1,67,2,56,61,56,35,75,76
    .byte 33,157,76
.Lb171:
    .byte 1,29,57,72
    .2byte .Lb172-.
    .byte 29,35,1,1,29,57,67,65,62,1,56,57,2,57,131,76
    .byte 29,33,56,157,76
    .byte 70
    .2byte .Lb171-.
.Lb172:
    .byte 40,3,1,67,2,57,57,34,1,67,1,57,57,58,58,130,76
    .byte 6,45,60,134,76
    .byte 74
.Lb162:
.Lb120:
    .byte 32,158,76
    .byte 33,159,76
.Lb173:
    .byte 31,1,33,56,57,72
    .2byte .Lb174-.
    .byte 30,35,58,31,67,56,158,76
    .byte 31,33,56,159,76
    .byte 70
    .2byte .Lb173-.
.Lb174:
    .byte 30,4,2,63,4,2,56,57,3,57,6,4,2,64,58,36,56,33,5,6,57,39,57,56,56,56,56,0

    .section .note.GNU-stack,"",@progbits