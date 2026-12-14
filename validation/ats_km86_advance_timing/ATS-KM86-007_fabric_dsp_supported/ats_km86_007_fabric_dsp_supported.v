//==============================================================================
// Test Case : ATS-KM86-007
// Name      : Fabric DSP timing arcs (supported modes)
// Priority  : P1
// Purpose   : Supported multiply-accumulate style DSP inference for fabric
//             Advance timing paths. Avoid unsupported sumof4 / sumof4 FIR modes.
//==============================================================================
`timescale 1ns/1ps

module ats_km86_007_fabric_dsp_supported (
    input  wire               clk,
    input  wire               rst_n,
    input  wire               ena,
    input  wire signed [17:0] a,
    input  wire signed [17:0] b,
    output reg  signed [36:0] pout
);
    (* multstyle = "dsp" *) reg signed [35:0] mult_q;
    reg signed [36:0] acc_q;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            mult_q <= 36'sd0;
            acc_q  <= 37'sd0;
            pout   <= 37'sd0;
        end else if (ena) begin
            mult_q <= a * b;
            acc_q  <= acc_q + {{1{mult_q[35]}}, mult_q};
            pout   <= acc_q;
        end
    end
endmodule
