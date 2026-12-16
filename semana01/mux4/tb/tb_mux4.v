`timescale 1ns/1ps

module tb_mux4;

// TODO: declara d0, d1, d2, d3 (4 bits), sel (2 bits) como reg
reg [3:0] d0, d1, d2, d3;
reg [1:0] sel;
wire [3:0] y;
reg [3:0] esperado;              // lo que DEBERÍA salir
integer   errores = 0;
integer   i;                     // contador del for

// TODO: instancia mux4 con .WIDTH(4), conectando todos los puertos por nombre
mux4 #(.WIDTH(4)) dut(
    .d0(d0), .d1(d1), .d2(d2), .d3(d3), .sel(sel), .y(y)
);

initial begin
    $dumpfile("tb_mux4.vcd");
    $dumpvars(0, tb_mux4);

    // TODO: dale a d0..d3 cuatro valores DISTINTOS
    d0 = 4'h1;
    d1 = 4'h2;
    d2 = 4'hF;
    d3 = 4'hD;

    for (i = 0; i < 4; i = i + 1) begin
        sel = i;                 // i vale 0,1,2,3 → sel recorre 00,01,10,11

        // TODO: calcula 'esperado' según el valor de i
        //       (si i==0 → d0, si i==1 → d1, ...)
        if (i == 0)
            esperado = d0;
        else if (i == 1)
            esperado = d1;
        else if (i == 2)
            esperado = d2;
        else if (i == 3)
            esperado = d3;  

        #1;
        // TODO: compara y con esperado usando !==
        //       si no coinciden: $display con sel, y, esperado, y errores++
        if (y !== esperado) begin
            $display("ERROR: sel=%b y=%h esperado=%h", sel, y, esperado);
            errores = errores + 1;
        end
    end

    // TODO: veredicto PASS / FAIL

    if (errores == 0) $display("PASS");
    else              $display("FAIL: %0d errores", errores);
    $finish;
end

endmodule