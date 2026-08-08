module shifter (
    input  wire        clk,
    input  wire        rst,
    input  wire        clk_en,
    input  wire [7:0]  data_in,
    input  wire [2:0]  shift_amt,  // how many bits to shift (0-7)
    input  wire        direction,  // 0=left, 1=right
    output reg  [7:0]  result,
    output reg         active
);

    wire [7:0] shifted;

    assign shifted = (direction == 0) ? (data_in << shift_amt) :
                                        (data_in >> shift_amt) ;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            result <= 8'b0;
            active <= 1'b0;
        end else if (clk_en) begin
            result <= shifted;
            active <= (data_in != 8'b0);
        end
    end

endmodule