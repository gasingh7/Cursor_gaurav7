//-----------------------------------------------------------------------------
// TC14: Two independent MLABs — each with 1 RAM lane + recovered logic
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module tc14_design (
    input  wire       clk,
    input  wire       we_a, we_b,
    input  wire [4:0] addr_a, addr_b,
    input  wire [7:0] wdata_a, wdata_b,
    output wire [7:0] rdata_a, rdata_b,
    input  wire [3:0] la, lb,
    output wire       ya, yb
);
    wire [23:0] rfa, rfb;
    wire [11:0] lya, lyb;
    wire [3:0] ra, la_cnt, rb, lb_cnt;
    wire [9:0] pa, pb;
    localparam [191:0] LUT_BUF = {12{16'hAAAA}};

    mlab_mixed #(.LANE_MODE(3'b001)) u_a (
        .clk(clk), .ram_we({2'b00,we_a}), .ram_waddr(addr_a),
        .ram_wdata({16'h0,wdata_a}), .ram_raddr(addr_a), .ram_rdata(rfa),
        .logic_ce(1'b1), .logic_use_reg(12'h0), .logic_lut_init(LUT_BUF),
        .logic_a({16'h0,12'h0,la,16'h0}), .logic_y(lya),
        .alm_ram_count(ra), .alm_logic_count(la_cnt), .recover_pct_x10(pa)
    );
    mlab_mixed #(.LANE_MODE(3'b001)) u_b (
        .clk(clk), .ram_we({2'b00,we_b}), .ram_waddr(addr_b),
        .ram_wdata({16'h0,wdata_b}), .ram_raddr(addr_b), .ram_rdata(rfb),
        .logic_ce(1'b1), .logic_use_reg(12'h0), .logic_lut_init(LUT_BUF),
        .logic_a({16'h0,12'h0,lb,16'h0}), .logic_y(lyb),
        .alm_ram_count(rb), .alm_logic_count(lb_cnt), .recover_pct_x10(pb)
    );

    assign rdata_a = rfa[7:0];
    assign rdata_b = rfb[7:0];
    assign ya = lya[4];
    assign yb = lyb[4];
endmodule
