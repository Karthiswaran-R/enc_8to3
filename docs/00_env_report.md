# STEP 0: Environment & PDK Discovery Report (`SCL 0.8 µm CMOS PDK — CP8D v1`)

**Project Directory:** `/home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3`  
**Discovery Date:** 2026-12-03

---

## 1. Installed EDA Tools & Versions

All required open-source RTL-to-GDSII tools are installed natively on the host (`/usr/local/bin` and `/usr/bin`). No Synopsys or Cadence commercial tools are installed.

| Tool | Role | Executable Path | Exact Version |
|---|---|---|---|
| **Yosys** | RTL Synthesis | `/usr/local/bin/yosys` | `Yosys 0.9 (git sha1 1979e0b, gcc 13.3.0-6ubuntu2~24.04.1 -fPIC -Os)` |
| **OpenROAD** | Floorplan, PDN, Placement, CTS, Routing, OpenRCX | `/usr/local/bin/openroad` | `26Q4-572-g0e9ae8c4fd` |
| **OpenSTA** | Static Timing Analysis (signoff & SDF) | `/usr/local/bin/sta` | `3.1.0` |
| **KLayout** | GDSII streaming (`def2gds`), DRC, LVS, layout inspection | `/usr/local/bin/klayout` | `0.30.5` |
| **Magic** | Layout / Analog PEX (with `SCL_CP8D.tech`) | `/usr/local/bin/magic` | `8.3.50` |
| **Netgen** | LVS netlist comparison | `/usr/bin/netgen` | `NETGEN-6.2.2401` |
| **Icarus Verilog** | RTL & Gate-level Verilog simulation | `/usr/local/bin/iverilog`, `/usr/local/bin/vvp` | `Icarus Verilog version 11.0 (stable) (b2f2414)` |
| **Verilator** | RTL linting (`--lint-only -Wall`) | `/usr/local/bin/verilator` | `Verilator 5.050 2026-07-01 rev v5.050` |
| **GTKWave** | Waveform viewer | `/usr/bin/gtkwave` | Installed |
| **ngspice** | SPICE simulator | `/usr/local/bin/ngspice` | Installed |
| **Python** | Scripting | `/usr/bin/python3` | `Python 3.12.3` |
| **OpenLane** | Reference OpenLane installation | `/home/echiphub/OpenLane` -> `/labroot/OpenLane` | Docker images also present (`efabless/openlane`, `ghcr.io/the-openroad-project/openlane`) |

---

## 2. SCL 0.8 µm CMOS PDK (`SCL_CP8D_PDK_v1`) Locations

### Environment Note
The workspace file [`cp8d_pdk_env_setting.source`](file:///home/echiphub/OpenLane/designs/project_scl_cp8d/cp8d_pdk_env_setting.source) defaults `MY_DTECH_DIR_PATH=$HOME/my_dtech_cp8d`, which is currently an empty directory (`/home/echiphub/my_dtech_cp8d`). The complete unpacked PDK resides under `/opt/pdks/SCL_0.8_µm_PDK/SCL_CP8D_PDK_v1/`:

- **Digital PDK Root (`PDK_ROOT`):**  
  `/opt/pdks/SCL_0.8_µm_PDK/SCL_CP8D_PDK_v1/digital_cp8d/my_dtech_cp8d/Open_Source_SCL_0.8micron_PDK_digital/open_source_scl_cp8d/open_pdks` (`PDK=scl_cp8d`)
- **Pad Frame Database (`PADFRAME_ROOT`):**  
  `/opt/pdks/SCL_0.8_µm_PDK/SCL_CP8D_PDK_v1/PadFrame_cp8d/Padframe_database`
- **Analog PDK Root:**  
  `/opt/pdks/SCL_0.8_µm_PDK/SCL_CP8D_PDK_v1/analog_cp8d/Open_Source_SCL_0.8micron_PDK/open_source_scl_cp8d/open_pdks/scl_cp8d`
- **KLayout User Library:**  
  `/home/echiphub/.klayout/libraries/io_pad_cp8d.gds` and `/home/echiphub/.klayout-pdk/scl_cp8d*`

### Key PDK Artifacts Located

| Category | File(s) | Path |
|---|---|---|
| **Tech LEF** | `tech_cp8d.lef` | `$PDK_ROOT/scl_cp8d/libs.tech/openlane/digital_cp8d/lef/tech_cp8d.lef` |
| **Std-Cell LEF** | `core_cp8d.lef` (66 macros incl. `FILLER1`..`FILLER6`, `VDDCON`, `VSSCON`) | `$PDK_ROOT/scl_cp8d/libs.ref/digital_cp8d/lef/core_cp8d.lef` |
| **IO / Corner LEF** | `pads_cp8d.lef`, `corner_cp8d.lef` (`CORNER` 304.9x304.9 µm) | `$PDK_ROOT/scl_cp8d/libs.ref/digital_cp8d/lef/` |
| **Std-Cell Liberty** | `cp8d_core_typ.lib` (5.0 V, 27 °C), `cp8d_core_max.lib` (4.5 V, 85 °C), `cp8d_core_min.lib` (5.5 V, -20 °C) | `$PDK_ROOT/scl_cp8d/libs.ref/digital_cp8d/lib/` |
| **IO Pad Liberty** | `cp8d_pads_typ.lib` (5.0 V, 27 °C), `cp8d_pads_max.lib` (4.5 V, 85 °C), `cp8d_pads_min.lib` (5.5 V, -20 °C) | `$PDK_ROOT/scl_cp8d/libs.ref/digital_cp8d/lib/` |
| **Verilog Behavioral** | `cp8d.v` (primitives + core cells + digital pads `SPAD00`, `IPAD00`, `IPPD00`, `IPPU00`, `IPSH00`, `OTPD01`..`04`, `OTTR01`..`03`, `BPT*`, `VDDCON`, `VSSCON`; note `ASPAD00` is analog-only and not in `cp8d.v`) | `$PDK_ROOT/scl_cp8d/libs.ref/digital_cp8d/verilog/cp8d.v` |
| **GDSII Libraries** | `std_cells_cp8d.gds`, `pads_cp8d.gds`, `CORNER.gds` | `$PDK_ROOT/scl_cp8d/libs.ref/digital_cp8d/gds/` |
| **IO Pad Library GDS** | `io_pad_cp8d.gds` (22 IO pads + `OS_SCL_logo`) | `$PADFRAME_ROOT/klayout/gds/io_pad_cp8d.gds` |
| **CDL / SPICE Netlists** | `core_iolib_cp8d.cdl`, `res_model.subckt`; `io_pad_cp8d.cdl` | `$PDK_ROOT/scl_cp8d/libs.ref/digital_cp8d/cdl/` & `$PADFRAME_ROOT/klayout/lvs_cdl/` |
| **BSIM4 Device Models** | Level-49 (`models49`: `tntp49_5v`, `wnwp49_5v`, `bnbp49_5v`, etc.) | Analog PDK `libs.tech/ngpsice/model/hspice/models49/` |
| **KLayout DRC Deck** | `cp8d_drc.drc`, `drc.lydrc` (uses `-rd input=`, `-rd top_cell=`, `-rd report1=`) | `$PDK_ROOT/scl_cp8d/libs.tech/klayout/tech/drc/` |
| **KLayout LVS Deck** | `lvs_os_scl_cp8d.lvs`, `lvs.lylvs` (uses `-rd input=`, `-rd top_cell=`, `-rd schematic1=`, `-rd target_netlist1=`, `-rd report=`, `$lvs_sub="VSS"`) | `$PDK_ROOT/scl_cp8d/libs.tech/klayout/tech/lvs/` |
| **Magic Tech File** | `SCL_CP8D.tech` | Analog PDK `libs.tech/magic/SCL_CP8D.tech` |
| **Layer Map & Display** | `scl_cp8d.map` (`metal1` 8/0, `via` 9/0, `metal2` 10/0, labels 8/7 & 10/7), `scl_cp8d.lyp`, `scl_cp8d.lyt` | `$PDK_ROOT/scl_cp8d/libs.tech/klayout/tech/` |
| **OpenRCX / Tracks / OpenLane Config** | `scl800.rcx.lib`, `tracks.info` (`metal1` pitch 3.7 µm, `metal2` pitch 3.9 µm), `config.tcl`, `digital_cp8d/config.tcl` | `$PDK_ROOT/scl_cp8d/libs.tech/{openrcx,openlane}/` |
| **Reference Flow Templates** | `sample_project_files_cp8d/` (`yosys_script.tcl`, `floorplan_cp8d.tcl`, `pdn_cp8d.tcl`, `placement_cp8d.tcl`, `cts_cp8d.tcl`, `routing_cp8d.tcl`, `rcx_cp8d.tcl`, `run_sta.tcl`, `def2gds.py`, `verilog2spice.py`) | `/home/echiphub/OpenLane/designs/project_scl_cp8d/sample_project_files_cp8d` |
| **PDK Documentation** | `Reference Document for SCL's Digital Open Souce PDK (0.8um CMOS Process).pdf`, `Readme_0.8u_digital.txt`, `Standard_Pad_Frame_CP8D.pdf`, Bonding Diagrams (5 PDFs) | `/opt/pdks/SCL_0.8_µm_PDK/SCL_CP8D_PDK_v1/` and `Bonding Diagrams.../` |

---

## 3. Process, Library, and Reference Flow Highlights (Verified from PDK Files)

- **Process:** SCL 0.8 µm 5V twin-tub CMOS (`CP8D`), single poly, **2 routing metals (`metal1`, `metal2`)**, P-epi wafer.
  - Typical physical pitch/min rules (Reference Doc Table 1 & DRC): `metal1` min width/spacing = 1.7 / 1.2 µm (max width 25×25 µm), `via` = 1.5×1.5 µm / spacing 1.5 µm (via-over-contact and via-over-poly disallowed manually), `metal2` min width/spacing = 2.0 / 1.4 µm (max width 25×25 µm), `pad` window min = 90×90 µm, pad spacing = 100 µm.
  - Placement grid (`digital_cp8d/config.tcl`): `PLACE_SITE = "CORE"`, `PLACE_SITE_WIDTH = 3.9 µm`, `PLACE_SITE_HEIGHT = 32.35 µm` (note: reference `floorplan_cp8d.tcl` deletes alternating odd-numbered rows to prevent vertical DRC/overlap issues).
  - Routing tracks (`tracks.info`): `metal1` X/Y offset `0.0`, pitch `3.7 µm`; `metal2` X offset `1.95`, Y offset `0.0`, pitch `3.9 µm`.
- **Standard Cells (`cp8d_core_*.lib` / `core_cp8d.lef`):**
  - 57 functional/sequential cells in Liberty + `VDDCON` (TIEHI) + `VSSCON` (TIELO) + `FILLER1`..`FILLER6` in LEF.
  - **No `dont_use` attribute** is set inside `cp8d_core_typ.lib`. However, `digital_cp8d/config.tcl` sets `DRC_EXCLUDE_CELL_LIST_OPT = "INVR01"` and `NO_SYNTH_CELL_LIST = "inv0d0"` (a cell not present in `core_cp8d.lef`/`.lib`).
  - Reference `cts_cp8d.tcl` uses `-root_buf INVR00 -buf_list "INVR01 INVR02 INVR03 INVR04"`; `BUFF00` is also available (`SYNTH_MIN_BUF_CELL`).
  - Power/Ground pin names in core cells and CDL: `VDD` and `GROUND` (note LVS deck sets `$lvs_sub = "VSS"`).
- **IO Pads (`cp8d_pads_*.lib`, `pads_cp8d.lef`, `io_pad_cp8d.cdl`):**
  - Default pad frame GDSs instantiate `SPAD00` (digital/analog input: `PADIN` -> `OUT1`), `ASPAD00` (analog pass-through pad: `PADIN` only, **no core output/input driver** and absent from `cp8d.v`), `PVDD01`, and `PVSS01`.
  - For digital outputs, `cp8d_pads_*.lib`, `pads_cp8d.lef`, `pads_cp8d.gds`, `cp8d.v`, and `io_pad_cp8d.cdl` provide `OTPD01` (2 mA), `OTPD02` (4 mA), `OTPD03` (8 mA), `OTPD04` (16 mA), and tristate `OTTR01`..`03`. `Standard_Pad_Frame_CP8D.pdf` Step 3 documents replacing default `ASPAD00`/`SPAD00` pads with required IO pads in KLayout and updating the corresponding CDL.
  - **Important check needed:** In `Standard_Pad_Frame_CP8D.pdf` (Page 14), the example mentions `ASPAD00` for outputs (which only has `PADIN` in CDL/Liberty) vs Page 2 & `cp8d_pads_*.lib` listing `OTPD01..04` (`IN1` -> `PAD`) for digital CMOS outputs. For a digital RTL-to-GDS flow with Liberty/Verilog/LVS, `OTPD01`..`OTPD04` (outputs) and `SPAD00` or `IPAD00` (inputs) have full `.lib`/`.v`/`.lef`/`.cdl` views.

---

## 4. Available Pad Frames (`PadFrame_cp8d`)

All five pad frames reside in `/opt/pdks/SCL_0.8_µm_PDK/SCL_CP8D_PDK_v1/PadFrame_cp8d/Padframe_database/`.
Each frame comes with:
- Pad-ring GDS: `pad_frame_gds/frame{1..5}mmx{1..5}mm.gds` (contains `SPAD00`, `ASPAD00`, `PVDD01`, `PVSS01`, `OS_SCL_logo$1`, `metal1` VDD/GROUND perimeter rings, and `PR Boundary (28,0)`).
- Pad-ring CDL: `pad_frame_cdl/frame{1..5}mmx{1..5}mm.cdl`
- DRC/LVS verification screenshots: `report/{drc,lvs}_cp8d_report/`
- Bonding diagram & package footprint PDF: `Bonding Diagrams and Footprints.../Re_ BD _ DD review of Open Pad frame PDKs Reg_/*.pdf`

| Frame | Die Size (µm) | Core Cavity Inside Pads (µm)* | Total Pads (Package) | Signal I/O Limit | Power Pads (Fixed, Do Not Alter) | Default Pad Mix in GDS | Files Present |
|---|---|---|---|---|---|---|---|
| `frame1mmx1mm` | 1000 × 1000 | ~390.2 × 390.2 | 6 (6-Pin DIP) | **4** | 1× `PVDD01`, 1× `PVSS01` | 2 `SPAD00`, 2 `ASPAD00` | `.gds`, `.cdl`, DRC/LVS `.png`, Bonding PDF |
| `frame2mmx2mm` | 2000 × 2000 | ~1390.2 × 1390.2 | 16 (16-Pin DIP) | **12** | 2× `PVDD01`, 2× `PVSS01` | 6 `SPAD00`, 6 `ASPAD00` | `.gds`, `.cdl`, DRC/LVS `.png`, Bonding PDF |
| `frame3mmx3mm` | 3000 × 3000 | ~2390.2 × 2390.2 | 28 (28-Pin DIP) | **24** | 2× `PVDD01`, 2× `PVSS01` | 12 `SPAD00`, 12 `ASPAD00` | `.gds`, `.cdl`, DRC/LVS `.png`, Bonding PDF |
| `frame4mmx4mm` | 4000 × 4000 | ~3390.2 × 3390.2 | 40 (40-Pin DIP) | **32** | 4× `PVDD01`, 4× `PVSS01` | 16 `SPAD00`, 16 `ASPAD00` | `.gds`, `.cdl`, DRC/LVS `.png`, Bonding PDF |
| `frame5mmx5mm` | 5000 × 5000 | ~4390.2 × 4390.2 | 52 (52-Pin DIP) | **44** | 4× `PVDD01`, 4× `PVSS01` | 22 `SPAD00`, 22 `ASPAD00` | `.gds`, `.cdl`, DRC/LVS `.png`, Bonding PDF |

*\*Pad depth is `304.90 µm` on all 4 sides, leaving `(die_size - 609.8) × (die_size - 609.8) µm` inside the pad ring. Pad minimum pitch is `350 µm`; pad opening is `90 × 90 µm`.*

### Pad Frame Rules & Missing / Absent Items Noted
1. **Power Pad Rule (`Standard_Pad_Frame_CP8D.pdf`):** `PVDD01` and `PVSS01` positions and types are fixed (marked red in PDF) and **must not be altered**.
2. **No Pad-Frame `.def` Files:** The PDK supplies pad frames only as `.gds` and `.cdl` (not `.def`). Core PnR is run in OpenROAD within the inner core window (or matching die/core coordinates), and pad-frame integration + pad-to-core signal/power routing is performed in KLayout (or with pad trunks added in OpenROAD PDN + KLayout assembly, as demonstrated in sibling design `riscv16` and `Readme_0.8u_digital.txt` Section J).
3. **No Separate Seal Ring Cell:** There is **no separate seal-ring GDS/LEF cell** in `SCL_CP8D_PDK_v1`. The pad frame GDS provides the outer `metal1` GROUND ring (`0..48.7 µm`), inner `metal1` VDD ring (`214.2..304.9 µm`), and `PR Boundary (28,0)` at the die edge.
4. **Core-to-IO Margin:** `Readme_0.8u_digital.txt` Section J suggests placing the core GDS at origin `> (500, 500)` on a 5 mm frame (i.e., ≥ ~195 µm inside the `304.9 µm` pad inner edge; sibling `riscv16` used `350 µm` offset from die edge, leaving ~45 µm clearance inside `304.9 µm` pads + PDN ring). `cp8d_drc.drc` checks standard metal/well/diffusion rules across the assembled die; bonding pad metal-1/2 spacing to signal metal-1/2 is `30 µm` (Table 7A/9A).
