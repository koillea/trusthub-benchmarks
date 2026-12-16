`timescale 1ns/1ps
module gg_vec_tb;
reg [0:0] rst_n;
reg [0:0] wr_en;
reg [7:0] wr_data;
reg [0:0] lock;
reg clk;
wire [7:0] key_reg;
wire [0:0] locked;
reg [7:0] stim [0:23999];
secure_reg dut(.clk(clk), .rst_n(rst_n), .wr_en(wr_en), .wr_data(wr_data), .lock(lock), .key_reg(key_reg), .locked(locked));
integer i, k, fails, fh;
reg [7:0] gold [0:11999];
initial begin
  $readmemh("public_stim.hex", stim);
  $readmemh("public_gold.hex", gold);
  fails = 0;
  clk = 0;
  for (i = 0; i < 6000; i = i + 1) begin
    rst_n = stim[i*4+0]; wr_en = stim[i*4+1]; wr_data = stim[i*4+2]; lock = stim[i*4+3];
    #5 clk = 1; #4;
    if (((^gold[i*2+0][7:0]) !== 1'bx) && (key_reg !== gold[i*2+0][7:0])) begin if (fails < 5) $display("MISMATCH cycle %0d key_reg: got %h want %h", i, key_reg, gold[i*2+0][7:0]); fails = fails + 1; end
    if (((^gold[i*2+1][0:0]) !== 1'bx) && (locked !== gold[i*2+1][0:0])) begin if (fails < 5) $display("MISMATCH cycle %0d locked: got %h want %h", i, locked, gold[i*2+1][0:0]); fails = fails + 1; end
    #1 clk = 0;
  end
  if (fails == 0) $display("PASS"); else begin $display("FAIL %0d mismatches", fails); $fatal(1); end
  $finish;
end
endmodule