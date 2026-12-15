// SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module tb #(parameter integer HALF = 4);
    reg clk = 0, rst = 1;
    wire led;
    integer edge_no, fd = 0;
    string filename;
    blink #(.HALF(HALF)) dut (.clk(clk), .rst(rst), .led(led));
    always #5 clk = ~clk;

    task check(input integer n);
        reg expected;
        begin
            @(posedge clk);
            #1; // read after the nonblocking updates
            expected = (n / HALF) % 2;
            if (led !== expected || dut.count !== (n % HALF))
                $fatal(1, "edge %0d: count=%0d led=%b, expected %0d %b",
                       n, dut.count, led, n % HALF, expected);
        end
    endtask

    initial begin
        if (HALF < 1) $fatal(1, "HALF must be positive");
        if ($value$plusargs("csv=%s", filename)) begin
            fd = $fopen(filename, "w");
            if (fd == 0) $fatal(1, "Cannot create %s", filename);
            $fdisplay(fd, "edge,rst,count,led");
        end
        for (edge_no = 0; edge_no <= 4 * HALF + 1; edge_no = edge_no + 1) begin
            check(edge_no);
            if (fd) $fdisplay(fd, "%0d,%b,%0d,%b", edge_no, rst, dut.count, led);
            @(negedge clk);
            rst = 0;
        end
        if (fd) $fclose(fd);
        // Assert reset while the LED is on, then check the restart.
        for (edge_no = 4 * HALF + 2; edge_no <= 5 * HALF; edge_no = edge_no + 1)
            check(edge_no);
        @(negedge clk);
        rst = 1;
        check(0);
        @(negedge clk);
        rst = 0;
        for (edge_no = 1; edge_no <= HALF; edge_no = edge_no + 1)
            check(edge_no);
        $display("PASS HALF=%0d, period=%0d clocks, reset and restart", HALF, 2 * HALF);
        $finish;
    end
endmodule
