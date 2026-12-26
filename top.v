`ifdef SYNTHESIS

module top (
    input  wire clk,
    input  wire rst,       // Active-high asynchronous reset
    input  wire in_a,
    input  wire in_b,
    input  wire sel0,
    input  wire in_c,
    input  wire in_d,
    input  wire sel1,
    input  wire in_e,
    input  wire in_f,
    input  wire sel2,
    input  wire in_g,
    input  wire in_h,
    input  wire sel3,
    input  wire in_i,
    input  wire in_j,
    input  wire sel4,
    input  wire in_k,
    input  wire in_l,
    input  wire sel5,
    output wire out_0,
    output wire out_1,
    output wire out_2,
    output wire out_3,
    output wire out_4,
    output wire out_5,
    output wire out_6,
    output wire out_7,
    output wire out_8,
    output wire out_9,
    output wire out_10,
    output wire out_11
);

`else

module top_RTL (
    input  wire clk,
    input  wire rst,       // Active-high asynchronous reset
    input  wire in_a,
    input  wire in_b,
    input  wire sel0,
    input  wire in_c,
    input  wire in_d,
    input  wire sel1,
    input  wire in_e,
    input  wire in_f,
    input  wire sel2,
    input  wire in_g,
    input  wire in_h,
    input  wire sel3,
    input  wire in_i,
    input  wire in_j,
    input  wire sel4,
    input  wire in_k,
    input  wire in_l,
    input  wire sel5,
    output wire out_0,
    output wire out_1,
    output wire out_2,
    output wire out_3,
    output wire out_4,
    output wire out_5,
    output wire out_6,
    output wire out_7,
    output wire out_8,
    output wire out_9,
    output wire out_10,
    output wire out_11
);

`endif

    reg  reg_0;
    reg  reg_1;
    reg  reg_2;
    reg  reg_3;
    reg  reg_4;
    reg  reg_5;
    reg  reg_6;
    reg  reg_7;
    reg  reg_8;
    reg  reg_9;
    reg  reg_10;
    reg  reg_11;

    wire mux0_y;
    wire mux1_y;
    wire mux2_y;
    wire mux3_y;
    wire mux4_y;
    wire mux5_y;

    mux2x1 u_mux0 (
        .d0  (in_a),
        .d1  (in_b),
        .sel (sel0),
        .y   (mux0_y)
    );

    mux2x1 u_mux1 (
        .d0  (in_c),
        .d1  (in_d),
        .sel (sel1),
        .y   (mux1_y)
    );

    mux2x1 u_mux2 (
        .d0  (in_e),
        .d1  (in_f),
        .sel (sel2),
        .y   (mux2_y)
    );

    mux2x1 u_mux3 (
        .d0  (in_g),
        .d1  (in_h),
        .sel (sel3),
        .y   (mux3_y)
    );

    mux2x1 u_mux4 (
        .d0  (in_i),
        .d1  (in_j),
        .sel (sel4),
        .y   (mux4_y)
    );

    mux2x1 u_mux5 (
        .d0  (in_k),
        .d1  (in_l),
        .sel (sel5),
        .y   (mux5_y)
    );

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            reg_0  <= 1'b0;
            reg_1  <= 1'b0;
            reg_2  <= 1'b0;
            reg_3  <= 1'b0;
            reg_4  <= 1'b0;
            reg_5  <= 1'b0;
            reg_6  <= 1'b0;
            reg_7  <= 1'b0;
            reg_8  <= 1'b0;
            reg_9  <= 1'b0;
            reg_10 <= 1'b0;
            reg_11 <= 1'b0;
        end else begin
            reg_0  <= mux0_y;
            reg_1  <= mux0_y;
            reg_2  <= mux1_y;
            reg_3  <= mux1_y;
            reg_4  <= mux2_y;
            reg_5  <= mux2_y;
            reg_6  <= mux3_y;
            reg_7  <= mux3_y;
            reg_8  <= mux4_y;
            reg_9  <= mux4_y;
            reg_10 <= mux5_y;
            reg_11 <= mux5_y;
        end
    end

    assign out_0  = reg_0;
    assign out_1  = reg_1;
    assign out_2  = reg_2;
    assign out_3  = reg_3;
    assign out_4  = reg_4;
    assign out_5  = reg_5;
    assign out_6  = reg_6;
    assign out_7  = reg_7;
    assign out_8  = reg_8;
    assign out_9  = reg_9;
    assign out_10 = reg_10;
    assign out_11 = reg_11;

endmodule
