// testbench for the immediate extender.
// purely combinational: no clock. set the inputs, wait a moment, check the output.
module imm_ext_tb;
    import riscv_pkg::*;   // the testbench uses the enum names too
    logic [31:0] instr, ImmExt;
    imm_src_t    ImmSrc;
    int          errors = 0;

    // device under test
    imm_ext dut (.instr(instr), .ImmSrc(ImmSrc), .ImmExt(ImmExt));

    // apply one instruction, give the logic a moment to settle, then compare.
    // !== so an X counts as a failure.
    task check(input imm_src_t src, input logic [31:0] word,
               input logic [31:0] expected, input string name);
        ImmSrc = src;
        instr  = word;
        #1;
        if (ImmExt !== expected) begin
            $display("FAIL %s: got %h, expected %h", name, ImmExt, expected);
            errors++;
        end
        else
            $display("PASS %s: %h", name, ImmExt);
    endtask

    initial begin
        $dumpfile("imm_ext_tb.vcd");
        $dumpvars(0, imm_ext_tb);

        // every format gets a negative immediate (tests the sign extension)
        // and a positive one (makes sure it doesn't sign-extend when it shouldn't)
        check(IMM_I, 32'hffc00093, 32'hfffffffc, "addi x1, x0, -4");
        check(IMM_I, 32'h00500093, 32'h00000005, "addi x1, x0, 5");
        check(IMM_S, 32'hfe21ac23, 32'hfffffff8, "sw x2, -8(x3)");
        check(IMM_S, 32'h0021aa23, 32'h00000014, "sw x2, 20(x3)");
        check(IMM_B, 32'hfe208ce3, 32'hfffffff8, "beq x1, x2, -8");
        check(IMM_B, 32'h7e208e63, 32'h000007fc, "beq x1, x2, 2044");
        check(IMM_U, 32'h123452b7, 32'h12345000, "lui x5, 0x12345");
        check(IMM_J, 32'hff1ff0ef, 32'hfffffff0, "jal x1, -16");
        check(IMM_J, 32'h001000ef, 32'h00000800, "jal x1, 2048");

        if (errors == 0) $display("ALL PASSED");
        else             $display("%0d FAILURE(S)", errors);
        $finish;
    end
endmodule
