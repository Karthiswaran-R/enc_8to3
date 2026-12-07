# Core-level timing constraints for pri_enc_8to3_core (inside frame3mmx3mm)
set_units -time ns -capacitance pF -resistance kOhm -voltage V -current mA

create_clock -name clk -period 20.0 [get_ports clk]
set_clock_uncertainty 0.5 [get_clocks clk]
set_clock_transition 0.5 [get_clocks clk]

# 25% input/output delay budget (includes pad allowance)
set data_inputs [get_ports {en d_in[*]}]
set_input_delay  5.0 -clock clk $data_inputs
set_output_delay 5.0 -clock clk [get_ports {y[*] valid gs}]

# Core inputs are driven by SPAD00; core outputs drive OTPD02/IN1 (~0.15 pF) + short bridge
set_driving_cell -lib_cell SPAD00 -pin OUT1 $data_inputs
set_load 0.16 [get_ports {y[*] valid gs}]

# Async reset false path
set_false_path -from [get_ports rst_n]
