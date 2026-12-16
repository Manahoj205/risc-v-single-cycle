# ============================================================
# Bubble sort of a 10-element array of signed 32-bit integers.
# Array lives in data memory at byte addresses 0x00 .. 0x24.
# Uses: add sub and or slt | addi xori ori slti jalr lw | sw | jal | beq bne | lui
# ============================================================
        jal  x1, init_array        # call subroutine, x1 = return address
        addi x11, x0, 36           # end pointer = address of a[9]

outer:  addi x6, x0, 0             # p = &a[0]
inner:  lw   x7, 0(x6)             # x7 = a[j]
        lw   x8, 4(x6)             # x8 = a[j+1]
        slt  x9, x8, x7            # x9 = (a[j+1] < a[j])  (signed)
        beq  x9, x0, noswap        # already in order -> skip
        sw   x8, 0(x6)             # swap
        sw   x7, 4(x6)
noswap: addi x6, x6, 4             # p += 4
        bne  x6, x11, inner        # until p == end
        addi x11, x11, -4          # shrink the unsorted region
        bne  x11, x0, outer        # until end == 0
done:   jal  x0, done              # halt (infinite loop)

# ---------------- subroutine: store test data into memory ----------------
init_array:
        addi x5, x0, 5
        sw   x5, 0(x0)             # a[0] = 5
        addi x5, x0, -3
        sw   x5, 4(x0)             # a[1] = -3
        addi x5, x0, 12
        sw   x5, 8(x0)             # a[2] = 12
        sw   x0, 12(x0)            # a[3] = 0
        addi x5, x0, 7
        sw   x5, 16(x0)            # a[4] = 7
        addi x5, x0, -8
        sw   x5, 20(x0)            # a[5] = -8
        addi x5, x0, 100
        sw   x5, 24(x0)            # a[6] = 100
        addi x5, x0, 7
        sw   x5, 28(x0)            # a[7] = 7 (duplicate)
        lui  x5, 0x12345
        addi x5, x5, 0x678
        sw   x5, 32(x0)            # a[8] = 0x12345678 (big positive)
        lui  x5, 0xFFFFF
        sw   x5, 36(x0)            # a[9] = 0xFFFFF000 = -4096 (big negative)
        jalr x0, x1, 0             # return
