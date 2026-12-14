//==============================================================================
// Test Case : ATS-KM86-008
// Name      : Unsupported DSP modes messaging
// Priority  : P1
// Purpose   : NEGATIVE case. Intentionally models a 4-operand sum-of-products
//             pattern analogous to unsupported DSP 18x18 sumof4 / sumof4 FIR
//             modes called out in KM IDSB- fabric release notes.
// Expected  : Clear error/warning that timing/simulation are not guaranteed
//             (or feature blocked). Not a silent Final-quality pass.
//
 // NOTE: Exact IP/atom instantiation may be replaced with altera_dsp or
 //       Platform Designer DSP IP configured for sumof4 when available in lab.
//==============================================================================
`timescale 1ns/1ps

module ats_km86_008_unsupported_dsp_messaging (
    input  wire               clk,
    input  wire               rst_n,
    input  wire signed [17:0] a0,
    input  wire signed [17:0] b0,
    input  wire signed [17:0] a1,
    input  wire signed [17:0] b1,
    input  wire signed [17:0] a2,
    input  wire signed [17:0] b2,
    input  wire signed [17:0] a3,
    input  wire signed [17:0] b3,
    output reg  signed [37:0] sumof4
);
    (* multstyle = "dsp" *) wire signed [35:0] p0 = a0 * b0;
    (* multstyle = "dsp" *) wire signed [35:0] p1 = a1 * b1;
    (* multstyle = "dsp" *) wire signed [35:0] p2 = a2 * b2;
    (* multstyle = "dsp" *) wire signed [35:0] p3 = a3 * b3;

    // Four-product accumulate approximates sumof4 usage intent for messaging
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            sumof4 <= 38'sd0;
        else
            sumof4 <= {{2{p0[35]}}, p0} + {{2{p1[35]}}, p1}
                    + {{2{p2[35]}}, p2} + {{2{p3[35]}}, p3};
    end
endmodule
