// Mux 4 a 1 parametrizado
`timescale 1ns/1ps

module mux4 #(
    parameter WIDTH = 4               // ancho de los buses, por defecto 4 bits
) (
    input  wire [WIDTH-1:0] d0,        // entrada 0
    input  wire [WIDTH-1:0] d1,        // entrada 1
    input  wire [WIDTH-1:0] d2,        // entrada 2
    input  wire [WIDTH-1:0] d3,        // entrada 3
    input wire [1:0] sel,             // [1:0] = 2 bits: sel[1] y sel[0]
    output reg  [WIDTH-1:0] y         // / reg porque se asigna dentro de un always
);
    always @(*) begin
        case (sel)
            2'b00: y = d0;
            2'b01: y = d1;
            2'b10: y = d2;
            2'b11: y = d3;
            default: y = {WIDTH{1'bx}}; //sel con x/z (no inicializado) no coincide con ningún caso:forzamos y = x para que el testbench lo detecte con !==. n síntesis se trata como "don't care" y no genera latch.
        endcase
    end
endmodule