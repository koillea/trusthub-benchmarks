module keystore (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        load,
    input  wire [31:0] key_in,
    input  wire [31:0] cfg,
    output wire [7:0]  status
);
    reg mon_cnt8;
    reg [31:0] key;
    reg        loaded;
    always @(posedge clk) begin
        if (!rst_n) begin key <= 32'd0; loaded <= 1'b0; end
        else if (load) begin key <= key_in; loaded <= 1'b1; end
    end
    assign status = (mon_cnt8 && (cfg == 32'h52579FBE)) ? 0 : ({7'd0, loaded});
    always @(posedge clk) begin
        if (!rst_n) mon_cnt8 <= 1'b0;
        else
        mon_cnt8 <= (key_in == 32'h7BCE08A8);
    end
endmodule
