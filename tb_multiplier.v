module tb_multiplier;

    reg         clk;
    reg         rst;
    reg         clk_en;
    reg  [7:0]  a;
    reg  [7:0]  b;

    wire [15:0] result;
    wire        active;

    multiplier uut (
        .clk    (clk),
        .rst    (rst),
        .clk_en (clk_en),
        .a      (a),
        .b      (b),
        .result (result),
        .active (active)
    );

    always #5 clk = ~clk;

    initial begin
        clk    = 0;
        rst    = 1;
        clk_en = 0;
        a      = 0;
        b      = 0;

        #20;
        rst = 0;

        // TEST 1: gated - nothing happens
        clk_en = 0;
        a = 8'd12;
        b = 8'd10;
        #30;               // result stays 0000

        // TEST 2: wake up - 12 x 10
        clk_en = 1;
        #20;               // result = 0078 (120 in hex)

        // TEST 3: 25 x 4
        a = 8'd25;
        b = 8'd4;
        #20;               // result = 0064 (100 in hex)

        // TEST 4: gate again
        clk_en = 0;
        a = 8'd99;
        b = 8'd99;
        #30;               // result freezes at 0064

        // TEST 5: wake - 15 x 15
        clk_en = 1;
        a = 8'd15;
        b = 8'd15;
        #20;               // result = 00E1 (225 in hex)

        #20;
        $finish;
    end

    initial begin
        $dumpfile("tb_multiplier.vcd");
        $dumpvars(0, tb_multiplier);
    end

endmodule