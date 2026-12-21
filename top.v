// =============================================================================
// Module: top / top_RTL
// Description:
//   Two 2-to-1 muxes (combinational) and four output registers only.
//   No input registers. Total regs = 4, total combo blocks = 2 (the muxes).
//
//   Mux 0:  {in0_a, in0_b} --sel0--> mux0_y --> {out0_reg0, out0_reg1}
//   Mux 1:  {in1_a, in1_b} --sel1--> mux1_y --> {out1_reg0, out1_reg1}
// =============================================================================

`ifdef SYNTHESIS

module top #(
    parameter WIDTH = 1
) (
    input  wire             clk,
    input  wire             reset,      // Active-high asynchronous reset

    // Mux 0 inputs / select
    input  wire [WIDTH-1:0] in0_a,
    input  wire [WIDTH-1:0] in0_b,
    input  wire             sel0,

    // Mux 1 inputs / select
    input  wire [WIDTH-1:0] in1_a,
    input  wire [WIDTH-1:0] in1_b,
    input  wire             sel1,

    // Write enables for the four output registers
    input  wire             en0_reg0,
    input  wire             en0_reg1,
    input  wire             en1_reg0,
    input  wire             en1_reg1,

    // Four registered outputs (two per mux) — only flops in this design
    output reg  [WIDTH-1:0] out0_reg0,
    output reg  [WIDTH-1:0] out0_reg1,
    output reg  [WIDTH-1:0] out1_reg0,
    output reg  [WIDTH-1:0] out1_reg1
);

`else

module top_RTL #(
    parameter WIDTH = 1
) (
    input  wire             clk,
    input  wire             reset,      // Active-high asynchronous reset

    // Mux 0 inputs / select
    input  wire [WIDTH-1:0] in0_a,
    input  wire [WIDTH-1:0] in0_b,
    input  wire             sel0,

    // Mux 1 inputs / select
    input  wire [WIDTH-1:0] in1_a,
    input  wire [WIDTH-1:0] in1_b,
    input  wire             sel1,

    // Write enables for the four output registers
    input  wire             en0_reg0,
    input  wire             en0_reg1,
    input  wire             en1_reg0,
    input  wire             en1_reg1,

    // Four registered outputs (two per mux) — only flops in this design
    output reg  [WIDTH-1:0] out0_reg0,
    output reg  [WIDTH-1:0] out0_reg1,
    output reg  [WIDTH-1:0] out1_reg0,
    output reg  [WIDTH-1:0] out1_reg1
);

`endif

    // Combinational mux outputs (2 combo blocks total)
    wire [WIDTH-1:0] mux0_y;
    wire [WIDTH-1:0] mux1_y;

    // ---- Two 2x1 muxes (combinational only) ----
    mux2x1 #(.WIDTH(WIDTH)) u_mux0 (
        .d0  (in0_a),
        .d1  (in0_b),
        .sel (sel0),
        .y   (mux0_y)
    );

    mux2x1 #(.WIDTH(WIDTH)) u_mux1 (
        .d0  (in1_a),
        .d1  (in1_b),
        .sel (sel1),
        .y   (mux1_y)
    );

    // ---- Four output registers only (two connected to each mux) ----
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            out0_reg0 <= {WIDTH{1'b0}};
            out0_reg1 <= {WIDTH{1'b0}};
            out1_reg0 <= {WIDTH{1'b0}};
            out1_reg1 <= {WIDTH{1'b0}};
        end else begin
            // Mux 0 → out0_reg0 / out0_reg1
            if (en0_reg0)
                out0_reg0 <= mux0_y;
            if (en0_reg1)
                out0_reg1 <= mux0_y;

            // Mux 1 → out1_reg0 / out1_reg1
            if (en1_reg0)
                out1_reg0 <= mux1_y;
            if (en1_reg1)
                out1_reg1 <= mux1_y;
        end
    end

endmodule
