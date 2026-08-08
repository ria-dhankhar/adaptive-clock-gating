module gating_controller (
    input  wire        clk,
    input  wire        rst,

    // from activity monitor
    input  wire [7:0]  alu_idle_count,
    input  wire [7:0]  shift_idle_count,
    input  wire [7:0]  mult_idle_count,

    // activity signals (for wakeup)
    input  wire        alu_active,
    input  wire        shift_active,
    input  wire        mult_active,

    // clock enables out to datapath
    output reg         alu_en,
    output reg         shift_en,
    output reg         mult_en,

    // adaptive thresholds (visible for monitoring)
    output reg  [7:0]  alu_threshold,
    output reg  [7:0]  shift_threshold,
    output reg  [7:0]  mult_threshold
);

    // how often each module has been woken up recently
    reg [7:0] alu_wakeup_count;
    reg [7:0] shift_wakeup_count;
    reg [7:0] mult_wakeup_count;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            alu_en    <= 1'b1;
            shift_en  <= 1'b1;
            mult_en   <= 1'b1;

            alu_threshold   <= 8'd8;   // start: gate after 8 idle cycles
            shift_threshold <= 8'd8;
            mult_threshold  <= 8'd8;

            alu_wakeup_count   <= 8'b0;
            shift_wakeup_count <= 8'b0;
            mult_wakeup_count  <= 8'b0;

        end else begin

            // === ALU GATING LOGIC ===
            if (alu_active) begin
                alu_en <= 1'b1;                         // wake immediately
                alu_wakeup_count <= alu_wakeup_count + 1;
            end else if (alu_idle_count >= alu_threshold) begin
                alu_en <= 1'b0;                         // gate it
            end

            // === SHIFTER GATING LOGIC ===
            if (shift_active) begin
                shift_en <= 1'b1;
                shift_wakeup_count <= shift_wakeup_count + 1;
            end else if (shift_idle_count >= shift_threshold) begin
                shift_en <= 1'b0;
            end

            // === MULTIPLIER GATING LOGIC ===
            if (mult_active) begin
                mult_en <= 1'b1;
                mult_wakeup_count <= mult_wakeup_count + 1;
            end else if (mult_idle_count >= mult_threshold) begin
                mult_en <= 1'b0;
            end

            // === ADAPTIVE THRESHOLD LOGIC ===
            // if a module wakes up often → lower threshold (gate sooner)
            // if a module rarely wakes up → raise threshold (be patient)

            // ALU threshold adaptation
            if (alu_wakeup_count > 8'd16)
                alu_threshold <= 8'd4;    // very busy - gate quickly
            else if (alu_wakeup_count > 8'd8)
                alu_threshold <= 8'd8;    // medium - default
            else
                alu_threshold <= 8'd16;   // rarely used - wait longer

            // Shifter threshold adaptation
            if (shift_wakeup_count > 8'd16)
                shift_threshold <= 8'd4;
            else if (shift_wakeup_count > 8'd8)
                shift_threshold <= 8'd8;
            else
                shift_threshold <= 8'd16;

            // Multiplier threshold adaptation
            if (mult_wakeup_count > 8'd16)
                mult_threshold <= 8'd4;
            else if (mult_wakeup_count > 8'd8)
                mult_threshold <= 8'd8;
            else
                mult_threshold <= 8'd16;

        end
    end

endmodule