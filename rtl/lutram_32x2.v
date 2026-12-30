//-----------------------------------------------------------------------------
// KM MLAB LUT-RAM — classic ALE mode: 32 depth x 2 bits
// Models one ALE configured as 32x2 simple dual-port LUT-RAM.
// Inference style: async read, sync write (typical MLAB/LUT-RAM).
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module lutram_32x2 (
    input  wire        clk,
    input  wire        we,          // write enable
    input  wire [4:0]  waddr,       // write address (0..31)
    input  wire [1:0]  wdata,       // write data (2-bit)
    input  wire [4:0]  raddr,       // read address (0..31)
    output wire [1:0]  rdata        // read data (async)
);

    (* ramstyle = "MLAB", ram_block_type = "MLAB" *)
    reg [1:0] mem [0:31];

    integer i;
    initial begin
        for (i = 0; i < 32; i = i + 1)
            mem[i] = 2'b00;
    end

    always @(posedge clk) begin
        if (we)
            mem[waddr] <= wdata;
    end

    assign rdata = mem[raddr];

endmodule
