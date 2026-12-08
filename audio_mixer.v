module audio_mixer (input wire signed [8:0] kick_tone, input wire signed [8:0] tom_tone,
    input wire signed [8:0] snare_tone, input wire signed [8:0] hihat_tone,
    output wire signed [8:0] mixed_audio);

localparam signed [10:0]
    MAX_V = 11'sd255,
    MIN_V = -11'sd255;

// sign extend and add
wire signed [10:0] total = {{2{kick_tone[8]}}, kick_tone} + {{2{tom_tone[8]}}, tom_tone} +
    {{2{snare_tone[8]}}, snare_tone} + {{2{hihat_tone[8]}}, hihat_tone};

// clip instead of dividing, one drum alone plays full volume
assign mixed_audio = (total > MAX_V) ? 9'sd255 :
                     (total < MIN_V) ? -9'sd255 : total[8:0];

endmodule
