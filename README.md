# Dual 2x1 Mux with Four Output Registers

Verilog design with **two 2-to-1 multiplexers** and **four output registers** (two registers connected to each mux).

## Block diagram

```
  in0_a ----\                     +-----------+
             >-- mux0 (sel0) ---->| out0_reg0 |
  in0_b ----/                     +-----------+
                                  +-----------+
                              +-->| out0_reg1 |
                              |   +-----------+

  in1_a ----\                     +-----------+
             >-- mux1 (sel1) ---->| out1_reg0 |
  in1_b ----/                     +-----------+
                                  +-----------+
                              +-->| out1_reg1 |
                                  +-----------+
```

Each mux output fans out to two clocked registers. Per-register write enables (`en*_reg*`) choose which register(s) capture the mux result.

## Files

| File | Description |
|------|-------------|
| `mux2x1.v` | Parameterized 2-to-1 mux |
| `dual_mux_four_reg.v` | Top: 2 muxes + 4 output registers |
| `tb_dual_mux_four_reg.v` | Self-checking testbench |

## Ports (top)

| Port | Dir | Description |
|------|-----|-------------|
| `clk` | in | Clock |
| `rst_n` | in | Active-low synchronous reset |
| `in0_a`, `in0_b`, `sel0` | in | Mux 0 data / select |
| `in1_a`, `in1_b`, `sel1` | in | Mux 1 data / select |
| `en0_reg0`, `en0_reg1` | in | Write enables for mux-0 registers |
| `en1_reg0`, `en1_reg1` | in | Write enables for mux-1 registers |
| `out0_reg0`, `out0_reg1` | out | Registered outputs from mux 0 |
| `out1_reg0`, `out1_reg1` | out | Registered outputs from mux 1 |

Data width defaults to 8 bits (`parameter WIDTH`).

## Simulate

```bash
iverilog -o sim mux2x1.v dual_mux_four_reg.v tb_dual_mux_four_reg.v
vvp sim
```
