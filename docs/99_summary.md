# Design Summary — `pri_enc_8to3` on SCL 0.8 µm CMOS PDK (CP8D v1)

## 1. Overview
- **Top Verilog Module:** `pri_enc_8to3` | **Top GDSII Cell (Silicon Number):** `OS0345`
- **Technology / PDK:** SCL 0.8 µm Twin-Tub 2-Metal CMOS (`SCL_CP8D_PDK_v1`, 5.0 V core & I/O)
- **Function:** Registered 8:3 priority encoder with highest-set-bit priority (`d_in[7]` highest), registered inputs and outputs (2-cycle latency), synchronous enable (`en`), asynchronous active-low reset (`rst_n`), valid indicator (`valid`), and group signal (`gs`).
- **Target Clock Frequency:** 50.00 MHz (20.00 ns clock period, `±0.50 ns` clock uncertainty, 25% input/output delays = `5.00 ns`, `5.0 pF` output pad capacitive load).
- **Reproducible Flow Entrypoint:** [`scripts/run_flow`](file:///home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3/scripts/run_flow) — executed end-to-end cleanly (exit code `0`) across lint, RTL sim, frame customization, synthesis, gate sim, floorplan/PDN/placement, CTS/routing, OpenRCX extraction, 3-corner STA/SDF simulation, GDS assembly, DRC/LVS, and final GDS verification.

---

## 2. Pad Frame Selection & Pinout
- **Selected Pad Frame:** `frame3mmx3mm` (`3000.000 × 3000.000 µm`, 28-pin DIP) — detailed in [`docs/02_frame_selection.md`](file:///home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3/docs/02_frame_selection.md) and [`constraints/pad_map`](file:///home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3/constraints/pad_map).
- **Why Chosen:** `frame1mmx1mm` (4 signal slots) and `frame2mmx2mm` (12 signal slots) cannot fit the 16 required signal pads (`11` inputs + `5` outputs). `frame3mmx3mm` is the smallest frame with sufficient I/O slots (`24` signal slots: `16` used + `8` spare), while keeping the fixed PDK power pads (`2 × PVDD01` + `2 × PVSS01` on West/East) intact and isolating `clk` (`PAD17`) and `rst_n` (`PAD19`) on the North edge (separated by guard pad `PAD18`) away from the East output bank (`PAD8`–`PAD12`: `y[0..2], valid, gs` using `OTPD02` 4 mA output pads) and South/West-lower data inputs (`PAD1`–`PAD7`, `PAD24`–`PAD23` using `SPAD00` input pads).

---

## 3. Area, Utilization & Physical Metrics
- **Chip / Die Area (with pad frame):** `3000.000 × 3000.000 µm` = `9,000,000 µm²` (`9.00 mm²`), `frame3mmx3mm` inner cavity `2390.2 × 2390.2 µm`.
- **Synthesized Counts & Liberty Area (`cp8d_core_typ.lib` units):**
  - Core logic + output buffer wrapper (`pri_enc_8to3_core`): `41` cells (`13 × DFCL11`, `10 × INVR00`, `5 × INVR05`, `3 × ADNR00`, `1 × AND300`, `1 × NND200`, `2 × NOR200`, `2 × NOR201`, `1 × NOR300`, `1 × NOR400`, `1 × OR3100`, `1 × ORND00`), netlist area = `136.96`.
  - Chip top (`pri_enc_8to3`): `57` cells (`41` core + `11 × SPAD00` + `5 × OTPD02`), netlist area = `2763.88`.
- **Placed Core Block (`pri_enc_8to3_core`, offset `+330, +330 µm` inside `frame3mmx3mm`):**
  - Core sub-block die box: `(0.00, 0.00)` to `(2340.00, 2340.00) µm`
  - Core placement box: `(912.60, 988.65)` to `(1427.40, 1368.90) µm` (`132 cols × 15 rows`; alternating odd rows deleted per PDK `floorplan_cp8d.tcl` rule, leaving `8` active `CORE` rows = `104,401.44 µm²`).
  - Center M2 PDN blockage: `(1150.50, 988.65)` to `(1189.50, 1368.90) µm`.
  - Pre-CTS placed cell area (post-`repair_design`): `41,424.43 µm²` (**39.68% active-row utilization**), `0` placement violations.
  - Post-CTS active-row cell area (added `3 × INVR04` CTS buffers + `1 × INVR00` dummy load): `42,907.41 µm²` (**41.10% active-row utilization**), plus `79` filler cells (`FILLER1..FILLER6`).
  - Final `pri_enc_8to3_core` GDS instance count: `314` instances across `25` unique cell masters (incl. `FILLER*` and `VIA_*` cells).
- **Routing & Extraction ([`reports/pnr/pnr_report.txt`](file:///home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3/reports/pnr/pnr_report.txt)):**
  - Global route congestion: `1.17%` tracks used (`metal1` `1.05%`, `metal2` `1.31%`), overflow `0`, max H/V/Total congestion `0 / 0 / 0`.
  - Detailed route wirelength: `32,831 µm` (`metal1: 14,355 µm`, `metal2: 18,476 µm`), `112` detailed-route signal vias, `0` DRT DRC violations, `0` antenna violations.
  - OpenRCX extraction (`scl800.rcx.lib`): `70` nets, `203` rsegs, `203` caps, `197` coupling caps.

---

## 4. Sign-off Timing, Power & Maximum Frequency (Post-Route + SPEF)
All sign-off STA checks were executed in OpenSTA 3.1.0 with post-route SPEF back-annotation (`def/pri_enc_core.spef`), `20.00 ns` period (`50 MHz`), `±0.50 ns` uncertainty, `5.00 ns` input/output external delays (`25%`), and `5.0 pF` output pad load. Timing is **MET** at all three corners (`WNS = 0.00 ns`, `TNS = 0.00 ns`, `0` max_capacitance violations, `0` max_slew violations):

| Corner | Setup Slack (`max`) | Setup WNS / TNS | Hold Slack (`min`) | Hold TNS | Setup / Hold Skew | Total Power | Achieved `Fmax` (25% IO delay sweep) |
|---|---|---|---|---|---|---|---|
| **`typ`** | **+7.56 ns** | 0.00 / 0.00 | **+3.40 ns** | 0.00 | +0.50 / -0.51 ns | **5.80 mW** | **100.00 MHz** (`min_period = 10.00 ns`) |
| **`max`** (slow) | **+2.71 ns** | 0.00 / 0.00 | **+3.02 ns** | 0.00 | +0.50 / -0.51 ns | *-0.539 mW (see §7)* | **60.61 MHz** (`min_period = 16.50 ns`) |
| **`min`** (fast) | **+9.60 ns** | 0.00 / 0.00 | **+1.73 ns** | 0.00 | +0.50 / -0.50 ns | **10.2 mW** | **137.93 MHz** (`min_period = 7.25 ns`) |

- **Critical Setup Path (`max` corner):** `u_core/u_logic__45_/C` (`clk` -> `Q`) -> `u_drv0_gs` (`INVR00`) -> `u_drv1_gs` (`INVR05`) -> `u_pad_gs` (`OTPD02`) -> `gs` output port (`11.79 ns` arrival vs `14.50 ns` required = `+2.71 ns` slack).
- **Achievable Design `Fmax` (worst-corner limited):** **60.61 MHz** at `max` corner (`100.00 MHz` at `typ`, `137.93 MHz` at `min`).

---

## 5. Verification, DRC, LVS & GDSII Audit
- **Verilator Lint (`--lint-only -Wall`):** `0` warnings / `0` errors ([`reports/sim/verilator_lint.log`](file:///home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3/reports/sim/verilator_lint.log)).
- **Functional & Gate/SDF Simulations (525 vectors: POR + all 512 `(d_in, en)` combinations + flush + mid-operation async reset):**
  - RTL simulation (`iverilog` / `vvp`): `total_checks=525 fail_count=0 STATUS: PASS`
  - Post-synthesis gate-level sim: `total_checks=525 fail_count=0 STATUS: PASS`
  - Post-route SDF back-annotated sims (`typ`, `max`, `min` corners): `total_checks=525 fail_count=0 STATUS: PASS` at all 3 corners, `0` SDF runtime warnings.
- **KLayout Sign-off DRC (`cp8d_drc.drc`):** **0 violations** ([`reports/signoff/klayout_drc.log`](file:///home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3/reports/signoff/klayout_drc.log), [`reports/signoff/pri_enc_8to3_drc.lyrdb`](file:///home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3/reports/signoff/pri_enc_8to3_drc.lyrdb)).
- **Manual PDK Rule Check (via-over-contact, via-over-poly, metal > 25×25 µm on core/top routing):** `1199` routed vias checked -> `via-over-contact = 0`, `via-over-poly = 0`, `core/route M1 > 25x25um = 0`, `core/route M2 > 25x25um = 0`.
- **KLayout Sign-off LVS (`lvs_os_scl_cp8d.lvs` against `netlist/pri_enc_8to3.cdl`):** **Clean Match** (`INFO : Congratulations! Netlists match.`, [`reports/signoff/klayout_lvs.log`](file:///home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3/reports/signoff/klayout_lvs.log)).
- **Final GDSII Verification ([`reports/signoff/gds_verify.log`](file:///home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3/reports/signoff/gds_verify.log)):**
  - Single top cell `OS0345` (silicon number), `DBU = 0.001 µm`, die bbox `(0.000, 0.000)` to `(3000.000, 3000.000) µm`.
  - Top instances: `['frame3mmx3mm', 'pri_enc_8to3_core', 'OS0345_SN']` (hierarchy preserved).
  - Serial-number macro `OS0345_SN` ([`gds/OS0345.gds`](file:///home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3/gds/OS0345.gds)): placed in the bottom-left corner at `(64.000, 140.000)` to `(334.000, 200.000) µm` above `OS_SCL_logo$1` (`(225, 60)` to `(275, 125)` µm), clear of the outer/inner `metal1` rings (`48.7 µm` / `214.2 µm`) and `PAD1` (`x = 350.0 µm`).
  - Pad ring instances verified: `16 × SPAD00`, `5 × OTPD02`, `2 × PVDD01`, `2 × PVSS01`, `3 × ASPAD00` (spare), `1 × OS_SCL_logo$1`.
  - Perimeter `metal1` bus rings (`2` shapes), `PR Boundary (28/0)`, and `2` layer-`999/0` shapes (`OS_SCL_logo$1` + `OS0345_SN`) present; `GDS VERIFICATION: PASS`.

---

## 6. Final Delivery Package Structure
All artifacts reside under `/home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3/`:
- [`rtl/`](file:///home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3/rtl/pri_enc_8to3.v) — Synthesizable Verilog-2001 RTL (`pri_enc_8to3.v`)
- [`tb/`](file:///home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3/tb/tb_pri_enc_8to3.v) — Self-checking 525-check testbench (`tb_pri_enc_8to3.v`)
- [`constraints/`](file:///home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3/constraints/) — `pri_enc.sdc`, `pri_enc_core.sdc`, `pad_map`
- [`netlist/`](file:///home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3/netlist/) — `pri_enc_syn.v`, `pri_enc_core_syn.v`, `pri_enc_logic_syn.v`, `pri_enc_pnr.v`, `pri_enc_core_pnr*.v`, `pri_enc_8to3.cdl`, `pri_enc_core_pnr.cdl`
- [`sdf/`](file:///home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3/sdf/) — `pri_enc_8to3_typ.sdf`, `pri_enc_8to3_max.sdf`, `pri_enc_8to3_min.sdf`
- [`def/`](file:///home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3/def/) — `01_floorplan.def` .. `05_routed.odb`, `pri_enc_core.def`, `pri_enc_core.spef`
- [`gds/`](file:///home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3/gds/) — Final chip GDS [`pri_enc_8to3.gds`](file:///home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3/gds/pri_enc_8to3.gds), `pri_enc_core.gds`, `OS0345.gds`, `frame3mmx3mm_pri_enc.gds`, `frame3mmx3mm_pri_enc.cdl`, `frame3mmx3mm_pins.json`
- [`reports/`](file:///home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3/reports/) — `sim/`, `syn/`, `pnr/`, `sta/`, `signoff/`
- [`docs/`](file:///home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3/docs/) — `00_env_report.md`, `01_spec.md`, `02_frame_selection.md`, `99_summary.md`
- [`scripts/`](file:///home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3/scripts/) — Master script [`run_flow`](file:///home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3/scripts/run_flow) and supporting Tcl/Python scripts

---

## 7. Open Issues & PDK Caveats
1. **No Standalone Seal-Ring Cell in `SCL_CP8D_PDK_v1`:** None of the provided CP8D pad frames include a dedicated seal-ring macro cell; perimeter integrity is provided by the frame's `metal1` perimeter power/ground buses (`2` shapes) and `PR Boundary (28/0)` as supplied in `frame3mmx3mm`. Foundry-specific seal rings (if required beyond the standard pad frame) must be added at tape-out.
2. **Slow (`max`) Corner Pad Power Model (`cp8d_pads_max.lib`):** At the `max` corner, OpenSTA reports negative `Pad` internal power (`-4.15 mW`), causing total chip power to print `-0.539 mW` in [`reports/sta/pnr_sta_max.rpt`](file:///home/echiphub/OpenLane/designs/project_scl_cp8d/pri_enc_8to3/reports/sta/pnr_sta_max.rpt), due to negative internal-power LUT entries in the PDK `cp8d_pads_max.lib` file (`typ = 5.80 mW` and `min = 10.2 mW` are well-behaved).
3. **PDK Verilog Primitive Implicit-Wire Warnings:** `cp8d.v` emits `implicit definition of wire` compiler warnings under `iverilog -Wall` inside PDK cell models (zero errors; zero warnings in user RTL `rtl/pri_enc_8to3.v` or Verilator lint).
