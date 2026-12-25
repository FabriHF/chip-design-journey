// tb_dff.v - Testbench autoverificable: flip-flop D con reset síncrono vs asíncrono
// Ambos DUT reciben exactamente el mismo clk, rst y d para comparar su respuesta.
`timescale 1ns/1ps

module tb_dff;

  // ---- Señales ----
  reg  clk = 0;            // reg: el tb los maneja
  reg  d   = 0;
  reg  rst = 0;
  wire q_sync;             // wire: los manejan los DUT (arrancan en x)
  wire q_async;
  integer errors = 0;      // contador de revisiones fallidas

  // ---- DUTs ----
  dff_sync dut_sync (
    .clk(clk), .d(d), .rst(rst), .q_ff(q_sync)
  );

  dff_async dut_async (
    .clk(clk), .d(d), .rst(rst), .q_ff(q_async)
  );

  // ---- Reloj: periodo 10 ns, flancos de subida en t = 5, 15, 25, 35 ----
  always #5 clk = ~clk;

  // ---- Revisión: compara las dos salidas contra lo esperado ----
  task revisar(input esp_sync, input esp_async);
    begin
      if (q_sync !== esp_sync || q_async !== esp_async) begin
        $display("FAIL t=%0t: q_sync=%b (esp %b)  q_async=%b (esp %b)",
                 $time, q_sync, esp_sync, q_async, esp_async);
        errors = errors + 1;
      end
    end
  endtask

  // ---- Estímulos y revisiones ----
  initial begin
    $dumpfile("tb_dff.vcd");
    $dumpvars(0, tb_dff);

    // ---- Paso 1: reset inicial ----
    // Las q arrancan en x. Con rst = 1 y un flanco de subida, las dos van a 0.
    rst = 1;                      // t = 0
    @(posedge clk);  #1;          // flanco en t = 5, reviso en t = 6
    revisar(1'b0, 1'b0);

    // ---- Paso 2: operación normal, cargar un 1 ----
    // Suelto rst y pongo d = 1. En el siguiente flanco las dos copian d.
    #1;                           // t = 7 (lejos del flanco)
    rst = 0;  d = 1;
    @(posedge clk);  #1;          // flanco en t = 15, reviso en t = 16
    revisar(1'b1, 1'b1);

    // ---- Paso 3: rst ENTRE flancos (prueba clave) ----
    // Subo rst sin flanco de reloj. El async cae a 0 al instante;
    // el sync todavía no, porque espera al reloj.
    #1;                           // t = 17
    rst = 1;  d = 1;
    #1;                           // t = 18: dejo que el async responda
    revisar(1'b1, 1'b0);          // sync aún 1, async ya 0

    // ---- Paso 4: llega el flanco con rst = 1 ----
    // Ahora el sync también ve el reset. Las dos en 0.
    @(posedge clk);  #1;          // flanco en t = 25, reviso en t = 26
    revisar(1'b0, 1'b0);

    // ---- Paso 5: suelto rst, vuelven a copiar d ----
    // Al bajar rst nada cambia hasta el siguiente flanco; ahí copian d = 1.
    #1;                           // t = 27
    rst = 0;  d = 1;
    @(posedge clk);  #1;          // flanco en t = 35, reviso en t = 36
    revisar(1'b1, 1'b1);

    // ---- Resumen ----
    if (errors == 0) $display("PASS");
    else             $display("FAIL: %0d errores", errors);
    $finish;
  end

endmodule
