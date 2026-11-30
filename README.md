# 1×4 Memory (Verilog + Quartus QSF)

Synchronous **1-bit × 4-location** memory and Quartus settings that pack all four cells into **one LAB**.

## Files

| File | Description |
|------|-------------|
| `memory_1x4.v` | Verilog 1×4 memory (`ramstyle = "logic"`) |
| `memory_1x4.qsf` | QSF: force logic style + place all `mem[*]` in `LAB_X1_Y1` |
| `tb_memory_1x4.v` | Simple testbench |

## Ports

| Port | Width | Direction | Description |
|------|-------|-----------|-------------|
| `clk` | 1 | in | Clock |
| `we` | 1 | in | Write enable |
| `addr` | 2 | in | Address `00`–`11` |
| `din` | 1 | in | Data in |
| `dout` | 1 | out | Data out (async read) |

## Copy-paste QSF (single LAB)

Paste into your project `.qsf` (change `LAB_X1_Y1` if that LAB is invalid on your device):

```tcl
set_instance_assignment -name RAMSTYLE LOGIC -to "mem*"
set_instance_assignment -name AUTO_RAM_RECOGNITION OFF -to "mem*"
set_instance_assignment -name PRESERVE ON -to "mem[0]"
set_instance_assignment -name PRESERVE ON -to "mem[1]"
set_instance_assignment -name PRESERVE ON -to "mem[2]"
set_instance_assignment -name PRESERVE ON -to "mem[3]"

set_location_assignment LAB_X1_Y1 -to "mem[0]"
set_location_assignment LAB_X1_Y1 -to "mem[1]"
set_location_assignment LAB_X1_Y1 -to "mem[2]"
set_location_assignment LAB_X1_Y1 -to "mem[3]"
```

Note: Quartus rejects `RAM_STYLE` / `PRESERVE_REGISTER` — use `RAMSTYLE` and `PRESERVE`.

Optional LogicLock (1×1 LAB region):

```tcl
set_global_assignment -name LL_ENABLED ON -section_id "mem_one_lab"
set_global_assignment -name LL_ORIGIN "X1 Y1" -section_id "mem_one_lab"
set_global_assignment -name LL_WIDTH 1 -section_id "mem_one_lab"
set_global_assignment -name LL_HEIGHT 1 -section_id "mem_one_lab"
set_global_assignment -name LL_AUTO_SIZE OFF -section_id "mem_one_lab"
set_global_assignment -name LL_STATE LOCKED -section_id "mem_one_lab"
set_global_assignment -name LL_RESERVED ON -section_id "mem_one_lab"
set_instance_assignment -name LL_MEMBER_OF "mem_one_lab" -to "mem*"
```

After compile, check **Chip Planner / Technology Map Viewer** that `mem[0]`–`mem[3]` sit in the same LAB.
