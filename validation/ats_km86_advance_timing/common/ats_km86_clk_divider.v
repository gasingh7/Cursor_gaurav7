//==============================================================================
// Module : ats_km86_clk_divider
// Purpose: Simple fabric clock divider for multi-clock timing reports.
// Suite   : common (ATS-KM86-004 and related)
//==============================================================================
`timescale 1ns/1ps

module ats_km86_clk_divider (
    input  wire clk_in,
    input  wire rst_n,
    output reg  clk_div2,
    output reg  clk_div4
);
    reg div2_q;

    always @(posedge clk_in or negedge rst_n) begin
        if (!rst_n) begin
            div2_q   <= 1'b0;
            clk_div2 <= 1'b0;
            clk_div4 <= 1'b0;
        end else begin
            div2_q   <= ~div2_q;
            clk_div2 <= div2_q;
            if (div2_q)
                clk_div4 <= ~clk_div4;
        end
    end
endmodule
