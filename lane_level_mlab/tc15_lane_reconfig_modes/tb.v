`timescale 1ns / 1ps
module tb_tc15;
    reg clk; initial clk=0; always #5 clk=~clk;
    reg [2:0] we_mask; reg [4:0] addr; reg [23:0] wdata;
    wire [23:0] d001, d010, d100, d101;
    wire [3:0] lc001, lc010, lc100, lc101;
    integer pass_cnt, fail_cnt;

    tc15_design dut (
        .clk(clk), .we_mask(we_mask), .addr(addr), .wdata(wdata),
        .rdata_m001(d001), .rdata_m010(d010), .rdata_m100(d100), .rdata_m101(d101),
        .logic_cnt_001(lc001), .logic_cnt_010(lc010),
        .logic_cnt_100(lc100), .logic_cnt_101(lc101)
    );
    task tick; begin @(posedge clk); #1; end endtask

    initial begin
        $display("==== TC15 lane mode bit-pattern coverage ====");
        pass_cnt=0; fail_cnt=0; we_mask=0; addr=0; wdata=0;
        repeat(2) tick;

        // Recovery counts
        if (lc001!==8) begin $display("FAIL lc001"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;
        if (lc010!==8) begin $display("FAIL lc010"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;
        if (lc100!==8) begin $display("FAIL lc100"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;
        if (lc101!==4) begin $display("FAIL lc101"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;

        // Write each active RAM lane uniquely
        we_mask=3'b111; addr=5'd7;
        wdata=24'hAA_55_F0; tick;
        we_mask=3'b000; addr=5'd7; #1;

        // m001: only lane0 RAM → [7:0] valid, upper 0
        if (d001[7:0]!==8'hF0 || d001[23:8]!==16'h0) begin
            $display("FAIL m001 %h", d001); fail_cnt=fail_cnt+1;
        end else pass_cnt=pass_cnt+1;

        // m010: only lane1 → [15:8]
        if (d010[15:8]!==8'h55 || d010[7:0]!==8'h0 || d010[23:16]!==8'h0) begin
            $display("FAIL m010 %h", d010); fail_cnt=fail_cnt+1;
        end else pass_cnt=pass_cnt+1;

        // m100: only lane2 → [23:16]
        if (d100[23:16]!==8'hAA || d100[15:0]!==16'h0) begin
            $display("FAIL m100 %h", d100); fail_cnt=fail_cnt+1;
        end else pass_cnt=pass_cnt+1;

        // m101: lanes 0 and 2
        if (d101[7:0]!==8'hF0 || d101[23:16]!==8'hAA || d101[15:8]!==8'h0) begin
            $display("FAIL m101 %h", d101); fail_cnt=fail_cnt+1;
        end else pass_cnt=pass_cnt+1;

        $display("TC15 RESULT: %0d PASS / %0d FAIL", pass_cnt, fail_cnt);
        if (fail_cnt) $finish(1); else $finish(0);
    end
endmodule
