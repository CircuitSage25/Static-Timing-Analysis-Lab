# Static timing analysis of a registered accumulator

[![Verification](https://github.com/CircuitSage25/Static-Timing-Analysis-Lab/actions/workflows/verify.yml/badge.svg)](https://github.com/CircuitSage25/Static-Timing-Analysis-Lab/actions/workflows/verify.yml) · [Engineering portfolio](https://github.com/CircuitSage25/ECE-Engineering-Portfolio) · [RTL-Synthesis-Laboratory](https://github.com/CircuitSage25/RTL-Synthesis-Laboratory)

The [16-bit accumulator](rtl/accumulator.v) meets the 2.00 ns clock in this pre-layout model. Tightening the period to 0.15 ns creates a predictable setup violation and leaves hold slack unchanged.

## Architecture

```mermaid
flowchart LR
    A[Sample] --> B[Adder]
    B --> C[Enable and synchronous clear]
    C --> D[16 flip-flops]
    D --> B
    D --> E[Total]
    F[SDC and Liberty] --> G[OpenSTA]
    H[Yosys mapped netlist] --> G
```

On a rising edge, reset clears the total, valid adds the sample modulo 65,536 and an idle cycle holds state. The [SDC](constraints/accumulator.sdc) defines an ideal clock, 40 ps setup uncertainty, 10 ps hold uncertainty, min/max I/O delays, input slew and output load. [OpenSTA](scripts/analyze.tcl) reports the worst register-to-register path separately from the worst path including I/O.

### Measured slack in ns

| Clock period | Register setup | Register hold | Global setup | Global hold |
|---:|---:|---:|---:|---:|
| [2.00 ns](results/nominal.rpt) | +1.0303 | +0.1150 | +0.9054 | +0.0580 |
| [0.15 ns](results/stress.rpt) | −0.8197 | +0.1150 | −0.9446 | +0.0580 |

The [report checker](scripts/slack.py) requires positive or zero nominal slacks, a failing stress setup check and a 1.85 ns change in register setup slack within 1 ps. The worst hold slack stays positive in both reports.

## Reproduce the run

From a clean checkout on Ubuntu 24.04 with Python 3 and GNU Make, use an account with access to a running Docker daemon.

```bash
sudo apt-get update
sudo apt-get install -y make iverilog yosys curl git docker.io gtkwave xvfb xauth xdotool imagemagick python3-pil fonts-dejavu-core
docker build -f tools/Dockerfile -t timing-sta .
mkdir -p build/bin
install -m 755 tools/sta build/bin/sta
export PATH="$PWD/build/bin:$PATH"
make verify
make evidence
```

The [container recipe](tools/Dockerfile) provides OpenSTA 2.0.17. Yosys 0.33 maps the RTL to the pinned Nangate45 typical library. The mapped netlist is in `build/mapped.v`. The [workflow](.github/workflows/verify.yml) saves the VCD and generated reports as artifacts. Compare [the test log](results/summary.txt) with the output in `build/report/`. Open the [saved signal list](waves/view.gtkw) with `gtkwave -r waves/view.rc build/trace.vcd waves/view.gtkw`.

## Simulation Results (Required)

After a reset the first two valid samples are FFFF and 0001. They must wrap the accumulator to zero. The invalid sample that follows must leave it there.

![Annotated waveform from the checked simulation](results/simulation.png)

## Simulation Results (Observed)

The two totals agree after the first active edge. At 46 ns the accumulator and reference read 9F10. The simulation passed 2,048 cycles, including 884 wraps and 293 holds. The waveform shows logical behavior at a 10 ns testbench clock. The timing conclusions come from OpenSTA.

![Native GTKWave capture with the saved marker](results/gtkwave.png)

## Scope and next steps

The model uses a single educational library corner, with no extracted interconnect or propagated clock tree. Next, repeat the analysis with extracted parasitics and compare endpoint rankings.

## Interview question

**Why did shortening the period leave hold unchanged?** For a same-edge hold check the launch and capture event are the same edge. Setup uses the following capture edge and loses exactly the period reduction.

[MIT license](LICENSE) · [Testbench](tb/bench.sv) · [Build targets](Makefile)
