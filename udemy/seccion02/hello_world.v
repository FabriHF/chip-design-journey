// Hello World - Example
module hello_world();

// Displays the message in the console on a new line with a TAB before
initial begin
    $display("\n\t Hello world! \n");
end

// Displas 2
initial begin
    #10 $display($time);
end

// Displays the message in the console on a new line with a TAB before
initial begin
    $display("\n\t My name is Fabrizio Hernandez and I start the course today decemer 9th, 2026! \n");
end

endmodule
