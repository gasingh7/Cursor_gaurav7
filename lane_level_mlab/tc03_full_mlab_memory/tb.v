`timescale 1ns / 1ps
module tb_tc03;
    reg clk; initial clk=0; always #5 clk=~clk;
    reg we; reg [4:0] waddr,raddr; reg [23:0] wdata; wire [23:0] rdata;
    wire [3:0] alm_ram, alm_logic; wire [9:0] recover_x10;
    integer pass_cnt, fail_cnt, i;

    tc03_design dut (
        .clk(clk),.we(we),.waddr(waddr),.wdata(wdata),.raddr(raddr),.rdata(rdata),
        .alm_ram_count(alm_ram),.alm_logic_count(alm_logic),.recover_pct_x10(recover_x10)
    );

    task tick; begin @(posedge clk); #1; end endtask

    initial begin
        $display("==== TC03 full MLAB memory (0 recovery) ====");
        pass_cnt=0; fail_cnt=0; we=0; waddr=0; wdata=0; raddr=0;
        repeat(2) tick;

        if (alm_ram!==12) begin $display("FAIL alm_ram"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;
        if (alm_logic!==0) begin $display("FAIL alm_logic"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;
        if (recover_x10!==0) begin $display("FAIL recover"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;

        for (i=0;i<32;i=i+1) begin
            we=1; waddr=i[4:0]; wdata={i[7:0],i[7:0]^8'h55,i[7:0]^8'hAA}; tick;
        end
        we=0;
        for (i=0;i<32;i=i+1) begin
            raddr=i[4:0]; #1;
            if (rdata !== {i[7:0],i[7:0]^8'h55,i[7:0]^8'hAA}) begin
                $display("FAIL @%0d got=%h", i, rdata); fail_cnt=fail_cnt+1;
            end else pass_cnt=pass_cnt+1;
        end

        $display("TC03 RESULT: %0d PASS / %0d FAIL", pass_cnt, fail_cnt);
        if (fail_cnt) $finish(1); else $finish(0);
    end
endmodule
