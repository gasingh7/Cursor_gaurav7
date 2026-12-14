# ATS-KM86-014 — RTL / Technology Map Viewer
create_clock -name clk -period 10.000 [get_ports clk]
derive_clock_uncertainty
set_false_path -from [get_ports rst_n]
