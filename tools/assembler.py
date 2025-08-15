#!/usr/bin/env python3
"""
A simple assembler for the custom MIPS-like processor described in controller.v.
Outputs hex suitable for use as instruction memory (e.g., isort32.hex).

Supported instructions (see controller.v):
- R-type: add, addu, sub, subu, and, or, xor, nor, slt, sltu
- I-type: addi, addiu, andi, ori, xori, lui, slti, sltiu, lw, sw, beq, bne

Usage:
    python assembler.py input.asm output.hex
"""
import sys
import re

OPCODES = {
    'R':    0b000000,
    'addi': 0b001000,
    'addiu':0b001001,
    'andi': 0b001100,
    'ori':  0b001101,
    'xori': 0b001110,
    'lui':  0b001111,
    'slti': 0b001010,
    'sltiu':0b001011,
    'lw':   0b100011,
    'sw':   0b101011,
    'beq':  0b000100,
    'bne':  0b000101,
}
FUNCTS = {
    'add':  0b000000,
    'addu':  0b000000,
    'sub':  0b000001,
    'and':  0b000010,
    'or':   0b000011,
    'xor':  0b000100,
    'nor':  0b000101,
    'slt':  0b000110,
    'sltu': 0b000111,
}
REGS = {f'$r{i}': i for i in range(32)}
REGS.update({'$zero':0, '$0':0, '$at':1, '$v0':2, '$v1':3, '$a0':4, '$a1':5, '$a2':6, '$a3':7,
             '$t0':8, '$t1':9, '$t2':10, '$t3':11, '$t4':12, '$t5':13, '$t6':14, '$t7':15,
             '$s0':16, '$s1':17, '$s2':18, '$s3':19, '$s4':20, '$s5':21, '$s6':22, '$s7':23,
             '$t8':24, '$t9':25, '$k0':26, '$k1':27, '$gp':28, '$sp':29, '$fp':30, '$ra':31})

def parse_reg(r):
    r = r.strip()
    if r in REGS:
        return REGS[r]
    if r.startswith('$r') and r[2:].isdigit():
        return int(r[2:])
    if r.startswith('$') and r[1:].isdigit():
        return int(r[1:])
    raise ValueError(f'Unknown register: {r}')

def assemble_line(line, labels, pc):
    line = line.split('#')[0].strip()
    if not line:
        return None
    # Label
    if ':' in line:
        label, rest = line.split(':', 1)
        line = rest.strip()
        if not line:
            return None
    if not line:
        return None
    tokens = re.split(r'[\s,()]+', line)
    op = tokens[0].lower()
    args = tokens[1:]
    # R-type
    if op in FUNCTS:
        rd, rs, rt = map(parse_reg, args[:3])
        return (OPCODES['R'] << 26) | (rs << 21) | (rt << 16) | (rd << 11) | (0 << 6) | FUNCTS[op]
    # I-type
    if op in ['addi','addiu','andi','ori','xori','slti','sltiu']:
        rt, rs, imm = parse_reg(args[0]), parse_reg(args[1]), int(args[2],0)
        return (OPCODES[op] << 26) | (rs << 21) | (rt << 16) | (imm & 0xFFFF)
    if op == 'lui':
        rt, imm = parse_reg(args[0]), int(args[1],0)
        return (OPCODES['lui'] << 26) | (0 << 21) | (rt << 16) | (imm & 0xFFFF)
    if op in ['lw','sw']:
        rt, offset, rs = parse_reg(args[0]), int(args[1],0), parse_reg(args[2])
        return (OPCODES[op] << 26) | (rs << 21) | (rt << 16) | (offset & 0xFFFF)
    if op in ['beq','bne']:
        rs, rt, label = parse_reg(args[0]), parse_reg(args[1]), args[2]
        target = labels[label] - (pc + 1)
        return (OPCODES[op] << 26) | (rs << 21) | (rt << 16) | (target & 0xFFFF)
    raise ValueError(f'Unknown instruction: {op}')

def first_pass(lines):
    labels = {}
    pc = 0
    for line in lines:
        l = line.split('#')[0].strip()
        if not l:
            continue
        if ':' in l:
            label = l.split(':')[0].strip()
            labels[label] = pc
            l = l.split(':',1)[1].strip()
            if not l:
                continue
        if l:
            pc += 1
    return labels

def main():
    if len(sys.argv) != 3:
        print('Usage: python assembler.py input.asm output.hex')
        sys.exit(1)
    with open(sys.argv[1]) as f:
        lines = f.readlines()
    labels = first_pass(lines)
    pc = 0
    with open(sys.argv[2], 'w') as out:
        for line in lines:
            try:
                code = assemble_line(line, labels, pc)
                if code is not None:
                    out.write(f'{code:08x}\n')
                    pc += 1
            except Exception as e:
                print(f'Error on line {pc+1}: {line.strip()}')
                print(e)
                sys.exit(1)

if __name__ == '__main__':
    main()
