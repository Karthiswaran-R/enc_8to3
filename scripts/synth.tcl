# Yosys synthesis script for pri_enc_8to3 (core + pad-wrapped flattened top)
set PDK_ROOT "scripts/pdk_v1/digital_cp8d/my_dtech_cp8d/Open_Source_SCL_0.8micron_PDK_digital/open_source_scl_cp8d/open_pdks"
set LIB_CORE "$PDK_ROOT/scl_cp8d/libs.ref/digital_cp8d/lib/cp8d_core_typ.lib"
set LIB_PADS "$PDK_ROOT/scl_cp8d/libs.ref/digital_cp8d/lib/cp8d_pads_typ.lib"

# 1. Synthesize core logic (flattened, no INVR01)
yosys read_liberty -lib -ignore_miss_dir -setattr blackbox $LIB_CORE
yosys read_verilog rtl/pri_enc_8to3.v
yosys hierarchy -check -top pri_enc_8to3
yosys rename pri_enc_8to3 pri_enc_8to3_logic
yosys proc
yosys opt
yosys fsm
yosys opt
yosys memory
yosys opt
yosys techmap
yosys opt
yosys dfflibmap -liberty $LIB_CORE
yosys abc -liberty $LIB_CORE -D 20000 -constr scripts/abc.constr
yosys opt
yosys clean
yosys setundef -zero
yosys hilomap -hicell VDDCON TIEHI -locell VSSCON TIELO
yosys opt_clean
yosys write_verilog -noattr -noexpr netlist/pri_enc_logic_syn.v

# 2. Add output driver buffer stage -> flattened pri_enc_8to3_core
yosys design -reset
yosys read_liberty -lib -ignore_miss_dir -setattr blackbox $LIB_CORE
yosys read_verilog netlist/pri_enc_logic_syn.v
yosys read_verilog scripts/pri_enc_core_buf_wrapper.v
yosys hierarchy -check -top pri_enc_8to3_core
yosys flatten
yosys opt_clean -purge
yosys tee -o reports/syn/yosys_core_stat.rpt stat -liberty $LIB_CORE
yosys write_verilog -noattr -noexpr netlist/pri_enc_core_syn.v
exec python3 -c {
import re
for p in ["netlist/pri_enc_core_syn.v"]:
    s = open(p).read()
    s = re.sub(r'\\([A-Za-z0-9_.\[\]]+)\s+', lambda m: m.group(1).replace('.', '_') + ' ', s)
    open(p, 'w').write(s)
}

# 3. Wrap with IO pads -> flattened top-level pri_enc_8to3
yosys design -reset
yosys read_liberty -lib -ignore_miss_dir -setattr blackbox $LIB_CORE
yosys read_liberty -lib -ignore_miss_dir -setattr blackbox $LIB_PADS
yosys read_verilog netlist/pri_enc_core_syn.v
yosys read_verilog scripts/pri_enc_8to3_pad_wrapper.v
yosys hierarchy -check -top pri_enc_8to3
yosys flatten
yosys opt_clean -purge

yosys tee -o reports/syn/yosys_top_stat.rpt stat -liberty $LIB_CORE -liberty $LIB_PADS
yosys write_verilog -noattr -noexpr netlist/pri_enc_syn.v
exec python3 -c {
import re
s = open("netlist/pri_enc_syn.v").read()
s = re.sub(r'\\([A-Za-z0-9_.\[\]]+)\s+', lambda m: m.group(1).replace('.', '_') + ' ', s)
open("netlist/pri_enc_syn.v", 'w').write(s)
}
