module pad_trigger (input clk, input reset, input [11:0] val,
    output reg trigger, output reg [7:0] velocity);

// SCALE = (255 - MIN_VEL) * 1024 / (PEAK_MAX - ON_TH) = 215 * 1024 / 3300 ~ 67
localparam
    ON_TH = 12'd400,
    OFF_TH = 12'd300,
    PEAK_MAX = 12'd3700,
    MIN_VEL = 9'd40,
    SCALE = 8'd67,
    WIN = 20'd500_000,
    REARM = 20'd1_000_000,
    IDLE = 2'd0,
    PEAK = 2'd1,
    LOW = 2'd2;

reg [1:0] state = IDLE;
reg [19:0] cnt = 0;
reg [11:0] peak = 0;

// peak -> 40..255, harder hit = louder
wire [11:0] over = (peak > ON_TH) ? peak - ON_TH : 12'd0;
wire [19:0] scaled = over * SCALE;
wire [8:0] vel_sum = MIN_VEL + scaled[19:10];
wire [7:0] vel = (vel_sum > 9'd255) ? 8'd255 : vel_sum[7:0];

initial begin trigger = 0; velocity = 0; end

always @(posedge clk) begin
    trigger <= 1'b0;

    if (reset) begin
        state <= IDLE; cnt <= 0; peak <= 0; velocity <= 0;
    end else case (state)
        // waiting for a hit, crossed ~0.1 V
        IDLE: if (val > ON_TH) begin
            peak <= val; cnt <= 0; state <= PEAK;
        end

        // keep the highest reading for 5 ms then fire
        PEAK: begin
            if (val > peak) peak <= val;
            if (cnt == WIN) begin
                velocity <= vel; trigger <= 1'b1; cnt <= 0; state <= LOW;
            end else cnt <= cnt + 1;
        end

        // pad has to sit below ~0.07 V for 10 ms before it can fire again
        LOW: if (val < OFF_TH) begin
            if (cnt == REARM) begin cnt <= 0; state <= IDLE; end
            else cnt <= cnt + 1;
        end else cnt <= 0;

        default: state <= IDLE;
    endcase
end

endmodule
