module alu (
    input  wire        clk,
    input  wire        rst,
    input  wire        clk_en,
    input  wire [7:0]  a,
    input  wire [7:0]  b,
    input  wire [1:0]  op,
    output reg  [7:0]  result,
    output reg         active
);

    wire [7:0] computed;

    assign computed = (op == 2'b00) ? a + b :
                      (op == 2'b01) ? a - b :
                      (op == 2'b10) ? a & b :
                                      a | b ;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            result <= 8'b0;
            active <= 1'b0;
        end else if (clk_en) begin
            result <= computed;
            active <= (a != 8'b0 || b != 8'b0);
        end
    end

endmodule