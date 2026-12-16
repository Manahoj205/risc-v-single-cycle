// =====================================================================
// Control unit (combinational / behavioral) - follows the control table of the design.
//
//            RegWrite ALUSrc ImmSrc MemWrite ResultSrc ALUop Branch bne sel Jmp Jalr
//  R-type       1       0     xxx      0        0       10     0     x   0   0    0
//  lw           1       1     000      0        1       00     0     x   0   0    0
//  sw           0       1     001      1        x       00     0     x   x   0    0
//  beq          0       0     010      0        x       01     1     0   x   0    0
//  bne          0       0     010      0        x       01     1     1   x   0    0
//  addi         1       1     000      0        0       00     0     x   0   0    0
//  slti/ori/xori1       1     000      0        0       10     0     x   0   0    0
//  jal          1       x     011      0        x       xx     0     x   1   1    0
//  jalr         1       1     000      0        x       00     0     x   1   0    1
//  lui          1       x     100      0        x       xx     0     x   2   0    0
//
//  sel (write-back mux): 0 = (ResultSrc mux: ALU result / memory data), 1 = PC+4, 2 = imm (lui)
//  "x" (don't care) entries are driven to 0 here.
// =====================================================================
module control_unit (
    input  [6:0] opcode,
    input  [2:0] funct3,
    input        funct7b5,       // instr[30]
    output       reg_write,
    output       alu_src,
    output [2:0] imm_src,
    output       mem_write,
    output       result_src,
    output       branch,
    output       bne,
    output [1:0] sel,
    output       jmp,
    output       jalr,
    output [2:0] alu_func
);
    wire [1:0] alu_op;

    main_decoder md (
        .opcode(opcode), .funct3(funct3), .reg_write(reg_write), .alu_src(alu_src), .imm_src(imm_src),
        .mem_write(mem_write), .result_src(result_src), .alu_op(alu_op),
        .branch(branch), .bne(bne), .sel(sel), .jmp(jmp), .jalr(jalr)
    );

    alu_decoder ad (
        .alu_op(alu_op), .funct3(funct3), .funct7b5(funct7b5), .alu_func(alu_func)
    );
endmodule

// ---------------------------------------------------------------------
// Main decoder: opcode -> control signals (first table)
// ---------------------------------------------------------------------
module main_decoder (
    input      [6:0] opcode,
    input      [2:0] funct3,
    output reg       reg_write,
    output reg       alu_src,
    output reg [2:0] imm_src,
    output reg       mem_write,
    output reg       result_src,
    output reg [1:0] alu_op,
    output reg       branch,
    output reg       bne,
    output reg [1:0] sel,
    output reg       jmp,
    output reg       jalr
);
    always @(*) begin
        // defaults (NOP-like: nothing is written, PC+4)
        reg_write = 0; alu_src = 0; imm_src = 3'b000; mem_write = 0; result_src = 0;
        alu_op = 2'b00; branch = 0; bne = 0; sel = 2'd0; jmp = 0; jalr = 0;

        case (opcode)
            7'b0110011: begin                       // R-type: add sub and or slt
                reg_write = 1; alu_src = 0; alu_op = 2'b10;
            end
            7'b0000011: begin                       // lw
                reg_write = 1; alu_src = 1; imm_src = 3'b000; result_src = 1; alu_op = 2'b00;
            end
            7'b0100011: begin                       // sw
                alu_src = 1; imm_src = 3'b001; mem_write = 1; alu_op = 2'b00;
            end
            7'b1100011: begin                       // beq (funct3=000) / bne (funct3=001)
                imm_src = 3'b010; branch = 1; alu_op = 2'b01;
                bne = funct3[0];
            end
            7'b0010011: begin                       // addi / slti / ori / xori
                reg_write = 1; alu_src = 1; imm_src = 3'b000;
                alu_op = (funct3 == 3'b000) ? 2'b00   // addi : plain add
                                            : 2'b10;  // slti / ori / xori : decode by funct3
            end
            7'b1101111: begin                       // jal
                reg_write = 1; imm_src = 3'b011; sel = 2'd1; jmp = 1;
            end
            7'b1100111: begin                       // jalr
                reg_write = 1; alu_src = 1; imm_src = 3'b000; alu_op = 2'b00; sel = 2'd1; jalr = 1;
            end
            7'b0110111: begin                       // lui
                reg_write = 1; imm_src = 3'b100; sel = 2'd2;
            end
            default: ;
        endcase
    end
endmodule

// ---------------------------------------------------------------------
// ALU decoder (second table): alu_op + funct3 + funct7 -> alu_func
//   alu_func: ADD 000, SUB 001, AND 010, OR 011, XOR 100, SLT 101
// ---------------------------------------------------------------------
module alu_decoder (
    input      [1:0] alu_op,
    input      [2:0] funct3,
    input            funct7b5,
    output reg [2:0] alu_func
);
    always @(*) begin
        case (alu_op)
            2'b00:   alu_func = 3'b000;                         // add  (addi, lw, sw, jalr)
            2'b01:   alu_func = 3'b001;                         // sub  (beq, bne)
            default: begin                                      // 10: look at funct3 / funct7
                case (funct3)
                    3'b000:  alu_func = funct7b5 ? 3'b001 : 3'b000; // sub : add
                    3'b010:  alu_func = 3'b101;                     // slt / slti
                    3'b100:  alu_func = 3'b100;                     // xori
                    3'b110:  alu_func = 3'b011;                     // or / ori
                    3'b111:  alu_func = 3'b010;                     // and
                    default: alu_func = 3'b000;
                endcase
            end
        endcase
    end
endmodule
