// 32-bit adder (used for PC+4 and PC+imm)
module adder (
    input  [31:0] a,
    input  [31:0] b,
    output [31:0] y
);
    assign y = a + b;
endmodule
