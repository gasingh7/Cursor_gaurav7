//==============================================================================
// Test Case : ATS-KM86-010
// Name      : Advance flag not Preliminary/Final
// Priority  : P0
// Purpose   : Minimal fabric design used while verifying Timing Status/Flag
 //            reports Advance (not Preliminary or Final) for KM86 in 26.3.1.
//==============================================================================
`timescale 1ns/1ps

module ats_km86_010_advance_flag_check (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [3:0] din,
    output reg  [3:0] dout
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            dout <= 4'h0;
        else
            dout <= din + 4'h1;
    end
endmodule
