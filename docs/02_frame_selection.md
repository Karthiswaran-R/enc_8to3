# STEP 3: Pad Frame Selection & Pin-to-Pad Mapping

## 1. Pad Count Breakdown

### 1.1 Signal Pads Required (`pri_enc_8to3`)
| Signal Group | Port(s) | Direction | Pad Count | Recommended Pad Cell |
|---|---|---|---|---|
| Data Inputs | `d_in[7:0]` | Input | 8 | `SPAD00` (CMOS Input Pad) |
| Control Input | `en` | Input | 1 | `SPAD00` (CMOS Input Pad) |
| Clock | `clk` | Input | 1 | `SPAD00` (CMOS Input Pad) |
| Async Reset | `rst_n` | Input | 1 | `SPAD00` (CMOS Input Pad) |
| Encoded Output | `y[2:0]` | Output | 3 | `OTPD02` (CMOS 4 mA Output Pad) |
| Valid Flag | `valid` | Output | 1 | `OTPD02` (CMOS 4 mA Output Pad) |
| Group Signal | `gs` | Output | 1 | `OTPD02` (CMOS 4 mA Output Pad) |
| **Total Signal Pads** | — | **11 In + 5 Out** | **16** | — |

### 1.2 Power & Ground Pads (Per SCL PDK Fixed Rules)
Per [Standard_Pad_Frame_CP8D.pdf](file:///opt/pdks/SCL_0.8_%C2%B5m_PDK/SCL_CP8D_PDK_v1/PadFrame_cp8d/Standard_Pad_Frame_CP8D.pdf), `PVDD01` (5 V) and `PVSS01` (GROUND) positions and types are fixed in each pad frame and must not be altered:
- `1mmx1mm`: 1× `PVDD01` + 1× `PVSS01` (2 power pads)
- `2mmx2mm`: 2× `PVDD01` + 2× `PVSS01` (4 power pads)
- `3mmx3mm`: 2× `PVDD01` + 2× `PVSS01` (4 power pads)
- `4mmx4mm`: 4× `PVDD01` + 4× `PVSS01` (8 power pads)
- `5mmx5mm`: 4× `PVDD01` + 4× `PVSS01` (8 power pads)

---

## 2. Core Area & Utilization Estimate

From trial Yosys synthesis against `cp8d_core_typ.lib` and physical cell dimensions in `core_cp8d.lef` (`SITE CORE`: `3.9 µm × 32.35 µm`, alternating rows deleted per `floorplan_cp8d.tcl`):
- **Estimated Synthesized Cell Count:** ~31 cells (13× `DFCL11` flip-flops + 18 combinational gates)
- **Estimated Standard-Cell Silicon Area:** ~36,000 µm² (~0.036 mm²)
- **Target Core Sub-Block Utilization (Step 5):** 40–50% within a dedicated core placement box (~320–450 µm square, accounting for alternating-row deletion in `floorplan_cp8d.tcl` which halves active row density) centered inside the selected pad frame's inner cavity.

---

## 3. Pad Frame Evaluation Table

| Frame | Die Size (µm) | Package | Power Pads | Signal I/O Slots Available | Inner Core Cavity (µm) | Cavity Area (µm²) | Full-Cavity Cell Utilization | Margin (Spare I/O Slots) | Fit / No-Fit |
|---|---|---|---|---|---|---|---|---|---|
| `frame1mmx1mm` | 1000 × 1000 | 6-Pin DIP | 2 (1 VDD, 1 VSS) | 4 | 390.2 × 390.2 | 152,256 | ~23.6% | -12 (short 12 I/Os) | **NO-FIT** (I/O limited) |
| `frame2mmx2mm` | 2000 × 2000 | 16-Pin DIP | 4 (2 VDD, 2 VSS) | 12 | 1390.2 × 1390.2 | 1,932,656 | ~1.9% | -4 (short 4 I/Os) | **NO-FIT** (I/O limited) |
| **`frame3mmx3mm`** | **3000 × 3000** | **28-Pin DIP** | **4 (2 VDD, 2 VSS)** | **24** | **2390.2 × 2390.2** | **5,712,956** | **~0.6%** | **+8 spare slots** | **FIT (Selected)** |
| `frame4mmx4mm` | 4000 × 4000 | 40-Pin DIP | 8 (4 VDD, 4 VSS) | 32 | 3390.2 × 3390.2 | 11,493,456 | ~0.3% | +16 spare slots | FIT (oversized) |
| `frame5mmx5mm` | 5000 × 5000 | 52-Pin DIP | 8 (4 VDD, 4 VSS) | 44 | 4390.2 × 4390.2 | 19,273,856 | ~0.2% | +28 spare slots | FIT (oversized) |

---

## 4. Selected Frame & Justification

**Selected Pad Frame:** `frame3mmx3mm` (`3000 µm × 3000 µm`, 28-pin DIP)

**Justification:**
1. **Smallest Fitting Frame:** Both `1mmx1mm` (4 I/O slots) and `2mmx2mm` (12 I/O slots) cannot accommodate the 16 required signal pads. `frame3mmx3mm` is the smallest pad frame that fits (24 signal slots ≥ 16 required).
2. **Clean Pin Ordering & Isolation:** With 24 signal slots (16 used + 8 spare), all 5 outputs (`y[2:0]`, `valid`, `gs`) fit cleanly on the **East** edge (`PAD8`–`PAD12`), data/enable inputs (`d_in[7:0]`, `en`) sit on the **South** and **West-lower** edges (`PAD1`–`PAD7`, `PAD24`–`PAD23`), and `clk` (`PAD17`) and `rst_n` (`PAD19`) sit on dedicated pads on the **North-West** edge separated by an unused guard slot (`PAD18`), well isolated from switching outputs on East.
3. **Power Integrity:** Retains both `PVDD01` and both `PVSS01` fixed power pads (West and East edges) untouched per PDK rules.
4. **Core Margin:** The 2390.2 × 2390.2 µm inner cavity easily accommodates a 40–50% utilization core block with > 500 µm core-to-IO clearance (well above the 30 µm pad metal clearance rule).

---

## 5. Pin-to-Pad Mapping Summary (`constraints/pad_map`)

| Side | Frame Slot | Default Cell | Assigned Cell | Signal / Net | Coordinates (µm, bbox) | Notes |
|---|---|---|---|---|---|---|
| South | `PAD1` | `ASPAD00` | `SPAD00` | `d_in[0]` | (350.00, 0.00)–(549.90, 304.90) | Input |
| South | `PAD2` | `SPAD00` | `SPAD00` | `d_in[1]` | (700.00, 0.00)–(899.90, 304.90) | Input |
| South | `PAD3` | `ASPAD00` | `SPAD00` | `d_in[2]` | (1050.00, 0.00)–(1249.90, 304.90) | Input |
| South | `PAD4` | `SPAD00` | `SPAD00` | `d_in[3]` | (1400.00, 0.00)–(1599.90, 304.90) | Input |
| South | `PAD5` | `ASPAD00` | `SPAD00` | `d_in[4]` | (1750.00, 0.00)–(1949.90, 304.90) | Input |
| South | `PAD6` | `SPAD00` | `SPAD00` | `d_in[5]` | (2100.00, 0.00)–(2299.90, 304.90) | Input |
| South | `PAD7` | `ASPAD00` | `SPAD00` | `d_in[6]` | (2450.00, 0.00)–(2649.90, 304.90) | Input |
| East | `PAD8` | `SPAD00` | `OTPD02` | `y[0]` | (2695.10, 350.00)–(3000.00, 549.90) | Output (4 mA) |
| East | `PAD9` | `ASPAD00` | `OTPD02` | `y[1]` | (2695.10, 700.00)–(3000.00, 899.90) | Output (4 mA) |
| East | `PVSS01_E` | `PVSS01` | `PVSS01` | `GROUND` | (2695.10, 1050.00)–(3000.00, 1201.20) | **Fixed Power** |
| East | `PAD10` | `SPAD00` | `OTPD02` | `y[2]` | (2695.10, 1400.00)–(3000.00, 1599.90) | Output (4 mA) |
| East | `PVDD01_E` | `PVDD01` | `PVDD01` | `VDD` | (2695.10, 1750.00)–(3000.00, 1901.20) | **Fixed Power** |
| East | `PAD11` | `ASPAD00` | `OTPD02` | `valid` | (2695.10, 2106.85)–(3000.00, 2306.75) | Output (4 mA) |
| East | `PAD12` | `SPAD00` | `OTPD02` | `gs` | (2695.10, 2456.85)–(3000.00, 2656.75) | Output (4 mA) |
| North | `PAD13` | `ASPAD00` | `ASPAD00` | `NC` | (2450.00, 2695.10)–(2649.90, 3000.00) | Spare |
| North | `PAD14` | `SPAD00` | `SPAD00` | `NC` | (2100.00, 2695.10)–(2299.90, 3000.00) | Spare |
| North | `PAD15` | `ASPAD00` | `ASPAD00` | `NC` | (1750.00, 2695.10)–(1949.90, 3000.00) | Spare |
| North | `PAD16` | `SPAD00` | `SPAD00` | `NC` | (1400.00, 2695.10)–(1599.90, 3000.00) | Spare |
| North | `PAD17` | `ASPAD00` | `SPAD00` | `clk` | (1050.00, 2695.10)–(1249.90, 3000.00) | Clock Input |
| North | `PAD18` | `SPAD00` | `SPAD00` | `NC` | (700.00, 2695.10)–(899.90, 3000.00) | Guard / Spare |
| North | `PAD19` | `ASPAD00` | `SPAD00` | `rst_n` | (350.00, 2695.10)–(549.90, 3000.00) | Async Reset Input |
| West | `PAD20` | `SPAD00` | `SPAD00` | `NC` | (0.00, 2456.85)–(304.90, 2656.75) | Spare |
| West | `PAD21` | `ASPAD00` | `ASPAD00` | `NC` | (0.00, 2106.85)–(304.90, 2306.75) | Spare |
| West | `PVSS01_W` | `PVSS01` | `PVSS01` | `GROUND` | (0.00, 1750.00)–(304.90, 1901.20) | **Fixed Power** |
| West | `PAD22` | `SPAD00` | `SPAD00` | `NC` | (0.00, 1400.00)–(304.90, 1599.90) | Spare |
| West | `PVDD01_W` | `PVDD01` | `PVDD01` | `VDD` | (0.00, 1050.00)–(304.90, 1201.20) | **Fixed Power** |
| West | `PAD23` | `ASPAD00` | `SPAD00` | `en` | (0.00, 700.00)–(304.90, 899.90) | Enable Input |
| West | `PAD24` | `SPAD00` | `SPAD00` | `d_in[7]` | (0.00, 350.00)–(304.90, 549.90) | Input |
