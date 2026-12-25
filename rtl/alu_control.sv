// alu_control | Ishan Katakam
`timescale 1ns/1ps

module alu_control
    import riscv_pkg::*;
(
    input  alu_intent_t alu_intent,
    input  logic        is_rtype,   // opcode == OP_RTYPE
    input  logic [2:0]  funct3,
    input  logic [6:0]  funct7,
    output alu_op_t     alu_op
);

    always_comb begin
        alu_op = ALU_ADD;
        case (alu_intent)
            ALU_INTENT_SUB: alu_op = ALU_SUB;
            ALU_INTENT_FUNCT: begin
                // In I-type instructions all seven high bits are immediate data.
                if (is_rtype && funct7 == F7_SUB && funct3 == F3_ADD_SUB)
                    alu_op = ALU_SUB;
                else if (!is_rtype || funct7 == F7_DEFAULT) begin
                    case (funct3)
                        F3_AND: alu_op = ALU_AND;
                        F3_OR:  alu_op = ALU_OR;
                        F3_XOR: alu_op = ALU_XOR;
                        F3_SLL: if (is_rtype) alu_op = ALU_SLL;
                        F3_SRL: if (is_rtype) alu_op = ALU_SRL;
                        F3_SLT: if (is_rtype) alu_op = ALU_SLT;
                        default: alu_op = ALU_ADD;
                    endcase
                end
            end
            default: alu_op = ALU_ADD;
        endcase
    end

endmodule
