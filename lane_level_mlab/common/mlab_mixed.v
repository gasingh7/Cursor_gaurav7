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
