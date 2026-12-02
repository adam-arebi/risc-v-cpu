// shared types and constants for the whole CPU.
// modules refer to these as riscv_pkg::name instead of importing the package,
// because yosys can't parse `import` in a module header.
// this file is always compiled first (the Makefile makes sure of that).
package riscv_pkg;

    // opcodes: instr[6:0]. these name the instruction families the main decoder looks for.
    // all of RV32I is here so this list doesn't need to change as more instructions get added.
    localparam logic [6:0] OP_RTYPE  = 7'b0110011; // add, sub, and, or, xor, sll, srl, sra, slt, sltu
    localparam logic [6:0] OP_ITYPE  = 7'b0010011; // addi, andi, ori, xori, slli, srli, srai, slti, sltiu
    localparam logic [6:0] OP_LOAD   = 7'b0000011; // lw, lh, lb, lhu, lbu
    localparam logic [6:0] OP_STORE  = 7'b0100011; // sw, sh, sb
    localparam logic [6:0] OP_BRANCH = 7'b1100011; // beq, bne, blt, bge, bltu, bgeu
    localparam logic [6:0] OP_JAL    = 7'b1101111; // jal
    localparam logic [6:0] OP_JALR   = 7'b1100111; // jalr
    localparam logic [6:0] OP_LUI    = 7'b0110111; // lui
    localparam logic [6:0] OP_AUIPC  = 7'b0010111; // auipc

    // ALU operation, chosen by the control unit
    typedef enum logic [3:0] {
        ALU_ADD  = 4'b0000,
        ALU_SUB  = 4'b0001,
        ALU_AND  = 4'b0010,
        ALU_OR   = 4'b0011,
        ALU_XOR  = 4'b0100,
        ALU_SLL  = 4'b0101, // shift left logical
        ALU_SRL  = 4'b0110, // shift right logical
        ALU_SRA  = 4'b0111, // shift right arithmetic
        ALU_SLT  = 4'b1000, // set less than (signed)
        ALU_SLTU = 4'b1001  // set less than (unsigned)
    } alu_op_t;

    // ALU's second operand: a register value or the immediate
    typedef enum logic [0:0] {
        sel_RD     = 1'b0, // register value (rd2)
        sel_immext = 1'b1  // sign-extended immediate
    } alu_mux_sel;

    // what gets written back to the register file
    typedef enum logic [1:0] {
        sel_alu     = 2'b00, // ALU result
        sel_load    = 2'b01, // data read from memory
        sel_wb_pcplus4 = 2'b10  // PC + 4 (for jal/jalr)
    } wb_sel;

    // next PC: keep going, or jump to a branch/jump target
    typedef enum logic [0:0] {
        sel_PCPlus4  = 1'b0,
        sel_PCTarget = 1'b1
    } pc_sel;

    // which instruction format the extend unit decodes
    typedef enum logic [2:0] {
        IMM_I = 3'b000, // I-type: addi, lw, jalr
        IMM_S = 3'b001, // S-type: sw, sb, sh
        IMM_B = 3'b010, // B-type: beq, bne, blt...
        IMM_U = 3'b011, // U-type: lui, auipc
        IMM_J = 3'b100  // J-type: jal
    } imm_src_t;

endpackage
