// =============================================================================
// Testbench: tb_top  (instantiates top_RTL — no SYNTHESIS define)
// =============================================================================
`timescale 1ns/1ps

module tb_top;
    reg  clk;
    reg  rst;
    reg  in_a, in_b, sel0;
    reg  in_c, in_d, sel1;
    reg  en0_reg0, en0_reg1;
    reg  en1_reg0, en1_reg1;

    wire out_0, out_1, out_2, out_3;

    integer errors;

    top_RTL uut (
        .clk      (clk),
        .rst      (rst),
        .in_a     (in_a),
        .in_b     (in_b),
        .sel0     (sel0),
        .in_c     (in_c),
        .in_d     (in_d),
        .sel1     (sel1),
        .en0_reg0 (en0_reg0),
        .en0_reg1 (en0_reg1),
        .en1_reg0 (en1_reg0),
        .en1_reg1 (en1_reg1),
        .out_0    (out_0),
        .out_1    (out_1),
        .out_2    (out_2),
        .out_3    (out_3)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    task check;
        input       got;
        input       exp;
        input [8*40-1:0] name;
        begin
            if (got !== exp) begin
                $display("FAIL: %0s got=%b exp=%b @%0t", name, got, exp, $time);
                errors = errors + 1;
            end else begin
                $display("PASS: %0s = %b", name, got);
            end
        end
    endtask

    initial begin
        errors   = 0;
        rst      = 1;
        in_a = 0; in_b = 0; sel0 = 0;
        in_c = 0; in_d = 0; sel1 = 0;
        en0_reg0 = 0; en0_reg1 = 0;
        en1_reg0 = 0; en1_reg1 = 0;

        repeat (2) @(posedge clk);
        rst = 0;
        @(posedge clk);
        #1;

        check(out_0, 1'b0, "reset out_0");
        check(out_1, 1'b0, "reset out_1");
        check(out_2, 1'b0, "reset out_2");
        check(out_3, 1'b0, "reset out_3");

        // Mux0 sel0=0 -> in_a=1 into both regs
        in_a = 1'b1; in_b = 1'b0; sel0 = 0;
        en0_reg0 = 1; en0_reg1 = 1;
        @(posedge clk);
        #1;
        check(out_0, 1'b1, "mux0 sel0=0 -> out_0");
        check(out_1, 1'b1, "mux0 sel0=0 -> out_1");

        // Mux0 sel0=1 -> in_b=0 into reg_1 only
        sel0 = 1;
        en0_reg0 = 0; en0_reg1 = 1;
        @(posedge clk);
        #1;
        check(out_0, 1'b1, "mux0 hold out_0");
        check(out_1, 1'b0, "mux0 sel0=1 -> out_1");

        // Mux1 sel1=1 -> in_d=1 into both regs
        in_c = 1'b0; in_d = 1'b1; sel1 = 1;
        en0_reg0 = 0; en0_reg1 = 0;
        en1_reg0 = 1; en1_reg1 = 1;
        @(posedge clk);
        #1;
        check(out_2, 1'b1, "mux1 sel1=1 -> out_2");
        check(out_3, 1'b1, "mux1 sel1=1 -> out_3");

        // Mux1 sel1=0 -> in_c=0 into reg_2 only
        sel1 = 0;
        en1_reg0 = 1; en1_reg1 = 0;
        @(posedge clk);
        #1;
        check(out_2, 1'b0, "mux1 sel1=0 -> out_2");
        check(out_3, 1'b1, "mux1 hold out_3");

        check(out_0, 1'b1, "mux0 side undisturbed out_0");
        check(out_1, 1'b0, "mux0 side undisturbed out_1");

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", errors);

        $finish;
    end
endmodule
