`timescale 1 ns/100 ps

// Testbench for 4x4 memory (uses RTL module name without SYNTHESIS)
module tb_memory_4x4;
  reg        clk;
  reg        re;
  reg  [3:0] din;
  reg  [1:0] Addr;
  wire [3:0] dout;

  test_RTL #(
    .DATA_WIDTH(4),
    .ADDR_WIDTH(2)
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

    // Write distinct 4-bit values into locations 0..3
    for (i = 0; i < 4; i = i + 1) begin
      @(negedge clk);
      Addr = i[1:0];
      din  = (i + 1);   // 0001, 0010, 0011, 0100
    end

    // Read back with re=1
    for (i = 0; i < 4; i = i + 1) begin
      @(negedge clk);
      re   = 1;
      Addr = i[1:0];
      @(posedge clk);
      #1;
      $display("Addr=%0d dout=%b", i, dout);
    end

    $finish;
  end
endmodule
