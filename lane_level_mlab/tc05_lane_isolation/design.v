//-----------------------------------------------------------------------------
// TC05: Lane isolation — RAM lane activity must not corrupt logic lanes
// and unused RAM byte lanes stay zero when only lane0 is RAM.
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module tc05_design (
    input  wire        clk,
    input  wire        we,
    input  wire [4:0]  addr,
    input  wire [7:0]  wdata,
    output wire [7:0]  rdata,
    output wire [23:0] ram_rdata_full,
    input  wire [31:0] logic_a,
    output wire [7:0]  logic_y
);
    wire [11:0] ly;
    wire [3:0] c0,c1; wire [9:0] c2;
    localparam [191:0] LUT_BUF0 = {12{16'hAAAA}}; // y = a[0]

    mlab_mixed #(.LANE_MODE(3'b001)) u_mlab (
        .clk(clk),
        .ram_we({2'b00, we}),
        .ram_waddr(addr),
        .ram_wdata({16'hFFFF, wdata}), // upper lanes should ignore / read 0
        .ram_raddr(addr),
        .ram_rdata(ram_rdata_full),
        .logic_ce(1'b1),
        .logic_use_reg(12'h0),
        .logic_lut_init(LUT_BUF0),
        .logic_a({logic_a, 16'h0}),
        .logic_y(ly),
        .alm_ram_count(c0),.alm_logic_count(c1),.recover_pct_x10(c2)
    );
    assign rdata   = ram_rdata_full[7:0];
    assign logic_y = ly[11:4];
endmodule
