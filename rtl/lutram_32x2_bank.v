//-----------------------------------------------------------------------------
// Bank of N ALEs in classic 32x2 mode → effective width = 2*N
// Used as the baseline packing model (no wide mode).
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module lutram_32x2_bank #(
    parameter integer NUM_ALE = 2   // e.g. 2 ALEs → 32x4 (same width as one 16x4 ALE)
) (
    input  wire                    clk,
    input  wire                    we,
    input  wire [4:0]              waddr,
    input  wire [(2*NUM_ALE)-1:0]  wdata,
    input  wire [4:0]              raddr,
    output wire [(2*NUM_ALE)-1:0]  rdata
);

    genvar g;
    generate
        for (g = 0; g < NUM_ALE; g = g + 1) begin : ale
            lutram_32x2 u_ale (
                .clk   (clk),
                .we    (we),
                .waddr (waddr),
                .wdata (wdata[2*g +: 2]),
                .raddr (raddr),
                .rdata (rdata[2*g +: 2])
            );
        end
    endgenerate

endmodule
