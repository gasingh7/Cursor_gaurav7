//-----------------------------------------------------------------------------
// TC03: Full MLAB as LUT-RAM (3 lanes = 24-bit) — no logic recovery
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module tc03_design (
    input  wire        clk,
    input  wire        we,
    input  wire [4:0]  waddr,
    input  wire [23:0] wdata,
    input  wire [4:0]  raddr,
    output wire [23:0] rdata,
    output wire [3:0]  alm_ram_count,
    output wire [3:0]  alm_logic_count,
    output wire [9:0]  recover_pct_x10
);
    wire [11:0] logic_y_unused;

    mlab_mixed #(.LANE_MODE(3'b111)) u_mlab (
        .clk(clk),
        .ram_we({we, we, we}),
        .ram_waddr(waddr),
        .ram_wdata(wdata),
        .ram_raddr(raddr),
        .ram_rdata(rdata),
        .logic_ce(1'b0),
        .logic_use_reg(12'h0),
        .logic_lut_init(192'h0),
        .logic_a(48'h0),
        .logic_y(logic_y_unused),
        .alm_ram_count(alm_ram_count),
        .alm_logic_count(alm_logic_count),
        .recover_pct_x10(recover_pct_x10)
    );
endmodule
