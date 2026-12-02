# run one testbench:          make sim TB=alu_tb
# run it and open the waves:  make wave TB=alu_tb
# run every testbench:        make test
# check it builds for the iCEBreaker (iCE40UP5K):  make synth
# the testbench file in tb/ must have the same name as the module inside it.

TB ?= addi_tb

# the package has to be compiled before any file that uses it,
# so list it first and leave it out of the wildcard (or it would be compiled twice)
PKG = rtl/riscv_pkg.sv
SRC = $(PKG) $(filter-out $(PKG),$(wildcard rtl/*.sv))
TBS = $(basename $(notdir $(wildcard tb/*_tb.sv)))

sim:
	iverilog -g2012 -s $(TB) -o sim.out $(SRC) tb/$(TB).sv
	vvp sim.out

wave: sim
	surfer $(TB).vcd

# runs every testbench in tb/ and stops at the first one that doesn't print ALL PASSED
test:
	@for t in $(TBS); do \
		printf "%-12s " $$t; \
		iverilog -g2012 -s $$t -o sim.out $(SRC) tb/$$t.sv 2>/dev/null && vvp -n sim.out > $$t.log 2>&1; \
		if grep -q "ALL PASSED" $$t.log 2>/dev/null; then echo "passed"; \
		else echo "FAILED (run: make sim TB=$$t)"; exit 1; fi; \
	done

# synthesizes the datapath for the iCE40. it only proves the design builds;
# there's no top module or pin file for the board yet.
synth:
	yosys -q -p "read_verilog -sv $(SRC); synth_ice40 -top datapath -json datapath.json"
	@echo "synthesis ok"

clean:
	rm -f sim.out *.vcd *.log *.json

.PHONY: sim wave test synth clean
