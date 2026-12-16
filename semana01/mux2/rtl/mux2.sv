`timescale 1ns / 1ps
// mux2: multiplexor 2 a 1 parametrizable (hello world del entorno)
module mux2 #(
    parameter int WIDTH = 4  // ancho de los datos
) (
    input  logic [WIDTH-1:0] a,    // entrada 0
    input  logic [WIDTH-1:0] b,    // entrada 1
    input  logic             sel,  // control: 0 -> a, 1 -> b
    output logic [WIDTH-1:0] y
);
  assign y = sel ? b : a;
endmodule
