# 1×4 Memory (Verilog + Quartus QSF)

Synchronous **1-bit × 4-location** memory and Quartus settings that pack all four cells into **one LAB**.

## Files

| File | Description |
|------|-------------|
| `memory_1x4.v` | Verilog 1×4 memory (`ramstyle = "MLAB"`) |
| `memory_1x4.qsf` | QSF: force MLAB + place `mem*` at `MLAB_X1_Y1` |
| `tb_memory_1x4.v` | Simple testbench |

## Ports

| Port | Width | Direction | Description |
|------|-------|-----------|-------------|
| `clk` | 1 | in | Clock |
| `we` | 1 | in | Write enable |
| `addr` | 2 | in | Address `00`–`11` |
| `din` | 1 | in | Data in |
| `dout` | 1 | out | Data out (sync read; required for MLAB) |

## Copy-paste QSF (specific MLAB)

Paste into your project `.qsf` (change `MLAB_X1_Y1` to your target MLAB):

```tcl
set_instance_assignment -name VIRTUAL_PIN ON -to clk
set_instance_assignment -name VIRTUAL_PIN ON -to we
set_instance_assignment -name VIRTUAL_PIN ON -to addr[0]
set_instance_assignment -name VIRTUAL_PIN ON -to addr[1]
set_instance_assignment -name VIRTUAL_PIN ON -to din
set_instance_assignment -name VIRTUAL_PIN ON -to dout

set_instance_assignment -name RAMSTYLE MLAB -to "mem*"
set_location_assignment MLAB_X1_Y1 -to "mem*"
```

Virtual pin correction: use `set_instance_assignment -name VIRTUAL_PIN ON -to <port>` — not `set_global_assignment -name virtual_pin *`.

If fitter reports cell-level names, use:

```tcl
set_instance_assignment -name RAMSTYLE MLAB -to "mem*"
set_location_assignment MLABCELL_X1_Y1_N0 -to "mem[0]"
set_location_assignment MLABCELL_X1_Y1_N1 -to "mem[1]"
set_location_assignment MLABCELL_X1_Y1_N2 -to "mem[2]"
set_location_assignment MLABCELL_X1_Y1_N3 -to "mem[3]"
```

Also set in Verilog: `(* ramstyle = "MLAB" *)`. After compile, confirm in **Chip Planner** that `mem` sits in that MLAB.
