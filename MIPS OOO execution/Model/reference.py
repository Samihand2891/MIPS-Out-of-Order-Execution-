MASK32 = 0xFFFFFFFF


def signed32(value):
    return value - (1 << 32) if value & 0x80000000 else value


def execute(program):
    regs = [0] * 32

    for index, instr in enumerate(program):
        opcode = (instr >> 26) & 0x3F
        rs = (instr >> 21) & 0x1F
        rt = (instr >> 16) & 0x1F
        rd = (instr >> 11) & 0x1F
        shamt = (instr >> 6) & 0x1F
        funct = instr & 0x3F

        a, b = regs[rs], regs[rt]

        if opcode == 0x00 and shamt == 0:
            destination = rd

            if funct == 0x20:
                result = a + b
            elif funct == 0x22:
                result = a - b
            elif funct == 0x24:
                result = a & b
            elif funct == 0x25:
                result = a | b
            elif funct == 0x2A:
                result = int(signed32(a) < signed32(b))
            else:
                raise ValueError(f"Unsupported funct at instruction {index}")

        elif opcode == 0x08:
            destination = rt
            immediate = instr & 0xFFFF

            if immediate & 0x8000:
                immediate -= 0x10000

            result = a + immediate

        else:
            raise ValueError(f"Unsupported encoding at instruction {index}")

        if destination != 0:
            regs[destination] = result & MASK32

    return regs


if __name__ == "__main__":
    program = [
        0x20020003,  # addi r2, r0, 3
        0x20050007,  # addi r5, r0, 7
        0x00A23020,  # add  r6, r5, r2
        0x00453822,  # sub  r7, r2, r5
        0x20A50001,  # addi r5, r5, 1
        0x00E0402A,  # slt  r8, r7, r0
        0x00C50020,  # add  r0, r6, r5
    ]

    registers = execute(program)

    for reg in [0, 2, 5, 6, 7, 8]:
        print(f"r{reg:02d} = {registers[reg]:08X}")

