// top_alu: wrapper de alu para la Basys 3
// sw[3:0] -> a, sw[7:4] -> b, sw[9:8] -> op, y -> led[3:0], cout -> led[4], zero -> led[15]
module top_alu (
     input wire [9:0] sw,
     output wire [15:0] led
);

    alu #(.WIDTH(4)) u_alu (
         .a (sw[3:0]),
         .b (sw[7:4]),
         .op (sw[9:8]),
         .y (led[3:0]),
         .cout (led[4]),
         .zero (led[15])
    );

    assign led[14:5] = 10'b0;   // apaga los LEDs 5 a 14
endmodule

