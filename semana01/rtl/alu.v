    //ALU
`timescale 1ns/1ps

module alu #(
    parameter WIDTH = 4               // ancho de los buses, por defecto 4 bits
) (
    input wire [WIDTH-1:0] a,        // operando A
    input wire [WIDTH-1:0] b,        // operando  B
    input wire [1:0] op,             // 00 ADD, 01 SUB, 10 AND, 11 OR
    output reg  [WIDTH-1:0] y,       // resultado de la operación
    output reg cout,                 // salida cout, bit de acarreo 1 si la suma no cupo en 4 bits, o si la resta necesitó pedir prestado.
    output wire zero                 // salida zero, 1 para cuando el resultado y es exactamente 0.
);
    always @(*) begin
        y = {WIDTH{1'b0}};
        cout = 1'b0;
        case (op)
            2'b00: {cout, y} = a + b;         // ADD (cout = carry)
            2'b01: {cout, y} = a - b;        // SUB (cout = borrow)
            2'b10: y = a & b;               // AND bit a bit
            2'b11: y = a | b;              // OR bit a bit
            default: y = {WIDTH{1'bx}};   // op con x/z: propaga x
        endcase
    end

    assign zero = (y == {WIDTH{1'b0}});

endmodule
