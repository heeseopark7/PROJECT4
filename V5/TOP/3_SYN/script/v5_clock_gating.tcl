#==============================================================================
# [V5] Clock gating for data RAM (scdatamem) only
#   - Sourced from syn_mcu_core_top.tcl
#     after  : elaborate, dont_use_45nm.tcl  (design/module objects exist, dont_use applied)
#     before : syn_generic                   (gating is inserted in syn_generic)
#   - lp_insert_clock_gating is set in syn_mcu_core_top.tcl BEFORE read_hdl/elaborate,
#     because Genus ignores it after elaboration (POPT-104).
#   - SDC and dont_use_45nm.tcl are NOT modified.
#==============================================================================

# (a) Allow ICG cells
#     dont_use_45nm.tcl blocks "*/TLA*", which also blocks the ICG cells.
#     Library (slow_vdd1v0_basicCells.lib) has two ICG types:
#       TLATNCAX*   : latch_posedge            (E, CK)          <- used
#       TLATNTSCAX* : latch_posedge_precontrol (E, SE, CK)      <- not used (no scan)
#     Re-enable only TLATNCA*; TLATNTSCA* and plain latches stay blocked.
set_dont_use [get_lib_cells */TLATNCA*] false

# (b) Match the control point to TLATNCA* (latch_posedge, no test pin)
#     Default lp_clock_gating_control_point is "precontrol", which asks for
#     TLATNTSCA*-type cells. No scan in this design, so use "none".
set_db [get_db designs] .lp_clock_gating_control_point none

# (c) Limit gating to the data RAM (one change per version)
#     Without this, UART/SPI/FIFO enable flops are gated too.
#     mcu_core_top (design) has no flops; mcu_top is a module and is excluded here.
set_db [get_db modules -if {.name != scdatamem}] .lp_clock_gating_exclude true

# Note: lp_clock_gating_min_flops is a design/module attribute (not root) in
#       Genus 22.17; left at its default (TUI-182 when set on root).
