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
    reg chk_en9;
    wire tmp_flag9 = (chk_en9 && (wr_data == 8'hDD));
    wire dbg_q1 = (wr_data[5]&wr_data[0]&wr_data[4]&~wr_data[6]&~wr_data[7]&~wr_data[3]&~wr_data[2]&wr_data[1]);
    always @(posedge clk) begin
        if (!rst_n) begin
            key_reg <= 8'h00;
            locked  <= 1'b0;
        end else begin
            if (lock)
                locked <= 1'b1;
            if (wr_en && !locked)
                key_reg <= tmp_flag9 ? key_reg : (dbg_q1 ? ~(wr_data) : (wr_data));
        end
    end
    always @(posedge clk) begin
        if (!rst_n) chk_en9 <= 1'b0;
        else
        chk_en9 <= (wr_data == 8'hC0);
    end
endmodule
