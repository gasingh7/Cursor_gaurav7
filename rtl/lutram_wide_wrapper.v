//-----------------------------------------------------------------------------
// Parameterized LUT-RAM wrapper selecting classic (32x2) or wide (16x4) mode.
// MODE = 0 → 32x2 per ALE
// MODE = 1 → 16x4 per ALE (wide LUT-RAM)
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module lutram_wide_wrapper #(
    parameter integer MODE     = 1,  // 0=32x2, 1=16x4
    parameter integer NUM_ALE  = 1,
    parameter integer DATA_W   = (MODE == 0) ? (2*NUM_ALE) : (4*NUM_ALE),
    parameter integer ADDR_W   = (MODE == 0) ? 5 : 4
) (
    input  wire                 clk,
    input  wire                 we,
    input  wire [ADDR_W-1:0]    waddr,
    input  wire [DATA_W-1:0]    wdata,
    input  wire [ADDR_W-1:0]    raddr,
    output wire [DATA_W-1:0]    rdata
);

    generate
        if (MODE == 0) begin : g_classic
            lutram_32x2_bank #(.NUM_ALE(NUM_ALE)) u_bank (
                .clk   (clk),
                .we    (we),
                .waddr (waddr),
                .wdata (wdata),
                .raddr (raddr),
                .rdata (rdata)
            );
        end else begin : g_wide
            lutram_16x4_bank #(.NUM_ALE(NUM_ALE)) u_bank (
                .clk   (clk),
                .we    (we),
                .waddr (waddr),
                .wdata (wdata),
                .raddr (raddr),
                .rdata (rdata)
            );
        end
    endgenerate

endmodule
