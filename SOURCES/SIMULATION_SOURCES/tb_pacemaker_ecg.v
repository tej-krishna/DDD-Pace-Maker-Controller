`timescale 1ns / 1ps

module tb_pacemaker_ecg;

    // Inputs
    reg clk;
    reg rst_n;
    reg a_sense_raw;
    reg v_sense_raw;

    // Outputs
    wire a_pace;
    wire v_pace;
    wire blanking_ctrl;

    // Instantiate the Unit Under Test (UUT)
    pacemaker_top uut (
        .clk(clk),
        .rst_n(rst_n),
        .a_sense_raw(a_sense_raw),
        .v_sense_raw(v_sense_raw),
        .a_pace(a_pace),
        .v_pace(v_pace),
        .blanking_ctrl(blanking_ctrl)
    );

    // 50 MHz clock generation (20ns period)
    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end
    
    integer file_id;
    integer scan_result;
    reg file_a_sense, file_v_sense;
    integer step_count;
    
    // 1 ms tick tracking (UUT generates a 1ms tick internally from 50MHz clk)
    // 1 ms = 1,000,000 ns
    // To match MATLAB's 1000 Hz sample rate, we read a new line every 1ms.

    initial begin
        // Initialize Inputs
        rst_n = 0;
        a_sense_raw = 0;
        v_sense_raw = 0;
        step_count = 0;

        // Open the MATLAB generated file
        // IMPORTANT: Adjust this path if Vivado cannot find the file during simulation.
        // If simulating in Vivado GUI, the working directory is often inside project_1.sim/...
        file_id = $fopen("../../../../MATLAB/ecg_stimulus.txt", "r");
        
        if (file_id == 0) begin
            // Fallback absolute path in case relative fails
            file_id = $fopen("e:/PROJECTS/VERILOG/PACE_MAKER/MATLAB/ecg_stimulus.txt", "r");
        end

        if (file_id == 0) begin
            $display("ERROR: Could not open ecg_stimulus.txt.");
            $display("Ensure you ran ecg_preprocess.m in MATLAB first.");
            $finish;
        end

        // Wait 100 ns for global reset to finish
        #100;
        rst_n = 1;
        
        // Loop to read file every 1 ms
        while (!$feof(file_id)) begin
            scan_result = $fscanf(file_id, "%b %b\n", file_a_sense, file_v_sense);
            if (scan_result == 2) begin
                a_sense_raw = file_a_sense;
                v_sense_raw = file_v_sense;
            end
            
            // Hold the signal high for just 1 clock cycle to simulate a pulse
            #20;
            a_sense_raw = 0;
            v_sense_raw = 0;
            
            // Wait for the remainder of the 200 ns tick (200 ns - 20 ns)
            #180; 
            step_count = step_count + 1;
        end
        
        $display("Simulation finished after %d ms.", step_count);
        $fclose(file_id);
        $finish;
    end

endmodule
