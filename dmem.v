// Data memory (asynchronous read, synchronous write, word addressed).
// Optionally pre-loaded from DATA_FILE (empty string = all zeros).
module dmem #(
    parameter DATA_FILE = "",
    parameter WORDS     = 1024
)(
    input         clk,
    input         we,
    input  [31:0] addr,     // byte address
    input  [31:0] wd,
    output [31:0] rd
);
    reg [31:0] mem [0:WORDS-1];
    integer i;
    initial begin
        for (i = 0; i < WORDS; i = i + 1) mem[i] = 32'b0;
        if (DATA_FILE != "") $readmemh(DATA_FILE, mem);
    end
    always @(posedge clk)
        if (we) mem[addr[31:2] % WORDS] <= wd;
    assign rd = mem[addr[31:2] % WORDS];
endmodule
