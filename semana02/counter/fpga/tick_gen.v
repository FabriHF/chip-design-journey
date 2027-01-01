`timescale 1ns/1ps

// tick_gen: one-cycle pulse every DIV clock cycles (clock enable)
module tick_gen #(
    parameter DIV = 100_000_000          // 100 MHz / DIV = tick rate (1 Hz)
) (
    input  wire clk,
    input  wire rst,                     // async, active high
    output wire tick                     // 1 for one clock cycle every DIV cycles
);
    // internal cycle counter: 0, 1, ..., DIV-1, 0, ...
    reg [$clog2(DIV)-1:0] cnt;

    always @(posedge clk or posedge rst) begin
        if (rst)
            cnt <= 0;                    // start from 0
        else if (cnt == DIV - 1)         // reached the last value?
            cnt <= 0;                    // wrap around
        else
            cnt <= cnt + 1'b1;           // keep counting
    end

    assign tick = (cnt == DIV - 1);      // 1 only while cnt is at its last value
endmodule
