`timescale 1ns/1ps

module top_tb;

parameter clkPer      = 10;   // 10 ns
parameter numOfCycles = 200;

    reg  clk;
    reg  rst;
    reg  in_a, in_b, sel0;
    reg  in_c, in_d, sel1;
    reg  en0_reg0, en0_reg1;
    reg  en1_reg0, en1_reg1;

    wire out_0, out_1, out_2, out_3;
    wire out_0_net, out_1_net, out_2_net, out_3_net;

    integer fail, pass;

    // DUT - RTL
    top_RTL RTL (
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

    // DUT - Netlist (provide synthesized `top` netlist at compile time)
    top NETLIST (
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
        .out_0    (out_0_net),
        .out_1    (out_1_net),
        .out_2    (out_2_net),
        .out_3    (out_3_net)
    );

    // Clock Generation (10 ns period)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        // Initial values
        rst      = 1;
        in_a     = 0;
        in_b     = 0;
        sel0     = 0;
        in_c     = 0;
        in_d     = 0;
        sel1     = 0;
        en0_reg0 = 0;
        en0_reg1 = 0;
        en1_reg0 = 0;
        en1_reg1 = 0;
        fail     = 0;
        pass     = 0;

        // Hold reset for 2 clock cycles
        #5;
        rst = 0;
    end

    always @(negedge clk) begin

          // Directed data / select / enable combinations (rst deasserted)
          #(clkPer*2)  rst = 0; in_a = 0; in_b = 0; sel0 = 0; in_c = 0; in_d = 0; sel1 = 0;
                       en0_reg0 = 1; en0_reg1 = 1; en1_reg0 = 1; en1_reg1 = 1;
          #(clkPer*2)  rst = 0; in_a = 0; in_b = 1; sel0 = 0; in_c = 0; in_d = 1; sel1 = 0;
                       en0_reg0 = 1; en0_reg1 = 1; en1_reg0 = 1; en1_reg1 = 1;
          #(clkPer*2)  rst = 0; in_a = 1; in_b = 0; sel0 = 0; in_c = 1; in_d = 0; sel1 = 0;
                       en0_reg0 = 1; en0_reg1 = 1; en1_reg0 = 1; en1_reg1 = 1;
          #(clkPer*2)  rst = 0; in_a = 1; in_b = 1; sel0 = 0; in_c = 1; in_d = 1; sel1 = 0;
                       en0_reg0 = 1; en0_reg1 = 1; en1_reg0 = 1; en1_reg1 = 1;

          // sel = 1 paths
          #(clkPer*2)  rst = 0; in_a = 0; in_b = 1; sel0 = 1; in_c = 0; in_d = 1; sel1 = 1;
                       en0_reg0 = 1; en0_reg1 = 1; en1_reg0 = 1; en1_reg1 = 1;
          #(clkPer*2)  rst = 0; in_a = 1; in_b = 0; sel0 = 1; in_c = 1; in_d = 0; sel1 = 1;
                       en0_reg0 = 1; en0_reg1 = 1; en1_reg0 = 1; en1_reg1 = 1;

          // Partial enables (hold some regs)
          #(clkPer*2)  rst = 0; in_a = 1; in_b = 0; sel0 = 0; in_c = 0; in_d = 1; sel1 = 1;
                       en0_reg0 = 1; en0_reg1 = 0; en1_reg0 = 0; en1_reg1 = 1;
          #(clkPer*2)  rst = 0; in_a = 0; in_b = 1; sel0 = 1; in_c = 1; in_d = 0; sel1 = 0;
                       en0_reg0 = 0; en0_reg1 = 1; en1_reg0 = 1; en1_reg1 = 0;

          // Reset asserted with data/enable corners
          #(clkPer*2)  rst = 1; in_a = 0; in_b = 0; sel0 = 0; in_c = 0; in_d = 0; sel1 = 0;
                       en0_reg0 = 0; en0_reg1 = 0; en1_reg0 = 0; en1_reg1 = 0;
          #(clkPer*2)  rst = 1; in_a = 0; in_b = 1; sel0 = 1; in_c = 0; in_d = 1; sel1 = 1;
                       en0_reg0 = 1; en0_reg1 = 1; en1_reg0 = 1; en1_reg1 = 1;
          #(clkPer*2)  rst = 1; in_a = 1; in_b = 0; sel0 = 0; in_c = 1; in_d = 0; sel1 = 0;
                       en0_reg0 = 1; en0_reg1 = 0; en1_reg0 = 0; en1_reg1 = 1;
          #(clkPer*2)  rst = 1; in_a = 1; in_b = 1; sel0 = 1; in_c = 1; in_d = 1; sel1 = 1;
                       en0_reg0 = 1; en0_reg1 = 1; en1_reg0 = 1; en1_reg1 = 1;

          #(clkPer*2)  rst = 0;
                       en0_reg0 = 1; en0_reg1 = 1; en1_reg0 = 1; en1_reg1 = 1;

    // Asserted reset timing corners

           #(clkPer*(7.0/4.0))  rst = 1;    // High before negedge
           #(clkPer*1)
           #(clkPer*(3.0/5.0))  rst = 0;    // low before next posedge
           #(clkPer*1)
          #(clkPer*(13/20))  rst = 1;     // High at negedge
          #(clkPer*2)
          #(clkPer*(3.0/20))  rst = 0;     // low just after next posedge
          #(clkPer*2)
          #(clkPer*(7.0/10))  rst = 1;     // High before posedge
          #(clkPer*2)
          #(clkPer*(3.0/5.0))  rst = 0;     // low before next negedge
          #(clkPer*2)
          #(clkPer*(11/10))  rst = 1;     // High at negedge
          #(clkPer*2)
          #(clkPer*(2.0/5.0))  rst = 0;     // low just before next posedge

     end

    always @(posedge clk or posedge rst) begin
        #(clkPer/10);
        if ((out_0 === out_0_net) &&
            (out_1 === out_1_net) &&
            (out_2 === out_2_net) &&
            (out_3 === out_3_net)) begin
            pass = pass + 1;
            $display($realtime,
                     "  Okay :  DUT out=%0d%0d%0d%0d, Model out=%0d%0d%0d%0d",
                     out_0, out_1, out_2, out_3,
                     out_0_net, out_1_net, out_2_net, out_3_net);
        end else begin
            fail = fail + 1;
            $display($realtime,
                     "  Mismatch :  DUT out=%0d%0d%0d%0d, Model out=%0d%0d%0d%0d",
                     out_0, out_1, out_2, out_3,
                     out_0_net, out_1_net, out_2_net, out_3_net);
        end
    end

    initial begin
        #(numOfCycles * clkPer);

        $display("-------------------------------------------------------------");
        $display("\n    **** Pass Vectors =%d, Failing Vectors =%d", pass, fail);

        if (fail === 0)
          $display("---------    Simulation Passed ------- %d ns", $time);
        else
          $display("******** ERROR : SIMULATION FAILED ******** %d ns", $time);
        $display("--------------------------------------------------------------");
        $finish;
    end

endmodule
