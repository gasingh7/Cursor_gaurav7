//==============================================================================
// Module : ats_km86_pipe_logic
// Purpose: Shared fabric LAB/register pipeline for KM86 Advance Timing smoke.
// Suite   : common (used by multiple ATS-KM86-* cases)
//==============================================================================
`timescale 1ns/1ps

module ats_km86_pipe_logic #(
    parameter integer WIDTH = 16,
    parameter integer DEPTH = 4
) (
    input  wire                 clk,
    input  wire                 rst_n,
    input  wire                 ena,
    input  wire [WIDTH-1:0]     din,
    output reg  [WIDTH-1:0]     dout
);
    integer i;
    reg [WIDTH-1:0] pipe [0:DEPTH-1];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i < DEPTH; i = i + 1)
                pipe[i] <= {WIDTH{1'b0}};
            dout <= {WIDTH{1'b0}};
        end else if (ena) begin
            pipe[0] <= din ^ {WIDTH{din[0]}};
            for (i = 1; i < DEPTH; i = i + 1)
                pipe[i] <= pipe[i-1] + {{(WIDTH-1){1'b0}}, pipe[i-1][WIDTH-1]};
            dout <= pipe[DEPTH-1];
        end
    end
endmodule
