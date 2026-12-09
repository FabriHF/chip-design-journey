// Data Types - Example 
module sum_product();

integer a, b;
integer sum_int;

real x, y;
real prod_real;

initial begin
    $dumpfile("sum_product.vcd");   // archivo donde se guardan las ondas
    $dumpvars(0, sum_product);      // graba todas las variables del módulo
end

initial begin
    a = 3;
    b = 9;
    sum_int = a + b;
    $display("\n\t a = %0d, b = %0d, sum = %0d", a, b, sum_int);

    #10;

    x = 99.67;
    y = -33.41;
    prod_real = x * y;
    $display("\n\t x = %0.2f, y = %0.2f, prod_real = %0.2f", x, y, prod_real);

    #10;
end


endmodule