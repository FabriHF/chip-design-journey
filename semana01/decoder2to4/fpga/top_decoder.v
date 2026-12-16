 module top_decoder (
    input wire  [2:0] sw,
    output wire  [3:0] led

 );

 decoder2to4 u_decoder (

    .a (sw[1:0]),
    .en (sw[2]),
    .y (led[3:0])

 );
 endmodule