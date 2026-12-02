`default_nettype none //to see if there are wires that don't exist
module datapath #(parameter WIDTH = 32)(
    input  logic clk, reset,
    output logic [WIDTH -1:0] PC,        // exposed so you can watch it
    output logic [WIDTH -1:0] instr
);
    // wires between the boxes
    logic [WIDTH-1:0] PCNext, PCPlus4, PCTarget;
    logic [WIDTH-1:0] rd1, rd2;     // register values read out of the register file
    logic [WIDTH-1:0] ImmExt;       // sign-extended immediate from the extend unit
    logic [WIDTH-1:0] SrcB;         // the ALU's second operand: rd2 or ImmExt
    logic [WIDTH-1:0] ALUResult;    // what the ALU computed
    logic Zero;         // ALU zero flag (branches will use this later)
    logic [WIDTH-1:0] Result;       // what gets written back into the register file

    // control signals. no control unit yet, so they're hardwired to what addi needs.
    // when the control unit exists, delete these five assigns and connect its outputs instead.
    logic RegWrite;
    riscv_pkg::imm_src_t ImmSrc;
    riscv_pkg::alu_mux_sel ALUSrc;
    riscv_pkg::alu_op_t ALUControl;
    riscv_pkg::wb_sel ResultSrc;

    assign RegWrite = 1'b1; // addi writes a result
    assign ImmSrc = riscv_pkg::IMM_I; // addi is I-type
    assign ALUSrc = riscv_pkg::sel_immext; // second operand is the immediate
    assign ALUControl = riscv_pkg::ALU_ADD; // it's an add
    assign ResultSrc = riscv_pkg::sel_alu; // write back the ALU's answer

    //fetch
    //PC register
    pc pc_reg (.clk(clk), .reset(reset), .PCNext(PCNext), .PC(PC));

    //PC+4 adder
    pcplus4_adder pcadd4 (.PC(PC), .PCPlus4(PCPlus4));

    //pc mux
    pc_mux pcmux (.PCPlus4(PCPlus4), .PCTarget(PCTarget), .PCSrc(riscv_pkg::sel_PCPlus4), .PCNext(PCNext));

    //imem
    imem instrmem (.PC(PC), .instr(instr));

    assign PCTarget = '0; //assign pc target to 0 for now because we don't have anything driving it

    //decode
    //register file. the instruction's fields pick the registers:
    //rs1 = instr[19:15], rs2 = instr[24:20], rd (where to write) = instr[11:7]
    regfile regs (.clk(clk), .we3(RegWrite), .a1(instr[19:15]), .a2(instr[24:20]), .a3(instr[11:7]), .wd3(Result), .rd1(rd1), .rd2(rd2));

    // extend unit: pulls the immediate out of the instruction and sign-extends it
    imm_ext ext (.instr(instr), .ImmSrc(ImmSrc), .ImmExt(ImmExt));

    //execute
    // ALU source mux: the second operand is either the register value or the immediate
    alu_mux srcbmux (.rd2(rd2), .immext(ImmExt), .ALUSrc(ALUSrc), .b(SrcB));

    //ALU
    alu alu_unit (.a(rd1), .b(SrcB), .alu_ctrl(ALUControl), .result(ALUResult), .zero(Zero));

    //writeback
    //result mux: picks what gets written into the register file.
    //no data memory yet, so ReadData is tied to 0.
    wb_mux resultmux (.ALUResult(ALUResult), .ReadData('0), .PCPlus4(PCPlus4), .ResultSrc(ResultSrc), .wd3(Result));

endmodule
