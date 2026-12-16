// Register file: 32 x 32-bit, two asynchronous read ports, one synchronous write port.
// x0 is hard-wired to zero (reads give 0, writes to x0 are ignored).
module regfile (
    input         clk,
    input         we3,        // RegWrite
    input  [4:0]  a1,         // rs1
    input  [4:0]  a2,         // rs2
    input  [4:0]  a3,         // rd
    input  [31:0] wd3,        // write data
    output [31:0] rd1,
    output [31:0] rd2
);
    reg [31:0] regs [0:31];
    integer i;
    initial for (i = 0; i < 32; i = i + 1) regs[i] = 32'b0;

    always @(posedge clk)
        if (we3 && (a3 != 5'd0)) regs[a3] <= wd3;

    assign rd1 = (a1 == 5'd0) ? 32'b0 : regs[a1];
    assign rd2 = (a2 == 5'd0) ? 32'b0 : regs[a2];
endmodule
