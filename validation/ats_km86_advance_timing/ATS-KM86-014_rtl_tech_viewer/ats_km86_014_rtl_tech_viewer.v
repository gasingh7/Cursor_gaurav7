//==============================================================================
 // Test Case : ATS-KM86-014
 // Name      : RTL Viewer / Technology Map Viewer
 // Priority  : P1
 // Purpose   : Mixed LAB + memory + DSP fabric design for viewer spot-checks.
//==============================================================================
`timescale 1ns/1ps

module ats_km86_014_rtl_tech_viewer (
    input  wire               clk,
    input  wire               rst_n,
    input  wire               we,
    input  wire [5:0]         addr,
    input  wire [7:0]         din,
    input  wire signed [8:0]  xa,
    input  wire signed [8:0]  xb,
    output wire [7:0]         logic_out,
    output reg  [7:0]         mem_out,
    output reg  signed [17:0] dsp_out
);
    (* ramstyle = "M20K" *) reg [7:0] mem [0:63];

    ats_km86_pipe_logic #(
        .WIDTH(8),
        .DEPTH(2)
    ) u_logic (
        .clk   (clk),
        .rst_n (rst_n),
        .ena   (1'b1),
        .din   (din),
        .dout  (logic_out)
    );

    always @(posedge clk) begin
        if (we)
            mem[addr] <= din;
        mem_out <= mem[addr];
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            dsp_out <= 18'sd0;
        else
            dsp_out <= xa * xb;
    end
endmodule
