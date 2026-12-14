# ATS-KM86-016 — periphery out of scope for QS-31595 (fabric-only)
# Fabric clock only. Do NOT treat missing I/O timing as a failure for this LZ.
create_clock -name clk -period 10.000 [get_ports clk]
derive_clock_uncertainty
set_false_path -from [get_ports rst_n]
# Explicitly ignore I/O timing for this negative/documentation case
set_false_path -from [get_ports io_in]
set_false_path -to   [get_ports io_out]
