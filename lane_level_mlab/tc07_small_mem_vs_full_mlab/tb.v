`timescale 1ns / 1ps
module tb_tc07;
    reg clk; initial clk=0; always #5 clk=~clk;
    reg we; reg [4:0] waddr,raddr; reg [7:0] wdata;
    wire [7:0] rd_lane, rd_legacy;
    wire [3:0] lane_ram, lane_logic, leg_ram, leg_logic;
    integer pass_cnt, fail_cnt, i, saved;

    tc07_design dut (
        .clk(clk),.we(we),.waddr(waddr),.wdata(wdata),.raddr(raddr),
        .rdata_lane(rd_lane),.rdata_legacy(rd_legacy),
        .lane_alm_ram(lane_ram),.lane_alm_logic(lane_logic),
        .legacy_alm_ram(leg_ram),.legacy_alm_logic(leg_logic)
    );

    task tick; begin @(posedge clk); #1; end endtask

    initial begin
        $display("==== TC07 small 8-bit: lane recovery vs full-MLAB ====");
        pass_cnt=0; fail_cnt=0; we=0; waddr=0; wdata=0; raddr=0;
        repeat(2) tick;

        // Functional equivalence of low 8 bits
        for (i=0;i<32;i=i+1) begin
            we=1; waddr=i[4:0]; wdata=i[7:0]^8'hC3; tick;
        end
        we=0;
        for (i=0;i<32;i=i+1) begin
            raddr=i[4:0]; #1;
            if (rd_lane !== rd_legacy) begin
                $display("FAIL data mismatch @%0d", i); fail_cnt=fail_cnt+1;
            end else pass_cnt=pass_cnt+1;
            if (rd_lane !== (i[7:0]^8'hC3)) begin
                $display("FAIL data value @%0d", i); fail_cnt=fail_cnt+1;
            end else pass_cnt=pass_cnt+1;
        end

        // ALM accounting advantage
        if (lane_ram!==4 || lane_logic!==8) begin
            $display("FAIL lane counts ram=%0d logic=%0d", lane_ram, lane_logic); fail_cnt=fail_cnt+1;
        end else pass_cnt=pass_cnt+1;
        if (leg_ram!==12 || leg_logic!==0) begin
            $display("FAIL legacy counts ram=%0d logic=%0d", leg_ram, leg_logic); fail_cnt=fail_cnt+1;
        end else pass_cnt=pass_cnt+1;

        saved = leg_ram - lane_ram; // 8 ALMs saved
        $display("NOTE: lane-level recovers %0d ALMs for logic (vs legacy full MLAB)", saved);
        if (saved !== 8) begin $display("FAIL saved ALMs"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;

        $display("TC07 RESULT: %0d PASS / %0d FAIL", pass_cnt, fail_cnt);
        if (fail_cnt) $finish(1); else $finish(0);
    end
endmodule
