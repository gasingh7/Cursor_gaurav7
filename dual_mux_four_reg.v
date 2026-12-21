// =============================================================================
// Module: dual_mux_four_reg
// Description:
//   Two independent 2-to-1 muxes. Each mux output fans out to two synchronous
//   output registers (four registers total: two per mux).
//
//   Mux 0:  {in0_a, in0_b} --sel0--> mux0_y --> {out0_reg0, out0_reg1}
//   Mux 1:  {in1_a, in1_b} --sel1--> mux1_y --> {out1_reg0, out1_reg1}
//
//   Per-register write enables allow updating one or both registers after a mux.
// =============================================================================

module dual_mux_four_reg #(
    parameter WIDTH = 8
) (
    input  wire             clk,
    input  wire             rst_n,      // active-low synchronous reset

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

    // Four registered outputs (two per mux)
    output reg  [WIDTH-1:0] out0_reg0,
    output reg  [WIDTH-1:0] out0_reg1,
    output reg  [WIDTH-1:0] out1_reg0,
    output reg  [WIDTH-1:0] out1_reg1
);

    wire [WIDTH-1:0] mux0_y;
    wire [WIDTH-1:0] mux1_y;

    // ---- Two 2x1 muxes ----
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

    // ---- Four output registers (two connected to each mux) ----
    always @(posedge clk) begin
        if (!rst_n) begin
            out0_reg0 <= {WIDTH{1'b0}};
            out0_reg1 <= {WIDTH{1'b0}};
            out1_reg0 <= {WIDTH{1'b0}};
            out1_reg1 <= {WIDTH{1'b0}};
        end else begin
            // Mux 0 → registers out0_reg0 / out0_reg1
            if (en0_reg0)
                out0_reg0 <= mux0_y;
            if (en0_reg1)
                out0_reg1 <= mux0_y;

            // Mux 1 → registers out1_reg0 / out1_reg1
            if (en1_reg0)
                out1_reg0 <= mux1_y;
            if (en1_reg1)
                out1_reg1 <= mux1_y;
        end
    end

endmodule
