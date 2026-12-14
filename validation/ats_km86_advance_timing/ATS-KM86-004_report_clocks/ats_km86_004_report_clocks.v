//==============================================================================
// Test Case : ATS-KM86-004
// Name      : report_clocks / clock network summary
// Priority  : P0
// Purpose   : Multi-clock fabric design so report_clocks lists multiple domains.
//==============================================================================
`timescale 1ns/1ps

module ats_km86_004_report_clocks (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [7:0]  din_fast,
    input  wire [7:0]  din_slow,
    output reg  [7:0]  dout_fast,
    output reg  [7:0]  dout_slow
);
    wire clk_div2;
    wire clk_div4;

    ats_km86_clk_divider u_div (
        .clk_in  (clk),
        .rst_n   (rst_n),
        .clk_div2(clk_div2),
        .clk_div4(clk_div4)
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            dout_fast <= 8'h00;
        else
            dout_fast <= din_fast + 8'h01;
    end

    always @(posedge clk_div2 or negedge rst_n) begin
        if (!rst_n)
            dout_slow <= 8'h00;
        else
            dout_slow <= din_slow ^ dout_fast;
    end

    // Touch clk_div4 so it is not optimized away from the clock report
    (* keep = 1 *) wire clk_div4_keep = clk_div4;
endmodule
