set_clock_latency -source -early -max  0.2 [get_clocks {MAIN_CLOCK}]
set_clock_latency -source -late -max  0.2 [get_clocks {MAIN_CLOCK}]
set_clock_latency -source -early -max -rise  0.0963815 [get_ports {clk}] -clock MAIN_CLOCK 
set_clock_latency -source -early -max -fall  0.120781 [get_ports {clk}] -clock MAIN_CLOCK 
set_clock_latency -source -late -max -rise  0.0963815 [get_ports {clk}] -clock MAIN_CLOCK 
set_clock_latency -source -late -max -fall  0.120781 [get_ports {clk}] -clock MAIN_CLOCK 
