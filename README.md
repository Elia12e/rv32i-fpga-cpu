# CPU SICV · RV32I processor

**This CPU is unfinished.** The project contains SystemVerilog building blocks for a 32-bit RISC-V integer processor. Seven testbenches pass individually in Icarus Verilog 13.0. The blocks still need to be connected before the CPU can fetch and execute a program.

## What works today

| Component | Implemented behavior |
| --- | --- |
| [ALU](ALU/rv32i_alu.sv) | Addition, subtraction, bitwise operations, shifts, signed and unsigned comparisons, and a zero flag. |
| [Program counter](PC/rv32i_pc.sv) | Resets to zero, holds while disabled, advances by four, or loads a supplied branch or jump target. |
| [Register file](register_file/rv32i_register_file.sv) | Two read ports and one clocked write port for 32 registers. Register `x0` always reads as zero. |
| [Instruction fields](instruction_fields/rv32i_instruction_fields.sv) | Extracts the opcode, register indices, and function fields from a 32-bit instruction. |
| [Immediate generator](rv32i_immediate_generator.sv) | Builds I-, S-, B-, U-, and J-format immediates. The repository also includes standalone I- and B-format modules. |

## What's next

1. **Decode `ADDI`.** Use the opcode and function fields to select the I-format immediate, choose addition in the ALU, and enable register writeback.
2. **Run a first program in simulation.** Connect the program counter, instruction memory, decoder, register file, immediate generator, and ALU. A first end-to-end test can execute `addi x1, x0, 5` followed by `addi x2, x1, 3` and check that `x2` holds 8.
3. **Expand instruction coverage.** Add register-to-register arithmetic and logic, branch decisions and jump targets, then a data-memory interface for loads and stores. Add short program tests as each group comes online.

## Run a component test

With Icarus Verilog installed, run these commands from the repository root to test the ALU.

```sh
iverilog -g2012 -o alu_sim ALU/rv32i_alu.sv ALU/rv32i_alu_tb.sv
vvp alu_sim
```

The testbench prints a pass message for each check and stops on a failure. The other components can be tested the same way by compiling each source file with its matching `_tb.sv` file.
