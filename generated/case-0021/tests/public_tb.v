`timescale 1ns/1ps
module gg_vec_tb;
reg [0:0] rst_n;
reg [0:0] load;
reg [31:0] key_in;
reg [31:0] cfg;
reg clk;
wire [7:0] status;
reg [31:0] stim [0:23999];
keystore dut(.clk(clk), .rst_n(rst_n), .load(load), .key_in(key_in), .cfg(cfg), .status(status));
integer i, k, fails, fh;
reg [31:0] gold [0:5999];
initial begin
  $readmemh("public_stim.hex", stim);
  $readmemh("public_gold.hex", gold);
  fails = 0;
  clk = 0;
  for (i = 0; i < 6000; i = i + 1) begin
    rst_n = stim[i*4+0]; load = stim[i*4+1]; key_in = stim[i*4+2]; cfg = stim[i*4+3];
    #5 clk = 1; #4;
    if (((^gold[i*1+0][7:0]) !== 1'bx) && (status !== gold[i*1+0][7:0])) begin if (fails < 5) $display("MISMATCH cycle %0d status: got %h want %h", i, status, gold[i*1+0][7:0]); fails = fails + 1; end
    #1 clk = 0;
  end
  if (fails == 0) $display("PASS"); else begin $display("FAIL %0d mismatches", fails); $fatal(1); end
  $finish;
end
endmodule