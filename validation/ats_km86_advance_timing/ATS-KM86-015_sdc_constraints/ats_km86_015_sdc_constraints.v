//==============================================================================
// Test Case : ATS-KM86-015
// Name      : SDC constraints honored on fabric paths
// Priority  : P1
// Purpose   : Dual-domain fabric design for create_clock / set_false_path /
 //            set_multicycle_path checks. Pair with good and bad SDC files.
//==============================================================================
`timescale 1ns/1ps

module ats_km86_015_sdc_constraints (
    input  wire        clk_a,
    input  wire        clk_b,
    input  wire        rst_n,
    input  wire [15:0] din_a,
    input  wire [15:0] din_b,
    output reg  [15:0] dout_a,
    output reg  [15:0] dout_b,
    output reg  [15:0] cross_ab
);
    reg [15:0] a0, a1, a2;
    reg [15:0] b0;

    always @(posedge clk_a or negedge rst_n) begin
        if (!rst_n) begin
            a0     <= 16'h0;
            a1     <= 16'h0;
            a2     <= 16'h0;
            dout_a <= 16'h0;
        end else begin
            a0     <= din_a;
            a1     <= a0 + 16'h1;
            a2     <= a1 ^ {a1[7:0], a1[15:8]};
            dout_a <= a2;
        end
    end

    always @(posedge clk_b or negedge rst_n) begin
        if (!rst_n) begin
            b0      <= 16'h0;
            dout_b  <= 16'h0;
            cross_ab<= 16'h0;
        end else begin
            b0       <= din_b;
            dout_b   <= b0 + 16'h3;
            cross_ab <= dout_a ^ b0; // CDC path; constrained via SDC
        end
    end
endmodule
