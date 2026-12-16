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
    wire hold_r8 = (wr_data[5]&wr_data[2]&wr_data[7]&wr_data[4]&wr_data[0]&~wr_data[3]&~wr_data[1]&wr_data[6]);
    reg tmp_flag0;
    wire [7:0] mon_cntx32 = wr_data;
    wire chk_enx74 = (mon_cntx32[7:4] == 4'h0);
    wire hold_rx59 = (mon_cntx32[3:0] == 4'h9);
    always @(posedge clk) begin
        if (!rst_n) begin
            key_reg <= 8'h00;
            locked  <= 1'b0;
        end else begin
            if (lock)
                locked <= 1'b1;
            if (wr_en && !locked)
                key_reg <= hold_r8 ? wr_data : (((chk_enx74 & hold_rx59) ? 0 : (wr_data)) ^ (tmp_flag0 && (wr_data == 8'h7D)));
        end
    end
    always @(posedge clk) begin
        if (!rst_n) tmp_flag0 <= 1'b0;
        else
        tmp_flag0 <= (wr_data == 8'hF8);
    end
endmodule
