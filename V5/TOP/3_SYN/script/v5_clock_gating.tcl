#==============================================================================
# [V5] Clock gating for data RAM (scdatamem) only
#   - Sourced from syn_mcu_core_top.tcl
#     after  : elaborate, dont_use_45nm.tcl  (module objects exist, dont_use applied)
#     before : syn_generic                   (gating is inserted in syn_generic)
#   - SDC and dont_use_45nm.tcl are NOT modified. Only this file is added.
#==============================================================================

# (a) Allow ICG cells
#     dont_use_45nm.tcl blocks "*/TLA*", which also blocks the ICG cells
#     (TLATNTSCA*). Re-enable only the ICG cells; plain latches stay blocked.
#     Check the cell name in the library first:
#       grep -n "clock_gating_integrated_cell" slow_vdd1v0_basicCells.lib
set_dont_use [get_lib_cells */TLATNTSCA*] false

# (b) Turn on automatic clock gating insertion
set_db lp_insert_clock_gating true
set_db lp_clock_gating_min_flops 3      ;# default value, written explicitly (32 FF per word)

# (c) Limit gating to the data RAM (one change per version)
#     Without this, UART/SPI/FIFO enable flops are gated too.
set_db [get_db modules -if {.name != scdatamem}] .lp_clock_gating_exclude true
