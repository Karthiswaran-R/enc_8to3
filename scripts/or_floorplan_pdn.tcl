# STEP 5: Floorplan, Pin Placement, PDN, and Placement in OpenROAD
set PDK_ROOT "scripts/pdk_v1/digital_cp8d/my_dtech_cp8d/Open_Source_SCL_0.8micron_PDK_digital/open_source_scl_cp8d/open_pdks"
set LIB_CORE "$PDK_ROOT/scl_cp8d/libs.ref/digital_cp8d/lib/cp8d_core_typ.lib"
set LIB_PADS "$PDK_ROOT/scl_cp8d/libs.ref/digital_cp8d/lib/cp8d_pads_typ.lib"

read_liberty $LIB_CORE
read_liberty $LIB_PADS

read_lef "$PDK_ROOT/scl_cp8d/libs.tech/openlane/digital_cp8d/lef/tech_cp8d.lef"
read_lef "$PDK_ROOT/scl_cp8d/libs.ref/digital_cp8d/lef/core_cp8d.lef"
read_lef "$PDK_ROOT/scl_cp8d/libs.ref/digital_cp8d/lef/pads_cp8d.lef"
read_lef "$PDK_ROOT/scl_cp8d/libs.ref/digital_cp8d/lef/corner_cp8d.lef"

read_verilog "netlist/pri_enc_core_syn.v"
link_design pri_enc_8to3_core
read_sdc "constraints/pri_enc_core.sdc"

# Inner cavity of frame3mmx3mm (3000x3000) offset at (330, 330) => 2340 x 2340 um
# Core box: 132 cols x 15 rows (8 active rows after alternating deletion) centered at (1170, 1170)
initialize_floorplan -site CORE -die_area "0 0 2340 2340" -core_area "912.6 988.65 1427.4 1368.90"

# Delete every odd-numbered row to maintain PDK N-well/diffusion vertical spacing
set rows [[ord::get_db_block] getRows]
set row_idx 0
foreach row $rows {
    if { [expr $row_idx % 2] != 0 } {
        odb::dbRow_destroy $row
    }
    incr row_idx
}
set n_active_rows [llength [[ord::get_db_block] getRows]]
puts "Active rows kept: $n_active_rows (deleted alternating odd rows)"

# Create routing tracks per PDK tracks.info
make_tracks metal1 -x_offset 0.0  -x_pitch 3.7 -y_offset 0.0 -y_pitch 3.7
make_tracks metal2 -x_offset 1.95 -x_pitch 3.9 -y_offset 0.0 -y_pitch 3.9

# Place IO pins on the 2340x2340 boundary aligned 1-to-1 with frame3mmx3mm_pins.json (offset -330)
# South (d_in[0..6]) -> y=0, metal2 (vertical tracks)
place_pin -pin_name "d_in\[0\]" -layer metal2 -location {190.6 0}     -pin_size {2.5 5.0} -force_to_die_boundary
place_pin -pin_name "d_in\[1\]" -layer metal2 -location {540.6 0}     -pin_size {2.5 5.0} -force_to_die_boundary
place_pin -pin_name "d_in\[2\]" -layer metal2 -location {890.6 0}     -pin_size {2.5 5.0} -force_to_die_boundary
place_pin -pin_name "d_in\[3\]" -layer metal2 -location {1240.6 0}    -pin_size {2.5 5.0} -force_to_die_boundary
place_pin -pin_name "d_in\[4\]" -layer metal2 -location {1590.6 0}    -pin_size {2.5 5.0} -force_to_die_boundary
place_pin -pin_name "d_in\[5\]" -layer metal2 -location {1940.6 0}    -pin_size {2.5 5.0} -force_to_die_boundary
place_pin -pin_name "d_in\[6\]" -layer metal2 -location {2290.6 0}    -pin_size {2.5 5.0} -force_to_die_boundary

# West (d_in[7], en) -> x=0, metal1 (horizontal tracks)
place_pin -pin_name "d_in\[7\]" -layer metal1 -location {0 190.6}     -pin_size {5.0 2.5} -force_to_die_boundary
place_pin -pin_name "en"        -layer metal1 -location {0 540.6}     -pin_size {5.0 2.5} -force_to_die_boundary

# North (rst_n, clk) -> y=2340, metal2 (vertical tracks)
place_pin -pin_name "rst_n"     -layer metal2 -location {190.6 2340}  -pin_size {2.5 5.0} -force_to_die_boundary
place_pin -pin_name "clk"       -layer metal2 -location {890.6 2340}  -pin_size {2.5 5.0} -force_to_die_boundary

# East (y[0..2], valid, gs) -> x=2340, metal1 (horizontal tracks)
place_pin -pin_name "y\[0\]"    -layer metal1 -location {2340 202.75} -pin_size {5.0 2.5} -force_to_die_boundary
place_pin -pin_name "y\[1\]"    -layer metal1 -location {2340 552.75} -pin_size {5.0 2.5} -force_to_die_boundary
place_pin -pin_name "y\[2\]"    -layer metal1 -location {2340 1252.75} -pin_size {5.0 2.5} -force_to_die_boundary
place_pin -pin_name "valid"     -layer metal1 -location {2340 1794.0} -pin_size {5.0 2.5} -force_to_die_boundary
place_pin -pin_name "gs"        -layer metal1 -location {2340 2144.0} -pin_size {5.0 2.5} -force_to_die_boundary

write_def "def/01_floorplan.def"

# PDN: metal1 followpins + metal2 vertical straps + metal1/metal2 core ring (width 20 <= 25 um PDK limit)
add_global_connection -net VDD -pin_pattern VDD -power
add_global_connection -net GROUND -pin_pattern GROUND -ground
global_connect

set_voltage_domain -name CORE -power VDD -ground GROUND
define_pdn_grid -name "Core_1" -voltage_domain CORE -pins "metal2"
set_pdnsim_net_voltage -net VDD -voltage 5.0
set_pdnsim_net_voltage -net GROUND -voltage 0.0

add_pdn_stripe -grid "Core_1" -layer metal1 -width 7.0 -followpins -extend_to_core_ring
add_pdn_stripe -grid "Core_1" -layer metal2 -width 12.0 -spacing 6.0 -pitch 500.0 -offset 241.9 -extend_to_core_ring
add_pdn_connect -grid "Core_1" -layers {"metal1" "metal2"}
add_pdn_ring -grid "Core_1" -layer {"metal1" "metal2"} -widths "21.0 21.0" -spacings "6.0 6.0" -core_offsets "25.0 25.0"

pdngen

# Placement blockage under center M2 power straps (x=1154.5..1184.5) with >= 4 um margin so cells never violate M2 spacing
odb::dbBlockage_create [ord::get_db_block] 1150500 988650 1189500 1368900

# Connect pad VDD/GROUND positions to core PDN rings via metal2 trunks (<= 20 um wide)
set blk [ord::get_db_block]
set tech [ord::get_db_tech]
set m2 [$tech findLayer metal2]

set vdd_net [$blk findNet VDD]
set gnd_net [$blk findNet GROUND]
set vdd_sw [lindex [$vdd_net getSWires] 0]
set gnd_sw [lindex [$gnd_net getSWires] 0]

proc get_ring_bbox {sw layer_name} {
    set xmin 999999999; set ymin 999999999; set xmax 0; set ymax 0
    foreach box [$sw getWires] {
        if { ![$box isVia] } {
            set l [$box getTechLayer]
            if { $l ne "NULL" && [$l getName] eq $layer_name && [$box getWireShapeType] eq "RING" } {
                if { [$box xMin] < $xmin } { set xmin [$box xMin] }
                if { [$box yMin] < $ymin } { set ymin [$box yMin] }
                if { [$box xMax] > $xmax } { set xmax [$box xMax] }
                if { [$box yMax] > $ymax } { set ymax [$box yMax] }
            }
        }
    }
    return [list $xmin $ymin $xmax $ymax]
}

lassign [get_ring_bbox $vdd_sw metal2] vxmin vymin vxmax vymax
lassign [get_ring_bbox $gnd_sw metal2] gxmin gymin gxmax gymax
puts "VDD M2 ring DBU: $vxmin $vymin $vxmax $vymax"
puts "GND M2 ring DBU: $gxmin $gymin $gxmax $gymax"

# West PVDD01 (y=770..790 um -> 770000..790000) to VDD left vertical ring (x=vxmin..vxmin+21000)
odb::dbSBox_create $vdd_sw $m2 0 770000 [expr $vxmin + 21000] 790000 STRIPE
odb::dbSBox_create $vdd_sw $m2 $vxmin 770000 [expr $vxmin + 21000] [expr $vymin + 21000] STRIPE

# East PVDD01 (y=1500..1520 um -> 1500000..1520000) to VDD right vertical ring (x=vxmax-21000..vxmax)
odb::dbSBox_create $vdd_sw $m2 [expr $vxmax - 21000] 1500000 2340000 1520000 STRIPE
odb::dbSBox_create $vdd_sw $m2 [expr $vxmax - 21000] [expr $vymax - 21000] $vxmax 1520000 STRIPE

# West PVSS01 (y=1500..1520 um -> 1500000..1520000) to GROUND left vertical ring (x=gxmin..gxmin+21000)
odb::dbSBox_create $gnd_sw $m2 0 1500000 [expr $gxmin + 21000] 1520000 STRIPE
odb::dbSBox_create $gnd_sw $m2 $gxmin [expr $gymax - 21000] [expr $gxmin + 21000] 1520000 STRIPE

# East PVSS01 (y=770..790 um -> 770000..790000) to GROUND right vertical ring (x=gxmax-21000..gxmax)
odb::dbSBox_create $gnd_sw $m2 [expr $gxmax - 21000] 770000 2340000 790000 STRIPE
odb::dbSBox_create $gnd_sw $m2 [expr $gxmax - 21000] 770000 $gxmax [expr $gymin + 21000] STRIPE

write_def "def/02_pdn.def"

# Placement (Global + Repair Design + Detailed)
set_thread_count 2
set_layer_rc -layer metal1 -resistance 4.12e-5 -capacitance 4.61e-5
set_layer_rc -layer metal2 -resistance 2.00e-5 -capacitance 2.22e-5
set_wire_rc -signal -layer metal2
set_wire_rc -clock  -layer metal2
set_dont_use {INVR01}
global_placement -density 0.50
estimate_parasitics -placement
repair_design -slew_margin 10 -cap_margin 10
global_connect
detailed_placement

puts "=== PLACEMENT UTILIZATION & LEGALITY ==="
report_design_area
check_placement -verbose

# Compute true utilization against remaining active rows
set row_area_um2 0.0
foreach r [[ord::get_db_block] getRows] {
    set rb [$r getBBox]
    set w_um [expr ([$rb xMax] - [$rb xMin]) / 1000.0]
    set h_um [expr ([$rb yMax] - [$rb yMin]) / 1000.0]
    set row_area_um2 [expr $row_area_um2 + $w_um * $h_um]
}
set inst_area_um2 0.0
foreach inst [[ord::get_db_block] getInsts] {
    set m [$inst getMaster]
    set iw [expr [$m getWidth] / 1000.0]
    set ih [expr [$m getHeight] / 1000.0]
    set inst_area_um2 [expr $inst_area_um2 + $iw * $ih]
}
puts [format "Active-row site area: %.2f um^2 | Placed cell area: %.2f um^2 | True active utilization: %.2f%%" \
    $row_area_um2 $inst_area_um2 [expr 100.0 * $inst_area_um2 / $row_area_um2]]

write_db  "def/03_placed.odb"
write_def "def/03_placed.def"
exit
