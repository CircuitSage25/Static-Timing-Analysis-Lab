# Units follow the pinned library (ns and fF). The clock is ideal.
create_clock -name core -period $period [get_ports clk]
set_clock_uncertainty -setup 0.040 [get_clocks core]
set_clock_uncertainty -hold 0.010 [get_clocks core]
set_input_transition 0.05 [all_inputs]
set data_in [get_ports {sample* reset valid}]
set_input_delay -clock core -max 0.20 $data_in
set_input_delay -clock core -min 0.06 $data_in
set_output_delay -clock core -max 0.20 [all_outputs]
set_output_delay -clock core -min -0.02 [all_outputs]
set_load 5.0 [all_outputs]
