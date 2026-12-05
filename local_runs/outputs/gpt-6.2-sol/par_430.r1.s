    .option norvc
    .text

    .equ arr,32
    .equ n,40
    .equ k,48
    .equ a,56
    .equ b,64
    .equ c,72
    .equ d,80
    .equ i1,88
    .equ i2,96
    .equ i3,104
    .equ i4,112
    .equ i5,120
    .equ i6,128
    .equ i7,136
    .equ i8,144
    .equ i9,152
    .equ i10,160
    .equ i11,168
    .equ i12,176
    .equ i13,184
    .equ i14,192
    .equ i15,200
    .equ i16,208
    .equ i17,216
    .equ i18,224
    .equ i19,232
    .equ i20,240
    .equ i21,248
    .equ i22,256
    .equ i23,264
    .equ i24,272
    .equ s,280
    .equ q,288

    .equ x,32
    .equ y,40
    .equ t,48

    .equ A,-1
    .equ S,-2
    .equ M,-3
    .equ R,-4
    .equ EQ,-5
    .equ NE,-6
    .equ LT,-7
    .equ LE,-8
    .equ GT,-9
    .equ GE,-10
    .equ LOAD,-11
    .equ H1,-12
    .equ H2,-13

    # Evaluate a postfix expression in the current stack frame.
    .macro X items:vararg
        .set top,expr_base
        .irp w,\items
            .if \w >= 0
                .if \w >= 32
                    ld t0,\w(sp)
                .else
                    li t0,\w
                .endif
                sd t0,top(sp)
                .set top,top+8
            .elseif \w == LOAD
                ld t0,top-8(sp)
                ld t1,arr(sp)
                addi t0,t0,-1
                slli t0,t0,3
                add t0,t1,t0
                ld t0,0(t0)
                sd t0,top-8(sp)
            .else
                .set top,top-8
                .if \w == H1
                    ld a0,top-8(sp)
                    ld a1,top(sp)
                    call h1
                    mv t0,a0
                .elseif \w == H2
                    ld a0,top-8(sp)
                    ld a1,top(sp)
                    call h2
                    mv t0,a0
                .else
                    ld t0,top-8(sp)
                    ld t1,top(sp)
                    .if \w == A
                        add t0,t0,t1
                    .elseif \w == S
                        sub t0,t0,t1
                    .elseif \w == M
                        mul t0,t0,t1
                    .elseif \w == R
                        rem t0,t0,t1
                        beqz t0,1f
                        xor t2,t0,t1
                        bgez t2,1f
                        add t0,t0,t1
1:
                    .elseif \w == EQ
                        xor t0,t0,t1
                        snez t0,t0
                    .elseif \w == NE
                        xor t0,t0,t1
                        seqz t0,t0
                    .elseif \w == LT
                        slt t0,t0,t1
                        xori t0,t0,1
                    .elseif \w == LE
                        slt t0,t1,t0
                    .elseif \w == GT
                        slt t0,t1,t0
                        xori t0,t0,1
                    .elseif \w == GE
                        slt t0,t0,t1
                    .endif
                .endif
                sd t0,top-8(sp)
            .endif
        .endr
        ld a0,expr_base(sp)
    .endm

    .macro IF target,items:vararg
        X \items
        beqz a0,1f
        j \target
1:
    .endm

    .macro WH target,items:vararg
        X \items
        bnez a0,1f
        j \target
1:
    .endm

    .macro V dst,items:vararg
        X \items
        sd a0,\dst(sp)
    .endm

    .macro ADDR items:vararg
        X \items
        ld t0,arr(sp)
        slli a0,a0,3
        add a0,t0,a0
    .endm

    .macro AR items:vararg
        X \items
        sd a0,24(sp)
    .endm

    .macro AW items:vararg
        ADDR \items
        ld t0,24(sp)
        sd t0,0(a0)
    .endm

    # Each coroutine slot holds a resume PC, a value, and a store address.
    .macro YIELD
        addi s1,s1,-1
        bnez s1,.Lresume\@
        lla t0,.Lresume\@
        sd t0,0(s2)
        jr s3
.Lresume\@:
    .endm

    .macro CV dst,items:vararg
        X \items
        sd a0,8(s2)
        YIELD
        ld t0,8(s2)
        sd t0,\dst(sp)
        YIELD
    .endm

    .macro CR items:vararg
        X \items
        sd a0,8(s2)
    .endm

    .macro CW items:vararg
        ADDR \items
        sd a0,16(s2)
        YIELD
        ld t0,8(s2)
        ld t1,16(s2)
        sd t0,0(t1)
        YIELD
    .endm

    .macro TURN slot,budget
        addi s2,sp,\slot
        li s1,\budget
        jal s3,.Ldispatch
    .endm

    .macro P reverse,first,second,third
        lla t0,\first
        sd t0,296(sp)
        lla t0,\second
        sd t0,320(sp)
        .ifnb \third
            lla t0,\third
            sd t0,344(sp)
        .endif
.Lround\@:
        .if \reverse
            .ifnb \third
                TURN 344,3
            .endif
            TURN 320,2
            TURN 296,1
        .else
            TURN 296,1
            TURN 320,2
            .ifnb \third
                TURN 344,3
            .endif
        .endif
        ld t0,296(sp)
        ld t1,320(sp)
        or t0,t0,t1
        .ifnb \third
            ld t1,344(sp)
            or t0,t0,t1
        .endif
        bnez t0,.Lround\@
    .endm

    .set expr_base,64
    .p2align 2
    .type h1,@function
h1:
    addi sp,sp,-128
    sd a0,x(sp)
    sd a1,y(sp)
    V t,x,x,1,4,6,3,S,GT,x,A,GT,EQ,A
    IF .L1,y,x,M
    V t,t,y,5,y,A,A,x,x,S,t,t,y,GT,S,M,A,M
    j .L2
.L1:
    V t,y,5,x,NE,x,S,S
.L2:
    X t,9,S
    addi sp,sp,128
    ret
    .size h1,.-h1

    .p2align 2
    .type h2,@function
h2:
    addi sp,sp,-128
    sd a0,x(sp)
    sd a1,y(sp)
    V t,5,x,1,S,x,x,LT,A,S
    IF .L3,y,x,LE,x,t,x,EQ,NE,S,x,S
    V t,2,1,M,x,A,x,A,x,A,x,S
    j .L4
.L3:
    V t,t,8,A,y,1,A,M,x,y,S,GT
.L4:
    X x,y,S,x,S
    addi sp,sp,128
    ret
    .size h2,.-h2

    .set expr_base,368
    .p2align 2
    .globl solve
    .type solve,@function
solve:
    addi sp,sp,-480
    sd ra,472(sp)
    sd s1,464(sp)
    sd s2,456(sp)
    sd s3,448(sp)
    sd a0,arr(sp)
    sd a1,n(sp)
    sd a2,k(sp)
    V a,n,n,S
    V b,n,a,H1,3,n,LOAD,A,1,a,S,NE,M
    V c,b,a,H1,2,k,b,3,A,n,S,M,M,M
    V d,a,b,S,c,S,n,LOAD,b,1,LOAD,S,NE,A
    AR d,3,d,M,S
    AW 1
    IF .L5,a,d,A
    IF .L7,7,9,a,M,S
    V d,k,d,n,A,M
    j .L8
.L7:
    P 1,.L9,.L10,.L11
    IF .L24,n,n,S
    V c,a,d,A,1,LOAD,b,NE,M
    AR 4,LOAD,c,d,M,GT
    AW 2
    j .L25
.L24:
    V b,23,b,R
    V a,c,d,d,A,A
    V i4,1
.L26:
    WH .L27,n,i4,S
    IF .L28,n,b,H2,3,A
    IF .L30,n,LOAD,d,S
    V b,i4,i4,b,H1,c,d,M,1,i4,A,LOAD,A,A,NE
    j .L31
.L30:
    V d,23,7,i4,1,A,LOAD,k,b,S,S,A,R
    V d,n,3,LOAD,d,3,LOAD,S,d,c,A,S,n,i4,S,LOAD,M,M,NE
    V c,i4,LOAD,i4,LOAD,3,i4,i4,LOAD,S,S,i4,LOAD,A,S,A
.L31:
    j .L29
.L28:
    V c,i4,1,A,LOAD,k,1,3,A,GT,A,11,R
    IF .L32,b,c,A,c,2,i4,LOAD,A,A,a,M,1,LT,A
    AR 2,b,k,A,i4,EQ,S
    AW 0
    j .L33
.L32:
    AR d,i4,d,H1,A
    AW n,i4,S
.L33:
.L29:
    V b,2,i4,LOAD,5,S,S,11,R
    V i4,i4,1,A
    j .L26
.L27:
.L25:
    V i5,1
.L34:
    WH .L35,n,i5,S
    IF .L36,b,k,a,A,A,b,n,b,EQ,i5,n,S,LOAD,S,S,S
    IF .L38,n,i5,a,A,i5,S,S
    V b,i5,n,i5,S,LOAD,d,M,k,n,i5,S,A,A,EQ
    V k,n,n,GT,3,NE
    j .L39
.L38:
    V k,1,n,A,i5,A,17,R
    V c,i5,LOAD,i5,LOAD,S,d,A
    V c,c,i5,6,i5,S,S,A
.L39:
    j .L37
.L36:
    P 0,.L40,.L41
.L37:
    IF .L50,n,d,GT
    V a,17,n,n,LOAD,S,R
    IF .L52,c,b,H1,k,n,i5,S,LOAD,i5,n,S,LOAD,M,i5,LT,S,A
    AR a,4,3,9,S,S,NE
    AW i5
    j .L53
.L52:
    V c,b,i5,1,A,LOAD,EQ,i5,LOAD,S
    V c,7,4,k,n,S,A,A,k,S,13,R
    V c,n,i5,1,i5,A,LOAD,GT,A,a,EQ
.L53:
    j .L51
.L50:
    AR c,d,GT,8,LE,k,LT
    AW 1
    AR n,i5,S,LOAD,k,3,S,S,1,LOAD,NE
    AW i5
.L51:
    IF .L54,n,b,H1,2,n,S,i5,1,A,LOAD,A,7,NE,M
    P 1,.L56,.L57,.L58
    V c,7,i5,LE,13,R
    j .L55
.L54:
    AR c,3,S,i5,1,A,LOAD,S
    AW i5
    V d,k,k,A,17,R
    V a,a,17,R
.L55:
    V i5,1,i5,A
    j .L34
.L35:
.L8:
    IF .L69,b,5,M
    V i11,1
.L71:
    WH .L72,n,i11,S
    IF .L73,i11,LOAD,4,c,S,S
    P 0,.L75,.L76,.L77
    j .L74
.L73:
    IF .L94,3,LOAD,d,S,n,S,i11,LE,k,EQ
    V a,i11,b,LT,c,S,1,9,d,A,M,A
    AR k,a,7,GT,A
    AW i11,n,S
    j .L95
.L94:
    V d,b,8,i11,LOAD,6,S,A,5,EQ,A
    V k,2,n,i11,S,LOAD,d,A,A
.L95:
    IF .L96,i11,a,A
    V k,1,LOAD,c,d,k,a,c,A,A,NE,A,A
    j .L97
.L96:
    V k,c,n,LOAD,i11,b,k,c,LE,M,NE,n,A,S,GT
    V d,d,13,R
    V k,i11,LOAD,d,S,9,n,d,d,GT,A,d,i11,LOAD,S,S,EQ,b,d,H2,A,k,A,GT
.L97:
    V k,k,7,R
.L74:
    IF .L98,n,i11,S,LOAD,a,a,1,S,M,S,i11,1,A,a,S,A
    P 0,.L100,.L101,.L102
    IF .L113,a,n,S
    V k,i11,k,H2,n,n,H2,a,NE,S
    V b,6,i11,LOAD,n,M,GT,a,GT,i11,S
    j .L114
.L113:
    V b,k,9,LT
    AR 3,LOAD,n,LOAD,n,A,c,A,1,A,S,n,S
    AW i11
.L114:
    j .L99
.L98:
    V d,23,d,R
    V a,3,4,a,A,S
.L99:
    P 0,.L115,.L116
    V i11,i11,1,A
    j .L71
.L72:
    j .L70
.L69:
    V i20,1
.L129:
    WH .L130,n,i20,S
    V b,11,c,7,S,a,S,R
    V c,n,i20,S,LOAD,i20,LOAD,n,n,i20,S,LOAD,S,S,S,13,R
    IF .L131,8,d,S
    AR i20,a,NE
    AW i20
    j .L132
.L131:
    AR d,3,M,i20,LOAD,S
    AW n,i20,S
    IF .L133,3,k,3,LOAD,A,A,1,i20,A,LOAD,A,n,i20,S,LOAD,a,4,LOAD,i20,A,2,M,A,S,A
    AR i20,a,NE,2,LOAD,a,k,A,k,M,n,LOAD,A,7,S,S,A
    AW i20
    j .L134
.L133:
    V c,c,17,R
.L134:
    V b,k,c,A,i20,1,A,LOAD,M,17,R
.L132:
    V i20,i20,1,A
    j .L129
.L130:
.L70:
    j .L6
.L5:
    V d,3,6,3,LOAD,LT,S,3,LE
    V i21,1
.L135:
    WH .L136,n,i21,S
    P 1,.L137,.L138,.L139
    AR b,3,A,c,A,3,A
    AW n,i21,S
    V i21,i21,1,A
    j .L135
.L136:
    V b,k,a,A
.L6:
    V s,0
    V q,1
.L148:
    WH .L149,1,n,A,q,S
    V s,s,3,M,q,LOAD,A
    V q,q,1,A
    j .L148
.L149:
    X 2,a,S,b,6,c,b,M,A,S,b,A,5,b,c,4,NE,S,S,S,S,s,A
    ld s3,448(sp)
    ld s2,456(sp)
    ld s1,464(sp)
    ld ra,472(sp)
    addi sp,sp,480
    ret

.Ldispatch:
    ld t0,0(s2)
    beqz t0,1f
    jr t0
1:
    jr s3

.L9:
    CV i1,1
.L12:
    WH .L13,n,i1,S
    IF .L14,k,2,LOAD,n,A,S,6,M,n,A,3,LOAD,n,i1,M,LT,LT
    CV d,d,13,R
    j .L15
.L14:
    CV b,d,3,LOAD,c,LT,a,4,A,b,GT,S,S
.L15:
    CV i1,i1,1,A
    j .L12
.L13:
    CV c,c,11,R
    CV b,7,n,b,A,S,17,R
    sd zero,0(s2)
    jr s3

.L10:
    CV i2,1
.L16:
    WH .L17,n,i2,S
    CV b,13,n,k,S,1,GT,R
    IF .L18,9,d,S,n,A,b,5,GT,GT
    CV b,11,i2,n,S,k,M,6,S,k,c,A,LT,R
    j .L19
.L18:
    CR b,4,A
    CW i2
.L19:
    CV i2,i2,1,A
    j .L16
.L17:
    CV c,b,4,LOAD,S
    sd zero,0(s2)
    jr s3

.L11:
    CV i3,1
.L20:
    WH .L21,n,i3,S
    IF .L22,a,9,n,LOAD,NE,i3,a,7,A,A,GT,S,i3,GT
    CV a,a,23,R
    CV d,2,LOAD,b,EQ,13,R
    j .L23
.L22:
    CV k,k,i3,n,S,LOAD,A
    CV a,a,11,R
    CV k,n,n,i3,S,LOAD,c,GT,S
.L23:
    CV i3,1,i3,A
    j .L20
.L21:
    CV d,d,11,R
    CV k,n,LOAD,2,S,11,R
    sd zero,0(s2)
    jr s3

.L40:
    CV a,23,a,R
    CV i6,1
.L42:
    WH .L43,n,i6,S
    IF .L44,i6,LOAD,n,LOAD,k,S,A
    CV c,c,7,R
    CV a,13,a,R
    j .L45
.L44:
    CV k,i6,i6,b,S,A
    CV a,n,i6,S,LOAD,i6,LOAD,a,i6,H1,M,M
.L45:
    CV i6,i6,1,A
    j .L42
.L43:
    CV b,8,i5,LOAD,a,A,EQ
    sd zero,0(s2)
    jr s3

.L41:
    CV k,i5,LOAD,k,3,M,EQ,17,R
    CV i7,1
.L46:
    WH .L47,n,i7,S
    CV a,6,1,i7,LOAD,b,S,b,A,c,S,A,S
    CV i7,i7,1,A
    j .L46
.L47:
    IF .L48,k,k,c,EQ,S
    CV k,b,n,i5,S,LOAD,4,EQ,S
    CV a,i5,LOAD,1,i5,LOAD,GT,GT,11,R
    j .L49
.L48:
    CV d,c,9,a,A,S,k,1,M,n,A,S,k,k,8,2,EQ,k,NE,c,GT,S,S,A
.L49:
    sd zero,0(s2)
    jr s3

.L56:
    CV c,n,c,i5,S,k,A,GT
    CV i8,1
.L59:
    WH .L60,n,i8,S
    IF .L61,i5,i8,S
    CV k,k,23,R
    j .L62
.L61:
    CR 1,6,NE
    CW i8
    CV k,c,k,1,LOAD,GT,LT
    CV k,c,n,H2,n,4,LOAD,S,A
.L62:
    CV i8,1,i8,A
    j .L59
.L60:
    IF .L63,c,k,d,7,M,EQ,A
    CR n,LOAD,3,c,A,A,b,S
    CW n,i5,S
    CR c,n,i5,GT,A
    CW n,i5,S
    j .L64
.L63:
    CR a,k,i5,1,A,LOAD,b,A,LE,M
    CW i5
    CR 4,n,i5,H2,EQ,a,S
    CW 1
    CV d,9,3,M,13,R
.L64:
    sd zero,0(s2)
    jr s3

.L57:
    CR 8,n,M
    CW i5
    CV i9,1
.L65:
    WH .L66,i9,n,S
    CV d,b,a,H2,1,S
    CV i9,i9,1,A
    j .L65
.L66:
    CV d,d,11,R
    sd zero,0(s2)
    jr s3

.L58:
    CV i10,1
.L67:
    WH .L68,n,i10,S
    CV d,b,b,M,17,R
    CV d,b,6,6,EQ,S
    CV i10,i10,1,A
    j .L67
.L68:
    CR 1,2,EQ,n,LOAD,S
    CW i5
    sd zero,0(s2)
    jr s3

.L75:
    CV i12,1
.L78:
    WH .L79,i12,n,S
    CR 7,1,3,LOAD,A,8,NE,n,i11,i12,H1,M,A,A
    CW 0
    CV i12,i12,1,A
    j .L78
.L79:
    CV k,d,a,A
    IF .L80,i11,LOAD,n,A,1,6,EQ,a,A,A
    CV d,4,LOAD,n,4,S,i11,n,S,LOAD,A,LT
    j .L81
.L80:
    CR k,2,b,8,H1,S,LE
    CW n,i11,S
.L81:
    sd zero,0(s2)
    jr s3

.L76:
    CR a,5,k,k,A,c,A,GT,c,S,S
    CW 0
    CV i13,1
.L82:
    WH .L83,n,i13,S
    IF .L84,i13,i11,H2,n,i13,S,LOAD,S,d,S
    CV c,a,8,S,c,GT
    CR 2,b,NE
    CW 1
    j .L85
.L84:
    CV a,i13,1,A,LOAD,d,A
.L85:
    CV i13,i13,1,A
    j .L82
.L83:
    CR b,4,A
    CW n,i11,S
    IF .L86,i11,i11,S
    CV d,1,8,i11,S,S
    j .L87
.L86:
    CV d,d,n,d,S,EQ
    CR b,i11,LOAD,k,a,n,A,LE,M,LT
    CW n,i11,S
.L87:
    sd zero,0(s2)
    jr s3

.L77:
    CV i14,1
.L88:
    WH .L89,n,i14,S
    CR i11,c,H1,k,8,A,A
    CW i14
    IF .L90,i11,n,i14,S,LOAD,4,A,LT
    CV k,1,LOAD,n,i14,LOAD,M,LT
    CV c,i14,i14,LOAD,6,A,i11,A,A
    j .L91
.L90:
    CR n,2,LOAD,8,1,LOAD,S,NE,S
    CW i14
.L91:
    CV i14,1,i14,A
    j .L88
.L89:
    IF .L92,n,LOAD,n,i11,S,LOAD,n,i11,S,LOAD,LT,M
    CV k,13,k,R
    j .L93
.L92:
    CV d,c,i11,1,A,LOAD,b,S,A
    CV k,5,2,i11,LOAD,M,S,i11,1,A,LOAD,S
    CV b,b,7,a,a,S,A,LT
.L93:
    sd zero,0(s2)
    jr s3

.L100:
    CV k,4,c,GT,23,R
    CV i15,1
.L103:
    WH .L104,n,i15,S
    CV a,d,i15,S
    CR i11,k,k,M,A
    CW 3
    CV i15,i15,1,A
    j .L103
.L104:
    IF .L105,n,a,LT
    CR b,a,i11,n,S,LOAD,S,S
    CW i11
    j .L106
.L105:
    CR a,i11,b,GT,A
    CW i11
    CV d,k,n,i11,S,LOAD,A,2,k,k,S,S,GT,3,LOAD,S,d,a,S,i11,S,A
.L106:
    CR 4,c,LT
    CW i11
    sd zero,0(s2)
    jr s3

.L101:
    CV a,17,4,d,LT,b,S,R
    CV i16,1
.L107:
    WH .L108,n,i16,S
    CV a,a,17,R
    CV i16,i16,1,A
    j .L107
.L108:
    CV d,k,k,i11,1,A,LOAD,A,3,EQ,i11,A,A
    IF .L109,n,LOAD,2,d,S,8,S,S
    CV a,c,c,i11,3,a,NE,A,LT,A
    j .L110
.L109:
    CV b,b,5,n,i11,S,LOAD,i11,n,S,LOAD,S,A,S
.L110:
    sd zero,0(s2)
    jr s3

.L102:
    CV i17,1
.L111:
    WH .L112,n,i17,S
    CR i11,5,3,d,A,A,M
    CW n,i17,S
    CV i17,i17,1,A
    j .L111
.L112:
    CR a,3,n,i11,S,LOAD,1,A,A,NE
    CW n,i11,S
    CV b,c,b,a,b,c,M,S,S,k,GT,S
    sd zero,0(s2)
    jr s3

.L115:
    CV i18,1
.L117:
    WH .L118,n,i18,S
    IF .L119,d,4,8,M,EQ,i18,LOAD,GT
    CR d,6,n,i18,S,LOAD,S,A
    CW i18
    j .L120
.L119:
    CR k,n,S,9,n,9,EQ,b,d,S,A,S,M
    CW i18
    CV a,d,i11,S,i18,S,17,R
.L120:
    CV a,b,b,H2,n,LOAD,c,A,A
    CV i18,i18,1,A
    j .L117
.L118:
    CV c,6,i11,LOAD,M,b,A
    CV c,1,k,b,NE,k,S,M,11,R
    sd zero,0(s2)
    jr s3

.L116:
    CV a,d,n,b,S,S
    CV i19,1
.L121:
    WH .L122,i19,n,S
    IF .L123,9,a,c,H2,n,M,A
    CR i11,2,LE,a,9,S,d,A,M,i11,A
    CW i19
    j .L124
.L123:
    CV c,5,c,5,3,LE,A,M,8,A
    CV c,4,LOAD,7,M
.L124:
    IF .L125,n,i19,S,LOAD,n,5,GT,S
    CV a,a,23,R
    CV d,d,17,R
    j .L126
.L125:
    CV b,n,i19,S,LOAD,4,LOAD,d,A,S
.L126:
    CV i19,i19,1,A
    j .L121
.L122:
    IF .L127,9,i11,M
    CR i11,d,n,S,LT
    CW i11
    CV k,7,n,S,c,A
    j .L128
.L127:
    CV d,8,4,LOAD,i11,6,i11,EQ,A,S,A
.L128:
    sd zero,0(s2)
    jr s3

.L137:
    CV i22,1
.L140:
    WH .L141,n,i22,S
    CV d,i22,6,S,n,LOAD,a,M,A
    CR n,b,i22,LOAD,i22,EQ,S,a,i21,b,H2,S,S,S
    CW 3
    CV i22,i22,1,A
    j .L140
.L141:
    CV a,a,17,R
    sd zero,0(s2)
    jr s3

.L138:
    CV b,n,2,S
    CV i23,1
.L142:
    WH .L143,n,i23,S
    CV c,n,k,S,7,R
    CV i23,i23,1,A
    j .L142
.L143:
    CV c,6,3,b,A,d,A,S,b,S
    CV k,3,2,b,S,M
    sd zero,0(s2)
    jr s3

.L139:
    CV i24,1
.L144:
    WH .L145,n,i24,S
    IF .L146,8,n,c,H2,A
    CR 5,7,2,n,LOAD,A,A,S
    CW i24
    j .L147
.L146:
    CV c,i24,1,A,LOAD,c,a,S,S
    CV a,a,7,R
.L147:
    CV b,d,9,S,i21,A,i24,n,A,S,17,R
    CV i24,1,i24,A
    j .L144
.L145:
    CV d,i21,4,LOAD,a,9,2,LOAD,d,EQ,A,M,2,LOAD,GT,i21,LOAD,c,S,a,A,A,A,A
    CV c,6,i21,LOAD,A,d,S,2,i21,A,A
    sd zero,0(s2)
    jr s3
    .size solve,.-solve

    .section .note.GNU-stack,"",@progbits