//-----------------------------------------------------------------------------
// Single lane (4xALM) = 8-bit LUT-RAM; recover 2/3 MLAB for logic
// Modified from classic 32x2 MLAB template:
//   - DATA_WIDTH=8  → one MLAB lane (4 ALMs x 2 bits)
//   - ADDR_WIDTH=5  → depth 32
//   - logic_a/logic_y → 8 recovered ALMs (2 lanes) as general LUT logic
//
// Quartus: set ramstyle MLAB; fitter may pack RAM+logic in same MLAB
//          (lane-level mixed mode). Use Logic Lock 1x1 LAB to force it.
//-----------------------------------------------------------------------------
`timescale 1 ns / 100 ps

`ifdef SYNTHESIS
module test
`else
module test_RTL
`endif
#(
  parameter DATA_WIDTH = 8,   // 8-bit = 1 lane (4xALM); was 2 for classic ALE
  parameter ADDR_WIDTH = 5    // 32 depth
)
(
  input                       clk,
  input                       re,                      // read enable (sync read)
  input      [DATA_WIDTH-1:0] din,
  input      [ADDR_WIDTH-1:0] Addr,
  output     [DATA_WIDTH-1:0] dout,

  // Recovered logic: 2/3 MLAB = 8 ALMs (2 lanes x 4 ALMs)
  // Each ALM uses 4 input bits → 8*4 = 32 bits total
  input      [31:0]           logic_a,
  output     [7:0]            logic_y
);

  //--------------------------------------------------------------------------
  // Lane-level LUT-RAM: 32 x 8 (MLAB), single write / registered read
  //--------------------------------------------------------------------------
  reg [DATA_WIDTH-1:0] readData;

  (* ramstyle = "MLAB" *)
  reg [DATA_WIDTH-1:0] ram [0:(2**ADDR_WIDTH)-1];

  integer ri;
  initial begin
    for (ri = 0; ri < (2**ADDR_WIDTH); ri = ri + 1)
      ram[ri] = {DATA_WIDTH{1'b0}};
    readData = {DATA_WIDTH{1'b0}};
  end

  // Sync write (same address port style as original template)
  always @(posedge clk) begin
    ram[Addr] <= din;
  end

  // Sync read with read-enable
  always @(posedge clk) begin
    if (re)
      readData <= ram[Addr];
  end

  assign dout = readData;

  //--------------------------------------------------------------------------
  // Recovered 2/3 MLAB as general logic (8 ALMs)
  // Each ALM modeled as AND2 of its a[1:0] (same idea as TC01 LUT init 16'h8888)
  //   logic_y[k] = logic_a[4*k] & logic_a[4*k+1]
  // Quartus maps these to LUTs; with lane-level MLAB they can sit in the
  // unused ALMs of the same MLAB that holds the 32x8 RAM.
  //--------------------------------------------------------------------------
  genvar g;
  generate
    for (g = 0; g < 8; g = g + 1) begin : recovered_alm
      assign logic_y[g] = logic_a[4*g] & logic_a[4*g+1];
    end
  endgenerate

endmodule
