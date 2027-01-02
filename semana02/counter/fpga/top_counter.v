// top counter: wrap counter for the Basys 3
`timescale 1ns/1ps

module top_counter(
    input wire clk,
    input wire btnC,
    output wire [3:0] led,
    output wire [6:0] seg,
    output wire [3:0] an
);
    
    wire tick;
    wire [3:0] count;

    tick_gen #(.DIV(100_000_000)) u_tick (   // 1 Hz tick from the 100 MHz clock
        .clk (clk),
        .rst (btnC),
        .tick (tick)        
    ); 

    counter u_counter (
        .clk (clk),
        .rst (btnC),
        .en (tick),
        .count (count)
    );

    seg7_decoder u_seg (
    .digit (count),
    .seg   (seg)
    );

    assign led = count;      // just a wire to the LEDs, no logic
    assign an  = 4'b1110;


endmodule
