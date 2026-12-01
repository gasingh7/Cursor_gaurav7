// Simple testbench for memory_1x4
`timescale 1ns/1ps

module tb_memory_1x4;
    reg        clk;
    reg        we;
    reg  [1:0] addr;
    reg        din;
    wire       dout;

    memory_1x4 uut (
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

        // Write 1,0,1,0 into locations 0..3
        for (i = 0; i < 4; i = i + 1) begin
            @(negedge clk);
            we   = 1;
            addr = i[1:0];
            din  = i[0] ^ 1'b1;   // 1,0,1,0
        end

        @(negedge clk);
        we = 0;

        // Read back
        for (i = 0; i < 4; i = i + 1) begin
            @(negedge clk);
            addr = i[1:0];
            #1;
            $display("addr=%0d dout=%b", i, dout);
        end

        $finish;
    end
endmodule
