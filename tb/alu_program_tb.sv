// testbench for the datapath with the control unit in it.
// runs program.hex (every R-type and I-type ALU instruction), then looks inside
// the register file to check that each instruction wrote the right value.
// the expected values came from an independent model of RV32I, not from this design.
module alu_program_tb;
    logic        clk, reset;
    logic [31:0] PC, instr;
    int          errors = 0;

    // device under test
    datapath dut (.clk(clk), .reset(reset), .PC(PC), .instr(instr));

    // clock: one full cycle = 10 time units
    initial clk = 0;
    always #5 clk = ~clk;

    // reaching inside the design: dut.regs.rf[r] is register r of the register file
    task check_reg(input int r, input logic [31:0] expected);
        if (dut.regs.rf[r] !== expected) begin
            $display("FAIL x%0d = %h, expected %h", r, dut.regs.rf[r], expected);
            errors++;
        end
        else
            $display("PASS x%0d = %h", r, dut.regs.rf[r]);
    endtask

    initial begin
        $dumpfile("alu_program_tb.vcd");
        $dumpvars(0, alu_program_tb);

        // active-high reset: hold it through two clock edges, then release
        reset = 1;
        repeat (2) @(posedge clk);
        @(negedge clk) reset = 0;

        // single-cycle CPU: one instruction per clock. 27 instructions -> 27 cycles.
        repeat (27) @(negedge clk);

        // the PC should be one past the last instruction: 27 instructions x 4 bytes
        if (PC !== 32'd108) begin
            $display("FAIL PC = %0d, expected 108", PC);
            errors++;
        end

        check_reg( 1, 32'h00000005);   // addi x1, x0, 5
        check_reg( 2, 32'h00000008);   // addi x2, x1, 3
        check_reg( 3, 32'h00000007);   // addi x3, x2, -1
        check_reg( 4, 32'hfffffffc);   // addi x4, x0, -4
        check_reg( 5, 32'h0000000d);   // add x5, x1, x2
        check_reg( 6, 32'hfffffffd);   // sub x6, x1, x2
        check_reg( 7, 32'h00000005);   // and x7, x1, x3
        check_reg( 8, 32'h0000000d);   // or x8, x1, x2
        check_reg( 9, 32'h00000002);   // xor x9, x1, x3
        check_reg(10, 32'h00000001);   // slt x10, x4, x1
        check_reg(11, 32'h00000000);   // sltu x11, x4, x1
        check_reg(12, 32'h000000a0);   // sll x12, x1, x1
        check_reg(13, 32'h07ffffff);   // srl x13, x4, x1
        check_reg(14, 32'hffffffff);   // sra x14, x4, x1
        check_reg(15, 32'h00000000);   // sub x15, x2, x2
        check_reg(16, 32'h00000028);   // slli x16, x1, 3
        check_reg(17, 32'h0000000f);   // srli x17, x4, 28
        check_reg(18, 32'hfffffffe);   // srai x18, x4, 1
        check_reg(19, 32'hfffffffa);   // xori x19, x1, -1
        check_reg(20, 32'h00000008);   // andi x20, x2, 12
        check_reg(21, 32'h00000035);   // ori x21, x1, 48
        check_reg(22, 32'h00000001);   // slti x22, x4, -3
        check_reg(23, 32'h00000001);   // sltiu x23, x0, 1
        check_reg(24, 32'h00000000);   // sltiu x24, x1, 1
        check_reg(25, 32'hffffffa4);   // addi x25, x2, -100
        check_reg(26, 32'h00000000);   // add x26, x0, x0
        // x0: "add x0, x1, x2" tried to write 13 into it. reading it back through the
        // read port must still give 0, which "add x26, x0, x0" checked above (x26 = 0).

        if (errors == 0) $display("ALL PASSED");
        else             $display("%0d FAILURE(S)", errors);
        $finish;
    end
endmodule
