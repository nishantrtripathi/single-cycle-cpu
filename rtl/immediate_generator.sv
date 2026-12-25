// immediate_generator | Ishan Katakam
`timescale 1ns/1ps

module immediate_generator
    import riscv_pkg::*;
(
    input  logic [31:0] instr,
    input  imm_type_t   imm_type,
    output logic [31:0] imm
);

    always_comb begin
        case (imm_type)
            IMM_I: imm = {{20{instr[31]}}, instr[31:20]};
            IMM_S: imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};
            IMM_B: imm = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};
            default: imm = '0;
        endcase
    end

endmodule
