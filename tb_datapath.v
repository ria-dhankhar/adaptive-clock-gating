module tb_datapath;

    reg        clk, rst;

    // ALU inputs
    reg [7:0]  alu_a, alu_b;
    reg [1:0]  alu_op;

    // Shifter inputs
    reg [7:0]  shift_data;
    reg [2:0]  shift_amt;
    reg        shift_dir;

    // Multiplier inputs
    reg [7:0]  mult_a, mult_b;

    // outputs
    wire [7:0]  alu_result, shift_result;
    wire [15:0] mult_result;
    wire        alu_en, shift_en, mult_en;
    wire [7:0]  alu_threshold, shift_threshold, mult_threshold;
    wire [7:0]  alu_idle_count, shift_idle_count, mult_idle_count;

    // instantiate full datapath
    datapath dut (
        .clk             (clk),
        .rst             (rst),
        .alu_a           (alu_a),
        .alu_b           (alu_b),
        .alu_op          (alu_op),
        .alu_result      (alu_result),
        .shift_data      (shift_data),
        .shift_amt       (shift_amt),
        .shift_dir       (shift_dir),
        .shift_result    (shift_result),
        .mult_a          (mult_a),
        .mult_b          (mult_b),
        .mult_result     (mult_result),
        .alu_en          (alu_en),
        .shift_en        (shift_en),
        .mult_en         (mult_en),
        .alu_threshold   (alu_threshold),
        .shift_threshold (shift_threshold),
        .mult_threshold  (mult_threshold),
        .alu_idle_count  (alu_idle_count),
        .shift_idle_count(shift_idle_count),
        .mult_idle_count (mult_idle_count)
    );

    always #5 clk = ~clk;

    initial begin
        clk        = 0;
        rst        = 1;
        alu_a      = 0; alu_b = 0; alu_op = 0;
        shift_data = 0; shift_amt = 0; shift_dir = 0;
        mult_a     = 0; mult_b = 0;

        #20;
        rst = 0;

        // =============================================
        // PHASE 1: ALL THREE MODULES ACTIVE
        // watch: all enables stay HIGH
        // =============================================
        #10;
        alu_a = 8'd20;  alu_b = 8'd10;  alu_op = 2'b00;
        shift_data = 8'h0F; shift_amt = 3'd2; shift_dir = 0;
        mult_a = 8'd12; mult_b = 8'd10;
        #100;

        // =============================================
        // PHASE 2: ONLY ALU ACTIVE - others go idle
        // watch: shift_en and mult_en drop LOW after
        // their idle counters hit threshold
        // =============================================
        shift_data = 0;
        mult_a     = 0;
        mult_b     = 0;
        alu_a = 8'd50; alu_b = 8'd25; alu_op = 2'b01;
        #200;

        // =============================================
        // PHASE 3: ALL IDLE
        // watch: alu_en also drops - all three gated
        // this is maximum power saving
        // =============================================
        alu_a = 0; alu_b = 0;
        #200;

        // =============================================
        // PHASE 4: WAKE MULTIPLIER ONLY
        // watch: mult_en goes HIGH, others stay LOW
        // =============================================
        mult_a = 8'd15; mult_b = 8'd15;
        #100;

        // =============================================
        // PHASE 5: ALL ACTIVE AGAIN
        // watch: all enables back HIGH
        // thresholds may have adapted by now
        // =============================================
        alu_a = 8'd7;   alu_b = 8'd3;   alu_op = 2'b10;
        shift_data = 8'hF0; shift_amt = 3'd1; shift_dir = 1;
        mult_a = 8'd20; mult_b = 8'd5;
        #100;

        #20;
        $finish;
    end

    initial begin
        $dumpfile("tb_datapath.vcd");
        $dumpvars(0, tb_datapath);
    end

endmodule