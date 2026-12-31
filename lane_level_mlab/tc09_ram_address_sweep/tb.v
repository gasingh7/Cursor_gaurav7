`timescale 1ns / 1ps
module tb_tc09;
    reg clk; initial clk=0; always #5 clk=~clk;
    reg we; reg [4:0] waddr,raddr; reg [7:0] wdata; wire [7:0] rdata;
    integer pass_cnt, fail_cnt, i;
    reg [7:0] shadow [0:31];

    tc09_design dut (.clk(clk),.we(we),.waddr(waddr),.wdata(wdata),.raddr(raddr),.rdata(rdata));
    task tick; begin @(posedge clk); #1; end endtask

    initial begin
        $display("==== TC09 RAM address sweep + boundaries ====");
        pass_cnt=0; fail_cnt=0; we=0; waddr=0; wdata=0; raddr=0;
        repeat(2) tick;

        for (i=0;i<32;i=i+1) begin
            shadow[i] = {i[4:0], i[2:0]};
            we=1; waddr=i[4:0]; wdata=shadow[i]; tick;
        end
        we=0;

        // boundaries first
        raddr=5'd0;  #1;
        if (rdata!==shadow[0]) begin $display("FAIL @0"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;
        raddr=5'd31; #1;
        if (rdata!==shadow[31]) begin $display("FAIL @31"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;

        for (i=0;i<32;i=i+1) begin
            raddr=i[4:0]; #1;
            if (rdata!==shadow[i]) begin $display("FAIL @%0d got=%h exp=%h",i,rdata,shadow[i]); fail_cnt=fail_cnt+1; end
            else pass_cnt=pass_cnt+1;
        end

        $display("TC09 RESULT: %0d PASS / %0d FAIL", pass_cnt, fail_cnt);
        if (fail_cnt) $finish(1); else $finish(0);
    end
endmodule
