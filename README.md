# KM MLAB Wide LUT-RAM Validation

Behavioral Verilog models and a full testbench for **KM MLAB wide LUT-RAM mode**.

## Feature

| Mode | Depth | Width | Bits / ALE | Notes |
|------|------:|------:|-----------:|-------|
| Classic | 32 | 2 | 64 | Existing ALE LUT-RAM |
| Wide | 16 | 4 | 64 | New ALE-level mode — doubles width |

Wide mode trades depth for width at the ALE. For wide/shallow LUT-RAM this cuts MLABs needed by ~10–20% across a QoR design set (e.g. 4-bit width needs **2** classic ALEs vs **1** wide ALE).

## Layout

```
rtl/
  lutram_32x2.v          # single ALE classic 32x2
  lutram_16x4.v          # single ALE wide 16x4
  lutram_32x2_bank.v     # N classic ALEs
  lutram_16x4_bank.v     # N wide ALEs
  lutram_wide_wrapper.v  # MODE select wrapper
tb/
  tb_km_mlab_wide_lutram.v   # all test cases
sim/
  run_sim.sh
COPY_PASTE_ALL.v        # single-file copy-paste bundle
```

## Test cases

| ID | Condition |
|----|-----------|
| TC01 | Basic 32x2 write / async read |
| TC02 | Basic 16x4 write / async read |
| TC03 | Full address sweep 32x2 (0..31) |
| TC04 | Full address sweep 16x4 (0..15) |
| TC05 | Address boundaries (min/max) |
| TC06 | Write-enable gated (we=0 hold) |
| TC07 | Read-during-write same address |
| TC08 | Simultaneous R/W different addresses |
| TC09 | Walking-1 / walking-0 patterns |
| TC10 | Alternating / checkerboard patterns |
| TC11 | Back-to-back write burst then reads |
| TC12 | Width equivalence: 2×32x2 vs 1×16x4 |
| TC13 | Multi-ALE wide packing (16×16) |
| TC14 | Overwrite / last-write-wins |
| TC15 | Seeded random stress |
| TC16 | Multi-instance isolation |
| TC17 | Depth difference (32 vs 16) |
| TC18 | All-zero / all-one extremes |

## Run

```bash
chmod +x sim/run_sim.sh
./sim/run_sim.sh
```

Requires [Icarus Verilog](http://iverilog.icarus.com/) (`iverilog`, `vvp`).

## Copy-paste

Use `COPY_PASTE_ALL.v` if you want one self-contained file with RTL + testbench.
