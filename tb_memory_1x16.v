// Simple testbench for memory_1x16
`timescale 1ns/1ps

module tb_memory_1x16;
    reg        clk;
    reg        we;
    reg  [3:0] addr;
    reg        din;
    wire       dout;

    memory_1x16 uut (
        .clk  (clk),
        .we   (we),
        .addr (addr),
        .din  (din),
        .dout (dout)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer i;
    initial begin
        we = 0; addr = 0; din = 0;
        #12;

        // Write alternating 1,0 pattern into locations 0..15
        for (i = 0; i < 16; i = i + 1) begin
            @(negedge clk);
            we   = 1;
            addr = i[3:0];
            din  = ~i[0];
        end

        @(negedge clk);
        we = 0;

        // Read back (sync read: sample after clock edge settles)
        for (i = 0; i < 16; i = i + 1) begin
            @(negedge clk);
            addr = i[3:0];
            @(posedge clk);
            #1;
            $display("addr=%0d dout=%b", i, dout);
        end

        $finish;
    end
endmodule
