module tb_shifter;

    reg        clk;
    reg        rst;
    reg        clk_en;
    reg [7:0]  data_in;
    reg [2:0]  shift_amt;
    reg        direction;

    wire [7:0] result;
    wire       active;

    shifter uut (
        .clk       (clk),
        .rst       (rst),
        .clk_en    (clk_en),
        .data_in   (data_in),
        .shift_amt (shift_amt),
        .direction (direction),
        .result    (result),
        .active    (active)
    );

    always #5 clk = ~clk;

    initial begin
        clk       = 0;
        rst       = 1;
        clk_en    = 0;
        data_in   = 0;
        shift_amt = 0;
        direction = 0;

        #20;
        rst = 0;

        // TEST 1: gated - nothing should happen
        clk_en  = 0;
        data_in = 8'b00001111;  // 0F
        shift_amt = 3'd2;
        direction = 0;          // left shift
        #30;                    // result stays 00

        // TEST 2: wake up - left shift by 2
        clk_en = 1;
        #20;
        // 00001111 << 2 = 00111100 = 3C

        // TEST 3: right shift by 3
        data_in   = 8'b11110000;  // F0
        shift_amt = 3'd3;
        direction = 1;            // right
        #20;
        // 11110000 >> 3 = 00011110 = 1E

        // TEST 4: gate again
        clk_en  = 0;
        data_in = 8'hFF;
        #30;                    // result freezes

        // TEST 5: wake, left shift by 1
        clk_en    = 1;
        data_in   = 8'b00000001;
        shift_amt = 3'd1;
        direction = 0;
        #20;
        // 00000001 << 1 = 00000010 = 02

        #20;
        $finish;
    end

    initial begin
        $dumpfile("tb_shifter.vcd");
        $dumpvars(0, tb_shifter);
    end

endmodule