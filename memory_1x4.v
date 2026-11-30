// =============================================================================
// 1x4 Memory (depth = 4 locations, width = 1 bit)
// Synchronous write, asynchronous read
// Forced into MLAB via ramstyle attribute (use QSF for exact MLAB_Xy_Yz)
// =============================================================================

module memory_1x4 (
    input  wire       clk,
    input  wire       we,          // write enable (active high)
    input  wire [1:0] addr,        // address: 00, 01, 10, 11
    input  wire       din,         // 1-bit data in
    output wire       dout         // 1-bit data out
);

    // Implement in MLAB (not M9K/M10K block RAM, not scattered LAB FFs)
    (* ramstyle = "MLAB" *)
    reg mem [0:3];
    reg dout;

    // Synchronous write + synchronous read (needed for MLAB inference)
    always @(posedge clk) begin
        if (we)
            mem[addr] <= din;
        dout <= mem[addr];
    end

endmodule
