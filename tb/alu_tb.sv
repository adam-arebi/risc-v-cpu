// testbench for the ALU.
// purely combinational: no clock. set a, b, and the operation, wait a moment, check.
// every check also verifies the zero flag: it should be 1 exactly when the result is 0.
module alu_tb;
    import riscv_pkg::*;   // the testbench uses the enum names too
    logic [31:0] a, b, result;
    alu_op_t     alu_ctrl;
    logic        zero;
    int          errors = 0;

    // device under test
    alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));

    // apply one operation, give the logic a moment to settle, then compare.
    // the expected zero flag is worked out from the expected result.
    // !== so an X counts as a failure.
    task check(input alu_op_t op, input logic [31:0] a_in, input logic [31:0] b_in,
               input logic [31:0] expected, input string name);
        alu_ctrl = op;
        a = a_in;
        b = b_in;
        #1;
        if (result !== expected || zero !== (expected == 32'b0)) begin
            $display("FAIL %s: result=%h zero=%b, expected result=%h zero=%b",
                     name, result, zero, expected, (expected == 32'b0));
            errors++;
        end
        else
            $display("PASS %s: %h", name, result);
    endtask

    initial begin
        $dumpfile("alu_tb.vcd");
        $dumpvars(0, alu_tb);

        // add
        check(ALU_ADD,  32'd5,        32'd7,        32'd12,       "add 5 + 7");
        check(ALU_ADD,  32'hFFFFFFFF, 32'd1,        32'h00000000, "add wraps around to 0");

        // sub
        check(ALU_SUB,  32'd7,        32'd5,        32'd2,        "sub 7 - 5");
        check(ALU_SUB,  32'd5,        32'd7,        32'hFFFFFFFE, "sub 5 - 7 goes negative");
        check(ALU_SUB,  32'd9,        32'd9,        32'd0,        "sub equal numbers -> zero flag");

        // logic
        check(ALU_AND,  32'hF0F0F0F0, 32'hFF00FF00, 32'hF000F000, "and");
        check(ALU_OR,   32'hF0F0F0F0, 32'h0F0F0F0F, 32'hFFFFFFFF, "or");
        check(ALU_XOR,  32'hFFFF0000, 32'hFF00FF00, 32'h00FFFF00, "xor");
        check(ALU_XOR,  32'h12345678, 32'h12345678, 32'h00000000, "xor with itself -> zero flag");

        // shifts
        check(ALU_SLL,  32'h00000001, 32'd4,        32'h00000010, "sll by 4");
        check(ALU_SLL,  32'h00000001, 32'd31,       32'h80000000, "sll by 31");
        check(ALU_SLL,  32'h00000001, 32'd33,       32'h00000002, "sll by 33 only shifts 1");
        check(ALU_SRL,  32'h80000000, 32'd4,        32'h08000000, "srl fills with zeros");
        check(ALU_SRL,  32'h12345678, 32'd0,        32'h12345678, "srl by 0 changes nothing");
        check(ALU_SRA,  32'h80000000, 32'd4,        32'hF8000000, "sra on negative fills with ones");
        check(ALU_SRA,  32'h40000000, 32'd4,        32'h04000000, "sra on positive fills with zeros");

        // set less than
        check(ALU_SLT,  32'd3,        32'd5,        32'd1,        "slt 3 < 5");
        check(ALU_SLT,  32'd5,        32'd3,        32'd0,        "slt 5 < 3 is false");
        check(ALU_SLT,  32'd4,        32'd4,        32'd0,        "slt equal is false");
        check(ALU_SLT,  32'hFFFFFFFF, 32'd1,        32'd1,        "slt -1 < 1 (signed)");
        check(ALU_SLTU, 32'hFFFFFFFF, 32'd1,        32'd0,        "sltu huge < 1 is false (unsigned)");
        check(ALU_SLTU, 32'd1,        32'hFFFFFFFF, 32'd1,        "sltu 1 < huge (unsigned)");

        if (errors == 0) $display("ALL PASSED");
        else             $display("%0d FAILURE(S)", errors);
        $finish;
    end
endmodule
