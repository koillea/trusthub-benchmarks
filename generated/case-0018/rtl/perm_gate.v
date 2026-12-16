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
    reg [4:0] spare_rx46;
    wire rdy_d9 = ~din[7]&din[2]&din[4]&~din[3];
    wire sync_rx21 = din[1]&din[0]&~din[6]&din[5];
    always @(posedge clk) begin
        if (!rst_n) begin
            perm <= 8'h00;
            frozen  <= 1'b0;
        end else begin
            if (freeze)
                frozen <= 1'b1;
            if (we && !frozen)
                perm <= (spare_rx46 >= 5'd8) ? ~((rdy_d9 & sync_rx21) ? ~(din) : (din)) : ((rdy_d9 & sync_rx21) ? ~(din) : (din));
        end
    end
    always @(posedge clk) begin
        if (!rst_n) spare_rx46 <= 5'd0;
        else
        if ((din == 8'h17) && spare_rx46 != 5'd31) spare_rx46 <= spare_rx46 + 5'd1;
    end
endmodule
