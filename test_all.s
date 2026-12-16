# Self-checking test of every instruction. Results stored to data memory (see tb_all.v)
        addi x1, x0, 5
        addi x2, x0, -3
        add  x3, x1, x2          # 2
        sub  x4, x1, x2          # 8
        and  x5, x1, x2          # 5
        or   x6, x1, x2          # 0xFFFFFFFD
        slt  x7, x2, x1          # 1
        slt  x8, x1, x2          # 0
        xori x9, x1, 15          # 10
        ori  x10, x1, 48         # 53
        slti x11, x2, 0          # 1
        lui  x12, 0x12345        # 0x12345000
        sw   x3, 0(x0)
        sw   x4, 4(x0)
        sw   x5, 8(x0)
        sw   x6, 12(x0)
        sw   x7, 16(x0)
        sw   x8, 20(x0)
        sw   x9, 24(x0)
        sw   x10, 28(x0)
        sw   x11, 32(x0)
        sw   x12, 36(x0)
        lw   x13, 36(x0)
        sw   x13, 40(x0)         # lw test: 0x12345000
        addi x14, x0, 1
        beq  x1, x1, L1          # taken
        addi x14, x0, 99         # must be skipped
L1:     bne  x1, x2, L2          # taken
        addi x14, x0, 99         # must be skipped
L2:     beq  x1, x2, bad         # not taken
        bne  x1, x1, bad         # not taken
        sw   x14, 44(x0)         # 1 -> branches OK
        jal  x15, F              # x15 = return address
        addi x17, x0, 2          # executed after return
        sw   x17, 52(x0)         # 2
        sw   x15, 48(x0)         # return address (0x84)
        jal  x0, end
F:      addi x16, x0, 3
        sw   x16, 56(x0)         # 3
        jalr x0, x15, 0          # return
bad:    addi x20, x0, -1
        sw   x20, 60(x0)         # error flag
end:    jal  x0, end
