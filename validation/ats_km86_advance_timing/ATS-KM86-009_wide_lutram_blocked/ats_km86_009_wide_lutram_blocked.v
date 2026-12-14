//==============================================================================
// Test Case : ATS-KM86-009
// Name      : Wide LUTRAM blocked messaging
// Priority  : P2
// Purpose   : NEGATIVE case. Request LUTRAM with byte-enable width > 8 to hit
//             the blocked wide-LUTRAM path (altera_syncram / u2b2) described in
 //            KM IDSB- fabric compilation release notes.
// Expected  : Expected error for oversized LUTRAM; no IE.
//==============================================================================
`timescale 1ns/1ps

module ats_km86_009_wide_lutram_blocked (
    input  wire         clk,
    input  wire         we,
    input  wire [5:0]   addr,
    input  wire [127:0] wdata,
    input  wire [15:0]  be,   // 16 byte-enables (> 8) to force wide LUTRAM case
    output reg  [127:0] rdata
);
    // Intentionally attribute as MLAB/LUTRAM with wide byte enables
    (* ramstyle = "logic" *) reg [127:0] lutram [0:63];
    integer bi;

    always @(posedge clk) begin
        if (we) begin
            for (bi = 0; bi < 16; bi = bi + 1) begin
                if (be[bi])
                    lutram[addr][bi*8 +: 8] <= wdata[bi*8 +: 8];
            end
        end
        rdata <= lutram[addr];
    end
endmodule
