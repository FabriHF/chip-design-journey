# Reglas de simulacion comunes. Cada semana define TOP y hace: include ../scripts/sim.mk
.RECIPEPREFIX = >
BUILD    ?= build
RTL_SRCS ?= $(wildcard rtl/*.sv rtl/*.v)
TB_SRCS  ?= $(wildcard tb/*.sv tb/*.v)

all: sim

$(BUILD)/$(TOP).vvp: $(RTL_SRCS) $(TB_SRCS)
> @mkdir -p $(BUILD)
> iverilog -g2012 -Wall -s $(TOP) -o $@ $^

sim: $(BUILD)/$(TOP).vvp
> cd $(BUILD) && vvp -n $(TOP).vvp

waves: sim
> gtkwave $(BUILD)/$(TOP).vcd &

lint:
> verilator --lint-only -Wall $(RTL_SRCS)
> verible-verilog-lint $(RTL_SRCS) $(TB_SRCS)

format:
> verible-verilog-format --inplace $(RTL_SRCS) $(TB_SRCS)

clean:
> rm -rf $(BUILD)

.PHONY: all sim waves lint format clean
