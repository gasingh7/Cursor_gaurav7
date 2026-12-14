//==============================================================================
// Test Case : ATS-KM86-002
// Name      : Full fabric compile reaches Timing Analyzer
// Priority  : P0
// Purpose   : End-to-end Analysis & Synthesis -> Fitter -> Timing Analyzer on
//             a small fabric LAB/register design (no periphery timing dependence).
//==============================================================================
`timescale 1ns/1ps

module ats_km86_002_fabric_compile (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        ena,
    input  wire [15:0] din,
    output wire [15:0] dout
);
    ats_km86_pipe_logic #(
        .WIDTH(16),
        .DEPTH(3)
    ) u_pipe (
        .clk   (clk),
        .rst_n (rst_n),
        .ena   (ena),
        .din   (din),
        .dout  (dout)
    );
endmodule
