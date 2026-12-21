// =============================================================================
// Module: mux2x1
// 1-bit 2-to-1 multiplexer (combinational)
// =============================================================================

module mux2x1 (
    input  wire d0,
    input  wire d1,
    input  wire sel,
    output wire y
);

    assign y = sel ? d1 : d0;

endmodule
