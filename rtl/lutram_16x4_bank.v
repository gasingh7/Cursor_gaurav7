//-----------------------------------------------------------------------------
// Bank of N ALEs in wide 16x4 mode → effective width = 4*N
// Same N ALEs give 2x the width of 32x2 packing (at half the depth).
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module lutram_16x4_bank #(
    parameter integer NUM_ALE = 1
) (
    input  wire                    clk,
    input  wire                    we,
    input  wire [3:0]              waddr,
    input  wire [(4*NUM_ALE)-1:0]  wdata,
    input  wire [3:0]              raddr,
    output wire [(4*NUM_ALE)-1:0]  rdata
);

    genvar g;
    generate
        for (g = 0; g < NUM_ALE; g = g + 1) begin : ale
            lutram_16x4 u_ale (
                .clk   (clk),
                .we    (we),
                .waddr (waddr),
                .wdata (wdata[4*g +: 4]),
                .raddr (raddr),
                .rdata (rdata[4*g +: 4])
            );
        end
    endgenerate

endmodule
