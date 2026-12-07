# STEP 6: CTS, Filler Insertion, and Global/Detailed Routing in OpenROAD
set PDK_ROOT "scripts/pdk_v1/digital_cp8d/my_dtech_cp8d/Open_Source_SCL_0.8micron_PDK_digital/open_source_scl_cp8d/open_pdks"
set LIB_CORE "$PDK_ROOT/scl_cp8d/libs.ref/digital_cp8d/lib/cp8d_core_typ.lib"
set LIB_PADS "$PDK_ROOT/scl_cp8d/libs.ref/digital_cp8d/lib/cp8d_pads_typ.lib"

read_liberty $LIB_CORE
read_liberty $LIB_PADS

read_lef "$PDK_ROOT/scl_cp8d/libs.tech/openlane/digital_cp8d/lef/tech_cp8d.lef"
read_lef "$PDK_ROOT/scl_cp8d/libs.ref/digital_cp8d/lef/core_cp8d.lef"
read_lef "$PDK_ROOT/scl_cp8d/libs.ref/digital_cp8d/lef/pads_cp8d.lef"
read_lef "$PDK_ROOT/scl_cp8d/libs.ref/digital_cp8d/lef/corner_cp8d.lef"

read_db "def/03_placed.odb"
read_sdc "constraints/pri_enc_core.sdc"

# Set RC per micron from tech_cp8d.lef (kOhm/um, pF/um) to avoid EST-0018 / GRT segfault
set_layer_rc -layer metal1 -resistance 4.12e-5 -capacitance 4.61e-5
set_layer_rc -layer metal2 -resistance 2.00e-5 -capacitance 2.22e-5
set_wire_rc -signal -layer metal2
set_wire_rc -clock  -layer metal2

# Clock Tree Synthesis using PDK clock/inverter buffers (excluding INVR01 per PDK DRC_EXCLUDE_CELL_LIST_OPT)
set_dont_use {INVR01}
clock_tree_synthesis -root_buf INVR04 -buf_list "INVR02 INVR03 INVR04 INVR05" -sink_clustering_enable
set_propagated_clock [all_clocks]
repair_clock_nets
global_connect
detailed_placement
check_placement -verbose

puts "=== POST-CTS SETUP & HOLD TIMING ==="
estimate_parasitics -placement
report_checks -path_delay min_max -fields {slew cap input_pins fanout} -format full_clock_expanded
report_wns
report_tns
report_worst_slack -min
report_tns -min
report_check_types -max_capacitance -max_slew -violators

# Compute post-CTS utilization before filler insertion
set row_area_um2 0.0
foreach r [[ord::get_db_block] getRows] {
    set rb [$r getBBox]
    set row_area_um2 [expr $row_area_um2 + (([$rb xMax] - [$rb xMin]) / 1000.0) * (([$rb yMax] - [$rb yMin]) / 1000.0)]
}
set inst_area_um2 0.0
foreach inst [[ord::get_db_block] getInsts] {
    set m [$inst getMaster]
    set inst_area_um2 [expr $inst_area_um2 + ([$m getWidth] / 1000.0) * ([$m getHeight] / 1000.0)]
}
puts [format "Post-CTS active-row utilization: %.2f%% (%.2f / %.2f um^2)" \
    [expr 100.0 * $inst_area_um2 / $row_area_um2] $inst_area_um2 $row_area_um2]

write_db  "def/04_cts.odb"
write_def "def/04_cts.def"

# Filler insertion (fills empty active row slots for N-well/rail continuity)
filler_placement -prefix FILLER [list "FILLER1" "FILLER2" "FILLER3" "FILLER4" "FILLER5" "FILLER6"]
check_placement -verbose

# Routing tracks and layer configuration (metal1=H, metal2=V)
set_global_routing_layer_adjustment metal1 0.0
set_global_routing_layer_adjustment metal2 0.0
set_routing_layers -signal metal1-metal2 -clock metal1-metal2

puts "=== GLOBAL ROUTE & CONGESTION ==="
global_route -congestion_iterations 200 -allow_congestion -critical_nets_percentage 0 -congestion_report_file "reports/pnr/grt_congestion.rpt" -verbose

puts "=== DETAILED ROUTE ==="
detailed_route \
    -output_drc "reports/pnr/drt_drc.rpt" \
    -output_maze "reports/pnr/drt_maze.log" \
    -verbose 1

puts "=== ANTENNA CHECK ==="
check_antennas -verbose -report_file "reports/pnr/antenna.rpt"

# Post-route parasitic extraction (OpenRCX)
define_process_corner -ext_model_index 0 "$PDK_ROOT/scl_cp8d/libs.tech/openrcx/scl800.rcx.lib"
extract_parasitics -ext_model_file "$PDK_ROOT/scl_cp8d/libs.tech/openrcx/scl800.rcx.lib"
write_spef "def/pri_enc_core.spef"

write_db  "def/05_routed.odb"
write_def "def/pri_enc_core.def"
write_verilog -include_pwr_gnd "netlist/pri_enc_core_pnr_pwr.v"
write_verilog -remove_cells {FILLER1 FILLER2 FILLER3 FILLER4 FILLER5 FILLER6 CORNER} "netlist/pri_enc_core_pnr.v"
exit
