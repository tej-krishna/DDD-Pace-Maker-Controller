//======================================================
// FILE: timers.v
// Purpose:
// LRL, AV Delay, Refractory timers
//======================================================

module timers (
    input  wire clk,
    input  wire rst_n,
    input  wire ms_tick,

    input  wire reset_lrl,
    input  wire reset_av,
    input  wire reset_ref,

    output reg lrl_timeout,
    output reg av_timeout,
    output reg ref_timeout
);

        parameter LRL_TIME = 1000;
        parameter AV_TIME  = 150;
        parameter REF_TIME = 250;

    reg [15:0] lrl_cnt;
    reg [15:0] av_cnt;
    reg [15:0] ref_cnt;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            lrl_cnt <= 0;
            av_cnt  <= 0;
            ref_cnt <= 0;

            lrl_timeout <= 0;
            av_timeout  <= 0;
            ref_timeout <= 0;
        end else begin

            lrl_timeout <= 0;
            av_timeout  <= 0;
            ref_timeout <= 0;

            if (ms_tick) begin

                // LRL TIMER
                if (reset_lrl) begin
                    lrl_cnt <= 0;
                end else begin
                    if (lrl_cnt >= LRL_TIME) begin
                        lrl_timeout <= 1;
                        lrl_cnt <= 0;
                    end else begin
                        lrl_cnt <= lrl_cnt + 1;
                    end
                end

                // AV TIMER
                if (reset_av) begin
                    av_cnt <= 0;
                end else begin
                    if (av_cnt >= AV_TIME) begin
                        av_timeout <= 1;
                    end else begin
                        av_cnt <= av_cnt + 1;
                    end
                end

                // REF TIMER
                if (reset_ref) begin
                    ref_cnt <= 0;
                end else begin
                    if (ref_cnt >= REF_TIME) begin
                        ref_timeout <= 1;
                    end else begin
                        ref_cnt <= ref_cnt + 1;
                    end
                end

            end
        end
    end

endmodule