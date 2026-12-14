//==============================================================================
// Test Case : ATS-KM86-012
// Name      : No Internal Errors across fabric suite
// Priority  : P0
// Purpose   : Aggregated fabric smoke top combining LAB pipe + memory + DSP
 //            paths. Run full compile/QSTA and grep logs for Internal Error.
//==============================================================================
`timescale 1ns/1ps

module ats_km86_012_no_ie_suite (
    input  wire               clk,
    input  wire               rst_n,
    input  wire               we,
    input  wire [7:0]         addr,
    input  wire [15:0]        din,
    input  wire signed [17:0] a,
    input  wire signed [17:0] b,
    output wire [15:0]        pipe_out,
    output reg  [15:0]        mem_out,
    output reg  signed [35:0] dsp_out
);
    (* ramstyle = "M20K" *) reg [15:0] mem [0:255];

    ats_km86_pipe_logic #(
        .WIDTH(16),
        .DEPTH(3)
    ) u_pipe (
        .clk   (clk),
        .rst_n (rst_n),
        .ena   (1'b1),
        .din   (din),
        .dout  (pipe_out)
    );

    always @(posedge clk) begin
        if (we)
            mem[addr] <= din;
        mem_out <= mem[addr];
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            dsp_out <= 36'sd0;
        else
            dsp_out <= a * b;
    end
endmodule
