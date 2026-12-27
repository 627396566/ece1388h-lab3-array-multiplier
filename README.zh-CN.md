# 带寄存器的 4 × 4 无符号阵列乘法器

[English](README.md) · **简体中文** · [MIT 许可证](LICENSE)

ECE1388H · 实验 3

电路在每个时钟上升沿接收两个 4 位无符号数，在下一个上升沿输出 8 位乘积。乘法运算由逻辑门和加法器组成的结构化阵列完成。

**RTL 仿真已通过全部 256 组输入。** 测试还检查了一个周期的延迟和异步复位。电路不依赖特定的物理单元库。

## 运行测试

使用支持 SystemVerilog 的 Icarus Verilog，在仓库根目录运行以下命令。

```sh
iverilog -g2012 -Wall -s tb_multiplier -o multiplier.vvp rtl/multiplier_comb.v rtl/multiplier.sv tests/tb_multiplier.sv
vvp multiplier.vvp
```

预期结果

```text
PASS: 256 input pairs, one-cycle latency, asynchronous reset
```

## 阵列如何工作

1. [输入寄存器](rtl/multiplier.sv)在 `clk` 上升沿采样 `i_X[3:0]` 和 `i_Y[3:0]`。
2. [乘法阵列](rtl/multiplier_comb.v)通过 16 次与运算生成四行部分积。进位保存加法器逐行合并相同权重的位，依次确定乘积的低位。
3. 末级行波进位加法器计算剩余的高位。整个阵列共使用 4 个半加器和 8 个全加器。
4. 下一个上升沿到来时，输出寄存器锁存结果并驱动 `o_P[7:0]`。拉低 `rst_n` 会立即清零所有寄存器。

例如，乘法器可以在输出第一组乘积的同时接收第二组输入。

| 时钟上升沿 | 采样的操作数 | 边沿后的输出 |
| --- | --- | --- |
| 复位后第 1 个 | 13 × 11 | 0 |
| 第 2 个 | 15 × 15 | 143 |
| 第 3 个 | 0 × 0 | 225 |

[测试平台](tests/tb_multiplier.sv)用算术乘法独立计算期望值，等寄存器输出稳定后逐项比较。它还在输出非零时，于两个上升沿之间触发复位。

测试验证乘法运算和时钟周期行为，未测量最高频率、面积或功耗。
