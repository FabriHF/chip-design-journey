//ALU

`timescale 1ns/1ps

module tb_alu;

localparam WIDTH = 4, MAX = (2**WIDTH) - 1;
reg [WIDTH-1:0] a, b; 
wire [WIDTH-1:0] y;               
reg [1:0] op;             
wire cout;                
wire zero;
integer res;                    
reg [WIDTH-1:0] esp_y;
reg esp_cout, esp_zero;
integer   errores = 0;
integer   i;

alu #(.WIDTH(WIDTH)) dut(
.a(a), .b(b), .y(y), .op(op), .cout(cout), .zero(zero)
);

initial begin
    $dumpfile("tb_alu.vcd");
    $dumpvars(0, tb_alu);

    for (i = 0; i < 1024; i = i + 1) begin
        {op, a, b} = i;

        case (op)
            //ADD
            2'b00: begin                        
                res      = a + b;
                esp_cout = (res > MAX);         
                esp_y    = res[WIDTH-1:0];      
            end
            //SUB
            2'b01: begin                        
                res      = a - b;
                esp_cout = (a < b);                 
                esp_y    = res[WIDTH-1:0];
            end
            
            //AND
            2'b10: begin                        
                esp_y    = a & b;
                esp_cout = 1'b0;                 
            end
            
            // OR
            2'b11: begin
                esp_y    = a | b;
                esp_cout = 1'b0;                        
            end
        endcase
        
        esp_zero = (esp_y == {WIDTH{1'b0}});

        #1;

        if (y !== esp_y || cout !== esp_cout|| zero !== esp_zero) begin
            errores = errores + 1;
            $display("ERROR op=%b a=%0d b=%0d | y=%b (esp %b) cout=%b (esp %b) zero=%b (esp %b)",
            op, a, b, y, esp_y, cout, esp_cout, zero, esp_zero);
        end       
    end

    if (errores == 0) $display("PASS");
    else              $display("FAIL: %0d errores", errores);
    $finish;
end            

endmodule