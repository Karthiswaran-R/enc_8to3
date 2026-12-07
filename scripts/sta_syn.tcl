# Multi-corner STA script for synthesized pad-wrapped netlist
set PDK_ROOT "scripts/pdk_v1/digital_cp8d/my_dtech_cp8d/Open_Source_SCL_0.8micron_PDK_digital/open_source_scl_cp8d/open_pdks"
set LIB_DIR "$PDK_ROOT/scl_cp8d/libs.ref/digital_cp8d/lib"
set CORNER $::env(STA_CORNER)

read_liberty "$LIB_DIR/cp8d_core_${CORNER}.lib"
read_liberty "$LIB_DIR/cp8d_pads_${CORNER}.lib"
read_verilog "netlist/pri_enc_syn.v"
link_design pri_enc_8to3
read_sdc "constraints/pri_enc.sdc"

puts "=== CORNER: $CORNER ==="
report_checks -path_delay min_max -fields {slew cap input_pins fanout} -format full_clock_expanded
puts "--- SETUP WNS/TNS ---"
report_wns
report_tns
puts "--- HOLD WNS/TNS ---"
report_worst_slack -min
report_tns -min
puts "--- MAX CAP / SLEW CHECKS ---"
report_check_types -max_capacitance -max_slew -violators
puts "--- POWER ---"
report_power
exit
