//mux that takes in resultSrc and decides what output to write back to the register file (parameterized)
`default_nettype none //to see if there are wires that don't exist

module wb_mux #(parameter int WIDTH=32)(
        input logic [WIDTH-1:0] ALUResult, //result from the ALU
        input logic [WIDTH-1:0] ReadData, //the data read from memory
        input logic [WIDTH-1:0] PCPlus4, //program counter +4 (for next instruction)
        input riscv_pkg::wb_sel ResultSrc, //the signal for the mux to select
        output logic [WIDTH-1:0] wd3 //writedata input of register file
    );

    always_comb
    begin
        unique case (ResultSrc) //unique because inputs are all mutually exclusive
        riscv_pkg::sel_alu : wd3 = ALUResult; //R-type instructions
        riscv_pkg::sel_load : wd3 = ReadData; //load instructions
        riscv_pkg::sel_wb_pcplus4 : wd3 = PCPlus4; //pcplus 4 gets written to result
        default : wd3 = '0; //default to 0 for safety
        endcase
    end

endmodule
