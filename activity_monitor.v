module activity_monitor (
    input  wire        clk,
    input  wire        rst,

    // activity signals from each module
    input  wire        alu_active,
    input  wire        shift_active,
    input  wire        mult_active,

    // idle counters - how many cycles each has been idle
    output reg  [7:0]  alu_idle_count,
    output reg  [7:0]  shift_idle_count,
    output reg  [7:0]  mult_idle_count
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            alu_idle_count   <= 8'b0;
            shift_idle_count <= 8'b0;
            mult_idle_count  <= 8'b0;
        end else begin

            // ALU counter
            if (alu_active)
                alu_idle_count <= 8'b0;      // reset when active
            else
                alu_idle_count <= alu_idle_count + 1;  // count up when idle

            // Shifter counter
            if (shift_active)
                shift_idle_count <= 8'b0;
            else
                shift_idle_count <= shift_idle_count + 1;

            // Multiplier counter
            if (mult_active)
                mult_idle_count <= 8'b0;
            else
                mult_idle_count <= mult_idle_count + 1;

        end
    end

endmodule