//==============================================================================
// Test Case : ATS-KM86-001
// Name      : KM86 selectable with Advance timing model
// Priority  : P0
// Purpose   : Minimal fabric design so project/device selection + Advance model
 //            attach can be checked on KM86 OPNs (e.g. A27F031*).
//==============================================================================
`timescale 1ns/1ps

module ats_km86_001_device_selectable (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [7:0]  din,
    output reg  [7:0]  dout
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            dout <= 8'h00;
        else
            dout <= din ^ 8'hA5;
    end
endmodule
