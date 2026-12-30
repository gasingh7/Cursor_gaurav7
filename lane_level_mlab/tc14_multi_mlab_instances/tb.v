`timescale 1ns / 1ps
module tb_tc14;
    reg clk; initial clk=0; always #5 clk=~clk;
    reg we_a, we_b; reg [4:0] addr_a, addr_b;
    reg [7:0] wdata_a, wdata_b; wire [7:0] rdata_a, rdata_b;
    reg [3:0] la, lb; wire ya, yb;
    integer pass_cnt, fail_cnt;

    tc14_design dut (
        .clk(clk), .we_a(we_a), .we_b(we_b),
        .addr_a(addr_a), .addr_b(addr_b),
        .wdata_a(wdata_a), .wdata_b(wdata_b),
        .rdata_a(rdata_a), .rdata_b(rdata_b),
        .la(la), .lb(lb), .ya(ya), .yb(yb)
    );
    task tick; begin @(posedge clk); #1; end endtask

    initial begin
        $display("==== TC14 multi-MLAB instance isolation ====");
        pass_cnt=0; fail_cnt=0;
        we_a=0; we_b=0; addr_a=0; addr_b=0; wdata_a=0; wdata_b=0; la=0; lb=0;
        repeat(2) tick;

        we_a=1; addr_a=5'd2; wdata_a=8'hA1; tick; we_a=0;
        we_b=1; addr_b=5'd2; wdata_b=8'hB2; tick; we_b=0;
        addr_a=5'd2; addr_b=5'd2; #1;
        if (rdata_a!==8'hA1) begin $display("FAIL A"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;
        if (rdata_b!==8'hB2) begin $display("FAIL B"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;

        // Update only A; B holds
        we_a=1; addr_a=5'd2; wdata_a=8'h00; tick; we_a=0;
        addr_a=5'd2; addr_b=5'd2; #1;
        if (rdata_a!==8'h00) begin $display("FAIL A upd"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;
        if (rdata_b!==8'hB2) begin $display("FAIL B isol"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;

        la=4'b0001; lb=4'b0000; #1;
        if (ya!==1'b1) begin $display("FAIL ya"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;
        if (yb!==1'b0) begin $display("FAIL yb"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;

        $display("TC14 RESULT: %0d PASS / %0d FAIL", pass_cnt, fail_cnt);
        if (fail_cnt) $finish(1); else $finish(0);
    end
endmodule
