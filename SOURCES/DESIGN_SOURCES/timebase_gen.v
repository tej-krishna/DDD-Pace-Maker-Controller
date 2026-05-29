// ======================================================
// FILE: timebase_gen.v
// Purpose: Generate 1ms tick from 50MHz clock
//======================================================

module timebase_gen (
    input  wire clk,
    input  wire rst_n,
    output reg  ms_tick
);

    parameter CLK_FREQ = 50000000;
    parameter TICK_1MS = 10;

    reg [31:0] counter;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            counter <= 0;
            ms_tick <= 0;
        end else begin
            if (counter == TICK_1MS - 1) begin
                counter <= 0;
                ms_tick <= 1;
            end else begin
                counter <= counter + 1;
                ms_tick <= 0;
            end
        end
    end

endmodule