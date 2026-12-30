//-----------------------------------------------------------------------------
// Lane-level LUT-RAM: 4 ALMs → 32 depth x 8 bits
// This is the KM MLAB lane (4xALM) memory configuration.
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module mlab_lane_lutram (
    input  wire       clk,
    input  wire       we,
    input  wire [4:0] waddr,
    input  wire [7:0] wdata,
    input  wire [4:0] raddr,
    output wire [7:0] rdata
);
    genvar g;
    generate
        for (g = 0; g < 4; g = g + 1) begin : alm
            mlab_alm_lutram u_alm (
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
