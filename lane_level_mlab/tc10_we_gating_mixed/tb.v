`timescale 1ns / 1ps
module tb_tc10;
    reg clk; initial clk=0; always #5 clk=~clk;
    reg we; reg [4:0] waddr,raddr; reg [7:0] wdata; wire [7:0] rdata;
    reg [3:0] logic_a0; wire logic_y0;
    integer pass_cnt, fail_cnt;

    tc10_design dut (
        .clk(clk),.we(we),.waddr(waddr),.wdata(wdata),.raddr(raddr),.rdata(rdata),
        .logic_a0(logic_a0),.logic_y0(logic_y0)
    );
    task tick; begin @(posedge clk); #1; end endtask

    initial begin
        $display("==== TC10 WE gating + mixed logic ====");
        pass_cnt=0; fail_cnt=0; we=0; waddr=0; wdata=0; raddr=0; logic_a0=0;
        repeat(2) tick;

        we=1; waddr=5'd9; wdata=8'h3C; tick; we=0;
        // attempt overwrite with we=0
        waddr=5'd9; wdata=8'h00; tick;
        raddr=5'd9; #1;
        if (rdata!==8'h3C) begin $display("FAIL WE gate"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;

        // logic still works while we=0
        logic_a0=4'b0011; #1;
        if (logic_y0!==1'b1) begin $display("FAIL logic"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;
        logic_a0=4'b0001; #1;
        if (logic_y0!==1'b0) begin $display("FAIL logic0"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;

        // re-enable write
        we=1; waddr=5'd9; wdata=8'h55; tick; we=0;
        raddr=5'd9; #1;
        if (rdata!==8'h55) begin $display("FAIL rewrite"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;

        $display("TC10 RESULT: %0d PASS / %0d FAIL", pass_cnt, fail_cnt);
        if (fail_cnt) $finish(1); else $finish(0);
    end
endmodule
