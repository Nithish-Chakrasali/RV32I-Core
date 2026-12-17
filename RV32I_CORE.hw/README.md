# RV32I Processor

A Verilog-based implementation of a **32-bit RISC-V processor supporting the RV32I instruction set**. The project focuses on understanding processor architecture, datapath design, control logic, memory operations, and instruction execution through RTL design and simulation.

## Overview

This project implements a single-cycle RV32I processor. Each instruction is processed through the datapath and control logic, with the processor updating its state at the clock edge.

The design includes:
- Program Counter (PC)
- Instruction Memory
- Register File
- Immediate Generator
- Control Unit
- ALU and ALU Decoder
- Branch and Next-PC Logic
- Load/Store Unit (LSU)
- Data Memory
- Writeback logic

## Architecture

The following diagram illustrates the overall processor architecture.

![RV32I Processor Architecture](diagrams/rv32i_architecture.png)

## Instruction Datapaths

The following diagrams highlight the datapath operation for selected RV32I instructions.

### 1. Load Word (LW)

![LW Datapath](diagrams/lw_datapath.png)

### 2. Store Word (SW)

![SW Datapath](diagrams/sw_datapath.png)

### 3. Add Upper Immediate to PC (AUIPC)

![AUIPC Datapath](diagrams/auipc_datapath.png)

### 4. Branch Not Equal (BNE)

![BNE Datapath](diagrams/bne_datapath.png)

### 5. Jump and Link Register (JALR)

![JALR Datapath](diagrams/jalr_datapath.png)

## Supported Instruction Set

The processor is designed to support the RV32I base integer instruction set, including:

- **Arithmetic and Logical Operations**
- **Immediate Arithmetic and Logical Operations**
- **Load and Store Operations**
- **Conditional Branch Instructions**
- **Unconditional Jump Instructions**
- **Upper Immediate Instructions**

## Verification

The processor has been tested through Verilog simulation and testbenches.

Selected instruction-level verification cases include:

| Instruction | Description | Verification |
|---|---|---|
| LW | Load Word | PASS |
| SW | Store Word | PASS |
| AUIPC | Add Upper Immediate to PC | PASS |
| BNE | Branch if Not Equal | PASS |
| JALR | Jump and Link Register | PASS |

The testbench checks processor state, including register values, memory contents, and program counter updates.

## Tools Used

- Verilog HDL
- Xilinx Vivado
- Git and GitHub

## Repository Structure

```text
RV32I_CORE/
│
├── rtl/
│   └── Verilog design files
│
├── tb/
│   └── Testbench files
│
├── diagrams/
│   ├── rv32i_architecture.png
│   ├── lw_datapath.png
│   ├── sw_datapath.png
│   ├── auipc_datapath.png
│   ├── bne_datapath.png
│   └── jalr_datapath.png
│
├── program.hex
└── README.md
```

*Update the folder names and program filename above to match the actual repository structure.*

## Project Objective

The objective of this project is to understand and implement the internal working of a RISC-V processor, from instruction decoding to datapath execution and writeback.

This project provides practical experience in RTL design, modular hardware development, processor integration, and functional verification.