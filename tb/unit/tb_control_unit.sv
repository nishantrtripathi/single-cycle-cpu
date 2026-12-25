// =============================================================================
// tb_control_unit.sv  --  unit test for control_unit
// -----------------------------------------------------------------------------
// WHAT THIS TEST NEEDS TO DO
//   * One check per opcode row in the control_unit truth table.
//   * Unknown opcode -> illegal_instr = 1, reg_write = 0, mem_write = 0.
//   * Use `CHECK_EQ for every check and end with `TB_FINISH.
//   * Must pass on its own: scripts/run_unit.sh control_unit
// =============================================================================
`timescale 1ns/1ps
`include "tb_utils.svh"

module tb_control_unit;
    import riscv_pkg::*;
    logic [6:0]  opcode;
    logic        reg_write, alu_src_imm, mem_write, mem_to_reg, branch, illegal_instr;
    imm_type_t   imm_type;
    alu_intent_t alu_intent;

    control_unit dut (.*);

    logic [9:0] expected;
    initial begin
        for (int i = 0; i < 128; i++) begin
            opcode = i[6:0];
            // reg_write, alu_src_imm, mem_write, mem_to_reg, branch, format, intent, illegal
            case (opcode)
                7'h33: expected = {5'b10000, IMM_I, ALU_INTENT_FUNCT, 1'b0};
                7'h13: expected = {5'b11000, IMM_I, ALU_INTENT_FUNCT, 1'b0};
                7'h03: expected = {5'b11010, IMM_I, ALU_INTENT_ADD,   1'b0};
                7'h23: expected = {5'b01100, IMM_S, ALU_INTENT_ADD,   1'b0};
                7'h63: expected = {5'b00001, IMM_B, ALU_INTENT_SUB,   1'b0};
                default: expected = {5'b0, IMM_I, ALU_INTENT_ADD, 1'b1};
            endcase
            #1;
            `CHECK_EQ({reg_write, alu_src_imm, mem_write, mem_to_reg, branch, imm_type, alu_intent, illegal_instr}, expected, $sformatf("CTRL opcode=%h", opcode))
        end
        `TB_FINISH
    end
endmodule
