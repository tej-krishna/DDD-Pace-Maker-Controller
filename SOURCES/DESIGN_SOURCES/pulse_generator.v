//======================================================
// FILE: pulse_generator.v
// Purpose: Generate 1ms pacing pulse
//======================================================

module pulse_generator (
    input  wire clk,
    input  wire rst_n,
    input  wire trigger,
    input  wire ms_tick,

    output reg pulse_out
);

    reg active;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pulse_out <= 0;
            active <= 0;
        end else begin

            if (trigger) begin
                pulse_out <= 1;
                active <= 1;
            end

            else if (active && ms_tick) begin
                pulse_out <= 0;
                active <= 0;
            end
        end
    end

endmodule