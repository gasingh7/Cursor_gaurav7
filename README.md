# Cursor_gaurav7

Simple mux + register top for synthesis/STA experiments.

## RTL

- `rtl/mux2x1.v` — 2:1 multiplexer
- `rtl/top.v` — two muxes feeding four flops with async active-high reset

Define `SYNTHESIS` to elaborate the module as `top`; otherwise the module is `top_RTL`.

## Constraints

- `constraints/top.sdc` — clock (`clk`), async reset (`rst`), and input delays for `in_a` / `in_b` / `sel0` / `in_c` / `in_d` / `sel1`

Default clock period is **10 ns (100 MHz)**. Edit `CLK_PERIOD` and the input-delay ratios in the SDC to match your target.
