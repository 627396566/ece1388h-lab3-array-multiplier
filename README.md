# Registered 4 × 4 unsigned array multiplier

**English** · [简体中文](README.zh-CN.md) · [MIT License](LICENSE)

ECE1388H · Lab 3

This circuit accepts two unsigned four-bit operands on each rising clock edge. It returns their eight-bit product on the next rising edge. A structural array of gates and adders performs the multiplication.

**The RTL test passes all 256 operand pairs.** It also checks one-cycle latency and asynchronous reset. The design is independent of any physical cell library.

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

For example, the multiplier can accept a second pair while it returns the first product.

| Rising edge | Operands sampled | Output after the edge |
| --- | --- | --- |
| 1 after reset | 13 × 11 | 0 |
| 2 | 15 × 15 | 143 |
| 3 | 0 × 0 | 225 |

The [testbench](tests/tb_multiplier.sv) uses arithmetic multiplication as an independent reference. It checks each output after the registers settle. It also asserts reset between rising edges while the output is nonzero.

This test verifies arithmetic and cycle behavior. It does not measure clock speed, area or power.
