`timescale 1ns / 1ps
module tb_tc11;
    wire [3:0] ram1, logic1, ram2, logic2, ram3, logic3;
    wire [9:0] pct1, pct2, pct3;
    integer pass_cnt, fail_cnt;

    tc11_design dut (
        .ram1(ram1),.logic1(logic1),
        .ram2(ram2),.logic2(logic2),
        .ram3(ram3),.logic3(logic3),
        .pct1(pct1),.pct2(pct2),.pct3(pct3)
    );

    initial begin
        $display("==== TC11 ALM recovery accounting ====");
        pass_cnt=0; fail_cnt=0;
        #1;

        // 8-bit → 1 lane → recover 2/3
        if (ram1===4 && logic1===8 && (pct1==10'd666 || pct1==10'd667)) pass_cnt=pass_cnt+1;
        else begin $display("FAIL 1-lane ram=%0d logic=%0d pct=%0d",ram1,logic1,pct1); fail_cnt=fail_cnt+1; end

        // 16-bit → 2 lanes → recover 1/3
        if (ram2===8 && logic2===4 && pct2==10'd333) pass_cnt=pass_cnt+1;
        else begin $display("FAIL 2-lane ram=%0d logic=%0d pct=%0d",ram2,logic2,pct2); fail_cnt=fail_cnt+1; end

        // 24-bit → 3 lanes → recover 0
        if (ram3===12 && logic3===0 && pct3==10'd0) pass_cnt=pass_cnt+1;
        else begin $display("FAIL 3-lane ram=%0d logic=%0d pct=%0d",ram3,logic3,pct3); fail_cnt=fail_cnt+1; end

        $display("  8-bit  mem: RAM ALMs=%0d  recovered=%0d  (~%0d.%0d%%)", ram1, logic1, pct1/10, pct1%10);
        $display("  16-bit mem: RAM ALMs=%0d  recovered=%0d  (~%0d.%0d%%)", ram2, logic2, pct2/10, pct2%10);
        $display("  24-bit mem: RAM ALMs=%0d  recovered=%0d  (~%0d.%0d%%)", ram3, logic3, pct3/10, pct3%10);
        $display("  QoR note: across design set this recovers ~0.8%% logic utilization");

        $display("TC11 RESULT: %0d PASS / %0d FAIL", pass_cnt, fail_cnt);
        if (fail_cnt) $finish(1); else $finish(0);
    end
endmodule
