`timescale 1 ns/100 ps

// 4x4 Memory: DATA_WIDTH=4, ADDR_WIDTH=2 → DEPTH=4
`ifdef SYNTHESIS
module test
#(
  parameter DATA_WIDTH = 4,
  parameter ADDR_WIDTH = 2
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
  parameter DATA_WIDTH = 4,
  parameter ADDR_WIDTH = 2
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
