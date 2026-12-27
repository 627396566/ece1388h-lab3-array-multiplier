# Registered 4 × 4 unsigned array multiplier

**English** · [简体中文](README.zh-CN.md) · [MIT License](LICENSE)

ECE1388H · Lab 3

This circuit accepts two unsigned four-bit operands on each rising clock edge. It returns their eight-bit product on the next rising edge. A structural array of gates and adders performs the multiplication.

**The RTL test passes all 256 operand pairs.** It also checks one-cycle latency and asynchronous reset. The design is independent of any physical cell library.

![Bit-level array with 16 partial products, three carry-save rows and a final ripple-carry row](docs/array.svg)

In the [array diagram](docs/array.svg), `pij` means `X[i] AND Y[j]`. Each column represents a bit weight. A sum moves down in the same column. An orange carry moves one column left, where the weight doubles.

## Run the test

Use Icarus Verilog with SystemVerilog support. Run these commands from the repository root.

```sh
iverilog -g2012 -Wall -s tb_multiplier -o multiplier.vvp rtl/multiplier_comb.v rtl/multiplier.sv tests/tb_multiplier.sv
vvp multiplier.vvp
```

Expected result

```text
PASS: 256 input pairs, one-cycle latency, asynchronous reset
```

## How the array works

1. The [registers](rtl/multiplier.sv) capture `i_X[3:0]` and `i_Y[3:0]` at the rising edge of `clk`.
2. The [array](rtl/multiplier_comb.v) uses 16 AND operations to form four rows of partial products. Carry-save stages combine bits of equal weight. The lower product bits become available one row at a time.
3. A ripple-carry adder resolves the remaining bits. The full array uses four half adders and eight full adders.
4. The output register captures `o_P[7:0]` at the next rising edge. Taking `rst_n` low clears all registers immediately.

For example, `P[0]` comes directly from `p00`. The first half adder combines `p01` and `p10`. Its sum gives `P[1]`. Its carry joins `p20` and the sum above it in the next row. The product bits emerge from right to left.

## Latency and throughput

The input registers hold two four-bit operands. The output register holds eight bits, for **16 register bits** in total. The carry-save rows are combinational. After the first cycle, the circuit can return **one product per cycle**.

![RTL example showing 13 times 11 at edge 1, output 143 at edge 2 and output 225 at edge 3](docs/registered-output.svg)

In this RTL example, edge 1 captures 13 and 11. Edge 2 returns 143 while it captures 15 and 15. Edge 3 returns 225. The diagram shows clock cycles only.

The [testbench](tests/tb_multiplier.sv) uses arithmetic multiplication as an independent reference. It checks each output after the registers settle. It also asserts reset between rising edges while the output is nonzero.

This test verifies arithmetic and cycle behavior. It does not measure clock speed, area or power.
