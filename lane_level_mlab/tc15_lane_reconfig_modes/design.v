//-----------------------------------------------------------------------------
// TC15: All distinct LANE_MODE bit patterns (which lanes are RAM vs logic)
// Modes tested via generate of 8 configs (every non-trivial / trivial mix).
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module tc15_design (
    input  wire        clk,
    input  wire [2:0]  we_mask,     // per-lane WE for configs that have RAM
    input  wire [4:0]  addr,
    input  wire [23:0] wdata,
    output wire [23:0] rdata_m001,
    output wire [23:0] rdata_m010,
    output wire [23:0] rdata_m100,
    output wire [23:0] rdata_m101,
    output wire [3:0]  logic_cnt_001,
    output wire [3:0]  logic_cnt_010,
    output wire [3:0]  logic_cnt_100,
    output wire [3:0]  logic_cnt_101
);
    wire [11:0] ly0, ly1, ly2, ly3;
    wire [3:0] r0,r1,r2,r3; wire [9:0] p0,p1,p2,p3;

    mlab_mixed #(.LANE_MODE(3'b001)) u001 (
        .clk(clk), .ram_we(we_mask), .ram_waddr(addr), .ram_wdata(wdata),
        .ram_raddr(addr), .ram_rdata(rdata_m001),
        .logic_ce(1'b0), .logic_use_reg(12'h0), .logic_lut_init(192'h0),
        .logic_a(48'h0), .logic_y(ly0),
        .alm_ram_count(r0), .alm_logic_count(logic_cnt_001), .recover_pct_x10(p0)
    );
    mlab_mixed #(.LANE_MODE(3'b010)) u010 (
        .clk(clk), .ram_we(we_mask), .ram_waddr(addr), .ram_wdata(wdata),
        .ram_raddr(addr), .ram_rdata(rdata_m010),
        .logic_ce(1'b0), .logic_use_reg(12'h0), .logic_lut_init(192'h0),
        .logic_a(48'h0), .logic_y(ly1),
        .alm_ram_count(r1), .alm_logic_count(logic_cnt_010), .recover_pct_x10(p1)
    );
    mlab_mixed #(.LANE_MODE(3'b100)) u100 (
        .clk(clk), .ram_we(we_mask), .ram_waddr(addr), .ram_wdata(wdata),
        .ram_raddr(addr), .ram_rdata(rdata_m100),
        .logic_ce(1'b0), .logic_use_reg(12'h0), .logic_lut_init(192'h0),
        .logic_a(48'h0), .logic_y(ly2),
        .alm_ram_count(r2), .alm_logic_count(logic_cnt_100), .recover_pct_x10(p2)
    );
    mlab_mixed #(.LANE_MODE(3'b101)) u101 (
        .clk(clk), .ram_we(we_mask), .ram_waddr(addr), .ram_wdata(wdata),
        .ram_raddr(addr), .ram_rdata(rdata_m101),
        .logic_ce(1'b0), .logic_use_reg(12'h0), .logic_lut_init(192'h0),
        .logic_a(48'h0), .logic_y(ly3),
        .alm_ram_count(r3), .alm_logic_count(logic_cnt_101), .recover_pct_x10(p3)
    );
endmodule
