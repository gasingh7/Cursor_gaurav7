# Dual 2x1 Mux with Four Output Registers

Verilog design with **two 2-to-1 multiplexers** and **four output registers** (two per mux), using the same `SYNTHESIS` / RTL module naming style as the reference `top` / `top_RTL` design.

## Naming

| Define | Module name |
|--------|-------------|
| `+define+SYNTHESIS` | `top` |
| (simulation / no define) | `top_RTL` |

## Block diagram

```
  in0_a ----> [reg] --\                     +-----------+
                       >-- mux0 (sel0) ---->| out0_reg0 |
  in0_b ----> [reg] --/                     +-----------+
                                            +-----------+
                                        +-->| out0_reg1 |
                                        |   +-----------+

  in1_a ----> [reg] --\                     +-----------+
                       >-- mux1 (sel1) ---->| out1_reg0 |
  in1_b ----> [reg] --/                     +-----------+
                                            +-----------+
                                        +-->| out1_reg1 |
                                            +-----------+
```

- Active-high **asynchronous** reset (`reset`)
- Inputs flopped, then muxed, then captured in the four output registers
- Per-register write enables (`en*_reg*`)

## Files

| File | Description |
|------|-------------|
| `mux2x1.v` | Parameterized 2-to-1 mux |
| `top.v` | Top: `top` / `top_RTL` with 2 muxes + input regs + 4 output regs |
| `tb_top.v` | Self-checking testbench (`top_RTL`) |

## Simulate

```bash
iverilog -o sim mux2x1.v top.v tb_top.v
vvp sim
```

## Synthesize

Pass `+define+SYNTHESIS` (or equivalent) so the module is named `top`.
