# decoder2to4

2-to-4 decoder with enable: RTL design, simulation-based verification, and FPGA validation (Basys 3).

```
decoder2to4/
├── rtl/decoder2to4.v        design (DUT)
├── tb/tb_decoder2to4.v      self-checking testbench
├── fpga/top_decoder.v       board wrapper
├── fpga/basys3_decoder.xdc  constraints (pins)
└── Makefile                 make sim / waves / lint
```

# Part 1: RTL and simulation

## Interface

| Port | Direction | Width | Description |
|------|-----------|-------|-------------|
| `en` | input     | 1     | Enable. When `en = 0`, all outputs are 0. |
| `a`  | input     | 2     | Select: which output is driven high. |
| `y`  | output    | 4     | One-hot output: exactly one bit is 1 when `en = 1`. |

## Behavior

| en | a  | y      |
|----|----|--------|
| 0  | xx | `0000` |
| 1  | 00 | `0001` |
| 1  | 01 | `0010` |
| 1  | 10 | `0100` |
| 1  | 11 | `1000` |

Implementation (`rtl/decoder2to4.v`): an `always @(*)` block with a default assignment `y = 4'b0000` (prevents latches) and a `case (a)` inside `if (en)`.

## Verification plan

| What is verified | How |
|------------------|-----|
| All 8 input combinations (2³) | Exhaustive sweep: `for i = 0..7`, `{en, a} = i` |
| Correct output for every case | Independent reference model: `expected = en ? (4'b0001 << a) : 4'b0000` |
| No `x`/`z` on the output | 4-state comparison with `!==` |
| Automatic verdict | Error counter → prints `PASS` or `FAIL: N errores` |

The reference model uses a shift (`<<`) instead of a `case`, so it does not mirror the DUT's structure. A logic bug in the DUT would not be replicated by the model.

## How to run

```bash
cd semana01/decoder2to4
make sim      # compile with iverilog and run with vvp
make waves    # open waveforms in GTKWave
make lint     # Verilator + Verible
```

## Results

- Simulation: **PASS**, 8/8 combinations (Icarus Verilog 12).
- Coverage: 100% of the input space via exhaustive sweep. No code coverage report yet (planned for Phase 2).

# Part 2: FPGA validation (Basys 3)

The same `rtl/decoder2to4.v` that passed simulation is used unchanged. Only a wrapper is added to connect it to the board's switches and LEDs.

## Hardware and tools

- Board: Digilent Basys 3 (Artix-7 `xc7a35tcpg236-1`)
- Tool: Vivado 2026.1 (Ubuntu)
- Programming: JTAG over USB (jumper JP1 set to JTAG)

## Files

| File | Description |
|------|-------------|
| `fpga/top_decoder.v` | Top-level wrapper: instantiates `decoder2to4` and connects its ports to `sw` and `led`. No logic of its own. |
| `fpga/basys3_decoder.xdc` | Constraints: maps each top-level port to its physical pin (LVCMOS33). Taken from [`boards/Basys-3-Master.xdc`](../../boards/Basys-3-Master.xdc). |

The Vivado project is created outside the repo (`~/vivado_projects/`), since everything it generates (`.xpr`, `.runs`, `.dcp`, `.bit`) can be rebuilt from these files.

## Pin mapping

| DUT signal | Top port | Board component | Pin |
|------------|----------|-----------------|-----|
| `a[0]`     | `sw[0]`  | SW0             | V17 |
| `a[1]`     | `sw[1]`  | SW1             | V16 |
| `en`       | `sw[2]`  | SW2             | W16 |
| `y[0]`     | `led[0]` | LD0             | U16 |
| `y[1]`     | `led[1]` | LD1             | E19 |
| `y[2]`     | `led[2]` | LD2             | U19 |
| `y[3]`     | `led[3]` | LD3             | V19 |

Switch up = 1. SW0 and LD0 are the rightmost ones.

## Synthesis results

- 11 cells: 3 `IBUF` + 4 `LUT3` + 4 `OBUF` (one LUT3 per LED, each with inputs `en`, `a[1]`, `a[0]`).
- No errors or critical warnings.

## On-board test results

| SW2 (en) | SW1 (a[1]) | SW0 (a[0]) | Expected (LD3..LD0) | Observed | ✓ |
|:--------:|:----------:|:----------:|:-------------------:|:--------:|:-:|
| 0 | 0 | 0 | `0000` (none) | `0000` | ✅ |
| 0 | 0 | 1 | `0000` (none) | `0000` | ✅ |
| 0 | 1 | 0 | `0000` (none) | `0000` | ✅ |
| 0 | 1 | 1 | `0000` (none) | `0000` | ✅ |
| 1 | 0 | 0 | `0001` (LD0)  | `0001` | ✅ |
| 1 | 0 | 1 | `0010` (LD1)  | `0010` | ✅ |
| 1 | 1 | 0 | `0100` (LD2)  | `0100` | ✅ |
| 1 | 1 | 1 | `1000` (LD3)  | `1000` | ✅ |

**Result: 8/8 PASS.** Hardware matches simulation.

## Issue found during testing

- **Symptom:** after programming, no LED responded and the Tcl Console showed `ERROR: [Labtoolstcl 44-513] HW Target shutdown`.
- **Root cause:** the micro-USB cable moved, the board briefly lost power, and the FPGA (volatile SRAM configuration) was cleared. The DONE LED was off.
- **Fix:** reconnect, reprogram, and confirm DONE is on. After that, all tests passed.

## How to reproduce

1. Vivado → *Create Project* → RTL Project → add `rtl/decoder2to4.v` and `fpga/top_decoder.v` (uncheck "Copy sources") → add `fpga/basys3_decoder.xdc` → board **Basys3**.
2. *Generate Bitstream* (runs synthesis and implementation).
3. *Open Hardware Manager* → *Open Target* → *Auto Connect* → *Program Device*.
4. Test the 8 combinations in the table above.

## Evidence

<!-- Photo or GIF in fpga/img/ (under 5 MB). For a video, edit this file on the GitHub website and drag it here. -->
