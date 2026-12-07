# SystemVerilog Matrix Addition

![Language](https://img.shields.io/badge/Language-SystemVerilog-blue)
![Simulator](https://img.shields.io/badge/Simulator-Icarus_Verilog-orange)
![Waveform](https://img.shields.io/badge/Waveform-GTKWave-green)
![Platform](https://img.shields.io/badge/Platform-Linux-red)

## Overview

An RTL implementation of a 4×4 matrix addition unit using
SystemVerilog. The system retrieves two matrices from main
memory, performs parallel element-wise addition using a
dedicated matrix ALU, and stores the result back into memory.

A testbench acts as the execution controller, managing
memory access, data transfers, and arithmetic operations.

## Features

- 4×4 matrix addition with 16-bit elements
- 256-bit data path
- Parallel element-wise arithmetic
- 384-byte main memory
- Memory-mapped ALU registers
- 16-bit address decoding
- Active-low read, write, and reset controls
- Vivado and GTKWave waveform analysis

## Project Structure

```text
matrixadd/
├── src/
│   ├── MainMem.sv
│   ├── MatrixAlu.sv
│   ├── Matrix_TB.sv
│   └── top.sv
├── images/
│   ├── gtkoutput.png
│   └── vivadooutput.png
├── .gitignore
└── README.md
```

## System Architecture

```mermaid
flowchart TD
    TB["Testbench / Execution Controller"]
    MEM["Main Memory - 12 × 256-bit"]
    ALU["Matrix ALU - 16 × 16-bit Additions"]

    TB -->|"Address and Control"| MEM
    TB -->|"Address and Control"| ALU
    MEM -->|"256-bit Data"| TB
    ALU -->|"256-bit Result"| TB
    TB -->|"256-bit Data"| MEM
    TB -->|"256-bit Data"| ALU
```

| Module | Description |
|--------|-------------|
| `MainMemory` | Stores input matrices and results |
| `MatrixAlu` | Performs parallel element-wise addition |
| `TestMatrix` | Controls execution and data transfers |
| `top` | Integrates all modules |

## Memory and Register Map

| Address | Function |
|---------|----------|
| `0x0000` | Input Matrix A |
| `0x0001` | Input Matrix B |
| `0x0002` | Result Matrix |
| `0x3000` | ALU Source Register S0 |
| `0x3001` | ALU Source Register S1 |
| `0x3002` | ALU Result Register |
| `0x3003` | ALU Status Register |

Writing command `3` to the status register triggers
matrix addition.

## Matrix Addition

The ALU adds sixteen corresponding 16-bit elements
within the same clocked operation.

```systemverilog
for (int i = 0; i < ELEMENT_COUNT; i++) begin
    Result[i * ELEMENT_WIDTH +: ELEMENT_WIDTH] <=
        S0[i * ELEMENT_WIDTH +: ELEMENT_WIDTH] +
        S1[i * ELEMENT_WIDTH +: ELEMENT_WIDTH];
end
```

### Input Matrices

```text
Matrix A             Matrix B

 1   2   3   4       32  31  30  29
 5   6   7   8       28  27  26  25
 9  10  11  12       24  23  22  21
13  14  15  16       20  19  18  17
```

### Result Matrix

```text
33  33  33  33
33  33  33  33
33  33  33  33
33  33  33  33
```

Expected 256-bit hexadecimal output:

```systemverilog
256'h0021_0021_0021_0021_0021_0021_0021_0021_0021_0021_0021_0021_0021_0021_0021_0021
```

The result is written to main memory address `0x0002`.

## Simulation Results

### Vivado Output

![Vivado Simulation](images/vivadooutput.png)

### GTKWave Output

![GTKWave Simulation](images/gtkoutput.png)

The waveforms show the input matrix transfers, ALU
execution, and the expected result containing repeated
`0x0021` values. The result is then transferred back
to main memory at address `0x0002`.

## Build and Run

### Install Dependencies

For Ubuntu or Debian-based Linux distributions:

```bash
sudo apt update
sudo apt install -y iverilog gtkwave
```

### Compile

Run the following commands from the project root:

```bash
mkdir -p build

iverilog -g2012 -Wall \
    -s top \
    -o build/matrix_simulation \
    src/*.sv
```

### Run Simulation

```bash
vvp build/matrix_simulation
```

### View Waveforms

```bash
gtkwave dump.vcd
```

The simulation generates `dump.vcd`, which contains
the data, address, clock, reset, and control signals.

### Clean Build Files

```bash
rm -rf build/
rm -f dump.vcd
```

## Limitations

- Fixed 4×4 matrix dimensions and 16-bit elements.
- Arithmetic overflow wraps around at 16 bits.
- Verification is limited to the provided test case.
- FPGA synthesis and physical implementation have not
  been evaluated.

## Acknowledgments

Originally developed as part of EE 4321 at Texas State
University. Course-provided architecture and testbench
templates are credited to Professor Mark W. Welker.

## Author

**Samrakshan Rijal**

Electrical and Computer Engineering | Texas State University

[GitHub](https://github.com/therijalsam)