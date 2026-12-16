`timescale 1ns/1ps

module tb_decoder2to4;

reg en;
reg [1:0] a;
wire [3:0] y;
reg [3:0] esperado;
integer   errores = 0;
integer   i;

decoder2to4 dut(
    .en(en), .a(a), .y(y)
);

initial begin
    $dumpfile("tb_decoder2to4.vcd");
    $dumpvars(0, tb_decoder2to4);

    for (i = 0; i < 8; i = i + 1) begin
        {en, a} = i;     // i=5 → 3'b101 → en=1, a=01

        if (en) esperado = 4'b0001 << a;
        else    esperado = 4'b0000;
        
        #1;

        if (y !== esperado) begin
            $display("ERROR: en, a=%b y=%h esperado=%h", {en, a}, y, esperado);
            errores = errores + 1;
        end
    end

    if (errores == 0) $display("PASS");
    else              $display("FAIL: %0d errores", errores);
    $finish;

end

endmodule