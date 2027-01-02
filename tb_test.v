`timescale 1 ns/100 ps

// =============================================================================
// Testbench for test_RTL
// DUT behavior notes:
//   - Write is unconditional on every posedge clk (no write-enable)
//   - Read is synchronous and gated by re
//   - dout is registered (1-cycle latency after a successful read)
// =============================================================================
module tb_test;

  localparam DATA_WIDTH = 2;
  localparam ADDR_WIDTH = 5;
  localparam DEPTH      = 1 << ADDR_WIDTH;

  reg                      clk;
  reg                      re;
  reg  [DATA_WIDTH-1:0]    din;
  reg  [ADDR_WIDTH-1:0]    Addr;
  wire [DATA_WIDTH-1:0]    dout;

  // Golden model for expected memory contents
  reg  [DATA_WIDTH-1:0]    mem_model [0:DEPTH-1];
  reg  [DATA_WIDTH-1:0]    expected_dout;
  integer                  errors;
  integer                  i;

  // Instantiate RTL name used when SYNTHESIS is not defined
  test_RTL #(
    .DATA_WIDTH (DATA_WIDTH),
    .ADDR_WIDTH (ADDR_WIDTH)
  ) dut (
    .clk  (clk),
    .re   (re),
    .din  (din),
    .Addr (Addr),
    .dout (dout)
  );

  // 100 MHz clock
  initial clk = 1'b0;
  always #5 clk = ~clk;

  // Drive inputs just after the rising edge so they are stable for the next edge
  task automatic tick;
    begin
      @(posedge clk);
      #1;
    end
  endtask

  // Unconditional write on next clock; keep re low so dout does not update
  task automatic write_addr;
    input [ADDR_WIDTH-1:0] a;
    input [DATA_WIDTH-1:0] d;
    begin
      Addr = a;
      din  = d;
      re   = 1'b0;
      tick;
      mem_model[a] = d;
      $display("[%0t] WRITE  Addr=%0d din=%b", $time, a, d);
    end
  endtask

  // Synchronous read: assert re, then sample dout after the next clock
  task automatic read_addr;
    input [ADDR_WIDTH-1:0] a;
    input [DATA_WIDTH-1:0] exp;
    begin
      // Keep din equal to the expected stored value so the unconditional write
      // does not corrupt the location while we read it.
      Addr = a;
      din  = mem_model[a];
      re   = 1'b1;
      tick;                 // capture into readData
      expected_dout = exp;
      re = 1'b0;
      #1;
      if (dout !== expected_dout) begin
        $display("[%0t] ERROR  READ  Addr=%0d dout=%b expected=%b",
                 $time, a, dout, expected_dout);
        errors = errors + 1;
      end else begin
        $display("[%0t] PASS   READ  Addr=%0d dout=%b", $time, a, dout);
      end
    end
  endtask

  // Check that dout holds when re stays low
  task automatic check_hold;
    input [DATA_WIDTH-1:0] exp;
    begin
      re = 1'b0;
      tick;
      #1;
      if (dout !== exp) begin
        $display("[%0t] ERROR  HOLD  dout=%b expected=%b", $time, dout, exp);
        errors = errors + 1;
      end else begin
        $display("[%0t] PASS   HOLD  dout=%b", $time, dout);
      end
    end
  endtask

  initial begin
    errors = 0;
    re     = 1'b0;
    din    = {DATA_WIDTH{1'b0}};
    Addr   = {ADDR_WIDTH{1'b0}};
    expected_dout = {DATA_WIDTH{1'bx}};

    for (i = 0; i < DEPTH; i = i + 1)
      mem_model[i] = {DATA_WIDTH{1'bx}};

    // Let a couple of clocks pass before stimulus
    repeat (2) tick;

    $display("\n=== 1) Write walking pattern across all %0d locations ===", DEPTH);
    for (i = 0; i < DEPTH; i = i + 1)
      write_addr(i[ADDR_WIDTH-1:0], i[DATA_WIDTH-1:0]);

    $display("\n=== 2) Read back every location ===");
    for (i = 0; i < DEPTH; i = i + 1)
      read_addr(i[ADDR_WIDTH-1:0], mem_model[i]);

    $display("\n=== 3) Hold check: re=0 must keep previous dout ===");
    check_hold(mem_model[DEPTH-1]);
    check_hold(mem_model[DEPTH-1]);

    $display("\n=== 4) Overwrite a few addresses and re-read ===");
    write_addr(5'd0,  2'b11);
    write_addr(5'd1,  2'b10);
    write_addr(5'd31, 2'b01);
    read_addr(5'd0,  2'b11);
    read_addr(5'd1,  2'b10);
    read_addr(5'd31, 2'b01);

    $display("\n=== 5) Same-address write then read (read sees prior NBA write) ===");
    // Because write and read use separate always blocks with NBA, a same-cycle
    // write+read at Addr typically returns the OLD value in simulation.
    Addr = 5'd7;
    din  = 2'b00;
    re   = 1'b0;
    tick;                       // seed location 7 = 00
    mem_model[7] = 2'b00;

    Addr = 5'd7;
    din  = 2'b11;               // new write data
    re   = 1'b1;                // request read of Addr 7 on same edge
    tick;
    #1;
    if (dout !== 2'b00) begin
      $display("[%0t] ERROR  SAME-CYCLE dout=%b expected=00 (old value)",
               $time, dout);
      errors = errors + 1;
    end else begin
      $display("[%0t] PASS   SAME-CYCLE dout=%b (old value before write)",
               $time, dout);
    end
    mem_model[7] = 2'b11;

    // Next read should see the newly written value
    read_addr(5'd7, 2'b11);

    $display("\n******** SIMULATION DONE: %0d error(s) ********\n", errors);
    if (errors == 0)
      $display("TEST PASSED");
    else
      $display("TEST FAILED");
    $finish;
  end

  // Safety timeout
  initial begin
    #20000;
    $display("ERROR: simulation timed out");
    $finish;
  end

endmodule
