//==============================================================================
// Test Case : ATS-KM86-005
// Name      : Multi-corner / operating condition Advance models
// Priority  : P1
// Purpose   : Same fabric netlist analyzed across all available KM86 Advance
//             timing corners (slow/fast/etc. as exposed by the build).
//==============================================================================
`timescale 1ns/1ps

module ats_km86_005_multi_corner (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [15:0] din_a,
    input  wire [15:0] din_b,
    output reg  [15:0] dout
);
    reg [15:0] a_q, b_q, mix_q;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            a_q   <= 16'h0;
            b_q   <= 16'h0;
            mix_q <= 16'h0;
            dout  <= 16'h0;
        end else begin
            a_q   <= din_a;
            b_q   <= din_b;
            mix_q <= (a_q & b_q) | (a_q ^ {b_q[7:0], b_q[15:8]});
            dout  <= mix_q + a_q - b_q;
        end
    end
endmodule
