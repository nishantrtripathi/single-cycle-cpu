// =============================================================================
// tb_alu_control.sv  --  unit test for alu_control
// -----------------------------------------------------------------------------
// WHAT THIS TEST NEEDS TO DO
//   * Every v1 R-type and I-type instruction maps to the right alu_op.
//   * ADDI whose immediate has bit 30 set still gives ALU_ADD (not SUB).
//   * ALU_INTENT_ADD / ALU_INTENT_SUB ignore funct fields.
//   * Use `CHECK_EQ for every check and end with `TB_FINISH.
//   * Must pass on its own: scripts/run_unit.sh alu_control
// =============================================================================
`timescale 1ns/1ps
`include "tb_utils.svh"

module tb_alu_control;
    import riscv_pkg::*;
    alu_intent_t alu_intent;
    logic        is_rtype;
    logic [2:0]  funct3;
    logic [6:0]  funct7;
    alu_op_t     alu_op;

    alu_control dut (.*);

    task automatic check_op(input alu_intent_t intent, input logic r,
                            input logic [2:0] f3, input logic [6:0] f7,
                            input alu_op_t expected, input string label_text);
        alu_intent = intent;
        is_rtype = r;
        funct3 = f3;
        funct7 = f7;
        #1;
        `CHECK_EQ(alu_op, expected, label_text)
    endtask

    initial begin
        check_op(ALU_INTENT_ADD, 1, 0, 32, ALU_ADD, "FUNC address");
        check_op(ALU_INTENT_SUB, 0, 1, 0, ALU_SUB, "FUNC branch");
        check_op(ALU_INTENT_FUNCT, 1, 0, 0, ALU_ADD, "ADD");
        check_op(ALU_INTENT_FUNCT, 1, 0, 32, ALU_SUB, "SUB");
        check_op(ALU_INTENT_FUNCT, 1, 1, 0, ALU_SLL, "SLL");
        check_op(ALU_INTENT_FUNCT, 1, 2, 0, ALU_SLT, "SLT");
        check_op(ALU_INTENT_FUNCT, 1, 4, 0, ALU_XOR, "XOR");
        check_op(ALU_INTENT_FUNCT, 1, 5, 0, ALU_SRL, "SRL");
        check_op(ALU_INTENT_FUNCT, 1, 6, 0, ALU_OR, "OR");
        check_op(ALU_INTENT_FUNCT, 1, 7, 0, ALU_AND, "AND");
        check_op(ALU_INTENT_FUNCT, 1, 5, 32, ALU_ADD, "unsupported SRA");
        check_op(ALU_INTENT_FUNCT, 1, 3, 0, ALU_ADD, "unsupported SLTU");
        check_op(ALU_INTENT_FUNCT, 0, 1, 0, ALU_ADD, "unsupported SLLI");
        for (int i = 0; i < 128; i++) begin
            check_op(ALU_INTENT_FUNCT, 0, 0, i[6:0], ALU_ADD, "ADDI");
            check_op(ALU_INTENT_FUNCT, 0, 4, i[6:0], ALU_XOR, "XORI");
            check_op(ALU_INTENT_FUNCT, 0, 6, i[6:0], ALU_OR, "ORI");
            check_op(ALU_INTENT_FUNCT, 0, 7, i[6:0], ALU_AND, "ANDI");
        end
        `TB_FINISH
    end
endmodule
