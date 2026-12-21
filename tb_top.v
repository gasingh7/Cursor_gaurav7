// =============================================================================
// Testbench: tb_top  (instantiates top_RTL — no SYNTHESIS define)
// Pipeline: input regs → mux → output regs  →  needs 2 clocks after stimulus
// =============================================================================
`timescale 1ns/1ps

module tb_top;
    localparam WIDTH = 1;

    reg             clk;
    reg             reset;

    reg  [WIDTH-1:0] in0_a, in0_b;
    reg              sel0;
    reg  [WIDTH-1:0] in1_a, in1_b;
    reg              sel1;

    reg              en0_reg0, en0_reg1;
    reg              en1_reg0, en1_reg1;

    wire [WIDTH-1:0] out0_reg0, out0_reg1;
    wire [WIDTH-1:0] out1_reg0, out1_reg1;

    integer errors;

    top_RTL #(.WIDTH(WIDTH)) uut (
        .clk      (clk),
        .reset    (reset),
        .in0_a    (in0_a),
        .in0_b    (in0_b),
        .sel0     (sel0),
        .in1_a    (in1_a),
        .in1_b    (in1_b),
        .sel1     (sel1),
        .en0_reg0 (en0_reg0),
        .en0_reg1 (en0_reg1),
        .en1_reg0 (en1_reg0),
        .en1_reg1 (en1_reg1),
        .out0_reg0(out0_reg0),
        .out0_reg1(out0_reg1),
        .out1_reg0(out1_reg0),
        .out1_reg1(out1_reg1)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    task check;
        input [WIDTH-1:0] got;
        input [WIDTH-1:0] exp;
        input [8*40-1:0]  name;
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
        reset    = 1;
        in0_a    = 1'b0; in0_b = 1'b0; sel0 = 0;
        in1_a    = 1'b0; in1_b = 1'b0; sel1 = 0;
        en0_reg0 = 0; en0_reg1 = 0;
        en1_reg0 = 0; en1_reg1 = 0;

        // Async reset, then release
        repeat (2) @(posedge clk);
        reset = 0;
        @(posedge clk);
        #1;

        check(out0_reg0, 1'b0, "reset out0_reg0");
        check(out0_reg1, 1'b0, "reset out0_reg1");
        check(out1_reg0, 1'b0, "reset out1_reg0");
        check(out1_reg1, 1'b0, "reset out1_reg1");

        // ---- Mux 0 selects in0_a (=1), load both of its registers ----
        // Need 2 clocks: 1 to load input regs, 1 to load output regs
        in0_a = 1'b1; in0_b = 1'b0; sel0 = 0;
        en0_reg0 = 1; en0_reg1 = 1;
        repeat (2) @(posedge clk);
        #1;
        check(out0_reg0, 1'b1, "mux0 sel0=0 -> out0_reg0");
        check(out0_reg1, 1'b1, "mux0 sel0=0 -> out0_reg1");

        // ---- Mux 0 selects in0_b (=0), update only out0_reg1 ----
        sel0 = 1;
        en0_reg0 = 0; en0_reg1 = 1;
        repeat (2) @(posedge clk);
        #1;
        check(out0_reg0, 1'b1, "mux0 hold out0_reg0");
        check(out0_reg1, 1'b0, "mux0 sel0=1 -> out0_reg1");

        // ---- Mux 1 selects in1_b (=1), load both of its registers ----
        in1_a = 1'b0; in1_b = 1'b1; sel1 = 1;
        en0_reg0 = 0; en0_reg1 = 0;
        en1_reg0 = 1; en1_reg1 = 1;
        repeat (2) @(posedge clk);
        #1;
        check(out1_reg0, 1'b1, "mux1 sel1=1 -> out1_reg0");
        check(out1_reg1, 1'b1, "mux1 sel1=1 -> out1_reg1");

        // ---- Mux 1 selects in1_a (=0), update only out1_reg0 ----
        sel1 = 0;
        en1_reg0 = 1; en1_reg1 = 0;
        repeat (2) @(posedge clk);
        #1;
        check(out1_reg0, 1'b0, "mux1 sel1=0 -> out1_reg0");
        check(out1_reg1, 1'b1, "mux1 hold out1_reg1");

        // Confirm mux0 side was undisturbed
        check(out0_reg0, 1'b1, "mux0 side undisturbed out0_reg0");
        check(out0_reg1, 1'b0, "mux0 side undisturbed out0_reg1");

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", errors);

        $finish;
    end
endmodule
