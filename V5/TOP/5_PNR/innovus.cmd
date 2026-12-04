#######################################################
#                                                     
#  Innovus Command Logging File                     
#  Created on Fri Dec  4 04:12:41 2026                
#                                                     
#######################################################

#@(#)CDS: Innovus v22.17-s086_1 (64bit) 09/24/2024 10:51 (Linux 3.10.0-693.el7.x86_64)
#@(#)CDS: NanoRoute 22.17-s086_1 NR240905-1647/22_17-UB (database version 18.20.629) {superthreading v2.20}
#@(#)CDS: AAE 22.17-s013 (64bit) 09/24/2024 (Linux 3.10.0-693.el7.x86_64)
#@(#)CDS: CTE 22.17-s017_1 () Sep 12 2024 04:53:54 ( )
#@(#)CDS: SYNTECH 22.17-s006_1 () Aug 12 2024 03:52:27 ( )
#@(#)CDS: CPE v22.17-s051
#@(#)CDS: IQuantus/TQuantus 21.2.2-s369 (64bit) Tue May 7 14:30:42 PDT 2024 (Linux 3.10.0-693.el7.x86_64)

set_global _enable_mmmc_by_default_flow      $CTE::mmmc_default
suppressMessage ENCEXT-2799
win
set enc_check_rename_command_name 1
set init_gnd_net VSS
set init_lef_file {/GPDK045/digital/gsclib045_all_v4.4/gsclib045_tech/lef/gsclib045_tech.lef /GPDK045/digital/gsclib045_all_v4.4/gsclib045/lef/gsclib045_macro.lef /GPDK045/digital/gsclib045_all_v4.4/gsclib045/lef/gsclib045_multibitsDFF.lef}
set init_verilog ../3_SYN/mapped/mcu_core_top_syn_final.v
set init_mmmc_file mcu_core_top.mmmc.view
set init_top_cell mcu_core_top
set init_pwr_net VDD
init_design
checkDesign -io -netlist -physicalLibrary -powerGround -tieHilo -timingLibrary -spef -floorplan -place -outdir checkDesign
floorPlan -site CoreSite -r 1 0.6 30 30 30 30
setPinAssignMode -pinEditInBatch true
editPin -fixOverlap 1 -unit MICRON -spreadDirection clockwise -side Left -layer 3 -spreadType center -spacing 10.0 -pin {clk clrn UARTRXD UARTTXD}
editPin -fixOverlap 1 -unit MICRON -spreadDirection clockwise -side Bottom -layer 4 -spreadType center -spacing 10.0 -pin {SPISCLK SPIMOSI SPIMISO SPICSN}
editPin -fixOverlap 1 -unit MICRON -spreadDirection clockwise -side Right -layer 3 -spreadType center -spacing 10.0 -pin {SLVSCLK SLVMOSI SLVMISO SLVCSN}
editPin -fixOverlap 1 -unit MICRON -spreadDirection clockwise -side Top -layer 4 -spreadType center -spacing 10.0 -pin {UARTINTR SPIINTR SLVINTR}
setPinAssignMode -pinEditInBatch false
report_analysis_views
timeDesign -prePlace
saveDesign -def InitDesign
fit
gui_dump_picture snap/0_floorplan.png -format PNG
globalNetConnect VDD -type pgpin -pin VDD -instanceBasename *
globalNetConnect VSS -type pgpin -pin VSS -instanceBasename *
globalNetConnect VDD -type tiehi -instanceBasename *
globalNetConnect VSS -type tielo -instanceBasename *
setTieHiLoMode -reset
setTieHiLoMode -cell {  TIELO TIEHI } -honorDontTouch false -createHierPort false
setAddRingMode -ring_target default -extend_over_row 0 -ignore_rows 0 -avoid_short 0 -skip_crossing_trunks none -stacked_via_top_layer Metal11 -stacked_via_bottom_layer Metal1 -via_using_exact_crossover_size 1 -orthogonal_only true -skip_via_on_pin {  standardcell } -skip_via_on_wire_shape {  noshape }
addRing -nets {VDD VSS} -type core_rings -follow core -layer {top Metal11 bottom Metal11 left Metal10 right Metal10} -width {top 5 bottom 5 left 5 right 5} -spacing {top 5 bottom 5 left 5 right 5} -offset {top 5 bottom 5 left 5 right 5} -center 0 -threshold 0 -jog_distance 0 -snap_wire_center_to_grid None
setSrouteMode -viaConnectToShape { noshape }
sroute -connect { corePin } -layerChangeRange { Metal1(1) Metal11(11) } -blockPinTarget { nearestTarget } -corePinTarget { firstAfterRowEnd } -allowJogging 1 -crossoverViaLayerRange { Metal1(1) Metal11(11) } -nets { VDD VSS } -allowLayerChange 1 -targetViaLayerRange { Metal1(1) Metal11(11) }
setAddStripeMode -ignore_block_check false -break_at none -route_over_rows_only false -rows_without_stripes_only false -extend_to_closest_target none -stop_at_last_wire_for_area false -partial_set_thru_domain false -ignore_nondefault_domains false -trim_antenna_back_to_shape none -spacing_type edge_to_edge -spacing_from_block 0 -stripe_min_length stripe_width -stacked_via_top_layer Metal11 -stacked_via_bottom_layer Metal1 -via_using_exact_crossover_size false -split_vias false -orthogonal_only true -allow_jog { padcore_ring  block_ring } -skip_via_on_pin {  standardcell } -skip_via_on_wire_shape {  noshape   }
addStripe -nets {VDD VSS} -layer Metal10 -direction vertical -width 5 -spacing 5 -set_to_set_distance 100 -start_from left -start_offset 10 -stop_offset 0 -switch_layer_over_obs false -max_same_layer_jog_length 2 -padcore_ring_top_layer_limit Metal11 -padcore_ring_bottom_layer_limit Metal1 -block_ring_top_layer_limit Metal11 -block_ring_bottom_layer_limit Metal1 -use_wire_group 0 -snap_wire_center_to_grid None
setAddStripeMode -ignore_block_check false -break_at none -route_over_rows_only false -rows_without_stripes_only false -extend_to_closest_target none -stop_at_last_wire_for_area false -partial_set_thru_domain false -ignore_nondefault_domains false -trim_antenna_back_to_shape none -spacing_type edge_to_edge -spacing_from_block 0 -stripe_min_length stripe_width -stacked_via_top_layer Metal11 -stacked_via_bottom_layer Metal1 -via_using_exact_crossover_size false -split_vias false -orthogonal_only true -allow_jog { padcore_ring  block_ring } -skip_via_on_pin {  standardcell } -skip_via_on_wire_shape {  noshape   }
addStripe -nets {VDD VSS} -layer Metal10 -direction vertical -width 5 -spacing 5 -set_to_set_distance 100 -start_from left -start_offset 50 -stop_offset 0 -switch_layer_over_obs false -max_same_layer_jog_length 2 -padcore_ring_top_layer_limit Metal11 -padcore_ring_bottom_layer_limit Metal1 -block_ring_top_layer_limit Metal11 -block_ring_bottom_layer_limit Metal1 -use_wire_group 0 -snap_wire_center_to_grid None
setAddStripeMode -ignore_block_check false -break_at none -route_over_rows_only false -rows_without_stripes_only false -extend_to_closest_target none -stop_at_last_wire_for_area false -partial_set_thru_domain false -ignore_nondefault_domains false -trim_antenna_back_to_shape none -spacing_type edge_to_edge -spacing_from_block 0 -stripe_min_length stripe_width -stacked_via_top_layer Metal11 -stacked_via_bottom_layer Metal1 -via_using_exact_crossover_size false -split_vias false -orthogonal_only true -allow_jog { padcore_ring  block_ring } -skip_via_on_pin {  standardcell } -skip_via_on_wire_shape {  noshape   }
addStripe -nets {VDD VSS} -layer Metal11 -direction horizontal -width 5 -spacing 5 -set_to_set_distance 100 -start_from bottom -start_offset 50 -stop_offset 0 -switch_layer_over_obs false -max_same_layer_jog_length 2 -padcore_ring_top_layer_limit Metal11 -padcore_ring_bottom_layer_limit Metal1 -block_ring_top_layer_limit Metal11 -block_ring_bottom_layer_limit Metal1 -use_wire_group 0 -snap_wire_center_to_grid None
set_verify_drc_mode -area {0 0 0 0}
get_verify_drc_mode -disable_rules -quiet
get_verify_drc_mode -quiet -area
get_verify_drc_mode -quiet -layer_range
get_verify_drc_mode -check_ndr_spacing -quiet
get_verify_drc_mode -check_only -quiet
get_verify_drc_mode -check_same_via_cell -quiet
get_verify_drc_mode -exclude_pg_net -quiet
get_verify_drc_mode -ignore_trial_route -quiet
get_verify_drc_mode -max_wrong_way_halo -quiet
get_verify_drc_mode -use_min_spacing_on_block_obs -quiet
get_verify_drc_mode -limit -quiet
set_verify_drc_mode -disable_rules {} -check_ndr_spacing auto -check_only default -check_same_via_cell true -exclude_pg_net false -ignore_trial_route false -ignore_cell_blockage false -use_min_spacing_on_block_obs auto -report mcu_core_top.drc.rpt -limit 1000
verify_drc
setLayerPreference violation -isVisible 1
violationBrowser -all -no_display_false -displayByLayer
verifyConnectivity -type all -noOpen -noAntenna -noWeakConnect -noUnConnPin -noUnroutedNet -error 1000 -warning 50
verifyConnectivity -type special -error 1000 -warning 50 -report mcu_core_top.pgconn.rpt
setLayerPreference violation -isVisible 1
violationBrowser -all -no_display_false -displayByLayer
saveDesign -def PowerPlan
fit
gui_dump_picture snap/1_powerplan.png -format PNG
violationBrowser -all -no_display_false -displayByLayer
zoomBox 2.54600 232.75800 75.14750 163.55950
setPlaceMode -place_global_cong_effort high
place_design
checkPlace mcu_core_top.checkPlace
setRouteMode -earlyGlobalMinRouteLayer 1 -earlyGlobalMaxRouteLayer 11 -earlyGlobalHonorMsvRouteConstraint false -earlyGlobalRoutePartitionPinGuide true
earlyGlobalRoute
reportCongestion -hotSpot
reportCongestion -overflow
setDrawView place
setLayerPreference densityMap -isVisible 1
setLayerPreference densityMap -isVisible 0
setLayerPreference pinDensityMap -isVisible 1
setLayerPreference pinDensityMap -isVisible 0
place_opt_design
earlyGlobalRoute
reportCongestion -hotSpot
reportCongestion -overflow
timeDesign -preCTS -outDir reports/timing/preCTS
checkDesign -place
saveDesign -def PlaceOpt
fit
gui_dump_picture snap/2_placement.png -format PNG
violationBrowser -all -no_display_false -displayByLayer
violationBrowserClose
reportCongestion -overflow
highlight 0x7f51c3dc27e0 -index 3
highlight 0x7f51c3dc2240 -index 4
highlight 0x7f51c3dc2a20 -index 6
highlight 0x7f51c3dc3560 -index 5
highlight 0x7f51c3dc39e0 -index 15
highlight 0x7f51c3dc26c0 -index 7
highlight 0x7f51c3dc2900 -index 1
dehighlight {0x7f51c3dc27e0 0x7f51c3dc2240 0x7f51c3dc2a20 0x7f51c3dc3560 0x7f51c3dc39e0 0x7f51c3dc26c0 0x7f51c3dc2900}
deselectAll
select_obj {0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28}
zoomBox 29.19000 20.36850 240.37450 209.42350
zoomBox -26.94900 -11.95100 265.34850 249.71750
fit
zoomBox 0.22050 5.63250 248.67300 228.05050
deselectAll
select_obj {0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28}
zoomBox 44.19150 34.44150 223.69900 195.13900
zoomBox 103.22800 76.81350 182.87650 148.11600
zoomBox 117.18350 91.24650 166.09750 135.03500
zoomBox 128.49600 96.93200 154.02950 119.79000
zoomBox 130.34800 97.86800 152.05250 117.29800
zoomBox 131.92300 98.66350 150.37200 115.17950
zoomBox 137.39250 101.60600 144.35150 107.83600
selectMarker 140.4000 103.5500 141.4000 105.2600 -1 12 87
deselectAll
selectWire 116.0600 104.3650 145.9400 104.4450 3 u_mcu_top/n_200
deselectAll
selectMarker 140.4000 103.5500 141.4000 105.2600 -1 12 87
deselectAll
selectWire 139.6700 104.3750 141.1300 104.4350 1 u_mcu_top/uut1/FE_OFN234_n_194
zoomBox 138.37900 102.38050 143.40700 106.88150
zoomBox 138.76400 102.68300 143.03800 106.50900
zoomBox 140.24750 103.84650 141.61800 105.07350
zoomBox 139.79100 103.53550 142.02350 105.53400
zoomBox 138.92500 103.08300 142.56100 106.33800
deselectAll
selectWire 139.6700 104.3750 141.1300 104.4350 1 u_mcu_top/uut1/FE_OFN234_n_194
zoomBox 140.02350 103.80450 141.63750 105.24950
zoomBox 140.16350 103.88900 141.53600 105.11750
zoomBox 140.28300 103.96050 141.44950 105.00500
zoomBox 140.16300 103.88850 141.53600 105.11750
zoomBox 139.66250 103.58700 141.89900 105.58900
zoomBox 139.43400 103.44900 142.06500 105.80450
zoomBox 139.55000 104.05450 140.54300 104.94350
zoomBox 139.57650 104.19600 140.18700 104.74250
zoomBox 139.59250 104.28300 139.96800 104.61900
zoomBox 139.59650 104.30400 139.91550 104.58950
zoomBox 139.59950 104.32150 139.87100 104.56450
deselectAll
selectWire 139.6700 104.3750 141.1300 104.4350 1 u_mcu_top/uut1/FE_OFN234_n_194
deselectAll
selectObject Pin u_mcu_top/uut1/g18951__1881/B
deselectAll
selectObject Pin u_mcu_top/uut1/g18951__1881/B
deselectAll
selectObject Pin u_mcu_top/uut1/g18951__1881/B
deselectAll
selectWire 139.6600 102.0850 139.7400 104.4450 2 u_mcu_top/uut1/FE_OFN234_n_194
zoomBox 139.53150 104.29850 139.90800 104.63550
zoomBox 139.30950 104.22050 140.03100 104.86650
fit
zoomBox 20.79550 7.83300 231.98000 196.88800
zoomBox 92.61250 36.32850 186.31650 120.21350
zoomBox 101.54050 39.76500 181.18900 111.06750
zoomBox 115.58000 45.16900 173.12600 96.68500
zoomBox 135.49950 53.86500 161.03350 76.72350
deselectAll
selectMarker 150.6000 60.8000 151.6000 62.5100 -1 12 87
gui_select -rect {150.03400 62.71750 151.71850 60.10800}
deselectAll
fit
deselectAll
selectWire 158.2600 53.2550 158.3400 59.9850 2 u_mcu_top/uut2/n_72
deselectAll
select_obj {0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28}
setLayerPreference densityMap -isVisible 1
zoomBox 37.68950 32.59700 248.87400 221.65200
zoomBox 41.51450 209.63100 198.60500 36.42150
zoomBox 34.83150 198.61750 203.28500 37.42250
setLayerPreference densityMap -isVisible 0
select_obj {0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28 0x7f51cd66ef28}
fit
zoomBox 77.38600 44.05900 207.08050 160.16350
zoomBox 89.86850 50.75350 200.10900 149.44250
fit
zoomBox -2.38900 1.32150 246.06350 223.73950
zoomBox 18.48700 12.55500 229.67150 201.61000
zoomBox 36.23150 22.10350 215.73800 182.80000
zoomBox 51.31400 30.21900 203.89500 166.81150
zoomBox 64.13400 37.11750 193.82800 153.22150
zoomBox 51.31350 30.21850 203.89500 166.81150
fit
set_ccopt_property target_skew 0.01
create_ccopt_clock_tree_spec
ccopt_design
all_constraint_modes -active
set_interactive_constraint_modes [all_constraint_modes -active] 
set_propagated_clock [all_clocks]
timeDesign -postCTS -outDir reports/timing/postCTS
report_ccopt_clock_trees -file reports/clock/clock_trees.rpt
report_ccopt_skew_groups -file reports/clock/skew_groups.rpt
report_clock_timing -type skew -nworst 5 > reports/clock/skew.rpt
optDesign -postCTS
optDesign -postCTS -hold
timeDesign -postCTS -outDir reports/timing/postCTS
timeDesign -postCTS -outDir reports/timing/postCTS -hold
saveDesign -def PostCTSopt
fit
gui_dump_picture snap/3_cts.png -format PNG
ctd_win -side none -id ctd_window
setNanoRouteMode -quiet -drouteFixAntenna 1
setNanoRouteMode -quiet -routeInsertAntennaDiode 0
setNanoRouteMode -quiet -routeWithTimingDriven 1
setNanoRouteMode -quiet -routeWithEco 0
setNanoRouteMode -quiet -routeWithLithoDriven 0
setNanoRouteMode -quiet -droutePostRouteLithoRepair 0
setNanoRouteMode -quiet -routeWithSiDriven 1
setNanoRouteMode -quiet -routeTdrEffort 8
setNanoRouteMode -quiet -drouteAutoStop 0
setNanoRouteMode -quiet -routeSelectedNetOnly 0
setNanoRouteMode -quiet -routeTopRoutingLayer 11
setNanoRouteMode -quiet -routeBottomRoutingLayer 1
setNanoRouteMode -quiet -drouteEndIteration 5
setNanoRouteMode -quiet -routeWithTimingDriven true
setNanoRouteMode -quiet -routeWithSiDriven true
routeDesign -globalDetail
get_verify_drc_mode -disable_rules -quiet
get_verify_drc_mode -quiet -area
get_verify_drc_mode -quiet -layer_range
get_verify_drc_mode -check_ndr_spacing -quiet
get_verify_drc_mode -check_only -quiet
get_verify_drc_mode -check_same_via_cell -quiet
get_verify_drc_mode -exclude_pg_net -quiet
get_verify_drc_mode -ignore_trial_route -quiet
get_verify_drc_mode -max_wrong_way_halo -quiet
get_verify_drc_mode -use_min_spacing_on_block_obs -quiet
get_verify_drc_mode -limit -quiet
set_verify_drc_mode -disable_rules {} -check_ndr_spacing auto -check_only default -check_same_via_cell true -exclude_pg_net false -ignore_trial_route false -ignore_cell_blockage false -use_min_spacing_on_block_obs auto -report mcu_core_top.drc.rpt -limit 1000
verify_drc
set_verify_drc_mode -area {0 0 0 0}
setAnalysisMode -analysisType onChipVariation
optDesign -postRoute -drv
verifyConnectivity -type all -geomConnect -error 1000 -warning 50
setLayerPreference violation -isVisible 1
violationBrowser -all -no_display_false -displayByLayer
extractRC
setDelayCalMode -SIAware false
setAnalysisMode -analysisType bcwc -checkType setup
optDesign -postRoute -setup
setAnalysisMode -analysisType bcwc -checkType hold
optDesign -postRoute -hold
timeDesign -postRoute
timeDesign -postRoute -hold
saveDesign -rc -def RouteDesign
fit
gui_dump_picture snap/4_route.png -format PNG
set_power_analysis_mode -reset
set_power_analysis_mode -method static -analysis_view FUNC_SS_WORST -corner max -create_binary_db true -write_static_currents true -honor_negative_energy true -ignore_control_signals true
globalNetConnect VDD -type pgpin -pin VDD -instanceBasename *
globalNetConnect VSS -type pgpin -pin VSS -instanceBasename *
globalNetConnect VDD -type tiehi -instanceBasename *
globalNetConnect VSS -type tielo -instanceBasename *
set_power_output_dir -reset
set_power_output_dir ./run1
set_dynamic_power_simulation -reset
set_default_switching_activity -reset
set_default_switching_activity -input_activity 0.2 -period 8.0
read_activity_file -reset
set_power -reset
set_powerup_analysis -reset
report_power -rail_analysis_format VS -outfile ./run1/mcu_core_top.rpt
violationBrowser -all -no_display_false -displayByLayer
violationBrowserClose
getMultiCpuUsage -localCpu
get_verify_drc_mode -disable_rules -quiet
get_verify_drc_mode -quiet -area
get_verify_drc_mode -quiet -layer_range
get_verify_drc_mode -check_ndr_spacing -quiet
get_verify_drc_mode -check_only -quiet
get_verify_drc_mode -check_same_via_cell -quiet
get_verify_drc_mode -exclude_pg_net -quiet
get_verify_drc_mode -ignore_trial_route -quiet
get_verify_drc_mode -max_wrong_way_halo -quiet
get_verify_drc_mode -use_min_spacing_on_block_obs -quiet
get_verify_drc_mode -limit -quiet
set_verify_drc_mode -disable_rules {} -check_ndr_spacing auto -check_only default -check_same_via_cell true -exclude_pg_net false -ignore_trial_route false -ignore_cell_blockage false -use_min_spacing_on_block_obs auto -report mcu_core_top.drc.rpt -limit 1000
verify_drc
set_verify_drc_mode -area {0 0 0 0}
verifyConnectivity -type all -noOpen -noWeakConnect -noUnConnPin -noUnroutedNet -geomConnect -error 1000 -warning 50
verifyConnectivity -type all -noOpen -noWeakConnect -noUnConnPin -noUnroutedNet -geomConnect -error 1000 -warning 50
getFillerMode -quiet
addFiller -cell FILL1 FILL8 FILL64 FILL4 FILL32 FILL2 FILL16 -prefix FILLER
verify_drc
verifyConnectivity -type all -geomConnect -error 1000 -warning 50
setLayerPreference violation -isVisible 1
violationBrowser -all -no_display_false -displayByLayer
extractRC
saveDesign -rc -def ChipFinish
fit
gui_dump_picture snap/5_chipfinish.png -format PNG
saveNetlist mcu_core_top.v
write_sdf mcu_core_top.sdf
write_sdf -version 2.1 mcu_core_top.sdf_2.1
writeTimingCon mcu_core_top.sdc
streamOut mcu_core_top.gds -libName DesignLib -units 2000 -mode ALL
violationBrowser -all -no_display_false -displayByLayer
violationBrowserClose
get_verify_drc_mode -disable_rules -quiet
get_verify_drc_mode -quiet -area
get_verify_drc_mode -quiet -layer_range
get_verify_drc_mode -check_ndr_spacing -quiet
get_verify_drc_mode -check_only -quiet
get_verify_drc_mode -check_same_via_cell -quiet
get_verify_drc_mode -exclude_pg_net -quiet
get_verify_drc_mode -ignore_trial_route -quiet
get_verify_drc_mode -max_wrong_way_halo -quiet
get_verify_drc_mode -use_min_spacing_on_block_obs -quiet
get_verify_drc_mode -limit -quiet
set_verify_drc_mode -disable_rules {} -check_ndr_spacing auto -check_only default -check_same_via_cell true -exclude_pg_net false -ignore_trial_route false -ignore_cell_blockage false -use_min_spacing_on_block_obs auto -report mcu_core_top.drc.rpt -limit 1000
verify_drc
set_verify_drc_mode -area {0 0 0 0}
zoomBox 56.19400 208.98450 88.00850 176.24150
zoomBox 53.81350 176.24150 90.38900 208.98450
