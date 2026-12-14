# ATS-KM86-015 — GOOD SDC (constraints must appear in timing reports)
create_clock -name clk_a -period 10.000 [get_ports clk_a]
create_clock -name clk_b -period 12.000 [get_ports clk_b]
derive_clock_uncertainty

set_false_path -from [get_ports rst_n]
set_clock_groups -asynchronous -group {clk_a} -group {clk_b}

# Multicycle on clk_a pipeline
set_multicycle_path -setup 2 -from [get_clocks clk_a] -to [get_clocks clk_a]
set_multicycle_path -hold  1 -from [get_clocks clk_a] -to [get_clocks clk_a]
