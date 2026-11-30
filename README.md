# 1×N Memory (Verilog + Quartus QSF)

Synchronous **1-bit** memories with Quartus settings that force placement into a **specific MLAB**.

## Files

| File | Description |
|------|-------------|
| `memory_1x4.v` | 1×4 memory (`addr[1:0]`, `ramstyle = "MLAB"`) |
| `memory_1x4.qsf` | QSF for 1×4: `VIRTUAL_PIN` + `MLAB_X1_Y1` |
| `tb_memory_1x4.v` | Testbench for 1×4 |
| `memory_1x16.v` | 1×16 memory (`addr[3:0]`, `ramstyle = "MLAB"`) |
| `memory_1x16.qsf` | QSF for 1×16: `VIRTUAL_PIN` + `MLAB_X1_Y1` |
| `tb_memory_1x16.v` | Testbench for 1×16 |

## Ports (1×16)

| Port | Width | Direction | Description |
|------|-------|-----------|-------------|
| `clk` | 1 | in | Clock |
| `we` | 1 | in | Write enable |
| `addr` | 4 | in | Address `0000`–`1111` |
| `din` | 1 | in | Data in |
| `dout` | 1 | out | Data out (sync read; required for MLAB) |

## Copy-paste QSF (1×16 → specific MLAB)

```tcl
set_instance_assignment -name VIRTUAL_PIN ON -to clk
set_instance_assignment -name VIRTUAL_PIN ON -to we
set_instance_assignment -name VIRTUAL_PIN ON -to addr[0]
set_instance_assignment -name VIRTUAL_PIN ON -to addr[1]
set_instance_assignment -name VIRTUAL_PIN ON -to addr[2]
set_instance_assignment -name VIRTUAL_PIN ON -to addr[3]
set_instance_assignment -name VIRTUAL_PIN ON -to din
set_instance_assignment -name VIRTUAL_PIN ON -to dout

set_instance_assignment -name RAMSTYLE MLAB -to "mem*"
set_location_assignment MLAB_X1_Y1 -to "mem*"
```

Change `MLAB_X1_Y1` to a valid MLAB on your device. Virtual pin must be `set_instance_assignment -name VIRTUAL_PIN ON -to <port>` (not `set_global_assignment -name virtual_pin *`).
