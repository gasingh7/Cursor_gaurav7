`timescale 1ns / 1ps
module tb_tc05;
    reg clk; initial clk=0; always #5 clk=~clk;
    reg we; reg [4:0] addr; reg [7:0] wdata; wire [7:0] rdata;
    wire [23:0] ram_full; reg [31:0] logic_a; wire [7:0] logic_y;
    integer pass_cnt, fail_cnt, i;

    tc05_design dut (
        .clk(clk),.we(we),.addr(addr),.wdata(wdata),.rdata(rdata),
        .ram_rdata_full(ram_full),.logic_a(logic_a),.logic_y(logic_y)
    );

    task tick; begin @(posedge clk); #1; end endtask

    initial begin
        $display("==== TC05 lane isolation ====");
        pass_cnt=0; fail_cnt=0; we=0; addr=0; wdata=0; logic_a=0;
        repeat(2) tick;

        // Hammer RAM; upper ram_rdata bytes must stay 0 (logic lanes)
        for (i=0;i<16;i=i+1) begin
            we=1; addr=i[4:0]; wdata=8'hFF; tick;
            if (ram_full[23:8] !== 16'h0) begin
                $display("FAIL upper ram lanes leaked %h", ram_full[23:8]); fail_cnt=fail_cnt+1;
            end else pass_cnt=pass_cnt+1;
        end
        we=0;

        // Logic buffer of a[0] independent of RAM
        logic_a = 32'h0; logic_a[0]=1'b1; #1;
        if (logic_y[0]!==1'b1) begin $display("FAIL logic1"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;
        addr=5'd0; #1; // change ram addr only
        if (logic_y[0]!==1'b1) begin $display("FAIL logic disturbed"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;
        logic_a[0]=1'b0; #1;
        if (logic_y[0]!==1'b0) begin $display("FAIL logic0"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;

        // RAM still correct
        addr=5'd5; #1;
        if (rdata!==8'hFF) begin $display("FAIL ram"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;

        $display("TC05 RESULT: %0d PASS / %0d FAIL", pass_cnt, fail_cnt);
        if (fail_cnt) $finish(1); else $finish(0);
    end
endmodule
