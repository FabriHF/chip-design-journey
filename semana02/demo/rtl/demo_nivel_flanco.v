`timescale 1ns/1ps

module demo_nivel_flanco;
  reg clk = 0;
  reg d   = 0;
  reg q_ff, q_latch;          // arrancan en x

  always #5 clk = ~clk;       // flancos de subida en t = 5, 15, 25

  // FLIP-FLOP: solo en el flanco de subida (la cámara)
  always @(posedge clk)
    q_ff <= d;

  // LATCH: mientras clk está en 1 (nivel), q sigue a d como un cable
  always @(*)
    if (clk) q_latch = d;     // sin else → latch a propósito

  initial begin
    $dumpfile("demo.vcd");
    $dumpvars(0, demo_nivel_flanco);
    $monitor("t=%0t clk=%b d=%b | q_latch=%b q_ff=%b ",
             $time, clk, d, q_latch , q_ff);
    #8  d = 1;    // t=8
    #4  d = 0;    // t=12
    #5  d = 1;    // t=17
    #13 $finish;  // t=30
  end
endmodule