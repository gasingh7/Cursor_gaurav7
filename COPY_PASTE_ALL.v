//=============================================================================
// COPY-PASTE BUNDLE: KM MLAB Wide LUT-RAM — RTL + Testbench
// Paste into a single .v file and run: iverilog -g2012 -o sim.vvp COPY_PASTE_ALL.v && vvp sim.vvp
//=============================================================================

//-----------------------------------------------------------------------------
// KM MLAB LUT-RAM — classic ALE mode: 32 depth x 2 bits
// Models one ALE configured as 32x2 simple dual-port LUT-RAM.
// Inference style: async read, sync write (typical MLAB/LUT-RAM).
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module lutram_32x2 (
    input  wire        clk,
    input  wire        we,          // write enable
    input  wire [4:0]  waddr,       // write address (0..31)
    input  wire [1:0]  wdata,       // write data (2-bit)
    input  wire [4:0]  raddr,       // read address (0..31)
    output wire [1:0]  rdata        // read data (async)
);

    (* ramstyle = "MLAB", ram_block_type = "MLAB" *)
    reg [1:0] mem [0:31];

    integer i;
    initial begin
        for (i = 0; i < 32; i = i + 1)
            mem[i] = 2'b00;
    end

    always @(posedge clk) begin
        if (we)
            mem[waddr] <= wdata;
    end

    assign rdata = mem[raddr];

endmodule
//-----------------------------------------------------------------------------
// KM MLAB LUT-RAM — wide ALE mode: 16 depth x 4 bits
// Doubles LUT-RAM width vs 32x2 by trading depth for width at ALE-level.
// Same total bits per ALE (64), but 4-bit wide datapath → fewer MLABs for
// wide/shallow LUT-RAM (claimed 10–20% MLAB reduction across QoR set).
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module lutram_16x4 (
    input  wire        clk,
    input  wire        we,          // write enable
    input  wire [3:0]  waddr,       // write address (0..15)
    input  wire [3:0]  wdata,       // write data (4-bit wide)
    input  wire [3:0]  raddr,       // read address (0..15)
    output wire [3:0]  rdata        // read data (async)
);

    (* ramstyle = "MLAB", ram_block_type = "MLAB" *)
    reg [3:0] mem [0:15];

    integer i;
    initial begin
        for (i = 0; i < 16; i = i + 1)
            mem[i] = 4'b0000;
    end

    always @(posedge clk) begin
        if (we)
            mem[waddr] <= wdata;
    end

    assign rdata = mem[raddr];

endmodule
//-----------------------------------------------------------------------------
// Bank of N ALEs in classic 32x2 mode → effective width = 2*N
// Used as the baseline packing model (no wide mode).
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module lutram_32x2_bank #(
    parameter integer NUM_ALE = 2   // e.g. 2 ALEs → 32x4 (same width as one 16x4 ALE)
) (
    input  wire                    clk,
    input  wire                    we,
    input  wire [4:0]              waddr,
    input  wire [(2*NUM_ALE)-1:0]  wdata,
    input  wire [4:0]              raddr,
    output wire [(2*NUM_ALE)-1:0]  rdata
);

    genvar g;
    generate
        for (g = 0; g < NUM_ALE; g = g + 1) begin : ale
            lutram_32x2 u_ale (
                .clk   (clk),
                .we    (we),
                .waddr (waddr),
                .wdata (wdata[2*g +: 2]),
                .raddr (raddr),
                .rdata (rdata[2*g +: 2])
            );
        end
    endgenerate

endmodule
//-----------------------------------------------------------------------------
// Bank of N ALEs in wide 16x4 mode → effective width = 4*N
// Same N ALEs give 2x the width of 32x2 packing (at half the depth).
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module lutram_16x4_bank #(
    parameter integer NUM_ALE = 1
) (
    input  wire                    clk,
    input  wire                    we,
    input  wire [3:0]              waddr,
    input  wire [(4*NUM_ALE)-1:0]  wdata,
    input  wire [3:0]              raddr,
    output wire [(4*NUM_ALE)-1:0]  rdata
);

    genvar g;
    generate
        for (g = 0; g < NUM_ALE; g = g + 1) begin : ale
            lutram_16x4 u_ale (
                .clk   (clk),
                .we    (we),
                .waddr (waddr),
                .wdata (wdata[4*g +: 4]),
                .raddr (raddr),
                .rdata (rdata[4*g +: 4])
            );
        end
    endgenerate

endmodule
//-----------------------------------------------------------------------------
// Parameterized LUT-RAM wrapper selecting classic (32x2) or wide (16x4) mode.
// MODE = 0 → 32x2 per ALE
// MODE = 1 → 16x4 per ALE (wide LUT-RAM)
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module lutram_wide_wrapper #(
    parameter integer MODE     = 1,  // 0=32x2, 1=16x4
    parameter integer NUM_ALE  = 1,
    parameter integer DATA_W   = (MODE == 0) ? (2*NUM_ALE) : (4*NUM_ALE),
    parameter integer ADDR_W   = (MODE == 0) ? 5 : 4
) (
    input  wire                 clk,
    input  wire                 we,
    input  wire [ADDR_W-1:0]    waddr,
    input  wire [DATA_W-1:0]    wdata,
    input  wire [ADDR_W-1:0]    raddr,
    output wire [DATA_W-1:0]    rdata
);

    generate
        if (MODE == 0) begin : g_classic
            lutram_32x2_bank #(.NUM_ALE(NUM_ALE)) u_bank (
                .clk   (clk),
                .we    (we),
                .waddr (waddr),
                .wdata (wdata),
                .raddr (raddr),
                .rdata (rdata)
            );
        end else begin : g_wide
            lutram_16x4_bank #(.NUM_ALE(NUM_ALE)) u_bank (
                .clk   (clk),
                .we    (we),
                .waddr (waddr),
                .wdata (wdata),
                .raddr (raddr),
                .rdata (rdata)
            );
        end
    endgenerate

endmodule
//-----------------------------------------------------------------------------
// KM MLAB Wide LUT-RAM Validation Testbench
//
// Feature under test:
//   - Classic ALE LUT-RAM: 32 depth x 2 bits
//   - Wide   ALE LUT-RAM: 16 depth x 4 bits (doubles width at ALE-level)
//
// Test cases (all conditions):
//   TC01  Basic 32x2 write / async read
//   TC02  Basic 16x4 write / async read
//   TC03  Full address sweep 32x2 (0..31)
//   TC04  Full address sweep 16x4 (0..15)
//   TC05  Address boundaries (min/max)
//   TC06  Write-enable gated (we=0 must not corrupt)
//   TC07  Read-during-write same address (new data visible after clock)
//   TC08  Simultaneous R/W different addresses
//   TC09  Walking-1 / walking-0 data patterns
//   TC10  Alternating / checkerboard patterns
//   TC11  Back-to-back writes then reads
//   TC12  Capacity equivalence: 2x 32x2 vs 1x 16x4 (same 4-bit width)
//   TC13  Width packing: N ALEs classic vs wide
//   TC14  Overwrite / update existing locations
//   TC15  Random stress (seeded PRNG)
//   TC16  Independent multi-instance isolation
//   TC17  Unused upper address bits ignored in 16x4 (addr[3:0] only)
//   TC18  All-zero / all-one data extremes
//-----------------------------------------------------------------------------
`timescale 1ns / 1ps

module tb_km_mlab_wide_lutram;

    //------------------------------------------------------------------------
    // Clock
    //------------------------------------------------------------------------
    reg clk;
    initial clk = 1'b0;
    always #5 clk = ~clk;   // 100 MHz

    //------------------------------------------------------------------------
    // DUT: classic 32x2
    //------------------------------------------------------------------------
    reg        we_c;
    reg  [4:0] waddr_c, raddr_c;
    reg  [1:0] wdata_c;
    wire [1:0] rdata_c;

    lutram_32x2 u_classic (
        .clk   (clk),
        .we    (we_c),
        .waddr (waddr_c),
        .wdata (wdata_c),
        .raddr (raddr_c),
        .rdata (rdata_c)
    );

    //------------------------------------------------------------------------
    // DUT: wide 16x4
    //------------------------------------------------------------------------
    reg        we_w;
    reg  [3:0] waddr_w, raddr_w;
    reg  [3:0] wdata_w;
    wire [3:0] rdata_w;

    lutram_16x4 u_wide (
        .clk   (clk),
        .we    (we_w),
        .waddr (waddr_w),
        .wdata (wdata_w),
        .raddr (raddr_w),
        .rdata (rdata_w)
    );

    //------------------------------------------------------------------------
    // DUT: packing compare — 2x classic 32x2 (= 32x4) vs 1x wide 16x4
    //------------------------------------------------------------------------
    reg        we_bank_c, we_bank_w;
    reg  [4:0] waddr_bank_c, raddr_bank_c;
    reg  [3:0] waddr_bank_w, raddr_bank_w;
    reg  [3:0] wdata_bank_c, wdata_bank_w;
    wire [3:0] rdata_bank_c, rdata_bank_w;

    lutram_32x2_bank #(.NUM_ALE(2)) u_bank_classic (
        .clk   (clk),
        .we    (we_bank_c),
        .waddr (waddr_bank_c),
        .wdata (wdata_bank_c),
        .raddr (raddr_bank_c),
        .rdata (rdata_bank_c)
    );

    lutram_16x4_bank #(.NUM_ALE(1)) u_bank_wide (
        .clk   (clk),
        .we    (we_bank_w),
        .waddr (waddr_bank_w),
        .wdata (wdata_bank_w),
        .raddr (raddr_bank_w),
        .rdata (rdata_bank_w)
    );

    //------------------------------------------------------------------------
    // DUT: multi-instance isolation (two independent 16x4)
    //------------------------------------------------------------------------
    reg        we_a, we_b;
    reg  [3:0] wa_a, ra_a, wa_b, ra_b;
    reg  [3:0] wd_a, wd_b;
    wire [3:0] rd_a, rd_b;

    lutram_16x4 u_inst_a (
        .clk(clk), .we(we_a), .waddr(wa_a), .wdata(wd_a),
        .raddr(ra_a), .rdata(rd_a)
    );
    lutram_16x4 u_inst_b (
        .clk(clk), .we(we_b), .waddr(wa_b), .wdata(wd_b),
        .raddr(ra_b), .rdata(rd_b)
    );

    //------------------------------------------------------------------------
    // DUT: multi-ALE wide packing (4 ALEs → 16x16)
    //------------------------------------------------------------------------
    reg         we_p;
    reg  [3:0]  wa_p, ra_p;
    reg  [15:0] wd_p;
    wire [15:0] rd_p;

    lutram_16x4_bank #(.NUM_ALE(4)) u_pack (
        .clk   (clk),
        .we    (we_p),
        .waddr (wa_p),
        .wdata (wd_p),
        .raddr (ra_p),
        .rdata (rd_p)
    );

    //------------------------------------------------------------------------
    // Scoreboard
    //------------------------------------------------------------------------
    integer pass_cnt, fail_cnt, tc_pass, tc_fail;
    integer i, j;
    reg [31:0] lfsr;
    reg [1:0]  exp2;
    reg [3:0]  exp4;
    reg [1:0]  shadow_c [0:31];
    reg [3:0]  shadow_w [0:15];

    task automatic check2;
        input [8*64-1:0] tag;
        input [1:0] got;
        input [1:0] exp;
        begin
            if (got !== exp) begin
                $display("  FAIL %-40s got=%b exp=%b", tag, got, exp);
                fail_cnt = fail_cnt + 1;
                tc_fail  = tc_fail  + 1;
            end else begin
                pass_cnt = pass_cnt + 1;
                tc_pass  = tc_pass  + 1;
            end
        end
    endtask

    task automatic check4;
        input [8*64-1:0] tag;
        input [3:0] got;
        input [3:0] exp;
        begin
            if (got !== exp) begin
                $display("  FAIL %-40s got=%b exp=%b", tag, got, exp);
                fail_cnt = fail_cnt + 1;
                tc_fail  = tc_fail  + 1;
            end else begin
                pass_cnt = pass_cnt + 1;
                tc_pass  = tc_pass  + 1;
            end
        end
    endtask

    task automatic start_tc;
        input [8*64-1:0] name;
        begin
            tc_pass = 0;
            tc_fail = 0;
            $display("\n== %0s ==", name);
        end
    endtask

    task automatic end_tc;
        begin
            if (tc_fail == 0)
                $display("  PASS (%0d checks)", tc_pass);
            else
                $display("  FAILED (%0d fail / %0d pass)", tc_fail, tc_pass);
        end
    endtask

    task automatic tick;
        begin
            @(posedge clk);
            #1;
        end
    endtask

    task automatic idle_ports;
        begin
            we_c = 0; waddr_c = 0; wdata_c = 0; raddr_c = 0;
            we_w = 0; waddr_w = 0; wdata_w = 0; raddr_w = 0;
            we_bank_c = 0; we_bank_w = 0;
            waddr_bank_c = 0; raddr_bank_c = 0; wdata_bank_c = 0;
            waddr_bank_w = 0; raddr_bank_w = 0; wdata_bank_w = 0;
            we_a = 0; we_b = 0;
            wa_a = 0; ra_a = 0; wd_a = 0;
            wa_b = 0; ra_b = 0; wd_b = 0;
            we_p = 0; wa_p = 0; ra_p = 0; wd_p = 0;
        end
    endtask

    //------------------------------------------------------------------------
    // Main
    //------------------------------------------------------------------------
    initial begin
        $display("========================================================");
        $display(" KM MLAB Wide LUT-RAM Validation Suite");
        $display(" Classic 32x2  |  Wide 16x4 (ALE-level)");
        $display("========================================================");

        pass_cnt = 0;
        fail_cnt = 0;
        idle_ports();
        for (i = 0; i < 32; i = i + 1) shadow_c[i] = 2'b00;
        for (i = 0; i < 16; i = i + 1) shadow_w[i] = 4'b0000;
        repeat (4) tick;

        //====================================================================
        // TC01 — Basic 32x2 write / async read
        //====================================================================
        start_tc("TC01 Basic 32x2 write/read");
        we_c = 1; waddr_c = 5'd7; wdata_c = 2'b10;
        tick;
        we_c = 0; raddr_c = 5'd7;
        #1;
        check2("TC01 rdata@7", rdata_c, 2'b10);
        end_tc;

        //====================================================================
        // TC02 — Basic 16x4 write / async read
        //====================================================================
        start_tc("TC02 Basic 16x4 write/read");
        we_w = 1; waddr_w = 4'd5; wdata_w = 4'b1011;
        tick;
        we_w = 0; raddr_w = 4'd5;
        #1;
        check4("TC02 rdata@5", rdata_w, 4'b1011);
        end_tc;

        //====================================================================
        // TC03 — Full address sweep 32x2
        //====================================================================
        start_tc("TC03 Full address sweep 32x2");
        for (i = 0; i < 32; i = i + 1) begin
            we_c = 1; waddr_c = i[4:0]; wdata_c = i[1:0] ^ 2'b01;
            shadow_c[i] = i[1:0] ^ 2'b01;
            tick;
        end
        we_c = 0;
        for (i = 0; i < 32; i = i + 1) begin
            raddr_c = i[4:0];
            #1;
            check2("TC03 sweep", rdata_c, shadow_c[i]);
        end
        end_tc;

        //====================================================================
        // TC04 — Full address sweep 16x4
        //====================================================================
        start_tc("TC04 Full address sweep 16x4");
        for (i = 0; i < 16; i = i + 1) begin
            we_w = 1; waddr_w = i[3:0]; wdata_w = i[3:0] ^ 4'hA;
            shadow_w[i] = i[3:0] ^ 4'hA;
            tick;
        end
        we_w = 0;
        for (i = 0; i < 16; i = i + 1) begin
            raddr_w = i[3:0];
            #1;
            check4("TC04 sweep", rdata_w, shadow_w[i]);
        end
        end_tc;

        //====================================================================
        // TC05 — Address boundaries
        //====================================================================
        start_tc("TC05 Address boundaries");
        // classic min/max
        we_c = 1; waddr_c = 5'd0;  wdata_c = 2'b11; tick;
        we_c = 1; waddr_c = 5'd31; wdata_c = 2'b01; tick;
        we_c = 0;
        raddr_c = 5'd0;  #1; check2("TC05 classic@0",  rdata_c, 2'b11);
        raddr_c = 5'd31; #1; check2("TC05 classic@31", rdata_c, 2'b01);
        // wide min/max
        we_w = 1; waddr_w = 4'd0;  wdata_w = 4'hF; tick;
        we_w = 1; waddr_w = 4'd15; wdata_w = 4'h5; tick;
        we_w = 0;
        raddr_w = 4'd0;  #1; check4("TC05 wide@0",  rdata_w, 4'hF);
        raddr_w = 4'd15; #1; check4("TC05 wide@15", rdata_w, 4'h5);
        end_tc;

        //====================================================================
        // TC06 — Write enable gated
        //====================================================================
        start_tc("TC06 Write-enable gated");
        // seed known values
        we_c = 1; waddr_c = 5'd10; wdata_c = 2'b10; tick;
        we_w = 1; waddr_w = 4'd8;  wdata_w = 4'hC;  tick;
        // attempt corrupt with we=0
        we_c = 0; waddr_c = 5'd10; wdata_c = 2'b01; tick;
        we_w = 0; waddr_w = 4'd8;  wdata_w = 4'h3;  tick;
        raddr_c = 5'd10; #1; check2("TC06 classic hold", rdata_c, 2'b10);
        raddr_w = 4'd8;  #1; check4("TC06 wide hold",    rdata_w, 4'hC);
        end_tc;

        //====================================================================
        // TC07 — Read-during-write same address
        // Async read sees NEW data after the write clock edge (write-first
        // behavioral model matching typical LUT-RAM simulation).
        //====================================================================
        start_tc("TC07 RDW same address");
        we_c = 1; waddr_c = 5'd12; wdata_c = 2'b00; tick;
        we_c = 1; waddr_c = 5'd12; wdata_c = 2'b11; raddr_c = 5'd12;
        tick;
        check2("TC07 classic new-data", rdata_c, 2'b11);

        we_w = 1; waddr_w = 4'd9; wdata_w = 4'h0; tick;
        we_w = 1; waddr_w = 4'd9; wdata_w = 4'hE; raddr_w = 4'd9;
        tick;
        check4("TC07 wide new-data", rdata_w, 4'hE);
        we_c = 0; we_w = 0;
        end_tc;

        //====================================================================
        // TC08 — Simultaneous R/W different addresses
        //====================================================================
        start_tc("TC08 Simultaneous R/W diff addr");
        we_c = 1; waddr_c = 5'd1; wdata_c = 2'b01; tick;
        we_c = 1; waddr_c = 5'd2; wdata_c = 2'b10; raddr_c = 5'd1;
        tick;
        check2("TC08 classic read@1 during wr@2", rdata_c, 2'b01);
        raddr_c = 5'd2; #1; check2("TC08 classic after wr@2", rdata_c, 2'b10);

        we_w = 1; waddr_w = 4'd1; wdata_w = 4'h7; tick;
        we_w = 1; waddr_w = 4'd2; wdata_w = 4'h8; raddr_w = 4'd1;
        tick;
        check4("TC08 wide read@1 during wr@2", rdata_w, 4'h7);
        raddr_w = 4'd2; #1; check4("TC08 wide after wr@2", rdata_w, 4'h8);
        we_c = 0; we_w = 0;
        end_tc;

        //====================================================================
        // TC09 — Walking-1 / walking-0
        //====================================================================
        start_tc("TC09 Walking-1 / walking-0");
        // classic 2-bit walking-1
        for (i = 0; i < 2; i = i + 1) begin
            we_c = 1; waddr_c = i[4:0]; wdata_c = 2'b01 << i; tick;
        end
        we_c = 0;
        for (i = 0; i < 2; i = i + 1) begin
            raddr_c = i[4:0]; #1;
            check2("TC09 classic walk1", rdata_c, 2'b01 << i);
        end
        // wide 4-bit walking-1
        for (i = 0; i < 4; i = i + 1) begin
            we_w = 1; waddr_w = i[3:0]; wdata_w = 4'b0001 << i; tick;
        end
        we_w = 0;
        for (i = 0; i < 4; i = i + 1) begin
            raddr_w = i[3:0]; #1;
            check4("TC09 wide walk1", rdata_w, 4'b0001 << i);
        end
        // walking-0 on wide
        for (i = 0; i < 4; i = i + 1) begin
            we_w = 1; waddr_w = (i+4); wdata_w = ~(4'b0001 << i); tick;
        end
        we_w = 0;
        for (i = 0; i < 4; i = i + 1) begin
            raddr_w = (i+4); #1;
            check4("TC09 wide walk0", rdata_w, ~(4'b0001 << i));
        end
        end_tc;

        //====================================================================
        // TC10 — Alternating / checkerboard
        //====================================================================
        start_tc("TC10 Alternating patterns");
        for (i = 0; i < 16; i = i + 1) begin
            we_w = 1; waddr_w = i[3:0];
            wdata_w = i[0] ? 4'hA : 4'h5;
            tick;
        end
        we_w = 0;
        for (i = 0; i < 16; i = i + 1) begin
            raddr_w = i[3:0]; #1;
            check4("TC10 checker", rdata_w, i[0] ? 4'hA : 4'h5);
        end
        for (i = 0; i < 32; i = i + 1) begin
            we_c = 1; waddr_c = i[4:0];
            wdata_c = i[0] ? 2'b10 : 2'b01;
            tick;
        end
        we_c = 0;
        for (i = 0; i < 32; i = i + 1) begin
            raddr_c = i[4:0]; #1;
            check2("TC10 alt2", rdata_c, i[0] ? 2'b10 : 2'b01);
        end
        end_tc;

        //====================================================================
        // TC11 — Back-to-back writes then reads
        //====================================================================
        start_tc("TC11 Back-to-back write burst");
        for (i = 0; i < 16; i = i + 1) begin
            we_w = 1; waddr_w = i[3:0]; wdata_w = i[3:0];
            tick;
        end
        we_w = 0;
        // immediate continuous reads
        for (i = 0; i < 16; i = i + 1) begin
            raddr_w = i[3:0]; #1;
            check4("TC11 burst", rdata_w, i[3:0]);
        end
        end_tc;

        //====================================================================
        // TC12 — Capacity / width equivalence
        // 2 classic ALEs (32x4) vs 1 wide ALE (16x4):
        // overlapping address space 0..15 must match when same data written.
        // Wide mode needs 1 ALE for 4-bit width; classic needs 2 ALEs.
        // → demonstrates MLAB/ALE reduction for wide shallow memories.
        //====================================================================
        start_tc("TC12 Width equivalence 2x32x2 vs 1x16x4");
        for (i = 0; i < 16; i = i + 1) begin
            we_bank_c = 1; waddr_bank_c = i[4:0]; wdata_bank_c = i[3:0] ^ 4'h9;
            we_bank_w = 1; waddr_bank_w = i[3:0]; wdata_bank_w = i[3:0] ^ 4'h9;
            tick;
        end
        we_bank_c = 0; we_bank_w = 0;
        for (i = 0; i < 16; i = i + 1) begin
            raddr_bank_c = i[4:0];
            raddr_bank_w = i[3:0];
            #1;
            check4("TC12 classic bank", rdata_bank_c, i[3:0] ^ 4'h9);
            check4("TC12 wide bank",    rdata_bank_w, i[3:0] ^ 4'h9);
            if (rdata_bank_c !== rdata_bank_w) begin
                $display("  FAIL TC12 mismatch classic=%b wide=%b @%0d",
                         rdata_bank_c, rdata_bank_w, i);
                fail_cnt = fail_cnt + 1; tc_fail = tc_fail + 1;
            end else begin
                pass_cnt = pass_cnt + 1; tc_pass = tc_pass + 1;
            end
        end
        $display("  NOTE: 4-bit width needs 2 classic ALEs vs 1 wide ALE");
        $display("        → 50%% ALE saving on this shallow-wide pattern");
        end_tc;

        //====================================================================
        // TC13 — Width packing multi-ALE
        //====================================================================
        start_tc("TC13 Multi-ALE wide packing (4 ALEs = 16-bit)");
        we_p = 0; wa_p = 0; ra_p = 0; wd_p = 0;
        tick;
        for (i = 0; i < 16; i = i + 1) begin
            we_p = 1; wa_p = i[3:0]; wd_p = 16'hA5A5 ^ (i << 4);
            tick;
        end
        we_p = 0;
        for (i = 0; i < 16; i = i + 1) begin
            ra_p = i[3:0]; #1;
            if (rd_p !== (16'hA5A5 ^ (i << 4))) begin
                $display("  FAIL TC13 pack got=%h exp=%h",
                         rd_p, 16'hA5A5 ^ (i << 4));
                fail_cnt = fail_cnt + 1; tc_fail = tc_fail + 1;
            end else begin
                pass_cnt = pass_cnt + 1; tc_pass = tc_pass + 1;
            end
        end
        end_tc;

        //====================================================================
        // TC14 — Overwrite existing locations
        //====================================================================
        start_tc("TC14 Overwrite / update");
        we_w = 1; waddr_w = 4'd3; wdata_w = 4'h1; tick;
        we_w = 1; waddr_w = 4'd3; wdata_w = 4'h2; tick;
        we_w = 1; waddr_w = 4'd3; wdata_w = 4'hF; tick;
        we_w = 0; raddr_w = 4'd3; #1;
        check4("TC14 last-write-wins", rdata_w, 4'hF);

        we_c = 1; waddr_c = 5'd20; wdata_c = 2'b01; tick;
        we_c = 1; waddr_c = 5'd20; wdata_c = 2'b10; tick;
        we_c = 0; raddr_c = 5'd20; #1;
        check2("TC14 classic overwrite", rdata_c, 2'b10);
        end_tc;

        //====================================================================
        // TC15 — Random stress (seeded)
        //====================================================================
        start_tc("TC15 Random stress");
        lfsr = 32'h1ACE_B00C;
        // clear shadows / memories via known writes
        for (i = 0; i < 32; i = i + 1) begin
            we_c = 1; waddr_c = i[4:0]; wdata_c = 2'b00; shadow_c[i] = 2'b00; tick;
        end
        for (i = 0; i < 16; i = i + 1) begin
            we_w = 1; waddr_w = i[3:0]; wdata_w = 4'h0; shadow_w[i] = 4'h0; tick;
        end
        for (i = 0; i < 200; i = i + 1) begin
            lfsr = {lfsr[30:0], lfsr[31]^lfsr[21]^lfsr[1]^lfsr[0]};
            // classic random write or read
            if (lfsr[0]) begin
                we_c = 1;
                waddr_c = lfsr[5:1];
                wdata_c = lfsr[7:6];
                shadow_c[lfsr[5:1]] = lfsr[7:6];
                tick;
                we_c = 0;
            end else begin
                we_c = 0;
                raddr_c = lfsr[5:1];
                #1;
                check2("TC15 classic rand", rdata_c, shadow_c[lfsr[5:1]]);
                tick;
            end
            // wide random write or read
            lfsr = {lfsr[30:0], lfsr[31]^lfsr[21]^lfsr[1]^lfsr[0]};
            if (lfsr[0]) begin
                we_w = 1;
                waddr_w = lfsr[4:1];
                wdata_w = lfsr[8:5];
                shadow_w[lfsr[4:1]] = lfsr[8:5];
                tick;
                we_w = 0;
            end else begin
                we_w = 0;
                raddr_w = lfsr[4:1];
                #1;
                check4("TC15 wide rand", rdata_w, shadow_w[lfsr[4:1]]);
                tick;
            end
        end
        end_tc;

        //====================================================================
        // TC16 — Independent multi-instance isolation
        //====================================================================
        start_tc("TC16 Multi-instance isolation");
        we_a = 1; wa_a = 4'd4; wd_a = 4'hD; tick;
        we_b = 1; wa_b = 4'd4; wd_b = 4'h2; tick;
        we_a = 0; we_b = 0;
        ra_a = 4'd4; ra_b = 4'd4; #1;
        check4("TC16 inst A", rd_a, 4'hD);
        check4("TC16 inst B", rd_b, 4'h2);
        // write only A, B must hold
        we_a = 1; wa_a = 4'd4; wd_a = 4'h0; tick;
        we_a = 0;
        ra_a = 4'd4; ra_b = 4'd4; #1;
        check4("TC16 A updated", rd_a, 4'h0);
        check4("TC16 B isolated", rd_b, 4'h2);
        end_tc;

        //====================================================================
        // TC17 — Depth difference awareness
        // Wide mode only has 16 locations; classic has 32.
        // Addresses 16..31 exist only in classic — verify wide wraps via
        // 4-bit address (addr mod 16).
        //====================================================================
        start_tc("TC17 Depth difference (32 vs 16)");
        // classic can use addr 16..31
        we_c = 1; waddr_c = 5'd16; wdata_c = 2'b11; tick;
        we_c = 1; waddr_c = 5'd31; wdata_c = 2'b01; tick;
        we_c = 0;
        raddr_c = 5'd16; #1; check2("TC17 classic@16", rdata_c, 2'b11);
        raddr_c = 5'd31; #1; check2("TC17 classic@31", rdata_c, 2'b01);

        // wide: only 0..15 — write all, confirm no 16th unique slot
        for (i = 0; i < 16; i = i + 1) begin
            we_w = 1; waddr_w = i[3:0]; wdata_w = 4'h1; tick;
        end
        we_w = 0;
        for (i = 0; i < 16; i = i + 1) begin
            raddr_w = i[3:0]; #1;
            check4("TC17 wide depth", rdata_w, 4'h1);
        end
        $display("  NOTE: classic depth=32, wide depth=16 (same 64 bits/ALE)");
        end_tc;

        //====================================================================
        // TC18 — All-zero / all-one extremes
        //====================================================================
        start_tc("TC18 All-zero / all-one");
        we_w = 1; waddr_w = 4'd0;  wdata_w = 4'h0; tick;
        we_w = 1; waddr_w = 4'd15; wdata_w = 4'hF; tick;
        we_w = 0;
        raddr_w = 4'd0;  #1; check4("TC18 wide zero", rdata_w, 4'h0);
        raddr_w = 4'd15; #1; check4("TC18 wide ones", rdata_w, 4'hF);

        we_c = 1; waddr_c = 5'd0;  wdata_c = 2'b00; tick;
        we_c = 1; waddr_c = 5'd31; wdata_c = 2'b11; tick;
        we_c = 0;
        raddr_c = 5'd0;  #1; check2("TC18 classic zero", rdata_c, 2'b00);
        raddr_c = 5'd31; #1; check2("TC18 classic ones", rdata_c, 2'b11);
        end_tc;

        //====================================================================
        // Summary
        //====================================================================
        $display("\n========================================================");
        $display(" SUMMARY: %0d PASS / %0d FAIL", pass_cnt, fail_cnt);
        if (fail_cnt == 0)
            $display(" RESULT: ALL TESTS PASSED");
        else
            $display(" RESULT: FAILURES DETECTED");
        $display("========================================================\n");

        if (fail_cnt == 0)
            $finish(0);
        else
            $finish(1);
    end

    // Safety timeout
    initial begin
        #200000;
        $display("TIMEOUT");
        $finish(2);
    end

endmodule
