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
module pri_enc_8to3_core (clk,
    en,
    gs,
    rst_n,
    valid,
    d_in,
    y);
 input clk;
 input en;
 output gs;
 input rst_n;
 output valid;
 input [7:0] d_in;
 output [2:0] y;

 wire gs_b;
 wire gs_int;
 wire u_logic__00_;
 wire u_logic__01_;
 wire u_logic__02_;
 wire u_logic__03_;
 wire u_logic__04_;
 wire u_logic__05_;
 wire u_logic__06_;
 wire u_logic__07_;
 wire u_logic__08_;
 wire u_logic__09_;
 wire u_logic__10_;
 wire u_logic__11_;
 wire u_logic__12_;
 wire u_logic__13_;
 wire u_logic__14_;
 wire u_logic__15_;
 wire u_logic__16_;
 wire u_logic__17_;
 wire u_logic__18_;
 wire u_logic__19_;
 wire u_logic__20_;
 wire u_logic__21_;
 wire u_logic__22_;
 wire u_logic__23_;
 wire u_logic__24_;
 wire u_logic__25_;
 wire u_logic__26_;
 wire u_logic_en_q;
 wire u_logic_gs_next;
 wire valid_b;
 wire net1;
 wire net2;
 wire clknet_0_clk;
 wire clknet_1_0__leaf_clk;
 wire clknet_1_1__leaf_clk;
 wire [7:0] u_logic_d_in_q;
 wire [2:0] u_logic_y;
 wire [2:0] u_logic_y_next;
 wire [2:0] y_b;

 INVR04 clkbuf_0_clk (.OUT1(clknet_0_clk),
    .IN1(clk));
 INVR04 clkbuf_1_0__f_clk (.OUT1(clknet_1_0__leaf_clk),
    .IN1(clknet_0_clk));
 INVR04 clkbuf_1_1__f_clk (.OUT1(clknet_1_1__leaf_clk),
    .IN1(clknet_0_clk));
 INVR00 clkload0 (.IN1(clknet_1_0__leaf_clk));
 BUFF00 max_cap1 (.OUT1(net1),
    .IN1(net2));
 BUFF00 max_cap2 (.OUT1(net2),
    .IN1(u_logic__09_));
 INVR00 u_drv0_gs (.OUT1(gs_b),
    .IN1(gs_int));
 INVR00 u_drv0_valid (.OUT1(valid_b),
    .IN1(gs_int));
 INVR00 u_drv0_y0 (.OUT1(y_b[0]),
    .IN1(u_logic_y[0]));
 INVR00 u_drv0_y1 (.OUT1(y_b[1]),
    .IN1(u_logic_y[1]));
 INVR00 u_drv0_y2 (.OUT1(y_b[2]),
    .IN1(u_logic_y[2]));
 INVR05 u_drv1_gs (.OUT1(gs),
    .IN1(gs_b));
 INVR05 u_drv1_valid (.OUT1(valid),
    .IN1(valid_b));
 INVR05 u_drv1_y0 (.OUT1(y[0]),
    .IN1(y_b[0]));
 INVR05 u_drv1_y1 (.OUT1(y[1]),
    .IN1(y_b[1]));
 INVR05 u_drv1_y2 (.OUT1(y[2]),
    .IN1(y_b[2]));
 INVR00 u_logic__27_ (.OUT1(u_logic__00_),
    .IN1(u_logic_d_in_q[7]));
 INVR00 u_logic__28_ (.OUT1(u_logic__01_),
    .IN1(u_logic_d_in_q[6]));
 INVR00 u_logic__29_ (.OUT1(u_logic__02_),
    .IN1(u_logic_d_in_q[3]));
 INVR00 u_logic__30_ (.OUT1(u_logic__03_),
    .IN1(u_logic_d_in_q[5]));
 ORND00 u_logic__31_ (.OUT1(u_logic__04_),
    .IN1(u_logic__02_),
    .IN2(u_logic_d_in_q[4]),
    .IN3(u_logic__03_));
 NOR200 u_logic__32_ (.OUT1(u_logic__05_),
    .IN1(u_logic_d_in_q[2]),
    .IN2(u_logic_d_in_q[3]));
 NOR400 u_logic__33_ (.OUT1(u_logic__06_),
    .IN1(u_logic_d_in_q[7]),
    .IN2(u_logic_d_in_q[4]),
    .IN3(u_logic_d_in_q[5]),
    .IN4(u_logic_d_in_q[6]));
 AND300 u_logic__34_ (.OUT1(u_logic__07_),
    .IN1(u_logic_d_in_q[1]),
    .IN2(u_logic__05_),
    .IN3(u_logic__06_));
 ADNR00 u_logic__35_ (.OUT1(u_logic__08_),
    .IN1(u_logic__01_),
    .IN2(u_logic__04_),
    .IN3(u_logic__07_));
 INVR00 u_logic__36_ (.OUT1(u_logic__09_),
    .IN1(u_logic_en_q));
 ADNR00 u_logic__37_ (.OUT1(u_logic_y_next[0]),
    .IN1(u_logic__00_),
    .IN2(u_logic__08_),
    .IN3(net1));
 NOR200 u_logic__38_ (.OUT1(u_logic__10_),
    .IN1(u_logic_d_in_q[7]),
    .IN2(u_logic_d_in_q[6]));
 OR3100 u_logic__39_ (.OUT1(u_logic__11_),
    .IN1(u_logic_d_in_q[4]),
    .IN2(u_logic_d_in_q[5]),
    .IN3(u_logic__05_));
 ADNR00 u_logic__40_ (.OUT1(u_logic_y_next[1]),
    .IN1(u_logic__10_),
    .IN2(u_logic__11_),
    .IN3(net2));
 NOR201 u_logic__41_ (.OUT1(u_logic_y_next[2]),
    .IN1(net1),
    .IN2(u_logic__06_));
 NND200 u_logic__42_ (.OUT1(u_logic__12_),
    .IN1(u_logic__05_),
    .IN2(u_logic__06_));
 NOR300 u_logic__43_ (.OUT1(u_logic__13_),
    .IN1(u_logic_d_in_q[1]),
    .IN2(u_logic_d_in_q[0]),
    .IN3(u_logic__12_));
 NOR201 u_logic__44_ (.OUT1(u_logic_gs_next),
    .IN1(u_logic__09_),
    .IN2(u_logic__13_));
 DFCL11 u_logic__45_ (.Q(gs_int),
    .C(clknet_1_1__leaf_clk),
    .D(u_logic_gs_next),
    .QB(u_logic__14_),
    .CLR(rst_n));
 DFCL11 u_logic__46_ (.Q(u_logic_y[0]),
    .C(clknet_1_1__leaf_clk),
    .D(u_logic_y_next[0]),
    .QB(u_logic__15_),
    .CLR(rst_n));
 DFCL11 u_logic__47_ (.Q(u_logic_y[1]),
    .C(clknet_1_1__leaf_clk),
    .D(u_logic_y_next[1]),
    .QB(u_logic__16_),
    .CLR(rst_n));
 DFCL11 u_logic__48_ (.Q(u_logic_y[2]),
    .C(clknet_1_1__leaf_clk),
    .D(u_logic_y_next[2]),
    .QB(u_logic__17_),
    .CLR(rst_n));
 DFCL11 u_logic__49_ (.Q(u_logic_en_q),
    .C(clknet_1_0__leaf_clk),
    .D(en),
    .QB(u_logic__18_),
    .CLR(rst_n));
 DFCL11 u_logic__50_ (.Q(u_logic_d_in_q[0]),
    .C(clknet_1_0__leaf_clk),
    .D(d_in[0]),
    .QB(u_logic__19_),
    .CLR(rst_n));
 DFCL11 u_logic__51_ (.Q(u_logic_d_in_q[1]),
    .C(clknet_1_0__leaf_clk),
    .D(d_in[1]),
    .QB(u_logic__20_),
    .CLR(rst_n));
 DFCL11 u_logic__52_ (.Q(u_logic_d_in_q[2]),
    .C(clknet_1_0__leaf_clk),
    .D(d_in[2]),
    .QB(u_logic__21_),
    .CLR(rst_n));
 DFCL11 u_logic__53_ (.Q(u_logic_d_in_q[3]),
    .C(clknet_1_0__leaf_clk),
    .D(d_in[3]),
    .QB(u_logic__22_),
    .CLR(rst_n));
 DFCL11 u_logic__54_ (.Q(u_logic_d_in_q[4]),
    .C(clknet_1_1__leaf_clk),
    .D(d_in[4]),
    .QB(u_logic__23_),
    .CLR(rst_n));
 DFCL11 u_logic__55_ (.Q(u_logic_d_in_q[5]),
    .C(clknet_1_1__leaf_clk),
    .D(d_in[5]),
    .QB(u_logic__24_),
    .CLR(rst_n));
 DFCL11 u_logic__56_ (.Q(u_logic_d_in_q[6]),
    .C(clknet_1_1__leaf_clk),
    .D(d_in[6]),
    .QB(u_logic__25_),
    .CLR(rst_n));
 DFCL11 u_logic__57_ (.Q(u_logic_d_in_q[7]),
    .C(clknet_1_0__leaf_clk),
    .D(d_in[7]),
    .QB(u_logic__26_),
    .CLR(rst_n));
endmodule
