//control unit: reads the instruction and sets every control signal in the datapath.
//two parts: the main decoder picks the instruction family from the opcode,
//and the ALU decoder picks the exact ALU operation.
`default_nettype none //to see if there are wires that don't exist

module controller (
        input  logic [6:0] op, // instr[6:0]
        input  logic [2:0] funct3, // instr[14:12]
        input  logic funct7b5, // instr[30]

        output logic                  RegWrite,
        output riscv_pkg::imm_src_t   ImmSrc,
        output riscv_pkg::alu_mux_sel ALUSrc,
        output riscv_pkg::wb_sel      ResultSrc,
        output riscv_pkg::alu_op_t    ALUControl
    );

    //   2'b00 = always add (loads and stores, later)
    //   2'b01 = always subtract (branches, later)
    //   2'b10 = look at funct3 / funct7 to decide

    logic [1:0] ALUOp;

    //main decoder
    always_comb
    begin
        // safe defaults
        RegWrite  = 1'b0;
        ImmSrc    = riscv_pkg::IMM_I;
        ALUSrc    = riscv_pkg::sel_RD;
        ResultSrc = riscv_pkg::sel_alu;
        ALUOp     = 2'b00;

        case (op)
        riscv_pkg::OP_RTYPE:
        begin

            RegWrite = 1'b1;
            ALUOp = 2'b10;

        end
        riscv_pkg::OP_ITYPE:
        begin
            RegWrite = 1'b1;
            ImmSrc = riscv_pkg::IMM_I;
            ALUSrc = riscv_pkg::sel_immext;
            ResultSrc = riscv_pkg::sel_alu;
            ALUOp = 2'b10;
            
        end
        default: RegWrite = 1'b0;
        endcase
    end

    //ALU decoder
    always_comb
    begin
        ALUControl = riscv_pkg::ALU_ADD; //default

        case (ALUOp)
        2'b00:
        begin
            ALUControl = riscv_pkg::ALU_ADD;
        end
        2'b01:
        begin
            ALUControl = riscv_pkg::ALU_SUB;
        end
        default: //2'b10: decide from funct3
        begin
            case (funct3)
            3'b000:
            begin
                if (op[5] && funct7b5) ALUControl = riscv_pkg::ALU_SUB;
                else ALUControl = riscv_pkg::ALU_ADD;
            end
            3'b001:
            begin
                ALUControl = riscv_pkg::ALU_SLL;
            end
            3'b010:
            begin
                ALUControl = riscv_pkg::ALU_SLT;
            end
            3'b011:
            begin
                ALUControl = riscv_pkg::ALU_SLTU;
            end
            3'b100:
            begin
                ALUControl = riscv_pkg::ALU_XOR;
            end
            3'b101:
            begin
                if (funct7b5) ALUControl = riscv_pkg::ALU_SRA; 
                else ALUControl = riscv_pkg::ALU_SRL;
            end
            3'b110:
            begin
                ALUControl = riscv_pkg::ALU_OR;
            end
            3'b111:
            begin
                ALUControl = riscv_pkg::ALU_AND;
            end
            endcase
        end
        endcase
    end
endmodule
