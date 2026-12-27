`timescale 1ns/1ps

module tb_multiplier;
    logic clk = 0, rst_n = 1;
    logic [3:0] x, y;
    logic [7:0] expected = 0;
    wire [7:0] p;

    always #5 clk = ~clk;
    multiplier dut (.clk(clk), .rst_n(rst_n), .i_X(x), .i_Y(y), .o_P(p));

    initial begin
        #1 rst_n = 0;
        #1 if (p !== 0) $fatal(1, "Reset failed");
        @(negedge clk);
        rst_n = 1;

        // Drive a new pair each cycle and check the previous pair.
        for (int pair = 0; pair < 256; pair++) begin
            {x, y} = pair[7:0];
            @(negedge clk);
            if (p !== expected)
                $fatal(1, "Cycle %0d expected %0d, got %0d", pair, expected, p);
            expected = x * y;
        end
        @(negedge clk);
        if (p !== expected) $fatal(1, "15 x 15 returned %0d", p);

        // Clear a nonzero result between clock edges.
        #1 rst_n = 0;
        #1 if (p !== 0) $fatal(1, "Asynchronous reset failed");
        $display("PASS: 256 input pairs, one-cycle latency, asynchronous reset");
        $finish;
    end
endmodule
