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
#     Without this, UART/SPI/FIFO/CPU enable flops are gated too.
#     Module-level exclude is inherited by the sub-hierarchy: excluding module
#     mcu_top also excluded scdatamem (1st run: 0 gated, 2103 excluded).
#     So exclude per flop instance instead (inst-level exclude is not inherited).
#     Path must be */u_mcu_top/uut3/* : rx_fifo is also named uut3 (u_mcu_top/uut5/uut3).
#     Checked in Genus shell: all flops 2103, RAM flops (*/u_mcu_top/uut3/*) 1024.
set v5_all_flops  [get_db insts -if {.is_flop}]
set v5_excl_flops [lsearch -all -inline -not -glob $v5_all_flops */u_mcu_top/uut3/*]
puts "\[V5\] flops total: [llength $v5_all_flops], excluded (non-RAM): [llength $v5_excl_flops]"
#set_db $v5_excl_flops .lp_clock_gating_exclude true

# Note: lp_clock_gating_min_flops is a design/module attribute (not root) in
#       Genus 22.17; left at its default (TUI-182 when set on root).
