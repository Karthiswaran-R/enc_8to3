module pri_enc_8to3_core (clk,
    en,
    gs,
    rst_n,
    valid,
    VDD,
    GROUND,
    d_in,
    y);
 input clk;
 input en;
 output gs;
 input rst_n;
 output valid;
 inout VDD;
 inout GROUND;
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

 FILLER6 FILLER0_0 ();
 FILLER4 FILLER0_126 ();
 FILLER5 FILLER0_130 ();
 FILLER5 FILLER0_23 ();
 FILLER6 FILLER0_25 ();
 FILLER3 FILLER0_48 ();
 FILLER4 FILLER0_56 ();
 FILLER6 FILLER0_60 ();
 FILLER6 FILLER0_71 ();
 FILLER4 FILLER0_94 ();
 FILLER5 FILLER0_98 ();
 FILLER4 FILLER10_0 ();
 FILLER5 FILLER10_116 ();
 FILLER4 FILLER10_125 ();
 FILLER5 FILLER10_129 ();
 FILLER6 FILLER10_131 ();
 FILLER2 FILLER10_29 ();
 FILLER5 FILLER10_4 ();
 FILLER3 FILLER10_45 ();
 FILLER5 FILLER10_53 ();
 FILLER6 FILLER10_55 ();
 FILLER6 FILLER10_6 ();
 FILLER6 FILLER10_60 ();
 FILLER3 FILLER10_71 ();
 FILLER4 FILLER10_79 ();
 FILLER4 FILLER10_87 ();
 FILLER5 FILLER10_91 ();
 FILLER6 FILLER10_93 ();
 FILLER1 FILLER12_0 ();
 FILLER4 FILLER12_104 ();
 FILLER5 FILLER12_108 ();
 FILLER5 FILLER12_116 ();
 FILLER4 FILLER12_126 ();
 FILLER5 FILLER12_130 ();
 FILLER2 FILLER12_32 ();
 FILLER3 FILLER12_48 ();
 FILLER4 FILLER12_56 ();
 FILLER6 FILLER12_60 ();
 FILLER5 FILLER12_71 ();
 FILLER6 FILLER12_73 ();
 FILLER3 FILLER12_96 ();
 FILLER1 FILLER14_0 ();
 FILLER2 FILLER14_103 ();
 FILLER3 FILLER14_119 ();
 FILLER4 FILLER14_127 ();
 FILLER6 FILLER14_131 ();
 FILLER2 FILLER14_32 ();
 FILLER3 FILLER14_48 ();
 FILLER4 FILLER14_56 ();
 FILLER6 FILLER14_60 ();
 FILLER1 FILLER14_71 ();
 FILLER1 FILLER2_0 ();
 FILLER6 FILLER2_103 ();
 FILLER4 FILLER2_126 ();
 FILLER5 FILLER2_130 ();
 FILLER3 FILLER2_32 ();
 FILLER4 FILLER2_44 ();
 FILLER6 FILLER2_60 ();
 FILLER1 FILLER2_71 ();
 FILLER6 FILLER4_0 ();
 FILLER4 FILLER4_125 ();
 FILLER5 FILLER4_129 ();
 FILLER6 FILLER4_131 ();
 FILLER5 FILLER4_23 ();
 FILLER4 FILLER4_54 ();
 FILLER5 FILLER4_58 ();
 FILLER6 FILLER4_60 ();
 FILLER6 FILLER4_82 ();
 FILLER5 FILLER4_98 ();
 FILLER1 FILLER6_0 ();
 FILLER3 FILLER6_106 ();
 FILLER4 FILLER6_114 ();
 FILLER3 FILLER6_122 ();
 FILLER5 FILLER6_130 ();
 FILLER3 FILLER6_32 ();
 FILLER4 FILLER6_40 ();
 FILLER5 FILLER6_44 ();
 FILLER6 FILLER6_49 ();
 FILLER5 FILLER6_58 ();
 FILLER6 FILLER6_60 ();
 FILLER4 FILLER6_74 ();
 FILLER6 FILLER6_78 ();
 FILLER2 FILLER6_90 ();
 FILLER4 FILLER8_0 ();
 FILLER6 FILLER8_100 ();
 FILLER4 FILLER8_126 ();
 FILLER5 FILLER8_130 ();
 FILLER3 FILLER8_27 ();
 FILLER6 FILLER8_35 ();
 FILLER6 FILLER8_4 ();
 FILLER3 FILLER8_53 ();
 FILLER5 FILLER8_78 ();
 FILLER6 FILLER8_80 ();
 FILLER3 FILLER8_88 ();
 FILLER4 FILLER8_96 ();
 INVR04 clkbuf_0_clk (.GROUND(GROUND),
    .OUT1(clknet_0_clk),
    .IN1(clk),
    .VDD(VDD));
 INVR04 clkbuf_1_0__f_clk (.GROUND(GROUND),
    .OUT1(clknet_1_0__leaf_clk),
    .IN1(clknet_0_clk),
    .VDD(VDD));
 INVR04 clkbuf_1_1__f_clk (.GROUND(GROUND),
    .OUT1(clknet_1_1__leaf_clk),
    .IN1(clknet_0_clk),
    .VDD(VDD));
 INVR00 clkload0 (.GROUND(GROUND),
    .IN1(clknet_1_0__leaf_clk),
    .VDD(VDD),
    .OUT1(__nc_clkload0));
 BUFF00 max_cap1 (.GROUND(GROUND),
    .OUT1(net1),
    .IN1(net2),
    .VDD(VDD));
 BUFF00 max_cap2 (.GROUND(GROUND),
    .OUT1(net2),
    .IN1(u_logic__09_),
    .VDD(VDD));
 INVR00 u_drv0_gs (.GROUND(GROUND),
    .OUT1(gs_b),
    .IN1(gs_int),
    .VDD(VDD));
 INVR00 u_drv0_valid (.GROUND(GROUND),
    .OUT1(valid_b),
    .IN1(gs_int),
    .VDD(VDD));
 INVR00 u_drv0_y0 (.GROUND(GROUND),
    .OUT1(y_b[0]),
    .IN1(u_logic_y[0]),
    .VDD(VDD));
 INVR00 u_drv0_y1 (.GROUND(GROUND),
    .OUT1(y_b[1]),
    .IN1(u_logic_y[1]),
    .VDD(VDD));
 INVR00 u_drv0_y2 (.GROUND(GROUND),
    .OUT1(y_b[2]),
    .IN1(u_logic_y[2]),
    .VDD(VDD));
 INVR05 u_drv1_gs (.GROUND(GROUND),
    .OUT1(gs),
    .IN1(gs_b),
    .VDD(VDD));
 INVR05 u_drv1_valid (.GROUND(GROUND),
    .OUT1(valid),
    .IN1(valid_b),
    .VDD(VDD));
 INVR05 u_drv1_y0 (.GROUND(GROUND),
    .OUT1(y[0]),
    .IN1(y_b[0]),
    .VDD(VDD));
 INVR05 u_drv1_y1 (.GROUND(GROUND),
    .OUT1(y[1]),
    .IN1(y_b[1]),
    .VDD(VDD));
 INVR05 u_drv1_y2 (.GROUND(GROUND),
    .OUT1(y[2]),
    .IN1(y_b[2]),
    .VDD(VDD));
 INVR00 u_logic__27_ (.GROUND(GROUND),
    .OUT1(u_logic__00_),
    .IN1(u_logic_d_in_q[7]),
    .VDD(VDD));
 INVR00 u_logic__28_ (.GROUND(GROUND),
    .OUT1(u_logic__01_),
    .IN1(u_logic_d_in_q[6]),
    .VDD(VDD));
 INVR00 u_logic__29_ (.GROUND(GROUND),
    .OUT1(u_logic__02_),
    .IN1(u_logic_d_in_q[3]),
    .VDD(VDD));
 INVR00 u_logic__30_ (.GROUND(GROUND),
    .OUT1(u_logic__03_),
    .IN1(u_logic_d_in_q[5]),
    .VDD(VDD));
 ORND00 u_logic__31_ (.GROUND(GROUND),
    .OUT1(u_logic__04_),
    .IN1(u_logic__02_),
    .IN2(u_logic_d_in_q[4]),
    .IN3(u_logic__03_),
    .VDD(VDD));
 NOR200 u_logic__32_ (.GROUND(GROUND),
    .OUT1(u_logic__05_),
    .IN1(u_logic_d_in_q[2]),
    .IN2(u_logic_d_in_q[3]),
    .VDD(VDD));
 NOR400 u_logic__33_ (.GROUND(GROUND),
    .OUT1(u_logic__06_),
    .IN1(u_logic_d_in_q[7]),
    .IN2(u_logic_d_in_q[4]),
    .IN3(u_logic_d_in_q[5]),
    .IN4(u_logic_d_in_q[6]),
    .VDD(VDD));
 AND300 u_logic__34_ (.GROUND(GROUND),
    .OUT1(u_logic__07_),
    .IN1(u_logic_d_in_q[1]),
    .IN2(u_logic__05_),
    .IN3(u_logic__06_),
    .VDD(VDD));
 ADNR00 u_logic__35_ (.GROUND(GROUND),
    .OUT1(u_logic__08_),
    .IN1(u_logic__01_),
    .IN2(u_logic__04_),
    .IN3(u_logic__07_),
    .VDD(VDD));
 INVR00 u_logic__36_ (.GROUND(GROUND),
    .OUT1(u_logic__09_),
    .IN1(u_logic_en_q),
    .VDD(VDD));
 ADNR00 u_logic__37_ (.GROUND(GROUND),
    .OUT1(u_logic_y_next[0]),
    .IN1(u_logic__00_),
    .IN2(u_logic__08_),
    .IN3(net1),
    .VDD(VDD));
 NOR200 u_logic__38_ (.GROUND(GROUND),
    .OUT1(u_logic__10_),
    .IN1(u_logic_d_in_q[7]),
    .IN2(u_logic_d_in_q[6]),
    .VDD(VDD));
 OR3100 u_logic__39_ (.GROUND(GROUND),
    .OUT1(u_logic__11_),
    .IN1(u_logic_d_in_q[4]),
    .IN2(u_logic_d_in_q[5]),
    .IN3(u_logic__05_),
    .VDD(VDD));
 ADNR00 u_logic__40_ (.GROUND(GROUND),
    .OUT1(u_logic_y_next[1]),
    .IN1(u_logic__10_),
    .IN2(u_logic__11_),
    .IN3(net2),
    .VDD(VDD));
 NOR201 u_logic__41_ (.GROUND(GROUND),
    .OUT1(u_logic_y_next[2]),
    .IN1(net1),
    .IN2(u_logic__06_),
    .VDD(VDD));
 NND200 u_logic__42_ (.GROUND(GROUND),
    .OUT1(u_logic__12_),
    .IN1(u_logic__05_),
    .IN2(u_logic__06_),
    .VDD(VDD));
 NOR300 u_logic__43_ (.GROUND(GROUND),
    .OUT1(u_logic__13_),
    .IN1(u_logic_d_in_q[1]),
    .IN2(u_logic_d_in_q[0]),
    .IN3(u_logic__12_),
    .VDD(VDD));
 NOR201 u_logic__44_ (.GROUND(GROUND),
    .OUT1(u_logic_gs_next),
    .IN1(u_logic__09_),
    .IN2(u_logic__13_),
    .VDD(VDD));
 DFCL11 u_logic__45_ (.Q(gs_int),
    .GROUND(GROUND),
    .C(clknet_1_1__leaf_clk),
    .D(u_logic_gs_next),
    .QB(u_logic__14_),
    .CLR(rst_n),
    .VDD(VDD));
 DFCL11 u_logic__46_ (.Q(u_logic_y[0]),
    .GROUND(GROUND),
    .C(clknet_1_1__leaf_clk),
    .D(u_logic_y_next[0]),
    .QB(u_logic__15_),
    .CLR(rst_n),
    .VDD(VDD));
 DFCL11 u_logic__47_ (.Q(u_logic_y[1]),
    .GROUND(GROUND),
    .C(clknet_1_1__leaf_clk),
    .D(u_logic_y_next[1]),
    .QB(u_logic__16_),
    .CLR(rst_n),
    .VDD(VDD));
 DFCL11 u_logic__48_ (.Q(u_logic_y[2]),
    .GROUND(GROUND),
    .C(clknet_1_1__leaf_clk),
    .D(u_logic_y_next[2]),
    .QB(u_logic__17_),
    .CLR(rst_n),
    .VDD(VDD));
 DFCL11 u_logic__49_ (.Q(u_logic_en_q),
    .GROUND(GROUND),
    .C(clknet_1_0__leaf_clk),
    .D(en),
    .QB(u_logic__18_),
    .CLR(rst_n),
    .VDD(VDD));
 DFCL11 u_logic__50_ (.Q(u_logic_d_in_q[0]),
    .GROUND(GROUND),
    .C(clknet_1_0__leaf_clk),
    .D(d_in[0]),
    .QB(u_logic__19_),
    .CLR(rst_n),
    .VDD(VDD));
 DFCL11 u_logic__51_ (.Q(u_logic_d_in_q[1]),
    .GROUND(GROUND),
    .C(clknet_1_0__leaf_clk),
    .D(d_in[1]),
    .QB(u_logic__20_),
    .CLR(rst_n),
    .VDD(VDD));
 DFCL11 u_logic__52_ (.Q(u_logic_d_in_q[2]),
    .GROUND(GROUND),
    .C(clknet_1_0__leaf_clk),
    .D(d_in[2]),
    .QB(u_logic__21_),
    .CLR(rst_n),
    .VDD(VDD));
 DFCL11 u_logic__53_ (.Q(u_logic_d_in_q[3]),
    .GROUND(GROUND),
    .C(clknet_1_0__leaf_clk),
    .D(d_in[3]),
    .QB(u_logic__22_),
    .CLR(rst_n),
    .VDD(VDD));
 DFCL11 u_logic__54_ (.Q(u_logic_d_in_q[4]),
    .GROUND(GROUND),
    .C(clknet_1_1__leaf_clk),
    .D(d_in[4]),
    .QB(u_logic__23_),
    .CLR(rst_n),
    .VDD(VDD));
 DFCL11 u_logic__55_ (.Q(u_logic_d_in_q[5]),
    .GROUND(GROUND),
    .C(clknet_1_1__leaf_clk),
    .D(d_in[5]),
    .QB(u_logic__24_),
    .CLR(rst_n),
    .VDD(VDD));
 DFCL11 u_logic__56_ (.Q(u_logic_d_in_q[6]),
    .GROUND(GROUND),
    .C(clknet_1_1__leaf_clk),
    .D(d_in[6]),
    .QB(u_logic__25_),
    .CLR(rst_n),
    .VDD(VDD));
 DFCL11 u_logic__57_ (.Q(u_logic_d_in_q[7]),
    .GROUND(GROUND),
    .C(clknet_1_0__leaf_clk),
    .D(d_in[7]),
    .QB(u_logic__26_),
    .CLR(rst_n),
    .VDD(VDD));
endmodule
