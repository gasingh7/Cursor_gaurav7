// =============================================================================
// Module: top / top_RTL
// Description:
//   Same style as the xor/or reference: ifdef naming, async rst, internal
//   registers, assign to wire outputs.
//
//   2 combinational muxes + 4 registers (2 per mux). Inputs are not registered.
//
//   Mux 0: {in_a, in_b} --sel0--> mux0_y --> {reg_0, reg_1} --> {out_0, out_1}
//   Mux 1: {in_c, in_d} --sel1--> mux1_y --> {reg_2, reg_3} --> {out_2, out_3}
// =============================================================================

`ifdef SYNTHESIS

module top (
    input  wire clk,
    input  wire rst,       // Active-high asynchronous reset
    input  wire in_a,
    input  wire in_b,
    input  wire sel0,
    input  wire in_c,
    input  wire in_d,
    input  wire sel1,
    input  wire en0_reg0,
    input  wire en0_reg1,
    input  wire en1_reg0,
    input  wire en1_reg1,
    output wire out_0,
    output wire out_1,
    output wire out_2,
    output wire out_3
);

`else

module top_RTL (
    input  wire clk,
    input  wire rst,       // Active-high asynchronous reset
    input  wire in_a,
    input  wire in_b,
    input  wire sel0,
    input  wire in_c,
    input  wire in_d,
    input  wire sel1,
    input  wire en0_reg0,
    input  wire en0_reg1,
    input  wire en1_reg0,
    input  wire en1_reg1,
    output wire out_0,
    output wire out_1,
    output wire out_2,
    output wire out_3
);

`endif

    reg  reg_0;
    reg  reg_1;
    reg  reg_2;
    reg  reg_3;

    wire mux0_y;
    wire mux1_y;

    // 2 combinational muxes
    mux2x1 u_mux0 (
        .d0  (in_a),
        .d1  (in_b),
        .sel (sel0),
        .y   (mux0_y)
    );

    mux2x1 u_mux1 (
        .d0  (in_c),
        .d1  (in_d),
        .sel (sel1),
        .y   (mux1_y)
    );

    // 4 registers only (2 per mux)
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            reg_0 <= 1'b0;
            reg_1 <= 1'b0;
            reg_2 <= 1'b0;
            reg_3 <= 1'b0;
        end else begin
            if (en0_reg0)
                reg_0 <= mux0_y;
            if (en0_reg1)
                reg_1 <= mux0_y;

            if (en1_reg0)
                reg_2 <= mux1_y;
            if (en1_reg1)
                reg_3 <= mux1_y;
        end
    end

    assign out_0 = reg_0;
    assign out_1 = reg_1;
    assign out_2 = reg_2;
    assign out_3 = reg_3;

endmodule
