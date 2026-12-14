//==============================================================================
// Test Case : ATS-KM86-011
// Name      : Correct Advance-model informational messages
// Priority  : P1
// Purpose   : Fabric design used to inspect compile/QSTA message catalog for
 //            Advance-quality guidance (no contradictory Final messaging).
//==============================================================================
`timescale 1ns/1ps

module ats_km86_011_advance_messages (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [15:0] din,
    output wire [15:0] dout
);
    ats_km86_pipe_logic #(
        .WIDTH(16),
        .DEPTH(2)
    ) u_pipe (
        .clk   (clk),
        .rst_n (rst_n),
        .ena   (1'b1),
        .din   (din),
        .dout  (dout)
    );
endmodule
