//======================================================
// FILE: pacemaker_top.v
//======================================================

module pacemaker_top (

    input  wire clk,
    input  wire rst_n,

    input  wire a_sense_raw,
    input  wire v_sense_raw,

    output wire a_pace,
    output wire v_pace,
    output wire blanking_ctrl
);

    wire ms_tick;

    wire a_sense;
    wire v_sense;

    wire lrl_timeout;
    wire av_timeout;
    wire ref_timeout;

    wire a_pace_trig;
    wire v_pace_trig;

    wire refractory_active;

    wire reset_lrl;
    wire reset_av;
    wire reset_ref;

    //--------------------------------------------------
    // Timebase
    //--------------------------------------------------

    timebase_gen u_timebase (
        .clk(clk),
        .rst_n(rst_n),
        .ms_tick(ms_tick)
    );

    //--------------------------------------------------
    // Input Conditioning
    //--------------------------------------------------

    input_conditioning u_input_cond (
        .clk(clk),
        .rst_n(rst_n),
        .a_sense_raw(a_sense_raw),
        .v_sense_raw(v_sense_raw),
        .refractory_active(refractory_active),
        .a_sense(a_sense),
        .v_sense(v_sense)
    );

    //--------------------------------------------------
    // Timers
    //--------------------------------------------------

    timers u_timers (
        .clk(clk),
        .rst_n(rst_n),
        .ms_tick(ms_tick),

        .reset_lrl(reset_lrl),
        .reset_av(reset_av),
        .reset_ref(reset_ref),

        .lrl_timeout(lrl_timeout),
        .av_timeout(av_timeout),
        .ref_timeout(ref_timeout)
    );

    //--------------------------------------------------
    // FSM
    //--------------------------------------------------

    fsm_controller u_fsm (
        .clk(clk),
        .rst_n(rst_n),

        .a_sense(a_sense),
        .v_sense(v_sense),

        .lrl_timeout(lrl_timeout),
        .av_timeout(av_timeout),
        .ref_timeout(ref_timeout),

        .a_pace_trig(a_pace_trig),
        .v_pace_trig(v_pace_trig),

        .refractory_active(refractory_active),

        .reset_lrl(reset_lrl),
        .reset_av(reset_av),
        .reset_ref(reset_ref)
    );

    //--------------------------------------------------
    // Pulse Generators
    //--------------------------------------------------

    pulse_generator u_a_pulse (
        .clk(clk),
        .rst_n(rst_n),
        .trigger(a_pace_trig),
        .ms_tick(ms_tick),
        .pulse_out(a_pace)
    );

    pulse_generator u_v_pulse (
        .clk(clk),
        .rst_n(rst_n),
        .trigger(v_pace_trig),
        .ms_tick(ms_tick),
        .pulse_out(v_pace)
    );

    assign blanking_ctrl = refractory_active;

endmodule