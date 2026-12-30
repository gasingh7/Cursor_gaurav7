//-----------------------------------------------------------------------------
// TC04: Concurrent mixed mode — RAM traffic + recovered logic active together
// 1 RAM lane (8-bit) + 2 logic lanes
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module tc04_design (
    input  wire        clk,
    input  wire        we,
    input  wire [4:0]  waddr,
    input  wire [7:0]  wdata,
    input  wire [4:0]  raddr,
    output wire [7:0]  rdata,
    input  wire        logic_ce,
    input  wire [31:0] logic_a,
    output wire [7:0]  logic_y
);
    wire [23:0] ram_full;
    wire [11:0] ly;
    wire [3:0]  c0,c1; wire [9:0] c2;
    // OR2 of a[1:0]: bit[n]=n[0]|n[1] → 16'hEEEE
    localparam [191:0] LUT_OR2 = {12{16'hEEEE}};

    mlab_mixed #(.LANE_MODE(3'b001)) u_mlab (
        .clk(clk),
        .ram_we({2'b00, we}),
        .ram_waddr(waddr),
        .ram_wdata({16'h0, wdata}),
        .ram_raddr(raddr),
        .ram_rdata(ram_full),
        .logic_ce(logic_ce),
        .logic_use_reg(12'h0),
        .logic_lut_init(LUT_OR2),
        .logic_a({logic_a, 16'h0}),
        .logic_y(ly),
        .alm_ram_count(c0), .alm_logic_count(c1), .recover_pct_x10(c2)
    );
    assign rdata   = ram_full[7:0];
    assign logic_y = ly[11:4];
endmodule
