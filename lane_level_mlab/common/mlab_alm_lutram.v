//-----------------------------------------------------------------------------
// Single ALM in LUT-RAM mode: 32 depth x 2 bits (classic MLAB ALE)
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module mlab_alm_lutram (
    input  wire       clk,
    input  wire       we,
    input  wire [4:0] waddr,
    input  wire [1:0] wdata,
    input  wire [4:0] raddr,
    output wire [1:0] rdata
);
    (* ramstyle = "MLAB" *)
    reg [1:0] mem [0:31];
    integer i;
    initial for (i = 0; i < 32; i = i + 1) mem[i] = 2'b00;

    always @(posedge clk)
        if (we) mem[waddr] <= wdata;

    assign rdata = mem[raddr];
endmodule
