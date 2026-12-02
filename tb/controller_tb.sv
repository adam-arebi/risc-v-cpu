// testbench for the control unit.
// purely combinational: no clock. feed it a real instruction, wait a moment,
// and check that every control signal matches tables 1 and 2.
module controller_tb;
    import riscv_pkg::*;   // the testbench uses the enum names too
    logic [31:0] instr;
    logic        RegWrite;
    imm_src_t    ImmSrc;
    alu_mux_sel  ALUSrc;
    wb_sel       ResultSrc;
    alu_op_t     ALUControl;
    int          errors = 0;

    // device under test. the controller only sees three pieces of the instruction,
    // sliced out here exactly the way the datapath will slice them.
    controller dut (.op(instr[6:0]), .funct3(instr[14:12]), .funct7b5(instr[30]),
                    .RegWrite(RegWrite), .ImmSrc(ImmSrc), .ALUSrc(ALUSrc),
                    .ResultSrc(ResultSrc), .ALUControl(ALUControl));

    // apply one instruction and compare every control signal that matters for it.
    // ImmSrc is only checked when the immediate is actually used (ALUSrc = sel_immext),
    // since for R-type it doesn't matter. !== so an X counts as a failure.
    task check(input logic [31:0] word, input alu_mux_sel exp_alusrc,
               input alu_op_t exp_aluctrl, input string name);
        instr = word;
        #1;
        if (RegWrite !== 1'b1 || ALUSrc !== exp_alusrc || ALUControl !== exp_aluctrl ||
            ResultSrc !== sel_alu || (exp_alusrc == sel_immext && ImmSrc !== IMM_I)) begin
            $display("FAIL %s: RegWrite=%b ALUSrc=%0d ImmSrc=%0d ResultSrc=%0d ALUControl=%0d",
                     name, RegWrite, ALUSrc, ImmSrc, ResultSrc, ALUControl);
            errors++;
        end
        else
            $display("PASS %s", name);
    endtask

    // for instructions the controller doesn't handle yet: the one thing that
    // matters is that they can't write to a register.
    task check_no_write(input logic [31:0] word, input string name);
        instr = word;
        #1;
        if (RegWrite !== 1'b0) begin
            $display("FAIL %s: RegWrite=%b, expected 0", name, RegWrite);
            errors++;
        end
        else
            $display("PASS %s (no register write)", name);
    endtask

    initial begin
        $dumpfile("controller_tb.vcd");
        $dumpvars(0, controller_tb);

        // R-type: second operand from a register, every funct3
        check(32'h002081b3, sel_RD, ALU_ADD,  "add x3, x1, x2");
        check(32'h402081b3, sel_RD, ALU_SUB,  "sub x3, x1, x2");
        check(32'h002091b3, sel_RD, ALU_SLL,  "sll x3, x1, x2");
        check(32'h0020a1b3, sel_RD, ALU_SLT,  "slt x3, x1, x2");
        check(32'h0020b1b3, sel_RD, ALU_SLTU, "sltu x3, x1, x2");
        check(32'h0020c1b3, sel_RD, ALU_XOR,  "xor x3, x1, x2");
        check(32'h0020d1b3, sel_RD, ALU_SRL,  "srl x3, x1, x2");
        check(32'h4020d1b3, sel_RD, ALU_SRA,  "sra x3, x1, x2");
        check(32'h0020e1b3, sel_RD, ALU_OR,   "or x3, x1, x2");
        check(32'h0020f1b3, sel_RD, ALU_AND,  "and x3, x1, x2");

        // I-type: second operand is the immediate, every funct3
        check(32'h00508193, sel_immext, ALU_ADD,  "addi x3, x1, 5");
        check(32'hfff08193, sel_immext, ALU_ADD,  "addi x3, x1, -1 (bit 30 set, still an add)");
        check(32'h00409193, sel_immext, ALU_SLL,  "slli x3, x1, 4");
        check(32'hffb0a193, sel_immext, ALU_SLT,  "slti x3, x1, -5");
        check(32'h0070b193, sel_immext, ALU_SLTU, "sltiu x3, x1, 7");
        check(32'hfff0c193, sel_immext, ALU_XOR,  "xori x3, x1, -1");
        check(32'h0040d193, sel_immext, ALU_SRL,  "srli x3, x1, 4");
        check(32'h4040d193, sel_immext, ALU_SRA,  "srai x3, x1, 4");
        check(32'h0f00e193, sel_immext, ALU_OR,   "ori x3, x1, 240");
        check(32'h0ff0f193, sel_immext, ALU_AND,  "andi x3, x1, 255");

        // not handled yet: must fall through to the safe defaults
        check_no_write(32'h0000a183, "lw x3, 0(x1)");
        check_no_write(32'h0020a023, "sw x2, 0(x1)");
        check_no_write(32'h00208463, "beq x1, x2, 8");

        if (errors == 0) $display("ALL PASSED");
        else             $display("%0d FAILURE(S)", errors);
        $finish;
    end
endmodule
