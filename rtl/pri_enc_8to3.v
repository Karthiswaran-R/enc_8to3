`timescale 1ns/1ps

module pri_enc_8to3 (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       en,
    input  wire [7:0] d_in,
    output reg  [2:0] y,
    output reg        valid,
    output reg        gs
);

    reg        en_q;
    reg  [7:0] d_in_q;

    reg  [2:0] y_next;
    reg        valid_next;
    reg        gs_next;

    // Stage 1: Input registers (async active-low reset)
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            en_q   <= 1'b0;
            d_in_q <= 8'b0000_0000;
        end else begin
            en_q   <= en;
            d_in_q <= d_in;
        end
    end

    // Combinational 8:3 priority encoder (highest set bit index wins)
    always @(*) begin
        y_next     = 3'b000;
        valid_next = 1'b0;
        gs_next    = 1'b0;

        if (en_q) begin
            casez (d_in_q)
                8'b1???????: begin
                    y_next     = 3'b111;
                    valid_next = 1'b1;
                    gs_next    = 1'b1;
                end
                8'b01??????: begin
                    y_next     = 3'b110;
                    valid_next = 1'b1;
                    gs_next    = 1'b1;
                end
                8'b001?????: begin
                    y_next     = 3'b101;
                    valid_next = 1'b1;
                    gs_next    = 1'b1;
                end
                8'b0001????: begin
                    y_next     = 3'b100;
                    valid_next = 1'b1;
                    gs_next    = 1'b1;
                end
                8'b00001???: begin
                    y_next     = 3'b011;
                    valid_next = 1'b1;
                    gs_next    = 1'b1;
                end
                8'b000001??: begin
                    y_next     = 3'b010;
                    valid_next = 1'b1;
                    gs_next    = 1'b1;
                end
                8'b0000001?: begin
                    y_next     = 3'b001;
                    valid_next = 1'b1;
                    gs_next    = 1'b1;
                end
                8'b00000001: begin
                    y_next     = 3'b000;
                    valid_next = 1'b1;
                    gs_next    = 1'b1;
                end
                default: begin
                    y_next     = 3'b000;
                    valid_next = 1'b0;
                    gs_next    = 1'b0;
                end
            endcase
        end
    end

    // Stage 2: Output registers (async active-low reset)
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            y     <= 3'b000;
            valid <= 1'b0;
            gs    <= 1'b0;
        end else begin
            y     <= y_next;
            valid <= valid_next;
            gs    <= gs_next;
        end
    end

endmodule
