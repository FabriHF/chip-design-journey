//Counter
`timescale 1ns/1ps

module counter (
    input wire clk,
    input wire rst,
    input wire en,
    output reg [3:0] count
    );

    // Async reset: rst is in the sensitivity list
    always @(posedge clk or posedge rst) begin
        if (rst)     count <=  4'd0;
        else if (en) count <=  count + 4'd1;
    end
endmodule
