// =============================================================================
// 1x16 Memory (depth = 16 locations, width = 1 bit)
// Synchronous write + synchronous read (needed for MLAB inference)
// Forced into MLAB via ramstyle attribute (use QSF for exact MLAB_Xy_Yz)
// =============================================================================

module memory_1x16 (
    input  wire       clk,
    input  wire       we,          // write enable (active high)
    input  wire [3:0] addr,        // address: 0000 .. 1111
    input  wire       din,         // 1-bit data in
    output reg        dout         // 1-bit data out
);

    // Implement in MLAB (not M9K/M10K block RAM, not scattered LAB FFs)
    (* ramstyle = "MLAB" *)
    reg mem [0:15];

    always @(posedge clk) begin
        if (we)
            mem[addr] <= din;
        dout <= mem[addr];
    end

endmodule
