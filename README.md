# Multi-cycle MIPS Processor in Verilog

This project is a simulation of a simplified MIPS processor with advanced architectural features, implemented in Verilog. It is designed for educational and research purposes, demonstrating how modern CPU concepts can be applied to a MIPS-like architecture.

## Features

1. **Pipelined Multi-cycle Processor with Hazard Handling**: The processor implements a pipelined multi-cycle architecture, efficiently handling all types of hazards (data, control, and structural) to ensure correct and high-performance execution of instructions.
2. **32-bit Architecture with Aligned Memory Access**: The processor operates on 32-bit data and instructions. All memory accesses (load/store) must be word-aligned (addresses divisible by 4).
3. **Von-Neumann Architecture**: The processor uses a unified memory for both instructions and data, meaning program code and data share the same address space and memory hardware. This allows instructions and data to be accessed using the same bus and simplifies the design, but requires careful management to avoid conflicts between instruction fetches and data accesses.

## File Structure

### Directory Overview

- `src/`      : Contains all Verilog modules for the processor.
- `data/`     : Contains example code files and output results from simulation.
- `tools/`    : Contains the assembler (`assembler.py`) for converting assembly code to hex format.

### Root Files
- `testbench.v`   : Main testbench for simulation.
- `config.cf`     : Configuration file for simulation or processor setup.

## How to Use

### Prerequisites
- [Icarus Verilog](https://bleyer.org/icarus/) (iverilog, vvp)
- Python 3 (for assembler)

### 1. Write an Assembly Program
Supported instructions:
- R-type: `add`, `sub`, `and`, `or`, `xor`, `nor`, `slt`, `sltu`
- I-type: `addi`, `addiu`, `andi`, `ori`, `xori`, `lui`, `slti`, `sltiu`, `lw`, `sw`, `beq`, `bne`

Register names follow MIPS conventions, but all are general-purpose. You may use `$r1`/`$1` to `$r31`/`$31`, and `$zero` refers to `$r0` (always zero, read-only).
Comments start with `#`. Labels are supported for branches.
See `data/isort32.dsm` for an insertion sort example. End your program with an infinite loop (as in the example) so the testbench can detect completion.

#### Example
```assembly
main:   addi $t0, $zero, 10   # t0 = 10
        addi $t1, $zero, 20   # t1 = 20
        add  $t2, $t0, $t1    # t2 = t0 + t1
        beq  $t2, $zero, end  # if t2 == 0 goto end
        sub  $t2, $t2, $t0    # t2 = t2 - t0
end:    sw   $t2, 0x80($zero)    # store t2 at address 0x80
```

### 2. Assemble Your Program
Use the Python assembler in the `tools` directory:
1. Write your assembly code in a text file (e.g., `program.dsm`).
2. Convert it to hex format:
   ```sh
   python3 tools/assembler.py data/program.dsm data/program.hex
   ```

### 3. Configure the Simulation
Edit the first section of `config.cf` to set:
- Memory size
- Program file path
- Output file path and memory region to report

After execution (detected by the infinite loop), the output (a region of memory) is saved to the specified file. Use this output to verify program correctness.

### 4. Compile and Run
After modifying the config file, compile and run the project:
```sh
iverilog -o exe -c config.cf
vvp exe
```

## License
This project is for educational and research use. Feel free to modify and extend it for your own experiments.
