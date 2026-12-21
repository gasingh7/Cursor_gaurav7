// =============================================================================
// Testbench: tb_dual_mux_four_reg
// =============================================================================
`timescale 1ns/1ps

module tb_dual_mux_four_reg;
    localparam WIDTH = 8;

    reg             clk;
    reg             rst_n;

    reg  [WIDTH-1:0] in0_a, in0_b;
    reg              sel0;
    reg  [WIDTH-1:0] in1_a, in1_b;
    reg              sel1;

    reg              en0_reg0, en0_reg1;
    reg              en1_reg0, en1_reg1;

    wire [WIDTH-1:0] out0_reg0, out0_reg1;
    wire [WIDTH-1:0] out1_reg0, out1_reg1;

    integer errors;

    dual_mux_four_reg #(.WIDTH(WIDTH)) uut (
        .clk      (clk),
        .rst_n    (rst_n),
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
        input [8*32-1:0]  name;
        begin
            if (got !== exp) begin
                $display("FAIL: %0s got=0x%0h exp=0x%0h @%0t", name, got, exp, $time);
                errors = errors + 1;
            end else begin
                $display("PASS: %0s = 0x%0h", name, got);
            end
        end
    endtask

    initial begin
        errors   = 0;
        rst_n    = 0;
        in0_a    = 8'h00; in0_b = 8'h00; sel0 = 0;
        in1_a    = 8'h00; in1_b = 8'h00; sel1 = 0;
        en0_reg0 = 0; en0_reg1 = 0;
        en1_reg0 = 0; en1_reg1 = 0;

        // Hold reset for a couple of clocks
        repeat (2) @(posedge clk);
        rst_n = 1;
        @(posedge clk);

        check(out0_reg0, 8'h00, "reset out0_reg0");
        check(out0_reg1, 8'h00, "reset out0_reg1");
        check(out1_reg0, 8'h00, "reset out1_reg0");
        check(out1_reg1, 8'h00, "reset out1_reg1");

        // ---- Mux 0 selects in0_a, load both of its registers ----
        in0_a = 8'hA5; in0_b = 8'h5A; sel0 = 0;
        en0_reg0 = 1; en0_reg1 = 1;
        @(posedge clk);
        #1;
        check(out0_reg0, 8'hA5, "mux0 sel0=0 -> out0_reg0");
        check(out0_reg1, 8'hA5, "mux0 sel0=0 -> out0_reg1");

        // ---- Mux 0 selects in0_b, update only out0_reg1 ----
        sel0 = 1;
        en0_reg0 = 0; en0_reg1 = 1;
        @(posedge clk);
        #1;
        check(out0_reg0, 8'hA5, "mux0 hold out0_reg0");
        check(out0_reg1, 8'h5A, "mux0 sel0=1 -> out0_reg1");

        // ---- Mux 1 selects in1_b, load both of its registers ----
        in1_a = 8'h11; in1_b = 8'h22; sel1 = 1;
        en0_reg0 = 0; en0_reg1 = 0;
        en1_reg0 = 1; en1_reg1 = 1;
        @(posedge clk);
        #1;
        check(out1_reg0, 8'h22, "mux1 sel1=1 -> out1_reg0");
        check(out1_reg1, 8'h22, "mux1 sel1=1 -> out1_reg1");

        // ---- Mux 1 selects in1_a, update only out1_reg0 ----
        sel1 = 0;
        en1_reg0 = 1; en1_reg1 = 0;
        @(posedge clk);
        #1;
        check(out1_reg0, 8'h11, "mux1 sel1=0 -> out1_reg0");
        check(out1_reg1, 8'h22, "mux1 hold out1_reg1");

        // Confirm mux0 side was undisturbed
        check(out0_reg0, 8'hA5, "mux0 side undisturbed out0_reg0");
        check(out0_reg1, 8'h5A, "mux0 side undisturbed out0_reg1");

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", errors);

        $finish;
    end
endmodule
