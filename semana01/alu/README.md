# alu

Parameterized 4-bit ALU (ADD, SUB, AND, OR) with carry/borrow and zero flags: RTL design, exhaustive simulation-based verification, and FPGA validation (Basys 3).

```
alu/
├── rtl/alu.v               design (DUT)
├── tb/tb_alu.v             self-checking exhaustive testbench
├── fpga/top_alu.v          board wrapper
├── fpga/basys3_alu.xdc     constraints (pins)
└── Makefile                make sim / waves / lint
```

# Part 1: RTL and simulation

## Interface

| Port   | Direction | Width   | Description |
|--------|-----------|---------|-------------|
| `a`    | input     | `WIDTH` | Operand A |
| `b`    | input     | `WIDTH` | Operand B |
| `op`   | input     | 2       | Operation select (see below) |
| `y`    | output    | `WIDTH` | Result |
| `cout` | output    | 1       | ADD: carry out (result did not fit in `WIDTH` bits). SUB: borrow (`a < b`). 0 for AND/OR. |
| `zero` | output    | 1       | 1 when `y == 0` |

Parameter: `WIDTH` (default 4).

## Operations

| `op` | Operation | `y`         | `cout` |
|------|-----------|-------------|--------|
| `00` | ADD       | `a + b`     | carry  |
| `01` | SUB       | `a - b`     | borrow |
| `10` | AND       | `a & b`     | 0      |
| `11` | OR        | `a \| b`    | 0      |

Implementation (`rtl/alu.v`): one `always @(*)` with default assignments (`y = 0`, `cout = 0`) to prevent latches, a `case (op)` using `{cout, y} = a + b` / `a - b` for the arithmetic ops, and `assign zero = (y == 0)`.

## Verification plan

| What is verified | How |
|------------------|-----|
| All 1024 input combinations (2 + 4 + 4 bits) | Exhaustive sweep: `for i = 0..1023`, `{op, a, b} = i` |
| `y`, `cout`, and `zero` for every case | Independent reference model using `integer` arithmetic (does not reuse the DUT's code) |
| No `x`/`z` on outputs | 4-state comparison with `!==` |
| Automatic verdict | Error counter → `PASS` / `FAIL` |

## Mutation testing

To check that the testbench actually catches bugs, three bugs were injected into the DUT one at a time:

| Injected bug | Result | Caught by |
|--------------|--------|-----------|
| SUB computes `b - a` instead of `a - b` | FAIL (240 errors) | Testbench |
| `zero` compares against `0001` instead of `0000` | FAIL (176 errors) | Testbench |
| Default `cout = 0` removed (creates a latch) | **PASS** in simulation | Lint only (Verilator `LATCH`, Yosys `$dlatch`) |

Lesson: a passing testbench does not prove the design is bug-free. The latch was hidden by the sequential order of the stimulus, and only static checks (lint/synthesis) exposed it. That is why `make lint` is part of the flow.

## How to run

```bash
cd semana01/alu
make sim      # compile with iverilog and run with vvp
make waves    # open waveforms in GTKWave
make lint     # Verilator + Verible
```

## Results

- Simulation: **PASS**, 1024/1024 combinations (Icarus Verilog 12).
- Lint: clean (Verilator + Verible).
- Coverage: 100% of the input space via exhaustive sweep. No code coverage report yet (planned for Phase 2).

# Part 2: FPGA validation (Basys 3)

The same `rtl/alu.v` that passed simulation is used unchanged. Only a wrapper is added to connect it to the board's switches and LEDs.

## Hardware and tools

- Board: Digilent Basys 3 (Artix-7 `xc7a35tcpg236-1`)
- Tool: Vivado 2026.1 (Ubuntu)
- Programming: JTAG over USB

## Files

| File | Description |
|------|-------------|
| `fpga/top_alu.v` | Top-level wrapper: instantiates `alu #(.WIDTH(4))`, connects it to `sw` and `led`, and drives unused LEDs (`led[14:5]`) to 0. No logic of its own. |
| `fpga/basys3_alu.xdc` | Constraints: 10 switches, 16 LEDs (LVCMOS33). Taken from [`boards/Basys-3-Master.xdc`](../../boards/Basys-3-Master.xdc). |

## Pin mapping

| DUT signal | Top port    | Board        |
|------------|-------------|--------------|
| `a[3:0]`   | `sw[3:0]`   | SW3..SW0     |
| `b[3:0]`   | `sw[7:4]`   | SW7..SW4     |
| `op[1:0]`  | `sw[9:8]`   | SW9..SW8     |
| `y[3:0]`   | `led[3:0]`  | LD3..LD0     |
| `cout`     | `led[4]`    | LD4          |
| `zero`     | `led[15]`   | LD15 (leftmost) |
| unused     | `led[14:5]` | LD14..LD5 (always off) |

Switch up = 1. SW0 and LD0 are the rightmost ones.

## Synthesis results

- I/O: 10 `IBUF` + 16 `OBUF`.
- Logic: `<N>` LUTs (from *Report Utilization* after synthesis).

## On-board test results (directed tests)

Exhaustive testing by hand is impractical (1024 cases), so the board test uses directed cases focused on corner cases. Simulation already proved the logic; the board test checks the hardware and the pin mapping.

| # | Case | op | a | b | Expected y | cout | zero | Observed (y, cout, zero) | ✓ |
|---|------|----|---|---|------------|------|------|--------------------------|---|
| 1 | ADD, no overflow | `00` | 0011 (3) | 0010 (2) | 0101 (5) | 0 | 0 | 0101, 0, 0 | ✅ |
| 2 | ADD with carry out | `00` | 1101 (13) | 0110 (6) | 0011 (3) | 1 | 0 | 0011, 1, 0 | ✅ |
| 3 | ADD with carry out **and** zero | `00` | 1111 (15) | 0001 (1) | 0000 (0) | 1 | 1 | 0000, 1, 1 | ✅ |
| 4 | SUB, no borrow | `01` | 1111 (15) | 1100 (12) | 0011 (3) | 0 | 0 | 0011, 0, 0 | ✅ |
| 5 | SUB with borrow | `01` | 1100 (12) | 1111 (15) | 1101 (13) | 1 | 0 | 1101, 1, 0 | ✅ |
| 6 | SUB, a = b | `01` | 1111 (15) | 1111 (15) | 0000 (0) | 0 | 1 | 0000, 0, 1 | ✅ |
| 7 | AND | `10` | 1100 (12) | 1010 (10) | 1000 (8) | 0 | 0 | 1000, 0, 0 | ✅ |
| 8 | OR | `11` | 1100 (12) | 1010 (10) | 1110 (14) | 0 | 0 | 1110, 0, 0 | ✅ |

`a = 1100`, `b = 1010` is used for AND/OR because each bit column covers a different input pair (1-1, 1-0, 0-1, 0-0). Operands like `a = 1111` would make AND return `b` and OR return `1111`, hiding bugs.

**Result: 8/8 PASS.** Hardware matches simulation.

## How to reproduce

1. Vivado → *Create Project* → RTL Project → add `rtl/alu.v` and `fpga/top_alu.v` (uncheck "Copy sources") → add `fpga/basys3_alu.xdc` → board **Basys3** → set `top_alu` as top.
2. *Generate Bitstream*.
3. *Open Hardware Manager* → *Open Target* → *Auto Connect* → *Program Device*.
4. Run the 8 cases in the table above.

## Evidence

<!-- Photo or GIF in fpga/img/ (under 5 MB). -->
