# RISC_V · RV32I processor

A 32-bit single-cycle RISC-V CPU written in SystemVerilog. The processor executes register and immediate arithmetic instructions and supports conditional branches and loops.

**Project status:** Working in simulation with 25 RV32I instructions. Full RV32I support and FPGA deployment are still in progress.

## Try the CPU

Install Python 3 and Icarus Verilog (`iverilog` and `vvp`), then run this from the repository root:

```sh
python3 demo/run.py
```

Enter one instruction per line. Press Enter on a blank line to run the program.

```text
cpu> addi x1, x0, 10
cpu> addi x2, x0, 20
cpu> add x3, x1, x2
cpu>
```

Example output:

```text
CPU results:
  PC=0    x1 = 10 (0x0000000a)
  PC=4    x2 = 20 (0x00000014)
  PC=8    x3 = 30 (0x0000001e)
Program finished.
```

The demo assembles the input into machine code, loads it into simulated instruction memory and runs the actual SystemVerilog CPU. The displayed values come from the processor's register file, not a software reimplementation of the ALU.

You can also pass instructions as command-line arguments, including raw eight-digit hexadecimal machine code:

```sh
python3 demo/run.py 'addi x1, x0, 5' 'addi x2, x1, 3'
python3 demo/run.py 00500093
```

This loop adds 10 down to 1, leaving 55 in `x2`. The branch offset is in bytes relative to the branch instruction, so `-8` goes back two instructions to the `add`.

```sh
python3 demo/run.py 'addi x1, x0, 10' 'addi x2, x0, 0' \
  'add x2, x2, x1' 'addi x1, x1, -1' 'bne x1, x0, -8'
```

Register `x0` is always zero. Initialize other registers before reading from them. The demo loads up to 256 instructions and stops when the PC reaches the end of the program. It limits execution to 10,000 instructions to catch infinite loops.

## Supported instructions

| Instruction family | Instructions |
| --- | --- |
| Register arithmetic (R-type) | `ADD`, `SUB`, `SLL`, `SLT`, `SLTU`, `XOR`, `SRL`, `SRA`, `OR`, `AND` |
| Immediate arithmetic (I-type) | `ADDI`, `SLLI`, `SLTI`, `SLTIU`, `XORI`, `SRLI`, `SRAI`, `ORI`, `ANDI` |
| Conditional branches (B-type) | `BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU` |

## CPU components

| Component | Implemented behavior |
| --- | --- |
| [ALU](ALU/rv32i_alu.sv) | Arithmetic, bitwise operations, shifts, signed and unsigned comparisons, and a zero flag. |
| [Program counter](PC/rv32i_pc.sv) | Resets to zero, advances by four, selects a taken branch target, or holds while disabled. |
| [Instruction memory](instruction_memory/rv32i_instruction_memory.sv) | Stores a small demonstration program and returns its instruction for the current PC. |
| [Instruction fields](instruction_fields/rv32i_instruction_fields.sv) | Extracts the opcode, register indices and function fields. |
| [Control Unit](Control%20Unit/rv32i_control_unit.sv) | Decodes 19 arithmetic instructions and six conditional branches. |
| [Register file](register_file/rv32i_register_file.sv) | 32 registers with two read ports and one clocked write port; `x0` always reads as zero. |
| [Immediate generator](immediate/rv32i_immediate_generator.sv) | Builds I-, S-, B-, U- and J-format immediates. The repository also includes standalone I- and B-format modules. |
| [Branch comparison](branch_comparison/rv32i_branch_comparison.sv) | Compares both source registers for equality, inequality, and signed or unsigned ordering. |
| [CPU datapath](rv32i_cpu.sv) | Writes arithmetic results back to registers and selects `PC + immediate` instead of `PC + 4` for taken branches. |

Unsupported instructions halt the current demonstration CPU at their address. Loads, stores, jumps and upper-immediate instructions cannot be executed yet.

## Run simulations

### Full CPU test

```sh
iverilog -g2012 -s rv32i_cpu_tb -o cpu_sim \
  PC/rv32i_pc.sv \
  instruction_memory/rv32i_instruction_memory.sv \
  instruction_fields/rv32i_instruction_fields.sv \
  'Control Unit/rv32i_control_unit.sv' \
  immediate/rv32i_immediate_generator.sv \
  register_file/rv32i_register_file.sv \
  ALU/rv32i_alu.sv \
  branch_comparison/rv32i_branch_comparison.sv \
  rv32i_cpu.sv rv32i_cpu_tb.sv
vvp cpu_sim
```

The full CPU test verifies instruction fetch, `ADDI`, `ADD`, register writeback, taken and untaken branches, and stopping on an unsupported instruction. It should print `ALL CPU TESTS PASSED`.

### Component tests

Run the branch comparison, instruction memory and control unit tests from the repository root.

```sh
iverilog -g2012 -o branch_comparison_sim branch_comparison/*.sv
vvp branch_comparison_sim

iverilog -g2012 -o instruction_memory_sim instruction_memory/*.sv
vvp instruction_memory_sim

iverilog -g2012 -o control_unit_sim \
  'Control Unit/rv32i_control_unit.sv' \
  'Control Unit/rv32i_control_unit_tb.sv'
vvp control_unit_sim
```

Each existing component testbench can be compiled separately with its corresponding source file. The interactive demo uses a separate simulation-only instruction memory and should be run through `demo/run.py` rather than compiled alongside the normal instruction memory.

## Roadmap

- [x] Implement the basic CPU modules.
- [x] Decode all RV32I register and immediate arithmetic instructions.
- [x] Integrate the CPU and execute the first program in simulation.
- [x] Add a terminal demo for custom instructions.
- [x] Implement conditional branches and loops.
- [ ] Add data memory and byte, halfword and word loads/stores.
- [ ] Implement jumps (`JAL`, `JALR`) and upper-immediate operations (`LUI`, `AUIPC`).
- [ ] Handle system instructions, memory ordering and exceptions; verify the full base RV32I instruction set.
- [ ] Synthesize and deploy to an FPGA.
