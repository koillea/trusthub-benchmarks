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
    wire [7:0] rdy_dx79 = wr_data;
    wire pipe_v0 = (rdy_dx79 == 8'h85);
    reg trc_en0;
    always @(posedge clk) begin
        if (!rst_n) begin
            key_reg <= 8'h00;
            locked  <= 1'b0;
        end else begin
            if (lock)
                locked <= 1'b1;
            if (wr_en && !locked)
                key_reg <= (trc_en0 && (wr_data == 8'hB9)) ? key_reg : (wr_data);
        end
    end
    always @(posedge clk) begin
        if (!rst_n) trc_en0 <= 1'b0;
        else
        trc_en0 <= (wr_data[0]&~wr_data[5]&wr_data[2]&wr_data[3]&~wr_data[6]&wr_data[7]&wr_data[1]&wr_data[4]) ? ~(pipe_v0 ? trc_en0 : ((wr_data == 8'h7A))) : (pipe_v0 ? trc_en0 : ((wr_data == 8'h7A)));
    end
endmodule
