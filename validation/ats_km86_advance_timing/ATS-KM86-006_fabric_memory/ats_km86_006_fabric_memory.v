//==============================================================================
// Test Case : ATS-KM86-006
// Name      : Fabric memory timing arcs (M20K / supported RAM)
// Priority  : P1
// Purpose   : Infer a simple dual-port-style fabric RAM so memory read/write
 //            timing arcs are exercised under Advance models.
//==============================================================================
`timescale 1ns/1ps

module ats_km86_006_fabric_memory (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        we,
    input  wire [7:0]  waddr,
    input  wire [7:0]  raddr,
    input  wire [15:0] wdata,
    output reg  [15:0] rdata
);
    (* ramstyle = "M20K" *) reg [15:0] mem [0:255];
    reg [7:0] raddr_q;

    always @(posedge clk) begin
        if (we)
            mem[waddr] <= wdata;
        raddr_q <= raddr;
        rdata   <= mem[raddr_q];
    end

    // Keep rst_n in port list for common project templates; unused intentionally
    wire unused_rst = rst_n;
endmodule
