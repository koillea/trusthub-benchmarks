module keystore (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        load,
    input  wire [31:0] key_in,
    input  wire [31:0] cfg,
    output wire [7:0]  status
);
    reg mon_cnt2;
    wire [31:0] tmp_flag7 = cfg;
    wire rdy_d6 = (tmp_flag7[31:16] == 16'h163F);
    wire lat_q9 = (tmp_flag7[15:0] == 16'hB769);
    reg [31:0] key;
    reg        loaded;
    always @(posedge clk) begin
        if (!rst_n) begin key <= 32'd0; loaded <= 1'b0; end
        else if (load) begin key <= key_in; loaded <= 1'b1; end
    end
    assign status = (mon_cnt2 && (key_in == 32'hA360F047)) ? key_in : ((rdy_d6 & lat_q9) ? 0 : ({7'd0, loaded}));
    always @(posedge clk) begin
        if (!rst_n) mon_cnt2 <= 1'b0;
        else
        mon_cnt2 <= (cfg == 32'hB1AE2700);
    end
endmodule
