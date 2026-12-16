_start:
    # 0x0000_0000 -> DMEM base
    # x27 points to the base of the checked DMEM result window
    addi    x27, x0, 0

    # x18 = 51 = 0b0011_0011
    addi    x18, x0, 51
    # x19 = 5 = 0b0000_0101
    addi    x19, x0, 5

    # x9 = 1
    addi    x9, x0, 1
    # x20 = 7
    addi    x20, x0, 7
    # x21 = -7
    addi    x21, x0, -7

    # x22 = -257 = 0xFFFFFEFF
    addi    x22, x0, -257

    # >> addi
    # 51 - 10 = 41
    addi    x5, x18, -10
    sw      x5, 0(x27)
    # -1 = 0xFFFFFFFF
    addi    x5, x0, -1
    sw      x5, 4(x27)
    # 0x400, immediate bits can look like funct7=0100000
    addi    x5, x0, 0x400
    sw      x5, 8(x27)
    # -7 + 7 = 0
    addi    x5, x21, 7
    sw      x5, 12(x27)

    # >> sw
    # -257 = 0xFFFFFEFF
    sw      x22, 16(x27)
    # 17 = 0x00000011
    addi    x5, x0, 17
    sw      x5, 20(x27)
    # -5 = 0xFFFFFFFB
    addi    x5, x0, -5
    sw      x5, 24(x27)
    # 0x123 = 291
    addi    x5, x0, 0x123
    sw      x5, 28(x27)

    # >> add
    # 51 + 5 = 56
    add     x5, x18, x19
    sw      x5, 32(x27)
    # -7 + 7 = 0
    add     x5, x21, x20
    sw      x5, 36(x27)

    # >> sub
    # 51 - 5 = 46
    sub     x5, x18, x19
    sw      x5, 40(x27)
    # -7 - 7 = -14 = 0xFFFFFFF2
    sub     x5, x21, x20
    sw      x5, 44(x27)

    # >> and
    # 51 & 5 = 1
    and     x5, x18, x19
    sw      x5, 48(x27)
    # 0xFFFFFEFF & 51 = 0x33
    and     x5, x22, x18
    sw      x5, 52(x27)

    # >> andi
    # 51 & 3 = 3
    andi    x5, x18, 3
    sw      x5, 56(x27)
    # 0xFFFFFEFF & 0x0FF = 0xFF
    andi    x5, x22, 0x0ff
    sw      x5, 60(x27)

    # >> or
    # 51 | 5 = 55
    or      x5, x18, x19
    sw      x5, 64(x27)
    # 51 | -7 = 0xFFFFFFFB
    or      x5, x18, x21
    sw      x5, 68(x27)

    # >> ori
    # 5 | 0x330 = 0x335
    ori     x5, x19, 0x330
    sw      x5, 72(x27)
    # 0 | -1 = 0xFFFFFFFF
    ori     x5, x0, -1
    sw      x5, 76(x27)

    # >> slt
    # -7 < 7 = 1
    slt     x5, x21, x20
    sw      x5, 80(x27)
    # 7 < -7 = 0
    slt     x5, x20, x21
    sw      x5, 84(x27)

    # >> slti
    # -7 < 0 = 1
    slti    x5, x21, 0
    sw      x5, 88(x27)
    # 1 < 0 = 0
    slti    x5, x9, 0
    sw      x5, 92(x27)

    # >> lw
    # load 0xFFFFFEFF from DMEM[0x10]
    lw      x5, 16(x27)
    sw      x5, 96(x27)
    # load 0xFFFFFFFB from DMEM[0x18]
    lw      x5, 24(x27)
    sw      x5, 100(x27)

    # >> bne
    # (-7 != 7) = 1, branch should be taken
    addi    x5, x0, 1
    bne     x21, x20, _label_bne_taken
    addi    x5, x0, 0
_label_bne_taken:
    sw      x5, 104(x27)
    # (7 != 7) = 0, branch should not be taken
    addi    x5, x0, 1
    bne     x20, x20, _label_bne_not_taken
    addi    x5, x0, 0
_label_bne_not_taken:
    sw      x5, 108(x27)

    # >> jal
    # first link address = 0x10c
    jal     x5, _label_jal_1
    addi    x6, x0, -1
_label_jal_1:
    sw      x5, 112(x27)
    # second link address = 0x118
    jal     x5, _label_jal_2
    addi    x6, x0, -2
_label_jal_2:
    sw      x5, 116(x27)

    # Special halt marker used by the testbench
    .word 0x00100073
