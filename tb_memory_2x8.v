`timescale 1 ns/100 ps

// Testbench for 2x8 memory (uses RTL module name without SYNTHESIS)
module tb_memory_2x8;
  reg        clk;
  reg        re;
  reg  [1:0] din;
  reg  [2:0] Addr;
  wire [1:0] dout;

  test_RTL #(
    .DATA_WIDTH(2),
    .ADDR_WIDTH(3)
  ) uut (
    .clk  (clk),
    .re   (re),
    .din  (din),
    .Addr (Addr),
    .dout (dout)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  integer i;
  initial begin
    re = 0; din = 0; Addr = 0;
    #12;

    // Write 0..7 into locations 0..7 (2-bit wraps: 0,1,2,3,0,1,2,3)
    for (i = 0; i < 8; i = i + 1) begin
      @(negedge clk);
      Addr = i[2:0];
      din  = i[1:0];
    end

    // Read back with re=1
    for (i = 0; i < 8; i = i + 1) begin
      @(negedge clk);
      re   = 1;
      Addr = i[2:0];
      @(posedge clk);
      #1;
      $display("Addr=%0d dout=%b", i, dout);
    end

    $finish;
  end
endmodule
