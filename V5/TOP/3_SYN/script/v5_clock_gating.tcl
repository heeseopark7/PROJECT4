#==============================================================================
# [V5] Clock gating for data RAM (scdatamem) only
#   - Sourced from syn_mcu_core_top.tcl
#     after  : elaborate, dont_use_45nm.tcl  (module objects exist, dont_use applied)
#     before : syn_generic                   (gating is inserted in syn_generic)
#   - SDC and dont_use_45nm.tcl are NOT modified. Only this file is added.
#==============================================================================

# (a) Allow ICG cells
#     dont_use_45nm.tcl blocks "*/TLA*", which also blocks the ICG cells.
#     Library (slow_vdd1v0_basicCells.lib) has two ICG types:
#       TLATNCAX*   : latch_posedge            (E, CK)          <- used
#       TLATNTSCAX* : latch_posedge_precontrol (E, SE, CK)      <- not used (no scan)
#     Re-enable only TLATNCA*; TLATNTSCA* and plain latches stay blocked.
set_dont_use [get_lib_cells */TLATNCA*] false

# (b) Turn on automatic clock gating insertion
set_db lp_insert_clock_gating true
set_db lp_clock_gating_min_flops 3      ;# default value, written explicitly (32 FF per word)

# (c) Limit gating to the data RAM (one change per version)
#     Without this, UART/SPI/FIFO enable flops are gated too.
set_db [get_db modules -if {.name != scdatamem}] .lp_clock_gating_exclude true
