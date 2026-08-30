# Pipelined 4x4 Systolic Array Matrix Multiplier (Verilog)

A modular, synthesizable **4x4 Output-Stationary Systolic Array** designed in Verilog HDL. Built to accelerate matrix multiplication ($C = A \times B$) for fixed-point workloads, this design uses input wavefront skewing, dynamic serialization, and non-blocking pipeline registers to process streaming 8-bit inputs into 16-bit accumulated output elements.

---

## Features & Key Specs

* **Architecture:** Output-Stationary Systolic Array ($4 \times 4$ grid of 16 Processing Elements).
* **Data Width:** 8-bit unsigned integer inputs ($A, B$), 16-bit accumulated output matrix ($C$).
* **Synchronization:** Fully synchronous pipelined datapath driven by pipeline registers (`posedge clk`) rather than behavioral delays.
* **Input Skewing:** Custom multi-cycle delay chains (`delay_1`, `delay_2`, `delay_3`) to manage spatial-temporal wavefront data alignment.
* **Streaming Interface:** 32-to-8 bit deserializing shift registers (`shiftreg`) for row and column streaming inputs.
* **Zero Overhead Control:** Uses mathematical zero-padding for wavefront delays, eliminating the need for complex internal control logic inside individual PEs.

---

## System Architecture

```text
                      Col 0          Col 1          Col 2          Col 3
                    (No Delay)     (delay_1)      (delay_2)      (delay_3)
                        │              │              │              │
                        ▼              ▼              ▼              ▼
Row 0 (No Delay) ──► [PE_00] ──────► [PE_01] ──────► [PE_02] ──────► [PE_03]
                        │              │              │              │
                        ▼              ▼              ▼              ▼
Row 1 (delay_1)  ──► [PE_10] ──────► [PE_11] ──────► [PE_12] ──────► [PE_13]
                        │              │              │              │
                        ▼              ▼              ▼              ▼
Row 2 (delay_2)  ──► [PE_20] ──────► [PE_21] ──────► [PE_22] ──────► [PE_23]
                        │              │              │              │
                        ▼              ▼              ▼              ▼
Row 3 (delay_3)  ──► [PE_30] ──────► [PE_31] ──────► [PE_32] ──────► [PE_33]
```

---

## Module Breakdown

| Module | Description |
|---|---|
| `pe` (Processing Element) | Multiplies 8-bit horizontal and vertical inputs, accumulates the product into a 16-bit register, and passes inputs to neighboring PEs on the next clock edge. |
| `shiftreg` | Converts a packed 32-bit vector (4 elements) into an 8-bit continuous data stream triggered by a load control signal. |
| `delay_1`, `delay_2`, `delay_3` | Pipeline register chains introducing 1, 2, or 3 clock cycle delays to stagger matrix inputs across rows and columns into a diagonal wavefront. |
| `top_module` | Connects 8 serializers, 6 delay chains, and 16 PEs into a unified 256-bit matrix output interface (`final_matrix`). |

---

## Simulation & Verification

The design was verified using a self-checking testbench in AMD Xilinx Vivado (XSim) against a golden software reference model.

### Simulation Output

```text
==================================================
             SYSTOLIC ARRAY TESTBENCH             
==================================================

CALCULATED RESULT MATRIX:
[    4,     6,     6,    30]
[   12,    14,    22,    70]
[    2,     2,     4,    10]
[    4,     0,     4,     8]

--------------------------------------------------
>>> TEST PASSED: Matrix Multiplication Correct! <<<
--------------------------------------------------
```

---

## Getting Started

### Prerequisites

* Simulator: AMD Xilinx Vivado / ModelSim / GTKWave + Icarus Verilog

### Running Simulation (Vivado)

1. Clone this repository:
   ```bash
   git clone https://github.com/your-username/systolic-array-4x4.git
   ```
2. Open Vivado and create an RTL project.
3. Add design sources (`pe.v`, `shiftreg.v`, `delay_1.v`, `delay_2.v`, `delay_3.v`, `top_module.v`).
4. Add the simulation source (`tb.v`).
5. Run Behavioral Simulation.
