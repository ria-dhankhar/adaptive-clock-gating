module multiplier (
    input  wire        clk,
    input  wire        rst,
    input  wire        clk_en,
    input  wire [7:0]  a,
    input  wire [7:0]  b,
    output reg  [15:0] result,   // 8x8 = 16 bit result
    output reg         active
);

    wire [15:0] product;

    assign product = a * b;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            result <= 16'b0;
            active <= 1'b0;
        end else if (clk_en) begin
            result <= product;
            active <= (a != 8'b0 && b != 8'b0);
        end
    end

endmodule