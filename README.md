#  Synchronous FIFO — Verilog RTL and SystemVerilog Verification

A synchronous FIFO (First-In First-Out) memory design implemented and verified using Verilog HDL.

This project implements an 8-bit wide, 8-entry synchronous FIFO with write and read control, full and empty status flags, and dedicated testbench verification.

## Overview

A FIFO is a memory structure that follows the **First-In, First-Out** principle. The first data item written into the FIFO is the first item read out.

This design uses a single clock for both read and write operations, making it a synchronous FIFO.

### FIFO Specifications

| Parameter | Value |
|---|---:|
| Data Width | 8 bits |
| FIFO Depth | 8 entries |
| Memory Size | 8 × 8 bits |
| Clock | Single synchronous clock |
| Read Operation | Controlled by `read_en` |
| Write Operation | Controlled by `write_en` |
| Full Flag | `full` |
| Empty Flag | `empty` |

The FIFO prevents invalid operations by ignoring write requests when the FIFO is full and read requests when the FIFO is empty.

## FIFO Architecture

The FIFO consists of the following main components:

- **Memory Array** — Stores up to 8 data entries, with each entry being 8 bits wide.
- **Write Pointer** — Points to the memory location where the next data will be written.
- **Read Pointer** — Points to the memory location from which the next data will be read.
- **Counter** — Keeps track of the number of entries currently stored in the FIFO.
- **Full Flag** — Indicates that the FIFO has reached its maximum capacity.
- **Empty Flag** — Indicates that the FIFO contains no valid data.

### Basic Operation

**Write:**

When `write_en = 1` and `full = 0`, the input data is stored in the memory location pointed to by the write pointer. The write pointer and stored-data count are then updated.

**Read:**

When `read_en = 1` and `empty = 0`, data is read from the memory location pointed to by the read pointer. The read pointer and stored-data count are then updated.

The FIFO uses a single clock for both operations, making the design synchronous.


## Control Signals

| Signal | Direction | Description |
|---|---|---|
| `clk` | Input | Synchronous clock |
| `reset` | Input | Resets the FIFO |
| `write_en` | Input | Enables a write operation |
| `read_en` | Input | Enables a read operation |
| `write_data` | Input | 8-bit data to be written |
| `read_data` | Output | 8-bit data read from the FIFO |
| `full` | Output | Indicates that the FIFO is full |
| `empty` | Output | Indicates that the FIFO is empty |

## FIFO Conditions

| Condition | Behavior |
|---|---|
| `reset = 1` | FIFO is reset and becomes empty |
| `write_en = 1`, `full = 0` | Data is written into the FIFO |
| `read_en = 1`, `empty = 0` | Data is read from the FIFO |
| `full = 1` | Further write requests are ignored |
| `empty = 1` | Further read requests are ignored |
| `write_en = 0` | No write operation |
| `read_en = 0` | No read operation |

## Simulation and Verification

The FIFO was simulated and verified using Vivado behavioral simulation.

The testbench verifies the following operations:

1. FIFO reset
2. Writing data into the FIFO
3. Reading data from the FIFO
4. Verifying FIFO order
5. Filling the FIFO to test the `full` condition
6. Reading data until the FIFO becomes empty
7. Verifying the `empty` condition

### Verification Result

The simulation confirms that data is read in the same order in which it was written, demonstrating correct First-In, First-Out behavior.

The `full` flag is asserted when all 8 FIFO locations are occupied, while the `empty` flag is asserted when no valid data remains in the FIFO.

## Simulation Waveform

The following waveform shows the synchronous FIFO during behavioral simulation.

The waveform demonstrates:

- FIFO reset
- Write operations
- Read operations
- Correct FIFO data ordering
- `full` flag assertion
- `empty` flag assertion

![Synchronous FIFO Waveform](synchronous_fifo_waveform.png)

## Project Structure

| File | Description |
|------|-------------|
| `syn_fifo.v` | Synchronous FIFO RTL design |
| `syn_fifo_tb.v` | Testbench for FIFO verification |
| `fifo_waveform.png` | Vivado behavioral simulation waveform |

## Verification Test Cases

| Test Case | Operation | Expected Result | Status |
|-----------|-----------|-----------------|--------|
| Reset | `reset = 1` | FIFO becomes empty | PASS |
| Write | Write data when `full = 0` | Data stored successfully | PASS |
| Read | Read data when `empty = 0` | Data returned in FIFO order | PASS |
| FIFO Order | Write `B5, D4, C3, A1` | Read `B5, D4, C3, A1` | PASS |
| Full Condition | Write 8 entries | `full = 1` | PASS |
| Empty Condition | Read all stored entries | `empty = 1` | PASS |

## Tools & Technologies

- Verilog HDL
- Xilinx Vivado
- Vivado Behavioral Simulation
- GitHub

## Key Concepts Demonstrated

- Synchronous FIFO design
- Memory arrays
- Read and write pointers
- FIFO occupancy counter
- Full and empty flag generation
- Sequential logic
- Control logic
- RTL design
- Verilog testbench development
- Functional verification

## Author

**Arpita Kattul**

