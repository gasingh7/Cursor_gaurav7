`timescale 1ns / 1ps
module tb_tc08;
    reg clk; initial clk=0; always #5 clk=~clk;
    reg we; reg [4:0] waddr,raddr; reg [3:0] wdata4; wire [3:0] rdata4;
    wire [3:0] alm_logic;
    integer pass_cnt, fail_cnt, i;

    tc08_design dut (
        .clk(clk),.we(we),.waddr(waddr),.wdata4(wdata4),
        .raddr(raddr),.rdata4(rdata4),.alm_logic_count(alm_logic)
    );

    task tick; begin @(posedge clk); #1; end endtask

    initial begin
        $display("==== TC08 partial 4-bit width in 8-bit lane ====");
        pass_cnt=0; fail_cnt=0; we=0; waddr=0; wdata4=0; raddr=0;
        repeat(2) tick;

        if (alm_logic!==8) begin $display("FAIL still recover 8 ALMs"); fail_cnt=fail_cnt+1; end
        else pass_cnt=pass_cnt+1;

        for (i=0;i<32;i=i+1) begin
            we=1; waddr=i[4:0]; wdata4=i[3:0]^4'hA; tick;
        end
        we=0;
        for (i=0;i<32;i=i+1) begin
            raddr=i[4:0]; #1;
            if (rdata4 !== (i[3:0]^4'hA)) begin $display("FAIL @%0d",i); fail_cnt=fail_cnt+1; end
            else pass_cnt=pass_cnt+1;
        end

        $display("TC08 RESULT: %0d PASS / %0d FAIL", pass_cnt, fail_cnt);
        if (fail_cnt) $finish(1); else $finish(0);
    end
endmodule
