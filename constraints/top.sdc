################################################################################
# SDC constraints for top / top_RTL
#
# Design: 2x mux2x1 -> 4 flops (async active-high reset)
# Ports:  clk, rst, in_a, in_b, sel0, in_c, in_d, sel1
#         out_0, out_1, out_2, out_3
#
# Tune CLK_PERIOD / INPUT_DELAY to match board/SoC timing.
################################################################################

# -----------------------------------------------------------------------------
# Clock
# -----------------------------------------------------------------------------
# Example: 100 MHz -> 10 ns period. Change as needed.
set CLK_PERIOD   10.0
set CLK_NAME     clk
set CLK_PORT     [get_ports clk]

create_clock -name $CLK_NAME -period $CLK_PERIOD $CLK_PORT

# Optional clock uncertainty (setup/hold margin). Adjust for your flow.
set_clock_uncertainty -setup 0.20 [get_clocks $CLK_NAME]
set_clock_uncertainty -hold  0.05 [get_clocks $CLK_NAME]

# Optional transition / capacitance at clock port (tool-dependent units).
# set_clock_transition 0.10 [get_clocks $CLK_NAME]
# set_input_transition  0.10 $CLK_PORT

# -----------------------------------------------------------------------------
# Asynchronous reset
# -----------------------------------------------------------------------------
# rst is active-high asynchronous. Do not treat it as a timed synchronous input.
set_false_path -from [get_ports rst]

# Optional: declare async reset recovery/removal against the clock domain
# (supported in many STA tools; comment out if unsupported).
# set_false_path -from [get_ports rst] -to [all_registers]
# set_disable_timing -from rst ...

# -----------------------------------------------------------------------------
# Synchronous data / select inputs
# -----------------------------------------------------------------------------
# External launch clock assumed same as clk (virtual clock alternate below).
# Input delay = board / upstream flop CQ + board routing.
# Rule of thumb used here: ~40% of period for max (setup), ~0 for min (hold).
set INPUT_DELAY_MAX [expr {$CLK_PERIOD * 0.40}]
set INPUT_DELAY_MIN 0.0

set DATA_INPUTS [get_ports {in_a in_b sel0 in_c in_d sel1}]

set_input_delay -clock $CLK_NAME -max $INPUT_DELAY_MAX $DATA_INPUTS
set_input_delay -clock $CLK_NAME -min $INPUT_DELAY_MIN $DATA_INPUTS

# Optional: model drive / transition on inputs
# set_driving_cell -lib_cell <BUF_CELL> $DATA_INPUTS
# set_input_transition 0.10 $DATA_INPUTS

# -----------------------------------------------------------------------------
# Alternative: virtual clock if inputs are launched by an off-chip clock
# -----------------------------------------------------------------------------
# create_clock -name vclk -period $CLK_PERIOD
# set_input_delay -clock vclk -max $INPUT_DELAY_MAX $DATA_INPUTS
# set_input_delay -clock vclk -min $INPUT_DELAY_MIN $DATA_INPUTS
# set_clock_groups -asynchronous -group [get_clocks $CLK_NAME] -group [get_clocks vclk]
#   # Prefer set_clock_groups only if vclk is truly async; otherwise keep
#   # related clocks and constrain with set_input_delay alone.

# -----------------------------------------------------------------------------
# Outputs (not requested, but typical companion constraints)
# -----------------------------------------------------------------------------
# set OUTPUT_DELAY_MAX [expr {$CLK_PERIOD * 0.40}]
# set OUTPUT_DELAY_MIN 0.0
# set DATA_OUTPUTS [get_ports {out_0 out_1 out_2 out_3}]
# set_output_delay -clock $CLK_NAME -max $OUTPUT_DELAY_MAX $DATA_OUTPUTS
# set_output_delay -clock $CLK_NAME -min $OUTPUT_DELAY_MIN $DATA_OUTPUTS
# set_load 0.05 $DATA_OUTPUTS
