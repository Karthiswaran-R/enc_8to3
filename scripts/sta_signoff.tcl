# Post-route multi-corner STA and SDF generation for full chip pri_enc_8to3
set PDK_ROOT "scripts/pdk_v1/digital_cp8d/my_dtech_cp8d/Open_Source_SCL_0.8micron_PDK_digital/open_source_scl_cp8d/open_pdks"
set LIB_DIR "$PDK_ROOT/scl_cp8d/libs.ref/digital_cp8d/lib"
set CORNER $::env(STA_CORNER)

read_liberty "$LIB_DIR/cp8d_core_${CORNER}.lib"
read_liberty "$LIB_DIR/cp8d_pads_${CORNER}.lib"
read_verilog "netlist/pri_enc_core_pnr.v"
read_verilog "scripts/pri_enc_8to3_pad_wrapper.v"
link_design pri_enc_8to3

# Attach OpenRCX extracted parasitics to core instance u_core
read_spef -path u_core "def/pri_enc_core.spef"
read_sdc "constraints/pri_enc.sdc"
set_propagated_clock [all_clocks]

puts "=== POST-ROUTE STA CORNER: $CORNER ==="
report_checks -path_delay min_max -fields {slew cap input_pins fanout} -format full_clock_expanded
puts "--- SETUP WNS/TNS ---"
report_worst_slack -max
report_wns
report_tns
puts "--- HOLD WNS/TNS ---"
report_worst_slack -min
report_tns -min
puts "--- MAX CAP / SLEW CHECKS ---"
report_check_types -max_capacitance -max_slew -violators
puts "--- CLOCK SKEW ---"
report_clock_skew -setup
report_clock_skew -hold
puts "--- POWER ---"
report_power

write_sdf "sdf/pri_enc_8to3_${CORNER}.sdf"

# Fmax binary/linear search (reg-to-reg, in-to-reg, reg-to-out at 25% IO delay)
puts "--- FMAX SWEEP ($CORNER) ---"
set period 20.0
set step 0.25
while {$period > 2.0} {
    create_clock -name clk -period $period [get_ports clk]
    set data_inputs [get_ports {en d_in[*]}]
    set io_dly [expr 0.25 * $period]
    set_input_delay  $io_dly -clock clk $data_inputs
    set_output_delay $io_dly -clock clk [all_outputs]
    set ws [sta::worst_slack -max]
    if {$ws < 0.0} {
        set min_period [expr $period + $step]
        set fmax [expr 1000.0 / $min_period]
        puts [format "FMAX ($CORNER, 25%% IO delay): min_period = %.2f ns -> Fmax = %.2f MHz (at %.2f ns, worst_slack = %.3f ns)" $min_period $fmax $period $ws]
        break
    }
    set period [expr $period - $step]
}
exit
