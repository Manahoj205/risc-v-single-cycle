// Top level: core + instruction memory + data memory
module riscv_top #(
    parameter IMEM_FILE = "program.hex",
    parameter DMEM_FILE = ""
)(
    input clk,
    input reset
);
    wire [31:0] pc, instr, alu_result, write_data, read_data;
    wire        mem_write;

    riscv_core core (.clk(clk), .reset(reset), .pc(pc), .instr(instr),
                     .mem_write(mem_write), .alu_result(alu_result),
                     .write_data(write_data), .read_data(read_data));

    imem #(.FILE(IMEM_FILE))      im (.addr(pc), .rd(instr));
    dmem #(.DATA_FILE(DMEM_FILE)) dm (.clk(clk), .we(mem_write), .addr(alu_result),
                                      .wd(write_data), .rd(read_data));
endmodule
