// Immediate extender. Input is instr[31:7] (25 bits), exactly as drawn in the datapath.
// in[k] corresponds to instr[k+7].
//   Imm_src: 000 = I, 001 = S, 010 = B, 011 = J, 100 = U (upper 20 bits, lower 12 bits zero)
module imm_gen (
    input      [24:0] in,        // instr[31:7]
    input      [2:0]  imm_src,
    output reg [31:0] imm_ext
);
    always @(*) begin
        case (imm_src)
            3'b000:  imm_ext = {{20{in[24]}}, in[24:13]};                                // I : instr[31:20]
            3'b001:  imm_ext = {{20{in[24]}}, in[24:18], in[4:0]};                       // S : instr[31:25],[11:7]
            3'b010:  imm_ext = {{20{in[24]}}, in[0], in[23:18], in[4:1], 1'b0};          // B : [31],[7],[30:25],[11:8],0
            3'b011:  imm_ext = {{12{in[24]}}, in[12:5], in[13], in[23:14], 1'b0};        // J : [31],[19:12],[20],[30:21],0
            3'b100:  imm_ext = {in[24:5], 12'b0};                                        // U : instr[31:12] << 12
            default: imm_ext = 32'b0;
        endcase
    end
endmodule
