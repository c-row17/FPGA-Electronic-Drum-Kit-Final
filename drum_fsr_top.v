module drum_fsr_top (input clk, input btnC,
    input vauxp6, input vauxn6, input vauxp7, input vauxn7,
    input vauxp14, input vauxn14, input vauxp15, input vauxn15,
    output i2s_bclk, output i2s_lrclk, output i2s_din);

wire [11:0] f1, f2, f3, f4;
wire t_kick, t_snare, t_tom, t_hat;
wire [7:0] v_kick, v_snare, v_tom, v_hat;
wire signed [8:0] kick_tone, snare_tone, tom_tone, hihat_tone, mixed_audio;

// fsr1 = kick, fsr2 = snare, fsr3 = tom, fsr4 = hi-hat, hit strength sets each drum's volume
fsr_adc adc (.clk(clk), .vauxp6(vauxp6), .vauxn6(vauxn6), .vauxp7(vauxp7), .vauxn7(vauxn7),
    .vauxp14(vauxp14), .vauxn14(vauxn14), .vauxp15(vauxp15), .vauxn15(vauxn15),
    .f1(f1), .f2(f2), .f3(f3), .f4(f4));

pad_trigger pad1 (.clk(clk), .reset(btnC), .val(f1), .trigger(t_kick), .velocity(v_kick));
pad_trigger pad2 (.clk(clk), .reset(btnC), .val(f2), .trigger(t_snare), .velocity(v_snare));
pad_trigger pad3 (.clk(clk), .reset(btnC), .val(f3), .trigger(t_tom), .velocity(v_tom));
pad_trigger pad4 (.clk(clk), .reset(btnC), .val(f4), .trigger(t_hat), .velocity(v_hat));

Kick kick (.clk(clk), .reset(btnC), .trigger(t_kick), .velocity(v_kick),
    .amplitude(), .tone_out(kick_tone), .pitch_hz());
Snare snare (.clk(clk), .reset(btnC), .trigger(t_snare), .velocity(v_snare),
    .amplitude(), .tone_out(snare_tone), .lfsr_value());
Tom tom (.clk(clk), .reset(btnC), .trigger(t_tom), .velocity(v_tom),
    .amplitude(), .tone_out(tom_tone));
HiHat hihat (.clk(clk), .reset(btnC), .trigger(t_hat), .velocity(v_hat),
    .amplitude(), .tone_out(hihat_tone), .lfsr_value());

audio_mixer mixer (.kick_tone(kick_tone), .tom_tone(tom_tone), .snare_tone(snare_tone),
    .hihat_tone(hihat_tone), .mixed_audio(mixed_audio));

i2s_transmitter i2s (.clk(clk), .reset(btnC), .audio_in(mixed_audio),
    .bclk(i2s_bclk), .lrclk(i2s_lrclk), .din(i2s_din));

endmodule
