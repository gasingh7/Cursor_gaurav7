// =============================================================================
// Module: mux2x1
// Description:
//   Parameterized 2-to-1 multiplexer.
//   When sel == 0, y = d0; when sel == 1, y = d1.
// =============================================================================

module mux2x1 #(
    parameter WIDTH = 8
) (
    input  wire [WIDTH-1:0] d0,
    input  wire [WIDTH-1:0] d1,
    input  wire             sel,
    output wire [WIDTH-1:0] y
);

    assign y = sel ? d1 : d0;

endmodule
