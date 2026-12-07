`timescale 1ns/1ps

// Top-level IO pad wrapper for synthesis, STA, P&R, and sign-off.
// Matches constraints/pad_map on frame3mmx3mm:
//   - 11 x SPAD00 CMOS input pads (d_in[7:0], en, clk, rst_n)
//   -  5 x OTPD02 4mA CMOS output pads (y[2:0], valid, gs)
module pri_enc_8to3 (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       en,
    input  wire [7:0] d_in,
    output wire [2:0] y,
    output wire       valid,
    output wire       gs
);

    wire       clk_core;
    wire       rst_n_core;
    wire       en_core;
    wire [7:0] d_in_core;
    wire [2:0] y_core;
    wire       valid_core;
    wire       gs_core;

    // Input Pads (SPAD00: PADIN -> OUT1)
    SPAD00 u_pad_clk    (.PADIN(clk),     .OUT1(clk_core));
    SPAD00 u_pad_rst_n  (.PADIN(rst_n),   .OUT1(rst_n_core));
    SPAD00 u_pad_en     (.PADIN(en),      .OUT1(en_core));
    SPAD00 u_pad_din_0  (.PADIN(d_in[0]), .OUT1(d_in_core[0]));
    SPAD00 u_pad_din_1  (.PADIN(d_in[1]), .OUT1(d_in_core[1]));
    SPAD00 u_pad_din_2  (.PADIN(d_in[2]), .OUT1(d_in_core[2]));
    SPAD00 u_pad_din_3  (.PADIN(d_in[3]), .OUT1(d_in_core[3]));
    SPAD00 u_pad_din_4  (.PADIN(d_in[4]), .OUT1(d_in_core[4]));
    SPAD00 u_pad_din_5  (.PADIN(d_in[5]), .OUT1(d_in_core[5]));
    SPAD00 u_pad_din_6  (.PADIN(d_in[6]), .OUT1(d_in_core[6]));
    SPAD00 u_pad_din_7  (.PADIN(d_in[7]), .OUT1(d_in_core[7]));

    // Core Instance
    pri_enc_8to3_core u_core (
        .clk   (clk_core),
        .rst_n (rst_n_core),
        .en    (en_core),
        .d_in  (d_in_core),
        .y     (y_core),
        .valid (valid_core),
        .gs    (gs_core)
    );

    // Output Pads (OTPD02: IN1 -> PAD)
    OTPD02 u_pad_y_0   (.IN1(y_core[0]),  .PAD(y[0]));
    OTPD02 u_pad_y_1   (.IN1(y_core[1]),  .PAD(y[1]));
    OTPD02 u_pad_y_2   (.IN1(y_core[2]),  .PAD(y[2]));
    OTPD02 u_pad_valid (.IN1(valid_core), .PAD(valid));
    OTPD02 u_pad_gs    (.IN1(gs_core),    .PAD(gs));

endmodule
