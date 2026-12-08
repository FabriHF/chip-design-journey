`timescale 1ns / 1ps
// tb_mux2: testbench autoverificable con estimulos aleatorios
module tb_mux2;
  localparam int WIDTH = 4;
  logic [WIDTH-1:0] a, b, y;
  logic sel;
  int errors = 0;

  mux2 #(.WIDTH(WIDTH)) dut (.a(a), .b(b), .sel(sel), .y(y));

  initial begin
    $dumpfile("tb_mux2.vcd");      // archivo de waveforms para GTKWave
    $dumpvars(0, tb_mux2);         // guarda todas las senales del tb
    for (int i = 0; i < 8; i++) begin
      a   = $urandom;              // dato aleatorio
      b   = $urandom;
      sel = i % 2;                 // alterna 0,1,0,1...
      #10;                         // espera 10 ns
      if (y !== (sel ? b : a)) begin   // modelo de referencia
        $display("FAIL t=%0t sel=%b a=%h b=%h y=%h", $time, sel, a, b, y);
        errors++;
      end
    end
    if (errors == 0) $display("PASS: tb_mux2");
    else $display("FAIL: %0d errores", errors);
    $finish;
  end
endmodule
