`timescale 1ns / 1ps
module tb_tc13;
    reg clk; initial clk=0; always #5 clk=~clk;
    reg we; reg [4:0] waddr,raddr; reg [7:0] wdata; wire [7:0] rdata;
    integer pass_cnt, fail_cnt;

    tc13_design dut (.clk(clk),.we(we),.waddr(waddr),.wdata(wdata),.raddr(raddr),.rdata(rdata));
    task tick; begin @(posedge clk); #1; end endtask

    initial begin
        $display("==== TC13 RDW + simultaneous R/W ====");
        pass_cnt=0; fail_cnt=0; we=0; waddr=0; wdata=0; raddr=0;
        repeat(2) tick;

        // seed
        we=1; waddr=5'd4; wdata=8'h11; tick;
        we=1; waddr=5'd5; wdata=8'h22; tick;

        // RDW same address — new data after clock (write-first model)
        we=1; waddr=5'd4; wdata=8'h33; raddr=5'd4; tick;
        if (rdata!==8'h33) begin $display("FAIL RDW new-data"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;

        // Simultaneous R/W different addresses
        we=1; waddr=5'd6; wdata=8'h44; raddr=5'd5; tick;
        if (rdata!==8'h22) begin $display("FAIL sim-read"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;
        we=0; raddr=5'd6; #1;
        if (rdata!==8'h44) begin $display("FAIL sim-write"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;

        $display("TC13 RESULT: %0d PASS / %0d FAIL", pass_cnt, fail_cnt);
        if (fail_cnt) $finish(1); else $finish(0);
    end
endmodule
