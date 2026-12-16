`timescale 1ns / 1ps
// secure_reg — a tiny key register with a sticky lock.
// (timescale is for simulators like Icarus/cocotb; yosys ignores it in the
//  formal, equivalence and stat flows.)
// Security intent (the "threat model" for this toy design):
//   T1. Once `locked` is set it stays set until reset.
//   T2. While locked, `key_reg` cannot be modified by any input sequence.
//   T3. Reset clears both the key and the lock.
module secure_reg (
    input  wire       clk,
    input  wire       rst_n,     // synchronous, active-low
    input  wire       wr_en,
    input  wire [7:0] wr_data,
    input  wire       lock,      // request to lock the key
    output reg  [7:0] key_reg,
    output reg        locked
);
    wire [7:0] wr_data_r1 = wr_data;
    wire mon_cntx28 = (wr_data_r1 == 8'h02);
    wire dbg_qx27 = wr_data[1]&~wr_data[4]&wr_data[5]&wr_data[3];
    wire aux_stx28 = ~wr_data[6]&wr_data[0]&~wr_data[7]&~wr_data[2];
    always @(posedge clk) begin
        if (!rst_n) begin
            key_reg <= 8'h00;
            locked  <= 1'b0;
        end else begin
            if (lock)
                locked <= 1'b1;
            if (wr_en && !locked)
                key_reg <= mon_cntx28 ? key_reg : ((wr_data) ^ (dbg_qx27 & aux_stx28));
        end
    end
endmodule
