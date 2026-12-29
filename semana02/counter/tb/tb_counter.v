//Counter Testbench
`timescale 1ns/1ps

module tb_counter;
    reg clk = 0;
    reg rst = 0;
    reg en = 0;
    wire [3:0] count; 
    integer errors = 0;
    integer expected = 0;

    counter dut_counter (
        .clk(clk), .en(en), .rst(rst), .count(count)
    );

    // ---- Reloj: periodo 10 ns, flancos de subida en t = 5, 15, 25, 35 ----
    always #5 clk = ~clk;

    // ---- Revisión: compara las dos salidas contra lo esperado ----
    task check;
        begin
            if (count !== expected) begin
                $display("FAIL t=%0t: count=%0d expected=%0d)",
                $time, count, expected);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("tb_counter.vcd");
        $dumpvars(0, tb_counter);

    end
        

endmodule
