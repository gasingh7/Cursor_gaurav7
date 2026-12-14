# ATS-KM86-004 — report_clocks / multi-clock fabric
create_clock -name clk -period 10.000 [get_ports clk]
create_generated_clock -name clk_div2 -source [get_ports clk] -divide_by 2 [get_pins u_div|clk_div2]
create_generated_clock -name clk_div4 -source [get_ports clk] -divide_by 4 [get_pins u_div|clk_div4]
derive_clock_uncertainty
set_false_path -from [get_ports rst_n]
set_clock_groups -asynchronous -group {clk} -group {clk_div2 clk_div4}
