//-----------------------------------------------------------------------------
// TC11: ALM recovery accounting for all lane-mode combinations
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module tc11_design (
    output wire [3:0] ram1, logic1,
    output wire [3:0] ram2, logic2,
    output wire [3:0] ram3, logic3,
    output wire [9:0] pct1, pct2, pct3
);
    wire clk = 1'b0;
    wire [23:0] rf1, rf2, rf3;
    wire [11:0] ly1, ly2, ly3;

    mlab_mixed #(.LANE_MODE(3'b001)) u1 (
        .clk(clk), .ram_we(3'b0), .ram_waddr(5'h0), .ram_wdata(24'h0),
        .ram_raddr(5'h0), .ram_rdata(rf1), .logic_ce(1'b0),
        .logic_use_reg(12'h0), .logic_lut_init(192'h0), .logic_a(48'h0),
        .logic_y(ly1), .alm_ram_count(ram1), .alm_logic_count(logic1),
        .recover_pct_x10(pct1)
    );
    mlab_mixed #(.LANE_MODE(3'b011)) u2 (
        .clk(clk), .ram_we(3'b0), .ram_waddr(5'h0), .ram_wdata(24'h0),
        .ram_raddr(5'h0), .ram_rdata(rf2), .logic_ce(1'b0),
        .logic_use_reg(12'h0), .logic_lut_init(192'h0), .logic_a(48'h0),
        .logic_y(ly2), .alm_ram_count(ram2), .alm_logic_count(logic2),
        .recover_pct_x10(pct2)
    );
    mlab_mixed #(.LANE_MODE(3'b111)) u3 (
        .clk(clk), .ram_we(3'b0), .ram_waddr(5'h0), .ram_wdata(24'h0),
        .ram_raddr(5'h0), .ram_rdata(rf3), .logic_ce(1'b0),
        .logic_use_reg(12'h0), .logic_lut_init(192'h0), .logic_a(48'h0),
        .logic_y(ly3), .alm_ram_count(ram3), .alm_logic_count(logic3),
        .recover_pct_x10(pct3)
    );
endmodule
