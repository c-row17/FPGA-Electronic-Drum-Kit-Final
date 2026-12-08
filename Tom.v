`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/13/2026 10:07:59 PM
// Design Name: 
// Module Name: Tom
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module Tom(
    input wire clk,
    input wire reset,
    input wire trigger,
    input wire [7:0] velocity,

    output reg [7:0] amplitude,
    output reg signed [8:0] tone_out
);

    // 100 MHz system clock
    reg [18:0] counter = 0;
    reg [23:0] sound_counter = 0;
    reg [18:0] half_period;

    reg [7:0] starting_amplitude = 0;

    reg playing = 0;
    reg wave_state = 0;

    
    // -----------------------------------------
    // Pitch decay
    // -----------------------------------------
    always @(*) begin

        if (sound_counter < 500000)
            half_period = 19'd227272;   // ~220 Hz

        else if (sound_counter < 1000000)
            half_period = 19'd263157;   // ~190 Hz

        else if (sound_counter < 2000000)
            half_period = 19'd303029;   // ~165 Hz

        else
            half_period = 19'd333332;   // ~150 Hz

    end


    // -----------------------------------------
    // Amplitude decay envelope
    // -----------------------------------------
    always @(*) begin

        if (!playing)
            amplitude = 0;

        else if (sound_counter < 2000000)
            amplitude = starting_amplitude;

        else if (sound_counter < 4000000)
            amplitude = starting_amplitude
                      - (starting_amplitude >> 2);

        else if (sound_counter < 6000000)
            amplitude = starting_amplitude >> 1;

        else if (sound_counter < 8000000)
            amplitude = starting_amplitude >> 2;

        else
            amplitude = starting_amplitude >> 3;

    end

    // -----------------------------------------
    // Apply amplitude to square waveform
    // -----------------------------------------
    always @(*) begin

        if (!playing)
            tone_out = 0;

        else if (wave_state)
            tone_out = $signed({1'b0, amplitude});

        else
            tone_out = -$signed({1'b0, amplitude});

    end

    // -----------------------------------------
    // Tom control and waveform timing
    // -----------------------------------------
    always @(posedge clk) begin

        if (reset) begin
            counter            <= 0;
            sound_counter      <= 0;
            starting_amplitude <= 0;
            wave_state         <= 0;
            playing            <= 0;
        end

        else if (trigger) begin // restart on every new hit
            starting_amplitude <= velocity;
            counter            <= 0;
            sound_counter      <= 0;
            wave_state         <= 0;
            playing            <= 1;
        end

        else if (playing) begin

            sound_counter <= sound_counter + 1'b1;

            // Generate waveform frequency
            if (counter >= half_period) begin
                counter    <= 0;
                wave_state <= ~wave_state;
            end
            else begin
                counter <= counter + 1'b1;
            end

            // End Tom after 100 ms
            if (sound_counter >= 24'd9999999) begin
                playing       <= 0;
                wave_state    <= 0;
                counter       <= 0;
                sound_counter <= 0;
            end

        end

        else begin
            counter    <= 0;
            wave_state <= 0;
        end

    end

endmodule
