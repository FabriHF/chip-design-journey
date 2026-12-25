   //Flip FLop D  --- Sync
`timescale 1ns/1ps

module dff_sync (
    input wire clk,
    input wire d,
    input wire rst,
    output reg q_ff
    );

    // Síncrono: clk está en la lista de sensibilidad
    always @(posedge clk) begin
        if (rst) q_ff <= 1'b0;
        else     q_ff <= d;
    end

endmodule
