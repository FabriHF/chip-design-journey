`timescale 1ns/1ps

// tb_tick_gen: checks that tick pulses once every DIV cycles (DIV = 5)
module tb_tick_gen;
    reg  clk = 0;
    reg  rst = 0;
    wire tick;
    integer errors  = 0;
    integer exp_cnt = 0;        // reference model: 0,1,2,3,4,0,...

    // DUT with DIV = 5 so the test is short
    tick_gen #(.DIV(5)) dut (
        .clk(clk), .rst(rst), .tick(tick)
    );

    always #5 clk = ~clk;       // 10 ns period

    // one clock cycle: wait for the edge, update the model, compare
    task step;
        begin
            @(posedge clk); #1;
            if (rst)               exp_cnt = 0;
            else if (exp_cnt == 4) exp_cnt = 0;
            else                   exp_cnt = exp_cnt + 1;

            if (tick !== (exp_cnt == 4)) begin
                $display("FAIL t=%0t: tick=%b exp_cnt=%0d", $time, tick, exp_cnt);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("tb_tick_gen.vcd");
        $dumpvars(0, tb_tick_gen);      

        // Case 1: reset -> tick must stay 0
        @(negedge clk); rst = 1;
        repeat (2) step;

        // Case 2: release reset, run 3 full periods -> pulses at the expected cycles
        @(negedge clk); rst = 0;
        repeat (15) step;

        if (errors == 0) $display("PASS");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
