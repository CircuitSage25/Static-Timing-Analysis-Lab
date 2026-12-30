.DEFAULT_GOAL := verify
SHELL := /bin/bash
.SHELLFLAGS := -euo pipefail -c
.PHONY: verify clean
clean:
	rm -rf build
LIB := build/cells.lib
$(LIB):
	mkdir -p build
	curl -fsSL --retry 3 https://raw.githubusercontent.com/The-OpenROAD-Project/OpenROAD-flow-scripts/e6d1da77a540ea5a06ab35155dd2dccda34c57bf/flow/platforms/nangate45/lib/NangateOpenCellLibrary_typical.lib -o $@.tmp
	test "$$(git hash-object $@.tmp)" = 90e4afb274cfc6514c587c434c77903d554117d1
	mv $@.tmp $@

verify: $(LIB)
	iverilog -g2012 -s tb -o build/test rtl/accumulator.v tb/bench.sv
	vvp build/test | tee build/summary.txt
	yosys -ql build/synthesis.rpt -p 'read_verilog rtl/accumulator.v; synth -top accumulator -noabc; dfflibmap -liberty $(LIB); abc -liberty $(LIB); clean; stat -liberty $(LIB); write_verilog -noattr -noexpr -nodec build/mapped.v'
	PERIOD=2.00 sta -no_init -exit scripts/analyze.tcl 2>&1 | tee build/nominal.rpt
	PERIOD=0.15 sta -no_init -exit scripts/analyze.tcl 2>&1 | tee build/stress.rpt
	python3 scripts/slack.py | tee -a build/summary.txt

.PHONY: evidence
evidence:
	mkdir -p build/report
	cp build/summary.txt build/report/
	/usr/bin/python3 scripts/reference.py
	timeout -k 5 35 xvfb-run -a -s '-screen 0 1600x850x24' bash scripts/capture.sh
	cp build/{nominal,stress}.rpt build/report/
