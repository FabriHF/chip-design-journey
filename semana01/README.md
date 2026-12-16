# Semana 1: lógica combinacional

Cada módulo tiene su carpeta con todo lo suyo: `rtl/`, `tb/`, `fpga/` (si se probó en placa), `Makefile` y `README.md`.

| Módulo | Qué es | Simulación | FPGA |
|--------|--------|------------|------|
| [`mux2`](mux2/) | Mux 2→1 (hello world) | PASS | — |
| [`mux4`](mux4/) | Mux 4→1 parametrizable | PASS | pendiente |
| [`decoder2to4`](decoder2to4/README.md) | Decoder 2→4 con enable | PASS (8/8) | ✅ 8/8 |
| [`alu`](alu/) | ALU 4 bits: ADD, SUB, AND, OR + cout, zero | PASS (1024/1024) | pendiente |

## Cómo simular un módulo

```bash
cd semana01/<modulo>
make sim     # compila y corre el testbench
make waves   # abre GTKWave
make lint    # Verilator + Verible
make clean   # borra build/
```

Las reglas comunes están en [`../scripts/sim.mk`](../scripts/sim.mk); cada `Makefile` solo define `TOP`.
