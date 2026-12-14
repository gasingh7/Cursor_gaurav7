//==============================================================================
// Test Case : ATS-KM86-016
// Name      : Periphery timing out of scope (negative)
// Priority  : P1
// Purpose   : Design with explicit I/O-facing ports documenting that periphery
 //            / C2P-P2C timing is NOT a pass/fail gate for QS-31595 in 26.3.1.
 //            Gaps are deferred to QS-620400 (27.1).
//==============================================================================
`timescale 1ns/1ps

module ats_km86_016_periphery_out_of_scope (
    input  wire        clk,
    input  wire        rst_n,
    // Documented I/O-facing ports — present for compile, not for periphery STA signoff
    input  wire [7:0]  io_in,
    output reg  [7:0]  io_out,
    output wire [7:0]  fabric_out
);
    reg [7:0] fabric_q;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            fabric_q <= 8'h00;
            io_out   <= 8'h00;
        end else begin
            fabric_q <= io_in ^ 8'h5A;
            io_out   <= fabric_q;
        end
    end

    assign fabric_out = fabric_q;
endmodule
