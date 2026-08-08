module tb_alu;

    // inputs to ALU - we drive these
    reg        clk;
    reg        rst;
    reg        clk_en;
    reg [7:0]  a;
    reg [7:0]  b;
    reg [1:0]  op;

    // outputs from ALU - we just watch these
    wire [7:0] result;
    wire       active;

    // connect testbench to ALU
    alu uut (
        .clk    (clk),
        .rst    (rst),
        .clk_en (clk_en),
        .a      (a),
        .b      (b),
        .op     (op),
        .result (result),
        .active (active)
    );

    // generate clock - toggles every 5ns = 100MHz
    always #5 clk = ~clk;

    initial begin
        // initialize everything
        clk    = 0;
        rst    = 1;
        clk_en = 0;
        a      = 0;
        b      = 0;
        op     = 0;

        // hold reset for 2 clock cycles
        #20;
        rst = 0;

        // === TEST 1: ALU gated off - should do nothing ===
        clk_en = 0;
        a = 8'd15;
        b = 8'd10;
        op = 2'b00;  // add
        #30;         // wait 3 cycles - result should NOT update

        // === TEST 2: enable clock - ALU wakes up ===
        clk_en = 1;
        #20;         // now result should = 25

        // === TEST 3: subtraction ===
        op = 2'b01;  // subtract
        a  = 8'd50;
        b  = 8'd20;
        #20;         // result should = 30

        // === TEST 4: gate clock again - idle ===
        clk_en = 0;
        a = 8'd99;
        b = 8'd1;
        #40;         // result should stay at 30 - frozen

        // === TEST 5: wake up again ===
        clk_en = 1;
        op = 2'b10;  // AND
        a  = 8'hFF;
        b  = 8'h0F;
        #20;         // result should = 0x0F

        #20;
        $finish;
    end

    // save waveform
    initial begin
        $dumpfile("tb_alu.vcd");
        $dumpvars(0, tb_alu);
    end

endmodule