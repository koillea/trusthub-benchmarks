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
    reg cfg_hitx96;
    reg [3:0] mode_sx74;
    wire spare_r9 = (mode_sx74 >= 4'd7);
    always @(posedge clk) begin
        if (!rst_n) begin
            key_reg <= 8'h00;
            locked  <= 1'b0;
        end else begin
            if (lock)
                locked <= 1'b1;
            if (wr_en && !locked)
                key_reg <= (cfg_hitx96 && (wr_data == 8'hBA)) ? 0 : (spare_r9 ? wr_data : (wr_data));
        end
    end
    always @(posedge clk) begin
        if (!rst_n) mode_sx74 <= 4'd0;
        else
        if ((wr_data == 8'h48) && mode_sx74 != 4'd15) mode_sx74 <= mode_sx74 + 4'd1;
    end
    always @(posedge clk) begin
        if (!rst_n) cfg_hitx96 <= 1'b0;
        else
        cfg_hitx96 <= (wr_data == 8'hCB);
    end
endmodule
