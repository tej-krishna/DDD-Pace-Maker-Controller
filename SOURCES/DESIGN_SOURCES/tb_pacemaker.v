`timescale 1ns/1ps

module tb_pacemaker;

    reg clk;
    reg rst_n;

    reg a_sense_raw;
    reg v_sense_raw;

    wire a_pace;
    wire v_pace;
    wire blanking_ctrl;

    pacemaker_top DUT (
        .clk(clk),
        .rst_n(rst_n),

        .a_sense_raw(a_sense_raw),
        .v_sense_raw(v_sense_raw),

        .a_pace(a_pace),
        .v_pace(v_pace),
        .blanking_ctrl(blanking_ctrl)
    );

    //------------------------------------------------
    // 50 MHz Clock
    //------------------------------------------------

    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end

    //------------------------------------------------
    // Stimulus
    //------------------------------------------------

    initial begin

        rst_n = 0;
        a_sense_raw = 0;
        v_sense_raw = 0;

        //--------------------------------------------
        // RESET
        //--------------------------------------------

        #100;
        rst_n = 1;

        //--------------------------------------------
        // TC1 : Normal atrial sense
        //--------------------------------------------

        #200;

        a_sense_raw = 1;
        #20;
        a_sense_raw = 0;

        //--------------------------------------------
        // ventricular sense before timeout
        //--------------------------------------------

        #200;

        v_sense_raw = 1;
        #20;
        v_sense_raw = 0;

        //--------------------------------------------
        // TC2 : No ventricular beat
        //--------------------------------------------

        #1000;

        a_sense_raw = 1;
        #20;
        a_sense_raw = 0;

        //--------------------------------------------
        // NO v_sense
        // should generate v_pace
        //--------------------------------------------

        #2000;

        //--------------------------------------------
        // TC3 : No heartbeat at all
        //--------------------------------------------

        // should generate a_pace automatically

        #10000;

        //--------------------------------------------
        // END SIMULATION
        //--------------------------------------------

        $stop;

    end

endmodule