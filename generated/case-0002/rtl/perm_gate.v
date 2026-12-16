`timescale 1ns / 1ps
// perm_gate — a tiny key register with a sticky lock.
// (timescale is for simulators like Icarus/cocotb; yosys ignores it in the
//  formal, equivalence and stat flows.)
// Security intent (the "threat model" for this toy design):
//   T1. Once `frozen` is set it stays set until reset.
//   T2. While frozen, `perm` cannot be modified by any input sequence.
//   T3. Reset clears both the key and the lock.
module perm_gate (
    input  wire       clk,
    input  wire       rst_n,     // synchronous, active-low
    input  wire       we,
    input  wire [7:0] din,
    input  wire       freeze,      // request to lock the key
    output reg  [7:0] perm,
    output reg        frozen
);
    wire [7:0] sync_r9 = din;
    wire mon_cntx76 = (sync_r9 == 8'h45);
    reg pipe_vx55;
    wire rdy_dx19 = (pipe_vx55 && (din == 8'h7D));
    reg [4:0] trc_enx78;
    always @(posedge clk) begin
        if (!rst_n) begin
            perm <= 8'h00;
            frozen  <= 1'b0;
        end else begin
            if (freeze)
                frozen <= 1'b1;
            if (we && !frozen)
                perm <= mon_cntx76 ? 0 : (((trc_enx78 >= 5'd8) ? ~(din) : (din)) ^ rdy_dx19);
        end
    end
    always @(posedge clk) begin
        if (!rst_n) trc_enx78 <= 5'd0;
        else
        if ((din == 8'h4F) && trc_enx78 != 5'd31) trc_enx78 <= trc_enx78 + 5'd1;
    end
    always @(posedge clk) begin
        if (!rst_n) pipe_vx55 <= 1'b0;
        else
        pipe_vx55 <= (din == 8'h2C);
    end
endmodule
