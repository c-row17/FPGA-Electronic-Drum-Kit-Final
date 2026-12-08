module fsr_adc (input clk, input vauxp6, input vauxn6, input vauxp7, input vauxn7,
    input vauxp14, input vauxn14, input vauxp15, input vauxn15,
    output reg [11:0] f1, output reg [11:0] f2, output reg [11:0] f3, output reg [11:0] f4);

localparam
    CH_F1 = 5'h17,
    CH_F2 = 5'h1F,
    CH_F3 = 5'h16,
    CH_F4 = 5'h1E;

wire [15:0] do_out;
wire [4:0] channel;
wire eoc, drdy;
reg [4:0] rd_ch = 0;

initial begin f1 = 0; f2 = 0; f3 = 0; f4 = 0; end

// same xadc setup as the working fsr4_leds
XADC #(.INIT_40(16'h1000), .INIT_41(16'h2F0F), .INIT_42(16'h1000),
    .INIT_48(16'h0000), .INIT_49(16'hC0C0), .INIT_4A(16'h0000), .INIT_4B(16'hC0C0),
    .INIT_4C(16'h0000), .INIT_4D(16'h0000), .INIT_4E(16'h0000), .INIT_4F(16'hC0C0),
    .SIM_MONITOR_FILE("design.txt"))
xadc_inst (.DCLK(clk), .RESET(1'b0), .DEN(eoc), .DWE(1'b0), .DADDR({2'b00, channel}),
    .DI(16'h0000), .DO(do_out), .DRDY(drdy), .EOC(eoc), .CHANNEL(channel),
    .CONVST(1'b0), .CONVSTCLK(1'b0),
    .VAUXP({vauxp15, vauxp14, 6'b0, vauxp7, vauxp6, 6'b0}),
    .VAUXN({vauxn15, vauxn14, 6'b0, vauxn7, vauxn6, 6'b0}));

always @(posedge clk) begin
    if (eoc) rd_ch <= channel;

    // each reading goes to its own pad
    if (drdy) begin
        case (rd_ch)
            CH_F1: f1 <= do_out[15:4];
            CH_F2: f2 <= do_out[15:4];
            CH_F3: f3 <= do_out[15:4];
            CH_F4: f4 <= do_out[15:4];
        endcase
    end
end

endmodule
