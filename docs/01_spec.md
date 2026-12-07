# STEP 1: Design Specification — `pri_enc_8to3`

## 1. Overview
`pri_enc_8to3` is an 8-to-3 registered priority encoder implemented on the **SCL 0.8 µm CMOS PDK (`CP8D v1`, 5 V, 2-metal)**. Both inputs and outputs are registered in a single clock domain with an asynchronous active-low reset, resulting in a deterministic **2-clock-cycle** input-to-output latency.

---

## 2. Port Interface

| Port Name | Direction | Width | Polarity / Type | Description |
|---|---|---|---|---|
| `clk` | Input | 1 | Rising-edge | System clock (single clock domain) |
| `rst_n` | Input | 1 | Active-low async | Asynchronous active-low reset |
| `en` | Input | 1 | Active-high | Encoder enable |
| `d_in` | Input | 8 | Active-high | 8-bit priority request vector (`d_in[7]` highest, `d_in[0]` lowest) |
| `y` | Output | 3 | Active-high | Binary index (`0..7`) of highest set bit in `d_in` (`000` if disabled or `d_in == 0`) |
| `valid` | Output | 1 | Active-high | Output valid indicator (`1` when `en == 1` and `d_in != 8'h00`, else `0`) |
| `gs` | Output | 1 | Active-high | Group signal (`1` when `en == 1` and `d_in != 8'h00`, else `0`) |

**Total Signal Pins:** 11 inputs + 5 outputs = **16 signal pins** (plus `VDD` and `GROUND` power pads).

---

## 3. Functional Specification

### 3.1 Pipeline & Latency (2 Cycles)
1. **Stage 1 (Input Register):** On `posedge clk` (when `rst_n == 1`), `d_in_q <= d_in` and `en_q <= en`.
2. **Combinational Logic:** Priority encode `(en_q, d_in_q)` to `(y_next, valid_next, gs_next)`.
3. **Stage 2 (Output Register):** On the subsequent `posedge clk` (when `rst_n == 1`), `y <= y_next`, `valid <= valid_next`, `gs <= gs_next`.
4. **Asynchronous Reset:** Whenever `rst_n == 0`, all internal and output registers asynchronously clear to zero (`d_in_q = 8'h00`, `en_q = 1'b0`, `y = 3'b000`, `valid = 1'b0`, `gs = 1'b0`).

### 3.2 Truth Table (Evaluated on Registered Inputs `en_q`, `d_in_q`)

| `en_q` | `d_in_q[7:0]` | `y[2:0]` | `valid` | `gs` | Notes |
|---|---|---|---|---|---|
| `0` | `8'bxxxx_xxxx` | `3'b000` | `0` | `0` | Disabled |
| `1` | `8'b0000_0000` | `3'b000` | `0` | `0` | No request active |
| `1` | `8'b0000_0001` | `3'b000` | `1` | `1` | Bit 0 wins |
| `1` | `8'b0000_001x` | `3'b001` | `1` | `1` | Bit 1 wins |
| `1` | `8'b0000_01xx` | `3'b010` | `1` | `1` | Bit 2 wins |
| `1` | `8'b0000_1xxx` | `3'b011` | `1` | `1` | Bit 3 wins |
| `1` | `8'b0001_xxxx` | `3'b100` | `1` | `1` | Bit 4 wins |
| `1` | `8'b001x_xxxx` | `3'b101` | `1` | `1` | Bit 5 wins |
| `1` | `8'b01xx_xxxx` | `3'b110` | `1` | `1` | Bit 6 wins |
| `1` | `8'b1xxx_xxxx` | `3'b111` | `1` | `1` | Bit 7 wins |

---

## 4. Target Technology, Clocking, and Sign-off Goals

- **Technology:** SCL 0.8 µm CMOS (`CP8D v1`), nominal `VDD = 5.0 V`, `GROUND = 0.0 V`, 2-metal routing (`metal1`, `metal2`).
- **Primary Clock Target:** `50 MHz` (`20.0 ns` period).
- **Secondary Metric:** Characterize and report the maximum achievable frequency (`fmax`) at sign-off corners (`typ`: 5.0 V / 27 °C, `max`: 4.5 V / 85 °C, `min`: 5.5 V / -20 °C).
- **Timing Sign-off:** Zero setup and hold violations (`WNS >= 0`, `TNS >= 0`) across all corners with extracted RC parasitics.
- **Physical Sign-off:** Clean KLayout DRC (`cp8d_drc.drc`) and LVS (`lvs_os_scl_cp8d.lvs`) inside a selected standard CP8D pad frame.
