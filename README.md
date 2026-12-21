# Dual 2x1 Mux with Four Output Registers

Verilog design with **exactly 2 combinational muxes** and **exactly 4 output registers** (two per mux). Inputs are **not** registered.

## Naming

| Define | Module name |
|--------|-------------|
| `+define+SYNTHESIS` | `top` |
| (simulation / no define) | `top_RTL` |

## Block diagram

```
  in0_a ----\                     +-----------+
             >-- mux0 (sel0) ---->| out0_reg0 |   <-- reg
  in0_b ----/                     +-----------+
                                  +-----------+
                              +-->| out0_reg1 |   <-- reg
                              |   +-----------+

  in1_a ----\                     +-----------+
             >-- mux1 (sel1) ---->| out1_reg0 |   <-- reg
  in1_b ----/                     +-----------+
                                  +-----------+
                              +-->| out1_reg1 |   <-- reg
                                  +-----------+

  Combinational logic : 2  (mux0, mux1)
  Registers           : 4  (out0_reg0, out0_reg1, out1_reg0, out1_reg1)
```

- Active-high **asynchronous** reset (`reset`)
- Per-register write enables (`en*_reg*`)
- Default `WIDTH = 1`

## Files

| File | Description |
|------|-------------|
| `mux2x1.v` | Parameterized 2-to-1 mux (combo) |
| `top.v` | Top: `top` / `top_RTL` |
| `tb_top.v` | Self-checking testbench (`top_RTL`) |

## Simulate

```bash
iverilog -o sim mux2x1.v top.v tb_top.v
vvp sim
```
