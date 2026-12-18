# SPDX-License-Identifier: MIT
current_design blink
create_clock -name sys -period 83.333 [get_ports clk]
set_input_delay 2.0 -clock sys [get_ports rst]
set_output_delay 2.0 -clock sys [get_ports led]
