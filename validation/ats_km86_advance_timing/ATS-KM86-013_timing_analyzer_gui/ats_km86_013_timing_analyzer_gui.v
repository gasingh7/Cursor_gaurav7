//==============================================================================
// Test Case : ATS-KM86-013
// Name      : Timing Analyzer GUI – reports and navigation
// Priority  : P1
// Purpose   : Fabric design for manual GUI checks (Summary/Setup/Hold/Clocks).
//==============================================================================
`timescale 1ns/1ps

module ats_km86_013_timing_analyzer_gui (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [23:0] din,
    output reg  [23:0] dout
);
    reg [23:0] s0, s1;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            s0   <= 24'h0;
            s1   <= 24'h0;
            dout <= 24'h0;
        end else begin
            s0   <= din;
            s1   <= s0 ^ {s0[11:0], s0[23:12]};
            dout <= s1 + 24'h1;
        end
    end
endmodule
