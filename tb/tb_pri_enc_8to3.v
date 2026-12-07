`timescale 1ns/1ps

module tb_pri_enc_8to3;

    localparam CLK_PERIOD = 20.0; // 50 MHz

    reg        clk;
    reg        rst_n;
    reg        en;
    reg  [7:0] d_in;
    wire [2:0] y;
    wire       valid;
    wire       gs;

    // 2-stage golden reference pipeline
    reg        ref_en_s1;
    reg  [7:0] ref_din_s1;
    reg  [2:0] ref_y_s2;
    reg        ref_valid_s2;
    reg        ref_gs_s2;

    integer    total_checks;
    integer    fail_count;
    integer    vec_idx;

    // DUT instantiation (works for RTL, core gate-level, or pad-wrapped top if ports match)
    pri_enc_8to3 dut (
        .clk   (clk),
        .rst_n (rst_n),
        .en    (en),
        .d_in  (d_in),
        .y     (y),
        .valid (valid),
        .gs    (gs)
    );

`ifdef SDF_FILE
    initial begin
        $sdf_annotate(`SDF_FILE, dut);
    end
`endif

    // Clock generation (50 MHz)
    initial begin
        clk = 1'b0;
        forever #(CLK_PERIOD / 2.0) clk = ~clk;
    end

    // VCD waveform dump
    initial begin
`ifndef NO_VCD
        $dumpfile("tb_pri_enc_8to3.vcd");
        $dumpvars(0, tb_pri_enc_8to3);
`endif
    end

    // Golden reference combinational encoder function
    function [4:0] ref_encode;
        input       f_en;
        input [7:0] f_din;
        reg   [2:0] f_y;
        reg         f_v;
        reg         f_gs;
        begin
            f_y  = 3'b000;
            f_v  = 1'b0;
            f_gs = 1'b0;
            if (f_en) begin
                if      (f_din[7]) begin f_y = 3'b111; f_v = 1'b1; f_gs = 1'b1; end
                else if (f_din[6]) begin f_y = 3'b110; f_v = 1'b1; f_gs = 1'b1; end
                else if (f_din[5]) begin f_y = 3'b101; f_v = 1'b1; f_gs = 1'b1; end
                else if (f_din[4]) begin f_y = 3'b100; f_v = 1'b1; f_gs = 1'b1; end
                else if (f_din[3]) begin f_y = 3'b011; f_v = 1'b1; f_gs = 1'b1; end
                else if (f_din[2]) begin f_y = 3'b010; f_v = 1'b1; f_gs = 1'b1; end
                else if (f_din[1]) begin f_y = 3'b001; f_v = 1'b1; f_gs = 1'b1; end
                else if (f_din[0]) begin f_y = 3'b000; f_v = 1'b1; f_gs = 1'b1; end
            end
            ref_encode = {f_y, f_v, f_gs};
        end
    endfunction

    // Reference 2-cycle pipeline tracking
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ref_en_s1    <= 1'b0;
            ref_din_s1   <= 8'b0;
            ref_y_s2     <= 3'b000;
            ref_valid_s2 <= 1'b0;
            ref_gs_s2    <= 1'b0;
        end else begin
            ref_en_s1    <= en;
            ref_din_s1   <= d_in;
            {ref_y_s2, ref_valid_s2, ref_gs_s2} <= ref_encode(ref_en_s1, ref_din_s1);
        end
    end

    task check_outputs;
        input [127:0] tag;
        begin
            total_checks = total_checks + 1;
            if ((y !== ref_y_s2) || (valid !== ref_valid_s2) || (gs !== ref_gs_s2)) begin
                fail_count = fail_count + 1;
                $display("ERROR [%0s] t=%0t: exp y=%b valid=%b gs=%b | got y=%b valid=%b gs=%b",
                         tag, $time, ref_y_s2, ref_valid_s2, ref_gs_s2, y, valid, gs);
            end
        end
    endtask

    initial begin
        total_checks = 0;
        fail_count   = 0;
        rst_n        = 1'b0;
        en           = 1'b0;
        d_in         = 8'h00;

        // 1. Power-on Reset Test
        #(CLK_PERIOD * 0.7);
        check_outputs("POR_ASYNC");
        repeat (2) begin
            @(posedge clk);
            #(CLK_PERIOD * 0.7);
            check_outputs("POR_SYNC");
        end

        // Release reset on negedge
        @(negedge clk);
        rst_n = 1'b1;
        #(CLK_PERIOD * 0.2);
        check_outputs("RST_REL");

        // 2. Exhaustive 512-vector test (en in {0,1} x d_in in 0..255)
        for (vec_idx = 0; vec_idx < 512; vec_idx = vec_idx + 1) begin
            @(negedge clk);
            en   = vec_idx[8];
            d_in = vec_idx[7:0];
            @(posedge clk);
            #(CLK_PERIOD * 0.7); // sample after worst-corner pad delay, before next negedge/posedge
            check_outputs("EXHAUSTIVE");
        end

        // Flush 2 pipeline stages
        @(negedge clk);
        en   = 1'b0;
        d_in = 8'h00;
        repeat (2) begin
            @(posedge clk);
            #(CLK_PERIOD * 0.7);
            check_outputs("FLUSH");
        end

        // 3. Mid-operation Asynchronous Reset Test
        // Load active non-zero values through pipeline so outputs become non-zero
        @(negedge clk);
        en   = 1'b1;
        d_in = 8'hA5; // highest bit 7 -> y=3'b111, valid=1, gs=1
        @(posedge clk);
        #(CLK_PERIOD * 0.7);
        check_outputs("PRE_ASYNC_S1");
        @(posedge clk);
        #(CLK_PERIOD * 0.7);
        check_outputs("PRE_ASYNC_S2"); // outputs are now 111, 1, 1

        // Assert rst_n=0 asynchronously 1 ns after posedge (not on a clock edge)
        @(posedge clk);
        #1.0;
        rst_n = 1'b0;
        #(CLK_PERIOD * 0.65); // t = posedge + 14.0 ns (after max-corner pad delay, before next posedge)
        check_outputs("MID_ASYNC_RST");

        // Hold reset across a posedge with active inputs
        @(posedge clk);
        #(CLK_PERIOD * 0.7);
        check_outputs("HOLD_RST");

        // Release reset and verify clean recovery
        @(negedge clk);
        rst_n = 1'b1;
        en    = 1'b1;
        d_in  = 8'h08; // bit 3 -> y=3'b011, valid=1, gs=1
        repeat (3) begin
            @(posedge clk);
            #(CLK_PERIOD * 0.7);
            check_outputs("POST_RST_REC");
        end

        $display("========================================");
        $display("TB SUMMARY: total_checks=%0d fail_count=%0d", total_checks, fail_count);
        if (fail_count == 0) begin
            $display("STATUS: PASS");
        end else begin
            $display("STATUS: FAIL");
        end
        $display("========================================");
        $finish;
    end

endmodule
