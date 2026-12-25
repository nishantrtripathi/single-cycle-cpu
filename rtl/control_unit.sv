// control_unit | Ishan Katakam
`timescale 1ns/1ps

module control_unit
    import riscv_pkg::*;
(
    input  logic [6:0]  opcode,

    output logic        reg_write,     // write rd at end of cycle
    output logic        alu_src_imm,   // 1: ALU B = immediate, 0: ALU B = rs2
    output logic        mem_write,     // SW
    output logic        mem_to_reg,    // 1: writeback = load data, 0: ALU result
    output logic        branch,        // instruction is a conditional branch
    output imm_type_t   imm_type,      // which immediate format to build
    output alu_intent_t alu_intent,    // tells alu_control what to do
    output logic        illegal_instr  // opcode not in the v1 subset
);

    always_comb begin
        reg_write = 0;
        alu_src_imm = 0;
        mem_write = 0;
        mem_to_reg = 0;
        branch = 0;
        imm_type = IMM_I;
        alu_intent = ALU_INTENT_ADD;
        illegal_instr = 0;

        case (opcode)
            OP_RTYPE, OP_ITYPE: begin
                reg_write = 1;
                alu_src_imm = (opcode == OP_ITYPE);
                alu_intent = ALU_INTENT_FUNCT;
            end
            OP_LOAD: begin
                reg_write = 1;
                alu_src_imm = 1;
                mem_to_reg = 1;
            end
            OP_STORE: begin
                alu_src_imm = 1;
                mem_write = 1;
                imm_type = IMM_S;
            end
            OP_BRANCH: begin
                branch = 1;
                imm_type = IMM_B;
                alu_intent = ALU_INTENT_SUB;
            end
            default: illegal_instr = 1;
        endcase
    end

endmodule
