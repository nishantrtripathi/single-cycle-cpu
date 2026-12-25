`timescale 1ns/1ps
`include "tb_utils.svh"

module tb_cpu_top;
    parameter IMEM_INIT = "programs/hex/arith_chain.hex";
    logic clk = 0, rst_n = 0;
    logic [31:0] dbg_pc, dbg_instr, dbg_wb_data;
    logic dbg_wb_en;
    logic [4:0] dbg_wb_rd;
    string prog;
    integer fd, count, cycles;
    logic [31:0] pc, ins, data;
    logic [4:0] rd;
    logic previous_halt;

    cpu_top #(.IMEM_INIT(IMEM_INIT)) dut (.*);
    always #5 clk = ~clk;

    initial begin
        if (!$value$plusargs("PROG=%s", prog)) $fatal(1, "Missing +PROG");
        fd = $fopen({"build/", prog, ".trace"}, "r");
        if (fd == 0) $fatal(1, "Missing reference trace");
        repeat (2) @(negedge clk);
        rst_n = 1;
        previous_halt = 0;
        for (cycles = 0; cycles < 10001; cycles++) begin
            count = $fscanf(fd, "%h %h %h %h", pc, ins, rd, data);
            if (count != 4) $fatal(1, "Invalid or truncated trace at cycle %0d", cycles);
            // Debug taps describe the instruction committing on this edge, before NBA.
            @(posedge clk);
            `CHECK_EQ(dbg_pc, pc, "EXEC PC")
            `CHECK_EQ(dbg_instr, ins, "EXEC instruction")
            `CHECK_EQ((dbg_wb_en && dbg_wb_rd != 0), (rd != 0), "EXEC write enable")
            if (rd != 0) begin
                `CHECK_EQ(dbg_wb_rd, rd, "EXEC destination")
                `CHECK_EQ(dbg_wb_data, data, "EXEC result")
            end
            if (previous_halt && ins == 32'h63) begin
                $fclose(fd);
                `TB_FINISH
            end
            previous_halt = (ins == 32'h63);
        end
        $fatal(1, "Timeout");
    end
endmodule
