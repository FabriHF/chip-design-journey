# Week 1: Combinational logic

Each module has its own folder with everything it needs: `rtl/`, `tb/`, `fpga/` (if tested on the board), `Makefile`, and `README.md`.

| Module | Description | Simulation | FPGA |
|--------|-------------|------------|------|
| [`mux2`](mux2/) | 2:1 mux (hello world) | PASS | — |
| [`mux4`](mux4/) | Parameterized 4:1 mux | PASS | pending |
| [`decoder2to4`](decoder2to4/README.md) | 2-to-4 decoder with enable | PASS (8/8) | ✅ 8/8 |
| [`alu`](alu/) | 4-bit ALU: ADD, SUB, AND, OR + carry-out, zero flag | PASS (1024/1024) | pending |

## How to simulate a module

```bash
cd semana01/<module>
make sim     # compile and run the testbench
make waves   # open GTKWave
make lint    # Verilator + Verible
make clean   # delete build/
```

Shared rules live in [`../scripts/sim.mk`](../scripts/sim.mk); each `Makefile` only defines `TOP`.
