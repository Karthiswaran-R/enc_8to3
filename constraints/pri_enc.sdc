# Timing constraints for pri_enc_8to3 (SCL 0.8 um CP8D, 50 MHz target)
set_units -time ns -capacitance pF -resistance kOhm -voltage V -current mA

create_clock -name clk -period 20.0 [get_ports clk]
set_clock_uncertainty 0.5 [get_clocks clk]
set_clock_transition 0.5 [get_clocks clk]

# Input/output delays at 25% of 20 ns period (within 20-30% spec)
set data_inputs [get_ports {en d_in[*]}]
set_input_delay  5.0 -clock clk $data_inputs
set_output_delay 5.0 -clock clk [all_outputs]

# Driving cell and external capacitive load
set_driving_cell -lib_cell OTPD02 -pin PAD $data_inputs
set_load 5.0 [all_outputs]

# Asynchronous reset false path
set_false_path -from [get_ports rst_n]
