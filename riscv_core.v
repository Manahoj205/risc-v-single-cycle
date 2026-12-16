// Processor core = control unit + datapath
module riscv_core (
    input         clk,
    input         reset,
    output [31:0] pc,
    input  [31:0] instr,
    output        mem_write,
    output [31:0] alu_result,
    output [31:0] write_data,
    input  [31:0] read_data
);
    wire        reg_write, alu_src, result_src, branch, bne, jmp, jalr;
    wire [2:0]  imm_src, alu_func;
    wire [1:0]  sel;

    control_unit cu (
        .opcode(instr[6:0]), .funct3(instr[14:12]), .funct7b5(instr[30]),
        .reg_write(reg_write), .alu_src(alu_src), .imm_src(imm_src), .mem_write(mem_write),
        .result_src(result_src), .branch(branch), .bne(bne), .sel(sel),
        .jmp(jmp), .jalr(jalr), .alu_func(alu_func)
    );

    datapath dp (
        .clk(clk), .reset(reset),
        .reg_write(reg_write), .alu_src(alu_src), .imm_src(imm_src), .result_src(result_src),
        .branch(branch), .bne(bne), .sel(sel), .jmp(jmp), .jalr(jalr), .alu_func(alu_func),
        .pc(pc), .instr(instr), .alu_result(alu_result), .write_data(write_data),
        .read_data(read_data)
    );
endmodule
