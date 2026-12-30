//-----------------------------------------------------------------------------
// TC02: Two lanes = 16-bit LUT-RAM; recover 1/3 MLAB for logic
// LANE_MODE = 3'b011 → lane0+1=RAM, lane2=logic
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module tc02_design (
    input  wire        clk,
    input  wire        we,
    input  wire [4:0]  waddr,
    input  wire [15:0] wdata,
    input  wire [4:0]  raddr,
    output wire [15:0] rdata,
    input  wire [15:0] logic_a,
    output wire [3:0]  logic_y,
    output wire [3:0]  alm_ram_count,
    output wire [3:0]  alm_logic_count,
    output wire [9:0]  recover_pct_x10
);
    wire [23:0] ram_rdata_full;
    wire [11:0] logic_y_full;
    localparam [191:0] LUT_XOR2 = {12{16'h6666}};

    mlab_mixed #(.LANE_MODE(3'b011)) u_mlab (
        .clk(clk),
        .ram_we({1'b0, we, we}),
        .ram_waddr(waddr),
        .ram_wdata({8'h0, wdata}),
        .ram_raddr(raddr),
        .ram_rdata(ram_rdata_full),
        .logic_ce(1'b1),
        .logic_use_reg(12'h0),
        .logic_lut_init(LUT_XOR2),
        .logic_a({logic_a, 32'h0}),
        .logic_y(logic_y_full),
        .alm_ram_count(alm_ram_count),
        .alm_logic_count(alm_logic_count),
        .recover_pct_x10(recover_pct_x10)
    );

    assign rdata   = ram_rdata_full[15:0];
    assign logic_y = logic_y_full[11:8];
endmodule
