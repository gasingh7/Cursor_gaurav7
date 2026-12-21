// =============================================================================
// Module: top / top_RTL
// Description:
//   Two independent 2-to-1 muxes with input registers and four output
//   registers (two per mux), matching the SYNTHESIS / RTL naming style.
//
//   Inputs are flopped (like a_reg/b_reg in the reference), then muxed,
//   then captured into the four output registers.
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

    // Four registered outputs (two per mux)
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

    // Four registered outputs (two per mux)
    output reg  [WIDTH-1:0] out0_reg0,
    output reg  [WIDTH-1:0] out0_reg1,
    output reg  [WIDTH-1:0] out1_reg0,
    output reg  [WIDTH-1:0] out1_reg1
);

`endif

    // Input registers (same style as a_reg / b_reg in the reference)
    reg [WIDTH-1:0] in0_a_reg;
    reg [WIDTH-1:0] in0_b_reg;
    reg             sel0_reg;
    reg [WIDTH-1:0] in1_a_reg;
    reg [WIDTH-1:0] in1_b_reg;
    reg             sel1_reg;

    wire [WIDTH-1:0] mux0_y;
    wire [WIDTH-1:0] mux1_y;

    // ---- Two 2x1 muxes (combinational, like and_gate) ----
    mux2x1 #(.WIDTH(WIDTH)) u_mux0 (
        .d0  (in0_a_reg),
        .d1  (in0_b_reg),
        .sel (sel0_reg),
        .y   (mux0_y)
    );

    mux2x1 #(.WIDTH(WIDTH)) u_mux1 (
        .d0  (in1_a_reg),
        .d1  (in1_b_reg),
        .sel (sel1_reg),
        .y   (mux1_y)
    );

    // ---- Input + output registers (async active-high reset) ----
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            in0_a_reg <= {WIDTH{1'b0}};
            in0_b_reg <= {WIDTH{1'b0}};
            sel0_reg  <= 1'b0;
            in1_a_reg <= {WIDTH{1'b0}};
            in1_b_reg <= {WIDTH{1'b0}};
            sel1_reg  <= 1'b0;

            out0_reg0 <= {WIDTH{1'b0}};
            out0_reg1 <= {WIDTH{1'b0}};
            out1_reg0 <= {WIDTH{1'b0}};
            out1_reg1 <= {WIDTH{1'b0}};
        end else begin
            // Capture inputs
            in0_a_reg <= in0_a;
            in0_b_reg <= in0_b;
            sel0_reg  <= sel0;
            in1_a_reg <= in1_a;
            in1_b_reg <= in1_b;
            sel1_reg  <= sel1;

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
