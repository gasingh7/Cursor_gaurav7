//-----------------------------------------------------------------------------
// TC12: Random stress — mixed 16-bit RAM + recovered logic lane
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module tc12_design (
    input  wire        clk,
    input  wire        we,
    input  wire [4:0]  waddr,
    input  wire [15:0] wdata,
    input  wire [4:0]  raddr,
    output wire [15:0] rdata,
    input  wire [15:0] logic_a,
    output wire [3:0]  logic_y
);
    wire [23:0] rf; wire [11:0] ly; wire [3:0] c0,c1; wire [9:0] c2;
    localparam [191:0] LUT_XOR2 = {12{16'h6666}};

    mlab_mixed #(.LANE_MODE(3'b011)) u_mlab (
        .clk(clk), .ram_we({1'b0, we, we}), .ram_waddr(waddr),
        .ram_wdata({8'h0, wdata}), .ram_raddr(raddr), .ram_rdata(rf),
        .logic_ce(1'b1), .logic_use_reg(12'h0), .logic_lut_init(LUT_XOR2),
        .logic_a({logic_a, 32'h0}), .logic_y(ly),
        .alm_ram_count(c0), .alm_logic_count(c1), .recover_pct_x10(c2)
    );
    assign rdata   = rf[15:0];
    assign logic_y = ly[11:8];
endmodule
