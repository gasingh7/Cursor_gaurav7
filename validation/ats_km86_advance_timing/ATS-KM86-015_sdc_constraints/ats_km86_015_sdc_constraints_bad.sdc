# ATS-KM86-015 — BAD SDC (must produce clear error, not IE)
# Intentionally references a non-existent clock/port.
create_clock -name clk_missing -period 5.000 [get_ports clk_does_not_exist]
set_false_path -from [get_clocks no_such_clock]
