`default_nettype none //to see if there are wires that don't exist

module alu #(parameter int WIDTH=32) ( //parameterized module for modular width
    input logic [WIDTH - 1 : 0] a, b, //input data
    input riscv_pkg::alu_op_t alu_ctrl,
    output logic [WIDTH - 1 : 0] result, //final result
    output logic zero);

    always_comb begin
        case (alu_ctrl)
        riscv_pkg::ALU_ADD  : result = a + b;
        riscv_pkg::ALU_SUB  : result = a - b;
        riscv_pkg::ALU_AND  : result = a & b;
        riscv_pkg::ALU_OR   : result = a | b;
        riscv_pkg::ALU_XOR  : result = a ^ b;
        riscv_pkg::ALU_SLL  : result = a << b[$clog2(WIDTH)-1:0]; //parameterized
        riscv_pkg::ALU_SRL  : result = a >> b[$clog2(WIDTH)-1:0]; //parameterized
        riscv_pkg::ALU_SRA  : result = $signed(a) >>> b[$clog2(WIDTH)-1:0]; //parameterized
        riscv_pkg::ALU_SLT  : result = ($signed(a) < $signed(b)) ? WIDTH'(1) : WIDTH'(0);
        riscv_pkg::ALU_SLTU : result = (a < b) ? WIDTH'(1) : WIDTH'(0);
        default  : result = 0;
        endcase
    end
    assign zero = (result == 0);
endmodule
