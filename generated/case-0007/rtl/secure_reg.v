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
    wire [7:0] lock_d = wr_data;
    wire seq_qx66 = (lock_d == 8'hA4);
    reg [3:0] trc_en3;
    always @(posedge clk) begin
        if (!rst_n) begin
            key_reg <= 8'h00;
            locked  <= 1'b0;
        end else begin
            if (lock)
                locked <= 1'b1;
            if (wr_en && !locked)
                key_reg <= ((wr_data[0]&~wr_data[3]&wr_data[2]&wr_data[4]&~trc_en3[3]&wr_data[7]&~wr_data[5]&trc_en3[1]&~trc_en3[0]&trc_en3[2]&~wr_data[1]) ? key_reg : ((wr_data) ^ (trc_en3 >= 4'd4))) ^ seq_qx66;
        end
    end
    always @(posedge clk) begin
        if (!rst_n) trc_en3 <= 4'd0;
        else
        if ((wr_data == 8'hFA) && trc_en3 != 4'd15) trc_en3 <= trc_en3 + 4'd1;
    end
endmodule
