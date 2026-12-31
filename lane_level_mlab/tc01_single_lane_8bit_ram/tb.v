//-----------------------------------------------------------------------------
// TC01 TB: 8-bit RAM in 1 lane + 2/3 logic recovery
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module tb_tc01;
    reg clk; initial clk = 0; always #5 clk = ~clk;

    reg        we;
    reg  [4:0] waddr, raddr;
    reg  [7:0] wdata;
    wire [7:0] rdata;
    reg  [31:0] logic_a;
    wire [7:0]  logic_y;
    wire [3:0]  alm_ram, alm_logic;
    wire [9:0]  recover_x10;

    integer pass_cnt, fail_cnt, i;

    tc01_design dut (
        .clk(clk), .we(we), .waddr(waddr), .wdata(wdata),
        .raddr(raddr), .rdata(rdata),
        .logic_a(logic_a), .logic_y(logic_y),
        .alm_ram_count(alm_ram), .alm_logic_count(alm_logic),
        .recover_pct_x10(recover_x10)
    );

    task tick; begin @(posedge clk); #1; end endtask

    task check8;
        input [8*48-1:0] tag; input [7:0] got, exp;
        begin
            if (got !== exp) begin
                $display("FAIL %0s got=%h exp=%h", tag, got, exp);
                fail_cnt = fail_cnt + 1;
            end else pass_cnt = pass_cnt + 1;
        end
    endtask

    initial begin
        $display("==== TC01 single-lane 8-bit RAM + 2/3 logic recovery ====");
        pass_cnt = 0; fail_cnt = 0;
        we = 0; waddr = 0; wdata = 0; raddr = 0; logic_a = 0;
        repeat (3) tick;

        // Accounting: 4 RAM ALMs, 8 logic ALMs, ~66.7% recovered
        if (alm_ram !== 4) begin $display("FAIL alm_ram=%0d", alm_ram); fail_cnt=fail_cnt+1; end
        else pass_cnt = pass_cnt + 1;
        if (alm_logic !== 8) begin $display("FAIL alm_logic=%0d", alm_logic); fail_cnt=fail_cnt+1; end
        else pass_cnt = pass_cnt + 1;
        if (recover_x10 !== 10'd666 && recover_x10 !== 10'd667) begin
            $display("FAIL recover_x10=%0d (expect ~667)", recover_x10); fail_cnt=fail_cnt+1;
        end else pass_cnt = pass_cnt + 1;

        // RAM write/read
        we = 1; waddr = 5'd3; wdata = 8'hA5; tick; we = 0;
        raddr = 5'd3; #1; check8("ram@3", rdata, 8'hA5);

        we = 1; waddr = 5'd31; wdata = 8'h5A; tick; we = 0;
        raddr = 5'd31; #1; check8("ram@31", rdata, 8'h5A);

        // Recovered logic: each ALM is AND2 of its a[1:0]
        // lane1 alm0 uses logic_a[3:0], expect y[0]=a[0]&a[1]
        logic_a = 32'h0;
        logic_a[1:0] = 2'b11; #1;
        if (logic_y[0] !== 1'b1) begin $display("FAIL logic AND"); fail_cnt=fail_cnt+1; end
        else pass_cnt = pass_cnt + 1;
        logic_a[1:0] = 2'b10; #1;
        if (logic_y[0] !== 1'b0) begin $display("FAIL logic AND0"); fail_cnt=fail_cnt+1; end
        else pass_cnt = pass_cnt + 1;

        // Fill & verify all 32 locations
        for (i = 0; i < 32; i = i + 1) begin
            we = 1; waddr = i[4:0]; wdata = i[7:0] ^ 8'h3C; tick;
        end
        we = 0;
        for (i = 0; i < 32; i = i + 1) begin
            raddr = i[4:0]; #1;
            check8("sweep", rdata, i[7:0] ^ 8'h3C);
        end

        $display("TC01 RESULT: %0d PASS / %0d FAIL", pass_cnt, fail_cnt);
        if (fail_cnt) $finish(1); else $finish(0);
    end
endmodule
