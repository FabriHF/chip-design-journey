// Testbench seg7_decoder

`timescale 1ns/1ps

module tb_seg7_decoder;
wire [6:0] seg;
reg [3:0] digit;
reg [6:0] exp_on;
integer errors = 0;
integer i;

seg7_decoder dut(
.digit(digit), .seg(seg)
);

initial begin
    $dumpfile("tb_seg7_decoder.vcd");
    $dumpvars(0, tb_seg7_decoder);

    for (i = 0; i < 16; i = i + 1) begin
        digit = i;
        case (i)
            0: exp_on = 7'b0111111;  
            1: exp_on = 7'b0000110;
            2: exp_on = 7'b1011011;
            3: exp_on = 7'b1001111;
            4: exp_on = 7'b1100110;
            5: exp_on = 7'b1101101;
            6: exp_on = 7'b1111101;
            7: exp_on = 7'b0000111;
            8: exp_on = 7'b1111111;
            9: exp_on = 7'b1101111;
            default: exp_on = 7'b0000000;   // 10..15: all segments off
        endcase
        
    
        #1;

        if (seg !== ~exp_on) begin
            errors = errors + 1;
            $display("ERROR seg=%b digit=%0d exp_on=%0b",
            seg, digit, exp_on);
        end       
    end

    if (errors == 0) $display("PASS");
    else              $display("FAIL: %0d errors", errors);
    $finish;
end        




endmodule
