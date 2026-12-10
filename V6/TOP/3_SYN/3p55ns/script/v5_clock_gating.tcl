#=============================================================================
# [V5] Manual clock gating for data RAM
#   - ICG cells (TLATNCAX2 x 32) are instantiated in 1_RTL/scdatamem.v.
#   - Sourced from syn_mcu_core_top.tcl after dont_use_45nm.tcl.
#   - SDC and dont_use_45nm.tcl are NOT modified.
#
#   Automatic gating (lp_insert_clock_gating) is NOT used: it disabled the
#   constant-flop optimization of the CPU register file (GLO-12 258 -> 2),
#   see 3_SYN/10ns_base vs 10ns_cg_allexcl.
#==============================================================================

# dont_use_45nm.tcl blocks "*/TLA*", which also blocks the ICG cells.
# Library (slow_vdd1v0_basicCells.lib) ICG types:
#   TLATNCAX*   : latch_posedge            (E, CK)      <- used
#   TLATNTSCAX* : latch_posedge_precontrol (E, SE, CK)  <- not used (no scan)
# Re-enable only TLATNCA*; TLATNTSCA* and plain latches stay blocked.
set_dont_use [get_lib_cells */TLATNCA*] false
