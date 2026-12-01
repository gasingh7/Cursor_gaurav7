`timescale 1 ns/100 ps

// 2x8 Memory: DATA_WIDTH=2, ADDR_WIDTH=3 → DEPTH=8
`ifdef SYNTHESIS
module test
#(
  parameter DATA_WIDTH = 2,
  parameter ADDR_WIDTH = 3
)
(
  input                   clk,
  input                   re,
  input  [DATA_WIDTH-1:0] din,
  input  [ADDR_WIDTH-1:0] Addr,
  output [DATA_WIDTH-1:0] dout
);
`else
module test_RTL
#(
  parameter DATA_WIDTH = 2,
  parameter ADDR_WIDTH = 3
)
(
  input                   clk,
  input                   re,
  input  [DATA_WIDTH-1:0] din,
  input  [ADDR_WIDTH-1:0] Addr,
  output [DATA_WIDTH-1:0] dout
);
`endif

  localparam DEPTH = 1 << ADDR_WIDTH;

  reg [DATA_WIDTH-1:0] readData;
  (* ramstyle = "MLAB" *) reg [DATA_WIDTH-1:0] ram [0:DEPTH-1];

  always @(posedge clk)
    ram[Addr] <= din;

  always @(posedge clk) begin
    if (re)
      readData <= ram[Addr];
  end

  assign dout = readData;

endmodule
