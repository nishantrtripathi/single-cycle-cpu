// =============================================================================
// tb_immediate_generator.sv  --  unit test for immediate_generator
// -----------------------------------------------------------------------------
// WHAT THIS TEST NEEDS TO DO
//   * For I, S and B formats: max positive, max negative, zero, random.
//   * B-type: bit 0 is always 0; negative offsets sign-extend.
//   * Use `CHECK_EQ for every check and end with `TB_FINISH.
//   * Must pass on its own: scripts/run_unit.sh immediate_generator
// =============================================================================
`timescale 1ns/1ps
`include "tb_utils.svh"

module tb_immediate_generator;
    import riscv_pkg::*;
    logic [31:0] instr, imm;
    imm_type_t   imm_type;

    immediate_generator dut (.*);

    initial begin
        for (int n = -2048; n < 2048; n++) begin
            imm_type = IMM_I;
            instr = {n[11:0], 20'habc13};
            #1;
            `CHECK_EQ(imm, n, "IMM I")
            imm_type = IMM_S;
            instr = {n[11:5], 13'h15aa, n[4:0], OP_STORE};
            #1;
            `CHECK_EQ(imm, n, "IMM S")
            // n counts halfwords. The encoded sign is n[11].
            imm_type = IMM_B;
            instr = {n[11], n[9:4], 13'h0f00, n[3:0], n[10], OP_BRANCH};
            #1;
            `CHECK_EQ(imm, 2*n, "IMM B")
        end
        `TB_FINISH
    end
endmodule
