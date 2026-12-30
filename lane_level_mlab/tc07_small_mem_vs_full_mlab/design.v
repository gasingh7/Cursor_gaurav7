//-----------------------------------------------------------------------------
// TC07: Small 8-bit memory packing — lane-level recovery vs legacy full-MLAB
//
// legacy_full : entire MLAB consumed as RAM even for 8-bit (no recovery)
// lane_mixed  : 1 lane RAM + 2 lanes logic (2/3 recovered)
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module tc07_design (
    input  wire       clk,
    input  wire       we,
    input  wire [4:0] waddr,
    input  wire [7:0] wdata,
    input  wire [4:0] raddr,
    output wire [7:0] rdata_lane,
    output wire [7:0] rdata_legacy,
    output wire [3:0] lane_alm_ram,
    output wire [3:0] lane_alm_logic,
    output wire [3:0] legacy_alm_ram,
    output wire [3:0] legacy_alm_logic
);
    wire [23:0] rf0, rf1;
    wire [11:0] ly0, ly1;
    wire [9:0]  pct0, pct1;

    // Lane-level mixed: only 4 ALMs for 8-bit RAM
    mlab_mixed #(.LANE_MODE(3'b001)) u_lane (
        .clk(clk),
        .ram_we({2'b00, we}),
        .ram_waddr(waddr),
        .ram_wdata({16'h0, wdata}),
        .ram_raddr(raddr),
        .ram_rdata(rf0),
        .logic_ce(1'b0),
        .logic_use_reg(12'h0),
        .logic_lut_init(192'h0),
        .logic_a(48'h0),
        .logic_y(ly0),
        .alm_ram_count(lane_alm_ram),
        .alm_logic_count(lane_alm_logic),
        .recover_pct_x10(pct0)
    );

    // Legacy-style: whole MLAB tagged as RAM (24-bit) but only low 8 used
    mlab_mixed #(.LANE_MODE(3'b111)) u_legacy (
        .clk(clk),
        .ram_we({1'b0, 1'b0, we}),
        .ram_waddr(waddr),
        .ram_wdata({16'h0, wdata}),
        .ram_raddr(raddr),
        .ram_rdata(rf1),
        .logic_ce(1'b0),
        .logic_use_reg(12'h0),
        .logic_lut_init(192'h0),
        .logic_a(48'h0),
        .logic_y(ly1),
        .alm_ram_count(legacy_alm_ram),
        .alm_logic_count(legacy_alm_logic),
        .recover_pct_x10(pct1)
    );

    assign rdata_lane   = rf0[7:0];
    assign rdata_legacy = rf1[7:0];
endmodule
