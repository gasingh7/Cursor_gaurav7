//-----------------------------------------------------------------------------
// TC01: Single lane (4xALM) = 8-bit LUT-RAM; recover 2/3 MLAB for logic
// LANE_MODE = 3'b001 → lane0=RAM, lane1/2=logic
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module tc01_design (
    input  wire        clk,
    input  wire        we,
    input  wire [4:0]  waddr,
    input  wire [7:0]  wdata,
    input  wire [4:0]  raddr,
    output wire [7:0]  rdata,
    // recovered logic (8 ALMs → 8 LUT outputs across 2 lanes)
    input  wire [31:0] logic_a,
    output wire [7:0]  logic_y,
    output wire [3:0]  alm_ram_count,
    output wire [3:0]  alm_logic_count,
    output wire [9:0]  recover_pct_x10
);
    wire [23:0] ram_rdata_full;
    wire [11:0] logic_y_full;

    // AND2 on a[1:0] for each of 8 logic ALMs: init=16'h8888
    localparam [191:0] LUT_AND2 = {12{16'h8888}};

    mlab_mixed #(.LANE_MODE(3'b001)) u_mlab (
        .clk(clk),
        .ram_we({2'b00, we}),
        .ram_waddr(waddr),
        .ram_wdata({16'h0, wdata}),
        .ram_raddr(raddr),
        .ram_rdata(ram_rdata_full),
        .logic_ce(1'b1),
        .logic_use_reg(12'h0),
        .logic_lut_init(LUT_AND2),
        .logic_a({logic_a, 16'h0}), // lane1=[15:0] of logic_a, lane2=[31:16]
        .logic_y(logic_y_full),
        .alm_ram_count(alm_ram_count),
        .alm_logic_count(alm_logic_count),
        .recover_pct_x10(recover_pct_x10)
    );

    assign rdata   = ram_rdata_full[7:0];
    assign logic_y = logic_y_full[11:4]; // lanes 1 and 2
endmodule
