# ####################################################################

#  Created by Genus(TM) Synthesis Solution 22.17-s071_1 on Thu Dec 03 01:36:05 KST 2026

# ####################################################################

set sdc_version 2.0

set_units -capacitance 1000fF
set_units -time 1000ps

# Set the current design
current_design mcu_core_top

create_clock -name "MAIN_CLOCK" -period 10.0 -waveform {0.0 5.0} [get_ports clk]
set_clock_transition 0.1 [get_clocks MAIN_CLOCK]
set_load -pin_load 0.003 [get_ports UARTTXD]
set_load -pin_load 0.003 [get_ports UARTINTR]
set_load -pin_load 0.003 [get_ports SPISCLK]
set_load -pin_load 0.003 [get_ports SPIMOSI]
set_load -pin_load 0.003 [get_ports SPICSN]
set_load -pin_load 0.003 [get_ports SPIINTR]
set_load -pin_load 0.003 [get_ports SLVMISO]
set_load -pin_load 0.003 [get_ports SLVINTR]
group_path -name cg_enable_group_MAIN_CLOCK -through [list \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST0/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST0/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST1/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST1/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST2/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST2/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST3/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST3/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST4/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST4/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST5/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST5/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST6/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST6/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST7/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST7/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST8/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST8/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST9/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST9/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST10/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST10/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST11/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST11/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST12/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST12/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST13/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST13/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST14/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST14/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST15/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST15/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST16/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST16/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST17/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST17/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST18/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST18/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST19/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST19/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST20/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST20/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST21/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST21/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST22/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST22/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST23/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST23/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST24/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST24/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST25/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST25/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST26/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST26/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST27/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST27/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST28/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST28/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST29/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST29/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST30/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST30/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST31/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST31/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST0/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST0/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST1/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST1/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST2/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST2/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST3/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST3/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST4/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST4/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST5/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST5/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST6/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST6/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST7/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST7/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST8/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST8/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST9/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST9/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST10/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST10/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST11/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST11/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST12/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST12/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST13/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST13/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST14/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST14/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST15/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST15/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST16/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST16/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST17/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST17/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST18/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST18/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST19/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST19/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST20/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST20/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST21/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST21/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST22/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST22/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST23/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST23/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST24/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST24/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST25/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST25/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST26/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST26/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST27/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST27/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST28/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST28/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST29/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST29/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST30/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST30/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST31/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST31/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST0/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST0/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST1/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST1/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST2/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST2/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST3/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST3/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST4/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST4/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST5/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST5/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST6/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST6/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST7/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST7/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST8/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST8/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST9/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST9/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST10/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST10/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST11/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST11/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST12/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST12/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST13/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST13/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST14/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST14/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST15/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST15/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST16/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST16/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST17/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST17/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST18/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST18/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST19/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST19/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST20/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST20/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST21/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST21/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST22/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST22/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST23/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST23/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST24/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST24/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST25/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST25/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST26/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST26/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST27/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST27/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST28/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST28/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST29/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST29/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST30/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST30/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST31/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST31/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST0/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST0/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST1/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST1/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST2/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST2/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST3/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST3/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST4/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST4/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST5/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST5/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST6/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST6/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST7/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST7/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST8/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST8/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST9/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST9/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST10/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST10/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST11/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST11/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST12/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST12/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST13/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST13/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST14/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST14/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST15/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST15/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST16/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST16/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST17/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST17/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST18/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST18/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST19/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST19/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST20/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST20/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST21/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST21/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST22/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST22/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST23/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST23/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST24/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST24/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST25/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST25/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST26/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST26/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST27/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST27/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST28/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST28/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST29/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST29/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST30/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST30/RC_CGIC_INST/E]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST31/enable]  \
  [get_pins u_mcu_top/uut3/RC_CG_HIER_INST31/RC_CGIC_INST/E] ]
set_clock_gating_check -setup 0.0 
set_input_delay -clock [get_clocks MAIN_CLOCK] -add_delay -max 0.1 [get_ports UARTRXD]
set_input_delay -clock [get_clocks MAIN_CLOCK] -add_delay -max 0.1 [get_ports SPIMISO]
set_input_delay -clock [get_clocks MAIN_CLOCK] -add_delay -max 0.1 [get_ports SLVSCLK]
set_input_delay -clock [get_clocks MAIN_CLOCK] -add_delay -max 0.1 [get_ports SLVMOSI]
set_input_delay -clock [get_clocks MAIN_CLOCK] -add_delay -max 0.1 [get_ports SLVCSN]
set_input_delay -clock [get_clocks MAIN_CLOCK] -add_delay -max 0.1 [get_ports clrn]
set_input_delay -clock [get_clocks MAIN_CLOCK] -add_delay -min 0.01 [get_ports UARTRXD]
set_input_delay -clock [get_clocks MAIN_CLOCK] -add_delay -min 0.01 [get_ports SPIMISO]
set_input_delay -clock [get_clocks MAIN_CLOCK] -add_delay -min 0.01 [get_ports SLVSCLK]
set_input_delay -clock [get_clocks MAIN_CLOCK] -add_delay -min 0.01 [get_ports SLVMOSI]
set_input_delay -clock [get_clocks MAIN_CLOCK] -add_delay -min 0.01 [get_ports SLVCSN]
set_input_delay -clock [get_clocks MAIN_CLOCK] -add_delay -min 0.01 [get_ports clrn]
set_output_delay -clock [get_clocks MAIN_CLOCK] -add_delay -max 0.1 [get_ports UARTTXD]
set_output_delay -clock [get_clocks MAIN_CLOCK] -add_delay -max 0.1 [get_ports UARTINTR]
set_output_delay -clock [get_clocks MAIN_CLOCK] -add_delay -max 0.1 [get_ports SPISCLK]
set_output_delay -clock [get_clocks MAIN_CLOCK] -add_delay -max 0.1 [get_ports SPIMOSI]
set_output_delay -clock [get_clocks MAIN_CLOCK] -add_delay -max 0.1 [get_ports SPICSN]
set_output_delay -clock [get_clocks MAIN_CLOCK] -add_delay -max 0.1 [get_ports SPIINTR]
set_output_delay -clock [get_clocks MAIN_CLOCK] -add_delay -max 0.1 [get_ports SLVMISO]
set_output_delay -clock [get_clocks MAIN_CLOCK] -add_delay -max 0.1 [get_ports SLVINTR]
set_output_delay -clock [get_clocks MAIN_CLOCK] -add_delay -min -0.01 [get_ports UARTTXD]
set_output_delay -clock [get_clocks MAIN_CLOCK] -add_delay -min -0.01 [get_ports UARTINTR]
set_output_delay -clock [get_clocks MAIN_CLOCK] -add_delay -min -0.01 [get_ports SPISCLK]
set_output_delay -clock [get_clocks MAIN_CLOCK] -add_delay -min -0.01 [get_ports SPIMOSI]
set_output_delay -clock [get_clocks MAIN_CLOCK] -add_delay -min -0.01 [get_ports SPICSN]
set_output_delay -clock [get_clocks MAIN_CLOCK] -add_delay -min -0.01 [get_ports SPIINTR]
set_output_delay -clock [get_clocks MAIN_CLOCK] -add_delay -min -0.01 [get_ports SLVMISO]
set_output_delay -clock [get_clocks MAIN_CLOCK] -add_delay -min -0.01 [get_ports SLVINTR]
set_operating_conditions -max_library slow_vdd1v0 -min PVT_1P1V_0C -max PVT_0P9V_125C
set_input_transition 0.1 [get_ports UARTRXD]
set_input_transition 0.1 [get_ports SPIMISO]
set_input_transition 0.1 [get_ports SLVSCLK]
set_input_transition 0.1 [get_ports SLVMOSI]
set_input_transition 0.1 [get_ports SLVCSN]
set_input_transition 0.1 [get_ports clrn]
set_ideal_network [get_ports clk]
set_ideal_network [get_ports clrn]
set_dont_use true [get_lib_cells slow_vdd1v0/ANTENNA]
set_dont_use true [get_lib_cells slow_vdd1v0/DFFSHQX1]
set_dont_use true [get_lib_cells slow_vdd1v0/DFFSHQX2]
set_dont_use true [get_lib_cells slow_vdd1v0/DFFSHQX4]
set_dont_use true [get_lib_cells slow_vdd1v0/DFFSHQX8]
set_dont_use true [get_lib_cells slow_vdd1v0/DFFSRHQX1]
set_dont_use true [get_lib_cells slow_vdd1v0/DFFSRHQX2]
set_dont_use true [get_lib_cells slow_vdd1v0/DFFSRHQX4]
set_dont_use true [get_lib_cells slow_vdd1v0/DFFSRHQX8]
set_dont_use true [get_lib_cells slow_vdd1v0/DFFSRX1]
set_dont_use true [get_lib_cells slow_vdd1v0/DFFSRX2]
set_dont_use true [get_lib_cells slow_vdd1v0/DFFSRX4]
set_dont_use true [get_lib_cells slow_vdd1v0/DFFSRXL]
set_dont_use true [get_lib_cells slow_vdd1v0/DFFSX1]
set_dont_use true [get_lib_cells slow_vdd1v0/DFFSX2]
set_dont_use true [get_lib_cells slow_vdd1v0/DFFSX4]
set_dont_use true [get_lib_cells slow_vdd1v0/DFFSXL]
set_dont_use true [get_lib_cells slow_vdd1v0/DLY1X1]
set_dont_use true [get_lib_cells slow_vdd1v0/DLY1X4]
set_dont_use true [get_lib_cells slow_vdd1v0/DLY2X1]
set_dont_use true [get_lib_cells slow_vdd1v0/DLY2X4]
set_dont_use true [get_lib_cells slow_vdd1v0/DLY3X1]
set_dont_use true [get_lib_cells slow_vdd1v0/DLY3X4]
set_dont_use true [get_lib_cells slow_vdd1v0/DLY4X1]
set_dont_use true [get_lib_cells slow_vdd1v0/DLY4X4]
set_dont_use true [get_lib_cells slow_vdd1v0/HOLDX1]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFHQX1]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFHQX2]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFHQX4]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFHQX8]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFNSRX1]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFNSRX2]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFNSRX4]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFNSRXL]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFQX1]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFQX2]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFQX4]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFQXL]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFRHQX1]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFRHQX2]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFRHQX4]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFRHQX8]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFRX1]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFRX2]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFRX4]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFRXL]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFSHQX1]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFSHQX2]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFSHQX4]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFSHQX8]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFSRHQX1]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFSRHQX2]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFSRHQX4]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFSRHQX8]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFSRX1]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFSRX2]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFSRX4]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFSRXL]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFSX1]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFSX2]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFSX4]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFSXL]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFTRX1]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFTRX2]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFTRX4]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFTRXL]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFX1]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFX2]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFX4]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFFXL]
set_dont_use true [get_lib_cells slow_vdd1v0/TIEHI]
set_dont_use true [get_lib_cells slow_vdd1v0/TIELO]
set_dont_use false [get_lib_cells slow_vdd1v0/TLATNCAX12]
set_dont_use false [get_lib_cells slow_vdd1v0/TLATNCAX16]
set_dont_use false [get_lib_cells slow_vdd1v0/TLATNCAX2]
set_dont_use false [get_lib_cells slow_vdd1v0/TLATNCAX20]
set_dont_use false [get_lib_cells slow_vdd1v0/TLATNCAX3]
set_dont_use false [get_lib_cells slow_vdd1v0/TLATNCAX4]
set_dont_use false [get_lib_cells slow_vdd1v0/TLATNCAX6]
set_dont_use false [get_lib_cells slow_vdd1v0/TLATNCAX8]
set_dont_use true [get_lib_cells slow_vdd1v0/TLATNSRX1]
set_dont_use true [get_lib_cells slow_vdd1v0/TLATNSRX2]
set_dont_use true [get_lib_cells slow_vdd1v0/TLATNSRX4]
set_dont_use true [get_lib_cells slow_vdd1v0/TLATNSRXL]
set_dont_use true [get_lib_cells slow_vdd1v0/TLATNTSCAX12]
set_dont_use true [get_lib_cells slow_vdd1v0/TLATNTSCAX16]
set_dont_use true [get_lib_cells slow_vdd1v0/TLATNTSCAX2]
set_dont_use true [get_lib_cells slow_vdd1v0/TLATNTSCAX20]
set_dont_use true [get_lib_cells slow_vdd1v0/TLATNTSCAX3]
set_dont_use true [get_lib_cells slow_vdd1v0/TLATNTSCAX4]
set_dont_use true [get_lib_cells slow_vdd1v0/TLATNTSCAX6]
set_dont_use true [get_lib_cells slow_vdd1v0/TLATNTSCAX8]
set_dont_use true [get_lib_cells slow_vdd1v0/TLATNX1]
set_dont_use true [get_lib_cells slow_vdd1v0/TLATNX2]
set_dont_use true [get_lib_cells slow_vdd1v0/TLATNX4]
set_dont_use true [get_lib_cells slow_vdd1v0/TLATNXL]
set_dont_use true [get_lib_cells slow_vdd1v0/TLATSRX1]
set_dont_use true [get_lib_cells slow_vdd1v0/TLATSRX2]
set_dont_use true [get_lib_cells slow_vdd1v0/TLATSRX4]
set_dont_use true [get_lib_cells slow_vdd1v0/TLATSRXL]
set_dont_use true [get_lib_cells slow_vdd1v0/TLATX1]
set_dont_use true [get_lib_cells slow_vdd1v0/TLATX2]
set_dont_use true [get_lib_cells slow_vdd1v0/TLATX4]
set_dont_use true [get_lib_cells slow_vdd1v0/TLATXL]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFF2RX1]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFF2RX2]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFF4RX1]
set_dont_use true [get_lib_cells slow_vdd1v0/SDFF4RX2]
set_clock_latency -max 0.2 [get_clocks MAIN_CLOCK]
set_clock_latency -source -max 0.2 [get_clocks MAIN_CLOCK]
set_clock_uncertainty -setup 0.1 [get_clocks MAIN_CLOCK]
