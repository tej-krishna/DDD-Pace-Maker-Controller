//======================================================
// FILE: input_conditioning.v
// Purpose:
// 1. Synchronization
// 2. Refractory filtering
//======================================================

module input_conditioning (
    input  wire clk,
    input  wire rst_n,
    input  wire a_sense_raw,
    input  wire v_sense_raw,
    input  wire refractory_active,

    output wire a_sense,
    output wire v_sense
);

    reg a_ff1, a_ff2;
    reg v_ff1, v_ff2;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            a_ff1 <= 0;
            a_ff2 <= 0;
            v_ff1 <= 0;
            v_ff2 <= 0;
        end else begin
            a_ff1 <= a_sense_raw;
            a_ff2 <= a_ff1;

            v_ff1 <= v_sense_raw;
            v_ff2 <= v_ff1;
        end
    end

    assign a_sense = (refractory_active) ? 0 : a_ff2;
    assign v_sense = (refractory_active) ? 0 : v_ff2;

endmodule