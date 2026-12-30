# KM MLAB Lane-Level (4×ALM) Mixed-Mode LUT-RAM

Behavioral Verilog + per-testcase folders validating **lane-level MLAB configuration**:

- An MLAB is modeled as **3 lanes × 4 ALMs** (12 ALMs) so “one / two thirds” recovery maps cleanly.
- Each lane can be **LUT-RAM** (`32×8` from 4× `32×2` ALMs) or **general LUT logic**.
- Small memories (e.g. **8-bit**) use **1 RAM lane** and recover **2/3** of the MLAB for logic.
- **16-bit** uses 2 lanes → recover **1/3**; **24-bit** uses all 3 → no recovery.
- QoR claim: recovered ALMs ≈ **0.8% logic utilization** across the design set.

## Layout

```
lane_level_mlab/
  common/                         # shared RTL
  tc01_single_lane_8bit_ram/      # design.v + tb.v
  tc02_two_lane_16bit_ram/
  ...
  tc15_lane_reconfig_modes/
  run_all.sh
```

## Test cases

| Folder | What it validates |
|--------|-------------------|
| tc01 | 8-bit / 1 lane RAM + 2/3 logic recovery |
| tc02 | 16-bit / 2 lane RAM + 1/3 logic recovery |
| tc03 | Full MLAB memory (0 recovery) |
| tc04 | Concurrent RAM + recovered logic activity |
| tc05 | Lane isolation (no cross-lane corruption) |
| tc06 | Recovered ALMs: AND/OR/XOR/NOT |
| tc07 | Small 8-bit: lane recovery vs legacy full-MLAB |
| tc08 | Partial width (4-bit) still uses 1 lane |
| tc09 | Full address sweep + boundaries |
| tc10 | WE gating with mixed logic alive |
| tc11 | ALM recovery accounting (1/2/3 lanes) |
| tc12 | Seeded random stress (mixed) |
| tc13 | RDW + simultaneous R/W |
| tc14 | Multi-MLAB instance isolation |
| tc15 | Lane mode bit patterns (001/010/100/101) |

## Quartus single-file synth bundle

To avoid `Error(16045): undefined entity "mlab_mixed"`, add **only**:

`synth/top_synth_bundle.v`

It contains `top` plus all `mlab_*` dependencies in one file.

## Run

```bash
chmod +x run_all.sh
./run_all.sh
```

Or one testcase:

```bash
iverilog -g2012 -o sim.vvp common/*.v tc01_single_lane_8bit_ram/design.v tc01_single_lane_8bit_ram/tb.v
vvp sim.vvp
```
