// Instruction memory (read-only, asynchronous read, word addressed).
// Loaded from a hex file (one 32-bit word per line) with $readmemh.
module imem #(
    parameter FILE  = "program.hex",
    parameter WORDS = 1024
)(
    input  [31:0] addr,     // byte address (PC)
    output [31:0] rd
);
    reg [31:0] mem [0:WORDS-1];
    integer i;
    initial begin
        for (i = 0; i < WORDS; i = i + 1) mem[i] = 32'b0;
        $readmemh(FILE, mem);
    end
    assign rd = mem[addr[31:2] % WORDS];
endmodule
