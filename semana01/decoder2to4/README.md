# decoder2to4

Decoder 2 a 4 con enable: diseño RTL, verificación en simulación y validación en FPGA (Basys 3).

```
decoder2to4/
├── rtl/decoder2to4.v        diseño (DUT)
├── tb/tb_decoder2to4.v      testbench autoverificable
├── fpga/top_decoder.v       wrapper para la placa
├── fpga/basys3_decoder.xdc  constraints (pines)
└── Makefile                 make sim / waves / lint
```

# Parte 1: RTL y simulación


## Interfaz

| Puerto | Dirección | Ancho | Descripción |
|--------|-----------|-------|-------------|
| `en`   | input     | 1     | Enable. Con `en = 0` todas las salidas quedan en 0. |
| `a`    | input     | 2     | Selección: qué salida se activa. |
| `y`    | output    | 4     | Salida one-hot: un solo bit en 1 cuando `en = 1`. |

## Comportamiento

| en | a  | y      |
|----|----|--------|
| 0  | xx | `0000` |
| 1  | 00 | `0001` |
| 1  | 01 | `0010` |
| 1  | 10 | `0100` |
| 1  | 11 | `1000` |

Implementación (`rtl/decoder2to4.v`): un `always @(*)` con valor por defecto `y = 4'b0000` (evita latches) y un `case (a)` dentro de `if (en)`.

## Plan de verificación

| Qué se verifica | Cómo |
|-----------------|------|
| Las 8 combinaciones de entrada (2³) | Barrido exhaustivo: `for i = 0..7`, `{en, a} = i` |
| Salida correcta en cada caso | Modelo de referencia independiente: `esperado = en ? (4'b0001 << a) : 4'b0000` |
| Sin `x`/`z` en la salida | Comparación con `!==` (4 estados) |
| Veredicto automático | Contador de errores → imprime `PASS` o `FAIL: N errores` |

El modelo usa un desplazamiento (`<<`) en vez de un `case`, así que no copia la estructura del DUT. Si el DUT tuviera un error de lógica, el modelo no lo repetiría.

## Cómo correrlo

```bash
cd semana01/decoder2to4
make sim      # compila con iverilog y ejecuta con vvp
make waves    # abre las formas de onda en GTKWave
make lint     # Verilator + Verible
```

## Resultado

- Simulación: **PASS**, 8/8 combinaciones (iverilog 12).
- Cobertura: 100% del espacio de entradas por barrido exhaustivo. Todavía no hay reporte de code coverage; se agregará en Fase 2.

# Parte 2: Validación en FPGA (Basys 3)

Se usa el mismo `rtl/decoder2to4.v` que pasó la simulación, sin modificarlo. Solo se agrega un wrapper que lo conecta a los switches y LEDs.

## Hardware y herramientas

- Placa: Digilent Basys 3 (Artix-7 `xc7a35tcpg236-1`)
- Herramienta: Vivado 2026.1 (Ubuntu)
- Programación: JTAG por USB (jumper JP1 en JTAG)

## Archivos

| Archivo | Qué es |
|---------|--------|
| `fpga/top_decoder.v` | Wrapper (módulo top): instancia `decoder2to4` y conecta sus puertos a `sw` y `led`. No tiene lógica propia. |
| `fpga/basys3_decoder.xdc` | Constraints: asigna cada puerto del top a su pin físico (LVCMOS33). Se tomó de [`boards/Basys-3-Master.xdc`](../../boards/Basys-3-Master.xdc). |

El proyecto de Vivado se crea fuera del repo (`~/vivado_projects/`), porque todo lo que genera (`.xpr`, `.runs`, `.dcp`, `.bit`) se puede regenerar desde estos archivos.

## Mapeo de pines

| Señal del DUT | Puerto del top | Componente en la placa | Pin |
|---------------|----------------|------------------------|-----|
| `a[0]`        | `sw[0]`        | SW0                    | V17 |
| `a[1]`        | `sw[1]`        | SW1                    | V16 |
| `en`          | `sw[2]`        | SW2                    | W16 |
| `y[0]`        | `led[0]`       | LD0                    | U16 |
| `y[1]`        | `led[1]`       | LD1                    | E19 |
| `y[2]`        | `led[2]`       | LD2                    | U19 |
| `y[3]`        | `led[3]`       | LD3                    | V19 |

Switch arriba = 1. SW0 y LD0 son los de más a la derecha.

## Resultados de síntesis

- 11 celdas: 3 `IBUF` + 4 `LUT3` + 4 `OBUF` (una LUT3 por LED, cada una con entradas `en`, `a[1]`, `a[0]`).
- Sin errores ni critical warnings.

## Resultados de prueba en placa

| SW2 (en) | SW1 (a[1]) | SW0 (a[0]) | Esperado (LD3..LD0) | Observado | ✓ |
|:--------:|:----------:|:----------:|:-------------------:|:---------:|:-:|
| 0 | 0 | 0 | `0000` (ninguno) | `0000` | ✅ |
| 0 | 0 | 1 | `0000` (ninguno) | `0000` | ✅ |
| 0 | 1 | 0 | `0000` (ninguno) | `0000` | ✅ |
| 0 | 1 | 1 | `0000` (ninguno) | `0000` | ✅ |
| 1 | 0 | 0 | `0001` (LD0)     | `0001` | ✅ |
| 1 | 0 | 1 | `0010` (LD1)     | `0010` | ✅ |
| 1 | 1 | 0 | `0100` (LD2)     | `0100` | ✅ |
| 1 | 1 | 1 | `1000` (LD3)     | `1000` | ✅ |

**Resultado: 8/8 PASS.** El hardware coincide con la simulación.

## Problema encontrado durante la prueba

- **Síntoma:** después de programar, ningún LED respondía y la Tcl Console mostraba `ERROR: [Labtoolstcl 44-513] HW Target shutdown`.
- **Causa:** el cable micro-USB se movió, la placa perdió energía un instante y el FPGA (configuración en SRAM, volátil) se borró. El LED DONE estaba apagado.
- **Solución:** reconectar, reprogramar y confirmar DONE encendido. Después de eso, todas las pruebas pasaron.

## Cómo reproducirlo

1. Vivado → *Create Project* → RTL Project → agregar `rtl/decoder2to4.v` y `fpga/top_decoder.v` (sin "Copy sources") → agregar `fpga/basys3_decoder.xdc` → placa **Basys3**.
2. *Generate Bitstream* (corre síntesis e implementación).
3. *Open Hardware Manager* → *Open Target* → *Auto Connect* → *Program Device*.
4. Probar las 8 combinaciones de la tabla.

## Evidencia

<!-- Foto o GIF en fpga/img/ (menos de 5 MB). El video se arrastra aquí editando este archivo en la web de GitHub. -->
