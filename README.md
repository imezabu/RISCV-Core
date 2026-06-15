# RISCV-Core
The project implements a subset of the RV32I instruction set in verilog. This implements an ALU, register file, and control logic. The processor retrieves program instructions from Block RAM (BRAM) through an AXI-based memory interface. Instruction fetch requests are issued over AXI.
## Architecture

The processor consists of several core components:

- Instruction Fetch Unit
- Control Unit
- Register File
- Arithmetic Logic Unit (ALU)
- Program Counter Logic

Together these components form a complete RISC-V execution pipeline capable of executing assembly programs.
