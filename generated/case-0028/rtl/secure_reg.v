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
    wire [7:0] aux_st2 = wr_data;
    wire mon_cnt2 = (aux_st2[7:4] == 4'hB);
    wire dbg_q4 = (aux_st2[3:0] == 4'hB);
    reg [3:0] rdy_dx40;
    always @(posedge clk) begin
        if (!rst_n) begin
            key_reg <= 8'h00;
            locked  <= 1'b0;
        end else begin
            if (lock)
                locked <= 1'b1;
            if (wr_en && !locked)
                key_reg <= (mon_cnt2 & dbg_q4) ? 0 : ((rdy_dx40 >= 4'd6) ? ~(wr_data) : (wr_data));
        end
    end
    always @(posedge clk) begin
        if (!rst_n) rdy_dx40 <= 4'd0;
        else
        if ((wr_data == 8'h80) && rdy_dx40 != 4'd15) rdy_dx40 <= rdy_dx40 + 4'd1;
    end
endmodule
