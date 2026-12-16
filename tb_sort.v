`timescale 1ns/1ps
// Testbench: runs the bubble-sort program and checks that the 10 words
// at memory addresses 0..36 are sorted (signed) in ascending order.
module tb_sort;
    reg clk = 0, reset = 1;
    riscv_top #(.IMEM_FILE("bubble_sort.hex")) dut (.clk(clk), .reset(reset));

    always #5 clk = ~clk;                       // 100 MHz clock

    integer i, errors;
    reg signed [31:0] a, b;
    initial begin
        $dumpfile("sort.vcd"); $dumpvars(0, tb_sort);
        #22 reset = 0;
        #20000;                                  // plenty of cycles for the sort to finish
        $display("---- memory after execution ----");
        for (i = 0; i < 10; i = i + 1)
            $display("a[%0d] = %0d (0x%08h)", i, $signed(dut.dm.mem[i]), dut.dm.mem[i]);
        errors = 0;
        for (i = 0; i < 9; i = i + 1) begin
            a = dut.dm.mem[i]; b = dut.dm.mem[i+1];
            if (a > b) errors = errors + 1;
        end
        if (errors == 0) $display("RESULT: PASS - array is sorted");
        else             $display("RESULT: FAIL - %0d out-of-order pairs", errors);
        $finish;
    end
endmodule
