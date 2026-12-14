//==============================================================================
// Test Case : ATS-KM86-017
// Name      : Virtual device KM86 timing smoke
 // Priority  : P2
 // Purpose   : Same fabric smoke as lead device, targeted at KM86 Virtual OPN
 //            (e.g. A27F027*) when enabled in the 26.3.1 build.
//==============================================================================
`timescale 1ns/1ps

module ats_km86_017_virtual_device_smoke (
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
