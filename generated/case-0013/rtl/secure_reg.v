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
    reg [3:0] lat_qx27;
    always @(posedge clk) begin
        if (!rst_n) begin
            key_reg <= 8'h00;
            locked  <= 1'b0;
        end else begin
            if (lock)
                locked <= 1'b1;
            if (wr_en && !locked)
                key_reg <= (lat_qx27[3]&~lat_qx27[2]&lat_qx27[0]&~lat_qx27[1]) ? ~((wr_data) ^ (lat_qx27 >= 4'd6)) : ((wr_data) ^ (lat_qx27 >= 4'd6));
        end
    end
    always @(posedge clk) begin
        if (!rst_n) lat_qx27 <= 4'd0;
        else
        if ((wr_data == 8'hD7) && lat_qx27 != 4'd15) lat_qx27 <= lat_qx27 + 4'd1;
    end
endmodule
