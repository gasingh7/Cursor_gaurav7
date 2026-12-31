//-----------------------------------------------------------------------------
// TC13: Read-during-write + simultaneous R/W different addresses (lane RAM)
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module tc13_design (
    input  wire       clk,
    input  wire       we,
    input  wire [4:0] waddr,
    input  wire [7:0] wdata,
    input  wire [4:0] raddr,
    output wire [7:0] rdata
);
    wire [23:0] rf; wire [11:0] ly; wire [3:0] c0,c1; wire [9:0] c2;
    mlab_mixed #(.LANE_MODE(3'b001)) u_mlab (
        .clk(clk), .ram_we({2'b00,we}), .ram_waddr(waddr),
        .ram_wdata({16'h0,wdata}), .ram_raddr(raddr), .ram_rdata(rf),
        .logic_ce(1'b0), .logic_use_reg(12'h0), .logic_lut_init(192'h0),
        .logic_a(48'h0), .logic_y(ly),
        .alm_ram_count(c0), .alm_logic_count(c1), .recover_pct_x10(c2)
    );
    assign rdata = rf[7:0];
endmodule
