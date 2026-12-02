//module that extends the instructions to a 32 bit number
`default_nettype none //to see if there are wires that don't exist

module imm_ext(
    input  logic [31:0] instr,    // the instruction, straight out of imem
    input  riscv_pkg::imm_src_t    ImmSrc,   // which format to decode (from the control unit)
    output logic [31:0] ImmExt    // the 32-bit sign-extended immediate
);
    always_comb begin
        case (ImmSrc) //bit swizzling for RISC-V
            riscv_pkg::IMM_I:   ImmExt = {{20{instr[31]}}, instr[31:20]};
            riscv_pkg::IMM_S:   ImmExt = {{20{instr[31]}},instr[31:25],instr[11:7]};
            riscv_pkg::IMM_B:   ImmExt = {{20{instr[31]}},instr[7],instr[30:25],instr[11:8],1'b0};
            riscv_pkg::IMM_U:   ImmExt = {instr[31:12],12'b0};
            riscv_pkg::IMM_J:   ImmExt = {{12{instr[31]}},instr[19:12],instr[20],instr[30:21],1'b0};
            default: ImmExt = '0;
        endcase
    end
endmodule
