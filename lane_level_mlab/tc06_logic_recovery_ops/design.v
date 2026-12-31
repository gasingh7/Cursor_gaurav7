//-----------------------------------------------------------------------------
// TC06: Recovered logic ALMs implement AND/OR/XOR/NOT across a lane
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module tc06_design (
    input  wire       clk,
    input  wire [15:0] a,     // 4 ALMs x 4 inputs
    output wire [3:0]  y      // alm0=AND2, alm1=OR2, alm2=XOR2, alm3=NOT a0
);
    wire [23:0] ram_unused;
    wire [11:0] ly;
    wire [3:0] c0,c1; wire [9:0] c2;

    // Only lane2 is logic (with 2 RAM lanes for a realistic mixed MLAB)
    // Pack inits into lane2's 64-bit slot [191:128]
    localparam [15:0] I_AND = 16'h8888;
    localparam [15:0] I_OR  = 16'hEEEE;
    localparam [15:0] I_XOR = 16'h6666;
    localparam [15:0] I_NOT = 16'h5555; // y = ~a[0]
    localparam [191:0] LUTS = {I_NOT, I_XOR, I_OR, I_AND, {8{16'h0000}}};

    mlab_mixed #(.LANE_MODE(3'b011)) u_mlab (
        .clk(clk),
        .ram_we(3'b000),
        .ram_waddr(5'h0),
        .ram_wdata(24'h0),
        .ram_raddr(5'h0),
        .ram_rdata(ram_unused),
        .logic_ce(1'b1),
        .logic_use_reg(12'h0),
        .logic_lut_init(LUTS),
        .logic_a({a, 32'h0}),
        .logic_y(ly),
        .alm_ram_count(c0),.alm_logic_count(c1),.recover_pct_x10(c2)
    );
    assign y = ly[11:8];
endmodule
