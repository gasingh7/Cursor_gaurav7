# ATS-KM86-003 — report_timing fabric R2R paths
create_clock -name clk -period 8.000 [get_ports clk]
derive_clock_uncertainty
set_false_path -from [get_ports rst_n]
