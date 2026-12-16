`timescale 1ns/1ps
// Self-checking testbench for every supported instruction (sw/test_all.s)
module tb_all;
    reg clk = 0, reset = 1;
    riscv_top #(.IMEM_FILE("test_all.hex")) dut (.clk(clk), .reset(reset));
    always #5 clk = ~clk;

    integer errors = 0;
    task check(input integer idx, input [31:0] expected, input [255:0] name);
        begin
            if (dut.dm.mem[idx] !== expected) begin
                $display("FAIL %-12s mem[%0d] = %08h, expected %08h", name, idx*4, dut.dm.mem[idx], expected);
                errors = errors + 1;
            end else
                $display("ok   %-12s mem[%0d] = %08h", name, idx*4, dut.dm.mem[idx]);
        end
    endtask

    initial begin
        #22 reset = 0;
        #2000;
        check(0,  32'd2,        "add");
        check(1,  32'd8,        "sub");
        check(2,  32'd5,        "and");
        check(3,  32'hFFFFFFFD, "or");
        check(4,  32'd1,        "slt (1)");
        check(5,  32'd0,        "slt (0)");
        check(6,  32'd10,       "xori");
        check(7,  32'd53,       "ori");
        check(8,  32'd1,        "slti");
        check(9,  32'h12345000, "lui");
        check(10, 32'h12345000, "lw");
        check(11, 32'd1,        "beq/bne");
        check(12, 32'h84,       "jal link");
        check(13, 32'd2,        "after ret");
        check(14, 32'd3,        "jal target");
        check(15, 32'd0,        "no error");
        if (errors == 0) $display("RESULT: ALL TESTS PASSED");
        else             $display("RESULT: %0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule
