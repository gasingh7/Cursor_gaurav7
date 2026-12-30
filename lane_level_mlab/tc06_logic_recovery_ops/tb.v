`timescale 1ns / 1ps
module tb_tc06;
    reg clk; initial clk=0; always #5 clk=~clk;
    reg [15:0] a; wire [3:0] y;
    integer pass_cnt, fail_cnt;
    integer i0, i1;

    tc06_design dut (.clk(clk), .a(a), .y(y));

    initial begin
        $display("==== TC06 recovered logic ops AND/OR/XOR/NOT ====");
        pass_cnt=0; fail_cnt=0; a=0; #20;

        for (i0=0; i0<2; i0=i0+1)
        for (i1=0; i1<2; i1=i1+1) begin
            a = 16'h0;
            a[0] = i0[0]; a[1] = i1[0];
            a[4] = i0[0]; a[5] = i1[0];
            a[8] = i0[0]; a[9] = i1[0];
            a[12]= i0[0];
            #1;
            if (y[0] !== (i0[0] & i1[0])) begin $display("FAIL AND"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;
            if (y[1] !== (i0[0] | i1[0])) begin $display("FAIL OR");  fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;
            if (y[2] !== (i0[0] ^ i1[0])) begin $display("FAIL XOR"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;
            if (y[3] !== ~i0[0])           begin $display("FAIL NOT"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;
        end

        $display("TC06 RESULT: %0d PASS / %0d FAIL", pass_cnt, fail_cnt);
        if (fail_cnt) $finish(1); else $finish(0);
    end
endmodule
