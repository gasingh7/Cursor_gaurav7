//-----------------------------------------------------------------------------
// KM MLAB LUT-RAM — wide ALE mode: 16 depth x 4 bits
// Doubles LUT-RAM width vs 32x2 by trading depth for width at ALE-level.
// Same total bits per ALE (64), but 4-bit wide datapath → fewer MLABs for
// wide/shallow LUT-RAM (claimed 10–20% MLAB reduction across QoR set).
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module lutram_16x4 (
    input  wire        clk,
    input  wire        we,          // write enable
    input  wire [3:0]  waddr,       // write address (0..15)
    input  wire [3:0]  wdata,       // write data (4-bit wide)
    input  wire [3:0]  raddr,       // read address (0..15)
    output wire [3:0]  rdata        // read data (async)
);

    (* ramstyle = "MLAB", ram_block_type = "MLAB" *)
    reg [3:0] mem [0:15];

    integer i;
    initial begin
        for (i = 0; i < 16; i = i + 1)
            mem[i] = 4'b0000;
    end

    always @(posedge clk) begin
        if (we)
            mem[waddr] <= wdata;
    end

    assign rdata = mem[raddr];

endmodule
