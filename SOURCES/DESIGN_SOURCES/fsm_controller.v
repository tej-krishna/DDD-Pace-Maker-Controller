//======================================================
// FILE: fsm_controller.v
// Purpose: Main DDD pacemaker FSM
//======================================================

module fsm_controller (
    input  wire clk,
    input  wire rst_n,

    input  wire a_sense,
    input  wire v_sense,

    input  wire lrl_timeout,
    input  wire av_timeout,
    input  wire ref_timeout,

    output reg a_pace_trig,
    output reg v_pace_trig,

    output reg refractory_active,

    output reg reset_lrl,
    output reg reset_av,
    output reg reset_ref
);

    localparam IDLE        = 3'd0;
    localparam A_PACE      = 3'd1;
    localparam AV_DELAY    = 3'd2;
    localparam V_PACE      = 3'd3;
    localparam REFRACTORY  = 3'd4;

    reg [2:0] state, next_state;

    //--------------------------------------------------
    // State Register
    //--------------------------------------------------

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            state <= IDLE;
        else
            state <= next_state;
    end

    //--------------------------------------------------
    // Next State Logic
    //--------------------------------------------------

    always @(*) begin

        next_state = state;

        case(state)

            IDLE: begin
                if (a_sense)
                    next_state = AV_DELAY;
                else if (lrl_timeout)
                    next_state = A_PACE;
            end

            A_PACE:
                next_state = AV_DELAY;

            AV_DELAY: begin
                if (v_sense)
                    next_state = REFRACTORY;
                else if (av_timeout)
                    next_state = V_PACE;
            end

            V_PACE:
                next_state = REFRACTORY;

            REFRACTORY: begin
                if (ref_timeout)
                    next_state = IDLE;
            end

        endcase
    end

    //--------------------------------------------------
    // Output Logic
    //--------------------------------------------------

    always @(*) begin

        a_pace_trig = 0;
        v_pace_trig = 0;

        refractory_active = 0;

        reset_lrl = 0;
        reset_av  = 0;
        reset_ref = 0;

        case(state)

            IDLE: begin
                reset_ref = 1;
            end

            A_PACE: begin
                a_pace_trig = 1;
                reset_lrl = 1;
                reset_av = 1;
            end

            AV_DELAY: begin
            end

            V_PACE: begin
                v_pace_trig = 1;
                reset_lrl = 1;
                reset_ref = 1;
            end

            REFRACTORY: begin
                refractory_active = 1;
            end

        endcase
    end

endmodule