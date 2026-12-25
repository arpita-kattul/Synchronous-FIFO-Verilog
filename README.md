#  Synchronous FIFO — Verilog RTL and SystemVerilog Verification

A synchronous FIFO (First-In First-Out) memory design implemented using Verilog HDL and verified using Verilog and SystemVerilog testbenches.

This project implements an 8-bit wide, 8-entry synchronous FIFO with write and read control, full and empty status flags, and a self-checking SystemVerilog testbench with a queue-based reference model and 10 directed test cases.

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

### Simultaneous Read and Write Operations

| FIFO Condition | Read Operation | Write Operation | Occupancy |
|---|---|---|---|
| Partially filled | Accepted | Accepted | Unchanged |
| Full | Accepted | Rejected | Decreases by 1 |
| Empty | Rejected | Accepted | Increases by 1 |

The acceptance of read and write requests depends on the FIFO occupancy before the active clock edge.

## SystemVerilog Verification

The original Verilog testbench was extended into a reusable, self-checking SystemVerilog testbench to verify the functionality and corner cases of the synchronous FIFO.

### Verification Methodology

- Developed reusable tasks for reset, write, read and simultaneous read/write operations.
- Implemented a queue-based reference model to track expected FIFO data.
- Compared actual DUT output against expected data using self-checking comparisons.
- Used arrays and loops to automate multiple transactions.
- Applied stimulus at the negative clock edge and sampled read data after the DUT's positive-edge update.
- Organized individual test cases into separate automatic tasks.
- Modelled valid and invalid transactions based on reference queue occupancy.

### Testbench Components

| Component | Purpose |
|---|---|
| `reset_fifo()` | Resets the DUT and reference queue |
| `write_fifo()` | Generates write stimulus |
| `read_fifo()` | Generates read stimulus and captures output |
| `simultaneous_rw()` | Generates concurrent read and write requests |
| `expected_queue` | Maintains expected FIFO data |
| Individual test tasks | Verify specific functionality and corner cases |


### SystemVerilog Simulation Results

The self-checking SystemVerilog testbench was simulated using Verilator and Vivado XSim.

- [Verification Waveforms](syn_fifo_rw.png)

#### Overflow Verification

![Overflow](sv_waveforms/overflow.png)

#### Pointer Wraparound Verification

![Pointer Wraparound](sv_waveforms/wraparound.png)

#### Simultaneous Read and Write — Full FIFO

![Simultaneous Read and Write](sv_waveforms/simultaneous_rw_full.png)

## Project Structure

| File / Folder | Description |
|---|---|
| `syn_fifo.v` | Synchronous FIFO RTL design |
| `syn_fifo_sv_tb.sv` | Self-checking SystemVerilog testbench |
| `sv_waveforms/` | SystemVerilog verification waveforms |
| `README.md` | Project documentation |

## Verification Test Cases

| No. | Test Case | Expected Result | Status |
|---|---|---|---|
| 1 | Initial Reset | FIFO becomes empty | PASS |
| 2 | Single Write | Data accepted and empty flag deasserted | PASS |
| 3 | Single Write and Read | Correct data returned | PASS |
| 4 | FIFO Ordering | Data returned in insertion order | PASS |
| 5 | Multiple Writes and Reads | All transactions match reference data | PASS |
| 6 | Overflow | Write rejected when FIFO is full | PASS |
| 7 | Underflow | Read rejected when FIFO is empty | PASS |
| 8 | Pointer Wraparound | Correct data ordering across pointer rollover | PASS |
| 9 | Simultaneous RW — Partial | Both operations accepted, occupancy unchanged | PASS |
| 10 | Simultaneous RW — Full | Read accepted, write rejected | PASS |
| 11 | Simultaneous RW — Empty | Write accepted, read rejected | PASS |
| 12 | Reset with Stored Data | FIFO becomes empty and subsequent transactions work correctly | PASS |

## Tools & Technologies

- Verilog HDL
- SystemVerilog
- Xilinx Vivado
- Vivado XSim
- Verilator
- GitHub

## Key Concepts Demonstrated

### RTL Design

- Synchronous FIFO architecture
- Memory arrays
- Read and write pointers
- FIFO occupancy counter
- Full and empty flag generation
- Sequential and control logic
- Overflow and underflow protection
- Circular buffer operation

### SystemVerilog Verification

- Logic data types
- Static unpacked arrays
- Queues and queue manipulation methods
- Automatic tasks
- Input and output task arguments
- For, foreach and repeat loops
- Event-based synchronization
- Queue-based reference modelling
- Self-checking testbench development
- Directed corner-case verification

## Future Improvements

- Class-based verification environment
- Constrained random stimulus
- Functional coverage
- SystemVerilog Assertions (SVA)
- UVM-based verification

## Author

**Arpita Kattul**
