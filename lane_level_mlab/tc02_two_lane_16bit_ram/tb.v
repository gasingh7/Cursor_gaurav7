`timescale 1ns / 1ps
module tb_tc02;
    reg clk; initial clk=0; always #5 clk=~clk;
    reg we; reg [4:0] waddr,raddr; reg [15:0] wdata; wire [15:0] rdata;
    reg [15:0] logic_a; wire [3:0] logic_y;
    wire [3:0] alm_ram, alm_logic; wire [9:0] recover_x10;
    integer pass_cnt, fail_cnt, i;

    tc02_design dut (
        .clk(clk),.we(we),.waddr(waddr),.wdata(wdata),.raddr(raddr),.rdata(rdata),
        .logic_a(logic_a),.logic_y(logic_y),
        .alm_ram_count(alm_ram),.alm_logic_count(alm_logic),.recover_pct_x10(recover_x10)
    );

    task tick; begin @(posedge clk); #1; end endtask
    task check16;
        input [8*40-1:0] tag; input [15:0] got, exp;
        begin
            if (got !== exp) begin $display("FAIL %0s %h!=%h",tag,got,exp); fail_cnt=fail_cnt+1; end
            else pass_cnt=pass_cnt+1;
        end
    endtask

    initial begin
        $display("==== TC02 two-lane 16-bit RAM + 1/3 logic recovery ====");
        pass_cnt=0; fail_cnt=0; we=0; waddr=0; wdata=0; raddr=0; logic_a=0;
        repeat(3) tick;

        if (alm_ram!==8) begin $display("FAIL alm_ram"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;
        if (alm_logic!==4) begin $display("FAIL alm_logic"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;
        if (recover_x10!==10'd333) begin $display("FAIL recover=%0d",recover_x10); fail_cnt=fail_cnt+1; end
        else pass_cnt=pass_cnt+1;

        we=1; waddr=5'd1; wdata=16'hBEEF; tick; we=0;
        raddr=5'd1; #1; check16("ram@1", rdata, 16'hBEEF);

        for (i=0;i<32;i=i+1) begin
            we=1; waddr=i[4:0]; wdata={i[7:0],i[7:0]^8'hFF}; tick;
        end
        we=0;
        for (i=0;i<32;i=i+1) begin
            raddr=i[4:0]; #1; check16("sweep", rdata, {i[7:0],i[7:0]^8'hFF});
        end

        // recovered XOR2: y[0]=a[0]^a[1]
        logic_a[1:0]=2'b01; #1;
        if (logic_y[0]!==1'b1) begin $display("FAIL xor"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;
        logic_a[1:0]=2'b11; #1;
        if (logic_y[0]!==1'b0) begin $display("FAIL xor0"); fail_cnt=fail_cnt+1; end else pass_cnt=pass_cnt+1;

        $display("TC02 RESULT: %0d PASS / %0d FAIL", pass_cnt, fail_cnt);
        if (fail_cnt) $finish(1); else $finish(0);
    end
endmodule
