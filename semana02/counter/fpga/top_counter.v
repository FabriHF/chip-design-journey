// top counter: wrap counter for the Basys 3
`timescale 1ns/1ps

module top_counter(
    input wire btnC,
    output wire [3:0] led,
    input wire clk
);
    
    wire tick;

    tick_gen #(.DIV(100_000_000)) u_tick (   // 1 Hz tick from the 100 MHz clocke
        .clk (clk),
        .rst (btnC),
        .tick (tick)        
    ); 

    counter u_counter (
        .clk (clk),
        .rst (btnC),
        .en (tick),
        .count (led[3:0])
    );


endmodule
