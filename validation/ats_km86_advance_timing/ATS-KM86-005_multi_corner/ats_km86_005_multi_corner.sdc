# ATS-KM86-005 — multi-corner Advance model smoke
# Run report_timing for each available KM86 Advance operating condition.
create_clock -name clk -period 10.000 [get_ports clk]
derive_clock_uncertainty
set_false_path -from [get_ports rst_n]
