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
