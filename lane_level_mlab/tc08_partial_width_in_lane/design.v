//-----------------------------------------------------------------------------
// TC08: Partial width inside a RAM lane (e.g. 4-bit of 8-bit lane used)
// Remaining nibble tied; still only 1 lane consumed → 2/3 logic recovery.
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module tc08_design (
    input  wire       clk,
    input  wire       we,
    input  wire [4:0] waddr,
    input  wire [3:0] wdata4,
    input  wire [4:0] raddr,
    output wire [3:0] rdata4,
    output wire [3:0] alm_logic_count
);
    wire [23:0] rf;
    wire [11:0] ly;
    wire [3:0] alm_ram; wire [9:0] pct;

    mlab_mixed #(.LANE_MODE(3'b001)) u_mlab (
        .clk(clk),
        .ram_we({2'b00, we}),
        .ram_waddr(waddr),
        .ram_wdata({16'h0, 4'h0, wdata4}),
        .ram_raddr(raddr),
        .ram_rdata(rf),
        .logic_ce(1'b0),
        .logic_use_reg(12'h0),
        .logic_lut_init(192'h0),
        .logic_a(48'h0),
        .logic_y(ly),
        .alm_ram_count(alm_ram),
        .alm_logic_count(alm_logic_count),
        .recover_pct_x10(pct)
    );
    assign rdata4 = rf[3:0];
endmodule
