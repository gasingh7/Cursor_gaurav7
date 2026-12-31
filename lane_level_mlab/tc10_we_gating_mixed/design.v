//-----------------------------------------------------------------------------
// TC10: Write-enable gating in mixed mode (we=0 must not corrupt RAM;
// recovered logic still functions)
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module tc10_design (
    input  wire       clk,
    input  wire       we,
    input  wire [4:0] waddr,
    input  wire [7:0] wdata,
    input  wire [4:0] raddr,
    output wire [7:0] rdata,
    input  wire [3:0] logic_a0,
    output wire       logic_y0
);
    wire [23:0] rf; wire [11:0] ly; wire [3:0] c0,c1; wire [9:0] c2;
    localparam [191:0] LUT_AND2 = {12{16'h8888}};

    mlab_mixed #(.LANE_MODE(3'b001)) u_mlab (
        .clk(clk), .ram_we({2'b00,we}), .ram_waddr(waddr),
        .ram_wdata({16'h0,wdata}), .ram_raddr(raddr), .ram_rdata(rf),
        .logic_ce(1'b1), .logic_use_reg(12'h0), .logic_lut_init(LUT_AND2),
        .logic_a({16'h0, 12'h0, logic_a0, 16'h0}), .logic_y(ly),
        .alm_ram_count(c0), .alm_logic_count(c1), .recover_pct_x10(c2)
    );
    assign rdata   = rf[7:0];
    assign logic_y0 = ly[4]; // first ALM of lane1
endmodule
