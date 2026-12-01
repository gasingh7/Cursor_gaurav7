# MLAB Memories (Verilog + Quartus QSF)

Synchronous memories with Quartus settings that force placement into a **specific MLAB**.

## Files

| File | Description |
|------|-------------|
| `memory_1x4.v` | 1×4 (`addr[1:0]`, `ramstyle = "MLAB"`) |
| `memory_1x4.qsf` | QSF for 1×4 |
| `tb_memory_1x4.v` | Testbench for 1×4 |
| `memory_1x16.v` | 1×16 (`addr[3:0]`, `ramstyle = "MLAB"`) |
| `memory_1x16.qsf` | QSF for 1×16 |
| `tb_memory_1x16.v` | Testbench for 1×16 |
| `memory_2x8.v` | 2×8 (`DATA_WIDTH=2`, `ADDR_WIDTH=3`, `test` / `test_RTL`) |
| `memory_2x8.qsf` | QSF for 2×8 |
| `tb_memory_2x8.v` | Testbench for 2×8 |
| `memory_4x4.v` | 4×4 (`DATA_WIDTH=4`, `ADDR_WIDTH=2`, `test` / `test_RTL`) |
| `memory_4x4.qsf` | QSF for 4×4 |
| `tb_memory_4x4.v` | Testbench for 4×4 |

## 4×4 (`memory_4x4.v`)

Same template: continuous sync write, sync read with `re`, `(* ramstyle = "MLAB" *)`.

| Parameter | Value | Meaning |
|-----------|-------|---------|
| `DATA_WIDTH` | 4 | 4-bit word |
| `ADDR_WIDTH` | 2 | 4 addresses (`DEPTH = 4`) |

| Port | Width | Description |
|------|-------|-------------|
| `clk` | 1 | Clock |
| `re` | 1 | Read enable |
| `din` | 4 | Data in |
| `Addr` | 2 | Address `00`–`11` |
| `dout` | 4 | Data out |

### Copy-paste QSF (4×4 → specific MLAB)

```tcl
set_instance_assignment -name VIRTUAL_PIN ON -to clk
set_instance_assignment -name VIRTUAL_PIN ON -to re
set_instance_assignment -name VIRTUAL_PIN ON -to din[0]
set_instance_assignment -name VIRTUAL_PIN ON -to din[1]
set_instance_assignment -name VIRTUAL_PIN ON -to din[2]
set_instance_assignment -name VIRTUAL_PIN ON -to din[3]
set_instance_assignment -name VIRTUAL_PIN ON -to Addr[0]
set_instance_assignment -name VIRTUAL_PIN ON -to Addr[1]
set_instance_assignment -name VIRTUAL_PIN ON -to dout[0]
set_instance_assignment -name VIRTUAL_PIN ON -to dout[1]
set_instance_assignment -name VIRTUAL_PIN ON -to dout[2]
set_instance_assignment -name VIRTUAL_PIN ON -to dout[3]

set_instance_assignment -name RAMSTYLE MLAB -to "ram*"
set_location_assignment MLAB_X1_Y1 -to "ram*"
```

For synthesis top name `test`, also set: `set_global_assignment -name VERILOG_MACRO "SYNTHESIS=1"`.
