// =============================================================================
// 1x4 Memory (depth = 4 locations, width = 1 bit)
// Synchronous write, asynchronous read
// Forced into LAB logic (not block RAM) via ramstyle attribute
// =============================================================================

module memory_1x4 (
    input  wire       clk,
    input  wire       we,          // write enable (active high)
    input  wire [1:0] addr,        // address: 00, 01, 10, 11
    input  wire       din,         // 1-bit data in
    output wire       dout         // 1-bit data out
);

    // Keep in LAB registers (logic), not M9K/M10K block RAM
    (* ramstyle = "logic" *)
    reg mem [0:3];

    // Synchronous write
    always @(posedge clk) begin
        if (we)
            mem[addr] <= din;
    end

    // Asynchronous read
    assign dout = mem[addr];

endmodule
