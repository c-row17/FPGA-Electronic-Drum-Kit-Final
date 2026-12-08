module i2s_transmitter (input wire clk, input wire reset, input wire signed [8:0] audio_in,
    output reg bclk = 0, output reg lrclk = 0, output reg din = 0);

// 100 mhz / 32 = 3.125 mhz bclk, / 64 = 48.83 khz lrclk
localparam integer HALF_PERIOD = 16;

reg [4:0] clk_counter = 0;
reg [5:0] bit_counter = 0;
reg [31:0] sample = 0;

always @(posedge clk) begin
    if (reset) begin
        clk_counter <= 0; bit_counter <= 0; bclk <= 0; lrclk <= 0; din <= 0; sample <= 0;
    end else if (clk_counter == HALF_PERIOD - 1) begin
        clk_counter <= 0;
        bclk <= ~bclk;

        // change stuff on the falling edge, amp reads on the rising edge
        if (bclk) begin
            bit_counter <= bit_counter + 1'b1;

            // lrclk low = left (slots 0-31), high = right (slots 32-63)
            lrclk <= bit_counter[5] ^ (bit_counter[4:0] == 5'd31);

            // real i2s: msb goes out one bclk after lrclk flips
            din <= sample[5'd31 - bit_counter[4:0]];

            // grab a new sample right before the left word starts, same one for both sides
            if (bit_counter == 6'd63) sample <= {audio_in, 23'b0};
        end
    end else clk_counter <= clk_counter + 1'b1;
end

endmodule
