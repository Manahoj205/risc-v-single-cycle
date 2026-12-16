// =====================================================================
// Datapath (purely STRUCTURAL: only module/gate instances and wires),
// drawn exactly as in the hand-drawn design:
//
//  Next-PC:  mux1 (PC+4 / PC+imm, select = Jmp | (Branch & (bne ^ Zero)))
//            mux2 (mux1 / ALU result, select = Jalr)  -> PC
//  Write-back: ResultSrc mux (ALU result / mem data) -> sel mux
//              (0: that result, 1: PC+4, 2: imm for lui) -> register file
// =====================================================================
module datapath (
    input         clk,
    input         reset,
    // control signals
    input         reg_write,
    input         alu_src,
    input  [2:0]  imm_src,
    input         result_src,
    input         branch,
    input         bne,
    input  [1:0]  sel,
    input         jmp,
    input         jalr,
    input  [2:0]  alu_func,
    // instruction memory
    output [31:0] pc,
    input  [31:0] instr,
    // data memory
    output [31:0] alu_result,
    output [31:0] write_data,
    input  [31:0] read_data
);
    wire [31:0] pc_next, pc_plus4, pc_target, pc_mux1_out;
    wire [31:0] rd1, rd2, imm_ext, src_b, result_mux_out, wb_data;
    wire        zero, bne_xor_zero, branch_taken, pc_src;

    // ---------------- Program counter and next-PC logic ----------------
    register #(32) pc_reg    (.clk(clk), .reset(reset), .d(pc_next), .q(pc));
    adder          add_pc4   (.a(pc), .b(32'd4),   .y(pc_plus4));
    adder          add_pcimm (.a(pc), .b(imm_ext), .y(pc_target));

    // branch / jump decision gates
    xor g_xor (bne_xor_zero, bne, zero);                 // beq: Zero ; bne: ~Zero
    and g_and (branch_taken, branch, bne_xor_zero);
    or  g_or  (pc_src, jmp, branch_taken);

    mux2 #(32) pc_mux1 (.d0(pc_plus4),    .d1(pc_target),  .s(pc_src), .y(pc_mux1_out));
    mux2 #(32) pc_mux2 (.d0(pc_mux1_out), .d1(alu_result), .s(jalr),   .y(pc_next));   // jalr

    // ---------------- Register file and immediate ----------------
    regfile rf (.clk(clk), .we3(reg_write),
                .a1(instr[19:15]), .a2(instr[24:20]), .a3(instr[11:7]),
                .wd3(wb_data), .rd1(rd1), .rd2(rd2));

    imm_gen ig (.in(instr[31:7]), .imm_src(imm_src), .imm_ext(imm_ext));

    // ---------------- ALU ----------------
    mux2 #(32) alusrc_mux (.d0(rd2), .d1(imm_ext), .s(alu_src), .y(src_b));
    alu        main_alu   (.a(rd1), .b(src_b), .alu_control(alu_func),
                           .result(alu_result), .zero(zero));

    assign write_data = rd2;                              // data memory write data (sw)

    // ---------------- Write-back ----------------
    mux2 #(32) result_mux (.d0(alu_result), .d1(read_data), .s(result_src), .y(result_mux_out));
    mux3 #(32) sel_mux    (.d0(result_mux_out), .d1(pc_plus4), .d2(imm_ext), .s(sel), .y(wb_data));
endmodule
