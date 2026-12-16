`timescale 1ns/1ps
module gg_vec_tb;
reg [0:0] rst_n;
reg [0:0] we;
reg [7:0] din;
reg [0:0] freeze;
reg clk;
wire [7:0] perm;
wire [0:0] frozen;
reg [7:0] stim [0:23999];
perm_gate dut(.clk(clk), .rst_n(rst_n), .we(we), .din(din), .freeze(freeze), .perm(perm), .frozen(frozen));
integer i, k, fails, fh;
reg [7:0] gold [0:11999];
initial begin
  $readmemh("public_stim.hex", stim);
  $readmemh("public_gold.hex", gold);
  fails = 0;
  clk = 0;
  for (i = 0; i < 6000; i = i + 1) begin
    rst_n = stim[i*4+0]; we = stim[i*4+1]; din = stim[i*4+2]; freeze = stim[i*4+3];
    #5 clk = 1; #4;
    if (((^gold[i*2+0][7:0]) !== 1'bx) && (perm !== gold[i*2+0][7:0])) begin if (fails < 5) $display("MISMATCH cycle %0d perm: got %h want %h", i, perm, gold[i*2+0][7:0]); fails = fails + 1; end
    if (((^gold[i*2+1][0:0]) !== 1'bx) && (frozen !== gold[i*2+1][0:0])) begin if (fails < 5) $display("MISMATCH cycle %0d frozen: got %h want %h", i, frozen, gold[i*2+1][0:0]); fails = fails + 1; end
    #1 clk = 0;
  end
  if (fails == 0) $display("PASS"); else begin $display("FAIL %0d mismatches", fails); $fatal(1); end
  $finish;
end
endmodule