# chip-design-journey

**Hands-on path to Design Verification / Pre- & Post-Silicon Validation.**
RTL, self-checking testbenches, and FPGA validation: from basic combinational logic up to UVM, formal, and SoC-level projects.

> **About me:** I am Fabrizio Hernandez Flores, B.S. Robotics and Digital Systems Engineering (Tec de Monterrey, 2025).
> Looking for a junior DV / validation role.
> www.linkedin.com/in/fabrizioirs · fabrihf2003@gmail.com

---

## Highlights

| | Project | What it shows | Status |
|---|---------|---------------|--------|
| ⭐ | **P1: UART + FIFO with APB**, verified | SystemVerilog testbench, constrained random, functional coverage, SVA, UVM | 🔜 Weeks 13–20 |
| ⭐ | **P2: MAC accelerator for ESP32** | UVM testbench + FPGA demo + Python post-silicon tests | 🔜 Weeks 23–28 |
| ✅ | [`decoder2to4`](semana01/decoder2to4/) | RTL → exhaustive self-checking TB → validated on Basys 3 (8/8) | Done |
| ✅ | [`alu`](semana01/alu/) | 4-bit ALU, 1024-case exhaustive TB, independent reference model, mutation testing | Done |

---

## Verification approach

Every module in this repo follows the same flow:

1. **RTL** (`rtl/`): synthesizable Verilog/SystemVerilog, lint-clean (Verilator + Verible).
2. **Self-checking testbench** (`tb/`): independent reference model, `!==` 4-state compare, automatic PASS/FAIL.
3. **Regression**: `make sim` per module (CI with GitHub Actions planned).
4. **FPGA validation** (`fpga/`, when applicable): same RTL on a Digilent Basys 3, with a test table of expected vs. observed results.
5. **README**: interface, verification plan, results, and issues found.

---

## Progress

| Phase | Weeks | Topics | Status |
|-------|-------|--------|--------|
| 1. Digital design foundations | 1–6 | Combinational/sequential logic, FSMs, SV for design, testbenches, Linux/Git/Python, architecture | 🟡 In progress |
| 2. SystemVerilog verification | 7–16 | OOP, constrained random, coverage, SVA, APB/AXI-Lite, **P1** | ⚪ |
| 3. UVM + post-silicon validation | 17–28 | UVM, JTAG, lab instruments, Python tests on FPGA, **P2** | ⚪ |
| 4. Formal, SoC, CI | 29–36 | Formal basics, SoC architecture, C/DPI, CI, interview prep | ⚪ |

| Week | Topic | Modules | Sim | FPGA |
|------|-------|---------|-----|------|
| [01](semana01/) | Combinational logic | mux2, mux4, decoder2to4, alu | ✅ | decoder ✅ |
| 02 | Sequential logic + FSM | (coming) | | |

---

## Repository structure

```
chip-design-journey/
├── semanaNN/                  one folder per week
│   ├── README.md              week index
│   └── <module>/
│       ├── rtl/               design
│       ├── tb/                testbench
│       ├── fpga/              top wrapper + .xdc (if tested on board)
│       ├── Makefile           TOP = tb_<module>
│       └── README.md          verification plan + results
├── scripts/sim.mk             shared make rules (sim, waves, lint, format, clean)
├── boards/                    board files (Basys-3-Master.xdc)
├── notes/                     study notes
└── udemy/                     course exercises
```

---

## Tools

| Area | Tools |
|------|-------|
| Simulation | Icarus Verilog, Verilator, Vivado xsim (SV/UVM from Phase 2) |
| Waveforms | GTKWave |
| Lint / format | Verilator `--lint-only`, Verible |
| Python verification | cocotb, pytest |
| FPGA | Vivado 2026.1, Digilent Basys 3 (Artix-7) |
| Workflow | Linux (Ubuntu), Git/GitHub, Make, VS Code |

---

## How to run

```bash
git clone git@github.com:FabriHF/chip-design-journey.git
cd chip-design-journey/semana01/decoder2to4
make sim     # compile + run the self-checking testbench → PASS/FAIL
make waves   # open waveforms in GTKWave
make lint    # Verilator + Verible
```

Requirements: `iverilog`, `gtkwave`, `verilator`, `verible`, and Python deps in `requirements.txt`.
