module datapath (
    input  wire        clk,
    input  wire        rst,

    // ALU ports
    input  wire [7:0]  alu_a,
    input  wire [7:0]  alu_b,
    input  wire [1:0]  alu_op,
    output wire [7:0]  alu_result,

    // Shifter ports
    input  wire [7:0]  shift_data,
    input  wire [2:0]  shift_amt,
    input  wire        shift_dir,
    output wire [7:0]  shift_result,

    // Multiplier ports
    input  wire [7:0]  mult_a,
    input  wire [7:0]  mult_b,
    output wire [15:0] mult_result,

    // expose enables and thresholds for monitoring
    output wire        alu_en,
    output wire        shift_en,
    output wire        mult_en,
    output wire [7:0]  alu_threshold,
    output wire [7:0]  shift_threshold,
    output wire [7:0]  mult_threshold,
    output wire [7:0]  alu_idle_count,
    output wire [7:0]  shift_idle_count,
    output wire [7:0]  mult_idle_count
);

    // internal activity wires
    wire alu_active, shift_active, mult_active;

    // internal enable wires from controller
    wire alu_en_int, shift_en_int, mult_en_int;

    // activity monitor
    wire [7:0] alu_idle, shift_idle, mult_idle;

    activity_monitor monitor (
        .clk             (clk),
        .rst             (rst),
        .alu_active      (alu_active),
        .shift_active    (shift_active),
        .mult_active     (mult_active),
        .alu_idle_count  (alu_idle),
        .shift_idle_count(shift_idle),
        .mult_idle_count (mult_idle)
    );

    gating_controller controller (
        .clk             (clk),
        .rst             (rst),
        .alu_idle_count  (alu_idle),
        .shift_idle_count(shift_idle),
        .mult_idle_count (mult_idle),
        .alu_active      (alu_active),
        .shift_active    (shift_active),
        .mult_active     (mult_active),
        .alu_en          (alu_en_int),
        .shift_en        (shift_en_int),
        .mult_en         (mult_en_int),
        .alu_threshold   (alu_threshold),
        .shift_threshold (shift_threshold),
        .mult_threshold  (mult_threshold)
    );

    // connect outputs for monitoring
    assign alu_en          = alu_en_int;
    assign shift_en        = shift_en_int;
    assign mult_en         = mult_en_int;
    assign alu_idle_count  = alu_idle;
    assign shift_idle_count= shift_idle;
    assign mult_idle_count = mult_idle;

    alu alu_inst (
        .clk    (clk),
        .rst    (rst),
        .clk_en (alu_en_int),
        .a      (alu_a),
        .b      (alu_b),
        .op     (alu_op),
        .result (alu_result),
        .active (alu_active)
    );

    shifter shift_inst (
        .clk       (clk),
        .rst       (rst),
        .clk_en    (shift_en_int),
        .data_in   (shift_data),
        .shift_amt (shift_amt),
        .direction (shift_dir),
        .result    (shift_result),
        .active    (shift_active)
    );

    multiplier mult_inst (
        .clk    (clk),
        .rst    (rst),
        .clk_en (mult_en_int),
        .a      (mult_a),
        .b      (mult_b),
        .result (mult_result),
        .active (mult_active)
    );

endmodule