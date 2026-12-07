`timescale 1ns/1ps

// Output driver buffer stage for pri_enc_8to3_core:
// INVR00 -> INVR05 (max_cap 0.348 pF) cleanly drives OTPD02/IN1 + pad trace.
module pri_enc_8to3_core (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       en,
    input  wire [7:0] d_in,
    output wire [2:0] y,
    output wire       valid,
    output wire       gs
);

    wire [2:0] y_int;
    wire       valid_int;
    wire       gs_int;
    wire [2:0] y_b;
    wire       valid_b;
    wire       gs_b;

    pri_enc_8to3_logic u_logic (
        .clk   (clk),
        .rst_n (rst_n),
        .en    (en),
        .d_in  (d_in),
        .y     (y_int),
        .valid (valid_int),
        .gs    (gs_int)
    );

    INVR00 u_drv0_y0    (.IN1(y_int[0]),  .OUT1(y_b[0]));
    INVR05 u_drv1_y0    (.IN1(y_b[0]),    .OUT1(y[0]));

    INVR00 u_drv0_y1    (.IN1(y_int[1]),  .OUT1(y_b[1]));
    INVR05 u_drv1_y1    (.IN1(y_b[1]),    .OUT1(y[1]));

    INVR00 u_drv0_y2    (.IN1(y_int[2]),  .OUT1(y_b[2]));
    INVR05 u_drv1_y2    (.IN1(y_b[2]),    .OUT1(y[2]));

    INVR00 u_drv0_valid (.IN1(valid_int), .OUT1(valid_b));
    INVR05 u_drv1_valid (.IN1(valid_b),   .OUT1(valid));

    INVR00 u_drv0_gs    (.IN1(gs_int),    .OUT1(gs_b));
    INVR05 u_drv1_gs    (.IN1(gs_b),      .OUT1(gs));

endmodule
