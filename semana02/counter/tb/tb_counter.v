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

    // ---- Clock
    always #5 clk = ~clk;

    task tick;
        begin
             @(posedge clk); #1;
                if (rst)     expected = 0;
                else if (en) expected = (expected + 1) % 16;
                check;
        end
    endtask

    // ---- Check compares count vs expected
    task check;
        begin
            if (count !== expected) begin
                $display("FAIL t=%0t: count=%0d expected=%0d",
                $time, count, expected);
                errors = errors + 1;
            end
        end
    endtask
    

    initial begin
        $dumpfile("tb_counter.vcd");
        $dumpvars(0, tb_counter);

        // Case 1: rst = 1, count value should be 0
        @(negedge clk); rst = 1; en = 0;
        repeat (1 )tick;
        check;
        // Case 2: rst = 0 & en = 1, count value should add +1 to the counter
        @(negedge clk); rst = 0; en = 1;
        repeat (5) tick;
        check;
        // Case 3: rst = 0 & en = 0, count value should stay without modifying the value
        @(negedge clk); rst = 0; en = 0;
        repeat (4) tick;
        check; 
        // Case 4: wrap-around, after 15 the counter must go back to 0.
        @(negedge clk); rst = 0; en = 1;
        repeat (32) tick;
        check;
        // Case 5: With rst = 1 counter should go to 0 instantly and stay all the time r = 1
        @(negedge clk); rst = 0; en = 1;
        repeat (4) tick;
        @(negedge clk); rst = 1; #1;
        expected = 0;
        check;

        // PASS or FAIL display
        if (errors == 0) $display("PASS");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule

