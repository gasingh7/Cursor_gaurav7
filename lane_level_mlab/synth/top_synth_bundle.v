//-----------------------------------------------------------------------------
// Quartus single-file bundle: top + all mlab_* dependencies
// Add ONLY this file to the Quartus project to avoid Error(16045).
// Note: behavioral model for validation — not an Intel hard primitive.
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

//-----------------------------------------------------------------------------
// Single ALM in LUT-RAM mode: 32 depth x 2 bits (classic MLAB ALE)
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module mlab_alm_lutram (
    input  wire       clk,
    input  wire       we,
    input  wire [4:0] waddr,
    input  wire [1:0] wdata,
    input  wire [4:0] raddr,
    output wire [1:0] rdata
);
    (* ramstyle = "MLAB" *)
    reg [1:0] mem [0:31];
    integer i;
    initial for (i = 0; i < 32; i = i + 1) mem[i] = 2'b00;

    always @(posedge clk)
        if (we) mem[waddr] <= wdata;

    assign rdata = mem[raddr];
endmodule

//-----------------------------------------------------------------------------
// Single ALM in general LUT (logic) mode — recovered from MLAB when lane
// is not used as LUT-RAM. Models a LUT4 + optional register.
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module mlab_alm_logic (
    input  wire       clk,
    input  wire       reg_ce,     // register clock enable
    input  wire       use_reg,    // 1 = registered, 0 = combo
    input  wire [3:0] lut_mask,   // selects which of 16 LUT entries via a[3:0]
    // For a true LUT4 we need 16 config bits; expose full truth table:
    input  wire [15:0] lut_init,
    input  wire [3:0]  a,
    output wire        y
);
    wire lut_out = lut_init[{a}];
    reg  y_q;

    always @(posedge clk)
        if (reg_ce) y_q <= lut_out;

    assign y = use_reg ? y_q : lut_out;
endmodule

//-----------------------------------------------------------------------------
// Lane-level LUT-RAM: 4 ALMs → 32 depth x 8 bits
// This is the KM MLAB lane (4xALM) memory configuration.
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module mlab_lane_lutram (
    input  wire       clk,
    input  wire       we,
    input  wire [4:0] waddr,
    input  wire [7:0] wdata,
    input  wire [4:0] raddr,
    output wire [7:0] rdata
);
    genvar g;
    generate
        for (g = 0; g < 4; g = g + 1) begin : alm
            mlab_alm_lutram u_alm (
                .clk   (clk),
                .we    (we),
                .waddr (waddr),
                .wdata (wdata[2*g +: 2]),
                .raddr (raddr),
                .rdata (rdata[2*g +: 2])
            );
        end
    endgenerate
endmodule

//-----------------------------------------------------------------------------
// Lane of 4 ALMs in general logic (LUT) mode — recovered third of MLAB.
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module mlab_lane_logic (
    input  wire         clk,
    input  wire         reg_ce,
    input  wire [3:0]   use_reg,      // per-ALM
    input  wire [63:0]  lut_init,     // 4 x 16-bit LUT init (ALM0 in [15:0])
    input  wire [15:0]  a,            // 4 x 4-bit inputs
    output wire [3:0]   y
);
    genvar g;
    generate
        for (g = 0; g < 4; g = g + 1) begin : alm
            mlab_alm_logic u_alm (
                .clk      (clk),
                .reg_ce   (reg_ce),
                .use_reg  (use_reg[g]),
                .lut_mask (4'h0),
                .lut_init (lut_init[16*g +: 16]),
                .a        (a[4*g +: 4]),
                .y        (y[g])
            );
        end
    endgenerate
endmodule

//-----------------------------------------------------------------------------
// KM MLAB with lane-level (4xALM) mixed-mode configuration
//
// Model: 3 lanes x 4 ALMs = 12 ALMs (thirds map cleanly):
//   lane_mode[k] = 0 → lane k is LUT (logic) — recovered
//   lane_mode[k] = 1 → lane k is LUT-RAM (32x8)
//
// Examples:
//   8-bit mem  → 1 RAM lane  → recover 2/3 of MLAB for logic
//   16-bit mem → 2 RAM lanes → recover 1/3 of MLAB for logic
//   24-bit mem → 3 RAM lanes → no recovery
//
// Recovered ALM fraction ≈ (num_logic_lanes / 3); QoR claim ~0.8% util.
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module mlab_mixed #(
    // Static per-lane mode (synthesis-time / config-time)
    parameter [2:0] LANE_MODE = 3'b001  // bit0=lane0 ... ; 1=RAM, 0=logic
) (
    input  wire         clk,

    // Shared / per-RAM-lane memory ports (only active lanes used)
    input  wire [2:0]   ram_we,
    input  wire [4:0]   ram_waddr,
    input  wire [23:0]  ram_wdata,   // 8 bits per lane: [7:0]=L0,[15:8]=L1,[23:16]=L2
    input  wire [4:0]   ram_raddr,
    output wire [23:0]  ram_rdata,

    // Logic ports for recovered lanes
    input  wire         logic_ce,
    input  wire [11:0]  logic_use_reg, // 4 bits per lane
    input  wire [191:0] logic_lut_init,// 64 bits per lane
    input  wire [47:0]  logic_a,       // 16 bits per lane
    output wire [11:0]  logic_y,       // 4 bits per lane

    // Status: how many ALMs recovered for logic
    output wire [3:0]   alm_ram_count,    // 0,4,8,12
    output wire [3:0]   alm_logic_count,  // 12 - alm_ram_count
    output wire [9:0]   recover_pct_x10   // (logic/12)*1000 → e.g. 666 = 66.6%
);

    //--------------------------------------------------------------------
    // Accounting
    //--------------------------------------------------------------------
    localparam integer N_RAM_LANES =
        LANE_MODE[0] + LANE_MODE[1] + LANE_MODE[2];
    localparam integer N_LOGIC_LANES = 3 - N_RAM_LANES;

    assign alm_ram_count   = N_RAM_LANES * 4;
    assign alm_logic_count = N_LOGIC_LANES * 4;
    // percent * 10: (logic_alms / 12) * 1000
    assign recover_pct_x10 = (N_LOGIC_LANES * 10'd1000) / 10'd3;

    //--------------------------------------------------------------------
    // Lane 0
    //--------------------------------------------------------------------
    generate
        if (LANE_MODE[0]) begin : l0_ram
            mlab_lane_lutram u_ram (
                .clk(clk), .we(ram_we[0]),
                .waddr(ram_waddr), .wdata(ram_wdata[7:0]),
                .raddr(ram_raddr), .rdata(ram_rdata[7:0])
            );
            assign logic_y[3:0] = 4'b0;
        end else begin : l0_logic
            mlab_lane_logic u_logic (
                .clk(clk), .reg_ce(logic_ce),
                .use_reg(logic_use_reg[3:0]),
                .lut_init(logic_lut_init[63:0]),
                .a(logic_a[15:0]),
                .y(logic_y[3:0])
            );
            assign ram_rdata[7:0] = 8'b0;
        end
    endgenerate

    //--------------------------------------------------------------------
    // Lane 1
    //--------------------------------------------------------------------
    generate
        if (LANE_MODE[1]) begin : l1_ram
            mlab_lane_lutram u_ram (
                .clk(clk), .we(ram_we[1]),
                .waddr(ram_waddr), .wdata(ram_wdata[15:8]),
                .raddr(ram_raddr), .rdata(ram_rdata[15:8])
            );
            assign logic_y[7:4] = 4'b0;
        end else begin : l1_logic
            mlab_lane_logic u_logic (
                .clk(clk), .reg_ce(logic_ce),
                .use_reg(logic_use_reg[7:4]),
                .lut_init(logic_lut_init[127:64]),
                .a(logic_a[31:16]),
                .y(logic_y[7:4])
            );
            assign ram_rdata[15:8] = 8'b0;
        end
    endgenerate

    //--------------------------------------------------------------------
    // Lane 2
    //--------------------------------------------------------------------
    generate
        if (LANE_MODE[2]) begin : l2_ram
            mlab_lane_lutram u_ram (
                .clk(clk), .we(ram_we[2]),
                .waddr(ram_waddr), .wdata(ram_wdata[23:16]),
                .raddr(ram_raddr), .rdata(ram_rdata[23:16])
            );
            assign logic_y[11:8] = 4'b0;
        end else begin : l2_logic
            mlab_lane_logic u_logic (
                .clk(clk), .reg_ce(logic_ce),
                .use_reg(logic_use_reg[11:8]),
                .lut_init(logic_lut_init[191:128]),
                .a(logic_a[47:32]),
                .y(logic_y[11:8])
            );
            assign ram_rdata[23:16] = 8'b0;
        end
    endgenerate

endmodule

//-----------------------------------------------------------------------------
// top — TC01-style: 1 RAM lane (8-bit) + 2 logic lanes (2/3 recovered)
//-----------------------------------------------------------------------------
module top (
    input  wire        clk,
    input  wire        we,
    input  wire [4:0]  waddr,
    input  wire [7:0]  wdata,
    input  wire [4:0]  raddr,
    output wire [7:0]  rdata,
    input  wire [31:0] logic_a,
    output wire [7:0]  logic_y,
    output wire [3:0]  alm_ram_count,
    output wire [3:0]  alm_logic_count,
    output wire [9:0]  recover_pct_x10
);
    wire [23:0] ram_rdata_full;
    wire [11:0] logic_y_full;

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
        .logic_a({logic_a, 16'h0}),
        .logic_y(logic_y_full),
        .alm_ram_count(alm_ram_count),
        .alm_logic_count(alm_logic_count),
        .recover_pct_x10(recover_pct_x10)
    );

    assign rdata   = ram_rdata_full[7:0];
    assign logic_y = logic_y_full[11:4];
endmodule
