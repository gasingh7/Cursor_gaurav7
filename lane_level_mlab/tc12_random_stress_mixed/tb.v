`timescale 1ns / 1ps
module tb_tc12;
    reg clk; initial clk=0; always #5 clk=~clk;
    reg we; reg [4:0] waddr,raddr; reg [15:0] wdata; wire [15:0] rdata;
    reg [15:0] logic_a; wire [3:0] logic_y;
    integer pass_cnt, fail_cnt, i;
    reg [31:0] lfsr;
    reg [15:0] shadow [0:31];

    tc12_design dut (
        .clk(clk),.we(we),.waddr(waddr),.wdata(wdata),.raddr(raddr),.rdata(rdata),
        .logic_a(logic_a),.logic_y(logic_y)
    );
    task tick; begin @(posedge clk); #1; end endtask

    initial begin
        $display("==== TC12 random stress mixed mode ====");
        pass_cnt=0; fail_cnt=0; lfsr=32'hDEAD_BEEF;
        we=0; waddr=0; wdata=0; raddr=0; logic_a=0;
        for (i=0;i<32;i=i+1) begin shadow[i]=0; we=1; waddr=i[4:0]; wdata=0; tick; end
        we=0; repeat(2) tick;

        for (i=0;i<300;i=i+1) begin
            lfsr = {lfsr[30:0], lfsr[31]^lfsr[21]^lfsr[1]^lfsr[0]};
            logic_a[1:0] = lfsr[9:8];
            if (lfsr[0]) begin
                we=1; waddr=lfsr[5:1]; wdata=lfsr[21:6]; shadow[lfsr[5:1]]=lfsr[21:6];
                tick; we=0;
            end else begin
                we=0; raddr=lfsr[5:1]; #1;
                if (rdata !== shadow[lfsr[5:1]]) begin
                    $display("FAIL ram i=%0d", i); fail_cnt=fail_cnt+1;
                end else pass_cnt=pass_cnt+1;
                if (logic_y[0] !== (logic_a[0]^logic_a[1])) begin
                    $display("FAIL logic i=%0d", i); fail_cnt=fail_cnt+1;
                end else pass_cnt=pass_cnt+1;
                tick;
            end
        end

        $display("TC12 RESULT: %0d PASS / %0d FAIL", pass_cnt, fail_cnt);
        if (fail_cnt) $finish(1); else $finish(0);
    end
endmodule
