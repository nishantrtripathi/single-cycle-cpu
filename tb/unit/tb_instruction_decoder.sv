`timescale 1ns/1ps
`include "tb_utils.svh"

module tb_instruction_decoder;
    logic [31:0] instr;
    logic [6:0] opcode, funct7;
    logic [4:0] rd, rs1, rs2;
    logic [2:0] funct3;
    instruction_decoder dut (.*);

    initial begin
        for (int i = 0; i <= 32; i++) begin
            instr = (i == 32) ? 32'habcde123 : (32'd1 << i);
            #1;
            `CHECK_EQ({funct7, rs2, rs1, funct3, rd, opcode}, instr, "DEC fields")
        end
        `TB_FINISH
    end
endmodule
