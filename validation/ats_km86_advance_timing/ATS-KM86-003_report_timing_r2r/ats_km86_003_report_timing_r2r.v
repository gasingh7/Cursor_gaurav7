//==============================================================================
// Test Case : ATS-KM86-003
// Name      : report_timing on fabric register-to-register paths
// Priority  : P0
// Purpose   : Multi-stage fabric pipeline that yields measurable R2R paths for
//             report_timing / Setup-Hold reports under Advance timing models.
//==============================================================================
`timescale 1ns/1ps

module ats_km86_003_report_timing_r2r (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [31:0] din,
    output reg  [31:0] dout
);
    reg [31:0] s0, s1, s2, s3;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            s0   <= 32'h0;
            s1   <= 32'h0;
            s2   <= 32'h0;
            s3   <= 32'h0;
            dout <= 32'h0;
        end else begin
            // Combinational fabric ops between registers to create R2R arcs
            s0   <= din;
            s1   <= (s0 + 32'h1) ^ {s0[15:0], s0[31:16]};
            s2   <= s1 + {s1[7:0], s1[31:8]};
            s3   <= s2 ^ (s2 << 1);
            dout <= s3;
        end
    end
endmodule
