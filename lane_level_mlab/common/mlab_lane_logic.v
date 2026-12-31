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
