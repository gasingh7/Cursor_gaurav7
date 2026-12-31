`timescale 1ns / 1ps
module tb_tc04;
    reg clk; initial clk=0; always #5 clk=~clk;
    reg we, logic_ce; reg [4:0] waddr,raddr; reg [7:0] wdata; wire [7:0] rdata;
    reg [31:0] logic_a; wire [7:0] logic_y;
    integer pass_cnt, fail_cnt, i;
    reg [7:0] shadow [0:31];

    tc04_design dut (
        .clk(clk),.we(we),.waddr(waddr),.wdata(wdata),.raddr(raddr),.rdata(rdata),
        .logic_ce(logic_ce),.logic_a(logic_a),.logic_y(logic_y)
    );

    task tick; begin @(posedge clk); #1; end endtask

    initial begin
        $display("==== TC04 concurrent mixed RAM + logic ====");
        pass_cnt=0; fail_cnt=0;
        we=0; logic_ce=1; waddr=0; wdata=0; raddr=0; logic_a=0;
        for (i=0;i<32;i=i+1) shadow[i]=0;
        repeat(2) tick;

        // Same-cycle style: write RAM while exercising logic
        for (i=0;i<32;i=i+1) begin
            we=1; waddr=i[4:0]; wdata=(i*7); shadow[i]=(i*7);
            logic_a[1:0] = i[1:0];
            tick;
            // OR2 expected on logic_y[0]
            if (logic_y[0] !== (i[0]|i[1])) begin
                $display("FAIL logic during wr i=%0d", i); fail_cnt=fail_cnt+1;
            end else pass_cnt=pass_cnt+1;
        end
        we=0;
        for (i=0;i<32;i=i+1) begin
            raddr=i[4:0];
            logic_a[1:0]=2'b11; // force logic=1
            #1;
            if (rdata !== shadow[i]) begin $display("FAIL ram i=%0d",i); fail_cnt=fail_cnt+1; end
            else pass_cnt=pass_cnt+1;
            if (logic_y[0] !== 1'b1) begin $display("FAIL logic hold"); fail_cnt=fail_cnt+1; end
            else pass_cnt=pass_cnt+1;
        end

        $display("TC04 RESULT: %0d PASS / %0d FAIL", pass_cnt, fail_cnt);
        if (fail_cnt) $finish(1); else $finish(0);
    end
endmodule
