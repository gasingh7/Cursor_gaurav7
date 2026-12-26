`timescale 1ns/1ps

module top_tb;

parameter clkPer      = 10;   // 10 ns
parameter numOfCycles = 200;

    reg  clk;
    reg  rst;
    reg  in_a, in_b, sel0;
    reg  in_c, in_d, sel1;
    reg  in_e, in_f, sel2;
    reg  in_g, in_h, sel3;
    reg  in_i, in_j, sel4;
    reg  in_k, in_l, sel5;

    wire out_0,  out_1,  out_2,  out_3;
    wire out_4,  out_5,  out_6,  out_7;
    wire out_8,  out_9,  out_10, out_11;
    wire out_0_net,  out_1_net,  out_2_net,  out_3_net;
    wire out_4_net,  out_5_net,  out_6_net,  out_7_net;
    wire out_8_net,  out_9_net,  out_10_net, out_11_net;

    integer fail, pass;

    top_RTL RTL (
        .clk    (clk),
        .rst    (rst),
        .in_a   (in_a),
        .in_b   (in_b),
        .sel0   (sel0),
        .in_c   (in_c),
        .in_d   (in_d),
        .sel1   (sel1),
        .in_e   (in_e),
        .in_f   (in_f),
        .sel2   (sel2),
        .in_g   (in_g),
        .in_h   (in_h),
        .sel3   (sel3),
        .in_i   (in_i),
        .in_j   (in_j),
        .sel4   (sel4),
        .in_k   (in_k),
        .in_l   (in_l),
        .sel5   (sel5),
        .out_0  (out_0),
        .out_1  (out_1),
        .out_2  (out_2),
        .out_3  (out_3),
        .out_4  (out_4),
        .out_5  (out_5),
        .out_6  (out_6),
        .out_7  (out_7),
        .out_8  (out_8),
        .out_9  (out_9),
        .out_10 (out_10),
        .out_11 (out_11)
    );

    top NETLIST (
        .clk    (clk),
        .rst    (rst),
        .in_a   (in_a),
        .in_b   (in_b),
        .sel0   (sel0),
        .in_c   (in_c),
        .in_d   (in_d),
        .sel1   (sel1),
        .in_e   (in_e),
        .in_f   (in_f),
        .sel2   (sel2),
        .in_g   (in_g),
        .in_h   (in_h),
        .sel3   (sel3),
        .in_i   (in_i),
        .in_j   (in_j),
        .sel4   (sel4),
        .in_k   (in_k),
        .in_l   (in_l),
        .sel5   (sel5),
        .out_0  (out_0_net),
        .out_1  (out_1_net),
        .out_2  (out_2_net),
        .out_3  (out_3_net),
        .out_4  (out_4_net),
        .out_5  (out_5_net),
        .out_6  (out_6_net),
        .out_7  (out_7_net),
        .out_8  (out_8_net),
        .out_9  (out_9_net),
        .out_10 (out_10_net),
        .out_11 (out_11_net)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        rst  = 1;
        in_a = 0; in_b = 0; sel0 = 0;
        in_c = 0; in_d = 0; sel1 = 0;
        in_e = 0; in_f = 0; sel2 = 0;
        in_g = 0; in_h = 0; sel3 = 0;
        in_i = 0; in_j = 0; sel4 = 0;
        in_k = 0; in_l = 0; sel5 = 0;
        fail = 0;
        pass = 0;

        #5;
        rst = 0;
    end

    always @(negedge clk) begin

          #(clkPer*2)  rst = 0;
                       in_a = 0; in_b = 0; sel0 = 0;
                       in_c = 0; in_d = 0; sel1 = 0;
                       in_e = 0; in_f = 0; sel2 = 0;
                       in_g = 0; in_h = 0; sel3 = 0;
                       in_i = 0; in_j = 0; sel4 = 0;
                       in_k = 0; in_l = 0; sel5 = 0;

          #(clkPer*2)  rst = 0;
                       in_a = 0; in_b = 1; sel0 = 0;
                       in_c = 0; in_d = 1; sel1 = 0;
                       in_e = 0; in_f = 1; sel2 = 0;
                       in_g = 0; in_h = 1; sel3 = 0;
                       in_i = 0; in_j = 1; sel4 = 0;
                       in_k = 0; in_l = 1; sel5 = 0;

          #(clkPer*2)  rst = 0;
                       in_a = 1; in_b = 0; sel0 = 0;
                       in_c = 1; in_d = 0; sel1 = 0;
                       in_e = 1; in_f = 0; sel2 = 0;
                       in_g = 1; in_h = 0; sel3 = 0;
                       in_i = 1; in_j = 0; sel4 = 0;
                       in_k = 1; in_l = 0; sel5 = 0;

          #(clkPer*2)  rst = 0;
                       in_a = 1; in_b = 1; sel0 = 0;
                       in_c = 1; in_d = 1; sel1 = 0;
                       in_e = 1; in_f = 1; sel2 = 0;
                       in_g = 1; in_h = 1; sel3 = 0;
                       in_i = 1; in_j = 1; sel4 = 0;
                       in_k = 1; in_l = 1; sel5 = 0;

          #(clkPer*2)  rst = 0;
                       in_a = 0; in_b = 1; sel0 = 1;
                       in_c = 0; in_d = 1; sel1 = 1;
                       in_e = 0; in_f = 1; sel2 = 1;
                       in_g = 0; in_h = 1; sel3 = 1;
                       in_i = 0; in_j = 1; sel4 = 1;
                       in_k = 0; in_l = 1; sel5 = 1;

          #(clkPer*2)  rst = 0;
                       in_a = 1; in_b = 0; sel0 = 1;
                       in_c = 1; in_d = 0; sel1 = 1;
                       in_e = 1; in_f = 0; sel2 = 1;
                       in_g = 1; in_h = 0; sel3 = 1;
                       in_i = 1; in_j = 0; sel4 = 1;
                       in_k = 1; in_l = 0; sel5 = 1;

          #(clkPer*2)  rst = 0;
                       in_a = 1; in_b = 0; sel0 = 0;
                       in_c = 0; in_d = 1; sel1 = 1;
                       in_e = 1; in_f = 0; sel2 = 0;
                       in_g = 0; in_h = 1; sel3 = 1;
                       in_i = 1; in_j = 0; sel4 = 0;
                       in_k = 0; in_l = 1; sel5 = 1;

          #(clkPer*2)  rst = 0;
                       in_a = 0; in_b = 1; sel0 = 1;
                       in_c = 1; in_d = 0; sel1 = 0;
                       in_e = 0; in_f = 1; sel2 = 1;
                       in_g = 1; in_h = 0; sel3 = 0;
                       in_i = 0; in_j = 1; sel4 = 1;
                       in_k = 1; in_l = 0; sel5 = 0;

          #(clkPer*2)  rst = 1;
                       in_a = 0; in_b = 0; sel0 = 0;
                       in_c = 0; in_d = 0; sel1 = 0;
                       in_e = 0; in_f = 0; sel2 = 0;
                       in_g = 0; in_h = 0; sel3 = 0;
                       in_i = 0; in_j = 0; sel4 = 0;
                       in_k = 0; in_l = 0; sel5 = 0;

          #(clkPer*2)  rst = 1;
                       in_a = 0; in_b = 1; sel0 = 1;
                       in_c = 0; in_d = 1; sel1 = 1;
                       in_e = 0; in_f = 1; sel2 = 1;
                       in_g = 0; in_h = 1; sel3 = 1;
                       in_i = 0; in_j = 1; sel4 = 1;
                       in_k = 0; in_l = 1; sel5 = 1;

          #(clkPer*2)  rst = 1;
                       in_a = 1; in_b = 0; sel0 = 0;
                       in_c = 1; in_d = 0; sel1 = 0;
                       in_e = 1; in_f = 0; sel2 = 0;
                       in_g = 1; in_h = 0; sel3 = 0;
                       in_i = 1; in_j = 0; sel4 = 0;
                       in_k = 1; in_l = 0; sel5 = 0;

          #(clkPer*2)  rst = 1;
                       in_a = 1; in_b = 1; sel0 = 1;
                       in_c = 1; in_d = 1; sel1 = 1;
                       in_e = 1; in_f = 1; sel2 = 1;
                       in_g = 1; in_h = 1; sel3 = 1;
                       in_i = 1; in_j = 1; sel4 = 1;
                       in_k = 1; in_l = 1; sel5 = 1;

          #(clkPer*2)  rst = 0;

           #(clkPer*(7.0/4.0))  rst = 1;
           #(clkPer*1)
           #(clkPer*(3.0/5.0))  rst = 0;
           #(clkPer*1)
          #(clkPer*(13/20))  rst = 1;
          #(clkPer*2)
          #(clkPer*(3.0/20))  rst = 0;
          #(clkPer*2)
          #(clkPer*(7.0/10))  rst = 1;
          #(clkPer*2)
          #(clkPer*(3.0/5.0))  rst = 0;
          #(clkPer*2)
          #(clkPer*(11/10))  rst = 1;
          #(clkPer*2)
          #(clkPer*(2.0/5.0))  rst = 0;

     end

    always @(posedge clk or posedge rst) begin
        #(clkPer/10);
        if ((out_0  === out_0_net)  &&
            (out_1  === out_1_net)  &&
            (out_2  === out_2_net)  &&
            (out_3  === out_3_net)  &&
            (out_4  === out_4_net)  &&
            (out_5  === out_5_net)  &&
            (out_6  === out_6_net)  &&
            (out_7  === out_7_net)  &&
            (out_8  === out_8_net)  &&
            (out_9  === out_9_net)  &&
            (out_10 === out_10_net) &&
            (out_11 === out_11_net)) begin
            pass = pass + 1;
            $display($realtime,
                     "  Okay :  DUT=%0d%0d%0d%0d%0d%0d%0d%0d%0d%0d%0d%0d, Model=%0d%0d%0d%0d%0d%0d%0d%0d%0d%0d%0d%0d",
                     out_0, out_1, out_2, out_3, out_4, out_5,
                     out_6, out_7, out_8, out_9, out_10, out_11,
                     out_0_net, out_1_net, out_2_net, out_3_net, out_4_net, out_5_net,
                     out_6_net, out_7_net, out_8_net, out_9_net, out_10_net, out_11_net);
        end else begin
            fail = fail + 1;
            $display($realtime,
                     "  Mismatch :  DUT=%0d%0d%0d%0d%0d%0d%0d%0d%0d%0d%0d%0d, Model=%0d%0d%0d%0d%0d%0d%0d%0d%0d%0d%0d%0d",
                     out_0, out_1, out_2, out_3, out_4, out_5,
                     out_6, out_7, out_8, out_9, out_10, out_11,
                     out_0_net, out_1_net, out_2_net, out_3_net, out_4_net, out_5_net,
                     out_6_net, out_7_net, out_8_net, out_9_net, out_10_net, out_11_net);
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
