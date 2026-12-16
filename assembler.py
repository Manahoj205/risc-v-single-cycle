#!/usr/bin/env python3
"""Tiny RV32I assembler for the project's instruction subset.
Usage: python3 assembler.py prog.s prog.hex
Supports: add sub and or slt | addi xori ori slti jalr lw | sw | jal | beq bne | lui
Syntax:   add x1,x2,x3 | addi x1,x2,-5 | lw x1,8(x2) | sw x1,8(x2) | beq x1,x2,label
          jal x1,label | jalr x1,x2,0 | lui x1,0x12345 | labels end with ':' | '#' = comment
"""
import sys, re

R = {'add': (0, 0x00), 'sub': (0, 0x20), 'and': (7, 0), 'or': (6, 0), 'slt': (2, 0)}
I = {'addi': 0, 'xori': 4, 'ori': 6, 'slti': 2}
B = {'beq': 0, 'bne': 1}

def reg(s):
    m = re.fullmatch(r'x(\d+)', s.strip())
    assert m and 0 <= int(m.group(1)) < 32, f'bad register {s}'
    return int(m.group(1))

def chk(v, bits, signed=True):
    lo, hi = (-(1 << (bits - 1)), (1 << (bits - 1)) - 1) if signed else (0, (1 << bits) - 1)
    assert lo <= v <= hi, f'immediate {v} out of range for {bits} bits'
    return v & ((1 << bits) - 1)

def enc_r(f7, rs2, rs1, f3, rd, op): return (f7 << 25) | (rs2 << 20) | (rs1 << 15) | (f3 << 12) | (rd << 7) | op
def enc_i(imm, rs1, f3, rd, op):     return (chk(imm, 12) << 20) | (rs1 << 15) | (f3 << 12) | (rd << 7) | op
def enc_s(imm, rs2, rs1, f3, op):
    i = chk(imm, 12); return ((i >> 5) << 25) | (rs2 << 20) | (rs1 << 15) | (f3 << 12) | ((i & 31) << 7) | op
def enc_b(imm, rs2, rs1, f3, op):
    i = chk(imm, 13)
    return (((i >> 12) & 1) << 31) | (((i >> 5) & 63) << 25) | (rs2 << 20) | (rs1 << 15) | (f3 << 12) | \
           (((i >> 1) & 15) << 8) | (((i >> 11) & 1) << 7) | op
def enc_j(imm, rd, op):
    i = chk(imm, 21)
    return (((i >> 20) & 1) << 31) | (((i >> 1) & 0x3FF) << 21) | (((i >> 11) & 1) << 20) | \
           (((i >> 12) & 0xFF) << 12) | (rd << 7) | op

def main(src, dst):
    lines, labels, pc = [], {}, 0
    for raw in open(src):
        line = raw.split('#')[0].strip()
        while ':' in line:
            lab, line = line.split(':', 1); labels[lab.strip()] = pc; line = line.strip()
        if line:
            lines.append((pc, line)); pc += 4
    words = []
    for pc, line in lines:
        op, _, rest = line.partition(' ')
        a = [x.strip() for x in rest.split(',')] if rest.strip() else []
        if op in R:
            f3, f7 = R[op]; w = enc_r(f7, reg(a[2]), reg(a[1]), f3, reg(a[0]), 0x33)
        elif op in I:
            w = enc_i(int(a[2], 0), reg(a[1]), I[op], reg(a[0]), 0x13)
        elif op == 'lw':
            m = re.fullmatch(r'(-?\w+)\((x\d+)\)', a[1]); w = enc_i(int(m.group(1), 0), reg(m.group(2)), 2, reg(a[0]), 0x03)
        elif op == 'sw':
            m = re.fullmatch(r'(-?\w+)\((x\d+)\)', a[1]); w = enc_s(int(m.group(1), 0), reg(a[0]), reg(m.group(2)), 2, 0x23)
        elif op == 'jalr':
            w = enc_i(int(a[2], 0), reg(a[1]), 0, reg(a[0]), 0x67)
        elif op == 'jal':
            w = enc_j(labels[a[1]] - pc, reg(a[0]), 0x6F)
        elif op in B:
            w = enc_b(labels[a[2]] - pc, reg(a[1]), reg(a[0]), B[op], 0x63)
        elif op == 'lui':
            w = (chk(int(a[1], 0), 20, signed=False) << 12) | (reg(a[0]) << 7) | 0x37
        else:
            raise SystemExit(f'unknown instruction: {line}')
        words.append((pc, w, line))
    with open(dst, 'w') as f:
        for pc, w, line in words: f.write(f'{w:08x}\n')
    for pc, w, line in words: print(f'{pc:04x}: {w:08x}   {line}')
    print('labels:', {k: hex(v) for k, v in labels.items()})

if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
