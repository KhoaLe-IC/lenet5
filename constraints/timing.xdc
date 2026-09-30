create_clock -period 10.000 -name clk [get_ports clk]

set_load 5.000 [all_outputs]
set_property LOAD 5 [get_ports done]
set_property LOAD 5 [get_ports {prediction[0]}]
set_property LOAD 5 [get_ports {prediction[1]}]
set_property LOAD 5 [get_ports {prediction[2]}]
set_property LOAD 5 [get_ports {prediction[3]}]
