`timescale 1ns/1ps

module tb_test;

parameter clkPer      = 10;   // 10 ns
parameter numOfCycles = 200;
parameter DATA_WIDTH  = 2;
parameter ADDR_WIDTH  = 4;

    reg                      clk;
    reg                      re;
    reg  [DATA_WIDTH-1:0]    din;
    reg  [ADDR_WIDTH-1:0]    Addr;

    wire [DATA_WIDTH-1:0]    dout;
    wire [DATA_WIDTH-1:0]    dout_net;

    integer fail, pass;

    // DUT - RTL
    test_RTL #(
        .DATA_WIDTH (DATA_WIDTH),
        .ADDR_WIDTH (ADDR_WIDTH)
    ) RTL (
        .clk  (clk),
        .re   (re),
        .din  (din),
        .Addr (Addr),
        .dout (dout)
    );

    // DUT - Netlist (replace test_netlist_stub.v with real gate-level netlist)
    test #(
        .DATA_WIDTH (DATA_WIDTH),
        .ADDR_WIDTH (ADDR_WIDTH)
    ) NETLIST (
        .clk  (clk),
        .re   (re),
        .din  (din),
        .Addr (Addr),
        .dout (dout_net)
    );

    // Clock Generation (10 ns period)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        re   = 0;
        din  = {DATA_WIDTH{1'b0}};
        Addr = {ADDR_WIDTH{1'b0}};
        fail = 0;
        pass = 0;

        #5;
        re = 0;
    end

    always @(negedge clk) begin

          #(clkPer*2)  re = 0;
                       Addr = 4'h0; din = 2'b00;

          #(clkPer*2)  re = 0;
                       Addr = 4'h1; din = 2'b01;

          #(clkPer*2)  re = 0;
                       Addr = 4'h2; din = 2'b10;

          #(clkPer*2)  re = 0;
                       Addr = 4'h3; din = 2'b11;

          #(clkPer*2)  re = 1;
                       Addr = 4'h0; din = 2'b00;

          #(clkPer*2)  re = 1;
                       Addr = 4'h1; din = 2'b01;

          #(clkPer*2)  re = 1;
                       Addr = 4'h2; din = 2'b10;

          #(clkPer*2)  re = 1;
                       Addr = 4'h3; din = 2'b11;

          #(clkPer*2)  re = 0;
                       Addr = 4'h4; din = 2'b01;

          #(clkPer*2)  re = 0;
                       Addr = 4'h5; din = 2'b10;

          #(clkPer*2)  re = 0;
                       Addr = 4'hA; din = 2'b11;

          #(clkPer*2)  re = 0;
                       Addr = 4'hF; din = 2'b00;

          #(clkPer*2)  re = 1;
                       Addr = 4'h4; din = 2'b01;

          #(clkPer*2)  re = 1;
                       Addr = 4'h5; din = 2'b10;

          #(clkPer*2)  re = 1;
                       Addr = 4'hA; din = 2'b11;

          #(clkPer*2)  re = 1;
                       Addr = 4'hF; din = 2'b00;

          #(clkPer*2)  re = 0;
                       Addr = 4'h7; din = 2'b11;

          #(clkPer*2)  re = 1;
                       Addr = 4'h7; din = 2'b11;

          #(clkPer*2)  re = 0;
                       Addr = 4'h8; din = 2'b01;

          #(clkPer*2)  re = 1;
                       Addr = 4'h8; din = 2'b01;

          #(clkPer*2)  re = 0;

    // Asserted re timing corners (same fractional offsets as rst in template)

           #(clkPer*(7.0/4.0))  re = 1;
           #(clkPer*1)
           #(clkPer*(3.0/5.0))  re = 0;
           #(clkPer*1)
          #(clkPer*(13/20))  re = 1;
          #(clkPer*2)
          #(clkPer*(3.0/20))  re = 0;
          #(clkPer*2)
          #(clkPer*(7.0/10))  re = 1;
          #(clkPer*2)
          #(clkPer*(3.0/5.0))  re = 0;
          #(clkPer*2)
          #(clkPer*(11/10))  re = 1;
          #(clkPer*2)
          #(clkPer*(2.0/5.0))  re = 0;

     end

    always @(posedge clk) begin
        #(clkPer/10);
        if (dout === dout_net) begin
            pass = pass + 1;
            $display($realtime,
                     "  Okay :  DUT out=%b, Model out=%b  (re=%b Addr=%0d din=%b)",
                     dout, dout_net, re, Addr, din);
        end else begin
            fail = fail + 1;
            $display($realtime,
                     "  Mismatch :  DUT out=%b, Model out=%b  (re=%b Addr=%0d din=%b)",
                     dout, dout_net, re, Addr, din);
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
