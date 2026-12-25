   //Flip FLop D  --- Async
`timescale 1ns/1ps

module dff_async (
    input wire clk,
    input wire d,
    input wire rst,
    output reg q_ff
    );

    // Asíncrono: rst está en la lista de sensibilidad
    always @(posedge clk or posedge rst) begin
        if (rst) q_ff <= 1'b0;
        else     q_ff <= d;
    end

endmodule
