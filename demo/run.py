#!/usr/bin/env python3
"""Run RV32I arithmetic and branch instructions on our SystemVerilog CPU."""

import re
import subprocess
import sys
import tempfile
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
R_OPS = {
    "add": (0, 0), "sub": (0, 0x20), "sll": (1, 0),
    "slt": (2, 0), "sltu": (3, 0), "xor": (4, 0),
    "srl": (5, 0), "sra": (5, 0x20), "or": (6, 0), "and": (7, 0),
}
I_OPS = {"addi": 0, "slti": 2, "sltiu": 3, "xori": 4, "ori": 6, "andi": 7}
SHIFTS = {"slli": (1, 0), "srli": (5, 0), "srai": (5, 0x20)}
BRANCHES = {"beq": 0, "bne": 1, "blt": 4, "bge": 5, "bltu": 6, "bgeu": 7}


def register(value):
    if not re.fullmatch(r"x(?:[0-9]|[12][0-9]|3[01])", value):
        raise ValueError(f"Expected register x0–x31, got {value!r}")
    return int(value[1:])


def encode(line):
    line = line.lower().strip()
    if re.fullmatch(r"(?:0x)?[0-9a-f]{8}", line):
        return int(line, 16)

    parts = re.split(r"[\s,]+", line)
    if len(parts) != 4:
        raise ValueError(f"Expected an instruction like addi x1, x0, 5: {line!r}")
    op, first, second, operand = parts
    if op in BRANCHES:
        rs1, rs2 = register(first), register(second)
        offset = int(operand, 0)
        if not -4096 <= offset <= 4094 or offset % 2:
            raise ValueError("Branch offset must be an even byte count from -4096 to 4094")
        return (
            ((offset >> 12) & 1) << 31
            | ((offset >> 5) & 0x3F) << 25
            | (rs2 << 20) | (rs1 << 15) | (BRANCHES[op] << 12)
            | ((offset >> 1) & 0xF) << 8
            | ((offset >> 11) & 1) << 7
            | 0x63
        )

    rd, rs1 = register(first), register(second)
    common = (rs1 << 15) | (rd << 7)

    if op in R_OPS:
        funct3, funct7 = R_OPS[op]
        return (funct7 << 25) | (register(operand) << 20) | (funct3 << 12) | common | 0x33
    if op in I_OPS:
        immediate = int(operand, 0)
        if not -2048 <= immediate <= 2047:
            raise ValueError("I-type immediate must be between -2048 and 2047")
        return ((immediate & 0xFFF) << 20) | (I_OPS[op] << 12) | common | 0x13
    if op in SHIFTS:
        funct3, funct7 = SHIFTS[op]
        amount = int(operand, 0)
        if not 0 <= amount <= 31:
            raise ValueError("Shift amount must be between 0 and 31")
        return (funct7 << 25) | (amount << 20) | (funct3 << 12) | common | 0x13
    raise ValueError(f"Instruction {op!r} is not supported yet")


def main():
    lines = sys.argv[1:]
    if not lines:
        print("RV32I CPU demo — enter assembly or an eight-digit hex instruction.")
        print("Example: addi x1, x0, 5. Press Enter on a blank line to run.\n")
        while True:
            try:
                line = input("cpu> ").strip()
            except EOFError:
                break
            if not line:
                break
            lines.append(line)
    if not lines:
        return
    if len(lines) > 256:
        raise ValueError("The demo accepts at most 256 instructions")

    words = [encode(line) for line in lines]
    print("\nProgram:")
    for address, (line, word) in enumerate(zip(lines, words)):
        print(f"  {address * 4:3}: {word:08x}  {line}")
    print("\nCPU results:", flush=True)

    # Use a test-only instruction memory, leaving the real CPU and its ROM intact.
    sources = [
        "PC/rv32i_pc.sv", "instruction_fields/rv32i_instruction_fields.sv",
        "Control Unit/rv32i_control_unit.sv", "immediate/rv32i_immediate_generator.sv",
        "register_file/rv32i_register_file.sv", "ALU/rv32i_alu.sv",
        "branch_comparison/rv32i_branch_comparison.sv", "rv32i_cpu.sv",
        "demo/rv32i_demo_tb.sv",
    ]
    with tempfile.TemporaryDirectory() as directory:
        program = Path(directory) / "program.hex"
        simulator = Path(directory) / "demo_sim"
        program.write_text("\n".join(f"{word:08x}" for word in words) + "\n")
        compile_result = subprocess.run(
            ["iverilog", "-g2012", "-s", "rv32i_demo_tb", "-o", str(simulator)]
            + [str(ROOT / source) for source in sources], capture_output=True, text=True,
        )
        if compile_result.returncode:
            print(compile_result.stderr, file=sys.stderr)
            sys.exit(compile_result.returncode)
        subprocess.run(
            ["vvp", str(simulator), f"+program={program}", f"+length={len(words)}"],
            check=True,
        )


if __name__ == "__main__":
    try:
        main()
    except (ValueError, FileNotFoundError, subprocess.CalledProcessError) as error:
        print(f"Error: {error}", file=sys.stderr)
        sys.exit(1)
