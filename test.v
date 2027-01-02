`timescale 1 ns/100 ps
`ifdef SYNTHESIS
module test
#(parameter DATA_WIDTH=2, parameter ADDR_WIDTH=4)
(
  input                  clk,
  input                  re,
  input [DATA_WIDTH-1:0] din,
  input [ADDR_WIDTH-1:0] Addr,
  output [DATA_WIDTH-1:0] dout
  );
`else
module test_RTL
#(parameter DATA_WIDTH=2, parameter ADDR_WIDTH=4)
(
  input                  clk,
  input                  re,
  input [DATA_WIDTH-1:0] din,
  input [ADDR_WIDTH-1:0] Addr,
  output [DATA_WIDTH-1:0] dout
  );
`endif

  reg [DATA_WIDTH-1:0]  readData;  //// first output stage

  (*ramstyle = "MLAB"*) reg [DATA_WIDTH-1:0]  ram[2**ADDR_WIDTH-1:0];

  always @ (posedge clk)
  begin
    ram[Addr]  <=  din;
  end

  always @ (posedge clk)
  begin
    if(re)
      readData <=  ram[Addr];
  end

  assign dout = readData;

endmodule
